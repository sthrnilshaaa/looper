import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// What a Looper Music user shows to the devices they're connected with:
/// the name, profile photo and avatar style from the Account screen.
@immutable
class ConnectProfile {
  const ConnectProfile({
    required this.name,
    this.avatar,
    this.avatarDynamicColor = false,
    this.accentArgb,
    this.photoHash,
    this.photoPath,
  });

  final String name;

  /// Avatar file name under assets/avatars/ (e.g. `cat.svg`).
  final String? avatar;

  /// The avatar is drawn in the owner's theme color ([accentArgb]).
  final bool avatarDynamicColor;
  final int? accentArgb;

  /// SHA-256 of the photo thumbnail, or null with no photo.
  final String? photoHash;

  /// Local copy of the photo thumbnail (peers only, once fetched).
  final String? photoPath;

  bool get hasPhoto => photoHash != null;

  Map<String, Object?> toWire() => {
    'name': name,
    if (avatar != null) 'avatar': avatar,
    'avatarDynamicColor': avatarDynamicColor,
    if (accentArgb != null) 'accent': accentArgb,
    if (photoHash != null) 'photoHash': photoHash,
  };

  Map<String, Object?> toJson() => {
    ...toWire(),
    if (photoPath != null) 'photoPath': photoPath,
  };

  static ConnectProfile? fromWire(Object? raw, {String? photoPath}) {
    if (raw is! Map) return null;
    final name = raw['name'];
    if (name is! String) return null;
    final avatar = raw['avatar'];
    final hash = raw['photoHash'];
    final accent = raw['accent'];
    final storedPath = raw['photoPath'];
    return ConnectProfile(
      name: name.length > 40 ? name.substring(0, 40) : name,
      avatar:
          avatar is String &&
              RegExp(r'^[A-Za-z0-9_.-]{1,80}$').hasMatch(avatar)
          ? avatar
          : null,
      avatarDynamicColor: raw['avatarDynamicColor'] == true,
      accentArgb: accent is int ? accent : null,
      photoHash: hash is String && RegExp(r'^[a-f0-9]{64}$').hasMatch(hash)
          ? hash
          : null,
      photoPath: photoPath ?? (storedPath is String ? storedPath : null),
    );
  }

  ConnectProfile withPhotoPath(String? path) => ConnectProfile(
    name: name,
    avatar: avatar,
    avatarDynamicColor: avatarDynamicColor,
    accentArgb: accentArgb,
    photoHash: photoHash,
    photoPath: path,
  );
}

/// "Nilshaa's looper": a device under its owner's Account [name], instead of
/// the phone's model. Null when they set none.
String? connectLooperName(String? name) {
  final owner = name?.trim() ?? '';
  if (owner.isEmpty) return null;
  // Some people already called their account that.
  return owner.toLowerCase().contains('looper')
      ? owner
      : currentL10n().accountLooperTag(owner);
}

/// This device's profile and the last profile each paired device sent.
class ConnectProfiles extends ChangeNotifier {
  ConnectProfiles._();

  static final ConnectProfiles instance = ConnectProfiles._();
  static const _storageKey = 'connect_peer_profiles_v1';
  static const _maxPhotoBytes = 96 * 1024;

  final Map<String, ConnectProfile> _peers = {};
  ConnectProfile? _local;
  Uint8List? _localPhoto;
  String? _localPhotoSource;
  bool _loaded = false;

  /// Called when this device's profile changes, so peers get it.
  void Function()? onLocalChanged;

  ConnectProfile? get local => _local;
  Uint8List? get localPhoto => _localPhoto;
  ConnectProfile? peer(String deviceId) => _peers[deviceId];

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    final stored = await LocalJsonStore.read(_storageKey);
    if (stored is Map) {
      stored.forEach((key, value) {
        final profile = ConnectProfile.fromWire(value);
        if (key is String && profile != null) {
          final path = profile.photoPath;
          _peers[key] = path != null && File(path).existsSync()
              ? profile
              : profile.withPhotoPath(null);
        }
      });
    }
    notifyListeners();
  }

  Future<void> _save() => LocalJsonStore.write(_storageKey, {
    for (final entry in _peers.entries) entry.key: entry.value.toJson(),
  });

  /// Sets this device's profile from the Account settings.
  Future<void> setLocal({
    required String name,
    required String avatar,
    required bool avatarDynamicColor,
    required int accentArgb,
    required String photoPath,
  }) async {
    if (photoPath != _localPhotoSource) {
      _localPhotoSource = photoPath;
      _localPhoto = photoPath.isEmpty ? null : await _thumbnail(photoPath);
    }
    final photo = _localPhoto;
    final next = ConnectProfile(
      name: name,
      avatar: avatar,
      avatarDynamicColor: avatarDynamicColor,
      accentArgb: accentArgb,
      photoHash: photo == null
          ? null
          : crypto.sha256.convert(photo).toString(),
    );
    final previous = _local;
    _local = next;
    if (previous == null || jsonEncode(previous.toWire()) != jsonEncode(next.toWire())) {
      notifyListeners();
      onLocalChanged?.call();
    }
  }

  static Future<Uint8List?> _thumbnail(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      return await compute(_encodeThumb, bytes);
    } catch (_) {
      return null;
    }
  }

  static Uint8List? _encodeThumb(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final side = decoded.width < decoded.height ? decoded.width : decoded.height;
    final square = img.copyCrop(
      decoded,
      x: (decoded.width - side) ~/ 2,
      y: (decoded.height - side) ~/ 2,
      width: side,
      height: side,
    );
    final small = img.copyResize(square, width: 192, height: 192);
    var quality = 82;
    var out = img.encodeJpg(small, quality: quality);
    while (out.length > _maxPhotoBytes && quality > 40) {
      quality -= 12;
      out = img.encodeJpg(small, quality: quality);
    }
    return out.length > _maxPhotoBytes ? null : out;
  }

  /// Stores a profile a peer sent. Returns true when its photo is new and
  /// should be requested.
  Future<bool> ingestPeer(String deviceId, Object? raw) async {
    await load();
    final incoming = ConnectProfile.fromWire(raw);
    if (incoming == null) return false;
    final existing = _peers[deviceId];
    final keepPhoto =
        existing != null &&
        existing.photoHash == incoming.photoHash &&
        existing.photoPath != null;
    final next = incoming.withPhotoPath(keepPhoto ? existing.photoPath : null);
    if (existing == null || jsonEncode(existing.toJson()) != jsonEncode(next.toJson())) {
      _peers[deviceId] = next;
      notifyListeners();
      await _save();
    }
    return next.hasPhoto && next.photoPath == null;
  }

  /// Saves a peer's photo thumbnail after checking it matches the hash.
  Future<void> ingestPeerPhoto(String deviceId, String hash, String data) async {
    final profile = _peers[deviceId];
    if (profile == null || profile.photoHash != hash) return;
    final Uint8List bytes;
    try {
      bytes = base64Decode(data);
    } on FormatException {
      return;
    }
    if (bytes.length > _maxPhotoBytes ||
        crypto.sha256.convert(bytes).toString() != hash) {
      return;
    }
    final dir = Directory(
      p.join((await getApplicationSupportDirectory()).path, 'connect_profiles'),
    );
    await dir.create(recursive: true);
    final safeId = deviceId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    for (final old in dir.listSync().whereType<File>()) {
      if (p.basename(old.path).startsWith('${safeId}_')) {
        try {
          old.deleteSync();
        } catch (_) {}
      }
    }
    final file = File(p.join(dir.path, '${safeId}_${hash.substring(0, 12)}.jpg'));
    await file.writeAsBytes(bytes, flush: true);
    _peers[deviceId] = profile.withPhotoPath(file.path);
    notifyListeners();
    await _save();
  }

  Future<void> forget(String deviceId) async {
    final removed = _peers.remove(deviceId);
    final path = removed?.photoPath;
    if (path != null) {
      try {
        await File(path).delete();
      } catch (_) {}
    }
    notifyListeners();
    await _save();
  }
}

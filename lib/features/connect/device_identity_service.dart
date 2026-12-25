import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';

class DeviceIdentity {
  const DeviceIdentity({
    required this.deviceId,
    required this.name,
    required this.platform,
    required this.publicKeyBase64,
    required this.exchangePublicKeyBase64,
  });

  final String deviceId;
  final String name;
  final String platform;
  final String publicKeyBase64;
  final String exchangePublicKeyBase64;
}

/// Persistent identity and key material for this installation.
///
/// The Ed25519 key signs pairing and authenticated-session challenges. The
/// X25519 key is used only to derive a shared secret with a paired device.
class DeviceIdentityService {
  DeviceIdentityService._();

  static final DeviceIdentityService instance = DeviceIdentityService._();

  static const _storageKey = 'connect_identity_v1';
  static final _ed25519 = Ed25519();
  static final _x25519 = X25519();
  static final _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
  static const _fallbackMdnsInstanceName = 'looper-device';
  static const _maxMdnsLabelLength = 63;

  Map<String, dynamic>? _stored;
  DeviceIdentity? _identity;

  DeviceIdentity? get identity => _identity;

  /// Produces a DNS-SD instance label accepted by Avahi and other mDNS
  /// implementations. Keep [DeviceIdentity.name] untouched for display.
  static String sanitizeMdnsIdentifier(String value) {
    var identifier = value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    if (identifier.isEmpty) return _fallbackMdnsInstanceName;
    if (identifier.length > _maxMdnsLabelLength) {
      identifier = identifier
          .substring(0, _maxMdnsLabelLength)
          .replaceAll(RegExp(r'-+$'), '');
    }
    return identifier.isEmpty ? _fallbackMdnsInstanceName : identifier;
  }

  Future<DeviceIdentity> load() async {
    if (_identity != null) return _identity!;

    final stored = await LocalJsonStore.read(_storageKey);
    if (stored is Map<String, dynamic> &&
        stored['deviceId'] is String &&
        stored['ed25519PrivateKey'] is String &&
        stored['x25519PrivateKey'] is String) {
      try {
        final edPrivate = base64Decode(stored['ed25519PrivateKey']! as String);
        final xPrivate = base64Decode(stored['x25519PrivateKey']! as String);
        if (edPrivate.length != 32 || xPrivate.length != 32) {
          throw const FormatException('Invalid private key length');
        }
        final edPublic = await (await _ed25519.newKeyPairFromSeed(
          edPrivate,
        )).extractPublicKey();
        final xPublic = await (await _x25519.newKeyPairFromSeed(
          xPrivate,
        )).extractPublicKey();
        if (base64Encode(edPublic.bytes) != stored['ed25519PublicKey'] ||
            base64Encode(xPublic.bytes) != stored['x25519PublicKey']) {
          throw const FormatException('Identity key pair does not match');
        }
        final name = await _androidName();
        if (name != null && name != stored['name']) {
          stored['name'] = name;
          await LocalJsonStore.write(_storageKey, stored);
        }
        _stored = stored;
        _identity = _identityFrom(stored);
        return _identity!;
      } catch (_) {
        // A corrupt identity file is replaced with a fresh installation
        // identity; it cannot safely be used for authentication.
      }
    }

    final edPair = await _ed25519.newKeyPair();
    final xPair = await _x25519.newKeyPair();
    final edPrivate = await edPair.extractPrivateKeyBytes();
    final xPrivate = await xPair.extractPrivateKeyBytes();
    final edPublic = await edPair.extractPublicKey();
    final xPublic = await xPair.extractPublicKey();
    final operatingSystem = Platform.operatingSystem;
    final hostname = Platform.localHostname.trim();
    final platform = switch (operatingSystem) {
      'android' => 'Android',
      'ios' => 'iOS',
      'macos' => 'macOS',
      'windows' => 'Windows',
      'linux' => 'Linux',
      _ => operatingSystem,
    };
    final name =
        await _androidName() ??
        (hostname.isEmpty || hostname.toLowerCase() == 'localhost'
            ? 'Looper on $platform'
            : hostname);
    final next = <String, dynamic>{
      'deviceId': _uuidV4(),
      'name': name,
      'platform': platform,
      'ed25519PrivateKey': base64Encode(edPrivate),
      'ed25519PublicKey': base64Encode(edPublic.bytes),
      'x25519PrivateKey': base64Encode(xPrivate),
      'x25519PublicKey': base64Encode(xPublic.bytes),
    };
    await LocalJsonStore.write(_storageKey, next);
    _stored = next;
    _identity = _identityFrom(next);
    return _identity!;
  }

  /// Android's hostname is always "localhost", which named every phone
  /// "Looper on Android". Null elsewhere, or when Android doesn't answer.
  static Future<String?> _androidName() async {
    if (!Platform.isAndroid) return null;
    try {
      final name = await const MethodChannel(
        'com.looper.player/connect_network',
      ).invokeMethod<String>('deviceName');
      final trimmed = name?.trim() ?? '';
      if (trimmed.isEmpty) return null;
      // Pairing refuses names over 100 letters.
      return trimmed.length > 60 ? trimmed.substring(0, 60) : trimmed;
    } catch (_) {
      return null;
    }
  }

  Future<List<int>> sign(List<int> message) async {
    final stored = await _loadStored();
    final keyPair = await _ed25519.newKeyPairFromSeed(
      base64Decode(stored['ed25519PrivateKey']! as String),
    );
    return (await _ed25519.sign(message, keyPair: keyPair)).bytes;
  }

  Future<List<int>> deriveSharedSecret({
    required String remotePublicKeyBase64,
    required List<int> nonce,
    required List<int> context,
  }) async {
    final stored = await _loadStored();
    final keyPair = await _x25519.newKeyPairFromSeed(
      base64Decode(stored['x25519PrivateKey']! as String),
    );
    final remotePublicKey = SimplePublicKey(
      base64Decode(remotePublicKeyBase64),
      type: KeyPairType.x25519,
    );
    final sharedKey = await _x25519.sharedSecretKey(
      keyPair: keyPair,
      remotePublicKey: remotePublicKey,
    );
    final derived = await _hkdf.deriveKey(
      secretKey: sharedKey,
      nonce: nonce,
      info: context,
    );
    return derived.extractBytes();
  }

  static Future<bool> verifySignature({
    required String publicKeyBase64,
    required List<int> message,
    required List<int> signatureBytes,
  }) async {
    try {
      final publicKey = SimplePublicKey(
        base64Decode(publicKeyBase64),
        type: KeyPairType.ed25519,
      );
      return await _ed25519.verify(
        message,
        signature: Signature(signatureBytes, publicKey: publicKey),
      );
    } on FormatException {
      return false;
    } on ArgumentError {
      return false;
    }
  }

  Future<Map<String, dynamic>> _loadStored() async {
    await load();
    return _stored!;
  }

  DeviceIdentity _identityFrom(Map<String, dynamic> values) => DeviceIdentity(
    deviceId: values['deviceId']! as String,
    name: values['name'] as String? ?? 'Looper device',
    platform: values['platform'] as String? ?? Platform.operatingSystem,
    publicKeyBase64: values['ed25519PublicKey']! as String,
    exchangePublicKeyBase64: values['x25519PublicKey']! as String,
  );

  static String _uuidV4() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));
    final value = hex.join();
    return '${value.substring(0, 8)}-${value.substring(8, 12)}-'
        '${value.substring(12, 16)}-${value.substring(16, 20)}-'
        '${value.substring(20)}';
  }
}

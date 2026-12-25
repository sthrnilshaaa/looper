import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/features/connect/connect_playback_protocol.dart';
import 'package:looper_player/features/connect/connect_runtime.dart';
import 'package:looper_player/features/connect/connect_sync_ledger.dart';
import 'package:looper_player/features/playback/data/crossmix/crossmix_settings.dart';
import 'package:looper_player/features/playback/domain/crossmix_models.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';

/// Keeps playback & audio settings and liked songs the same on paired devices
/// while they're linked over Wi-Fi (two toggles in Looper Connect settings).
class ConnectPrefsSync {
  ConnectPrefsSync(
    this._ref, {
    required this.onEqualizerChanged,
    required this.onLikesChanged,
  }) {
    _ref.listen<AppSettings>(settingsProvider, (_, _) => _settingsTouched());
    _ref.listen<CrossmixSettings>(
      crossmixSettingsProvider,
      (_, _) => _settingsTouched(),
    );
    _runtime
      ..onPrefsSyncChanged = _onTogglesChanged
      ..onLanPeerReady = _onPeerReady
      ..onPrefsMessage = _onMessage;
    if (_runtime.syncPlaybackSettings || _runtime.syncLikes) {
      _onTogglesChanged(PrefsSyncOrigin.loaded);
    }
  }

  static const settingsType = 'playback_prefs';
  static const likesType = 'liked_songs';
  static const _settingsKey = 'connect_sync_settings_v1';
  static const _likesKey = 'connect_sync_likes_v1';
  static const _crossmixPrefix = 'crossmix.';
  static const _likesPerMessage = 200;

  final Ref _ref;

  /// Re-applies the equalizer after its saved values changed.
  final void Function() onEqualizerChanged;

  /// Refreshes the hearts of loaded songs.
  final void Function() onLikesChanged;

  final ConnectRuntime _runtime = ConnectRuntime.instance;
  final ConnectSyncLedger _settings = ConnectSyncLedger();
  final ConnectSyncLedger _likes = ConnectSyncLedger(
    equals: (a, b) => _liked(a) == _liked(b),
  );

  /// Where each liked song is in this library, to tell an unlike from a song
  /// that was removed.
  final Map<String, String> _likedPaths = {};

  StreamSubscription<void>? _favoritesSub;
  Timer? _settingsTimer;
  Timer? _likesTimer;
  bool _settingsOn = false;
  bool _likesOn = false;
  bool _disposed = false;
  Future<void> _tail = Future<void>.value();

  void dispose() {
    _disposed = true;
    _settingsTimer?.cancel();
    _likesTimer?.cancel();
    unawaited(_favoritesSub?.cancel());
    _runtime
      ..onPrefsSyncChanged = null
      ..onLanPeerReady = null
      ..onPrefsMessage = null;
  }

  /// One step at a time, so applying a remote change is never mistaken for a
  /// local one.
  Future<void> _run(Future<void> Function() step) {
    return _tail = _tail
        .then((_) async {
          if (!_disposed) await step();
        })
        .catchError((Object error, StackTrace stack) {
          LoggerHelper.write('Connect settings sync failed', error, stack);
        });
  }

  void _onTogglesChanged(PrefsSyncOrigin origin) => unawaited(
    _run(() async {
      await _toggleSettings(_runtime.syncPlaybackSettings, origin);
      await _toggleLikes(_runtime.syncLikes, origin);
    }),
  );

  void _onPeerReady(String deviceId) => unawaited(
    _run(() async {
      if (_settingsOn) await _sendSettings(_settings.keys, only: deviceId);
      if (_likesOn) await _sendLikes(_likes.keys, only: deviceId);
    }),
  );

  void _onMessage(String deviceId, Map<String, dynamic> message) => unawaited(
    _run(
      () => message['type'] == settingsType
          ? _receiveSettings(deviceId, message['entries'])
          : _receiveLikes(deviceId, message['entries']),
    ),
  );

  Future<String> _localId() async =>
      (await _runtime.identity.load()).deviceId;

  // --- Playback & audio settings -----------------------------------------

  Map<String, Object?> _currentSettings() => {
    ...Settings.syncedPlaybackValues(_ref.read(settingsProvider)),
    for (final MapEntry(:key, :value)
        in _ref.read(crossmixSettingsProvider).toJson().entries)
      '$_crossmixPrefix$key': value,
  };

  Future<void> _toggleSettings(bool on, PrefsSyncOrigin origin) async {
    if (on == _settingsOn) return;
    if (!on) {
      _settingsOn = false;
      return;
    }
    // Saved values must be in before comparing, or defaults look like edits.
    await _ref.read(settingsProvider.notifier).initialization;
    _ref.read(crossmixSettingsProvider);
    await _ref.read(crossmixSettingsProvider.notifier).loaded;
    if (_disposed) return;
    final current = _currentSettings();
    switch (origin) {
      case PrefsSyncOrigin.loaded:
        _settings.load(await LocalJsonStore.read(_settingsKey));
        if (_disposed) return;
        _settings.stampChanges(current);
      case PrefsSyncOrigin.user:
        // Turned on here: this device's settings go to the others.
        _settings.stampChanges(current, all: true);
      case PrefsSyncOrigin.peer:
        _settings.adopt(current);
    }
    _settingsOn = true;
    await _saveSettings();
    await _sendSettings(_settings.keys);
  }

  void _settingsTouched() {
    if (!_settingsOn) return;
    // Sliders change many times a second; send where they end up.
    _settingsTimer?.cancel();
    _settingsTimer = Timer(
      const Duration(milliseconds: 300),
      () => unawaited(
        _run(() async {
          if (!_settingsOn) return;
          final changed = _settings.stampChanges(_currentSettings());
          if (changed.isEmpty) return;
          await _saveSettings();
          await _sendSettings(changed);
        }),
      ),
    );
  }

  Future<void> _saveSettings() =>
      LocalJsonStore.write(_settingsKey, _settings.toJson());

  Future<void> _sendSettings(
    Iterable<String> keys, {
    String? only,
    String? except,
  }) async {
    final entries = _settings.toWire(keys);
    if (entries.isEmpty) return;
    await _runtime.sendToLanPeers(
      {'type': settingsType, 'entries': entries},
      only: only,
      except: except,
    );
  }

  Future<void> _receiveSettings(String deviceId, Object? wire) async {
    if (!_settingsOn) return;
    // An edit still waiting for its timer is newer than what just arrived.
    final local = _settings.stampChanges(_currentSettings());
    final current = _currentSettings();
    final changed = _settings.merge(
      wire,
      sourceDeviceId: deviceId,
      localDeviceId: await _localId(),
      isValid: (key, value) =>
          current.containsKey(key) && _sameKind(current[key], value),
    );
    if (_disposed) return;
    if (changed.isNotEmpty) {
      final app = <String, Object?>{};
      final crossmix = <String, Object?>{};
      for (final key in changed) {
        if (key.startsWith(_crossmixPrefix)) {
          crossmix[key.substring(_crossmixPrefix.length)] = _settings.valueOf(
            key,
          );
        } else {
          app[key] = _settings.valueOf(key);
        }
      }
      if (app.isNotEmpty) {
        await _ref
            .read(settingsProvider.notifier)
            .applySyncedPlaybackValues(app);
      }
      if (_disposed) return;
      if (crossmix.isNotEmpty) {
        await _ref
            .read(crossmixSettingsProvider.notifier)
            .update(
              (s) => CrossmixSettings.fromJson({...s.toJson(), ...crossmix}),
            );
      }
      if (_disposed) return;
      final now = _currentSettings();
      for (final key in changed) {
        _settings.settle(key, now[key]);
      }
      if (app.keys.any((key) => key.contains('qualizer'))) {
        onEqualizerChanged();
      }
      await _sendSettings(changed, except: deviceId);
    }
    if (local.isNotEmpty) await _sendSettings(local);
    await _saveSettings();
  }

  static bool _sameKind(Object? a, Object? b) => switch (a) {
    bool() => b is bool,
    int() => b is int,
    double() => b is num && b.isFinite,
    String() => b is String && b.length <= 64,
    List() =>
      b is List && b.length <= 64 && b.every((v) => v is num && v.isFinite),
    _ => false,
  };

  // --- Liked songs ---------------------------------------------------------

  static bool _liked(Object? value) => value is Map && value['l'] == true;

  static String _normalize(String? text) =>
      (text ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  /// The same song on any device: its video id, or title and artist.
  static String likeKey(Song song) {
    if (song.path.startsWith('yt:')) return song.path;
    final videoId = ConnectTrackDescriptor.videoIdForPath(song.path);
    return videoId != null
        ? 'yt:$videoId'
        : 'm:${_normalize(song.title)}\u001f${_normalize(song.artist)}';
  }

  static Map<String, Object?> _likeValue(Song song, bool liked) => {
    'l': liked,
    'ti': song.title,
    if (song.artist != null) 'ar': song.artist,
    if (song.album != null) 'al': song.album,
    if (song.duration != null) 'd': song.duration,
    if (song.artPath?.startsWith('http') ?? false)
      'art': song.artPath,
  };

  static bool _validLike(String key, Object? value) =>
      value is Map &&
      value['l'] is bool &&
      value['ti'] is String &&
      (value['ar'] is String?) &&
      (value['al'] is String?) &&
      (value['d'] is int?) &&
      (value['art'] is String?) &&
      (key.startsWith('m:') ||
          RegExp(r'^yt:[A-Za-z0-9_-]{6,32}$').hasMatch(key));

  /// Whether likes are shared, so the heart works for another device's song.
  bool get likesOn => _likesOn;

  /// The shared like of [song]; null when none is known.
  bool? likedState(Song song) {
    if (!_likesOn) return null;
    final value = _likes.valueOf(likeKey(song));
    return value == null ? null : _liked(value);
  }

  /// Likes a song of the device being controlled, here and there.
  Future<void> setLiked(Song song, bool liked) => _run(() async {
    final key = likeKey(song);
    _likes.stamp(key, _likeValue(song, liked));
    await _applyLikes([key]);
    await _saveLikes();
    await _sendLikes([key]);
  });

  Future<void> _toggleLikes(bool on, PrefsSyncOrigin origin) async {
    if (on == _likesOn) return;
    if (!on) {
      _likesOn = false;
      await _favoritesSub?.cancel();
      _favoritesSub = null;
      return;
    }
    final stored = await LocalJsonStore.read(_likesKey);
    if (stored is Map) {
      _likes.load(stored['likes']);
      final paths = stored['paths'];
      if (paths is Map) _likedPaths.addAll(paths.cast<String, String>());
    }
    _likesOn = true;
    // First time: likes from before are merged, so nobody loses any.
    await _collectLikes(firstTime: _likes.isEmpty);
    _favoritesSub = DbService.isar.songs
        .filter()
        .isFavoriteEqualTo(true)
        .watchLazy()
        .listen((_) {
          _likesTimer?.cancel();
          _likesTimer = Timer(
            const Duration(milliseconds: 300),
            () => unawaited(
              _run(() async {
                if (!_likesOn) return;
                final changed = await _collectLikes();
                if (changed.isEmpty) return;
                await _saveLikes();
                await _sendLikes(changed);
              }),
            ),
          );
        });
    await _saveLikes();
    await _sendLikes(_likes.keys);
  }

  /// Finds likes and unlikes made anywhere in the app since the last time.
  Future<List<String>> _collectLikes({bool firstTime = false}) async {
    final favorites = await DbService.isar.songs
        .filter()
        .isFavoriteEqualTo(true)
        .findAll();
    final changed = <String>[];
    final present = <String>{};
    for (final song in favorites) {
      final key = likeKey(song);
      present.add(key);
      _likedPaths[key] = song.path;
      if (_liked(_likes.valueOf(key))) continue;
      _likes.stamp(key, _likeValue(song, true), ts: firstTime ? 1 : null);
      changed.add(key);
    }
    for (final key in _likedPaths.keys.toList()) {
      if (present.contains(key)) continue;
      final song = await DbService.isar.songs.getByPath(_likedPaths[key]!);
      _likedPaths.remove(key);
      // Gone from the library isn't an unlike.
      if (song == null || !_liked(_likes.valueOf(key))) continue;
      _likes.stamp(key, _likeValue(song, false));
      changed.add(key);
    }
    return changed;
  }

  Future<void> _saveLikes() => LocalJsonStore.write(_likesKey, {
    'likes': _likes.toJson(),
    'paths': _likedPaths,
  });

  Future<void> _sendLikes(
    Iterable<String> keys, {
    String? only,
    String? except,
  }) async {
    final list = keys.toList();
    for (var i = 0; i < list.length; i += _likesPerMessage) {
      final entries = _likes.toWire(list.skip(i).take(_likesPerMessage));
      if (entries.isEmpty) continue;
      await _runtime.sendToLanPeers(
        {'type': likesType, 'entries': entries},
        only: only,
        except: except,
      );
    }
  }

  Future<void> _receiveLikes(String deviceId, Object? wire) async {
    if (!_likesOn) return;
    final local = await _collectLikes();
    final changed = _likes.merge(
      wire,
      sourceDeviceId: deviceId,
      localDeviceId: await _localId(),
      isValid: _validLike,
    );
    if (changed.isNotEmpty) {
      await _applyLikes(changed);
      await _sendLikes(changed, except: deviceId);
    }
    if (local.isNotEmpty) await _sendLikes(local);
    await _saveLikes();
  }

  /// Writes the likes of [keys] to the songs this library has. Online songs
  /// can't be in it: their likes are only kept and passed on.
  Future<void> _applyLikes(List<String> keys) async {
    final isar = DbService.isar;
    final update = <Song>[];
    for (final key in keys) {
      final value = _likes.valueOf(key);
      if (value is! Map) continue;
      final liked = _liked(value);
      if (key.startsWith('yt:')) continue;
      final duration = value['d'] as int?;
      final matches = [
        for (final song
            in await isar.songs
                .filter()
                .titleEqualTo(value['ti'] as String, caseSensitive: false)
                .findAll())
          if (likeKey(song) == key &&
              (duration == null ||
                  song.duration == null ||
                  (duration - song.duration!).abs() <= 3000))
            song,
      ];
      for (final song in matches) {
        if (liked) {
          _likedPaths[key] = song.path;
        } else {
          _likedPaths.remove(key);
        }
        if (song.isFavorite == liked) continue;
        update.add(song..isFavorite = liked);
      }
    }
    if (update.isNotEmpty) {
      await isar.writeTxn(() => isar.songs.putAll(update));
    }
    if (!_disposed) onLikesChanged();
  }
}

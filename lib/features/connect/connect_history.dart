import 'package:flutter/foundation.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';

/// Recent track keys heard alongside each paired device on this installation.
class ConnectHistory extends ChangeNotifier {
  static const _key = 'connect_device_history_v1';
  static const _limit = 200;

  final _tracks = <String, List<String>>{};

  /// When each was last heard together, by device and track. Missing for
  /// tracks from before this was kept.
  final _playedAt = <String, Map<String, DateTime>>{};
  String? _lastRecorded;
  Future<void>? _loading;

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final stored = await LocalJsonStore.read(_key);
    if (stored is! Map) return;
    for (final entry in stored.entries) {
      if (entry.key is String && entry.value is List) {
        final tracks = _tracks[entry.key as String] = <String>[];
        final times = _playedAt[entry.key as String] = {};
        for (final item in (entry.value as List).take(_limit)) {
          switch (item) {
            // Written before times were kept.
            case final String track:
              tracks.add(track);
            case {'track': final String track}:
              tracks.add(track);
              if (item['playedAt'] case final int at) {
                times[track] = DateTime.fromMillisecondsSinceEpoch(at);
              }
          }
        }
      }
    }
  }

  List<String> tracksFor(String deviceId) =>
      List.unmodifiable(_tracks[deviceId] ?? const <String>[]);

  DateTime? playedAt(String deviceId, String trackKey) =>
      _playedAt[deviceId]?[trackKey];

  /// Called on every playback change, so the same track on the same devices
  /// returns at once.
  Future<void> record(String trackKey, Set<String> deviceIds) async {
    if (deviceIds.isEmpty) return;
    final now = '$trackKey|${(deviceIds.toList()..sort()).join('|')}';
    if (now == _lastRecorded) return;
    _lastRecorded = now;
    await load();
    for (final id in deviceIds) {
      final tracks = _tracks.putIfAbsent(id, () => []);
      tracks
        ..remove(trackKey)
        ..insert(0, trackKey);
      final times = _playedAt.putIfAbsent(id, () => {});
      times[trackKey] = DateTime.now();
      if (tracks.length > _limit) times.remove(tracks.removeLast());
    }
    await _save();
  }

  Future<void> forget(String deviceId) async {
    await load();
    _playedAt.remove(deviceId);
    _lastRecorded = null;
    if (_tracks.remove(deviceId) != null) await _save();
  }

  Future<void> _save() {
    notifyListeners();
    return LocalJsonStore.write(_key, {
      for (final MapEntry(key: id, value: tracks) in _tracks.entries)
        id: [
          for (final track in tracks)
            {
              'track': track,
              'playedAt': ?playedAt(id, track)?.millisecondsSinceEpoch,
            },
        ],
    });
  }
}

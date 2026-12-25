import 'package:flutter/foundation.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';

/// Recent track keys heard alongside each paired device on this installation.
class ConnectHistory extends ChangeNotifier {
  static const _key = 'connect_device_history_v1';
  static const _limit = 200;

  final _tracks = <String, List<String>>{};
  Future<void>? _loading;

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final stored = await LocalJsonStore.read(_key);
    if (stored is! Map) return;
    for (final entry in stored.entries) {
      if (entry.key is String && entry.value is List) {
        _tracks[entry.key as String] = (entry.value as List)
            .whereType<String>()
            .take(_limit)
            .toList();
      }
    }
  }

  List<String> tracksFor(String deviceId) =>
      List.unmodifiable(_tracks[deviceId] ?? const <String>[]);

  Future<void> record(String trackKey, Set<String> deviceIds) async {
    if (deviceIds.isEmpty) return;
    await load();
    var changed = false;
    for (final id in deviceIds) {
      final tracks = _tracks.putIfAbsent(id, () => []);
      if (tracks.isNotEmpty && tracks.first == trackKey) continue;
      tracks
        ..remove(trackKey)
        ..insert(0, trackKey);
      if (tracks.length > _limit) tracks.removeLast();
      changed = true;
    }
    if (changed) await _save();
  }

  Future<void> forget(String deviceId) async {
    await load();
    if (_tracks.remove(deviceId) != null) await _save();
  }

  Future<void> _save() {
    notifyListeners();
    return LocalJsonStore.write(_key, {
      for (final entry in _tracks.entries) entry.key: [...entry.value],
    });
  }
}

import 'dart:convert';

import 'connect_runtime.dart';

/// Values shared by paired devices, each with the time it last changed. The
/// newest change of each key wins on its own, so changing one thing here never
/// undoes a different thing changed there.
class ConnectSyncLedger {
  ConnectSyncLedger({bool Function(Object? a, Object? b)? equals})
    : _equals = equals ?? ((a, b) => jsonEncode(a) == jsonEncode(b));

  final bool Function(Object? a, Object? b) _equals;
  final Map<String, ({Object? value, int ts})> _entries = {};

  bool get isEmpty => _entries.isEmpty;
  Iterable<String> get keys => _entries.keys;
  Object? valueOf(String key) => _entries[key]?.value;
  int tsOf(String key) => _entries[key]?.ts ?? 0;

  /// Records a change made on this device.
  void stamp(String key, Object? value, {int? ts}) => _entries[key] = (
    value: value,
    ts: ts ?? ConnectRuntime.nextLogicalTimestamp(tsOf(key)),
  );

  /// Stamps the keys of [current] that differ from what is recorded (or all of
  /// them) and returns those.
  List<String> stampChanges(Map<String, Object?> current, {bool all = false}) {
    final changed = [
      for (final MapEntry(:key, :value) in current.entries)
        if (all || !_entries.containsKey(key) || !_equals(valueOf(key), value))
          key,
    ];
    for (final key in changed) {
      stamp(key, current[key]);
    }
    return changed;
  }

  /// Takes [current] as is, older than any change from another device.
  void adopt(Map<String, Object?> current) {
    for (final MapEntry(:key, :value) in current.entries) {
      _entries[key] = (value: value, ts: 0);
    }
  }

  /// Keeps a value's time but stores how it ended up here (e.g. clamped).
  void settle(String key, Object? value) =>
      _entries[key] = (value: value, ts: tsOf(key));

  /// Merges entries from another device; returns the keys whose value changed.
  List<String> merge(
    Object? wire, {
    required String sourceDeviceId,
    required String localDeviceId,
    bool Function(String key, Object? value)? isValid,
  }) {
    if (wire is! Map) return const [];
    final changed = <String>[];
    wire.forEach((key, entry) {
      if (key is! String || key.length > 1024 || entry is! List) return;
      if (entry.length != 2 || entry[1] is! int) return;
      final value = entry[0];
      final ts = entry[1] as int;
      if (isValid != null && !isValid(key, value)) return;
      final known = _entries.containsKey(key);
      if (ts <= 0 ||
          (known &&
              !ConnectRuntime.shouldAcceptLww(
                incomingTs: ts,
                lastTs: tsOf(key),
                sourceDeviceId: sourceDeviceId,
                localDeviceId: localDeviceId,
              ))) {
        return;
      }
      if (!known || !_equals(valueOf(key), value)) changed.add(key);
      _entries[key] = (value: value, ts: ts);
    });
    return changed;
  }

  /// Entries to send; never-changed ones (time 0) have nothing to say.
  Map<String, Object?> toWire([Iterable<String>? only]) => {
    for (final key in only ?? _entries.keys)
      if (_entries[key] case final entry? when entry.ts > 0)
        key: [entry.value, entry.ts],
  };

  Map<String, Object?> toJson() => {
    for (final MapEntry(:key, :value) in _entries.entries)
      key: [value.value, value.ts],
  };

  void load(Object? json) {
    if (json is! Map) return;
    json.forEach((key, entry) {
      if (key is String &&
          entry is List &&
          entry.length == 2 &&
          entry[1] is int) {
        _entries[key] = (value: entry[0], ts: entry[1] as int);
      }
    });
  }
}

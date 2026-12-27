/// Who is really there. Every linked phone says "I'm online" each [interval];
/// one that misses a turn is offline, even if its link still looks open: a
/// dead Wi-Fi link took up to 40 s to notice that.
class ConnectHeartbeat {
  ConnectHeartbeat({Duration Function()? clock})
    : _now = clock ?? _uptime(Stopwatch()..start());

  static const interval = Duration(seconds: 10);

  /// How often [check] must run.
  static const tick = Duration(seconds: 5);

  /// One missed turn, plus 4 s for a slow network.
  static const silence = Duration(seconds: 14);

  final Duration Function() _now;
  final Map<String, Duration> _heard = {};
  final Set<String> _silent = {};
  Duration? _checkedAt;

  // Not the wall clock: that one jumps when the phone corrects its time.
  static Duration Function() _uptime(Stopwatch watch) =>
      () => watch.elapsed;

  bool isSilent(String id) => _silent.contains(id);

  /// Anything from [id] is a sign of life. True when it was offline.
  bool heard(String id) {
    _heard[id] = _now();
    return _silent.remove(id);
  }

  /// Looks at the devices in [linked] and returns those that just went offline.
  List<String> check(Iterable<String> linked) {
    final now = _now();
    final last = _checkedAt;
    _checkedAt = now;
    final lost = <String>[];
    // This phone was the one asleep: what the others sent is still waiting to
    // be read, so they all get a fresh turn.
    final slept = last != null && now - last > tick * 2;
    for (final id in linked) {
      if (slept) _heard[id] = now;
      final away = now - _heard.putIfAbsent(id, () => now);
      if (away >= silence && _silent.add(id)) lost.add(id);
    }
    return lost;
  }

  void clear() {
    _heard.clear();
    _silent.clear();
    _checkedAt = null;
  }
}

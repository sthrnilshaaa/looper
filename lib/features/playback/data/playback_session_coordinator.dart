import 'dart:async';

import 'package:looper_player/features/playback/domain/playback_session_state.dart';

/// Debounces session snapshots while serializing durable writes.
///
/// The caller can schedule frequent position checkpoints and call [flush]
/// for lifecycle/track-change boundaries. An older asynchronous write can
/// never finish after, and overwrite, a newer snapshot.
class PlaybackSessionCoordinator {
  PlaybackSessionCoordinator({
    required Future<void> Function(PlaybackSessionState snapshot) write,
    this.debounce = const Duration(milliseconds: 250),
  }) : _write = write;

  final Future<void> Function(PlaybackSessionState snapshot) _write;
  final Duration debounce;
  Timer? _timer;
  PlaybackSessionState? _pending;
  Future<void> _writeChain = Future<void>.value();
  bool _disposed = false;

  void schedule(PlaybackSessionState snapshot) {
    if (_disposed) return;
    _pending = snapshot;
    _timer?.cancel();
    _timer = Timer(debounce, () {
      unawaited(flush());
    });
  }

  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    final snapshot = _pending;
    if (snapshot == null) {
      await _writeChain;
      return;
    }
    _pending = null;
    _writeChain = _writeChain
        .catchError((Object _) {})
        .then((_) => _write(snapshot));
    await _writeChain;
  }

  Future<void> dispose({bool flush = true}) async {
    if (_disposed) return;
    _disposed = true;
    if (flush) {
      await this.flush();
    } else {
      _timer?.cancel();
      _timer = null;
      _pending = null;
    }
  }
}

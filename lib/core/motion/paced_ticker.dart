import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:looper_player/core/utils/ui_utils.dart';

/// A [Ticker] for slow decorative motion that, on desktop, asks for a frame
/// only every [interval].
///
/// A running [Ticker] makes the engine draw a frame on every vsync, whether or
/// not the callback marks anything dirty, and Linux redraws the whole window
/// each time (144 frames a second for a wave meant to move at 30). So desktop
/// is driven by a timer; elsewhere this is a plain vsync ticker.
///
/// A timer is not muted by [TickerMode]: the owner must [stop] it when its
/// TickerMode turns off.
class PacedTicker {
  PacedTicker(TickerProvider vsync, this.onTick, {required this.interval}) {
    if (!UiUtils.isDesktop) _ticker = vsync.createTicker(onTick);
  }

  /// Time since [start], as for a [Ticker].
  final void Function(Duration elapsed) onTick;
  final Duration interval;

  Ticker? _ticker;
  Timer? _timer;

  bool get isActive => _ticker?.isActive ?? _timer != null;

  void start() {
    final ticker = _ticker;
    if (ticker != null) {
      ticker.start();
      return;
    }
    _timer ??= Timer.periodic(interval, (timer) {
      // A hidden window draws nothing, so there is nothing to move.
      if (SchedulerBinding.instance.framesEnabled) {
        onTick(interval * timer.tick);
      }
    });
  }

  void stop() {
    _ticker?.stop();
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    stop();
    _ticker?.dispose();
  }
}

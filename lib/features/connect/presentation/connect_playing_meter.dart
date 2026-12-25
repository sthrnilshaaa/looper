import 'package:flutter/material.dart';
import 'package:looper_player/core/motion/pause_when_offscreen.dart';
import 'package:looper_player/core/utils/motion.dart';

/// `connect_in_use.svg` as a level meter that bounces while [playing] and
/// holds still on pause. It rests on the icon as drawn.
///
/// Painted here because flutter_svg does not run SVG animations.
class ConnectPlayingMeter extends StatefulWidget {
  const ConnectPlayingMeter({super.key, required this.playing, this.size = 24});

  final bool playing;
  final double size;

  @override
  State<ConnectPlayingMeter> createState() => _ConnectPlayingMeterState();
}

class _ConnectPlayingMeterState extends State<ConnectPlayingMeter>
    with SingleTickerProviderStateMixin {
  static const _loop = Duration(milliseconds: 1800);
  late final _controller = AnimationController(vsync: this, duration: _loop);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ConnectPlayingMeter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playing != widget.playing) _sync();
  }

  void _sync() {
    if (Motion.reducedOf(context)) {
      _controller.value = 0;
    } else if (widget.playing) {
      if (!_controller.isAnimating || _settling) _controller.repeat();
      _settling = false;
    } else if (_controller.isAnimating && !_settling) {
      // Finish the step under way, so no block stops half faded.
      _settling = true;
      const beats = _MeterPainter.beats;
      final end = (_controller.value * beats).ceil() / beats;
      _controller.animateTo(end, duration: _loop * (end - _controller.value));
    }
  }

  /// Paused, and on the way to the end of the current step.
  bool _settling = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PauseWhenOffscreen(
    child: CustomPaint(
      size: Size.square(widget.size),
      painter: _MeterPainter(_controller),
    ),
  );
}

class _MeterPainter extends CustomPainter {
  _MeterPainter(this.time) : super(repaint: time);

  final Animation<double> time;

  static const beats = 8;

  /// Blocks lit in each column on each beat; beat 0 is the icon as drawn.
  static const _levels = [
    [1, 2, 3, 2, 1, 2, 3, 2],
    [3, 2, 1, 2, 4, 3, 2, 4],
    [2, 4, 3, 1, 2, 4, 3, 1],
    [4, 3, 2, 3, 4, 2, 1, 3],
  ];

  // The icon's paths in its 24 x 24 box, its 1.5 stroke included.
  static const _columns = [
    (2.25, 5.588),
    (6.845, 10.642),
    (11.899, 15.696),
    (16.953, 20.75),
  ];
  static const _rows = [16.295, 13.114, 9.932, 6.75];
  static const _blockHeight = 1.955;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final at = time.value * beats;
    final beat = at.floor();
    // Hold the step, then fade into the next one.
    final fade = ((at - beat - 0.45) / 0.55).clamp(0.0, 1.0);
    final paint = Paint();
    for (final (column, (left, right)) in _columns.indexed) {
      final from = _levels[column][beat % beats];
      final to = _levels[column][(beat + 1) % beats];
      for (final (row, top) in _rows.indexed) {
        final opacity = (row < from ? 1 - fade : 0) + (row < to ? fade : 0);
        if (opacity <= 0) continue;
        paint.color = Colors.white.withValues(alpha: opacity.toDouble());
        canvas.drawRRect(
          RRect.fromLTRBR(
            left,
            top,
            right,
            top + _blockHeight,
            const Radius.circular(0.75),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_MeterPainter oldDelegate) => oldDelegate.time != time;
}

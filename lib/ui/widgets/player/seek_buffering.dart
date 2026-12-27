import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/motion/pause_when_offscreen.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';

/// Enables buffering feedback for the seek tracks in the live Now Playing view.
class SeekBufferingScope extends InheritedWidget {
  const SeekBufferingScope({super.key, required super.child});

  static bool isEnabled(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SeekBufferingScope>() != null;

  @override
  bool updateShouldNotify(SeekBufferingScope oldWidget) => false;
}

class SeekBuffering extends StatelessWidget {
  const SeekBuffering({super.key, required this.builder}) : child = null;

  const SeekBuffering.mask({super.key, required this.child}) : builder = null;

  final Widget Function(SeekBufferingEffect?)? builder;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (!SeekBufferingScope.isEnabled(context)) return child ?? builder!(null);
    return PauseWhenOffscreen(
      child: _SeekBufferingAnimation(builder: builder, child: child),
    );
  }
}

class _SeekBufferingAnimation extends ConsumerStatefulWidget {
  const _SeekBufferingAnimation({this.builder, this.child});

  final Widget Function(SeekBufferingEffect?)? builder;
  final Widget? child;

  @override
  ConsumerState<_SeekBufferingAnimation> createState() =>
      _SeekBufferingAnimationState();
}

class _SeekBufferingAnimationState
    extends ConsumerState<_SeekBufferingAnimation>
    with SingleTickerProviderStateMixin {
  static const _delay = Duration(milliseconds: 150);
  static const _fade = Duration(milliseconds: 200);
  static const _period = Duration(milliseconds: 1250);

  late final _clock = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );
  late final _effect = SeekBufferingEffect._(this);
  Timer? _delayTimer;
  bool _shown = false;
  bool _reduced = false;
  double _startOpacity = 0;
  double _stoppedPhase = 0;

  double get _phase => _shown ? _clock.value : _stoppedPhase;

  double get _opacity {
    if (!_shown) return _startOpacity * (1 - _clock.value);
    final progress = _reduced
        ? _clock.value
        : ((_clock.lastElapsedDuration?.inMicroseconds ?? 0) /
                  _fade.inMicroseconds)
              .clamp(0.0, 1.0);
    return _startOpacity + (1 - _startOpacity) * progress;
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      playbackProvider.select((p) => p.isBuffering),
      (_, buffering) => _onBuffering(buffering),
      fireImmediately: true,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = Motion.reducedOf(context);
    if (reduced == _reduced) return;
    _startOpacity = _opacity;
    _reduced = reduced;
    if (_shown) _start();
  }

  void _onBuffering(bool buffering) {
    _delayTimer?.cancel();
    if (buffering) {
      _delayTimer = Timer(_delay, () {
        _startOpacity = _opacity;
        _shown = true;
        _start();
      });
    } else if (_shown) {
      final opacity = _opacity;
      _stoppedPhase = _phase;
      _shown = false;
      _startOpacity = opacity;
      _clock.value = 0;
      _clock.animateTo(1, duration: _fade);
    }
  }

  void _start() {
    _clock.value = 0;
    if (_reduced) {
      _clock.animateTo(1, duration: _fade);
    } else {
      _clock.repeat(period: _period);
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    if (child == null) return widget.builder!(_effect);
    return AnimatedBuilder(
      animation: _clock,
      child: child,
      builder: (context, child) {
        return _SeekShaderMask(
          opacity: _opacity,
          shaderCallback: (rect) => _effect.linearShader(rect),
          child: child!,
        );
      },
    );
  }
}

// Keep the track mounted through the fade and skip the shader layer when idle.
class _SeekShaderMask extends ShaderMask {
  const _SeekShaderMask({
    required this.opacity,
    required super.shaderCallback,
    required super.child,
  }) : super(blendMode: BlendMode.srcATop);

  final double opacity;

  @override
  RenderShaderMask createRenderObject(BuildContext context) =>
      _RenderSeekShaderMask(shaderCallback, opacity);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderSeekShaderMask renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject.opacity = opacity;
  }
}

class _RenderSeekShaderMask extends RenderShaderMask {
  _RenderSeekShaderMask(ShaderCallback shaderCallback, this.opacity)
    : super(shaderCallback: shaderCallback, blendMode: BlendMode.srcATop);

  double opacity;
  final _contrastLayer = LayerHandle<ColorFilterLayer>();

  @override
  void dispose() {
    _contrastLayer.layer = null;
    super.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (opacity > 0) {
      // Very faint tracks (Studio uses 5% white) need more coverage for the
      // highlight to read. Scaling alpha keeps the gaps fully transparent.
      final alpha = 1 + 3 * opacity;
      _contrastLayer.layer = context.pushColorFilter(
        offset,
        ColorFilter.matrix(<double>[
          1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
          0,
          0,
          0,
          0,
          alpha,
          0,
        ]),
        super.paint,
        oldLayer: _contrastLayer.layer,
      );
    } else {
      _contrastLayer.layer = null;
      layer = null;
      if (child case final track?) context.paintChild(track, offset);
    }
  }
}

/// Paints a highlight using the track's own pixels as its mask.
class SeekBufferingEffect {
  SeekBufferingEffect._(this._state);

  final _SeekBufferingAnimationState _state;

  Listenable get repaint => _state._clock;

  // Let the full highlight enter and leave before the next pass.
  double get _center => ui.lerpDouble(-0.22, 1.22, _state._phase)!;
  double get _left => _state._reduced ? 0 : _center - 0.22;
  double get _right => _state._reduced ? 1 : _center + 0.22;

  List<Color> get _colors {
    final alpha = _state._opacity;
    // Dark shoulders keep the white peak legible on pale tracks and surfaces.
    return [
      Colors.transparent,
      Colors.black.withValues(alpha: 0.48 * alpha),
      Colors.white.withValues(alpha: (_state._reduced ? 0.32 : 0.88) * alpha),
      Colors.black.withValues(alpha: 0.48 * alpha),
      Colors.transparent,
    ];
  }

  static const _stops = [0.0, 0.21, 0.5, 0.79, 1.0];

  Shader linearShader(Rect rect, {bool reverse = false}) {
    final start = reverse ? rect.right : rect.left;
    final width = reverse ? -rect.width : rect.width;
    return ui.Gradient.linear(
      Offset(start + width * _left, rect.top),
      Offset(start + width * _right, rect.top),
      _colors,
      _stops,
    );
  }

  void paintLinear(
    Canvas canvas,
    Rect rect,
    VoidCallback drawTrack, {
    bool reverse = false,
  }) => _paint(canvas, drawTrack, () => linearShader(rect, reverse: reverse));

  void paintArc(
    Canvas canvas,
    Rect ellipse,
    double start,
    double sweep,
    VoidCallback drawTrack,
  ) => _paint(canvas, drawTrack, () {
    // Place the angular gradient in the same elliptical space as the arc.
    final transform = Matrix4.identity()
      ..translateByDouble(ellipse.center.dx, ellipse.center.dy, 0, 1)
      ..scaleByDouble(ellipse.width / 2, ellipse.height / 2, 1, 1)
      ..rotateZ(start + (sweep < 0 ? _right : _left) * sweep);
    return ui.Gradient.sweep(
      Offset.zero,
      _colors,
      _stops,
      TileMode.clamp,
      0,
      math.min(2 * math.pi, (_right - _left) * sweep.abs()),
      transform.storage,
    );
  });

  void _paint(Canvas canvas, VoidCallback drawTrack, Shader Function() shader) {
    drawTrack();
    if (_state._opacity <= 0) return;
    canvas.saveLayer(null, Paint());
    drawTrack();
    canvas.drawPaint(
      Paint()
        ..shader = shader()
        ..blendMode = BlendMode.srcIn,
    );
    canvas.restore();
  }
}

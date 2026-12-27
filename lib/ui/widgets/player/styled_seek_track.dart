import 'package:looper_player/core/motion/paced_ticker.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/playback/data/song_shape.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/domain/progress_bar_style.dart';
import 'package:looper_player/ui/widgets/player/seek_buffering.dart';
import 'package:looper_player/ui/widgets/player/seek/seek_art.dart';
import 'package:looper_player/ui/widgets/player/seek/song_ground.dart';
import 'package:looper_player/ui/widgets/player/seek/song_pulse.dart';

/// The curve a seek bar follows around round artwork (Arc, Disc): from
/// [startDeg] (the song's start) to [endDeg], clockwise from +x.
@immutable
class SeekArc {
  final Offset center;
  final double rx, ry, startDeg, endDeg;

  const SeekArc({
    required this.center,
    required this.rx,
    required this.ry,
    required this.startDeg,
    required this.endDeg,
  });

  double get _sweep => (startDeg - endDeg) * math.pi / 180;

  double get length => (rx + ry) / 2 * _sweep;

  /// The point at [f] along the curve, [out] further from its middle.
  Offset at(double f, double out) {
    final double a = startDeg * math.pi / 180 - f * _sweep;
    return center + Offset(math.cos(a) * (rx + out), math.sin(a) * (ry + out));
  }

  bool near(Offset p) {
    final double dx = (p.dx - center.dx) / rx, dy = (p.dy - center.dy) / ry;
    final double deg = math.atan2(dy, dx) * 180 / math.pi;
    return (math.sqrt(dx * dx + dy * dy) - 1).abs() < 0.18 &&
        deg > endDeg - 8 &&
        deg < startDeg + 8;
  }
}

/// The seek bar in every [ProgressBarDesign] but the classic one, on all Now
/// Playing layouts, the lyrics screen and the settings preview
/// ([ProgressBarStyle.hasCustomDesign]).
///
/// It follows the song: beats come from what's being heard ([SongPulse]),
/// its shape from the song file, or from listening when it's streamed
/// ([SongGround]).
class StyledSeekTrack extends ConsumerStatefulWidget {
  final ProgressBarDesign design;
  final double fraction;
  final double? bufferFraction;
  final bool isPlaying;
  final Color activeColor;
  final double inactiveOpacity;
  final double height;
  final double scale;
  final ValueChanged<double>? onTapSeek;
  final ValueChanged<double>? onScrubStart;
  final ValueChanged<double>? onScrubUpdate;
  final VoidCallback? onScrubEnd;

  /// Follow a made-up song instead of the player (the settings preview).
  final bool demo;

  /// Bends the bar along a curve. The gestures are then the parent's, which
  /// says with [dragging] when the bar is being dragged.
  final SeekArc? arc;
  final bool dragging;

  /// Full style & effect toggles from settings.
  final ProgressBarStyle? style;

  const StyledSeekTrack({
    super.key,
    required this.design,
    required this.fraction,
    this.bufferFraction,
    required this.isPlaying,
    required this.activeColor,
    this.inactiveOpacity = ProgressBarStyle.defaultInactiveOpacity,
    this.height = 36,
    this.scale = 1.0,
    required ValueChanged<double> this.onTapSeek,
    required ValueChanged<double> this.onScrubStart,
    required ValueChanged<double> this.onScrubUpdate,
    required VoidCallback this.onScrubEnd,
    this.demo = false,
    this.style,
  }) : arc = null,
       dragging = false;

  const StyledSeekTrack.curved({
    super.key,
    required this.design,
    required this.fraction,
    required this.isPlaying,
    required this.activeColor,
    this.inactiveOpacity = ProgressBarStyle.defaultInactiveOpacity,
    this.scale = 1.0,
    required SeekArc this.arc,
    required this.dragging,
    this.style,
  }) : height = 32,
       bufferFraction = null,
       demo = false,
       onTapSeek = null,
       onScrubStart = null,
       onScrubUpdate = null,
       onScrubEnd = null;

  @override
  ConsumerState<StyledSeekTrack> createState() => _StyledSeekTrackState();
}

class _StyledSeekTrackState extends ConsumerState<StyledSeekTrack>
    with SingleTickerProviderStateMixin {
  // 60 fps, also on faster screens.
  static const double _frameTime = 0.015;

  late final PacedTicker _ticker = PacedTicker(
    this,
    _onTick,
    interval: const Duration(milliseconds: 16),
  );
  bool _tickerModeOn = true;
  late final SongPulse _pulse = SongPulse(demo: widget.demo);
  late final SeekMoment _m = SeekMoment(
    widget.demo ? (SongGround()..shape = SongShape.demo()) : SongGround(),
  )..f = widget.fraction.clamp(0.0, 1.0);
  final ValueNotifier<int> _repaint = ValueNotifier(0);
  SeekArt? _art;
  String? _path;
  Duration? _last;
  double _waiting = 0;
  bool _touching = false;

  // Seconds since anything last moved the bar; it comes to rest after.
  static const double _rest = 4;
  double _idle = _rest;

  double _phase = 0; // of the old waves

  // Bowed string: how far it's bent, and how hard the beat plucked it.
  double _bowBend = 0;
  double _bowVelocity = 0;
  double _pluck = 0;

  /// The designs whose look comes from the song's shape.
  static bool _usesShape(ProgressBarDesign d) => switch (d) {
    ProgressBarDesign.waveform ||
    ProgressBarDesign.rhythmWave ||
    ProgressBarDesign.marble ||
    ProgressBarDesign.constellation ||
    ProgressBarDesign.chapters ||
    ProgressBarDesign.skyline ||
    ProgressBarDesign.meadow => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    _newArt();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerModeOn = TickerMode.valuesOf(context).enabled;
    _syncTicker();
  }

  void _newArt() {
    final SeekArt? art = _art = SeekArt.of(widget.design);
    _bowBend = _bowVelocity = _pluck = 0;
    // Appear as the bar looks by now, not growing out of nothing.
    _m
      ..speed = 0
      ..hit = 0;
    for (int i = 0; i < 6; i++) {
      art?.step(0.4, _m);
    }
  }

  @override
  void didUpdateWidget(covariant StyledSeekTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.design != widget.design) _newArt();
    if (oldWidget.fraction != widget.fraction ||
        oldWidget.isPlaying != widget.isPlaying ||
        oldWidget.dragging != widget.dragging ||
        oldWidget.design != widget.design) {
      _idle = 0;
    }
  }

  bool get _dragging => _touching || widget.dragging;

  void _wake() {
    _idle = 0;
    _syncTicker();
  }

  void _syncTicker() {
    final bool run =
        _tickerModeOn &&
        !_m.still &&
        (widget.isPlaying || _dragging || _idle < _rest || _m.ground.settling);
    if (run && !_ticker.isActive) {
      _last = null;
      _waiting = 0;
      _ticker.start();
    } else if (!run && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final Duration? last = _last;
    _last = elapsed;
    if (last == null) return;
    _waiting += ((elapsed - last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    if (_waiting < _frameTime) return;
    final double dt = math.min(_waiting, 0.05);
    _waiting = 0;
    _advance(dt);
    _repaint.value++;
    if (!widget.isPlaying && !_dragging) {
      _idle += dt;
      if (_idle >= _rest) _syncTicker();
    }
  }

  void _advance(double dt) {
    final SeekMoment m = _m;
    final double goal = widget.fraction.clamp(0.0, 1.0);
    final double off = (goal - m.f).abs();
    // The player's reports are steps of up to a second; more is a seek.
    final bool moved = _dragging || off > math.max(0.002, 1.5 / m.length);
    final double before = m.f;
    if (off < 0.0001) {
      m.f = goal;
    } else {
      m.f +=
          (goal - m.f) *
          _ease(
            dt,
            _dragging
                ? 0.03
                : moved
                ? 0.11
                : 0.25,
          );
    }
    m.speed += ((moved ? (m.f - before) / dt : 0) - m.speed) * _ease(dt, 0.04);

    _pulse.advance(dt, playing: widget.isPlaying);
    m
      ..playing = widget.isPlaying
      ..dragging = _dragging
      ..hit = _pulse.hit
      ..beat = _pulse.levels.beat
      ..bass = _pulse.levels.bass
      ..alive = m.alive + ((m.playing ? 1 : 0) - m.alive) * _ease(dt, 0.5)
      ..time = m.time + dt * m.alive;
    if (m.playing && !moved && !widget.demo) {
      final double dyn = 0.5 * _pulse.levels.energy + 0.5 * _pulse.levels.loud;
      m.ground.hear(m.f, dyn.clamp(0.0, 1.0));
      if (_pulse.newPart) m.ground.cut(m.f);
    }
    m.ground.advance(dt);
    _art?.step(dt, m);
    if (m.ambOn && (m.playing || m.style.freezeWhenPaused)) {
      _phase +=
          dt *
          4.2 *
          m.speedScale *
          (m.style.freezeWhenPaused ? math.max(m.alive, 0.65) : m.alive);
    }
    if (widget.design == ProgressBarDesign.bowedString) _stepBow(dt);
  }

  void _stepBow(double dt) {
    if (!_m.fxOn) {
      _bowBend = _bowVelocity = _pluck = 0;
      return;
    }
    final double hdt = dt * _m.stepSpeed;
    if (_m.hit > 0 && _m.beatOn) _pluck = math.max(_pluck, _m.hit);
    _pluck *= 1 - _ease(hdt, 0.22);
    if (_touching && _m.dragOn) return;
    // Damped harmonic spring back to center.
    final double steps = hdt * 60;
    _bowVelocity =
        (_bowVelocity - 0.24 * _bowBend * steps) * math.pow(0.78, steps);
    _bowBend += _bowVelocity * steps;
    if (_bowBend.abs() < 0.05 && _bowVelocity.abs() < 0.05) {
      _bowBend = _bowVelocity = 0;
    }
  }

  static double _ease(double dt, double tau) => 1 - math.exp(-dt / tau);

  @override
  void dispose() {
    _ticker.dispose();
    _pulse.dispose();
    _repaint.dispose();
    super.dispose();
  }

  double _fractionAt(Offset localPos, double width) {
    if (width <= 0) return 0.0;
    return (localPos.dx / width).clamp(0.0, 1.0);
  }

  void _updateBowFromPointer(Offset localPos, double height) {
    if (widget.design != ProgressBarDesign.bowedString) return;
    final midY = height / 2;
    final maxBend = (height * 0.42).clamp(10.0, 18.0);
    _bowBend = (localPos.dy - midY).clamp(-maxBend, maxBend);
    _bowVelocity = 0.0;
  }

  void _handlePanStart(DragStartDetails d, BoxConstraints box) {
    _touching = true;
    _updateBowFromPointer(d.localPosition, box.maxHeight);
    widget.onScrubStart!(_fractionAt(d.localPosition, box.maxWidth));
    _wake();
  }

  void _handlePanUpdate(DragUpdateDetails d, BoxConstraints box) {
    _updateBowFromPointer(d.localPosition, box.maxHeight);
    widget.onScrubUpdate!(_fractionAt(d.localPosition, box.maxWidth));
  }

  void _handlePanEnd() {
    _touching = false;
    widget.onScrubEnd!();
    _wake();
  }

  /// Points the bar at the song that plays, and at the player to hear.
  void _followSong() {
    final Duration length = ref.read(playbackProvider).duration;
    if (length > Duration.zero) _m.length = length.inMilliseconds / 1000;
    final String? path = ref.watch(
      playbackProvider.select((p) => p.currentSong?.path),
    );
    if (path != _path) {
      _path = path;
      _m.ground = path == null ? SongGround() : SongGround.of(path);
      _pulse.reset();
      _idle = 0;
    }
    if (path != null && canAnalyzeSongPath(path) && _usesShape(widget.design)) {
      _m.ground.shape = ref.watch(songShapeProvider(path)).value;
    }
    final bool listen =
        widget.isPlaying && !_m.still && TickerMode.valuesOf(context).enabled;
    _pulse.listen(listen ? playerOf(ref) : null);
  }

  @override
  Widget build(BuildContext context) {
    final ProgressBarStyle resolved =
        widget.style ??
        ProgressBarStyle.defaults.copyWith(
          design: widget.design,
          inactiveOpacity: widget.inactiveOpacity,
        );
    _m
      ..style = resolved
      ..still = Motion.reducedOf(context) || !resolved.effectsOn
      ..color = widget.activeColor
      ..dim = (resolved.inactiveOpacity * 1.13).clamp(0.08, 0.5);
    if (!widget.demo) _followSong();
    _syncTicker();
    if (_m.still) {
      _m
        ..f = widget.fraction.clamp(0.0, 1.0)
        ..speed = 0
        ..hit = 0
        ..beat = 0
        ..bass = 0
        ..alive = 0;
      _m.ground.advance(1);
      for (int i = 0; i < 6; i++) {
        _art?.step(0.4, _m);
      }
    }

    final SeekArc? arc = widget.arc;
    if (arc != null) {
      return SeekBuffering(
        builder: (effect) => RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _CurvedSeekPainter(
              _StyledSeekPainter(this, buffering: effect),
              arc,
              MediaQuery.devicePixelRatioOf(context),
              effect == null
                  ? _repaint
                  : Listenable.merge([_repaint, effect.repaint]),
            ),
          ),
        ),
      );
    }
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, box) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) {
              widget.onTapSeek!(_fractionAt(d.localPosition, box.maxWidth));
              _wake();
            },
            onPanStart: (d) => _handlePanStart(d, box),
            onPanUpdate: (d) => _handlePanUpdate(d, box),
            onPanEnd: (_) => _handlePanEnd(),
            onPanCancel: () {
              if (_touching) _handlePanEnd();
            },
            child: SeekBuffering(
              builder: (effect) => RepaintBoundary(
                child: CustomPaint(
                  size: Size(box.maxWidth, box.maxHeight),
                  painter: _StyledSeekPainter(
                    this,
                    buffering: effect,
                    repaint: effect == null
                        ? _repaint
                        : Listenable.merge([_repaint, effect.repaint]),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Draws the straight bar once per frame into a picture and lays that along
/// a curve, so every design works around round artwork.
class _CurvedSeekPainter extends CustomPainter {
  final _StyledSeekPainter bar;
  final SeekArc arc;
  final double pixels;

  _CurvedSeekPainter(this.bar, this.arc, this.pixels, Listenable repaint)
    : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final double s = bar.scale, w = arc.length;
    if (w <= 0) return;
    // The room the designs paint in, above and below the middle.
    final double above = 26 * s, below = 17 * s, side = 4 * s;
    final Size room = Size(w + side * 2, above + below);
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas flat = Canvas(recorder)
      ..scale(pixels)
      ..translate(side, above - 16 * s);
    bar.paint(flat, Size(w, 32 * s));
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      (room.width * pixels).ceil(),
      (room.height * pixels).ceil(),
    );
    picture.dispose();
    const int pieces = 48;
    final List<Offset> points = [], source = [];
    for (int i = 0; i <= pieces; i++) {
      final double x = room.width * i / pieces, f = (x - side) / w;
      points
        ..add(arc.at(f, -above))
        ..add(arc.at(f, below));
      source
        ..add(Offset(x * pixels, 0))
        ..add(Offset(x * pixels, room.height * pixels));
    }
    final ui.Vertices mesh = ui.Vertices(
      ui.VertexMode.triangleStrip,
      points,
      textureCoordinates: source,
    );
    final ui.ImageShader shader = ui.ImageShader(
      image,
      TileMode.decal,
      TileMode.decal,
      Matrix4.identity().storage,
      filterQuality: FilterQuality.medium,
    );
    canvas.drawVertices(mesh, BlendMode.srcOver, Paint()..shader = shader);
    shader.dispose();
    mesh.dispose();
    image.dispose();
  }

  @override
  bool? hitTest(Offset position) => arc.near(position);

  @override
  bool shouldRepaint(covariant _CurvedSeekPainter old) => true;
}

class _StyledSeekPainter extends CustomPainter {
  final _StyledSeekTrackState _state;

  final SeekBufferingEffect? buffering;

  _StyledSeekPainter(this._state, {this.buffering, super.repaint});

  SeekMoment get _m => _state._m;
  ProgressBarDesign get design => _state.widget.design;
  double get fraction => _m.f;
  double? get bufferFraction => _state.widget.bufferFraction;
  bool get isDragging => _state._dragging;
  double get phase => _m.still ? 0 : _state._phase;
  double get bowBend => _state._bowBend;
  Color get activeColor => _state.widget.activeColor;
  double get scale => _state.widget.scale;

  double get _opacity => _state.widget.inactiveOpacity;
  Color get inactiveColor =>
      Colors.white.withValues(alpha: _opacity.clamp(0.08, 0.4));
  Color get bufferColor =>
      Colors.white.withValues(alpha: (_opacity * 1.9).clamp(0.15, 0.45));

  /// The beat running out from the head: how much of it is [away] dp off.
  double _ripple(double away) =>
      _m.beatOn ? _m.beat * _m.amp * math.exp(-away / (26 * scale)) : 0;

  void _drawThumbOverride(Canvas canvas, double x, double y) {
    final ProgressThumbStyle t = _m.style.thumbStyle;
    if (t == ProgressThumbStyle.native || t == ProgressThumbStyle.none) return;
    final double h =
        _m.style.thumbHeight *
        (_m.dragging && _m.style.growThumbOnDrag ? 1.28 : 1) *
        scale;
    final paint = Paint()..color = Colors.white;
    if (t == ProgressThumbStyle.pill) {
      final double w = _m.style.thumbWidth * scale;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          Radius.circular(math.min(w, h) / 2),
        ),
        paint,
      );
    } else {
      canvas.drawCircle(Offset(x, y), h / 2, paint);
    }
  }

  static const List<int> _morseWeights = [
    1,
    3,
    1,
    1,
    2,
    1,
    4,
    1,
    2,
    1,
    1,
    3,
    2,
    1,
    1,
    4,
    1,
    2,
    1,
    3,
    1,
    1,
    2,
    1,
  ];

  static double _waveformHeight(int i, int count) {
    final env = math.sin((i / count) * math.pi) * 0.45 + 0.55;
    final wave = (math.sin(i * 0.68) * math.cos(i * 0.27)).abs();
    return ((0.18 + wave * 0.82) * env).clamp(0.15, 1.0);
  }

  static double _songRhythmEnvelope(double tNorm) {
    final section =
        0.35 +
        0.35 * math.sin(tNorm * math.pi) +
        0.25 * math.sin(tNorm * math.pi * 3.1 - 0.6) +
        0.20 * math.cos(tNorm * math.pi * 7.2);
    final beat = 0.65 + 0.35 * math.sin(tNorm * math.pi * 18).abs();
    return (section * beat).clamp(0.22, 1.15);
  }

  double _envelopeAt(double u) {
    final double pattern = _songRhythmEnvelope(u);
    return pattern +
        (0.25 + 0.85 * _m.ground.soft(u) - pattern) * _m.ground.known(u);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (buffering case final effect?) {
      effect.paintLinear(
        canvas,
        Offset.zero & size,
        () => _paintTrack(canvas, size),
      );
    } else {
      _paintTrack(canvas, size);
    }
  }

  void _paintTrack(Canvas canvas, Size size) {
    final SeekArt? art = _state._art;
    if (art != null) {
      canvas.save();
      canvas.translate(0, size.height / 2);
      canvas.scale(scale);
      art.paint(canvas, size.width / scale, _m);
      canvas.restore();
      return;
    }
    switch (design) {
      case ProgressBarDesign.waveform:
        _paintWaveform(canvas, size);
      case ProgressBarDesign.rhythmWave:
        _paintRhythmWave(canvas, size);
      case ProgressBarDesign.scallop:
        _paintScallop(canvas, size);
      case ProgressBarDesign.morse:
        _paintMorse(canvas, size);
      case ProgressBarDesign.stretchPill:
        _paintStretchPill(canvas, size);
      case ProgressBarDesign.bowedString:
        _paintBowedString(canvas, size);
      default:
        break;
    }
  }

  void _paintWaveform(Canvas canvas, Size size) {
    const int barCount = 54;
    final double gap = 2.5 * scale;
    final double barW = math.max(
      1.5,
      ((size.width - gap * (barCount - 1)) / barCount) *
          _m.stroke.clamp(0.65, 1.3),
    );
    final double step = (size.width - barW) / (barCount - 1);
    final double maxH = (size.height * 0.82 * _m.amp).clamp(
      12.0 * scale,
      36.0 * scale,
    );
    final double midY = size.height / 2;
    final int activeIdx = (fraction * barCount).floor().clamp(0, barCount - 1);
    final int? bufIdx = bufferFraction != null
        ? (bufferFraction! * barCount).floor()
        : null;
    final bool nativeHead = _m.style.thumbStyle == ProgressThumbStyle.native;

    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < barCount; i++) {
      // The song's own loudness, once it's known.
      final double u = (i + 0.5) / barCount;
      final double pattern = _waveformHeight(i, barCount);
      final double known = _m.style.waveFromStart
          ? math.max(_m.ground.known(u), 0.9)
          : _m.ground.known(u);
      final double normH =
          pattern + (0.15 + 0.85 * _m.ground.at(u) - pattern) * known;
      final bool isHead = i == activeIdx;
      final double h = math.max(
        4.0 * scale,
        normH *
            maxH *
            (isHead && nativeHead ? 1.12 : 1.0) *
            (1 + 0.4 * _ripple((i - activeIdx).abs() * step)),
      );
      final double x = i * step;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + barW / 2, midY),
          width: barW,
          height: h,
        ),
        Radius.circular(barW / 2),
      );

      if (isHead && nativeHead) {
        paint.color = Colors.white;
      } else if (i < activeIdx) {
        paint.color = activeColor;
      } else if (bufIdx != null && i <= bufIdx) {
        paint.color = bufferColor;
      } else {
        paint.color = inactiveColor;
      }
      canvas.drawRRect(rect, paint);
    }
    _drawThumbOverride(canvas, fraction * size.width, midY);
  }

  void _paintRhythmWave(Canvas canvas, Size size) {
    final double midY = size.height / 2;
    final double pad = 6.0 * scale;
    final double usable = math.max(1.0, size.width - pad * 2);
    final double headX = pad + usable * fraction;
    final double beat = _m.beatOn ? _m.beat : 0;
    final double motionGain = _m.fxOn
        ? (_m.style.freezeWhenPaused
                  ? math.max(_m.alive, 0.82)
                  : 0.25 + 0.75 * _m.alive) *
              (1 + 0.45 * beat)
        : 0;

    // Inactive straight track
    canvas.drawLine(
      Offset(headX, midY),
      Offset(size.width - pad, midY),
      Paint()
        ..color = inactiveColor
        ..strokeWidth = (3.0 * _m.stroke).clamp(1.8, 7.0) * scale
        ..strokeCap = StrokeCap.round,
    );

    // Smooth continuous wave across full played portion, reversed direction (+ phase)
    final path = Path();
    const double step = 2.0;
    for (double x = pad; x <= headX; x += step) {
      final double tNorm = ((x - pad) / usable).clamp(0.0, 1.0);
      final double startFade = _m.style.waveFromStart
          ? 1.0
          : math.sin(
              ((x - pad) / (16.0 * scale)).clamp(0.0, 1.0) * (math.pi / 2),
            );
      final double endFade = math.sin(
        ((headX - x) / (14.0 * scale)).clamp(0.0, 1.0) * (math.pi / 2),
      );
      final double env = _envelopeAt(tNorm) * startFade * endFade * motionGain;
      final double y =
          midY +
          math.sin(tNorm * 38.0 * _m.freq + phase) *
              (8.0 * _m.amp * scale * env);
      if (x == pad) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.lineTo(headX, midY);

    canvas.drawPath(
      path,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (3.5 * _m.stroke).clamp(2.0, 8.0) * scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (_m.style.thumbStyle == ProgressThumbStyle.native) {
      // Playhead dot
      final double grow = isDragging && _m.style.growThumbOnDrag ? 6.5 : 5.0;
      canvas.drawCircle(
        Offset(headX, midY),
        (grow + 1.6 * beat) *
            (_m.style.thumbHeight / 18).clamp(0.65, 1.35) *
            scale,
        Paint()..color = Colors.white,
      );
    } else {
      _drawThumbOverride(canvas, headX, midY);
    }
  }

  void _paintScallop(Canvas canvas, Size size) {
    final double midY = size.height / 2;
    final double pad = 6.0 * scale;
    final double usable = math.max(1.0, size.width - pad * 2);
    final double headX = pad + usable * fraction;
    final double beat = _m.beatOn ? _m.beat : 0;
    final double alive = _m.style.freezeWhenPaused
        ? math.max(_m.alive, 0.85)
        : _m.alive;
    final double amp = _m.fxOn
        ? (1.5 + 3.5 * alive) * (1 + 0.5 * beat) * _m.amp * scale
        : 0;

    canvas.drawLine(
      Offset(headX, midY),
      Offset(size.width - pad, midY),
      Paint()
        ..color = inactiveColor
        ..strokeWidth = (3.8 * _m.stroke).clamp(2.0, 8.0) * scale
        ..strokeCap = StrokeCap.round,
    );

    for (final sign in const [1.0, -1.0]) {
      final path = Path();
      for (double x = pad; x <= headX; x += 2.0) {
        final double y =
            midY +
            sign * math.sin((x - pad) * (0.16 * _m.freq / scale) + phase) * amp;
        if (x == pad) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = sign > 0 ? activeColor : activeColor.withValues(alpha: 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (2.8 * _m.stroke).clamp(1.6, 6.5) * scale
          ..strokeCap = StrokeCap.round,
      );
    }

    if (_m.style.thumbStyle == ProgressThumbStyle.native) {
      // Rotating M3 diamond thumb
      final double grow = isDragging && _m.style.growThumbOnDrag ? 11.0 : 9.0;
      final double sz =
          (grow + 2.5 * beat) *
          (_m.style.thumbHeight / 18).clamp(0.65, 1.35) *
          scale;
      canvas.save();
      canvas.translate(headX, midY);
      canvas.rotate(math.pi / 4 + (isDragging ? 0.35 : 0.0) + 0.5 * beat);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: sz, height: sz),
          Radius.circular(2.5 * scale),
        ),
        Paint()..color = Colors.white,
      );
      canvas.restore();
    } else {
      _drawThumbOverride(canvas, headX, midY);
    }
  }

  void _paintMorse(Canvas canvas, Size size) {
    final double midY = size.height / 2;
    final double gap = math.max(2.0, _m.style.thumbGap) * scale;
    final int totalWeight = _morseWeights.fold(0, (a, b) => a + b);
    final double usable = math.max(
      1.0,
      size.width - gap * (_morseWeights.length - 1),
    );
    final double unitW = usable / totalWeight;
    final int activeIdx = (fraction * _morseWeights.length).floor().clamp(
      0,
      _morseWeights.length - 1,
    );
    final bool nativeHead = _m.style.thumbStyle == ProgressThumbStyle.native;

    final paint = Paint()..style = PaintingStyle.fill;
    double x = 0;
    for (int i = 0; i < _morseWeights.length; i++) {
      final double w = _morseWeights[i] * unitW;
      final bool isHead = i == activeIdx;
      final double baseH =
          (isHead && nativeHead ? 11.0 : 5.0) * _m.stroke.clamp(0.65, 1.6);
      final double h =
          (baseH + 6 * _ripple((x + w / 2 - fraction * size.width).abs())) *
          scale;
      paint.color = isHead && nativeHead
          ? Colors.white
          : (i < activeIdx ? activeColor : inactiveColor);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + w / 2, midY),
            width: math.max(2.0, w),
            height: h,
          ),
          Radius.circular(h / 2),
        ),
        paint,
      );
      x += w + gap;
    }
    _drawThumbOverride(canvas, fraction * size.width, midY);
  }

  void _paintStretchPill(Canvas canvas, Size size) {
    final double midY = size.height / 2;
    final double beat = _m.beatOn ? _m.beat * _m.amp : 0;
    final double pull = _m.dragOn
        ? math.min(16, _m.speed.abs() * 12 * _m.amp)
        : 0;
    final double pillW =
        ((isDragging && _m.style.growThumbOnDrag ? 26.0 : 18.0) +
            pull +
            7 * beat) *
        scale;
    final double pillH =
        ((isDragging && _m.style.growThumbOnDrag ? 11.0 : 9.0) -
            pull * 0.15 +
            2.5 * beat) *
        scale;
    final double swell = (1 + 0.45 * beat) * scale;
    final double sideGap = _m.style.thumbGap * scale;
    final double thumbSpan = switch (_m.style.thumbStyle) {
      ProgressThumbStyle.native => pillW,
      ProgressThumbStyle.pill => _m.style.thumbWidth * scale,
      ProgressThumbStyle.round => _m.style.thumbHeight * scale,
      ProgressThumbStyle.none => 0,
    };
    final double halfSpan = thumbSpan / 2 + sideGap;
    final double centerX = (fraction * size.width).clamp(
      halfSpan,
      math.max(halfSpan, size.width - halfSpan),
    );
    final double halfTrack = (_m.style.thickness * 0.5) * swell;

    final double leftEnd = centerX - halfSpan;
    if (leftEnd > 2.0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(0, midY - halfTrack, leftEnd, midY + halfTrack),
          Radius.circular(halfTrack),
        ),
        Paint()..color = activeColor,
      );
    }

    final double rightStart = centerX + halfSpan;
    if (rightStart < size.width - 2.0) {
      final double offHalf = (_m.style.thickness * 0.35) * scale;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(rightStart, midY - offHalf, size.width, midY + offHalf),
          Radius.circular(offHalf),
        ),
        Paint()..color = inactiveColor,
      );
    }

    if (_m.style.thumbStyle == ProgressThumbStyle.native) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centerX, midY),
            width: pillW,
            height: pillH,
          ),
          Radius.circular(pillH / 2),
        ),
        Paint()..color = Colors.white,
      );
    } else {
      _drawThumbOverride(canvas, centerX, midY);
    }
  }

  void _paintBowedString(Canvas canvas, Size size) {
    final double midY = size.height / 2;
    final double pad = 6.0 * scale;
    final double usable = math.max(1.0, size.width - pad * 2);
    final double headX = pad + usable * fraction;
    final double thumbY = midY + bowBend;
    final double beat = _m.beatOn ? _m.beat : 0;

    // A beat plucks the string: it rings on both sides of the head.
    final double ring = _m.beatOn
        ? _state._pluck *
              math.sin(_m.time * 48 * _m.stepSpeed) *
              4.5 *
              _m.amp *
              scale
        : 0;
    Path string(double from, double to, double fromY, double toY, int humps) {
      final path = Path()..moveTo(from, fromY);
      for (int i = 1; i <= 40; i++) {
        final double t = i / 40, u = 1 - t;
        path.lineTo(
          from + (to - from) * t,
          u * u * fromY +
              2 * u * t * (midY + bowBend * 0.35) +
              t * t * toY +
              ring *
                  math.sin(t * math.pi * humps) *
                  math.min(1, (to - from) / (60 * scale)),
        );
      }
      return path;
    }

    canvas.drawPath(
      string(headX, size.width - pad, thumbY, midY, 2),
      Paint()
        ..color = inactiveColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (3.8 * _m.stroke).clamp(2.0, 8.0) * scale
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      string(pad, headX, midY, thumbY, 3),
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = (4.2 * _m.stroke).clamp(2.0, 9.0) * scale
        ..strokeCap = StrokeCap.round,
    );

    if (_m.style.thumbStyle == ProgressThumbStyle.native) {
      final double grow = isDragging && _m.style.growThumbOnDrag ? 7.5 : 6.0;
      canvas.drawCircle(
        Offset(headX, thumbY),
        (grow + 1.5 * beat) *
            (_m.style.thumbHeight / 18).clamp(0.65, 1.35) *
            scale,
        Paint()..color = Colors.white,
      );
    } else {
      _drawThumbOverride(canvas, headX, thumbY);
    }
  }

  @override
  bool shouldRepaint(covariant _StyledSeekPainter old) => true;
}

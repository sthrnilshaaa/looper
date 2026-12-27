import 'package:looper_player/core/theme/app_fonts.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';

import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/features/settings/domain/progress_bar_style.dart';
import 'package:looper_player/ui/widgets/player/seek/song_pulse.dart';
import 'package:looper_player/ui/widgets/player/seek_buffering.dart';
import 'package:looper_player/ui/widgets/player/styled_seek_track.dart';

/// Overridden by the style picker's preview cards so [PlayerControlIcon]
/// reflects the previewed style rather than only the saved `playerStyle`.
final previewPlayerStyleProvider = Provider<String?>((_) => null);

/// An [Icon] that, on the M3 styles with "Styled control icons" on, draws
/// previous / play / pause / next with the other player styles' designed
/// icons instead. Any other icon or style renders as a plain [Icon].
class PlayerControlIcon extends ConsumerWidget {
  final IconData? icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  const PlayerControlIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  static const _dir = 'assets/icons/player_styles';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final previewStyle = ref.watch(previewPlayerStyleProvider);
    final on = ref.watch(
      settingsProvider.select(
        (s) =>
            s.m3StyledIcons && (previewStyle ?? s.playerStyle).startsWith('m3'),
      ),
    );
    final String? asset = !on
        ? null
        : icon == Icons.skip_next_rounded || icon == Icons.skip_previous_rounded
        ? 'next'
        : icon == Icons.play_arrow_rounded
        ? 'play'
        : icon == Icons.pause_rounded
        ? 'pause'
        : null;
    if (asset == null) {
      return Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
    }
    final double box = size ?? IconTheme.of(context).size ?? 24;
    final Widget svg = SvgPicture.asset(
      '$_dir/$asset.svg',
      // The designed glyphs are drawn smaller than Material's 24 grid.
      height: box * (asset == 'next' ? 0.62 : 0.7),
      colorFilter: ColorFilter.mode(
        color ?? IconTheme.of(context).color ?? Colors.white,
        BlendMode.srcIn,
      ),
      semanticsLabel: semanticLabel,
    );
    return SizedBox.square(
      dimension: box,
      child: Center(
        child: icon == Icons.skip_previous_rounded
            ? Transform.flip(flipX: true, child: svg)
            : svg,
      ),
    );
  }
}

/// Material 3 Expressive color roles matching the `.dc.html` spec.
class M3StylePalette {
  final Color glow;
  final Color surface;
  final Color container;
  final Color on;
  final Color primary;
  final Color onPrimary;

  const M3StylePalette({
    required this.glow,
    required this.surface,
    required this.container,
    required this.on,
    required this.primary,
    required this.onPrimary,
  });

  factory M3StylePalette.fromAccent(Color accent, {required bool useAccent}) {
    if (!useAccent) {
      return const M3StylePalette(
        glow: AppColors.white6,
        surface: Color(0xF20A0A0C),
        container: AppColors.white12,
        on: Colors.white,
        primary: Colors.white,
        onPrimary: AppColors.grey0A,
      );
    }
    final primary = Color.lerp(accent, Colors.white, 0.45)!;
    final onPrimary =
        ThemeData.estimateBrightnessForColor(primary) == Brightness.dark
        ? Colors.white
        : AppColors.grey11;
    return M3StylePalette(
      glow: accent.withValues(alpha: 0.28),
      surface: Color.lerp(
        accent,
        AppColors.grey08,
        0.92,
      )!.withValues(alpha: 0.95),
      container: accent.withValues(alpha: 0.20),
      on: Color.lerp(accent, Colors.white, 0.72)!,
      primary: primary,
      onPrimary: onPrimary,
    );
  }
}

/// Shapes from the `.dc.html` specs (`squircle`, `scallop`, `clover`, `burst`, `arch`).
enum ExpressiveArtShape { squircle, scallop, clover, burst, arch }

/// Deterministic per-song shape for the M3 Wavy / Clover / Burst styles.
/// Keyed by [songKey] (the path): unsaved online songs share one id.
ExpressiveArtShape expressiveShapeForSong(String songKey, int styleSeed) {
  const pool = [
    ExpressiveArtShape.clover,
    ExpressiveArtShape.scallop,
    ExpressiveArtShape.arch,
    ExpressiveArtShape.squircle,
    ExpressiveArtShape.burst,
  ];
  final int hash = (songKey.hashCode * 2654435761) ^ (styleSeed * 1597334677);
  return pool[hash.abs() % pool.length];
}

/// Clips artwork into the exact Material 3 Expressive shapes from the spec.
class ExpressiveShapeClipper extends CustomClipper<Path> {
  final ExpressiveArtShape shape;
  const ExpressiveShapeClipper(this.shape);

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;
    final maxR = math.min(cx, cy);

    if (shape == ExpressiveArtShape.squircle) {
      return Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w, h),
          Radius.circular(math.min(w, h) * 0.22),
        ),
      );
    }

    if (shape == ExpressiveArtShape.arch) {
      return Path()..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0, 0, w, h),
          topLeft: Radius.circular(maxR),
          topRight: Radius.circular(maxR),
          bottomLeft: Radius.circular(w * 0.12),
          bottomRight: Radius.circular(w * 0.12),
        ),
      );
    }

    final (int lobes, double base, double amp, double phase) = switch (shape) {
      ExpressiveArtShape.scallop => (12, 0.92, 0.06, 0.0),
      ExpressiveArtShape.clover => (4, 0.80, 0.18, math.pi / 4),
      ExpressiveArtShape.burst => (8, 0.89, 0.09, 0.0),
      ExpressiveArtShape.squircle ||
      ExpressiveArtShape.arch => (4, 1.0, 0.0, 0.0),
    };

    const steps = 144;
    final path = Path();
    for (int i = 0; i <= steps; i++) {
      final theta = (i / steps) * math.pi * 2;
      final r = maxR * (base + amp * math.cos(lobes * (theta + phase)));
      final x = cx + r * math.cos(theta);
      final y = cy + r * math.sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(ExpressiveShapeClipper old) => old.shape != shape;
}

/// 7-scallop bottom wave edge from `Scallop.dc.html`.
class ScallopEdgeClipper extends CustomClipper<Path> {
  const ScallopEdgeClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.92);
    const scallops = 7;
    for (int i = scallops - 1; i >= 0; i--) {
      final ctrlX = w * ((i + 0.5) / scallops);
      final endX = w * (i / scallops);
      p.quadraticBezierTo(ctrlX, h, endX, h * 0.92);
    }
    p.close();
    return p;
  }

  @override
  bool shouldReclip(ScallopEdgeClipper old) => false;
}

/// Outer clover spins clockwise while inner artwork counter-spins to stay upright.
class CounterSpinningCloverArt extends StatefulWidget {
  final bool playing;
  final Widget child;
  final ExpressiveArtShape shape;
  const CounterSpinningCloverArt({
    super.key,
    required this.playing,
    required this.child,
    this.shape = ExpressiveArtShape.clover,
  });

  @override
  State<CounterSpinningCloverArt> createState() =>
      _CounterSpinningCloverArtState();
}

class _CounterSpinningCloverArtState extends State<CounterSpinningCloverArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CounterSpinningCloverArt old) {
    super.didUpdateWidget(old);
    if (old.playing != widget.playing) _sync();
  }

  void _sync() {
    if (widget.playing && !Motion.reducedOf(context)) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      if (_spin.isAnimating) _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _spin,
      child: RepaintBoundary(child: widget.child),
      builder: (_, child) {
        final angle = _spin.value * math.pi * 2;
        return Transform.rotate(
          angle: angle,
          child: ClipPath(
            clipper: ExpressiveShapeClipper(widget.shape),
            child: Transform.rotate(angle: -angle, child: child),
          ),
        );
      },
    ),
  );
}

/// 12-point spinning burst Play/Pause FAB from `Burst.dc.html`.
class SpinningBurstPlayButton extends StatefulWidget {
  final bool playing;
  final double size;
  final Color color;
  final Color iconColor;
  final VoidCallback onTap;

  const SpinningBurstPlayButton({
    super.key,
    required this.playing,
    required this.size,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  @override
  State<SpinningBurstPlayButton> createState() =>
      _SpinningBurstPlayButtonState();
}

class _SpinningBurstPlayButtonState extends State<SpinningBurstPlayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SpinningBurstPlayButton old) {
    super.didUpdateWidget(old);
    if (old.playing != widget.playing) _sync();
  }

  void _sync() {
    if (widget.playing && !Motion.reducedOf(context)) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      if (_spin.isAnimating) _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: SizedBox.square(
          dimension: s,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedSwitcher(
                duration: AppDurations.medium1,
                switchInCurve: AppCurves.standard,
                switchOutCurve: AppCurves.exit,
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.88, end: 1.0).animate(a),
                    child: child,
                  ),
                ),
                child: widget.playing
                    ? AnimatedBuilder(
                        key: const ValueKey('burst_play'),
                        animation: _spin,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: Size.square(s),
                            painter: _BurstPolygonPainter(color: widget.color),
                          ),
                        ),
                        builder: (_, child) => Transform.rotate(
                          angle: _spin.value * math.pi * 2,
                          child: child,
                        ),
                      )
                    : Container(
                        key: const ValueKey('burst_pause'),
                        width: s * 0.85,
                        height: s * 0.85,
                        decoration: BoxDecoration(
                          color: widget.color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              offset: const Offset(0, 10),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                      ),
              ),
              AnimatedSwitcher(
                duration: AppDurations.short4,
                child: PlayerControlIcon(
                  widget.playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  key: ValueKey(widget.playing),
                  size: s * 0.36,
                  color: widget.iconColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BurstPolygonPainter extends CustomPainter {
  final Color color;
  const _BurstPolygonPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width / 100;
    final path = Path();
    const n = 12;
    for (int i = 0; i < n * 2; i++) {
      final a = math.pi * i / n - math.pi / 2;
      final r = (i.isOdd ? 37.0 : 45.0) * scale;
      final x = cx + math.cos(a) * r;
      final y = cy + math.sin(a) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.45), 12, false);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8 * scale
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_BurstPolygonPainter old) => old.color != color;
}

/// Shared scrub helper for M3 Expressive seekbars.
mixin _M3Scrubbing<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  double? dragFraction;

  void scrubStart(double f) {
    ref.read(playbackProvider.notifier).startScrubbing();
    setState(() => dragFraction = f);
  }

  void scrubUpdate(double f) => setState(() => dragFraction = f);

  void scrubEnd() {
    final f = dragFraction;
    final playback = ref.read(playbackProvider.notifier);
    if (f != null) {
      final d = ref.read(playbackProvider).duration;
      playback.seek(d * f);
    }
    playback.stopScrubbing();
    setState(() => dragFraction = null);
  }

  void tapSeek(double f) {
    AppHaptics.light();
    final d = ref.read(playbackProvider).duration;
    ref.read(playbackProvider.notifier).seek(d * f);
  }
}

TextStyle _m3TimeStyle(double s, {bool spaceGrotesk = false}) => TextStyle(
  fontFamily: AppFonts.activeFontFamily,
  fontSize: 12.5 * s,
  fontWeight: spaceGrotesk ? FontWeight.w500 : FontWeight.w600,
  color: Colors.white.withValues(alpha: 0.62),
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Material 3 Expressive wavy progress seekbar (reversed wave direction).
class M3WavySeekRow extends ConsumerStatefulWidget {
  final double scale;
  final Color activeColor;
  final bool showEndDot;
  final bool spaceGroteskTimes;
  const M3WavySeekRow({
    super.key,
    required this.scale,
    required this.activeColor,
    this.showEndDot = true,
    this.spaceGroteskTimes = false,
  });

  @override
  ConsumerState<M3WavySeekRow> createState() => _M3WavySeekRowState();
}

class _M3WavySeekRowState extends ConsumerState<M3WavySeekRow>
    with SingleTickerProviderStateMixin, _M3Scrubbing<M3WavySeekRow> {
  late final AnimationController _wave;

  @override
  void initState() {
    super.initState();
    _wave = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final isPlaying = ref.watch(
      playbackProvider.select((p) => p.isPlayingHere),
    );
    final position = ref.watch(playbackProvider.select((p) => p.position));
    final duration = ref.watch(playbackProvider.select((p) => p.duration));
    final reduced = Motion.reducedOf(context);

    if (isPlaying && !reduced) {
      if (!_wave.isAnimating) _wave.repeat();
    } else {
      if (_wave.isAnimating) _wave.stop();
    }

    final ms = duration.inMilliseconds;
    final f =
        dragFraction ??
        (ms <= 0 ? 0.0 : (position.inMilliseconds / ms).clamp(0.0, 1.0));
    final shown = dragFraction != null ? duration * dragFraction! : position;
    final showRemaining = ref.watch(
      settingsProvider.select((s) => s.showRemainingTime ?? false),
    );
    final totalStr = UiUtils.formatTotalOrRemaining(
      shown,
      duration,
      showRemaining: showRemaining,
    );
    final pbStyle = ref.watch(
      settingsProvider.select(ProgressBarStyle.fromSettings),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (pbStyle.hasCustomDesign)
          StyledSeekTrack(
            design: pbStyle.design,
            fraction: f,
            isPlaying: isPlaying,
            activeColor: widget.activeColor,
            inactiveOpacity: pbStyle.inactiveOpacity,
            height: 28 * s,
            scale: s,
            onTapSeek: tapSeek,
            onScrubStart: scrubStart,
            onScrubUpdate: scrubUpdate,
            onScrubEnd: scrubEnd,
          )
        else
          SizedBox(
            height: 28 * s,
            child: LayoutBuilder(
              builder: (context, box) {
                double at(Offset p) => (p.dx / box.maxWidth).clamp(0.0, 1.0);
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => tapSeek(at(d.localPosition)),
                  onHorizontalDragStart: (d) => scrubStart(at(d.localPosition)),
                  onHorizontalDragUpdate: (d) =>
                      scrubUpdate(at(d.localPosition)),
                  onHorizontalDragEnd: (_) => scrubEnd(),
                  onHorizontalDragCancel: scrubEnd,
                  child: RepaintBoundary(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        end: (isPlaying && !reduced) ? 4.0 * s : 0.6 * s,
                      ),
                      duration: AppDurations.medium1,
                      curve: AppCurves.standard,
                      builder: (_, amp, _) => BeatBuilder(
                        enabled: pbStyle.wave,
                        builder: (_, beat) => AnimatedBuilder(
                          animation: _wave,
                          builder: (_, _) => SeekBuffering(
                            builder: (effect) => CustomPaint(
                              size: Size(box.maxWidth, 28 * s),
                              painter: _M3WavyPainter(
                                buffering: effect,
                                fraction: f,
                                phase: _wave.value * math.pi * 2,
                                amplitude: amp * (1 + 0.5 * beat),
                                activeColor: widget.activeColor,
                                scale: s,
                                showEndDot: widget.showEndDot,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        SizedBox(height: 4 * s),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              UiUtils.formatPlaybackDuration(shown),
              style: _m3TimeStyle(s, spaceGrotesk: widget.spaceGroteskTimes),
            ),
            Text(
              totalStr,
              style: _m3TimeStyle(s, spaceGrotesk: widget.spaceGroteskTimes),
            ),
          ],
        ),
      ],
    );
  }
}

class _M3WavyPainter extends CustomPainter {
  final double fraction;
  final double phase;
  final double amplitude;
  final Color activeColor;
  final double scale;
  final bool showEndDot;
  final SeekBufferingEffect? buffering;
  _M3WavyPainter({
    this.buffering,
    required this.fraction,
    required this.phase,
    required this.amplitude,
    required this.activeColor,
    required this.scale,
    required this.showEndDot,
  }) : super(repaint: buffering?.repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final strokeW = 6.0 * scale;
    final thumbX = (size.width * fraction).clamp(
      6 * scale,
      size.width - 6 * scale,
    );
    if (buffering case final effect?) {
      effect.paintLinear(
        canvas,
        Offset.zero & size,
        () => _paintTrack(canvas, size, thumbX, strokeW),
      );
    } else {
      _paintTrack(canvas, size, thumbX, strokeW);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(thumbX, cy),
          width: 5 * scale,
          height: 24 * scale,
        ),
        Radius.circular(2.5 * scale),
      ),
      Paint()..color = Colors.white,
    );
  }

  void _paintTrack(Canvas canvas, Size size, double thumbX, double strokeW) {
    final cy = size.height / 2;
    final gap = 8 * scale;
    final paint = Paint()
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round;

    if (thumbX + gap < size.width - strokeW / 2) {
      paint
        ..color = Colors.white.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(thumbX + gap, cy),
        Offset(size.width - strokeW / 2, cy),
        paint,
      );
    }

    if (showEndDot) {
      paint
        ..color = activeColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(size.width - 3 * scale, cy), 2.5 * scale, paint);
    }

    final activeEnd = thumbX - gap;
    if (activeEnd > strokeW / 2) {
      final path = Path();
      final freq = 0.20 / math.max(scale, 0.5);
      final step = 3.5 * scale;
      for (double x = strokeW / 2; x <= activeEnd; x += step) {
        final y = cy + math.sin(x * freq + phase) * amplitude;
        if (x == strokeW / 2) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      paint
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_M3WavyPainter old) =>
      old.buffering != buffering ||
      old.fraction != fraction ||
      old.phase != phase ||
      old.amplitude != amplitude ||
      old.activeColor != activeColor ||
      old.showEndDot != showEndDot;
}

/// Gapped thick-track slider used by Style 10 (Scallop) and Style 11 (Clover).
class M3GappedSeekRow extends ConsumerStatefulWidget {
  final double scale;
  final Color activeColor;
  final double barHeight;
  final double thumbHeight;
  final bool showStopDot;
  final bool inlineTimes;
  const M3GappedSeekRow({
    super.key,
    required this.scale,
    required this.activeColor,
    this.barHeight = 18,
    this.thumbHeight = 40,
    this.showStopDot = true,
    this.inlineTimes = false,
  });

  @override
  ConsumerState<M3GappedSeekRow> createState() => _M3GappedSeekRowState();
}

class _M3GappedSeekRowState extends ConsumerState<M3GappedSeekRow>
    with _M3Scrubbing<M3GappedSeekRow> {
  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final position = ref.watch(playbackProvider.select((p) => p.position));
    final duration = ref.watch(playbackProvider.select((p) => p.duration));
    final ms = duration.inMilliseconds;
    final f =
        dragFraction ??
        (ms <= 0 ? 0.0 : (position.inMilliseconds / ms).clamp(0.0, 1.0));
    final shown = dragFraction != null ? duration * dragFraction! : position;
    final showRemaining = ref.watch(
      settingsProvider.select((s) => s.showRemainingTime ?? false),
    );
    final totalStr = UiUtils.formatTotalOrRemaining(
      shown,
      duration,
      showRemaining: showRemaining,
    );

    final pbStyle = ref.watch(
      settingsProvider.select(ProgressBarStyle.fromSettings),
    );
    final Widget track = pbStyle.hasCustomDesign
        ? StyledSeekTrack(
            design: pbStyle.design,
            fraction: f,
            isPlaying: ref.watch(
              playbackProvider.select((p) => p.isPlayingHere),
            ),
            activeColor: widget.activeColor,
            inactiveOpacity: pbStyle.inactiveOpacity,
            height: widget.thumbHeight * s,
            scale: s,
            style: pbStyle,
            onTapSeek: tapSeek,
            onScrubStart: scrubStart,
            onScrubUpdate: scrubUpdate,
            onScrubEnd: scrubEnd,
          )
        : SizedBox(
            height: widget.thumbHeight * s,
            child: LayoutBuilder(
              builder: (context, box) {
                double at(Offset p) => (p.dx / box.maxWidth).clamp(0.0, 1.0);
                final thumbX = (box.maxWidth * f).clamp(
                  4 * s,
                  box.maxWidth - 4 * s,
                );
                final gap = (widget.inlineTimes ? 5 : 6) * s;
                final bh = widget.barHeight * s;
                final outerR = bh / 2;
                final innerR = (widget.inlineTimes ? 2 : 3) * s;
                final activeW = math.max(0.0, thumbX - gap);
                final inactiveLeft = thumbX + gap;
                final inactiveW = math.max(0.0, box.maxWidth - inactiveLeft);

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => tapSeek(at(d.localPosition)),
                  onHorizontalDragStart: (d) => scrubStart(at(d.localPosition)),
                  onHorizontalDragUpdate: (d) =>
                      scrubUpdate(at(d.localPosition)),
                  onHorizontalDragEnd: (_) => scrubEnd(),
                  onHorizontalDragCancel: scrubEnd,
                  child: BeatBuilder(
                    enabled: pbStyle.wave,
                    builder: (context, beat) => Transform.scale(
                      scaleY: 1 + 0.25 * beat,
                      child: Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Positioned.fill(
                            child: SeekBuffering.mask(
                              child: Stack(
                                alignment: Alignment.centerLeft,
                                children: [
                                  if (activeW > 0)
                                    Positioned(
                                      left: 0,
                                      width: activeW,
                                      height: bh,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: widget.activeColor,
                                          borderRadius: BorderRadius.horizontal(
                                            left: Radius.circular(outerR),
                                            right: Radius.circular(innerR),
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (inactiveW > 0)
                                    Positioned(
                                      left: inactiveLeft,
                                      width: inactiveW,
                                      height: bh,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.16,
                                          ),
                                          borderRadius: BorderRadius.horizontal(
                                            left: Radius.circular(innerR),
                                            right: Radius.circular(outerR),
                                          ),
                                        ),
                                        child: widget.showStopDot
                                            ? Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                    right: AppSpacing.s6 * s,
                                                  ),
                                                  child: Container(
                                                    width: 6 * s,
                                                    height: 6 * s,
                                                    decoration: BoxDecoration(
                                                      color: widget.activeColor,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : null,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: thumbX - 2.5 * s,
                            width: (widget.inlineTimes ? 4 : 5) * s,
                            height: widget.thumbHeight * s,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(3 * s),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );

    if (widget.inlineTimes) {
      return Row(
        children: [
          SizedBox(
            width: 36 * s,
            child: Text(
              UiUtils.formatPlaybackDuration(shown),
              style: _m3TimeStyle(s),
            ),
          ),
          SizedBox(width: 10 * s),
          Expanded(child: track),
          SizedBox(width: 10 * s),
          SizedBox(
            width: 36 * s,
            child: Text(
              totalStr,
              textAlign: TextAlign.right,
              style: _m3TimeStyle(s),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        track,
        SizedBox(height: 4 * s),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(UiUtils.formatPlaybackDuration(shown), style: _m3TimeStyle(s)),
            Text(totalStr, style: _m3TimeStyle(s)),
          ],
        ),
      ],
    );
  }
}

const _kPlayerArtScaleKey = 'player_art_scale_v1';

class PlayerArtScaleNotifier extends Notifier<double> {
  @override
  double build() {
    final raw = LocalJsonStore.readSync(_kPlayerArtScaleKey);
    if (raw is num) return raw.toDouble().clamp(0.70, 1.15);
    return 1.0;
  }

  void setScale(double value) {
    final clamped = value.clamp(0.70, 1.15);
    state = clamped;
    LocalJsonStore.write(_kPlayerArtScaleKey, clamped);
  }
}

final playerArtScaleProvider = NotifierProvider<PlayerArtScaleNotifier, double>(
  PlayerArtScaleNotifier.new,
);

/// Material 3 Expressive 12-scallop cookie clip path matching the web preview.
class Cookie12Clipper extends CustomClipper<Path> {
  const Cookie12Clipper();

  @override
  Path getClip(Size size) {
    const int lobes = 12;
    final double w = size.width;
    final double h = size.height;
    final double side = math.min(w, h);
    final double cx = w / 2;
    final double cy = h / 2;
    final double rCusp = side * 0.402;
    final double rLobe = side * 0.116;
    const double startAngle = -math.pi / 2 - math.pi / lobes;

    final path = Path();
    for (int i = 0; i < lobes; i++) {
      final a1 = startAngle + (i * 2 * math.pi) / lobes;
      final a2 = startAngle + ((i + 1) * 2 * math.pi) / lobes;
      final x1 = cx + rCusp * math.cos(a1);
      final y1 = cy + rCusp * math.sin(a1);
      final x2 = cx + rCusp * math.cos(a2);
      final y2 = cy + rCusp * math.sin(a2);
      if (i == 0) path.moveTo(x1, y1);
      path.arcToPoint(
        Offset(x2, y2),
        radius: Radius.circular(rLobe),
        clockwise: true,
      );
    }
    path.close();
    return path;
  }

  @override
  bool shouldReclip(Cookie12Clipper old) => false;
}

/// 12-scallop cookie artwork that gently rotates while playing (48s/rev),
/// counter-spins the inner cover to stay upright, and scales down slightly on pause.
class Cookie12SpinningArt extends StatefulWidget {
  final bool playing;
  final Widget child;
  const Cookie12SpinningArt({
    super.key,
    required this.playing,
    required this.child,
  });

  @override
  State<Cookie12SpinningArt> createState() => _Cookie12SpinningArtState();
}

class _Cookie12SpinningArtState extends State<Cookie12SpinningArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 48),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(Cookie12SpinningArt old) {
    super.didUpdateWidget(old);
    if (old.playing != widget.playing) _sync();
  }

  void _sync() {
    if (widget.playing && !Motion.reducedOf(context)) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      if (_spin.isAnimating) _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reducedOf(context);
    return RepaintBoundary(
      child: AnimatedScale(
        scale: widget.playing ? 1.0 : 0.945,
        duration: reduced ? Duration.zero : AppDurations.medium3,
        curve: AppCurves.overshoot,
        child: AnimatedBuilder(
          animation: _spin,
          builder: (_, child) {
            final angle = _spin.value * math.pi * 2;
            return Transform.rotate(
              angle: angle,
              child: ClipPath(
                clipper: const Cookie12Clipper(),
                child: Transform.rotate(
                  angle: -angle,
                  child: Transform.scale(scale: 1.02, child: child),
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

/// Spring-press + M3 shape-morphing pill button for the split player (PAUSE / PLAY).
class ExpressiveSplitPlayPill extends StatefulWidget {
  final bool playing;
  final String pauseLabel;
  final String playLabel;
  final double scale;
  final Color surfaceColor;
  final Color inkColor;
  final VoidCallback onTap;

  const ExpressiveSplitPlayPill({
    super.key,
    required this.playing,
    required this.pauseLabel,
    required this.playLabel,
    required this.scale,
    required this.surfaceColor,
    required this.inkColor,
    required this.onTap,
  });

  @override
  State<ExpressiveSplitPlayPill> createState() =>
      _ExpressiveSplitPlayPillState();
}

class _ExpressiveSplitPlayPillState extends State<ExpressiveSplitPlayPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final reduced = Motion.reducedOf(context);
    final label = (widget.playing ? widget.pauseLabel : widget.playLabel)
        .toUpperCase();

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: reduced ? Duration.zero : AppDurations.short3,
        curve: AppCurves.overshoot,
        child: AnimatedContainer(
          duration: reduced ? Duration.zero : AppDurations.short4,
          curve: AppCurves.standard,
          height: 80 * s,
          decoration: BoxDecoration(
            color: widget.surfaceColor,
            borderRadius: BorderRadius.circular((_pressed ? 26 : 40) * s),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 20 * s,
                offset: Offset(0, 6 * s),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: reduced ? Duration.zero : AppDurations.short4,
            switchInCurve: AppCurves.overshoot,
            switchOutCurve: AppCurves.exit,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.18),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Text(
              label,
              key: ValueKey(widget.playing),
              style: TextStyle(
                fontFamily: AppFonts.activeFontFamily,
                fontSize: 17.5 * s,
                fontWeight: FontWeight.w500,
                letterSpacing: 4.2 * s,
                color: widget.inkColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Spring-press + squircle-morphing circular button for Top Bar & Transport.
class ExpressiveCircleButton extends StatefulWidget {
  final double size;
  final Color surfaceColor;
  final Widget child;
  final VoidCallback onTap;
  final double pressedRadius;
  final bool hasShadow;

  const ExpressiveCircleButton({
    super.key,
    required this.size,
    required this.surfaceColor,
    required this.child,
    required this.onTap,
    this.pressedRadius = 20,
    this.hasShadow = true,
  });

  @override
  State<ExpressiveCircleButton> createState() => _ExpressiveCircleButtonState();
}

class _ExpressiveCircleButtonState extends State<ExpressiveCircleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reducedOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.91 : 1.0,
        duration: reduced ? Duration.zero : AppDurations.short3,
        curve: AppCurves.overshoot,
        child: AnimatedContainer(
          duration: reduced ? Duration.zero : AppDurations.short4,
          curve: AppCurves.standard,
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.surfaceColor,
            borderRadius: BorderRadius.circular(
              _pressed ? widget.pressedRadius : widget.size / 2,
            ),
            boxShadow: widget.hasShadow
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.20),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Thin expressive seekbar with thick played cap, muted track + right end dot,
/// drag expansion, and tabular monospace timestamps underneath.
class ExpressiveThinSeekRow extends ConsumerStatefulWidget {
  final double scale;
  final Color activeColor;
  final Color timeColor;

  const ExpressiveThinSeekRow({
    super.key,
    required this.scale,
    required this.activeColor,
    required this.timeColor,
  });

  @override
  ConsumerState<ExpressiveThinSeekRow> createState() =>
      _ExpressiveThinSeekRowState();
}

class _ExpressiveThinSeekRowState extends ConsumerState<ExpressiveThinSeekRow> {
  double? _dragRatio;

  void _seekFromLocal(double localX, double width) {
    if (width <= 0) return;
    setState(() => _dragRatio = (localX / width).clamp(0.0, 1.0));
  }

  void _commitSeek(Duration total) {
    final r = _dragRatio;
    setState(() => _dragRatio = null);
    if (r == null || total <= Duration.zero) return;
    ref
        .read(playbackProvider.notifier)
        .seek(Duration(milliseconds: (total.inMilliseconds * r).round()));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final pos = ref.watch(playbackProvider.select((p) => p.position));
    final total = ref.watch(playbackProvider.select((p) => p.duration));
    final showRemaining = ref.watch(
      settingsProvider.select((s) => s.showRemainingTime ?? false),
    );
    final totalMs = total.inMilliseconds;
    final ratio =
        _dragRatio ??
        (totalMs > 0 ? (pos.inMilliseconds / totalMs).clamp(0.0, 1.0) : 0.0);
    final shown = _dragRatio != null && totalMs > 0
        ? Duration(milliseconds: (totalMs * _dragRatio!).round())
        : pos;
    final totalStr = UiUtils.formatTotalOrRemaining(
      shown,
      total,
      showRemaining: showRemaining,
    );
    final dragging = _dragRatio != null;

    final timeStyle = TextStyle(
      fontFamily: AppFonts.activeFontFamily,
      fontSize: 11.5 * s,
      color: widget.timeColor,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final fillW = (w * ratio).clamp(0.0, w);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) {
                AppHaptics.selection();
                _seekFromLocal(d.localPosition.dx, w);
              },
              onHorizontalDragUpdate: (d) =>
                  _seekFromLocal(d.localPosition.dx, w),
              onHorizontalDragEnd: (_) => _commitSeek(total),
              onHorizontalDragCancel: () => setState(() => _dragRatio = null),
              onTapUp: (d) {
                if (totalMs <= 0) return;
                AppHaptics.selection();
                final r = (d.localPosition.dx / w).clamp(0.0, 1.0);
                ref
                    .read(playbackProvider.notifier)
                    .seek(Duration(milliseconds: (totalMs * r).round()));
              },
              child: SizedBox(
                height: 26 * s,
                child: SeekBuffering.mask(
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        width: w,
                        height: 3.5 * s,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      AnimatedContainer(
                        duration: dragging
                            ? Duration.zero
                            : const Duration(milliseconds: 90),
                        width: fillW,
                        height: (dragging ? 7.0 : 5.5) * s,
                        decoration: BoxDecoration(
                          color: widget.activeColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        child: Container(
                          width: 4 * s,
                          height: 4 * s,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.72),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        SizedBox(height: 4 * s),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(UiUtils.formatPlaybackDuration(shown), style: timeStyle),
            Text(totalStr, style: timeStyle),
          ],
        ),
      ],
    );
  }
}

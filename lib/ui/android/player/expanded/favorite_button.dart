import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import '../../widgets/premium_section.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

class FavoriteButtonWithGlow extends StatefulWidget {
  final Song song;
  final WidgetRef ref;
  final bool useBlur;

  const FavoriteButtonWithGlow({
    super.key,
    required this.song,
    required this.ref,
    required this.useBlur,
  });

  @override
  State<FavoriteButtonWithGlow> createState() => _FavoriteButtonWithGlowState();
}

class _FavoriteButtonWithGlowState extends State<FavoriteButtonWithGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  final math.Random _random = math.Random();
  final List<double> _randomAngles = [];
  final List<double> _randomRadii = [];
  final List<double> _randomSpeeds = [];

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: AppDurations.extraLong4,
    );
    _generateRandomParticles();
  }

  void _generateRandomParticles() {
    _randomAngles.clear();
    _randomRadii.clear();
    _randomSpeeds.clear();
    for (int i = 0; i < 12; i++) {
      _randomAngles.add(_random.nextDouble() * 2 * math.pi);
      _randomRadii.add((_random.nextDouble() - 0.5) * 8.0);
      _randomSpeeds.add(
        (_random.nextBool() ? 1 : -1) * (0.4 + _random.nextDouble() * 0.6),
      );
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(FavoriteButtonWithGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    final sameTrack =
        oldWidget.song.path == widget.song.path ||
        oldWidget.song.id == widget.song.id;
    if (sameTrack && !oldWidget.song.isFavorite && widget.song.isFavorite) {
      if (_glowController.status != AnimationStatus.forward) {
        _generateRandomParticles();
        _glowController.forward(from: 0.0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final isFav = ref.watch(
          playbackProvider.select(
            (s) => s.currentSong?.isFavorite ?? widget.song.isFavorite,
          ),
        );
        final celebrationOn = ref.watch(
          settingsProvider.select((s) => s.likeCelebrationAnimation ?? true),
        );
        final starColor = ref.watch(
          settingsProvider.select((s) {
            final isClassic =
                s.playerStyle.isEmpty || s.playerStyle == 'classic';
            if (isClassic) return Colors.white;
            final accentOn = s.cardAccentColors || s.playerStyleAccent;
            final fullOn = s.fullAccentColors ?? false;
            return accentOn && fullOn ? s.accent : Colors.white;
          }),
        );

        final starButton = Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            PremiumSection(
              borderRadius: BorderRadius.circular(AppRadius.x5l),
              width: 56,
              height: 56,
              useExpanded: false,
              showShadow: false,
              useBlur: widget.useBlur,
              forceNoBlur: true,
              showBorder: false,
              backgroundColor: Colors.transparent,
              onTap: celebrationOn
                  ? null
                  : () {
                      if (isFav) {
                        AppHaptics.selection();
                      } else {
                        AppHaptics.heartbeat();
                        _generateRandomParticles();
                        _glowController.forward(from: 0.0);
                      }
                      widget.ref
                          .read(playbackProvider.notifier)
                          .toggleFavorite();
                    },
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/player_styles/star.svg',
                  width: 25,
                  height: 25,
                  colorFilter: ColorFilter.mode(
                    starColor.withValues(alpha: isFav ? 1 : 0.1),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            if (!celebrationOn)
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) {
                    return CustomPaint(
                      size: const Size(56, 56),
                      painter: LikedGlowPainter(
                        progress: _glowController.value,
                        randomAngles: _randomAngles,
                        randomRadii: _randomRadii,
                        randomSpeeds: _randomSpeeds,
                      ),
                    );
                  },
                ),
              ),
          ],
        );

        if (!celebrationOn) return starButton;

        return LikeCelebrationSlot(
          isLiked: isFav,
          starSize: 25,
          starColor: starColor,
          unlikedColor: starColor == Colors.white
              ? null
              : starColor.withValues(alpha: 0.25),
          onToggle: () =>
              widget.ref.read(playbackProvider.notifier).toggleFavorite(),
          child: starButton,
        );
      },
    );
  }
}

/// Wraps any Now Playing star/like button so that when the "Like celebration
/// animation" setting is enabled, liking launches the star to screen center
/// with wavy shockwaves and haptics, and unliking plays an in-place recoil.
class LikeCelebrationSlot extends ConsumerStatefulWidget {
  const LikeCelebrationSlot({
    super.key,
    required this.isLiked,
    required this.onToggle,
    required this.child,
    this.starSize = 24.0,
    this.starColor = Colors.white,
    this.unlikedColor,
  });

  final bool isLiked;
  final VoidCallback onToggle;
  final Widget child;
  final double starSize;
  final Color starColor;
  final Color? unlikedColor;

  @override
  ConsumerState<LikeCelebrationSlot> createState() =>
      _LikeCelebrationSlotState();
}

class _LikeCelebrationSlotState extends ConsumerState<LikeCelebrationSlot>
    with SingleTickerProviderStateMixin {
  final GlobalKey _slotKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  AnimationController? _controller;
  final List<Timer> _hapticTimers = [];
  bool _inFlight = false;

  void _clearHapticTimers() {
    for (final t in _hapticTimers) {
      t.cancel();
    }
    _hapticTimers.clear();
  }

  void _removeOverlay() {
    _clearHapticTimers();
    _controller?.stop();
    _controller?.dispose();
    _controller = null;
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted && _inFlight) {
      setState(() => _inFlight = false);
    } else {
      _inFlight = false;
    }
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  // Minimizing the player mutes its tickers while it stays mounted, which
  // would freeze the root-overlay star mid-flight; drop it instead.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Read every time: only a dependency registered here re-runs this when
    // the player mutes; reading it only while a star flies never registers.
    final tickersOn = TickerMode.valuesOf(context).enabled;
    if (_overlayEntry != null && !tickersOn) {
      _inFlight = false; // already rebuilding; no setState needed
      _removeOverlay();
    }
  }

  Offset? _currentSlotCenter() {
    final box = _slotKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(box.size.center(Offset.zero));
  }

  void _handleTap() {
    final enabled = ref.read(
      settingsProvider.select((s) => s.likeCelebrationAnimation ?? true),
    );
    final wasLiked = widget.isLiked;
    widget.onToggle();

    if (!enabled || Motion.reducedOf(context)) {
      if (wasLiked) {
        AppHaptics.soft();
      } else {
        AppHaptics.heartbeat();
      }
      return;
    }

    final startPos = _currentSlotCenter();
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (startPos == null || overlay == null) {
      if (wasLiked) {
        AppHaptics.soft();
      } else {
        AppHaptics.heartbeat();
      }
      return;
    }

    if (wasLiked) {
      _playDislike(overlay, startPos);
    } else {
      _playLike(overlay, startPos);
    }
  }

  void _playLike(OverlayState overlay, Offset startPos) {
    _removeOverlay();
    final screenSize = MediaQuery.sizeOf(context);
    final accent = Theme.of(context).colorScheme.primary;
    final centerPos = Offset(screenSize.width / 2, screenSize.height * 0.36);

    final rng = math.Random();
    final particles = List.generate(14, (i) {
      final angle = (i / 14) * math.pi * 2 + (rng.nextDouble() - 0.5) * 0.35;
      return _StarParticle(
        angle: angle,
        speed: 115 + rng.nextDouble() * 95,
        curl: (rng.nextDouble() - 0.5) * 0.9,
        size: 0.32 + rng.nextDouble() * 0.35,
        warm: i.isEven,
      );
    });

    final ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1320),
    );
    _controller = ctrl;

    AppHaptics.heartbeat();
    _hapticTimers.addAll([
      Timer(const Duration(milliseconds: 340), AppHaptics.success),
      Timer(const Duration(milliseconds: 540), AppHaptics.tick),
      Timer(const Duration(milliseconds: 1240), AppHaptics.snap),
    ]);

    setState(() => _inFlight = true);

    final entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: AnimatedBuilder(
          animation: ctrl,
          builder: (context, _) {
            final endPos = _currentSlotCenter() ?? startPos;
            return CustomPaint(
              size: screenSize,
              painter: _LikeCelebrationPainter(
                progress: ctrl.value,
                startPos: startPos,
                endPos: endPos,
                centerPos: centerPos,
                starSize: widget.starSize,
                starColor: widget.starColor,
                accentColor: accent,
                particles: particles,
              ),
            );
          },
        ),
      ),
    );
    _overlayEntry = entry;
    overlay.insert(entry);

    ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _removeOverlay();
      }
    });
    ctrl.forward();
  }

  void _playDislike(OverlayState overlay, Offset startPos) {
    _removeOverlay();
    final screenSize = MediaQuery.sizeOf(context);
    final rng = math.Random();
    final shards = List.generate(6, (i) {
      final angle = (i / 6) * math.pi * 2 + 0.3;
      return _DislikeShard(
        vx: math.cos(angle) * (24 + rng.nextDouble() * 18),
        vy: math.sin(angle) * (18 + rng.nextDouble() * 14),
        size: 0.22 + rng.nextDouble() * 0.14,
      );
    });

    final ctrl = AnimationController(
      vsync: this,
      duration: AppDurations.medium4,
    );
    _controller = ctrl;

    AppHaptics.soft();
    setState(() => _inFlight = true);

    final unliked = widget.unlikedColor ?? Colors.white.withValues(alpha: 0.14);

    final entry = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: AnimatedBuilder(
          animation: ctrl,
          builder: (context, _) {
            final pos = _currentSlotCenter() ?? startPos;
            return CustomPaint(
              size: screenSize,
              painter: _DislikeRecoilPainter(
                progress: ctrl.value,
                center: pos,
                starSize: widget.starSize,
                fromColor: widget.starColor,
                toColor: unliked,
                shards: shards,
              ),
            );
          },
        ),
      ),
    );
    _overlayEntry = entry;
    overlay.insert(entry);

    ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _removeOverlay();
      }
    });
    ctrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(
      settingsProvider.select((s) => s.likeCelebrationAnimation ?? true),
    );
    if (!enabled) return widget.child;

    return GestureDetector(
      key: _slotKey,
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AbsorbPointer(
        child: Visibility(
          visible: !_inFlight,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: widget.child,
        ),
      ),
    );
  }
}

class _StarParticle {
  const _StarParticle({
    required this.angle,
    required this.speed,
    required this.curl,
    required this.size,
    required this.warm,
  });

  final double angle;
  final double speed;
  final double curl;
  final double size;
  final bool warm;
}

class _DislikeShard {
  const _DislikeShard({required this.vx, required this.vy, required this.size});

  final double vx;
  final double vy;
  final double size;
}

/// Exact 25×25 star geometry matching `assets/icons/player_styles/star.svg`.
final Path _starPath25 = _buildStarPath25();

Path _buildStarPath25() {
  return Path()
    ..moveTo(24.192, 8.80321)
    ..lineTo(16.6975, 7.66263)
    ..lineTo(13.3472, 0.550211)
    ..cubicTo(13.2557, 0.355478, 13.1052, 0.197836, 12.9192, 0.102015)
    ..cubicTo(12.4528, -0.139084, 11.8861, 0.0618317, 11.6529, 0.550211)
    ..lineTo(8.30266, 7.66263)
    ..lineTo(0.808145, 8.80321)
    ..cubicTo(0.601522, 8.83412, 0.41261, 8.93612, 0.267974, 9.09068)
    ..cubicTo(0.0931164, 9.27888, -0.00323781, 9.53207, 8.308e-5, 9.79463)
    ..cubicTo(0.00340397, 10.0572, 0.106128, 10.3076, 0.285684, 10.4909)
    ..lineTo(5.70806, 16.0269)
    ..lineTo(4.427, 23.8441)
    ..cubicTo(4.39696, 24.0259, 4.41618, 24.2129, 4.48247, 24.3839)
    ..cubicTo(4.54877, 24.5549, 4.65949, 24.703, 4.80208, 24.8115)
    ..cubicTo(4.94467, 24.9199, 5.11342, 24.9844, 5.28921, 24.9975)
    ..cubicTo(5.46499, 25.0106, 5.64077, 24.9719, 5.79662, 24.8857)
    ..lineTo(12.5001, 21.1951)
    ..lineTo(19.2035, 24.8857)
    ..cubicTo(19.3865, 24.9877, 19.599, 25.0217, 19.8027, 24.9847)
    ..cubicTo(20.3163, 24.8919, 20.6617, 24.3819, 20.5731, 23.8441)
    ..lineTo(19.2921, 16.0269)
    ..lineTo(24.7144, 10.4909)
    ..cubicTo(24.862, 10.3394, 24.9594, 10.1416, 24.9889, 9.92525)
    ..cubicTo(25.0686, 9.38432, 24.7085, 8.88358, 24.192, 8.80321)
    ..close();
}

void _drawStar(
  Canvas canvas,
  Offset center,
  double scale,
  double rotationRad,
  Color color, {
  double glowAlpha = 0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(rotationRad);
  canvas.scale(scale, scale);
  canvas.translate(-12.5, -12.5);
  if (glowAlpha > 0) {
    canvas.drawPath(
      _starPath25,
      Paint()
        ..color = AppColors.gold.withValues(alpha: glowAlpha * 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
  }
  canvas.drawPath(_starPath25, Paint()..color = color);
  canvas.restore();
}

void _drawWavyRing(
  Canvas canvas,
  Offset center,
  double baseR,
  double amp,
  int lobes,
  double phase,
  Color color,
  double strokeWidth,
) {
  final path = Path();
  const steps = 84;
  for (int i = 0; i <= steps; i++) {
    final a = (i / steps) * math.pi * 2;
    final r = baseR + amp * math.sin(lobes * a + phase);
    final pt = Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r);
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth,
  );
}

Offset _quadBezier(Offset p0, Offset p1, Offset p2, double t) {
  final u = 1.0 - t;
  return Offset(
    u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx,
    u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy,
  );
}

class _LikeCelebrationPainter extends CustomPainter {
  _LikeCelebrationPainter({
    required this.progress,
    required this.startPos,
    required this.endPos,
    required this.centerPos,
    required this.starSize,
    required this.starColor,
    required this.accentColor,
    required this.particles,
  });

  final double progress;
  final Offset startPos;
  final Offset endPos;
  final Offset centerPos;
  final double starSize;
  final Color starColor;
  final Color accentColor;
  final List<_StarParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final elapsedMs = progress * 1320.0;
    final baseScale = starSize / 25.0;

    final ctrlOut = Offset(
      math.max(startPos.dx, centerPos.dx) + 56,
      (startPos.dy + centerPos.dy) * 0.44,
    );
    final ctrlIn = Offset(
      math.min(endPos.dx, centerPos.dx) - 64,
      (endPos.dy + centerPos.dy) * 0.56,
    );

    Offset pos;
    double scale;
    double rot;

    if (elapsedMs < 340) {
      final t = (elapsedMs / 340.0).clamp(0.0, 1.0);
      final e = AppCurves.inOutCubic.transform(t);
      pos = _quadBezier(startPos, ctrlOut, centerPos, e);
      scale = baseScale * (1.0 + 1.75 * AppCurves.overshoot.transform(t));
      rot = -0.25 + e * 0.38;

      // Stardust trail along the launch arc.
      for (int i = 1; i <= 5; i++) {
        final tt = (e - i * 0.055).clamp(0.0, 1.0);
        final tp = _quadBezier(startPos, ctrlOut, centerPos, tt);
        final fade = (1.0 - i / 6.0) * t;
        canvas.drawCircle(
          tp,
          3.4 * fade,
          Paint()..color = AppColors.gold.withValues(alpha: 0.45 * fade),
        );
      }
    } else if (elapsedMs < 860) {
      final t = ((elapsedMs - 340.0) / 520.0).clamp(0.0, 1.0);
      pos = centerPos;
      final bounce = math.sin(t * math.pi * 2.5) * math.exp(-t * 3.5) * 0.38;
      scale = baseScale * (2.65 + bounce);
      rot =
          0.13 +
          AppCurves.overshoot.transform((t * 1.25).clamp(0.0, 1.0)) *
              math.pi *
              2;

      // Soft ambient radial bloom.
      final bloomR = 175.0 * (0.4 + t * 0.6);
      final bloomPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.gold.withValues(alpha: 0.24 * (1.0 - t)),
            accentColor.withValues(alpha: 0.16 * (1.0 - t)),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromCircle(center: centerPos, radius: bloomR));
      canvas.drawCircle(centerPos, bloomR, bloomPaint);

      // 3 harmonic wavy shockwave rings.
      for (int rIdx = 0; rIdx < 3; rIdx++) {
        final rt = t - rIdx * 0.14;
        if (rt > 0 && rt < 1) {
          final fade = 1.0 - rt;
          final radius = 26.0 + rt * (135.0 - rIdx * 18.0);
          final amp = (7.0 - rIdx * 1.5) * fade;
          final ringColor = rIdx == 0
              ? AppColors.gold.withValues(alpha: 0.72 * fade)
              : accentColor.withValues(alpha: 0.58 * fade);
          _drawWavyRing(
            canvas,
            centerPos,
            radius,
            amp,
            6,
            rt * 4.0 + rIdx,
            ringColor,
            2.2 - rIdx * 0.4,
          );
        }
      }

      // 14 orbiting mini-stars.
      for (final p in particles) {
        final dist = p.speed * (1.0 - math.pow(1.0 - t, 2.3));
        final a = p.angle + p.curl * t;
        final pt = Offset(
          centerPos.dx + math.cos(a) * dist,
          centerPos.dy + math.sin(a) * dist,
        );
        final fade = (1.0 - t * 1.08).clamp(0.0, 1.0);
        final col = p.warm
            ? AppColors.gold.withValues(alpha: fade)
            : Colors.white.withValues(alpha: fade);
        _drawStar(canvas, pt, p.size * (0.5 + 0.5 * fade), a + t * 3.0, col);
      }
    } else {
      final t = ((elapsedMs - 860.0) / 460.0).clamp(0.0, 1.0);
      final e = AppCurves.inOutCubic.transform(t);
      pos = _quadBezier(centerPos, ctrlIn, endPos, e);
      final settleBounce = t > 0.85
          ? math.sin((t - 0.85) * math.pi / 0.15) * 0.18
          : 0.0;
      scale = baseScale * (2.65 - 1.65 * e + settleBounce);
      rot = (1.0 - e) * 0.35;

      // Return trail.
      for (int i = 1; i <= 4; i++) {
        final tt = (e - i * 0.06).clamp(0.0, 1.0);
        final tp = _quadBezier(centerPos, ctrlIn, endPos, tt);
        final fade = (1.0 - i / 5.0) * (1.0 - t * 0.6);
        canvas.drawCircle(
          tp,
          2.6 * fade,
          Paint()..color = AppColors.gold.withValues(alpha: 0.35 * fade),
        );
      }

      // Magnetic dock ripple.
      if (t > 0.8) {
        final dt = (t - 0.8) / 0.2;
        _drawWavyRing(
          canvas,
          endPos,
          18.0 + dt * 22.0,
          2.5 * (1.0 - dt),
          5,
          dt * 3.0,
          Colors.white.withValues(alpha: 0.5 * (1.0 - dt)),
          1.8,
        );
      }
    }

    // Pulsing slot ring while away from home.
    if (elapsedMs < 1150) {
      final slotAlpha = 0.22 * (1.0 - (elapsedMs / 1150.0));
      canvas.drawCircle(
        endPos,
        21.0,
        Paint()
          ..color = Colors.white.withValues(alpha: slotAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    final glow = elapsedMs < 860 ? 0.85 : 0.35;
    _drawStar(canvas, pos, scale, rot, starColor, glowAlpha: glow);
  }

  @override
  bool shouldRepaint(covariant _LikeCelebrationPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.endPos != endPos;
}

class _DislikeRecoilPainter extends CustomPainter {
  _DislikeRecoilPainter({
    required this.progress,
    required this.center,
    required this.starSize,
    required this.fromColor,
    required this.toColor,
    required this.shards,
  });

  final double progress;
  final Offset center;
  final double starSize;
  final Color fromColor;
  final Color toColor;
  final List<_DislikeShard> shards;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final baseScale = starSize / 25.0;
    final dip = math.sin(t * math.pi) * 0.28;
    final scale = baseScale * (1.0 - dip);
    final rot = math.sin(t * math.pi * 2.5) * (1.0 - t) * -0.32;
    final color = Color.lerp(
      fromColor,
      toColor,
      AppCurves.inOutCubic.transform(t),
    )!;

    _drawStar(canvas, center, scale, rot, color);

    final ringR = 26.0 - t * 14.0;
    final ringAmp = 3.2 * (1.0 - t);
    _drawWavyRing(
      canvas,
      center,
      ringR,
      ringAmp,
      5,
      -t * 5.0,
      Colors.white.withValues(alpha: 0.34 * (1.0 - t)),
      1.5,
    );

    for (final s in shards) {
      final pt = Offset(
        center.dx + s.vx * t,
        center.dy + s.vy * t + 18.0 * t * t,
      );
      final fade = (1.0 - t * 1.15).clamp(0.0, 1.0);
      _drawStar(
        canvas,
        pt,
        s.size * (1.0 - 0.4 * t),
        t * 2.0,
        Colors.white.withValues(alpha: 0.45 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DislikeRecoilPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.center != center;
}

class LikedGlowPainter extends CustomPainter {
  final double progress;
  final List<double> randomAngles;
  final List<double> randomRadii;
  final List<double> randomSpeeds;

  LikedGlowPainter({
    required this.progress,
    required this.randomAngles,
    required this.randomRadii,
    required this.randomSpeeds,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0.0 || progress == 1.0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = 24.0 + progress * 10.0;
    final fade = 1.0 - progress;

    // Glowing circle stroke
    final circlePaint = Paint()
      ..color = Colors.yellow.withValues(alpha: 0.35 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
    canvas.drawCircle(center, baseRadius, circlePaint);

    final linePaint = Paint()
      ..color = Colors.yellow.withValues(alpha: 0.5 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, baseRadius, linePaint);
  }

  @override
  bool shouldRepaint(covariant LikedGlowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

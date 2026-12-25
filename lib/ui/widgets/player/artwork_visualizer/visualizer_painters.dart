part of 'artwork_visualizer.dart';

/// The effect's two colors: [a] leads (the artwork's/theme's primary), [b]
/// accompanies (its second color).
class _ScenePalette {
  final Color a;
  final Color b;

  const _ScenePalette(this.a, this.b);

  static _ScenePalette lerp(_ScenePalette x, _ScenePalette y, double t) =>
      _ScenePalette(Color.lerp(x.a, y.a, t)!, Color.lerp(x.b, y.b, t)!);

  @override
  bool operator ==(Object other) =>
      other is _ScenePalette && other.a == a && other.b == b;

  @override
  int get hashCode => Object.hash(a, b);
}

/// Mutable state shared between the ticker and the painters.
class _VisualizerScene {
  final VisualizerLevels levels = VisualizerLevels();
  late _ScenePalette palette;
  StyleVisualizerEffect? effect;
  double gain = 1;
  double radius = 12;
  BorderRadius resolvedRadius = const BorderRadius.all(Radius.circular(12));
  bool isCircle = false;
  bool light = false;

  RRect shapeRRect(Size size) => isCircle
      ? RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.shortestSide / 2),
        )
      : resolvedRadius.toRRect(Offset.zero & size);
}

/// Paints either the back layer (`front == false`) or clipped front layer
/// (`front == true`) for all 42 [StyleVisualizerEffect] variants.
class _VisualizerPainter extends CustomPainter {
  final _VisualizerScene scene;
  final StyleVisualizerEffect effect;
  final bool front;

  _VisualizerPainter({
    required this.scene,
    required this.effect,
    required this.front,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final Paint _paint = Paint();
  final Path _path = Path();

  static bool hasBack(StyleVisualizerEffect e) => switch (e) {
    StyleVisualizerEffect.glassPulse ||
    StyleVisualizerEffect.cornerSpark ||
    StyleVisualizerEffect.diagonalEqualizer ||
    StyleVisualizerEffect.horizonMist ||
    StyleVisualizerEffect.emberDrift ||
    StyleVisualizerEffect.silkVeil ||
    StyleVisualizerEffect.wavyRibbon ||
    StyleVisualizerEffect.wavyCrest ||
    StyleVisualizerEffect.scallopRipple ||
    StyleVisualizerEffect.scallopCurtain ||
    StyleVisualizerEffect.studioScope ||
    StyleVisualizerEffect.vistaAurora ||
    StyleVisualizerEffect.vistaCinema ||
    StyleVisualizerEffect.vistaSweep ||
    StyleVisualizerEffect.immersiveDepth ||
    StyleVisualizerEffect.immersiveWave => false,
    _ => true,
  };

  static bool hasFront(StyleVisualizerEffect e) => switch (e) {
    StyleVisualizerEffect.prismHalo ||
    StyleVisualizerEffect.cornerSpark ||
    StyleVisualizerEffect.glassPulse ||
    StyleVisualizerEffect.cardDeck ||
    StyleVisualizerEffect.cardBevel ||
    StyleVisualizerEffect.vinylGroove ||
    StyleVisualizerEffect.radialPulse ||
    StyleVisualizerEffect.cornerSweep ||
    StyleVisualizerEffect.diagonalEqualizer ||
    StyleVisualizerEffect.asymGlow ||
    StyleVisualizerEffect.horizonMist ||
    StyleVisualizerEffect.emberDrift ||
    StyleVisualizerEffect.silkVeil ||
    StyleVisualizerEffect.capsuleOrbit ||
    StyleVisualizerEffect.wavyRibbon ||
    StyleVisualizerEffect.wavyCrest ||
    StyleVisualizerEffect.scallopRipple ||
    StyleVisualizerEffect.scallopCurtain ||
    StyleVisualizerEffect.studioVu ||
    StyleVisualizerEffect.studioGrid ||
    StyleVisualizerEffect.studioScope ||
    StyleVisualizerEffect.vistaAurora ||
    StyleVisualizerEffect.vistaCinema ||
    StyleVisualizerEffect.vistaSweep ||
    StyleVisualizerEffect.immersivePulse ||
    StyleVisualizerEffect.immersiveDepth ||
    StyleVisualizerEffect.immersiveWave => true,
    _ => false,
  };

  void _drawInnerRim(Canvas canvas, Size size, {double width = 1.6}) {
    final double fade = scene.levels.presence;
    if (fade < 0.01) return;
    final double beat = (scene.levels.beat * scene.gain).clamp(0.0, 1.2);
    final RRect rrect = scene.shapeRRect(size).deflate(width * 0.5);
    _paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..maskFilter = null
      ..shader = ui.Gradient.sweep(
        size.center(Offset.zero),
        [
          scene.palette.a.withValues(alpha: (0.65 + 0.25 * beat) * fade),
          scene.palette.b.withValues(alpha: (0.42 + 0.2 * beat) * fade),
          Colors.white.withValues(alpha: (0.28 + 0.2 * beat) * fade),
          scene.palette.a.withValues(alpha: (0.65 + 0.25 * beat) * fade),
        ],
        const [0.0, 0.35, 0.66, 1.0],
        TileMode.clamp,
        0.0,
        math.pi * 2,
        Matrix4.rotationZ(scene.levels.flow * 0.65).storage,
      );
    canvas.drawRRect(rrect, _paint);
    _paint.shader = null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final levels = scene.levels;
    final double fade = levels.presence;
    if (fade < 0.01) return;
    final palette = scene.palette;
    final double w = size.width, h = size.height;
    final double side = size.shortestSide;
    final Offset center = size.center(Offset.zero);
    final double beat = (levels.beat * scene.gain).clamp(0.0, 1.2);
    final double bass = (levels.bass * scene.gain).clamp(0.0, 1.2);
    final double energy = (levels.energy * scene.gain).clamp(0.0, 1.2);
    // Energy- and beat-driven clock so slow songs drift and fast songs move.
    final double t = levels.flow;

    _paint
      ..maskFilter = null
      ..shader = null;

    switch (effect) {
      // -----------------------------------------------------------------------
      // CLASSIC
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.prismHalo:
        if (!front) {
          _paint.style = PaintingStyle.fill;
          for (int k = 0; k < 4; k++) {
            final double a = k * (math.pi / 2) + math.pi / 4 + t * 0.35;
            final double lvl = (levels.bandAt(k / 3) * scene.gain).clamp(
              0.0,
              1.1,
            );
            final double dist = side * (0.56 + 0.07 * lvl);
            final double sx = center.dx + math.cos(a) * dist;
            final double sy = center.dy + math.sin(a) * dist;
            canvas.save();
            canvas.translate(sx, sy);
            canvas.rotate(a);
            _paint.color = (k.isOdd ? palette.b : palette.a).withValues(
              alpha: (0.55 + 0.4 * lvl) * fade,
            );
            _path
              ..reset()
              ..moveTo(side * (0.055 + 0.04 * beat), 0)
              ..lineTo(-side * 0.035, side * 0.03)
              ..lineTo(-side * 0.035, -side * 0.03)
              ..close();
            canvas.drawPath(_path, _paint);
            canvas.restore();
          }
        } else {
          _drawInnerRim(canvas, size, width: 1.8);
        }

      case StyleVisualizerEffect.cornerSpark:
        if (!front) return;
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (side * 0.016).clamp(2.0, 3.5)
          ..color = palette.a.withValues(alpha: (0.55 + 0.45 * beat) * fade);
        final double len = side * (0.11 + 0.1 * beat);
        const double pad = 3;
        for (final (x, y, dx, dy) in [
          (pad, pad, 1.0, 1.0),
          (w - pad, pad, -1.0, 1.0),
          (pad, h - pad, 1.0, -1.0),
          (w - pad, h - pad, -1.0, -1.0),
        ]) {
          _path
            ..reset()
            ..moveTo(x + dx * len, y)
            ..lineTo(x, y)
            ..lineTo(x, y + dy * len);
          canvas.drawPath(_path, _paint);
        }
        _paint.style = PaintingStyle.fill;
        for (int i = 0; i < 16; i++) {
          final double lvl = (levels.bandAt(i / 15) * scene.gain).clamp(
            0.0,
            1.1,
          );
          final double x = side * 0.1 + (w - side * 0.2) * (i / 15);
          final double barH = side * (0.025 + 0.085 * lvl);
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: 0.85 * fade,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x - 1.5, h - 5 - barH, 3, barH),
              const Radius.circular(1.5),
            ),
            _paint,
          );
        }

      case StyleVisualizerEffect.glassPulse:
        if (!front) return;
        final double p = (t * 0.5) % 1.0;
        final double x0 = -w * 0.4 + p * (w * 1.8);
        final double high = (levels.bandAt(0.8) * scene.gain).clamp(0.0, 1.1);
        _paint
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(
            Offset(x0 - side * (0.18 + 0.14 * energy), 0),
            Offset(x0 + side * (0.18 + 0.14 * energy), h),
            [
              Colors.transparent,
              palette.a.withValues(
                alpha: (0.14 + 0.24 * beat + 0.16 * high) * fade,
              ),
              Colors.transparent,
            ],
            const [0.0, 0.5, 1.0],
          );
        canvas.drawRect(Offset.zero & size, _paint);
        _paint.shader = null;
        _drawInnerRim(canvas, size, width: 1.4 + 1.0 * bass);

      // -----------------------------------------------------------------------
      // ARC
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.archCrest:
        if (front) return;
        final double r = w / 2;
        final Offset ac = Offset(w / 2, h - r);
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (side * 0.016).clamp(2.0, 3.6);
        for (int i = 0; i < 24; i++) {
          final double u = i / 23;
          final double a = math.pi * (0.06 + 0.88 * u);
          final double lvl = (levels.bandAt((2 * u - 1).abs()) * scene.gain)
              .clamp(0.0, 1.1);
          final double r0 = r + side * 0.025;
          final double r1 = r0 + side * (0.025 + 0.095 * lvl);
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: (0.5 + 0.5 * lvl) * fade,
          );
          canvas.drawLine(
            Offset(ac.dx + math.cos(a) * r0, ac.dy + math.sin(a) * r0),
            Offset(ac.dx + math.cos(a) * r1, ac.dy + math.sin(a) * r1),
            _paint,
          );
        }

      case StyleVisualizerEffect.archCrown:
        if (front) return;
        final double r = w / 2;
        final Offset ac = Offset(w / 2, h - r);
        final double mid = (levels.bandAt(0.45) * scene.gain).clamp(0.0, 1.1);
        final double high = (levels.bandAt(0.85) * scene.gain).clamp(0.0, 1.1);
        _paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 + 1.8 * bass
          ..color = palette.a.withValues(alpha: (0.2 + 0.45 * energy) * fade);
        canvas.drawArc(
          Rect.fromCircle(center: ac, radius: r + side * (0.045 + 0.03 * bass)),
          math.pi * 0.05,
          math.pi * 0.9,
          false,
          _paint,
        );
        _paint.style = PaintingStyle.fill;
        for (int k = 0; k < 2; k++) {
          final double lvl = k == 0 ? mid : high;
          final double a =
              math.pi * (0.5 + 0.44 * math.sin(t * 1.4 + k * math.pi));
          _paint.color = (k == 0 ? palette.a : palette.b).withValues(
            alpha: (0.65 + 0.35 * lvl) * fade,
          );
          canvas.drawCircle(
            Offset(
              ac.dx + math.cos(a) * (r + side * (0.045 + 0.03 * bass)),
              ac.dy + math.sin(a) * (r + side * (0.045 + 0.03 * bass)),
            ),
            side * (0.02 + 0.022 * lvl + 0.016 * beat),
            _paint,
          );
        }

      case StyleVisualizerEffect.archEcho:
        if (front) return;
        final RRect base = scene.shapeRRect(size);
        _paint.style = PaintingStyle.stroke;
        for (int e = 0; e < 3; e++) {
          final double lvl = (levels.bandAt(e / 2) * scene.gain).clamp(
            0.0,
            1.1,
          );
          final double p = (t * 0.5 + e * 0.33) % 1.0;
          _paint
            ..strokeWidth = 1.4 + 2.4 * lvl
            ..color = (e.isOdd ? palette.b : palette.a).withValues(
              alpha: (1 - p) * (0.28 + 0.55 * lvl + 0.25 * beat) * fade,
            );
          canvas.drawRRect(
            base.inflate(
              side * (0.02 + (0.09 + 0.05 * bass) * p + 0.02 * beat),
            ),
            _paint,
          );
        }

      // -----------------------------------------------------------------------
      // CARD
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.cardDeck:
        if (front) {
          _drawInnerRim(canvas, size, width: 1.4 + 1.0 * beat);
          return;
        }
        final RRect base = scene.shapeRRect(size);
        for (int i = 3; i >= 1; i--) {
          final double lvl = (levels.bandAt((i - 1) / 2) * scene.gain).clamp(
            0.0,
            1.1,
          );
          canvas.save();
          canvas.translate(
            center.dx,
            center.dy + i * side * (0.022 + 0.036 * lvl + 0.018 * beat),
          );
          canvas.rotate((i.isOdd ? 1 : -1) * (0.035 * i + 0.04 * lvl));
          canvas.translate(-center.dx, -center.dy);
          final RRect card = base.deflate(side * 0.018 * i);
          _paint
            ..style = PaintingStyle.fill
            ..color = (i.isOdd ? palette.a : palette.b).withValues(
              alpha: (0.22 / i + 0.24 * lvl + 0.1 * beat) * fade,
            );
          canvas.drawRRect(card, _paint);
          _paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0 + 0.8 * lvl
            ..color = Colors.white.withValues(
              alpha: (0.14 + 0.16 * lvl) * fade,
            );
          canvas.drawRRect(card, _paint);
          canvas.restore();
        }

      case StyleVisualizerEffect.cardBevel:
        if (front) {
          _drawInnerRim(canvas, size, width: 1.8 + 1.0 * beat);
          return;
        }
        final double lowSlide = side * (0.028 + 0.085 * bass + 0.03 * beat);
        final double highSlide =
            side * (0.028 + 0.085 * levels.bandAt(0.75) + 0.03 * beat);
        final RRect rrect = scene.shapeRRect(size).deflate(side * 0.05);
        _paint.style = PaintingStyle.fill;
        _paint.color = palette.a.withValues(alpha: (0.34 + 0.28 * bass) * fade);
        canvas.drawRRect(rrect.shift(Offset(-lowSlide, 0)), _paint);
        _paint.color = palette.b.withValues(
          alpha: (0.34 + 0.28 * levels.bandAt(0.75)) * fade,
        );
        canvas.drawRRect(rrect.shift(Offset(highSlide, 0)), _paint);

      case StyleVisualizerEffect.cardFloat:
        if (front) return;
        final RRect base = scene.shapeRRect(size);
        _paint.style = PaintingStyle.stroke;
        for (int i = 1; i <= 3; i++) {
          final double lvl = (levels.bandAt((i - 1) / 2) * scene.gain).clamp(
            0.0,
            1.1,
          );
          final double off = i * side * (0.02 + 0.038 * lvl + 0.012 * beat);
          _paint
            ..strokeWidth = 1.4 + 1.6 * lvl
            ..color = (i.isOdd ? palette.a : palette.b).withValues(
              alpha: (0.38 + 0.5 * lvl - i * 0.08) * fade,
            );
          canvas.drawRRect(
            base.inflate(off * 0.5).shift(Offset(0, off * 0.5)),
            _paint,
          );
        }

      // -----------------------------------------------------------------------
      // DISC
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.vinylGroove:
        final double r = side / 2;
        if (!front) {
          _paint
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = (side * 0.015).clamp(1.8, 3.2);
          for (int i = 0; i < 48; i++) {
            final double a = (i / 48) * math.pi * 2 + t * 0.42;
            // Two mirrored full-spectrum sweeps (0..1 -> 1..0) instead of 4-fold repeat.
            final double u = (i % 24) / 23;
            final double mirrored = u <= 0.5 ? u * 2 : (1 - u) * 2;
            final double lvl = (levels.bandAt(mirrored) * scene.gain).clamp(
              0.0,
              1.1,
            );
            final double r0 = r + side * (0.02 + 0.015 * beat);
            final double r1 = r0 + side * (0.018 + 0.105 * lvl);
            _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
              alpha: (0.4 + 0.6 * lvl) * fade,
            );
            canvas.drawLine(
              Offset(
                center.dx + math.cos(a) * r0,
                center.dy + math.sin(a) * r0,
              ),
              Offset(
                center.dx + math.cos(a) * r1,
                center.dy + math.sin(a) * r1,
              ),
              _paint,
            );
          }
        } else {
          _paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..color = Colors.white.withValues(alpha: 0.14 * fade);
          for (int g = 1; g <= 4; g++) {
            canvas.drawCircle(center, r * (0.38 + g * 0.13), _paint);
          }
          _paint
            ..strokeWidth = side * (0.032 + 0.022 * bass)
            ..color = palette.a.withValues(alpha: (0.24 + 0.35 * beat) * fade);
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: r * 0.84),
            t * 0.9,
            math.pi * (0.35 + 0.25 * energy),
            false,
            _paint,
          );
        }

      case StyleVisualizerEffect.strobeRing:
        if (front) return;
        final double r = side / 2;
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (int k = 0; k < 3; k++) {
          final double lvl = (levels.bandAt(k / 2) * scene.gain).clamp(
            0.0,
            1.1,
          );
          _paint
            ..strokeWidth = (side * (0.016 + 0.014 * lvl)).clamp(2.0, 5.2)
            ..color = (k.isOdd ? palette.b : palette.a).withValues(
              alpha: (0.38 + 0.58 * lvl) * fade,
            );
          final double s = t * (k.isOdd ? -1.15 : 1.15) + k * 2.1;
          canvas.drawArc(
            Rect.fromCircle(
              center: center,
              radius: r + side * (0.035 + k * 0.036 + 0.028 * lvl),
            ),
            s,
            math.pi * (0.22 + 0.38 * lvl + 0.18 * beat),
            false,
            _paint,
          );
        }

      case StyleVisualizerEffect.radialPulse:
        final double r = side / 2;
        if (!front) {
          _paint.style = PaintingStyle.stroke;
          for (int k = 0; k < 3; k++) {
            final double lvl = (levels.bandAt(k / 2) * scene.gain).clamp(
              0.0,
              1.1,
            );
            final double p = (t * 0.58 + k * 0.33) % 1.0;
            _paint
              ..strokeWidth = 1.6 + 2.6 * lvl
              ..color = (k.isOdd ? palette.b : palette.a).withValues(
                alpha: (1 - p) * (0.28 + 0.58 * lvl + 0.25 * beat) * fade,
              );
            canvas.drawCircle(
              center,
              r + side * ((0.14 + 0.06 * bass) * p + 0.025 * beat),
              _paint,
            );
          }
        } else {
          _paint
            ..style = PaintingStyle.fill
            ..color = palette.a.withValues(
              alpha: (0.28 + 0.52 * beat + 0.15 * bass) * fade,
            );
          canvas.drawCircle(
            center,
            side * (0.045 + 0.055 * beat + 0.02 * bass),
            _paint,
          );
        }

      // -----------------------------------------------------------------------
      // ASYMMETRIC
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.cornerSweep:
        if (!front) return;
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (side * 0.016).clamp(2.0, 3.8);
        for (int i = 0; i < 6; i++) {
          final double lvl = (levels.bandAt(i / 5) * scene.gain).clamp(
            0.0,
            1.1,
          );
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: (0.45 + 0.55 * lvl) * fade,
          );
          canvas.drawArc(
            Rect.fromCircle(
              center: Offset(w, h),
              radius: side * (0.12 + i * 0.055 + 0.035 * beat),
            ),
            math.pi,
            math.pi * 0.5,
            false,
            _paint,
          );
        }

      case StyleVisualizerEffect.diagonalEqualizer:
        if (!front) return;
        _paint.style = PaintingStyle.fill;
        final double barW = (side * 0.035).clamp(3.0, 7.0);
        for (int i = 0; i < 11; i++) {
          final double lvl = (levels.bandAt(i / 10) * scene.gain).clamp(
            0.0,
            1.1,
          );
          final double x = w - side * 0.09 - i * barW * 1.8;
          final double barH = side * (0.05 + 0.21 * lvl);
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: 0.9 * fade,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, h - barH - 6, barW, barH),
              Radius.circular(barW / 2),
            ),
            _paint,
          );
        }

      case StyleVisualizerEffect.asymGlow:
        if (front) {
          _drawInnerRim(canvas, size, width: 2.0 + 1.2 * beat);
          return;
        }
        final RRect base = scene.shapeRRect(size);
        _paint.style = PaintingStyle.stroke;
        for (int k = 1; k <= 2; k++) {
          final double lvl = (k == 1 ? bass : levels.bandAt(0.75)).clamp(
            0.0,
            1.1,
          );
          final double exp = k * side * (0.026 + 0.045 * lvl + 0.025 * beat);
          _paint
            ..strokeWidth = 1.8 + 2.0 * lvl
            ..color = (k == 1 ? palette.a : palette.b).withValues(
              alpha: (0.38 + 0.48 * lvl - k * 0.1) * fade,
            );
          canvas.drawRRect(base.inflate(exp), _paint);
        }

      // -----------------------------------------------------------------------
      // FULL BLEED
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.horizonMist:
      case StyleVisualizerEffect.emberDrift:
        if (!front) return;
        _paint
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(Offset(0, h * 0.5), Offset(0, h), [
            Colors.transparent,
            palette.a.withValues(alpha: (0.42 + 0.25 * bass) * fade),
          ]);
        canvas.drawRect(Rect.fromLTRB(0, h * 0.5, w, h), _paint);
        _paint.shader = null;
        final int count = effect == StyleVisualizerEffect.emberDrift ? 32 : 18;
        for (int i = 0; i < count; i++) {
          final double seed = (i * 0.6180339887) % 1.0;
          final double rise = (t * (0.22 + 0.18 * seed) + seed) % 1.0;
          final double x = w * (0.06 + 0.88 * seed);
          final double y = h * (1.0 - rise * 0.55);
          final double lvl = (levels.bandAt((2 * seed - 1).abs()) * scene.gain)
              .clamp(0.0, 1.0);
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: (1 - rise) * (0.5 + 0.5 * lvl) * fade,
          );
          canvas.drawCircle(
            Offset(x, y),
            (side * (0.008 + 0.012 * lvl)).clamp(1.5, 4.5),
            _paint,
          );
        }

      case StyleVisualizerEffect.silkVeil:
        if (!front) return;
        _paint.style = PaintingStyle.fill;
        for (int l = 0; l < 3; l++) {
          final double bandLvl = (levels.bandAt(l / 2) * scene.gain).clamp(
            0.0,
            1.1,
          );
          _path
            ..reset()
            ..moveTo(0, h);
          for (int j = 0; j <= 24; j++) {
            final double u = j / 24;
            final double local = (levels.bandAt((2 * u - 1).abs()) * scene.gain)
                .clamp(0.0, 1.1);
            final double y =
                h * (0.68 + l * 0.08 - 0.05 * bandLvl) +
                math.sin(u * 5 + t * (1.3 + l * 0.45)) *
                    side *
                    (0.02 + 0.085 * local);
            _path.lineTo(w * u, y);
          }
          _path
            ..lineTo(w, h)
            ..close();
          _paint.color = (l.isOdd ? palette.b : palette.a).withValues(
            alpha: (0.22 + 0.16 * bandLvl + 0.08 * l) * fade,
          );
          canvas.drawPath(_path, _paint);
        }

      // -----------------------------------------------------------------------
      // CAPSULE
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.capsuleOrbit:
        if (!front) return;
        _drawInnerRim(canvas, size, width: 1.6 + 1.2 * bass);
        _paint.style = PaintingStyle.fill;
        for (int k = 0; k < 2; k++) {
          final double dir = k == 0 ? 1.0 : -1.0;
          final double lvl = (levels.bandAt(k == 0 ? 0.12 : 0.72) * scene.gain)
              .clamp(0.0, 1.1);
          final double baseT = t * 0.36 * dir + k * 0.5;
          for (int tr = 0; tr < 6; tr++) {
            final double a =
                (baseT - tr * (0.014 + 0.016 * lvl) * dir) * math.pi * 2;
            final double px = w / 2 + math.cos(a) * (w * 0.46);
            final double py = h / 2 + math.sin(a) * (h * 0.46);
            _paint.color = (k == 1 ? palette.b : palette.a).withValues(
              alpha: (1 - tr / 6) * (0.45 + 0.5 * lvl) * fade,
            );
            canvas.drawCircle(
              Offset(px, py),
              side *
                  ((0.02 + 0.014 * lvl - tr * 0.0025) +
                      (tr == 0 ? 0.016 * beat : 0)),
              _paint,
            );
          }
        }

      case StyleVisualizerEffect.capsuleNeon:
        if (front) return;
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (side * 0.018).clamp(2.2, 4.0);
        for (int s = 0; s < 2; s++) {
          for (int i = 0; i < 9; i++) {
            final double u = (i / 8) - 0.5;
            final double a = u * math.pi * 0.65 + (s == 1 ? 0 : math.pi);
            final double lvl = (levels.bandAt(u.abs() * 2) * scene.gain).clamp(
              0.0,
              1.1,
            );
            final double r0 = side * 0.5 + side * 0.025;
            final double r1 = r0 + side * (0.025 + 0.085 * lvl);
            _paint.color = (s == 1 ? palette.b : palette.a).withValues(
              alpha: (0.5 + 0.5 * lvl) * fade,
            );
            canvas.drawLine(
              Offset(
                center.dx + math.cos(a) * r0,
                center.dy + math.sin(a) * r0,
              ),
              Offset(
                center.dx + math.cos(a) * r1,
                center.dy + math.sin(a) * r1,
              ),
              _paint,
            );
          }
        }

      case StyleVisualizerEffect.capsuleHalo:
        if (front) return;
        final RRect base = scene
            .shapeRRect(size)
            .inflate(side * (0.028 + 0.04 * bass + 0.02 * beat));
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.8 + 2.6 * bass
          ..color = palette.a.withValues(
            alpha: (0.4 + 0.55 * beat + 0.15 * energy) * fade,
          );
        canvas.drawRRect(base, _paint);

      // -----------------------------------------------------------------------
      // M3 WAVY
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.wavyRibbon:
      case StyleVisualizerEffect.wavyCrest:
        if (!front) return;
        final int ribbons = effect == StyleVisualizerEffect.wavyRibbon ? 3 : 2;
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (int r = 0; r < ribbons; r++) {
          _path.reset();
          for (int j = 0; j <= 28; j++) {
            final double u = j / 28;
            final double lvl = (levels.bandAt((2 * u - 1).abs()) * scene.gain)
                .clamp(0.0, 1.1);
            final double y =
                h * (0.64 + r * 0.09) +
                math.sin(u * math.pi * (3 + r) + t * (1.6 + r * 0.4)) *
                    side *
                    (0.024 + 0.075 * lvl);
            if (j == 0) {
              _path.moveTo(0, y);
            } else {
              _path.lineTo(w * u, y);
            }
          }
          _paint
            ..strokeWidth = (side * (0.016 - r * 0.002)).clamp(1.6, 4.0)
            ..color = (r.isOdd ? palette.b : palette.a).withValues(
              alpha: (0.9 - r * 0.16) * fade,
            );
          canvas.drawPath(_path, _paint);
        }

      case StyleVisualizerEffect.wavyContour:
        if (front) return;
        final RRect base = scene.shapeRRect(size);
        _paint.style = PaintingStyle.stroke;
        for (int k = 0; k < 3; k++) {
          final double lvl = (levels.bandAt(k / 2) * scene.gain).clamp(
            0.0,
            1.1,
          );
          final double p = (t * 0.48 + k * 0.33) % 1.0;
          _paint
            ..strokeWidth = 1.4 + 2.5 * lvl
            ..color = (k.isOdd ? palette.b : palette.a).withValues(
              alpha: (1 - p) * (0.28 + 0.58 * lvl + 0.2 * beat) * fade,
            );
          canvas.drawRRect(
            base.inflate(side * ((0.09 + 0.05 * bass) * p + 0.02 * lvl)),
            _paint,
          );
        }

      // -----------------------------------------------------------------------
      // M3 SCALLOP
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.scallopRipple:
        if (!front) return;
        _paint.style = PaintingStyle.fill;
        for (int i = 0; i < 5; i++) {
          final double u = (i + 0.5) / 5;
          final double lvl = (levels.bandAt((2 * u - 1).abs()) * scene.gain)
              .clamp(0.0, 1.1);
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: (0.6 + 0.4 * lvl) * fade,
          );
          canvas.drawCircle(
            Offset(w * u, h * (0.8 - 0.14 * lvl)),
            side * (0.024 + 0.02 * lvl),
            _paint,
          );
        }

      case StyleVisualizerEffect.scallopCurtain:
        if (!front) return;
        _paint.style = PaintingStyle.fill;
        final double colW = side * 0.11;
        for (int i = 0; i < 5; i++) {
          final double u = (i + 0.5) / 5;
          final double lvl = (levels.bandAt((2 * u - 1).abs()) * scene.gain)
              .clamp(0.0, 1.1);
          final double x = w * u;
          final Color col = i.isOdd ? palette.a : palette.b;
          _paint.shader = ui.Gradient.linear(
            Offset(x, h * 0.45),
            Offset(x, h),
            [
              Colors.transparent,
              col.withValues(alpha: (0.4 + 0.45 * lvl) * fade),
            ],
          );
          canvas.drawRect(
            Rect.fromLTWH(x - colW / 2, h * (0.5 - 0.15 * lvl), colW, h * 0.55),
            _paint,
          );
        }
        _paint.shader = null;

      case StyleVisualizerEffect.scallopDrop:
        if (front) return;
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (side * 0.018).clamp(2.2, 4.0);
        for (int i = 0; i < 5; i++) {
          final double u = (i + 0.5) / 5;
          final double lvl = (levels.bandAt((2 * u - 1).abs()) * scene.gain)
              .clamp(0.0, 1.1);
          final double x = w * u;
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: 0.9 * fade,
          );
          canvas.drawLine(
            Offset(x, h - side * 0.08),
            Offset(x, h - side * 0.04 + side * 0.11 * lvl),
            _paint,
          );
        }

      // -----------------------------------------------------------------------
      // M3 CLOVER
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.cloverBloom:
      case StyleVisualizerEffect.cloverSpin:
        if (front) return;
        final double spin =
            t * (effect == StyleVisualizerEffect.cloverSpin ? 0.85 : 0.28);
        for (int p = 0; p < 4; p++) {
          final double a = spin + p * (math.pi / 2) + math.pi / 4;
          final double lvl = (levels.bandAt(p / 3) * scene.gain).clamp(
            0.0,
            1.1,
          );
          final double dist = side * (0.42 + 0.08 * beat + 0.05 * lvl);
          final Offset pos = Offset(
            center.dx + math.cos(a) * dist,
            center.dy + math.sin(a) * dist,
          );
          final Color col = p.isOdd ? palette.b : palette.a;
          _paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = col.withValues(alpha: (0.55 + 0.45 * lvl) * fade);
          canvas.drawCircle(pos, side * (0.06 + 0.05 * lvl), _paint);
          _paint
            ..style = PaintingStyle.fill
            ..color = col.withValues(alpha: 0.85 * fade);
          canvas.drawCircle(pos, side * (0.022 + 0.016 * beat), _paint);
        }

      case StyleVisualizerEffect.cloverPulse:
        if (front) return;
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
        for (int p = 0; p < 4; p++) {
          final double a0 = p * (math.pi / 2) + 0.15;
          final double lvl = (levels.bandAt(p / 3) * scene.gain).clamp(
            0.0,
            1.1,
          );
          _paint
            ..strokeWidth = (side * (0.018 + 0.018 * lvl)).clamp(2.2, 5.5)
            ..color = (p.isOdd ? palette.b : palette.a).withValues(
              alpha: (0.55 + 0.45 * lvl) * fade,
            );
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: side * (0.52 + 0.05 * lvl)),
            a0,
            math.pi * 0.35,
            false,
            _paint,
          );
        }

      // -----------------------------------------------------------------------
      // M3 BURST
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.starburstRays:
      case StyleVisualizerEffect.burstSparks:
        if (front) return;
        const int rays = 16;
        _paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (side * 0.018).clamp(2.2, 4.5);
        for (int i = 0; i < rays; i++) {
          final double a = (i / rays) * math.pi * 2 + t * 0.22;
          // 8 mirrored bands across 16 rays instead of repeating 4 bands.
          final double u = (i % 8) / 7;
          final double lvl = (levels.bandAt(u) * scene.gain).clamp(0.0, 1.1);
          final double r0 = side * 0.46;
          final double r1 = side * (0.5 + 0.18 * lvl + 0.06 * beat);
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: (0.45 + 0.55 * lvl) * fade,
          );
          canvas.drawLine(
            Offset(center.dx + math.cos(a) * r0, center.dy + math.sin(a) * r0),
            Offset(center.dx + math.cos(a) * r1, center.dy + math.sin(a) * r1),
            _paint,
          );
          if (effect == StyleVisualizerEffect.burstSparks) {
            _paint
              ..style = PaintingStyle.fill
              ..color = Colors.white.withValues(
                alpha: (0.4 + 0.55 * lvl) * fade,
              );
            canvas.drawCircle(
              Offset(
                center.dx + math.cos(a) * (r1 + 4),
                center.dy + math.sin(a) * (r1 + 4),
              ),
              1.6 + 1.8 * lvl,
              _paint,
            );
            _paint.style = PaintingStyle.stroke;
          }
        }

      case StyleVisualizerEffect.burstCorona:
        if (front) return;
        _paint.style = PaintingStyle.stroke;
        for (int ring = 0; ring < 2; ring++) {
          final double p = (t * 0.52 + ring * 0.5) % 1.0;
          _path.reset();
          const int pts = 24;
          for (int i = 0; i <= pts; i++) {
            final double u = (i % 12) / 11;
            final double lvl = (levels.bandAt(u) * scene.gain).clamp(0.0, 1.1);
            final double a = (i / pts) * math.pi * 2 + t * 0.2;
            final double spike = i.isEven
                ? 1.04 + 0.2 * lvl
                : 0.94 - 0.04 * beat;
            final double r =
                side * (0.46 + (0.16 + 0.06 * bass) * p + 0.02 * beat) * spike;
            final double x = center.dx + math.cos(a) * r;
            final double y = center.dy + math.sin(a) * r;
            if (i == 0) {
              _path.moveTo(x, y);
            } else {
              _path.lineTo(x, y);
            }
          }
          _paint
            ..strokeWidth = 1.4 + 2.2 * energy
            ..color = (ring == 1 ? palette.b : palette.a).withValues(
              alpha: (1 - p) * (0.3 + 0.55 * energy + 0.2 * beat) * fade,
            );
          canvas.drawPath(_path, _paint);
        }

      // -----------------------------------------------------------------------
      // STUDIO
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.studioVu:
        if (front) {
          _drawInnerRim(canvas, size, width: 1.3);
          return;
        }
        const int segs = 12;
        final double segH = (h * 0.72) / segs;
        final double barW = (side * 0.025).clamp(3.0, 6.0);
        _paint.style = PaintingStyle.fill;
        for (int ch = 0; ch < 2; ch++) {
          final double x = ch == 0 ? -barW * 2.2 : w + barW * 1.2;
          // True stereo L/R RMS channels (not bass/energy proxies).
          final double lvl =
              ((ch == 0 ? levels.left : levels.right) * scene.gain).clamp(
                0.0,
                1.0,
              );
          final int lit = (lvl * segs).ceil();
          for (int s = 0; s < segs; s++) {
            final double y = h * 0.86 - (s + 1) * segH;
            _paint.color = (s > 8 ? palette.b : palette.a).withValues(
              alpha: (s < lit ? 0.95 : 0.14) * fade,
            );
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(x, y, barW, segH * 0.68),
                Radius.circular(barW / 2),
              ),
              _paint,
            );
          }
        }

      case StyleVisualizerEffect.studioGrid:
        if (front) {
          _drawInnerRim(canvas, size, width: 1.6);
          return;
        }
        _paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;
        for (int i = 0; i <= 12; i++) {
          final double lvl = (levels.bandAt(i / 12) * scene.gain).clamp(
            0.0,
            1.1,
          );
          final double len = side * (0.022 + 0.045 * lvl);
          final double x = side * 0.08 + (w - side * 0.16) * (i / 12);
          _paint.color = (i.isOdd ? palette.a : palette.b).withValues(
            alpha: 0.85 * fade,
          );
          canvas.drawLine(Offset(x, -3), Offset(x, -3 - len), _paint);
          canvas.drawLine(Offset(x, h + 3), Offset(x, h + 3 + len), _paint);
        }

      case StyleVisualizerEffect.studioScope:
        if (!front) return;
        final wave = levels.wave;
        _path.reset();
        final double amp = side * 0.16 * scene.gain;
        for (int j = 0; j < wave.length; j++) {
          final double u = j / (wave.length - 1);
          final double sample = wave[j].clamp(-1.0, 1.0);
          final double y = h * 0.83 + sample * amp;
          final double x = side * 0.06 + (w - side * 0.12) * u;
          if (j == 0) {
            _path.moveTo(x, y);
          } else {
            _path.lineTo(x, y);
          }
        }
        _paint
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.2
          ..color = palette.a.withValues(alpha: (0.72 + 0.25 * energy) * fade);
        canvas.drawPath(_path, _paint);

      // -----------------------------------------------------------------------
      // VISTA
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.vistaAurora:
        if (!front) return;
        final double shift = (0.5 + 0.36 * (levels.tone - 0.5) * 2).clamp(
          0.15,
          0.85,
        );
        _paint
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(
            Offset(0, h * (0.72 - 0.06 * bass)),
            Offset(w, h),
            [
              palette.a.withValues(alpha: (0.2 + 0.34 * bass) * fade),
              palette.b.withValues(alpha: (0.32 + 0.42 * energy) * fade),
              palette.a.withValues(
                alpha: (0.2 + 0.34 * levels.bandAt(0.85)) * fade,
              ),
            ],
            [0.0, shift, 1.0],
          );
        canvas.drawRect(
          Rect.fromLTRB(0, h * (0.72 - 0.06 * bass), w, h),
          _paint,
        );
        _paint
          ..shader = null
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4 + 1.4 * beat
          ..color = Colors.white.withValues(alpha: (0.22 + 0.45 * beat) * fade);
        canvas.drawLine(
          Offset(0, h * (0.72 - 0.06 * bass)),
          Offset(w, h * (0.72 - 0.06 * bass)),
          _paint,
        );

      case StyleVisualizerEffect.vistaCinema:
        if (!front) return;
        final double barH = side * (0.045 + 0.075 * bass + 0.025 * beat);
        _paint.style = PaintingStyle.fill;
        _paint.color = palette.a.withValues(alpha: (0.5 + 0.3 * energy) * fade);
        canvas.drawRect(Rect.fromLTWH(0, 0, w, barH), _paint);
        _paint.color = palette.b.withValues(alpha: (0.5 + 0.3 * energy) * fade);
        canvas.drawRect(Rect.fromLTWH(0, h - barH, w, barH), _paint);

      case StyleVisualizerEffect.vistaSweep:
        if (!front) return;
        final double x =
            (0.15 + 0.7 * levels.tone).clamp(0.1, 0.9) * w +
            math.sin(t * 0.7) * w * 0.08;
        final double sweepW = side * (0.14 + 0.18 * energy + 0.08 * beat);
        _paint
          ..style = PaintingStyle.fill
          ..shader = ui.Gradient.linear(
            Offset(x - sweepW, 0),
            Offset(x + sweepW, 0),
            [
              Colors.transparent,
              palette.b.withValues(
                alpha: (0.18 + 0.32 * energy + 0.3 * beat) * fade,
              ),
              Colors.transparent,
            ],
            const [0.0, 0.5, 1.0],
          );
        canvas.drawRect(Offset.zero & size, _paint);
        _paint.shader = null;

      // -----------------------------------------------------------------------
      // IMMERSIVE
      // -----------------------------------------------------------------------
      case StyleVisualizerEffect.immersivePulse:
        final RRect base = scene.shapeRRect(size);
        if (!front) {
          _paint.style = PaintingStyle.stroke;
          for (int k = 0; k < 3; k++) {
            final double lvl = (levels.bandAt(k / 2) * scene.gain).clamp(
              0.0,
              1.1,
            );
            final double p = (t * 0.48 + k * 0.33) % 1.0;
            _paint
              ..strokeWidth = 1.6 + 2.4 * lvl
              ..color = (k.isOdd ? palette.b : palette.a).withValues(
                alpha: (1 - p) * (0.3 + 0.55 * lvl + 0.25 * beat) * fade,
              );
            canvas.drawRRect(
              base.inflate(side * ((0.12 + 0.05 * bass) * p + 0.02 * beat)),
              _paint,
            );
          }
        } else {
          _paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = side * (0.015 + 0.028 * beat)
            ..color = palette.a.withValues(alpha: (0.24 + 0.42 * beat) * fade);
          canvas.drawRRect(base, _paint);
        }

      case StyleVisualizerEffect.immersiveDepth:
        if (!front) return;
        _paint.style = PaintingStyle.fill;
        final corners = [Offset.zero, Offset(w, 0), Offset(0, h), Offset(w, h)];
        for (int idx = 0; idx < 4; idx++) {
          final double lvl = (levels.bandAt(idx / 3) * scene.gain).clamp(
            0.0,
            1.1,
          );
          final Offset c = corners[idx];
          _paint.shader = ui.Gradient.radial(c, side * (0.2 + 0.22 * lvl), [
            (idx.isOdd ? palette.b : palette.a).withValues(
              alpha: (0.2 + 0.5 * lvl) * fade,
            ),
            Colors.transparent,
          ]);
          canvas.drawRect(Offset.zero & size, _paint);
        }
        _paint.shader = null;

      case StyleVisualizerEffect.immersiveWave:
        if (!front) return;
        _paint.style = PaintingStyle.fill;
        final double step = (side * 0.13).clamp(16.0, 26.0);
        for (double gx = step; gx < w; gx += step) {
          for (double gy = step; gy < h; gy += step) {
            final double d = ((Offset(gx, gy) - center).distance / (side * 0.7))
                .clamp(0.0, 1.0);
            final double lvl = (levels.bandAt(d) * scene.gain).clamp(0.0, 1.1);
            final double wave = 0.5 + 0.5 * math.sin(d * 8 - t * 3.6);
            _paint.color = (d < 0.5 ? palette.a : palette.b).withValues(
              alpha: (0.18 + 0.7 * wave * lvl + 0.2 * beat) * fade,
            );
            canvas.drawCircle(
              Offset(gx, gy),
              1.2 + 2.8 * lvl * (0.4 + 0.6 * wave) + 0.8 * beat,
              _paint,
            );
          }
        }
    }
  }

  @override
  bool shouldRepaint(_VisualizerPainter oldDelegate) =>
      oldDelegate.effect != effect ||
      oldDelegate.front != front ||
      oldDelegate.scene != scene;
}

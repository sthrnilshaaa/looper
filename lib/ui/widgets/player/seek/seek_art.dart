import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:looper_player/features/settings/domain/progress_bar_style.dart';

import 'song_ground.dart';

/// Everything a seek bar draws from, for one frame.
class SeekMoment {
  SeekMoment(this.ground);

  SongGround ground;

  /// The position, `[0, 1]`; follows the finger and eases over jumps.
  double f = 0;

  /// How fast [f] is being moved by a drag or a jump, bars a second.
  double speed = 0;

  bool playing = false;
  bool dragging = false;

  /// Animations are turned off: only the position moves.
  bool still = false;

  /// Strength of a beat landing in this frame, 0 = none.
  double hit = 0;

  /// The beat falling away since, and the bass.
  double beat = 0;
  double bass = 0;

  /// Seconds of motion, and 1 while playing easing to 0 on pause.
  double time = 0;
  double alive = 0;

  /// Length of the song in seconds.
  double length = 200;

  Color color = Colors.white;

  /// Opacity of what's still to come.
  double dim = 0.26;

  static const Color ink = Colors.white;
  static const Color hole = Color(0xFF161616);
}

/// One of the animated seek bars. The same drawings as the web preview in
/// docs/progress-bars (bars.js), which is the place to try changes.
///
/// Units are dp with y = 0 in the middle of the bar. Nothing paints above
/// -24 or below +15, the room the players leave around it.
abstract class SeekArt {
  static SeekArt? of(ProgressBarDesign design) => switch (design) {
    ProgressBarDesign.marble => _Marble(),
    ProgressBarDesign.constellation => _Constellation(),
    ProgressBarDesign.tide => _Tide(),
    ProgressBarDesign.chapters => _Chapters(),
    ProgressBarDesign.skyline => _Skyline(),
    ProgressBarDesign.zip => _Zip(),
    ProgressBarDesign.slinky => _Slinky(),
    ProgressBarDesign.meadow => _Meadow(),
    _ => null,
  };

  void step(double dt, SeekMoment m);
  void paint(Canvas c, double w, SeekMoment m);
}

const double _tau = math.pi * 2;
const double _pad = 6;

double _mix(double a, double b, double t) => a + (b - a) * t;
double _ease(double dt, double tau) => 1 - math.exp(-dt / tau);
double _at(double f, double w) => _pad + (w - _pad * 2) * f;

double _smooth(double x) {
  final double t = x.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

double _bell(double x) => math.exp(-x * x);

double _hash(num i) {
  final double s = math.sin(i * 127.1 + 11.7) * 43758.5453;
  return s - s.floorToDouble();
}

/// Springs run in small fixed steps, so a slow frame can't blow them up.
void _steps(double dt, double size, void Function(double h) run) {
  final int n = math.max(1, (dt / size).ceil());
  for (int i = 0; i < n; i++) {
    run(dt / n);
  }
}

Paint _fill(Color c, [double alpha = 1]) =>
    Paint()..color = c.withValues(alpha: alpha.clamp(0.0, 1.0));

Paint _line(Color c, double width, [double alpha = 1]) => Paint()
  ..color = c.withValues(alpha: alpha.clamp(0.0, 1.0))
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _pill(Canvas c, double x, double y, double w, double h, Paint p) {
  if (w <= 0 || h <= 0) return;
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      Radius.circular(math.min(w, h) / 2),
    ),
    p,
  );
}

/// [y] over every [every] dp from [a] to [b].
Path _curve(double a, double b, double every, double Function(double x) y) {
  final Path path = Path()..moveTo(a, y(a));
  for (double x = a + every; x < b; x += every) {
    path.lineTo(x, y(x));
  }
  return path..lineTo(math.max(a, b), y(math.max(a, b)));
}

/// A ball rolls over hills made from the song's loudness and hops on beats.
class _Marble extends SeekArt {
  double _y = 0, _vy = 0, _roll = 0, _dent = 0, _dv = 0, _squash = 0;
  double? _last;

  @override
  void step(double dt, SeekMoment m) {
    _roll += (m.f - (_last ?? m.f)) * 340 / 5.5;
    _last = m.f;
    if (m.hit > 0 && _y < 1.5) _vy = 52 + m.hit * 30;
    _steps(dt, 0.006, (h) {
      _vy -= 520 * h;
      _y += _vy * h;
      if (_y < 0) {
        if (_vy < -30) {
          _dv -= _vy * 1.5;
          _squash = math.min(0.34, -_vy / 260);
        }
        _y = 0;
        _vy = _vy < -60 ? -_vy * 0.28 : 0;
      }
      _dv += (-620 * _dent - 17 * _dv) * h;
      _dent += _dv * h;
    });
    _squash *= 1 - _ease(dt, 0.07);
  }

  @override
  void paint(Canvas c, double w, SeekMoment m) {
    final double x = _at(m.f, w);
    double ground(double at) =>
        9 -
        m.ground.hill((at - _pad) / (w - _pad * 2)) * 13 +
        _dent * 0.5 * _bell((at - x) / 20);
    c.drawPath(
      _curve(x, w - _pad, 2, ground),
      _line(SeekMoment.ink, 2.4, m.dim),
    );
    c.drawPath(_curve(_pad, x, 2, ground), _line(m.color, 3.2));
    const double r = 5.6;
    c.save();
    c.translate(x, ground(x) - 1.4 - _y);
    c.scale(1 + _squash, 1 - _squash);
    c.translate(0, -r);
    c.drawCircle(Offset.zero, r, _fill(SeekMoment.ink));
    c.rotate(_roll);
    c.drawCircle(const Offset(0, -2.5), 1.35, _fill(SeekMoment.hole));
    c.restore();
  }
}

/// Stars lie ahead at the height of the song there. The song joins them up,
/// and each beat twinkles back along the ones already joined.
class _Constellation extends SeekArt {
  static const int _n = 25;
  final Float64List _glow = Float64List(_n);
  final List<({int star, double age})> _rings = [];
  int? _last;
  double _wave = 99;

  static double _u(int i) =>
      i / (_n - 1) +
      (i > 0 && i < _n - 1 ? (_hash(i * 3) - 0.5) * 0.5 / (_n - 1) : 0);

  static int _reached(double f) {
    int k = 0;
    while (k < _n - 1 && _u(k + 1) <= f) {
      k++;
    }
    return k;
  }

  static double _height(SeekMoment m, int i) =>
      (5 - m.ground.soft(_u(i), 0.01) * 9 + (_hash(i + 31) - 0.5) * 13).clamp(
        -11.0,
        5.0,
      );

  @override
  void step(double dt, SeekMoment m) {
    final double before = _wave;
    _wave += dt * 30;
    if (m.hit > 0) _wave = 0;
    final int k = _reached(m.f);
    final int last = _last ?? k;
    if (!m.still) {
      for (int i = math.max(last + 1, k - 5); i <= k; i++) {
        _rings.add((star: i, age: 0));
        _glow[i] = 1;
      }
    }
    _last = k;
    for (int i = 0; i < _rings.length; i++) {
      _rings[i] = (star: _rings[i].star, age: _rings[i].age + dt / 0.7);
    }
    _rings.removeWhere((r) => r.age >= 1 || r.star > k);
    final double strength = 0.55 + m.bass * 0.45;
    for (int i = 0; i < _n; i++) {
      _glow[i] *= 1 - _ease(dt, 0.28);
      final int d = k - i;
      if (m.playing && d >= 0 && d >= before && d < _wave) {
        _glow[i] = math.max(_glow[i], strength * math.exp(-d / 9));
      }
    }
  }

  static void _spark(Canvas c, Offset o, double r, double turn, Paint p) {
    final Path path = Path()..moveTo(0, -r);
    for (int q = 0; q < 4; q++) {
      final double a = q * math.pi / 2;
      path.quadraticBezierTo(0, 0, math.cos(a) * r, math.sin(a) * r);
    }
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(turn);
    c.drawPath(path..close(), p);
    c.restore();
  }

  @override
  void paint(Canvas c, double w, SeekMoment m) {
    final List<Offset> stars = [
      for (int i = 0; i < _n; i++) Offset(_at(_u(i), w), _height(m, i)),
    ];
    final double x = _at(m.f, w);
    final int k = _reached(m.f);
    final Offset a = stars[k], b = stars[math.min(_n - 1, k + 1)];
    final double t = b.dx > a.dx ? ((x - a.dx) / (b.dx - a.dx)).clamp(0, 1) : 1;
    final Offset head = Offset(x, _mix(a.dy, b.dy, t));
    final double room = (w - _pad * 2) / _n;

    final Path joined = Path()..moveTo(stars.first.dx, stars.first.dy);
    for (int i = 1; i <= k; i++) {
      joined.lineTo(stars[i].dx, stars[i].dy);
    }
    joined.lineTo(head.dx, head.dy);
    c.drawPath(joined, _line(m.color, 1.7, 0.9));

    // Small side stars, joined a moment after their own star.
    for (int i = 2; i < _n - 1; i += 4) {
      final Offset from = stars[i];
      final Offset to = Offset(
        from.dx + room * (_hash(i) - 0.2) * 0.8,
        from.dy > -1 ? from.dy - 9 : from.dy + 10,
      );
      final double g = _smooth((x - from.dx) / room);
      if (g > 0) {
        c.drawLine(
          from,
          Offset.lerp(from, to, g)!,
          _line(m.color, 1.2, 0.55 * g),
        );
      }
      c.drawCircle(
        to,
        1.2,
        _fill(g > 0.9 ? m.color : SeekMoment.ink, _mix(m.dim, 1, g)),
      );
    }
    for (int i = 0; i < _n; i++) {
      final double g = _glow[i];
      if (i > k) {
        c.drawCircle(
          stars[i],
          1.1 + _hash(i + 70) * 0.8,
          _fill(SeekMoment.ink, m.dim + 0.16),
        );
        continue;
      }
      final Paint p = _fill(g < 0.35 ? m.color : SeekMoment.ink);
      c.drawCircle(stars[i], 2 + g * 0.5, p);
      if (g > 0.04) _spark(c, stars[i], 2.4 + g * 5.6, 0, p);
    }
    for (final r in _rings) {
      c.drawCircle(
        stars[r.star],
        2 + _smooth(r.age) * 8,
        _line(SeekMoment.ink, 1.2, (1 - r.age) * 0.8),
      );
    }
    final Paint white = _fill(SeekMoment.ink);
    _spark(c, head, 7.5 + m.bass * 1.5, math.sin(m.time * 0.9) * 0.35, white);
    c.drawCircle(head, 2.7, white);
  }
}

/// A tube filling up. Beats send ripples back, a drag makes it slosh.
class _Tide extends SeekArt {
  static const int _n = 110;
  final Float64List _y = Float64List(_n);
  final Float64List _v = Float64List(_n);
  final Float64List _a = Float64List(_n);

  @override
  void step(double dt, SeekMoment m) {
    final int head = (m.f * _n).floor().clamp(2, _n - 1);
    if (m.hit > 0) {
      for (int i = 0; i < 9 && head - i >= 0; i++) {
        _v[head - i] -= (58 + m.hit * 50) * _bell((i - 3) / 2.4);
      }
    }
    if (!m.still) {
      final double push = (m.speed * 260).clamp(-340.0, 340.0);
      for (int i = math.max(0, head - 14); i <= head; i++) {
        _v[i] -= push * dt * (1 - (head - i) / 14) * 3;
      }
    }
    _steps(dt, 0.004, (h) {
      for (int i = 0; i <= head; i++) {
        final double l = _y[math.max(0, i - 1)];
        final double r = _y[math.min(head, i + 1)];
        _a[i] = (l + r - 2 * _y[i]) * 5200 - _y[i] * 26 - _v[i] * 1.7;
      }
      for (int i = 0; i <= head; i++) {
        _v[i] += _a[i] * h;
        _y[i] = (_y[i] + _v[i] * h).clamp(-6.0, 6.0);
      }
    });
    for (int i = head + 1; i < _n; i++) {
      _y[i] = _v[i] = 0;
    }
  }

  @override
  void paint(Canvas c, double w, SeekMoment m) {
    const double r = 10;
    final double x = _mix(8, w - 2, m.f);
    double top(double at) {
      final double p = (at / w).clamp(0.0, 1.0) * (_n - 1);
      final int i = p.floor();
      return -2.5 + _mix(_y[i], _y[math.min(_n - 1, i + 1)], p - i);
    }

    _pill(c, 0, -r, w, r * 2, _fill(SeekMoment.ink, m.dim * 0.5));
    final double edge = math.max(0, x - 7);
    final double t = top(math.max(0, edge - 1));
    final Path water = _curve(0, edge, 2, (at) => at >= edge ? t : top(at))
      ..cubicTo(x - 1, t, x + 1, t + 3, x + 1.5, r)
      ..lineTo(0, r)
      ..close();
    c.save();
    c.clipRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(2, -r + 2, w - 2, r - 2),
        const Radius.circular(r - 2),
      ),
    );
    c.drawPath(water, _fill(m.color));
    c.restore();
  }
}

/// The song's parts. The one playing stands open and shows its own shape;
/// the next starts to rise five seconds before it begins.
class _Chapters extends SeekArt {
  final Map<double, ({double height, double speed, bool open})> _rows = {};
  double _pulse = 0;

  @override
  void step(double dt, SeekMoment m) {
    if (m.hit > 0) _pulse = m.hit;
    _pulse *= 1 - _ease(dt, 0.11);
    final List<double> parts = m.ground.parts;
    for (int i = 0; i < parts.length - 1; i++) {
      final double from = parts[i], to = parts[i + 1];
      final bool open = m.f >= from && (m.f < to || to == 1);
      final double soon = m.f < from
          ? _smooth(1 - (from - m.f) * m.length / 5)
          : 0;
      final double want = open ? 24 : 5 + soon * 8;
      final row = _rows[from];
      double height = row?.height ?? 5, speed = row?.speed ?? 0;
      if (m.still) {
        height = want;
        speed = 0;
      } else {
        _steps(dt, 0.006, (h) {
          speed += ((want - height) * 300 - speed * 19) * h;
          height += speed * h;
        });
      }
      _rows[from] = (height: height, speed: speed, open: open);
    }
    _rows.removeWhere((k, _) => !parts.contains(k));
  }

  @override
  void paint(Canvas c, double w, SeekMoment m) {
    final List<double> parts = m.ground.parts;
    for (int i = 0; i < parts.length - 1; i++) {
      final row = _rows[parts[i]];
      if (row == null) continue;
      final double l = parts[i] * w + (i > 0 ? 1.5 : 0);
      final double r = parts[i + 1] * w - (i < parts.length - 2 ? 1.5 : 0);
      final double h = math.max(4, row.height);
      final double k = ((h - 13) / 11).clamp(0.0, 1.0);
      final double x = (m.f * w).clamp(l, r);
      final Rect box = Rect.fromLTRB(l, -h / 2, r, h / 2);
      c.save();
      c.clipRRect(
        RRect.fromRectAndRadius(
          box,
          Radius.circular([h / 2, 7.0, (r - l) / 2].reduce(math.min)),
        ),
      );
      c.drawRect(box, _fill(SeekMoment.ink, row.open ? m.dim * 0.62 : m.dim));
      if (k > 0) {
        double amp(double at) =>
            (3 + m.ground.soft(at / w, 0.002) * 8.5) *
            h /
            24 *
            (1 + _pulse * 0.1 * _bell((at - x) / 26));
        Path shape(double a, double b) {
          final Path path = _curve(a, b, 1.5, (at) => -amp(at));
          for (double at = b; at > a; at -= 1.5) {
            path.lineTo(at, amp(at));
          }
          return path
            ..lineTo(a, amp(a))
            ..close();
        }

        c.drawPath(shape(l, r), _fill(SeekMoment.ink, 0.3 * k));
        if (x > l) c.drawPath(shape(l, x), _fill(m.color));
      }
      if (k < 1 && x > l) {
        c.drawRect(Rect.fromLTRB(l, -h / 2, x, h / 2), _fill(m.color, 1 - k));
      }
      if (k > 0) {
        _pill(
          c,
          (x - 1.25).clamp(l, math.max(l, r - 2.5)),
          -h / 2,
          2.5,
          h,
          _fill(SeekMoment.ink, k),
        );
      }
      c.restore();
    }
  }
}

/// A city at night, as tall as the song is loud. Windows light up behind the
/// song, go on and off by themselves, and beats flash a few.
class _Skyline extends SeekArt {
  static const double _street = 11;
  double _flash = 0;
  int _seed = 1;
  double _built = 0;
  final List<({double x, double w, int top})> _houses = [];

  void _build(double w) {
    _built = w;
    _houses.clear();
    double x = 0;
    while (x < w - 1) {
      final int i = _houses.length;
      double wide = 9 + (_hash(i + 5) * 3).floor() * 4;
      if (w - x - wide < 9) wide = w - x;
      _houses.add((x: x, w: wide, top: (_hash(i + 40) * 4).floor()));
      x += wide;
    }
  }

  @override
  void step(double dt, SeekMoment m) {
    if (m.hit > 0) {
      _flash = 1;
      _seed = (_seed + 1) % 997;
    }
    _flash *= 1 - _ease(dt, 0.16);
  }

  @override
  void paint(Canvas c, double w, SeekMoment m) {
    if (_built != w) _build(w);
    final double x = (m.f * w).clamp(1.2, math.max(1.2, w - 1.2));
    final Path city = Path();
    final List<Offset> dark = [], off = [], lit = [], popLow = [], popHigh = [];
    final List<Offset> masts = [], lamps = [];
    for (int i = 0; i < _houses.length; i++) {
      final b = _houses[i];
      final double u = (b.x + b.w / 2) / w;
      final double tall =
          7 + m.ground.soft(u, 0.012) * 13 * (0.7 + _hash(i + 9) * 0.3);
      final double y = _street - tall, l = b.x + 0.6, wide = b.w - 1.2;
      final double r = l + wide;
      if (b.top == 1) {
        city.addPolygon([
          Offset(l, _street),
          Offset(l, y + 2.5),
          Offset(r, y),
          Offset(r, _street),
        ], true);
      } else if (b.top == 2 && wide > 9) {
        city.addPolygon([
          Offset(l, _street),
          Offset(l, y + 2.5),
          Offset(l + 2.5, y + 2.5),
          Offset(l + 2.5, y),
          Offset(r - 2.5, y),
          Offset(r - 2.5, y + 2.5),
          Offset(r, y + 2.5),
          Offset(r, _street),
        ], true);
      } else {
        city.addRRect(
          RRect.fromLTRBAndCorners(
            l,
            y,
            r,
            _street,
            topLeft: const Radius.circular(1.5),
            topRight: const Radius.circular(1.5),
          ),
        );
      }
      if (tall > 15 && b.top == 3) {
        (r <= x ? lamps : masts).add(Offset(l + wide / 2, y));
      }
      final int columns = math.max(2, (wide / 4).round());
      final double gap = wide / columns;
      for (int row = 0; y + 3.6 + row * 3.7 < _street - 1.8; row++) {
        for (int k = 0; k < columns; k++) {
          final int id = i * 61 + row * 7 + k;
          final Offset o = Offset(l + gap * (k + 0.5), y + 4.2 + row * 3.7);
          if (o.dx >= x) {
            dark.add(o);
            continue;
          }
          // Each window changes its mind every 5 to 14 seconds.
          final int turn = (m.time / (5 + _hash(id) * 9) + _hash(id + 3))
              .floor();
          final bool home = _hash(id * 1.7 + turn * 13) > 0.3;
          if (_flash > 0.05 && _hash(id + _seed * 17) < 0.22) {
            (home ? popHigh : popLow).add(o);
          } else {
            (home ? lit : off).add(o);
          }
        }
      }
    }
    void windows(
      List<Offset> at,
      Color color,
      double alpha, [
      double size = 2.1,
    ]) {
      if (at.isEmpty) return;
      c.drawPoints(
        ui.PointMode.points,
        at,
        Paint()
          ..color = color.withValues(alpha: alpha.clamp(0.0, 1.0))
          ..strokeWidth = size
          ..strokeCap = StrokeCap.square,
      );
    }

    c.drawPath(city, _fill(SeekMoment.ink, m.dim * 0.6));
    c.save();
    c.clipRect(Rect.fromLTRB(-1, -24, x, 16));
    c.drawPath(city, _fill(m.color, 0.1));
    c.drawPath(city, _line(m.color, 0.9, 0.8)..strokeCap = StrokeCap.butt);
    c.restore();
    for (final o in masts) {
      _pill(c, o.dx - 0.5, o.dy - 4.5, 1, 5, _fill(SeekMoment.ink, m.dim));
    }
    for (final o in lamps) {
      _pill(c, o.dx - 0.5, o.dy - 4.5, 1, 5, _fill(m.color, 0.95));
      c.drawCircle(
        o.translate(0, -5),
        1 + _flash * 0.9,
        _fill(SeekMoment.ink, 0.35 + _flash * 0.65),
      );
    }
    windows(dark, SeekMoment.ink, 0.1);
    windows(off, m.color, 0.16);
    windows(lit, m.color, 0.95);
    final double size = 2.1 + _flash * 0.7;
    windows(popLow, SeekMoment.ink, math.max(0.2, _flash), size);
    windows(popHigh, SeekMoment.ink, 0.9, size);
    _pill(c, x - 1.25, -13, 2.5, 24.5, _fill(SeekMoment.ink));
  }
}

/// Two rows of teeth the slider closes, with a pull tab that swings.
class _Zip extends SeekArt {
  double _angle = 0, _speed = 0, _gape = 0;
  int _side = 1;

  @override
  void step(double dt, SeekMoment m) {
    _gape = _mix(_gape, m.playing && !m.still ? m.bass : 0, _ease(dt, 0.07));
    if (m.hit > 0) {
      _side = -_side;
      _speed += _side * (3.5 + m.hit * 3);
    }
    final double pull = m.still ? 0 : (m.speed * 2.6).clamp(-1.25, 1.25);
    _steps(dt, 0.006, (h) {
      _speed += ((pull - _angle) * 190 - _speed * 5.5) * h;
      _angle = (_angle + _speed * h).clamp(-1.4, 1.4);
    });
  }

  @override
  void paint(Canvas c, double w, SeekMoment m) {
    final double x = _at(m.f, w);
    const double pitch = 4.6;
    final int n = ((w - 4) / pitch).floor();
    final double start = (w - (n - 1) * pitch) / 2;
    for (int i = 0; i < n; i++) {
      final double at = start + i * pitch, d = at - x;
      final int up = i.isOdd ? 1 : -1;
      final double open = _smooth((d + 2) / 34);
      final double far = _smooth((w - at) / 16); // the far end stays joined
      final double y =
          up *
          (2.1 +
              open *
                  far *
                  (5.2 +
                      _gape * 2.2 +
                      math.sin(m.time * 5 - d * 0.09) * _gape * 1.1));
      c.save();
      c.translate(at, y);
      c.rotate(-up * open * (1 - open) * 1.3);
      _pill(
        c,
        -1.35,
        -3.6,
        2.7,
        7.2,
        d < 0
            ? _fill(m.color)
            : _fill(SeekMoment.ink, _mix(0.5, m.dim + 0.04, _smooth(d / 40))),
      );
      c.restore();
    }
    c.drawPath(
      Path()
        ..moveTo(x - 6, -5)
        ..quadraticBezierTo(x - 6, -7, x - 3, -7.4)
        ..lineTo(x + 6, -9)
        ..quadraticBezierTo(x + 8.5, -9, x + 8.5, -6)
        ..lineTo(x + 8.5, 6)
        ..quadraticBezierTo(x + 8.5, 9, x + 6, 9)
        ..lineTo(x - 3, 7.4)
        ..quadraticBezierTo(x - 6, 7, x - 6, 5)
        ..close(),
      _fill(SeekMoment.ink),
    );
    // At rest the tab lies back along the closed side.
    c.save();
    c.translate(x + 1.5, 0);
    c.rotate(math.pi / 2 + _angle);
    _pill(c, -2.3, -2.3, 4.6, 13.6, _fill(SeekMoment.hole));
    _pill(c, -1.3, -1.3, 2.6, 11.6, _fill(m.color));
    c.restore();
  }
}

/// A coil pulled out along the song. Beats run back through it, and letting
/// go after a drag leaves it bouncing.
class _Slinky extends SeekArt {
  static const int _n = 37;
  final Float64List _y = Float64List(_n);
  final Float64List _v = Float64List(_n);
  final Float64List _a = Float64List(_n);
  double? _last;

  @override
  void step(double dt, SeekMoment m) {
    final double moved = (m.f - (_last ?? m.f)) * 340;
    _last = m.f;
    if (m.still) {
      _y.fillRange(0, _n, 0);
      _v.fillRange(0, _n, 0);
      return;
    }
    for (int i = 1; i < _n - 1; i++) {
      final double u = i / (_n - 1);
      // The coils lag behind the hand.
      _y[i] -= moved * u * 0.55 * _smooth(u * 1.4);
      if (m.hit > 0) {
        _v[i] -=
            (150 + m.hit * 130) * _bell((_n - 5 - i) / 2.6) * _smooth(m.f * 5);
      }
    }
    _steps(dt, 0.004, (h) {
      for (int i = 1; i < _n - 1; i++) {
        _a[i] =
            (_y[i - 1] + _y[i + 1] - 2 * _y[i]) * 1500 -
            _y[i] * 8 -
            _v[i] * 2.6;
      }
      for (int i = 1; i < _n - 1; i++) {
        _v[i] += _a[i] * h;
        _y[i] = (_y[i] + _v[i] * h).clamp(-60.0, 60.0);
      }
    });
  }

  @override
  void paint(Canvas c, double w, SeekMoment m) {
    const double left = 5, r = 9.5, wide = 3.4;
    final double x = _at(m.f, w);
    final double span = math.max(0, x - left - 2), gap = span / (_n - 1);
    final double give = math.min(1, span / 160);
    final List<double> at = [left];
    for (int i = 1; i < _n; i++) {
      // Coils never pass through each other.
      at.add(
        (left + i * gap + (i < _n - 1 ? _y[i] * give : 0)).clamp(
          math.min(at[i - 1] + gap * 0.22, left + span),
          left + span,
        ),
      );
    }
    _pill(c, x + 6, -1.2, w - x - 6, 2.4, _fill(SeekMoment.ink, m.dim));
    final Path back = Path(), front = Path();
    for (int i = 0; i < _n - 1; i++) {
      for (int k = 0; k <= 16; k++) {
        final double t = k / 16, a = t * _tau - math.pi / 2;
        final double px = _mix(at[i], at[i + 1], t) + math.cos(a) * wide;
        final double py = math.sin(a) * r;
        if (k <= 8) k == 0 ? front.moveTo(px, py) : front.lineTo(px, py);
        if (k >= 8) k == 8 ? back.moveTo(px, py) : back.lineTo(px, py);
      }
    }
    c.drawPath(back, _line(m.color, 1.5, 0.38));
    c.drawPath(front, _line(m.color, 2.3, 0.62 + gap * 0.05));
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 0), width: 8, height: (r + 0.6) * 2),
      _line(SeekMoment.ink, 3),
    );
  }
}

/// Grass grows behind the song and leans with the wind. A flower opens where
/// each new part of the song begins.
class _Meadow extends SeekArt {
  static const int _n = 78;
  final Float64List _grown = Float64List(_n);
  final Float64List _lean = Float64List(_n);
  final Float64List _v = Float64List(_n);
  final Float64List _bloom = Float64List(_n);
  double _gust = 99;

  static Set<int> _flowers(SeekMoment m) {
    final List<double> parts = m.ground.parts;
    return {
      for (int i = 1; i < parts.length - 1; i++) (parts[i] * (_n - 1)).round(),
    };
  }

  @override
  void step(double dt, SeekMoment m) {
    if (m.hit > 0) _gust = 0;
    final double before = _gust;
    _gust += dt * 95;
    final double p = m.f * (_n - 1);
    final Set<int> flowers = _flowers(m);
    for (int i = 0; i < _n; i++) {
      final double want = i <= p ? 1 : 0;
      _grown[i] += (want - _grown[i]) * _ease(dt, want > 0 ? 0.22 : 0.12);
      final double open = flowers.contains(i) && i <= p ? 1 : 0;
      _bloom[i] += (open - _bloom[i]) * _ease(dt, 0.35);
      if (m.still) {
        _lean[i] = _v[i] = 0;
        continue;
      }
      final double d = (i - p).abs();
      final double air =
          m.alive *
          (0.2 * math.sin(m.time * 1.15 - i * 0.16) +
              0.08 * math.sin(m.time * 2.7 + i * 0.5));
      final double drag = (m.speed * 3).clamp(-1.0, 1.0) * math.exp(-d / 12);
      if (d >= before && d < _gust) {
        _v[i] += (i < p ? -1 : 1) * (4 + m.bass * 5) * math.exp(-d / 20);
      }
      _steps(dt, 0.008, (h) {
        _v[i] += ((air - drag - _lean[i]) * 95 - _v[i] * 8) * h;
        _lean[i] += _v[i] * h;
      });
    }
  }

  @override
  void paint(Canvas c, double w, SeekMoment m) {
    final double gap = (w - 12) / (_n - 1), p = m.f * (_n - 1);
    final Set<int> flowers = _flowers(m);
    // Blades of about the same shade share one path.
    final List<Path> grown = List.generate(4, (_) => Path());
    final Path ahead = Path(), near = Path();
    final List<(Offset, double, double)> heads = [];
    for (int i = 0; i < _n; i++) {
      final bool flower = flowers.contains(i);
      final double close = (i - p).abs(), g = _grown[i];
      // Short bars get half the blades.
      if (gap < 3.8 && i.isOdd && !flower && close > 0.5) continue;
      final double tall = flower
          ? 23
          : 7 + m.ground.soft(i / _n, 0.006) * 13 * (0.72 + _hash(i) * 0.28);
      final double h = math.max(
        _mix(3, tall, g),
        19 * _smooth(1 - close / 1.6),
      );
      final double x = 6 + i * gap;
      final double lean =
          (_lean[i] + (_hash(i + 50) - 0.5) * 0.25).clamp(-0.95, 0.95) * g;
      final Offset tip = Offset(
        x + math.sin(lean) * h,
        11 - math.cos(lean) * h,
      );
      (close <= 0.5
            ? near
            : g > 0.4
            ? grown[(_hash(i + 9) * 4).floor().clamp(0, 3)]
            : ahead)
        ..moveTo(x, 11)
        ..quadraticBezierTo(x, 11 - h * 0.55, tip.dx, tip.dy);
      if (_bloom[i] > 0.02) heads.add((tip, _bloom[i], lean));
    }
    c.drawPath(ahead, _line(SeekMoment.ink, 2, m.dim + 0.04));
    for (int k = 0; k < 4; k++) {
      c.drawPath(grown[k], _line(m.color, 2, 0.66 + k * 0.1));
    }
    c.drawPath(near, _line(SeekMoment.ink, 2.8));
    for (final (Offset o, double b, double lean) in heads) {
      for (int k = 0; k < 5; k++) {
        final double t = k / 5 * _tau + lean;
        c.drawCircle(
          o + Offset(math.cos(t), math.sin(t)) * 2.5 * b,
          1.9 * b,
          _fill(SeekMoment.ink),
        );
      }
      c.drawCircle(o, 1.3 * b, _fill(SeekMoment.hole));
    }
  }
}

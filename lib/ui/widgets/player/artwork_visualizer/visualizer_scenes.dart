import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:looper_player/features/settings/domain/artwork_visualizer_style.dart';

import 'visualizer_levels.dart';

const double _golden = 2.39996322972865; // the golden angle
const double _phi = 1.618033988749895;

double _k(double dt, double tau) => 1 - math.exp(-dt / tau);
double _mix(double a, double b, double t) => a + (b - a) * t;

/// The cover as the scenes need it.
class SceneCover {
  final ui.Image image;

  /// [size] x [size] pixels, also as RGBA bytes.
  final ui.Image tiny;
  final Uint8List pixels;
  static const int size = 40;

  SceneCover(this.image, this.tiny, this.pixels);

  void dispose() {
    image.dispose();
    tiny.dispose();
  }
}

/// What a scene sees of the music and the song this frame.
class SceneInput {
  final VisualizerLevels levels;

  SceneInput(this.levels);

  /// Four lively colors, then a deep shade for the backdrop.
  List<Color> palette = List.filled(5, Colors.white);
  SceneCover? cover;
  double gain = 1;

  /// A clock that runs faster in louder passages.
  double flow = 0;

  /// Song position in seconds, and which song it is.
  double position = 0;
  Object? song;

  /// Height / width of where the scene is drawn.
  double tall = 1;

  double get bass => (levels.bass * gain).clamp(0.0, 1.2);
  double get beat => (levels.beat * gain).clamp(0.0, 1.2);
  double get energy => (levels.energy * gain).clamp(0.0, 1.2);
  double get voice => (levels.voice * gain).clamp(0.0, 1.0);
  double band(double u) => (levels.bandAt(u) * gain).clamp(0.0, 1.1);
}

/// One full-picture visualizer: fills whatever box it gets, on the cover or
/// the whole screen.
abstract class VisualizerScene {
  static const Map<ArtworkVisualizerType, String> _shaders = {
    ArtworkVisualizerType.ferrofluid: 'media/shaders/vis_ferrofluid.frag',
    ArtworkVisualizerType.ink: 'media/shaders/vis_ink.frag',
    ArtworkVisualizerType.mirror: 'media/shaders/vis_mirror.frag',
  };
  static final Map<ArtworkVisualizerType, VisualizerScene> _shared = {};

  VisualizerScene();

  factory VisualizerScene.create(ArtworkVisualizerType type) => switch (type) {
    ArtworkVisualizerType.ferrofluid => _Ferrofluid(_shaders[type]!),
    ArtworkVisualizerType.ink => _Ink(_shaders[type]!),
    ArtworkVisualizerType.mirror => _Mirror(_shaders[type]!),
    ArtworkVisualizerType.sand => _Sand(),
    ArtworkVisualizerType.bloom => _Bloom(),
    _ => _Relief(),
  };

  /// The player's one scene per style, so the cover and the full screen
  /// carry on from each other (Bloom keeps the flower of the whole song).
  factory VisualizerScene.shared(ArtworkVisualizerType type) =>
      _shared[type] ??= VisualizerScene.create(type);

  Object? _song;

  /// Moves on by [dt] seconds of music.
  void advance(double dt, SceneInput m) {
    if (m.song != _song) {
      _song = m.song;
      newSong();
    }
    step(dt, m);
  }

  void newSong() {}
  void step(double dt, SceneInput m);
  void paint(Canvas canvas, Size size, SceneInput m);

  static void _backdrop(Canvas canvas, Size size, SceneInput m) {
    final Color deep = m.palette[4];
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          size.center(Offset.zero),
          size.longestSide * 0.62,
          [deep, Color.lerp(deep, Colors.black, 0.6)!],
        ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shader scenes

abstract class _ShaderScene extends VisualizerScene {
  ui.FragmentShader? _shader;

  /// Pixels per logical pixel. These are costly per pixel and soft by
  /// nature, so they're drawn smaller than the screen and scaled up.
  double get resolution;

  _ShaderScene(String asset) {
    ui.FragmentProgram.fromAsset(asset).then(
      (p) => _shader = p.fragmentShader(),
      // No shader on this device: the backdrop stays.
      onError: (Object _) {},
    );
  }

  /// Sets the uniforms after the common ones, from index [i].
  void uniforms(ui.FragmentShader shader, int i, SceneInput m);

  @override
  void paint(Canvas canvas, Size size, SceneInput m) {
    final ui.FragmentShader? shader = _shader;
    final int w = (size.width * resolution).round();
    final int h = (size.height * resolution).round();
    if (shader == null || w <= 0 || h <= 0) {
      VisualizerScene._backdrop(canvas, size, m);
      return;
    }
    int i = 0;
    void put(double v) => shader.setFloat(i++, v);
    put(w.toDouble());
    put(h.toDouble());
    put(m.flow);
    put(m.levels.presence);
    put(m.bass);
    put(m.beat);
    put(m.energy);
    put(m.voice);
    for (int b = 0; b < 16; b++) {
      put((m.levels.bands[b] * m.gain).clamp(0.0, 1.1));
    }
    for (final Color c in m.palette) {
      put(c.r);
      put(c.g);
      put(c.b);
    }
    uniforms(shader, i, m);

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Rect box = Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble());
    Canvas(recorder).drawRect(box, Paint()..shader = shader);
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(w, h);
    picture.dispose();
    canvas.drawImageRect(
      image,
      box,
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
    image.dispose();
  }
}

class _Ferrofluid extends _ShaderScene {
  static const List<double> _counts = [130, 210, 80, 280];
  int _count = 0;
  int _section = 0;
  double _melt = 0;
  bool _melting = false;

  _Ferrofluid(super.asset);

  @override
  double get resolution => 1.4;

  @override
  void newSong() {
    _count = 0;
    _section = 0;
    _melt = 0;
    _melting = false;
  }

  @override
  void step(double dt, SceneInput m) {
    if (m.levels.section != _section) {
      _section = m.levels.section;
      _melting = true;
    }
    if (_melting) {
      _melt += dt * 1.8;
      if (_melt >= 1) {
        _melt = 1;
        _count = (_count + 1) % _counts.length;
        _melting = false;
      }
    } else {
      _melt = math.max(0, _melt - dt * 0.9);
    }
  }

  @override
  void uniforms(ui.FragmentShader shader, int i, SceneInput m) {
    shader.setFloat(i, _counts[_count]);
    shader.setFloat(i + 1, _melt * _melt * (3 - 2 * _melt));
  }
}

class _Drop {
  final Offset at;
  final double radius;
  final double spin;
  final int color;
  double age = 0;
  _Drop(this.at, this.radius, this.spin, this.color);
}

class _Ink extends _ShaderScene {
  static const int _max = 36;
  final List<_Drop> _drops = [];
  int _id = 0;
  int _color = 0;
  double _since = 0;
  double _well = 0;
  double _tall = 1;

  _Ink(super.asset) {
    newSong();
  }

  @override
  double get resolution => 1.6;

  /// A tank that already has ink in it, so the first seconds aren't empty.
  @override
  void newSong() {
    _drops.clear();
    _since = 0;
    _well = 0;
    for (int i = 0; i < 12; i++) {
      _add(0.5, 0.8, _tall);
      _drops.first.age = 9;
    }
  }

  void _add(double radius, double spread, double tall) {
    final double a = ++_id * _golden;
    final double d = math.sqrt((_id * _phi) % 1) * spread;
    // The deep shade now and then, for contrast.
    _color = _id % 7 == 0 ? 4 : (_color + (_id % 3 == 0 ? 2 : 1)) % 4;
    _drops.insert(
      0,
      _Drop(
        Offset(math.cos(a) * d, math.sin(a) * d * math.max(1, tall * 0.85)),
        radius,
        _id.isOdd ? 1 : -1,
        _color,
      ),
    );
    if (_drops.length > _max) _drops.removeLast();
    _since = 0;
  }

  @override
  void step(double dt, SceneInput m) {
    _tall = m.tall;
    final VisualizerLevels l = m.levels;
    _since += dt;
    _well += dt * m.energy * 0.9;
    if (l.kick > 0 && _since > 0.16) {
      _add(0.2 + 0.3 * l.kick, 0.55, m.tall);
      _well = 0;
    } else if (l.phrase > 0 && _since > 0.16) {
      _add(0.14 + 0.2 * l.phrase, 0.35, m.tall);
      _well = 0;
    } else if (l.hat > 0 && _since > 0.12) {
      _add(0.05 + 0.07 * l.hat, 0.95, m.tall);
    } else if (_well > 1) {
      // Passages with neither drums nor voice keep flowing.
      _add(0.3, 0.5, m.tall);
      _well = 0;
    }
    for (final _Drop d in _drops) {
      d.age += dt * l.presence;
    }
  }

  @override
  void uniforms(ui.FragmentShader shader, int i, SceneInput m) {
    for (int n = 0; n < _max; n++) {
      final _Drop? d = n < _drops.length ? _drops[n] : null;
      final int at = i + n * 4, ink = i + (_max + n) * 4;
      final double grown = d == null
          ? 0
          : math.max(0.0005, d.radius * (1 - math.exp(-d.age * 5.5)));
      final Color c = m.palette[d?.color ?? 4];
      shader
        ..setFloat(at, d?.at.dx ?? 0)
        ..setFloat(at + 1, d?.at.dy ?? 0)
        ..setFloat(at + 2, grown)
        ..setFloat(
          at + 3,
          d == null ? 0 : d.spin * 0.9 * (1 - math.exp(-d.age * 0.18)),
        )
        ..setFloat(ink, c.r)
        ..setFloat(ink + 1, c.g)
        ..setFloat(ink + 2, c.b)
        ..setFloat(ink + 3, 1);
    }
  }
}

class _Mirror extends _ShaderScene {
  static const List<double> _folds = [6, 8, 5, 10, 4];
  int _fold = 0;
  int _section = 0;
  double _wipe = 0;
  double _zoom = 0;

  _Mirror(super.asset);

  @override
  double get resolution => 2;

  @override
  void newSong() {
    _fold = 0;
    _section = 0;
    _wipe = 0;
    _zoom = 0;
  }

  @override
  void step(double dt, SceneInput m) {
    if (m.levels.section != _section && _wipe == 0) {
      _section = m.levels.section;
      _wipe = 0.001;
    }
    if (_wipe > 0) {
      _wipe += dt / 1.8;
      if (_wipe >= 1) {
        _wipe = 0;
        _fold = (_fold + 1) % _folds.length;
      }
    }
    _zoom += dt * m.levels.presence * (0.1 + 0.38 * m.bass + 0.5 * m.beat);
  }

  @override
  void paint(Canvas canvas, Size size, SceneInput m) {
    if (m.cover == null) return VisualizerScene._backdrop(canvas, size, m);
    super.paint(canvas, size, m);
  }

  @override
  void uniforms(ui.FragmentShader shader, int i, SceneInput m) {
    shader
      ..setFloat(i, _folds[_fold])
      ..setFloat(i + 1, _folds[(_fold + 1) % _folds.length])
      ..setFloat(i + 2, _wipe * _wipe)
      ..setFloat(i + 3, _zoom)
      ..setFloat(i + 4, 0.45 * math.sin(m.flow * 0.09 + 0.5))
      ..setImageSampler(0, m.cover!.image, filterQuality: FilterQuality.low)
      ..setImageSampler(1, m.cover!.tiny, filterQuality: FilterQuality.low);
  }
}

// ---------------------------------------------------------------------------
// Canvas scenes

/// Rings that run outwards from every kick.
class _Waves {
  final double speed;
  final double fade;
  final Float64List at = Float64List(4)..fillRange(0, 4, 9);
  final Float64List strength = Float64List(4);
  int _next = 0;

  _Waves(this.speed, this.fade);

  void reset() {
    at.fillRange(0, 4, 9);
    strength.fillRange(0, 4, 0);
    _next = 0;
  }

  void step(double dt, double kick) {
    if (kick > 0) {
      at[_next] = 0;
      strength[_next] = kick;
      _next = (_next + 1) % 4;
    }
    for (int i = 0; i < 4; i++) {
      at[i] += dt * speed;
      strength[i] *= math.exp(-dt * fade);
    }
  }

  double height(double distance, double sharpness) {
    double h = 0;
    for (int i = 0; i < 4; i++) {
      final double x = (distance - at[i]) * sharpness;
      if (x.abs() < 3) h += strength[i] * math.exp(-x * x);
    }
    return h;
  }
}

/// The cover as a field of blocks that rise with the music.
class _Relief extends VisualizerScene {
  static const int _n = SceneCover.size;
  final _Waves _waves = _Waves(1.1, 1.5);
  final List<double> _mode = [1, 0, 0];
  final Float64List _height = Float64List(_n * _n);
  final Float32List _points = Float32List(_n * _n * 12 * 2);
  final Float32List _uvs = Float32List(_n * _n * 12 * 2);
  final Int32List _colors = Int32List(_n * _n * 12);
  static final Uint16List _indices = () {
    final Uint16List out = Uint16List(_n * _n * 18);
    for (int q = 0, i = 0; q < _n * _n * 3; q++) {
      for (final int c in const [0, 1, 2, 0, 2, 3]) {
        out[i++] = q * 4 + c;
      }
    }
    return out;
  }();

  @override
  void newSong() {
    _waves.reset();
    _mode[0] = 1;
    _mode[1] = 0;
    _mode[2] = 0;
  }

  @override
  void step(double dt, SceneInput m) {
    _waves.step(dt, m.levels.kick);
    for (int i = 0; i < 3; i++) {
      _mode[i] += ((m.levels.section % 3 == i ? 1 : 0) - _mode[i]) * _k(dt, .8);
    }
  }

  @override
  void paint(Canvas canvas, Size size, SceneInput m) {
    VisualizerScene._backdrop(canvas, size, m);
    final SceneCover? cover = m.cover;
    if (cover == null) return;
    final double on = m.levels.presence;

    for (int y = 0, i = 0; y < _n; y++) {
      for (int x = 0; x < _n; x++, i++) {
        // Rows run from the bottom of the picture up, like the 3D y axis.
        final int px = ((_n - 1 - y) * _n + x) * 4;
        final Uint8List p = cover.pixels;
        final double l =
            (p[px] * 0.299 + p[px + 1] * 0.587 + p[px + 2] * 0.114) / 255;
        final double u = (x + 0.5) / _n, v = (y + 0.5) / _n;
        final double d =
            math.sqrt((u - .5) * (u - .5) + (v - .5) * (v - .5)) * 1.42;
        // Three ways of hearing: the picture's own light blended with spatial
        // position (so dark covers still react to mids/highs), rings, and a
        // spectrum from left to right.
        final double litBand = (0.55 * l + 0.45 * u).clamp(0.0, 1.0);
        double h =
            _mode[0] * (0.38 + 0.62 * l) * m.band(0.04 + litBand * 0.94) * 1.1 +
            _mode[1] * (0.35 + 0.65 * l) * m.band(d) * 1.15 +
            _mode[2] * (0.3 + 0.7 * l) * m.band(u) * 1.15 +
            // The singer lifts the bright parts: faces, mostly.
            m.voice * l * l * 0.45 +
            _waves.height(d, 9) * 0.5;
        h = h / (1 + h * 0.45) * 0.42 * on;
        _height[i] = h;
      }
    }

    final bool tall = size.height > size.width * 1.25;
    final double tilt = 0.86 * on;
    final double yaw = on * (0.5 * math.sin(m.flow * 0.17) + 0.25);
    final double dist = _mix(2.75, tall ? 3.1 : 4.1, on) - m.bass * 0.12;
    final double cy = math.cos(yaw), sy = math.sin(yaw);
    final double ct = math.cos(tilt), st = math.sin(tilt);
    final double half = size.shortestSide / 2 * 2.75;
    final double ox = size.width / 2, oy = size.height / 2;
    final double camX = -dist * sy * st, camY = -dist * cy * st;
    final double scaleUv = cover.image.width.toDouble();
    final double gap = (1 - _mix(1, 0.93, on)) / 2;
    final double lift = 0.16 * on;

    int vertex = 0;
    void point(double x, double y, double z, double u, double v, int color) {
      final double vx = cy * x - sy * y;
      final double vy = sy * ct * x + cy * ct * y + st * z;
      final double vz = -sy * st * x - cy * st * y + ct * z;
      final double w = dist - vz;
      _points[vertex * 2] = ox + vx / w * half;
      _points[vertex * 2 + 1] = oy - vy / w * half;
      _uvs[vertex * 2] = u * scaleUv;
      _uvs[vertex * 2 + 1] = (1 - v) * scaleUv;
      _colors[vertex++] = color;
    }

    int grey(double v) {
      final int g = (v.clamp(0.0, 1.0) * 255).round();
      return 0xFF000000 | g << 16 | g << 8 | g;
    }

    void block(int x, int y) {
      final double h = _height[y * _n + x];
      final double u0 = (x + gap) / _n, u1 = (x + 1 - gap) / _n;
      final double v0 = (y + gap) / _n, v1 = (y + 1 - gap) / _n;
      final double x0 = u0 * 2 - 1, x1 = u1 * 2 - 1;
      final double y0 = v0 * 2 - 1, y1 = v1 * 2 - 1;
      final double top = h * 2 - lift, bottom = -0.12 * on - lift;
      final double u = (x + 0.5) / _n, v = (y + 0.5) / _n;
      final int front = grey(0.38 * (0.55 + h * 2.2));
      final bool right = camX > x1;
      final int side = grey((right ? 0.5 : 0.28) * (0.55 + h * 2.2));
      final double xs = right ? x1 : x0;
      point(xs, y0, bottom, u, v, side);
      point(xs, y1, bottom, u, v, side);
      point(xs, y1, top, u, v, side);
      point(xs, y0, top, u, v, side);
      point(x0, y0, bottom, u, v, front);
      point(x1, y0, bottom, u, v, front);
      point(x1, y0, top, u, v, front);
      point(x0, y0, top, u, v, front);
      // At rest the tops are the cover itself, rising they light up.
      final int lit = grey(_mix(1, 0.7 + h * 1.5, on));
      point(x0, y0, top, u0, v0, lit);
      point(x1, y0, top, u1, v0, lit);
      point(x1, y1, top, u1, v1, lit);
      point(x0, y1, top, u0, v1, lit);
    }

    // Far to near as the camera sees it, so nearer blocks cover others.
    final int split = (((camX + 1) / 2) * _n).floor().clamp(0, _n);
    final int near = (((camY + 1) / 2) * _n).floor().clamp(0, _n);
    void row(int y) {
      for (int x = 0; x < split; x++) {
        block(x, y);
      }
      for (int x = _n - 1; x >= split; x--) {
        block(x, y);
      }
    }

    for (int y = _n - 1; y >= near; y--) {
      row(y);
    }
    for (int y = 0; y < near; y++) {
      row(y);
    }
    final ui.Vertices vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      _points,
      textureCoordinates: _uvs,
      colors: _colors,
      indices: _indices,
    );
    canvas.drawVertices(
      vertices,
      BlendMode.modulate,
      Paint()
        ..shader = ui.ImageShader(
          cover.image,
          TileMode.clamp,
          TileMode.clamp,
          Matrix4.identity().storage,
          filterQuality: FilterQuality.medium,
        ),
    );
    vertices.dispose();
  }
}

/// Grains on a ringing plate (Chladni figures); the note picks the figure.
class _Sand extends VisualizerScene {
  static const int _count = 11000;
  static const List<(int, int)> _figures = [
    (1, 4), (2, 3), (2, 5), (3, 4), (1, 6), (3, 5), //
    (4, 5), (2, 7), (3, 7), (1, 5), (4, 7), (5, 6),
  ];
  final math.Random _random = math.Random(7);
  final Float32List _x = Float32List(_count);
  final Float32List _y = Float32List(_count);
  final Float32List _speed = Float32List(_count);
  // Grains sorted by color for drawing: 4 across the plate, still or moving.
  final List<Float32List> _buckets = [
    for (int i = 0; i < 8; i++) Float32List(_count * 2),
  ];
  final List<int> _filled = List.filled(8, 0);
  int _n = 2, _m = 3;
  double _sign = -1;
  double _tall = 1;
  double _held = 0;
  int _heard = 0;
  double _heardFor = 0;

  _Sand() {
    for (int i = 0; i < _count; i++) {
      _x[i] = _random.nextDouble() * 2 - 1;
      _y[i] = _random.nextDouble() * 2 - 1;
    }
  }

  @override
  void newSong() {
    _n = 2;
    _m = 3;
    _sign = -1;
    _held = 0;
    _heard = 0;
    _heardFor = 0;
  }

  @override
  void step(double dt, SceneInput m) {
    if ((m.tall - _tall).abs() > 0.02) {
      for (int i = 0; i < _count; i++) {
        _y[i] *= m.tall / _tall;
      }
      _tall = m.tall;
    }
    final VisualizerLevels l = m.levels;
    _held += dt;
    if (l.note > 0 && l.note == _heard) {
      _heardFor += dt;
    } else {
      _heard = l.note;
      _heardFor = 0;
    }
    if (_heard > 0 && _heardFor > 0.07 && _held > 1.1) {
      final (int a, int b) = _figures[_heard % 12];
      final int up = (_heard ~/ 12 - 4).clamp(0, 2);
      final double sign = l.section.isOdd ? 1 : -1;
      if (a + up != _n || b + up != _m || sign != _sign) {
        _n = a + up;
        _m = b + up;
        _sign = sign;
        _held = 0;
      }
    }
    final double baseShake =
        l.presence * (0.2 + m.energy * 0.85 + m.beat * 1.15 + m.voice * 0.4);
    if (baseShake < 0.01) return;
    const double h = math.pi / 2;
    final double f = dt * 60;
    final double fresh = 0.004 * f;
    final double ease = 1 - math.pow(0.86, f).toDouble();
    for (int i = 0; i < _count; i++) {
      double x = _x[i], y = _y[i];
      // Inner grains react more to bass, outer grains to mids/treble.
      final double rNorm = (math.sqrt(x * x + (y / _tall) * (y / _tall)) * 0.72)
          .clamp(0.0, 1.0);
      final double localShake = baseShake * (0.55 + 0.75 * m.band(rNorm));
      final double pull = (0.14 * f * localShake).clamp(0.0, 1.0);
      final double jitter = 0.011 * math.sqrt(f) * localShake;
      final double qx = (x + 1) * h, qy = (y + 1) * h;
      final double a = math.cos(_n * qx), b = math.cos(_m * qy);
      final double c = math.cos(_m * qx), d = math.cos(_n * qy);
      final double s = a * b + _sign * c * d;
      final double gx =
          -h *
          (_n * math.sin(_n * qx) * b + _sign * _m * math.sin(_m * qx) * d);
      final double gy =
          -h *
          (_m * a * math.sin(_m * qy) + _sign * _n * c * math.sin(_n * qy));
      final double g = s * pull / (gx * gx + gy * gy + 1.2);
      final double q = jitter * (0.42 + s.abs()) * 2;
      final double dx =
          (-gx * g).clamp(-0.03, 0.03) + (_random.nextDouble() - 0.5) * q;
      final double dy =
          (-gy * g).clamp(-0.03, 0.03) + (_random.nextDouble() - 0.5) * q;
      x += dx;
      y += dy;
      // A little fresh sand all the time, or the lines thin out into clumps.
      if (_random.nextDouble() < fresh || x.abs() > 1 || y.abs() > _tall) {
        x = _random.nextDouble() * 2 - 1;
        y = (_random.nextDouble() * 2 - 1) * _tall;
        _speed[i] = 0;
      }
      _x[i] = x;
      _y[i] = y;
      _speed[i] +=
          (math.min(1.0, (dx.abs() + dy.abs()) * 70) - _speed[i]) * ease;
    }
  }

  @override
  void paint(Canvas canvas, Size size, SceneInput m) {
    VisualizerScene._backdrop(canvas, size, m);
    // On a box wider than tall the plate still spans the width.
    final double half = size.width / 2;
    final double ox = size.width / 2, oy = size.height / 2;
    _filled.fillRange(0, 8, 0);
    for (int i = 0; i < _count; i++) {
      final double x = _x[i], y = _y[i];
      final int across = (x + y / _tall + 2).floor().clamp(0, 3);
      final int bucket = across * 2 + (_speed[i] > 0.33 ? 1 : 0);
      final int at = _filled[bucket]++ * 2;
      _buckets[bucket][at] = ox + x * half;
      _buckets[bucket][at + 1] = oy + y * half;
    }
    final Paint paint = Paint()
      ..strokeWidth = (size.width / 190).clamp(1.0, 2.4)
      ..strokeCap = StrokeCap.square;
    for (int b = 0; b < 8; b++) {
      if (_filled[b] == 0) continue;
      final Color c = m.palette[b ~/ 2];
      paint.color = b.isOdd ? c : Color.lerp(Colors.white, c, 0.35)!;
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.sublistView(_buckets[b], 0, _filled[b] * 2),
        paint,
      );
    }
  }
}

/// Seven petals a second for the whole song, like the seeds of a sunflower.
class _Bloom extends VisualizerScene {
  static const double _rate = 7;
  // shortcut: the first 14 min of a song flower, raise for longer mixes.
  static const int _max = 6000;
  static const double _spriteW = 102, _spriteH = 60;
  final Float32List _loud = Float32List(_max)..fillRange(0, _max, -1);
  final Float32List _tone = Float32List(_max);
  final _Waves _waves = _Waves(0.95, 1.3);
  ui.Image? _petal;
  double _head = 0;
  double _spacing = 0.11;
  int _last = -1;
  int _first = 0;

  @override
  void newSong() {
    _loud.fillRange(0, _max, -1);
    _waves.reset();
    _head = 0;
    _spacing = 0.11;
    _last = -1;
    _first = 0;
  }

  @override
  void step(double dt, SceneInput m) {
    final VisualizerLevels l = m.levels;
    _head = math.min(math.max(0, m.position) * _rate, _max - 1.0);
    final int now = _head.floor();
    if (now != _last && l.presence > 0.05) {
      final bool jumped = _last < 0 || now < _last || now - _last > 6;
      if (_last < 0 || now < _first) _first = now;
      for (int i = jumped ? now : _last + 1; i <= now; i++) {
        // Mix absolute energy with adaptive loudness so quiet intros and loud
        // choruses stay visually distinct across the whole flower.
        final double dyn = 0.55 * l.energy + 0.45 * l.loud;
        _loud[i] = (dyn * 0.65 + l.beat * 0.25 + l.voice * 0.35).clamp(
          0.0,
          1.0,
        );
        _tone[i] = l.tone;
      }
      _last = now;
    }
    // The flower starts close up and slowly pulls back as it grows.
    final double reach = m.tall > 1.3 ? 1.3 : 0.95;
    final double target =
        reach / math.sqrt(math.max(_head - _first, 50) * 1.04);
    _spacing += (target - _spacing) * _k(dt, 0.5);
    _waves.step(dt, l.kick);
  }

  static ui.Image _drawPetal() {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    const double w = _spriteW, h = _spriteH, mid = h / 2;
    final Path shape = Path()
      ..moveTo(1, mid)
      ..cubicTo(w * 0.22, 3, w * 0.66, -3, w * 0.90, h * 0.20)
      ..quadraticBezierTo(w, h * 0.32, w - 1, mid)
      ..quadraticBezierTo(w, h * 0.68, w * 0.90, h * 0.80)
      ..cubicTo(w * 0.66, h + 3, w * 0.22, h - 3, 1, mid)
      ..close();
    canvas.drawPath(
      shape,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(w, 0),
          const [Color(0xFF3A3A3A), Color(0xFFD8D8D8), Colors.white],
          const [0, 0.72, 1],
        ),
    );
    canvas.clipPath(shape);
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3)
        ..color = const Color(0x59000000),
    );
    canvas.drawLine(
      const Offset(w * 0.2, mid),
      const Offset(w * 0.94, mid),
      Paint()
        ..strokeWidth = 2.5
        ..color = const Color(0x40FFFFFF),
    );
    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(w.toInt(), h.toInt());
    picture.dispose();
    return image;
  }

  @override
  void paint(Canvas canvas, Size size, SceneInput m) {
    VisualizerScene._backdrop(canvas, size, m);
    final int count = _head.floor() + 1;
    final Float32List transforms = Float32List(count * 4);
    final Float32List rects = Float32List(count * 4);
    final Int32List colors = Int32List(count);
    final double half = size.shortestSide / 2;
    final Offset o = size.center(Offset.zero);
    final double drift = 0.0016 * math.sin(m.flow * 0.07);
    final double turn = m.flow * 0.05;
    // A petal further out than this can't be seen.
    final double edge = size.longestSide / size.shortestSide * 1.5;
    int n = 0;
    for (int id = 0; id < count; id++) {
      final double k = _head - id;
      final double r = _spacing * math.sqrt(k);
      if (r > edge) continue;
      final bool heard = _loud[id] >= 0;
      final double l = heard ? _loud[id] : 0;
      final double wave = _waves.height(r, 8);
      final double live = m.band(math.min(r, 1)) * m.levels.presence;
      final double length =
          _spacing *
          (heard ? 2.3 + 2.8 * l * l + 1.2 * wave + 0.5 * live : 0.35) *
          (1 - math.exp(-k * 0.9));
      final double scale = length * half / _spriteW;
      final double a = id * (_golden + drift) + turn;
      final double c = math.cos(a), s = math.sin(a);
      final double base = math.max(0, r - _spacing * 1.1) * half;
      final double sc = scale * c, ss = scale * s;
      transforms[n * 4] = sc;
      transforms[n * 4 + 1] = ss;
      transforms[n * 4 + 2] = o.dx + c * base + ss * _spriteH / 2;
      transforms[n * 4 + 3] = o.dy + s * base - sc * _spriteH / 2;
      rects[n * 4 + 2] = _spriteW;
      rects[n * 4 + 3] = _spriteH;

      final double p = _tone[id].clamp(0.0, 1.0) * 3;
      final int i = math.min(p.floor(), 2);
      final Color x = m.palette[i], y = m.palette[i + 1];
      final double glow =
          (heard ? 0.85 + 0.35 * l : 0.3) + 0.3 * live + 0.7 * wave;
      // Squared for depth: the bare palette looks pale in small shapes.
      int part(double from, double to) {
        final double v = _mix(from, to, p - i);
        return ((v * (0.25 + 0.75 * v) * glow).clamp(0.0, 1.0) * 255).round();
      }

      colors[n++] =
          (heard ? 0xFF000000 : 0x66000000) |
          part(x.r, y.r) << 16 |
          part(x.g, y.g) << 8 |
          part(x.b, y.b);
    }
    canvas.drawRawAtlas(
      _petal ??= _drawPetal(),
      Float32List.sublistView(transforms, 0, n * 4),
      Float32List.sublistView(rects, 0, n * 4),
      Int32List.sublistView(colors, 0, n),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }
}

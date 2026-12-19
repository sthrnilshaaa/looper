import 'dart:math' as math;

import 'package:looper_player/features/playback/data/song_shape.dart';

/// What a seek bar knows about the song it draws.
///
/// With a [SongShape] that's the whole song. A streamed song is only known
/// where it has been heard: its shape fills in as it plays.
class SongGround {
  static const int _n = SongShape.points;

  /// The level of a moment nothing is known about yet.
  static const double _blank = 0.22;

  SongShape? _shape;
  double _shown = 0; // how far [_shape] has faded in
  final List<double> _level = List.filled(_n, _blank);
  final List<double> _heard = List.filled(_n, 0);
  final List<double> _heardCuts = [];

  static final Map<String, SongGround> _recent = {};

  /// The ground of the song at [path], shared so that the lyrics screen and
  /// the player know the same.
  static SongGround of(String path) {
    final SongGround ground = _recent.remove(path) ?? SongGround();
    _recent[path] = ground;
    if (_recent.length > 4) _recent.remove(_recent.keys.first);
    return ground;
  }

  set shape(SongShape? value) {
    if (value != null) _shape = value;
  }

  /// True while it still changes by itself.
  bool get settling => _shape != null && _shown < 1;

  void advance(double dt) {
    if (_shape != null) _shown = math.min(1, _shown + dt / 0.8);
    for (int i = 0; i < _n; i++) {
      final double h = _heard[i];
      if (h > 0 && h < 1) _heard[i] = math.min(1, h + dt * 2);
    }
  }

  /// The song plays at [f], this loud.
  void hear(double f, double loud) {
    final int i = (f * _n).floor().clamp(0, _n - 1);
    if (_heard[i] == 0) {
      _heard[i] = 0.01;
      _level[i] = loud;
    } else {
      _level[i] += (loud - _level[i]) * 0.04;
    }
  }

  /// A new part of the song started at [f].
  void cut(double f) {
    if (f < 0.02 || f > 0.98) return;
    if (_heardCuts.every((c) => (c - f).abs() > 0.03)) {
      _heardCuts
        ..add(f)
        ..sort();
    }
  }

  static double _read(List<double> a, double u) {
    final double p = u.clamp(0.0, 1.0) * (_n - 1);
    final int i = p.floor();
    return a[i] + (a[math.min(_n - 1, i + 1)] - a[i]) * (p - i);
  }

  /// How well the song is known at [u], `[0, 1]`.
  double known(double u) =>
      math.max(_shown, _heard[(u * _n).floor().clamp(0, _n - 1)]);

  double _sofar(double u) {
    final double heard = _read(_heard, u);
    return _blank + (_read(_level, u) - _blank) * heard;
  }

  /// Loudness at [u], `[0, 1]`.
  double at(double u) {
    final SongShape? shape = _shape;
    final double sofar = _shown < 1 ? _sofar(u) : 0;
    return shape == null
        ? sofar
        : sofar + (_read(shape.level, u) - sofar) * _shown;
  }

  double soft(double u, [double r = 0.008]) =>
      (at(u - r) + at(u) * 2 + at(u + r)) / 4;

  /// [at] as rolling hills.
  double hill(double u) {
    final SongShape? shape = _shape;
    double sofar = 0;
    if (_shown < 1) {
      for (int k = -2; k <= 2; k++) {
        sofar += _sofar(u + k * 0.006) / 5;
      }
    }
    return shape == null
        ? sofar
        : sofar + (_read(shape.ground, u) - sofar) * _shown;
  }

  /// Where the parts start, with 0 first and 1 last.
  List<double> get parts => [0, ...(_shape?.cuts ?? _heardCuts), 1];
}

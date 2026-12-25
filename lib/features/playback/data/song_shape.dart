import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Local file paths can be analyzed ahead of playback.
bool canAnalyzeSongPath(String path) =>
    Platform.isAndroid && p.isAbsolute(path);

/// What a whole song looks like: how loud each moment is, and where its
/// parts (verse, chorus...) change. The song-drawn seek bars use it.
@immutable
class SongShape {
  /// How many moments a song is cut into.
  static const int points = 320;

  /// Loudness per moment, start to end, `[0, 1]` over the song's own range.
  final List<double> level;

  /// [level] smoothed into hills, with loud songs spread out so they still
  /// have some.
  final List<double> ground;

  /// Where a new part starts, as fractions of the song; never 0 or 1.
  final List<double> cuts;

  const SongShape({
    required this.level,
    required this.ground,
    required this.cuts,
  });

  /// Works the shape out of [levels]: for each moment ([fps] a second) how
  /// loud everything, the lows and the highs are. Null for too short a song.
  static SongShape? from(Float32List levels, double fps) {
    final int n = levels.length ~/ 3;
    if (fps <= 0 || n < fps * 5) return null;
    Float32List pick(int k) =>
        Float32List.fromList([for (int i = 0; i < n; i++) levels[i * 3 + k]]);
    final Float32List all = pick(0);

    final Float32List smooth = _average(all, 4);
    final double low = _at(smooth, 0.03), high = _at(smooth, 0.99);
    final List<double> raw = [
      for (int i = 0; i < points; i++)
        _mean(smooth, i * n ~/ points, math.max((i + 1) * n ~/ points, 1)),
    ].map((v) => _unit(v, low, high, 1e-6)).toList();
    final double lo = _at(raw, 0.06), hi = _at(raw, 0.97);
    final List<double> level = [for (final v in raw) _unit(v, lo, hi, 0.05)];
    return SongShape(
      level: level,
      ground: _hills(level),
      cuts: _parts([all, pick(1), pick(2)], fps),
    );
  }

  /// A made-up song, for the settings preview.
  factory SongShape.demo() {
    const List<double> cuts = [0.11, 0.27, 0.42, 0.55, 0.71, 0.88];
    const List<double> parts = [0.25, 0.55, 0.9, 0.5, 0.95, 0.35, 0.7];
    final List<double> level = [
      for (int i = 0; i < points; i++)
        (parts[cuts.where((c) => c <= i / points).length] +
                0.12 * math.sin(i * 0.33) +
                0.1 * math.sin(i * 0.91 + 1))
            .clamp(0.05, 1.0),
    ];
    return SongShape(level: level, ground: _hills(level), cuts: cuts);
  }

  static List<double> _hills(List<double> level) {
    final List<double> wide = List.filled(points, 0);
    for (int i = 0; i < points; i++) {
      double sum = 0, weight = 0;
      for (int j = -10; j <= 10; j++) {
        final double g = math.exp(-(j / 4.5) * (j / 4.5));
        sum += level[(i + j).clamp(0, points - 1)] * g;
        weight += g;
      }
      wide[i] = sum / weight;
    }
    final List<double> order = [...wide]..sort();
    return [
      for (final v in wide)
        v * 0.35 + order.indexWhere((x) => x >= v) / points * 0.65,
    ];
  }

  /// Compares the sound of the 10 s before and after each half second: where
  /// they differ most, a new part starts.
  static List<double> _parts(List<Float32List> sound, double fps) {
    final int step = (fps / 2).round();
    final int m = sound.first.length ~/ step;
    const int side = 20;
    if (m <= 2 * side) return const [];
    final List<List<double>> features = [
      for (final s in sound)
        () {
          final f = [
            for (int i = 0; i < m; i++)
              math.log(_mean(s, i * step, (i + 1) * step) + 1e-4),
          ];
          final double mean = f.reduce((a, b) => a + b) / m;
          double spread = 0;
          for (final v in f) {
            spread += (v - mean) * (v - mean);
          }
          final double sd = math.sqrt(spread / m) + 0.05;
          return [for (final v in f) math.max(-2.5, (v - mean) / sd)];
        }(),
    ];
    final List<double> change = List.filled(m, 0);
    for (int i = side; i <= m - side; i++) {
      double sum = 0;
      for (final f in features) {
        double d = 0;
        for (int j = 0; j < side; j++) {
          d += f[i + j] - f[i - 1 - j];
        }
        sum += d * d / (side * side);
      }
      change[i] = math.sqrt(sum);
    }
    bool peak(int i) {
      for (int j = math.max(0, i - 8); j <= math.min(m - 1, i + 8); j++) {
        if (change[j] > change[i]) return false;
      }
      return true;
    }

    final List<int> found = [
      for (int i = 17; i < m - 16; i++)
        if (change[i] > 0.3 && peak(i)) i,
    ]..sort((a, b) => change[b].compareTo(change[a]));
    final List<int> cuts = [];
    for (final i in found) {
      if (cuts.length == 11) break;
      if (cuts.every((c) => (c - i).abs() > 22)) cuts.add(i);
    }
    cuts.sort();
    return [for (final c in cuts) c / m];
  }

  static Float32List _average(Float32List a, int r) {
    final Float32List out = Float32List(a.length);
    double sum = 0;
    int count = 0;
    for (int i = -r; i < a.length; i++) {
      if (i + r < a.length) {
        sum += a[i + r];
        count++;
      }
      if (i - r - 1 >= 0) {
        sum -= a[i - r - 1];
        count--;
      }
      if (i >= 0) out[i] = math.max(0, sum / count);
    }
    return out;
  }

  static double _mean(List<double> a, int from, int to) {
    double sum = 0;
    for (int i = from; i < to; i++) {
      sum += a[i];
    }
    return to > from ? sum / (to - from) : 0;
  }

  static double _at(List<double> a, double share) {
    final List<double> s = [...a]..sort();
    return s[math.min(s.length - 1, (share * s.length).floor())];
  }

  static double _unit(double v, double lo, double hi, double least) =>
      ((v - lo) / math.max(least, hi - lo)).clamp(0.0, 1.0);

  String toJson() => jsonEncode({
    'level': [for (final v in level) (v * 255).round()],
    'ground': [for (final v in ground) (v * 255).round()],
    'cuts': cuts,
  });

  static SongShape fromJson(String text) {
    final Map<String, dynamic> json = jsonDecode(text) as Map<String, dynamic>;
    List<double> list(String key, double scale) => [
      for (final v in json[key] as List) (v as num).toDouble() / scale,
    ];
    final shape = SongShape(
      level: list('level', 255),
      ground: list('ground', 255),
      cuts: list('cuts', 1),
    );
    if (shape.level.length != points || shape.ground.length != points) {
      throw const FormatException('song shape');
    }
    return shape;
  }
}

const MethodChannel _channel = MethodChannel('com.looper.player/song_shape');

/// The shape of the song file at a path: read once, then kept on disk. Null
/// for a song that isn't a file here, or that can't be read.
final songShapeProvider = FutureProvider.autoDispose.family<SongShape?, String>(
  (ref, path) async {
    if (!Platform.isAndroid) return null;
    try {
      final FileStat stat = await File(path).stat();
      if (stat.type != FileSystemEntityType.file) return null;
      // A changed file gets another name, and the version is for changes
      // to how the shape is worked out.
      final String name = md5
          .convert(
            utf8.encode(
              'v1|$path|${stat.size}|${stat.modified.millisecondsSinceEpoch}',
            ),
          )
          .toString();
      final Directory dir = Directory(
        p.join((await getTemporaryDirectory()).path, 'song_shapes'),
      );
      final File kept = File(p.join(dir.path, '$name.json'));
      if (await kept.exists()) {
        try {
          return SongShape.fromJson(await kept.readAsString());
        } on FormatException {
          // Cut short while it was written: read the song again.
        }
      }
      // Skipping through songs shouldn't start reading each of them.
      await Future<void>.delayed(const Duration(milliseconds: 700));
      if (!ref.mounted) return null;
      final Map<Object?, Object?>? read = await _channel
          .invokeMethod<Map<Object?, Object?>>('read', {'path': path});
      if (read == null) return null;
      final SongShape? shape = await compute(
        (a) => SongShape.from(a.$1, a.$2),
        (read['levels'] as Float32List, read['fps'] as double),
      );
      if (shape == null) return null;
      await dir.create(recursive: true);
      final File part = File('${kept.path}.part');
      await part.writeAsString(shape.toJson());
      await part.rename(kept.path);
      return shape;
    } catch (e) {
      debugPrint('Song shape: $e');
      return null;
    }
  },
);

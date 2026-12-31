import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/ui/widgets/player/player_gradient/gradient_audio_energy.dart';
import 'package:looper_player/ui/widgets/player/player_spectrum.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' show FftFrame, Player;

import 'expressive_player_widgets.dart';
import 'styled_player_layout.dart';

/// Cover outline of an M3 player style. [auto] gives each song its own;
/// [edge] is Scallop's full-width cover with a scalloped bottom.
enum M3ArtShape { auto, edge, squircle, scallop, clover, burst, arch, cookie }

enum M3ArtMotion { off, spin, pulse, morph }

/// One M3 style's cover options.
class M3ArtOptions {
  const M3ArtOptions({
    required this.shape,
    this.size = 1,
    this.motion = M3ArtMotion.off,
    this.speed = 1,
  });

  final M3ArtShape shape;

  /// Share of the style's own cover size.
  final double size;
  final M3ArtMotion motion;

  /// Of [M3ArtMotion.spin] and [M3ArtMotion.morph]; 1 is normal.
  final double speed;

  static const minSize = 0.70, maxSize = 1.40;

  /// Picked by the user on the phone (exported log, 2026-12-30).
  static M3ArtOptions defaultsFor(String style) => switch (style) {
    'm3scallop' => const M3ArtOptions(
      shape: M3ArtShape.edge,
      size: 1.15,
      motion: M3ArtMotion.pulse,
    ),
    'm3clover' => const M3ArtOptions(
      shape: M3ArtShape.cookie,
      size: 1.15,
      motion: M3ArtMotion.spin,
    ),
    'm3burst' => const M3ArtOptions(
      shape: M3ArtShape.auto,
      size: 1.15,
      motion: M3ArtMotion.spin,
      speed: 0.5,
    ),
    _ => const M3ArtOptions(
      shape: M3ArtShape.auto,
      size: 1.15,
      motion: M3ArtMotion.spin,
    ),
  };

  M3ArtOptions copyWith({
    M3ArtShape? shape,
    double? size,
    M3ArtMotion? motion,
    double? speed,
  }) {
    final next = shape ?? this.shape;
    final wanted = motion ?? this.motion;
    return M3ArtOptions(
      shape: next,
      size: (size ?? this.size).clamp(minSize, maxSize),
      // The full-width edge can't turn or change its outline.
      motion:
          next == M3ArtShape.edge &&
              (wanted == M3ArtMotion.spin || wanted == M3ArtMotion.morph)
          ? M3ArtMotion.off
          : wanted,
      speed: speed ?? this.speed,
    );
  }

  Map<String, dynamic> toJson() => {
    'shape': shape.name,
    'size': size,
    'motion': motion.name,
    'speed': speed,
  };

  static M3ArtOptions fromJson(String style, Object? raw) {
    final base = defaultsFor(style);
    if (raw is! Map) return base;
    final shape = M3ArtShape.values.asNameMap()[raw['shape']];
    final size = raw['size'], speed = raw['speed'];
    return base.copyWith(
      shape: shape == M3ArtShape.edge && style != 'm3scallop' ? null : shape,
      size: size is num && size.isFinite ? size.toDouble() : null,
      motion: M3ArtMotion.values.asNameMap()[raw['motion']],
      speed: speed is num && speed.isFinite
          ? speed.toDouble().clamp(0.5, 2.0)
          : null,
    );
  }
}

/// Cover options of the four M3 styles, by style name.
class M3ArtNotifier extends Notifier<Map<String, M3ArtOptions>> {
  static const storeKey = 'm3_art_v1';
  static const styles = ['m3wavy', 'm3scallop', 'm3clover', 'm3burst'];

  @override
  Map<String, M3ArtOptions> build() {
    final raw = LocalJsonStore.readSync(storeKey);
    // Until a style is changed it keeps the size all of them used to share,
    // if one was ever set.
    final shared = LocalJsonStore.readSync('player_art_scale_v1');
    final options = {
      for (final s in styles)
        s: raw is Map && raw[s] != null
            ? M3ArtOptions.fromJson(s, raw[s])
            : M3ArtOptions.defaultsFor(s).copyWith(
                size: shared is num && shared.isFinite
                    ? shared.toDouble()
                    : null,
              ),
    };
    _log(options);
    return options;
  }

  /// [save] is off for the steps of a slider drag. [change] gets the options
  /// as they are now: two quick taps can land before the tile rebuilds.
  void update(
    String style,
    M3ArtOptions Function(M3ArtOptions now) change, {
    bool save = true,
  }) {
    state = {...state, style: change(state[style]!)};
    if (!save) return;
    _log(state);
    unawaited(
      LocalJsonStore.write(storeKey, {
        for (final e in state.entries) e.key: e.value.toJson(),
      }),
    );
  }

  // One line per style in the exported log: the user shares it to say which
  // options should become the defaults.
  static void _log(Map<String, M3ArtOptions> options) {
    for (final e in options.entries) {
      unawaited(LoggerHelper.write('M3 artwork ${e.key}: ${e.value.toJson()}'));
    }
  }
}

final m3ArtProvider =
    NotifierProvider<M3ArtNotifier, Map<String, M3ArtOptions>>(
      M3ArtNotifier.new,
    );

/// The outline [shape] stands for with this song: never [M3ArtShape.auto].
M3ArtShape resolveM3Shape(
  M3ArtShape shape,
  String songKey,
  PlayerLayoutStyle style,
) => shape != M3ArtShape.auto
    ? shape
    : M3ArtShape.values.byName(
        expressiveShapeForSong(songKey, style.shapeSeed).name,
      );

/// The still outline of a resolved [shape].
CustomClipper<Path> m3ShapeClipper(M3ArtShape shape) => switch (shape) {
  M3ArtShape.edge => const ScallopEdgeClipper(),
  M3ArtShape.cookie => const Cookie12Clipper(),
  M3ArtShape.scallop => const ExpressiveShapeClipper(
    ExpressiveArtShape.scallop,
  ),
  M3ArtShape.clover => const ExpressiveShapeClipper(ExpressiveArtShape.clover),
  M3ArtShape.burst => const ExpressiveShapeClipper(ExpressiveArtShape.burst),
  M3ArtShape.arch => const ExpressiveShapeClipper(ExpressiveArtShape.arch),
  M3ArtShape.squircle ||
  M3ArtShape.auto => const ExpressiveShapeClipper(ExpressiveArtShape.squircle),
};

/// Shapes a morph goes through.
const kM3MorphShapes = [
  M3ArtShape.squircle,
  M3ArtShape.scallop,
  M3ArtShape.clover,
  M3ArtShape.burst,
  M3ArtShape.arch,
  M3ArtShape.cookie,
];

const int _kRays = 180;
final Map<M3ArtShape, List<double>> _rays = {};

/// How far [shape] reaches from its middle in each of [_kRays] directions,
/// where 1 is the edge of its box: any two shapes blend by these.
List<double> m3ShapeRays(M3ArtShape shape) => _rays[shape] ??= () {
  final path = m3ShapeClipper(shape).getClip(const Size.square(200));
  return List<double>.generate(_kRays, (i) {
    final a = i / _kRays * 2 * math.pi;
    double inside = 0, outside = 1.5;
    for (var n = 0; n < 12; n++) {
      final mid = (inside + outside) / 2;
      path.contains(
            Offset(
              100 + mid * 100 * math.cos(a),
              100 + mid * 100 * math.sin(a),
            ),
          )
          ? inside = mid
          : outside = mid;
    }
    return inside;
  }, growable: false);
}();

/// How much of its box's height a resolved [shape] really takes: a clover can
/// be drawn larger than its room without touching what's above and below.
double m3ShapeHeight(M3ArtShape shape, M3ArtMotion motion) {
  final rays = m3ShapeRays(shape);
  return switch (motion) {
    M3ArtMotion.morph => 1,
    M3ArtMotion.spin => math.min(1, rays.reduce(math.max)),
    _ => [
      for (var i = 0; i < _kRays; i++)
        (rays[i] * math.sin(i / _kRays * 2 * math.pi)).abs(),
    ].reduce(math.max),
  };
}

/// A cover in the outline of a resolved [shape], with its [motion].
/// [builder] gets the clipped cover and the live outline (for a visualizer
/// drawn on top).
class M3ShapedArt extends ConsumerStatefulWidget {
  const M3ShapedArt({
    super.key,
    required this.shape,
    required this.motion,
    required this.speed,
    required this.playing,
    required this.child,
    this.builder,
  });

  final M3ArtShape shape;
  final M3ArtMotion motion;
  final double speed;
  final bool playing;
  final Widget child;
  final Widget Function(Widget art, CustomClipper<Path> outline)? builder;

  @override
  ConsumerState<M3ShapedArt> createState() => _M3ShapedArtState();
}

class _M3ShapedArtState extends ConsumerState<M3ShapedArt>
    with SingleTickerProviderStateMixin {
  static const _turnSeconds = 48.0;
  static const _morphSeconds = 4.0;
  static const _changeSeconds = 0.32;

  late final Ticker _ticker = createTicker(_onTick);
  late final AppLifecycleListener _lifecycle;
  final ValueNotifier<int> _frame = ValueNotifier(0);
  final GradientAudioEnergy _energy = GradientAudioEnergy();
  StreamSubscription<FftFrame>? _fft;
  Player? _fftPlayer;
  late _M3OutlineClipper _outline = _M3OutlineClipper(this);
  Duration _last = Duration.zero;
  bool _visible = true;
  bool _reduced = false;
  bool _resumed = true;

  double _angle = 0;
  double _morph = 0;

  // The outline being left for a new one, and how far that has got.
  List<double>? _from;
  double _fromAngle = 0;
  double _change = 1;

  bool get _moving =>
      widget.playing && !_reduced && widget.motion != M3ArtMotion.off;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (s) {
        _resumed = s == AppLifecycleState.resumed;
        _sync();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled;
    _reduced = Motion.reducedOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(M3ShapedArt old) {
    super.didUpdateWidget(old);
    if (old.shape != widget.shape || old.motion != widget.motion) {
      final edge =
          old.shape == M3ArtShape.edge || widget.shape == M3ArtShape.edge;
      if (_reduced || edge) {
        _from = null;
        _change = 1;
        _fromAngle = 0;
      } else {
        _from = _raysNow(old.shape, old.motion);
        // The way back to upright is never more than half a turn.
        _fromAngle = old.motion == M3ArtMotion.spin
            ? math.atan2(math.sin(_angle), math.cos(_angle))
            : 0;
        _change = 0;
      }
      if (widget.motion == M3ArtMotion.spin) {
        _angle = old.motion == M3ArtMotion.spin ? _angle : 0;
      } else {
        _angle = 0;
      }
      _morph = 0;
      _outline = _M3OutlineClipper(this);
    }
    _sync();
  }

  void _sync() {
    final pulse =
        _moving && _visible && _resumed && widget.motion == M3ArtMotion.pulse;
    if (pulse) {
      // Crossmix changes the Player between songs: the build that follows
      // the song change lands here again.
      final player = ref.read(audioServiceProvider).player;
      if (_fft == null || !identical(player, _fftPlayer)) {
        _fft?.cancel();
        PlayerSpectrum.ensureConfigured(player);
        _fftPlayer = player;
        _fft = player.stream.fft.listen(
          (f) => _energy.addFrame(f.bands, f.bandLowHz, f.bandHighHz),
        );
      }
    } else {
      _fft?.cancel();
      _fft = null;
      _fftPlayer = null;
    }
    final tick =
        _moving ||
        _change < 1 ||
        (widget.motion == M3ArtMotion.pulse && !_reduced && !_energy.settled);
    if (tick && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!tick && _ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration now) {
    // Clamped so a hitch never makes the cover jump.
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = now;
    if (_change < 1) {
      _change = math.min(1, _change + dt / _changeSeconds);
      if (_change == 1) _from = null;
    }
    switch (widget.motion) {
      case M3ArtMotion.spin when widget.playing:
        _angle =
            (_angle + dt * widget.speed * 2 * math.pi / _turnSeconds) %
            (2 * math.pi);
      case M3ArtMotion.morph when widget.playing:
        _morph =
            (_morph + dt * widget.speed / _morphSeconds) %
            kM3MorphShapes.length;
      case M3ArtMotion.pulse:
        _energy.step(dt, playing: widget.playing);
      default:
    }
    _frame.value++;
    _sync();
  }

  double get _pulseScale => widget.motion == M3ArtMotion.pulse
      ? 1 + 0.045 * _energy.bassPulse + 0.012 * _energy.bass
      : 1;

  /// A shape whose corners stick out of the cover's circle shrinks to fit it
  /// while spinning, or the turned corners would leave the picture.
  static double _fit(M3ArtShape shape, M3ArtMotion motion) {
    if (motion != M3ArtMotion.spin) return 1;
    final reach = m3ShapeRays(shape).reduce(math.max);
    return reach <= 1 ? 1 : 1 / reach;
  }

  /// The still part of a morph step, as a share of it.
  double get _morphBlend {
    final f = ((_morph % 1 - 0.4) / 0.6).clamp(0.0, 1.0);
    return f * f * (3 - 2 * f);
  }

  List<double> _raysNow(M3ArtShape shape, M3ArtMotion motion) {
    final List<double> target;
    if (motion == M3ArtMotion.morph) {
      final order = [shape, ...kM3MorphShapes.where((s) => s != shape)];
      final i = _morph.floor() % order.length;
      target = _blend(
        m3ShapeRays(order[i]),
        m3ShapeRays(order[(i + 1) % order.length]),
        _morphBlend,
      );
    } else {
      final fit = _fit(shape, motion);
      target = [for (final r in m3ShapeRays(shape)) r * fit];
    }
    final from = _from;
    return from == null || _change >= 1
        ? target
        : _blend(from, target, AppCurves.standard.transform(_change));
  }

  static List<double> _blend(List<double> a, List<double> b, double t) => [
    for (var i = 0; i < _kRays; i++) a[i] + (b[i] - a[i]) * t,
  ];

  Path _path(Size size) {
    if (widget.shape == M3ArtShape.edge) {
      return const ScallopEdgeClipper().getClip(size);
    }
    final centre = size.center(Offset.zero);
    final double angle = widget.motion == M3ArtMotion.spin
        ? _angle
        : _change < 1
        ? _fromAngle * (1 - AppCurves.standard.transform(_change))
        : 0;
    final Path path;
    if (_change >= 1 && widget.motion != M3ArtMotion.morph) {
      // At rest: the shape's own exact curve.
      final fit = _fit(widget.shape, widget.motion);
      final box = Size(size.width * fit, size.height * fit);
      path = m3ShapeClipper(
        widget.shape,
      ).getClip(box).shift(-box.center(Offset.zero));
    } else {
      final r = size.shortestSide / 2;
      final rays = _raysNow(widget.shape, widget.motion);
      path = Path()
        ..addPolygon([
          for (var i = 0; i < _kRays; i++)
            Offset.fromDirection(i / _kRays * 2 * math.pi, rays[i] * r),
        ], true);
    }
    return (angle == 0
            ? path
            : path.transform(Matrix4.rotationZ(angle).storage))
        .shift(centre);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _fft?.cancel();
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final edge = widget.shape == M3ArtShape.edge;
    // Only the outline turns, so the picture stays upright and is painted
    // once.
    final art = ClipPath(
      clipper: _outline,
      child: RepaintBoundary(child: widget.child),
    );
    return RepaintBoundary(
      child: AnimatedScale(
        scale: edge || widget.playing || widget.motion == M3ArtMotion.off
            ? 1
            : 0.945,
        duration: _reduced ? Duration.zero : AppDurations.medium3,
        curve: AppCurves.overshoot,
        child: AnimatedBuilder(
          animation: _frame,
          builder: (_, child) => Transform.scale(
            scale: _pulseScale,
            alignment: edge ? Alignment.topCenter : Alignment.center,
            child: child,
          ),
          child: widget.builder?.call(art, _outline) ?? art,
        ),
      ),
    );
  }
}

class _M3OutlineClipper extends CustomClipper<Path> {
  _M3OutlineClipper(this._art) : super(reclip: _art._frame);

  final _M3ShapedArtState _art;

  @override
  Path getClip(Size size) => _art._path(size);

  @override
  bool shouldReclip(_M3OutlineClipper old) => old != this;
}

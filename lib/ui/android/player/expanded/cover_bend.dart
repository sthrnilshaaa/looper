import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/ui/widgets/player/player_background_switcher.dart';

const _kCoverBendKey = 'cover_bend';

/// Bending cover change: on the players with full-width art (Immersive,
/// Studio) the next song is wiped in by a soft edge that bends like cloth.
/// Off uses the plain slide.
final ValueNotifier<bool> coverBend = ValueNotifier(
  LocalJsonStore.readSync(_kCoverBendKey) != false,
);

void setCoverBend(bool value) {
  coverBend.value = value;
  unawaited(LocalJsonStore.write(_kCoverBendKey, value));
}

typedef _Programs = ({ui.FragmentProgram mask, ui.FragmentProgram blur});

// Values measured in the clip the user asked to match, frame by frame.
const double _kFinger = 0.55; // finger travel (of the width) for a full wipe
const double _kZoom = 0.07; // both pictures grow this much meanwhile
const double _kDrift = 0.02; // and drift sideways, of the width
const double _kOff = 0.22; // the edge rests this far off screen, blur included
const double _kBlur = 12; // blur at the edge, logical px on a 402 wide screen

class _Spring {
  _Spring([this.x = 0]);
  double x;
  double v = 0;

  /// Critically damped, solved exactly: stable at any frame rate.
  void step(double to, double stiffness, double dt) {
    final w = math.sqrt(stiffness);
    final d = x - to;
    final c = v + w * d;
    final e = math.exp(-w * dt);
    x = to + (d + c * dt) * e;
    v = (v - w * c * dt) * e;
  }
}

/// The edge as a strip of cloth: knots from top to bottom tied to their
/// neighbours. The ones by the finger are held by it, the others are dragged
/// along by the cloth between, so they trail, swing and settle. 0 = the next
/// song is hidden at that height, 1 = shown.
@visibleForTesting
class BendCloth {
  static const int knots = 33;
  final Float64List at = Float64List(knots);
  final Float64List _speed = Float64List(knots);
  final Float64List _push = Float64List(knots);

  /// [lead] is where the finger (or the end) pulls to, [y] its height as a
  /// share of the screen, [time] seconds for the idle sway.
  void step(
    double dt, {
    required double lead,
    required double y,
    required bool held,
    double time = 0,
  }) {
    // Small steps: the ties between knots are too stiff for a whole frame.
    final int n = (dt / 0.004).ceil();
    if (n == 0) return;
    final double h = dt / n;
    final double open = 4 * lead * (1 - lead);
    for (var k = 0; k < n; k++) {
      for (var i = 0; i < knots; i++) {
        final double ky = i / (knots - 1);
        final double near = math.exp(-math.pow((ky - y) / 0.17, 2));
        final int up = math.max(0, i - 1), down = math.min(knots - 1, i + 1);
        // Held still, the far ends keep hanging back and sway a little.
        final double hang = held
            ? open * (1 - near) * (0.24 + 0.05 * math.sin(ky * 5.8 + time * 1.7))
            : 0;
        final double pull = held ? 30 + 620 * near : 120 + 380 * near;
        final double drag = held ? 7 + 30 * near : 13;
        _push[i] =
            pull * (lead - hang - at[i]) +
            1500 * (at[up] + at[down] - 2 * at[i]) -
            drag * _speed[i] +
            60 * (_speed[up] + _speed[down] - 2 * _speed[i]);
      }
      for (var i = 0; i < knots; i++) {
        _speed[i] += _push[i] * h;
        at[i] += _speed[i] * h;
      }
    }
  }

  bool get shown => at.every((v) => v > 0.998);
  bool get hidden => at.every((v) => v < 0.002);
}

/// One song's full-screen picture above the live player.
class _Sheet {
  /// Covers everything, no edge.
  _Sheet.solid(this.song, {double zoom = 0})
    : dir = 1,
      auto = false,
      solid = true,
      target = 1,
      zoom = _Spring(zoom),
      lead = _Spring(1);

  _Sheet.behindEdge(this.song, this.dir, {this.auto = false})
    : solid = false,
      target = auto ? 1 : null,
      zoom = _Spring(1),
      lead = _Spring(0);

  final Song song;

  /// 1: comes from the right (next), -1: from the left (previous).
  final int dir;

  /// Not by finger: a button, the notification or the end of the song.
  final bool auto;
  bool solid;

  /// Null while the finger holds it, 1 = will cover, 0 = goes back.
  double? target;
  final _Spring lead;
  final _Spring zoom;
  final BendCloth cloth = BendCloth();
  double drift = 0;
  double opacity = 1;
  ui.FragmentShader? shader;

  /// The edge's 11 spline points, x as a share of the width.
  void writeEdge(ui.FragmentShader s, int at) {
    double x(int i) {
      final e = 1 + _kOff - cloth.at[i] * (1 + 2 * _kOff);
      return dir > 0 ? e : 1 - e;
    }

    const last = BendCloth.knots - 1;
    s.setFloat(at, 2 * x(0) - x(4));
    for (var i = 0; i <= 8; i++) {
      s.setFloat(at + 1 + i, x(i * 4));
    }
    s.setFloat(at + 10, 2 * x(last) - x(last - 4));
  }
}

/// Lets the cover's gesture drive the [CoverBend] on screen.
class CoverBendController {
  _CoverBendState? _state;

  /// False when nothing can bend: the caller slides the cover instead.
  bool get isOn => _state?.widget.enabled ?? false;

  /// Returns where the swipe goes on from: 0, or the travel of a cover
  /// caught on its way back.
  double start() => _state?._start() ?? 0;

  /// [travel]: finger travel as a share of the width, <0 toward next.
  /// [y]: the finger's height on the screen.
  void drag(double travel, double y) => _state?._drag(travel, y);

  /// [velocity] in widths per second.
  void release({required bool commit, double velocity = 0}) =>
      _state?._release(commit, velocity);

  /// The song didn't change after all.
  void revert() => _state?._revert();
}

class CoverBend extends StatefulWidget {
  const CoverBend({
    super.key,
    required this.controller,
    required this.song,
    required this.prev,
    required this.next,
    required this.expand,
    this.enabled = true,
    required this.scene,
    required this.child,
  });

  final CoverBendController controller;
  final Song song;
  final Song? prev;
  final Song? next;

  /// The player's open/close progress: any movement drops the pictures.
  final ValueListenable<double> expand;

  /// False while the art is hidden (lyrics, queue): songs crossfade then.
  final bool enabled;

  /// A song's still background and art, filling the screen. [active] is
  /// false while it only waits, laid out but not painted.
  final Widget Function(Song song, bool active) scene;

  /// The live background and art.
  final Widget child;

  static final ValueNotifier<_Programs?> _programs = ValueNotifier(null);
  static bool _loading = false;

  /// Whether the shaders are ready; [load] first.
  static ValueListenable<Object?> get ready => _programs;

  static Future<void> load() async {
    if (_loading) return;
    _loading = true;
    try {
      final p = await Future.wait([
        ui.FragmentProgram.fromAsset('media/shaders/cover_bend_mask.frag'),
        ui.FragmentProgram.fromAsset('media/shaders/cover_bend_blur.frag'),
      ]);
      _programs.value = (mask: p[0], blur: p[1]);
    } catch (e) {
      // The players keep the plain slide.
      LoggerHelper.write('CoverBend: shaders unavailable: $e');
    }
  }

  @override
  State<CoverBend> createState() => _CoverBendState();
}

class _Frame extends ChangeNotifier {
  void tick() => notifyListeners();
}

class _CoverBendState extends State<CoverBend>
    with SingleTickerProviderStateMixin {
  // The live player needs this long to change songs under a still picture.
  static const _handover = Duration(milliseconds: 250);

  late final Ticker _ticker = createTicker(_tick);
  final _Frame _frame = _Frame();
  final List<_Sheet> _sheets = [];
  final _Spring _liveZoom = _Spring();
  double _liveDrift = 0;
  Duration _last = Duration.zero;
  double _time = 0;
  double _y = 0.38;
  _Sheet? _held;
  double _tug = 0; // zoom from a pull with no song on that side
  Timer? _drop;
  bool _leaving = false;
  late final ui.FragmentShader _blur = CoverBend._programs.value!.blur
      .fragmentShader();

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
    widget.expand.addListener(_clear);
  }

  @override
  void didUpdateWidget(CoverBend old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      if (old.controller._state == this) old.controller._state = null;
      widget.controller._state = this;
    }
    if (old.expand != widget.expand) {
      old.expand.removeListener(_clear);
      widget.expand.addListener(_clear);
    }
    if (!widget.enabled) {
      _reset();
    } else if (old.song.path != widget.song.path) {
      _songChanged(old);
    }
  }

  @override
  void dispose() {
    if (widget.controller._state == this) widget.controller._state = null;
    widget.expand.removeListener(_clear);
    _drop?.cancel();
    _ticker.dispose();
    _forget(_sheets);
    _blur.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _forget(Iterable<_Sheet> sheets) {
    for (final s in sheets) {
      s.shader?.dispose();
      s.shader = null;
    }
  }

  bool _has(String path) => _sheets.any((s) => s.song.path == path);

  void _reset() {
    _drop?.cancel();
    _forget(_sheets);
    _sheets.clear();
    _held = null;
    _leaving = false;
    _tug = 0;
    _liveZoom
      ..x = 0
      ..v = 0;
    _liveDrift = 0;
    if (_ticker.isActive) _ticker.stop();
  }

  void _clear() {
    if (_sheets.isEmpty && !_ticker.isActive) return;
    _reset();
    if (mounted) setState(() {});
  }

  void _run() {
    _drop?.cancel();
    if (_leaving) {
      _leaving = false;
      for (final s in _sheets) {
        s.opacity = 1;
      }
    }
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  /// Called during build: the live player below now shows [widget.song].
  void _songChanged(CoverBend old) {
    final String path = widget.song.path;
    final _Sheet? top = _sheets.lastOrNull;
    if (top != null && top.song.path == path && top.target == 1) {
      // Our own swipe. The old song has to stay below until it is covered.
      if (!_sheets.first.solid) {
        if (_has(old.song.path)) return _reset();
        _sheets.insert(0, _Sheet.solid(old.song, zoom: _liveZoom.x));
      }
      return _run();
    }
    final int dir = path == old.next?.path
        ? 1
        : path == old.prev?.path
        ? -1
        : 0;
    // Only neighbours are drawn ahead; any other song crossfades as before.
    if (dir == 0 ||
        _held != null ||
        _has(path) ||
        !TickerMode.valuesOf(context).enabled) {
      return _reset();
    }
    if (_sheets.isEmpty) _sheets.add(_Sheet.solid(old.song));
    _y = 0.38;
    _sheets.add(_Sheet.behindEdge(widget.song, dir, auto: true));
    _run();
  }

  double _start() {
    final top = _sheets.lastOrNull;
    // Caught on its way back: go on from where it is.
    if (top == null || top.target != 0) return 0;
    top.target = null;
    _held = top;
    return -top.dir * top.lead.x * _kFinger;
  }

  void _drag(double f, double y) {
    _y = y.clamp(0.0, 1.0);
    if (f.abs() < 0.004 && _held == null) return;
    final int dir = f < 0 ? 1 : -1;
    if (_held != null && _held!.dir != dir) {
      // Dragged back past the start.
      _forget([_held!]);
      setState(() => _sheets.remove(_held));
      _held = null;
    }
    if (_held == null) {
      final Song? song = dir > 0 ? widget.next : widget.prev;
      if (song == null || song.path == widget.song.path) {
        _tug = math.min(1, f.abs()) * 0.6;
        return _run();
      }
      if (_has(song.path) || _sheets.length > 2) {
        // Straight back to a song that is still leaving.
        final keep = _sheets.last;
        final gone = _sheets.where((s) => s != keep).toList();
        _forget(gone);
        setState(() {
          _sheets.removeWhere(gone.contains);
          keep
            ..solid = true
            ..target = 1;
        });
        if (keep.song.path == song.path) return;
      }
      final sheet = _Sheet.behindEdge(song, dir);
      setState(() => _sheets.add(sheet));
      _held = sheet;
    }
    _tug = 0;
    _held!.lead.x = (f.abs() / _kFinger).clamp(0.0, 1.0);
    _run();
  }

  void _release(bool commit, double velocity) {
    _tug = 0;
    final held = _held;
    _held = null;
    if (held == null) return;
    held.target = commit ? 1 : 0;
    held.lead.v = (-velocity * held.dir / _kFinger).clamp(-12.0, 12.0);
    _run();
  }

  void _revert() {
    final top = _sheets.lastOrNull;
    if (top == null || top.song.path == widget.song.path) return;
    if (_sheets.length > 1) return _clear();
    top
      ..solid = false
      ..target = 0;
    _run();
  }

  void _tick(Duration now) {
    // A dropped frame must not throw the cloth.
    final double dt = math.min(
      0.034,
      (now - _last).inMicroseconds / Duration.microsecondsPerSecond,
    );
    _last = now;
    if (_leaving) {
      final s = _sheets.last;
      s.opacity -= dt * 1000 / _handover.inMilliseconds;
      if (s.opacity <= 0) return _clear();
      return _frame.tick();
    }
    _time += dt;
    final int before = _sheets.length;
    for (final s in _sheets) {
      if (s.solid) continue;
      if (s.target != null) s.lead.step(s.target!, s.auto ? 110 : 520, dt);
      s.cloth.step(
        dt,
        lead: s.lead.x,
        y: _y,
        held: s.target == null,
        time: _time,
      );
    }
    final gone = _sheets.where((s) {
      return !s.solid && s.target == 0 && s.lead.x < 0.002 && s.cloth.hidden;
    }).toList();
    _forget(gone);
    _sheets.removeWhere(gone.contains);
    for (var i = _sheets.length - 1; i >= 0; i--) {
      final s = _sheets[i];
      if (s.solid || s.target != 1 || s.lead.x < 0.998 || !s.cloth.shown) {
        continue;
      }
      s.solid = true;
      _forget(_sheets.take(i + 1));
      _sheets.removeRange(0, i);
      break;
    }

    // Each picture grows early while the one above wipes over it, and the
    // new one shrinks to its place only once it is chosen.
    double under(_Sheet? over) => over == null || over.target == 0
        ? 0
        : math.min(1, over.lead.x * 2.2);
    final first = _sheets.firstOrNull;
    _liveZoom.step(
      math.max(_tug, first == null || first.solid ? 0 : under(first)),
      220,
      dt,
    );
    _liveDrift = _liveZoom.x * -(first?.dir ?? 0) * _kDrift;
    for (var i = 0; i < _sheets.length; i++) {
      final s = _sheets[i];
      final over = i + 1 < _sheets.length ? _sheets[i + 1] : null;
      s.zoom.step(over != null ? under(over) : (s.target == 1 ? 0 : 1), 220, dt);
      s.drift = s.zoom.x * (over != null ? -over.dir : s.dir) * _kDrift;
    }

    if (_sheets.length != before) setState(() {});
    _frame.tick();
    _settle();
  }

  void _settle() {
    if (_held != null || _tug > 0) return;
    if (_sheets.isEmpty) {
      if (_liveZoom.x.abs() < 0.001) _clear();
      return;
    }
    final top = _sheets.last;
    if (_sheets.length > 1 || !top.solid || top.zoom.x.abs() > 0.001) return;
    _ticker.stop();
    // The live player is still fading to this song underneath.
    if (top.song.path != widget.song.path) return;
    _drop = Timer(kPlayerBackgroundFade + _handover, () {
      if (!mounted || _sheets.isEmpty) return;
      _run();
      _leaving = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final active = {for (final s in _sheets) s.song.path: s};
    // The song itself too, so a button's change has it at hand.
    final waiting = <String, Song>{
      for (final s in [widget.song, widget.next, widget.prev])
        if (widget.enabled && s != null && !active.containsKey(s.path)) s.path: s,
    };
    Widget sheet(Song song, _Sheet? s) => _SheetView(
      key: ValueKey(song.path),
      sheet: s,
      frame: _frame,
      child: ExcludeSemantics(
        child: RepaintBoundary(child: widget.scene(song, s != null)),
      ),
    );
    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          KeyedSubtree(
            key: const ValueKey('live'),
            child: AnimatedBuilder(
              animation: _frame,
              child: widget.child,
              builder: (context, child) => Transform(
                transform: _zoomed(
                  MediaQuery.sizeOf(context),
                  _liveZoom.x,
                  _liveDrift,
                ),
                child: child,
              ),
            ),
          ),
          for (final s in waiting.values) sheet(s, null),
          for (final s in _sheets) sheet(s.song, s),
          if (_sheets.any((s) => !s.solid) &&
              ui.ImageFilter.isShaderFilterSupported)
            IgnorePointer(
              key: const ValueKey('blur'),
              child: AnimatedBuilder(
                animation: _frame,
                child: const SizedBox.expand(),
                builder: (context, child) {
                  final edges = _sheets.where((s) => !s.solid).toList();
                  if (edges.isEmpty) return child!;
                  final mq = MediaQuery.of(context);
                  _blur
                    ..setFloat(
                      2,
                      _kBlur * mq.size.width / 402 * mq.devicePixelRatio,
                    )
                    ..setFloat(3, edges.length > 1 ? 1 : 0);
                  edges.last.writeEdge(_blur, 4);
                  edges[math.max(0, edges.length - 2)].writeEdge(_blur, 15);
                  return BackdropFilter(
                    filter: ui.ImageFilter.shader(_blur),
                    child: child,
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Zoomed around the middle of the screen, like the clip.
Matrix4 _zoomed(Size size, double zoom, double drift) {
  if (zoom == 0 && drift == 0) return Matrix4.identity();
  final double k = 1 + _kZoom * zoom;
  return Matrix4.diagonal3Values(k, k, 1)..setTranslationRaw(
    size.width / 2 * (1 - k) + drift * size.width * k,
    size.height / 2 * (1 - k),
    0,
  );
}

/// Paints a [_Sheet] zoomed and masked by its edge; without one the child is
/// laid out (so its images load ahead) but never painted. The frames only
/// repaint, they don't rebuild.
class _SheetView extends SingleChildRenderObjectWidget {
  const _SheetView({
    super.key,
    required this.sheet,
    required this.frame,
    required super.child,
  });

  final _Sheet? sheet;
  final Listenable frame;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSheet(sheet, frame);

  @override
  void updateRenderObject(BuildContext context, _RenderSheet renderObject) =>
      renderObject.sheet = sheet;
}

class _RenderSheet extends RenderProxyBox {
  _RenderSheet(this._sheet, this._frame);

  final Listenable _frame;
  _Sheet? _sheet;
  set sheet(_Sheet? value) {
    if (value == _sheet) return;
    _sheet = value;
    markNeedsPaint();
  }

  final LayerHandle<TransformLayer> _transform = LayerHandle();
  final LayerHandle<ShaderMaskLayer> _mask = LayerHandle();
  final LayerHandle<OpacityLayer> _opacity = LayerHandle();

  void _onFrame() {
    if (_sheet != null) markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _frame.addListener(_onFrame);
  }

  @override
  void detach() {
    _frame.removeListener(_onFrame);
    super.detach();
  }

  @override
  void dispose() {
    _transform.layer = null;
    _mask.layer = null;
    _opacity.layer = null;
    super.dispose();
  }

  @override
  bool get alwaysNeedsCompositing => true;

  // Touches go to the live player below.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final s = _sheet;
    if (s == null || child == null) return;
    void picture(PaintingContext context, Offset offset) {
      _transform.layer = context.pushTransform(
        true,
        offset,
        _zoomed(size, s.zoom.x, s.drift),
        super.paint,
        oldLayer: _transform.layer,
      );
    }

    if (s.solid) {
      _mask.layer = null;
      if (s.opacity >= 1) {
        _opacity.layer = null;
        return picture(context, offset);
      }
      _opacity.layer = context.pushOpacity(
        offset,
        (s.opacity.clamp(0.0, 1.0) * 255).round(),
        picture,
        oldLayer: _opacity.layer,
      );
      return;
    }
    final shader = s.shader ??= CoverBend._programs.value!.mask
        .fragmentShader();
    shader
      ..setFloat(0, size.width)
      ..setFloat(1, size.height)
      ..setFloat(2, s.dir.toDouble());
    s.writeEdge(shader, 3);
    final mask = _mask.layer ??= ShaderMaskLayer();
    mask
      ..shader = shader
      ..maskRect = offset & size
      ..blendMode = BlendMode.dstIn;
    context.pushLayer(mask, picture, offset);
  }
}

import 'dart:math' as math;
import 'dart:ui' show FramePhase, PlatformDispatcher;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logger_helper.dart';

/// What the user does, written into the session log next to what the app
/// does: taps / long presses / swipes with the text of what was touched,
/// screens opened and closed, app backgrounded, providers that failed. So an
/// exported log alone shows the steps that led to a problem.
///
/// Typed text is never logged (a tap on a field logs "text field"), and
/// these lines go only to the app's log file (LoggerHelper.record): never
/// to the system log, never reported.
abstract final class ActivityLog {
  static bool _installed = false;
  static AppLifecycleListener? _lifecycle;

  static void install() {
    if (_installed) return;
    _installed = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    _lifecycle = AppLifecycleListener(
      onStateChange: (s) {
        final now = DateTime.now();
        if (s == AppLifecycleState.paused) {
          _leftAt = now;
          final fps = _frames.flush();
          if (fps != null) log(fps);
        }
        final left = s == AppLifecycleState.resumed ? _leftAt : null;
        if (left != null) _leftAt = null;
        log(
          '[app] ${s.name}'
          '${left == null ? '' : ', opened again after ${now.difference(left).inSeconds} s'}',
        );
      },
    );
    // A screen that stands still shows here with where the time went.
    SchedulerBinding.instance.addTimingsCallback((timings) {
      final rate =
          PlatformDispatcher.instance.implicitView?.display.refreshRate;
      for (final t in timings) {
        final fps = _frames.add(
          vsync: t.timestampInMicroseconds(FramePhase.vsyncStart),
          build: t.buildDuration.inMicroseconds,
          raster: t.rasterDuration.inMicroseconds,
          hz: rate == null || rate <= 0 ? 60 : rate,
        );
        if (fps != null) log(fps);
        if (t.buildDuration < _stall && t.rasterDuration < _stall) continue;
        log(
          '[frozen] a frame took ${t.buildDuration.inMilliseconds} ms to '
          'build, ${t.rasterDuration.inMilliseconds} ms to draw',
        );
      }
    });
  }

  static const _stall = Duration(milliseconds: 700);
  static final _frames = FrameStats();
  static DateTime? _leftAt;

  static void log(String line) => LoggerHelper.record(line);

  // --- Touches -------------------------------------------------------------

  static final Map<int, (Offset, Duration)> _down = {};

  static void _onPointer(PointerEvent e) {
    if (e is PointerDownEvent) {
      _down[e.pointer] = (e.position, e.timeStamp);
    } else if (e is PointerUpEvent) {
      final start = _down.remove(e.pointer);
      if (start == null) return;
      final (from, at) = start;
      final moved = e.position - from;
      final held = e.timeStamp - at;
      final where = '(${e.position.dx.round()},${e.position.dy.round()})';
      if (moved.distance < 18) {
        final what = describeAt(from, e.viewId);
        final kind = held > const Duration(milliseconds: 500)
            ? 'long press'
            : 'tap';
        log('[$kind] ${what ?? '?'} $where');
      } else if (moved.distance > 120) {
        final dir = moved.dx.abs() > moved.dy.abs()
            ? (moved.dx > 0 ? 'right' : 'left')
            : (moved.dy > 0 ? 'down' : 'up');
        log('[swipe $dir] from ${describeAt(from, e.viewId) ?? '?'} $where');
      }
    } else if (e is PointerCancelEvent) {
      _down.remove(e.pointer);
    }
  }

  /// The label, tooltip or text of what is under [position]: the innermost
  /// one found, else the first text inside the touched control.
  static String? describeAt(Offset position, int viewId) {
    try {
      final result = HitTestResult();
      RendererBinding.instance.hitTestInView(result, position, viewId);
      final path = [
        for (final e in result.path)
          if (e.target is RenderObject) e.target as RenderObject,
      ];
      for (final t in path.take(14)) {
        final own = _ownLabel(t);
        if (own != null) return own;
      }
      for (final t in path.take(8)) {
        final texts = <String>[];
        _collectText(t, texts, 0);
        if (texts.isNotEmpty) return texts.join(' / ');
      }
    } catch (_) {}
    return null;
  }

  static String? _ownLabel(RenderObject t) {
    if (t is RenderEditable) return 'text field';
    if (t is RenderParagraph) return _clip(t.text.toPlainText());
    if (t is RenderSemanticsAnnotations) {
      final p = t.properties;
      for (final l in [p.label, p.tooltip, p.hint]) {
        if (l != null && l.trim().isNotEmpty) return _clip(l);
      }
    }
    return null;
  }

  static void _collectText(RenderObject node, List<String> out, int depth) {
    if (out.length >= 2 || depth > 8) return;
    if (node is RenderEditable) return; // never what was typed
    if (node is RenderParagraph) {
      final text = node.text.toPlainText().trim();
      if (text.isNotEmpty) out.add(_clip(text));
      return;
    }
    node.visitChildren((c) => _collectText(c, out, depth + 1));
  }

  static String _clip(String s) {
    final one = s.replaceAll('\n', ' ').trim();
    return '"${one.substring(0, math.min(one.length, 60))}"';
  }
}

/// Logs screens opened and closed on one navigator ([name]: "root", "tab").
class ActivityNavObserver extends NavigatorObserver {
  final String name;
  ActivityNavObserver(this.name);

  static String _route(Route<dynamic>? r) {
    if (r == null) return '-';
    final label = r.settings.name;
    final kind = r.runtimeType.toString().split('<').first;
    return label == null ? kind : '$label ($kind)';
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      ActivityLog.log('[screen:$name] open ${_route(route)}');

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      ActivityLog.log(
        '[screen:$name] close ${_route(route)} -> ${_route(previousRoute)}',
      );

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      ActivityLog.log(
        '[screen:$name] replace ${_route(oldRoute)} -> ${_route(newRoute)}',
      );
}

/// Logs every provider that fails (what didn't load, and why), and changes
/// of the providers named in [watched] (the current tab, ...).
final class LogProviderObserver extends ProviderObserver {
  final Set<Object> watched;
  const LogProviderObserver({this.watched = const {}});

  static String _name(ProviderObserverContext c) =>
      c.provider.name ?? c.provider.runtimeType.toString();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) => LoggerHelper.record(
    '[failed] ${_name(context)}: $error\n'
    '${stackTrace.toString().split('\n').take(8).join('\n')}',
  );

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (!watched.contains(context.provider)) return;
    ActivityLog.log('[state] ${_name(context)}: $previousValue -> $newValue');
  }
}

/// Frame times summed up per stretch of movement, so an exported log shows
/// where the app dropped frames. A stretch ends after half a second without a
/// frame, or after 5 s; only one with slow frames is worth a line.
class FrameStats {
  int _count = 0, _slow = 0, _build = 0, _raster = 0, _moving = 0;
  int? _first, _last;
  double _hz = 60;

  /// Times are in microseconds. Returns the line of the stretch this frame
  /// closed, if it had slow frames.
  String? add({
    required int vsync,
    required int build,
    required int raster,
    required double hz,
  }) {
    final gap = _last == null ? 0 : vsync - _last!;
    final line = gap > 500000 || (_first != null && vsync - _first! > 5000000)
        ? flush()
        : null;
    final budget = 1000000 / hz;
    _hz = hz;
    _count++;
    // Building and drawing run side by side: each has a whole frame.
    if (build > budget || raster > budget) _slow++;
    if (build > _build) _build = build;
    if (raster > _raster) _raster = raster;
    // Longer gaps are an animation resting (a typing cursor), not a drop.
    if (_last != null && vsync - _last! < 100000) _moving += vsync - _last!;
    _first ??= vsync;
    _last = vsync;
    return line;
  }

  /// Ends the stretch now.
  String? flush() {
    final line = _slow == 0
        ? null
        : '[fps] ${_moving == 0 ? '?' : ((_count - 1) * 1000000 / _moving).round()}'
              ' of ${_hz.round()} fps, $_slow of $_count frames slow, '
              'worst: ${(_build / 1000).round()} ms to build, '
              '${(_raster / 1000).round()} ms to draw';
    _count = _slow = _build = _raster = _moving = 0;
    _first = _last = null;
    return line;
  }
}

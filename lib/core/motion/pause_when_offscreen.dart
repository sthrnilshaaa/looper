import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Pauses the decorative animation in [child] (its tickers, via
/// [TickerMode]) while it is scrolled out of its nearest scroll view's
/// viewport, and isolates its repaints in a [RepaintBoundary] so a looping
/// animation never repaints the list around it.
///
/// Hidden tabs, covered routes and a backgrounded app are already paused by
/// the shell's TickerMode, the Navigator's Overlay and the engine; this
/// covers the one case those miss - an element that is still mounted but
/// off screen (a non-lazy scroll view, or a lazy one's cache extent).
///
/// Use it only around animations that loop on their own. Wrapping static
/// content adds a layer for nothing.
class PauseWhenOffscreen extends StatefulWidget {
  const PauseWhenOffscreen({super.key, required this.child});

  final Widget child;

  @override
  State<PauseWhenOffscreen> createState() => _PauseWhenOffscreenState();
}

class _PauseWhenOffscreenState extends State<PauseWhenOffscreen> {
  ScrollPosition? _position;
  bool _visible = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScrollPosition? next = Scrollable.maybeOf(context)?.position;
    if (next != _position) {
      _position?.removeListener(_check);
      _position = next?..addListener(_check);
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final RenderObject? self = context.findRenderObject();
    final ScrollableState? scrollable = Scrollable.maybeOf(context);
    final RenderObject? viewport = scrollable?.context.findRenderObject();
    if (self is! RenderBox ||
        viewport is! RenderBox ||
        !self.attached ||
        !self.hasSize ||
        !viewport.hasSize) {
      return;
    }
    final Rect mine = MatrixUtils.transformRect(
      self.getTransformTo(viewport),
      Offset.zero & self.size,
    );
    final bool visible = mine.overlaps(Offset.zero & viewport.size);
    if (visible != _visible) setState(() => _visible = visible);
  }

  @override
  Widget build(BuildContext context) {
    return TickerMode(
      enabled: _visible,
      child: RepaintBoundary(child: widget.child),
    );
  }
}

/// Freezes [child] into a single [ui.Image] snapshot while [moving] is true
/// and pauses its tickers (`!moving && tickerEnabled`), so scrolling or moving
/// heavy subtrees (with `BackdropFilter` blurs, `FittedBox`, or animations)
/// paints a flat GPU texture with zero per-frame blur or animation overhead.
class FreezeWhileMoving extends StatefulWidget {
  const FreezeWhileMoving({
    super.key,
    required this.moving,
    required this.child,
    this.tickerEnabled = true,
  });

  final ValueListenable<bool> moving;
  final bool tickerEnabled;
  final Widget child;

  @override
  State<FreezeWhileMoving> createState() => _FreezeWhileMovingState();
}

class _FreezeWhileMovingState extends State<FreezeWhileMoving> {
  final GlobalKey _boundaryKey = GlobalKey();
  ui.Image? _frozen;
  double _frozenRatio = 1;
  bool _capturing = false;

  ui.Image? _syncFreeze(bool moving) {
    if (moving && _frozen == null && !_capturing) {
      _capturing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _capturing = false;
        if (!mounted || _frozen != null || !widget.moving.value) return;
        final box =
            _boundaryKey.currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        if (box == null || !box.hasSize) return;
        final ratio = MediaQuery.devicePixelRatioOf(context);
        try {
          _frozen = box.toImageSync(pixelRatio: ratio);
          _frozenRatio = ratio;
          setState(() {});
        } catch (_) {}
      });
    } else if (!moving && _frozen != null) {
      _release();
    }
    return _frozen;
  }

  void _release() {
    final old = _frozen!;
    _frozen = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    if (_frozen != null) _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.moving,
      child: widget.child,
      builder: (context, moving, child) {
        final frozen = _syncFreeze(moving);
        return Stack(
          fit: StackFit.passthrough,
          children: [
            Offstage(
              offstage: frozen != null,
              child: TickerMode(
                enabled: !moving && widget.tickerEnabled,
                child: RepaintBoundary(key: _boundaryKey, child: child!),
              ),
            ),
            if (frozen != null)
              RawImage(
                image: frozen,
                scale: _frozenRatio,
                alignment: Alignment.topLeft,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
              ),
          ],
        );
      },
    );
  }
}

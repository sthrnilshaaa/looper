import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:looper_player/core/utils/motion.dart';

/// Glides a scrollable to where a mouse wheel notch would have jumped it.
///
/// Flutter applies wheel events in one step, which looks like stutter beside
/// touch scrolling. Wrap a [Scrollable] (see LooperScrollBehavior); the
/// innermost one that can still move takes the event, as usual.
class SmoothWheelScroll extends StatefulWidget {
  const SmoothWheelScroll({
    super.key,
    required this.controller,
    required this.axisDirection,
    required this.child,
  });

  final ScrollController? controller;
  final AxisDirection axisDirection;
  final Widget child;

  static const Duration duration = Duration(milliseconds: 180);

  @override
  State<SmoothWheelScroll> createState() => _SmoothWheelScrollState();
}

class _SmoothWheelScrollState extends State<SmoothWheelScroll> {
  // The scrollables under the pointer for the event being dispatched,
  // outermost first.
  static final List<_SmoothWheelScrollState> _under = [];

  // Where the running glide is heading; more notches add to it.
  double? _target;

  void _onSignal(PointerSignalEvent event) {
    // Touchpads arrive as pan gestures and are already continuous.
    if (event is! PointerScrollEvent || event.kind != PointerDeviceKind.mouse) {
      return;
    }
    _under.add(this);
    // The outermost wrapper hears the event first, ahead of every Scrollable's
    // own listener, so it claims it; by the time the claim is resolved all the
    // wrappers under the pointer are in the list.
    if (_under.length == 1) {
      GestureBinding.instance.pointerSignalResolver.register(event, _resolve);
    }
  }

  static void _resolve(PointerSignalEvent event) {
    final under = List.of(_under.reversed);
    _under.clear();
    for (final state in under) {
      if (state.mounted && state._scroll(event as PointerScrollEvent)) return;
    }
  }

  bool _scroll(PointerScrollEvent event) {
    final controller = widget.controller;
    if (controller == null || controller.positions.length != 1) return false;
    final position = controller.position;
    if (!position.hasContentDimensions ||
        !position.physics.shouldAcceptUserOffset(position)) {
      return false;
    }
    // As Scrollable does it: Shift turns the wheel sideways.
    final keys = HardwareKeyboard.instance.logicalKeysPressed;
    final flipped =
        keys.contains(LogicalKeyboardKey.shiftLeft) ||
        keys.contains(LogicalKeyboardKey.shiftRight);
    final vertical = axisDirectionToAxis(widget.axisDirection) == Axis.vertical;
    var delta = vertical != flipped
        ? event.scrollDelta.dy
        : event.scrollDelta.dx;
    if (axisDirectionIsReversed(widget.axisDirection)) delta = -delta;
    if (delta == 0) return false;

    // Carry on from the running glide, unless the wheel turned back.
    final running = _target;
    final from = running != null && (running - position.pixels) * delta > 0
        ? running
        : position.pixels;
    final target = (from + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target == position.pixels) return false;

    if (Motion.reducedOf(context)) {
      position.jumpTo(target);
      return true;
    }
    _target = target;
    position
        .animateTo(
          target,
          duration: SmoothWheelScroll.duration,
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
          if (_target == target) _target = null;
        });
    return true;
  }

  @override
  Widget build(BuildContext context) =>
      _HitFirstListener(onSignal: _onSignal, child: widget.child);
}

/// A [Listener] listed in the hit test before its child, so it hears an event
/// before anything inside it does.
class _HitFirstListener extends SingleChildRenderObjectWidget {
  const _HitFirstListener({required this.onSignal, required super.child});

  final PointerSignalEventListener onSignal;

  @override
  _RenderHitFirstListener createRenderObject(BuildContext context) =>
      _RenderHitFirstListener(onSignal);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderHitFirstListener renderObject,
  ) => renderObject.onSignal = onSignal;
}

class _RenderHitFirstListener extends RenderProxyBox {
  _RenderHitFirstListener(this.onSignal);

  PointerSignalEventListener onSignal;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    result.add(BoxHitTestEntry(this, position));
    return hitTestChildren(result, position: position);
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerSignalEvent) onSignal(event);
  }
}

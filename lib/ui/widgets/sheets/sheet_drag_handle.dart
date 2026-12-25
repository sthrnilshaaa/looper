import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/services/haptics/app_haptics.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

const _handleColor = AppColors.grey4D;

/// The sheets' drag handle (Figma Frame 68014): an 85 x 7 tab in #4D4D4D,
/// nearly square on top and rounded below, 15 below the sheet's top edge
/// (callers keep that gap).
///
/// While the sheet is pulled down by a finger it bends into a chevron (﹀)
/// and springs flat again on release. It reads the enclosing popup route's
/// animation, which the modal sheet's drag moves below 1, so call sites need
/// nothing; outside a popup route it stays the static tab.
class SheetDragHandle extends StatefulWidget {
  const SheetDragHandle({super.key, this.color = _handleColor});

  final Color color;

  @override
  State<SheetDragHandle> createState() => _SheetDragHandleState();
}

class _SheetDragHandleState extends State<SheetDragHandle>
    with SingleTickerProviderStateMixin {
  // Unbounded so the easeOutBack release overshoots a little past flat.
  late final AnimationController _bend = AnimationController.unbounded(
    vsync: this,
  );
  Animation<double>? _route;
  final Set<int> _pointers = {};
  // Only a grab that starts on a resting sheet bends it: open/close
  // animations and re-grabs mid-snap never show a chevron.
  bool _grabbedAtRest = false;
  bool _ticked = false;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    final animation =
        SheetProgress.maybeOf(context) ??
        (route is PopupRoute ? route.animation : null);
    if (animation == _route) return;
    _route?.removeListener(_update);
    _route = animation?..addListener(_update);
  }

  // Global so the handle sees the finger wherever on the sheet it lands.
  void _onPointer(PointerEvent event) {
    if (event is PointerDownEvent) {
      if (_pointers.isEmpty) {
        _grabbedAtRest = _route?.status == AnimationStatus.completed;
      }
      _pointers.add(event.pointer);
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (!_pointers.remove(event.pointer) || _pointers.isNotEmpty) return;
      _grabbedAtRest = false;
      _ticked = false;
      if (_bend.value != 0) {
        _bend.animateTo(
          0,
          duration: AppDurations.short4,
          curve: AppCurves.overshoot,
        );
      }
    }
  }

  void _update() {
    final route = _route;
    if (route == null ||
        !_grabbedAtRest ||
        _pointers.isEmpty ||
        route.status == AnimationStatus.reverse) {
      return;
    }
    // ~12 % of the sheet's travel gives the full chevron.
    final bend = ((1 - route.value) * 8).clamp(0.0, 1.0);
    _bend.value = bend;
    if (bend == 1 && !_ticked) {
      _ticked = true;
      AppHaptics.tick();
    }
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _route?.removeListener(_update);
    _bend.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 85,
      height: 7,
      child: AnimatedBuilder(
        animation: _bend,
        builder: (context, child) => _bend.value.abs() < 0.001
            ? child!
            : CustomPaint(painter: _ChevronPainter(_bend.value, widget.color)),
        // At rest: exactly the Figma tab.
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(1.17),
              bottom: Radius.circular(5.83),
            ),
          ),
        ),
      ),
    ),
  );
}

/// For a sheet that moves itself rather than through its route (a
/// DraggableScrollableSheet): its 0..1 progress, 1 = resting open. The handle
/// bends from this instead of the route animation.
class SheetProgress extends InheritedWidget {
  const SheetProgress({
    super.key,
    required this.progress,
    required super.child,
  });

  final Animation<double>? progress;

  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SheetProgress>()?.progress;

  @override
  bool updateShouldNotify(SheetProgress old) => old.progress != progress;
}

/// Two round-capped halves pivoting about the centre by ±14° at full bend,
/// ends up and middle down (﹀), kept vertically centred in the 7 px box.
class _ChevronPainter extends CustomPainter {
  _ChevronPainter(this.bend, this.color);

  final double bend;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.height;
    // Squeezes to 80 % wide as it bends, so pulling down reads as a pinch.
    final width = size.width * (1 - 0.2 * bend.clamp(0.0, 1.0));
    final half = (width - stroke) / 2; // caps add stroke/2 at each end
    final angle = bend * 14 * math.pi / 180;
    final dx = half * math.cos(angle);
    final dy = half * math.sin(angle);
    final c = Offset(size.width / 2, size.height / 2 + dy / 2);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - dx, c.dy - dy)
        ..lineTo(c.dx, c.dy)
        ..lineTo(c.dx + dx, c.dy - dy),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.bend != bend || old.color != color;
}

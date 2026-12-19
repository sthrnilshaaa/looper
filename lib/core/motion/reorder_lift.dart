import 'package:flutter/material.dart';

import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/motion.dart';

/// `proxyDecorator` for reorderable lists: the dragged row grows a little
/// and casts a soft shadow, so it reads as picked up (Home's card reorder
/// does the same with its own card shape).
Widget reorderLift(Widget child, int index, Animation<double> animation) {
  return AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final double t = AppCurves.emphasized.transform(animation.value);
      return Transform.scale(
        scale: Motion.reducedOf(context) ? 1 : 1 + 0.02 * t,
        child: Material(
          // Opaque like the default proxy, so the row never shows the rows
          // it passes over.
          color: Theme.of(context).canvasColor,
          borderRadius: BorderRadius.circular(AppRadius.tile),
          elevation: 8 * t,
          shadowColor: Colors.black.withValues(alpha: 0.5),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      );
    },
  );
}

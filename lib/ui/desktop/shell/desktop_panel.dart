import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';

/// Corner radius of every pane of the desktop window: the page, the player,
/// Looper Connect, the sidebar and the music bar.
const double kDesktopPanelRadius = AppRadius.desktopPanel;

/// Space between two panes, and between a pane and the window's edge.
const double kDesktopPanelGap = AppSpacing.s8;

/// One rounded pane of the desktop window. The window draws a single
/// background (artwork blur, gradient or plain) and every pane is the same
/// faint layer over it, so they read as one surface.
class DesktopPanel extends ConsumerWidget {
  const DesktopPanel({super.key, required this.child, this.flat = false});

  final Widget child;

  /// No fill, border or corners: lyrics-only full screen.
  final bool flat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overArt = ref.watch(
      settingsProvider.select((s) => s.enableDynamicTheming),
    );
    final radius = BorderRadius.circular(flat ? 0 : kDesktopPanelRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: flat
            ? Colors.transparent
            : overArt
            ? AppColors.black35
            : AppColors.white5,
        borderRadius: radius,
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: flat ? Colors.transparent : AppColors.white7,
          ),
        ),
        child: ClipRRect(
          borderRadius: radius,
          // Own Material: ink from the page paints on the pane, inside its
          // corners, instead of on the window behind it.
          // Own layer: one pane repainting leaves the others alone.
          child: RepaintBoundary(
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}

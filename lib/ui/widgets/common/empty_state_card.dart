import 'package:flutter/material.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/ui/android/widgets/premium_section.dart';

/// Shared "nothing here yet" layout (icon badge + bold title + dimmed
/// subtitle, optionally followed by an action) - used so every empty grid/
/// list in the app reads at the same tier of polish instead of some falling
/// back to a bare centered [Text]. Mirrors the look [EmptyLibraryView]
/// already established for the Songs/Home empty state.
class EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color? accentColor;
  final Widget? action;

  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.accentColor,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final bool reduced = Motion.reducedOf(context);
    // Settles in once when it first appears (a fade and an 8px rise) instead
    // of the empty screen snapping in. Rebuilds don't replay it.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.medium1,
      curve: AppCurves.emphasized,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, reduced ? 0 : 8 * (1 - t)),
          child: child,
        ),
      ),
      child: _card(context),
    );
  }

  Widget _card(BuildContext context) {
    final accent = accentColor ?? Theme.of(context).colorScheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: PremiumSection(
          borderRadius: BorderRadius.circular(UiUtils.cardCorner(24)),
          useBlur: true,
          // Static background behind it: a live blur looks the same.
          forceNoBlur: true,
          useExpanded: false,
          padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.02),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.04),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: accent.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppFonts.jostStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 12),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: AppFonts.jostStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.4),
                    height: 1.5,
                  ),
                ),
              ],
              if (action != null) ...[const SizedBox(height: 36), action!],
            ],
          ),
        ),
      ),
    );
  }
}

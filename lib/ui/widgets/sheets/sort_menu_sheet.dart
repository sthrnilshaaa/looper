import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/android/widgets/premium_section.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// One row of a [SortMenuSheet].
class SortMenuItem {
  const SortMenuItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
}

/// Sort / filter menu drawn like the player's song menu sheet: dark sheet,
/// handle, Space Grotesk header, then 5%-white rounded row tiles in Stack
/// Sans; the picked row is brighter with a white check. Tapping a row
/// closes the sheet.
class SortMenuSheet extends ConsumerWidget {
  const SortMenuSheet({
    super.key,
    required this.title,
    required this.items,
    this.trailing,
  });

  final String title;
  final List<SortMenuItem> items;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SheetSurface(
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.s15),
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s22,
                AppSpacing.s21,
                AppSpacing.s22,
                AppSpacing.s20,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.activeFontFamily,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        height: 23 / 18,
                        letterSpacing: -0.36,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s30),
              color: Colors.white.withValues(alpha: 0.02),
            ),
            Flexible(
              child: SingleChildScrollView(
                physics: const LooperScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s22,
                  AppSpacing.s16,
                  AppSpacing.s22,
                  37,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.s8),
                      _SortMenuRow(
                        item: items[i],
                        onTap: () {
                          AppHaptics.selection();
                          final action = items[i].onTap;
                          Navigator.pop(context);
                          // Run after the pop frame starts so heavy list re-sorts
                          // don't stall frame 0 of the sheet close animation.
                          WidgetsBinding.instance.addPostFrameCallback(
                            (_) => action(),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The song menu's full-width row tile: icon then label on 5% white.
class _SortMenuRow extends StatelessWidget {
  const _SortMenuRow({required this.item, required this.onTap});

  final SortMenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final on = item.selected;
    final reduced = Motion.reducedOf(context);
    final duration = reduced ? Duration.zero : AppDurations.short4;
    return BouncyTap(
      pressedScale: 0.97,
      onTap: onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: AppCurves.inOut,
        height: 56,
        decoration: BoxDecoration(
          color: on ? Colors.white.withValues(alpha: 0.1) : AppColors.sheetCard,
          borderRadius: BorderRadius.circular(AppRadius.ml),
        ),
        child: Row(
          children: [
            const SizedBox(width: AppSpacing.s20),
            Icon(
              item.icon,
              size: 18,
              color: Colors.white.withValues(alpha: on ? 1 : 0.6),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: duration,
                curve: AppCurves.inOut,
                style: TextStyle(
                  fontFamily: AppFonts.activeFontFamily,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  letterSpacing: -0.28,
                  color: Colors.white.withValues(alpha: on ? 1 : 0.8),
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: duration,
              child: on
                  ? const Padding(
                      key: ValueKey('check'),
                      padding: EdgeInsets.only(right: AppSpacing.s20),
                      child: Icon(
                        LucideIcons.check,
                        size: 16,
                        color: Colors.white,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty')),
            ),
          ],
        ),
      ),
    );
  }
}

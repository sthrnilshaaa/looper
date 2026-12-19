import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// One draggable row inside a [ReorderMenuSheet].
class ReorderMenuItem {
  const ReorderMenuItem({
    required this.id,
    required this.label,
    required this.leading,
    this.subtitle,
  });

  final String id;
  final String label;
  final Widget leading;
  final String? subtitle;
}

/// Reorderable bottom sheet styled after the player's song menu sheet:
/// dark `#080808` (or blurred) surface, handle, Space Grotesk header, and
/// 5%-white `AppRadius.ml` row tiles in Stack Sans Text.
class ReorderMenuSheet extends ConsumerWidget {
  const ReorderMenuSheet({
    super.key,
    required this.title,
    required this.items,
    required this.onReorder,
    this.subtitle,
    this.resetLabel,
    this.onReset,
    this.maxHeightFactor = 0.8,
  });

  final String title;
  final String? subtitle;
  final List<ReorderMenuItem> items;
  final void Function(int oldIndex, int newIndex) onReorder;
  final String? resetLabel;
  final VoidCallback? onReset;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useBlur = ref.watch(
      settingsProvider.select((s) => s.sheetShouldBlur),
    );
    final maxHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;

    Widget sheet = Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: useBlur ? Colors.black.withValues(alpha: 0.6) : AppColors.grey08,
        borderRadius: AppRadius.sheetTop,
      ),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Space Grotesk',
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            height: 23 / 18,
                            letterSpacing: -0.36,
                            color: Colors.white,
                          ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s4),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Stack Sans Text',
                              fontWeight: FontWeight.w400,
                              fontSize: 12,
                              letterSpacing: -0.24,
                              color: Colors.white.withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onReset != null && resetLabel != null) ...[
                    const SizedBox(width: AppSpacing.s12),
                    Material(
                      color: Colors.white.withValues(alpha: 0.05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.ml),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          AppHaptics.medium();
                          onReset!();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.rotateCcw,
                                size: 14,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                              const SizedBox(width: AppSpacing.s6),
                              Text(
                                resetLabel!,
                                style: const TextStyle(
                                  fontFamily: 'Stack Sans Text',
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                  letterSpacing: -0.24,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s30),
              color: Colors.white.withValues(alpha: 0.02),
            ),
            Flexible(
              child: ReorderableListView.builder(
                shrinkWrap: true,
                physics: const LooperScrollPhysics(),
                buildDefaultDragHandles: false,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s22,
                  AppSpacing.s16,
                  AppSpacing.s22,
                  37,
                ),
                itemCount: items.length,
                onReorderStart: (_) => AppHaptics.selection(),
                onReorderEnd: (_) => AppHaptics.light(),
                onReorder: onReorder,
                proxyDecorator: (child, index, animation) => AnimatedBuilder(
                  animation: animation,
                  builder: (context, _) {
                    final t = AppCurves.inOut.transform(animation.value);
                    final double scale = lerpDouble(1.0, 1.02, t)!;
                    final double elevation = lerpDouble(0, 12, t)!;
                    return Transform.scale(
                      scale: scale,
                      child: Material(
                        color: Colors.transparent,
                        elevation: elevation,
                        shadowColor: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(AppRadius.ml),
                        child: child,
                      ),
                    );
                  },
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Padding(
                    key: ValueKey(item.id),
                    padding: EdgeInsets.only(
                      bottom: index < items.length - 1 ? AppSpacing.s8 : 0,
                    ),
                    child: _ReorderMenuRow(index: index, item: item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (useBlur) {
      final blurSigma = ref.watch(
        settingsProvider.select((s) => s.sheetBlurSigma),
      );
      sheet = RepaintBoundary(
        child: ClipRRect(
          borderRadius: AppRadius.sheetTop,
          child: SheetBackdropBlur(sigma: blurSigma, child: sheet),
        ),
      );
    }
    return sheet;
  }
}

class _ReorderMenuRow extends StatelessWidget {
  const _ReorderMenuRow({required this.index, required this.item});

  final int index;
  final ReorderMenuItem item;

  @override
  Widget build(BuildContext context) {
    final hasSubtitle = item.subtitle != null && item.subtitle!.isNotEmpty;
    return ReorderableDelayedDragStartListener(
      index: index,
      child: Material(
        color: Colors.white.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.ml),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 62),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: hasSubtitle ? 10 : 0),
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.s20),
                SizedBox.square(
                  dimension: 18,
                  child: Center(child: item.leading),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Stack Sans Text',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          letterSpacing: -0.28,
                          color: Colors.white,
                        ),
                      ),
                      if (hasSubtitle) ...[
                        const SizedBox(height: AppSpacing.s2),
                        Text(
                          item.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Stack Sans Text',
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                            letterSpacing: -0.24,
                            color: Colors.white.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                      vertical: AppSpacing.s12,
                    ),
                    child: Icon(
                      LucideIcons.gripVertical,
                      size: 18,
                      color: Colors.white.withValues(alpha: 0.45),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

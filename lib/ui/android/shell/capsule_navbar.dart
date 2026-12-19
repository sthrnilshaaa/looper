import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/features/settings/domain/nav_tab_order.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// 03 · Floating Capsule navbar: dark `#0A0A0A` pill with `#1F1F1F` active
/// tab pill that expands its flex (2.2 vs 1) to reveal the label.
class CapsuleNavbar extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> tabs;

  const CapsuleNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.tabs = defaultRootNavTabs,
  });

  static double heightFor({required bool compact}) => compact ? 76.0 : 92.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final useBlur = ref.watch(
      settingsProvider.select((s) => s.navbarShouldBlur),
    );
    final blurAmount = ref.watch(
      settingsProvider.select((s) => s.navbarBlurSigma),
    );
    final l10n = AppLocalizations.of(context)!;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final bool compact = Responsive.isShort(MediaQuery.sizeOf(context));
    final items = [for (final tab in tabs) navTabInfo(tab, l10n)];

    final double capsuleH = compact ? 52.0 : 60.0;
    final double tabH = compact ? 40.0 : 48.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        28,
        compact ? 8 : 14,
        28,
        (compact ? 10 : 18) + bottomPadding,
      ),
      child: Container(
        height: capsuleH,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.x4l),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.80),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.x4l),
          child: BackdropFilter(
            enabled: useBlur,
            filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.s6),
              decoration: BoxDecoration(
                color: useBlur ? const Color(0x990A0A0A) : AppColors.grey0A,
                borderRadius: BorderRadius.circular(AppRadius.x4l),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.07),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.s4),
                    _CapsuleTab(
                      iconPath: items[i].iconPath,
                      label: items[i].label,
                      selected: currentIndex == i,
                      height: tabH,
                      onTap: () {
                        AppHaptics.tick();
                        onTap(i);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CapsuleTab extends StatelessWidget {
  final String iconPath;
  final String label;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  const _CapsuleTab({
    required this.iconPath,
    required this.label,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color fg = selected ? Colors.white : const Color(0xFF6B6B6B);
    return Expanded(
      flex: selected ? 22 : 10,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppDurations.medium1,
            curve: AppCurves.standard,
            height: height,
            decoration: BoxDecoration(
              color: selected ? AppColors.grey1F : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.xxxl),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  selected ? AppIcons.active(iconPath) : iconPath,
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(fg, BlendMode.srcIn),
                ),
                AnimatedSize(
                  duration: AppDurations.medium3,
                  curve: AppCurves.standard,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.s8),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppFonts.jostStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

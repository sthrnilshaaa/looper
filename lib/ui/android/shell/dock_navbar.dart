import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/features/settings/domain/nav_tab_order.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// Dock navbar (Figma Frame 68031): a 70 dp #181819 pill, 21 from the
/// sides, with four icon-only tabs and a white-15% 89 x 51 highlight that
/// slides behind the picked one. The black fade under it is the main
/// screen's.
class DockNavbar extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> tabs;

  const DockNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.tabs = defaultRootNavTabs,
  });

  /// 19 above the pill + pill + 18 below (Figma 107).
  static double heightFor({required bool compact}) => compact ? 78.0 : 107.0;

  static const _duration = Duration(milliseconds: 320);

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
    final double pillH = compact ? 54.0 : 70.0;
    final double highlightH = compact ? 40.0 : 51.0;
    final double iconSize = compact ? 19.0 : 22.0;
    const double innerPad = 14.5;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        21,
        compact ? 10 : 19,
        21,
        (compact ? 14 : 18) + bottomPadding,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(pillH / 2),
        child: BackdropFilter(
          enabled: useBlur,
          filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
          child: Container(
            height: pillH,
            color: useBlur ? const Color(0xCC181819) : AppColors.grey18,
            padding: const EdgeInsets.symmetric(horizontal: innerPad),
            child: LayoutBuilder(
              builder: (context, c) {
                final slotW = c.maxWidth / items.length;
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 3 wider than its slot a side, as in the frame (89 of 83).
                    AnimatedPositioned(
                      duration: _duration,
                      curve: AppCurves.standard,
                      left: slotW * currentIndex - 3,
                      width: slotW + 6,
                      top: (pillH - highlightH) / 2,
                      height: highlightH,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.greyD9.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(highlightH / 2),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(
                            child: Semantics(
                              button: true,
                              selected: currentIndex == i,
                              label: items[i].label,
                              excludeSemantics: true,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  AppHaptics.tick();
                                  onTap(i);
                                },
                                child: Center(
                                  child: SvgPicture.asset(
                                    currentIndex == i
                                        ? AppIcons.active(items[i].iconPath)
                                        : items[i].iconPath,
                                    width: iconSize,
                                    height: iconSize,
                                    colorFilter: ColorFilter.mode(
                                      currentIndex == i
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.3),
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

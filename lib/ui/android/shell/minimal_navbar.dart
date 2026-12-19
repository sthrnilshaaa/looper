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

/// 04 · Minimal Line navbar: 1dp hairline across top, icons only with an
/// animated 16×3 white indicator bar under the active tab.
class MinimalNavbar extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> tabs;

  const MinimalNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.tabs = defaultRootNavTabs,
  });

  static double heightFor({required bool compact}) => compact ? 60.0 : 82.0;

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

    final body = Container(
      decoration: BoxDecoration(
        color: useBlur ? Colors.black.withValues(alpha: 0.45) : null,
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.06),
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        compact ? 6 : 14,
        24,
        (compact ? 6 : 20) + bottomPadding,
      ),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: currentIndex == i,
                  label: items[i].label,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      AppHaptics.tick();
                      onTap(i);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          currentIndex == i
                              ? AppIcons.active(items[i].iconPath)
                              : items[i].iconPath,
                          width: 23,
                          height: 23,
                          colorFilter: ColorFilter.mode(
                            currentIndex == i
                                ? Colors.white
                                : const Color(0xFF5C5C5C),
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        AnimatedContainer(
                          duration: AppDurations.medium2,
                          curve: AppCurves.standard,
                          width: currentIndex == i ? 16 : 0,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppRadius.xxs),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (!useBlur) return body;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
        child: body,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/features/settings/domain/nav_tab_order.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/core/utils/responsive.dart';
import '../widgets/premium_section.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// The old (2.x) root tab bar: three pill sections (Home, Songs, Library),
/// the selected tab in its own. Settings > Classic Navbar.
class ClassicNavbar extends ConsumerWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<NavItem> tabs;

  static final GlobalKey _homeKey = GlobalKey(debugLabel: 'classic_nav_home');
  static final GlobalKey _songsKey = GlobalKey(debugLabel: 'classic_nav_songs');
  static final GlobalKey _libraryKey = GlobalKey(
    debugLabel: 'classic_nav_library',
  );

  static GlobalKey _keyFor(NavItem item) => switch (item) {
    NavItem.home => _homeKey,
    NavItem.songs => _songsKey,
    _ => _libraryKey,
  };

  const ClassicNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.tabs = const [NavItem.home, NavItem.songs, NavItem.library],
  });

  /// Height above the system inset, as the main screen lays it out.
  static double heightFor({required bool compact}) =>
      compact ? 56.0 + 10.0 : 72.0 + 18.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final accentColor = settings.accent;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final useBlur = settings.navbarShouldBlur;
    final blurAmount = settings.navbarBlurSigma;
    final l10n = AppLocalizations.of(context)!;

    // Landscape phones are short - the portrait-tuned 72dp bar plus its
    // padding (90dp total, see navbarHeight in android_main_screen.dart) ate
    // a disproportionate slice of the little vertical room available there.
    // Shrink the bar itself and its icon/label on a short window; untouched
    // in portrait.
    final bool isCompact = Responsive.isShort(MediaQuery.sizeOf(context));
    final double navHeight = isCompact ? 56.0 : 72.0;
    final double navIconSize =
        (isCompact ? AppIcons.navbarIcon * 0.78 : AppIcons.navbarIcon).s;
    final double navFontSize = (isCompact ? 14.0 : 17.0).ts;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        2,
        16,
        (isCompact ? 8 : 16) + bottomPadding,
      ),
      child: SizedBox(
        height: navHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double gapSize = 6.s;

            Widget buildNavItem(int slot) {
              final tab = tabs[slot];
              final info = navTabInfo(tab, l10n);
              return _NavItem(
                key: _keyFor(tab),
                iconPath: info.iconPath,
                label: info.label,
                isSelected: currentIndex == slot,
                accentColor: accentColor,
                iconSize: navIconSize,
                fontSize: navFontSize,
              );
            }

            final home = buildNavItem(0);
            final songs = buildNavItem(1);
            final library = buildNavItem(2);

            const leftEnd = BorderRadius.only(
              topLeft: Radius.circular(AppRadius.x6l),
              bottomLeft: Radius.circular(AppRadius.x6l),
              topRight: Radius.circular(AppRadius.lg),
              bottomRight: Radius.circular(AppRadius.lg),
            );
            const rightEnd = BorderRadius.only(
              topLeft: Radius.circular(AppRadius.lg),
              bottomLeft: Radius.circular(AppRadius.lg),
              topRight: Radius.circular(AppRadius.x6l),
              bottomRight: Radius.circular(AppRadius.x6l),
            );

            VoidCallback tap(int index) => () {
              AppHaptics.tick();
              onTap(index);
            };

            Widget gap() => AnimatedContainer(
              duration: AppDurations.medium4,
              curve: AppCurves.standard,
              width: gapSize,
            );

            // One of the two tabs sharing the wide, unselected section.
            Widget half(int index, Widget item) => Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: tap(index),
                child: Container(
                  height: double.infinity,
                  alignment: Alignment.center,
                  child: item,
                ),
              ),
            );

            // The selected tab gets a section of its own; the other two
            // share one, except with Songs selected, where all three stand
            // alone.
            List<Widget> children;
            if (currentIndex == 0) {
              children = [
                PremiumSection(
                  flex: 3,
                  heroTag: 'nav_morph_1',
                  isSelected: true,
                  useBlur: useBlur,
                  honorDisableBlur: false,
                  keepSurfaceOnDisableBlur: true,
                  blurAmount: blurAmount,
                  onTap: tap(0),
                  borderRadius: leftEnd,
                  child: home,
                ),
                gap(),
                PremiumSection(
                  flex: 6,
                  heroTag: 'nav_morph_2',
                  isSelected: false,
                  showLeftBorder: true,
                  showShadow: false,
                  useBlur: useBlur,
                  honorDisableBlur: false,
                  keepSurfaceOnDisableBlur: true,
                  blurAmount: blurAmount,
                  borderRadius: rightEnd,
                  child: Row(children: [half(1, songs), half(2, library)]),
                ),
              ];
            } else if (currentIndex == 1) {
              children = [
                PremiumSection(
                  flex: 3,
                  heroTag: 'nav_morph_1',
                  isSelected: false,
                  useBlur: useBlur,
                  honorDisableBlur: false,
                  keepSurfaceOnDisableBlur: true,
                  blurAmount: blurAmount,
                  onTap: tap(0),
                  borderRadius: leftEnd,
                  child: home,
                ),
                gap(),
                PremiumSection(
                  flex: 3,
                  heroTag: 'nav_morph_2',
                  isSelected: true,
                  useBlur: useBlur,
                  honorDisableBlur: false,
                  keepSurfaceOnDisableBlur: true,
                  blurAmount: blurAmount,
                  onTap: tap(1),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: songs,
                ),
                gap(),
                PremiumSection(
                  flex: 3,
                  heroTag: 'nav_morph_3',
                  isSelected: false,
                  useBlur: useBlur,
                  honorDisableBlur: false,
                  keepSurfaceOnDisableBlur: true,
                  blurAmount: blurAmount,
                  onTap: tap(2),
                  borderRadius: rightEnd,
                  child: library,
                ),
              ];
            } else {
              children = [
                PremiumSection(
                  flex: 6,
                  heroTag: 'nav_morph_1',
                  isSelected: false,
                  showRightBorder: true,
                  showShadow: false,
                  useBlur: useBlur,
                  honorDisableBlur: false,
                  keepSurfaceOnDisableBlur: true,
                  blurAmount: blurAmount,
                  borderRadius: leftEnd,
                  child: Row(children: [half(0, home), half(1, songs)]),
                ),
                gap(),
                PremiumSection(
                  flex: 3,
                  heroTag: 'nav_morph_2',
                  isSelected: true,
                  useBlur: useBlur,
                  honorDisableBlur: false,
                  keepSurfaceOnDisableBlur: true,
                  blurAmount: blurAmount,
                  onTap: tap(2),
                  borderRadius: rightEnd,
                  child: library,
                ),
              ];
            }

            return BackdropGroup(child: Row(children: children));
          },
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String iconPath;
  final String label;
  final bool isSelected;
  final Color accentColor;
  final double iconSize;
  final double fontSize;

  const _NavItem({
    super.key,
    required this.iconPath,
    required this.label,
    required this.isSelected,
    required this.accentColor,
    required this.iconSize,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final inactiveColor = Colors.white.withOpacity(0.4);
    final targetColor = isSelected ? accentColor : inactiveColor;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedScale(
          scale: isSelected ? 1.05 : 1.0,
          duration: AppDurations.medium2,
          curve: AppCurves.standard,
          child: TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: targetColor),
            duration: AppDurations.medium2,
            curve: AppCurves.standard,
            builder: (context, color, child) {
              return SvgPicture.asset(
                isSelected ? AppIcons.active(iconPath) : iconPath,
                colorFilter: ColorFilter.mode(
                  color ?? inactiveColor,
                  BlendMode.srcIn,
                ),
                width: iconSize,
                height: iconSize,
              );
            },
          ),
        ),
        const SizedBox(width: AppSpacing.s8),
        Flexible(
          child: AnimatedDefaultTextStyle(
            duration: AppDurations.medium2,
            curve: AppCurves.standard,
            style: AppFonts.jostStyle(
              textStyle: const TextStyle(inherit: false),
              color: targetColor,
              fontSize: fontSize,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: 0.2,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
    );
  }
}

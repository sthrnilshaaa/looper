import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/ui/android/shell/bar_styles.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/features/settings/presentation/screens/account_view.dart'
    show headerProfilePhoto;

/// Two-line tab title ("All / Songs", "Your / Library") with a round
/// account button on the right.
class LargeTabHeader extends ConsumerWidget {
  final String eyebrow;
  final String title;

  /// Off on the Search tab itself, where the classic navbar's search
  /// button would lead nowhere.
  final bool showSearch;

  /// Drawn instead of [title] (Search's typing line); give it [titleStyle].
  final Widget? titleChild;

  const LargeTabHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.showSearch = true,
    this.titleChild,
  });

  /// The big second line's style.
  static TextStyle get titleStyle => AppFonts.jostStyle(
    color: Colors.white,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.05,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void go(NavItem item) {
      AppHaptics.light();
      ref.read(appNavigationProvider.notifier).setItem(item);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s24,
        AppSpacing.s20,
        AppSpacing.s20,
        AppSpacing.s16,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow,
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                  ),
                ),
                titleChild ??
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                    ),
              ],
            ),
          ),
          // The classic navbar has no Search tab: Search opens from here.
          if (showSearch &&
              ref.watch(
                settingsProvider.select(
                  (s) =>
                      NavbarStyle.fromSetting(s.navbarStyle) ==
                      NavbarStyle.classic,
                ),
              )) ...[
            RoundIconButton(
              icon: Icons.search_rounded,
              tooltip: MaterialLocalizations.of(context).searchFieldLabel,
              onTap: () => go(NavItem.search),
            ),
            const SizedBox(width: AppSpacing.s6),
          ],
          // Desktop: the sidebar has the avatar; there is no Account page.
          if (!UiUtils.isDesktop)
            RoundIconButton(
              icon: Icons.person_rounded,
              onTap: () => go(NavItem.account),
              child: headerProfilePhoto(ref, 36),
            ),
        ],
      ),
    );
  }
}

/// The filled 42px circle button from the tab headers.
class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  /// Drawn instead of [icon] (the profile photo), centred in the circle.
  final Widget? child;

  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.white.withValues(alpha: 0.11),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 42,
          // The photo sits inside the grey ring, like the icon.
          child: child == null
              ? Icon(icon, color: Colors.white, size: 22)
              : Center(child: child),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}

/// The app bar's fade over a list below a [LargeTabHeader]: it shows only
/// once the list has scrolled, so rows at rest are never dimmed, and then
/// softens the edge the rows scroll under.
class TabHeaderFade extends ConsumerStatefulWidget {
  final Widget child;

  const TabHeaderFade({super.key, required this.child});

  @override
  ConsumerState<TabHeaderFade> createState() => _TabHeaderFadeState();
}

class _TabHeaderFadeState extends ConsumerState<TabHeaderFade> {
  static const _stops = [0.0, 0.3, 0.5, 0.7, 0.88, 1.0];
  static const _fade = [1.0, 1.0, 0.7, 0.3, 0.08, 0.0];

  final _scrolled = ValueNotifier(false);

  @override
  void dispose() {
    _scrolled.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth == 0 && n.metrics.axis == Axis.vertical) {
      _scrolled.value = n.metrics.pixels > n.metrics.minScrollExtent;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Blur / Gradient tab backgrounds show through the tab: a surface-colour
    // fade drew a black band over them.
    final seeThrough = ref.watch(
      settingsProvider.select(
        (s) => s.enableDynamicTheming || s.keepBackgroundGradient,
      ),
    );
    // shortcut: no fade over Blur / Gradient backgrounds (a ShaderMask of
    // the rows washed the list grey on device); rows end at a clean edge.
    // Keep the Stack and NotificationListener mounted so toggling Dark <->
    // Blur/Gradient doesn't recreate the child list while its
    // ScrollController is still attached (FastScroller read positions.single
    // and threw "Bad state: Too many elements").
    final surface = Theme.of(context).colorScheme.surface;
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
        if (!seeThrough)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 40,
            child: IgnorePointer(
              child: ValueListenableBuilder<bool>(
                valueListenable: _scrolled,
                builder: (context, scrolled, child) => AnimatedOpacity(
                  opacity: scrolled ? 1 : 0,
                  duration: AppDurations.short4,
                  child: child,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      // Solid at the top so the rows' clipped edge hides in
                      // black, then an eased fade: a plain linear ramp left a
                      // visible line where it met the header.
                      colors: [
                        for (final f in _fade) surface.withValues(alpha: f),
                      ],
                      stops: _stops,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

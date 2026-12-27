import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';
import 'package:looper_player/features/settings/domain/nav_tab_order.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/android/shell/bar_styles.dart';
import 'package:looper_player/ui/widgets/sheets/reorder_menu_sheet.dart';

/// Opens the song-menu-styled bottom sheet to reorder bottom navbar tabs.
void showNavbarOrderSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (_) => const NavbarOrderSheet(),
  );
}

class NavbarOrderSheet extends ConsumerWidget {
  const NavbarOrderSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final classic =
        NavbarStyle.fromSetting(settings.navbarStyle) == NavbarStyle.classic;
    final visibleTabs = resolveNavTabs(settings.navTabOrder, classic: classic);

    return ReorderMenuSheet(
      title: l10n.reorderNavbarTabs,
      subtitle: l10n.reorderNavbarTabsHint,
      resetLabel: l10n.reset,
      onReset: () {
        ref.read(settingsProvider.notifier).updateNavTabOrder([
          ...AppDefaults.defaultNavTabsOrder,
        ]);
      },
      onReorder: (oldIndex, newIndex) {
        AppHaptics.light();
        if (oldIndex < newIndex) newIndex -= 1;
        final draft = [for (final t in visibleTabs) navTabId(t)];
        final moved = draft.removeAt(oldIndex);
        draft.insert(newIndex, moved);
        final merged = mergeNavTabOrder(settings.navTabOrder, draft);
        ref.read(settingsProvider.notifier).updateNavTabOrder(merged);
      },
      items: [
        for (final tab in visibleTabs)
          () {
            final info = navTabInfo(tab, l10n);
            return ReorderMenuItem(
              id: navTabId(tab),
              label: info.label,
              leading: SvgPicture.asset(
                info.iconPath,
                width: 18,
                height: 18,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            );
          }(),
      ],
    );
  }
}

import 'package:flutter/widgets.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The four root Android navigation tabs in their default order.
const List<NavItem> defaultRootNavTabs = [
  NavItem.home,
  NavItem.search,
  NavItem.songs,
  NavItem.library,
];

String navTabId(NavItem item) => switch (item) {
  NavItem.home => 'home',
  NavItem.search => 'search',
  NavItem.songs => 'songs',
  NavItem.library => 'library',
  _ => item.name,
};

NavItem? navTabFromId(String id) => switch (id) {
  'home' => NavItem.home,
  'search' => NavItem.search,
  'songs' => NavItem.songs,
  'library' => NavItem.library,
  _ => null,
};

/// Normalizes a saved [order] so all four root tabs appear once, in the saved
/// order, with any missing tabs appended in their default order.
List<String> normalizeNavTabOrder(List<String> order) {
  final seen = <String>{};
  final out = <String>[];
  for (final id in order) {
    if (navTabFromId(id) != null && seen.add(id)) {
      out.add(id);
    }
  }
  for (final id in AppDefaults.defaultNavTabsOrder) {
    if (seen.add(id)) {
      out.add(id);
    }
  }
  return out;
}

/// Resolves the ordered [NavItem] list for the active navbar.
/// Classic Navbar omits [NavItem.search] while preserving the relative order
/// of the remaining three tabs.
List<NavItem> resolveNavTabs(List<String> order, {required bool classic}) {
  final normalized = normalizeNavTabOrder(order);
  return [
    for (final id in normalized)
      if (!classic || id != 'search') navTabFromId(id)!,
  ];
}

/// Puts a reordered visible tab list (e.g. Classic's 3 tabs) back into the
/// full 4-tab saved order, leaving hidden tabs (Search) in their slots.
List<String> mergeNavTabOrder(List<String> saved, List<String> draft) {
  final normalized = normalizeNavTabOrder(saved);
  final visible = draft.toSet();
  final next = draft.iterator;
  return [
    for (final id in normalized)
      visible.contains(id) && next.moveNext() ? next.current : id,
  ];
}

/// Display label, SVG icon asset path, and fallback Lucide icon for a root tab.
({String label, String iconPath, IconData icon}) navTabInfo(
  NavItem item,
  AppLocalizations l10n,
) => switch (item) {
  NavItem.home => (
    label: l10n.home,
    iconPath: AppIcons.home,
    icon: LucideIcons.house,
  ),
  NavItem.search => (
    label: l10n.search,
    iconPath: AppIcons.search,
    icon: LucideIcons.search,
  ),
  NavItem.songs => (
    label: l10n.songs,
    iconPath: AppIcons.songs,
    icon: LucideIcons.music,
  ),
  NavItem.library => (
    label: l10n.library,
    iconPath: AppIcons.library,
    icon: LucideIcons.library,
  ),
  _ => (
    label: item.name,
    iconPath: AppIcons.home,
    icon: LucideIcons.circle,
  ),
};

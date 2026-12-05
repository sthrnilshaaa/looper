import 'package:flutter/material.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart'
    show SettingsSwitchTile, settingsDesc;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import '../settings_dialogs.dart';

class ShowArtistsRowTile extends ConsumerWidget {
  const ShowArtistsRowTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.user),
      title: Text(l10n.showArtistsRow, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showArtistsRowDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showHomeArtists,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowHomeArtists(value);
      },
    );
  }
}

class ShowAlbumsRowTile extends ConsumerWidget {
  const ShowAlbumsRowTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.disc),
      title: Text(l10n.showAlbumsRow, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showAlbumsRowDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showHomeAlbums,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowHomeAlbums(value);
      },
    );
  }
}

class ShowGenresRowTile extends ConsumerWidget {
  const ShowGenresRowTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.music),
      title: Text(l10n.showGenresRow, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showGenresRowDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showHomeGenres,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowHomeGenres(value);
      },
    );
  }
}

class ShowRecentRowTile extends ConsumerWidget {
  const ShowRecentRowTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.history),
      title: Text(l10n.showRecentRow, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showRecentRowDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showHomeRecent,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowHomeRecent(value);
      },
    );
  }
}

class ShowPlaylistsRowTile extends ConsumerWidget {
  const ShowPlaylistsRowTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.listMusic),
      title: Text(l10n.showPlaylistsRow, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showPlaylistsRowDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showHomePlaylists ?? true,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowHomePlaylists(value);
      },
    );
  }
}

class ReorderDashboardSectionsTile extends ConsumerWidget {
  const ReorderDashboardSectionsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.reorderDashboardSections, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.reorderHomeHint, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(LucideIcons.chevronRight, color: Colors.white),
      onTap: () {
        showReorderBottomSheet(context, ref, settings);
      },
    );
  }
}

TextStyle _tileTitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white, fontWeight: FontWeight.w500);

TextStyle _tileSubtitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white54, fontSize: 12);

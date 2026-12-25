import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'package:looper_player/core/motion/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart'
    show SettingsSwitchTile, settingsDesc;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:looper_player/features/playback/data/lyrics_fetcher.dart';
import 'package:looper_player/features/playback/presentation/providers/lyrics/lyrics_notifier.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/common/folder_picker_helper.dart';

import '../settings_dialogs.dart';

import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

class AddFolderTile extends ConsumerWidget {
  const AddFolderTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.addFolder, style: _tileTitleStyle()),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () async {
        AppHaptics.light();
        await FolderPickerHelper.pickFolder(context, ref);
      },
    );
  }
}

class ExcludedFoldersTile extends ConsumerWidget {
  const ExcludedFoldersTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final excluded = ref.watch(excludedFoldersProvider);
    return ListTile(
      title: Text(context.l10n.excludedFolders, style: _tileTitleStyle()),
      subtitle: Text(
        excluded.isEmpty
            ? context.l10n.none
            : context.l10n.foldersSkippedCount(excluded.length),
        style: _tileSubtitleStyle(),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () {
        AppHaptics.light();
        _showExcludedFoldersSheet(context, ref, l10n);
      },
    );
  }

  void _showExcludedFoldersSheet(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Consumer(
          builder: (sheetContext, ref, _) {
            final excluded = ref.watch(excludedFoldersProvider);
            return SheetSurface(
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s22,
                    AppSpacing.s15,
                    AppSpacing.s22,
                    AppSpacing.s16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SheetDragHandle(),
                      const SizedBox(height: AppSpacing.s20),
                      Text(
                        context.l10n.excludedFolders,
                        style: AppFonts.settingsStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        context.l10n.excludedFoldersDesc,
                        style: _tileSubtitleStyle(),
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      if (excluded.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.s16,
                          ),
                          child: Text(
                            context.l10n.noExcludedFoldersYet,
                            style: _tileSubtitleStyle(),
                          ),
                        )
                      else
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: excluded.length,
                            itemBuilder: (context, index) {
                              final folder = excluded[index];
                              return ListTile(
                                dense: true,
                                title: Text(
                                  folder,
                                  style: _tileTitleStyle(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(
                                    LucideIcons.x,
                                    size: 18,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () {
                                    AppHaptics.light();
                                    ref
                                        .read(excludedFoldersProvider.notifier)
                                        .remove(folder);
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: AppSpacing.s8),
                      TextButton.icon(
                        onPressed: () async {
                          AppHaptics.light();
                          final path =
                              await FolderPickerHelper.pickFolderPathOnly(
                                sheetContext,
                              );
                          if (path != null) {
                            await ref
                                .read(excludedFoldersProvider.notifier)
                                .add(path);
                          }
                        },
                        icon: const Icon(LucideIcons.plus, size: 16),
                        label: Text(context.l10n.excludeAFolder),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class SyncLyricsOfflineTile extends ConsumerWidget {
  const SyncLyricsOfflineTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.syncLyricsOffline, style: _tileTitleStyle()),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () {
        AppHaptics.medium();
        ref.read(libraryProvider.notifier).prefetchLibraryLyrics();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.downloadingLyricsOffline)));
      },
    );
  }
}

class ClearLyricsCacheTile extends ConsumerWidget {
  const ClearLyricsCacheTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.clearLyricsCache, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.clearLyricsCacheDesc, style: _tileSubtitleStyle()),
      ),
      onTap: () async {
        AppHaptics.medium();
        final confirmed = await showTaskDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.clearLyricsCache),
            content: Text(l10n.clearLyricsCacheConfirm),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.clear),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        final messenger = ScaffoldMessenger.of(context);
        await LyricsFetcher.clearAll();
        // The playing song's lyrics were cleared too - look them up again.
        final song = ref.read(playbackProvider).currentSong;
        if (song != null) {
          ref.read(lyricsProvider.notifier).fetchForSong(song, force: true);
        }
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.lyricsCacheCleared)),
        );
      },
    );
  }
}

class RescanLibraryTile extends ConsumerWidget {
  const RescanLibraryTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.rescanLibrary, style: _tileTitleStyle()),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () {
        AppHaptics.medium();
        ref
            .read(libraryProvider.notifier)
            .scanSavedFolders(fullStorageDiscovery: true);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.scanningLibrary)));
      },
    );
  }
}

class IncludeSystemAndMessagingAudioTile extends ConsumerWidget {
  const IncludeSystemAndMessagingAudioTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = ref.watch(
      settingsProvider.select((s) => s.includeSystemAndMessagingAudio),
    );
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.audioLines),
      title: Text(l10n.includeOtherDeviceAudioTitle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.includeOtherDeviceAudioDesc, style: _tileSubtitleStyle()),
      ),
      value: enabled,
      onChanged: (value) async {
        AppHaptics.light();
        await ref
            .read(settingsProvider.notifier)
            .updateIncludeSystemAndMessagingAudio(value);
        await ref
            .read(libraryProvider.notifier)
            .scanSavedFolders(fullStorageDiscovery: true);
      },
    );
  }
}

class ResetLibraryTile extends ConsumerWidget {
  const ResetLibraryTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(
        l10n.resetLibrary,
        style: AppFonts.settingsStyle(
          color: Colors.redAccent,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: const Icon(
        LucideIcons.alertTriangle,
        color: Colors.redAccent,
        size: 16,
      ),
      onTap: () {
        AppHaptics.warning();
        showClearDialog(context, l10n);
      },
    );
  }
}

TextStyle _tileTitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white, fontWeight: FontWeight.w500);

TextStyle _tileSubtitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white54, fontSize: 12);

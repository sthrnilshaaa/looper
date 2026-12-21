import 'package:flutter/material.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart'
    show settingsDesc;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/services/storage/import_export_service.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/features/connect/connect_runtime.dart';

class SyncAnalyticsPeersTile extends ConsumerWidget {
  const SyncAnalyticsPeersTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: Text('Sync listening history', style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(
          'Exchange play history with currently connected Looper Connect '
          'devices. Reconnects resume from the last synced event.',
          style: _tileSubtitleStyle(),
        ),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () async {
        AppHaptics.light();
        try {
          final peerCount = await ConnectRuntime.instance
              .syncAnalyticsWithPeers();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Analytics sync started with $peerCount peer(s).'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } catch (error) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Analytics sync unavailable. Enable Looper Connect and connect '
                'a paired device. ($error)',
              ),
              backgroundColor: Colors.red.shade800,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }
}

class ExportBackupTile extends ConsumerWidget {
  const ExportBackupTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.exportBackupJson, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.exportBackupJsonDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () {
        AppHaptics.light();
        ImportExportService.exportLibraryData(context);
      },
    );
  }
}

class ImportBackupTile extends ConsumerWidget {
  const ImportBackupTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.importBackupJson, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.importBackupJsonDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () {
        AppHaptics.light();
        ImportExportService.importLibraryData(context, ref);
      },
    );
  }
}

class ImportM3uPlaylistTile extends ConsumerWidget {
  const ImportM3uPlaylistTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.importM3uPlaylist, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.importM3uPlaylistDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () {
        AppHaptics.light();
        ImportExportService.importM3uPlaylists(context);
      },
    );
  }
}

class ExportLogsTile extends ConsumerWidget {
  const ExportLogsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.exportDiagnosticsLogs, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.exportDiagnosticsLogsDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () {
        AppHaptics.light();
        LoggerHelper.exportLogs();
      },
    );
  }
}

class ClearLogsTile extends ConsumerWidget {
  const ClearLogsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(
        l10n.clearDiagnosticsLogs,
        style: AppFonts.settingsStyle(
          color: Colors.redAccent,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: settingsDesc(
        context,
        Text(l10n.clearDiagnosticsLogsDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(
        LucideIcons.alertTriangle,
        color: Colors.redAccent,
        size: 16,
      ),
      onTap: () async {
        AppHaptics.medium();
        await LoggerHelper.clearLogs();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.logsClearedSuccess),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }
}

TextStyle _tileTitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white, fontWeight: FontWeight.w500);

TextStyle _tileSubtitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white54, fontSize: 12);

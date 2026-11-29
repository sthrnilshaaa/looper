import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import '../../settings_widgets.dart';

class _BlurIntensitySlider extends ConsumerWidget {
  const _BlurIntensitySlider({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.valueOf,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double Function(AppSettings) valueOf;
  final double min;
  final double max;
  final int divisions;
  final Future<void> Function(Settings, double) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(settingsProvider.select(valueOf)).clamp(min, max);
    return SettingsSliderTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      value: value,
      min: min,
      max: max,
      divisions: divisions,
      suffix: 'px',
      onChanged: (val) => onChanged(ref.read(settingsProvider.notifier), val),
    );
  }
}

class StatusBarBlurIntensitySlider extends ConsumerWidget {
  const StatusBarBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.panelTop,
      title: l10n.blurIntensityTopBar,
      subtitle: l10n.blurIntensityTopBarDesc,
      valueOf: (s) => s.statusBarBlurSigma,
      min: 0.5,
      max: 20.0,
      divisions: 39,
      onChanged: (n, v) => n.updateStatusBarBlurIntensity(v),
    );
  }
}

class HeaderBlurIntensitySlider extends ConsumerWidget {
  const HeaderBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.layoutTemplate,
      title: l10n.blurIntensityHeaders,
      subtitle: l10n.blurIntensityHeadersDesc,
      valueOf: (s) => s.headerBlurSigma,
      min: 2.0,
      max: 40.0,
      divisions: 38,
      onChanged: (n, v) => n.updateHeaderBlurIntensity(v),
    );
  }
}

class MusicBarBlurIntensitySlider extends ConsumerWidget {
  const MusicBarBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.panelBottom,
      title: l10n.blurIntensityMusicBar,
      subtitle: l10n.blurIntensityMusicBarDesc,
      valueOf: (s) => s.musicBarBlurSigma,
      min: 1.0,
      max: 32.0,
      divisions: 31,
      onChanged: (n, v) => n.updateMusicBarBlurIntensity(v),
    );
  }
}

class SheetBlurIntensitySlider extends ConsumerWidget {
  const SheetBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.droplets,
      title: l10n.blurIntensitySheets,
      subtitle: l10n.blurIntensitySheetsDesc,
      valueOf: (s) => s.sheetBlurSigma,
      min: 2.0,
      max: 32.0,
      divisions: 30,
      onChanged: (n, v) => n.updateSheetBlurIntensity(v),
    );
  }
}

class PlayerBlurIntensitySlider extends ConsumerWidget {
  const PlayerBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.disc3,
      title: l10n.blurIntensityPlayer,
      subtitle: l10n.blurIntensityPlayerDesc,
      valueOf: (s) => s.playerBlurSigma,
      min: 4.0,
      max: 40.0,
      divisions: 36,
      onChanged: (n, v) => n.updatePlayerBlurIntensity(v),
    );
  }
}

class LyricsBlurIntensitySlider extends ConsumerWidget {
  const LyricsBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.alignLeft,
      title: l10n.blurIntensityLyrics,
      subtitle: l10n.blurIntensityLyricsDesc,
      valueOf: (s) => s.lyricsBlurSigma,
      min: 4.0,
      max: 40.0,
      divisions: 36,
      onChanged: (n, v) => n.updateLyricsBlurIntensity(v),
    );
  }
}

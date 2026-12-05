import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';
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
    required this.defaultValue,
    this.toggleValue,
    this.onToggle,
  });

  final bool? toggleValue;
  final ValueChanged<bool>? onToggle;

  final IconData icon;
  final String title;
  final String subtitle;
  final double Function(AppSettings) valueOf;
  final double min;
  final double max;
  final int divisions;
  final Future<void> Function(Settings, double) onChanged;
  final double defaultValue;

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
      defaultValue: defaultValue,
      toggleValue: toggleValue,
      onToggle: onToggle,
      onChanged: (val) => onChanged(ref.read(settingsProvider.notifier), val),
    );
  }
}

class StatusBarBlurIntensitySlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const StatusBarBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.panelTop,
      title: l10n.blurIntensityTopBar,
      subtitle: l10n.blurIntensityTopBarDesc,
      valueOf: (s) => s.statusBarBlurSigma,
      defaultValue: AppDefaults.statusBarBlurIntensity,
      min: 0.5,
      max: 20.0,
      divisions: 39,
      onChanged: (n, v) => n.updateStatusBarBlurIntensity(v),
    );
  }
}

class HeaderBlurIntensitySlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const HeaderBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.layoutTemplate,
      // Sits under the Page Header Blur toggle, which carries the name.
      title: l10n.playerBlurIntensityShort,
      subtitle: l10n.blurIntensityHeadersDesc,
      valueOf: (s) => s.headerBlurSigma,
      defaultValue: AppDefaults.headerBlurIntensity,
      min: 2.0,
      max: 40.0,
      divisions: 38,
      onChanged: (n, v) => n.updateHeaderBlurIntensity(v),
    );
  }
}

class MusicBarBlurIntensitySlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const MusicBarBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.panelBottom,
      title: l10n.blurIntensityMusicBar,
      subtitle: l10n.blurIntensityMusicBarDesc,
      valueOf: (s) => s.musicBarBlurSigma,
      defaultValue: AppDefaults.musicBarBlurIntensity,
      min: 1.0,
      max: 32.0,
      divisions: 31,
      onChanged: (n, v) => n.updateMusicBarBlurIntensity(v),
    );
  }
}

class NavbarBlurIntensitySlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const NavbarBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.panelBottomOpen,
      title: l10n.blurIntensityNavbar,
      subtitle: l10n.blurIntensityNavbarDesc,
      valueOf: (s) => s.navbarBlurSigma,
      defaultValue: AppDefaults.navbarBlurIntensity,
      min: 1.0,
      max: 32.0,
      divisions: 31,
      onChanged: (n, v) => n.updateNavbarBlurIntensity(v),
    );
  }
}

class SheetBlurIntensitySlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const SheetBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.droplets,
      title: l10n.blurIntensitySheets,
      subtitle: l10n.blurIntensitySheetsDesc,
      valueOf: (s) => s.sheetBlurSigma,
      defaultValue: AppDefaults.sheetBlurIntensity,
      min: 2.0,
      max: 32.0,
      divisions: 30,
      onChanged: (n, v) => n.updateSheetBlurIntensity(v),
    );
  }
}

class PlayerBlurIntensitySlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const PlayerBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.disc3,
      title: l10n.playerBlurIntensityShort,
      subtitle: l10n.blurIntensityPlayerDesc,
      valueOf: (s) => s.playerBlurSigma,
      defaultValue: AppDefaults.playerBlurIntensity,
      min: 4.0,
      max: 40.0,
      divisions: 36,
      onChanged: (n, v) => n.updatePlayerBlurIntensity(v),
    );
  }
}

class LyricsBlurIntensitySlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const LyricsBlurIntensitySlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BlurIntensitySlider(
      icon: LucideIcons.alignLeft,
      title: l10n.blurIntensityLyrics,
      subtitle: l10n.blurIntensityLyricsDesc,
      valueOf: (s) => s.lyricsBlurSigma,
      defaultValue: AppDefaults.lyricsBlurIntensity,
      min: 4.0,
      max: 40.0,
      divisions: 36,
      onChanged: (n, v) => n.updateLyricsBlurIntensity(v),
    );
  }
}

/// Figma 673 "Enable blur" card under a bar style picker: the bar blur
/// switch with its strength under it. With Dynamic Theming on the bars
/// always blur, so only the strength (with reset) shows.
class _BarBlurCard extends ConsumerWidget implements SettingsStandaloneCard {
  const _BarBlurCard({
    required this.title,
    required this.subtitle,
    required this.valueOf,
    required this.defaultValue,
    required this.onChanged,
    required this.toggleValueOf,
    required this.onToggle,
  });

  final String title;
  final String subtitle;
  final double Function(AppSettings) valueOf;
  final double defaultValue;
  final Future<void> Function(Settings, double) onChanged;
  final bool Function(AppSettings) toggleValueOf;
  final Future<void> Function(Settings, bool) onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dynamicTheming = ref.watch(
      settingsProvider.select((s) => s.enableDynamicTheming),
    );
    final on = ref.watch(settingsProvider.select(toggleValueOf));
    return _BlurIntensitySlider(
      icon: LucideIcons.droplet,
      title: dynamicTheming ? title : l10n.enableBlur,
      subtitle: subtitle,
      valueOf: valueOf,
      defaultValue: defaultValue,
      min: 1.0,
      max: 32.0,
      divisions: 31,
      onChanged: onChanged,
      toggleValue: dynamicTheming ? null : on,
      onToggle: dynamicTheming
          ? null
          : (v) => onToggle(ref.read(settingsProvider.notifier), v),
    );
  }
}

class MusicBarBlurCard extends ConsumerWidget
    implements SettingsStandaloneCard {
  const MusicBarBlurCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BarBlurCard(
      title: l10n.blurIntensityMusicBar,
      subtitle: l10n.blurMusicBarDesc,
      valueOf: (s) => s.musicBarBlurSigma,
      defaultValue: AppDefaults.musicBarBlurIntensity,
      onChanged: (n, v) => n.updateMusicBarBlurIntensity(v),
      toggleValueOf: (s) => s.blurMusicBar,
      onToggle: (n, v) => n.updateBlurMusicBar(v),
    );
  }
}

class NavbarBlurCard extends ConsumerWidget implements SettingsStandaloneCard {
  const NavbarBlurCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return _BarBlurCard(
      title: l10n.blurIntensityNavbar,
      subtitle: l10n.blurIntensityNavbarDesc,
      valueOf: (s) => s.navbarBlurSigma,
      defaultValue: AppDefaults.navbarBlurIntensity,
      onChanged: (n, v) => n.updateNavbarBlurIntensity(v),
      toggleValueOf: (s) => s.blurNavbar ?? false,
      onToggle: (n, v) => n.updateBlurNavbar(v),
    );
  }
}

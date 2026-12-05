import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/artwork/data/animated_artwork_service.dart';
import 'package:looper_player/features/artwork/domain/animated_artwork_models.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// Animated artwork settings, from Looper Music's online settings tiles. Only
// Apple Music motion covers apply here (no online songs, so no YouTube).

TextStyle _title() =>
    AppFonts.settingsStyle(color: Colors.white, fontWeight: FontWeight.w500);
TextStyle _sub() => AppFonts.settingsStyle(color: Colors.white54, fontSize: 12);

List<Widget> animatedArtworkTiles(
  WidgetRef ref, {
  bool classic = true,
  bool studio = false,
}) {
  final artworkOn =
      ref.watch(animatedArtworkSettingsProvider.select((s) => s.mode)) !=
      AnimatedArtworkMode.never;
  return [
    const _AnimatedArtworkModeTile(),
    if (artworkOn) ...[
      const _AnimateAlbumCoverTile(),
      // Studio follows the Immersive toggle too (its edge-to-edge artwork).
      if (classic || studio) const ImmersiveBackgroundTile(),
      if (classic) const _AmbientGlowTile(),
    ],
  ];
}

/// Animated artwork cache controls, shown under Miscellaneous > Storage.
List<Widget> animatedArtworkCacheTiles(WidgetRef ref) {
  final artworkOn =
      ref.watch(animatedArtworkSettingsProvider.select((s) => s.mode)) !=
      AnimatedArtworkMode.never;
  return [
    if (artworkOn) const _AnimatedArtworkCacheLimitTile(),
    const _ClearAnimatedArtworkCacheTile(),
  ];
}

class _Switch extends ConsumerWidget {
  const _Switch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    secondary: Icon(icon, color: Colors.white70),
    title: Text(title, style: _title()),
    subtitle: subtitle == null ? null : Text(subtitle!, style: _sub()),
    value: value,
    onChanged: onChanged,
  );
}

class _AnimatedArtworkModeTile extends ConsumerWidget {
  const _AnimatedArtworkModeTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = ref.watch(animatedArtworkSettingsProvider);
    String label(AnimatedArtworkMode m) => switch (m) {
      AnimatedArtworkMode.always => l10n.animatedArtworksAlways,
      AnimatedArtworkMode.wifiOnly => l10n.animatedArtworksWifiOnly,
      AnimatedArtworkMode.never => l10n.animatedArtworksNever,
    };
    return ListTile(
      leading: const Icon(LucideIcons.sparkles),
      title: Text(l10n.animatedArtworks, style: _title()),
      subtitle: Text(l10n.animatedArtworksDesc, style: _sub()),
      trailing: DropdownButton<AnimatedArtworkMode>(
        value: s.mode,
        underline: const SizedBox.shrink(),
        dropdownColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        style: AppFonts.settingsStyle(color: Colors.white),
        items: [
          for (final m in AnimatedArtworkMode.values)
            DropdownMenuItem(value: m, child: Text(label(m))),
        ],
        onChanged: (m) {
          if (m == null) return;
          ref
              .read(animatedArtworkSettingsProvider.notifier)
              .update((curr) => curr.copyWith(mode: m));
        },
      ),
    );
  }
}

/// Apple motion covers, the song's YouTube Music video, or Apple then
/// YouTube.
class _AnimateAlbumCoverTile extends ConsumerWidget {
  const _AnimateAlbumCoverTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = ref.watch(settingsProvider.select((s) => s.playerStyle));
    final s = ref.watch(animatedArtworkSettingsProvider);
    return _Switch(
      icon: LucideIcons.disc,
      title: 'Now Playing Artwork Motion',
      subtitle: 'Animate album cover on now playing screen when available',
      value: s.isAlbumCoverAnimated(style),
      onChanged: (val) {
        ref
            .read(animatedArtworkSettingsProvider.notifier)
            .update((curr) => curr.withAlbumCoverForStyle(style, val));
      },
    );
  }
}

class ImmersiveBackgroundTile extends ConsumerWidget {
  const ImmersiveBackgroundTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = ref.watch(animatedArtworkSettingsProvider);
    return _Switch(
      icon: LucideIcons.scan,
      title: l10n.immersivePlayerBackground,
      subtitle: l10n.immersivePlayerBackgroundDesc,
      value: s.immersiveBackground,
      onChanged: (val) {
        ref
            .read(animatedArtworkSettingsProvider.notifier)
            .update((curr) => curr.copyWith(immersiveBackground: val));
      },
    );
  }
}

class _AmbientGlowTile extends ConsumerWidget {
  const _AmbientGlowTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(animatedArtworkSettingsProvider);
    return _Switch(
      icon: LucideIcons.sparkles,
      title: 'Ambient Glow',
      subtitle: 'Soft moving glow behind the player artwork',
      value: s.ambientGlow,
      onChanged: (val) {
        ref
            .read(animatedArtworkSettingsProvider.notifier)
            .update((curr) => curr.copyWith(ambientGlow: val));
      },
    );
  }
}

class _AnimatedArtworkCacheLimitTile extends ConsumerWidget {
  const _AnimatedArtworkCacheLimitTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = ref.watch(animatedArtworkSettingsProvider);
    const options = [100, 300, 500, 1024, 2048];
    String label(int mb) => mb >= 1024 ? '${(mb / 1024).round()} GB' : '$mb MB';

    return ListTile(
      leading: const Icon(LucideIcons.hardDrive),
      title: Text(l10n.animatedArtworkCacheLimit, style: _title()),
      trailing: DropdownButton<int>(
        value: s.cacheLimitMB,
        underline: const SizedBox.shrink(),
        dropdownColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        style: AppFonts.settingsStyle(color: Colors.white),
        items: [
          for (final opt in options)
            DropdownMenuItem(value: opt, child: Text(label(opt))),
        ],
        onChanged: (val) {
          if (val == null) return;
          ref
              .read(animatedArtworkSettingsProvider.notifier)
              .update((curr) => curr.copyWith(cacheLimitMB: val));
        },
      ),
    );
  }
}

class _ClearAnimatedArtworkCacheTile extends ConsumerWidget {
  const _ClearAnimatedArtworkCacheTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(LucideIcons.trash2, color: Colors.redAccent),
      title: Text(
        l10n.clearAnimatedArtworkCache,
        style: AppFonts.settingsStyle(color: Colors.redAccent),
      ),
      onTap: () async {
        await AnimatedArtworkService.instance.clearCache();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.animatedArtworkCacheCleared),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }
}

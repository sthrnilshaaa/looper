part of 'theme_settings_tiles.dart';

class SelectAvatarsTile extends ConsumerWidget {
  const SelectAvatarsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(LucideIcons.userCircle),
      title: Text(l10n.selectAvatars, style: _tileTitleStyle()),
      subtitle: Text(l10n.selectAvatarsDesc, style: _tileSubtitleStyle()),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white30,
        size: 18,
      ),
      onTap: () {
        AppHaptics.light();
        showAvatarPickerSheet(context);
      },
    );
  }
}

class DynamicThemingTile extends ConsumerWidget {
  const DynamicThemingTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.palette),
      title: Text(l10n.dynamicTheming, style: _tileTitleStyle()),
      subtitle: Text(l10n.adaptColorsArtwork, style: _tileSubtitleStyle()),
      value: settings.enableDynamicTheming,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateDynamicTheming(value);
      },
    );
  }
}

class DisableBlurTile extends ConsumerWidget {
  const DisableBlurTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.eyeOff),
      title: Text(l10n.disableBlurEffects, style: _tileTitleStyle()),
      subtitle: Text(l10n.turnOffBlursOptimize, style: _tileSubtitleStyle()),
      value: settings.disableBlur,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateDisableBlur(value);
      },
    );
  }
}

/// Lets sheets built on AppBottomSheetContainer (the lyrics popup menu,
/// lyrics share sheet, queue sheet, etc.) show their background blur even
/// with Dynamic Theming off -- that toggle also changes accent colors and
/// gradients app-wide, so this gives just the sheet blur without the rest.
/// Only shown while Dynamic Theming is off; once it's on, blur already
/// applies everywhere DisableBlurTile controls it directly.
class AlwaysBlurSheetsTile extends ConsumerWidget {
  const AlwaysBlurSheetsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.droplets),
      title: Text(l10n.alwaysBlurSheets, style: _tileTitleStyle()),
      subtitle: Text(l10n.alwaysBlurSheetsDesc, style: _tileSubtitleStyle()),
      value: settings.alwaysBlurSheets,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateAlwaysBlurSheets(value);
      },
    );
  }
}

class BlurMusicBarTile extends ConsumerWidget {
  const BlurMusicBarTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.panelBottom),
      title: Text(l10n.blurMusicBar, style: _tileTitleStyle()),
      subtitle: Text(l10n.blurMusicBarDesc, style: _tileSubtitleStyle()),
      value: settings.blurMusicBar,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateBlurMusicBar(value);
      },
    );
  }
}

/// Light frosted music bar background, as in 2.7.
class FrostedMusicBarTile extends ConsumerWidget {
  const FrostedMusicBarTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.snowflake),
      title: Text(l10n.frostedMusicBar, style: _tileTitleStyle()),
      subtitle: Text(l10n.frostedMusicBarDesc, style: _tileSubtitleStyle()),
      value: settings.frostedMusicBar,
      onChanged: (value) =>
          ref.read(settingsProvider.notifier).updateFrostedMusicBar(value),
    );
  }
}

/// Blur on the navigation bar only, while Dynamic Theming is off.
class FrostedNavbarTile extends ConsumerWidget {
  const FrostedNavbarTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.panelBottom),
      title: Text(l10n.frostedNavbar, style: _tileTitleStyle()),
      subtitle: Text(l10n.frostedNavbarDesc, style: _tileSubtitleStyle()),
      value: settings.frostedNavbar,
      onChanged: (value) =>
          ref.read(settingsProvider.notifier).updateFrostedNavbar(value),
    );
  }
}

/// Neutral skeleton-preview picker for the 4 Music Bar styles.
class MusicBarStyleTile extends ConsumerWidget {
  const MusicBarStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = MusicBarStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.musicBarStyle)),
    );
    final options = [
      (MusicBarStyle.pill, l10n.musicBarStylePill),
      (MusicBarStyle.sections, l10n.musicBarStyleSections),
      (MusicBarStyle.artglow, l10n.musicBarStyleArtGlow),
      (MusicBarStyle.bare, l10n.musicBarStyleBare),
    ];
    return _SkeletonStylePickerCard(
      icon: LucideIcons.panelBottom,
      title: l10n.musicBarStyle,
      currentLabel: options.firstWhere((o) => o.$1 == current).$2,
      count: options.length,
      labelAt: (i) => options[i].$2,
      selectedAt: (i) => options[i].$1 == current,
      onTapAt: (i) => ref
          .read(settingsProvider.notifier)
          .updateMusicBarStyle(options[i].$1.name),
      previewAt: (i) => MusicBarStyleSkeleton(style: options[i].$1),
    );
  }
}

/// Neutral skeleton-preview picker for the 4 Navbar styles.
class NavbarStyleTile extends ConsumerWidget {
  const NavbarStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = NavbarStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.navbarStyle)),
    );
    final options = [
      (NavbarStyle.premium, l10n.navbarStylePremium),
      (NavbarStyle.classic, l10n.navbarStyleClassic),
      (NavbarStyle.capsule, l10n.navbarStyleCapsule),
      (NavbarStyle.minimal, l10n.navbarStyleMinimal),
    ];
    return _SkeletonStylePickerCard(
      icon: LucideIcons.navigation,
      title: l10n.navbarStyle,
      currentLabel: options.firstWhere((o) => o.$1 == current).$2,
      count: options.length,
      labelAt: (i) => options[i].$2,
      selectedAt: (i) => options[i].$1 == current,
      onTapAt: (i) => ref
          .read(settingsProvider.notifier)
          .updateNavbarStyle(options[i].$1.name),
      previewAt: (i) => NavbarStyleSkeleton(style: options[i].$1),
    );
  }
}

class _SkeletonStylePickerCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String currentLabel;
  final int count;
  final String Function(int) labelAt;
  final bool Function(int) selectedAt;
  final ValueChanged<int> onTapAt;
  final Widget Function(int) previewAt;

  const _SkeletonStylePickerCard({
    required this.icon,
    required this.title,
    required this.currentLabel,
    required this.count,
    required this.labelAt,
    required this.selectedAt,
    required this.onTapAt,
    required this.previewAt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF101010),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '$title › '),
                      TextSpan(
                        text: currentLabel,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.settingsStyle(
                    color: Colors.white,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: count,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.9,
            ),
            itemBuilder: (context, i) {
              final selected = selectedAt(i);
              return GestureDetector(
                onTap: () {
                  AppHaptics.selection();
                  onTapAt(i);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141414),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.08),
                      width: selected ? 1.8 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(child: previewAt(i)),
                      const SizedBox(height: 4),
                      Text(
                        labelAt(i),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.settingsStyle(
                          color: selected ? Colors.white : Colors.white54,
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Blur behind the status bar on Home and album/playlist top bars.
class StatusBarBlurTile extends ConsumerWidget {
  const StatusBarBlurTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.panelTop),
      title: Text(l10n.statusBarBlur, style: _tileTitleStyle()),
      subtitle: Text(l10n.statusBarBlurDesc, style: _tileSubtitleStyle()),
      value: settings.statusBarBlur,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateStatusBarBlur(value);
      },
    );
  }
}

/// Dynamic Theming's art background on the player screen only. Hidden while
/// Dynamic Theming is on, which already gives the player that background.
class PlayerDynamicBackgroundTile extends ConsumerWidget {
  const PlayerDynamicBackgroundTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.image),
      title: Text(l10n.playerDynamicBackground, style: _tileTitleStyle()),
      subtitle: Text(
        l10n.playerDynamicBackgroundDesc,
        style: _tileSubtitleStyle(),
      ),
      value: settings.playerDynamicBackground,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updatePlayerDynamicBackground(value);
      },
    );
  }
}

class DynamicAccentColorTile extends ConsumerWidget {
  const DynamicAccentColorTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    return SwitchListTile(
      secondary: const Icon(LucideIcons.paintBucket),
      title: Text(l10n.dynamicAccentColor, style: _tileTitleStyle()),
      subtitle: Text(l10n.dynamicAccentColorDesc, style: _tileSubtitleStyle()),
      value: settings.dynamicAccentColor,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateDynamicAccentColor(value);
      },
    );
  }
}

class PureBlackOledTile extends ConsumerWidget {
  const PureBlackOledTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SwitchListTile(
      secondary: const Icon(LucideIcons.moon),
      title: Text(l10n.pureBlackOled, style: _tileTitleStyle()),
      subtitle: Text(l10n.useAbsoluteBlackBg, style: _tileSubtitleStyle()),
      value: settings.darkTheme,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateDarkTheme(value);
      },
    );
  }
}

/// "Accent Vibrancy": how saturated the app accent is drawn. Previews the
/// colour live while dragging and applies it to the app when let go, since
/// recolouring the whole app on every step would stutter.
class AccentVibrancyTile extends ConsumerStatefulWidget {
  const AccentVibrancyTile({super.key});

  @override
  ConsumerState<AccentVibrancyTile> createState() => _AccentVibrancyTileState();
}

class _AccentVibrancyTileState extends ConsumerState<AccentVibrancyTile> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final value = _dragging ?? settings.accentVibrancyValue;
    final fromArtwork =
        settings.enableDynamicTheming || settings.dynamicAccentColor;
    final base =
        (fromArtwork ? ref.read(themeProvider.notifier).artworkAccent : null) ??
        Color(settings.accentColor);
    final preview = boostChroma(base, value);

    Widget swatch(Color color, String label) => Expanded(
      child: Container(
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: AppFonts.settingsStyle(
            color: Colors.black.withValues(alpha: 0.75),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );

    return SettingsSliderTile(
      icon: LucideIcons.droplet,
      title: l10n.accentVibrancy,
      subtitle: l10n.accentVibrancyDesc,
      value: value * 100,
      min: 0,
      max: 100,
      suffix: '%',
      onChanged: (v) => setState(() => _dragging = v / 100),
      onChangeEnd: (v) {
        ref.read(settingsProvider.notifier).updateAccentVibrancy(v / 100);
        setState(() => _dragging = null);
      },
      // Before/after swatches only while the slider is open.
      expandedChild: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        child: Row(
          children: [
            swatch(base, '0%'),
            const SizedBox(width: 8),
            swatch(preview, '${(value * 100).round()}%'),
          ],
        ),
      ),
    );
  }
}

class AccentColorTile extends ConsumerWidget {
  const AccentColorTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(LucideIcons.droplet),
      title: Text(l10n.accentColor, style: _tileTitleStyle()),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColorCircle(
            color: const Color(0xFF41C25E),
            isSelected: settings.accentColor == 0xFF41C25E,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .updateAccentColor(0xFF41C25E),
          ),
          const SizedBox(width: 8),
          ColorCircle(
            color: const Color(0xFFF7EAA6),
            isSelected: settings.accentColor == 0xFFF7EAA6,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .updateAccentColor(0xFFF7EAA6),
          ),
          const SizedBox(width: 8),
          ColorCircle(
            color: Colors.blueAccent,
            isSelected: settings.accentColor == Colors.blueAccent.value,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .updateAccentColor(Colors.blueAccent.value),
          ),
        ],
      ),
    );
  }
}

class CustomAccentColorTile extends ConsumerWidget {
  const CustomAccentColorTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(LucideIcons.palette),
      title: Text(l10n.customAccentColor, style: _tileTitleStyle()),
      subtitle: Text(l10n.selectCustomColor, style: _tileSubtitleStyle()),
      trailing: ColorCircle(
        color: settings.accent,
        isSelected:
            settings.accentColor != 0xFF41C25E &&
            settings.accentColor != 0xFFF7EAA6 &&
            settings.accentColor != Colors.blueAccent.value,
        onTap: () => showCustomColorPicker(context, ref, settings.accent),
      ),
      onTap: () => showCustomColorPicker(context, ref, settings.accent),
    );
  }
}

/// Whole-app scale (UiScaleSteps). Saved only when the drag ends: applying
/// it live would resize the slider under the finger.
class UiScaleTile extends ConsumerStatefulWidget {
  const UiScaleTile({super.key});

  @override
  ConsumerState<UiScaleTile> createState() => _UiScaleTileState();
}

class _UiScaleTileState extends ConsumerState<UiScaleTile> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final saved = UiScaleSteps.normalize(
      ref.watch(settingsProvider.select((s) => s.desktopUiScale)),
    );
    final steps = UiScaleSteps.steps;
    final l10n = AppLocalizations.of(context)!;
    return SettingsSliderTile(
      icon: LucideIcons.scaling,
      title: l10n.uiScale,
      subtitle: l10n.uiScaleDesc,
      value: (_dragging ?? saved) * 100,
      min: steps.first * 100,
      max: steps.last * 100,
      divisions: steps.length - 1,
      suffix: '%',
      onChanged: (v) => setState(() => _dragging = v / 100),
      onChangeEnd: (v) {
        setState(() => _dragging = null);
        ref.read(settingsProvider.notifier).updateDesktopUiScale(v / 100);
      },
    );
  }
}

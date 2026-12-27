part of 'theme_settings_tiles.dart';

/// Toggle for custom wave/animated progress bar styles across all Now Playing
/// layouts. Synced with [ProgressBarStyle.wave] (`!disableSquiggle`).
class WaveStylesTile extends ConsumerWidget {
  const WaveStylesTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
      settingsProvider.select((s) => !s.disableSquiggle),
    );
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.audioWaveform),
      title: Text(l10n.progressWaveStyle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.progressWaveDesc, style: _tileSubtitleStyle()),
      ),
      value: enabled,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateDisableSquiggle(!value);
      },
    );
  }
}

/// Opens the progress bar style sheet (wave, thickness, thumb, ...). Took
/// over the old "Flat progress bar" switch, which is now the sheet's Wave
/// toggle.
class ProgressBarStyleTile extends ConsumerWidget {
  const ProgressBarStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final style = ref.watch(
      settingsProvider.select(ProgressBarStyle.fromSettings),
    );
    final designLabel = switch (style.design) {
      ProgressBarDesign.classic => l10n.progressDesignClassic,
      ProgressBarDesign.waveform => l10n.progressDesignWaveform,
      ProgressBarDesign.rhythmWave => l10n.progressDesignRhythmWave,
      ProgressBarDesign.scallop => l10n.progressDesignScallop,
      ProgressBarDesign.morse => l10n.progressDesignMorse,
      ProgressBarDesign.stretchPill => l10n.progressDesignStretchPill,
      ProgressBarDesign.bowedString => l10n.progressDesignBowedString,
      ProgressBarDesign.marble => l10n.progressDesignMarble,
      ProgressBarDesign.constellation => l10n.progressDesignConstellation,
      ProgressBarDesign.tide => l10n.progressDesignTide,
      ProgressBarDesign.chapters => l10n.progressDesignChapters,
      ProgressBarDesign.skyline => l10n.progressDesignSkyline,
      ProgressBarDesign.zip => l10n.progressDesignZip,
      ProgressBarDesign.slinky => l10n.progressDesignSlinky,
      ProgressBarDesign.meadow => l10n.progressDesignMeadow,
    };
    return ListTile(
      title: Text(l10n.progressBarStyle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(
          '${l10n.progressBarStyleDesc} · $designLabel',
          style: _tileSubtitleStyle(),
        ),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 20,
      ),
      onTap: () {
        AppHaptics.light();
        showProgressBarStyleSheet(context);
      },
    );
  }
}

/// Toggle for the style-matched artwork visualizer across all Now Playing
/// layouts. When enabled, [ArtworkVisualizerTile] appears below it to open
/// the customization sheet.
class ArtworkVisualizerToggleTile extends ConsumerWidget {
  const ArtworkVisualizerToggleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
      settingsProvider.select(
        (s) => ArtworkVisualizerStyle.fromSettings(s).isEnabled,
      ),
    );
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.sparkles),
      title: Text(l10n.artworkVisualizer, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.artworkVisualizerDesc, style: _tileSubtitleStyle()),
      ),
      value: enabled,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updateArtworkVisualizer(
              value
                  ? ArtworkVisualizerType.styleVariant1
                  : ArtworkVisualizerType.none,
            );
      },
    );
  }
}

/// Opens the artwork visualizer sheet (effect, intensity, colors).
class ArtworkVisualizerTile extends ConsumerWidget {
  const ArtworkVisualizerTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final style = ref.watch(
      settingsProvider.select(ArtworkVisualizerStyle.fromSettings),
    );
    final playerStyle = ref.watch(
      settingsProvider.select((s) => s.playerStyle),
    );
    final effect = style.resolveEffect(playerStyle);
    return ListTile(
      title: Text(l10n.artworkVisualizer, style: _tileTitleStyle()),
      subtitle: Text(
        effect == null
            ? (style.type.isScene
                  ? visualizerSceneLabel(l10n, style.type)
                  : l10n.artworkVisualizerDesc)
            : styleVisualizerEffectLabel(l10n, effect),
        style: _tileSubtitleStyle(),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 20,
      ),
      onTap: () {
        AppHaptics.light();
        showArtworkVisualizerSheet(context);
      },
    );
  }
}

class PlainTimestampsTile extends ConsumerWidget {
  const PlainTimestampsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.clock),
      title: Text(l10n.plainTimestamps, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.useStaticTextTimestamps, style: _tileSubtitleStyle()),
      ),
      value: settings.disableAnimatedDuration,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updateDisableAnimatedDuration(value);
      },
    );
  }
}

class ShowRemainingTimeTile extends ConsumerWidget {
  const ShowRemainingTimeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showRemaining = ref.watch(
      settingsProvider.select((s) => s.showRemainingTime ?? false),
    );
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.timer),
      title: Text(l10n.showRemainingTime, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showRemainingTimeDesc, style: _tileSubtitleStyle()),
      ),
      value: showRemaining,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowRemainingTime(value);
      },
    );
  }
}

class ShowQualityBadgeTile extends ConsumerWidget {
  const ShowQualityBadgeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.info),
      title: Text(l10n.showQualityBadge, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showQualityBadgeDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showQualityBadge,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowQualityBadge(value);
      },
    );
  }
}

class KeepScreenAwakeTile extends ConsumerWidget {
  const KeepScreenAwakeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.sun),
      title: Text(l10n.keepScreenAwake, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.keepScreenAwakeDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.keepScreenAwake ?? true,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateKeepScreenAwake(value);
      },
    );
  }
}

class LikeCelebrationAnimationTile extends ConsumerWidget {
  const LikeCelebrationAnimationTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(
      settingsProvider.select((s) => s.likeCelebrationAnimation ?? true),
    );
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.sparkles),
      title: Text(l10n.likeCelebrationAnimation, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.likeCelebrationAnimationDesc, style: _tileSubtitleStyle()),
      ),
      value: enabled,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updateLikeCelebrationAnimation(value);
      },
    );
  }
}

class HighRefreshRateTile extends ConsumerWidget {
  const HighRefreshRateTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.gauge),
      title: Text(l10n.highRefreshRate, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.highRefreshRateDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.forceHighRefreshRate ?? true,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateForceHighRefreshRate(value);
      },
    );
  }
}

/// Lists an artist page's songs under album headers. Off by default.
class GroupArtistByAlbumTile extends ConsumerWidget {
  const GroupArtistByAlbumTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.libraryBig),
      title: Text(l10n.groupByAlbum, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.groupByAlbumDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.artistGroupByAlbum,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateArtistGroupByAlbum(value);
      },
    );
  }
}

/// Desktop only: the classic sidebar instead of the floating icon bar.
class DesktopSidebarNavTile extends ConsumerWidget {
  const DesktopSidebarNavTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(
      settingsProvider.select((s) => s.desktopSidebarNav ?? false),
    );
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.panelLeft),
      title: Text(l10n.desktopSidebarNav, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.desktopSidebarNavDesc, style: _tileSubtitleStyle()),
      ),
      value: on,
      onChanged: (value) =>
          ref.read(settingsProvider.notifier).updateDesktopSidebarNav(value),
    );
  }
}

/// Adds the album after the artist ("Artist • Album") under song titles.
class ShowAlbumNextToArtistTile extends ConsumerWidget {
  const ShowAlbumNextToArtistTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.disc3),
      title: Text(l10n.showAlbumNextToArtist, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showAlbumNextToArtistDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showAlbumNextToArtist,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowAlbumNextToArtist(value);
      },
    );
  }
}

/// Also adds the album in Home's Quick Picks; shown only while
/// [ShowAlbumNextToArtistTile] is on.
class ShowAlbumInQuickPicksTile extends ConsumerWidget {
  const ShowAlbumInQuickPicksTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.sparkles),
      title: Text(l10n.showAlbumInQuickPicks, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showAlbumInQuickPicksDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showAlbumInQuickPicks,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowAlbumInQuickPicks(value);
      },
    );
  }
}

/// Opens the quality badge style sheet (look, icon, colors, details).
class QualityBadgeStyleTile extends ConsumerWidget {
  const QualityBadgeStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.qualityBadgeStyle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.qualityBadgeStyleDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 20,
      ),
      onTap: () {
        AppHaptics.light();
        showQualityBadgeSheet(context);
      },
    );
  }
}

/// Swaps the player's shuffle / repeat / next up / lyrics pill groups for
/// four icon-only tiles styled like the prev / play / next row.
class SegmentedUtilityButtonsTile extends ConsumerWidget {
  const SegmentedUtilityButtonsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.columns4),
      title: Text(l10n.segmentedUtilityButtons, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.segmentedUtilityButtonsDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.segmentedUtilityButtons,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updateSegmentedUtilityButtons(value);
      },
    );
  }
}

/// Shows the current lyric line under the player's cover.
class PlayerLyricLineTile extends ConsumerWidget {
  const PlayerLyricLineTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.micVocal),
      title: Text(l10n.playerLyricLine, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.playerLyricLineDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.playerLyricLine,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updatePlayerLyricLine(value);
      },
    );
  }
}

/// Portrait Now Playing layout: classic, arc or linear.
class PlayerStyleTile extends ConsumerWidget implements SettingsStandaloneCard {
  const PlayerStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final current = settings.playerStyle.isEmpty
        ? 'classic'
        : settings.playerStyle;
    final options = [
      if (UiUtils.isDesktop) ('studio', l10n.playerStyleStudio),
      ('vista', l10n.playerStyleVista),
      ('immersive', l10n.playerStyleImmersive),
      ('arc', l10n.playerStyleArc),
      ('card', l10n.playerStyleCard),
      ('disc', l10n.playerStyleDisc),
      ('asymmetric', l10n.playerStyleAsymmetric),
      ('fullbleed', l10n.playerStyleFullbleed),
      ('capsule', l10n.playerStyleCapsule),
      ('m3wavy', l10n.playerStyleM3Wavy),
      ('m3scallop', l10n.playerStyleM3Scallop),
      ('m3clover', l10n.playerStyleM3Clover),
      ('m3burst', l10n.playerStyleM3Burst),
      ('classic', l10n.playerStyleClassic),
    ].where((o) => PlayerLayoutStyle.fromSetting(o.$1).isListed).toList();
    return _PlayerStylesCard(
      current: PlayerLayoutStyle.fromSetting(current).listedAs.name,
      options: options,
      onSelect: (value) {
        AppHaptics.selection();
        ref.read(settingsProvider.notifier).updatePlayerStyle(value);
      },
    );
  }
}

/// Style-specific background, accent, and control-icon toggles for non-classic
/// player styles. Shared by [PlayerStyleTile] and the style picker's sheet.
/// [part] picks the background options (true), the rest (false) or all
/// (null), so the Now Playing screen can group them as the design does.
List<Widget> buildPlayerStyleOptionTiles(
  BuildContext context,
  WidgetRef ref,
  AppSettings settings,
  String playerStyle, {
  bool? part,
}) {
  final current = playerStyle.isEmpty ? 'classic' : playerStyle;
  if (current == 'classic') return const [];
  final l10n = AppLocalizations.of(context)!;
  final background = <Widget>[
    const PlayerBackgroundTile(),
    if (!settings.cardBlackBackground) ...[
      if (settings.cardAccentBackground) ...[
        const EnablePlayerGradientTile(),
        if (settings.enablePlayerGradient) const AnimatePlayerGradientTile(),
      ],
      // Blur needs no switch of its own: picking it turns the blur on.
    ],
  ];
  final rest = <Widget>[
    // Separate toggle: accent color for active lyric line (and full accent
    // child toggle for controls, progress bar, and volume).
    Builder(
      builder: (ctx) => SettingsSwitchTile(
        secondary: const Icon(LucideIcons.palette),
        title: Text(l10n.cardAccentColors, style: _tileTitleStyle()),
        subtitle: settingsDesc(
          ctx,
          Text(l10n.cardAccentColorsDesc, style: _tileSubtitleStyle()),
        ),
        value: settings.cardAccentColors || settings.playerStyleAccent,
        onChanged: (value) {
          AppHaptics.selection();
          ref.read(settingsProvider.notifier).updateCardAccentColors(value);
        },
      ),
    ),
    if (settings.cardAccentColors || settings.playerStyleAccent)
      Builder(
        builder: (ctx) => SettingsSwitchTile(
          secondary: const Icon(LucideIcons.paintBucket),
          title: Text(l10n.fullAccentColors, style: _tileTitleStyle()),
          subtitle: settingsDesc(
            ctx,
            Text(l10n.fullAccentColorsDesc, style: _tileSubtitleStyle()),
          ),
          value: settings.fullAccentColors ?? false,
          onChanged: (value) {
            AppHaptics.selection();
            ref.read(settingsProvider.notifier).updateFullAccentColors(value);
          },
        ),
      ),
    // Only while an M3 style (m3wavy / m3scallop / m3clover / m3burst) is in use.
    if (current.startsWith('m3'))
      Builder(
        builder: (ctx) => SettingsSwitchTile(
          secondary: const Icon(LucideIcons.circlePlay),
          title: Text(l10n.m3StyledIcons, style: _tileTitleStyle()),
          subtitle: settingsDesc(
            ctx,
            Text(l10n.m3StyledIconsDesc, style: _tileSubtitleStyle()),
          ),
          value: settings.m3StyledIcons,
          onChanged: (value) {
            AppHaptics.selection();
            ref.read(settingsProvider.notifier).updateM3StyledIcons(value);
          },
        ),
      ),
  ];
  return switch (part) {
    true => background,
    false => rest,
    null => [...background, ...rest],
  };
}

/// Background picker (Figma "Now Playing setting"): Black, Blur or Accent,
/// the three states the black / accent background switches made.
class PlayerBackgroundTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  const PlayerBackgroundTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final current = s.cardBlackBackground
        ? 0
        : s.cardAccentBackground
        ? 2
        : 1;
    final labels = [
      l10n.playerBackgroundBlack,
      l10n.playerBackgroundBlur,
      l10n.playerBackgroundAccent,
    ];
    Future<void> pick(int i) async {
      await n.updateCardBlackBackground(i == 0);
      if (i == 0) return;
      await n.updateCardAccentBackground(i == 2);
      if (i == 1 && !s.playerStyleBlur) await n.updatePlayerStyleBlur(true);
    }

    return BackgroundThumbPicker(
      title: l10n.playerBackground,
      labels: labels,
      current: current,
      onPick: pick,
      painter: _BackgroundThumbPainter.new,
    );
  }
}

/// A row of tall thumbnails with a check on the picked one (Figma "Now
/// Playing setting" Background). Shared by the player and lyrics pickers.
class BackgroundThumbPicker extends StatelessWidget
    implements SettingsStandaloneCard {
  const BackgroundThumbPicker({
    super.key,
    required this.title,
    required this.labels,
    required this.current,
    required this.onPick,
    required this.painter,
  });

  final String title;
  final List<String> labels;
  final int current;
  final ValueChanged<int> onPick;
  final CustomPainter Function(int kind) painter;

  @override
  Widget build(BuildContext context) {
    return SettingsPickerCard(
      title: title,
      value: labels[current],
      divider: false,
      bottomPadding: 0,
      child: SizedBox(
        height: 140,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: AppSpacing.s21),
          itemCount: labels.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s22),
          itemBuilder: (context, i) => Semantics(
            button: true,
            selected: i == current,
            label: labels[i],
            child: GestureDetector(
              onTap: () {
                AppHaptics.selection();
                onPick(i);
              },
              child: SizedBox(
                width: 99,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  maxHeight: double.infinity,
                  child: SizedBox(
                    width: 99,
                    height: 157,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(painter: painter(i)),
                        ),
                        Positioned(
                          left: 36.5,
                          top: 64,
                          child: AnimatedScale(
                            scale: i == current ? 1 : 0.6,
                            duration: AppDurations.short4,
                            curve: AppCurves.overshoot,
                            child: AnimatedOpacity(
                              opacity: i == current ? 1 : 0,
                              duration: AppDurations.short4,
                              child: Container(
                                width: 26,
                                height: 26,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: AppColors.grey18,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A player skeleton on black, on a blurred dark tint, or on the accent.
class _BackgroundThumbPainter extends CustomPainter {
  const _BackgroundThumbPainter(this.kind);

  final int kind;

  @override
  void paint(Canvas canvas, Size size) {
    // Figma "Now Playing setting" fills, over the #181819 card.
    final bg = switch (kind) {
      0 => Colors.black,
      1 => Color.alphaBlend(const Color(0x14EAA7FF), AppColors.grey18),
      _ => Color.alphaBlend(AppColors.purple30, AppColors.grey18),
    };
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Offset.zero & size,
        topLeft: const Radius.circular(AppRadius.xxl),
        topRight: const Radius.circular(AppRadius.xxl),
      ),
      Paint()..color = bg,
    );
    final bar = Paint()
      ..color = kind == 0 ? AppColors.grey38 : AppColors.grey61a30;
    void r(double x, double y, double w, double h, Paint p) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        const Radius.circular(AppRadius.xxs),
      ),
      p,
    );
    const art = Rect.fromLTWH(10, 11, 79, 79);
    r(
      art.left,
      art.top,
      art.width,
      art.height,
      kind == 2
          ? (Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF77489E), Color(0xFFAA33BF)],
              ).createShader(art))
          : (Paint()..color = AppColors.grey38),
    );
    r(10, 98, 64, 6, bar);
    r(10, 108, 28, 4, bar);
    r(10, 120, 79, 4, bar);
    for (final x in [24.0, 44.0, 64.0]) {
      r(x, 134, 12, 12, bar);
    }
  }

  @override
  bool shouldRepaint(_BackgroundThumbPainter old) => old.kind != kind;
}

/// How that line changes to the next: cube, rolling, flip or blur.
class PlayerLyricLineTransitionTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  const PlayerLyricLineTransitionTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final accent = settings.accent;
    final current = settings.playerLyricLineTransition.isEmpty
        ? 'cube'
        : settings.playerLyricLineTransition;
    final options = [
      ('cube', l10n.lyricLineTransitionCube),
      ('roll', l10n.lyricLineTransitionRoll),
      ('flip', l10n.lyricLineTransitionFlip),
      ('blur', l10n.lyricLineTransitionBlur),
    ];
    return SettingsPickerCard(
      title: l10n.playerLyricLineTransition,
      value: options.firstWhere((o) => o.$1 == current).$2,
      child: SizedBox(
        height: 64,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: AppSpacing.s20),
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s11),
          itemBuilder: (context, i) {
            final (value, label) = options[i];
            return Semantics(
              button: true,
              selected: current == value,
              label: label,
              child: GestureDetector(
                onTap: () {
                  AppHaptics.selection();
                  ref
                      .read(settingsProvider.notifier)
                      .updatePlayerLyricLineTransition(value);
                },
                child: SizedBox(
                  width: 120,
                  child: LyricLineTransitionSkeleton(
                    kind: value,
                    selected: current == value,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class EnablePlayerGradientTile extends ConsumerWidget {
  const EnablePlayerGradientTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.sparkles),
      title: Text(l10n.enablePlayerGradient, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.enablePlayerGradientDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.enablePlayerGradient,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateEnablePlayerGradient(value);
      },
    );
  }
}

class AnimatePlayerGradientTile extends ConsumerWidget {
  const AnimatePlayerGradientTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.audioWaveform),
      title: Text(l10n.animatePlayerGradient, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.animatePlayerGradientDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.animatePlayerGradient,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateAnimatePlayerGradient(value);
      },
    );
  }
}

class AnimateBackgroundGradientTile extends ConsumerWidget {
  const AnimateBackgroundGradientTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.waves),
      title: Text(l10n.animateBackgroundGradient, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.animateBackgroundGradientDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.animateBackgroundGradient,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updateAnimateBackgroundGradient(value);
      },
    );
  }
}

/// "Player Styles > Classic" card (Figma "Frame 907"): the four styles as
/// skeleton thumbnails, the picked one outlined with a tick. › opens the
/// full-screen picker.
class _PlayerStylesCard extends StatelessWidget {
  const _PlayerStylesCard({
    required this.current,
    required this.options,
    required this.onSelect,
  });

  final String current;
  final List<(String, String)> options;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = options
        .firstWhere((o) => o.$1 == current, orElse: () => options.first)
        .$2;
    return SettingsPickerCard(
      title: l10n.playerStyle,
      value: label,
      // Tall thumbnails run off the card's bottom edge (design).
      bottomPadding: 0,
      onTitleTap: () => openPlayerStylePicker(context),
      child: SizedBox(
        height: 162,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: AppSpacing.s21),
          clipBehavior: Clip.none,
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s22),
          itemBuilder: (context, i) => SizedBox(
            width: 99,
            child: OverflowBox(
              alignment: Alignment.topCenter,
              maxHeight: double.infinity,
              child: SizedBox(
                width: 99,
                child: _StyleThumb(
                  index: _thumbFor(options[i].$1),
                  label: options[i].$2,
                  selected: options[i].$1 == current,
                  onTap: () => onSelect(options[i].$1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StyleThumb extends StatelessWidget {
  const _StyleThumb({
    required this.index,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = AppRadius.sheetTop;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 67.25 / 107,
          child: AnimatedContainer(
            duration: AppDurations.short4,
            curve: AppCurves.standard,
            decoration: const BoxDecoration(
              color: AppColors.grey26,
              borderRadius: radius,
            ),
            // Sketches reach into the 20 px corners.
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _StyleThumbPainter(index)),
                Center(
                  child: AnimatedScale(
                    scale: selected ? 1 : 0.6,
                    duration: AppDurations.short4,
                    curve: AppCurves.overshoot,
                    child: AnimatedOpacity(
                      opacity: selected ? 1 : 0,
                      duration: AppDurations.short4,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: AppColors.grey18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [_StyleThumbPainter] sketch for a style id (the list order differs).
int _thumbFor(String style) => switch (style) {
  'arc' => 1,
  'immersive' || 'linear' => 2,
  'card' => 3,
  'disc' => 4,
  'asymmetric' => 5,
  'fullbleed' => 6,
  'capsule' => 7,
  'm3wavy' => 8,
  'm3scallop' => 9,
  'm3clover' => 10,
  'm3burst' => 11,
  'vista' || 'studio' => 12,
  _ => 0, // classic: square cover over centred titles
};

/// The skeleton of each style, drawn in the design's 67.25 × 107 box.
class _StyleThumbPainter extends CustomPainter {
  const _StyleThumbPainter(this.index);

  final int index;

  static const _w = 67.25;
  static const _fill = AppColors.grey61a30;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / _w;
    canvas.scale(k);
    final p = Paint()..color = _fill;
    final stroke = Paint()
      ..color = _fill
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    void r(double x, double y, double w, double h, [double rad = 3]) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            Radius.circular(rad),
          ),
          p,
        );

    void polarShape(
      Offset c,
      double radius,
      int lobes,
      double amp,
      double phase,
    ) {
      const steps = 64;
      final path = Path();
      for (var i = 0; i <= steps; i++) {
        final a = (i / steps) * math.pi * 2;
        final rad = radius * (1 - amp + amp * math.cos(lobes * (a - phase)));
        final pt = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, p);
    }

    void wavyBar(double x, double y, double w) {
      final path = Path();
      const segs = 16;
      for (var i = 0; i <= segs; i++) {
        final t = i / segs;
        final px = x + w * t;
        final py = y + math.sin(t * math.pi * 6) * 1.4;
        if (i == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      canvas.drawPath(path, stroke..strokeWidth = 2.2);
    }

    // Studio / Vista / Immersive bottom: left title+artist + star, seekbar,
    // 3 transport icons, bottom utility pill.
    void studioDeck() {
      r(6.5, 62, 34, 5.5, 2);
      r(6.5, 70, 22, 4, 2);
      canvas.drawCircle(const Offset(57.5, 68), 4.5, p);
      r(6.5, 78.5, 54.25, 2.5, 1.25);
      canvas.drawCircle(const Offset(18.5, 88), 3.5, p);
      canvas.drawCircle(const Offset(33.6, 88), 5.0, p);
      canvas.drawCircle(const Offset(48.7, 88), 3.5, p);
      r(14.5, 97, 38.25, 6.5, 3.25);
    }

    // Lines on the left and a column of buttons on the right (Arc, Card, Disc,
    // Asymmetric, FullBleed, Capsule).
    void sided({double? seekY}) {
      r(6.45, 65, 29.48, 6);
      r(6.45, 73, 20.27, 6);
      r(6.45, 82, 24.87, 6);
      if (seekY != null) {
        r(6.45, seekY, 45, 2.5, 1.25);
      }
      r(6.45, 95, 9.21, 6);
      for (final y in [64.0, 73.0, 82.0, 95.0]) {
        r(57.12, y, 5.53, 6, 2.76);
      }
    }

    switch (index) {
      case 0: // Classic: square cover, centred title/artist, seekbar, 3 controls.
        r(5.53, 6, 57.12, 54, 5);
        r(16.6, 65, 34, 5.5, 2);
        r(22.6, 73, 22, 4, 2);
        r(8, 82, 51.25, 2.5, 1.25);
        canvas.drawCircle(const Offset(26, 83.25), 3.2, p);
        canvas.drawCircle(const Offset(17.5, 94.5), 4, p);
        canvas.drawCircle(const Offset(33.6, 94.5), 6.2, p);
        canvas.drawCircle(const Offset(49.7, 94.5), 4, p);
      case 1: // Arc: cover rounding into the arc seek bar under it.
        final art = Path()
          ..moveTo(3.68, 7)
          ..arcToPoint(
            const Offset(6.68, 4),
            radius: const Radius.circular(AppRadius.xxs),
          )
          ..lineTo(60.57, 4)
          ..arcToPoint(
            const Offset(63.57, 7),
            radius: const Radius.circular(AppRadius.xxs),
          )
          ..lineTo(63.57, 20.06)
          ..arcToPoint(
            const Offset(3.68, 20.06),
            radius: const Radius.circular(29.94),
          )
          ..close();
        canvas.drawPath(art, p);
        canvas.drawPath(
          Path()
            ..moveTo(8.4, 46.3)
            ..quadraticBezierTo(33.6, 72, 58.8, 46.3),
          stroke..strokeWidth = 4.2,
        );
        sided();
      case 2: // Immersive: full-bleed fading top cover + studio deck.
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 67.25, 58),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x55737373), AppColors.grey73Clear],
            ).createShader(const Rect.fromLTWH(0, 0, 67.25, 58)),
        );
        studioDeck();
      case 12: // Vista: framed rounded square art + studio deck.
        r(6.5, 6, 54.25, 50, 3);
        studioDeck();
      case 3: // Card: floating square card + mid seek.
        r(6.5, 9, 54, 48, 3);
        r(6.5, 60, 54, 3, 1.5);
        sided();
      case 4: // Disc: circular cover + lower arc.
        canvas.drawCircle(const Offset(33.5, 31), 24, p);
        canvas.drawArc(
          const Rect.fromLTWH(5.5, 3, 56, 56),
          0.4,
          2.34,
          false,
          stroke..strokeWidth = 3.2,
        );
        sided();
      case 5: // Asymmetric: left-bleed art + sculpted corner.
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(0, 0, 50, 56),
            bottomRight: const Radius.circular(AppRadius.xl),
          ),
          p,
        );
        r(6.5, 60, 54, 3, 1.5);
        sided();
      case 6: // FullBleed: edge-to-edge fading cover + bottom seekbar.
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 67.25, 60),
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x4D737373), AppColors.grey73Clear],
            ).createShader(const Rect.fromLTWH(0, 0, 67.25, 60)),
        );
        sided(seekY: 90);
      case 7: // Capsule: stadium-rounded cover + thick pill bar.
        r(7.5, 8, 52, 48, 18);
        r(6.5, 59, 54, 4.5, 2.25);
        sided();
      case 8: // M3 Wavy: squircle art + wavy seekbar + circle-pill-circle controls.
        r(8.5, 8, 50, 48, 12);
        r(8, 63, 36, 5.5, 2);
        r(8, 71, 24, 4, 2);
        wavyBar(8, 82, 51);
        canvas.drawCircle(const Offset(14.5, 95), 5.5, p);
        r(23.5, 89.5, 20, 11, 5.5);
        canvas.drawCircle(const Offset(52.5, 95), 5.5, p);
      case 9: // M3 Scallop: 12-lobe scallop art + thick seekbar + 3-piece pill row.
        polarShape(const Offset(33.6, 32), 25, 12, 0.06, 0);
        r(8, 63, 36, 5.5, 2);
        r(8, 71, 24, 4, 2);
        r(8, 79.5, 51, 5.5, 2.75);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(8, 89, 13, 11),
            topLeft: const Radius.circular(5.5),
            bottomLeft: const Radius.circular(5.5),
            topRight: const Radius.circular(AppRadius.xxs),
            bottomRight: const Radius.circular(AppRadius.xxs),
          ),
          p,
        );
        r(23, 89, 21, 11, 3);
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            const Rect.fromLTWH(46, 89, 13, 11),
            topLeft: const Radius.circular(AppRadius.xxs),
            bottomLeft: const Radius.circular(AppRadius.xxs),
            topRight: const Radius.circular(5.5),
            bottomRight: const Radius.circular(5.5),
          ),
          p,
        );
      case 10: // M3 Clover: 4-lobe clover art + gapped seekbar + single wide pill dock.
        polarShape(const Offset(33.6, 32), 26, 4, 0.16, math.pi / 4);
        r(8, 63, 36, 5.5, 2);
        r(8, 71, 24, 4, 2);
        r(8, 80, 26, 4, 2);
        r(36, 80, 23, 4, 2);
        r(7, 88.5, 53.25, 12, 6);
      case 11: // M3 Burst: 8-point burst art + wavy seekbar + burst play FAB.
        polarShape(const Offset(33.6, 32), 25, 8, 0.09, 0);
        r(8, 63, 36, 5.5, 2);
        r(8, 71, 24, 4, 2);
        wavyBar(8, 82, 51);
        canvas.drawCircle(const Offset(14.5, 95), 4.5, p);
        polarShape(const Offset(33.6, 95), 7.5, 12, 0.12, 0);
        canvas.drawCircle(const Offset(52.5, 95), 4.5, p);
      default:
        r(5.53, 6, 57.12, 62);
        r(16.6, 72, 34, 6);
        r(22.6, 82, 22, 5);
    }
  }

  @override
  bool shouldRepaint(_StyleThumbPainter old) => old.index != index;
}

class ResetBadgePositionTile extends StatelessWidget {
  const ResetBadgePositionTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.resetBadgePosition, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.resetBadgePositionDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(
        LucideIcons.rotateCcw,
        color: Colors.white,
        size: 20,
      ),
      onTap: () {
        AppHaptics.medium();
        setQualityBadgeSpot(null);
      },
    );
  }
}

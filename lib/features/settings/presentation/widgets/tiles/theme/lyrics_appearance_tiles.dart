part of 'theme_settings_tiles.dart';

/// On: the lyrics screen draws the Now Playing background and hides its own
/// background options.
class LyricsFollowPlayerBackgroundTile extends ConsumerWidget {
  const LyricsFollowPlayerBackgroundTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.layers),
      title: Text(l10n.lyricsFollowPlayerBackground, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(
          l10n.lyricsFollowPlayerBackgroundDesc,
          style: _tileSubtitleStyle(),
        ),
      ),
      value: !settings.lyricsOwnBackground,
      onChanged: (value) => ref
          .read(settingsProvider.notifier)
          .updateLyricsFollowPlayerBackground(value),
    );
  }
}

/// Lyrics background picker: Plain, Accent gradient, Artwork colours or
/// Blurred artwork. Replaces three switches whose combinations silently
/// overrode each other; it writes the same three fields.
class LyricsBackgroundTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  const LyricsBackgroundTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.watch(settingsProvider.select((s) => s.lyricsBgKind));
    return BackgroundThumbPicker(
      title: l10n.lyricsBackground,
      labels: [
        l10n.lyricsBgPlain,
        l10n.lyricsBgAccentGradient,
        l10n.lyricsBgArtworkColors,
        l10n.lyricsBgBlurredArtwork,
      ],
      current: current.index,
      onPick: (i) => ref
          .read(settingsProvider.notifier)
          .updateLyricsBackground(LyricsBgKind.values[i]),
      painter: _LyricsBgThumbPainter.new,
    );
  }
}

/// Lyric lines over each background: black, an accent wash, artwork
/// colours, or a blurred, dimmed cover.
class _LyricsBgThumbPainter extends CustomPainter {
  const _LyricsBgThumbPainter(this.kind);

  final int kind;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndCorners(
      rect,
      topLeft: const Radius.circular(AppRadius.xxl),
      topRight: const Radius.circular(AppRadius.xxl),
    );
    final Paint bg = switch (kind) {
      0 => Paint()..color = Colors.black,
      1 =>
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0, -0.6),
            radius: 1.1,
            colors: [Color(0xFF6A2F80), AppColors.grey18],
          ).createShader(rect),
      2 =>
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8A3B5C), Color(0xFF3B4F8A), Color(0xFF2E6B5A)],
          ).createShader(rect),
      _ =>
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.4),
            radius: 0.9,
            colors: [Color(0xFF7A5A3A), Color(0xFF3A2C22), Color(0xFF1C1814)],
          ).createShader(rect),
    };
    canvas.drawRRect(shape, bg);
    void line(double y, double w, double alpha) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(12, y, w, 6),
        const Radius.circular(AppRadius.xxs),
      ),
      Paint()..color = Colors.white.withValues(alpha: alpha),
    );
    line(26, 52, 0.25);
    line(40, 68, 0.25);
    line(98, 75, 0.9);
    line(112, 50, 0.9);
    line(132, 60, 0.25);
  }

  @override
  bool shouldRepaint(_LyricsBgThumbPainter old) => old.kind != kind;
}

class DynamicColorActiveLyricsTile extends ConsumerWidget {
  const DynamicColorActiveLyricsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.palette),
      title: Text(l10n.dynamicColorActiveLyrics, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.dynamicColorActiveLyricsDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.dynamicColorActiveLyrics,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updateDynamicColorActiveLyrics(value);
      },
    );
  }
}

/// Whether two lyric lines sung in one breath are shown together.
class LyricsLineGroupingTile extends ConsumerWidget {
  const LyricsLineGroupingTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.listCollapse),
      title: Text(l10n.lyricsLineGrouping, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.lyricsLineGroupingDesc, style: _tileSubtitleStyle()),
      ),
      value: !settings.lyricsNoLineGrouping,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateLyricsLineGrouping(value);
      },
    );
  }
}

class LyricsTranslationTile extends ConsumerWidget {
  const LyricsTranslationTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.languages),
      title: Text(l10n.showLyricsTranslation, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showLyricsTranslationDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showLyricsTranslation,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowLyricsTranslation(value);
      },
    );
  }
}

class LyricsRomanizationTile extends ConsumerWidget {
  const LyricsRomanizationTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.type),
      title: Text(l10n.showLyricsRomanization, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.showLyricsRomanizationDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.showLyricsRomanization,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShowLyricsRomanization(value);
      },
    );
  }
}

/// Slider for how see-through the lyric lines around the playing one are,
/// from solid to faint.
class InactiveLyricsOpacityTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  const InactiveLyricsOpacityTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSliderTile(
      icon: LucideIcons.contrast,
      title: l10n.inactiveLyricsOpacity,
      subtitle: l10n.inactiveLyricsOpacityDesc,
      value: inactiveLyricsOpacity(settings) * 100,
      min: AdvancedLyricLine.minInactiveOpacity * 100,
      max: AdvancedLyricLine.maxInactiveOpacity * 100,
      divisions: 90,
      suffix: '%',
      onChanged: (val) => ref
          .read(settingsProvider.notifier)
          .updateInactiveLyricsOpacity(val / 100.0),
      expandedChild: const ActiveLyricsPreview(),
    );
  }
}

/// One card for how lyric lines look: Dynamic Color Active Line, its
/// intensity, the inactive opacity and a preview of both lines under them.
class ActiveLyricsCard extends ConsumerWidget
    implements SettingsStandaloneCard {
  const ActiveLyricsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final colorRow = settings.showActiveLyricsColorRow;
    return SettingsCardBox(
      child: SettingsNested(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (colorRow) ...[
              const SizedBox(height: AppSpacing.s6),
              const DynamicColorActiveLyricsTile(),
              if (!activeLyricsIsWhite(settings))
                const ActiveLyricsIntensityTile(),
              const Divider(
                height: 1,
                indent: 20,
                endIndent: 20,
                color: kSettingsSubDivider,
              ),
            ],
            const InactiveLyricsOpacityTile(),
          ],
        ),
      ),
    );
  }
}

/// Slider for how vibrant the active lyric line is drawn, with a preview of
/// the current song's active color next to an inactive line.
class ActiveLyricsIntensityTile extends ConsumerWidget {
  const ActiveLyricsIntensityTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final intensity = settings.activeLyricsIntensity.isNaN
        ? 0.35
        : settings.activeLyricsIntensity;

    return SettingsSliderTile(
      icon: LucideIcons.sunMedium,
      title: l10n.activeLyricsIntensity,
      subtitle: l10n.activeLyricsIntensityDesc,
      value: intensity * 100,
      min: 0.0,
      max: 100.0,
      divisions: 100,
      suffix: '%',
      onChanged: (val) {
        ref
            .read(settingsProvider.notifier)
            .updateActiveLyricsIntensity(val / 100.0);
      },
    );
  }
}

/// An inactive and an active lyric line drawn as the lyrics screen draws
/// them (white active line while Dynamic Color Active Line is off).
class ActiveLyricsPreview extends ConsumerWidget {
  const ActiveLyricsPreview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final intensity = settings.activeLyricsIntensity.isNaN
        ? 0.35
        : settings.activeLyricsIntensity.clamp(0.0, 1.0);
    // Same color the lyrics screen uses.
    final previewColor = activeLyricsColor(
      settings,
      accent: Theme.of(context).colorScheme.primary,
    );
    final previewStyle = AppFonts.getLyricsStyle(
      // The family null-checks itself: null = the style's font (Text panel).
      useNewFontLyrics: true,
      family: settings.customFontFamilyLyrics,
      weightDelta: settings.customFontWeightLyricsDelta,
      activeWeightDelta: 0,
      fontWeight: lyricsWeightOverrideOf(settings),
      isActive: true,
      fontSize: 18,
      height: 1.2,
    );
    // Full width of the card, under the slider above it.
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppSpacing.s18),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.activeLyricsIntensityPreviewInactive,
            style: previewStyle.copyWith(
              color: Colors.white.withValues(
                alpha: inactiveLyricsOpacity(settings),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          Text(
            l10n.activeLyricsIntensityPreviewActive,
            style: previewStyle.copyWith(
              color: previewColor,
              shadows: [
                Shadow(
                  color: previewColor.withValues(alpha: 0.1 + 0.5 * intensity),
                  blurRadius: 12 + 16 * intensity,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LyricsAlignmentTile extends ConsumerWidget {
  const LyricsAlignmentTile({super.key});

  Widget _buildAlignmentButton({
    required BuildContext context,
    required WidgetRef ref,
    required String alignment,
    required IconData icon,
    required String currentAlignment,
    required Color accentColor,
  }) {
    final isSelected = currentAlignment == alignment;
    return GestureDetector(
      onTap: () {
        AppHaptics.light();
        ref.read(settingsProvider.notifier).updateLyricsAlignment(alignment);
      },
      child: AnimatedContainer(
        duration: AppDurations.medium1,
        curve: AppCurves.inOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s12,
          vertical: AppSpacing.s8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? accentColor : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isSelected ? Colors.black : Colors.white70,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final tile = ListTile(
      title: Text(l10n.lyricsAlignment, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.lyricsAlignmentDesc, style: _tileSubtitleStyle()),
      ),
      trailing: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          border: Border.all(color: Colors.white10, width: 0.5),
        ),
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAlignmentButton(
              context: context,
              ref: ref,
              alignment: 'left',
              icon: LucideIcons.alignLeft,
              currentAlignment: settings.lyricsAlignment,
              accentColor: settings.accent,
            ),
            _buildAlignmentButton(
              context: context,
              ref: ref,
              alignment: 'center',
              icon: LucideIcons.alignCenter,
              currentAlignment: settings.lyricsAlignment,
              accentColor: settings.accent,
            ),
            _buildAlignmentButton(
              context: context,
              ref: ref,
              alignment: 'right',
              icon: LucideIcons.alignRight,
              currentAlignment: settings.lyricsAlignment,
              accentColor: settings.accent,
            ),
          ],
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        tile,
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            0,
            AppSpacing.s20,
            AppSpacing.s12,
          ),
          child: LyricsAlignmentPreview(
            alignment: settings.lyricsAlignment,
            accent: settings.accent,
          ),
        ),
      ],
    );
  }
}

/// Lyrics screen style card in Settings -> Lyrics: shows a horizontal strip of
/// all 12 styles and opens the full-screen [LyricsStylePickerScreen] preview.
class LyricsStyleTile extends ConsumerWidget implements SettingsStandaloneCard {
  const LyricsStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = LyricsScreenStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.lyricsStyle)),
    );
    final accent = Theme.of(context).colorScheme.primary;
    final currentLabel = lyricsStyleLabel(l10n, current);

    return SettingsPickerCard(
      title: l10n.lyricsStyle,
      value: currentLabel,
      // Thumbnails run off the card's bottom edge, as Player Styles.
      bottomPadding: 0,
      onTitleTap: () => openLyricsStylePicker(context),
      child: SizedBox(
        height: 140,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: AppSpacing.s21),
          itemCount: LyricsScreenStyle.values.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s22),
          itemBuilder: (context, i) {
            final s = LyricsScreenStyle.values[i];
            final selected = s == current;
            return Semantics(
              button: true,
              selected: selected,
              label: lyricsStyleLabel(l10n, s),
              child: GestureDetector(
                onTap: () {
                  AppHaptics.selection();
                  ref.read(settingsProvider.notifier).updateLyricsStyle(s.name);
                },
                child: SizedBox(
                  width: 99,
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    maxHeight: double.infinity,
                    child: Container(
                      width: 99,
                      height: 150,
                      decoration: BoxDecoration(
                        color: s == LyricsScreenStyle.oled
                            ? Colors.black
                            : AppColors.grey26,
                        borderRadius: AppRadius.sheetTop,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          LyricsStyleSkeleton(
                            style: s,
                            accent: accent,
                            selected: selected,
                          ),
                          Center(
                            child: AnimatedScale(
                              scale: selected ? 1 : 0.6,
                              duration: AppDurations.short4,
                              curve: AppCurves.overshoot,
                              child: AnimatedOpacity(
                                opacity: selected ? 1 : 0,
                                duration: AppDurations.short4,
                                child: const SettingsCheckBadge(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

/// Neutral-chrome "Lyrics text" customization panel (Font, Weight, Italic,
/// Size, Line spacing, Alignment, Case, and Reset to style defaults).
/// "Auto" values defer to the active style's [LyricsTextSpec].
class LyricsTextPanelTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  final bool compact;
  const LyricsTextPanelTile({super.key, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    final double fontScale = settings.lyricsFontScale.isNaN
        ? 1.0
        : settings.lyricsFontScale.clamp(0.8, 1.3);
    final double lineSpacing = settings.lyricsLineSpacing.isNaN
        ? 1.0
        : settings.lyricsLineSpacing.clamp(0.9, 1.5);

    Widget segButton({
      required String label,
      required bool selected,
      required VoidCallback onTap,
    }) => Expanded(
      child: GestureDetector(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: AnimatedContainer(
          duration: AppDurations.short3,
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.ml),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.settingsStyle(
              color: selected ? Colors.white : AppColors.grey80,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );

    Widget sectionHeader(String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s10),
      child: Text(text, style: kSettingsRowSubtitle),
    );

    final fontChoices = <(String?, String)>[
      (null, l10n.lyricsTextStyleDefault),
      for (final f in AppFonts.selectableFamilies) (f, f),
    ];

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: AppSpacing.s24,
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.lyricsTextSection, style: kSettingsRowTitle),
              ),
              Semantics(
                button: true,
                label: l10n.lyricsTextReset,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    AppHaptics.medium();
                    notifier.resetLyricsTextToDefaults();
                  },
                  child: const Icon(
                    LucideIcons.rotateCcw,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),

        // Font 3-column grid
        sectionHeader(l10n.lyricsTextFont),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: fontChoices.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.55,
          ),
          itemBuilder: (context, i) {
            final (family, label) = fontChoices[i];
            final selected = settings.customFontFamilyLyrics == family;
            return GestureDetector(
              onTap: () {
                AppHaptics.selection();
                notifier.updateCustomFontFamilyLyrics(family);
              },
              child: AnimatedContainer(
                duration: AppDurations.short3,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s6,
                  vertical: AppSpacing.s6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.grey26,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.2)
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      family == null ? '✦' : 'Aa',
                      style: family == null
                          ? AppFonts.settingsStyle(
                              color: selected ? Colors.white : AppColors.grey80,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            )
                          : AppFonts.familyStyle(
                              family,
                              color: selected ? Colors.white : AppColors.grey80,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppFonts.settingsStyle(
                        color: selected ? Colors.white : AppColors.grey80,
                        fontSize: 10,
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
        const SizedBox(height: AppSpacing.s16),

        // Weight 5-way segmented control
        sectionHeader(l10n.lyricsTextWeight),
        Container(
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            color: AppColors.grey26,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              segButton(
                label: l10n.lyricsTextAuto,
                selected: settings.lyricsWeightOverride == 0,
                onTap: () => notifier.updateLyricsWeightOverride(0),
              ),
              segButton(
                label: l10n.lyricsTextWeightLight,
                selected: settings.lyricsWeightOverride == 300,
                onTap: () => notifier.updateLyricsWeightOverride(300),
              ),
              segButton(
                label: l10n.lyricsTextWeightMed,
                selected: settings.lyricsWeightOverride == 500,
                onTap: () => notifier.updateLyricsWeightOverride(500),
              ),
              segButton(
                label: l10n.lyricsTextWeightBold,
                selected: settings.lyricsWeightOverride == 700,
                onTap: () => notifier.updateLyricsWeightOverride(700),
              ),
              segButton(
                label: l10n.lyricsTextWeightHeavy,
                selected: settings.lyricsWeightOverride == 800,
                onTap: () => notifier.updateLyricsWeightOverride(800),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s12),

        // Italic switch
        SettingsSwitchTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.lyricsTextItalic, style: _tileTitleStyle()),
          value: settings.lyricsItalic,
          onChanged: (v) => notifier.updateLyricsItalic(v),
        ),
        const SizedBox(height: AppSpacing.s6),

        const SizedBox(height: AppSpacing.s4),
        Text(l10n.lyricsTextSize, style: kSettingsRowTitle),
        const SizedBox(height: AppSpacing.s12),
        SettingsSlider(
          value: fontScale,
          min: 0.8,
          max: 1.3,
          divisions: 10,
          valueText: '${(fontScale * 100).round()}%',
          onChanged: (v) => notifier.updateLyricsFontScale(v),
        ),
        const SizedBox(height: AppSpacing.s18),
        Text(l10n.lyricsTextLineSpacing, style: kSettingsRowTitle),
        const SizedBox(height: AppSpacing.s12),
        SettingsSlider(
          value: lineSpacing,
          min: 0.9,
          max: 1.5,
          divisions: 12,
          valueText: '${lineSpacing.toStringAsFixed(2)}×',
          onChanged: (v) => notifier.updateLyricsLineSpacing(v),
        ),
        const SizedBox(height: AppSpacing.s18),

        // Alignment 4-way
        sectionHeader(l10n.lyricsTextAlignment),
        Container(
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            color: AppColors.grey26,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              segButton(
                label: l10n.lyricsTextAuto,
                selected: settings.lyricsAlignment == 'auto',
                onTap: () => notifier.updateLyricsAlignment('auto'),
              ),
              segButton(
                label: l10n.lyricsTextAlignLeft,
                selected: settings.lyricsAlignment == 'left',
                onTap: () => notifier.updateLyricsAlignment('left'),
              ),
              segButton(
                label: l10n.lyricsTextAlignCenter,
                selected: settings.lyricsAlignment == 'center',
                onTap: () => notifier.updateLyricsAlignment('center'),
              ),
              segButton(
                label: l10n.lyricsTextAlignRight,
                selected: settings.lyricsAlignment == 'right',
                onTap: () => notifier.updateLyricsAlignment('right'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s14),

        // Case 3-way
        sectionHeader(l10n.lyricsTextCase),
        Container(
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            color: AppColors.grey26,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Row(
            children: [
              segButton(
                label: 'Aa',
                selected: settings.lyricsTextCase == 'auto',
                onTap: () => notifier.updateLyricsTextCase('auto'),
              ),
              segButton(
                label: 'AA',
                selected: settings.lyricsTextCase == 'upper',
                onTap: () => notifier.updateLyricsTextCase('upper'),
              ),
              segButton(
                label: 'aa',
                selected: settings.lyricsTextCase == 'lower',
                onTap: () => notifier.updateLyricsTextCase('lower'),
              ),
            ],
          ),
        ),
      ],
    );
    return compact
        ? content
        : SettingsCardBox(
            padding: const EdgeInsets.all(AppSpacing.s20),
            child: content,
          );
  }
}

part of 'theme_settings_tiles.dart';

class UseNewFontTile extends ConsumerWidget {
  const UseNewFontTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.type),
      title: Text(l10n.useCustomFont, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.useCustomFontDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.useNewFont,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateUseNewFont(value);
      },
    );
  }
}

class FontFamilySelectionTile extends ConsumerWidget {
  const FontFamilySelectionTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return _FontFamilyTile(
      title: l10n.selectFontFamily,
      subtitle: l10n.activeFont(settings.customFontFamily),
      family: settings.customFontFamily,
      onChanged: (value) =>
          ref.read(settingsProvider.notifier).updateCustomFontFamily(value),
    );
  }
}

class FontWeightSelectionTile extends ConsumerWidget {
  const FontWeightSelectionTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return _FontWeightTile(
      title: l10n.fontWeightAdjustment,
      weights: const [100, 200, 300, 400, 500, 600, 700, 800, 900],
      baseWeight: 400,
      delta: settings.customFontWeightDelta,
      accentColor: Colors.white,
      onDelta: (value) => ref
          .read(settingsProvider.notifier)
          .updateCustomFontWeightDelta(value),
    );
  }
}

/// Letter spacing for all app text, -10% to +10% of the font size.
class LetterSpacingTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  const LetterSpacingTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final value = ref.watch(
      settingsProvider.select((s) => s.letterSpacingPercent),
    );
    return SettingsSliderTile(
      icon: LucideIcons.letterText,
      title: l10n.letterSpacing,
      subtitle: l10n.letterSpacingDesc,
      value: value.isNaN ? AppDefaults.letterSpacingPercent : value,
      min: -10,
      max: 10,
      divisions: 20,
      suffix: '%',
      onChanged: (v) => ref
          .read(settingsProvider.notifier)
          .updateLetterSpacingPercent(v.roundToDouble()),
    );
  }
}

/// A font-family picker row: a dropdown of [AppFonts.selectableFamilies]
/// showing [family], or Stack Sans Text when that is not one of them.
class _FontFamilyTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? family;
  final ValueChanged<String> onChanged;

  const _FontFamilyTile({
    required this.title,
    required this.subtitle,
    required this.family,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ImportedFonts.families,
      builder: (context, _, _) => ListTile(
        title: Text(title, style: _tileTitleStyle()),
        subtitle: Text(subtitle, style: _tileSubtitleStyle()),
        trailing: SettingsDropdown<String>(
          value: AppFonts.resolve(family),
          dropdownColor: AppColors.grey1A,
          underline: const SizedBox(),
          items: AppFonts.selectableFamilies.map((font) {
            return DropdownMenuItem<String>(
              value: font,
              child: Text(
                font,
                style: AppFonts.settingsStyle(color: Colors.white),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}

/// Adds .ttf/.otf files to the font pickers, and lists them for removal.
class ImportFontTile extends ConsumerWidget {
  const ImportFontTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          leading: const Icon(LucideIcons.filePlus),
          title: Text(l10n.importFont, style: _tileTitleStyle()),
          subtitle: Text(l10n.importFontDesc, style: _tileSubtitleStyle()),
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            if (!await ImportedFonts.pick()) {
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.importFontFailed)),
              );
            }
          },
        ),
        ValueListenableBuilder(
          valueListenable: ImportedFonts.families,
          builder: (context, families, _) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Wrap(
              spacing: AppSpacing.s8,
              children: [
                for (final family in families)
                  InputChip(
                    label: Text(family),
                    onDeleted: () async {
                      final notifier = ref.read(settingsProvider.notifier);
                      final settings = ref.read(settingsProvider);
                      await ImportedFonts.remove(family);
                      if (settings.customFontFamily == family) {
                        await notifier.updateCustomFontFamily(
                          AppFonts.activeFontFamily,
                        );
                      }
                      if (settings.customFontFamilyLyrics == family) {
                        await notifier.updateCustomFontFamilyLyrics(null);
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A font-weight picker: a row of [weights] chips, each drawn in its own
/// weight. The stored value is a [delta] in steps of 100 from [baseWeight].
class _FontWeightTile extends StatelessWidget {
  final String title;
  final List<int> weights;
  final int baseWeight;
  final int delta;
  final Color accentColor;
  final ValueChanged<int> onDelta;

  const _FontWeightTile({
    required this.title,
    required this.weights,
    required this.baseWeight,
    required this.delta,
    required this.accentColor,
    required this.onDelta,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedWeight = baseWeight + (delta * 100);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Text(title, style: _tileTitleStyle()),
          subtitle: Text(
            '${l10n.currentWeight}: $selectedWeight',
            style: _tileSubtitleStyle(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          child: SizedBox(
            height: 42,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const LooperScrollPhysics(),
              itemCount: weights.length,
              itemBuilder: (context, index) {
                final w = weights[index];
                final isSelected = w == selectedWeight;
                return GestureDetector(
                  onTap: () {
                    AppHaptics.light();
                    onDelta((w - baseWeight) ~/ 100);
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: AppSpacing.s8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accentColor
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : Colors.white.withValues(alpha: 0.08),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '$w',
                      style: AppFonts.settingsStyle(
                        color: isSelected
                            ? (ThemeData.estimateBrightnessForColor(
                                        accentColor,
                                      ) ==
                                      Brightness.dark
                                  ? Colors.white
                                  : Colors.black)
                            : Colors.white70,
                        // w100 is FontWeight.values[0].
                        fontWeight: FontWeight.values[(w ~/ 100) - 1],
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

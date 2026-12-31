import 'package:looper_player/core/motion/tab_jelly.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/ui/android/player/expanded/cover_bend.dart';
import 'package:looper_player/ui/android/shell/music_bar/fluid_player_motion.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart'
    show
        SettingsSwitchTile,
        SettingsStandaloneCard,
        SettingsDropdown,
        kSettingsSubCard,
        settingsDesc;
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/android/player/equalizer/android_equalizer_screen.dart';
import 'package:looper_player/core/utils/ui_utils.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

class LanguageTile extends ConsumerWidget {
  const LanguageTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.language, style: _tileTitleStyle()),
      trailing: SettingsDropdown<String>(
        value: settings.language,
        dropdownColor: AppColors.grey1A,
        underline: const SizedBox(),
        items: [
          DropdownMenuItem(
            value: '',
            child: Text(
              l10n.systemDefault,
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'en',
            child: Text(
              'English',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'es',
            child: Text(
              'Español',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'fr',
            child: Text(
              'Français',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'de',
            child: Text(
              'Deutsch',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'pt',
            child: Text(
              'Português',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'ru',
            child: Text(
              'Русский',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'it',
            child: Text(
              'Italiano',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'zh',
            child: Text(
              '中文',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'ja',
            child: Text(
              '日本語',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'ko',
            child: Text(
              '한국어',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'ar',
            child: Text(
              'العربية',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'tr',
            child: Text(
              'Türkçe',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'nl',
            child: Text(
              'Nederlands',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
          DropdownMenuItem(
            value: 'hi',
            child: Text(
              'हिन्दी',
              style: AppFonts.settingsStyle(color: Colors.white),
            ),
          ),
        ],
        onChanged: (lang) {
          if (lang != null) {
            ref.read(settingsProvider.notifier).updateLanguage(lang);
          }
        },
      ),
    );
  }
}

class FluidPlayerTile extends ConsumerWidget {
  const FluidPlayerTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.move),
      title: Text(l10n.fluidPlayer, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.fluidPlayerDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.enableSlideGesture,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateEnableSlideGesture(value);
      },
    );
  }
}

/// Haptics on/off and strength in one card (Figma "Frame 908").
class HapticFeedbackTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  const HapticFeedbackTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final on = !settings.disableHaptics;

    Future<void> toggle() async {
      await ref.read(settingsProvider.notifier).updateHapticsEnabled(!on);
      // Plays only when switching on, as a sample of what's back.
      AppHaptics.medium();
    }

    return Material(
      color: kSettingsSubCard,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            toggled: on,
            label: l10n.hapticFeedback,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              onTap: toggle,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s20,
                  AppSpacing.s22,
                  AppSpacing.s18,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.hapticFeedback,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.settingsStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    _CardSwitch(on: on),
                  ],
                ),
              ),
            ),
          ),
          // Strength, only while haptics are on.
          AnimatedSize(
            duration: AppDurations.short4,
            curve: AppCurves.standard,
            alignment: Alignment.topCenter,
            child: on
                ? _HapticStrengthBar(value: settings.hapticStrength.clamp(0, 2))
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// 46x28 pill switch: white 50% track and a white knob when on.
class _CardSwitch extends StatelessWidget {
  const _CardSwitch({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 200);
    return AnimatedContainer(
      duration: duration,
      curve: AppCurves.standard,
      width: 46,
      height: 28,
      padding: const EdgeInsets.all(AppSpacing.s5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: on ? 0.5 : 0.1),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: AnimatedAlign(
        duration: duration,
        curve: AppCurves.standard,
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: AnimatedContainer(
          duration: duration,
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: on ? 1 : 0.5),
          ),
        ),
      ),
    );
  }
}

/// A thick bar filled to the strength (tap or drag to set it), with
/// Low / Medium / High under it.
class _HapticStrengthBar extends ConsumerWidget {
  const _HapticStrengthBar({required this.value});

  final int value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [
      l10n.hapticStrengthLow,
      l10n.hapticStrengthMedium,
      l10n.hapticStrengthHigh,
    ];

    Future<void> set(double dx, double width) async {
      final int next = (dx / width * 2).round().clamp(0, 2);
      if (next == value) return;
      await ref.read(settingsProvider.notifier).updateHapticStrength(next);
      // A sample at the new strength.
      AppHaptics.medium();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 1,
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          color: Colors.white.withValues(alpha: 0.02),
        ),
        Semantics(
          slider: true,
          label: l10n.hapticStrength,
          value: labels[value],
          increasedValue: value < 2 ? labels[value + 1] : null,
          decreasedValue: value > 0 ? labels[value - 1] : null,
          onIncrease: value < 2
              ? () => ref
                    .read(settingsProvider.notifier)
                    .updateHapticStrength(value + 1)
              : null,
          onDecrease: value > 0
              ? () => ref
                    .read(settingsProvider.notifier)
                    .updateHapticStrength(value - 1)
              : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              0,
              AppSpacing.s19,
              AppSpacing.s18,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                final double w = box.maxWidth;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => set(d.localPosition.dx, w),
                  onHorizontalDragUpdate: (d) => set(d.localPosition.dx, w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.s23),
                      Stack(
                        children: [
                          Container(
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          ),
                          AnimatedContainer(
                            duration: AppDurations.short4,
                            curve: AppCurves.standard,
                            height: 5,
                            // Low still shows a dot.
                            width: math.max(5, w * value / 2),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (final label in labels)
                            Text(
                              label,
                              style: AppFonts.settingsStyle(
                                color: Colors.white.withValues(alpha: 0.2),
                                fontSize: 15,
                              ),
                            ),
                        ],
                      ),
                    ],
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

class StopServiceTile extends ConsumerWidget {
  const StopServiceTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.power),
      title: Text(l10n.stopServiceOnAppDismissal, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.stopServiceOnAppDismissalDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.stopOnTaskRemoved,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateStopOnTaskRemoved(value);
      },
    );
  }
}

class InternetModeTile extends ConsumerWidget {
  const InternetModeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.globe),
      title: Text(l10n.internetMode, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.enableNetworkLyricsArt, style: _tileSubtitleStyle()),
      ),
      value: settings.enableInternet,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateEnableInternet(value);
      },
    );
  }
}

class DownloadMissingArtworkTile extends ConsumerWidget {
  const DownloadMissingArtworkTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.image),
      title: Text(l10n.downloadMissingArtwork, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.downloadMissingArtworkDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.downloadArtwork,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateDownloadArtwork(value);
      },
    );
  }
}

class EqualizerTile extends ConsumerWidget {
  const EqualizerTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.equalizer, style: _tileTitleStyle()),
      // Value on the right in grey, as the design's "Apple Music ▾".
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            settings.equalizerEnabled ? l10n.on : l10n.off,
            style: AppFonts.settingsStyle(
              color: AppColors.grey80,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          const Icon(LucideIcons.chevronRight, color: Colors.white, size: 20),
        ],
      ),
      onTap: () {
        // The same full page the song menu opens, over the navbar.
        Navigator.of(
          context,
          rootNavigator: true,
        ).push(riseRoute(const AndroidEqualizerScreen()));
      },
    );
  }
}

TextStyle _tileTitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white, fontWeight: FontWeight.w500);

TextStyle _tileSubtitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white54, fontSize: 12);

class PlayerSlideUpTile extends StatelessWidget {
  const PlayerSlideUpTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<bool>(
      valueListenable: playerSlideUp,
      builder: (context, on, _) => SettingsSwitchTile(
        secondary: const Icon(LucideIcons.arrowUp),
        title: Text(l10n.playerSlideUp, style: _tileTitleStyle()),
        subtitle: settingsDesc(
          context,
          Text(l10n.playerSlideUpDesc, style: _tileSubtitleStyle()),
        ),
        value: on,
        onChanged: setPlayerSlideUp,
      ),
    );
  }
}

class CoverBendTile extends StatelessWidget {
  const CoverBendTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<bool>(
      valueListenable: coverBend,
      builder: (context, on, _) => SettingsSwitchTile(
        secondary: const Icon(LucideIcons.wind),
        title: Text(l10n.coverBend, style: _tileTitleStyle()),
        subtitle: settingsDesc(
          context,
          Text(l10n.coverBendDesc, style: _tileSubtitleStyle()),
        ),
        value: on,
        onChanged: setCoverBend,
      ),
    );
  }
}

class JellyPlayerTile extends StatelessWidget {
  const JellyPlayerTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<bool>(
      valueListenable: jellyPlayer,
      builder: (context, on, _) => SettingsSwitchTile(
        secondary: const Icon(LucideIcons.move),
        title: Text(l10n.jellyPlayer, style: _tileTitleStyle()),
        subtitle: settingsDesc(
          context,
          Text(l10n.jellyPlayerDesc, style: _tileSubtitleStyle()),
        ),
        value: on,
        onChanged: setJellyPlayer,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/playback/data/crossmix/crossmix_settings.dart';
import 'package:looper_player/features/playback/domain/crossmix_models.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import '../settings_widgets.dart';

class FadePlayPauseStopTile extends ConsumerWidget {
  const FadePlayPauseStopTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.music),
      title: Text(l10n.fadePlayPauseStop, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.fadePlayPauseStopDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.fadePlayPauseStop,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateFadePlayPauseStop(value);
      },
    );
  }
}

class FadeDurationSlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const FadeDurationSlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSliderTile(
      icon: LucideIcons.sliders,
      title: l10n.fadeDuration,
      subtitle: l10n.fadeDurationDesc,
      value: settings.playPauseStopFadeLength.toDouble(),
      min: 10,
      max: 1000,
      divisions: 99,
      suffix: 'ms',
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updatePlayPauseStopFadeLength(value.round());
      },
    );
  }
}

class FadeOutOnPauseTile extends ConsumerWidget {
  const FadeOutOnPauseTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.pause),
      title: Text(l10n.fadeOutOnPause, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.fadeOutOnPauseDesc, style: _tileSubtitleStyle()),
      ),
      value: crossmix.fadeOutOnPause,
      onChanged: (value) {
        ref.read(crossmixSettingsProvider.notifier).setFadeOutOnPause(value);
      },
    );
  }
}

class FadeInOnResumeTile extends ConsumerWidget {
  const FadeInOnResumeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.play),
      title: Text(l10n.fadeInOnResume, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.fadeInOnResumeDesc, style: _tileSubtitleStyle()),
      ),
      value: crossmix.fadeInOnResume,
      onChanged: (value) {
        ref.read(crossmixSettingsProvider.notifier).setFadeInOnResume(value);
      },
    );
  }
}

class FadeOnSeekTile extends ConsumerWidget {
  const FadeOnSeekTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.fastForward),
      title: Text(l10n.fadeOnSeek, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.fadeOnSeekDesc, style: _tileSubtitleStyle()),
      ),
      value: crossmix.fadeOnSeek,
      onChanged: (value) {
        ref.read(crossmixSettingsProvider.notifier).setFadeOnSeek(value);
      },
    );
  }
}

class FadeOnSeekDurationSlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const FadeOnSeekDurationSlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSliderTile(
      icon: LucideIcons.sliders,
      title: l10n.fadeOnSeekDuration,
      subtitle: l10n.fadeOnSeekDurationDesc,
      value: crossmix.fadeOnSeekMs.toDouble(),
      min: 20,
      max: 1000,
      divisions: 98,
      suffix: 'ms',
      onChanged: (value) {
        ref
            .read(crossmixSettingsProvider.notifier)
            .setFadeOnSeekMs(value.round());
      },
    );
  }
}

class CrossfadeTile extends ConsumerWidget {
  const CrossfadeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.gitCompare),
      title: Text(l10n.audioCrossfade, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.audioCrossfadeDesc, style: _tileSubtitleStyle()),
      ),
      value: crossmix.crossfadeEnabled,
      onChanged: (value) {
        ref.read(crossmixSettingsProvider.notifier).setCrossfadeEnabled(value);
      },
    );
  }
}

class CrossfadeDurationSlider extends ConsumerWidget
    implements SettingsStandaloneCard {
  const CrossfadeDurationSlider({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSliderTile(
      icon: LucideIcons.sliders,
      title: l10n.crossfadeDuration,
      subtitle: l10n.crossfadeDurationDesc,
      value: crossmix.durationSeconds,
      min: 1.0,
      max: 12.0,
      divisions: 11,
      suffix: 's',
      onChanged: (value) {
        ref.read(crossmixSettingsProvider.notifier).setDurationSeconds(value);
      },
    );
  }
}

class TrueOverlapTile extends ConsumerWidget {
  const TrueOverlapTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.blend),
      title: Text(l10n.trueOverlap, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.trueOverlapDesc, style: _tileSubtitleStyle()),
      ),
      value: crossmix.trueOverlap,
      onChanged: (value) {
        ref.read(crossmixSettingsProvider.notifier).setTrueOverlap(value);
      },
    );
  }
}

class SmartTransitionsTile extends ConsumerWidget {
  const SmartTransitionsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.sparkles),
      title: Text(l10n.smartTransitions, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.smartTransitionsDesc, style: _tileSubtitleStyle()),
      ),
      value: crossmix.smartTransitions,
      onChanged: (value) {
        ref.read(crossmixSettingsProvider.notifier).setSmartTransitions(value);
      },
    );
  }
}

class BeatMixingTile extends ConsumerWidget {
  const BeatMixingTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.disc),
      title: Text(l10n.beatMixing, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.beatMixingDesc, style: _tileSubtitleStyle()),
      ),
      value: crossmix.beatMixing,
      onChanged: (value) {
        ref.read(crossmixSettingsProvider.notifier).setBeatMixing(value);
      },
    );
  }
}

class CrossfadeCurveTile extends ConsumerWidget {
  const CrossfadeCurveTile({super.key});

  static String _labelFor(CrossfadeCurve curve, AppLocalizations l10n) =>
      switch (curve) {
        CrossfadeCurve.equalPower => l10n.crossfadeCurveEqualPower,
        CrossfadeCurve.subtleHold => l10n.crossfadeCurveSubtleHold,
        CrossfadeCurve.gentleEase => l10n.crossfadeCurveGentleEase,
        CrossfadeCurve.smoothSCurve => l10n.crossfadeCurveSmoothSCurve,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(LucideIcons.activity, color: Colors.white),
      title: Text(l10n.crossfadeType, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.crossfadeTypeDesc, style: _tileSubtitleStyle()),
      ),
      trailing: SettingsDropdown<CrossfadeCurve>(
        value: crossmix.activeCurve,
        items: [
          for (final c in CrossfadeCurve.values)
            DropdownMenuItem(value: c, child: Text(_labelFor(c, l10n))),
        ],
        onChanged: (value) {
          if (value != null) {
            ref.read(crossmixSettingsProvider.notifier).setCurve(value);
          }
        },
      ),
    );
  }
}

class ManageAudioFocusTile extends ConsumerWidget {
  const ManageAudioFocusTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.phoneCall),
      title: Text(l10n.manageAudioFocusTitle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.manageAudioFocusDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.audioFocus,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateAudioFocus(value);
      },
    );
  }
}

class ResumeAfterCallTile extends ConsumerWidget {
  const ResumeAfterCallTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.phoneCall),
      title: Text(l10n.resumeAfterCallTitle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.resumeAfterCallDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.resumeAfterCall,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateResumeAfterCall(value);
      },
    );
  }
}

class ResumeOnStartTile extends ConsumerWidget {
  const ResumeOnStartTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    // Nothing to resume unless the queue is remembered.
    final enabled = settings.persistQueue;
    return Opacity(
      opacity: enabled ? 1.0 : 0.4,
      child: SettingsSwitchTile(
        secondary: const Icon(LucideIcons.power),
        title: Text(l10n.resumeOnStartTitle, style: _tileTitleStyle()),
        subtitle: settingsDesc(
          context,
          Text(l10n.resumeOnStartDesc, style: _tileSubtitleStyle()),
        ),
        value: settings.resumeOnStart,
        onChanged: enabled
            ? (value) {
                ref.read(settingsProvider.notifier).updateResumeOnStart(value);
              }
            : null,
      ),
    );
  }
}

class PersistQueueTile extends ConsumerWidget {
  const PersistQueueTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.save),
      title: Text(l10n.persistQueueTitle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.persistQueueDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.persistQueue,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updatePersistQueue(value);
      },
    );
  }
}

class SearchPlaysOnlySongTile extends ConsumerWidget {
  const SearchPlaysOnlySongTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final value = ref.watch(
      settingsProvider.select((s) => s.searchPlaysOnlySong),
    );
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.search),
      title: Text(l10n.searchPlaysOnlySongTitle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.searchPlaysOnlySongDesc, style: _tileSubtitleStyle()),
      ),
      value: value,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateSearchPlaysOnlySong(value);
      },
    );
  }
}

class KeepSongProgressTile extends ConsumerWidget {
  const KeepSongProgressTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.history),
      title: Text(l10n.keepSongProgressTitle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.keepSongProgressDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.keepSongProgress,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateKeepSongProgress(value);
      },
    );
  }
}

class ShuffleTile extends ConsumerWidget {
  const ShuffleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    // The "never restarts the song" note is part of the description now,
    // shown with the others by the header's "i".
    return SettingsSwitchTile(
      title: Text(l10n.shuffleTitle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(
          '${settings.shuffle ? l10n.shuffleEnabledDesc : l10n.shuffleDisabledDesc}'
          '\n${l10n.shuffleSwitchingDesc}',
          style: _tileSubtitleStyle(),
        ),
      ),
      value: settings.shuffle,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateShuffle(value);
      },
    );
  }
}

class ResumeOnBluetoothConnectTile extends ConsumerWidget {
  const ResumeOnBluetoothConnectTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.bluetooth),
      title: Text(l10n.resumeOnBluetoothConnectTitle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.resumeOnBluetoothConnectDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.resumeOnBluetoothConnect,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updateResumeOnBluetoothConnect(value);
      },
    );
  }
}

TextStyle _tileTitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white, fontWeight: FontWeight.w500);

TextStyle _tileSubtitleStyle() =>
    AppFonts.settingsStyle(color: Colors.white54, fontSize: 12);

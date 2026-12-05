import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/playback/data/crossmix/crossmix_settings.dart';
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

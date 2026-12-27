import 'package:looper_player/core/theme/app_fonts.dart';
import 'dart:ui' as ui;

import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/playback/data/song_shape.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/domain/progress_bar_style.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/player/premium_progress_bar.dart';
import 'package:looper_player/ui/widgets/player/styled_seek_track.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'style_sheet_controls.dart';

void showProgressBarStyleSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (context) => const _ProgressBarStyleSheet(),
  );
}

enum _PickerTab { songDrawn, motion, classic, all }

IconData _designIcon(ProgressBarDesign design) => switch (design) {
  ProgressBarDesign.classic => LucideIcons.waves,
  ProgressBarDesign.waveform => LucideIcons.audioWaveform,
  ProgressBarDesign.rhythmWave => LucideIcons.activity,
  ProgressBarDesign.scallop => LucideIcons.spline,
  ProgressBarDesign.morse => LucideIcons.gripHorizontal,
  ProgressBarDesign.stretchPill => LucideIcons.minus,
  ProgressBarDesign.bowedString => LucideIcons.gitCommitHorizontal,
  ProgressBarDesign.marble => LucideIcons.circleDot,
  ProgressBarDesign.constellation => LucideIcons.sparkles,
  ProgressBarDesign.tide => LucideIcons.droplets,
  ProgressBarDesign.chapters => LucideIcons.galleryHorizontal,
  ProgressBarDesign.skyline => LucideIcons.building2,
  ProgressBarDesign.zip => LucideIcons.chevronsLeftRight,
  ProgressBarDesign.slinky => LucideIcons.rotate3d,
  ProgressBarDesign.meadow => LucideIcons.sprout,
};

String _designLabel(AppLocalizations l10n, ProgressBarDesign design) =>
    switch (design) {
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

String _designDesc(AppLocalizations l10n, ProgressBarDesign design) =>
    switch (design) {
      ProgressBarDesign.marble => l10n.progressDescMarble,
      ProgressBarDesign.constellation => l10n.progressDescConstellation,
      ProgressBarDesign.tide => l10n.progressDescTide,
      ProgressBarDesign.chapters => l10n.progressDescChapters,
      ProgressBarDesign.skyline => l10n.progressDescSkyline,
      ProgressBarDesign.zip => l10n.progressDescZip,
      ProgressBarDesign.slinky => l10n.progressDescSlinky,
      ProgressBarDesign.meadow => l10n.progressDescMeadow,
      ProgressBarDesign.waveform => l10n.progressDescWaveform,
      ProgressBarDesign.rhythmWave => l10n.progressDescRhythmWave,
      ProgressBarDesign.scallop => l10n.progressDescScallop,
      ProgressBarDesign.morse => l10n.progressDescMorse,
      ProgressBarDesign.stretchPill => l10n.progressDescStretchPill,
      ProgressBarDesign.bowedString => l10n.progressDescBowedString,
      ProgressBarDesign.classic => l10n.progressDescClassic,
    };

/// Song-drawn first (matches the preview order), then Motion, then Classic.
const List<ProgressBarDesign> _orderedDesigns = [
  ProgressBarDesign.marble,
  ProgressBarDesign.constellation,
  ProgressBarDesign.tide,
  ProgressBarDesign.chapters,
  ProgressBarDesign.skyline,
  ProgressBarDesign.zip,
  ProgressBarDesign.slinky,
  ProgressBarDesign.meadow,
  ProgressBarDesign.waveform,
  ProgressBarDesign.rhythmWave,
  ProgressBarDesign.scallop,
  ProgressBarDesign.morse,
  ProgressBarDesign.stretchPill,
  ProgressBarDesign.bowedString,
  ProgressBarDesign.classic,
];

/// Redesigned progress bar style sheet: stacked living interactive bars
/// (synced to the playing song when one exists), quick FX on/off pill, and a
/// full Tune view exposing all Classic, Motion & Effect controls for every
/// single style.
class _ProgressBarStyleSheet extends ConsumerStatefulWidget {
  const _ProgressBarStyleSheet();

  @override
  ConsumerState<_ProgressBarStyleSheet> createState() =>
      _ProgressBarStyleSheetState();
}

class _ProgressBarStyleSheetState extends ConsumerState<_ProgressBarStyleSheet>
    with SingleTickerProviderStateMixin {
  static const Duration _demoDuration = Duration(minutes: 3, seconds: 24);

  late ProgressBarStyle _draft = ProgressBarStyle.fromSettings(
    ref.read(settingsProvider),
  );
  late _PickerTab _tab = switch (_draft.design.group) {
    ProgressBarGroup.songDrawn => _PickerTab.songDrawn,
    ProgressBarGroup.motion => _PickerTab.motion,
    ProgressBarGroup.classic => _PickerTab.classic,
  };
  bool _tuneOpen = false;
  bool _demoPlaying = true;
  bool _scrubbing = false;
  bool _previewWhite = false;
  late final ValueNotifier<double> _fraction = ValueNotifier(0.36);
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final Duration delta = elapsed - _lastElapsed;
      _lastElapsed = elapsed;
      if (_scrubbing) return;
      final playback = ref.read(playbackProvider);
      if (playback.currentSong != null && playback.duration > Duration.zero) {
        final double next =
            (playback.position.inMilliseconds /
                    playback.duration.inMilliseconds)
                .clamp(0.0, 1.0);
        if ((next - _fraction.value).abs() > 0.001) {
          _fraction.value = next;
        }
        return;
      }
      if (!_demoPlaying) return;
      final double step =
          delta.inMicroseconds / (_demoDuration.inMicroseconds.toDouble());
      final double next = _fraction.value + step;
      _fraction.value = next >= 1 ? 0 : next;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _fraction.dispose();
    super.dispose();
  }

  void _edit(ProgressBarStyle next) => setState(() => _draft = next);

  void _save(ProgressBarStyle next) {
    setState(() => _draft = next);
    ref.read(settingsProvider.notifier).updateProgressBarStyle(next);
  }

  Future<void> _reset() async {
    AppHaptics.medium();
    await ref.read(settingsProvider.notifier).resetProgressBarStyle();
    if (mounted) setState(() => _draft = ProgressBarStyle.defaults);
  }

  void _seekTo(double f) {
    final double clamped = f.clamp(0.0, 1.0);
    _fraction.value = clamped;
  }

  void _commitSeek(double f) {
    final double clamped = f.clamp(0.0, 1.0);
    _fraction.value = clamped;
    final playback = ref.read(playbackProvider);
    if (playback.currentSong != null && playback.duration > Duration.zero) {
      ref.read(playbackProvider.notifier).seek(playback.duration * clamped);
    }
  }

  List<ProgressBarDesign> _visibleDesigns() => switch (_tab) {
    _PickerTab.songDrawn =>
      _orderedDesigns
          .where((d) => d.group == ProgressBarGroup.songDrawn)
          .toList(),
    _PickerTab.motion =>
      _orderedDesigns.where((d) => d.group == ProgressBarGroup.motion).toList(),
    _PickerTab.classic => const [ProgressBarDesign.classic],
    _PickerTab.all => _orderedDesigns,
  };

  static String _dp(double v) => '${v.toStringAsFixed(v < 10 ? 1 : 0)} dp';

  String _groupLabel(AppLocalizations l10n, _PickerTab tab) => switch (tab) {
    _PickerTab.songDrawn => l10n.progressGroupSongDrawn,
    _PickerTab.motion => l10n.progressGroupMotion,
    _PickerTab.classic => l10n.progressGroupClassic,
    _PickerTab.all => l10n.progressGroupAll,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeAccent = Theme.of(context).colorScheme.primary;
    final Color accent = _previewWhite ? Colors.white : themeAccent;
    final String? songPath = ref.watch(
      playbackProvider.select((p) => p.currentSong?.path),
    );
    final scheme = songPath == null ? null : Uri.tryParse(songPath)?.scheme;
    final bool isStream = switch (scheme) {
      'http' || 'https' || 'connect-lan' || 'connect-remote' => true,
      _ => false,
    };
    final shape = songPath != null && canAnalyzeSongPath(songPath)
        ? ref.watch(songShapeProvider(songPath))
        : null;
    final realShape = shape?.value;
    final String? footerNote = songPath == null
        ? l10n.progressNoteIdle
        : isStream
        ? l10n.progressNoteStream
        : realShape != null
        ? l10n.progressNoteParts(realShape.cuts.length + 1)
        : (shape?.isLoading ?? false)
        ? l10n.progressNoteAnalysing
        : null;
    final bool hasRealSong = ref.watch(
      playbackProvider.select((p) => p.currentSong != null),
    );
    final bool realPlaying = ref.watch(
      playbackProvider.select((p) => p.isPlayingHere),
    );
    final bool playing = hasRealSong ? realPlaying : _demoPlaying;
    final Duration activeDuration = hasRealSong
        ? ref.watch(playbackProvider.select((p) => p.duration))
        : _demoDuration;

    final d = _draft;
    final bool hasThumb = d.thumbStyle != ProgressThumbStyle.none;
    final bool isWaveBar =
        d.design == ProgressBarDesign.classic ||
        d.design == ProgressBarDesign.rhythmWave ||
        d.design == ProgressBarDesign.scallop;

    Widget slider({
      required String title,
      String? subtitle,
      required double value,
      required double min,
      required double max,
      required String Function(double) format,
      required ProgressBarStyle Function(double) apply,
      bool enabled = true,
    }) => StyleSliderRow(
      title: title,
      subtitle: subtitle,
      valueLabel: format(value),
      value: value,
      min: min,
      max: max,
      accent: accent,
      enabled: enabled,
      onChanged: (v) => _edit(apply(v)),
      onChangeEnd: (v) => _save(apply(v)),
    );

    return SheetSurface(
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.88,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.s15),
              const SheetDragHandle(),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s12,
                  AppSpacing.s18,
                  AppSpacing.s10,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Icon(
                        _designIcon(d.design),
                        color: accent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.progressBarStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppFonts.activeFontFamily,
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                              letterSpacing: -0.32,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            d.wave
                                ? _designLabel(l10n, d.design)
                                : l10n.flatProgressBar,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppFonts.activeFontFamily,
                              fontWeight: FontWeight.w500,
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // One-tap Reset button
                    IconButton(
                      tooltip: l10n.resetToDefaults,
                      onPressed: d == ProgressBarStyle.defaults ? null : _reset,
                      icon: Icon(
                        LucideIcons.rotateCcw,
                        size: 18,
                        color: d == ProgressBarStyle.defaults
                            ? Colors.white24
                            : Colors.white70,
                      ),
                    ),
                    // Quick FX pill
                    _QuickPill(
                      label: d.effectsOn ? 'FX' : 'FX Off',
                      active: d.effectsOn,
                      accent: accent,
                      dot: true,
                      onTap: () => _save(d.copyWith(effectsOn: !d.effectsOn)),
                    ),
                  ],
                ),
              ),
              // Category tabs + Tune switcher
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s18,
                  0,
                  AppSpacing.s18,
                  AppSpacing.s10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TuneTabs(
                        tabs: _PickerTab.values,
                        selected: _tuneOpen ? null : _tab,
                        label: (t) => _groupLabel(l10n, t),
                        onTap: (t) {
                          AppHaptics.light();
                          setState(() {
                            _tuneOpen = false;
                            _tab = t;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    _QuickPill(
                      label: _tuneOpen
                          ? l10n.progressStyles
                          : l10n.progressTune,
                      icon: _tuneOpen
                          ? LucideIcons.listMusic
                          : LucideIcons.slidersHorizontal,
                      active: _tuneOpen,
                      accent: accent,
                      onTap: () {
                        AppHaptics.light();
                        setState(() => _tuneOpen = !_tuneOpen);
                      },
                    ),
                  ],
                ),
              ),
              // Body: Stacked living bars OR Full Tune panel
              Flexible(
                child: _tuneOpen
                    ? SingleChildScrollView(
                        physics: const LooperScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s18,
                          AppSpacing.s2,
                          AppSpacing.s18,
                          AppSpacing.s24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Live preview card for immediate slider feedback
                            _LivePreviewCard(
                              style: d,
                              accent: accent,
                              fraction: _fraction,
                              duration: activeDuration,
                              playing: playing,
                              hasRealSong: hasRealSong,
                              onToggleDemoPlay: () =>
                                  setState(() => _demoPlaying = !_demoPlaying),
                              onSeek: _seekTo,
                              onSeekEnd: _commitSeek,
                              onScrubChanged: (v) => _scrubbing = v,
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            // Effects master + granular toggles
                            _MenuGroupCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _SectionTag(
                                    l10n.progressEffects,
                                    accent: accent,
                                  ),
                                  StyleSwitchRow(
                                    title: l10n.progressEffectsMaster,
                                    subtitle: l10n.progressEffectsMasterDesc,
                                    value: d.effectsOn,
                                    accent: accent,
                                    onChanged: (v) =>
                                        _save(d.copyWith(effectsOn: v)),
                                  ),
                                  StyleSwitchRow(
                                    title: l10n.progressBeatFx,
                                    subtitle: l10n.progressBeatFxDesc,
                                    value: d.beatFx,
                                    accent: accent,
                                    enabled: d.effectsOn,
                                    onChanged: (v) =>
                                        _save(d.copyWith(beatFx: v)),
                                  ),
                                  StyleSwitchRow(
                                    title: l10n.progressDragFx,
                                    subtitle: l10n.progressDragFxDesc,
                                    value: d.dragFx,
                                    accent: accent,
                                    enabled: d.effectsOn,
                                    onChanged: (v) =>
                                        _save(d.copyWith(dragFx: v)),
                                  ),
                                  StyleSwitchRow(
                                    title: l10n.progressAmbientFx,
                                    subtitle: l10n.progressAmbientFxDesc,
                                    value: d.ambientFx,
                                    accent: accent,
                                    enabled: d.effectsOn,
                                    onChanged: (v) =>
                                        _save(d.copyWith(ambientFx: v)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            // Track & weight (all styles)
                            _MenuGroupCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _SectionTag(
                                    l10n.progressTrack,
                                    accent: accent,
                                  ),
                                  slider(
                                    title: l10n.progressTrackOpacity,
                                    value: d.inactiveOpacity,
                                    min: ProgressBarStyle.minInactiveOpacity,
                                    max: ProgressBarStyle.maxInactiveOpacity,
                                    format: (v) => '${(v * 100).round()}%',
                                    apply: (v) =>
                                        d.copyWith(inactiveOpacity: v),
                                  ),
                                  slider(
                                    title: l10n.progressBarThickness,
                                    value: d.thickness,
                                    min: ProgressBarStyle.minThickness,
                                    max: ProgressBarStyle.maxThickness,
                                    format: _dp,
                                    apply: (v) => d.copyWith(thickness: v),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            // Wave & motion (all styles)
                            _MenuGroupCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _SectionTag(
                                    l10n.progressWave,
                                    accent: accent,
                                  ),
                                  if (isWaveBar)
                                    StyleSwitchRow(
                                      title: l10n.progressWaveStyle,
                                      subtitle: l10n.progressWaveDesc,
                                      value: d.wave,
                                      accent: accent,
                                      onChanged: (v) =>
                                          _save(d.copyWith(wave: v)),
                                    ),
                                  slider(
                                    title: l10n.progressWaveHeight,
                                    value: d.waveHeight,
                                    min: ProgressBarStyle.minWaveHeight,
                                    max: ProgressBarStyle.maxWaveHeight,
                                    format: _dp,
                                    enabled: d.effectsOn,
                                    apply: (v) => d.copyWith(waveHeight: v),
                                  ),
                                  slider(
                                    title: l10n.progressWaveLength,
                                    subtitle: l10n.progressWaveLengthDesc,
                                    value: d.waveLength,
                                    min: ProgressBarStyle.minWaveLength,
                                    max: ProgressBarStyle.maxWaveLength,
                                    format: _dp,
                                    enabled: d.effectsOn,
                                    apply: (v) => d.copyWith(waveLength: v),
                                  ),
                                  slider(
                                    title: l10n.progressWaveSpeed,
                                    value: d.waveSpeed,
                                    min: ProgressBarStyle.minWaveSpeed,
                                    max: ProgressBarStyle.maxWaveSpeed,
                                    enabled: d.effectsOn,
                                    format: (v) =>
                                        '${(v / ProgressBarStyle.defaultWaveSpeed).toStringAsFixed(1)}x',
                                    apply: (v) => d.copyWith(waveSpeed: v),
                                  ),
                                  StyleSwitchRow(
                                    title: l10n.progressWaveFromStart,
                                    subtitle: l10n.progressWaveFromStartDesc,
                                    value: d.waveFromStart,
                                    accent: accent,
                                    enabled: d.effectsOn,
                                    onChanged: (v) =>
                                        _save(d.copyWith(waveFromStart: v)),
                                  ),
                                  StyleSwitchRow(
                                    title: l10n.progressKeepWavePaused,
                                    subtitle: l10n.progressKeepWavePausedDesc,
                                    value: d.freezeWhenPaused,
                                    accent: accent,
                                    enabled: d.effectsOn,
                                    onChanged: (v) =>
                                        _save(d.copyWith(freezeWhenPaused: v)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            // Thumb / playhead (all styles)
                            _MenuGroupCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _SectionTag(
                                    l10n.progressThumb,
                                    accent: accent,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.s4,
                                    ),
                                    child:
                                        StyleSegmentedChoice<
                                          ProgressThumbStyle
                                        >(
                                          values: const [
                                            ProgressThumbStyle.native,
                                            ProgressThumbStyle.pill,
                                            ProgressThumbStyle.round,
                                            ProgressThumbStyle.none,
                                          ],
                                          selected: d.thumbStyle,
                                          accent: accent,
                                          label: (t) => switch (t) {
                                            ProgressThumbStyle.native =>
                                              l10n.progressThumbNative,
                                            ProgressThumbStyle.pill =>
                                              l10n.progressThumbPill,
                                            ProgressThumbStyle.round =>
                                              l10n.progressThumbRound,
                                            ProgressThumbStyle.none =>
                                              l10n.none,
                                          },
                                          onSelected: (t) =>
                                              _save(d.copyWith(thumbStyle: t)),
                                        ),
                                  ),
                                  if (d.thumbStyle == ProgressThumbStyle.pill)
                                    slider(
                                      title: l10n.progressThumbWidth,
                                      value: d.thumbWidth,
                                      min: ProgressBarStyle.minThumbWidth,
                                      max: ProgressBarStyle.maxThumbWidth,
                                      format: _dp,
                                      apply: (v) => d.copyWith(thumbWidth: v),
                                    ),
                                  slider(
                                    title:
                                        d.thumbStyle == ProgressThumbStyle.round
                                        ? l10n.progressThumbSize
                                        : l10n.progressThumbHeight,
                                    value: d.thumbHeight,
                                    min: ProgressBarStyle.minThumbHeight,
                                    max: ProgressBarStyle.maxThumbHeight,
                                    format: _dp,
                                    apply: (v) => d.copyWith(thumbHeight: v),
                                    enabled: hasThumb,
                                  ),
                                  slider(
                                    title: l10n.progressThumbGap,
                                    value: d.thumbGap,
                                    min: ProgressBarStyle.minThumbGap,
                                    max: ProgressBarStyle.maxThumbGap,
                                    format: _dp,
                                    apply: (v) => d.copyWith(thumbGap: v),
                                  ),
                                  StyleSwitchRow(
                                    title: l10n.progressGrowThumb,
                                    value: d.growThumbOnDrag,
                                    accent: accent,
                                    enabled: hasThumb,
                                    onChanged: (v) =>
                                        _save(d.copyWith(growThumbOnDrag: v)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        physics: const LooperScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s18,
                          AppSpacing.s2,
                          AppSpacing.s18,
                          AppSpacing.s24,
                        ),
                        itemCount: _visibleDesigns().length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.s8),
                        itemBuilder: (context, index) {
                          final design = _visibleDesigns()[index];
                          final bool selected = d.wave && d.design == design;
                          final ProgressBarStyle rowStyle = d.copyWith(
                            wave: true,
                            design: design,
                          );
                          return _LivingBarRow(
                            title: _designLabel(l10n, design),
                            description: _designDesc(l10n, design),
                            activeLabel: l10n.progressActive,
                            selected: selected,
                            accent: accent,
                            style: rowStyle,
                            fraction: _fraction,
                            duration: activeDuration,
                            playing: playing,
                            hasRealSong: hasRealSong,
                            onSelect: () {
                              AppHaptics.light();
                              _save(rowStyle);
                            },
                            onScrubStart: (f) {
                              _scrubbing = true;
                              _seekTo(f);
                            },
                            onScrubUpdate: _seekTo,
                            onScrubEnd: () {
                              _scrubbing = false;
                              _commitSeek(_fraction.value);
                            },
                          );
                        },
                      ),
              ),
              // Footer matching the web preview: White/Cover toggle + real song analysis note
              Container(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s18,
                  AppSpacing.s8,
                  AppSpacing.s18,
                  AppSpacing.s12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _QuickPillPair(
                            leftLabel: l10n.progressColorWhite,
                            rightLabel: l10n.progressColorCover,
                            leftActive: _previewWhite,
                            accent: themeAccent,
                            onLeft: () => setState(() => _previewWhite = true),
                            onRight: () =>
                                setState(() => _previewWhite = false),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            songPath == null
                                ? l10n.progressSourcePreview
                                : (isStream
                                      ? l10n.progressSourceStreamed
                                      : l10n.progressSourceSaved),
                            style: TextStyle(
                              fontFamily: AppFonts.activeFontFamily,
                              fontWeight: FontWeight.w600,
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (footerNote != null) ...[
                      const SizedBox(height: AppSpacing.s6),
                      Text(
                        footerNote,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppFonts.activeFontFamily,
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.48),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTag extends StatelessWidget {
  final String text;
  final Color accent;
  const _SectionTag(this.text, {required this.accent});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.s4,
      AppSpacing.s4,
      AppSpacing.s4,
      AppSpacing.s4,
    ),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        fontFamily: AppFonts.activeFontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 10.5,
        letterSpacing: 0.9,
        color: accent.withValues(alpha: 0.9),
      ),
    ),
  );
}

class _QuickPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool active;
  final bool dot;
  final Color accent;
  final VoidCallback onTap;

  const _QuickPill({
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
    this.icon,
    this.dot = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color fg = active ? accent : Colors.white54;
    return Material(
      color: active ? accent.withValues(alpha: 0.14) : AppColors.sheetCard,
      shape: StadiumBorder(
        side: BorderSide(
          color: active
              ? accent.withValues(alpha: 0.42)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dot) ...[
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
                ),
                const SizedBox(width: AppSpacing.s6),
              ] else if (icon != null) ...[
                Icon(icon, size: 13, color: fg),
                const SizedBox(width: AppSpacing.s6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppFonts.activeFontFamily,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TuneTabs extends StatelessWidget {
  final List<_PickerTab> tabs;
  final _PickerTab? selected;
  final String Function(_PickerTab) label;
  final ValueChanged<_PickerTab> onTap;

  const _TuneTabs({
    required this.tabs,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          for (final t in tabs)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(t),
                child: AnimatedContainer(
                  duration: AppDurations.short4,
                  curve: AppCurves.inOut,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: t == selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label(t),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.activeFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                      color: t == selected ? Colors.black : Colors.white60,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LivingBarRow extends StatelessWidget {
  final String title;
  final String description;
  final String activeLabel;
  final bool selected;
  final Color accent;
  final ProgressBarStyle style;
  final ValueNotifier<double> fraction;
  final Duration duration;
  final bool playing;
  final bool hasRealSong;
  final VoidCallback onSelect;
  final ValueChanged<double> onScrubStart;
  final ValueChanged<double> onScrubUpdate;
  final VoidCallback onScrubEnd;

  const _LivingBarRow({
    required this.title,
    required this.description,
    required this.activeLabel,
    required this.selected,
    required this.accent,
    required this.style,
    required this.fraction,
    required this.duration,
    required this.playing,
    required this.hasRealSong,
    required this.onSelect,
    required this.onScrubStart,
    required this.onScrubUpdate,
    required this.onScrubEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accent.withValues(alpha: 0.09) : AppColors.sheetCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        side: BorderSide(
          color: selected
              ? accent.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s14,
            AppSpacing.s10,
            AppSpacing.s14,
            AppSpacing.s6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppFonts.activeFontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                      letterSpacing: -0.25,
                      color: selected ? accent : Colors.white,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.activeFontFamily,
                        fontWeight: FontWeight.w400,
                        fontSize: 11.5,
                        color: Colors.white.withValues(alpha: 0.56),
                      ),
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: AppSpacing.s8),
                    Text(
                      activeLabel,
                      style: TextStyle(
                        fontFamily: AppFonts.activeFontFamily,
                        fontWeight: FontWeight.w700,
                        fontSize: 10.5,
                        color: accent,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              RepaintBoundary(
                child: ValueListenableBuilder<double>(
                  valueListenable: fraction,
                  builder: (context, f, _) {
                    if (style.design == ProgressBarDesign.classic) {
                      return ExpressiveSlider(
                        position: duration * f,
                        duration: duration,
                        isPlaying: playing,
                        showTimestamps: false,
                        style: style,
                        color: accent,
                        onSeek: (pos) {
                          if (duration > Duration.zero) {
                            onScrubUpdate(
                              pos.inMilliseconds / duration.inMilliseconds,
                            );
                          }
                        },
                        onSeekStart: () {
                          onSelect();
                          onScrubStart(f);
                        },
                        onSeekEnd: onScrubEnd,
                      );
                    }
                    return StyledSeekTrack(
                      design: style.design,
                      fraction: f,
                      isPlaying: playing,
                      activeColor: accent,
                      inactiveOpacity: style.inactiveOpacity,
                      height: 40,
                      scale: 0.92,
                      demo: !hasRealSong,
                      style: style,
                      onTapSeek: (pos) {
                        onSelect();
                        onScrubUpdate(pos);
                        onScrubEnd();
                      },
                      onScrubStart: (pos) {
                        onSelect();
                        onScrubStart(pos);
                      },
                      onScrubUpdate: onScrubUpdate,
                      onScrubEnd: onScrubEnd,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LivePreviewCard extends StatelessWidget {
  final ProgressBarStyle style;
  final Color accent;
  final ValueNotifier<double> fraction;
  final Duration duration;
  final bool playing;
  final bool hasRealSong;
  final VoidCallback onToggleDemoPlay;
  final ValueChanged<double> onSeek;
  final ValueChanged<double> onSeekEnd;
  final ValueChanged<bool> onScrubChanged;

  const _LivePreviewCard({
    required this.style,
    required this.accent,
    required this.fraction,
    required this.duration,
    required this.playing,
    required this.hasRealSong,
    required this.onToggleDemoPlay,
    required this.onSeek,
    required this.onSeekEnd,
    required this.onScrubChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s10,
        AppSpacing.s8,
        AppSpacing.s10,
      ),
      decoration: BoxDecoration(
        color: AppColors.sheetCard,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          Expanded(
            child: RepaintBoundary(
              child: ValueListenableBuilder<double>(
                valueListenable: fraction,
                builder: (context, f, _) {
                  if (style.hasCustomDesign) {
                    return StyledSeekTrack(
                      design: style.design,
                      fraction: f,
                      isPlaying: playing,
                      activeColor: accent,
                      inactiveOpacity: style.inactiveOpacity,
                      height: 44,
                      scale: 0.96,
                      demo: !hasRealSong,
                      style: style,
                      onTapSeek: (pos) {
                        onSeek(pos);
                        onSeekEnd(pos);
                      },
                      onScrubStart: (pos) {
                        onScrubChanged(true);
                        onSeek(pos);
                      },
                      onScrubUpdate: onSeek,
                      onScrubEnd: () {
                        onScrubChanged(false);
                        onSeekEnd(fraction.value);
                      },
                    );
                  }
                  return ExpressiveSlider(
                    position: duration * f,
                    duration: duration,
                    isPlaying: playing,
                    showTimestamps: false,
                    style: style,
                    color: accent,
                    onSeek: (pos) {
                      if (duration > Duration.zero) {
                        onSeek(pos.inMilliseconds / duration.inMilliseconds);
                      }
                    },
                    onSeekStart: () => onScrubChanged(true),
                    onSeekEnd: () {
                      onScrubChanged(false);
                      onSeekEnd(fraction.value);
                    },
                  );
                },
              ),
            ),
          ),
          if (!hasRealSong)
            IconButton(
              onPressed: () {
                AppHaptics.light();
                onToggleDemoPlay();
              },
              icon: Icon(
                playing ? LucideIcons.pause : LucideIcons.play,
                color: Colors.white,
                size: 18,
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuGroupCard extends StatelessWidget {
  final Widget child;
  const _MenuGroupCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s10,
      ),
      decoration: BoxDecoration(
        color: AppColors.sheetCard,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: child,
    );
  }
}

class _QuickPillPair extends StatelessWidget {
  final String leftLabel;
  final String rightLabel;
  final bool leftActive;
  final Color accent;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  const _QuickPillPair({
    required this.leftLabel,
    required this.rightLabel,
    required this.leftActive,
    required this.accent,
    required this.onLeft,
    required this.onRight,
  });

  @override
  Widget build(BuildContext context) {
    Widget btn(String label, bool active, VoidCallback onTap) => Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AppHaptics.light();
          onTap();
        },
        child: AnimatedContainer(
          duration: AppDurations.short4,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: active
                ? (leftActive ? Colors.white : accent)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppFonts.activeFontFamily,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
              color: active ? Colors.black : Colors.white60,
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        children: [
          btn(leftLabel, leftActive, onLeft),
          btn(rightLabel, !leftActive, onRight),
        ],
      ),
    );
  }
}

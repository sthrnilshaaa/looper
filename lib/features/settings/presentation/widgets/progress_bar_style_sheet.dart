import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/settings/domain/progress_bar_style.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/player/premium_progress_bar.dart';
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

/// Progress bar style sheet matching the song options menu sheet
/// (`_PlayerSongOptionsSheet`): `AppColors.grey08` / blurred backdrop,
/// `Space Grotesk` header, `Colors.white.withValues(alpha: 0.05)` `AppRadius.ml`
/// surface cards, and top-left-icon / bottom-left-label grid tiles.
class _ProgressBarStyleSheet extends ConsumerStatefulWidget {
  const _ProgressBarStyleSheet();

  @override
  ConsumerState<_ProgressBarStyleSheet> createState() =>
      _ProgressBarStyleSheetState();
}

class _ProgressBarStyleSheetState
    extends ConsumerState<_ProgressBarStyleSheet> {
  late ProgressBarStyle _draft = ProgressBarStyle.fromSettings(
    ref.read(settingsProvider),
  );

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

  static String _dp(double v) => '${v.toStringAsFixed(v < 10 ? 1 : 0)} dp';

  static TextStyle _tileLabel(double size, {Color color = Colors.white}) =>
      TextStyle(
        fontFamily: 'Stack Sans Text',
        fontWeight: FontWeight.w500,
        fontSize: size,
        letterSpacing: -0.02 * size,
        color: color,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = Theme.of(context).colorScheme.primary;
    final bool useBlur = ref.watch(
      settingsProvider.select((s) => s.sheetShouldBlur),
    );
    final Color sheetColor = useBlur
        ? Colors.black.withValues(alpha: 0.6)
        : AppColors.grey08;
    final double blurSigma = useBlur
        ? ref.watch(settingsProvider.select((s) => s.sheetBlurSigma))
        : 0;
    final isWide = Responsive.isLandscape(MediaQuery.sizeOf(context));

    final d = _draft;
    final bool hasThumb = d.thumbStyle != ProgressThumbStyle.none;
    final bool isClassicWave = d.wave && d.design == ProgressBarDesign.classic;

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

    Widget body = Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: sheetColor,
        borderRadius: AppRadius.sheetTop,
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSpacing.s15),
              const SheetDragHandle(),
              // Header matching _PlayerSongOptionsSheet
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s22,
                  AppSpacing.s18,
                  AppSpacing.s22,
                  AppSpacing.s16,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(AppRadius.ml),
                      ),
                      child: Icon(
                        _designIcon(d.design),
                        color: accent,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.progressBarStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              height: 23 / 18,
                              letterSpacing: -0.36,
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
                              fontFamily: 'Space Grotesk',
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                              letterSpacing: -0.25,
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: d == ProgressBarStyle.defaults ? null : _reset,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: AppSpacing.s8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.rotateCcw,
                                size: 14,
                                color: d == ProgressBarStyle.defaults
                                    ? Colors.white24
                                    : accent,
                              ),
                              const SizedBox(width: AppSpacing.s6),
                              Text(
                                l10n.resetToDefaults,
                                style: _tileLabel(
                                  12,
                                  color: d == ProgressBarStyle.defaults
                                      ? Colors.white24
                                      : accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s30),
                color: Colors.white.withValues(alpha: 0.04),
              ),
              Flexible(
                child: SingleChildScrollView(
                  physics: const LooperScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s22,
                    AppSpacing.s16,
                    AppSpacing.s22,
                    AppSpacing.s28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Live preview card
                      _SongMenuPreviewCard(style: d, accent: accent),
                      const SizedBox(height: AppSpacing.s13),
                      // Wave styles toggle card
                      _MenuGroupCard(
                        child: StyleSwitchRow(
                          title: l10n.progressWaveStyle,
                          subtitle: l10n.progressWaveDesc,
                          value: d.wave,
                          accent: accent,
                          onChanged: (v) => _save(d.copyWith(wave: v)),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s13),
                      // 3-column grid tiles matching _PlayerSongOptionsSheet._gridTile
                      AnimatedOpacity(
                        duration: AppDurations.short4,
                        opacity: d.wave ? 1.0 : 0.35,
                        child: IgnorePointer(
                          ignoring: !d.wave,
                          child: GridView.count(
                            crossAxisCount: 3,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: AppSpacing.s10,
                            crossAxisSpacing: AppSpacing.s10,
                            childAspectRatio: 1.48,
                            children: ProgressBarDesign.values.map((design) {
                              final selected = d.design == design;
                              return _MenuGridDesignTile(
                                icon: _designIcon(design),
                                label: _designLabel(l10n, design),
                                selected: selected,
                                accent: accent,
                                onTap: () => _save(d.copyWith(design: design)),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      if (isClassicWave) ...[
                        const SizedBox(height: AppSpacing.s13),
                        _MenuGroupCard(
                          child: Column(
                            children: [
                              slider(
                                title: l10n.progressWaveHeight,
                                value: d.waveHeight,
                                min: ProgressBarStyle.minWaveHeight,
                                max: ProgressBarStyle.maxWaveHeight,
                                format: _dp,
                                apply: (v) => d.copyWith(waveHeight: v),
                              ),
                              slider(
                                title: l10n.progressWaveLength,
                                subtitle: l10n.progressWaveLengthDesc,
                                value: d.waveLength,
                                min: ProgressBarStyle.minWaveLength,
                                max: ProgressBarStyle.maxWaveLength,
                                format: _dp,
                                apply: (v) => d.copyWith(waveLength: v),
                              ),
                              slider(
                                title: l10n.progressWaveSpeed,
                                value: d.waveSpeed,
                                min: ProgressBarStyle.minWaveSpeed,
                                max: ProgressBarStyle.maxWaveSpeed,
                                format: (v) =>
                                    '${(v / ProgressBarStyle.defaultWaveSpeed).toStringAsFixed(1)}x',
                                apply: (v) => d.copyWith(waveSpeed: v),
                              ),
                              StyleSwitchRow(
                                title: l10n.progressWaveFromStart,
                                subtitle: l10n.progressWaveFromStartDesc,
                                value: d.waveFromStart,
                                accent: accent,
                                onChanged: (v) =>
                                    _save(d.copyWith(waveFromStart: v)),
                              ),
                              StyleSwitchRow(
                                title: l10n.progressKeepWavePaused,
                                subtitle: l10n.progressKeepWavePausedDesc,
                                value: d.freezeWhenPaused,
                                accent: accent,
                                onChanged: (v) =>
                                    _save(d.copyWith(freezeWhenPaused: v)),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.s13),
                      _MenuGroupCard(
                        child: Column(
                          children: [
                            if (!d.hasCustomDesign)
                              slider(
                                title: l10n.progressBarThickness,
                                value: d.thickness,
                                min: ProgressBarStyle.minThickness,
                                max: ProgressBarStyle.maxThickness,
                                format: _dp,
                                apply: (v) => d.copyWith(thickness: v),
                              ),
                            slider(
                              title: l10n.progressTrackOpacity,
                              value: d.inactiveOpacity,
                              min: ProgressBarStyle.minInactiveOpacity,
                              max: ProgressBarStyle.maxInactiveOpacity,
                              format: (v) => '${(v * 100).round()}%',
                              apply: (v) => d.copyWith(inactiveOpacity: v),
                            ),
                          ],
                        ),
                      ),
                      if (!d.hasCustomDesign) ...[
                        const SizedBox(height: AppSpacing.s13),
                        _MenuGroupCard(
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s4,
                                ),
                                child: StyleSegmentedChoice<ProgressThumbStyle>(
                                  values: ProgressThumbStyle.values,
                                  selected: d.thumbStyle,
                                  accent: accent,
                                  label: (t) => switch (t) {
                                    ProgressThumbStyle.pill =>
                                      l10n.progressThumbPill,
                                    ProgressThumbStyle.round =>
                                      l10n.progressThumbRound,
                                    ProgressThumbStyle.none => l10n.none,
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
                                title: d.thumbStyle == ProgressThumbStyle.round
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
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (useBlur) {
      body = ClipRRect(
        borderRadius: AppRadius.sheetTop,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: body,
        ),
      );
    }

    if (isWide) {
      body = Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: body,
        ),
      );
    }

    return body;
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
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.ml),
      ),
      child: child,
    );
  }
}

/// Square-ish tile matching `_PlayerSongOptionsSheet._gridTile`:
/// icon top-left, label bottom-left in Stack Sans Text.
class _MenuGridDesignTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _MenuGridDesignTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? accent.withValues(alpha: 0.16)
          : Colors.white.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.ml),
        side: selected
            ? BorderSide(color: accent.withValues(alpha: 0.7), width: 1)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s13,
            AppSpacing.s13,
            AppSpacing.s8,
            AppSpacing.s12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? accent : Colors.white,
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Stack Sans Text',
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  letterSpacing: -0.24,
                  color: selected ? accent : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SongMenuPreviewCard extends StatefulWidget {
  final ProgressBarStyle style;
  final Color accent;

  const _SongMenuPreviewCard({required this.style, required this.accent});

  @override
  State<_SongMenuPreviewCard> createState() => _SongMenuPreviewCardState();
}

class _SongMenuPreviewCardState extends State<_SongMenuPreviewCard>
    with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(minutes: 3, seconds: 24);
  Duration _position = const Duration(minutes: 1, seconds: 12);
  bool _playing = true;
  bool _scrubbing = false;
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final delta = elapsed - _lastElapsed;
      _lastElapsed = elapsed;
      if (!_playing || _scrubbing) return;
      final next = _position + delta;
      setState(() => _position = next >= _duration ? Duration.zero : next);
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s14,
        AppSpacing.s10,
        AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.ml),
      ),
      child: Row(
        children: [
          Expanded(
            child: ExpressiveSlider(
              position: _position,
              duration: _duration,
              isPlaying: _playing,
              style: widget.style,
              color: widget.accent,
              onSeek: (pos) => setState(() => _position = pos),
              onSeekStart: () => _scrubbing = true,
              onSeekEnd: () => _scrubbing = false,
            ),
          ),
          IconButton(
            onPressed: () {
              AppHaptics.light();
              setState(() => _playing = !_playing);
            },
            icon: Icon(
              _playing ? LucideIcons.pause : LucideIcons.play,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';

/// How the thumb (the handle at the current position) is drawn.
/// [native] sits at the end so saved indices 0/1/2 never shift.
enum ProgressThumbStyle { pill, round, none, native }

/// Visual design of the progress bar when the Wave / Wave styles toggle is on.
/// [classic] keeps the original squiggly/native bar per player layout.
enum ProgressBarDesign {
  classic,
  waveform,
  rhythmWave,
  scallop,
  morse,
  stretchPill,
  bowedString,
  // Drawn from the song and its beat (seek_art.dart). New ones go at the
  // end: the index is what's saved.
  marble,
  constellation,
  tide,
  chapters,
  skyline,
  zip,
  slinky,
  meadow,
}

/// Grouping used by the redesigned progress bar picker sheet.
enum ProgressBarGroup { songDrawn, motion, classic }

extension ProgressBarDesignGroup on ProgressBarDesign {
  ProgressBarGroup get group => switch (this) {
    ProgressBarDesign.classic => ProgressBarGroup.classic,
    ProgressBarDesign.waveform ||
    ProgressBarDesign.rhythmWave ||
    ProgressBarDesign.scallop ||
    ProgressBarDesign.morse ||
    ProgressBarDesign.stretchPill ||
    ProgressBarDesign.bowedString => ProgressBarGroup.motion,
    ProgressBarDesign.marble ||
    ProgressBarDesign.constellation ||
    ProgressBarDesign.tide ||
    ProgressBarDesign.chapters ||
    ProgressBarDesign.skyline ||
    ProgressBarDesign.zip ||
    ProgressBarDesign.slinky ||
    ProgressBarDesign.meadow => ProgressBarGroup.songDrawn,
  };
}

/// Every user-tunable look of the Android player's seek bar (the expanded
/// player and the lyrics screen). The defaults are the exact values the bar
/// used before it became customisable, so an untouched install looks the
/// same.
class ProgressBarStyle {
  /// Squiggle on/off (stored inverted as `AppSettings.disableSquiggle`).
  final bool wave;
  final double thickness;

  /// Peak height of the wave, in dp above/below the track's center line.
  final double waveHeight;

  /// Distance between two wave peaks, in dp. Fixed in dp (not a count), so
  /// the wider landscape bar shows more waves.
  final double waveLength;

  /// Waves passing by per second.
  final double waveSpeed;
  final ProgressThumbStyle thumbStyle;
  final ProgressBarDesign design;
  final double thumbWidth;
  final double thumbHeight;

  /// Empty space between the thumb and each side of the track.
  final double thumbGap;
  final double inactiveOpacity;

  /// Show the wave right away instead of only past 12% of the song.
  final bool waveFromStart;

  /// Keep the wave (standing still) while paused instead of flattening it.
  final bool freezeWhenPaused;
  final bool growThumbOnDrag;

  /// Master reactive effects switch and per-effect toggles across all styles.
  final bool effectsOn;
  final bool beatFx;
  final bool dragFx;
  final bool ambientFx;

  const ProgressBarStyle({
    this.wave = true,
    this.thickness = defaultThickness,
    this.waveHeight = defaultWaveHeight,
    this.waveLength = defaultWaveLength,
    this.waveSpeed = defaultWaveSpeed,
    this.thumbStyle = ProgressThumbStyle.native,
    this.design = ProgressBarDesign.classic,
    this.thumbWidth = defaultThumbWidth,
    this.thumbHeight = defaultThumbHeight,
    this.thumbGap = defaultThumbGap,
    this.inactiveOpacity = defaultInactiveOpacity,
    this.waveFromStart = false,
    this.freezeWhenPaused = false,
    this.growThumbOnDrag = true,
    this.effectsOn = AppDefaults.progressEffectsOn,
    this.beatFx = AppDefaults.progressBeatFx,
    this.dragFx = AppDefaults.progressDragFx,
    this.ambientFx = AppDefaults.progressAmbientFx,
  });

  static const double defaultThickness = AppDefaults.progressBarThickness;
  static const double defaultWaveHeight = AppDefaults.progressWaveHeight;
  static const double defaultWaveLength = AppDefaults.progressWaveLength;
  static const double defaultWaveSpeed = AppDefaults.progressWaveSpeed;
  static const double defaultThumbWidth = AppDefaults.progressThumbWidth;
  static const double defaultThumbHeight = AppDefaults.progressThumbHeight;
  static const double defaultThumbGap = AppDefaults.progressThumbGap;
  static const double defaultInactiveOpacity =
      AppDefaults.progressInactiveOpacity;

  static const ProgressBarStyle defaults = ProgressBarStyle();

  // Slider ranges shown in settings; stored values are clamped to them.
  static const double minThickness = 3, maxThickness = 14;
  static const double minWaveHeight = 0.5, maxWaveHeight = 6;
  static const double minWaveLength = 16, maxWaveLength = 80;
  static const double minWaveSpeed = 0, maxWaveSpeed = 0.3;
  static const double minThumbWidth = 2, maxThumbWidth = 10;
  static const double minThumbHeight = 8, maxThumbHeight = 28;
  static const double minThumbGap = 0, maxThumbGap = 10;
  static const double minInactiveOpacity = 0.05, maxInactiveOpacity = 0.4;

  /// The value passed to the squiggle track, which draws sin(x / it).
  double get squiggleWavelength => waveLength / (2 * math.pi);

  /// Normalized scales applied by custom & song-drawn seek bars so all
  /// Classic sliders visibly tune every style.
  double get strokeScale => (thickness / defaultThickness).clamp(0.55, 1.9);
  double get ampScale => (waveHeight / defaultWaveHeight).clamp(0.25, 1.45);
  double get freqScale => (defaultWaveLength / waveLength).clamp(0.55, 2.2);
  double get speedScale => (waveSpeed / defaultWaveSpeed).clamp(0.0, 4.0);

  /// Whether one of the custom wave-style designs is active (requires [wave]
  /// to be enabled).
  bool get hasCustomDesign => wave && design != ProgressBarDesign.classic;

  factory ProgressBarStyle.fromSettings(AppSettings s) {
    double pick(double? v, double def, double min, double max) =>
        v == null || v.isNaN ? def : v.clamp(min, max).toDouble();
    final int? rawThumb = s.progressThumbStyle;
    final int designIndex = s.progressBarDesign ?? 0;
    return ProgressBarStyle(
      wave: !s.disableSquiggle,
      thickness: pick(
        s.progressBarThickness,
        defaultThickness,
        minThickness,
        maxThickness,
      ),
      waveHeight: pick(
        s.progressWaveHeight,
        defaultWaveHeight,
        minWaveHeight,
        maxWaveHeight,
      ),
      waveLength: pick(
        s.progressWaveLength,
        defaultWaveLength,
        minWaveLength,
        maxWaveLength,
      ),
      waveSpeed: pick(
        s.progressWaveSpeed,
        defaultWaveSpeed,
        minWaveSpeed,
        maxWaveSpeed,
      ),
      thumbStyle: rawThumb == null
          ? ProgressThumbStyle.native
          : (rawThumb >= 0 && rawThumb < ProgressThumbStyle.values.length
                ? ProgressThumbStyle.values[rawThumb]
                : ProgressThumbStyle.pill),
      design: designIndex >= 0 && designIndex < ProgressBarDesign.values.length
          ? ProgressBarDesign.values[designIndex]
          : ProgressBarDesign.classic,
      thumbWidth: pick(
        s.progressThumbWidth,
        defaultThumbWidth,
        minThumbWidth,
        maxThumbWidth,
      ),
      thumbHeight: pick(
        s.progressThumbHeight,
        defaultThumbHeight,
        minThumbHeight,
        maxThumbHeight,
      ),
      thumbGap: pick(
        s.progressThumbGap,
        defaultThumbGap,
        minThumbGap,
        maxThumbGap,
      ),
      inactiveOpacity: pick(
        s.progressInactiveOpacity,
        defaultInactiveOpacity,
        minInactiveOpacity,
        maxInactiveOpacity,
      ),
      waveFromStart: s.progressWaveFromStart,
      freezeWhenPaused: s.progressFreezeWhenPaused,
      growThumbOnDrag: s.progressGrowThumbOnDrag,
      effectsOn: s.progressEffectsOn ?? AppDefaults.progressEffectsOn,
      beatFx: s.progressBeatFx ?? AppDefaults.progressBeatFx,
      dragFx: s.progressDragFx ?? AppDefaults.progressDragFx,
      ambientFx: s.progressAmbientFx ?? AppDefaults.progressAmbientFx,
    );
  }

  /// Writes this style into [s] (for SettingsNotifier's `_update`).
  AppSettings applyTo(AppSettings s) => s
    ..disableSquiggle = !wave
    ..progressBarThickness = thickness
    ..progressWaveHeight = waveHeight
    ..progressWaveLength = waveLength
    ..progressWaveSpeed = waveSpeed
    ..progressThumbStyle = thumbStyle.index
    ..progressBarDesign = design.index
    ..progressThumbWidth = thumbWidth
    ..progressThumbHeight = thumbHeight
    ..progressThumbGap = thumbGap
    ..progressInactiveOpacity = inactiveOpacity
    ..progressWaveFromStart = waveFromStart
    ..progressFreezeWhenPaused = freezeWhenPaused
    ..progressGrowThumbOnDrag = growThumbOnDrag
    ..progressEffectsOn = effectsOn
    ..progressBeatFx = beatFx
    ..progressDragFx = dragFx
    ..progressAmbientFx = ambientFx;

  ProgressBarStyle copyWith({
    bool? wave,
    double? thickness,
    double? waveHeight,
    double? waveLength,
    double? waveSpeed,
    ProgressThumbStyle? thumbStyle,
    ProgressBarDesign? design,
    double? thumbWidth,
    double? thumbHeight,
    double? thumbGap,
    double? inactiveOpacity,
    bool? waveFromStart,
    bool? freezeWhenPaused,
    bool? growThumbOnDrag,
    bool? effectsOn,
    bool? beatFx,
    bool? dragFx,
    bool? ambientFx,
  }) => ProgressBarStyle(
    wave: wave ?? this.wave,
    thickness: thickness ?? this.thickness,
    waveHeight: waveHeight ?? this.waveHeight,
    waveLength: waveLength ?? this.waveLength,
    waveSpeed: waveSpeed ?? this.waveSpeed,
    thumbStyle: thumbStyle ?? this.thumbStyle,
    design: design ?? this.design,
    thumbWidth: thumbWidth ?? this.thumbWidth,
    thumbHeight: thumbHeight ?? this.thumbHeight,
    thumbGap: thumbGap ?? this.thumbGap,
    inactiveOpacity: inactiveOpacity ?? this.inactiveOpacity,
    waveFromStart: waveFromStart ?? this.waveFromStart,
    freezeWhenPaused: freezeWhenPaused ?? this.freezeWhenPaused,
    growThumbOnDrag: growThumbOnDrag ?? this.growThumbOnDrag,
    effectsOn: effectsOn ?? this.effectsOn,
    beatFx: beatFx ?? this.beatFx,
    dragFx: dragFx ?? this.dragFx,
    ambientFx: ambientFx ?? this.ambientFx,
  );

  @override
  bool operator ==(Object other) =>
      other is ProgressBarStyle &&
      other.wave == wave &&
      other.thickness == thickness &&
      other.waveHeight == waveHeight &&
      other.waveLength == waveLength &&
      other.waveSpeed == waveSpeed &&
      other.thumbStyle == thumbStyle &&
      other.design == design &&
      other.thumbWidth == thumbWidth &&
      other.thumbHeight == thumbHeight &&
      other.thumbGap == thumbGap &&
      other.inactiveOpacity == inactiveOpacity &&
      other.waveFromStart == waveFromStart &&
      other.freezeWhenPaused == freezeWhenPaused &&
      other.growThumbOnDrag == growThumbOnDrag &&
      other.effectsOn == effectsOn &&
      other.beatFx == beatFx &&
      other.dragFx == dragFx &&
      other.ambientFx == ambientFx;

  @override
  int get hashCode => Object.hash(
    wave,
    thickness,
    waveHeight,
    waveLength,
    waveSpeed,
    thumbStyle,
    design,
    thumbWidth,
    thumbHeight,
    thumbGap,
    inactiveOpacity,
    waveFromStart,
    freezeWhenPaused,
    growThumbOnDrag,
    effectsOn,
    beatFx,
    dragFx,
    ambientFx,
  );
}

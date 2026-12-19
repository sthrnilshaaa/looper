import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';

/// Toggle + variant state stored in `AppSettings.artworkVisualizer`.
///
/// Indices 1..5 (`aura`..`breathing`) are legacy values kept for existing DB
/// compatibility; the toggle-based style-matched variants use 6..8. The
/// [scenes] (9..14) are full pictures that work with every player style, on
/// the cover and full screen. Saved by index: only ever add at the end.
enum ArtworkVisualizerType {
  none,
  aura,
  ring,
  wave,
  bars,
  breathing,
  styleVariant1,
  styleVariant2,
  styleVariant3,
  relief,
  ferrofluid,
  ink,
  mirror,
  sand,
  bloom;

  static const List<ArtworkVisualizerType> variants = [
    styleVariant1,
    styleVariant2,
    styleVariant3,
  ];

  static const List<ArtworkVisualizerType> scenes = [
    relief,
    ferrofluid,
    ink,
    mirror,
    sand,
    bloom,
  ];

  bool get isEnabled => this != none;

  bool get isScene => index >= relief.index;

  int get variantIndex => switch (this) {
    styleVariant2 => 1,
    styleVariant3 => 2,
    _ => 0,
  };
}

/// All 42 style-matched visualizer effects (3 per PlayerLayoutStyle).
enum StyleVisualizerEffect {
  // Classic
  prismHalo,
  cornerSpark,
  glassPulse,
  // Arc
  archCrest,
  archCrown,
  archEcho,
  // Card
  cardDeck,
  cardBevel,
  cardFloat,
  // Disc
  vinylGroove,
  strobeRing,
  radialPulse,
  // Asymmetric
  cornerSweep,
  diagonalEqualizer,
  asymGlow,
  // Full Bleed
  horizonMist,
  emberDrift,
  silkVeil,
  // Capsule
  capsuleOrbit,
  capsuleNeon,
  capsuleHalo,
  // M3 Wavy
  wavyRibbon,
  wavyContour,
  wavyCrest,
  // M3 Scallop
  scallopRipple,
  scallopCurtain,
  scallopDrop,
  // M3 Clover
  cloverBloom,
  cloverSpin,
  cloverPulse,
  // M3 Burst
  starburstRays,
  burstCorona,
  burstSparks,
  // Studio
  studioVu,
  studioGrid,
  studioScope,
  // Vista
  vistaAurora,
  vistaCinema,
  vistaSweep,
  // Immersive
  immersivePulse,
  immersiveDepth,
  immersiveWave;

  /// Returns the 3 matching effects for a given [PlayerLayoutStyle] name.
  static List<StyleVisualizerEffect> forPlayerStyle(String playerStyle) =>
      switch (playerStyle) {
        'arc' => const [archCrest, archCrown, archEcho],
        'card' || 'box' => const [cardDeck, cardBevel, cardFloat],
        'disc' => const [vinylGroove, strobeRing, radialPulse],
        'asymmetric' => const [cornerSweep, diagonalEqualizer, asymGlow],
        'fullbleed' => const [horizonMist, emberDrift, silkVeil],
        'capsule' => const [capsuleOrbit, capsuleNeon, capsuleHalo],
        'm3wavy' => const [wavyRibbon, wavyContour, wavyCrest],
        'm3scallop' => const [scallopRipple, scallopCurtain, scallopDrop],
        'm3clover' => const [cloverBloom, cloverSpin, cloverPulse],
        'm3burst' => const [starburstRays, burstCorona, burstSparks],
        'studio' || 'linear' => const [studioVu, studioGrid, studioScope],
        'vista' => const [vistaAurora, vistaCinema, vistaSweep],
        'immersive' => const [immersivePulse, immersiveDepth, immersiveWave],
        _ => const [prismHalo, cornerSpark, glassPulse],
      };
}

/// How strongly the effect reacts.
enum ArtworkVisualizerIntensity { subtle, normal, strong }

/// Where the effect's colors come from.
enum ArtworkVisualizerColors { artwork, theme, white }

class ArtworkVisualizerStyle {
  final ArtworkVisualizerType type;
  final ArtworkVisualizerIntensity intensity;
  final ArtworkVisualizerColors colors;

  const ArtworkVisualizerStyle({
    this.type = ArtworkVisualizerType.none,
    this.intensity = ArtworkVisualizerIntensity.normal,
    this.colors = ArtworkVisualizerColors.artwork,
  });

  bool get isEnabled => type.isEnabled;

  /// Resolves the active [StyleVisualizerEffect] for [playerStyle], or null
  /// when the visualizer toggle is off or a scene is picked.
  StyleVisualizerEffect? resolveEffect(String playerStyle) {
    if (!isEnabled || type.isScene) return null;
    final list = StyleVisualizerEffect.forPlayerStyle(playerStyle);
    return list[type.variantIndex.clamp(0, list.length - 1)];
  }

  factory ArtworkVisualizerStyle.fromSettings(AppSettings s) =>
      ArtworkVisualizerStyle(
        type: _at(ArtworkVisualizerType.values, s.artworkVisualizer, 0),
        intensity: _at(
          ArtworkVisualizerIntensity.values,
          s.artworkVisualizerIntensity,
          1,
        ),
        colors: _at(
          ArtworkVisualizerColors.values,
          s.artworkVisualizerColors,
          0,
        ),
      );

  static T _at<T>(List<T> values, int? i, int fallback) =>
      i != null && i >= 0 && i < values.length ? values[i] : values[fallback];

  /// Multiplier applied to every audio-driven amount.
  double get gain => switch (intensity) {
    ArtworkVisualizerIntensity.subtle => 0.6,
    ArtworkVisualizerIntensity.normal => 1.0,
    ArtworkVisualizerIntensity.strong => 1.5,
  };

  @override
  bool operator ==(Object other) =>
      other is ArtworkVisualizerStyle &&
      other.type == type &&
      other.intensity == intensity &&
      other.colors == colors;

  @override
  int get hashCode => Object.hash(type, intensity, colors);
}

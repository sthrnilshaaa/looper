part of 'styled_player_layout.dart';

/// The players' four blurred-art looks. Any of them can be picked for Now
/// Playing (Blur Style, any player style) and for Dynamic Theming's tabs.
enum ArtBlurStyle {
  /// Classic: the whole cover at the Player blur strength, under Music
  /// darkness.
  classic,

  /// Studio, Arc, Card, Disc...: Gaussian 50 fading past the edges, a warm
  /// wash from the top right.
  studio,

  /// Vista: the bottom slice of the cover, desaturated.
  vista,

  /// The Material 3 styles: Studio's blur under the accent glow and a dark
  /// fade.
  expressive;

  static ArtBlurStyle? fromSetting(String? value) =>
      value == null ? null : values.asNameMap()[value];

  static ArtBlurStyle nativeFor(PlayerLayoutStyle style) => style.isVista
      ? vista
      : style.isM3Expressive
      ? expressive
      : style == PlayerLayoutStyle.classic
      ? classic
      : studio;
}

/// [style]'s blurred art filling the box, each look exactly as its own
/// player draws it. [darkness] is the Classic look's black layer.
class ArtBlurBackground extends ConsumerWidget {
  final Song song;
  final ArtBlurStyle style;
  final double darkness;

  /// The Classic look's zoom (the music bar's copy draws it unzoomed).
  final double classicZoom;

  const ArtBlurBackground({
    super.key,
    required this.song,
    required this.style,
    this.darkness = 0,
    this.classicZoom = 1.08,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (style) {
    ArtBlurStyle.classic => Stack(
      fit: StackFit.expand,
      children: [
        BlurredBackgroundArt(
          song: song,
          zoom: classicZoom,
          motion: false,
          crossfade: true,
        ),
        ColoredBox(color: Colors.black.withValues(alpha: darkness)),
      ],
    ),
    ArtBlurStyle.studio => _FigmaBackground(song: song),
    ArtBlurStyle.vista => ColoredBox(
      color: Colors.black,
      child: song.artPath == null ? null : _vistaArt(context, song),
    ),
    ArtBlurStyle.expressive => _expressive(ref),
  };

  // The M3 layout's background layers (_buildM3ExpressiveLayout).
  Widget _expressive(WidgetRef ref) {
    final useAccent = ref.watch(
      settingsProvider.select((s) => s.cardAccentColors || s.playerStyleAccent),
    );
    final accent = ref.watch(settingsProvider.select((s) => s.accent));
    final c = M3StylePalette.fromAccent(accent, useAccent: useAccent);
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.grey08),
        _FigmaBackground(song: song),
        TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: c.glow),
          duration: kPlayerBackgroundFade,
          curve: kPlayerBackgroundCurve,
          builder: (_, glow, _) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.52),
                radius: 1.24,
                colors: [glow ?? c.glow, Colors.transparent],
              ),
            ),
          ),
        ),
        TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: c.surface),
          duration: kPlayerBackgroundFade,
          curve: kPlayerBackgroundCurve,
          builder: (_, surf, _) => DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.74],
                colors: [
                  Colors.black.withValues(alpha: 0.05),
                  surf ?? c.surface,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Now Playing's Blur Style when set and not [native] (the look the layout
/// already draws), else null: callers keep their own code for the default.
ArtBlurStyle? playerBlurOverride(WidgetRef ref, ArtBlurStyle native) {
  final picked = ArtBlurStyle.fromSetting(
    ref.watch(settingsProvider.select((s) => s.playerBlurStylePref)),
  );
  return picked == native ? null : picked;
}

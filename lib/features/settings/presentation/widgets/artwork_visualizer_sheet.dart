import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/domain/artwork_visualizer_style.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/android/player/expanded/expressive_player_widgets.dart';
import 'package:looper_player/ui/android/player/expanded/styled_player_layout.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/artwork_visualizer.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'style_sheet_controls.dart';

String styleVisualizerEffectLabel(
  AppLocalizations l10n,
  StyleVisualizerEffect effect,
) => switch (effect) {
  StyleVisualizerEffect.prismHalo => l10n.visPrismHalo,
  StyleVisualizerEffect.cornerSpark => l10n.visCornerSpark,
  StyleVisualizerEffect.glassPulse => l10n.visGlassPulse,
  StyleVisualizerEffect.archCrest => l10n.visArchCrest,
  StyleVisualizerEffect.archCrown => l10n.visArchCrown,
  StyleVisualizerEffect.archEcho => l10n.visArchEcho,
  StyleVisualizerEffect.cardDeck => l10n.visCardDeck,
  StyleVisualizerEffect.cardBevel => l10n.visCardBevel,
  StyleVisualizerEffect.cardFloat => l10n.visCardFloat,
  StyleVisualizerEffect.vinylGroove => l10n.visVinylGroove,
  StyleVisualizerEffect.strobeRing => l10n.visStrobeRing,
  StyleVisualizerEffect.radialPulse => l10n.visRadialPulse,
  StyleVisualizerEffect.cornerSweep => l10n.visCornerSweep,
  StyleVisualizerEffect.diagonalEqualizer => l10n.visDiagonalEqualizer,
  StyleVisualizerEffect.asymGlow => l10n.visAsymGlow,
  StyleVisualizerEffect.horizonMist => l10n.visHorizonMist,
  StyleVisualizerEffect.emberDrift => l10n.visEmberDrift,
  StyleVisualizerEffect.silkVeil => l10n.visSilkVeil,
  StyleVisualizerEffect.capsuleOrbit => l10n.visCapsuleOrbit,
  StyleVisualizerEffect.capsuleNeon => l10n.visCapsuleNeon,
  StyleVisualizerEffect.capsuleHalo => l10n.visCapsuleHalo,
  StyleVisualizerEffect.wavyRibbon => l10n.visWavyRibbon,
  StyleVisualizerEffect.wavyContour => l10n.visWavyContour,
  StyleVisualizerEffect.wavyCrest => l10n.visWavyCrest,
  StyleVisualizerEffect.scallopRipple => l10n.visScallopRipple,
  StyleVisualizerEffect.scallopCurtain => l10n.visScallopCurtain,
  StyleVisualizerEffect.scallopDrop => l10n.visScallopDrop,
  StyleVisualizerEffect.cloverBloom => l10n.visCloverBloom,
  StyleVisualizerEffect.cloverSpin => l10n.visCloverSpin,
  StyleVisualizerEffect.cloverPulse => l10n.visCloverPulse,
  StyleVisualizerEffect.starburstRays => l10n.visStarburstRays,
  StyleVisualizerEffect.burstCorona => l10n.visBurstCorona,
  StyleVisualizerEffect.burstSparks => l10n.visBurstSparks,
  StyleVisualizerEffect.studioVu => l10n.visStudioVu,
  StyleVisualizerEffect.studioGrid => l10n.visStudioGrid,
  StyleVisualizerEffect.studioScope => l10n.visStudioScope,
  StyleVisualizerEffect.vistaAurora => l10n.visVistaAurora,
  StyleVisualizerEffect.vistaCinema => l10n.visVistaCinema,
  StyleVisualizerEffect.vistaSweep => l10n.visVistaSweep,
  StyleVisualizerEffect.immersivePulse => l10n.visImmersivePulse,
  StyleVisualizerEffect.immersiveDepth => l10n.visImmersiveDepth,
  StyleVisualizerEffect.immersiveWave => l10n.visImmersiveWave,
};

String visualizerSceneLabel(
  AppLocalizations l10n,
  ArtworkVisualizerType scene,
) => switch (scene) {
  ArtworkVisualizerType.ferrofluid => l10n.visFerrofluid,
  ArtworkVisualizerType.ink => l10n.visInk,
  ArtworkVisualizerType.mirror => l10n.visMirror,
  ArtworkVisualizerType.sand => l10n.visSand,
  ArtworkVisualizerType.bloom => l10n.visBloom,
  _ => l10n.visRelief,
};

IconData _sceneIcon(ArtworkVisualizerType scene) => switch (scene) {
  ArtworkVisualizerType.ferrofluid => LucideIcons.magnet,
  ArtworkVisualizerType.ink => LucideIcons.droplet,
  ArtworkVisualizerType.mirror => LucideIcons.snowflake,
  ArtworkVisualizerType.sand => LucideIcons.grip,
  ArtworkVisualizerType.bloom => LucideIcons.flower,
  _ => LucideIcons.boxes,
};

IconData _effectIcon(StyleVisualizerEffect effect) => switch (effect) {
  StyleVisualizerEffect.prismHalo => LucideIcons.sparkles,
  StyleVisualizerEffect.cornerSpark => LucideIcons.scan,
  StyleVisualizerEffect.glassPulse => LucideIcons.sunDim,
  StyleVisualizerEffect.archCrest => LucideIcons.orbit,
  StyleVisualizerEffect.archCrown => LucideIcons.circleDot,
  StyleVisualizerEffect.archEcho => LucideIcons.waves,
  StyleVisualizerEffect.cardDeck => LucideIcons.layers,
  StyleVisualizerEffect.cardBevel => LucideIcons.square,
  StyleVisualizerEffect.cardFloat => LucideIcons.copy,
  StyleVisualizerEffect.vinylGroove => LucideIcons.disc3,
  StyleVisualizerEffect.strobeRing => LucideIcons.loaderPinwheel,
  StyleVisualizerEffect.radialPulse => LucideIcons.radio,
  StyleVisualizerEffect.cornerSweep => LucideIcons.cornerRightDown,
  StyleVisualizerEffect.diagonalEqualizer => LucideIcons.chartNoAxesColumn,
  StyleVisualizerEffect.asymGlow => LucideIcons.spline,
  StyleVisualizerEffect.horizonMist => LucideIcons.cloudSun,
  StyleVisualizerEffect.emberDrift => LucideIcons.flame,
  StyleVisualizerEffect.silkVeil => LucideIcons.wind,
  StyleVisualizerEffect.capsuleOrbit => LucideIcons.pill,
  StyleVisualizerEffect.capsuleNeon => LucideIcons.activity,
  StyleVisualizerEffect.capsuleHalo => LucideIcons.circleDashed,
  StyleVisualizerEffect.wavyRibbon => LucideIcons.audioWaveform,
  StyleVisualizerEffect.wavyContour => LucideIcons.shell,
  StyleVisualizerEffect.wavyCrest => LucideIcons.waves,
  StyleVisualizerEffect.scallopRipple => LucideIcons.circleDot,
  StyleVisualizerEffect.scallopCurtain => LucideIcons.alignVerticalSpaceAround,
  StyleVisualizerEffect.scallopDrop => LucideIcons.droplets,
  StyleVisualizerEffect.cloverBloom => LucideIcons.clover,
  StyleVisualizerEffect.cloverSpin => LucideIcons.refreshCw,
  StyleVisualizerEffect.cloverPulse => LucideIcons.flower2,
  StyleVisualizerEffect.starburstRays => LucideIcons.sunMedium,
  StyleVisualizerEffect.burstCorona => LucideIcons.sun,
  StyleVisualizerEffect.burstSparks => LucideIcons.zap,
  StyleVisualizerEffect.studioVu => LucideIcons.slidersVertical,
  StyleVisualizerEffect.studioGrid => LucideIcons.grid2x2,
  StyleVisualizerEffect.studioScope => LucideIcons.activity,
  StyleVisualizerEffect.vistaAurora => LucideIcons.sunrise,
  StyleVisualizerEffect.vistaCinema => LucideIcons.clapperboard,
  StyleVisualizerEffect.vistaSweep => LucideIcons.moveHorizontal,
  StyleVisualizerEffect.immersivePulse => LucideIcons.radio,
  StyleVisualizerEffect.immersiveDepth => LucideIcons.maximize2,
  StyleVisualizerEffect.immersiveWave => LucideIcons.grip,
};

String _playerStyleLabel(AppLocalizations l10n, PlayerLayoutStyle s) =>
    switch (s) {
      PlayerLayoutStyle.classic => l10n.playerStyleClassic,
      PlayerLayoutStyle.arc => l10n.playerStyleArc,
      PlayerLayoutStyle.card => l10n.playerStyleCard,
      PlayerLayoutStyle.disc => l10n.playerStyleDisc,
      PlayerLayoutStyle.asymmetric => l10n.playerStyleAsymmetric,
      PlayerLayoutStyle.fullbleed => l10n.playerStyleFullbleed,
      PlayerLayoutStyle.capsule => l10n.playerStyleCapsule,
      PlayerLayoutStyle.m3wavy => l10n.playerStyleM3Wavy,
      PlayerLayoutStyle.m3scallop => l10n.playerStyleM3Scallop,
      PlayerLayoutStyle.m3clover => l10n.playerStyleM3Clover,
      PlayerLayoutStyle.m3burst => l10n.playerStyleM3Burst,
      PlayerLayoutStyle.studio => l10n.playerStyleStudio,
      PlayerLayoutStyle.vista => l10n.playerStyleVista,
      PlayerLayoutStyle.immersive => l10n.playerStyleImmersive,
    };

void showArtworkVisualizerSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (context) => const _ArtworkVisualizerSheet(),
  );
}

/// Artwork Visualizer sheet styled after `NowPlayingSongSheet`:
/// Space Grotesk typography, `AppColors.white10` (`AppRadius.ml`) action rows
/// with 46x46 `AppRadius.sm` leading icon tiles, a `Colors.white12` rule, and
/// toggle-gated controls that remain hidden until enabled.
class _ArtworkVisualizerSheet extends ConsumerStatefulWidget {
  const _ArtworkVisualizerSheet();

  @override
  ConsumerState<_ArtworkVisualizerSheet> createState() =>
      _ArtworkVisualizerSheetState();
}

class _ArtworkVisualizerSheetState
    extends ConsumerState<_ArtworkVisualizerSheet> {
  late PlayerLayoutStyle _previewStyle;

  @override
  void initState() {
    super.initState();
    _previewStyle = PlayerLayoutStyle.fromSetting(
      ref.read(settingsProvider).playerStyle,
    );
  }

  static const Color _card = AppColors.white10;
  static const BorderRadius _cardRadius = BorderRadius.all(
    Radius.circular(AppRadius.ml),
  );

  static TextStyle _text(double size, {double alpha = 1}) => TextStyle(
    fontFamily: 'Space Grotesk',
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 1.2,
    letterSpacing: -0.02 * size,
    color: Colors.white.withValues(alpha: alpha),
  );

  Widget _iconTile(IconData icon, {required bool active, required Color accent}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: active
              ? accent.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Icon(
          icon,
          size: 20,
          color: active ? accent : Colors.white70,
        ),
      );

  Widget _tappableRow({
    required Widget leading,
    String? overline,
    required String label,
    required bool selected,
    required Color accent,
    required VoidCallback onTap,
  }) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s13),
    child: Material(
      color: selected ? accent.withValues(alpha: 0.16) : _card,
      borderRadius: _cardRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (selected) return;
          AppHaptics.light();
          onTap();
        },
        child: Container(
          decoration: selected
              ? BoxDecoration(
                  borderRadius: _cardRadius,
                  border: Border.all(color: accent, width: 1.2),
                )
              : null,
          padding: const EdgeInsets.all(AppSpacing.s10),
          child: Row(
            children: [
              SizedBox.square(dimension: 46, child: leading),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (overline != null)
                      Text('$overline  >', style: _text(12, alpha: 0.45)),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _text(16),
                    ),
                  ],
                ),
              ),
              if (selected)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s6),
                  child: Icon(LucideIcons.check, size: 18, color: accent),
                ),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final Color accent = colorScheme.primary;
    final bool pureBlack = ref.watch(settingsProvider.select((s) => s.darkTheme));
    final style = ref.watch(
      settingsProvider.select(ArtworkVisualizerStyle.fromSettings),
    );
    final activeStyle = PlayerLayoutStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.playerStyle)),
    );
    final bool playing = ref.watch(playbackProvider.select((s) => s.isPlaying));
    final String? artPath = ref.watch(
      playbackProvider.select((s) => s.currentSong?.artPath),
    );
    final notifier = ref.read(settingsProvider.notifier);
    final bool enabled = style.isEnabled;
    final effects = StyleVisualizerEffect.forPlayerStyle(_previewStyle.name);
    final int selectedVariant = style.type.isScene
        ? -1
        : style.type.variantIndex;
    final String styleName = _playerStyleLabel(l10n, _previewStyle);
    const List<PlayerLayoutStyle> canonicalOrder = [
      PlayerLayoutStyle.classic,
      PlayerLayoutStyle.arc,
      PlayerLayoutStyle.card,
      PlayerLayoutStyle.disc,
      PlayerLayoutStyle.asymmetric,
      PlayerLayoutStyle.fullbleed,
      PlayerLayoutStyle.capsule,
      PlayerLayoutStyle.m3wavy,
      PlayerLayoutStyle.m3scallop,
      PlayerLayoutStyle.m3clover,
      PlayerLayoutStyle.m3burst,
      PlayerLayoutStyle.studio,
      PlayerLayoutStyle.vista,
      PlayerLayoutStyle.immersive,
    ];
    final List<PlayerLayoutStyle> orderedStyles = [
      activeStyle,
      for (final s in canonicalOrder)
        if (s != activeStyle) s,
    ];

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: pureBlack ? Colors.black : AppColors.grey1E,
            borderRadius: AppRadius.sheetTop,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              physics: const LooperScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s23,
                AppSpacing.s15,
                AppSpacing.s23,
                AppSpacing.s20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SheetDragHandle(),
                  const SizedBox(height: AppSpacing.s18),
                  // Song-sheet-style title header
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.artworkVisualizer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _text(18),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.artworkVisualizerDesc,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: _text(13, alpha: 0.45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s15),
                  const Divider(height: 1, color: Colors.white12),
                  const SizedBox(height: AppSpacing.s15),
                  // Style selector strip for all 14 Player Styles (active first)
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      physics: const LooperScrollPhysics(),
                      itemCount: orderedStyles.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final s = orderedStyles[index];
                        final selected = s == _previewStyle;
                        final isActive = s == activeStyle;
                        return GestureDetector(
                          onTap: () {
                            AppHaptics.selection();
                            setState(() => _previewStyle = s);
                          },
                          child: AnimatedContainer(
                            duration: AppDurations.short3,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: selected
                                  ? accent.withValues(alpha: 0.22)
                                  : _card,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: selected
                                  ? Border.all(color: accent, width: 1.2)
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isActive) ...[
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: accent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  _playerStyleLabel(l10n, s),
                                  style: _text(
                                    13,
                                    alpha: selected ? 1.0 : 0.65,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  // Live preview card for the selected style (real-time FFT when playing)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s36,
                    ),
                    child: Center(
                      child: StyledVisualizerCover(
                        artPath: artPath,
                        playerStyle: _previewStyle,
                        visualizerStyle: enabled
                            ? style
                            : const ArtworkVisualizerStyle(
                                type: ArtworkVisualizerType.styleVariant1,
                              ),
                        demo: !playing,
                      ),
                    ),
                  ),
                  for (final scene in ArtworkVisualizerType.scenes)
                    _tappableRow(
                      leading: _iconTile(
                        _sceneIcon(scene),
                        active: style.type == scene,
                        accent: accent,
                      ),
                      overline: l10n.visAllPlayers,
                      label: visualizerSceneLabel(l10n, scene),
                      selected: style.type == scene,
                      accent: accent,
                      onTap: () => notifier.updateArtworkVisualizer(scene),
                    ),
                  for (int i = 0; i < effects.length; i++)
                    _tappableRow(
                      leading: _iconTile(
                        _effectIcon(effects[i]),
                        active: selectedVariant == i,
                        accent: accent,
                      ),
                      overline: styleName,
                      label: styleVisualizerEffectLabel(l10n, effects[i]),
                      selected: selectedVariant == i,
                      accent: accent,
                      onTap: () => notifier.updateArtworkVisualizer(
                        ArtworkVisualizerType.variants[i],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.s13),
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: _card,
                      borderRadius: _cardRadius,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s12,
                        AppSpacing.s4,
                        AppSpacing.s12,
                        AppSpacing.s12,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          StyleSectionLabel(
                            l10n.visualizerIntensity,
                            accent: accent,
                          ),
                          StyleSegmentedChoice<ArtworkVisualizerIntensity>(
                            values: ArtworkVisualizerIntensity.values,
                            selected: style.intensity,
                            accent: accent,
                            label: (i) => switch (i) {
                              ArtworkVisualizerIntensity.subtle =>
                                l10n.visualizerSubtle,
                              ArtworkVisualizerIntensity.normal =>
                                l10n.visualizerNormal,
                              ArtworkVisualizerIntensity.strong =>
                                l10n.visualizerStrong,
                            },
                            onSelected:
                                notifier.updateArtworkVisualizerIntensity,
                          ),
                          StyleSectionLabel(
                            l10n.visualizerColors,
                            accent: accent,
                          ),
                          StyleSegmentedChoice<ArtworkVisualizerColors>(
                            values: ArtworkVisualizerColors.values,
                            selected: style.colors,
                            accent: accent,
                            label: (c) => switch (c) {
                              ArtworkVisualizerColors.artwork =>
                                l10n.visualizerColorsArtwork,
                              ArtworkVisualizerColors.theme =>
                                l10n.visualizerColorsTheme,
                              ArtworkVisualizerColors.white =>
                                l10n.visualizerColorsWhite,
                            },
                            onSelected: notifier.updateArtworkVisualizerColors,
                          ),
                        ],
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
  }
}

/// A cover in [playerStyle]'s shape with the visualizer on it, without the
/// rest of the player.
class StyledVisualizerCover extends StatelessWidget {
  final String? artPath;
  final PlayerLayoutStyle playerStyle;
  final ArtworkVisualizerStyle visualizerStyle;
  final bool demo;
  final double size;

  const StyledVisualizerCover({
    super.key,
    this.size = 166,
    required this.artPath,
    required this.playerStyle,
    required this.visualizerStyle,
    required this.demo,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCircle = playerStyle == PlayerLayoutStyle.disc;
    final BorderRadius radiusGeom = switch (playerStyle) {
      PlayerLayoutStyle.arc => BorderRadius.vertical(
        top: const Radius.circular(6),
        bottom: Radius.circular(size / 2),
      ),
      PlayerLayoutStyle.asymmetric => const BorderRadius.only(
        bottomRight: Radius.circular(30),
      ),
      PlayerLayoutStyle.capsule => BorderRadius.circular(size * (102 / 342)),
      PlayerLayoutStyle.card => BorderRadius.circular(6),
      PlayerLayoutStyle.fullbleed => BorderRadius.zero,
      _ => BorderRadius.circular(AppRadius.lg),
    };
    final CustomClipper<Path>? clipper = switch (playerStyle) {
      PlayerLayoutStyle.m3scallop => const ScallopEdgeClipper(),
      PlayerLayoutStyle.m3wavy => const ExpressiveShapeClipper(
        ExpressiveArtShape.squircle,
      ),
      PlayerLayoutStyle.m3clover => const ExpressiveShapeClipper(
        ExpressiveArtShape.clover,
      ),
      PlayerLayoutStyle.m3burst => const ExpressiveShapeClipper(
        ExpressiveArtShape.burst,
      ),
      _ => null,
    };

    Widget cover = _PreviewCover(artPath: artPath);
    if (clipper != null) {
      cover = ClipPath(clipper: clipper, child: cover);
    } else if (isCircle) {
      cover = ClipOval(child: cover);
    } else {
      cover = ClipRRect(borderRadius: radiusGeom, child: cover);
    }

    return SizedBox.square(
      dimension: size,
      child: ArtworkVisualizer(
        demo: demo,
        style: visualizerStyle,
        artPath: artPath,
        playerStyle: playerStyle.name,
        isCircle: isCircle,
        borderRadiusGeometry: radiusGeom,
        frontClipper: clipper,
        child: cover,
      ),
    );
  }
}

class _PreviewCover extends StatelessWidget {
  final String? artPath;

  const _PreviewCover({required this.artPath});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final String? path = artPath;
    if (path != null) {
      return OptimizedImage(
        imagePath: path.startsWith('http') ? null : path,
        imageUrl: path.startsWith('http') ? path : null,
        fit: BoxFit.cover,
        cacheWidth: 800,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primaryContainer, colorScheme.surface],
        ),
      ),
      child: Center(
        child: Icon(LucideIcons.music, color: colorScheme.primary, size: 48),
      ),
    );
  }
}

part of 'premium_music_bar.dart';

extension _MiniPlayerContent on PremiumMusicBarState {
  /// Draws the mini music bar in one of four styles (`pill`, `sections`,
  /// `artglow`, `bare`). In the Fluid Player, the panel behind draws the
  /// glass surface for `pill` and `sections`.
  Widget _buildMiniPlayerContent(
    Song song,
    bool isPlaying,
    bool useBlur,
    Color? cardBgColor,
    double cardBlurAmount,
    dynamic settings, {
    bool compact = false,
  }) {
    final bool fluid = settings.enableSlideGesture as bool;
    final barStyle = MusicBarStyle.fromSetting(
      settings.musicBarStyle as String?,
    );

    Widget buildHero({required String tag, required Widget child}) {
      if (fluid) return child;
      return Hero(tag: tag, child: child);
    }

    final bool isBare = barStyle == MusicBarStyle.bare;
    final bool isRoundArt = !isBare;
    final double artSize = isBare
        ? (compact ? 40.0 : 46.0)
        : FluidPlayerGeometry.miniArtSize(compact: compact);
    final double artRadius = isBare
        ? 8.0
        : FluidPlayerGeometry.miniArtRadius(
            compact: compact,
            round: isRoundArt,
          );
    final double iconSize = (compact ? 15.0 : 17.0).s;

    Widget artBox() => SizedBox(
      width: artSize,
      height: artSize,
      // In the Fluid Player the morph layer draws the art here.
      child: fluid
          ? null
          : DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(artRadius),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                  width: 0.2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(artRadius),
                child: Hero(
                  tag: 'album_art',
                  child: OptimizedImage(
                    imagePath:
                        song.artPath != null &&
                            !song.artPath!.startsWith('http')
                        ? song.artPath
                        : null,
                    imageUrl:
                        song.artPath != null && song.artPath!.startsWith('http')
                        ? song.artPath
                        : null,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
    );

    Widget titleAndArtist() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        buildHero(
          tag: 'song_title',
          child: ScrollingText(
            text: song.title,
            style: AppFonts.jostStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: (compact ? 15.0 : 16.0).ts,
              letterSpacing: 0.2,
            ),
          ),
        ),
        buildHero(
          tag: 'song_artist',
          child: ScrollingText(
            text: artistAlbumLabel(
              song,
              context.l10n,
              showAlbum: settings.showAlbumNextToArtist as bool,
            ),
            style: AppFonts.jostStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: (compact ? 12.0 : 13.0).ts,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );

    Widget playIconWidget({double? overrideSize}) => Consumer(
      builder: (context, ref, _) {
        final isBuffering = ref.watch(
          playbackProvider.select((s) => s.isBuffering),
        );
        final sz = overrideSize ?? iconSize;
        final icon = AnimatedPlayPauseIcon(
          isPlaying: isPlaying,
          color: Colors.white,
          size: sz,
        );
        return buildHero(
          tag: 'player_play_pause_btn',
          child: Stack(
            alignment: Alignment.center,
            children: [
              icon,
              if (isBuffering)
                SizedBox.square(
                  dimension: sz + 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.0,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );

    Widget nextIconWidget({double? overrideSize}) {
      final sz = overrideSize ?? iconSize;
      return SvgPicture.asset(
        AppIcons.miniNext,
        width: sz,
        height: sz * 15 / 18,
      );
    }

    Widget controlTap({
      required String label,
      required VoidCallback onTap,
      required Widget child,
      double? width,
      bool expand = true,
    }) {
      final body = Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            AppHaptics.light();
            onTap();
          },
          child: Center(child: child),
        ),
      );
      if (width != null) return SizedBox(width: width, child: body);
      return expand ? Expanded(child: body) : body;
    }

    // 02 · Sections: 3 pieces, 6dp gaps, echoing Classic navbar.
    if (barStyle == MusicBarStyle.sections) {
      final bool frosted = settings.frostedMusicBar as bool;
      final Color pieceFill = frosted
          ? PremiumMusicBarState.frostBarColor
          : useBlur
          ? const Color(0xB3262626)
          : const Color(0xFF1C1C1C);
      final Color playFill = useBlur
          ? Colors.white.withValues(alpha: 0.12)
          : const Color(0xFF2B2B2B);
      final Border pieceBorder = Border.all(
        color: Colors.white.withValues(alpha: 0.06),
        width: 1,
      );

      Widget sectionBox({
        required BorderRadius radius,
        required Color color,
        required Widget child,
        double? width,
      }) {
        final box = Container(
          width: width,
          height: double.infinity,
          decoration: BoxDecoration(
            color: color,
            border: pieceBorder,
            borderRadius: radius,
          ),
          child: child,
        );
        if (!useBlur) return box;
        // Skip BackdropFilter while the Fluid Player is moving (0.01 < p < 1):
        // miniContent sits inside Opacity during fade-out, and BackdropFilter
        // under Opacity forces an extra offscreen saveLayer per section.
        return ValueListenableBuilder<bool>(
          valueListenable: _isFluidMoving,
          builder: (context, moving, child) {
            if (moving) return child!;
            return ClipRRect(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: cardBlurAmount,
                  sigmaY: cardBlurAmount,
                ),
                child: child,
              ),
            );
          },
          child: box,
        );
      }

      return Row(
        children: [
          Expanded(
            child: sectionBox(
              color: pieceFill,
              radius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.x5l),
                bottomLeft: Radius.circular(AppRadius.x5l),
                topRight: Radius.circular(AppRadius.lg),
                bottomRight: Radius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  SizedBox(width: FluidPlayerGeometry.miniArtLeft),
                  artBox(),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: titleAndArtist()),
                  const SizedBox(width: AppSpacing.s12),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s6),
          sectionBox(
            width: 60,
            color: playFill,
            radius: BorderRadius.circular(AppRadius.lg),
            child: controlTap(
              expand: false,
              label: isPlaying ? context.l10n.pause : context.l10n.play,
              onTap: () => ref.read(playbackProvider.notifier).togglePlay(),
              child: playIconWidget(overrideSize: 18.s),
            ),
          ),
          const SizedBox(width: AppSpacing.s6),
          sectionBox(
            width: 56,
            color: pieceFill,
            radius: const BorderRadius.only(
              topLeft: Radius.circular(AppRadius.lg),
              bottomLeft: Radius.circular(AppRadius.lg),
              topRight: Radius.circular(AppRadius.x5l),
              bottomRight: Radius.circular(AppRadius.x5l),
            ),
            child: controlTap(
              expand: false,
              label: context.l10n.skipNext,
              onTap: () => ref.read(playbackProvider.notifier).skipNext(),
              child: nextIconWidget(overrideSize: 17.s),
            ),
          ),
        ],
      );
    }

    // 04 · Bare: no surface, 56dp row + 2dp progress line below.
    if (isBare) {
      final bareBody = Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: compact ? 48 : 56,
              child: Row(
                children: [
                  const SizedBox(width: AppSpacing.s6),
                  artBox(),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: titleAndArtist()),
                  controlTap(
                    width: 44,
                    label: isPlaying ? context.l10n.pause : context.l10n.play,
                    onTap: () =>
                        ref.read(playbackProvider.notifier).togglePlay(),
                    child: playIconWidget(overrideSize: 20.s),
                  ),
                  controlTap(
                    width: 44,
                    label: context.l10n.skipNext,
                    onTap: () => ref.read(playbackProvider.notifier).skipNext(),
                    child: nextIconWidget(overrideSize: 20.s),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            RepaintBoundary(
              child: Consumer(
                builder: (context, ref, _) {
                  final pos = ref.watch(
                    playbackProvider.select((s) => s.position.inMilliseconds),
                  );
                  final dur = ref.watch(
                    playbackProvider.select((s) => s.duration.inMilliseconds),
                  );
                  final frac = dur > 0 ? (pos / dur).clamp(0.0, 1.0) : 0.0;
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(1),
                    child: Container(
                      height: 2,
                      color: Colors.white.withValues(alpha: 0.12),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: frac,
                        child: Container(color: Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
      if (!useBlur) return bareBody;
      // Skip BackdropFilter while the Fluid Player is moving (see sections).
      return ValueListenableBuilder<bool>(
        valueListenable: _isFluidMoving,
        builder: (context, moving, child) {
          if (moving) return child!;
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: cardBlurAmount,
                sigmaY: cardBlurAmount,
              ),
              child: child,
            ),
          );
        },
        child: bareBody,
      );
    }

    // 03 · Art Glow: dark 15%-lightness artwork gradient + white 6% progress fill, no hairline, no blur.
    if (barStyle == MusicBarStyle.artglow) {
      return Consumer(
        builder: (context, ref, _) {
          final raw = ref.watch(artworkRawColorProvider).value;
          final Color c1 = raw == null
              ? const Color(0xFF2A1640)
              : HSLColor.fromColor(raw).withLightness(0.15).toColor();
          final Color c2 = raw == null
              ? const Color(0xFF2A1A1A)
              : HSLColor.fromColor(raw)
                    .withLightness(0.11)
                    .withSaturation(
                      (HSLColor.fromColor(raw).saturation * 0.7).clamp(
                        0.0,
                        1.0,
                      ),
                    )
                    .toColor();

          return ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.x5l),
            child: AnimatedContainer(
              duration: AppDurations.medium2,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c1, c2, AppColors.grey18],
                  stops: const [0.0, 0.70, 1.0],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.07),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(AppRadius.x5l),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: Consumer(
                      builder: (context, ref, _) {
                        final pos = ref.watch(
                          playbackProvider.select(
                            (s) => s.position.inMilliseconds,
                          ),
                        );
                        final dur = ref.watch(
                          playbackProvider.select(
                            (s) => s.duration.inMilliseconds,
                          ),
                        );
                        final frac = dur > 0
                            ? (pos / dur).clamp(0.0, 1.0)
                            : 0.0;
                        return FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: frac,
                          child: ColoredBox(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        );
                      },
                    ),
                  ),
                  Row(
                    children: [
                      SizedBox(width: FluidPlayerGeometry.miniArtLeft),
                      artBox(),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(child: titleAndArtist()),
                      const SizedBox(width: AppSpacing.s8),
                      SizedBox(
                        width: compact ? 96 : 104,
                        child: Row(
                          children: [
                            controlTap(
                              label: isPlaying
                                  ? context.l10n.pause
                                  : context.l10n.play,
                              onTap: () => ref
                                  .read(playbackProvider.notifier)
                                  .togglePlay(),
                              child: playIconWidget(),
                            ),
                            controlTap(
                              label: context.l10n.skipNext,
                              onTap: () => ref
                                  .read(playbackProvider.notifier)
                                  .skipNext(),
                              child: nextIconWidget(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    // 01 · Pill (default): unchanged rounded glass bar with hairline.
    return PremiumSection(
      useBlur: useBlur,
      honorDisableBlur: false,
      forceTransparent: fluid,
      keepSurfaceOnDisableBlur: true,
      backgroundColor: cardBgColor ?? PremiumMusicBarState.barColor,
      blurAmount: cardBlurAmount,
      showBorder: false,
      useExpanded: false,
      useCenter: false,
      onTap: null, // Handled by parent GestureDetector
      borderRadius: BorderRadius.circular(
        FluidPlayerGeometry.restRadius(pill: true),
      ),
      child: Row(
        children: [
          SizedBox(width: FluidPlayerGeometry.miniArtLeft),
          artBox(),
          const SizedBox(width: AppSpacing.s12),
          Expanded(child: titleAndArtist()),
          const SizedBox(width: AppSpacing.s12),
          Container(
            width: 1,
            margin: const EdgeInsets.symmetric(vertical: AppSpacing.s14),
            color: Colors.white.withValues(alpha: 0.15),
          ),
          SizedBox(
            width: compact ? 96 : 104,
            child: Row(
              children: [
                controlTap(
                  label: isPlaying ? context.l10n.pause : context.l10n.play,
                  onTap: () => ref.read(playbackProvider.notifier).togglePlay(),
                  child: playIconWidget(),
                ),
                controlTap(
                  label: context.l10n.skipNext,
                  onTap: () => ref.read(playbackProvider.notifier).skipNext(),
                  child: nextIconWidget(),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
        ],
      ),
    );
  }
}

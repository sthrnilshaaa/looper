import 'package:looper_player/ui/widgets/common/player_cover.dart';
import 'package:looper_player/ui/desktop/shell/desktop_player_scope.dart';
import 'package:looper_player/ui/android/player/close_without_song.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/artwork_visualizer.dart';
import 'package:looper_player/ui/android/player/expanded/visualizer_full_screen.dart';
import 'package:looper_player/ui/android/player/expanded/now_playing_gestures_tutorial_sheet.dart';
import 'package:looper_player/ui/android/player/expanded/now_playing_song_sheet.dart';
import 'package:looper_player/core/utils/ui_scale_steps.dart';
import 'package:looper_player/ui/android/player/lyrics/lyrics_route.dart';
import 'package:looper_player/core/providers/collection_navigation.dart';
import 'package:looper_player/ui/widgets/common/song_artist_picker.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:looper_player/core/utils/song_metadata.dart';

import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:flutter_svg/svg.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/player_full_screen.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/sheets/song_options_bottom_sheet.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/ui/widgets/player/player_background_switcher.dart';
import 'package:looper_player/ui/widgets/player/animated_play_pause_icon.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/core/utils/music_bar_motion_log.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/ui/android/widgets/queue_bottom_sheet.dart';
import 'package:looper_player/ui/widgets/player/premium_progress_bar.dart';
import 'package:looper_player/ui/widgets/player/seek_buffering.dart';

import '../../widgets/premium_section.dart';
import '../lyrics/android_lyrics_screen.dart';
import 'player_lyric_line.dart';
import 'player_portrait_metrics.dart';
import 'segmented_utility_row.dart';
import 'quality_details_sheet.dart';

import 'package:looper_player/features/settings/domain/quality_badge_style.dart';
import 'package:looper_player/features/playback/data/quality_check_service.dart';
import 'package:looper_player/ui/widgets/player/quality_badge.dart';

import '../../shell/music_bar/fluid_player_motion.dart';

import 'package:looper_player/ui/widgets/common/scrolling_text.dart';
import 'package:looper_player/ui/widgets/common/song_artwork.dart';
import 'package:looper_player/features/playback/data/audio_analyzer.dart';
import 'package:looper_player/features/playback/data/device_audio_info.dart';
import 'package:looper_player/core/providers/player_expand_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'position_reporter.dart';
import 'gesture_artwork.dart';
import 'player_backgrounds.dart';
import 'sleep_timer_clock.dart';
import 'styled_player_layout.dart';
import 'favorite_button.dart';
import 'player_style_picker.dart';

import 'package:looper_player/features/artwork/data/animated_artwork_service.dart';
import 'package:looper_player/features/artwork/domain/animated_artwork_models.dart';
import 'package:looper_player/features/artwork/presentation/widgets/animated_artwork_widget.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/services/screen_awake.dart';

import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/features/connect/presentation/connect_device_picker.dart';
export 'position_reporter.dart';
export 'player_backgrounds.dart';

part 'android_expanded_player.g.dart';
part 'hero_text_style.dart';

@Riverpod(keepAlive: true)
Future<AudioAnalysis?> currentSongAnalysis(Ref ref) async {
  final currentSongPath = ref.watch(
    playbackProvider.select((s) => s.currentSong?.path),
  );
  final isRemoteControl = ref.watch(
    playbackProvider.select((s) => s.isRemoteControl),
  );
  if (currentSongPath == null || isRemoteControl) return null;

  // 300ms debounce to prevent multiple concurrent probes when fast-skipping
  await Future.delayed(const Duration(milliseconds: 300));

  return AudioAnalyzer.analyze(currentSongPath);
}

class AndroidExpandedPlayer extends ConsumerStatefulWidget {
  /// Set by the style picker: draw this style as a static, non-routed
  /// preview (no Fluid Player shell, no back handling).
  final PlayerLayoutStyle? previewStyle;
  final bool inDesktopShell;

  const AndroidExpandedPlayer({
    super.key,
    this.previewStyle,
    this.inDesktopShell = false,
  });

  @override
  ConsumerState<AndroidExpandedPlayer> createState() =>
      _AndroidExpandedPlayerState();
}

class _AndroidExpandedPlayerState extends ConsumerState<AndroidExpandedPlayer>
    with SingleTickerProviderStateMixin {
  final GlobalKey _playerRootKey = GlobalKey();
  double _verticalDragOffset = 0.0;
  late AnimationController _dismissController;
  // Independent tap pulses for the prev/next transport icons so tapping one
  // never replays the other's "pop" animation (each button owns its own key).
  final ValueNotifier<int> _prevTapPulse = ValueNotifier<int>(0);
  final ValueNotifier<int> _nextTapPulse = ValueNotifier<int>(0);
  Timer? _tutorialTimer;
  bool _tutorialChecked = false;

  @override
  void initState() {
    super.initState();
    _dismissController = AnimationController(
      vsync: this,
      duration: AppDurations.medium1,
    );
    // Warms DeviceAudioInfo.cached so the quality dialog opens at its
    // final size even if the fetch on tap runs slow.
    DeviceAudioInfo.fetch();
  }

  Animation<double>? _routeAnimation;

  // Handed over by _RouteAnimationProbe. The route used to be read here in
  // didChangeDependencies, but ModalRoute.of makes its caller depend on the
  // route's whole status, so every route pushed or popped above the player
  // (e.g. the quality dialog) re-ran this entire build() on the first
  // frame of its animation.
  void _attachRouteAnimation(Animation<double>? routeAnimation) {
    if (_routeAnimation == routeAnimation) return;
    _routeAnimation?.removeListener(_onRouteAnimationTick);
    _routeAnimation = routeAnimation;
    _routeAnimation?.addListener(_onRouteAnimationTick);
    _onRouteAnimationTick();
  }

  void _onRouteAnimationTick() {
    final anim = _routeAnimation;
    if (anim != null) {
      final screenHeight = MediaQuery.of(context).size.height;
      final dragProgress =
          1.0 -
          (_verticalDragOffset / (screenHeight > 0 ? screenHeight : 1.0)).clamp(
            0.0,
            1.0,
          );
      final progress = anim.value * dragProgress;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(playerExpandProgressProvider).value = progress;
        }
      });
    }
  }

  @override
  void dispose() {
    ScreenAwake.set(this, false);
    PlayerFullScreen.set(this, false);
    _tutorialTimer?.cancel();
    _routeAnimation?.removeListener(_onRouteAnimationTick);
    _dismissController.dispose();
    _prevTapPulse.dispose();
    _nextTapPulse.dispose();
    super.dispose();
  }

  void _maybeScheduleGesturesTutorial(bool active) {
    if (!active) {
      _tutorialTimer?.cancel();
      _tutorialTimer = null;
      return;
    }
    if (_tutorialChecked || _tutorialTimer != null) return;
    if (hasSeenNowPlayingGesturesTutorialSync()) {
      _tutorialChecked = true;
      return;
    }
    _tutorialTimer = Timer(const Duration(seconds: 1), () async {
      _tutorialTimer = null;
      _tutorialChecked = true;
      if (!mounted || !TickerMode.valuesOf(context).enabled) return;
      if (await hasSeenNowPlayingGesturesTutorial()) return;
      if (!mounted || !TickerMode.valuesOf(context).enabled) return;
      showNowPlayingGesturesTutorial(context);
    });
  }

  // Runs [action] once the current frame has been drawn. Used for track
  // skips: the song change rebuilds much of the player, and doing it in the
  // same frame as the button's press/pulse start dropped exactly the frames
  // that make the tap feel responsive.
  void _afterThisFrame(VoidCallback action) {
    SchedulerBinding.instance.endOfFrame.then((_) {
      if (mounted) action();
    });
  }

  void _animateDragBack() {
    final start = _verticalDragOffset;
    final animation = Tween<double>(begin: start, end: 0.0).animate(
      CurvedAnimation(parent: _dismissController, curve: AppCurves.standard),
    );
    animation.addListener(() {
      setState(() {
        _verticalDragOffset = animation.value;
      });
      _onRouteAnimationTick();
    });
    _dismissController.forward(from: 0.0);
  }

  String _formatDuration(Duration d) {
    return UiUtils.formatPlaybackDuration(d);
  }

  void _showLyrics(BuildContext context) {
    AppHaptics.light();
    if (widget.inDesktopShell) {
      ref.read(appNavigationProvider.notifier)
        ..setPlayerExpansion(false)
        ..setItem(NavItem.lyrics);
      return;
    }
    Navigator.of(context).push(lyricsRoute());
  }

  void _showQueue(BuildContext context) {
    if (widget.inDesktopShell) {
      ref.read(appNavigationProvider.notifier)
        ..setPlayerExpansion(false)
        ..setItem(NavItem.queue);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const QueueBottomSheet(),
    );
  }

  void _showMoreOptionsBottomSheet(BuildContext context, WidgetRef ref) {
    final currentSong = ref.read(playbackProvider).currentSong;
    if (currentSong != null) {
      showSongOptionsBottomSheet(
        context: context,
        ref: ref,
        song: currentSong,
        styled: true,
        showPlayerStyleOption: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final showAlbum = watchShowAlbum(ref);
    final song = ref.watch(playbackProvider.select((s) => s.currentSong));
    final l10n = AppLocalizations.of(context)!;

    final isPlaying = ref.watch(
      playbackProvider.select((s) => s.isPlayingHere),
    );
    final isExpandedOpen =
        widget.previewStyle == null && TickerMode.valuesOf(context).enabled;
    ScreenAwake.set(this, isExpandedOpen && isPlaying && song != null);
    PlayerFullScreen.set(
      this,
      isExpandedOpen && song != null,
      ref.read(playerExpandProgressProvider),
    );
    _maybeScheduleGesturesTutorial(
      !UiUtils.isDesktop && isExpandedOpen && song != null,
    );

    if (song == null) {
      // The sliding player is part of the music bar, which closes it.
      if (!widget.inDesktopShell &&
          widget.previewStyle == null &&
          !ref.watch(settingsProvider.select((s) => s.enableSlideGesture))) {
        closePageWithoutSong(context, ref);
      }
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Center(
          child: Text(
            l10n.noSongPlaying,
            style: AppFonts.jostStyle(color: Colors.white),
          ),
        ),
      );
    }

    // Synchronously check the cache first to avoid any 300ms debounce flickering
    final cachedAnalysis = AudioAnalyzer.getCachedAnalysis(song.path);
    final QualityInfo qualityInfo = cachedAnalysis != null
        ? QualityInfo.fromAnalysis(cachedAnalysis)
        : ref
                  .watch(currentSongAnalysisProvider)
                  .whenOrNull(
                    data: (analysis) => analysis == null
                        ? null
                        : QualityInfo.fromAnalysis(analysis),
                  ) ??
              QualityInfo.fromPath(song.path);

    final settings = ref.watch(settingsProvider);
    final useBlur =
        settings.enableDynamicTheming || settings.playerDynamicBackground;
    final enableSlide =
        !widget.inDesktopShell &&
        widget.previewStyle == null &&
        settings.enableSlideGesture;
    final layoutStyle =
        widget.previewStyle ??
        PlayerLayoutStyle.fromSetting(settings.playerStyle);
    final musicDarkness = settings.musicDarkness.isNaN
        ? 0.62
        : settings.musicDarkness;
    final motionSettings = ref.watch(animatedArtworkSettingsProvider);
    // Immersive: portrait shows the art full width at the top (motion art
    // when the song has it); the background stays as without it. Its own
    // setting: on with animated artwork off too (then the still cover).
    final immersive = motionSettings.immersiveBackground;
    final showArtBackground = useBlur && song.artPath != null;
    // Desktop: the window's own artwork blur shows through, unless another
    // background was picked for the player.
    final onShellBackdrop =
        widget.inDesktopShell &&
        settings.enableDynamicTheming &&
        song.artPath != null &&
        settings.playerStyleBlur &&
        !settings.cardBlackBackground &&
        !settings.cardAccentBackground &&
        ArtBlurStyle.fromSetting(settings.playerBlurStylePref) == null;
    final classicBlur =
        playerBlurOverride(ref, ArtBlurStyle.classic) ?? ArtBlurStyle.classic;

    // Landscape uses the styled Figma layout for every player style
    // (StyledLandscapeLayout); portrait keeps the original single column.
    final Size screenSize = MediaQuery.sizeOf(context);
    final bool landscape = Responsive.isLandscape(screenSize);
    // Portrait only: at a low display density the top bar and controls are
    // drawn enlarged (scale 1 at the default density; see
    // PlayerPortraitMetrics), and the column is capped on wide windows.
    final PlayerPortraitMetrics? portrait = !landscape
        ? PlayerPortraitMetrics.of(
            screenSize,
            uiScale: widget.inDesktopShell
                ? 1.0
                : UiScaleSteps.normalize(settings.desktopUiScale),
          )
        : null;
    final double k = portrait?.scale ?? 1.0;
    Widget scaled(Widget child) => PlayerScaled(scale: k, child: child);
    // A wide portrait window (tablet, unfolded foldable) centers a column
    // of at most PlayerPortraitMetrics.maxLayoutWidth (scaled) instead of
    // stretching the controls edge to edge.
    Widget capWidth(Widget child) =>
        portrait == null || portrait.contentWidth >= screenSize.width
        ? child
        : Center(
            child: SizedBox(width: portrait.contentWidth, child: child),
          );

    // contentOpacity is NOT watched here anymore - it used to be
    // (`ref.watch(playerExpandProgressProvider)` at the top of this whole
    // ~2000-line build()), which meant a single slide-to-expand/collapse
    // drag - which updates the progress on every raw pointer-move event -
    // rebuilt this entire method dozens of times a second. It's now
    // computed locally inside the small ValueListenableBuilders that
    // actually need it (search for "contentOpacity" below), so only those
    // thin wrappers rerun per drag frame instead of the whole player.

    Widget buildHero({
      required String tag,
      required Widget child,
      HeroFlightShuttleBuilder? flightShuttleBuilder,
    }) {
      // Heroes fly in the Fluid Player too (the lyrics switch). They are
      // inert while it is collapsed: its layer turns HeroMode off.
      return Hero(
        tag: tag,
        flightShuttleBuilder:
            flightShuttleBuilder ?? (k != 1.0 ? playerScaleAwareShuttle : null),
        child: child,
      );
    }

    // The sections below build the classic portrait column.

    // Fluid Player entrance of one section: fades in and rises a short way
    // into place over its own slice of the expand progress (see
    // FluidSectionMotion - bottom sections first, following the panel as it
    // uncovers them). Scoped to a thin wrapper so only it rebuilds per drag
    // frame. The RepaintBoundary sits *inside* the Opacity/Transform: the
    // section is painted once and each frame only re-blends and offsets
    // that cached layer.
    final ValueNotifier<double> expandProgress = ref.watch(
      playerExpandProgressProvider,
    );
    Widget fadeWithSlide(Widget content, FluidSectionMotion motion) {
      // Only backgrounds don't slide: the full-screen visualizer, drawn
      // below the layout, replaces them.
      if (!motion.slide && widget.previewStyle == null) {
        content = HiddenInVisualizer(child: content);
      }
      if (!enableSlide) return content;
      return ValueListenableBuilder<double>(
        valueListenable: expandProgress,
        builder: (context, progress, child) {
          return Opacity(
            opacity: motion.opacity(progress),
            child: Transform.translate(
              offset: Offset(0.0, motion.offsetY(progress)),
              child: child,
            ),
          );
        },
        child: RepaintBoundary(child: content),
      );
    }

    Widget buildTopBar(EdgeInsets padding) {
      return Padding(
        padding: padding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PremiumSection(
              borderRadius: BorderRadius.circular(AppRadius.x5l),
              width: 48,
              showShadow: false,
              height: 48,
              forceNoBlur: true,
              showBorder: false,
              useExpanded: false,
              backgroundColor: Colors.transparent,
              useBlur: true,
              onTap: () {
                AppHaptics.light();
                if (widget.inDesktopShell) {
                  ref
                      .read(appNavigationProvider.notifier)
                      .setPlayerExpansion(false);
                } else if (enableSlide) {
                  ref.read(playerCollapseTriggerProvider.notifier).bump();
                } else {
                  Navigator.of(context).pop();
                }
              },
              child: SvgPicture.asset(AppIcons.close, width: 8, height: 8),
            ),
            // Flexible so a long badge ellipsizes between the two buttons
            // instead of overflowing the row on narrow phones.
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (!settings.showQualityBadge)
                    Text(
                      l10n.nowPlaying,
                      style: AppFonts.jostStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  if (settings.showQualityBadge)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        AppHaptics.light();
                        showQualityDetailsSheet(context, song);
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.s6),
                        child: QualityBadge(
                          info: qualityInfo,
                          style: QualityBadgeStyle.fromSettings(settings),
                          suspectFake: QualityCheckService.isSuspect(
                            QualityCheckService.cachedSync(song.path),
                          ),
                          margin: EdgeInsets.zero,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ConnectDevicePickerButton(iconOnly: true),
                Consumer(
                  builder: (context, ref, child) {
                    final isSleepActive = ref.watch(
                      playbackProvider.select((s) => s.isSleepTimerActive),
                    );
                    final durationRemaining = ref.watch(
                      playbackProvider.select(
                        (s) => s.sleepTimerDurationRemaining,
                      ),
                    );
                    final durationInitial = ref.watch(
                      playbackProvider.select(
                        (s) => s.sleepTimerDurationInitial,
                      ),
                    );
                    final songsRemaining = ref.watch(
                      playbackProvider.select(
                        (s) => s.sleepTimerSongsRemaining,
                      ),
                    );
                    final songsInitial = ref.watch(
                      playbackProvider.select((s) => s.sleepTimerSongsInitial),
                    );

                    Widget iconChild;
                    if (isSleepActive) {
                      double progress = 1.0;
                      String label = '';
                      if (durationRemaining != null) {
                        if (durationInitial != null &&
                            durationInitial.inMilliseconds > 0) {
                          progress =
                              (durationRemaining.inMilliseconds /
                                      durationInitial.inMilliseconds)
                                  .clamp(0.0, 1.0);
                        }
                        final minutes = durationRemaining.inMinutes;
                        if (minutes >= 1) {
                          label = '${minutes}m';
                        } else {
                          final seconds = durationRemaining.inSeconds;
                          label = '${seconds}s';
                        }
                      } else if (songsRemaining != null) {
                        if (songsInitial != null && songsInitial > 0) {
                          progress = (songsRemaining / songsInitial).clamp(
                            0.0,
                            1.0,
                          );
                        }
                        label = '$songsRemaining';
                      }

                      iconChild = SleepTimerClock(
                        progress: progress,
                        label: label,
                        color: Theme.of(context).colorScheme.primary,
                      );
                    } else {
                      iconChild = SvgPicture.asset(
                        AppIcons.more,
                        colorFilter: const ColorFilter.mode(
                          Colors.white,
                          BlendMode.srcIn,
                        ),
                        width: AppIcons.morebuttonsize.s,
                        height: AppIcons.morebuttonsize.s,
                      );
                    }

                    return PremiumSection(
                      height: 48,
                      width: 48,
                      useBlur: true,
                      useExpanded: false,
                      showShadow: false,
                      forceNoBlur: true,
                      backgroundColor: Colors.transparent,
                      showBorder: false,
                      onTap: () => _showMoreOptionsBottomSheet(context, ref),
                      borderRadius: BorderRadius.circular(AppRadius.x5l),

                      child: iconChild,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Song info and favorite button.
    Widget buildSongInfo(double horizontalPadding) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildHero(
                    tag: 'song_title',
                    flightShuttleBuilder:
                        (
                          flightContext,
                          animation,
                          flightDirection,
                          fromHeroContext,
                          toHeroContext,
                        ) {
                          final Hero fromHero = fromHeroContext.widget as Hero;
                          final Hero toHero = toHeroContext.widget as Hero;

                          final fallbackFrom = AppFonts.jostStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          );
                          final fallbackTo = AppFonts.jostStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          );

                          final fromStyle = _scaledHeroStyle(
                            heroTextStyle(fromHeroContext, fallbackFrom),
                            fromHeroContext,
                          );
                          final toStyle = _scaledHeroStyle(
                            heroTextStyle(toHeroContext, fallbackTo),
                            toHeroContext,
                          );

                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              final lerpValue =
                                  flightDirection == HeroFlightDirection.push
                                  ? animation.value
                                  : 1.0 - animation.value;
                              return Material(
                                type: MaterialType.transparency,
                                child: ClipRect(
                                  child: OverflowBox(
                                    alignment: Alignment.centerLeft,
                                    minWidth: 0,
                                    maxWidth: double.infinity,
                                    child: Text(
                                      song.title,
                                      style: TextStyle.lerp(
                                        fromStyle,
                                        toStyle,
                                        lerpValue,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.clip,
                                      softWrap: false,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                    // Line heights locked to the app font so an emoji/CJK
                    // title or artist can't make this row taller and shift
                    // it when the song (and artwork) changes.
                    child: ScrollingText(
                      text: song.title,
                      lockLineHeight: true,
                      style: AppFonts.jostStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  // const SizedBox(height: AppSpacing.s2),
                  buildHero(
                    tag: 'song_artist',
                    flightShuttleBuilder:
                        (
                          flightContext,
                          animation,
                          flightDirection,
                          fromHeroContext,
                          toHeroContext,
                        ) {
                          final Hero fromHero = fromHeroContext.widget as Hero;
                          final Hero toHero = toHeroContext.widget as Hero;

                          final fallbackFrom = AppFonts.jostStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 12,
                            letterSpacing: 0.2,
                          );
                          final fallbackTo = AppFonts.jostStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 16,
                            letterSpacing: 0.2,
                          );

                          final fromStyle = _scaledHeroStyle(
                            heroTextStyle(fromHeroContext, fallbackFrom),
                            fromHeroContext,
                          );
                          final toStyle = _scaledHeroStyle(
                            heroTextStyle(toHeroContext, fallbackTo),
                            toHeroContext,
                          );

                          return AnimatedBuilder(
                            animation: animation,
                            builder: (context, child) {
                              final lerpValue =
                                  flightDirection == HeroFlightDirection.push
                                  ? animation.value
                                  : 1.0 - animation.value;
                              return Material(
                                type: MaterialType.transparency,
                                // Clipped, not ellipsized: both ends are
                                // clipped ScrollingTexts, so a "…" in
                                // flight would snap away on landing.
                                child: ClipRect(
                                  child: OverflowBox(
                                    alignment: Alignment.centerLeft,
                                    minWidth: 0,
                                    maxWidth: double.infinity,
                                    child: Text(
                                      artistAlbumLabel(
                                        song,
                                        context.l10n,
                                        showAlbum: showAlbum,
                                      ),
                                      style: TextStyle.lerp(
                                        fromStyle,
                                        toStyle,
                                        lerpValue,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.clip,
                                      softWrap: false,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                    child: Align(
                      alignment: Alignment.centerLeft,
                      heightFactor: 1,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            if (song.artist != null) {
                              // A song by several artists asks which one
                              // to open; dismissing that keeps the player.
                              final artistName = await pickSongArtist(
                                context,
                                song,
                              );
                              if (artistName == null || !context.mounted) {
                                return;
                              }

                              if (enableSlide) {
                                ref
                                    .read(
                                      playerCollapseTriggerProvider.notifier,
                                    )
                                    .bump();
                              }

                              final navigation = ref.read(
                                appNavigationProvider.notifier,
                              );
                              await navigation.showArtistNamed(
                                artistName,
                                subtitle: l10n.artists,
                                fallbackArt: song.artPath,
                              );
                              if (!context.mounted) return;
                            }
                            if (!enableSlide) {
                              Navigator.pop(context);
                            }
                          },
                          child: ScrollingText(
                            text: artistAlbumLabel(
                              song,
                              context.l10n,
                              showAlbum: showAlbum,
                            ),
                            lockLineHeight: true,
                            style: AppFonts.jostStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 16,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            FavoriteButtonWithGlow(song: song, ref: ref, useBlur: useBlur),
          ],
        ),
      );
    }

    Widget buildSeekBar(double horizontalPadding) {
      // Wrapped in its own RepaintBoundary: it rebuilds on
      // every playback position tick regardless of whether
      // the player is being dragged, so without this its
      // frequent repaints force the whole song-info/controls
      // block around it to repaint too.
      return RepaintBoundary(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Consumer(
            builder: (context, ref, child) {
              final position = ref.watch(
                playbackProvider.select((s) => s.position),
              );
              final duration = ref.watch(
                playbackProvider.select((s) => s.duration),
              );
              final isPlaying = ref.watch(
                playbackProvider.select((s) => s.isPlayingHere),
              );
              final buffer = ref.watch(
                playbackProvider.select((s) => s.buffer),
              );
              final isStreaming = ref.watch(
                playbackProvider.select((s) => s.isStreaming),
              );
              return buildHero(
                tag: 'player_seek_bar',
                child: Material(
                  type: MaterialType.transparency,
                  child: ExpressiveSlider(
                    position: position,
                    duration: duration,
                    isPlaying: isPlaying,
                    buffer: buffer,
                    isStreaming: isStreaming,
                    onSeek: (pos) =>
                        ref.read(playbackProvider.notifier).seek(pos),
                    onSeekStart: () =>
                        ref.read(playbackProvider.notifier).startScrubbing(),
                    onSeekEnd: () =>
                        ref.read(playbackProvider.notifier).stopScrubbing(),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    Widget buildTransportRow({
      required double height,
      required double horizontalPadding,
    }) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: Row(
          children: [
            // Previous
            PremiumSection(
              heroTag: 'player_prev_btn',
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.x7l),
                bottomLeft: Radius.circular(AppRadius.x7l),
                topRight: Radius.circular(AppRadius.lg),
                bottomRight: Radius.circular(AppRadius.lg),
              ),
              height: height,
              showShadow: false,
              useBlur: useBlur,
              forceNoBlur: true,
              backgroundColor: Colors.white.withOpacity(0.04),
              showBorder: false,
              instantPressFeedback: true,
              onTap: () {
                AppHaptics.light();
                _prevTapPulse.value++;
                _afterThisFrame(
                  () => ref.read(playbackProvider.notifier).skipPrevious(),
                );
              },
              child: ValueListenableBuilder<int>(
                valueListenable: _prevTapPulse,
                builder: (context, tick, child) {
                  return AnimatedTransportIcon(
                    asset: AppIcons.prev,
                    color: Colors.white,
                    size: AppIcons.expandedPlayerMainControl.s,
                    triggerKey: tick,
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpacing.s6),
            // Play/Pause
            Consumer(
              builder: (context, ref, child) {
                final isPlaying = ref.watch(
                  playbackProvider.select((s) => s.isPlayingHere),
                );
                final isBuffering =
                    widget.previewStyle != null &&
                    ref.watch(playbackProvider.select((s) => s.isBuffering));
                return PremiumSection(
                  heroTag: 'player_play_pause_btn',
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  height: height,
                  showShadow: false,
                  useBlur: useBlur,
                  showBorder: false,

                  forceNoBlur: true,
                  animate: true,
                  backgroundColor: isPlaying
                      ? Colors.white.withOpacity(0.04)
                      : Theme.of(context).colorScheme.primary,
                  instantPressFeedback: true,
                  onTap: () {
                    AppHaptics.medium();
                    ref.read(playbackProvider.notifier).togglePlay();
                  },
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: 1.1,
                        child: AnimatedPlayPauseIcon(
                          isPlaying: isPlaying,
                          color: isPlaying
                              ? Colors.white
                              : HSLColor.fromColor(
                                  Theme.of(context).colorScheme.primary,
                                ).withLightness(0.15).toColor(),
                          size: AppIcons.expandedPlayerPlayPauseIcon.s,
                        ),
                      ),
                      if (isBuffering)
                        SizedBox(
                          width: height * 0.7,
                          height: height * 0.7,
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
            ),
            const SizedBox(width: AppSpacing.s6),
            // Next
            PremiumSection(
              heroTag: 'player_next_btn',
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppRadius.lg),
                bottomLeft: Radius.circular(AppRadius.lg),
                topRight: Radius.circular(AppRadius.x7l),
                bottomRight: Radius.circular(AppRadius.x7l),
              ),
              height: height,
              useBlur: useBlur,
              backgroundColor: Colors.white.withOpacity(0.04),
              showShadow: false,
              forceNoBlur: true,
              showBorder: false,
              instantPressFeedback: true,
              onTap: () {
                AppHaptics.light();
                _nextTapPulse.value++;
                _afterThisFrame(
                  () => ref.read(playbackProvider.notifier).skipNext(),
                );
              },
              child: ValueListenableBuilder<int>(
                valueListenable: _nextTapPulse,
                builder: (context, tick, child) {
                  return AnimatedTransportIcon(
                    asset: AppIcons.next,
                    color: Colors.white,
                    size: AppIcons.expandedPlayerMainControl.s,
                    triggerKey: tick,
                  );
                },
              ),
            ),
          ],
        ),
      );
    }

    // Bottom utilities: shuffle / repeat / next up / lyrics.
    Widget buildUtilityRow(double horizontalPadding) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Below this width the "Next Up"/"Lyrics" labels (longer still
            // in several translations than the English strings) no longer
            // fit next to the Shuffle/Repeat cluster, so collapse them to
            // icon-only pills instead of letting the row overflow past the
            // device width.
            final bool showLabels = constraints.maxWidth >= 350;

            // The label cutoff is approximate (the labels' width depends on
            // the language and font), so a row that still comes out a few
            // dp too wide - even 0.07dp at the default 411dp phone - is
            // scaled down to fit instead of overflowing. A row that fits is
            // laid out exactly as before, spread to the full width.
            return FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: IntrinsicWidth(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Shuffle + Repeat
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(AppRadius.x5l),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.s6),

                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Consumer(
                                builder: (context, ref, child) {
                                  final isShuffle = ref.watch(
                                    playbackProvider.select((s) => s.isShuffle),
                                  );
                                  return PremiumSection(
                                    heroTag: 'nav_morph_1',
                                    height: 40,
                                    useExpanded: false,
                                    instantPressFeedback: true,
                                    showBorder: false,
                                    useBlur: useBlur,
                                    showShadow: false,
                                    // forceTransparent: true,
                                    animate: true,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s20,
                                    ),
                                    backgroundColor: isShuffle
                                        ? Colors.white.withOpacity(0.06)
                                        : Colors.transparent,
                                    forceNoBlur: true,
                                    onTap: () {
                                      AppHaptics.selection();
                                      ref
                                          .read(playbackProvider.notifier)
                                          .toggleShuffle();
                                    },
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.x5l,
                                    ),
                                    child: SvgPicture.asset(
                                      AppIcons.shuffle,
                                      colorFilter: ColorFilter.mode(
                                        isShuffle
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.5),
                                        BlendMode.srcIn,
                                      ),
                                      width: AppIcons
                                          .expandedPlayerSecondaryControl
                                          .s,
                                      height: AppIcons
                                          .expandedPlayerSecondaryControl
                                          .s,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: AppSpacing.s4),
                              // Repeat
                              Consumer(
                                builder: (context, ref, child) {
                                  final repeatMode = ref.watch(
                                    playbackProvider.select(
                                      (s) => s.repeatMode,
                                    ),
                                  );
                                  return PremiumSection(
                                    height: 40,
                                    useExpanded: false,
                                    instantPressFeedback: true,
                                    showShadow: false,
                                    useBlur: useBlur,
                                    showBorder: false,
                                    // forceTransparent: true,
                                    animate: true,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.s18,
                                    ),
                                    backgroundColor:
                                        repeatMode == RepeatMode.off
                                        ? Colors.transparent
                                        : Colors.white.withOpacity(0.06),
                                    forceNoBlur: true,
                                    onTap: () {
                                      AppHaptics.selection();
                                      ref
                                          .read(playbackProvider.notifier)
                                          .nextRepeatMode();
                                    },
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.x5l,
                                    ),
                                    child: SvgPicture.asset(
                                      repeatMode == RepeatMode.off
                                          ? AppIcons.repeat
                                          : repeatMode == RepeatMode.one
                                          ? AppIcons.repeatOne
                                          : AppIcons.repeatAll,
                                      colorFilter: repeatMode == RepeatMode.off
                                          ? ColorFilter.mode(
                                              Colors.white.withOpacity(0.5),
                                              BlendMode.srcIn,
                                            )
                                          : ColorFilter.mode(
                                              repeatMode != RepeatMode.off
                                                  ? Colors.white
                                                  : Colors.white,
                                              BlendMode.srcIn,
                                            ),
                                      // Bumped up from the shared expandedPlayerSecondaryControl size (16) --
                                      // the repeat button specifically should read larger than its siblings.
                                      width: AppIcons.miniPlayerIcon.s,
                                      height: AppIcons.miniPlayerIcon.s,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Minimum gap so the two pill groups never touch when
                      // the row is tight (spaceBetween adds any spare width).
                      const SizedBox(width: AppSpacing.s2),
                      // Next Up + Lyrics
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(AppRadius.x5l),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.s6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Next Up
                              PremiumSection(
                                height: 40,
                                useExpanded: false,
                                instantPressFeedback: true,
                                useBlur: useBlur,
                                showShadow: false,
                                heroTag: 'nav_morph_2',
                                showBorder: false,
                                forceNoBlur: true,
                                padding: EdgeInsets.symmetric(
                                  horizontal: showLabels
                                      ? AppSpacing.s16
                                      : AppSpacing.s12,
                                ),
                                onTap: () {
                                  AppHaptics.medium();
                                  showModalBottomSheet(
                                    context: context,
                                    useRootNavigator: true,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        const QueueBottomSheet(),
                                  );
                                },
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xxl,
                                ),
                                backgroundColor: Colors.white.withOpacity(0.06),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.queue,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                      width: AppIcons
                                          .expandedPlayerSecondaryControl
                                          .s,
                                      height: AppIcons
                                          .expandedPlayerSecondaryControl
                                          .s,
                                    ),
                                    if (showLabels) ...[
                                      const SizedBox(width: AppSpacing.s8),
                                      Text(
                                        l10n.nextUp,
                                        style: AppFonts.jostStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s4),
                              // Lyrics
                              PremiumSection(
                                heroTag: 'nav_morph_3',
                                height: 40,
                                useExpanded: false,
                                instantPressFeedback: true,
                                showBorder: false,
                                useBlur: useBlur,
                                showShadow: false,
                                forceNoBlur: true,
                                backgroundColor: Colors.white.withOpacity(0.06),
                                padding: EdgeInsets.symmetric(
                                  horizontal: showLabels
                                      ? AppSpacing.s16
                                      : AppSpacing.s12,
                                ),
                                onTap: () => _showLyrics(context),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xxl,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      AppIcons.lyrics,
                                      colorFilter: const ColorFilter.mode(
                                        Colors.white,
                                        BlendMode.srcIn,
                                      ),
                                      width: AppIcons
                                          .expandedPlayerSecondaryControl
                                          .s,
                                      height: AppIcons
                                          .expandedPlayerSecondaryControl
                                          .s,
                                    ),
                                    if (showLabels) ...[
                                      const SizedBox(width: AppSpacing.s8),
                                      Text(
                                        l10n.lyrics,
                                        style: AppFonts.jostStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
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
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    Widget buildPortraitArtwork() => PositionReporter(
      ancestorKey: _playerRootKey,
      onPositionChanged: (rect) {
        ref.read(playerArtworkRectProvider.notifier).set(rect);
      },
      child: HoldForPlayerStyles(
        child: GestureArtworkWithFeedback(
          song: song,
          onTap: () => visualizerCoverTap(ref, () => _showLyrics(context)),
        ),
      ),
    );

    // Immersive portrait top: art from the screen top to the title row,
    // with the top bar, lyric line and title over it.
    Widget buildImmersiveArtwork() {
      final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
      final placeholder = ColoredBox(
        color: Colors.white10,
        child: Center(
          child: Icon(
            Icons.music_note_rounded,
            color: Colors.white24,
            size: 80.s,
          ),
        ),
      );
      final staticArt = SizedBox.expand(
        child: PlayerCover(
          song: song,
          cacheWidth: (screenSize.width * dpr).round(),
          placeholder: placeholder,
        ),
      );
      final motion = ref
          .watch(animatedArtworkForSongProvider(song))
          .asData
          ?.value;
      final motionSource = motion != null && motion.hasMotion
          ? motion.bestTallMedia ?? motion.bestSquareMedia
          : null;
      return KeyedSubtree(
        key: ValueKey(song.id),
        child: ImmersiveHeroArt.decorate(
          ClipRect(
            child: AnimatedScale(
              scale: 1,
              duration: AppDurations.long1,
              curve: AppCurves.standard,
              child: AnimatedArtworkWidget(
                mediaSource: motionSource,
                staticFallback: staticArt,
                fit: BoxFit.cover,
              ),
            ),
          ),
          fadeHeight: 160 * k,
        ),
      );
    }

    Widget buildImmersiveTop() => Stack(
      fit: StackFit.expand,
      children: [
        PositionReporter(
          ancestorKey: _playerRootKey,
          onPositionChanged: (rect) {
            // The Fluid Player's morphing art is a square: the one centred
            // in this tall art, so it leaves from (and lands on) the middle
            // of the picture - the part BoxFit.cover shows in both shapes -
            // instead of a square at the top that jumps at the handoff.
            final double side = math.min(rect.width, rect.height);
            ref
                .read(playerArtworkRectProvider.notifier)
                .set(
                  Rect.fromLTWH(
                    rect.left + (rect.width - side) / 2,
                    rect.top + (rect.height - side) / 2,
                    side,
                    side,
                  ),
                );
          },
          child: GestureDetector(
            onTap: () => visualizerCoverTap(ref, () => _showLyrics(context)),
            onHorizontalDragEnd: (details) {
              final v = details.primaryVelocity ?? 0;
              if (v.abs() < 300) return;
              AppHaptics.light();
              final playback = ref.read(playbackProvider.notifier);
              v < 0 ? playback.skipNext() : playback.skipPrevious();
            },
            // ImmersiveHeroArt stays visible in immersive mode so it never flickers
            // or drops to opacity 0 on bounce / drag.
            child: HoldForPlayerStyles(
              child: ArtworkVisualizer(
                artPath: song.artPath,
                borderRadius: 0,
                fadeHeight: 160 * k,
                scenesOnly: true,
                child: RepaintBoundary(
                  child: !enableSlide
                      ? Hero(
                          tag: 'album_art',
                          flightShuttleBuilder: artworkFlightShuttle,
                          child: buildImmersiveArtwork(),
                        )
                      : buildImmersiveArtwork(),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: capWidth(
            Column(
              children: [
                fadeWithSlide(
                  scaled(
                    buildTopBar(
                      const EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        AppSpacing.s8,
                        AppSpacing.s16,
                        0,
                      ),
                    ),
                  ),
                  FluidSectionMotion.topBar,
                ),
                const Spacer(),
                if (settings.playerLyricLine)
                  Consumer(
                    builder: (context, ref, _) {
                      if (ref.watch(playerLyricLinesProvider).isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return LayoutBuilder(
                        builder: (context, box) => SizedBox(
                          height: PlayerLyricLine.rowHeight * k,
                          child: fadeWithSlide(
                            PlayerLyricLine(
                              width: box.maxWidth,
                              scale: k,
                              edgeInset: 32 * k,
                              onTap: () => _showLyrics(context),
                            ),
                            FluidSectionMotion.songInfo,
                          ),
                        ),
                      );
                    },
                  ),
                scaled(
                  fadeWithSlide(buildSongInfo(32), FluidSectionMotion.songInfo),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    Widget controls(Widget layout) => widget.previewStyle == null
        ? VisualizerControls(child: layout)
        : layout;

    final child = Scaffold(
      key: _playerRootKey,
      // In the Fluid Player the surface fill is a layer below that fades in
      // with the content, since this player is kept mounted (and would
      // otherwise cover the mini bar) while collapsed.
      backgroundColor: !enableSlide && !widget.inDesktopShell
          ? Theme.of(context).colorScheme.surface
          : Colors.transparent,
      body: Stack(
        children: [
          // Positioned so it can never size the Stack: in landscape every
          // other child is positioned, and as the only non-positioned child
          // this 0x0 probe shrank the Stack (and the whole player) to 0x0.
          if (!enableSlide && !widget.inDesktopShell)
            Positioned(
              left: 0,
              top: 0,
              child: _RouteAnimationProbe(
                onRouteAnimation: _attachRouteAnimation,
              ),
            ),
          // Skipped with the gradient on: the panel's background is already
          // opaque then, and this fill would paint over the gradient.
          if (enableSlide &&
              !showArtBackground &&
              !settings.enablePlayerGradient)
            Positioned.fill(
              child: fadeWithSlide(
                ColoredBox(color: Theme.of(context).colorScheme.surface),
                FluidSectionMotion.backgroundFill,
              ),
            ),
          // Background stack (Only active when slide gesture is disabled, since the parent panel draws it otherwise)
          if (!enableSlide && !onShellBackdrop)
            // One switcher for art and gradient, so a song without a cover
            // fades in and out instead of cutting.
            Positioned.fill(
              child: PlayerBackgroundSwitcher(
                child: showArtBackground
                    ? SizedBox.expand(
                        // Same key across songs: the art crossfades itself.
                        key: ValueKey(('art', classicBlur)),
                        child: ArtBlurBackground(
                          song: song,
                          style: classicBlur,
                          darkness: musicDarkness,
                        ),
                      )
                    : settings.enablePlayerGradient
                    ? SizedBox.expand(
                        key: const ValueKey('gradient'),
                        child: PlayerGradientBackground(
                          darkness: musicDarkness,
                          animated: settings.animatePlayerGradient,
                        ),
                      )
                    : SizedBox.expand(
                        key: const ValueKey('surface'),
                        child: ColoredBox(
                          color: Theme.of(context).colorScheme.surface,
                        ),
                      ),
              ),
            ),
          if (widget.previewStyle == null)
            Positioned.fill(child: VisualizerBackdrop(song: song)),
          if (landscape)
            Positioned.fill(
              child: controls(
                StyledLandscapeLayout(
                  style: layoutStyle,
                  song: song,
                  enableSlide: enableSlide,
                  fadeWithSlide: fadeWithSlide,
                  onShowLyrics: () => _showLyrics(context),
                  onShowOptions: () =>
                      _showMoreOptionsBottomSheet(context, ref),
                  onShowSongInfo: () => showNowPlayingSongSheet(
                    context: context,
                    ref: ref,
                    song: song,
                    enableSlide: enableSlide,
                  ),
                  onShowQueue: () => _showQueue(context),
                ),
              ),
            )
          else if (layoutStyle != PlayerLayoutStyle.classic)
            Positioned.fill(
              child: controls(
                StyledPlayerLayout(
                  style: layoutStyle,
                  song: song,
                  playerRootKey: _playerRootKey,
                  enableSlide: enableSlide,
                  fadeWithSlide: fadeWithSlide,
                  onShowLyrics: () => _showLyrics(context),
                  onShowOptions: () =>
                      _showMoreOptionsBottomSheet(context, ref),
                  onShowSongInfo: () => showNowPlayingSongSheet(
                    context: context,
                    ref: ref,
                    song: song,
                    enableSlide: enableSlide,
                  ),
                  onShowQueue: () => _showQueue(context),
                ),
              ),
            )
          else
            controls(
              SafeArea(
                top: !immersive,
                child: Column(
                  children: [
                    if (immersive)
                      Expanded(child: buildImmersiveTop())
                    else ...[
                      // Top Bar
                      capWidth(
                        fadeWithSlide(
                          scaled(
                            buildTopBar(
                              const EdgeInsets.fromLTRB(
                                AppSpacing.s16,
                                AppSpacing.s8,
                                AppSpacing.s16,
                                0,
                              ),
                            ),
                          ),
                          FluidSectionMotion.topBar,
                        ),
                      ),

                      // Large Album Art. The largest square that fits: a
                      // Column + AspectRatio here always took the full width, so
                      // on short (16:9) windows the controls overflowed below.
                      Expanded(
                        child: capWidth(
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.s20 * k,
                            ),
                            child: !settings.playerLyricLine
                                ? LayoutBuilder(
                                    builder: (context, box) => Center(
                                      child: SizedBox.square(
                                        dimension: math.min(
                                          box.maxWidth,
                                          box.maxHeight,
                                        ),
                                        child: buildPortraitArtwork(),
                                      ),
                                    ),
                                  )
                                : Consumer(
                                    builder: (context, ref, _) {
                                      final hasLine = ref
                                          .watch(playerLyricLinesProvider)
                                          .isNotEmpty;
                                      // The cover makes room for the line as it
                                      // appears instead of jumping.
                                      return TweenAnimationBuilder<double>(
                                        tween: Tween(end: hasLine ? 1.0 : 0.0),
                                        duration: const Duration(
                                          milliseconds: 320,
                                        ),
                                        curve: AppCurves.standard,
                                        builder: (context, reveal, _) => LayoutBuilder(
                                          builder: (context, box) {
                                            final room =
                                                PlayerLyricLine.rowHeight *
                                                k *
                                                reveal;
                                            final dimension = math.max(
                                              0.0,
                                              math.min(
                                                box.maxWidth,
                                                box.maxHeight - room,
                                              ),
                                            );
                                            return Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  SizedBox.square(
                                                    dimension: dimension,
                                                    child:
                                                        buildPortraitArtwork(),
                                                  ),
                                                  SizedBox(
                                                    width: dimension,
                                                    height: room,
                                                    child: reveal <= 0
                                                        ? null
                                                        : OverflowBox(
                                                            alignment: Alignment
                                                                .topCenter,
                                                            maxHeight:
                                                                PlayerLyricLine
                                                                    .rowHeight *
                                                                k,
                                                            child: Opacity(
                                                              opacity: reveal,
                                                              child: fadeWithSlide(
                                                                PlayerLyricLine(
                                                                  width:
                                                                      dimension,
                                                                  scale: k,
                                                                  // Title starts 32 in
                                                                  // (scaled); the cover
                                                                  // 20 plus its centring.
                                                                  edgeInset:
                                                                      32 * k -
                                                                      (20 * k +
                                                                          (box.maxWidth -
                                                                                  dimension) /
                                                                              2),
                                                                  onTap: () =>
                                                                      _showLyrics(
                                                                        context,
                                                                      ),
                                                                ),
                                                                FluidSectionMotion
                                                                    .songInfo,
                                                              ),
                                                            ),
                                                          ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),
                    ],

                    capWidth(
                      scaled(
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!immersive)
                              fadeWithSlide(
                                buildSongInfo(32),
                                FluidSectionMotion.songInfo,
                              ),
                            const SizedBox(height: AppSpacing.s32),
                            fadeWithSlide(
                              buildSeekBar(28),
                              FluidSectionMotion.seekBar,
                            ),
                            const SizedBox(height: AppSpacing.s24),
                            fadeWithSlide(
                              buildTransportRow(
                                height: 80,
                                horizontalPadding: 24,
                              ),
                              FluidSectionMotion.transportRow,
                            ),
                            const SizedBox(height: AppSpacing.s24),
                            fadeWithSlide(
                              settings.segmentedUtilityButtons
                                  ? SegmentedUtilityRow(
                                      height: 56,
                                      horizontalPadding: 24,
                                      useBlur: useBlur,
                                      onLyrics: () => _showLyrics(context),
                                    )
                                  : buildUtilityRow(24),
                              FluidSectionMotion.utilityRow,
                            ),
                            const SizedBox(height: AppSpacing.s32),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );

    final mainContent = enableSlide || UiUtils.isDesktop
        ? child
        : GestureDetector(
            onVerticalDragEnd: (details) {
              final v = details.primaryVelocity ?? 0.0;
              // TODO(temp): remove temporary musicbar motion capture.
              MusicBarMotionLog.logInstantAction(
                kind: 'classic_expanded_drag_close',
                outcome: v > 300 ? 'collapse' : 'stay',
                startProgress: 1.0,
                velocity: v,
              );
              if (v > 300) {
                AppHaptics.medium();
                Navigator.of(context).pop();
              }
            },
            child: child,
          );

    // The Fluid Player lives inside the main screen's route and stays mounted
    // while collapsed; AndroidMainScreen's own PopScope already collapses it
    // on back, so registering a second handler here would only double-fire.
    if (widget.inDesktopShell) {
      return DesktopPlayerScope(
        usesShellBackdrop: onShellBackdrop,
        child: SeekBufferingScope(child: mainContent),
      );
    }
    if (widget.previewStyle != null) return mainContent;
    final liveContent = SeekBufferingScope(child: mainContent);
    if (enableSlide) return liveContent;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (ref.read(visualizerFullScreenProvider).isOn) {
          ref.read(visualizerFullScreenProvider.notifier).exit();
          return;
        }
        final canPopNav = Navigator.of(context).canPop();
        if (canPopNav) {
          Navigator.of(context).pop();
        }
      },
      child: liveContent,
    );
  }
}

/// Reports the enclosing route's animation to [onRouteAnimation]. The
/// ModalRoute.of dependency lives here, so a route change above the player
/// rebuilds only this empty widget.
class _RouteAnimationProbe extends StatefulWidget {
  final ValueChanged<Animation<double>?> onRouteAnimation;

  const _RouteAnimationProbe({required this.onRouteAnimation});

  @override
  State<_RouteAnimationProbe> createState() => _RouteAnimationProbeState();
}

class _RouteAnimationProbeState extends State<_RouteAnimationProbe> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.onRouteAnimation(ModalRoute.of(context)?.animation);
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

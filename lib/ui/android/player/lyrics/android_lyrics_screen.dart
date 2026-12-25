import 'package:looper_player/ui/android/player/close_without_song.dart';
import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/core/services/orientation_policy.dart';
import 'package:looper_player/ui/widgets/common/player_scale.dart';
import 'package:looper_player/ui/android/player/lyrics/lyrics_route.dart';
import 'package:looper_player/ui/android/player/lyrics/lyrics_screen_style.dart';
import 'package:looper_player/ui/android/player/lyrics/lyrics_styled_chrome.dart';
import 'dart:io';
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:looper_player/core/utils/song_metadata.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:looper_player/features/playback/presentation/widgets/lyrics/advanced_lyric_line/advanced_lyric_line.dart'
    show activeLyricsIsWhite;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/playback/presentation/screens/lyrics_view.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/android/widgets/premium_section.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/ui/widgets/player/animated_play_pause_icon.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/ui/widgets/common/scrolling_text.dart';
import 'package:looper_player/core/services/screen_awake.dart';
import 'package:looper_player/ui/widgets/player/fluid_background.dart';
import 'package:looper_player/features/playback/presentation/providers/lyrics/lyrics_notifier.dart';
import 'package:looper_player/ui/widgets/player/premium_progress_bar.dart';
import 'package:looper_player/ui/android/player/lyrics/widgets/android_lyrics_menu_sheet.dart';
import 'package:looper_player/ui/android/player/lyrics/widgets/lyrics_selection_toolbar.dart';
import 'package:looper_player/ui/android/player/lyrics/widgets/lyrics_gestures_tutorial_sheet.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/player/player_gradient/animated_player_gradient.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/services/system_navigation_bar.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/ui/android/player/expanded/player_lyric_line.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/ui/android/player/expanded/favorite_button.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/ui/android/player/expanded/styled_player_layout.dart'
    show
        PlayerLayoutStyle,
        LyricsArcControls,
        LyricsLinearSeekRow,
        cardAccentBackgroundColor,
        nowPlayingBackground;

class AndroidLyricsScreen extends ConsumerStatefulWidget {
  final LyricsScreenStyle? previewStyle;
  const AndroidLyricsScreen({super.key, this.previewStyle});

  @override
  ConsumerState<AndroidLyricsScreen> createState() =>
      _AndroidLyricsScreenState();
}

class _AndroidLyricsScreenState extends ConsumerState<AndroidLyricsScreen>
    with WidgetsBindingObserver {
  bool _delayCompleted = false;
  Timer? _delayTimer;
  Animation<double>? _routeAnimation;
  CurvedAnimation? _bgFadeAnim;

  // True while the route is fading out. Drives only the TickerMode wrappers
  // below, so closing never rebuilds the screen or swaps its background -
  // the background and lyrics just freeze where they are and fade.
  final ValueNotifier<bool> _exiting = ValueNotifier<bool>(false);

  // Whether this screen last asked for the navigation bar to be hidden.
  bool _navBarHidden = false;
  // A close waiting for the navigation bar to come back (see [_close]).
  bool _closePending = false;
  Timer? _closeFallbackTimer;

  // Manual scroll & bottom controller states
  bool _showController = true;
  Timer? _hideTimer;

  // Largest bottom inset seen, so the controls keep their spacing while
  // they slide back in and the navigation bar is still reappearing.
  double _navBarInset = 0;
  Orientation? _insetOrientation;

  // Independent tap pulses for the prev/next transport icons so tapping one
  // never replays the other's "pop" animation (each button owns its own key).
  final ValueNotifier<int> _prevTapPulse = ValueNotifier<int>(0);
  final ValueNotifier<int> _nextTapPulse = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    if (widget.previewStyle != null) {
      _delayCompleted = true;
      return;
    }
    _rotates = true;
    OrientationPolicy.lyricsShown();
    WidgetsBinding.instance.addObserver(this);
    _enableWakelock();

    _delayTimer = Timer(const Duration(seconds: 1), () {
      // Closed within the first second: don't bring in the heavy
      // background (or the tutorial) during the fade-out.
      if (mounted && !_exiting.value) {
        setState(() {
          _delayCompleted = true;
        });
        _maybeShowGesturesTutorial();
      }
    });

    _resetHideTimer(const Duration(seconds: 3));

    // Reset manual scroll provider when opening lyrics screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(lyricsManualScrollProvider.notifier).set(false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.previewStyle != null) return;
    // Landscape: both system bars hidden (follows rotation, since this
    // depends on the orientation).
    SystemNavigationBar.setFullscreen(
      this,
      MediaQuery.orientationOf(context) == Orientation.landscape,
    );
    final route = ModalRoute.of(context);
    if (route != null && route.animation != _routeAnimation) {
      _routeAnimation?.removeStatusListener(_onRouteAnimationStatusChanged);
      _bgFadeAnim?.dispose();
      _routeAnimation = route.animation;
      _bgFadeAnim = _routeAnimation == null
          ? null
          : CurvedAnimation(
              parent: _routeAnimation!,
              curve: const Interval(0.0, 0.55, curve: AppCurves.easeOut),
            );
      _routeAnimation?.addStatusListener(_onRouteAnimationStatusChanged);
    }
  }

  void _onRouteAnimationStatusChanged(AnimationStatus status) {
    _exiting.value = status == AnimationStatus.reverse;
    // Fallback for pops that skip [_close] (e.g. from a sheet); a no-op
    // when [_close] already brought the bar back.
    if (status == AnimationStatus.reverse) _setNavBarHidden(false);
  }

  void _setNavBarHidden(bool hidden) {
    if (widget.previewStyle != null) return;
    if (_navBarHidden == hidden) return;
    _navBarHidden = hidden;
    SystemNavigationBar.setHidden(hidden);
  }

  /// Pops this screen. If the navigation bar is hidden, it's brought back
  /// first and the pop waits for the new insets (or a short timeout), so
  /// the inset change - which relayouts this screen and the player below -
  /// lands before the fade-out instead of in the middle of it.
  void _close() {
    if (_closePending || !mounted) return;
    // Fullscreen keeps the bars hidden either way: no inset change to wait for.
    if (!_navBarHidden || SystemNavigationBar.isFullscreen) {
      Navigator.of(context).pop();
      return;
    }
    _closePending = true;
    _setNavBarHidden(false);
    _closeFallbackTimer = Timer(
      const Duration(milliseconds: 150),
      _finishPendingClose,
    );
  }

  void _finishPendingClose() {
    if (!_closePending) return;
    _closePending = false;
    _closeFallbackTimer?.cancel();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void didChangeMetrics() {
    if (!_closePending) return;
    // Pop on the frame after the new insets are laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) => _finishPendingClose());
  }

  /// Counted in [OrientationPolicy] (not for a style picker preview).
  bool _rotates = false;

  @override
  void dispose() {
    if (_rotates) OrientationPolicy.lyricsHidden();
    WidgetsBinding.instance.removeObserver(this);
    _delayTimer?.cancel();
    _hideTimer?.cancel();
    _closeFallbackTimer?.cancel();
    SystemNavigationBar.setHidden(false);
    SystemNavigationBar.setFullscreen(this, false);
    _routeAnimation?.removeStatusListener(_onRouteAnimationStatusChanged);
    _bgFadeAnim?.dispose();
    _disableWakelock();
    _prevTapPulse.dispose();
    _nextTapPulse.dispose();
    _exiting.dispose();
    super.dispose();
  }

  void _enableWakelock() => ScreenAwake.set(this, true);

  void _disableWakelock() => ScreenAwake.set(this, false);

  void _maybeShowGesturesTutorial() {
    if (!mounted) return;
    if (ref.read(settingsProvider).lyricsGestureTutorialSeen) return;
    showLyricsGesturesTutorial(context, ref);
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _onUserScrolled() {
    if (!mounted) return;
    ref.read(lyricsManualScrollProvider.notifier).set(true);
    if (!_showController) _setControllerVisible(true);
    _resetHideTimer();
  }

  /// Shows/hides the bottom controls, and the system navigation bar with
  /// them. The bar is only hidden while this screen is on top, so a sheet or
  /// page opened over it never loses its navigation.
  void _setControllerVisible(bool visible) {
    setState(() => _showController = visible);
    final isOnTop = ModalRoute.of(context)?.isCurrent ?? true;
    _setNavBarHidden(!visible && isOnTop && !_closePending);
  }

  DateTime _lastHideTimerReset = DateTime.fromMillisecondsSinceEpoch(0);

  void _resetHideTimer([Duration duration = const Duration(seconds: 4)]) {
    // Called from a ScrollNotification listener, which fires many times a
    // second during a drag/fling - coalesce to at most one Timer
    // cancel+recreate per 200ms instead of one per scroll delta. Safe: as
    // long as scrolling keeps generating events at least that often (true
    // of any active scroll), the still-pending timer from the last real
    // reset has well over 200ms left, so this can never fire early - it
    // only ever pushes the hide out a little later than the theoretical
    // "exactly on the last event" deadline, never sooner.
    final now = DateTime.now();
    if (_hideTimer != null &&
        now.difference(_lastHideTimerReset) <
            const Duration(milliseconds: 200)) {
      return;
    }
    _lastHideTimerReset = now;
    _hideTimer?.cancel();
    _hideTimer = Timer(duration, () {
      if (mounted) _setControllerVisible(false);
    });
  }

  Widget _buildHeroTextShuttle(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    final Hero fromHero = fromHeroContext.widget as Hero;
    final Hero toHero = toHeroContext.widget as Hero;

    final isArtist =
        fromHero.tag == 'song_artist' || toHero.tag == 'song_artist';
    final playback = ref.read(playbackProvider);
    final song = playback.currentSong;
    if (song == null) return const SizedBox.shrink();

    final text = isArtist
        ? artistAlbumLabel(
            song,
            context.l10n,
            showAlbum: ref.read(settingsProvider).showAlbumNextToArtist,
          )
        : song.title;

    final fallbackFrom = isArtist
        ? AppFonts.jostStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 16,
          )
        : AppFonts.jostStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          );

    final fallbackTo = isArtist
        ? AppFonts.jostStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 12,
          )
        : AppFonts.jostStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          );

    // Each end's style as drawn, including the player's low-density scale,
    // so the flight starts and lands exactly on the real text.
    TextStyle scaled(TextStyle style, BuildContext heroContext) {
      final double k = PlayerScale.of(heroContext);
      if (k == 1.0) return style;
      return style.copyWith(
        fontSize: (style.fontSize ?? 14) * k,
        letterSpacing: style.letterSpacing == null
            ? null
            : style.letterSpacing! * k,
      );
    }

    final fromStyle = scaled(
      heroTextStyle(fromHeroContext, fallbackFrom),
      fromHeroContext,
    );
    final toStyle = scaled(
      heroTextStyle(toHeroContext, fallbackTo),
      toHeroContext,
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final lerpValue = flightDirection == HeroFlightDirection.push
            ? animation.value
            : 1.0 - animation.value;

        // Natural size, clipped at the flight's edge like the ScrollingText
        // at both ends. (A scale-down FittedBox shrank long "Artist • Album"
        // labels mid-flight, then they snapped back to full size on landing
        // - the flicker.)
        return Material(
          type: MaterialType.transparency,
          child: ClipRect(
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              minWidth: 0,
              maxWidth: double.infinity,
              child: Text(
                text,
                style: TextStyle.lerp(fromStyle, toStyle, lerpValue),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
              ),
            ),
          ),
        );
      },
    );
  }

  /// With Follow Now Playing Background on there's no dark band behind the
  /// controls, so the lyrics themselves fade out over them, and back in as
  /// the controls hide. Always a ShaderMask so toggling never rebuilds the
  /// lyrics below it.
  Widget _fadeUnderControls(
    BuildContext context,
    AppSettings settings,
    double controllerHeight,
    Widget lyrics,
  ) {
    if (settings.lyricsOwnBackground) return lyrics;
    // The lyrics area ends at the safe area; the controls start above that.
    final double fade = controllerHeight - MediaQuery.paddingOf(context).bottom;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: _showController ? 1.0 : 0.0),
      duration: AppDurations.medium2,
      curve: AppCurves.inOut,
      child: lyrics,
      builder: (context, t, child) => ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) {
          final double h = math.max(rect.height, 1);
          final double top = ((h - fade) / h).clamp(0.0, 1.0);
          final double end = ((h - fade * 0.4) / h).clamp(top, 1.0);
          final Color gone = Colors.white.withValues(alpha: 1 - t);
          return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.white, gone, gone],
            stops: [0, top, end, 1],
          ).createShader(rect);
        },
        child: child,
      ),
    );
  }

  /// The top of the screen. While the controls show: close, the lyrics
  /// source and the menu, with the song under them. When they hide, that bar
  /// goes, the song row moves up and a favorite button takes the menu's spot.
  Widget _buildHeader(
    BuildContext context,
    Song song,
    bool showAlbum,
    PlayerLayoutStyle style,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final bool showBar = _showController;

    Widget circle({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) => Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.white.withValues(alpha: 0.08),
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            AppHaptics.light();
            onTap();
          },
          child: SizedBox(
            width: 56.s,
            height: 44.s,
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );

    final topBar = Padding(
      key: const ValueKey('lyrics_top_bar'),
      padding: const EdgeInsets.only(bottom: AppSpacing.s18),
      child: Row(
        children: [
          circle(
            icon: LucideIcons.chevronDown,
            label: MaterialLocalizations.of(context).closeButtonTooltip,
            onTap: _close,
          ),
          // Gaps keep the three pills from touching.
          const SizedBox(width: AppSpacing.s10),
          const Expanded(child: Center(child: _LyricsSourceChip())),
          const SizedBox(width: AppSpacing.s10),
          circle(
            icon: LucideIcons.ellipsisVertical,
            label: l10n.lyrics,
            onTap: () {
              _resetHideTimer();
              showLyricsMenuBottomSheet(context, ref, song);
            },
          ),
        ],
      ),
    );

    // The cover's corners echo the Now Playing style's artwork.
    final BorderRadius artRadius = switch (style) {
      PlayerLayoutStyle.arc => BorderRadius.circular(10.s),
      PlayerLayoutStyle.card ||
      PlayerLayoutStyle.studio => BorderRadius.circular(5.s),
      PlayerLayoutStyle.vista ||
      PlayerLayoutStyle.immersive => BorderRadius.zero,
      PlayerLayoutStyle.disc => BorderRadius.circular(28.s),
      PlayerLayoutStyle.asymmetric => BorderRadius.circular(12.s),
      PlayerLayoutStyle.fullbleed => BorderRadius.circular(7.s),
      PlayerLayoutStyle.capsule => BorderRadius.circular(18.s),
      PlayerLayoutStyle.m3wavy => BorderRadius.circular(16.s),
      PlayerLayoutStyle.m3scallop ||
      PlayerLayoutStyle.m3clover ||
      PlayerLayoutStyle.m3burst => BorderRadius.circular(20.s),
      PlayerLayoutStyle.classic => BorderRadius.circular(14.s),
    };

    final songRow = Row(
      children: [
        Hero(
          tag: 'album_art',
          flightShuttleBuilder: artworkFlightShuttle,
          child: ClipRRect(
            borderRadius: artRadius,
            child: OptimizedImage(
              imagePath: song.artPath,
              width: 56.s,
              height: 56.s,
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'song_title',
                flightShuttleBuilder: _buildHeroTextShuttle,
                child: ScrollingText(
                  text: song.title,
                  style: AppFonts.jostStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              Hero(
                tag: 'song_artist',
                flightShuttleBuilder: _buildHeroTextShuttle,
                child: ScrollingText(
                  text: artistAlbumLabel(
                    song,
                    context.l10n,
                    showAlbum: showAlbum,
                  ),
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.62),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: AppDurations.medium1,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(scale: a, child: child),
          ),
          child: showBar
              ? const SizedBox(key: ValueKey('no_fav'), width: 0)
              : SizedBox(
                  key: const ValueKey('fav'),
                  width: 48,
                  height: 48,
                  child: FavoriteButtonWithGlow(
                    song: song,
                    ref: ref,
                    useBlur: false,
                  ),
                ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s22,
        AppSpacing.s20,
        AppSpacing.s16,
      ),
      child: Column(
        children: [
          AnimatedSize(
            duration: AppDurations.medium3,
            curve: AppCurves.inOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: AppDurations.medium1,
              child: showBar
                  ? topBar
                  : const SizedBox(
                      key: ValueKey('no_top_bar'),
                      width: double.infinity,
                    ),
            ),
          ),
          songRow,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showAlbum = watchShowAlbum(ref);
    final l10n = AppLocalizations.of(context)!;
    // The inset drops to 0 while the navigation bar is hidden (or still
    // coming back); keep the last real value unless the orientation changed,
    // where the bar may have moved to the side.
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final orientation = MediaQuery.orientationOf(context);
    if (bottomInset > 0 || orientation != _insetOrientation) {
      _navBarInset = bottomInset;
      _insetOrientation = orientation;
    }

    final song = ref.watch(playbackProvider.select((s) => s.currentSong));
    if (song == null && widget.previewStyle == null) {
      closePageWithoutSong(context, ref);
    }
    final isManualScroll = ref.watch(lyricsManualScrollProvider);
    // The re-sync button itself should only appear once the active line has
    // actually scrolled out of view - not on every scroll touch regardless
    // of whether the current line is still sitting right there on screen.
    final activeLineVisible = ref.watch(lyricsActiveLineVisibleProvider);
    final showResync = isManualScroll && !activeLineVisible;
    final settings = ref.watch(settingsProvider);
    // The seek bar and transport follow the Now Playing style.
    final style = PlayerLayoutStyle.fromSetting(settings.playerStyle);
    final lyricsStyle =
        widget.previewStyle ??
        LyricsScreenStyle.fromSetting(settings.lyricsStyle);
    final bool isCustomLyricsStyle =
        lyricsStyle != LyricsScreenStyle.classic &&
        lyricsStyle != LyricsScreenStyle.arc;
    final bool isCompactHeight = Responsive.isShort(MediaQuery.sizeOf(context));
    final landscapeLayout = ref.watch(lyricsLandscapeLayoutProvider);
    final bool hideLandscapeControls =
        isCompactHeight && landscapeLayout == LyricsLandscapeLayout.lyricsOnly;
    final bool isSideLandscape =
        isCompactHeight &&
        lyricsStyle.isSideLandscape &&
        !hideLandscapeControls;
    final bool isRightControls =
        isSideLandscape &&
        landscapeLayout == LyricsLandscapeLayout.rightControls;
    final bool isBottomLandscape =
        isCompactHeight &&
        (!lyricsStyle.isSideLandscape || hideLandscapeControls);
    final double screenW = MediaQuery.sizeOf(context).width;
    final double bottomControllerHeight = isCompactHeight ? 220.s : 350.s;
    final Widget? customBg = buildLyricsStyledBackground(
      context,
      lyricsStyle,
      isLandscape: isCompactHeight,
    );

    if (song == null) return const SizedBox.shrink();

    Widget buildLyricsBody({double? horizontalPadding}) => Stack(
      children: [
        Positioned.fill(
          child: ValueListenableBuilder<bool>(
            valueListenable: _exiting,
            builder: (context, exiting, child) =>
                TickerMode(enabled: !exiting, child: child!),
            child: isSideLandscape || hideLandscapeControls
                ? LyricsEntrance(
                    child: RepaintBoundary(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding ?? 0,
                        ),
                        child: LyricsView(previewStyle: widget.previewStyle),
                      ),
                    ),
                  )
                : _fadeUnderControls(
                    context,
                    settings,
                    isBottomLandscape ? 120.s : bottomControllerHeight,
                    LyricsEntrance(
                      child: RepaintBoundary(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding ?? 0,
                          ),
                          child: LyricsView(previewStyle: widget.previewStyle),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        if (settings.playerLyricLine && !isSideLandscape)
          Positioned.fill(
            child: PlayerLyricLineLanding(horizontalPadding: 24.s),
          ),
      ],
    );

    final Widget sideColumn = SizedBox(
      width: 290,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lyricsStyle == LyricsScreenStyle.poster)
            Expanded(
              child: buildLyricsStyledHeader(
                context: context,
                ref: ref,
                style: lyricsStyle,
                song: song,
                showAlbum: showAlbum,
                onClose: _close,
                onOpenMenu: () {
                  _resetHideTimer();
                  showLyricsMenuBottomSheet(context, ref, song);
                },
                onInteract: _resetHideTimer,
                isLandscape: true,
              ),
            )
          else ...[
            if (isCustomLyricsStyle)
              buildLyricsStyledHeader(
                context: context,
                ref: ref,
                style: lyricsStyle,
                song: song,
                showAlbum: showAlbum,
                onClose: _close,
                onOpenMenu: () {
                  _resetHideTimer();
                  showLyricsMenuBottomSheet(context, ref, song);
                },
                onInteract: _resetHideTimer,
                isLandscape: true,
              )
            else
              _buildHeader(context, song, showAlbum, style),
            const Spacer(),
            if (isCustomLyricsStyle)
              buildLyricsStyledControls(
                context: context,
                ref: ref,
                style: lyricsStyle,
                song: song,
                bottomPadding: 0,
                onInteract: _resetHideTimer,
                onOpenMenu: () {
                  _resetHideTimer();
                  showLyricsMenuBottomSheet(context, ref, song);
                },
                isLandscape: true,
              )
            else
              LyricsLinearSeekRow(),
          ],
        ],
      ),
    );

    final mainContent = isSideLandscape
        ? Padding(
            padding: lyricsStyle == LyricsScreenStyle.poster
                ? (isRightControls
                      ? const EdgeInsets.fromLTRB(
                          AppSpacing.s24,
                          0,
                          0,
                          AppSpacing.s16,
                        )
                      : const EdgeInsets.fromLTRB(
                          0,
                          0,
                          AppSpacing.s24,
                          AppSpacing.s16,
                        ))
                : (isRightControls
                      ? const EdgeInsets.fromLTRB(
                          AppSpacing.s24,
                          AppSpacing.s18,
                          44,
                          AppSpacing.s16,
                        )
                      : const EdgeInsets.fromLTRB(
                          44,
                          AppSpacing.s18,
                          AppSpacing.s24,
                          AppSpacing.s16,
                        )),
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollUpdateNotification &&
                    notification.dragDetails != null) {
                  _onUserScrolled();
                } else if (notification is ScrollStartNotification &&
                    notification.dragDetails != null) {
                  _onUserScrolled();
                } else if (notification is UserScrollNotification &&
                    notification.direction != ScrollDirection.idle) {
                  _onUserScrolled();
                }
                return false;
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: isRightControls
                    ? [
                        Expanded(child: buildLyricsBody()),
                        const SizedBox(width: AppSpacing.s28),
                        sideColumn,
                      ]
                    : [
                        sideColumn,
                        const SizedBox(width: AppSpacing.s28),
                        Expanded(child: buildLyricsBody()),
                      ],
              ),
            ),
          )
        : SafeArea(
            top: !isCustomLyricsStyle,
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollUpdateNotification) {
                  if (notification.dragDetails != null) {
                    _onUserScrolled();
                  }
                } else if (notification is ScrollStartNotification) {
                  if (notification.dragDetails != null) {
                    _onUserScrolled();
                  }
                } else if (notification is UserScrollNotification) {
                  if (notification.direction != ScrollDirection.idle) {
                    _onUserScrolled();
                  }
                }
                return false;
              },
              child: Column(
                children: [
                  if (isCustomLyricsStyle)
                    AnimatedOpacity(
                      opacity: _showController ? 1.0 : 0.2,
                      duration: AppDurations.medium1,
                      child: buildLyricsStyledHeader(
                        context: context,
                        ref: ref,
                        style: lyricsStyle,
                        song: song,
                        showAlbum: showAlbum,
                        onClose: _close,
                        onOpenMenu: () {
                          _resetHideTimer();
                          showLyricsMenuBottomSheet(context, ref, song);
                        },
                        onInteract: _resetHideTimer,
                        isLandscape: isCompactHeight,
                        compactTopOnly: hideLandscapeControls,
                      ),
                    )
                  else
                    _buildHeader(context, song, showAlbum, style),
                  Expanded(
                    child: buildLyricsBody(
                      horizontalPadding: isBottomLandscape
                          ? screenW * 0.08
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          );

    final lyricsDarkness = settings.lyricsDarkness.isNaN
        ? 0.55
        : settings.lyricsDarkness;

    // The gradients show from the first frame as a still (cheap: one
    // low-res paint), so entering from the gradient player never flashes
    // black; only motion, artwork colors and the blur wait for the delay.
    final showAmbientBg =
        settings.enableLyricsGradient &&
        settings.ambientColorBackground &&
        song.artPath != null;

    final showBlurredArtworkBg =
        _delayCompleted &&
        (!settings.enableLyricsGradient || !settings.ambientColorBackground) &&
        settings.blurredArtworkForLyrics &&
        song.artPath != null;

    // The Card player's accent-dark ground, when no artwork background
    // replaces it.
    final showCardBg =
        style == PlayerLayoutStyle.card &&
        !showAmbientBg &&
        !showBlurredArtworkBg;

    final showAccentGradientBg =
        settings.enableLyricsGradient &&
        !showAmbientBg &&
        !showBlurredArtworkBg &&
        !showCardBg;

    // Dynamic Color Active Line off: white stands in for the accent on the
    // lyrics and controls (not the background, whose gradient uses it).
    final ThemeData baseTheme = Theme.of(context);
    final ThemeData foregroundTheme = activeLyricsIsWhite(settings)
        ? baseTheme.copyWith(
            colorScheme: baseTheme.colorScheme.copyWith(
              primary: Colors.white,
              onPrimary: Colors.black,
            ),
          )
        : baseTheme;

    // Plain fill -> real background: a short fade in.
    const transitionDuration = Duration(milliseconds: 700);

    return PopScope(
      // System back goes through [_close] too while the navigation bar is
      // hidden, so the bar is back before the fade-out starts.
      canPop: !_navBarHidden,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: GestureDetector(
        onVerticalDragEnd: (details) {
          if (details.primaryVelocity! > 300) {
            AppHaptics.medium();
            _close();
          }
        },
        onTap: () {
          _setControllerVisible(!_showController);
          if (_showController) {
            _resetHideTimer();
          } else {
            _hideTimer?.cancel();
          }
        },
        child: Scaffold(
          body: Stack(
            children: [
              // Background Layer: AnimatedSwitcher smoothly transitions between fallback static background and the dynamic fluid background
              // Closing keeps whatever background is showing and only
              // pauses it, instead of swapping in a new one on the first
              // frame of the fade-out.
              Positioned.fill(
                child: () {
                  final bg = ValueListenableBuilder<bool>(
                    valueListenable: _exiting,
                    builder: (context, exiting, child) =>
                        TickerMode(enabled: !exiting, child: child!),
                    child: Builder(
                      builder: (context) {
                        if (customBg != null) return customBg;
                        if (!settings.lyricsOwnBackground) {
                          return nowPlayingBackground(
                            context,
                            ref,
                            song,
                            style,
                          );
                        }
                        return AnimatedSwitcher(
                          duration: transitionDuration,
                          transitionBuilder: frozenFadeTransition,
                          child: showAmbientBg
                              // Ambient Color Background: the animated gradient in the
                              // artwork's colors. One stable key so a song change
                              // cross-fades colors inside it instead of restarting
                              // the motion.
                              ? AnimatedPlayerGradient(
                                  key: const ValueKey('ambient_bg'),
                                  // Theme colors first, cross-faded to the
                                  // artwork's once the delay is over.
                                  artwork: _delayCompleted
                                      ? artImage(song.artPath!)
                                      : null,
                                  darkness: lyricsDarkness,
                                  // Still unless Animated Gradient is on.
                                  animate:
                                      _delayCompleted &&
                                      settings.animatePlayerGradient,
                                )
                              : (showBlurredArtworkBg
                                    ? RepaintBoundary(
                                        key: ValueKey(
                                          'blurred_art_bg_${song.path}',
                                        ),
                                        child: Stack(
                                          children: [
                                            Positioned.fill(
                                              child: ImageFiltered(
                                                imageFilter: ImageFilter.blur(
                                                  sigmaX:
                                                      settings.lyricsBlurSigma,
                                                  sigmaY:
                                                      settings.lyricsBlurSigma,
                                                ),
                                                child: Image(
                                                  image: ResizeImage(
                                                    artImage(song.artPath!),
                                                    width: 100,
                                                    height: 100,
                                                  ),
                                                  fit: BoxFit.cover,
                                                  filterQuality:
                                                      FilterQuality.low,
                                                  gaplessPlayback: true,
                                                  errorBuilder: (_, _, _) =>
                                                      const SizedBox.shrink(),
                                                ),
                                              ),
                                            ),
                                            Positioned.fill(
                                              child: Container(
                                                color: Colors.black.withValues(
                                                  alpha: lyricsDarkness,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : (showAccentGradientBg
                                          // Same radial accent gradient as the player, with
                                          // lyricsDarkness as its darkness layer.
                                          // Moves only when Animated Gradient is
                                          // on (it used to always animate here).
                                          ? AnimatedPlayerGradient(
                                              key: const ValueKey(
                                                'gradient_bg',
                                              ),
                                              darkness: lyricsDarkness,
                                              animate:
                                                  _delayCompleted &&
                                                  settings
                                                      .animatePlayerGradient,
                                            )
                                          : Container(
                                              key: ValueKey(
                                                showCardBg
                                                    ? 'card_bg'
                                                    : 'static_bg',
                                              ),
                                              color: showCardBg
                                                  ? cardAccentBackgroundColor(
                                                      settings.accent,
                                                    )
                                                  : Theme.of(
                                                      context,
                                                    ).colorScheme.surface,
                                            ))),
                        );
                      },
                    ),
                  );
                  // Hero-safe: freeze only the background while lyricsRoute fades
                  // in/out, keeping all Hero widgets live.
                  final bgFade = _bgFadeAnim;
                  if (widget.previewStyle != null || bgFade == null) return bg;
                  return FrozenByAnimations(animations: [bgFade], child: bg);
                }(),
              ),
              // Foreground Content Layer: Kept outside of AnimatedSwitcher to prevent state/scroll resets
              Theme(
                data: foregroundTheme,
                child: Positioned.fill(child: mainContent),
              ),

              // Share-selection toolbar: floats in once the user long-presses
              // a lyric line to start picking lines for a share card.
              Positioned(
                top: MediaQuery.of(context).padding.top + 100.s,
                left: 0,
                right: 0,
                child: Center(child: LyricsSelectionToolbar(song: song)),
              ),
              // Re-sync Pill Button

              // Bottom Controller Layer (Includes gradient dark shadow + controls)
              if (!isSideLandscape && !hideLandscapeControls)
                Theme(
                  data: foregroundTheme,
                  child: Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: AnimatedSlide(
                      offset: _showController
                          ? Offset.zero
                          : const Offset(0, 1),
                      duration: AppDurations.medium3,
                      curve: AppCurves.inOutCubic,
                      child: AnimatedOpacity(
                        opacity: _showController ? 1.0 : 0.0,
                        duration: AppDurations.medium2,
                        curve: AppCurves.inOut,
                        child: IgnorePointer(
                          ignoring: !_showController,
                          child: Container(
                            height: bottomControllerHeight,
                            // Following the player: no dark band, the lyrics
                            // fade out instead (_fadeUnderControls).
                            decoration: isCustomLyricsStyle
                                ? null
                                : (!settings.lyricsOwnBackground
                                      ? null
                                      : BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                alpha: 0.90,
                                              ),
                                              Colors.black,
                                            ],
                                            stops: const [0.0, 0.34, 0.60],
                                          ),
                                        )),
                            padding: isCustomLyricsStyle
                                ? EdgeInsets.zero
                                : EdgeInsets.only(
                                    left: 24.s,
                                    right: 24.s,
                                    bottom: _navBarInset + 24.s,
                                  ),
                            child: isCustomLyricsStyle
                                ? Align(
                                    alignment: Alignment.bottomCenter,
                                    child: buildLyricsStyledControls(
                                      context: context,
                                      ref: ref,
                                      style: lyricsStyle,
                                      song: song,
                                      bottomPadding: _navBarInset,
                                      isLandscape: isCompactHeight,
                                      onInteract: _resetHideTimer,
                                      onOpenMenu: () {
                                        _resetHideTimer();
                                        showLyricsMenuBottomSheet(
                                          context,
                                          ref,
                                          song,
                                        );
                                      },
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (style == PlayerLayoutStyle.arc)
                                        LyricsArcControls(
                                          onInteract: _resetHideTimer,
                                        )
                                      else if (style !=
                                          PlayerLayoutStyle.classic)
                                        Listener(
                                          onPointerDown: (_) =>
                                              _resetHideTimer(),
                                          child: const LyricsLinearSeekRow(),
                                        )
                                      else
                                        // ExpressiveSlider Seek Bar (from android_expanded_player.dart)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.s4,
                                          ),
                                          child: Consumer(
                                            builder: (context, ref, child) {
                                              final currentPosition = ref.watch(
                                                playbackProvider.select(
                                                  (s) => s.position,
                                                ),
                                              );
                                              final duration = ref.watch(
                                                playbackProvider.select(
                                                  (s) => s.duration,
                                                ),
                                              );
                                              final isPlaying = ref.watch(
                                                playbackProvider.select(
                                                  (s) => s.isPlayingHere,
                                                ),
                                              );
                                              final buffer = ref.watch(
                                                playbackProvider.select(
                                                  (s) => s.buffer,
                                                ),
                                              );
                                              final isStreaming = ref.watch(
                                                playbackProvider.select(
                                                  (s) => s.isStreaming,
                                                ),
                                              );
                                              return Hero(
                                                tag: 'player_seek_bar',
                                                child: Material(
                                                  type:
                                                      MaterialType.transparency,
                                                  child: ExpressiveSlider(
                                                    position: currentPosition,
                                                    duration: duration,
                                                    isPlaying: isPlaying,
                                                    buffer: buffer,
                                                    isStreaming: isStreaming,
                                                    onSeek: (pos) {
                                                      _resetHideTimer();
                                                      ref
                                                          .read(
                                                            playbackProvider
                                                                .notifier,
                                                          )
                                                          .seek(pos);
                                                    },
                                                    onSeekStart: () {
                                                      _resetHideTimer();
                                                      ref
                                                          .read(
                                                            playbackProvider
                                                                .notifier,
                                                          )
                                                          .startScrubbing();
                                                    },
                                                    onSeekEnd: () {
                                                      _resetHideTimer();
                                                      ref
                                                          .read(
                                                            playbackProvider
                                                                .notifier,
                                                          )
                                                          .stopScrubbing();
                                                    },
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                        .withValues(alpha: 0.9),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),

                                      if (style != PlayerLayoutStyle.arc)
                                        SizedBox(
                                          height: isCompactHeight ? 6 : 12,
                                        ),

                                      // Playback Controls Row matching android_expanded_player.dart exactly
                                      if (style != PlayerLayoutStyle.arc)
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 0,
                                            vertical: isCompactHeight
                                                ? AppSpacing.s4
                                                : AppSpacing.s14,
                                          ),
                                          child: Consumer(
                                            builder: (context, ref, child) {
                                              final isPlaying = ref.watch(
                                                playbackProvider.select(
                                                  (s) => s.isPlayingHere,
                                                ),
                                              );
                                              // Portrait-tuned 80dp buttons, unchanged
                                              // there; on a short window the outer
                                              // controller container is already shrunk
                                              // (see bottomControllerHeight above) but
                                              // these stayed fixed, leaving almost no
                                              // margin before the seek bar + this row +
                                              // safe-area padding overflowed it.
                                              final double
                                              transportButtonHeight =
                                                  isCompactHeight ? 56.0 : 80.0;
                                              return BackdropGroup(
                                                child: Row(
                                                  children: [
                                                    // Previous
                                                    PremiumSection(
                                                      heroTag:
                                                          'player_prev_btn',
                                                      borderRadius:
                                                          const BorderRadius.only(
                                                            topLeft:
                                                                Radius.circular(
                                                                  40,
                                                                ),
                                                            bottomLeft:
                                                                Radius.circular(
                                                                  40,
                                                                ),
                                                            topRight:
                                                                Radius.circular(
                                                                  12,
                                                                ),
                                                            bottomRight:
                                                                Radius.circular(
                                                                  12,
                                                                ),
                                                          ),
                                                      height:
                                                          transportButtonHeight,
                                                      showShadow: false,
                                                      useBlur: settings
                                                          .enableDynamicTheming,
                                                      forceNoBlur: true,
                                                      backgroundColor: Colors
                                                          .white
                                                          .withOpacity(0.04),
                                                      showBorder: false,
                                                      onTap: () {
                                                        _resetHideTimer();
                                                        AppHaptics.light();
                                                        _prevTapPulse.value++;
                                                        ref
                                                            .read(
                                                              playbackProvider
                                                                  .notifier,
                                                            )
                                                            .skipPrevious();
                                                      },
                                                      child: ValueListenableBuilder<int>(
                                                        valueListenable:
                                                            _prevTapPulse,
                                                        builder:
                                                            (
                                                              context,
                                                              tick,
                                                              child,
                                                            ) {
                                                              return AnimatedTransportIcon(
                                                                asset: AppIcons
                                                                    .prev,
                                                                color: Colors
                                                                    .white,
                                                                size: AppIcons
                                                                    .expandedPlayerMainControl
                                                                    .s,
                                                                triggerKey:
                                                                    tick,
                                                              );
                                                            },
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      width: AppSpacing.s6,
                                                    ),
                                                    // Play/Pause
                                                    PremiumSection(
                                                      heroTag:
                                                          'player_play_pause_btn',
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                      height:
                                                          transportButtonHeight,
                                                      showBorder: false,
                                                      showShadow: false,
                                                      useBlur: settings
                                                          .enableDynamicTheming,
                                                      forceNoBlur: true,
                                                      backgroundColor: isPlaying
                                                          ? Colors.white
                                                                .withOpacity(
                                                                  0.04,
                                                                )
                                                          : Theme.of(context)
                                                                .colorScheme
                                                                .primary
                                                                .withValues(
                                                                  alpha: 0.9,
                                                                ),
                                                      onTap: () {
                                                        _resetHideTimer();
                                                        AppHaptics.medium();
                                                        ref
                                                            .read(
                                                              playbackProvider
                                                                  .notifier,
                                                            )
                                                            .togglePlay();
                                                      },
                                                      child: AnimatedScale(
                                                        scale: 1.1,
                                                        duration:
                                                            const Duration(
                                                              milliseconds: 300,
                                                            ),
                                                        curve:
                                                            AppCurves.overshoot,
                                                        child: AnimatedPlayPauseIcon(
                                                          isPlaying: isPlaying,
                                                          // Dark on the accent while paused,
                                                          // as on the player screen (the two
                                                          // share a hero).
                                                          color: isPlaying
                                                              ? Colors.white
                                                              : HSLColor.fromColor(
                                                                      Theme.of(
                                                                        context,
                                                                      ).colorScheme.primary,
                                                                    )
                                                                    .withLightness(
                                                                      0.15,
                                                                    )
                                                                    .toColor(),
                                                          size: AppIcons
                                                              .expandedPlayerPlayPauseIcon
                                                              .s,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      width: AppSpacing.s6,
                                                    ),
                                                    // Next
                                                    PremiumSection(
                                                      heroTag:
                                                          'player_next_btn',
                                                      borderRadius:
                                                          const BorderRadius.only(
                                                            topLeft:
                                                                Radius.circular(
                                                                  12,
                                                                ),
                                                            bottomLeft:
                                                                Radius.circular(
                                                                  12,
                                                                ),
                                                            topRight:
                                                                Radius.circular(
                                                                  40,
                                                                ),
                                                            bottomRight:
                                                                Radius.circular(
                                                                  40,
                                                                ),
                                                          ),
                                                      height:
                                                          transportButtonHeight,
                                                      useBlur: settings
                                                          .enableDynamicTheming,
                                                      showShadow: false,
                                                      backgroundColor: Colors
                                                          .white
                                                          .withOpacity(0.04),
                                                      showBorder: false,
                                                      forceNoBlur: true,
                                                      onTap: () {
                                                        _resetHideTimer();
                                                        AppHaptics.light();
                                                        _nextTapPulse.value++;
                                                        ref
                                                            .read(
                                                              playbackProvider
                                                                  .notifier,
                                                            )
                                                            .skipNext();
                                                      },
                                                      child: ValueListenableBuilder<int>(
                                                        valueListenable:
                                                            _nextTapPulse,
                                                        builder:
                                                            (
                                                              context,
                                                              tick,
                                                              child,
                                                            ) {
                                                              return AnimatedTransportIcon(
                                                                asset: AppIcons
                                                                    .next,
                                                                color: Colors
                                                                    .white,
                                                                size: AppIcons
                                                                    .expandedPlayerMainControl
                                                                    .s,
                                                                triggerKey:
                                                                    tick,
                                                              );
                                                            },
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              AnimatedPositioned(
                bottom: isSideLandscape || hideLandscapeControls
                    ? 20.0
                    : (_showController ? bottomControllerHeight - 50.s : 50.s),
                left: isSideLandscape ? (isRightControls ? 24.0 : null) : 0,
                right: isSideLandscape ? (isRightControls ? null : 24.0) : 0,
                duration: AppDurations.medium3,
                curve: AppCurves.inOutCubic,
                child: Align(
                  alignment: isSideLandscape
                      ? (isRightControls
                            ? Alignment.centerLeft
                            : Alignment.centerRight)
                      : Alignment.center,
                  child: AnimatedOpacity(
                    opacity: showResync ? 1.0 : 0.0,
                    duration: AppDurations.medium2,
                    curve: AppCurves.inOut,
                    child: AnimatedScale(
                      scale: showResync ? 1.0 : 0.8,
                      duration: AppDurations.medium2,
                      curve: AppCurves.overshoot,
                      child: IgnorePointer(
                        ignoring: !showResync,
                        child: GestureDetector(
                          onTap: () {
                            AppHaptics.medium();
                            ref
                                .read(lyricsManualScrollProvider.notifier)
                                .set(false);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s16,
                              vertical: AppSpacing.s8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                AppRadius.xxxl,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.refreshCw,
                                  size: 14,
                                  color: Colors.black,
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Text(
                                  l10n.resync,
                                  style: AppFonts.jostStyle(
                                    color: Colors.black,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the lyrics came from and how they are timed, e.g.
/// "lrc.red · Word synced".
class _LyricsSourceChip extends ConsumerWidget {
  const _LyricsSourceChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(lyricsProvider);
    final source = state.source;
    if (source == null || source.isEmpty || state.parsedLines.isEmpty) {
      return const SizedBox.shrink();
    }
    final name = switch (source.toLowerCase()) {
      'embedded' => l10n.lyricsSourceEmbedded,
      'local' => l10n.lyricsSourceLocalSidecar,
      'custom_file' => l10n.lyricsSourceCustomFile,
      'lyricsplus' => 'LyricsPlus',
      'lrclib' => 'LRCLIB',
      'musixmatch' => 'Musixmatch',
      'not_found' => null,
      _ => source,
    };
    if (name == null) return const SizedBox.shrink();
    final timing = state.parsedLines.any((l) => l.hasWordTiming)
        ? l10n.lyricsWordSynced
        : state.isSynced
        ? l10n.lyricsLineSynced
        : l10n.lyricsNotSynced;
    // Sized to its text: an aligned Container would stretch across the bar.
    return Container(
      height: 44.s,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(22.s),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              '$name · $timing',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.jostStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

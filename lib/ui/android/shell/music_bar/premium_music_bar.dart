import 'package:looper_player/ui/widgets/common/player_cover.dart';
import 'package:looper_player/core/utils/activity_log.dart';
import 'package:looper_player/ui/android/player/lyrics/lyrics_route.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'package:looper_player/core/services/orientation_policy.dart';
import 'dart:math' as math;
import 'dart:ui';

import 'package:looper_player/core/utils/song_metadata.dart';
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:looper_player/core/motion/tab_jelly.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/android/player/expanded/android_expanded_player.dart';
import 'package:looper_player/ui/android/player/expanded/gesture_artwork.dart';
import 'package:looper_player/ui/android/player/expanded/styled_player_layout.dart';
import 'package:looper_player/ui/widgets/common/song_artwork.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/core/utils/music_bar_motion_log.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/ui/widgets/player/animated_play_pause_icon.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/ui/widgets/common/scrolling_text.dart';
import 'package:looper_player/core/providers/player_expand_focus.dart';
import 'package:looper_player/core/providers/player_expand_provider.dart';
import 'package:looper_player/features/library/domain/models/models.dart';

import 'package:looper_player/ui/widgets/player/player_background_switcher.dart';
import 'package:looper_player/ui/android/shell/bar_styles.dart';
import 'package:looper_player/features/playback/presentation/widgets/lyrics/advanced_lyric_line/advanced_lyric_line.dart'
    show artworkRawColorProvider;
import 'fluid_player_motion.dart';
import '../../widgets/premium_section.dart';

import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/ui/widgets/common/song_playback_overlay.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/features/artwork/data/animated_artwork_service.dart';
import 'package:looper_player/features/artwork/domain/animated_artwork_models.dart';
import 'package:looper_player/features/artwork/presentation/widgets/animated_artwork_widget.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
part 'mini_player_content.dart';

class PremiumMusicBar extends ConsumerStatefulWidget {
  const PremiumMusicBar({super.key, this.restingBottom = 0.0});

  /// Fluid Player only: gap between the collapsed mini bar and the bottom
  /// of the screen. The bar animates changes to it itself (so the host never
  /// rebuilds it per frame).
  final double restingBottom;

  @override
  ConsumerState<PremiumMusicBar> createState() => PremiumMusicBarState();
}

enum _FluidDragAxis { none, vertical, horizontal }

class PremiumMusicBarState extends ConsumerState<PremiumMusicBar>
    with TickerProviderStateMixin {
  /// The mini bar's dark glass (#262626 at 50%, over a backdrop blur).
  static const Color barColor = Color(0x80262626);

  /// Lighter tint for the Blur Music Bar setting (Dynamic Theming off).
  static const Color translucentBarColor = Color(0x40262626);

  /// Frosted Music Bar: 2.7's light white frost over a soft blur.
  static const Color frostBarColor = AppColors.white5;
  static const double frostBlurSigma = 3.0;

  late AnimationController _dragController;
  late final ValueNotifier<double> _expandProgress;
  // Jelly Player: the tab switch's wobble, played once per open or close on
  // top of the panel's own travel. Rests at 1.
  late final AnimationController _jellyController;
  // Animates restingBottom changes (navbar shown/hidden) - same 300ms
  // easeInOut as the navbar's own slide in android_main_screen.dart.
  late final AnimationController _restController;
  late double _restFrom;
  late double _restTo;
  // Classic bar (Fluid Player off): finger travel of the current drag, and
  // the bar's shown offset - the finger through a rubber band while held,
  // then a bouncy spring back to rest on release.
  Offset _dragOffset = Offset.zero;
  late final AnimationController _barX;
  late final AnimationController _barY;
  static const double _barStretchX = 120.0;
  static const double _barStretchY = 60.0;
  static final SpringDescription _barBounceSpring =
      SpringDescription.withDampingRatio(
        mass: 1.0,
        stiffness: 420.0,
        ratio: 0.5,
      );
  bool _isDragging = false;
  bool _isPushing = false;
  // Pointer that caught the panel mid-flight, until it lifts.
  int? _catchPointer;
  // Drag-down dismiss (collapsed mini bar): 0..1 slide-out + fade, starting
  // from the sink [_dismissFrom] (px) the finger left it at.
  late final AnimationController _dismissController;
  double _dismissFrom = 0.0;

  // Directional locking and horizontal swipe state for Fluid Player.
  _FluidDragAxis _dragAxis = _FluidDragAxis.none;
  double _accumulatedDx = 0.0;
  double _accumulatedDy = 0.0;
  double _miniHorizontalOffset = 0.0;
  double _expandedHorizontalDx = 0.0;
  bool _hapticTriggered = false;
  // Giggle haptic played for this pull past the open end (once per drag).
  bool _giggled = false;
  late final AnimationController _miniHorizontalController;
  // Flips only when crossing p = 0.01 / kFluidHandoff so mini-bar blurs
  // (sections, bare) can pause during motion without rebuilding per frame.
  late final ValueNotifier<bool> _isFluidMoving;

  @override
  void initState() {
    super.initState();
    _expandProgress = ref.read(playerExpandProgressProvider);
    _isFluidMoving = ValueNotifier<bool>(
      _expandProgress.value > 0.01 && _expandProgress.value < kFluidHandoff,
    );
    OrientationPolicy.attach(_expandProgress);
    // Unbounded: values past 0..1 are the finger's (or a bounce's) overshoot
    // beyond an end, shown as rubber-band stretch (FluidPlayerGeometry
    // .stretchOf). Everything else only ever sees the clamped progress.
    _dragController = AnimationController.unbounded(
      vsync: this,
      value: _expandProgress.value,
    )..addListener(_onExpandTick);
    _miniHorizontalController =
        AnimationController.unbounded(vsync: this, value: 0.0)..addListener(() {
          _miniHorizontalOffset = _miniHorizontalController.value;
        });
    _barX = AnimationController.unbounded(vsync: this);
    _barY = AnimationController.unbounded(vsync: this);
    _jellyController = AnimationController(
      vsync: this,
      duration: kTabJellyDuration,
      value: 1.0,
    );
    _restFrom = _restTo = widget.restingBottom;
    _dismissController = AnimationController(
      vsync: this,
      duration: AppDurations.medium1,
    );
    _restController = AnimationController(
      vsync: this,
      duration: AppDurations.medium2,
      value: 1.0,
    );
  }

  @override
  void didUpdateWidget(PremiumMusicBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.restingBottom != _restTo) {
      _restFrom = _restingBottom;
      _restTo = widget.restingBottom;
      _restController.forward(from: 0.0);
    }
  }

  double get _restingBottom => lerpDouble(
    _restFrom,
    _restTo,
    AppCurves.inOut.transform(_restController.value),
  )!;

  // Settles the Fluid Player open/closed on a spring started from the
  // finger's velocity (progress units/s), so letting go never jumps in
  // speed. snapToEnd lands exactly on 0/1, so settled layers end at opacity
  // 1.0 (no leftover compositing layer) and the handoffs always fire.
  //
  // Every open and close bounces (taps, throws, back button): the whole
  // sheet carries a little past the end - shown as rubber-band stretch - and
  // settles back once. Opening lifts the full player, minimizing dips the
  // mini bar under its rest. Releases from inside a stretch, a caught panel
  // let go without a drag, and reduced motion land dead.
  void _settle(
    double target, {
    double velocity = 0.0,
    bool allowBounce = true,
    bool fromTap = false,
    int? motionSeq,
  }) {
    final double r = _dragController.value;
    final double v = velocity.clamp(-8.0, 8.0).toDouble();
    final bool bounce =
        allowBounce && r >= 0.0 && r <= 1.0 && r != target && !Motion.reduced;
    if (bounce && jellyPlayer.value) _jellyController.forward(from: 0.0);
    _dragController
        .animateWith(
          SpringSimulation(
            !bounce
                ? fluidPlayerSpring
                : target == 1.0
                ? (fromTap
                      ? fluidPlayerTapOpenSpring
                      : fluidPlayerOpenBounceSpring)
                : fluidPlayerCloseBounceSpring,
            r,
            target,
            v,
            snapToEnd: true,
          ),
        )
        .then(
          (_) => MusicBarMotionLog.markActionCompleted(
            motionSeq,
            finalProgress: _dragController.value,
            interrupted: false,
          ),
          onError: (_) => MusicBarMotionLog.markActionCompleted(
            motionSeq,
            finalProgress: _dragController.value,
            interrupted: true,
          ),
        );
  }

  // Drag-down dismiss of the collapsed mini bar (as in the classic bar):
  // it slides the rest of the way off the bottom and fades, then the queue
  // is cleared. Reset to rest once the bar has gone (see build).
  void _dismiss(FluidPlayerGeometry geometry, {int? motionSeq}) {
    _dragController.stop();
    _dismissFrom = -geometry.stretchOf(_dragController.value);
    MusicBarMotionLog.noteHapticFeedback('dismiss_medium');
    AppHaptics.medium();
    _dismissController.forward(from: 0.0).then(
      (_) {
        MusicBarMotionLog.markActionCompleted(
          motionSeq,
          finalProgress: _dragController.value,
          interrupted: false,
        );
        if (!mounted) return;
        ref.read(playbackProvider.notifier).clearQueue();
      },
      onError: (_) => MusicBarMotionLog.markActionCompleted(
        motionSeq,
        finalProgress: _dragController.value,
        interrupted: true,
      ),
    );
  }

  // Release target: from inside a stretch, settle back to the stretched end
  // (unless flicked firmly downward out of the open end); otherwise velocity
  // first, then the midpoint (0.5) so catching or releasing past halfway
  // finishes opening instead of jumping back closed.
  double _releaseTarget(double pixelsPerSecondDy) {
    final double r = _dragController.value;
    if (r > 1.0) return pixelsPerSecondDy > 250 ? 0.0 : 1.0;
    if (r < 0.0) return 0.0;
    if (pixelsPerSecondDy < -200) return 1.0;
    if (pixelsPerSecondDy > 150) return 0.0;
    return r > 0.5 ? 1.0 : 0.0;
  }

  // Runs every animation frame / drag event. Only feeds the shared notifier -
  // nothing here may call setState, or the whole bar rebuilds per frame.
  void _onExpandTick() {
    final double next = FluidPlayerGeometry.progressOf(_dragController.value);
    if (next == _expandProgress.value) return;
    if (next == 1.0) ActivityLog.log('[player] full screen');
    if (next == 0.0) ActivityLog.log('[player] mini bar');
    MusicBarMotionLog.noteVisualFeedback();
    dismissFocusWhenPlayerExpands(_expandProgress.value, next);
    _expandProgress.value = next;
    final bool moving = next > 0.01 && next < kFluidHandoff;
    if (_isFluidMoving.value != moving) {
      _isFluidMoving.value = moving;
    }
  }

  @visibleForTesting
  double get miniHorizontalOffset => _miniHorizontalOffset;

  @visibleForTesting
  void expandForTesting() {
    _dragController.value = 1.0;
    _onExpandTick();
  }

  void _commitMiniSwipe({
    required int direction, // -1 for next, 1 for prev
    required FluidPlayerGeometry geometry,
    required double velocityX,
  }) {
    AppHaptics.light();
    if (Motion.reducedOf(context)) {
      _miniHorizontalOffset = 0.0;
      _miniHorizontalController.value = 0.0;
      if (direction < 0) {
        ref.read(playbackProvider.notifier).skipNext();
      } else {
        ref.read(playbackProvider.notifier).skipPrevious(force: true);
      }
      return;
    }

    final double exitTarget = direction < 0
        ? -geometry.miniWidth
        : geometry.miniWidth;
    final sim = SpringSimulation(
      fluidPlayerSpring,
      _miniHorizontalOffset,
      exitTarget,
      velocityX,
    );
    _miniHorizontalController.animateWith(sim).then((_) {
      if (!mounted) return;
      if (direction < 0) {
        ref.read(playbackProvider.notifier).skipNext();
      } else {
        ref.read(playbackProvider.notifier).skipPrevious(force: true);
      }
      _miniHorizontalOffset = -exitTarget;
      _miniHorizontalController.value = -exitTarget;
      final enterSim = SpringSimulation(
        fluidPlayerSpring,
        -exitTarget,
        0.0,
        0.0,
      );
      _miniHorizontalController.animateWith(enterSim).then((_) {
        if (mounted) {
          _miniHorizontalOffset = 0.0;
          _miniHorizontalController.value = 0.0;
        }
      });
    });
  }

  void _settleMiniHorizontal({double velocityX = 0.0}) {
    if (Motion.reducedOf(context)) {
      _miniHorizontalOffset = 0.0;
      _miniHorizontalController.value = 0.0;
      return;
    }
    final sim = SpringSimulation(
      fluidPlayerSpring,
      _miniHorizontalOffset,
      0.0,
      velocityX,
    );
    _miniHorizontalController.animateWith(sim).then((_) {
      if (mounted) {
        _miniHorizontalOffset = 0.0;
        _miniHorizontalController.value = 0.0;
      }
    });
  }

  @override
  void dispose() {
    _isFluidMoving.dispose();
    _dragController.dispose();
    _miniHorizontalController.dispose();
    _restController.dispose();
    _dismissController.dispose();
    _jellyController.dispose();
    _barX.dispose();
    _barY.dispose();
    super.dispose();
  }

  static double _band(double x, double d) =>
      x < 0 ? -rubberBand(-x, d) : rubberBand(x, d);

  static double _unband(double y, double d) =>
      y < 0 ? -inverseRubberBand(-y, d) : inverseRubberBand(y, d);

  // Classic bar released: springs back to rest with a visible wobble (or
  // dead, under reduced motion), carrying the finger's shown velocity.
  void _springBarBack(double vx, double vy) {
    final SpringDescription spring = Motion.reduced
        ? fluidPlayerSpring
        : _barBounceSpring;
    _barX.animateWith(
      SpringSimulation(spring, _barX.value, 0.0, vx, snapToEnd: true),
    );
    _barY.animateWith(
      SpringSimulation(spring, _barY.value, 0.0, vy, snapToEnd: true),
    );
  }

  void _triggerHaptic() {
    AppHaptics.light();
  }

  void _pushExpandedPlayer(BuildContext context, dynamic settings) async {
    if (settings.enableSlideGesture) {
      // TODO(temp): remove temporary musicbar motion capture.
      final seq = MusicBarMotionLog.logInstantAction(
        kind: 'fluid_tap_open',
        outcome: 'expand',
        startProgress: _dragController.value,
        settleTarget: 1.0,
      );
      _settle(1.0, fromTap: true, motionSeq: seq);
    } else {
      if (_isPushing) return;
      _isPushing = true;
      MusicBarMotionLog.logInstantAction(
        kind: 'classic_tap_open',
        outcome: 'expand',
        startProgress: 0.0,
        settleTarget: 1.0,
      );
      _triggerHaptic();
      await Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const SheetBackdrop(child: AndroidExpandedPlayer()),
          transitionDuration: AppDurations.medium4,
          reverseTransitionDuration: AppDurations.medium2,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Rises from the bar it was opened from while the artwork Heroes
            // fly; closing drops it back down the same way.
            final rise = CurvedAnimation(
              parent: animation,
              curve: AppCurves.drawer,
              reverseCurve: AppCurves.drawerExit,
            );
            final fade = CurvedAnimation(
              parent: animation,
              curve: const Interval(0.0, 0.5, curve: AppCurves.emphasized),
              reverseCurve: const Interval(
                0.0,
                0.5,
                curve: AppCurves.emphasizedExit,
              ),
            );
            if (Motion.reducedOf(context)) {
              return FadeTransition(opacity: fade, child: child);
            }
            return FadeTransition(
              opacity: fade,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(rise),
                child: SemanticsWhileStill(animation: animation, child: child),
              ),
            );
          },
        ),
      );
      _isPushing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final song = ref.watch(playbackProvider.select((s) => s.currentSong));
    final isPlaying = ref.watch(
      playbackProvider.select((s) => s.isPlayingHere),
    );
    final remoteArtworkBytes = ref.watch(
      playbackProvider.select((s) => s.remoteArtworkBytes),
    );
    final settings = ref.watch(settingsProvider);
    final useBlur = settings.enableDynamicTheming;
    final motionSettings = ref.watch(animatedArtworkSettingsProvider);
    final motionArt = song != null
        ? ref.watch(animatedArtworkForSongProvider(song)).asData?.value
        : null;
    final hasMotion =
        motionSettings.immersiveBackground &&
        motionSettings.mode != AnimatedArtworkMode.never &&
        motionArt != null &&
        motionArt.hasMotion &&
        (motionArt.bestTallMedia != null || motionArt.bestSquareMedia != null);
    // The expanded panel's background; playerDynamicBackground gives it the
    // art without app-wide Dynamic Theming.
    final showArtBackground =
        (useBlur || settings.playerDynamicBackground) &&
        (song?.artPath != null || remoteArtworkBytes != null);
    ref.listen<int>(playerCollapseTriggerProvider, (prev, next) {
      if (settings.enableSlideGesture) {
        _isDragging = false;
        // TODO(temp): remove temporary musicbar motion capture.
        final seq = MusicBarMotionLog.logInstantAction(
          kind: 'fluid_collapse_trigger',
          outcome: 'collapse',
          startProgress: _dragController.value,
          settleTarget: 0.0,
        );
        _settle(0.0, motionSeq: seq);
      }
    });

    if (song == null) {
      // Dismissed, or the song went away under the open player (a Connect
      // mode change to a side with nothing playing): put the bar back at
      // rest for the next song. Left open, it kept the page under it hidden
      // with no player to show: a black screen that took no touches.
      if (_dismissController.value != 0.0 || _dragController.value != 0.0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || ref.read(playbackProvider).currentSong != null) {
            return;
          }
          if (_expandProgress.value > 0.01) {
            ActivityLog.log('[player] closed: its song was cleared while open');
          }
          _dismissController.value = 0.0;
          _dragController.value = 0.0;
        });
      }
      return const SizedBox.shrink();
    }

    final barStyle = MusicBarStyle.fromSetting(settings.musicBarStyle);
    final bool isPillLike =
        barStyle == MusicBarStyle.pill || barStyle == MusicBarStyle.artglow;
    final bool isRoundArt = barStyle != MusicBarStyle.bare;

    if (!settings.enableSlideGesture) {
      final Size windowSize = MediaQuery.sizeOf(context);
      // Landscape phones are short - shrink the bar to match PremiumNavbar's
      // own compact height (see navbarHeight in android_main_screen.dart, kept
      // in sync with this) instead of the portrait-tuned height.
      final bool isCompact = Responsive.isShort(windowSize);
      final double barHeight = isCompact
          ? 56.0
          : FluidPlayerGeometry.miniHeight;

      final Widget bar = Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        child: GestureDetector(
          onPanStart: (details) {
            _isDragging = true;
            // TODO(temp): remove temporary musicbar motion capture.
            MusicBarMotionLog.startAction(
              kind: 'classic_pan',
              startProgress: 0.0,
              globalPosition: details.globalPosition,
            );
            // Catching the bar mid-bounce continues from where it is.
            _barX.stop();
            _barY.stop();
            _dragOffset = Offset(
              _unband(_barX.value, _barStretchX),
              _unband(_barY.value, _barStretchY),
            );
          },
          onPanUpdate: (details) {
            _dragOffset += details.delta;
            _barX.value = _band(_dragOffset.dx, _barStretchX);
            _barY.value = _band(_dragOffset.dy, _barStretchY);
            MusicBarMotionLog.recordSample(
              dx: details.delta.dx,
              dy: details.delta.dy,
              progress: 0.0,
              globalPosition: details.globalPosition,
            );
          },
          onPanEnd: (details) {
            _isDragging = false;
            final dx = _dragOffset.dx;
            final dy = _dragOffset.dy;

            String outcome = 'noop';
            if (dy > 70 && dy.abs() > dx.abs()) {
              outcome = 'dismiss';
              AppHaptics.medium();
              ref.read(playbackProvider.notifier).clearQueue();
            } else if (dy < -70 && dy.abs() > dx.abs()) {
              outcome = 'expand';
              _pushExpandedPlayer(context, settings);
            } else if (dx.abs() > dy.abs()) {
              if (dx > 70) {
                outcome = 'prev';
                _triggerHaptic();
                ref.read(playbackProvider.notifier).skipPrevious();
              } else if (dx < -70) {
                outcome = 'next';
                _triggerHaptic();
                ref.read(playbackProvider.notifier).skipNext();
              }
            }

            final Offset v = details.velocity.pixelsPerSecond;
            MusicBarMotionLog.endAction(
              outcome: outcome,
              endProgress: outcome == 'expand' ? 1.0 : 0.0,
              endVx: v.dx,
              endVy: v.dy,
            );
            _springBarBack(
              v.dx * rubberBandSlope(dx.abs(), _barStretchX),
              v.dy * rubberBandSlope(dy.abs(), _barStretchY),
            );
            _dragOffset = Offset.zero;
          },
          onPanCancel: () {
            _isDragging = false;
            _dragOffset = Offset.zero;
            MusicBarMotionLog.endAction(outcome: 'cancel', endProgress: 0.0);
            _springBarBack(0.0, 0.0);
          },
          // Play and next take their own taps; the rest opens the player.
          onTapUp: (details) {
            if (_isDragging) return;
            _pushExpandedPlayer(context, settings);
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([_barX, _barY]),
            builder: (context, child) {
              final double ox = _barX.value;
              final double oy = _barY.value;
              if (ox == 0.0 && oy == 0.0) return child!;
              final double tiltX = (ox / 190).clamp(-0.2, 0.2);
              final double tiltY = (oy / 150).clamp(-0.1, 0.1);

              final matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.001) // perspective
                ..rotateX(-tiltY)
                ..rotateY(tiltX)
                ..translateByDouble(ox, oy, 0.0, 1.0);

              return Transform(
                transform: matrix,
                alignment: Alignment.center,
                child: child,
              );
            },
            child: SizedBox(
              height: barHeight,
              child: RepaintBoundary(
                child: _buildMiniPlayerContent(
                  song,
                  isPlaying,
                  settings.frostedMusicBar || settings.musicBarShouldBlur,
                  settings.frostedMusicBar
                      ? PremiumMusicBarState.frostBarColor
                      : settings.blurMusicBar && !settings.enableDynamicTheming
                      ? PremiumMusicBarState.translucentBarColor
                      : null,
                  settings.frostedMusicBar
                      ? PremiumMusicBarState.frostBlurSigma
                      : 16.0,
                  settings,
                  compact: isCompact,
                ),
              ),
            ),
          ),
        ),
      );

      // A landscape window is wide - a 72dp pill stretched edge-to-edge
      // across it read as an oddly thin, stretched strip rather than a
      // player pill. Cap its width and center it, matching the same
      // treatment already applied to sheets/settings/collection views in
      // landscape (this only wraps the mini-player-only bar used here, not
      // the shared slide-gesture container that also hosts the full-screen
      // expanded player below).
      if (Responsive.isLandscape(windowSize)) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640.0),
            child: bar,
          ),
        );
      }
      return bar;
    }

    // ---- Fluid Player (slide gesture) ----
    //
    // A full-screen layer. The panel (background + rounded clip) grows from
    // the mini bar's rect to the whole screen; the expanded player's content
    // stays pinned to the screen and eases its sections in on their own
    // (FluidSectionMotion in android_expanded_player.dart) instead of riding
    // the panel's top edge ~500dp up the screen. The clip also limits hit
    // testing to the panel, so the transparent rest of the layer never
    // swallows touches meant for the screen behind it.
    // An animated cover only matters once the player
    // is open; the mini bar sits over Home, not over it.
    final bool frosted = settings.frostedMusicBar;
    final bool isBlurActive = frosted || settings.musicBarShouldBlur;
    final bool barGlass =
        isBlurActive &&
        !settings.enableDynamicTheming &&
        barStyle == MusicBarStyle.pill;
    final Color minimizedBgColor = barStyle != MusicBarStyle.pill
        ? Colors.transparent
        : frosted
        ? PremiumMusicBarState.frostBarColor
        : isBlurActive
        ? (settings.enableDynamicTheming
              ? PremiumMusicBarState.barColor
              : PremiumMusicBarState.translucentBarColor)
        : Theme.of(context).colorScheme.surfaceContainer;
    final double customBarSigma = settings.musicBarBlurSigma;
    final double barBlurSigma =
        frosted &&
            settings.musicBarBlurIntensity == AppDefaults.musicBarBlurIntensity
        ? PremiumMusicBarState.frostBlurSigma
        : customBarSigma;
    final Size windowSize = MediaQuery.sizeOf(context);
    final double musicDarkness = settings.musicDarkness.isNaN
        ? 0.62
        : settings.musicDarkness;

    // Everything below is built once per real change (song, settings,
    // window) and handed to the per-frame builder unchanged. Flutter skips
    // rebuilding an identical widget instance, and each of these gets fixed
    // constraints, so a frame of motion is just new paint offsets/opacities.
    final PlayerLayoutStyle layoutStyle = PlayerLayoutStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.playerStyle)),
    );
    // Styled players paint their own background; the same one here fills the
    // strip the open-end stretch uncovers below them, instead of a flat band.
    final Widget expandedBackground = RepaintBoundary(
      child: layoutStyle != PlayerLayoutStyle.classic
          ? nowPlayingBackground(context, ref, song, layoutStyle)
          // Fades between songs and between art and gradient instead of cutting.
          : PlayerBackgroundSwitcher(
              child: () {
                if (showArtBackground) {
                  final kind =
                      playerBlurOverride(ref, ArtBlurStyle.classic) ??
                      ArtBlurStyle.classic;
                  return ArtBlurBackground(
                    // Same key across songs: the art crossfades inside itself.
                    key: ValueKey(('art', kind)),
                    song: song,
                    style: kind,
                    darkness: musicDarkness,
                    classicZoom: 1.0,
                  );
                } else if (settings.enablePlayerGradient) {
                  return SizedBox.expand(
                    key: const ValueKey('gradient'),
                    child: PlayerGradientBackground(
                      darkness: musicDarkness,
                      animated: settings.animatePlayerGradient,
                      followExpandProgress: true,
                    ),
                  );
                }
                return ColoredBox(
                  key: const ValueKey('surface'),
                  color: Theme.of(context).colorScheme.surface,
                );
              }(),
            ),
    );

    // Taps on the mini bar only - the expanded player's own buttons handle
    // theirs, and an ancestor tap recognizer over them only delayed their
    // press feedback and turned taps on empty space into play/pause.
    final Widget miniContent = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: (details) {
        if (_isDragging) return;
        _pushExpandedPlayer(context, settings);
      },
      child: RepaintBoundary(
        child: _buildMiniPlayerContent(
          song,
          isPlaying,
          isBlurActive,
          Colors.transparent,
          barBlurSigma,
          settings,
        ),
      ),
    );
    const Widget expandedPlayer = RepaintBoundary(
      child: AndroidExpandedPlayer(),
    );

    // Morphing album art target. The real artwork's measured rect (reported
    // by PositionReporter/playerArtworkRectProvider once AndroidExpandedPlayer
    // has fully expanded at least once) so the handoff at p > 0.99 lands
    // exactly where the real widget renders; before it's ever been measured
    // (the very first expand after launch), an approximation. In landscape
    // the rect is a pure function of the window (styledLandscapeArtRect) -
    // the measurement is only ever taken in portrait and would be stale
    // after a rotation.
    final bool isLandscape = Responsive.isLandscape(windowSize);
    final bool isCompact = Responsive.isShort(windowSize);
    final Rect expandedSlotRect = () {
      final Rect? measured = isLandscape
          ? styledLandscapeArtRect(
              windowSize,
              MediaQuery.paddingOf(context),
              layoutStyle,
            )
          : ref.watch(playerArtworkRectProvider);
      if (measured != null) {
        final double squareSize = math.min(measured.width, measured.height);
        return Rect.fromLTWH(
          measured.left,
          measured.top,
          squareSize,
          squareSize,
        );
      }
      final double topPadding = MediaQuery.paddingOf(context).top;
      final double size = windowSize.width - 40.0;
      final double availableHeight =
          windowSize.height - topPadding - 56.0 - 380.0;
      return Rect.fromLTWH(
        20.0,
        topPadding +
            56.0 +
            (availableHeight - size).clamp(0.0, double.infinity) / 2,
        size,
        size,
      );
    }();
    // The real artwork sits inset in that square slot while paused; land on
    // the art itself, or the handoff jumps by the inset. In immersive mode,
    // the artwork fills the top with no inset. The styled layouts (every
    // landscape one, arc / linear in portrait) behave the same: their art is
    // always drawn, never inset, so a flying copy only doubled it.
    final bool styledArt =
        isLandscape || layoutStyle != PlayerLayoutStyle.classic;
    final bool isImmersive =
        styledArt ||
        ref.watch(
          animatedArtworkSettingsProvider.select((s) => s.immersiveBackground),
        );
    final Rect expandedArtRect = isImmersive
        ? expandedSlotRect
        : expandedSlotRect.deflate(
            GestureArtworkWithFeedback.inset(isPlaying: isPlaying),
          );

    // Laid out once at the expanded size; the morph only scales it (a
    // Transform), so no per-frame relayout. Decoded at exactly the width
    // ForegroundAlbumArt uses, so both share one ImageCache entry - kept
    // alive by the always-mounted real artwork - and the morph, remounted at
    // the start of every collapse, paints on its first frame (no blank
    // frame after a cache eviction) with the same pixels as the real art.
    Widget? morphImage;
    // At rest the bar shows a still cover: a video or the playing bars there
    // redrew the whole screen, backdrop blur included, on every frame.
    Widget? morphStill;
    if (song.artPath != null || remoteArtworkBytes != null) {
      final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
      final double decodeWidth = isLandscape
          ? expandedSlotRect.width
          : windowSize.width;
      morphImage = SongArtworkImage(
        song: song,
        fit: BoxFit.cover,
        cacheWidth: (decodeWidth * dpr).toInt(),
      );
      morphStill = morphImage;
      // In flight it must be the very picture it lands on, or the cover
      // flicks at the end of the open (a 16:9 frame: whole vs cropped).
      if (styledArt || !isImmersive) {
        morphImage = PlayerCover(
          song: song,
          cacheWidth: (decodeWidth * dpr).toInt(),
        );
      }
      // The song's motion art, the same texture the real artwork plays, so
      // the handoff swaps like for like instead of cutting still -> video.
      final bool animateCover =
          motionSettings.isAlbumCoverAnimated(layoutStyle.name) &&
          motionSettings.mode != AnimatedArtworkMode.never;
      final String? morphMotion = (!styledArt && isImmersive)
          ? (motionArt?.hasMotion == true
                ? motionArt!.bestTallMedia ?? motionArt.bestSquareMedia
                : null)
          : (animateCover ? motionArt?.bestSquareMedia : null);
      if (morphMotion != null) {
        morphImage = AnimatedArtworkWidget(
          mediaSource: morphMotion,
          staticFallback: morphImage,
          fit: BoxFit.cover,
        );
      }
    }

    // Catch: a finger landing on the moving panel stops it on that frame
    // (a Listener, so no gesture-arena delay). The _CatchShield below
    // swallows that touch, so catching never also taps a button or the
    // mini bar; dragging from there continues from the frozen spot.
    return Listener(
      onPointerDown: (event) {
        if (_dismissController.isAnimating) return;
        final bool caught = _dragController.isAnimating;
        // TODO(temp): remove temporary musicbar motion capture.
        MusicBarMotionLog.notePointerDown(caughtAnimation: caught);
        if (caught) {
          _dragController.stop();
          _catchPointer = event.pointer;
        }
      },
      onPointerUp: (event) => _releaseCatch(event.pointer),
      onPointerCancel: (event) => _releaseCatch(event.pointer),
      child: RawGestureDetector(
        // Only the drag lives up here; taps are handled by the mini bar and
        // the expanded player's own controls.
        gestures: {
          FluidPlayerPanRecognizer:
              GestureRecognizerFactoryWithHandlers<FluidPlayerPanRecognizer>(
                () => FluidPlayerPanRecognizer(debugOwner: this),
                (r) => r
                  ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
                  ..eager = (() => _dragController.value >= 0.95)
                  ..onStart = (details) {
                    _isDragging = true;
                    _dragAxis = _FluidDragAxis.none;
                    _accumulatedDx = 0.0;
                    _accumulatedDy = 0.0;
                    _expandedHorizontalDx = 0.0;
                    _hapticTriggered = false;
                    _giggled = false;
                    _dragController.stop();
                    _miniHorizontalController.stop();
                    // TODO(temp): remove temporary musicbar motion capture.
                    MusicBarMotionLog.startAction(
                      kind: 'fluid_drag',
                      startProgress: _dragController.value,
                      globalPosition: details.globalPosition,
                    );
                  }
                  ..onUpdate = (details) {
                    final double r = _dragController.value;
                    final bool isCollapsed = r <= 0.05;
                    final bool isExpanded = r >= 0.95;

                    if (_dragAxis == _FluidDragAxis.none) {
                      _accumulatedDx += details.delta.dx;
                      _accumulatedDy += details.delta.dy;
                      const double kTouchSlop = 8.0;
                      if (_accumulatedDx.abs() > kTouchSlop ||
                          _accumulatedDy.abs() > kTouchSlop) {
                        if (_accumulatedDx.abs() > _accumulatedDy.abs() &&
                            (isCollapsed || isExpanded)) {
                          _dragAxis = _FluidDragAxis.horizontal;
                          if (isCollapsed) {
                            _miniHorizontalOffset = _accumulatedDx;
                            _miniHorizontalController.value =
                                _miniHorizontalOffset;
                          } else {
                            final PlayerLayoutStyle style =
                                PlayerLayoutStyle.fromSetting(
                                  ref.read(
                                    settingsProvider.select(
                                      (s) => s.playerStyle,
                                    ),
                                  ),
                                );
                            if (style == PlayerLayoutStyle.classic) {
                              _expandedHorizontalDx = _accumulatedDx;
                            }
                          }
                        } else {
                          _dragAxis = _FluidDragAxis.vertical;
                          final double travel = _geometry(windowSize).travel;
                          _dragController.value -= _accumulatedDy / travel;
                        }
                      }
                      MusicBarMotionLog.recordSample(
                        dx: details.delta.dx,
                        dy: details.delta.dy,
                        progress: _dragController.value,
                        axis: _dragAxis.name,
                        globalPosition: details.globalPosition,
                      );
                      return;
                    }

                    if (_dragAxis == _FluidDragAxis.vertical) {
                      final FluidPlayerGeometry g = _geometry(windowSize);
                      _dragController.value -= details.delta.dy / g.travel;
                      if (!_giggled &&
                          g.stretchOf(_dragController.value) >
                              g.stretchOpenMax * 0.6) {
                        _giggled = true;
                        MusicBarMotionLog.noteHapticFeedback('giggle');
                        AppHaptics.giggle();
                      }
                    } else if (_dragAxis == _FluidDragAxis.horizontal) {
                      final playbackState = ref.read(playbackProvider);
                      final queue = playbackState.queue;
                      final currentPath = playbackState.currentSong?.path;
                      final currentIndex = queue.indexWhere(
                        (s) => s.path == currentPath,
                      );
                      final bool hasNext =
                          playbackState.repeatMode == RepeatMode.all ||
                          (currentIndex >= 0 &&
                              currentIndex < queue.length - 1);
                      final bool hasPrev =
                          playbackState.repeatMode == RepeatMode.all ||
                          currentIndex > 0;

                      if (isCollapsed) {
                        final double finger =
                            _miniHorizontalOffset + details.delta.dx;
                        final bool isBlocked =
                            (finger < 0 && !hasNext) ||
                            (finger > 0 && !hasPrev);
                        final double travelLimit =
                            _geometry(windowSize).miniWidth * 0.25;

                        _miniHorizontalOffset =
                            FluidHorizontalSwipe.computeOffset(
                              fingerDx: finger,
                              isBlocked: isBlocked,
                              limit: travelLimit,
                            );
                        _miniHorizontalController.value = _miniHorizontalOffset;

                        final double threshold = FluidHorizontalSwipe.threshold(
                          _geometry(windowSize).miniWidth,
                        );
                        if (_miniHorizontalOffset.abs() >= threshold &&
                            !_hapticTriggered) {
                          _hapticTriggered = true;
                          MusicBarMotionLog.noteHapticFeedback('mini_horiz');
                          AppHaptics.light();
                        }
                      } else if (isExpanded) {
                        final PlayerLayoutStyle style =
                            PlayerLayoutStyle.fromSetting(
                              ref.read(
                                settingsProvider.select((s) => s.playerStyle),
                              ),
                            );
                        if (style == PlayerLayoutStyle.classic) {
                          _expandedHorizontalDx += details.delta.dx;
                          const double threshold = 70.0;
                          if (_expandedHorizontalDx.abs() >= threshold &&
                              !_hapticTriggered) {
                            _hapticTriggered = true;
                            AppHaptics.light();
                          }
                        }
                      }
                    }
                    MusicBarMotionLog.recordSample(
                      dx: details.delta.dx,
                      dy: details.delta.dy,
                      progress: _dragController.value,
                      axis: _dragAxis.name,
                      globalPosition: details.globalPosition,
                    );
                  }
                  ..onEnd = (details) {
                    _isDragging = false;
                    final FluidPlayerGeometry geometry = _geometry(windowSize);
                    final double vx = details.velocity.pixelsPerSecond.dx;
                    final double dy = details.velocity.pixelsPerSecond.dy;

                    if (_dragAxis == _FluidDragAxis.horizontal) {
                      final double r = _dragController.value;
                      final bool isCollapsed = r <= 0.05;
                      final bool isExpanded = r >= 0.95;

                      final playbackState = ref.read(playbackProvider);
                      final queue = playbackState.queue;
                      final currentPath = playbackState.currentSong?.path;
                      final currentIndex = queue.indexWhere(
                        (s) => s.path == currentPath,
                      );
                      final bool hasNext =
                          playbackState.repeatMode == RepeatMode.all ||
                          (currentIndex >= 0 &&
                              currentIndex < queue.length - 1);
                      final bool hasPrev =
                          playbackState.repeatMode == RepeatMode.all ||
                          currentIndex > 0;

                      if (isCollapsed) {
                        final double threshold = FluidHorizontalSwipe.threshold(
                          geometry.miniWidth,
                        );
                        final double projected =
                            FluidHorizontalSwipe.projectedOffset(
                              offset: _miniHorizontalOffset,
                              velocityX: vx,
                            );

                        if (projected < -threshold && hasNext) {
                          MusicBarMotionLog.endAction(
                            outcome: 'mini_swipe_next',
                            endProgress: r,
                            endVx: vx,
                            endVy: dy,
                          );
                          _commitMiniSwipe(
                            direction: -1,
                            geometry: geometry,
                            velocityX: vx,
                          );
                        } else if (projected > threshold && hasPrev) {
                          MusicBarMotionLog.endAction(
                            outcome: 'mini_swipe_prev',
                            endProgress: r,
                            endVx: vx,
                            endVy: dy,
                          );
                          _commitMiniSwipe(
                            direction: 1,
                            geometry: geometry,
                            velocityX: vx,
                          );
                        } else {
                          MusicBarMotionLog.endAction(
                            outcome: 'mini_swipe_snap_back',
                            endProgress: r,
                            endVx: vx,
                            endVy: dy,
                          );
                          _settleMiniHorizontal(velocityX: vx);
                        }
                        return;
                      } else if (isExpanded) {
                        final PlayerLayoutStyle style =
                            PlayerLayoutStyle.fromSetting(
                              ref.read(
                                settingsProvider.select((s) => s.playerStyle),
                              ),
                            );
                        String expandedSwipeOutcome = 'expanded_swipe_noop';
                        if (style == PlayerLayoutStyle.classic) {
                          const double threshold = 70.0;
                          final double projected =
                              FluidHorizontalSwipe.projectedOffset(
                                offset: _expandedHorizontalDx,
                                velocityX: vx,
                              );
                          if (projected < -threshold && hasNext) {
                            expandedSwipeOutcome = 'expanded_swipe_next';
                            AppHaptics.medium();
                            ref.read(playbackProvider.notifier).skipNext();
                          } else if (projected > threshold && hasPrev) {
                            expandedSwipeOutcome = 'expanded_swipe_prev';
                            AppHaptics.medium();
                            ref
                                .read(playbackProvider.notifier)
                                .skipPrevious(force: true);
                          }
                        }
                        MusicBarMotionLog.endAction(
                          outcome: expandedSwipeOutcome,
                          endProgress: r,
                          endVx: vx,
                          endVy: dy,
                        );
                        _expandedHorizontalDx = 0.0;
                        return;
                      }
                    }

                    // Pushed down past the collapsed bar: far enough (finger 70 px,
                    // like the classic bar) or flicked down -> dismiss the player.
                    final double r = _dragController.value;
                    final double progVel = geometry.progressVelocity(dy);
                    if (r < 0.0 &&
                        (-r * geometry.travel > 70.0 || dy > 700.0)) {
                      final seq = MusicBarMotionLog.endAction(
                        outcome: 'dismiss',
                        endProgress: r,
                        endVx: vx,
                        endVy: dy,
                        progressVelocity: progVel,
                        settleTarget: 0.0,
                      );
                      _dismiss(geometry, motionSeq: seq);
                      return;
                    }
                    final double target = _releaseTarget(dy);
                    final seq = MusicBarMotionLog.endAction(
                      outcome: target >= 0.5 ? 'expand' : 'collapse',
                      endProgress: r,
                      endVx: vx,
                      endVy: dy,
                      progressVelocity: progVel,
                      settleTarget: target,
                    );
                    _settle(target, velocity: progVel, motionSeq: seq);
                  }
                  ..onCancel = () {
                    if (!_isDragging) return;
                    _isDragging = false;
                    if (_dragAxis == _FluidDragAxis.horizontal) {
                      MusicBarMotionLog.endAction(
                        outcome: 'cancel_horizontal',
                        endProgress: _dragController.value,
                      );
                      _settleMiniHorizontal();
                      _expandedHorizontalDx = 0.0;
                      return;
                    }
                    final double target = _releaseTarget(0.0);
                    final seq = MusicBarMotionLog.endAction(
                      outcome: 'cancel',
                      endProgress: _dragController.value,
                      settleTarget: target,
                    );
                    _settle(target, allowBounce: false, motionSeq: seq);
                  },
              ),
        },
        child: AnimatedBuilder(
          animation: _dismissController,
          builder: (context, child) {
            final double t = _dismissController.value;
            if (t == 0.0) return child!;
            return Opacity(
              opacity: 1.0 - AppCurves.easeIn.transform(t),
              child: child,
            );
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _dragController,
              _restController,
              _dismissController,
              _miniHorizontalController,
              _jellyController,
            ]),
            builder: (context, _) {
              final double r = _dragController.value;
              final double p = FluidPlayerGeometry.progressOf(r);
              final FluidPlayerGeometry geometry = _geometry(windowSize);
              final double dismissT = AppCurves.exit.transform(
                _dismissController.value,
              );
              final double stretch = dismissT > 0
                  ? -lerpDouble(_dismissFrom, geometry.dismissTravel, dismissT)!
                  : geometry.stretchOf(r);
              // Whole device pixels: a fractional lift leaves the immersive
              // art's faded bottom edge mid-pixel, and that row shows as a line.
              final double dpr = MediaQuery.devicePixelRatioOf(context);
              final double lift = stretch > 0
                  ? (stretch * dpr).roundToDouble() / dpr
                  : 0.0;
              final double hOffset = _miniHorizontalOffset * (1.0 - p);
              final Rect panel = geometry.panelRect(
                p,
                stretch: stretch,
                horizontalOffset: hOffset,
              );
              final double cornerRadius = FluidPlayerGeometry.panelRadiusAt(
                p,
                pill: isPillLike,
              );
              final RRect panelRRect = RRect.fromRectAndRadius(
                panel,
                Radius.circular(cornerRadius),
              );
              final double shadowAlpha = 0.3 * (1.0 - p * 5.0).clamp(0.0, 1.0);
              final jelly = playerJellyScale(
                tabJelly(_jellyController.value).stretch,
                p,
              );

              // Stretches up from the panel's bottom edge, where the bar sits.
              return Transform.scale(
                scaleX: jelly.x,
                scaleY: jelly.y,
                alignment: Alignment.topLeft,
                origin: panel.bottomCenter,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Shadow + hairline border of the panel. Only the pill style
                    // owns a unified panel surface; sections/artglow/bare render
                    // their own rest chrome and don't need a shadow/blur mounted
                    // mid-gesture at p > 0.01.
                    if (p < kFluidHandoff && barStyle == MusicBarStyle.pill)
                      Positioned.fromRect(
                        rect: panel,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(cornerRadius),
                              border: Border.all(
                                color: Colors.white.withValues(
                                  alpha: 0.05 * (1.0 - p),
                                ),
                                width: 1.2,
                              ),
                              boxShadow: shadowAlpha > 0
                                  ? [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: shadowAlpha,
                                        ),
                                        blurRadius: 15,
                                        spreadRadius: 2,
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ClipRRect(
                      clipper: _FluidPanelClipper(panelRRect),
                      child: // While the panel moves its content leaves the accessibility
                          // tree: one update at each end instead of every node's
                          // geometry recomputed every frame (~10 ms a frame on
                          // phones with any accessibility service on, e.g. a
                          // password manager).
                          ExcludeSemantics(
                            excluding: p > 0.01 && p < kFluidHandoff,
                            child: _CatchShield(
                              absorb: () =>
                                  _dragController.isAnimating ||
                                  _dismissController.isAnimating ||
                                  _catchPointer != null,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  // 1. Minimized background. Faded through its color and
                                  // blur strength rather than an Opacity: a BackdropFilter
                                  // under an Opacity forces an extra offscreen pass.
                                  // Only pill owns this panel-wide surface; the other
                                  // styles have Colors.transparent here, so mounting a
                                  // BackdropFilter over them at p > 0.01 only ran a
                                  // wasted full-screen blur for the entire motion.
                                  if (p < kFluidHandoff &&
                                      barStyle == MusicBarStyle.pill)
                                    Positioned.fill(
                                      key: const ValueKey('fluid_bg_minimized'),
                                      child: () {
                                        final double rest = barGlass
                                            ? FluidBarBlur.amount(p)
                                            : 1.0 - p;
                                        final Widget fill = ColoredBox(
                                          color: minimizedBgColor.withValues(
                                            alpha: minimizedBgColor.a * rest,
                                          ),
                                        );
                                        final double sigma =
                                            (barBlurSigma * rest)
                                                .roundToDouble();
                                        if (!isBlurActive || sigma < 1.0) {
                                          return fill;
                                        }
                                        return BackdropFilter(
                                          filter: ImageFilter.blur(
                                            sigmaX: sigma,
                                            sigmaY: sigma,
                                          ),
                                          child: fill,
                                        );
                                      }(),
                                    ),

                                  // 2. Expanded background, pinned to the screen. Laid out
                                  // taller than the screen so lifting it with the open-end
                                  // stretch never exposes a strip at the bottom.
                                  Positioned(
                                    key: const ValueKey('fluid_bg_expanded'),
                                    left: 0,
                                    top: 0,
                                    right: 0,
                                    bottom: -geometry.stretchOpenMax,
                                    child: Transform.translate(
                                      offset: Offset(0, -lift),
                                      child: _fluidLayer(
                                        visible: p > 0.01,
                                        tickers: p > 0.01,
                                        child: Opacity(
                                          // Solid early: at opacity p, Home showed
                                          // through an empty-looking box.
                                          opacity:
                                              barGlass || playerSlideUp.value
                                              ? FluidBarBlur.backgroundOpacity(
                                                  p,
                                                )
                                              : p,
                                          child: expandedBackground,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 3. Mini bar content, riding the panel's top-left corner.
                                  Positioned(
                                    key: const ValueKey('fluid_mini'),
                                    left: 0,
                                    top: 0,
                                    width: geometry.miniWidth,
                                    height: FluidPlayerGeometry.miniHeight,
                                    child: Transform.translate(
                                      offset: geometry.miniOrigin(
                                        p,
                                        stretch: stretch,
                                        horizontalOffset: hOffset,
                                      ),
                                      child: _fluidLayer(
                                        visible: p < 0.34,
                                        tickers: p < 0.34,
                                        child: Opacity(
                                          opacity: (1.0 - p * 3.0).clamp(
                                            0.0,
                                            1.0,
                                          ),
                                          child: miniContent,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 4. Expanded player, pinned to the screen. Kept mounted
                                  // while collapsed so expanding never builds it, decodes
                                  // its images or loads its icons mid-motion; its tickers
                                  // (squiggle, marquee) only run once it has settled open.
                                  Positioned.fill(
                                    key: const ValueKey('fluid_expanded'),
                                    child: Transform.translate(
                                      // With the art at the top (immersive and the
                                      // styled layouts) the player rides the panel's
                                      // top edge: pinned to the screen, the cover
                                      // stayed clipped away until late in the open.
                                      offset: Offset(
                                        0,
                                        (isImmersive && playerSlideUp.value
                                                ? geometry.collapsedTop *
                                                      (1 - p)
                                                : 0.0) -
                                            lift,
                                      ),
                                      // Tickers on as soon as it shows: Riverpod
                                      // pauses a widget's subscriptions while its
                                      // TickerMode is off, so holding them until
                                      // p >= 0.99 kept the player on stale state
                                      // (old seek position, old layout) through the
                                      // whole open, then it snapped after landing.
                                      child: _fluidLayer(
                                        visible: p > 0.01,
                                        tickers: p > 0.01,
                                        child: Opacity(
                                          opacity:
                                              isImmersive && playerSlideUp.value
                                              ? FluidBarBlur.backgroundOpacity(
                                                  p,
                                                )
                                              : 1,
                                          child: expandedPlayer,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 4b. Easter egg in the strip the open-end stretch
                                  // uncovers under the player.
                                  if (lift > 1.0)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      height: lift,
                                      child: _ThanksStrip(
                                        reveal: lift / geometry.stretchOpenMax,
                                        height: geometry.stretchOpenMax,
                                      ),
                                    ),

                                  // 5. Morphing album art (flying/scaling between layouts).
                                  if (morphImage != null && p < kFluidHandoff)
                                    () {
                                      if (isImmersive) {
                                        // In immersive mode, the artwork fills the top
                                        // of the expanded player (ImmersiveHeroArt) without
                                        // a morphing rounded rectangle or drop shadow.
                                        // The mini-bar thumbnail simply fades out with
                                        // the mini-bar content (p < 0.34) riding the panel.
                                        if (p >= 0.34) {
                                          return const SizedBox.shrink();
                                        }
                                        final double miniFade = (1.0 - p * 3.0)
                                            .clamp(0.0, 1.0);
                                        final double miniSize =
                                            FluidPlayerGeometry.miniArtSize(
                                              compact: isCompact,
                                            );
                                        final double miniTop =
                                            FluidPlayerGeometry.miniArtTop(
                                              compact: isCompact,
                                            );
                                        final Offset origin = geometry
                                            .miniOrigin(
                                              p,
                                              stretch: stretch,
                                              horizontalOffset: hOffset,
                                            );
                                        return Positioned(
                                          key: const ValueKey(
                                            'fluid_morph_art',
                                          ),
                                          left:
                                              origin.dx +
                                              FluidPlayerGeometry.miniArtLeft,
                                          top: origin.dy + miniTop,
                                          width: miniSize,
                                          height: miniSize,
                                          child: IgnorePointer(
                                            child: Opacity(
                                              opacity: miniFade,
                                              child: ClipRRect(
                                                borderRadius: BorderRadius.circular(
                                                  FluidPlayerGeometry.miniArtRadius(
                                                    compact: isCompact,
                                                    round: isRoundArt,
                                                  ),
                                                ),
                                                child: p > 0.01
                                                    ? morphImage!
                                                    : morphStill!,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                      final Rect art = geometry.morphArtRect(
                                        p,
                                        expandedArtRect,
                                        stretch: stretch,
                                        horizontalOffset: hOffset,
                                        compact: isCompact,
                                      );
                                      final double artDimension =
                                          expandedArtRect.width;
                                      final double scale =
                                          art.width / artDimension;
                                      // The real artwork's drop shadow, faded in over the
                                      // last stretch so it doesn't pop in at the handoff.
                                      // In the unscaled box, like the radius.
                                      final double shadowT = ((p - 0.6) / 0.39)
                                          .clamp(0.0, 1.0)
                                          .toDouble();
                                      return Positioned(
                                        key: const ValueKey('fluid_morph_art'),
                                        left: 0,
                                        top: 0,
                                        width: artDimension,
                                        height: artDimension,
                                        child: IgnorePointer(
                                          child: Transform(
                                            transform:
                                                Matrix4.translationValues(
                                                  art.left,
                                                  art.top,
                                                  0,
                                                )..scaleByDouble(
                                                  scale,
                                                  scale,
                                                  1.0,
                                                  1.0,
                                                ),
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                borderRadius: BorderRadius.circular(
                                                  FluidPlayerGeometry.morphArtRadius(
                                                        p,
                                                        compact: isCompact,
                                                        round: isRoundArt,
                                                      ) /
                                                      scale,
                                                ),
                                                boxShadow: shadowT > 0
                                                    ? [
                                                        BoxShadow(
                                                          color: Colors.black
                                                              .withValues(
                                                                alpha:
                                                                    0.4 *
                                                                    shadowT,
                                                              ),
                                                          blurRadius:
                                                              16 / scale,
                                                          spreadRadius:
                                                              -6 / scale,
                                                          offset: Offset(
                                                            0,
                                                            10 / scale,
                                                          ),
                                                        ),
                                                      ]
                                                    : null,
                                              ),
                                              child: ClipRRect(
                                                // Radius is in the unscaled box, so divide
                                                // by the scale to get the on-screen radius.
                                                borderRadius: BorderRadius.circular(
                                                  FluidPlayerGeometry.morphArtRadius(
                                                        p,
                                                        compact: isCompact,
                                                        round: isRoundArt,
                                                      ) /
                                                      scale,
                                                ),
                                                child: p > 0.01
                                                    ? morphImage!
                                                    : morphStill!,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }(),
                                ],
                              ),
                            ),
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // The catching pointer lifted. If it never dragged, settle from where it
  // was caught (no bounce); a drag already settled in onPanEnd. Runs before
  // the recognizers see the up event, hence the _isDragging check.
  void _releaseCatch(int pointer) {
    if (_catchPointer != pointer) return;
    _catchPointer = null;
    if (_isDragging) return;
    final double target = _releaseTarget(0.0);
    // TODO(temp): remove temporary musicbar motion capture.
    final seq = MusicBarMotionLog.logInstantAction(
      kind: 'fluid_catch_release',
      outcome: target >= 0.5 ? 'expand' : 'collapse',
      startProgress: _dragController.value,
      settleTarget: target,
    );
    _settle(target, allowBounce: false, motionSeq: seq);
  }

  FluidPlayerGeometry _geometry(Size windowSize) => FluidPlayerGeometry(
    screenSize: windowSize,
    restingBottom: _restingBottom,
  );

  // A Fluid Player layer that stays mounted when hidden: not painted or hit
  // tested, its Heroes left out of route transitions (the expanded player
  // shares hero tags with the lyrics screen), and its tickers paused unless
  // [tickers] says otherwise.
  Widget _fluidLayer({
    required bool visible,
    required bool tickers,
    required Widget child,
  }) {
    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: visible && tickers,
        child: HeroMode(enabled: visible, child: child),
      ),
    );
  }
}

// Clips the Fluid Player's full-screen layer to the panel. Given a clipper,
// RenderClipRRect also hit-tests against the clip, so touches outside the
// panel fall through to the screen behind.
class _FluidPanelClipper extends CustomClipper<RRect> {
  const _FluidPanelClipper(this.rrect);

  final RRect rrect;

  @override
  RRect getClip(Size size) => rrect;

  @override
  bool shouldReclip(_FluidPanelClipper oldClipper) => oldClipper.rrect != rrect;
}

// Swallows a touch (counts it as hit, but hides it from the panel's own
// buttons and taps) while [absorb] says so - checked at hit-test time, which
// is before the Listener above sees the pointer-down. Ancestors (the drag
// GestureDetector) still get it.
class _CatchShield extends SingleChildRenderObjectWidget {
  const _CatchShield({required this.absorb, super.child});

  final bool Function() absorb;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCatchShield(absorb);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCatchShield renderObject,
  ) {
    renderObject.absorb = absorb;
  }
}

class _RenderCatchShield extends RenderProxyBox {
  _RenderCatchShield(this.absorb);

  bool Function() absorb;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (absorb()) {
      if (!size.contains(position)) return false;
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return super.hitTest(result, position: position);
  }
}

/// Hearts and a thank-you line, pinned to the lifted player's bottom edge and
/// fading in as the pull past the open end grows ([reveal] 0..1).
class _ThanksStrip extends StatelessWidget {
  const _ThanksStrip({required this.reveal, required this.height});

  final double reveal;
  final double height;

  @override
  Widget build(BuildContext context) {
    final double t = ((reveal - 0.2) / 0.6).clamp(0.0, 1.0).toDouble();
    Widget heart(double size, double delay) {
      final double h = ((t - delay) / (1 - delay)).clamp(0.0, 1.0).toDouble();
      return Transform.scale(
        scale: AppCurves.overshoot.transform(h),
        child: Icon(
          Icons.favorite_rounded,
          size: size,
          color: const Color(0xFFFF4D6D),
        ),
      );
    }

    return IgnorePointer(
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: height,
          maxHeight: height,
          child: Opacity(
            opacity: t,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [heart(14, 0.3), heart(22, 0.0), heart(14, 0.3)],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    context.l10n.thanksForUsingLooper,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.75),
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

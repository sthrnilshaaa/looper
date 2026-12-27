import 'dart:async';
import 'dart:ui' show Offset, Rect, Size, lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:looper_player/core/motion/rubber_band.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';

import 'package:looper_player/core/theme/app_tokens.dart';
export 'package:looper_player/core/motion/rubber_band.dart';

/// Geometry and motion of the Fluid Player (the slide-to-expand player), as
/// pure functions of the expand progress `p` (0 = mini bar, 1 = full player)
/// so the per-frame values can be unit-tested without the audio backend.
///
/// Everything is in the coordinates of the full-screen layer that hosts the
/// player. The panel (background and rounded clip) grows from the mini bar's
/// rect to the whole screen; the player's content stays pinned to the screen
/// and only eases in over a short distance ([FluidSectionMotion]) rather than
/// riding the panel's top edge up the whole screen.
/// Progress at which the morphing art hands over to the real artwork (and
/// the mini-bar layers leave). The panel's top edge travels ~1700 px, so at
/// the old 0.99 the morph was still ~17 px short and 1 % small and the real
/// art snapped into place; at 0.999 the gap is under 2 px. Settling springs
/// land exactly on 1.0, so the handoff always happens.
const double kFluidHandoff = 0.999;

const _kSlideUpKey = 'player_slide_up';

/// Slide-up Player setting: the player opens as one sheet, cover first. Off
/// is the earlier opening, pinned to the screen while the panel uncovers it.
final ValueNotifier<bool> playerSlideUp = ValueNotifier(
  LocalJsonStore.readSync(_kSlideUpKey) != false,
);

void setPlayerSlideUp(bool value) {
  playerSlideUp.value = value;
  unawaited(LocalJsonStore.write(_kSlideUpKey, value));
}

class FluidPlayerGeometry {
  const FluidPlayerGeometry({
    required this.screenSize,
    required this.restingBottom,
  });

  /// Size of the full-screen host layer.
  final Size screenSize;

  /// Gap between the collapsed mini bar and the bottom of the screen (clears
  /// the navbar at a tab root, or just the system inset elsewhere).
  final double restingBottom;

  static const double miniHeight = 66.0;
  static const double miniMargin = 15.0;
  static const double panelRadius = 15.0;

  /// The mini bar's artwork thumbnail, shared by the bar itself and the
  /// morph that flies it into the expanded player. Compact is the 56dp bar
  /// on short (landscape) windows.
  static const double miniArtLeft = 11.0;
  static double miniArtSize({bool compact = false}) => compact ? 40.0 : 47.0;
  static double miniArtTop({bool compact = false}) => compact ? 8.0 : 9.5;
  static double miniArtRadius({bool compact = false, bool round = false}) =>
      round ? miniArtSize(compact: compact) / 2 : (compact ? 7.0 : 8.0);

  /// Collapsed panel radius: [panelRadius], or half the bar's height for
  /// the pill shape.
  static double restRadius({bool pill = false}) =>
      pill ? miniHeight / 2 : panelRadius;

  /// Progress threshold where the panel corners begin smoothing from [panelRadius]
  /// down to 0 at full expansion. During flight (p <= 0.94), corners remain constant
  /// at 36dp.
  static const double panelCornerProgressThreshold = 0.94;

  /// Corner radius of the player panel as a function of expand progress [p]:
  /// constant [panelRadius] (36) throughout flight (p <= 0.94), transitioning
  /// smoothly via an easeInOut curve to 0 at full expansion (p = 1.0) so square-corner
  /// devices have seamless edge-to-edge coverage while any small drag restores
  /// the rounded floating card appearance.
  static double panelRadiusAt(double p, {bool pill = false}) {
    final double panelRadius = restRadius(pill: pill);
    if (p <= panelCornerProgressThreshold) return panelRadius;
    if (p >= 1.0) return 0.0;
    final double t =
        (p - panelCornerProgressThreshold) /
        (1.0 - panelCornerProgressThreshold);
    final double curved = AppCurves.inOut.transform(t);
    return lerpDouble(panelRadius, 0.0, curved)!;
  }

  /// Width the mini content is laid out at. Fixed (the collapsed panel's
  /// width) so a moving panel never re-lays it out.
  double get miniWidth => screenSize.width - 2 * miniMargin;

  /// Top of the collapsed panel.
  double get collapsedTop => screenSize.height - restingBottom - miniHeight;

  /// How far the panel's top edge travels from collapsed to expanded. Drag
  /// deltas are divided by this (not the screen height) so the edge stays
  /// under the finger.
  double get travel => collapsedTop > 1.0 ? collapsedTop : 1.0;

  /// Most the fully open panel can lift when pulled past the open end.
  double get stretchOpenMax => screenSize.height * 0.12;

  /// How far the collapsed mini bar travels to leave the screen. Pushing it
  /// down follows the finger with rubber-band resistance toward this (the
  /// drag-down dismiss); a dismiss animates the rest of the way.
  double get dismissTravel => restingBottom + miniHeight + 24.0;

  /// Visible progress (0..1) for an unclamped physics position [r].
  static double progressOf(double r) => r.clamp(0.0, 1.0).toDouble();

  /// Signed stretch in px for an unclamped physics position [r]: positive
  /// lifts the open panel, negative sinks the collapsed one. `r` beyond an
  /// end is the finger's (or spring's) overshoot in progress units; it is
  /// turned into px and damped through [rubberBand], so it never exceeds the
  /// end's max.
  double stretchOf(double r) {
    if (r > 1.0) return rubberBand((r - 1.0) * travel, stretchOpenMax);
    if (r < 0.0) return -rubberBand(-r * travel, dismissTravel);
    return 0.0;
  }

  /// [stretch] > 0 (open end) raises the top edge and keeps the bottom on
  /// the screen edge; [stretch] < 0 (collapsed end) moves the whole rect down.
  /// [horizontalOffset] shifts the collapsed mini panel sideways during swipe gestures.
  Rect panelRect(
    double p, {
    double stretch = 0.0,
    double horizontalOffset = 0.0,
  }) {
    // Side and bottom gaps close by halfway, so only the top edge is still
    // moving at the end: gaps closing in the last frames read as a flick.
    final double gap =
        1.0 - (playerSlideUp.value ? p * 2.0 : p).clamp(0.0, 1.0);
    final double margin = miniMargin * gap;
    double top = collapsedTop * (1.0 - p);
    double bottom = screenSize.height - restingBottom * gap;
    if (stretch > 0) {
      top -= stretch;
    } else if (stretch < 0) {
      top -= stretch;
      bottom -= stretch;
    }
    final double left = margin + horizontalOffset;
    final double right = screenSize.width - margin + horizontalOffset;
    return Rect.fromLTRB(left, top, right, bottom);
  }

  /// Converts a vertical pointer velocity (px/s, down positive) into
  /// progress units per second (expanding positive).
  double progressVelocity(double pixelsPerSecondDy) =>
      -pixelsPerSecondDy / travel;

  /// Rect of the morphing album art: from the mini bar's thumbnail
  /// (riding the panel) to the expanded player's artwork rect.
  Rect morphArtRect(
    double p,
    Rect expandedArt, {
    double stretch = 0.0,
    double horizontalOffset = 0.0,
    bool compact = false,
  }) {
    final Rect panel = panelRect(
      p,
      stretch: stretch,
      horizontalOffset: horizontalOffset,
    );
    final double miniSize = miniArtSize(compact: compact);
    final double miniTop = miniArtTop(compact: compact);
    final double size = lerpDouble(miniSize, expandedArt.width, p)!;
    final double left =
        panel.left + miniArtLeft + (expandedArt.left - miniArtLeft) * p;
    final double top = panel.top + miniTop + (expandedArt.top - miniTop) * p;
    return Rect.fromLTWH(left, top, size, size);
  }

  /// Corner radius of the morphing art: the mini thumbnail's 32 (or 26 compact)
  /// to the expanded artwork's 12.
  static double morphArtRadius(
    double p, {
    bool compact = false,
    bool round = false,
  }) => lerpDouble(miniArtRadius(compact: compact, round: round), 12.0, p)!;

  Offset miniOrigin(
    double p, {
    double stretch = 0.0,
    double horizontalOffset = 0.0,
  }) => panelRect(
    p,
    stretch: stretch,
    horizontalOffset: horizontalOffset,
  ).topLeft;
}

/// Staggered entrance of one expanded-player section: it fades in and rises
/// [distance] into place over its own [start]..[end] slice of the progress.
/// Collapsing plays the same mapping backwards, so sections leave in reverse.
class FluidSectionMotion {
  const FluidSectionMotion(
    this.start,
    this.end, {
    this.slide = true,
    double? oldStart,
    double? oldEnd,
  }) : oldStart = oldStart ?? start,
       oldEnd = oldEnd ?? end;

  final double start;
  final double end;

  /// The slice with [playerSlideUp] off: the earlier opening, unchanged.
  final double oldStart;
  final double oldEnd;

  /// False for layers that should only fade (e.g. a background fill).
  final bool slide;

  static double get distance => playerSlideUp.value ? 14.0 : 48.0;
  static const Curve curve = AppCurves.standard;

  // Bottom-up, following the panel as it grows upward and uncovers the lower
  // controls first. Every section is fully in place well before p = 1.
  static const utilityRow = FluidSectionMotion(
    0.10,
    0.60,
    oldStart: 0.30,
    oldEnd: 0.75,
  );
  static const transportRow = FluidSectionMotion(
    0.12,
    0.62,
    oldStart: 0.35,
    oldEnd: 0.80,
  );
  static const seekBar = FluidSectionMotion(
    0.14,
    0.64,
    oldStart: 0.40,
    oldEnd: 0.85,
  );
  static const songInfo = FluidSectionMotion(
    0.16,
    0.66,
    oldStart: 0.45,
    oldEnd: 0.90,
  );
  static const topBar = FluidSectionMotion(
    0.18,
    0.68,
    oldStart: 0.55,
    oldEnd: 1.0,
  );
  static const backgroundFill = FluidSectionMotion(0.0, 1.0, slide: false);

  double _t(double p) {
    final double from = playerSlideUp.value ? start : oldStart;
    final double to = playerSlideUp.value ? end : oldEnd;
    return curve.transform(((p - from) / (to - from)).clamp(0.0, 1.0));
  }

  double opacity(double p) => _t(p);

  double offsetY(double p) => slide ? (1.0 - _t(p)) * distance : 0.0;
}

/// Blur Music Bar during the open/close: a full-screen backdrop blur halves
/// the frame rate, so it hands over to the opaque player background within
/// the first [end] of the motion and the rest runs without it.
abstract final class FluidBarBlur {
  static const double end = 0.15;

  static double _t(double p) =>
      AppCurves.inOut.transform((p / end).clamp(0.0, 1.0).toDouble());

  static double amount(double p) => 1.0 - _t(p);

  static double backgroundOpacity(double p) => _t(p);
}

/// Critically damped spring for every open: glides up and lands dead at the
/// top with no overshoot bounce (underdamped springs looked like a jump-back
/// whenever a frame stalled near landing). A hard flick still carries
/// smoothly through the rubber-band cushion.
final SpringDescription fluidPlayerOpenBounceSpring =
    SpringDescription.withDampingRatio(mass: 1.0, stiffness: 200.0, ratio: 1.0);

/// Tap on the mini bar to open: the same critically damped glide.
final SpringDescription fluidPlayerTapOpenSpring =
    SpringDescription.withDampingRatio(mass: 1.0, stiffness: 200.0, ratio: 1.0);

/// Minimizing: glides straight back into the mini bar's resting spot without
/// bouncing back up.
final SpringDescription fluidPlayerCloseBounceSpring =
    SpringDescription.withDampingRatio(mass: 1.0, stiffness: 220.0, ratio: 1.0);

/// Critically damped settle (no bounce): releases from inside a stretch,
/// catches let go without a drag, and reduced motion. Started with the
/// finger's velocity so letting go never jumps in speed.
final SpringDescription fluidPlayerSpring = SpringDescription.withDampingRatio(
  mass: 1.0,
  stiffness: 380.0,
  ratio: 1.0,
);

/// Pure calculation helper for horizontal swipe gesture physics and commit
/// thresholds in Fluid Player.
class FluidHorizontalSwipe {
  static const double commitThresholdFraction = 0.25;
  static const double commitThresholdMin = 60.0;
  static const double projectionTime = 0.15;

  /// Returns drag displacement, dampening through [rubberBand] if the drag is
  /// blocked at a boundary (start or end of queue).
  static double computeOffset({
    required double fingerDx,
    required bool isBlocked,
    required double limit,
  }) {
    if (!isBlocked) return fingerDx;
    if (fingerDx == 0.0) return 0.0;
    return fingerDx.sign * rubberBand(fingerDx.abs(), limit);
  }

  /// Projects final offset from [offset] and pointer [velocityX] (px/s).
  static double projectedOffset({
    required double offset,
    required double velocityX,
    double projectionTime = projectionTime,
  }) {
    return offset + velocityX * projectionTime;
  }

  /// Minimum horizontal travel required to trigger a track skip.
  static double threshold(double containerWidth) {
    final double fraction = containerWidth * commitThresholdFraction;
    return fraction > commitThresholdMin ? fraction : commitThresholdMin;
  }

  /// Whether the swipe throw or drag has crossed the commit threshold.
  static bool shouldCommit({
    required double projectedOffset,
    required double threshold,
  }) {
    return projectedOffset.abs() >= threshold;
  }
}

/// Pan for the Fluid Player that, while [eager] is true at touch-down, claims
/// a mostly-downward move after 10 px: the plain pan needs 36 px, so the
/// player's inner drags (18 px: artwork swipe, lyric scroll) used to win a
/// fast swipe-down. Upward and sideways moves still go to the inner drags.
class FluidPlayerPanRecognizer extends PanGestureRecognizer {
  FluidPlayerPanRecognizer({super.debugOwner});

  /// Set by a child on touch-down when its own vertical drag must keep a
  /// downward move (the arc scrubber, a scrolled lyric list). Read and
  /// cleared on the next touch-down.
  static bool childClaimsDown = false;

  bool Function() eager = _never;
  static bool _never() => false;

  Offset _moved = Offset.zero;
  bool _watching = false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _moved = Offset.zero;
    _watching = !childClaimsDown && eager();
    childClaimsDown = false;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    super.handleEvent(event);
    if (!_watching || event is! PointerMoveEvent) return;
    _moved += event.delta;
    if (_moved.dy > 10 && _moved.dy >= _moved.dx.abs()) {
      _watching = false;
      resolve(GestureDisposition.accepted);
    }
  }
}

/// Wraps a scrollable inside the player: once it is scrolled, a downward drag
/// scrolls it back up instead of starting the eager swipe-down.
class FluidScrollKeepsDown extends StatefulWidget {
  const FluidScrollKeepsDown({super.key, required this.child});
  final Widget child;

  @override
  State<FluidScrollKeepsDown> createState() => _FluidScrollKeepsDownState();
}

class _FluidScrollKeepsDownState extends State<FluidScrollKeepsDown> {
  bool _scrolled = false;

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) {
      if (_scrolled) FluidPlayerPanRecognizer.childClaimsDown = true;
    },
    child: NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.depth == 0) _scrolled = n.metrics.extentBefore > 0;
        return false;
      },
      child: widget.child,
    ),
  );
}

/// Horizontal drag for the player's cover swipe that steps aside when the
/// first 6 px are mostly vertical. The plain one only looks at the sideways
/// part, so a fast diagonal swipe-down skipped the song instead of closing.
class FluidSideSwipeRecognizer extends HorizontalDragGestureRecognizer {
  FluidSideSwipeRecognizer({super.debugOwner});

  Offset _moved = Offset.zero;
  bool _deciding = false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _moved = Offset.zero;
    _deciding = true;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    if (_deciding && event is PointerMoveEvent) {
      _moved += event.delta;
      if (_moved.distance > 6) {
        _deciding = false;
        if (_moved.dy.abs() > _moved.dx.abs()) {
          resolve(GestureDisposition.rejected);
          return;
        }
      }
    }
    super.handleEvent(event);
  }
}

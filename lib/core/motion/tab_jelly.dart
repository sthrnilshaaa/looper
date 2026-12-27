import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/motion.dart';

/// How far (in seconds) one navbar-tap jelly runs; the tab controller's 0..1
/// covers this span.
const Duration kTabJellyDuration = Duration(milliseconds: 700);

// Arrives in ~0.2 s, overshoots about 1.5 % of the width, then settles.
final _travel = SpringSimulation(
  SpringDescription.withDampingRatio(mass: 1, stiffness: 225, ratio: 0.8),
  0,
  1,
  0,
);

// Looser than the travel, so the page still gives a little when it lands.
// The start velocity sets the size: about 3.5 % stretch at the peak, and one
// soft swing back. 9 % with several swings was too much on the phone.
final _wobble = SpringSimulation(
  SpringDescription.withDampingRatio(mass: 1, stiffness: 260, ratio: 0.5),
  0,
  0,
  1.0,
);

/// The jelly at [t] (0..1): `travel` goes 0 -> 1 with an overshoot, `stretch`
/// is the extra width (negative = squashed). Exactly at rest at both ends.
({double travel, double stretch}) tabJelly(double t) {
  if (t <= 0) return (travel: 0, stretch: 0);
  if (t >= 1) return (travel: 1, stretch: 0);
  final s = t * kTabJellyDuration.inMilliseconds / 1000;
  return (travel: _travel.x(s), stretch: _wobble.x(s));
}

/// The give of a page swiped by hand, at swipe [progress] (0..1): most halfway,
/// none at either end.
double swipeJelly(double progress) =>
    0.02 * math.sin(math.pi * progress.clamp(0.0, 1.0));

/// Lets go of a swiped page: from [stretch] it wobbles to rest like a navbar
/// tap. [kick] is the extra push of landing on another tab.
SpringSimulation swipeJellySettle(double stretch, {required bool kick}) =>
    SpringSimulation(
      SpringDescription.withDampingRatio(mass: 1, stiffness: 260, ratio: 0.5),
      stretch,
      0,
      kick ? 0.7 : 0,
      snapToEnd: true,
    );

/// The stretch of a page at route animation [t]. The same in both directions,
/// so push, back and the back gesture share it, and it can turn round midway.
double pageJelly(double t) {
  if (t <= 0 || t >= 1) return 0;
  // One soft swell, about 2 dp, peaking as the page arrives. The old three
  // swings at 1 % ran on their own rhythm, against the slide.
  final s = math.sin(math.pi * t);
  return 0.005 * s * s;
}

/// Gives [child], a full-screen page, the jelly of its route's [animation].
/// Never smaller than the screen, so no edge shows.
Widget pageJellyTransition(
  Animation<double> animation,
  Widget child, {
  Axis axis = Axis.horizontal,
}) => MatrixTransition(
  animation: animation,
  alignment: axis == Axis.horizontal ? Alignment.centerLeft : Alignment.center,
  onTransform: (t) {
    final s = playerJellyScale(Motion.reduced ? 0 : pageJelly(t), 1);
    return axis == Axis.horizontal
        ? Matrix4.diagonal3Values(s.y, s.x, 1)
        : Matrix4.diagonal3Values(s.x, s.y, 1);
  },
  child: child,
);

/// One small wobble as a bottom sheet lands, and one as it leaves. The bottom
/// edge stays put and the width is untouched, so no gap shows around it.
class SheetJelly extends StatefulWidget {
  const SheetJelly({super.key, required this.child});

  final Widget child;

  @override
  State<SheetJelly> createState() => _SheetJellyState();
}

class _SheetJellyState extends State<SheetJelly>
    with SingleTickerProviderStateMixin {
  // Opening waits 100 ms: earlier, the slide hides the wobble.
  static const _wait = 1 / 8;
  late final AnimationController _jelly;
  ModalRoute<dynamic>? _route;

  @override
  void initState() {
    super.initState();
    _jelly = AnimationController(
      vsync: this,
      duration: kTabJellyDuration * (1 / (1 - _wait)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) return;
    _route?.animation?.removeStatusListener(_onStatus);
    _route = route is PopupRoute ? route : null;
    _route?.animation?.addStatusListener(_onStatus);
    // Only here, not in _onStatus: dragging the sheet also reports "forward".
    if (_route?.animation?.status == AnimationStatus.forward) _play(0);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.reverse && !_jelly.isAnimating) _play(_wait);
  }

  void _play(double from) {
    if (!Motion.reduced) _jelly.forward(from: from);
  }

  @override
  void dispose() {
    _route?.animation?.removeStatusListener(_onStatus);
    _jelly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MatrixTransition(
    animation: _jelly,
    alignment: Alignment.bottomCenter,
    onTransform: (v) => Matrix4.diagonal3Values(
      1,
      1 + 0.7 * tabJelly((v - _wait) / (1 - _wait)).stretch,
      1,
    ),
    child: widget.child,
  );
}

/// How long an in-player menu's jelly runs: [menuJelly]'s 0..1 covers it.
const Duration kMenuJellyDuration = Duration(milliseconds: 1000);

/// The stretch of a player menu at [v] (0..1). Row [index] starts a little
/// after the one before it, so the wobble runs along the stack.
double menuJelly(double v, [int index = 0]) => tabJelly(
  (v * kMenuJellyDuration.inMilliseconds - 60 - index * 28) /
      kTabJellyDuration.inMilliseconds,
).stretch;

const _kJellyPlayerKey = 'jelly_player';

/// Jelly Player setting: Now Playing wobbles once as it opens and closes.
final ValueNotifier<bool> jellyPlayer = ValueNotifier(
  LocalJsonStore.readSync(_kJellyPlayerKey) != false,
);

void setJellyPlayer(bool value) {
  jellyPlayer.value = value;
  unawaited(LocalJsonStore.write(_kJellyPlayerKey, value));
}

/// The player panel's scale at jelly [stretch] and expand progress [p]. The
/// closer to full screen, the more both axes grow together, so a squash never
/// shows the screen's edge behind an open player.
({double x, double y}) playerJellyScale(double stretch, double p) {
  final x = 1.0 - stretch * 0.4;
  final y = 1.0 + stretch;
  final smallest = x < y ? x : y;
  final cover = 1.0 + (1.0 / smallest - 1.0) * p;
  return (x: x * cover, y: y * cover);
}

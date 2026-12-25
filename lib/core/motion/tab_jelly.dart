import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';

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

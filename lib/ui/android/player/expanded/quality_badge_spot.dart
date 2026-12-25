import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';

const _kSpotKey = 'quality_badge_spot';

/// Where the user dragged the quality badge on Vista / Immersive, as a share
/// (0..1) of the room it has; null = the design's own spot.
final ValueNotifier<Offset?> qualityBadgeSpot = ValueNotifier(
  parseBadgeSpot(LocalJsonStore.readSync(_kSpotKey)),
);

void setQualityBadgeSpot(Offset? spot) {
  qualityBadgeSpot.value = spot;
  unawaited(
    LocalJsonStore.write(_kSpotKey, spot == null ? null : [spot.dx, spot.dy]),
  );
}

Offset? parseBadgeSpot(dynamic v) =>
    v is List &&
        v.length == 2 &&
        v.every((n) => n is num && n.isFinite && n >= 0 && n <= 1)
    ? Offset((v[0] as num).toDouble(), (v[1] as num).toDouble())
    : null;

/// The top nearest to [top] where a badge [height] tall covers none of
/// [bands] (start, end), within [minTop]..[maxTop].
double freeBadgeTop(
  double top,
  double height,
  double minTop,
  double maxTop,
  List<(double, double)> bands,
) {
  bool free(double t) =>
      t >= minTop &&
      t <= maxTop &&
      bands.every((b) => t + height <= b.$1 + 0.01 || t >= b.$2 - 0.01);
  final wanted = top.clamp(minTop, maxTop < minTop ? minTop : maxTop);
  final spots = [
    wanted,
    for (final b in bands) ...[b.$1 - height, b.$2],
  ].where(free).toList();
  if (spots.isEmpty) return minTop;
  return spots.reduce(
    (a, b) => (a - wanted).abs() <= (b - wanted).abs() ? a : b,
  );
}

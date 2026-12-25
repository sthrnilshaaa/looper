import 'dart:collection';

/// Known route to a peer discovered through another connected mesh device.
class MeshRoute {
  const MeshRoute({
    required this.viaDeviceId,
    required this.hops,
    required this.updatedAt,
    this.name,
    this.platform,
    this.host,
    this.port,
    this.publicKeyBase64,
  });

  final String viaDeviceId;
  final int hops;
  final DateTime updatedAt;
  final String? name;
  final String? platform;
  final String? host;
  final int? port;
  final String? publicKeyBase64;
}

/// Lightweight loop-free mesh router for Looper Connect:
/// - Tracks seen message IDs to prevent broadcast storms / relay loops.
/// - Tracks per-peer message sequence numbers to reject stale out-of-order
///   snapshots while still accepting sequence resets after a peer restart.
/// - Maintains a multi-hop route table learned from `mesh_peers` gossip.
class ConnectMeshRouter {
  ConnectMeshRouter({
    this.maxHops = 4,
    this.maxSeenIds = 512,
    this.routeTtl = const Duration(seconds: 45),
  });

  final int maxHops;
  final int maxSeenIds;
  final Duration routeTtl;

  final LinkedHashSet<String> _seenIds = LinkedHashSet<String>();
  final Map<String, int> _lastSnapshotSeq = {};
  final Map<String, int> _lastPositionSeq = {};
  final Map<String, MeshRoute> _routes = {};

  /// Message types safe to flood across the mesh when broadcasting.
  /// `mesh_peers` is intentionally excluded because each node must increment
  /// `hops` by re-advertising its own route table instead of flooding verbatim.
  static const broadcastRelayTypes = {
    'state_snapshot',
    'position_sync',
    'connect_settings',
    'session_direction',
  };

  /// Records [msgId] and returns `false` if it was already seen.
  bool markSeen(String msgId) {
    if (msgId.isEmpty) return true;
    if (_seenIds.contains(msgId)) return false;
    _seenIds.add(msgId);
    while (_seenIds.length > maxSeenIds) {
      _seenIds.remove(_seenIds.first);
    }
    return true;
  }

  /// Checks whether [incoming] sequence should be applied given [lastApplied].
  /// Rejects strictly older packets within a 500-message window, while still
  /// accepting sequence resets when a peer restarts (delta >= 500).
  static bool shouldAcceptSequence(int? incoming, int? lastApplied) {
    if (incoming == null || lastApplied == null) return true;
    if (incoming > lastApplied) return true;
    return (lastApplied - incoming) >= 500;
  }

  bool acceptSnapshotSequence(String originDeviceId, int? sequence) {
    if (!shouldAcceptSequence(sequence, _lastSnapshotSeq[originDeviceId])) {
      return false;
    }
    if (sequence != null) _lastSnapshotSeq[originDeviceId] = sequence;
    return true;
  }

  bool acceptPositionSequence(String originDeviceId, int? sequence) {
    if (!shouldAcceptSequence(sequence, _lastPositionSeq[originDeviceId])) {
      return false;
    }
    if (sequence != null) _lastPositionSeq[originDeviceId] = sequence;
    return true;
  }

  void clearPeerSequences(String deviceId) {
    _lastSnapshotSeq.remove(deviceId);
    _lastPositionSeq.remove(deviceId);
  }

  /// Drops routes learned via [viaDeviceId] (e.g., when that neighbor closes).
  void removeRoutesVia(String viaDeviceId) {
    _routes.removeWhere((_, route) => route.viaDeviceId == viaDeviceId);
  }

  void pruneExpired({DateTime? now}) {
    final cutoff = (now ?? DateTime.now()).subtract(routeTtl);
    _routes.removeWhere((_, route) => route.updatedAt.isBefore(cutoff));
  }

  /// Merges a `mesh_peers` advertisement received from [viaDeviceId]. It is
  /// that device's whole list, so a route through it that is missing is gone.
  /// Returns `true` if any route was added, changed or removed.
  bool ingestAdvertisements({
    required String localDeviceId,
    required String viaDeviceId,
    required Iterable<Object?> entries,
    required bool Function(String deviceId) isTrusted,
    DateTime? now,
  }) {
    final stamp = now ?? DateTime.now();
    pruneExpired(now: stamp);
    final listed = {
      for (final raw in entries)
        if (raw is Map) raw['deviceId'],
    };
    final before = _routes.length;
    _routes.removeWhere(
      (id, route) => route.viaDeviceId == viaDeviceId && !listed.contains(id),
    );
    var changed = _routes.length != before;

    for (final raw in entries) {
      if (raw is! Map) continue;
      final peerId = raw['deviceId'];
      if (peerId is! String ||
          peerId.isEmpty ||
          peerId == localDeviceId ||
          peerId == viaDeviceId ||
          !isTrusted(peerId)) {
        continue;
      }
      final advertisedHops = (raw['hops'] as num?)?.toInt() ?? 0;
      final nextHops = advertisedHops + 1;
      if (nextHops <= 0 || nextHops > maxHops) continue;

      final existing = _routes[peerId];
      final shouldReplace =
          existing == null ||
          nextHops < existing.hops ||
          existing.viaDeviceId == viaDeviceId ||
          stamp.difference(existing.updatedAt) > routeTtl ~/ 2;
      if (!shouldReplace) continue;

      final route = MeshRoute(
        viaDeviceId: viaDeviceId,
        hops: nextHops,
        updatedAt: stamp,
        name: raw['name'] is String ? raw['name'] as String : existing?.name,
        platform: raw['platform'] is String
            ? raw['platform'] as String
            : existing?.platform,
        host: raw['host'] is String ? raw['host'] as String : existing?.host,
        port: (raw['port'] as num?)?.toInt() ?? existing?.port,
        publicKeyBase64: raw['pubKey'] is String
            ? raw['pubKey'] as String
            : existing?.publicKeyBase64,
      );
      _routes[peerId] = route;
      if (existing == null ||
          existing.viaDeviceId != route.viaDeviceId ||
          existing.hops != route.hops) {
        changed = true;
      }
    }
    return changed;
  }

  /// Next-hop direct peer to reach [targetDeviceId], or `null` if unknown.
  String? nextHopFor(
    String targetDeviceId, {
    required Set<String> directPeerIds,
    DateTime? now,
  }) {
    if (directPeerIds.contains(targetDeviceId)) return targetDeviceId;
    pruneExpired(now: now);
    final route = _routes[targetDeviceId];
    if (route == null || !directPeerIds.contains(route.viaDeviceId)) {
      return null;
    }
    return route.viaDeviceId;
  }

  /// Returns hop count for [deviceId]: 0 if directly connected, 1..maxHops if
  /// relayed via mesh, or `null` if not currently reachable.
  int? hopsFor(
    String deviceId, {
    required Set<String> directPeerIds,
    DateTime? now,
  }) {
    if (directPeerIds.contains(deviceId)) return 0;
    pruneExpired(now: now);
    final route = _routes[deviceId];
    if (route == null || !directPeerIds.contains(route.viaDeviceId)) {
      return null;
    }
    return route.hops;
  }

  /// Reachable mesh routes (excluding expired ones and those whose neighbor
  /// is no longer directly connected).
  Map<String, MeshRoute> activeRoutes({
    required Set<String> directPeerIds,
    DateTime? now,
  }) {
    pruneExpired(now: now);
    return {
      for (final entry in _routes.entries)
        if (!directPeerIds.contains(entry.key) &&
            directPeerIds.contains(entry.value.viaDeviceId))
          entry.key: entry.value,
    };
  }

  /// Builds the `peers` payload to gossip to [forDeviceId]. Routes learned
  /// from that device are left out: told back to it, a device it just lost
  /// would look reachable through us.
  List<Map<String, Object?>> buildAdvertisement({
    required Set<String> directPeerIds,
    String? forDeviceId,
    Map<String, ({String name, String platform, String host, int port, String pubKey})>
    directMetadata = const {},
    DateTime? now,
  }) {
    pruneExpired(now: now);
    final out = <Map<String, Object?>>[];
    for (final id in directPeerIds) {
      final meta = directMetadata[id];
      out.add({
        'deviceId': id,
        'hops': 0,
        if (meta != null) 'name': meta.name,
        if (meta != null) 'platform': meta.platform,
        if (meta != null) 'host': meta.host,
        if (meta != null) 'port': meta.port,
        if (meta != null) 'pubKey': meta.pubKey,
      });
    }
    for (final entry in activeRoutes(directPeerIds: directPeerIds, now: now).entries) {
      final route = entry.value;
      if (route.hops >= maxHops || route.viaDeviceId == forDeviceId) continue;
      out.add({
        'deviceId': entry.key,
        'hops': route.hops,
        if (route.name != null) 'name': route.name,
        if (route.platform != null) 'platform': route.platform,
        if (route.host != null) 'host': route.host,
        if (route.port != null) 'port': route.port,
        if (route.publicKeyBase64 != null) 'pubKey': route.publicKeyBase64,
      });
    }
    return out;
  }

  void clear() {
    _seenIds.clear();
    _lastSnapshotSeq.clear();
    _lastPositionSeq.clear();
    _routes.clear();
  }
}

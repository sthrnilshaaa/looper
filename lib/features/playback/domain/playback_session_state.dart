/// A queue entry persisted independently of Isar's auto-increment IDs.
///
/// The path is retained as a fallback because Isar IDs are local to an
/// installation and can change when a library is rebuilt.
class PlaybackSessionTrack {
  const PlaybackSessionTrack({required this.id, required this.path});

  final int id;
  final String path;

  Map<String, Object?> toJson() => {'id': id, 'path': path};

  static PlaybackSessionTrack? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final path = value['path'];
    if (id is! num || path is! String || path.isEmpty) return null;
    return PlaybackSessionTrack(id: id.toInt(), path: path);
  }
}

/// Versioned, JSON-backed snapshot of the local playback session.
class PlaybackSessionState {
  static const int currentSchemaVersion = 1;

  const PlaybackSessionState({
    required this.queue,
    required this.currentTrackId,
    required this.currentTrackPath,
    required this.queueIndex,
    required this.positionMs,
    required this.shuffleEnabled,
    required this.repeatMode,
    required this.updatedAt,
    this.volume = 1.0,
    this.queueContextId,
    this.schemaVersion = currentSchemaVersion,
  });

  final List<PlaybackSessionTrack> queue;
  final int? currentTrackId;
  final String? currentTrackPath;
  final int queueIndex;
  final int positionMs;
  final bool shuffleEnabled;
  final String repeatMode;
  final double volume;
  final DateTime updatedAt;
  final int? queueContextId;
  final int schemaVersion;

  Map<String, Object?> toJson() => {
    'schemaVersion': currentSchemaVersion,
    'queue': queue.map((track) => track.toJson()).toList(),
    'currentTrackId': currentTrackId,
    'currentTrackPath': currentTrackPath,
    'queueIndex': queueIndex,
    'positionMs': positionMs < 0 ? 0 : positionMs,
    'shuffleEnabled': shuffleEnabled,
    'repeatMode': repeatMode,
    'volume': volume.clamp(0.0, 1.0),
    'queueContextId': queueContextId,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
  };

  static PlaybackSessionState? fromJson(Object? value) {
    if (value is! Map) return null;
    final version = value['schemaVersion'];
    // Missing versions are the original in-development format. Future
    // formats must not be interpreted as if they were understood.
    if (version is num && version.toInt() > currentSchemaVersion) return null;
    final rawQueue = value['queue'];
    final queue = rawQueue is List
        ? rawQueue
              .map(PlaybackSessionTrack.fromJson)
              .whereType<PlaybackSessionTrack>()
              .toList()
        : <PlaybackSessionTrack>[];
    final currentTrackId = value['currentTrackId'];
    final currentTrackPath = value['currentTrackPath'];
    final queueIndex = value['queueIndex'];
    final positionMs = value['positionMs'];
    final updatedAt = value['updatedAt'];
    final repeatMode = value['repeatMode'];
    final shuffleEnabled = value['shuffleEnabled'];
    final volume = value['volume'];
    final queueContextId = value['queueContextId'];

    return PlaybackSessionState(
      queue: queue,
      currentTrackId: currentTrackId is num ? currentTrackId.toInt() : null,
      currentTrackPath:
          currentTrackPath is String && currentTrackPath.isNotEmpty
          ? currentTrackPath
          : null,
      queueIndex: queueIndex is num ? queueIndex.toInt() : -1,
      positionMs: positionMs is num ? positionMs.toInt().clamp(0, 1 << 60) : 0,
      shuffleEnabled: shuffleEnabled == true,
      repeatMode: repeatMode is String ? repeatMode : 'off',
      volume: volume is num ? volume.toDouble().clamp(0.0, 1.0) : 1.0,
      queueContextId: queueContextId is num ? queueContextId.toInt() : null,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        updatedAt is num ? updatedAt.toInt() : 0,
        isUtc: true,
      ),
      schemaVersion: currentSchemaVersion,
    );
  }

  /// Keeps seeks inside a known media duration. A null duration means the
  /// source has not reported one yet; zero means a known empty stream.
  static int clampPositionMs(int positionMs, {int? durationMs}) {
    final position = positionMs < 0 ? 0 : positionMs;
    if (durationMs == null) return position;
    if (durationMs <= 0) return 0;
    return position.clamp(0, durationMs - 1).toInt();
  }
}

part of 'playback_notifier.dart';

extension _PlaybackListenTracking on Playback {
  Future<void> _recordCachedPlay(String key) async {
    final started = DateTime.now();
    try {
      final path = await ConnectLanCache.instance.libraryPath(key);
      if (path == null) return;
      await DbService.isar.writeTxn(() async {
        final song = await DbService.isar.songs.getByPath(path);
        if (song == null) return;
        if (song.lastPlayed == null || song.lastPlayed!.isBefore(started)) {
          song.lastPlayed = started;
        }
        song.playCount++;
        await DbService.isar.songs.put(song);
        await _logPlayEvent(song, playedAt: started);
      });
    } catch (error) {
      LoggerHelper.write('Connect history update failed', error);
    }
  }

  /// Logs a timestamped "song started playing" event for Looper Analyze,
  /// alongside the [Song.playCount]/[Song.lastPlayed] aggregate already
  /// updated by the caller. Must be called from within the same writeTxn.
  /// Denormalizes song fields onto the row so history stays meaningful even
  /// if the song is later retagged, moved, or removed from the library.
  /// Returns the new row's id so real listened time can be topped up onto
  /// it later, as playback actually happens (see _flushListenedTime).
  Future<int> _logPlayEvent(Song song, {DateTime? playedAt}) async {
    final id = await DbService.isar.playEvents.put(
      PlayEvent()
        ..songId = song.id
        ..songPath = song.path
        ..songTitle = song.title
        ..artist = song.artist
        ..album = song.album
        ..genre = song.genre
        ..durationMs = song.duration
        ..playedAt = playedAt ?? DateTime.now(),
    );
    TasteProfileStore.onPlayEventRecorded();

    // Keep the log bounded for long-term use: once it grows past ~20k rows,
    // trim the oldest ~500 so it never grows unbounded over years of use.
    const maxEntries = 20000;
    const trimCount = 500;
    final total = await DbService.isar.playEvents.count();
    if (total > maxEntries) {
      final oldest = await DbService.isar.playEvents
          .where()
          .sortByPlayedAt()
          .limit(trimCount)
          .findAll();
      if (oldest.isNotEmpty) {
        await DbService.isar.playEvents.deleteAll(
          oldest.map((e) => e.id).toList(),
        );
      }
    }

    return id;
  }

  /// Starts a new real-time "actually listening" segment. Called only from
  /// mpv's own authoritative `playing` signal (core-idle derived - see the
  /// `player.stream.playing` subscription in [_init]), never optimistically,
  /// so a song sitting paused/buffered never accrues time.
  void _startListenSegment() {
    // Following another device, the sound here is its song: it was counted
    // on this phone's last own song instead.
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    if (state.isRemoteControl) return;
    _listenSegmentStart = DateTime.now();
  }

  Future<void> _checkpointListenedTimeIfDue() async {
    if (_listenSegmentStart == null) return;
    if (DateTime.now().difference(_lastListenCheckpoint) <
        Playback._listenCheckpointInterval) {
      return;
    }
    _lastListenCheckpoint = DateTime.now();
    _pauseListenSegment();
    await _flushListenedTime();
    _startListenSegment();
  }
}

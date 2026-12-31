part of 'playback_notifier.dart';

extension _PlaybackListenTracking on Playback {
  /// Ends the song's listening: what is heard from here on is another play's.
  void _endListen() {
    _listenId++;
    _pauseListenSegment();
    unawaited(_flushListenedTime());
    _activeListenSongPath = null;
    _activePlayEventId = null;
    _loadedUnplayed = null;
    _pendingListenedMs = 0;
  }

  /// [song] has started: counts the play, logs its event, and points the
  /// listening time since [_endListen] at it. With [play] false it is only
  /// loaded (a paused restore), and counts once it is first heard.
  ///
  /// [continues]: the same play goes on (a dropped stream opened again, back
  /// from another device), which counted the song a second time.
  /// [together]: heard here along with another device ("Both").
  Future<void> _recordPlayStart(
    Song song, {
    bool play = true,
    bool continues = false,
    bool together = false,
    int? sourcePlaylistId,
    int? listen,
  }) async {
    listen ??= _listenId;
    var eventId = continues ? _recentPlays[song.path] : null;
    final counts = play && eventId == null;

    if (song.path.startsWith('connect-')) {
      // A song streamed from another device's Wi-Fi share has no row here:
      // never store its per-session placeholder. The event alone holds the
      // play, until the song's copy is saved.
      if (!song.path.startsWith(ConnectTrackDescriptor.lanPathPrefix)) return;
      if (counts) {
        final id = await DbService.isar.writeTxn(() => _logPlayEvent(song));
        eventId = id;
        unawaited(_moveToCachedCopy(song.path, id));
      }
    } else {
      await DbService.isar.writeTxn(() async {
        final dbSong = await DbService.isar.songs
            .filter()
            .pathEqualTo(song.path)
            .findFirst();

        final songToUpdate = dbSong ?? song;
        if (counts) {
          songToUpdate.lastPlayed = DateTime.now();
          if (sourcePlaylistId != null) {
            final playlist = await DbService.isar.playlists.get(
              sourcePlaylistId,
            );
            if (playlist != null) {
              playlist.lastPlayed = songToUpdate.lastPlayed;
              await DbService.isar.playlists.put(playlist);
            }
          }
          songToUpdate.playCount++;
        }
        await DbService.isar.songs.put(songToUpdate);
        if (counts) eventId = await _logPlayEvent(songToUpdate);

        if (dbSong != null) {
          song.id = dbSong.id;
          song.isFavorite = dbSong.isFavorite;
          song.playCount = dbSong.playCount;
          song.lastPlayed = dbSong.lastPlayed;
        }
      });
    }

    if (counts) {
      if (!together) _recentPlays.clear();
      _recentPlays[song.path] = eventId!;
    }
    // Another song started while this was being stored.
    if (listen != _listenId) return;
    _activeListenSongPath = song.path;
    _activePlayEventId = eventId;
    _lastListenCheckpoint = DateTime.now();
    if (eventId == null) _loadedUnplayed = song;
    // The `playing` event is only sent on a change, so it can be missing.
    if (player.state.playback.playing) _startListenSegment();
  }

  /// [track] is heard here along with another device. Only songs with a saved
  /// Wi-Fi copy were counted, so this phone's own files
  /// never reached History or Looper Analyze.
  Future<void> _recordTogetherPlay(ConnectTrackDescriptor track) async {
    final listen = _listenId;
    // Joined midway: if it was already heard here, that play goes on.
    final continues = _remotePositionNow() > const Duration(seconds: 10);
    try {
      final song =
          await _resolveConnectTrack(track) ?? track.toPlaceholderSong();
      // Not in this library and not shared over Wi-Fi: nothing to count here.
      if (song.id == Isar.autoIncrement && !song.path.startsWith('connect-')) {
        return;
      }
      await _recordPlayStart(
        song,
        continues: continues,
        together: true,
        listen: listen,
      );
    } catch (error, stack) {
      LoggerHelper.write('Recording a shared play failed', error, stack);
    }
  }

  /// Moves a play logged for a Wi-Fi stream to the song's saved copy, once
  /// that is complete. Without a copy (saving is off) the event stays as is.
  Future<void> _moveToCachedCopy(String path, int eventId) async {
    try {
      final copy = await ConnectLanCache.instance.libraryPath(
        path.substring(ConnectTrackDescriptor.lanPathPrefix.length),
      );
      if (copy == null) return;
      await DbService.isar.writeTxn(() => moveSharedPlay(eventId, copy));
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
        ..songId = song.id == Isar.autoIncrement ? null : song.id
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
    // Following another device without playing along: any sound left here
    // isn't a song of its own.
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    if (state.isRemoteControl && !_ltActive) return;
    _listenSegmentStart ??= DateTime.now();
    // Restored paused (after a restart) and heard now: this is its play. It
    // was in neither History nor Looper Analyze.
    final loaded = _loadedUnplayed;
    if (loaded == null) return;
    _loadedUnplayed = null;
    unawaited(
      _recordPlayStart(loaded).catchError((Object e, StackTrace stack) {
        LoggerHelper.write('Recording a resumed play failed', e, stack);
      }),
    );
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

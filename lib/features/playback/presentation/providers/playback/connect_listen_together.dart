// The extension drives the notifier's own state, as its methods would.
// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

part of 'playback_notifier.dart';

/// Looper Connect "Listen together": while this device controls another one,
/// it also plays the same song here, kept on the other device's timeline.
///
/// The app state stays in remote-control mode (controls go to the other
/// device, the UI shows its queue); only the audio engine is driven locally.
/// Songs come from this library when present, else from the other device's
/// share.
extension _ListenTogether on Playback {
  /// How long a song may take to open or start before it counts as stuck.
  static const _ltStartLimit = Duration(seconds: 8);

  static const _settleAfterSeek = Duration(milliseconds: 1500);
  static const _tightSettleAfterSeek = Duration(milliseconds: 500);

  bool get _listeningTogether =>
      state.isRemoteControl && ConnectRuntime.instance.playAlong;

  /// Where the other device's playback is now (or was at [at]), on its own
  /// timeline.
  Duration _remotePositionNow([DateTime? at]) {
    final anchorTime = _remotePositionAnchorTime;
    if (anchorTime == null || !state.isPlaying) return _remotePositionAnchor;
    final now =
        _remotePositionAnchor + (at ?? DateTime.now()).difference(anchorTime);
    return state.duration > Duration.zero && now > state.duration
        ? state.duration
        : now;
  }

  void _syncListenTogether() {
    if (!_listeningTogether) return;
    unawaited(
      _ltRun().catchError((Object error, StackTrace stack) {
        LoggerHelper.write('Listen together sync failed', error, stack);
      }),
    );
  }

  /// One sync at a time; snapshots that arrive meanwhile collapse into one
  /// more pass with the latest state.
  Future<void> _ltRun() async {
    if (_ltBusy) {
      _ltAgain = true;
      return;
    }
    _ltBusy = true;
    try {
      do {
        _ltAgain = false;
        await _ltApply();
      } while (_ltAgain && _listeningTogether);
    } finally {
      _ltBusy = false;
    }
  }

  Future<void> _ltApply() async {
    if (!_listeningTogether) return;
    // The screen already shows the picked song; the sound follows the other
    // device's answer.
    if (_remoteTap?.songKey != null) return;
    final audio = ref.read(audioServiceProvider);
    final track = ConnectRuntime.instance.remoteSnapshot?.track;
    if (track == null) {
      if (_ltTrackKey != null && player.state.playback.playing) {
        await audio.pause();
      }
      return;
    }

    if (track.trackKey != _ltTrackKey) {
      final failedWithSameSource =
          track.trackKey == _ltFailedTrackKey &&
          track.lanUrl == _ltFailedLanUrl;
      // One network hiccup kept this device silent for the whole song, until
      // the mode was changed. Tried again after 10 s, 20 s, 40 s...
      if (failedWithSameSource &&
          DateTime.now().difference(_ltFailedAt) <
              Duration(seconds: 10 << (_ltFails - 1).clamp(0, 4))) {
        return;
      }
      final generation = ++_ltGeneration;
      final source = await _ltSourceFor(track);
      if (generation != _ltGeneration || !_listeningTogether) return;
      if (source == null) {
        _ltFails = track.trackKey == _ltFailedTrackKey ? _ltFails + 1 : 1;
        _ltFailedAt = DateTime.now();
        _ltFailedTrackKey = track.trackKey;
        _ltFailedLanUrl = track.lanUrl;
        _ltTrackKey = null;
        LoggerHelper.record('[connect] nothing to play here (try $_ltFails)');
        if (player.state.playback.playing) await audio.pause();
        if (_ltFails > 1) return; // Said once.
        ConnectPill.show(
          'Listen together: "${track.title}" is not available on this device',
          isError: true,
        );
        return;
      }
      if (!_ltActive) {
        _ltActive = true;
        _ltBaseRate = player.state.settings.rate;
      }
      _ltTrackKey = track.trackKey;
      _ltUnrecorded = track;
      _endListen();
      _ltOpenedAt = DateTime.now();
      _ltFailedTrackKey = null;
      _ltFailedLanUrl = null;
      await _ltSetRate(1.0);
      await audio.play(
        source,
        metadata: {
          'title': track.title,
          'artist': track.artist ?? currentL10n().unknownArtist,
          'album': track.album ?? currentL10n().unknownAlbum,
          if (track.artworkUrl != null) 'artPath': track.artworkUrl!,
          if (track.durationMs != null) 'duration': track.durationMs!,
        },
        play: false,
      );
      if (generation != _ltGeneration || !_listeningTogether) return;
      if (_localHold || _ltShouldHold) return;
      await _ltJumpToRemote(audio);
      return;
    }

    if (!state.isPlaying) {
      if (player.state.playback.playing) await audio.pause();
      _ltDrift.pause();
      await _ltSetRate(1.0);
      return;
    }
    if (_localHold || _ltShouldHold) {
      if (player.state.playback.playing) await audio.pause();
      _ltDrift.pause();
      return;
    }
    if (!player.state.playback.playing) {
      // Told to play, still loading. A jump throws away what has loaded, and
      // one per position tick (10 a second) kept a slow connection silent.
      final starting = player.state.playback.playWhenReady;
      if (starting && DateTime.now().difference(_ltLastSeek) < _ltStartLimit) {
        return;
      }
      if (starting && _ltReopen(track)) return;
      if (!await _ltJumpToRemote(audio)) _ltReopen(track);
      return;
    }
    final zeroLatency = ConnectRuntime.instance.zeroLatencySync;
    final settleAfterSeek = zeroLatency
        ? _tightSettleAfterSeek
        : _settleAfterSeek;
    if (player.state.network.buffering ||
        DateTime.now().difference(_ltLastSeek) < settleAfterSeek ||
        // Tight correction against a guessed clock would only add error.
        (zeroLatency && !ConnectRuntime.instance.isClockReady)) {
      return;
    }

    final local = await _audiblePosition();
    if (local == null || !_listeningTogether || !state.isPlaying) return;
    final fix = _ltDrift.add(
      local.positionMs - _remotePositionNow(local.at).inMilliseconds,
      tight: zeroLatency,
    );
    await _ltSetRate(fix.rate);
    if (fix.seek) await _ltJumpToRemote(audio);
  }

  /// The other device says "playing" but its sound isn't moving yet.
  bool get _ltShouldHold =>
      state.isPlaying &&
      _ltHost.shouldHold(
        DateTime.now().millisecondsSinceEpoch,
        tight: ConnectRuntime.instance.zeroLatencySync,
      );

  /// The song never opened or stopped loading: the next position tick opens
  /// it again. Twice per song.
  bool _ltReopen(ConnectTrackDescriptor track) {
    final left = state.duration - _remotePositionNow();
    if (DateTime.now().difference(_ltOpenedAt) < _ltStartLimit ||
        _ltTrackKey != track.trackKey ||
        state.duration > Duration.zero && left < const Duration(seconds: 5)) {
      return false;
    }
    if (_ltReopenedKey != track.trackKey) {
      _ltReopenedKey = track.trackKey;
      _ltReopens = 0;
    }
    if (_ltReopens >= 2) return false;
    _ltReopens++;
    LoggerHelper.record(
      '[connect] no sound here from "${track.title}", '
      'opening it again ($_ltReopens)',
    );
    _ltTrackKey = null;
    return true;
  }

  /// False when the song isn't open yet.
  Future<bool> _ltJumpToRemote(AudioService audio) async {
    // mpv refuses to seek until the song is open, a moment after play()
    // returns. Not open after a second: the next position tick tries again.
    final key = _ltTrackKey;
    for (var tries = 0; ; tries++) {
      // No seek before the song is open: each refused one broke off its
      // loading, 10 a second (631 in one minute), and it never opened.
      if (player.state.playback.duration > Duration.zero) {
        try {
          await audio.seek(_ltTarget());
          break;
        } on MpvCommandException {
          // Open, but not ready to seek: tried again below.
        }
      }
      if (tries == 9) return false;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      if (!_listeningTogether ||
          key != _ltTrackKey ||
          key != ConnectRuntime.instance.remoteSnapshot?.track?.trackKey) {
        return true;
      }
    }
    if (state.isPlaying) {
      // This phone's own last pause may have faded out and left the volume at
      // zero: "Both" then played here without any sound.
      if (_fader.factor < 1) _fader.set(1);
      await audio.resume();
      final heard = _ltUnrecorded;
      if (heard != null && key == _ltTrackKey) {
        _ltUnrecorded = null;
        unawaited(_recordTogetherPlay(heard));
      }
      _ltDrift.onSeek();
    } else if (player.state.playback.playing) {
      await audio.pause();
    }
    _ltLastSeek = DateTime.now();
    return true;
  }

  Duration _ltTarget() {
    var target = _remotePositionNow();
    if (state.isPlaying) {
      target += Duration(milliseconds: _ltDrift.seekLeadMs);
      if (state.duration > Duration.zero && target > state.duration) {
        target = state.duration;
      }
    }
    return target;
  }

  Future<void> _ltSetRate(double rate) async {
    if ((player.state.settings.rate - rate).abs() < 0.001) return;
    try {
      await player.setRate(rate);
    } catch (_) {}
  }

  /// What to open for [track]: this library's own copy first (no network),
  /// then the other device's share.
  Future<String?> _ltSourceFor(ConnectTrackDescriptor track) async {
    try {
      final local = await _resolveConnectTrack(track);
      if (local != null &&
          !local.path.startsWith('connect-') &&
          (isUrlPath(local.path) || await File(local.path).exists())) {
        return local.path;
      }
    } catch (error, stack) {
      LoggerHelper.write(
        'Listen together could not resolve a track',
        error,
        stack,
      );
    }
    track.rememberForCache();
    final lan = track.lanUrl == null
        ? null
        : ConnectLanCache.instance.sourceFor(track.trackKey, track.lanUrl);
    return lan ?? track.uri;
  }

  /// Stops playing along. Returns true when the engine holds a listen-together
  /// track, so the caller reloads the local song instead of resuming it.
  Future<bool> _ltStop() async {
    _ltGeneration++;
    final wasActive = _ltActive;
    _ltActive = false;
    _ltTrackKey = null;
    _ltFailedTrackKey = null;
    _ltFailedLanUrl = null;
    if (!wasActive) return false;
    _ltUnrecorded = null;
    _endListen();
    try {
      await ref.read(audioServiceProvider).pause();
    } catch (_) {}
    await _ltSetRate(_ltBaseRate);
    return true;
  }

  void _onListenTogetherToggled(bool enabled) {
    unawaited(
      Future<void>.microtask(() async {
        if (_playbackDisposed || !state.isRemoteControl) return;
        if (enabled) {
          _syncListenTogether();
        } else {
          await _ltStop();
          ConnectRuntime.instance.pausedHere = false;
        }
      }),
    );
  }

  /// This device's playback with every queued song shareable, for another
  /// device taking it over ("Play here" there).
  Map<String, Object?>? _buildConnectHandoff() {
    final snapshot = _buildConnectSnapshot();
    if (snapshot == null) return null;
    return {
      ...snapshot,
      'queueSummary': state.queue
          .map((song) => _connectWire(song).toJson())
          .toList(),
    };
  }

  /// "Play here": continue another device's queue on this one, from where
  /// it was.
  Future<void> _applyConnectHandoff(Map<String, dynamic> handoff) async {
    final before = _localStateBeforeTakeover;
    _localStateBeforeTakeover = null;
    var started = false;
    try {
      await _playConnectHandoff(handoff, onStart: () => started = true);
    } finally {
      if (started) {
        // Kept until now so the cover didn't blink; the song has its own.
        state = state.copyWith(remoteArtworkBytes: null, remoteTrackKey: null);
      } else if (before != null) {
        await _restoreLocalState(before);
        final song = before.currentSong;
        if (_engineHeldRemoteTrack && song != null) {
          await play(song, play: false, initialPosition: before.position);
        }
      }
    }
  }

  Future<void> _playConnectHandoff(
    Map<String, dynamic> handoff, {
    required void Function() onStart,
  }) async {
    final snapshot = ConnectPlaybackSnapshot.fromJson(handoff);
    final queue = await _resolveConnectQueue(handoff['queueSummary']);
    var index = snapshot.queueIndex;
    final track = snapshot.track;
    if (track != null &&
        (index < 0 || index >= queue.length || !track.matches(queue[index]))) {
      index = queue.indexWhere(track.matches);
      if (index < 0) {
        queue.insert(
          0,
          await _resolveConnectTrack(track) ?? track.toPlaceholderSong(),
        );
        index = 0;
      }
    }
    if (queue.isEmpty) return;
    var positionMs = snapshot.positionMs;
    final sentAtMs = snapshot.sentAtMs;
    if (snapshot.isPlaying && sentAtMs != null) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - sentAtMs;
      if (elapsed > 0 && elapsed < 5000) positionMs += elapsed;
    }
    if (snapshot.shuffleEnabled != state.isShuffle) {
      state = state.copyWith(isShuffle: snapshot.shuffleEnabled);
    }
    onStart();
    _setConnectQueue(queue, index < 0 ? 0 : index);
    await _playConnectQueueIndex(_currentIndex, positionMs: positionMs);
    if (!snapshot.isPlaying) await _pauseFromUser();
  }
}

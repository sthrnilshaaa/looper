part of 'playback_notifier.dart';

extension _PlaybackQueueReplan on Playback {
  /// Next, next, next: what the app queued is not what the user wants now.
  /// Waits for the skipping to pause, then swaps those songs for others.
  void _replanIfRestless() {
    _replanTimer?.cancel();
    final skips = ListeningSession.mood.run.length;
    if (skips < _skipsAtReplan) _skipsAtReplan = 0;
    if (skips - _skipsAtReplan < 3) return;
    _replanTimer = Timer(const Duration(milliseconds: 1500), () {
      if (_soloQueue ||
          playbackState.currentSong == null ||
          _autoAdded.isEmpty) {
        return;
      }
      _skipsAtReplan = skips;
      _dropAutoAdded();
      unawaited(_ensureDynamicQueue());
    });
  }

  /// Removes upcoming songs the app queued; the user's own choices stay.
  void _dropAutoAdded() {
    // A next song already loaded for a crossfade has to stay.
    final first =
        _currentIndex + 1 + _manualQueueCount + (_nextIsArmed ? 1 : 0);
    for (var i = _playlist.length - 1; i >= first; i--) {
      final song = _playlist[i];
      if (!_autoAdded.remove(song)) continue;
      _playlist.removeAt(i);
      _originalPlaylist.removeWhere((s) => identical(s, song));
    }
    _publishQueue();
  }
}

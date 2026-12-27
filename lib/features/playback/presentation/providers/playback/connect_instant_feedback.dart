// The extension drives the notifier's own state, as its methods would.
// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

part of 'playback_notifier.dart';

/// A tap sent to the other device, shown here before that device answers.
class _RemoteTap {
  _RemoteTap({
    required this.before,
    this.playing,
    this.songKey,
    this.passed = const {},
  });

  /// What was on screen, put back when no answer comes.
  final PlaybackState before;
  final bool? playing;
  final String? songKey;

  /// Songs shown before [songKey]: a late message about one of them (three
  /// quick "next" taps) is not the answer yet.
  final Set<String> passed;
  Timer? loading;
  Timer? limit;

  bool answeredBy(ConnectPlaybackSnapshot snapshot) {
    final key = snapshot.track?.trackKey;
    if (songKey != null && key != songKey && passed.contains(key)) return false;
    return playing == null || snapshot.isPlaying == playing;
  }
}

/// Looper Connect: while another device plays, every tap goes there first and
/// the screen used to change only when its answer came back, so a tap felt
/// lost. Here it changes at once, shows loading while it waits, and goes back
/// if no answer comes.
extension _InstantFeedback on Playback {
  static String? _keyOf(Song? song) =>
      song == null ? null : ConnectTrackDescriptor.fromSong(song).trackKey;

  /// [songs] are the ones being sent with a "play" command.
  void _showRemoteTap(
    String command,
    Map<String, Object?> arguments,
    List<Song>? songs,
  ) {
    // Not reachable: sending fails in a moment and says so.
    if (!ConnectRuntime.instance.isActiveReachable) return;
    switch (command) {
      case 'toggle_play_pause':
        if (state.currentSong == null) return;
        final playing = !state.isPlaying;
        _waitForAnswer(playing: playing);
        _remotePositionAnchor = _remotePositionNow();
        _remotePositionAnchorTime = DateTime.now();
        state = state.copyWith(isPlaying: playing);
        _updateRemotePositionTimer(playing);
        _syncListenTogether(); // This phone's own sound reacts at once too.
      case 'next':
        _showRemoteSong(_songBeside(1));
      case 'previous':
        // The other device starts the song over when it is past 3 s.
        if (arguments['force'] != true && state.position.inSeconds > 3) {
          _lastSeekTime = DateTime.now();
          _remotePositionAnchor = Duration.zero;
          _remotePositionAnchorTime = _lastSeekTime;
          state = state.copyWith(position: Duration.zero);
        } else {
          _showRemoteSong(_songBeside(-1));
        }
      case 'jump_to_index':
        _showRemoteSong(state.queue.elementAtOrNull(arguments['index'] as int));
      case 'play' || 'play_queue':
        final index = command == 'play' ? 0 : arguments['queueIndex'] as int?;
        _showRemoteSong(songs?.elementAtOrNull(index ?? 0));
      case 'toggle_shuffle':
        state = state.copyWith(isShuffle: !state.isShuffle);
      case 'cycle_repeat':
        state = state.copyWith(
          repeatMode: RepeatMode
              .values[(state.repeatMode.index + 1) % RepeatMode.values.length],
        );
    }
  }

  /// A song picked while the link is down is sent once it is back.
  void _holdTap(String command, Map<String, Object?> arguments) {
    final runtime = ConnectRuntime.instance;
    final device = runtime.activeDeviceId;
    if (device == null || runtime.isActiveReachable) return;
    if (!const {'play', 'play_queue', 'jump_to_index'}.contains(command))
      return;
    _dropHeldTap();
    final since = DateTime.now();
    void check() {
      final active = runtime.activeDeviceId;
      if (_playbackDisposed ||
          !state.isRemoteControl ||
          (active != null && active != device) ||
          DateTime.now().difference(since) > _heldTapLimit) {
        _dropHeldTap();
      } else if (runtime.isActiveReachable) {
        _dropHeldTap();
        _sendRemoteCommand(command, arguments: arguments);
      }
    }

    runtime.addListener(check);
    _heldTapListener = check;
    ConnectPill.show(
      currentL10n().connectPlaysOnReconnect(
        connectPeerTitle(device, runtime.activeDeviceName),
      ),
      deviceId: device,
      icon: LucideIcons.clock,
    );
  }

  /// Also on any newer tap: only the last pick plays.
  void _dropHeldTap() {
    final listener = _heldTapListener;
    if (listener == null) return;
    _heldTapListener = null;
    ConnectRuntime.instance.removeListener(listener);
  }

  /// A song picked longer ago than this shouldn't start by surprise.
  static const _heldTapLimit = Duration(minutes: 1);

  Song? _songBeside(int step) {
    final key = _keyOf(state.currentSong);
    final at = state.queue.indexWhere((song) => _keyOf(song) == key);
    if (at < 0) return null;
    final next = at + step;
    if (next == state.queue.length && state.repeatMode == RepeatMode.all) {
      return state.queue.first;
    }
    return next < 0 ? null : state.queue.elementAtOrNull(next);
  }

  void _showRemoteSong(Song? song) {
    if (song == null) return;
    final descriptor = ConnectTrackDescriptor.fromSong(song);
    // A copy: this library's own song object must not carry remote state.
    final shown = descriptor.toPlaceholderSong()..artPath = song.artPath;
    _waitForAnswer(songKey: descriptor.trackKey);
    // The position anchor stays with the song that still sounds.
    _updateRemotePositionTimer(false);
    state = state.copyWith(
      currentSong: shown,
      position: Duration.zero,
      duration: Duration(milliseconds: song.duration ?? 0),
      isPlaying: true,
      isBuffering: true,
      remoteArtworkBytes: null,
    );
  }

  void _waitForAnswer({bool? playing, String? songKey}) {
    final old = _remoteTap;
    old?.loading?.cancel();
    old?.limit?.cancel();
    final tap = _remoteTap = _RemoteTap(
      before: old?.before ?? state,
      playing: playing,
      songKey: songKey ?? old?.songKey,
      passed: {...?old?.passed, if (songKey != null) ?_keyOf(state.currentSong)}
        ..remove(songKey ?? old?.songKey),
    );
    // Most answers come sooner; a spinner for those would only flicker.
    tap.loading = Timer(const Duration(milliseconds: 250), () {
      if (_playbackDisposed || !identical(tap, _remoteTap)) return;
      state = state.copyWith(isBuffering: true);
    });
    tap.limit = Timer(const Duration(seconds: 6), () {
      if (_playbackDisposed || !identical(tap, _remoteTap)) return;
      LoggerHelper.record('[connect] no answer to a tap in 6 s');
      _undoRemoteTap();
      ConnectPlayHere.showNoAnswer();
    });
  }

  void _endRemoteTap() {
    final tap = _remoteTap;
    if (tap == null) return;
    _remoteTap = null;
    tap.loading?.cancel();
    tap.limit?.cancel();
    if (!_playbackDisposed && state.isBuffering) {
      state = state.copyWith(isBuffering: false);
    }
  }

  void _undoRemoteTap() {
    final before = _remoteTap?.before;
    _endRemoteTap();
    if (before == null || !state.isRemoteControl) return;
    state = state.copyWith(
      currentSong: before.currentSong,
      position: before.position,
      duration: before.duration,
      isPlaying: before.isPlaying,
      remoteArtworkBytes: before.remoteArtworkBytes,
    );
    // Newer than [before] when messages arrived meanwhile.
    final latest = ConnectRuntime.instance.remoteSnapshot;
    if (latest != null) _applyConnectSnapshot(latest);
  }

  /// The device this one followed is gone: go on here with its song and
  /// queue, from where it was.
  Future<void> _continueHere({required bool play}) async {
    final runtime = ConnectRuntime.instance;
    final snapshot = runtime.remoteSnapshot;
    var position = _remotePositionNow();
    // Its clock ran on alone to the end of the song: start the song over.
    if (state.duration > Duration.zero &&
        state.duration - position < const Duration(seconds: 1)) {
      position = Duration.zero;
    }
    LoggerHelper.record('[connect] the other device is gone, going on here');
    _endRemoteTap();
    await runtime.continueHere(
      snapshot?.track == null
          ? null
          : {
              ...snapshot!.toJson(),
              'positionMs': position.inMilliseconds,
              'isPlaying': play,
              'sentAtMs': null,
            },
    );
  }
}

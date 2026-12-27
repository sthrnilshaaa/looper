// The extension drives the notifier's own state, as its methods would.
// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member

part of 'playback_notifier.dart';

/// Looper Connect: the media notification (also headset buttons, a call, an
/// unplugged headphone) speaks for this phone only; the app speaks for every
/// connected device.
///
/// Paused there, this phone goes quiet while the others play on:
/// - playing along with another device: it just stops following the sound.
/// - leading a zone: the others follow this phone's clock, so its state stays
///   "playing" and [_holdTick] moves the position in place of the silent
///   player, through the queue, until play is pressed again.
extension _LocalHold on Playback {
  bool get _localHold => ConnectRuntime.instance.pausedHere;

  /// This phone leads and at least one linked device plays along.
  bool get _leadsZone =>
      !state.isRemoteControl && ConnectRuntime.instance.hasLiveZone;

  /// Next, previous, shuffle... from the notification would reach the others.
  bool get _osCommandReachesOthers => state.isRemoteControl || _leadsZone;

  Future<void> _onOsSkip({required bool next}) async {
    if (_osCommandReachesOthers &&
        LocalJsonStore.readSync(LocalJsonStore.connectNotificationSkips) !=
            true) {
      final context = rootNavigatorKey.currentContext;
      if (_skipPromptOpen || context == null) return;
      final runtime = ConnectRuntime.instance;
      final leader = runtime.activeDeviceId;
      final listeners = runtime.liveZone;
      final song = state.currentSong?.path;
      _skipPromptOpen = true;
      try {
        final l10n = context.l10n;
        final allow = await showConnectConfirmSheet(
          context,
          title: next ? l10n.skipNext : l10n.previousLabel,
          subtitle: Platform.isAndroid
              ? l10n.connectNotificationSkipPrompt
              : l10n.connectMediaKeySkipPrompt,
          action: Platform.isAndroid
              ? l10n.connectAlwaysAllowSkips
              : l10n.connectAlwaysAllow,
        );
        if (!allow || _playbackDisposed) return;
        unawaited(
          LocalJsonStore.write(LocalJsonStore.connectNotificationSkips, true),
        );
        // A lock-screen prompt may be answered much later.
        if (!_osCommandReachesOthers ||
            leader != runtime.activeDeviceId ||
            !setEquals(listeners, runtime.liveZone) ||
            song != state.currentSong?.path) {
          return;
        }
      } finally {
        _skipPromptOpen = false;
      }
    }
    if (next) {
      await skipNext();
    } else {
      await skipPrevious();
    }
  }

  /// The leader's position while its own player is silent.
  Duration get _heldPosition => _isTransitioning
      ? state.position
      : _holdFrom + DateTime.now().difference(_holdAt);

  void _anchorHold(Duration position) {
    _holdFrom = position;
    _holdAt = DateTime.now();
  }

  void _holdLeader() {
    if (_localHold) return;
    LoggerHelper.record('[connect] paused here only, the others play on');
    final director = ref.read(audioServiceProvider).transitionDirector;
    if (director.isRunning) {
      // The clock below follows one song; the other half of a crossfade
      // would play on.
      director.completeHandoverImmediately();
      unawaited(ref.read(audioServiceProvider).pause());
    } else {
      _cancelNextLoad();
    }
    _silenceTimer?.cancel();
    _songCompletionTimer?.cancel();
    _pauseListenSegment();
    unawaited(_flushListenedTime());
    _anchorHold(state.position);
    _holdAloneSince = null;
    ConnectRuntime.instance.pausedHere = true;
    _holdTimer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _holdTick(),
    );
  }

  void _holdTick() {
    if (_playbackDisposed || !_localHold || state.isRemoteControl) {
      _holdTimer?.cancel();
      _holdTimer = null;
      return;
    }
    if (!state.isPlaying) {
      _clearHold();
      return;
    }
    if (ConnectRuntime.instance.hasLiveZone) {
      _holdAloneSince = null;
    } else {
      // Nobody is listening any more: an ordinary pause. A dropped link gets
      // 30 s to come back, or a short Wi-Fi gap would stop the others.
      final since = _holdAloneSince ??= DateTime.now();
      if (ConnectRuntime.instance.zoneMembers.isEmpty ||
          DateTime.now().difference(since) > const Duration(seconds: 30)) {
        unawaited(_endLeaderHold(playing: false));
        return;
      }
    }
    if (_isTransitioning) {
      _anchorHold(state.position);
      return;
    }
    final position = _heldPosition;
    if (state.duration > Duration.zero && position >= state.duration) {
      state = state.copyWith(position: state.duration);
      _onTrackCompleted(immediate: true);
    } else {
      state = state.copyWith(position: position);
    }
  }

  void _clearHold() {
    _holdTimer?.cancel();
    _holdTimer = null;
    ConnectRuntime.instance.pausedHere = false;
  }

  /// Hands the clock back to the player, moved to where the others are.
  Future<void> _endLeaderHold({required bool playing}) async {
    if (!_localHold) return;
    final position = _heldPosition;
    _clearHold();
    // Drops the player's late reports of where it was paused.
    _lastSeekTime = DateTime.now();
    // Used when a Stop unloaded the song and it has to be opened again.
    _resumePositionAfterStop = position;
    state = state.copyWith(position: position, isPlaying: playing);
    if (!playing) _updateNotification();
    try {
      await player.seek(position);
    } on MpvCommandException {
      // Nothing loaded: _resumeCurrent opens the song at that position.
    }
  }

  /// Hear it on this phone again: "Play here" on the Connect notification
  /// (Android can remove the media one while paused), or "Both" in the app.
  Future<void> _playHereAgain() async {
    final deviceGone =
        state.isRemoteControl && !ConnectRuntime.instance.isActiveReachable;
    if (!_localHold && !deviceGone) return;
    // A blocked play would pause the others too: stay as it is.
    if (ref.read(settingsProvider).audioFocus &&
        await ref.read(audioServiceProvider).isOnCall()) {
      return;
    }
    if (deviceGone) return _continueHere(play: true);
    if (state.isRemoteControl) return _osPlayWhileRemote();
    await _endLeaderHold(playing: true);
    await _resumeFromUser();
  }

  void _onPausedHereChanged(bool paused) {
    if (_playbackDisposed) return;
    state = state.copyWith(pausedHere: paused);
    _updateWidgetState();
  }

  /// Play or pause from the notification while another device is controlled.
  Future<void> _osPlayWhileRemote() async {
    if (_listeningTogether && !ConnectRuntime.instance.isActiveReachable) {
      return _continueHere(play: true);
    }
    final audio = ref.read(audioServiceProvider);
    if (!_listeningTogether || _ltTrackKey == null) {
      // The system already started this phone's own old song. Sound belongs
      // to the other device in this mode.
      ConnectRuntime.instance.pausedHere = false;
      await audio.pause();
      _syncListenTogether();
      return;
    }
    ConnectRuntime.instance.pausedHere = false;
    await _ltJumpToRemote(audio); // Pauses again if the other one is paused.
  }

  void _osPauseWhileRemote({bool unloaded = false}) {
    if (!_listeningTogether) return;
    LoggerHelper.record('[connect] paused here only, the other plays on');
    if (unloaded) _ltTrackKey = null;
    ConnectRuntime.instance.pausedHere = true;
  }
}

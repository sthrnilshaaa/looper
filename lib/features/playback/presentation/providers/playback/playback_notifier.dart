import 'package:looper_player/features/connect/presentation/connect_ui.dart'
    show connectPeerTitle;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/features/library/data/scanner/windows_tag_reader.dart';
import 'package:looper_player/features/library/data/scanner/linux_tag_reader.dart';
import 'package:looper_player/core/utils/desktop_paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'connect_prefs_sync.dart';
import 'package:looper_player/features/connect/presentation/connect_sheets.dart';
import 'package:looper_player/features/connect/connect_lan_cache.dart';
import 'package:looper_player/features/connect/connect_playback_protocol.dart';
import 'package:looper_player/features/connect/connect_room.dart';
import 'package:looper_player/features/connect/connect_runtime.dart';
import 'package:looper_player/features/connect/connect_sync_math.dart';
import 'package:looper_player/features/connect/presentation/connect_pill.dart';
import 'package:looper_player/features/connect/presentation/connect_play_here.dart';
import 'package:looper_player/core/services/audio/audio_service.dart';
import 'package:home_widget/home_widget.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart'
    show artFile;
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/core/services/audio/android_audio_focus_manager.dart';
import 'package:looper_player/core/services/storage/media_store_write_service.dart';
import 'package:looper_player/features/playback/presentation/providers/lyrics/lyrics_search_provider.dart';
import 'package:looper_player/features/playback/domain/lyric_models.dart';
import 'package:looper_player/features/playback/domain/volume_fader.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/features/library/data/scanner/scanner.dart';
import 'package:looper_player/features/library/data/services/artist_catalog.dart';
import 'package:looper_player/features/playback/data/shared_play.dart';
import 'package:looper_player/features/playback/data/lyrics_cache.dart';
import 'package:looper_player/features/playback/data/lyrics_fetcher.dart';
import 'package:window_manager/window_manager.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:looper_player/features/playback/presentation/providers/lyrics/lyrics_notifier.dart';
import 'package:looper_player/features/playback/presentation/providers/equalizer/equalizer_notifier.dart';
import 'package:looper_player/features/playback/domain/playback_session_state.dart';
import 'package:looper_player/features/playback/data/playback_session_coordinator.dart';
import 'package:looper_player/core/services/audio/audio_normalization.dart';
import 'package:metadata_god/metadata_god.dart';
import 'package:isar_community/isar.dart';

import 'dart:io';

import 'package:looper_player/core/services/storage/storage_access.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/features/taste/data/listening_session.dart';
import 'package:looper_player/features/taste/data/not_interested_store.dart';
import 'package:looper_player/features/taste/data/taste_profile_engine.dart';
import 'package:looper_player/features/taste/data/taste_profile_store.dart';
import 'package:looper_player/features/playback/domain/crossmix_models.dart';
import 'package:looper_player/features/playback/data/crossmix/crossmix_settings.dart';
import 'package:looper_player/features/playback/data/crossmix/cue_analyzer.dart';
import 'package:looper_player/features/playback/data/crossmix/cue_scanner.dart';
import 'package:looper_player/features/playback/data/crossmix/transition_planner.dart';
import 'package:looper_player/core/services/audio/transition_director.dart';

part 'playback_notifier.g.dart';
part 'playback_state.dart';
part 'listen_tracking.dart';
part 'maintenance.dart';
part 'queue_replan.dart';
part 'connect_listen_together.dart';
part 'connect_local_hold.dart';
part 'connect_instant_feedback.dart';

Uint8List? _compressConnectArtwork(Uint8List bytes) {
  if (bytes.isEmpty) return null;
  try {
    final decoded = img.decodeImage(bytes);
    if (decoded == null ||
        decoded.width <= 0 ||
        decoded.height <= 0 ||
        math.max(decoded.width, decoded.height) <= 0) {
      return null;
    }
    final scale = math.min(1.0, 512 / math.max(decoded.width, decoded.height));
    final width = math.max(1, (decoded.width * scale).round());
    final height = math.max(1, (decoded.height * scale).round());
    final thumbnail = width == decoded.width && height == decoded.height
        ? decoded
        : img.copyResize(
            decoded,
            width: width,
            height: height,
            interpolation: img.Interpolation.average,
          );
    final compressed = img.encodeJpg(thumbnail, quality: 78);
    if (compressed.isEmpty ||
        compressed.length > ConnectTrackMedia.maxArtworkBytes) {
      return null;
    }
    return Uint8List.fromList(compressed);
  } catch (_) {
    // Unknown/corrupt formats are simply omitted from Connect track media.
    return null;
  }
}

/// [songs] shuffled with the one at [index] first: it is the one tapped.
/// Shuffling it away played some other song than the one picked.
@visibleForTesting
List<T> shuffledKeeping<T>(List<T> songs, int index) {
  final rest = List<T>.of(songs);
  if (index < 0 || index >= rest.length) return rest..shuffle();
  final first = rest.removeAt(index);
  return [first, ...rest..shuffle()];
}

@Riverpod(keepAlive: true)
class Playback extends _$Playback with WidgetsBindingObserver, WindowListener {
  Player get player => ref.read(audioServiceProvider).player;
  List<Song> _playlist = [];
  List<Song> _originalPlaylist = [];
  int _currentIndex = -1;
  bool _isTransitioning = false;

  /// The new song is on screen but the player still has the old one open
  /// (its fade, or the stream address being looked up). The old song's
  /// reports are ignored until then: they threw the seek bar back to where
  /// the old song was, and it dropped to 0:00 again once the new one opened.
  bool _awaitingOpen = false;
  bool isRemoteUpdate = false;
  bool _playbackDisposed = false;
  PlaybackState? _localStateBeforeRemote;

  /// This device's own state while a handoff is arriving, for when it fails.
  PlaybackState? _localStateBeforeTakeover;
  bool _engineHeldRemoteTrack = false;

  /// Clears the kept song when a newly controlled device never answers.
  Timer? _firstSnapshotTimer;
  Timer? _connectPositionTimer;
  Timer? _connectPositionSyncTimer;
  Timer? _remotePositionTimer;
  DateTime? _remotePositionAnchorTime;
  DateTime _lastPositionSync = DateTime.fromMillisecondsSinceEpoch(0);
  Duration _remotePositionAnchor = Duration.zero;
  DateTime _lastConnectSeekTime = DateTime.fromMillisecondsSinceEpoch(0);
  // Listen together (connect_listen_together.dart).
  bool _ltBusy = false;
  bool _ltAgain = false;
  bool _ltActive = false;
  int _ltGeneration = 0;
  String? _ltTrackKey;
  ConnectTrackDescriptor? _ltUnrecorded;
  String? _ltFailedTrackKey;
  String? _ltFailedLanUrl;
  DateTime _ltFailedAt = DateTime.fromMillisecondsSinceEpoch(0);
  int _ltFails = 0;
  DateTime _ltOpenedAt = DateTime.fromMillisecondsSinceEpoch(0);
  String? _ltReopenedKey;
  int _ltReopens = 0;
  double _ltBaseRate = 1.0;
  DateTime _ltLastSeek = DateTime.fromMillisecondsSinceEpoch(0);
  final ConnectDriftCorrector _ltDrift = ConnectDriftCorrector();
  final ConnectHostProgress _ltHost = ConnectHostProgress();
  // Paused from the notification while leading (connect_local_hold.dart).
  bool _skipPromptOpen = false;
  Timer? _holdTimer;
  Duration _holdFrom = Duration.zero;
  DateTime _holdAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _holdAloneSince;
  int _loadGeneration = 0;
  bool _isTransitionArming = false;

  // Loading the next song ahead of time. A new token makes every load still
  // in flight stale.
  int _nextToken = 0;
  String? _nextPath;
  bool _nextTried = false;
  // Where the armed song really starts (its silent intro is skipped).
  Duration _armedStartOffset = Duration.zero;
  final _cueScanner = CueScanner();

  bool get _scansCues {
    final s = ref.read(crossmixSettingsProvider);
    return s.crossfadeEnabled &&
        s.trueOverlap &&
        s.smartTransitions &&
        !ref.read(settingsProvider).exclusiveHardwareMode;
  }

  // Songs the app queued by itself, by identity: only these may be swapped
  // out when skipping shows the user wants something else.
  final _autoAdded = Set<Song>.identity();
  Timer? _replanTimer;
  int _skipsAtReplan = 0;
  Duration? _pendingSeek;
  Timer? _bufferingDebounceTimer;
  Timer? _bufferingStallTimer;
  bool _rawBuffering = false;
  bool _eofCached = false;
  bool _isRestoring = true;
  bool _hasRestored = false;
  bool _preparingRestoredSession = false;
  Timer? _sessionCheckpointTimer;
  int _lastSessionCheckpointPositionMs = -1;
  int? _queueContextId;
  late final PlaybackSessionCoordinator _sessionCoordinator =
      PlaybackSessionCoordinator(
        write: (session) =>
            LocalJsonStore.write(_playbackSessionKey, session.toJson()),
      );

  static const String _playbackSessionKey = 'playback_session';

  bool get _nextIsArmed =>
      _isTransitionArming ||
      ref.read(audioServiceProvider).transitionDirector.isArmed;

  void _publishQueue() => state = state.copyWith(queue: List.from(_playlist));
  _RemoteTap? _remoteTap;
  VoidCallback? _heldTapListener;
  Timer? _silenceTimer;
  Timer? _songCompletionTimer;
  int _lastWidgetPositionUpdate = 0;
  int _lastDbPositionCheckpoint = 0;
  // Separate, much coarser throttle for the isar.songs.put() progress
  // write - see the position-stream listener in _init() for why this is
  // decoupled from _lastWidgetPositionUpdate.
  int _lastProgressSaveCheckpoint = 0;
  static const int _progressSaveIntervalMs = 60000;
  int _manualQueueCount = 0;
  // A song played alone from search: the queue isn't auto-filled after it.
  bool _soloQueue = false;
  DateTime _lastSeekTime = DateTime.fromMillisecondsSinceEpoch(0);
  // A track end that arrived while play() was still loading a song. mpv
  // flips `completed` back to false on START_FILE, so a `true` seen after
  // that reset belongs to the new track (a song only a second or two long
  // can end before play() finishes) and is replayed once the load settles.
  bool _pendingCompletion = false;
  bool _completedResetSinceLoad = true;
  bool _pausedForRouteChange = false;
  DateTime _routeChangePausedAt = DateTime.fromMillisecondsSinceEpoch(0);
  // When mpv_audio_kit last paused us on the OS's behalf (see
  // _onRemotePause) - lets onBecomingNoisy tell that the pause it raced
  // was the route change, whichever of the two arrived first.
  DateTime _lastRemotePauseAt = DateTime.fromMillisecondsSinceEpoch(0);
  // Where a Stop left off. mpv's stop unloads the file, so the next resume
  // has to reopen the song and seek back here.
  Duration? _resumePositionAfterStop;
  // Play/pause/stop fade gain, multiplied into the user volume by
  // _applyVolume. Kept separate from state.volume so a fade never has to
  // remember what to restore.
  late final VolumeFader _fader = VolumeFader((_) => _applyVolume());
  final List<StreamSubscription> _subscriptions = [];

  // --- Real listening-time tracking (Looper Analyze) ---------------------
  // Wall-clock time actually spent with mpv reporting `playing: true` for
  // the current song, NOT `playCount * duration`. See _pauseListenSegment/
  // _flushListenedTime below.
  DateTime? _listenSegmentStart;
  int _pendingListenedMs = 0;
  int? _activePlayEventId;
  String? _activeListenSongPath;

  /// Counts the listens, so a play stored late can't take over a newer one.
  int _listenId = 0;

  /// Loaded paused and not heard yet: its play is logged when it is.
  Song? _loadedUnplayed;

  /// The event of this phone's last play and of the shared ones since, by
  /// path, for a play that goes on after an interruption.
  final Map<String, int> _recentPlays = {};
  DateTime _lastListenCheckpoint = DateTime.fromMillisecondsSinceEpoch(0);

  PlaybackState get playbackState => state;

  @override
  PlaybackState build() {
    _playbackDisposed = false;
    WidgetsBinding.instance.addObserver(this);
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      try {
        windowManager.addListener(this);
        unawaited(
          windowManager.setPreventClose(true).catchError((Object error) {
            LoggerHelper.write(
              'Could not enable desktop close checkpointing.',
              error,
            );
          }),
        );
      } catch (_) {}
    }
    ref.onDispose(() {
      _playbackDisposed = true;
      _disposePlayback();
      ConnectRuntime.instance.detachPlayback();
    });
    if (Platform.isAndroid) {
      ref.read(androidAudioFocusManagerProvider);
    }
    final audioSvc = ref.read(audioServiceProvider);
    audioSvc.onNext = () => unawaited(_onOsSkip(next: true));
    audioSvc.onPrevious = () => unawaited(_onOsSkip(next: false));
    audioSvc.onFavoriteToggle = toggleFavorite;
    // mpv_audio_kit has already applied every command below to mpv by the
    // time it reaches us (see AudioService's callback docs), so these only
    // bring app state in line - they must never re-toggle.
    audioSvc.onSeekApplied = _onRemoteSeek;
    audioSvc.onShuffleCommand = _onRemoteShuffle;
    audioSvc.onRepeatCommand = _onRemoteRepeat;
    audioSvc.onPlay = _onRemotePlay;
    audioSvc.onPause = _onRemotePause;
    audioSvc.onPlayPause = _onRemotePlayPause;
    audioSvc.onStop = _onRemoteStop;
    listenSelf(_onPlaybackStateChanged);
    _init();
    _initWidgetChannel();
    ref.listen<LyricsState>(lyricsProvider, (previous, next) {
      if (next.songId == state.currentSong?.id && !next.isLoading) {
        _updateWidgetState();
      }
    });
    ref.listen<AppSettings>(settingsProvider, (previous, next) {
      if (previous?.audioFocus != next.audioFocus ||
          previous?.resumeAfterCall != next.resumeAfterCall ||
          previous?.resumeOnBluetoothConnect != next.resumeOnBluetoothConnect) {
        ref
            .read(audioServiceProvider)
            .applyAudioFocusPolicy(_getInterruptionPolicy());
        if (Platform.isAndroid) {
          ref.read(androidAudioFocusManagerProvider).syncSettings();
        }
      }
      if (previous?.enableAudioCache != next.enableAudioCache ||
          previous?.audioCacheSizeMB != next.audioCacheSizeMB ||
          previous?.audioCacheSecs != next.audioCacheSecs ||
          previous?.audioBackCacheSizeMB != next.audioBackCacheSizeMB) {
        ref
            .read(audioServiceProvider)
            .configureCache(
              enabled: next.enableAudioCache,
              maxBytes: next.audioCacheSizeMB * 1024 * 1024,
              cacheSecs: next.audioCacheSecs,
              backBytes: next.audioBackCacheSizeMB * 1024 * 1024,
            );
      }
      if (previous?.exclusiveHardwareMode != next.exclusiveHardwareMode) {
        ref
            .read(audioServiceProvider)
            .configureHardwareExclusive(next.exclusiveHardwareMode);
      }
      if (previous?.stopOnTaskRemoved != next.stopOnTaskRemoved) {
        ref
            .read(audioServiceProvider)
            .setStopOnTaskRemoved(next.stopOnTaskRemoved);
      }
    });
    final prefsSync = _prefsSync = ConnectPrefsSync(
      ref,
      onEqualizerChanged: () {
        ref.read(equalizerProvider.notifier)
          ..onSongChanged(state.currentSong, preserveMode: true)
          ..applyEqualizerInstant();
      },
      onLikesChanged: _refreshSyncedLikes,
    );
    ref.onDispose(prefsSync.dispose);
    return PlaybackState();
  }

  ConnectPrefsSync? _prefsSync;

  /// Updates the hearts of the loaded songs after likes arrived from another
  /// device.
  void _refreshSyncedLikes() {
    final sync = _prefsSync;
    if (sync == null) return;
    for (final song in [..._playlist, ...state.queue, ?state.currentSong]) {
      song.isFavorite = sync.likedState(song) ?? song.isFavorite;
    }
    state = state.copyWith(currentSong: state.currentSong);
    if (!state.isRemoteControl) _updateNotification();
  }

  bool get _routesToRemoteDevice => state.isRemoteControl && !isRemoteUpdate;

  void _attachConnectPlayback() {
    ConnectRuntime.instance.attachPlayback(
      onCommand: _deferRemoteConnectCommand,
      onTargetChanged: _deferConnectTargetChanged,
      onSnapshot: _deferConnectSnapshot,
      snapshotBuilder: _buildConnectSnapshot,
      trackMediaBuilder: _buildConnectTrackMedia,
      isLocalPlaying: () => !state.isRemoteControl && state.isPlaying,
      onTrackMedia: _deferConnectTrackMedia,
    );
    ConnectRuntime.instance
      ..onListenTogetherChanged = _onListenTogetherToggled
      ..onZeroLatencyChanged = _onZeroLatencyToggled
      ..onPlayHere = _playHereAgain
      ..onPausedHereChanged = _onPausedHereChanged
      ..onRemotePositionSync = _deferConnectPositionSync
      ..localHandoffBuilder = _buildConnectHandoff
      ..localTrackFinder = _findConnectTrackHere
      ..onHandoff = _applyConnectHandoff;
  }

  /// Tells the connected devices what this device's user did in the app. What
  /// another device asked for is announced by the runtime, in its name.
  void _announce(
    ConnectActivityKind kind, {
    String? title,
    Duration? position,
  }) {
    if (isRemoteUpdate || state.isRemoteControl) return;
    ConnectRuntime.instance.room.byUser(kind, title: title, position: position);
  }

  void _announceSongChange(PlaybackState? previous, PlaybackState next) {
    final song = next.currentSong;
    final old = previous?.currentSong;
    if (song == null ||
        identical(song, old) ||
        next.isRemoteControl ||
        previous == null ||
        previous.isRemoteControl) {
      return;
    }
    if (old != null &&
        ConnectTrackDescriptor.fromSong(old).trackKey ==
            ConnectTrackDescriptor.fromSong(song).trackKey) {
      return;
    }
    ConnectRuntime.instance.room.songChanged(song.title);
  }

  void _onPlaybackStateChanged(PlaybackState? previous, PlaybackState next) {
    _updateConnectPositionTimer(next);
    _updateSessionCheckpointTimer(next);
    if (!_isRestoring) {
      _announceSongChange(previous, next);
      final connect = ConnectRuntime.instance;
      final song = next.currentSong;
      if (song != null && next.isPlayingHere && connect.hasActiveSession) {
        final peers = connect.listeningPeerIds;
        if (peers.isNotEmpty) {
          final trackKey = next.isRemoteControl
              ? connect.remoteSnapshot?.track?.trackKey
              : ConnectTrackDescriptor.fromSong(song).trackKey;
          if (trackKey != null) {
            unawaited(
              connect.history.record(trackKey, peers).catchError((
                Object error,
                StackTrace stack,
              ) {
                LoggerHelper.write(
                  'Unable to save paired listening history',
                  error,
                  stack,
                );
              }),
            );
          }
        }
      }
    }
    if (!isRemoteUpdate &&
        !next.isRemoteControl &&
        _hasRestored &&
        !_isRestoring) {
      final trackChanged =
          previous?.currentSong?.path != next.currentSong?.path;
      final sessionQueueChanged =
          previous == null ||
          previous.queue.length != next.queue.length ||
          List.generate(
                previous.queue.length,
                (index) =>
                    '${previous.queue[index].id}:${previous.queue[index].path}',
              ).join('\n') !=
              next.queue.map((song) => '${song.id}:${song.path}').join('\n');
      final sessionChanged =
          trackChanged ||
          sessionQueueChanged ||
          previous.isShuffle != next.isShuffle ||
          previous.repeatMode != next.repeatMode ||
          previous.volume != next.volume ||
          (previous.isPlaying && !next.isPlaying) ||
          (!next.isPlaying && previous.position != next.position);
      if (sessionChanged) unawaited(_savePlaybackSession());
    }
    if (isRemoteUpdate || next.isRemoteControl || _isRestoring) return;

    // Runs on every position tick, so unchanged objects are not compared
    // song by song.
    final sameSong = identical(previous?.currentSong, next.currentSong);
    final previousTrack = sameSong || previous?.currentSong == null
        ? null
        : ConnectTrackDescriptor.fromSong(previous!.currentSong!).trackKey;
    final nextTrack = sameSong || next.currentSong == null
        ? null
        : ConnectTrackDescriptor.fromSong(next.currentSong!).trackKey;
    final queueChanged =
        previous == null ||
        !identical(previous.queue, next.queue) &&
            (previous.queue.length != next.queue.length ||
                List.generate(
                      previous.queue.length,
                      (index) => ConnectTrackDescriptor.fromSong(
                        previous.queue[index],
                      ).trackKey,
                    ).join('|') !=
                    next.queue
                        .map(
                          (song) =>
                              ConnectTrackDescriptor.fromSong(song).trackKey,
                        )
                        .join('|'));
    final seekChanged = _lastConnectSeekTime != _lastSeekTime;
    if (seekChanged) _lastConnectSeekTime = _lastSeekTime;

    if (previous == null ||
        previousTrack != nextTrack ||
        previous.isPlaying != next.isPlaying ||
        previous.volume != next.volume ||
        previous.isShuffle != next.isShuffle ||
        previous.repeatMode != next.repeatMode ||
        queueChanged ||
        seekChanged ||
        (previous.duration != next.duration && _lengthOnlyInPlayer(next))) {
      _publishConnectSnapshot();
    }
  }

  void _updateSessionCheckpointTimer(PlaybackState next) {
    if (!_hasRestored || next.isRemoteControl || !next.isPlaying) {
      _sessionCheckpointTimer?.cancel();
      _sessionCheckpointTimer = null;
      return;
    }
    _sessionCheckpointTimer ??= Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_hasRestored || !state.isPlaying || state.isRemoteControl) return;
      final positionMs = state.position.inMilliseconds;
      if (positionMs <= _lastSessionCheckpointPositionMs) return;
      _lastSessionCheckpointPositionMs = positionMs;
      unawaited(_savePlaybackSession(positionMs: positionMs));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      unawaited(_savePlaybackSession(capturePlayerPosition: true, flush: true));
    }
  }

  /// Cmd+Q and the menu quit without closing the window first, so
  /// [onWindowClose] never runs for them.
  @override
  Future<AppExitResponse> didRequestAppExit() async {
    if (Platform.isMacOS) {
      await _savePlaybackSession(capturePlayerPosition: true, flush: true);
    }
    return AppExitResponse.exit;
  }

  @override
  void onWindowClose() {
    unawaited(_saveThenCloseWindow());
  }

  Future<void> _saveThenCloseWindow() async {
    await _savePlaybackSession(capturePlayerPosition: true, flush: true);
    try {
      await windowManager.destroy();
    } catch (error, stack) {
      LoggerHelper.write(
        'Could not close the desktop window cleanly.',
        error,
        stack,
      );
    }
  }

  void _updateConnectPositionTimer(PlaybackState next) {
    if (next.isRemoteControl || !next.isPlaying) {
      _connectPositionTimer?.cancel();
      _connectPositionTimer = null;
      _connectPositionSyncTimer?.cancel();
      _connectPositionSyncTimer = null;
      return;
    }
    // The full state holds the whole queue, so between changes (sent at once)
    // it only goes out every 5 s; the position alone goes out every second.
    _connectPositionTimer ??= Timer.periodic(const Duration(seconds: 1), (t) {
      if (isRemoteUpdate ||
          !_hasRestored ||
          _isRestoring ||
          state.isRemoteControl ||
          !state.isPlaying) {
        return;
      }
      if (t.tick % 5 == 0) {
        _publishConnectSnapshot();
      } else if (_connectPositionSyncTimer == null) {
        unawaited(_sendConnectPosition());
      }
    });
    _updateConnectPositionSyncTimer();
  }

  void _updateConnectPositionSyncTimer() {
    final wantFast =
        !state.isRemoteControl &&
        state.isPlaying &&
        ConnectRuntime.instance.zeroLatencySync;
    if (!wantFast) {
      _connectPositionSyncTimer?.cancel();
      _connectPositionSyncTimer = null;
      return;
    }
    _connectPositionSyncTimer ??= Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => unawaited(_sendConnectPosition()),
    );
  }

  Future<void> _sendConnectPosition() async {
    final song = state.currentSong;
    if (song == null ||
        isRemoteUpdate ||
        !_hasRestored ||
        _isRestoring ||
        state.isRemoteControl ||
        !state.isPlaying ||
        !ConnectRuntime.instance.hasConnectedPeers) {
      return;
    }
    final now = await _audiblePosition();
    // No exact reading (loading, seeking): the next tick has one.
    if (now == null ||
        _playbackDisposed ||
        !state.isPlaying ||
        !identical(song, state.currentSong)) {
      return;
    }
    try {
      await ConnectRuntime.instance.broadcastPositionSync(
        trackKey: ConnectTrackDescriptor.fromSong(song).trackKey,
        positionMs: now.positionMs,
        isPlaying: true,
        sentAtMs: now.at.millisecondsSinceEpoch,
      );
    } catch (_) {}
  }

  /// The position being heard right now and when it was read. mpv's
  /// `audio-pts` counts what is still in the audio buffer; the player's
  /// `position` is the last one reported, up to some 100 ms old.
  Future<({int positionMs, DateTime at})?> _audiblePosition() async {
    final before = DateTime.now();
    if (_localHold && !state.isRemoteControl) {
      return (positionMs: _heldPosition.inMilliseconds, at: before);
    }
    String? raw;
    try {
      raw = await player.getRawProperty('audio-pts');
    } catch (_) {}
    final seconds = double.tryParse(raw ?? '');
    if (seconds == null || !seconds.isFinite || seconds < 0) return null;
    return (
      positionMs: (seconds * 1000).round(),
      at: before.add(DateTime.now().difference(before) ~/ 2),
    );
  }

  void _onZeroLatencyToggled(bool enabled) {
    if (_playbackDisposed) return;
    _updateConnectPositionSyncTimer();
    if (state.isRemoteControl) {
      if (enabled) _syncListenTogether();
    }
  }

  void _deferConnectPositionSync(
    String trackKey,
    int positionMs,
    bool isPlaying,
    int? sentAtMs,
  ) {
    if (_playbackDisposed ||
        !state.isRemoteControl ||
        state.remoteTrackKey != trackKey) {
      return;
    }
    if (isPlaying) {
      _ltHost.add(positionMs, DateTime.now().millisecondsSinceEpoch);
    }
    var adjustedMs = positionMs;
    if (isPlaying) {
      adjustedMs += ConnectRuntime.instance.peerElapsedMs(sentAtMs) ?? 0;
    }
    final nextPos = Duration(milliseconds: adjustedMs);
    final clamped = state.duration > Duration.zero && nextPos > state.duration
        ? state.duration
        : nextPos;
    // Ignore stale in-flight ticks right after the user scrubbed/seeked locally.
    if (DateTime.now().difference(_lastSeekTime) <
            const Duration(milliseconds: 700) &&
        (clamped - _remotePositionAnchor).abs() >
            const Duration(milliseconds: 1000)) {
      return;
    }
    _remotePositionAnchor = clamped;
    _remotePositionAnchorTime = _lastPositionSync = DateTime.now();
    // The UI follows through _remotePositionTimer.
    if (ConnectRuntime.instance.playAlong) _syncListenTogether();
  }

  /// A song as sent to other devices: local files carry a LAN stream URL
  /// while file sharing is on, so a device without the file can play it.
  ConnectTrackDescriptor _connectWire(Song song) =>
      ConnectTrackDescriptor.fromSong(
        song,
        lanUrl: isUrlPath(song.path) || song.path.startsWith('connect-')
            ? null
            : ConnectRuntime.instance.lanUrlFor(song.path),
      );

  /// Another device asks for this device's own file of [track].
  Future<ConnectTrackDescriptor?> _findConnectTrackHere(
    ConnectTrackDescriptor track,
  ) async {
    final song = await _resolveConnectTrack(track);
    if (song == null ||
        isUrlPath(song.path) ||
        song.path.startsWith('connect-') ||
        !await File(song.path).exists()) {
      return null;
    }
    final url = ConnectRuntime.instance.lanUrlFor(song.path);
    return url == null
        ? null
        : ConnectTrackDescriptor.fromSong(song, lanUrl: url);
  }

  static bool _lengthOnlyInPlayer(PlaybackState s) =>
      (s.currentSong?.duration ?? 0) <= 0 && s.duration > Duration.zero;

  Map<String, Object?>? _buildConnectSnapshot() {
    if (state.isRemoteControl || isRemoteUpdate) return null;
    final queue = state.queue;
    final shareAll = queue.length <= 100;
    return {
      'sentAtMs': DateTime.now().millisecondsSinceEpoch,
      'features': ConnectRuntime.features,
      'track': state.currentSong == null
          ? null
          : {
              ..._connectWire(state.currentSong!).toJson(),
              // Some songs are saved without a length; the player knows it
              // once the song is open. The key stays the song's own.
              if (_lengthOnlyInPlayer(state))
                'durationMs': state.duration.inMilliseconds,
            },
      'isPlaying': state.isPlaying,
      'positionMs': state.position.inMilliseconds,
      'volume': state.volume,
      'shuffleEnabled': state.isShuffle,
      'repeatMode': state.repeatMode.name,
      'queueIndex': _currentIndex,
      'queueSummary': [
        for (var i = 0; i < queue.length; i++)
          (shareAll || (_currentIndex >= 0 && (i - _currentIndex).abs() <= 25)
                  ? _connectWire(queue[i])
                  : ConnectTrackDescriptor.fromSong(queue[i]))
              .toJson(),
      ],
    };
  }

  Future<Map<String, Object?>?> _buildConnectTrackMedia(String trackKey) async {
    final song = state.currentSong;
    if (song == null ||
        state.isRemoteControl ||
        isRemoteUpdate ||
        ConnectTrackDescriptor.fromSong(song).trackKey != trackKey) {
      return null;
    }

    Uint8List? artworkBytes;
    try {
      final sourceBytes = await _readConnectArtwork(song.artPath);
      if (sourceBytes != null) {
        artworkBytes = await compute(_compressConnectArtwork, sourceBytes);
      }
    } catch (error, stack) {
      LoggerHelper.write('Connect artwork extraction failed', error, stack);
    }

    String? lyrics = song.lyrics;
    try {
      if (lyrics == null || lyrics.trim().isEmpty) {
        lyrics = await LyricsFetcher.fetchLyrics(song);
      }
    } catch (error, stack) {
      LoggerHelper.write('Connect lyrics extraction failed', error, stack);
    }
    final lyricsText = lyrics
        ?.replaceFirst(RegExp(r'^\[source:[^\]]*\]\n?'), '')
        .trim();
    final cleanLyrics =
        lyricsText != null &&
            lyricsText.length <= ConnectTrackMedia.maxLyricsCharacters
        ? lyricsText
        : null;
    final bool isSynced = cleanLyrics != null && LrcParser.isTimed(cleanLyrics);
    final media = ConnectTrackMedia(
      trackKey: trackKey,
      artworkBytes: artworkBytes,
      artworkMime: artworkBytes == null ? null : 'image/jpeg',
      lrcText: isSynced ? cleanLyrics : null,
      plainLyrics: cleanLyrics != null && cleanLyrics.isNotEmpty && !isSynced
          ? cleanLyrics
          : null,
    );

    final latestSong = state.currentSong;
    if (latestSong == null ||
        state.isRemoteControl ||
        ConnectTrackDescriptor.fromSong(latestSong).trackKey != trackKey) {
      return null;
    }
    return media.toJson();
  }

  Future<Uint8List?> _readConnectArtwork(String? artPath) async {
    if (artPath == null || artPath.isEmpty) return null;
    const maxSourceBytes = 12 * 1024 * 1024;
    if (artPath.startsWith('http://') || artPath.startsWith('https://')) {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 4);
      try {
        final request = await client
            .getUrl(Uri.parse(artPath))
            .timeout(const Duration(seconds: 5));
        final response = await request.close().timeout(
          const Duration(seconds: 5),
        );
        if (response.statusCode < 200 ||
            response.statusCode >= 300 ||
            response.contentLength > maxSourceBytes) {
          return null;
        }
        final bytes = BytesBuilder(copy: false);
        var length = 0;
        await for (final chunk in response.timeout(
          const Duration(seconds: 5),
        )) {
          length += chunk.length;
          if (length > maxSourceBytes) return null;
          bytes.add(chunk);
        }
        return bytes.takeBytes();
      } finally {
        client.close(force: true);
      }
    }

    final file = File(artPath);
    if (!await file.exists()) return null;
    if (await file.length() > maxSourceBytes) return null;
    return file.readAsBytes();
  }

  void _publishConnectSnapshot() {
    if (isRemoteUpdate || state.isRemoteControl) return;
    final connect = ConnectRuntime.instance;
    if (!connect.isEnabled || !connect.hasConnectedPeers) return;
    final snapshot = _buildConnectSnapshot();
    if (snapshot == null) return;
    unawaited(
      ConnectRuntime.instance.broadcastPlaybackSnapshot(snapshot).catchError((
        Object error,
        StackTrace stack,
      ) {
        LoggerHelper.write('Connect state broadcast failed', error, stack);
      }),
    );
  }

  void _sendRemoteCommand(
    String command, {
    Map<String, Object?> arguments = const {},
    List<Song>? songs,
  }) {
    _dropHeldTap();
    _showRemoteTap(command, arguments, songs);
    unawaited(
      ConnectRuntime.instance
          .sendCommand(command, arguments: arguments)
          .catchError((Object error, StackTrace stack) {
            LoggerHelper.write(
              'Connect remote command failed: $command',
              error,
              stack,
            );
            if (_playbackDisposed || !state.isRemoteControl) return;
            _undoRemoteTap();
            _holdTap(command, arguments);
            ConnectPlayHere.showNoAnswer();
          }),
    );
  }

  /// Names the song, not just its place: the other device's queue can have
  /// changed since our copy of it, and `jump_to_index` then played another
  /// song than the one tapped.
  void _sendRemoteJump(Song song, int index) => _sendRemoteCommand(
    'play',
    songs: [song],
    arguments: {'track': _connectWire(song).toJson(), 'queueIndex': index},
  );

  Future<T> _runRemoteUpdate<T>(Future<T> Function() action) async {
    final previous = isRemoteUpdate;
    isRemoteUpdate = true;
    try {
      return await action();
    } finally {
      isRemoteUpdate = previous;
    }
  }

  // Connect is a singleton outside Riverpod and may receive a socket event
  // while this provider is still building. Cross-provider work is always
  // moved to the next microtask, after the provider has published its state.
  Future<void> _deferRemoteConnectCommand(
    String sourceDeviceId,
    Map<String, dynamic> message,
  ) => Future<void>.microtask(() async {
    if (_playbackDisposed) return;
    await _applyRemoteConnectCommand(sourceDeviceId, message);
  });

  Future<void> _deferConnectTargetChanged(bool isRemoteTarget) =>
      Future<void>.microtask(() async {
        if (_playbackDisposed) return;
        await _onConnectTargetChanged(isRemoteTarget);
      });

  void _deferConnectSnapshot(ConnectPlaybackSnapshot? snapshot) {
    unawaited(
      Future<void>.microtask(() {
        if (_playbackDisposed) return;
        final previous = isRemoteUpdate;
        isRemoteUpdate = true;
        try {
          _applyConnectSnapshot(snapshot);
        } finally {
          isRemoteUpdate = previous;
        }
      }).catchError((Object error, StackTrace stack) {
        LoggerHelper.write(
          'Connect snapshot could not be applied to playback.',
          error,
          stack,
        );
      }),
    );
  }

  void _deferConnectTrackMedia(ConnectTrackMedia media) {
    unawaited(
      Future<void>.microtask(() {
        if (_playbackDisposed) return;
        final previous = isRemoteUpdate;
        isRemoteUpdate = true;
        try {
          _applyConnectTrackMedia(media);
        } finally {
          isRemoteUpdate = previous;
        }
      }).catchError((Object error, StackTrace stack) {
        LoggerHelper.write(
          'Connect track media could not be applied to playback.',
          error,
          stack,
        );
      }),
    );
  }

  Future<void> _onConnectTargetChanged(bool isRemoteTarget) async {
    _endRemoteTap();
    if (isRemoteTarget) {
      if (state.isRemoteControl) return;
      if (_localHold) {
        // Not awaited: the first snapshot is dropped until isRemoteControl is
        // set below. Not published: the new leader must not pause too.
        final previous = isRemoteUpdate;
        isRemoteUpdate = true;
        unawaited(_endLeaderHold(playing: false));
        isRemoteUpdate = previous;
      }
      _localStateBeforeRemote = state;
      // A song still loading here (slow stream) must not start over the
      // other device's: each phone then played a different song.
      _loadGeneration++;
      _isTransitioning = false;
      _awaitingOpen = false;
      _remotePositionTimer?.cancel();
      _remotePositionTimer = null;
      ref
          .read(lyricsProvider.notifier)
          .clearRemoteLyrics(song: state.currentSong);
      _pauseListenSegment();
      unawaited(_flushListenedTime());
      unawaited(
        _savePerSongProgress(state.currentSong, state.position, state.duration),
      );
      await _runRemoteUpdate(() async {
        state = state.copyWith(
          isRemoteControl: true,
          isPlaying: false,
          isBuffering: false,
        );
        if (_localStateBeforeRemote?.isPlaying ?? false) {
          ref.read(audioServiceProvider).transitionDirector.pauseTransition();
          await ref.read(audioServiceProvider).pause();
        }
      });
      return;
    }

    final engineHeldRemoteTrack = await _ltStop();
    // Paused from the notification: this phone's own song must not start now.
    final localState = _localHold
        ? _localStateBeforeRemote?.copyWith(isPlaying: false)
        : _localStateBeforeRemote;
    ConnectRuntime.instance.pausedHere = false;
    _localStateBeforeRemote = null;
    _remotePositionTimer?.cancel();
    _remotePositionTimer = null;
    _remotePositionAnchorTime = null;
    if (localState == null) {
      if (engineHeldRemoteTrack) {
        try {
          await ref.read(audioServiceProvider).stop();
        } catch (_) {}
      }
      await _runRemoteUpdate(() async {
        state = state.copyWith(
          isRemoteControl: false,
          remoteArtworkBytes: null,
          remoteTrackKey: null,
        );
      });
      return;
    }
    if (ConnectRuntime.instance.isTakingOver) {
      // The other device's song continues here in a moment: keep showing it
      // instead of flashing this device's old one.
      _localStateBeforeTakeover = localState;
      _engineHeldRemoteTrack = engineHeldRemoteTrack;
      await _runRemoteUpdate(() async {
        state = localState.copyWith(
          currentSong: state.currentSong,
          queue: state.queue,
          position: state.position,
          duration: state.duration,
          remoteArtworkBytes: state.remoteArtworkBytes,
          remoteTrackKey: state.remoteTrackKey,
          isRemoteControl: false,
          isPlaying: false,
        );
      });
      return;
    }
    await _restoreLocalState(localState);
    if (engineHeldRemoteTrack && localState.currentSong != null) {
      // The engine was playing along with the other device: put this
      // device's own song back where it was.
      await play(
        localState.currentSong!,
        play: localState.isPlaying,
        initialPosition: localState.position,
      );
      return;
    }
    if (localState.currentSong != null) {
      ref.read(lyricsProvider.notifier).fetchForSong(localState.currentSong!);
    }
    if (localState.isPlaying) await _resumeFromUser();
  }

  Future<void> _restoreLocalState(PlaybackState localState) =>
      _runRemoteUpdate(() async {
        LoggerHelper.record(
          '[connect] own song back: ${localState.currentSong?.title ?? 'none'}',
        );
        state = localState.copyWith(
          isRemoteControl: false,
          isPlaying: false,
          remoteArtworkBytes: null,
          remoteTrackKey: null,
        );
      });

  void _applyConnectSnapshot(
    ConnectPlaybackSnapshot? snapshot, {
    bool clear = false,
  }) {
    _firstSnapshotTimer?.cancel();
    _firstSnapshotTimer = null;
    if (!state.isRemoteControl) return;
    // An older message while a tap waits for its answer: showing it would
    // jump back to the song or state the user just left.
    final tap = _remoteTap;
    if (tap != null && snapshot != null && !tap.answeredBy(snapshot)) return;
    _endRemoteTap();
    if (snapshot == null && !clear) {
      // Just linked; the first real snapshot is on its way. Emptying the
      // player until then flashed "No song playing" on every switch.
      _updateRemotePositionTimer(false);
      if (state.isPlaying) state = state.copyWith(isPlaying: false);
      _syncListenTogether();
      _firstSnapshotTimer = Timer(const Duration(seconds: 3), () {
        if (_playbackDisposed) return;
        if (ConnectRuntime.instance.remoteSnapshot != null) return;
        LoggerHelper.record(
          '[connect] player emptied: no song from the other device in 3 s',
        );
        _applyConnectSnapshot(null, clear: true);
      });
      return;
    }
    final queue =
        snapshot?.queueSummary
            .map((track) => track.toPlaceholderSong())
            .toList() ??
        const <Song>[];
    Song? currentSong;
    final remoteTrack = snapshot?.track;
    if (remoteTrack != null) {
      final qIndex = snapshot!.queueIndex;
      if (qIndex >= 0 &&
          qIndex < queue.length &&
          ConnectTrackDescriptor.fromSong(queue[qIndex]).trackKey ==
              remoteTrack.trackKey) {
        currentSong = queue[qIndex];
      } else {
        currentSong = queue
            .where(
              (song) =>
                  ConnectTrackDescriptor.fromSong(song).trackKey ==
                  remoteTrack.trackKey,
            )
            .firstOrNull;
      }
      currentSong ??= remoteTrack.toPlaceholderSong();
      currentSong.isFavorite = _prefsSync?.likedState(currentSong) ?? false;
      // The same song as on screen: its cover stays until (and unless) the
      // other device sends one.
      final shown = state.currentSong;
      if (shown?.artPath != null &&
          ConnectTrackDescriptor.fromSong(shown!).trackKey ==
              remoteTrack.trackKey) {
        currentSong.artPath ??= shown.artPath;
      }
    }
    final repeatMode = switch (snapshot?.repeatMode) {
      'one' => RepeatMode.one,
      'all' => RepeatMode.all,
      _ => RepeatMode.off,
    };
    final trackKey = remoteTrack?.trackKey;
    final trackChanged = state.remoteTrackKey != trackKey;
    if (trackChanged) {
      LoggerHelper.record(
        '[connect] song from the other device: ${remoteTrack?.title ?? 'none'}',
      );
    }
    if (trackChanged || snapshot?.isPlaying != true) {
      _ltHost.reset(DateTime.now().millisecondsSinceEpoch);
    }
    var remotePositionMs = snapshot?.positionMs ?? 0;
    if (snapshot != null && snapshot.isPlaying) {
      // Time the snapshot spent on the way, on the sender's clock.
      remotePositionMs +=
          ConnectRuntime.instance.peerElapsedMs(snapshot.sentAtMs) ?? 0;
    }
    var remotePosition = Duration(milliseconds: remotePositionMs);
    if (!trackChanged &&
        DateTime.now().difference(_lastSeekTime) <
            const Duration(milliseconds: 700) &&
        (remotePosition - _remotePositionAnchor).abs() >
            const Duration(milliseconds: 1000)) {
      // Keep the user's optimistic seek target while the peer finishes seeking.
      remotePosition = _remotePositionAnchor;
    } else if (!trackChanged &&
        state.isPlaying &&
        snapshot?.isPlaying == true &&
        DateTime.now().difference(_lastPositionSync) <
            const Duration(milliseconds: 1500) &&
        (remotePosition - _remotePositionNow()).abs() <
            const Duration(milliseconds: 1000)) {
      // A snapshot carries the coarse UI position; the exact ticks stay in
      // charge, or every snapshot would knock the audio out of sync.
      remotePosition = _remotePositionNow();
    } else {
      _remotePositionAnchor = remotePosition;
      _remotePositionAnchorTime = DateTime.now();
    }
    final previous = isRemoteUpdate;
    isRemoteUpdate = true;
    try {
      state = state.copyWith(
        currentSong: currentSong,
        isPlaying: snapshot?.isPlaying ?? false,
        position: remotePosition,
        duration: Duration(milliseconds: snapshot?.track?.durationMs ?? 0),
        volume: snapshot?.volume ?? state.volume,
        isShuffle: snapshot?.shuffleEnabled ?? state.isShuffle,
        repeatMode: repeatMode,
        queue: queue,
        queueSourceKey: null,
        isRemoteControl: true,
        isBuffering: false,
        isStreaming: false,
        buffer: Duration.zero,
        remoteTrackKey: trackKey,
        remoteArtworkBytes: trackChanged ? null : state.remoteArtworkBytes,
      );
    } finally {
      isRemoteUpdate = previous;
    }
    if (trackChanged) {
      ref.read(lyricsProvider.notifier).clearRemoteLyrics(song: currentSong);
    }
    _updateRemotePositionTimer(snapshot?.isPlaying == true);
    _syncListenTogether();
  }

  void _updateRemotePositionTimer(bool isPlaying) {
    if (!isPlaying || !state.isRemoteControl) {
      _remotePositionTimer?.cancel();
      _remotePositionTimer = null;
      return;
    }
    // Display only: the audio sync reads the anchor, not this timer.
    _remotePositionTimer ??= Timer.periodic(const Duration(milliseconds: 50), (
      _,
    ) {
      final anchorTime = _remotePositionAnchorTime;
      if (!state.isRemoteControl || !state.isPlaying || anchorTime == null) {
        _remotePositionTimer?.cancel();
        _remotePositionTimer = null;
        return;
      }
      final nextPosition =
          _remotePositionAnchor + DateTime.now().difference(anchorTime);
      final clamped =
          state.duration > Duration.zero && nextPosition > state.duration
          ? state.duration
          : nextPosition;
      if (state.position != clamped) {
        state = state.copyWith(position: clamped);
      }
    });
  }

  void _applyConnectTrackMedia(ConnectTrackMedia media) {
    if (!state.isRemoteControl ||
        state.remoteTrackKey != media.trackKey ||
        state.currentSong == null) {
      return;
    }
    final previous = isRemoteUpdate;
    isRemoteUpdate = true;
    try {
      final cover = media.artworkBytes;
      if (cover != null && cover.isNotEmpty) {
        ConnectLanCache.instance.rememberCover(media.trackKey, cover);
      }
      state = state.copyWith(remoteArtworkBytes: media.artworkBytes);
      ref
          .read(lyricsProvider.notifier)
          .setRemoteLyrics(
            state.currentSong!,
            media.trackKey,
            lrcText: media.lrcText,
            plainLyrics: media.plainLyrics,
          );
    } finally {
      isRemoteUpdate = previous;
    }
  }

  Future<void> _applyRemoteConnectCommand(
    String sourceDeviceId,
    Map<String, dynamic> message,
  ) async {
    if (state.isRemoteControl) {
      throw StateError(
        'This device is currently controlling another Looper device.',
      );
    }
    await _runRemoteUpdate(() async {
      switch (message['type']) {
        case 'play':
          final track = _readConnectTrack(message['track']);
          if (track == null) return;
          final hasQueuePayload =
              message['queueSummary'] is List &&
              (message['queueSummary'] as List).isNotEmpty;
          final queue = hasQueuePayload
              ? await _resolveConnectQueue(message['queueSummary'])
              : List<Song>.from(_playlist);
          final requestedIndex = (message['queueIndex'] as num?)?.toInt();
          int index = -1;
          var changed = hasQueuePayload;
          if (requestedIndex != null &&
              requestedIndex >= 0 &&
              requestedIndex < queue.length &&
              track.matches(queue[requestedIndex])) {
            index = requestedIndex;
          } else {
            index = queue.indexWhere(track.matches);
          }
          if (index < 0) {
            changed = true;
            final resolved =
                await _resolveConnectTrack(track) ?? track.toPlaceholderSong();
            if (hasQueuePayload || queue.isEmpty) {
              queue.insert(0, resolved);
              index = 0;
            } else {
              final insertAt =
                  _currentIndex >= 0 && _currentIndex < queue.length
                  ? _currentIndex + 1
                  : queue.length;
              queue.insert(insertAt, resolved);
              index = insertAt;
            }
          }
          // A jump within our own queue keeps it (and its Play Next songs).
          if (changed) _setConnectQueue(queue, index);
          await _playConnectQueueIndex(
            index,
            positionMs: (message['positionMs'] as num?)?.toInt(),
          );
          break;
        case 'pause':
          await _pauseFromUser();
          break;
        case 'toggle_play_pause':
          await _togglePlayForAll();
          break;
        case 'seek':
          final position = (message['positionMs'] as num?)?.toInt();
          if (position != null) {
            await seek(
              Duration(milliseconds: position.clamp(0, 1 << 60).toInt()),
            );
          }
          break;
        case 'next':
          await skipNext();
          break;
        case 'previous':
          await skipPrevious(force: message['force'] == true);
          break;
        case 'set_volume':
          final volume = (message['volume'] as num?)?.toDouble();
          if (volume != null) setVolume(volume.clamp(0.0, 1.0).toDouble());
          break;
        case 'toggle_shuffle':
          await toggleShuffle();
          break;
        case 'cycle_repeat':
          nextRepeatMode();
          break;
        case 'play_queue':
          final queue = await _resolveConnectQueue(message['queueSummary']);
          final shuffle = message['shuffleEnabled'];
          if (shuffle is bool) {
            state = state.copyWith(isShuffle: shuffle);
            await ref.read(settingsProvider.notifier).updateShuffle(shuffle);
          }
          final index = (message['queueIndex'] as num?)?.toInt() ?? 0;
          final startMs = (message['positionMs'] as num?)?.toInt();
          _setConnectQueue(queue, index);
          if (queue.isEmpty) {
            ref.read(audioServiceProvider).transitionDirector.pauseTransition();
            _silenceTimer?.cancel();
            _songCompletionTimer?.cancel();
            state = state.copyWith(
              currentSong: null,
              isPlaying: false,
              isBuffering: false,
              position: Duration.zero,
              duration: Duration.zero,
            );
            await ref.read(audioServiceProvider).stop();
          } else {
            await _playConnectQueueIndex(_currentIndex, positionMs: startMs);
          }
          break;
        case 'jump_to_index':
          final index = (message['index'] as num?)?.toInt();
          if (index != null) await _playConnectQueueIndex(index);
          break;
        case 'add_to_queue':
          // A whole list at once; apps from before it add only 'track'.
          final list = await _resolveConnectQueue(message['queueSummary']);
          if (list.isNotEmpty) {
            addAllToQueue(list);
            break;
          }
          final track = _readConnectTrack(message['track']);
          if (track == null) return;
          final song =
              await _resolveConnectTrack(track) ?? track.toPlaceholderSong();
          if (message['next'] == true) {
            addNext(song);
          } else {
            addToQueue(song);
          }
          break;
        case 'remove_from_queue':
          final trackKey = message['trackKey'];
          if (trackKey is String) {
            final requestedIndex = (message['queueIndex'] as num?)?.toInt();
            final index =
                requestedIndex != null &&
                    requestedIndex >= 0 &&
                    requestedIndex < _playlist.length &&
                    ConnectTrackDescriptor.fromSong(
                          _playlist[requestedIndex],
                        ).trackKey ==
                        trackKey
                ? requestedIndex
                : _playlist.indexWhere(
                    (song) =>
                        ConnectTrackDescriptor.fromSong(song).trackKey ==
                        trackKey,
                  );
            if (index >= 0) await removeFromQueue(index);
          }
          break;
        case 'reorder_queue':
          final keys = message['trackKeys'];
          if (keys is List) {
            await _applyConnectQueueOrder(
              keys.whereType<String>().toList(growable: false),
            );
          }
          break;
      }
    });
  }

  ConnectTrackDescriptor? _readConnectTrack(Object? value) {
    try {
      return ConnectTrackDescriptor.fromJson(value);
    } on FormatException catch (error) {
      LoggerHelper.write('Invalid Connect track descriptor: $error');
      return null;
    }
  }

  Future<List<Song>> _resolveConnectQueue(Object? rawQueue) async {
    if (rawQueue is! List) return <Song>[];
    final tracks = <ConnectTrackDescriptor>[];
    for (final rawTrack in rawQueue) {
      final track = _readConnectTrack(rawTrack);
      if (track != null) tracks.add(track);
    }
    if (tracks.isEmpty) return <Song>[];
    final watch = Stopwatch()..start();
    final library = await _loadConnectLibrary();
    final songs = [
      for (final track in tracks)
        await _resolveConnectTrack(track, library: library) ??
            track.toPlaceholderSong(),
    ];
    LoggerHelper.record(
      '[connect] matched a queue of ${tracks.length} with '
      '${library.length} songs here in ${watch.elapsedMilliseconds} ms',
    );
    return songs;
  }

  Future<Song?> _resolveConnectTrack(
    ConnectTrackDescriptor track, {
    ConnectLibraryIndex? library,
  }) async {
    if (track.uri != null) {
      final exactUri = await DbService.withRecovery<Song?>(
        operation: 'resolving a Connect stream',
        action: (database) => database.songs.getByPath(track.uri!),
      );
      if (exactUri != null) return exactUri;
    }

    return (library ?? await _loadConnectLibrary()).find(track);
  }

  Future<ConnectLibraryIndex> _loadConnectLibrary() async =>
      ConnectLibraryIndex.of(
        await DbService.withRecovery<List<Song>>(
          operation: 'matching Connect tracks',
          action: (database) => database.songs.where().findAll(),
        ),
      );

  void _setConnectQueue(List<Song> queue, int requestedIndex) {
    _playlist = List<Song>.from(queue);
    _originalPlaylist = List<Song>.from(queue);
    _manualQueueCount = 0;
    _soloQueue = queue.length == 1;
    _currentIndex = queue.isEmpty
        ? -1
        : requestedIndex.clamp(0, queue.length - 1).toInt();
    state = state.copyWith(queue: List<Song>.unmodifiable(_playlist));
  }

  Future<void> _playConnectQueueIndex(int index, {int? positionMs}) async {
    if (index < 0 || index >= _playlist.length) return;
    _currentIndex = index;
    final song = _playlist[index];
    if (song.path.startsWith('connect-missing://')) {
      await _setUnavailableRemoteTrack(song, positionMs ?? 0);
      return;
    }
    await play(
      song,
      initialPosition: positionMs == null
          ? null
          : Duration(milliseconds: positionMs.clamp(0, 1 << 60).toInt()),
    );
  }

  Future<void> _setUnavailableRemoteTrack(Song song, int positionMs) async {
    final durationMs = song.duration ?? 0;
    state = state.copyWith(
      currentSong: song,
      isPlaying: false,
      position: Duration(milliseconds: positionMs.clamp(0, durationMs).toInt()),
      duration: Duration(milliseconds: durationMs),
      queue: List<Song>.unmodifiable(_playlist),
    );
    try {
      await ref.read(audioServiceProvider).pause();
    } catch (_) {}
  }

  Future<void> _applyConnectQueueOrder(List<String> trackKeys) async {
    if (_playlist.isEmpty || trackKeys.isEmpty) return;
    final remaining = List<Song>.from(_playlist);
    final reordered = <Song>[];
    for (final key in trackKeys) {
      final index = remaining.indexWhere(
        (song) => ConnectTrackDescriptor.fromSong(song).trackKey == key,
      );
      if (index >= 0) reordered.add(remaining.removeAt(index));
    }
    reordered.addAll(remaining);
    final currentKey = state.currentSong == null
        ? null
        : ConnectTrackDescriptor.fromSong(state.currentSong!).trackKey;
    _playlist = reordered;
    if (!state.isShuffle) _originalPlaylist = List<Song>.from(reordered);
    _currentIndex = currentKey == null
        ? -1
        : reordered.indexWhere(
            (song) =>
                ConnectTrackDescriptor.fromSong(song).trackKey == currentKey,
          );
    state = state.copyWith(queue: List<Song>.unmodifiable(reordered));
    await _saveQueueState();
  }

  void updateNotification({bool forceFresh = false}) {
    _updateNotification(forceFresh: forceFresh);
  }

  void _updateNotification({bool forceFresh = false}) {
    final song = state.currentSong;
    if (song != null) {
      final audioSvc = ref.read(audioServiceProvider);
      audioSvc.updateMediaSessionMetadata(
        title: song.title,
        artist: song.artist ?? currentL10n().unknownArtist,
        album: song.album ?? currentL10n().unknownAlbum,
        artPath: song.artPath,
        duration: (song.duration != null && song.duration! > 0)
            ? Duration(milliseconds: song.duration!)
            : (state.duration > Duration.zero ? state.duration : null),
        isFavorite: song.isFavorite,
        forceFresh: forceFresh,
      );
    }
    _updateWidgetState();
  }

  void _bindPlayerSubscriptions(Player p) {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    // State streams replay the current value to a new listener
    // (mpv_audio_kit 0.5+); skip(1) keeps these change-only, as on 0.4, so
    // rebinding to the incoming player at a crossfade fires nothing.

    _subscriptions.add(
      p.stream.error.listen((err) {
        LoggerHelper.write('Mpv Player Error: $err');
      }),
    );

    _subscriptions.add(
      p.stream.log.listen((entry) {
        LoggerHelper.write('Mpv Player Log: $entry');
      }),
    );

    _subscriptions.add(
      p.stream.internalLog.listen((entry) {
        LoggerHelper.write('Mpv Player InternalLog: $entry');
      }),
    );

    _subscriptions.add(
      p.stream.playing.skip(1).listen((playing) {
        // Real listening-time tracking for Looper Analyze: `playing` here is
        // mpv's own core-idle-derived signal, so a segment only ever opens
        // while audio is genuinely advancing and closes the instant it
        // isn't (pause, seek-buffering, focus loss, EOF, ...). Before every
        // check below: they are about the buttons, and one of them (a start
        // within 400 ms of a seek) lost the rest of the song's time.
        if (playing) {
          _startListenSegment();
        } else {
          _pauseListenSegment();
          unawaited(_flushListenedTime());
        }
        if (state.isRemoteControl || _localHold) return;
        // Safety net: a faded pause leaves the fade gain at 0, so if mpv
        // starts playing through any path that didn't fade back in
        // (plugin auto-resume, repeat-one, ...) it would play silently.
        // Only while the fader is idle - a running fade owns the gain.
        if (playing &&
            p.state.playback.playWhenReady &&
            !_fader.isFading &&
            _fader.factor < 1.0) {
          _fadeIn();
        }
        if (state.isScrubbing) {
          return;
        }
        if (DateTime.now().difference(_lastSeekTime).inMilliseconds < 400) {
          return;
        }
        // While a track switch or buffering is in flight, the native player
        // briefly reports `playing: false`. While buffering, ignore `false`
        // so isPlaying preserves user intent (button stays Pause, notification
        // stays playing).
        if ((_isTransitioning || state.isBuffering) && !playing) return;
        // The system's pause can show up here before its command does. The
        // app's own pause sets isPlaying first, so this one isn't it.
        if (!playing &&
            state.isPlaying &&
            !p.state.playback.playWhenReady &&
            _leadsZone) {
          _onRemotePause();
          return;
        }

        state = state.copyWith(isPlaying: playing);
        _updateNotification();
        if (!playing && ref.read(settingsProvider).persistQueue) {
          ref
              .read(settingsProvider.notifier)
              .updateLastPosition(state.position.inMilliseconds);
        }
        if (!playing) {
          unawaited(
            _savePerSongProgress(
              state.currentSong,
              state.position,
              state.duration,
            ),
          );
        }
      }),
    );

    _subscriptions.add(
      p.stream.position.skip(1).listen((position) {
        unawaited(_checkpointListenedTimeIfDue());
        if (state.isRemoteControl || _localHold || _awaitingOpen) return;
        if (!state.isScrubbing) {
          // seek() already set state.position to the seek target the
          // instant it was called, before the native player actually
          // finishes repositioning - for a brief window after that, this
          // stream can still emit one or more stale ticks reporting where
          // playback was *before* the seek (mpv hasn't caught up yet). Since
          // a real forward-playing tick can never report a position at or
          // before wherever we just explicitly moved to, treat one that does
          // as stale and drop it instead of letting it overwrite the seek -
          // otherwise the UI (and specifically the lyrics screen's active-
          // line highlight, which reacts to this same position) flickers
          // back to the pre-seek spot for a moment, making a tap-to-seek on
          // a lyric line intermittently look like it did nothing.
          final withinSeekWindow =
              DateTime.now().difference(_lastSeekTime).inMilliseconds < 400;
          final isStaleAfterSeek =
              withinSeekWindow && position <= state.position;
          if (!isStaleAfterSeek) {
            final diff = (position - state.position).abs();
            // Nothing draws position while the app isn't visible, so wake
            // its listeners 4x a second instead of ~20x.
            final minStep =
                WidgetsBinding.instance.lifecycleState ==
                    AppLifecycleState.resumed
                ? const Duration(milliseconds: 50)
                : const Duration(milliseconds: 250);
            if (position != state.position &&
                (diff >= minStep || position == Duration.zero)) {
              state = state.copyWith(position: position);
            }
          }
        }
        _checkAndUpdateLyrics();

        final now = DateTime.now().millisecondsSinceEpoch;
        // Widened from 2s to 5s: this only feeds the notification/queue
        // sync and the (usually unpinned - see _anyHomeWidgetPinned) home
        // screen widget, neither of which needs sub-5-second resolution.
        if (state.isPlaying && now - _lastWidgetPositionUpdate > 5000) {
          _lastWidgetPositionUpdate = now;
          _updateWidgetState();
          if (ref.read(settingsProvider).persistQueue) {
            // Keep memory in sync quietly every 5s; flush to disk only
            // once a minute during active playback (pause, seek, and track
            // change already flush immediately to disk).
            final shouldPersist = now - _lastDbPositionCheckpoint > 60000;
            if (shouldPersist) _lastDbPositionCheckpoint = now;
            ref
                .read(settingsProvider.notifier)
                .updateLastPosition(
                  position.inMilliseconds,
                  persist: shouldPersist,
                );
          }
        }
        // Deliberately on its own, coarser (20s) throttle rather than
        // reusing the block above: this writes to Song via
        // isar.songs.put(), and the library list watches the *entire*
        // songs collection (library_notifier._watchSongs), so every write
        // here forces a full-library re-query + rebuild of every widget
        // watching libraryProvider's song list. Pause and song-change
        // already checkpoint the exact position (see the `playing`
        // listener above), so this periodic write is only crash insurance
        // and doesn't need second-level resolution.
        if (state.isPlaying &&
            now - _lastProgressSaveCheckpoint > _progressSaveIntervalMs) {
          _lastProgressSaveCheckpoint = now;
          unawaited(
            _savePerSongProgress(state.currentSong, position, state.duration),
          );
        }
        _checkCrossmixTransition(position);
      }),
    );

    _subscriptions.add(
      p.stream.buffering.skip(1).listen((buffering) {
        if (DateTime.now().difference(_lastSeekTime).inSeconds < 5) {
          LoggerHelper.write(
            'MediaSessionSeekDiag: stream.buffering=$buffering '
            'seekable=${p.state.playback.seekable} '
            'pbDur=${p.state.playback.duration.inMilliseconds}ms '
            'pbPos=${p.state.playback.position.inMilliseconds}ms '
            'msDur=${p.state.settings.mediaSession?.duration?.inMilliseconds}ms',
          );
        }
        _updateBuffering();
      }),
    );

    _subscriptions.add(
      p.stream.seeking.skip(1).listen((seeking) {
        if (DateTime.now().difference(_lastSeekTime).inSeconds < 5) {
          LoggerHelper.write(
            'MediaSessionSeekDiag: stream.seeking=$seeking '
            'seekable=${p.state.playback.seekable} '
            'buffering=${p.state.network.buffering} '
            'pbDur=${p.state.playback.duration.inMilliseconds}ms '
            'msDur=${p.state.settings.mediaSession?.duration?.inMilliseconds}ms',
          );
        }
        _updateBuffering();
      }),
    );

    _subscriptions.add(
      p.stream.seekable.skip(1).listen((seekable) {
        if (!seekable ||
            DateTime.now().difference(_lastSeekTime).inSeconds < 5) {
          LoggerHelper.write(
            'MediaSessionSeekDiag: stream.seekable=$seekable '
            'partial=${p.state.playback.partiallySeekable} '
            'buffering=${p.state.network.buffering} '
            'pbDur=${p.state.playback.duration.inMilliseconds}ms '
            'pbPos=${p.state.playback.position.inMilliseconds}ms '
            'msDur=${p.state.settings.mediaSession?.duration?.inMilliseconds}ms '
            'completed=${p.state.playback.completed}',
          );
        }
      }),
    );

    _subscriptions.add(
      p.stream.seekCompleted.listen((_) {
        if (DateTime.now().difference(_lastSeekTime).inSeconds < 5) {
          LoggerHelper.write(
            'MediaSessionSeekDiag: stream.seekCompleted '
            'seekable=${p.state.playback.seekable} '
            'buffering=${p.state.network.buffering} '
            'pbDur=${p.state.playback.duration.inMilliseconds}ms '
            'pbPos=${p.state.playback.position.inMilliseconds}ms '
            'msDur=${p.state.settings.mediaSession?.duration?.inMilliseconds}ms',
          );
        }
      }),
    );

    _subscriptions.add(
      p.stream.demuxerCacheState.skip(1).listen((cacheState) {
        if (state.isRemoteControl || !state.isStreaming) return;
        if (cacheState.eofCached && !_eofCached) {
          _eofCached = true;
          if (state.duration > Duration.zero &&
              state.buffer != state.duration) {
            state = state.copyWith(buffer: state.duration);
          }
        }
      }),
    );

    _subscriptions.add(
      p.stream.buffer.skip(1).listen((buf) {
        if (state.isRemoteControl || !state.isStreaming || _eofCached) return;
        final dur = state.duration;
        if (dur <= Duration.zero) return;
        final stepMs = (dur.inMilliseconds / 100)
            .clamp(1, double.infinity)
            .toInt();
        final roundedMs = (buf.inMilliseconds ~/ stepMs) * stepMs;
        final rounded = Duration(
          milliseconds: roundedMs.clamp(0, dur.inMilliseconds),
        );
        if (rounded != state.buffer) {
          state = state.copyWith(buffer: rounded);
        }
      }),
    );

    _subscriptions.add(
      p.stream.duration.skip(1).listen((duration) {
        if (duration == Duration.zero ||
            DateTime.now().difference(_lastSeekTime).inSeconds < 5) {
          LoggerHelper.write(
            'MediaSessionSeekDiag: stream.duration=${duration.inMilliseconds}ms '
            'seekable=${p.state.playback.seekable} '
            'buffering=${p.state.network.buffering} '
            'msDur=${p.state.settings.mediaSession?.duration?.inMilliseconds}ms',
          );
        }
        if (!state.isRemoteControl &&
            !_awaitingOpen &&
            duration != Duration.zero) {
          state = state.copyWith(
            duration: duration,
            buffer: _eofCached && state.isStreaming ? duration : state.buffer,
          );
          unawaited(
            ref.read(audioServiceProvider).syncMediaSessionDuration(duration),
          );
        }
      }),
    );

    _subscriptions.add(
      p.stream.completed.skip(1).listen((completed) {
        if (state.isRemoteControl || _localHold) return;
        debugPrint("======== COMPLETED ========");
        debugPrint("completed = $completed");
        debugPrint("position  = ${p.state.playback.position}");
        debugPrint("duration  = ${p.state.playback.duration}");
        debugPrint("playlist completed = ${p.state.playback.completed}");

        if (!completed) {
          _completedResetSinceLoad = true;
          return;
        }
        // The stream only emits on change, so every `true` here is a real
        // end of content - no time-based debounce needed. Mid-load, defer
        // it to play() instead of dropping it (a stale end of the outgoing
        // track never gets past the reset check).
        if (_isTransitioning) {
          if (_completedResetSinceLoad) _pendingCompletion = true;
          return;
        }
        _onTrackCompleted();
      }),
    );
  }

  Future<void> _init() async {
    _bindPlayerSubscriptions(player);

    // Wait for settings to load
    await ref.read(settingsProvider.notifier).initialization;

    // Load last settings
    final settings = ref.read(settingsProvider);
    final connectRuntime = ConnectRuntime.instance;
    state = state.copyWith(
      volume: settings.volume,
      isShuffle: settings.shuffle,
      repeatMode: RepeatMode.values[settings.repeatMode],
    );
    _applyVolume();

    // Apply cache and hardware configurations
    final audioSvc = ref.read(audioServiceProvider);
    await audioSvc.applyAudioFocusPolicy(_getInterruptionPolicy());
    if (Platform.isAndroid) {
      ref.read(androidAudioFocusManagerProvider).syncSettings();
    }
    await audioSvc.configureCache(
      enabled: settings.enableAudioCache,
      maxBytes: settings.audioCacheSizeMB * 1024 * 1024,
      cacheSecs: settings.audioCacheSecs,
      backBytes: settings.audioBackCacheSizeMB * 1024 * 1024,
    );
    await audioSvc.configureHardwareExclusive(settings.exclusiveHardwareMode);
    await audioSvc.setStopOnTaskRemoved(settings.stopOnTaskRemoved);

    final startupLoadGeneration = _loadGeneration;
    var restoredQueue = false;
    try {
      restoredQueue = await _restorePlaybackSession(
        settings,
        startupLoadGeneration: startupLoadGeneration,
      );
    } catch (error, stack) {
      LoggerHelper.write('Playback session restoration failed.', error, stack);
      _isRestoring = false;
      _hasRestored = true;
    }

    if (connectRuntime.isControllingRemote) {
      // Connecting playback triggers ConnectRuntime to resend its current
      // snapshot to paired peers. The builder returns null while a remote
      // target is active, so local startup state is never broadcast over it.
      _attachConnectPlayback();
      _localStateBeforeRemote = state.copyWith(
        isRemoteControl: false,
        isPlaying: false,
      );
      await _runRemoteUpdate(() async {
        state = state.copyWith(isRemoteControl: true, isPlaying: false);
      });
      final remoteSnapshot = connectRuntime.remoteSnapshot;
      if (remoteSnapshot != null) _deferConnectSnapshot(remoteSnapshot);
      return;
    }

    // A restored queue is a snapshot, not a seed for the dynamic queue
    // generator. Preserve its exact ordering until the user changes it.
    if (!restoredQueue && _loadGeneration == startupLoadGeneration) {
      await _ensureDynamicQueue();
    } else if (_loadGeneration != startupLoadGeneration) {
      _isRestoring = false;
      _hasRestored = true;
      unawaited(_savePlaybackSession());
    }
    // At this point the queue is either fully restored or generated; avoid
    // Connect's attach-time initial resend seeing a partial startup queue.
    _attachConnectPlayback();
    if (_loadGeneration != startupLoadGeneration) _publishConnectSnapshot();
  }

  Future<bool> _restorePlaybackSession(
    AppSettings settings, {
    required int startupLoadGeneration,
  }) async {
    PlaybackSessionState? savedSession;
    try {
      savedSession = PlaybackSessionState.fromJson(
        await LocalJsonStore.read(_playbackSessionKey),
      );
    } catch (error, stack) {
      LoggerHelper.write(
        'Could not read the saved playback session.',
        error,
        stack,
      );
    }

    // One-time compatibility path for sessions saved by versions that only
    // stored queue IDs and position in AppSettings.
    final librarySongs = await ref.read(libraryProvider.notifier).loadedSongs();
    final allSongs = await DbService.withRecovery<List<Song>>(
      operation: 'restoring the playback session',
      action: (database) => database.songs.where().findAll(),
    );
    final songsById = {for (final song in allSongs) song.id: song};
    final songsByPath = {for (final song in allSongs) song.path: song};

    bool isAvailable(Song song) {
      final path = song.path;
      final uri = Uri.tryParse(path);
      if (uri != null &&
          (uri.scheme == 'http' ||
              uri.scheme == 'https' ||
              uri.scheme == 'content')) {
        return true;
      }
      final filePath = uri?.scheme == 'file' ? uri!.toFilePath() : path;
      try {
        return File(filePath).existsSync();
      } catch (_) {
        return false;
      }
    }

    Song? resolve(PlaybackSessionTrack track) {
      final byPath = songsByPath[track.path];
      if (byPath != null && isAvailable(byPath)) return byPath;
      final byId = songsById[track.id];
      if (byId != null && isAvailable(byId)) return byId;
      // The library snapshot is useful on platforms where an Isar query
      // returns a stale instance while a scan is refreshing the collection.
      for (final song in librarySongs) {
        if ((song.path == track.path || song.id == track.id) &&
            isAvailable(song)) {
          return songsByPath[song.path] ?? song;
        }
      }
      return null;
    }

    if (savedSession == null && settings.persistQueue) {
      final legacyTracks = <PlaybackSessionTrack>[];
      for (final id in settings.lastQueueSongIds) {
        final song = songsById[id];
        if (song != null) {
          legacyTracks.add(PlaybackSessionTrack(id: song.id, path: song.path));
        }
      }
      if (legacyTracks.isEmpty && settings.lastPlayedSongId != null) {
        final song = songsById[settings.lastPlayedSongId!];
        if (song != null) {
          legacyTracks.add(PlaybackSessionTrack(id: song.id, path: song.path));
        }
      }
      if (legacyTracks.isNotEmpty) {
        savedSession = PlaybackSessionState(
          queue: legacyTracks,
          currentTrackId: settings.lastPlayedSongId,
          currentTrackPath: null,
          queueIndex: settings.lastQueueIndex,
          positionMs: settings.lastPositionMs,
          shuffleEnabled: settings.shuffle,
          repeatMode: RepeatMode
              .values[settings.repeatMode
                  .clamp(0, RepeatMode.values.length - 1)
                  .toInt()]
              .name,
          volume: settings.volume,
          updatedAt: DateTime.now(),
        );
      }
    }

    final session = savedSession;
    if (session == null) {
      _isRestoring = false;
      _hasRestored = true;
      return false;
    }
    if (_loadGeneration != startupLoadGeneration) {
      _isRestoring = false;
      _hasRestored = true;
      return false;
    }

    final resolvedQueue = <({int savedIndex, Song song})>[];
    for (var index = 0; index < session.queue.length; index++) {
      final song = resolve(session.queue[index]);
      if (song != null) resolvedQueue.add((savedIndex: index, song: song));
    }

    Song? activeSong;
    var activeQueueIndex = -1;
    var positionMs = session.positionMs.clamp(0, 1 << 60).toInt();
    final currentTrack =
        (session.currentTrackId != null || session.currentTrackPath != null)
        ? PlaybackSessionTrack(
            id: session.currentTrackId ?? -1,
            path: session.currentTrackPath ?? '',
          )
        : null;
    if (currentTrack != null) {
      activeSong = resolve(currentTrack);
      if (activeSong != null) {
        final savedCurrent = resolvedQueue.indexWhere(
          (item) => item.savedIndex == session.queueIndex,
        );
        activeQueueIndex =
            savedCurrent >= 0 &&
                resolvedQueue[savedCurrent].song.path == activeSong.path
            ? savedCurrent
            : resolvedQueue.indexWhere(
                (item) => item.song.path == activeSong!.path,
              );
        if (activeQueueIndex < 0) {
          resolvedQueue.add((savedIndex: session.queueIndex, song: activeSong));
          activeQueueIndex = resolvedQueue.length - 1;
        }
      }
    }

    if (activeSong == null && resolvedQueue.isNotEmpty) {
      // The active file may have been deleted. Move forward in the saved
      // order, wrapping only when the tail contains no remaining tracks.
      final start = session.queueIndex.clamp(0, session.queue.length).toInt();
      var selected = resolvedQueue.indexWhere(
        (item) => item.savedIndex >= start,
      );
      if (selected < 0) selected = 0;
      activeQueueIndex = selected;
      activeSong = resolvedQueue[selected].song;
      positionMs = 0;
    }

    if (activeSong != null && resolvedQueue.isEmpty) {
      resolvedQueue.add((savedIndex: 0, song: activeSong));
      activeQueueIndex = 0;
    }

    if (activeSong == null) {
      await LocalJsonStore.delete(_playbackSessionKey);
      _isRestoring = false;
      _hasRestored = true;
      return false;
    }
    if (_loadGeneration != startupLoadGeneration) {
      _isRestoring = false;
      _hasRestored = true;
      return false;
    }

    _playlist = resolvedQueue.map((item) => item.song).toList();
    _originalPlaylist = List<Song>.from(_playlist);
    _currentIndex = activeQueueIndex.clamp(0, _playlist.length - 1).toInt();
    _manualQueueCount = 0;
    _soloQueue = _playlist.length == 1;

    final repeatMode = RepeatMode.values.firstWhere(
      (mode) => mode.name == session.repeatMode,
      orElse: () => RepeatMode.off,
    );
    final restoredPositionMs = PlaybackSessionState.clampPositionMs(
      positionMs,
      durationMs: activeSong.duration,
    );
    state = state.copyWith(
      queue: List<Song>.unmodifiable(_playlist),
      queueSourceKey: collectionKey(_playlist),
      currentSong: activeSong,
      isRestoredSession: true,
      position: Duration(milliseconds: restoredPositionMs),
      duration: activeSong.duration == null
          ? Duration.zero
          : Duration(milliseconds: activeSong.duration!),
      isShuffle: session.shuffleEnabled,
      repeatMode: repeatMode,
      volume: session.volume.clamp(0.0, 1.0).toDouble(),
      isPlaying: false,
      isRemoteControl: false,
    );
    _applyVolume();
    ref.read(lyricsProvider.notifier).fetchForSong(activeSong);
    ref.read(equalizerProvider.notifier).onSongChanged(activeSong);
    _updateWidgetState();

    _queueContextId = session.queueContextId;
    if (!ConnectRuntime.instance.isControllingRemote) {
      _preparingRestoredSession = true;
      try {
        // Load media and seek without ever starting playback on cold start
        // unless the user's explicit resume-on-launch setting is enabled.
        await play(
          activeSong,
          forceDisableCrossfade: true,
          play: settings.resumeOnStart,
          initialPosition: Duration(milliseconds: restoredPositionMs),
        );
      } catch (error, stack) {
        LoggerHelper.write(
          'Could not prepare the restored track.',
          error,
          stack,
        );
      } finally {
        _preparingRestoredSession = false;
      }
    }
    _isRestoring = false;
    _hasRestored = true;
    _lastSessionCheckpointPositionMs = state.position.inMilliseconds;
    _updateSessionCheckpointTimer(state);
    unawaited(_savePlaybackSession());
    return true;
  }

  Future<void> playAtIndex(int index) async {
    if (_routesToRemoteDevice) {
      final song = state.queue.elementAtOrNull(index);
      if (song != null) _sendRemoteJump(song, index);
      return;
    }
    _announce(ConnectActivityKind.picked);
    if (index >= 0 && index < _playlist.length) {
      final endOfManual = _currentIndex + _manualQueueCount;
      _manualQueueCount = (index < endOfManual) ? endOfManual - index : 0;
      _currentIndex = index;
      await play(_playlist[_currentIndex]);
    }
  }

  void _updateBuffering() {
    if (state.isRemoteControl) return;
    final raw =
        player.state.network.buffering ||
        (state.isStreaming && player.state.playback.seeking);
    if (raw == _rawBuffering) return;
    _rawBuffering = raw;

    _bufferingDebounceTimer?.cancel();
    if (raw) {
      _bufferingDebounceTimer = Timer(const Duration(milliseconds: 300), () {
        if (_rawBuffering) {
          state = state.copyWith(isBuffering: true);
        }
      });
      _bufferingStallTimer?.cancel();
      _bufferingStallTimer = Timer(const Duration(seconds: 15), () {
        if (_rawBuffering && state.isStreaming) {
          _bufferingDebounceTimer?.cancel();
          state = state.copyWith(isBuffering: false);
        }
      });
    } else {
      _bufferingStallTimer?.cancel();
      if (state.isBuffering) {
        state = state.copyWith(isBuffering: false);
      }
    }
  }

  /// Starts a collection, or continues its current track without seeking.
  Future<void> playCollection(
    List<Song> songs, {
    bool shuffle = false,
    int? sourcePlaylistId,
  }) async {
    if (songs.isEmpty) return;
    if (_routesToRemoteDevice) {
      final currentKey = state.currentSong == null
          ? null
          : ConnectTrackDescriptor.fromSong(state.currentSong!).trackKey;
      final currentIndex = currentKey == null
          ? -1
          : songs.indexWhere(
              (song) =>
                  ConnectTrackDescriptor.fromSong(song).trackKey == currentKey,
            );
      final remoteQueue = List<Song>.from(songs);
      final shuffleEnabled = shuffle || state.isShuffle;
      final startIndex = shuffleEnabled ? 0 : math.max(0, currentIndex);
      if (shuffleEnabled) {
        final current = currentIndex < 0
            ? null
            : remoteQueue.removeAt(currentIndex);
        remoteQueue.shuffle();
        if (current != null) remoteQueue.insert(0, current);
      }
      _sendRemoteCommand(
        'play_queue',
        songs: remoteQueue,
        arguments: {
          'queueSummary': remoteQueue
              .map((song) => _connectWire(song).toJson())
              .toList(),
          'queueIndex': startIndex,
          'shuffleEnabled': shuffleEnabled,
        },
      );
      return;
    }
    _announce(ConnectActivityKind.picked);
    // Enabling shuffle rearranges the old queue. Preserve its manual entries
    // before that rearrangement changes which songs follow the current one.
    final manualSongs = _manualQueueSongs;
    if (shuffle && !state.isShuffle) await toggleShuffle();

    final currentIndex = songs.indexWhere(
      (song) => song.path == state.currentSong?.path,
    );
    _setPlaylist(
      songs,
      manualSongs: manualSongs,
      initialIndex: shuffle
          ? math.Random().nextInt(songs.length)
          : math.max(0, currentIndex),
      continueCurrent: !shuffle && currentIndex != -1,
      sourcePlaylistId: sourcePlaylistId,
    );
  }

  Future<void> toggleCollectionShuffle(
    List<Song> songs, {
    int? sourcePlaylistId,
  }) async {
    if (songs.isEmpty) return;
    // Only switches shuffle off for the collection that is actually playing
    // shuffled; anywhere else a tap starts this collection shuffled.
    if (state.isShuffle && state.queueSourceKey == collectionKey(songs)) {
      await toggleShuffle();
    } else {
      await playCollection(
        songs,
        shuffle: true,
        sourcePlaylistId: sourcePlaylistId,
      );
    }
  }

  void setPlaylist(
    List<Song> songs, {
    int initialIndex = 0,
    bool continueCurrent = false,
    int? sourcePlaylistId,
  }) {
    if (_routesToRemoteDevice) {
      final remoteQueue = state.isShuffle
          ? shuffledKeeping(songs, initialIndex)
          : List<Song>.from(songs);
      _sendRemoteCommand(
        'play_queue',
        songs: remoteQueue,
        arguments: {
          'queueSummary': remoteQueue
              .map((song) => _connectWire(song).toJson())
              .toList(),
          'queueIndex': state.isShuffle ? 0 : initialIndex,
          'shuffleEnabled': state.isShuffle,
        },
      );
      return;
    }
    _announce(ConnectActivityKind.picked);
    _setPlaylist(
      songs,
      manualSongs: _manualQueueSongs,
      initialIndex: initialIndex,
      continueCurrent: continueCurrent,
      sourcePlaylistId: sourcePlaylistId,
    );
  }

  /// Plays [song] as the whole queue, with nothing auto-added after it
  /// (Settings > Queue > Search Plays Only That Song).
  Future<void> playOnly(Song song) async {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand(
        'play_queue',
        songs: [song],
        arguments: {
          'queueSummary': [_connectWire(song).toJson()],
          'queueIndex': 0,
          'shuffleEnabled': state.isShuffle,
        },
      );
      return;
    }
    _announce(ConnectActivityKind.picked);
    _playlist = [song];
    _originalPlaylist = [song];
    _currentIndex = 0;
    _manualQueueCount = 0;
    _soloQueue = true;
    state = state.copyWith(
      queue: [song],
      queueSourceKey: collectionKey([song]),
    );
    await play(song);
  }

  List<Song> get _manualQueueSongs {
    final start = _currentIndex + 1;
    final end = (start + _manualQueueCount).clamp(0, _playlist.length);
    return (start < _playlist.length)
        ? _playlist.sublist(start, end)
        : <Song>[];
  }

  void _setPlaylist(
    List<Song> songs, {
    required List<Song> manualSongs,
    int initialIndex = 0,
    bool continueCurrent = false,
    int? sourcePlaylistId,
  }) {
    _soloQueue = false;
    _queueContextId = sourcePlaylistId;
    _autoAdded.clear();
    _originalPlaylist = List.from(songs);

    if (state.isShuffle) {
      if (songs.isNotEmpty) {
        final currentSong = songs[initialIndex];
        final remaining = List<Song>.from(songs)..removeAt(initialIndex);
        remaining.shuffle();
        _playlist = [currentSong, ...remaining];
        _currentIndex = 0;
      } else {
        _playlist = [];
        _currentIndex = -1;
      }
    } else {
      _playlist = List.from(songs);
      _currentIndex = initialIndex;
    }

    // Re-insert manual queue songs after the new current song
    if (_currentIndex != -1 && manualSongs.isNotEmpty) {
      _playlist.insertAll(_currentIndex + 1, manualSongs);
      // Also insert into _originalPlaylist at corresponding position
      final origIdx = _originalPlaylist.indexWhere(
        (s) => s.path == _playlist[_currentIndex].path,
      );
      if (origIdx != -1) {
        _originalPlaylist.insertAll(origIdx + 1, manualSongs);
      } else {
        _originalPlaylist.addAll(manualSongs);
      }
      _manualQueueCount = manualSongs.length;
    } else {
      _manualQueueCount = 0;
    }

    state = state.copyWith(
      queue: List.from(_playlist),
      queueSourceKey: collectionKey(songs),
    );
    if (_playlist.isNotEmpty && _currentIndex != -1) {
      if (continueCurrent &&
          _playlist[_currentIndex].path == state.currentSong?.path) {
        unawaited(_saveQueueState());
        unawaited(_continueCollection(sourcePlaylistId));
      } else {
        play(_playlist[_currentIndex], sourcePlaylistId: sourcePlaylistId);
      }
    }
  }

  Future<void> _continueCollection(int? sourcePlaylistId) async {
    if (!state.isPlaying) await togglePlay();
    if (!state.isPlaying || sourcePlaylistId == null) return;
    await DbService.isar.writeTxn(() async {
      final playlist = await DbService.isar.playlists.get(sourcePlaylistId);
      if (playlist == null) return;
      playlist.lastPlayed = DateTime.now();
      await DbService.isar.playlists.put(playlist);
    });
  }

  /// The load whose crossfade failed its go/no-go; it plays out plainly.
  int _crossmixGaveUpGen = -1;

  void _checkCrossmixTransition(Duration position) {
    if (!state.isPlaying || state.isScrubbing) return;
    final crossmixSettings = ref.read(crossmixSettingsProvider);

    final director = ref.read(audioServiceProvider).transitionDirector;
    if (director.isRunning) return;

    final dur = state.duration;
    if (dur <= Duration.zero) return;
    final remaining = dur - position;

    final crossfadeDuration = crossmixSettings.duration;
    _loadNextInTime(crossmixSettings, director, remaining);

    if (director.isArmed && !director.isRunning) {
      final plan = director.currentPlan;
      final triggerOffset =
          plan?.outgoingTriggerOffset ?? (dur - crossfadeDuration);
      // Classic may start on time left, before its own trigger.
      // Check if trigger point reached; retry go/no-go until trigger point
      // instead of giving up permanently on a single buffering tick at -1.2s.
      if (TransitionPlanner.shouldStart(
        plan: plan,
        position: position,
        remaining: remaining,
        fallbackLength: crossfadeDuration,
      )) {
        if (!director.checkGoNoGo()) {
          // Give buffering streams until the last 500 ms before giving up.
          if (remaining <= const Duration(milliseconds: 500) ||
              position >= triggerOffset + const Duration(milliseconds: 500)) {
            final idleState = ref.read(audioServiceProvider).idlePlayer.state;
            LoggerHelper.write(
              'Playback: Go/No-Go check failed at trigger '
              '(idleDur: ${idleState.playback.duration.inMilliseconds}ms, '
              'buffering: ${idleState.network.buffering}, '
              'idleAo: ${idleState.output.currentAo}, '
              'remaining: ${remaining.inMilliseconds}ms). Cancelling crossmix.',
            );
            _crossmixGaveUpGen = _loadGeneration;
            _cancelNextLoad();
          }
          return;
        }
        _startCrossmix(director, plan, remaining: remaining);
      }
    }
  }

  /// The song that plays after the current one, or null when none does.
  Song? get _upcomingSong {
    if (_playlist.isEmpty || state.repeatMode == RepeatMode.one) return null;
    final next = _currentIndex + 1;
    if (next < _playlist.length) return _playlist[next];
    return state.repeatMode == RepeatMode.all ? _playlist.first : null;
  }

  /// Loads the next song shortly before its crossfade, and drops a loaded
  /// one that is no longer next.
  void _loadNextInTime(
    CrossmixSettings settings,
    TransitionDirector director,
    Duration remaining,
  ) {
    final next = _upcomingSong;
    final skipCrossfade =
        ref.read(settingsProvider).exclusiveHardwareMode ||
        _crossmixGaveUpGen == _loadGeneration ||
        TransitionPlanner.shouldSkipCrossfade(
          settings: settings,
          currentSong: state.currentSong,
          nextSong: next,
          isRepeatOne: state.repeatMode == RepeatMode.one,
          isSleepTimerAtEnd:
              state.isSleepTimerActive &&
              state.sleepTimerSongsRemaining != null &&
              state.sleepTimerSongsRemaining! <= 1,
          currentDurationOverride: state.duration,
        );

    if (_nextIsArmed && (skipCrossfade || _nextPath != next?.path)) {
      LoggerHelper.write('Playback: The loaded next song no longer fits.');
      _cancelNextLoad();
      return; // the next update loads the right one
    }
    if (next == null || skipCrossfade) return;
    if (next.path != _nextPath) {
      _cancelNextLoad();
      _nextPath = next.path;
    }
    // 9 s before the fade, plus up to 12 s when smart transitions can end
    // the music earlier.
    final window =
        settings.duration +
        Duration(seconds: settings.smartTransitions ? 21 : 9);
    if (_nextTried ||
        _nextIsArmed ||
        remaining > window ||
        remaining <= const Duration(seconds: 1)) {
      return;
    }
    _nextTried = true;
    unawaited(_armTransition(settings, next));
  }

  /// Drops the next song, loaded or still loading; the next position update
  /// starts over.
  void _cancelNextLoad() {
    final wasArmed = _nextIsArmed;
    _resetNextLoad();
    if (!wasArmed) return;
    _isTransitionArming = false;
    ref.read(audioServiceProvider).transitionDirector.cancelArming();
  }

  void _resetNextLoad() {
    _nextToken++;
    _nextPath = null;
    _nextTried = false;
  }

  Future<void> _armTransition(CrossmixSettings settings, Song nextSong) async {
    if (state.currentSong == null) return;
    final nextIndex = _currentIndex + 1;
    _isTransitionArming = true;
    final generation = _loadGeneration;
    final token = _nextToken;
    bool stale() => token != _nextToken || generation != _loadGeneration;

    try {
      CrossmixAnalysis? outAnalysis;
      CrossmixAnalysis? inAnalysis;
      if (settings.smartTransitions) {
        outAnalysis = await CueAnalyzer.getOrAnalyze(state.currentSong!);
        inAnalysis = await CueAnalyzer.getOrAnalyze(nextSong);
      }

      final lyrics = ref.read(lyricsProvider).parsedLines;
      // Read now: opening the next song takes over the scan.
      final outCues = _scansCues
          ? await _cueScanner.cuesFor(state.currentSong!.path)
          : null;
      final plan = TransitionPlanner.planTransition(
        outgoingSong: state.currentSong!,
        incomingSong: nextSong,
        settings: settings,
        outgoingAnalysis: outAnalysis,
        incomingAnalysis: inAnalysis,
        outgoingCues: outCues,
        outgoingLyrics: lyrics,
        outgoingDurationOverride: state.duration,
      );
      if (stale()) return;

      final director = ref.read(audioServiceProvider).transitionDirector;
      final armed = await director.arm(
        plan: plan,
        generation: generation,
        loadMedia: (idlePlayer) async {
          if (stale()) return;

          final metadata = {
            'title': nextSong.title,
            'artist': nextSong.artist ?? currentL10n().unknownArtist,
            'album': nextSong.album ?? currentL10n().unknownAlbum,
            if (nextSong.artPath != null) 'artPath': nextSong.artPath!,
            if (nextSong.duration != null) 'duration': nextSong.duration!,
          };

          final media = Media(
            ConnectTrackDescriptor.lanSourceForPath(nextSong.path) ??
                nextSong.path,
            extras: {
              'title': metadata['title']!,
              'artist': metadata['artist']!,
              'album': metadata['album']!,
              if (metadata['artPath'] != null) 'artPath': metadata['artPath']!,
              if (metadata['duration'] != null)
                'duration': metadata['duration']!,
            },
          );

          await idlePlayer.open(media, play: false);
          if (stale()) return;
          var startAt = plan.incomingStartOffset;
          if (_scansCues) {
            _cueScanner.opened(idlePlayer, nextSong.path);
            final cues = await _cueScanner.cuesFor(
              nextSong.path,
              timeout: const Duration(seconds: 4),
            );
            if (stale()) return;
            if (cues != null) {
              const most = Duration(seconds: 3);
              startAt = cues.start < most ? cues.start : most;
            }
          }
          _armedStartOffset = startAt;
          if (startAt > Duration.zero) await idlePlayer.seek(startAt);
        },
      );
      // The incoming song's own levelling, set now while it is silent: arm()
      // copied the outgoing song's, and switching at the swap jumped mid-fade.
      if (armed && !stale()) {
        final idle = ref.read(audioServiceProvider).idlePlayer;
        await _applyNormalization(
          nextSong,
          target: idle,
          index: nextIndex < _playlist.length ? nextIndex : 0,
        );
        LoggerHelper.write(
          'Playback: Armed "${nextSong.title}" '
          '(gen: $generation, trigger: ${plan.outgoingTriggerOffset.inMilliseconds}ms, '
          'overlap: ${plan.overlapDuration.inMilliseconds}ms)',
        );
      } else {
        LoggerHelper.write(
          'Playback: Arming aborted/stale for "${nextSong.title}" '
          '(armed: $armed, gen: $generation/$_loadGeneration)',
        );
      }
    } catch (e) {
      LoggerHelper.write('Playback: Failed to arm transition: $e');
    } finally {
      if (token == _nextToken) _isTransitionArming = false;
    }
  }

  void _startCrossmix(
    TransitionDirector director,
    TransitionPlan? plan, {
    Duration? remaining,
  }) {
    final nextIndex = _currentIndex + 1;
    // The song that was loaded, so the screen can never name another one.
    final nextSong = plan?.incomingSong;
    if (nextSong == null) return;

    var effectiveDuration = plan?.overlapDuration;
    if (remaining != null &&
        effectiveDuration != null &&
        remaining > Duration.zero &&
        remaining < effectiveDuration) {
      effectiveDuration = remaining >= const Duration(seconds: 1)
          ? remaining
          : const Duration(seconds: 1);
    }

    LoggerHelper.write(
      'Playback: Starting crossmix "${state.currentSong?.title}" -> "${nextSong.title}" '
      '(overlap: ${effectiveDuration?.inMilliseconds}ms, remaining: ${remaining?.inMilliseconds}ms, '
      'bt: ${director.isBluetoothOutput})',
    );

    _isTransitioning = true;
    director.onCancel = () {
      _isTransitioning = false;
    };
    director.startTransition(
      generation: _loadGeneration,
      customDuration: effectiveDuration,
      onSwapCallback: () {
        _currentIndex = nextIndex < _playlist.length ? nextIndex : 0;
        if (_manualQueueCount > 0) _manualQueueCount--;

        _endListen();

        final audio = ref.read(audioServiceProvider);
        final playerDur = audio.player.state.playback.duration;
        final streaming = isUrlPath(
          ConnectTrackDescriptor.lanSourceForPath(nextSong.path) ??
              nextSong.path,
        );
        _eofCached =
            streaming && audio.player.state.network.demuxerCacheState.eofCached;
        _resetNextLoad(); // the next one starts counting from here
        state = state.copyWith(
          isStreaming: streaming,
          buffer: _eofCached ? playerDur : Duration.zero,
          currentSong: nextSong,
          duration: playerDur > Duration.zero
              ? playerDur
              : (nextSong.duration != null
                    ? Duration(milliseconds: nextSong.duration!)
                    : Duration.zero),
          position: _armedStartOffset,
        );

        _updateNotification(forceFresh: true);
        ref.read(lyricsProvider.notifier).fetchForSong(nextSong);
        ref.read(equalizerProvider.notifier).onSongChanged(nextSong);
        unawaited(_applyNormalization(nextSong, target: audio.player));

        // The director flipped roles before this callback: `player` is now
        // the incoming song's player.
        _pendingCompletion = false;
        _completedResetSinceLoad = !audio.player.state.playback.completed;
        _bindPlayerSubscriptions(audio.player);
        // The incoming player already plays, so no `playing` event comes to
        // open its listening time, and play() never ran for this song: a
        // crossfaded song had no play, no time and no history.
        if (audio.player.state.playback.playing) _startListenSegment();
        unawaited(
          _recordPlayStart(nextSong).catchError((Object e, StackTrace stack) {
            LoggerHelper.write('Recording a crossmixed play failed', e, stack);
          }),
        );
        LoggerHelper.write(
          'Playback: Crossmix swap landed on "${nextSong.title}" '
          '(playing: ${audio.player.state.playback.playing}, '
          'ao: ${audio.player.state.output.currentAo})',
        );
      },
      onCompleteCallback: () {
        _isTransitioning = false;
        _saveQueueState();
        LoggerHelper.write(
          'Playback: Crossmix complete for "${state.currentSong?.title}"',
        );
      },
    );
  }

  /// Per-song volume normalization (doc 25 §3.2): ReplayGain.
  /// [target]: write only that player (crossfades); [index]: the song's
  /// queue position for album mode.
  Future<void> _applyNormalization(
    Song song, {
    Player? target,
    int? index,
  }) async {
    final eqState = ref.read(equalizerProvider);
    final audio = ref.read(audioServiceProvider);
    if (eqState.replayGainMode != 0) {
      final albumMode = AudioNormalization.isAlbumInOrder(
        song: song,
        playlist: _playlist,
        currentIndex: index ?? _currentIndex,
        isShuffle: state.isShuffle,
      );
      await audio.configureReplayGain(
        mode: albumMode ? 2 : 1,
        preamp: eqState.replayGainPreamp,
        target: target,
      );
    } else {
      await audio.configureReplayGain(mode: 0, preamp: 0.0, target: target);
    }
  }

  /// [immediate] skips the wait for the UI position to catch up with the
  /// end - used when the end was deferred past a load and is long settled.
  void _onTrackCompleted({bool immediate = false}) {
    // The outgoing song ran out before the fade's swap: finish the hand-over
    // instead of loading the next song a second time.
    final director = ref.read(audioServiceProvider).transitionDirector;
    if (director.isRunning) {
      director.completeHandoverImmediately();
      return;
    }
    // Keep the completed item selected, but make relaunch start at its
    // beginning if there is no following item to become the saved session.
    unawaited(_savePlaybackSession(positionMs: 0));
    _isTransitioning = true;
    _songCompletionTimer?.cancel();

    void onSongFinished() {
      if (state.isSleepTimerActive && state.sleepTimerSongsRemaining != null) {
        final remaining = state.sleepTimerSongsRemaining! - 1;
        if (remaining <= 0) {
          state = state.copyWith(
            isSleepTimerActive: false,
            sleepTimerSongsRemaining: null,
            sleepTimerSongsInitial: null,
            sleepTimerDurationRemaining: null,
            sleepTimerDurationInitial: null,
          );
          unawaited(_pauseAtPlaybackEnd());
          return;
        } else {
          state = state.copyWith(sleepTimerSongsRemaining: remaining);
        }
      }

      if (state.repeatMode == RepeatMode.one) {
        _isTransitioning = false;
        player.seek(Duration.zero);
        if (_localHold) {
          _anchorHold(Duration.zero);
        } else {
          ref.read(audioServiceProvider).resume();
          // Each time through is a play: a song left on repeat for an hour
          // was in History and Looper Analyze once.
          final song = state.currentSong;
          _endListen();
          if (song != null) {
            unawaited(
              _recordPlayStart(song).catchError((Object e, StackTrace stack) {
                LoggerHelper.write('Recording a repeat failed', e, stack);
              }),
            );
          }
        }
      } else {
        _isTransitioning = true;
        skipNext(isManual: false);
      }
    }

    final remaining = state.duration - state.position;
    if (!immediate &&
        remaining.inMilliseconds > 0 &&
        remaining.inMilliseconds < 10000) {
      _songCompletionTimer = Timer(
        remaining + const Duration(milliseconds: 100),
        onSongFinished,
      );
    } else {
      onSongFinished();
    }
  }

  Future<void> play(
    Song song, {
    bool forceDisableCrossfade = false,
    bool play = true,
    Duration? initialPosition,
    bool blockDuringCall = true,
    int? sourcePlaylistId,
  }) async {
    if (_routesToRemoteDevice) {
      final songKey = ConnectTrackDescriptor.fromSong(song).trackKey;
      final queue = state.queue;
      final index = queue.indexWhere(
        (item) => ConnectTrackDescriptor.fromSong(item).trackKey == songKey,
      );
      if (index >= 0 && initialPosition == null) {
        // Song is already in the remote queue: jump to it without wiping
        // or re-sending the entire queue over the socket.
        _sendRemoteJump(song, index);
        return;
      }
      _sendRemoteCommand(
        'play',
        songs: [song],
        arguments: {
          'track': _connectWire(song).toJson(),
          if (index >= 0) 'queueIndex': index,
          if (index < 0) 'queueSummary': [_connectWire(song).toJson()],
          if (initialPosition != null)
            'positionMs': initialPosition.inMilliseconds,
        },
      );
      return;
    }
    _silenceTimer?.cancel();
    _songCompletionTimer?.cancel();
    _pausedForRouteChange = false;
    final settings = ref.read(settingsProvider);
    if (play && blockDuringCall && settings.audioFocus && !_localHold) {
      final onCall = await ref.read(audioServiceProvider).isOnCall();
      if (onCall) {
        _showErrorSnackBar(
          'Playback blocked: Cannot play music during an active call',
          (l10n) => l10n.activeCallCannotPlay,
        );
        return;
      }
    }

    final isUrl = isUrlPath(song.path) || song.path.startsWith('content://');
    // Another device's song (`connect-lan://`) streams from its Wi-Fi share:
    // there is no file here to look for.
    final isShared = song.path.startsWith(ConnectTrackDescriptor.lanPathPrefix);
    if (!isUrl && !isShared) {
      await _requestStoragePermissions();
      final uri = Uri.tryParse(song.path);
      final filePath = uri?.scheme == 'file' ? uri!.toFilePath() : song.path;
      final file = File(filePath);
      if (!await file.exists()) {
        _showErrorSnackBar(
          'File not found or inaccessible: ${song.title}',
          (l10n) => l10n.fileNotFoundOrInaccessible(song.title),
        );
        return;
      }
    }

    // This phone began following another one during the checks above.
    if (_routesToRemoteDevice) return;

    // A song picked mid-crossfade (or mid skip fade-out) ends it: the old
    // fade would otherwise fade the new song out and swap the queued one in.
    final director = ref.read(audioServiceProvider).transitionDirector;
    director.cancelPendingSkip();
    _cancelNextLoad();
    if (director.isRunning) director.cancelArming();

    final loadId = ++_loadGeneration;
    _isTransitioning = true;
    _pendingCompletion = false;
    _completedResetSinceLoad = !player.state.playback.completed;

    try {
      await _playDirect(
        song,
        loadId,
        play: play,
        initialPosition: initialPosition,
        sourcePlaylistId: sourcePlaylistId,
      );
    } catch (e) {
      if (loadId == _loadGeneration) {
        try {
          await _playDirect(
            song,
            loadId,
            play: play,
            initialPosition: initialPosition,
            sourcePlaylistId: sourcePlaylistId,
          );
        } catch (retryError, stack) {
          LoggerHelper.write(
            'Playback failed permanently for: ${song.path}',
            retryError,
            stack,
          );
          if (isShared) {
            ConnectPill.show(
              'Could not get "${song.title}" from the other device',
              isError: true,
            );
          } else {
            _showErrorSnackBar(
              'Playback failed: Unable to load or play "${song.title}". Please verify the file is not corrupted.',
              (l10n) => l10n.playbackFailedCorrupted(song.title),
            );
          }
          rethrow;
        }
      }
    } finally {
      if (loadId == _loadGeneration) {
        _awaitingOpen = false; // also when it failed to open
        int attempts = 0;

        while (!_pendingCompletion &&
            (player.state.playback.completed || (play && !state.isPlaying)) &&
            attempts < 40) {
          await Future.delayed(const Duration(milliseconds: 25));
          attempts++;
        }

        _isTransitioning = false;
        // The new song already ended while it was loading - advance now.
        if (_pendingCompletion && player.state.playback.completed) {
          _pendingCompletion = false;
          _onTrackCompleted(immediate: true);
        }
      }
    }
  }

  Future<void> _playDirect(
    Song song,
    int crossfadeId, {
    bool play = true,
    Duration? initialPosition,
    int? sourcePlaylistId,
  }) async {
    // A new track is loading - close out whatever real listening-time
    // segment was accruing for the outgoing song before attribution moves
    // to this one.
    _endListen();

    // Same idea for "Keep Song Progress" - save the outgoing song's position
    // (state.currentSong/state.position still refer to it, one line above
    // where they get overwritten below) before this song takes over.
    unawaited(
      _savePerSongProgress(state.currentSong, state.position, state.duration),
    );

    _lastWidgetLyricLine = '';
    ref.read(lyricsSearchQueryProvider.notifier).clear();
    _awaitingOpen = true;
    state = state.copyWith(
      currentSong: song,
      duration: song.duration != null
          ? Duration(milliseconds: song.duration!)
          : Duration.zero,
      position: initialPosition ?? Duration.zero,
      isRestoredSession: initialPosition != null,
    );
    ref.read(lyricsProvider.notifier).fetchForSong(song);
    ref.read(equalizerProvider.notifier).onSongChanged(song);

    // Apply equalizer settings for the song
    final settings = ref.read(settingsProvider);
    final gains = ref.read(equalizerProvider).currentSongGains;
    final customFilter = ref.read(equalizerProvider).customFilterString;

    final metadata = {
      'title': song.title,
      'artist': song.artist ?? currentL10n().unknownArtist,
      'album': song.album ?? currentL10n().unknownAlbum,
      if (song.artPath != null) 'artPath': song.artPath!,
      if (song.duration != null) 'duration': song.duration!,
    };
    // Paused from the notification while others listen: load it silently.
    final bool targetPlay = play && !_localHold;
    final int fadeLength = settings.fadePlayPauseStop
        ? settings.playPauseStopFadeLength
        : 0;
    final bool shouldFade = fadeLength > 0 && targetPlay;
    _resumePositionAfterStop = null;
    _fader.set(shouldFade ? 0.0 : 1.0);

    if (crossfadeId != _loadGeneration) return;

    _eofCached = false;
    _pendingSeek = null;
    _rawBuffering = false;
    _bufferingDebounceTimer?.cancel();
    _bufferingStallTimer?.cancel();
    // A song from another device's Wi-Fi share: its cached copy here, else
    // it streams from the share URL (and gets cached for next time).
    final openPath =
        ConnectTrackDescriptor.lanSourceForPath(song.path) ?? song.path;
    state = state.copyWith(
      isStreaming: isUrlPath(openPath),
      isBuffering: false,
      buffer: Duration.zero,
    );

    await _applyNormalization(song);

    await ref
        .read(audioServiceProvider)
        .play(
          openPath,
          metadata: metadata,
          play: targetPlay,
          equalizerGains: gains,
          equalizerEnabled: settings.equalizerEnabled,
          customFilter: customFilter,
          interruptionPolicy: _getInterruptionPolicy(),
          onOpened: () {
            if (crossfadeId == _loadGeneration) _awaitingOpen = false;
          },
        );
    if (_scansCues && crossfadeId == _loadGeneration) {
      _cueScanner.opened(player, song.path);
    }

    if (play) {
      state = state.copyWith(isPlaying: true);
      _updateNotification(forceFresh: true);
      // Note: audio focus itself is requested natively by mpv_audio_kit's own
      // MediaSession/InterruptionPolicy as soon as playback starts (it is the
      // sole focus owner - see AudioFocusController.kt). Never request focus
      // from app code as well: that opens a second, competing
      // AudioFocusRequest for the same app, which makes
      // Android immediately deliver a spurious focus-loss to mpv's listener
      // and pause playback right after it started.
    }

    // A stream still buffering would finish the fade before any sound: then
    // the `playing` listener fades in once output really starts.
    if (shouldFade &&
        crossfadeId == _loadGeneration &&
        player.state.playback.playing) {
      unawaited(_fader.fadeTo(1.0, Duration(milliseconds: fadeLength)));
    }

    if (crossfadeId != _loadGeneration) return;

    _updateWidgetState(); // Update home screen widgets instantly with the new song metadata

    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      await windowManager.setTitle(
        'Looper Player - ${song.title} - ${song.artist ?? currentL10n().unknownArtist}',
      );
    }

    await _recordPlayStart(
      song,
      play: play,
      continues: (initialPosition ?? Duration.zero) > Duration.zero,
      sourcePlaylistId: sourcePlaylistId,
    );

    if (settings.persistQueue) {
      await ref.read(settingsProvider.notifier).updateLastPlayedSong(song.id);
    }

    final idx = _playlist.indexWhere((s) => s.path == song.path);
    if (idx != -1) {
      final endOfManual = _currentIndex + _manualQueueCount;
      _manualQueueCount = (idx < endOfManual) ? endOfManual - idx : 0;
      _currentIndex = idx;
      if (sourcePlaylistId != null) _queueContextId = sourcePlaylistId;
    } else {
      // A song from outside the queue: it's no longer a solo search play.
      _soloQueue = false;
      if (_currentIndex == -1) {
        _queueContextId = sourcePlaylistId;
        _playlist = [song];
        _originalPlaylist = [song];
        _currentIndex = 0;
        _manualQueueCount = 0;
        state = state.copyWith(queueSourceKey: collectionKey([song]));
      } else {
        if (sourcePlaylistId != null) _queueContextId = sourcePlaylistId;
        final currentSong = _playlist[_currentIndex];
        _playlist.insert(_currentIndex + 1, song);
        final origIdx = _originalPlaylist.indexWhere(
          (s) => s.path == currentSong.path,
        );
        if (origIdx != -1) {
          _originalPlaylist.insert(origIdx + 1, song);
        } else {
          _originalPlaylist.add(song);
        }
        _currentIndex++;
      }
      state = state.copyWith(queue: List.from(_playlist));
    }
    _updateNotification();
    if (!_preparingRestoredSession) await _ensureDynamicQueue();
    await _saveQueueState();

    // Explicit initialPosition (e.g. the "Persist Last Queue" app-restart
    // resume) always wins; otherwise fall back to this song's own saved
    // position when "Keep Song Progress" is on. A fresh DB read here since
    // the in-memory `song` may be a stale copy from a playlist built earlier.
    Duration? effectivePosition = initialPosition;
    if (effectivePosition == null && settings.keepSongProgress) {
      final dbSong = await DbService.isar.songs.get(song.id);
      final savedMs = dbSong?.lastPositionMs ?? song.lastPositionMs;
      if (savedMs > 0) {
        effectivePosition = Duration(milliseconds: savedMs);
      }
    }

    if (effectivePosition != null && effectivePosition > Duration.zero) {
      int attempts = 0;
      while (player.state.playback.duration == Duration.zero && attempts < 40) {
        await Future.delayed(const Duration(milliseconds: 50));
        attempts++;
      }
      // Defensively clamp against a stale/corrupt saved value outliving the
      // song's actual duration (e.g. re-tagged file) rather than seeking
      // past the end.
      final dur = player.state.playback.duration;
      final knownDurationMs = dur > Duration.zero
          ? dur.inMilliseconds
          : song.duration;
      final target = Duration(
        milliseconds: PlaybackSessionState.clampPositionMs(
          effectivePosition.inMilliseconds,
          durationMs: knownDurationMs,
        ),
      );
      if (target > Duration.zero) {
        await seek(target);
      }
    }
  }

  void addToQueue(Song song) {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand(
        'add_to_queue',
        arguments: {'track': _connectWire(song).toJson()},
      );
      return;
    }
    _announce(ConnectActivityKind.queued, title: song.title);
    // Remove duplicate upcoming songs if present
    final startSearchIndex = _currentIndex + _manualQueueCount;
    for (int i = _playlist.length - 1; i > startSearchIndex; i--) {
      if (_playlist[i].path == song.path) {
        _playlist.removeAt(i);
      }
    }
    // Also remove from _originalPlaylist to prevent duplicates
    _originalPlaylist.removeWhere((s) => s.path == song.path);

    _insertQueued(song);
    state = state.copyWith(queue: List.from(_playlist));
  }

  /// Queues [songs] in order, after what is already queued by hand. The
  /// playing song and those already queued by hand stay where they are.
  /// Returns how many were added.
  int addAllToQueue(List<Song> songs) {
    if (songs.isEmpty) return 0;
    if (_routesToRemoteDevice) {
      _sendRemoteCommand(
        'add_to_queue',
        arguments: {
          'track': _connectWire(songs.first).toJson(),
          'queueSummary': [for (final s in songs) _connectWire(s).toJson()],
        },
      );
      return songs.length;
    }
    final start = math.max(0, _currentIndex);
    final manualEnd = math.min(
      _playlist.length,
      _currentIndex + 1 + _manualQueueCount,
    );
    final seen = {
      if (start < manualEnd)
        for (final s in _playlist.sublist(start, manualEnd)) s.path,
    };
    final added = [
      for (final s in songs)
        if (seen.add(s.path)) s,
    ];
    if (added.isEmpty) return 0;
    _announce(ConnectActivityKind.queued, title: added.first.title);

    // Those coming up later move forward instead of playing twice.
    final paths = {for (final s in added) s.path};
    for (int i = _playlist.length - 1; i >= manualEnd; i--) {
      if (paths.contains(_playlist[i].path)) _playlist.removeAt(i);
    }
    _originalPlaylist.removeWhere((s) => paths.contains(s.path));

    added.forEach(_insertQueued);
    state = state.copyWith(queue: List.from(_playlist));
    return added.length;
  }

  void _insertQueued(Song song) {
    if (state.isShuffle) {
      // Insert randomly into the remaining queue
      final minIndex = _currentIndex + 1;
      final maxIndex = _playlist.length;
      final insertIndex = minIndex >= maxIndex
          ? minIndex
          : minIndex + math.Random().nextInt(maxIndex - minIndex + 1);

      if (insertIndex >= _playlist.length) {
        _playlist.add(song);
      } else {
        _playlist.insert(insertIndex, song);
      }
      _originalPlaylist.add(song); // Keep original playlist appended
    } else {
      final insertIndex = _currentIndex + 1 + _manualQueueCount;
      if (insertIndex >= _playlist.length) {
        _playlist.add(song);
      } else {
        _playlist.insert(insertIndex, song);
      }

      // Also insert into _originalPlaylist at corresponding position
      final refSongIdx = _currentIndex + _manualQueueCount;
      if (refSongIdx >= 0 && refSongIdx < _playlist.length) {
        final refSong = _playlist[refSongIdx];
        final origIdx = _originalPlaylist.indexWhere(
          (s) => s.path == refSong.path,
        );
        if (origIdx != -1) {
          _originalPlaylist.insert(origIdx + 1, song);
        } else {
          _originalPlaylist.add(song);
        }
      } else {
        _originalPlaylist.add(song);
      }
    }
    _manualQueueCount++;
  }

  /// Adds [song] to the queue, or takes it out if it is already coming up.
  void toggleInQueue(Song song) {
    if (_routesToRemoteDevice) {
      final trackKey = ConnectTrackDescriptor.fromSong(song).trackKey;
      final currentKey = state.currentSong == null
          ? null
          : ConnectTrackDescriptor.fromSong(state.currentSong!).trackKey;
      final currentIndex = currentKey == null
          ? -1
          : state.queue.indexWhere(
              (queued) =>
                  ConnectTrackDescriptor.fromSong(queued).trackKey ==
                  currentKey,
            );
      final index = state.queue.indexWhere(
        (queued) =>
            ConnectTrackDescriptor.fromSong(queued).trackKey == trackKey &&
            ConnectTrackDescriptor.fromSong(queued).trackKey != currentKey,
        currentIndex + 1,
      );
      if (index >= 0) {
        _sendRemoteCommand(
          'remove_from_queue',
          arguments: {'trackKey': trackKey, 'queueIndex': index},
        );
      } else {
        _sendRemoteCommand(
          'add_to_queue',
          arguments: {'track': _connectWire(song).toJson()},
        );
      }
      return;
    }
    final at = _playlist.indexWhere(
      (s) => s.path == song.path,
      _currentIndex + 1,
    );
    if (at == -1) {
      addToQueue(song);
    } else {
      unawaited(removeFromQueue(at));
    }
  }

  void addNext(Song song) {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand(
        'add_to_queue',
        arguments: {'track': _connectWire(song).toJson(), 'next': true},
      );
      return;
    }
    _announce(ConnectActivityKind.queued, title: song.title);
    // Remove from the upcoming queue (if present) to prevent immediate duplicate playback
    for (int i = _playlist.length - 1; i > _currentIndex; i--) {
      if (_playlist[i].path == song.path) {
        _playlist.removeAt(i);
        if (i <= _currentIndex + _manualQueueCount) {
          if (_manualQueueCount > 0) _manualQueueCount--;
        }
      }
    }
    _originalPlaylist.removeWhere((s) => s.path == song.path);

    final insertIndex = _currentIndex + 1;
    if (insertIndex >= _playlist.length) {
      _playlist.add(song);
    } else {
      _playlist.insert(insertIndex, song);
    }

    if (state.currentSong != null) {
      final origIdx = _originalPlaylist.indexWhere(
        (s) => s.path == state.currentSong!.path,
      );
      if (origIdx != -1) {
        _originalPlaylist.insert(origIdx + 1, song);
      } else {
        _originalPlaylist.add(song);
      }
    } else {
      _originalPlaylist.add(song);
    }
    _manualQueueCount++;

    state = state.copyWith(queue: List.from(_playlist));
  }

  /// Ends the current segment (if any) and folds its elapsed wall-clock time
  /// into the pending total for whichever song is currently attributed.
  /// Doesn't touch the DB itself - pair with [_flushListenedTime].
  void _pauseListenSegment() {
    final start = _listenSegmentStart;
    if (start == null) return;
    _pendingListenedMs += DateTime.now().difference(start).inMilliseconds;
    _listenSegmentStart = null;
  }

  /// Persists whatever real listened time has accumulated since the last
  /// flush onto both the song's running [Song.totalListenedMs] total and
  /// the currently active [PlayEvent.listenedMs] (if this segment started
  /// from a genuine "play", not just a paused restore). Safe to call often -
  /// it's a no-op once there's nothing pending.
  Future<void> _flushListenedTime() async {
    final ms = _pendingListenedMs;
    final path = _activeListenSongPath;
    if (ms <= 0 || path == null) return;
    _pendingListenedMs = 0;
    final eventId = _activePlayEventId;

    try {
      await DbService.isar.writeTxn(() => addListenedTime(path, eventId, ms));
    } catch (e) {
      LoggerHelper.write('Playback._flushListenedTime failed', e);
    }
  }

  /// Checkpoints an in-progress segment during long uninterrupted playback,
  /// so an app kill mid-song loses at most ~[_listenCheckpointInterval] of
  /// listened time instead of the whole session. Called from the position
  /// stream tick alongside the existing widget/queue-persistence throttle.
  static const _listenCheckpointInterval = Duration(seconds: 20);

  Future<void> playFromFile(String path) async {
    // Check if song exists in DB
    final songs = await DbService.isar.songs
        .filter()
        .pathEqualTo(path)
        .findAll();
    Song? song = songs.isEmpty ? null : songs.first;

    // metadata_god can't start on Windows; read the file in pure Dart.
    if (song == null && Platform.isWindows) {
      song = await _songFromFileWindows(path);
    }

    if (song == null) {
      // Create a temporary song object from metadata
      final metadata = await MetadataGod.readMetadata(file: path);
      // Extract and save artwork
      String? artPath;
      if (metadata.picture != null) {
        final scanner =
            LibraryScanner(); // Need to save it using the same logic
        artPath = await scanner.saveAlbumArt(
          metadata.album ?? 'unknown',
          metadata.picture!.data,
        );
      }

      song = Song()
        ..path = path
        ..title = metadata.title ?? displayFileName(path)
        ..artist = metadata.artist
        ..album = metadata.album
        ..duration = metadata.durationMs?.toInt()
        ..artPath = artPath;
    }

    await play(song);
  }

  Future<Song> _songFromFileWindows(String path) async {
    const timeout = Duration(seconds: 10);
    LinuxTags? tags;
    Uint8List? cover;
    try {
      tags = await WindowsTagReader.read(path, timeout: timeout);
      cover = await WindowsTagReader.readCover(path, timeout: timeout);
    } on TimeoutException {
      // Play it anyway with the file name as the title.
    }
    String? artPath;
    if (cover != null) {
      artPath = await LibraryScanner().saveAlbumArt(
        tags?.album ?? 'unknown',
        cover,
      );
    }
    return Song()
      ..path = path
      ..title = tags?.title ?? displayFileName(path)
      ..artist = tags?.artist
      ..album = tags?.album
      ..duration = tags?.durationMs
      ..artPath = artPath;
  }

  Future<void> stop() async {
    final director = ref.read(audioServiceProvider).transitionDirector;
    _cancelNextLoad();
    if (director.isRunning) director.cancelArming();
    _silenceTimer?.cancel();
    _songCompletionTimer?.cancel();
    _pauseListenSegment();
    unawaited(_flushListenedTime());
    final settings = ref.read(settingsProvider);
    if (settings.fadePlayPauseStop && settings.playPauseStopFadeLength > 0) {
      final finished = await _fader.fadeTo(
        0.0,
        Duration(milliseconds: settings.playPauseStopFadeLength),
      );
      // Something (a play tap, a new song) took over mid-fade.
      if (!finished) return;
    }
    _resumePositionAfterStop = state.position;
    state = state.copyWith(isPlaying: false);
    await _savePlaybackSession(capturePlayerPosition: true, flush: true);
    // player.stop() also disarms mpv_audio_kit's resume after a call.
    await ref.read(audioServiceProvider).stop();
  }

  Future<void> togglePlay() async {
    // Paused from the notification: the button shows play, so it plays here.
    if (state.isPlaying && _localHold) return _playHereAgain();
    // Its commands go nowhere once the followed device is offline; without
    // this the button did nothing until that device came back.
    if (_routesToRemoteDevice &&
        _listeningTogether &&
        !ConnectRuntime.instance.isActiveReachable) {
      return _continueHere(play: !player.state.playback.playing);
    }
    await _togglePlayForAll();
  }

  Future<void> _togglePlayForAll() async {
    if (_routesToRemoteDevice) {
      // Play for everyone includes this phone again.
      if (!state.isPlaying) ConnectRuntime.instance.pausedHere = false;
      _sendRemoteCommand('toggle_play_pause');
      return;
    }
    _announce(
      state.isPlaying ? ConnectActivityKind.paused : ConnectActivityKind.played,
    );
    if (state.isPlaying) {
      await _pauseFromUser();
    } else {
      await _resumeFromUser();
    }
  }

  /// In-app pause (button, widget, sleep-timer-free paths): fade out, then
  /// pause mpv - unless a play tap superseded the fade in the meantime.
  Future<void> _pauseFromUser() async {
    if (_localHold) await _endLeaderHold(playing: false);
    ref.read(audioServiceProvider).transitionDirector.pauseTransition();
    _silenceTimer?.cancel();
    _songCompletionTimer?.cancel();
    _bufferingDebounceTimer?.cancel();
    _bufferingStallTimer?.cancel();
    _rawBuffering = false;
    _pausedForRouteChange = false;
    state = state.copyWith(isPlaying: false, isBuffering: false);
    _updateNotification();

    final settings = ref.read(settingsProvider);
    final fadeOutOnPause = ref.read(crossmixSettingsProvider).fadeOutOnPause;
    try {
      if (settings.fadePlayPauseStop &&
          fadeOutOnPause &&
          settings.playPauseStopFadeLength > 0) {
        final finished = await _fader.fadeTo(
          0.0,
          Duration(milliseconds: settings.playPauseStopFadeLength),
        );
        if (!finished) return;
      }
      // player.pause() also disarms mpv_audio_kit's resume after a call.
      await ref.read(audioServiceProvider).pause();
      await _savePlaybackSession(capturePlayerPosition: true, flush: true);
    } catch (e, stack) {
      LoggerHelper.write('Playback pause failed', e, stack);
      state = state.copyWith(isPlaying: player.state.playback.playWhenReady);
      _updateNotification();
    }
  }

  /// In-app play (button, widget): blocked during a call, then resumes.
  Future<void> _resumeFromUser() async {
    _silenceTimer?.cancel();
    state = state.copyWith(isPlaying: true);
    _updateNotification();

    try {
      if (ref.read(settingsProvider).audioFocus &&
          await ref.read(audioServiceProvider).isOnCall()) {
        state = state.copyWith(isPlaying: false);
        _updateNotification();
        _showErrorSnackBar(
          'Playback blocked: Cannot play music during an active call',
          (l10n) => l10n.activeCallCannotPlay,
        );
        return;
      }
      await _resumeCurrent(mpvAlreadyPlaying: false);
    } catch (e, stack) {
      LoggerHelper.write('Playback resume failed', e, stack);
      state = state.copyWith(isPlaying: player.state.playback.playWhenReady);
      _updateNotification();
    }
  }

  /// Resumes the current song and fades the volume back in. Reopens the
  /// song first when mpv has nothing playable loaded: nothing picked yet,
  /// the track ran to completion, or a Stop unloaded it.
  ///
  /// [mpvAlreadyPlaying] is true when mpv_audio_kit already un-paused mpv
  /// on the OS's behalf, in which case only the volume needs restoring.
  Future<void> _resumeCurrent({required bool mpvAlreadyPlaying}) async {
    ref.read(audioServiceProvider).transitionDirector.resumeTransition();
    _pausedForRouteChange = false;

    final settings = ref.read(settingsProvider);
    Song? songToPlay = state.currentSong;
    if (songToPlay == null) {
      if (_playlist.isNotEmpty) {
        songToPlay = (_currentIndex >= 0 && _currentIndex < _playlist.length)
            ? _playlist[_currentIndex]
            : _playlist.first;
      } else {
        if (settings.lastPlayedSongId != null) {
          songToPlay = await DbService.isar.songs.get(
            settings.lastPlayedSongId!,
          );
        }
        songToPlay ??= await DbService.isar.songs.where().findFirst();
      }
      if (songToPlay != null) {
        await play(songToPlay, blockDuringCall: !mpvAlreadyPlaying);
        return;
      }
    }

    if (songToPlay != null &&
        (player.state.playback.completed ||
            player.state.playback.playlist.items.isEmpty)) {
      await play(
        songToPlay,
        initialPosition: player.state.playback.completed
            ? null
            : _resumePositionAfterStop,
        // An OS play (e.g. resume after a call) may land while the audio
        // mode still reads "in call"; the plugin already gates on focus.
        blockDuringCall: !mpvAlreadyPlaying,
      );
      return;
    }

    if (mpvAlreadyPlaying) {
      _fadeIn(forResume: true);
      return;
    }
    // Start from silence only if mpv is really paused; a pause fade that
    // was cut short is still audible and just reverses from where it is.
    if (!player.state.playback.playWhenReady &&
        _fadeLength(forResume: true) > Duration.zero) {
      _fader.set(0.0);
    }
    await ref.read(audioServiceProvider).resume();
    _fadeIn(forResume: true);
  }

  /// Playback ran out on its own: end of the queue, or the song-count sleep
  /// timer. Like a user pause minus the fade. Clears _isTransitioning,
  /// which the completion handler set and would otherwise leave stuck -
  /// the `playing` listener drops every `false` while it's set, so the UI
  /// kept showing "playing" and the next tap paused instead of playing.
  Future<void> _pauseAtPlaybackEnd() async {
    _isTransitioning = false;
    _songCompletionTimer?.cancel();
    _pausedForRouteChange = false;
    state = state.copyWith(isPlaying: false);
    _updateNotification();
    // player.pause() also disarms mpv_audio_kit's resume after a call.
    await ref.read(audioServiceProvider).pause();
  }

  // --- OS media-session commands (already applied to mpv, see build()) ---

  Future<void> _onRemotePlay() async {
    if (state.isRemoteControl) return _osPlayWhileRemote();
    if (_localHold) await _endLeaderHold(playing: true);
    _silenceTimer?.cancel();
    state = state.copyWith(isPlaying: true);
    _updateNotification();
    try {
      // No isOnCall() gate here: this is either a headset/notification tap
      // or mpv_audio_kit resuming after a call, and the plugin already
      // pauses again itself if it can't get audio focus.
      await _resumeCurrent(mpvAlreadyPlaying: true);
    } catch (e, stack) {
      LoggerHelper.write('Remote play reconcile failed', e, stack);
      state = state.copyWith(isPlaying: player.state.playback.playWhenReady);
      _updateNotification();
    }
  }

  void _onRemotePause() {
    if (state.isRemoteControl) return _osPauseWhileRemote();
    if (_localHold) return;
    // Only a pause that stopped playback: the plugin also sends one at the
    // start of a call while already paused, and stamping that made the
    // call's Bluetooth route switch read as an unplug that stopped us, so
    // Resume on Bluetooth Connect played the paused song after the call.
    if (state.isPlaying) _lastRemotePauseAt = DateTime.now();
    if (state.isPlaying && _leadsZone) return _holdLeader();
    // The plugin paused only the player that holds the media session; mid
    // crossfade the other song would play on through a call.
    ref.read(audioServiceProvider).transitionDirector.pauseTransition();
    _silenceTimer?.cancel();
    _songCompletionTimer?.cancel();
    if (state.isPlaying) {
      state = state.copyWith(isPlaying: false);
      _updateNotification();
    }
    // No disarm needed here: mpv_audio_kit 0.8 only resumes after a call
    // that paused a playing player, and a controller's pause disarms it
    // natively.
  }

  Future<void> _onRemotePlayPause() async {
    // The plugin resolves the toggle against its own play intent and
    // applies it asynchronously; let that land, then follow whichever way
    // it went instead of toggling our own flag (the two can disagree).
    await Future<void>.delayed(Duration.zero);
    if (player.state.playback.playWhenReady) {
      await _onRemotePlay();
    } else {
      _onRemotePause();
    }
  }

  void _onRemoteStop() {
    if (state.isRemoteControl) return _osPauseWhileRemote(unloaded: true);
    // mpv's stop unloads the file; remember where to pick up again.
    _resumePositionAfterStop = state.position;
    _onRemotePause();
  }

  void _onRemoteSeek(Duration target) {
    if (state.isRemoteControl) return;
    if (_leadsZone) {
      // The player has already moved; put it back with the others.
      unawaited(player.seek(state.position).catchError((_) {}));
      return;
    }
    _songCompletionTimer?.cancel();
    _lastSeekTime = DateTime.now();
    final clamped = target < Duration.zero
        ? Duration.zero
        : (state.duration > Duration.zero && target > state.duration
              ? state.duration
              : target);
    state = state.copyWith(position: clamped);
  }

  // The app keeps mpv's own shuffle/loop off - it runs the queue and
  // repeat-one itself, and mpv looping would stop `completed` from firing.
  // The OS therefore always shows those as off, so treat each press as a
  // toggle/cycle of the app's own mode, as before.
  void _onRemoteShuffle(bool _) {
    if (state.isRemoteControl) return;
    unawaited(player.setShuffle(false));
    if (_leadsZone) return;
    unawaited(toggleShuffle());
  }

  void _onRemoteRepeat(Loop _) {
    if (state.isRemoteControl) return;
    unawaited(player.setLoop(Loop.off));
    if (_leadsZone) return;
    nextRepeatMode();
  }

  Future<void> skipNext({bool isManual = true}) async {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand('next');
      return;
    }
    if (isManual) _announce(ConnectActivityKind.next);
    if (_playlist.isEmpty) return;

    final director = ref.read(audioServiceProvider).transitionDirector;
    if (director.isRunning) {
      director.completeHandoverImmediately();
      return;
    }

    final leaving = state.currentSong;
    if (isManual && leaving != null) {
      ListeningSession.onNext(leaving, state.position, state.duration);
      _replanIfRestless();
    }

    if (isManual && state.isPlaying) {
      final crossmixSettings = ref.read(crossmixSettingsProvider);
      if (crossmixSettings.crossfadeEnabled) {
        // A pause during the fade-out must not start the next song playing.
        await director.handleUserSkip(
          executeSkip: () => _executeSkipNext(play: state.isPlaying),
        );
        return;
      }
    }

    await _executeSkipNext();
  }

  Future<void> _executeSkipNext({bool play = true}) async {
    if (_playlist.isEmpty) return;

    final nextIndex = _currentIndex + 1;
    if (nextIndex >= _playlist.length) {
      if (state.repeatMode != RepeatMode.all) {
        await _pauseAtPlaybackEnd();
        return;
      }
    }

    _currentIndex++;
    if (_currentIndex >= _playlist.length) {
      if (state.repeatMode == RepeatMode.all) {
        if (state.isShuffle) {
          final newPlaylist = List<Song>.from(_originalPlaylist)..shuffle();
          if (_playlist.isNotEmpty &&
              newPlaylist.isNotEmpty &&
              newPlaylist.first.path == _playlist.last.path &&
              newPlaylist.length > 1) {
            final swapIdx = 1 + math.Random().nextInt(newPlaylist.length - 1);
            final temp = newPlaylist[0];
            newPlaylist[0] = newPlaylist[swapIdx];
            newPlaylist[swapIdx] = temp;
          }
          _playlist = newPlaylist;
          _currentIndex = 0;
          state = state.copyWith(queue: List.from(_playlist));
        } else {
          _currentIndex = 0;
        }
      } else {
        _currentIndex = 0;
      }
    }
    if (_manualQueueCount > 0) {
      _manualQueueCount--;
    }

    await this.play(_playlist[_currentIndex], play: play);
  }

  Future<void> skipPrevious({bool force = false}) async {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand('previous', arguments: {'force': force});
      return;
    }
    _announce(ConnectActivityKind.previous);
    if (_playlist.isEmpty) return;
    final director = ref.read(audioServiceProvider).transitionDirector;
    if (director.isRunning) {
      director.completeHandoverImmediately();
    } else if (director.isArmed) {
      _cancelNextLoad();
    }
    if (!force && state.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }

    _currentIndex--;
    if (_currentIndex < 0) {
      _currentIndex = state.repeatMode == RepeatMode.all
          ? _playlist.length - 1
          : 0;
    }
    await play(_playlist[_currentIndex]);
  }

  Future<void> seekRelative(int seconds) async {
    Duration newPos = state.position + Duration(seconds: seconds);
    if (newPos < Duration.zero) newPos = Duration.zero;
    if (newPos > state.duration) newPos = state.duration;
    await seek(newPos);
  }

  void adjustVolume(double delta) {
    final newVolume = (state.volume + delta).clamp(0.0, 1.0);
    setVolume(newVolume);
  }

  Future<void> toggleShuffle() async {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand('toggle_shuffle');
      return;
    }
    _announce(ConnectActivityKind.shuffle);
    final newState = !state.isShuffle;
    state = state.copyWith(isShuffle: newState);
    await ref.read(settingsProvider.notifier).updateShuffle(newState);

    if (newState) {
      // Turn Shuffle ON:
      // Generate a single shuffled playback order while keeping the current song active.
      if (_playlist.isEmpty ||
          _currentIndex < 0 ||
          _currentIndex >= _playlist.length) {
        _playlist = [];
        _currentIndex = -1;
      } else {
        final currentSong = _playlist[_currentIndex];
        final playedSongs = _playlist.sublist(0, _currentIndex);

        // Filter unplayed songs from original queue
        final remainingSongs = List<Song>.from(_originalPlaylist);
        for (final song in playedSongs) {
          final idx = remainingSongs.indexWhere((s) => s.path == song.path);
          if (idx != -1) remainingSongs.removeAt(idx);
        }
        final curIdx = remainingSongs.indexWhere(
          (s) => s.path == currentSong.path,
        );
        if (curIdx != -1) remainingSongs.removeAt(curIdx);

        // Shuffle only the remaining unplayed songs
        remainingSongs.shuffle();

        _playlist = [...playedSongs, currentSong, ...remainingSongs];
        _currentIndex = playedSongs.length;
      }
    } else {
      // Turn Shuffle OFF:
      // Restore the original queue order after the current song
      if (_playlist.isEmpty ||
          _currentIndex < 0 ||
          _currentIndex >= _playlist.length) {
        _playlist = [];
        _currentIndex = -1;
      } else {
        final currentSong = _playlist[_currentIndex];
        int newIndex = _originalPlaylist.indexWhere(
          (s) => s.path == currentSong.path,
        );
        if (newIndex == -1) {
          newIndex = _currentIndex.clamp(0, _originalPlaylist.length);
        }
        _playlist = List.from(_originalPlaylist);
        _currentIndex = newIndex;
      }
    }

    state = state.copyWith(queue: List.from(_playlist));
    await _saveQueueState();
    _updateNotification();
  }

  void nextRepeatMode() {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand('cycle_repeat');
      return;
    }
    _announce(ConnectActivityKind.repeat);
    final nextMode = RepeatMode
        .values[(state.repeatMode.index + 1) % RepeatMode.values.length];
    state = state.copyWith(repeatMode: nextMode);
    ref.read(settingsProvider.notifier).updateRepeatMode(nextMode.index);
    _updateWidgetState();
  }

  void setVolume(double volume) {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand(
        'set_volume',
        arguments: {'volume': volume.clamp(0.0, 1.0)},
      );
      return;
    }
    _announce(ConnectActivityKind.volume);
    state = state.copyWith(volume: volume);
    _applyVolume();
    ref.read(settingsProvider.notifier).updateVolume(volume);
  }

  /// The one place mpv's volume is written: user volume (quadratic curve v^2
  /// for natural human ear loudness perception, doc 25 §3.8) x fade gain, or
  /// silence while scrubbing.
  void _applyVolume() {
    final double curvedVolume = state.volume * state.volume;
    final effective = state.isScrubbing ? 0.0 : curvedVolume * _fader.factor;
    ref
        .read(audioServiceProvider)
        .transitionDirector
        .setMasterVolume(effective);
  }

  Future<void> seek(Duration position) async {
    if (_routesToRemoteDevice) {
      final duration = state.duration;
      final clamped = position < Duration.zero
          ? Duration.zero
          : duration > Duration.zero && position > duration
          ? duration
          : position;
      _lastSeekTime = DateTime.now();
      _remotePositionAnchor = clamped;
      _remotePositionAnchorTime = _lastSeekTime;
      state = state.copyWith(position: clamped);
      _sendRemoteCommand(
        'seek',
        arguments: {'positionMs': clamped.inMilliseconds},
      );
      return;
    }
    _announce(ConnectActivityKind.seeked, position: position);
    final director = ref.read(audioServiceProvider).transitionDirector;
    if (director.isRunning) {
      // Before the swap the UI still shows the old song, so its position
      // means nothing for the new one: finish the hand-over only.
      final swapped = director.hasSwapped;
      director.completeHandoverImmediately();
      if (!swapped) return;
    } else if (director.isArmed) {
      _cancelNextLoad();
    }

    _songCompletionTimer?.cancel();
    _lastSeekTime = DateTime.now();
    if (_localHold) _anchorHold(position);

    if (state.isScrubbing && state.isStreaming) {
      _pendingSeek = position;
      state = state.copyWith(position: position);
      unawaited(_savePlaybackSession(positionMs: position.inMilliseconds));
      return;
    }

    final crossmix = ref.read(crossmixSettingsProvider);
    final doSeekFade =
        crossmix.fadeOnSeek && state.isPlaying && !state.isScrubbing;
    final seekFadeDur = Duration(milliseconds: crossmix.fadeOnSeekMs);
    if (doSeekFade) {
      final finished = await _fader.fadeTo(0.0, seekFadeDur);
      if (!finished) return;
    }

    try {
      await player.seek(position);
      state = state.copyWith(position: position);
      if (!state.isScrubbing) _applyVolume();
      if (doSeekFade) {
        unawaited(_fader.fadeTo(1.0, seekFadeDur));
      }
      if (ref.read(settingsProvider).persistQueue) {
        ref
            .read(settingsProvider.notifier)
            .updateLastPosition(position.inMilliseconds);
      }
      await _savePlaybackSession(positionMs: position.inMilliseconds);
    } catch (e) {
      debugPrint('Seek failed: $e');
      state = state.copyWith(position: position);
      // Scrubbing muted the player; a failed seek must not leave it silent.
      if (!state.isScrubbing) _applyVolume();
      await _savePlaybackSession(positionMs: position.inMilliseconds);
    }
  }

  void startScrubbing() {
    if (_routesToRemoteDevice) {
      state = state.copyWith(isScrubbing: true);
      return;
    }
    _lastSeekTime = DateTime.now();
    _pendingSeek = null;
    state = state.copyWith(isScrubbing: true);
    _applyVolume();
  }

  Future<void> stopScrubbing() async {
    if (_routesToRemoteDevice) {
      state = state.copyWith(isScrubbing: false);
      return;
    }
    _lastSeekTime = DateTime.now();
    final target = _pendingSeek;
    _pendingSeek = null;
    if (target != null) {
      state = state.copyWith(isScrubbing: false, position: target);
      await seek(target);
    } else {
      state = state.copyWith(
        isScrubbing: false,
        position: player.state.playback.position,
      );
      _applyVolume();
    }
  }

  /// Reshuffles upcoming songs in the queue following the current track,
  /// preserving playback continuity without stopping or restarting the active song.
  Future<void> shuffleUpcomingQueue({String? rotationSongPath}) async {
    if (_routesToRemoteDevice) {
      final order = List<Song>.from(state.queue);
      if (order.length > 1) {
        final currentKey = state.currentSong == null
            ? null
            : ConnectTrackDescriptor.fromSong(state.currentSong!).trackKey;
        final currentIndex = currentKey == null
            ? -1
            : order.indexWhere(
                (song) =>
                    ConnectTrackDescriptor.fromSong(song).trackKey ==
                    currentKey,
              );
        final start = currentIndex < 0 ? 0 : currentIndex + 1;
        if (order.length - start > 1) {
          final upcoming = order.sublist(start)..shuffle();
          order.replaceRange(start, order.length, upcoming);
          _sendRemoteCommand(
            'reorder_queue',
            arguments: {
              'trackKeys': order
                  .map((song) => ConnectTrackDescriptor.fromSong(song).trackKey)
                  .toList(),
            },
          );
        }
      }
      return;
    }
    if (_playlist.length <= 1) return;

    final targetSongPath = rotationSongPath ?? state.currentSong?.path;
    final rotationIdx = targetSongPath != null
        ? _playlist.indexWhere((s) => s.path == targetSongPath)
        : -1;

    if (rotationIdx == -1) {
      if (_currentIndex < 0 || _currentIndex >= _playlist.length - 1) return;
      final past = _playlist.sublist(0, _currentIndex + 1);
      final upcoming = List<Song>.from(_playlist.sublist(_currentIndex + 1));
      if (upcoming.length <= 1) return;
      upcoming.shuffle();
      _playlist = [...past, ...upcoming];
    } else {
      final List<Song> displayedQueue = [
        ..._playlist.sublist(rotationIdx),
        ..._playlist.sublist(0, rotationIdx),
      ];

      if (displayedQueue.length <= 2) return;

      final currentSong = displayedQueue[0];
      final upcoming = List<Song>.from(displayedQueue.sublist(1));
      upcoming.shuffle();
      final List<Song> shuffledDisplayed = [currentSong, ...upcoming];

      final n = shuffledDisplayed.length;
      final k = (n - rotationIdx) % n;

      _playlist = [
        ...shuffledDisplayed.sublist(k),
        ...shuffledDisplayed.sublist(0, k),
      ];
    }

    if (!state.isShuffle) {
      _originalPlaylist = List.from(_playlist);
    }

    state = state.copyWith(queue: List.from(_playlist));
    if (state.currentSong != null) {
      _currentIndex = _playlist.indexWhere(
        (s) => s.path == state.currentSong!.path,
      );
    }
    try {
      await _saveQueueState();
    } catch (_) {
      // Best-effort in headless tests
    }
  }

  @visibleForTesting
  void setQueueForTesting(List<Song> queue, {int currentIndex = 0}) {
    _playlist = List.from(queue);
    _originalPlaylist = List.from(queue);
    _currentIndex = currentIndex;
    state = state.copyWith(
      queue: List.unmodifiable(_playlist),
      currentSong:
          queue.isNotEmpty && currentIndex >= 0 && currentIndex < queue.length
          ? queue[currentIndex]
          : null,
    );
  }

  @visibleForTesting
  List<Song> get playlistForTesting => _playlist;

  Future<void> reorderQueue(
    int oldIndex,
    int newIndex, {
    String? rotationSongPath,
  }) async {
    if (_routesToRemoteDevice) {
      final order = List<Song>.from(state.queue);
      if (oldIndex < 0 ||
          oldIndex >= order.length ||
          newIndex < 0 ||
          newIndex > order.length) {
        return;
      }
      final targetPath = rotationSongPath ?? state.currentSong?.path;
      final targetKey = state.currentSong == null
          ? null
          : ConnectTrackDescriptor.fromSong(state.currentSong!).trackKey;
      var rotationIndex = targetPath == null
          ? -1
          : order.indexWhere((song) => song.path == targetPath);
      if (rotationIndex < 0 && targetKey != null) {
        rotationIndex = order.indexWhere(
          (song) => ConnectTrackDescriptor.fromSong(song).trackKey == targetKey,
        );
      }
      List<Song> reordered;
      if (rotationIndex < 0) {
        reordered = order;
        if (newIndex > oldIndex) newIndex -= 1;
        final song = reordered.removeAt(oldIndex);
        reordered.insert(newIndex.clamp(0, reordered.length), song);
      } else {
        final displayed = [
          ...order.sublist(rotationIndex),
          ...order.sublist(0, rotationIndex),
        ];
        if (newIndex > oldIndex) newIndex -= 1;
        final song = displayed.removeAt(oldIndex);
        displayed.insert(newIndex.clamp(0, displayed.length), song);
        final n = displayed.length;
        final offset = (n - rotationIndex) % n;
        reordered = [
          ...displayed.sublist(offset),
          ...displayed.sublist(0, offset),
        ];
      }
      _sendRemoteCommand(
        'reorder_queue',
        arguments: {
          'trackKeys': reordered
              .map((item) => ConnectTrackDescriptor.fromSong(item).trackKey)
              .toList(),
        },
      );
      return;
    }
    if (_playlist.isEmpty) return;
    _announce(ConnectActivityKind.queueChanged);

    final targetSongPath = rotationSongPath ?? state.currentSong?.path;
    final rotationIdx = targetSongPath != null
        ? _playlist.indexWhere((s) => s.path == targetSongPath)
        : -1;

    if (rotationIdx == -1) {
      // Non-rotated standard reorder
      if (newIndex > oldIndex) newIndex -= 1;
      final song = _playlist.removeAt(oldIndex);
      _playlist.insert(newIndex, song);
    } else {
      // 1. Reconstruct the rotated list (displayed list)
      final List<Song> displayedQueue = [
        ..._playlist.sublist(rotationIdx),
        ..._playlist.sublist(0, rotationIdx),
      ];

      // 2. Perform the reorder on the rotated list
      if (newIndex > oldIndex) newIndex -= 1;
      final song = displayedQueue.removeAt(oldIndex);
      displayedQueue.insert(newIndex, song);

      // 3. Rotate it back to align rotationIdx with its original index
      final n = displayedQueue.length;
      final k = (n - rotationIdx) % n;

      _playlist = [
        ...displayedQueue.sublist(k),
        ...displayedQueue.sublist(0, k),
      ];
    }

    if (!state.isShuffle) {
      _originalPlaylist = List.from(_playlist);
    } else {
      final played = _playlist.sublist(0, _currentIndex);
      final current = _playlist[_currentIndex];
      final unplayed = _playlist.sublist(_currentIndex + 1);
      _originalPlaylist = [...played, current, ...unplayed];
    }

    // 4. Update state and save
    state = state.copyWith(queue: List.from(_playlist));
    if (state.currentSong != null) {
      _currentIndex = _playlist.indexWhere(
        (s) => s.path == state.currentSong!.path,
      );
    }
    await _saveQueueState();
  }

  Future<void> removeFromQueue(int index) async {
    if (_routesToRemoteDevice) {
      if (index < 0 || index >= state.queue.length) return;
      _sendRemoteCommand(
        'remove_from_queue',
        arguments: {
          'trackKey': ConnectTrackDescriptor.fromSong(
            state.queue[index],
          ).trackKey,
          'queueIndex': index,
        },
      );
      return;
    }
    _announce(ConnectActivityKind.queueChanged);
    if (index >= 0 && index < _playlist.length) {
      final song = _playlist[index];
      final wasCurrent = index == _currentIndex;
      final endOfManual = _currentIndex + _manualQueueCount;
      final wasManual = index > _currentIndex && index <= endOfManual;
      if (wasCurrent) {
        await skipNext();
      }
      if (wasManual && _manualQueueCount > 0) {
        _manualQueueCount--;
      }
      // Look up by identity after skipNext() in case repeat-all + shuffle
      // reshuffled the playlist and shifted indices.
      final removeIdx = _playlist.indexWhere((s) => identical(s, song));
      if (removeIdx != -1) {
        _playlist.removeAt(removeIdx);
      } else if (index >= 0 && index < _playlist.length) {
        _playlist.removeAt(index);
      }
      final origIdx = _originalPlaylist.indexWhere((s) => s.path == song.path);
      if (origIdx != -1) {
        _originalPlaylist.removeAt(origIdx);
      }
      state = state.copyWith(queue: List.from(_playlist));
      if (state.currentSong != null) {
        _currentIndex = _playlist.indexWhere(
          (s) => s.path == state.currentSong!.path,
        );
      }
      await _ensureDynamicQueue();
    }
  }

  /// Drops every song but the current one, which keeps playing. The open
  /// player still has a song to show (clearQueue left it black), and the
  /// queue isn't auto-filled again until the next play.
  Future<void> clearUpNext() async {
    if (_routesToRemoteDevice) {
      final current = state.currentSong;
      _sendRemoteCommand(
        'play_queue',
        arguments: {
          'queueSummary': current == null
              ? const <Map<String, Object?>>[]
              : [_connectWire(current).toJson()],
          'queueIndex': 0,
          'shuffleEnabled': state.isShuffle,
        },
      );
      return;
    }
    _announce(ConnectActivityKind.queueChanged);
    final current = state.currentSong;
    if (current == null) return clearQueue();
    _soloQueue = true;
    _playlist = [current];
    _originalPlaylist = [current];
    _currentIndex = 0;
    _manualQueueCount = 0;
    state = state.copyWith(queue: List.from(_playlist));
    await _saveQueueState();
  }

  Future<void> clearQueue() async {
    if (_routesToRemoteDevice) {
      _sendRemoteCommand(
        'play_queue',
        arguments: {
          'queueSummary': const <Map<String, Object?>>[],
          'queueIndex': -1,
          'shuffleEnabled': state.isShuffle,
        },
      );
      return;
    }
    _announce(ConnectActivityKind.cleared);
    _soloQueue = false;
    _playlist = [];
    _originalPlaylist = [];
    _currentIndex = -1;
    _manualQueueCount = 0;
    state = PlaybackState(
      volume: state.volume,
      isShuffle: state.isShuffle,
      repeatMode: state.repeatMode,
    );
    await player.stop();
    await _ensureDynamicQueue();
  }

  Future<void> toggleFavorite() async {
    final song = state.currentSong;
    if (song == null) return;
    if (_routesToRemoteDevice) {
      // Another device's song: only with "Sync liked songs" on.
      final sync = _prefsSync;
      if (sync == null || !sync.likesOn) return;
      final liked = !song.isFavorite;
      song.isFavorite = liked;
      state = state.copyWith(currentSong: song);
      ConnectRuntime.instance.room.byUser(
        liked ? ConnectActivityKind.liked : ConnectActivityKind.unliked,
        title: song.title,
      );
      await sync.setLiked(song, liked);
      return;
    }

    final newFavoriteState = !song.isFavorite;
    _announce(
      newFavoriteState
          ? ConnectActivityKind.liked
          : ConnectActivityKind.unliked,
      title: song.title,
    );

    // Optimistically update in-memory state immediately so UI reacts with 0ms latency
    song.isFavorite = newFavoriteState;
    final path = song.path;
    final idx = _playlist.indexWhere((s) => s.path == path);
    if (idx != -1) {
      _playlist[idx].isFavorite = newFavoriteState;
    }
    state = state.copyWith(currentSong: song, queue: List.from(_playlist));
    _updateNotification();

    // Persist to database safely
    try {
      await DbService.isar.writeTxn(() async {
        final dbSong =
            await DbService.isar.songs.getByPath(path) ??
            await DbService.isar.songs.get(song.id);
        if (dbSong != null) {
          dbSong.isFavorite = newFavoriteState;
          await DbService.isar.songs.put(dbSong);
          song.id = dbSong.id;
        } else {
          song.isFavorite = newFavoriteState;
          try {
            song.dateAdded;
          } catch (_) {
            song.dateAdded = DateTime.now();
          }
          await DbService.isar.songs.put(song);
        }
      });
    } catch (_) {}
  }

  double _lastVolume = 1.0;

  void toggleMute() {
    if (state.volume > 0) {
      _lastVolume = state.volume;
      setVolume(0);
    } else {
      setVolume(_lastVolume > 0 ? _lastVolume : 1.0);
    }
  }

  void updateSongEqualizer({
    required int songId,
    required bool hasCustom,
    List<double>? gains,
  }) {
    // Update in playlist
    final idx = _playlist.indexWhere((s) => s.id == songId);
    if (idx != -1) {
      _playlist[idx].hasCustomEqualizer = hasCustom;
      _playlist[idx].equalizerGains = gains;
    }

    // Update in currentSong if it matches
    final song = state.currentSong;
    if (song != null && song.id == songId) {
      song.hasCustomEqualizer = hasCustom;
      song.equalizerGains = gains;
      state = state.copyWith(currentSong: song, queue: List.from(_playlist));
    } else {
      state = state.copyWith(queue: List.from(_playlist));
    }
  }

  void updateSongLyrics(int songId, String lyrics) {
    final idx = _playlist.indexWhere((s) => s.id == songId);
    if (idx != -1) {
      _playlist[idx].lyrics = lyrics;
    }

    final song = state.currentSong;
    if (song != null && song.id == songId) {
      song.lyrics = lyrics;
      state = state.copyWith(currentSong: song, queue: List.from(_playlist));
    } else {
      state = state.copyWith(queue: List.from(_playlist));
    }
  }

  void updateSongLyricsOffset(int songId, int? offsetMs) {
    final idx = _playlist.indexWhere((s) => s.id == songId);
    if (idx != -1) {
      _playlist[idx].lyricsOffsetMs = offsetMs;
    }

    final song = state.currentSong;
    if (song != null && song.id == songId) {
      song.lyricsOffsetMs = offsetMs;
    }
  }

  void clearAllSongsEqualizer() {
    for (int i = 0; i < _playlist.length; i++) {
      _playlist[i].hasCustomEqualizer = false;
      _playlist[i].equalizerGains = null;
    }
    final song = state.currentSong;
    if (song != null) {
      song.hasCustomEqualizer = false;
      song.equalizerGains = null;
      state = state.copyWith(currentSong: song, queue: List.from(_playlist));
    } else {
      state = state.copyWith(queue: List.from(_playlist));
    }
  }

  Future<void> _stopPlayerForFileModification() async {
    // Completely stop player and yield time for the OS to release file handle locks
    await player.stop();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  /// Edits song metadata (title, artist, album, year, genre, artPath,
  /// lyrics). If [title] actually changes the song's title, the physical
  /// file is renamed to match (this is the only place a song's title can be
  /// changed, so it doubles as the file-rename action - no separate "rename
  /// file" UI). On Android, best-effort also writes title/artist/album/
  /// genre/year/lyrics into the file's own tags (see MediaStoreWriteService).
  /// The returned bool reflects only the DB write - a declined/unsupported
  /// rename or tag write is not treated as a failure, since the DB-side edit
  /// already stands on its own (that's what every other read path in this
  /// app uses).
  Future<bool> editSongMetadata(
    Song song, {
    String? title,
    String? artist,
    String? album,
    int? year,
    String? genre,
    String? artPath,
    String? lyrics,
  }) async {
    final originalPath = song.path;
    final oldArtist = (song.artist ?? 'Unknown Artist').trim();
    final oldTitle = song.title.trim();
    // null = lyrics untouched in the sheet. Otherwise the current (possibly
    // word-synced) lyrics are backed up under their provider first.
    if (lyrics != null) await LyricsFetcher.backUpBeforeEdit(song);
    final sanitizedTitle = (title != null && title.trim().isNotEmpty)
        ? title.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').trim()
        : null;
    final titleChanged = sanitizedTitle != null && sanitizedTitle != song.title;

    final isCurrent = state.currentSong?.id == song.id;
    final wasPlaying = state.isPlaying;
    final lastPosition = state.position;

    // Only rename the physical file when the title actually changed - a
    // song's title very commonly differs from its on-disk filename already
    // (from tags set before this app ever saw it), and re-triggering a
    // rename on every metadata edit just because of that mismatch would be
    // a surprising side effect of e.g. only changing the genre.
    String? renamedPath;
    if (titleChanged) {
      final file = File(originalPath);
      final ext = p.extension(originalPath);
      final newDisplayName = '$sanitizedTitle$ext';
      final newPath = p.join(file.parent.path, newDisplayName);
      final collides =
          newPath.toLowerCase() != originalPath.toLowerCase() &&
          await File(newPath).exists();
      if (!collides) {
        try {
          if (isCurrent) {
            await _stopPlayerForFileModification();
          }
          if (await file.exists()) {
            if (Platform.isAndroid) {
              // Renames on Android scoped storage go through MediaStore -
              // File.rename() throws for any file this app doesn't own
              // (most MediaStore-indexed songs), so it needs the native
              // consent flow rather than a raw filesystem rename.
              renamedPath = await MediaStoreWriteService.renameFile(
                originalPath,
                newDisplayName,
              );
            } else {
              await file.rename(newPath);
              renamedPath = newPath;
            }
          }
        } catch (e) {}
        if (renamedPath == null && isCurrent) {
          // Declined/failed - resume where playback was before we stopped it.
          await play(song, play: wasPlaying);
          await seek(lastPosition);
        }
      }
    }

    try {
      await DbService.isar.writeTxn(() async {
        if (title != null && title.isNotEmpty) song.title = title.trim();
        if (artist != null) {
          song.artist = artist.trim().isEmpty ? null : artist.trim();
        }
        if (album != null) {
          song.album = album.trim().isEmpty ? null : album.trim();
        }
        if (year != null) song.year = year == 0 ? null : year;
        if (genre != null) {
          song.genre = genre.trim().isEmpty ? null : genre.trim();
        }
        if (artPath != null) {
          song.artPath = artPath.trim().isEmpty ? null : artPath.trim();
        }
        // [song] may be a stale queue copy - untouched lyrics come from the
        // database, so a newer (e.g. word-synced) save isn't overwritten.
        final saved = await DbService.isar.songs.get(song.id);
        if (saved != null) {
          // Same for what playing it has added since: putting the copy back
          // took that listening time off the song.
          song.playCount = saved.playCount;
          song.lastPlayed = saved.lastPlayed;
          song.totalListenedMs = saved.totalListenedMs;
          song.lastPositionMs = saved.lastPositionMs;
        }
        song.lyrics = lyrics == null
            ? saved?.lyrics ?? song.lyrics
            : lyrics.trim().isEmpty
            ? null
            : LyricsFetcher.userLyrics(lyrics);
        if (renamedPath != null) song.path = renamedPath;
        await DbService.isar.songs.put(song);
        // A new artist or title credit gets (or loses) its artist entry.
        if (artist != null || title != null) {
          await ArtistCatalog.syncInTxn();
        }
      });

      // The lyrics cache is keyed by artist/title - move it along.
      await LyricsCache.rename(
        oldArtist,
        oldTitle,
        (song.artist ?? 'Unknown Artist').trim(),
        song.title.trim(),
      );

      // Update the in-memory playlist
      final idx = _playlist.indexWhere((s) => s.id == song.id);
      if (idx != -1) _playlist[idx] = song;

      // Reflect changes in live playback state if this is the current song
      if (isCurrent) {
        state = state.copyWith(currentSong: song, queue: List.from(_playlist));
        if (renamedPath != null) {
          // Resume playing track from the new path
          await play(song, play: wasPlaying);
          await seek(lastPosition);
        } else {
          _updateNotification();
        }
        ref.read(lyricsProvider.notifier).fetchForSong(song, force: true);
      } else {
        state = state.copyWith(queue: List.from(_playlist));
      }

      if (Platform.isAndroid) {
        try {
          await MediaStoreWriteService.writeTags(
            song.path,
            title: song.title,
            artist: song.artist,
            album: song.album,
            genre: song.genre,
            year: song.year,
            lyrics: song.lyrics,
          );
        } catch (_) {}
      }

      return true;
    } catch (e) {
      if (isCurrent && renamedPath != null) {
        // Fallback: restore player using original song/state
        await play(song, play: wasPlaying);
        await seek(lastPosition);
      }
      return false;
    }
  }

  Future<FileActionResult> deleteSong(Song song) async {
    try {
      await _requestStoragePermissions();
    } catch (e) {}

    final isCurrent = state.currentSong?.id == song.id;
    final wasPlaying = state.isPlaying;

    if (isCurrent) {
      await _stopPlayerForFileModification();
    }

    final file = File(song.path);
    bool fileDeleted = false;
    try {
      if (await file.exists()) {
        if (Platform.isAndroid) {
          // Scoped storage: File.delete() throws for any file this app
          // doesn't own (most MediaStore-indexed songs), so route through
          // the native MediaStore consent flow instead.
          fileDeleted = await MediaStoreWriteService.deleteFile(song.path);
        } else {
          await file.delete();
          fileDeleted = true;
        }
      }
    } catch (e) {}

    bool dbSuccess = false;
    try {
      await DbService.isar.writeTxn(() async {
        await DbService.isar.songs.delete(song.id);
      });
      dbSuccess = true;

      // Update in-memory queue
      _playlist.removeWhere((s) => s.id == song.id);

      if (isCurrent) {
        if (_playlist.isNotEmpty) {
          if (_currentIndex >= _playlist.length) {
            _currentIndex = 0;
          }
          final nextSong = _playlist[_currentIndex];
          state = state.copyWith(
            currentSong: nextSong,
            queue: List.from(_playlist),
          );
          // Play or load the next song
          await play(nextSong, play: wasPlaying);
        } else {
          // Playlist is empty now
          _currentIndex = -1;
          state = PlaybackState(
            volume: state.volume,
            isShuffle: state.isShuffle,
            repeatMode: state.repeatMode,
            queue: [],
          );
          ref.read(equalizerProvider.notifier).onSongChanged(null);
          await ref.read(settingsProvider.notifier).updateLastPlayedSong(null);
        }
      } else {
        // Adjust _currentIndex if the deleted song was before the current one
        if (state.currentSong != null) {
          _currentIndex = _playlist.indexWhere(
            (s) => s.id == state.currentSong!.id,
          );
        }
        state = state.copyWith(queue: List.from(_playlist));
      }

      // Clean up orphaned artists and albums
      await _cleanUpOrphanedArtistsAndAlbums();
    } catch (e) {}

    if (!dbSuccess) {
      return FileActionResult.failure;
    }
    return fileDeleted ? FileActionResult.success : FileActionResult.dbOnly;
  }

  Future<void> shareSong(Song song) => shareSongs([song]);

  /// Shares one or more songs as files through a single native share sheet.
  /// [shareSong] is a thin wrapper over this so there's one implementation
  /// of "turn songs into an XFile share" instead of two.
  Future<void> shareSongs(List<Song> songs) async {
    if (songs.isEmpty) return;
    final text = songs.length == 1
        ? currentL10n().shareSongText(songs.first.title)
        : currentL10n().shareSongsText(songs.length);
    await Share.shareXFiles(
      songs.map((s) => XFile(s.path)).toList(),
      text: text,
    );
  }

  static const _widgetChannel = MethodChannel('com.looper.player/widget');
  String _lastWidgetLyricLine = '';

  void _checkAndUpdateLyrics() {
    if (!Platform.isAndroid) return;
    if (_hasHomeWidgetsPinned == false) return;
    try {
      final lyricsState = ref.read(lyricsProvider);
      final currentPosition = state.position;
      String currentLine = "";
      if (lyricsState.rawLrc != null && lyricsState.isSynced) {
        final activeLineIndex = _activeLyricLineIndex(
          lyricsState.parsedLines,
          currentPosition,
        );
        if (activeLineIndex != -1) {
          currentLine = lyricsState.parsedLines[activeLineIndex].fullText;
        }
      }
      if (currentLine != _lastWidgetLyricLine) {
        _lastWidgetLyricLine = currentLine;
        _updateWidgetState();
      }
    } catch (e) {}
  }

  bool? _hasHomeWidgetsPinned;
  // Only these get the updateWidget broadcast; the other types aren't on
  // any home screen, so redrawing them was wasted work every 5 s.
  List<String> _pinnedHomeWidgetProviders = _homeWidgetProviders;
  int _lastHomeWidgetPinCheckMs = 0;
  static const int _homeWidgetPinCheckIntervalMs = 60000;
  static const List<String> _homeWidgetProviders = [
    'PlayerWidgetProvider',
    'PlayerWidgetProviderSquareArtwork',
    'PlayerWidgetProviderSquareProgress',
    'PlayerWidgetProviderLargeLyrics',
    'PlayerWidgetProviderBar',
    'PlayerWidgetProviderMedium',
    'PlayerWidgetProviderLargeArtwork',
    'PlayerWidgetProviderLargeArtworkInfo',
    'PlayerWidgetProviderTallArtwork',
    'PlayerWidgetProviderTallArtworkInfo',
    'PlayerWidgetProviderDial',
    'PlayerWidgetProviderArtworkSide',
  ];

  /// Whether any of this app's home-screen widgets is actually pinned to
  /// a launcher, cached for [_homeWidgetPinCheckIntervalMs] so checking
  /// costs one platform-channel round trip a minute rather than one per
  /// call. _updateWidgetState() used to unconditionally push 11
  /// saveWidgetData writes + one updateWidget broadcast per widget type on
  /// every throttle tick even for the (typical) user who never placed any
  /// of these widgets on their home screen. The native side sends
  /// onWidgetRefresh when a widget is placed, so the cache never hides one.
  Future<bool> _anyHomeWidgetPinned() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_hasHomeWidgetsPinned != null &&
        now - _lastHomeWidgetPinCheckMs < _homeWidgetPinCheckIntervalMs) {
      return _hasHomeWidgetsPinned!;
    }
    _lastHomeWidgetPinCheckMs = now;
    try {
      final installed = await HomeWidget.getInstalledWidgets();
      // home_widget reports Android's *short* class name, which for a class
      // inside the app's own package is ".PlayerWidgetProvider" rather than
      // the fully qualified name - so compare on the simple name only.
      _pinnedHomeWidgetProviders = installed
          .map((w) => w.androidClassName?.split('.').last)
          .whereType<String>()
          .where(_homeWidgetProviders.contains)
          .toSet()
          .toList();
      _hasHomeWidgetsPinned = _pinnedHomeWidgetProviders.isNotEmpty;
    } catch (_) {
      // Can't tell - fail open so a widget the user actually placed never
      // silently stops updating.
      _pinnedHomeWidgetProviders = _homeWidgetProviders;
      _hasHomeWidgetsPinned = true;
    }
    return _hasHomeWidgetsPinned!;
  }

  Timer? _sleepTimer;

  void startSleepTimer({Duration? duration, int? songCount}) {
    _sleepTimer?.cancel();
    _sleepTimer = null;

    if (duration != null) {
      state = state.copyWith(
        isSleepTimerActive: true,
        sleepTimerDurationRemaining: duration,
        sleepTimerDurationInitial: duration,
        sleepTimerSongsRemaining: null,
        sleepTimerSongsInitial: null,
      );

      _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!state.isSleepTimerActive ||
            state.sleepTimerDurationRemaining == null) {
          timer.cancel();
          _sleepTimer = null;
          return;
        }

        final remaining =
            state.sleepTimerDurationRemaining! - const Duration(seconds: 1);
        if (remaining <= Duration.zero) {
          timer.cancel();
          _sleepTimer = null;
          state = state.copyWith(
            isSleepTimerActive: false,
            sleepTimerDurationRemaining: null,
            sleepTimerSongsRemaining: null,
            sleepTimerDurationInitial: null,
            sleepTimerSongsInitial: null,
          );
          // Route through togglePlay() instead of a bare player.pause():
          // it's the same "pause" a tap on the play button triggers, so a
          // song caught mid-playback gets the fade-out/notification sync
          // that already exists there instead of a jarring hard cut.
          if (state.isPlaying) {
            unawaited(togglePlay());
          }
        } else {
          state = state.copyWith(sleepTimerDurationRemaining: remaining);
        }
      });
    } else if (songCount != null) {
      state = state.copyWith(
        isSleepTimerActive: true,
        sleepTimerDurationRemaining: null,
        sleepTimerDurationInitial: null,
        sleepTimerSongsRemaining: songCount,
        sleepTimerSongsInitial: songCount,
      );
    }
  }

  void stopSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    state = state.copyWith(
      isSleepTimerActive: false,
      sleepTimerDurationRemaining: null,
      sleepTimerSongsRemaining: null,
      sleepTimerDurationInitial: null,
      sleepTimerSongsInitial: null,
    );
  }

  /// Headphones unplugged / Bluetooth audio dropped. mpv_audio_kit pauses
  /// for this itself; this broadcast only races that pause, so it records
  /// that playback stopped for a route change (for "Resume on Bluetooth
  /// Connect") whichever arrived first. It pauses mpv itself only while no
  /// player holds the session (mid crossfade hand-over): an app pause
  /// would disarm the plugin's resume after a call that follows a
  /// Bluetooth route switch.
  void onBecomingNoisy() {
    final pausedJustNow =
        DateTime.now().difference(_lastRemotePauseAt) <
        // The plugin's own unplug pause lands within milliseconds; a longer
        // window also caught a headset-button pause just before switching
        // the headphones off, which then resumed on the next connect.
        const Duration(seconds: 1);
    if (!state.isPlaying && !pausedJustNow) return;
    if (state.isPlaying) {
      if (player.state.settings.mediaSession == null) {
        unawaited(ref.read(audioServiceProvider).pause());
      }
      _onRemotePause();
    }
    _pausedForRouteChange = true;
    _routeChangePausedAt = DateTime.now();
    // A call moves Bluetooth audio to the headset profile, which Android
    // also reports as "becoming noisy". That is no unplug: the call's own
    // pause and Resume after call own what happens next.
    unawaited(() async {
      if (await ref.read(audioServiceProvider).isOnCall()) {
        _pausedForRouteChange = false;
      }
    }());
  }

  Future<void> resumeOnBluetoothConnect() async {
    // The setting is hidden while Manage Audio Focus is off.
    if (!ref.read(settingsProvider).audioFocus) return;
    if (!_pausedForRouteChange) return;
    if (_localHold) {
      // Fell silent when the headphones left; the others played on.
    } else if (state.isPlaying || state.isRemoteControl) {
      return;
    }
    // Headsets reconnect during calls too; the call's end decides then.
    if (await ref.read(audioServiceProvider).isOnCall()) return;
    // A reconnect long after the disconnect shouldn't start music by surprise.
    if (DateTime.now().difference(_routeChangePausedAt) >
        const Duration(minutes: 30)) {
      _pausedForRouteChange = false;
      return;
    }
    if (!ref.read(settingsProvider).resumeOnBluetoothConnect) return;
    if (state.isRemoteControl) {
      _pausedForRouteChange = false;
      return _osPlayWhileRemote();
    }
    if (_localHold) await _endLeaderHold(playing: true);

    _silenceTimer?.cancel();
    state = state.copyWith(isPlaying: true);
    _updateNotification();
    try {
      await _resumeCurrent(mpvAlreadyPlaying: false);
    } catch (e, stack) {
      LoggerHelper.write('Resume on Bluetooth connect failed', e, stack);
      state = state.copyWith(isPlaying: player.state.playback.playWhenReady);
      _updateNotification();
    }
  }

  void _disposePlayback() {
    _remoteTap?.loading?.cancel();
    _remoteTap?.limit?.cancel();
    _dropHeldTap();
    _holdTimer?.cancel();
    _firstSnapshotTimer?.cancel();
    _replanTimer?.cancel();
    _cueScanner.stop();
    // Best-effort: flush whatever real listening time is pending. There's no
    // synchronous flush available here, so a hard process kill in the same
    // instant can still lose the last few seconds - unavoidable without a
    // native-side write.
    _pauseListenSegment();
    unawaited(_flushListenedTime());
    unawaited(_savePlaybackSession(capturePlayerPosition: true, flush: true));
    unawaited(_sessionCoordinator.dispose());
    WidgetsBinding.instance.removeObserver(this);
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      try {
        windowManager.removeListener(this);
      } catch (_) {}
    }
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _bufferingDebounceTimer?.cancel();
    _bufferingStallTimer?.cancel();
    _connectPositionTimer?.cancel();
    _connectPositionSyncTimer?.cancel();
    _remotePositionTimer?.cancel();
    _sessionCheckpointTimer?.cancel();
    _connectPositionTimer = null;
    _connectPositionSyncTimer = null;
    _remotePositionTimer = null;
    _sessionCheckpointTimer = null;
    _silenceTimer?.cancel();
    _sleepTimer?.cancel();
    _fader.cancel();
  }

  void _initWidgetChannel() {
    if (!Platform.isAndroid) return;
    _widgetChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onWidgetAction':
          final action = call.arguments as String?;
          if (action == 'com.looper.player.ACTION_PLAY_PAUSE') {
            togglePlay();
          } else if (action == 'com.looper.player.ACTION_NEXT') {
            skipNext();
          } else if (action == 'com.looper.player.ACTION_PREV') {
            skipPrevious();
          } else if (action == 'com.looper.player.ACTION_SHUFFLE') {
            toggleShuffle();
          } else if (action == 'com.looper.player.ACTION_REPEAT') {
            nextRepeatMode();
          } else if (action == 'com.looper.player.ACTION_PLAY_HERE') {
            unawaited(_playHereAgain());
          }
          break;
        case 'onWidgetRefresh':
          // Native side saw a widget being placed. If we believed none was
          // pinned, nothing has been saved for it to show - re-check and
          // push now rather than at the next cache expiry. Ignored while
          // widgets are known pinned: our own updateWidget broadcasts land
          // here too.
          if (_hasHomeWidgetsPinned != true) {
            _hasHomeWidgetsPinned = null;
            _updateWidgetState();
          }
          break;
      }
    });
  }

  /// Index of the lyric line active at [position] in [lines].
  ///
  /// [lines] are sorted and contiguous by construction (LrcParser.parse
  /// sorts by startTime and sets each line's endTime to the next line's
  /// startTime), so a binary search on startTime is equivalent to the
  /// linear `indexWhere(start <= position < end)` scan this replaces -
  /// O(log n) instead of O(n). This runs on every playback position tick
  /// (many times per second while playing, from _checkAndUpdateLyrics),
  /// so the linear scan's cost was paid continuously for the entire
  /// duration of playback, whether or not the lyrics screen was open.
  int _activeLyricLineIndex(List<LyricLine> lines, Duration position) {
    if (lines.isEmpty) return -1;
    if (position < lines.first.startTime) return 0;
    if (position >= lines.last.endTime) return lines.length - 1;

    int lo = 0;
    int hi = lines.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (lines[mid].startTime <= position) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }

  Future<void> _updateWidgetState() async {
    if (!Platform.isAndroid) return;
    try {
      if (!await _anyHomeWidgetPinned()) return;

      final song = state.currentSong;
      final lyricsState = ref.read(lyricsProvider);
      final currentPosition = state.position;
      String currentLine = "";
      String nextLine = "";
      if (lyricsState.rawLrc != null && lyricsState.isSynced) {
        final activeLineIndex = _activeLyricLineIndex(
          lyricsState.parsedLines,
          currentPosition,
        );
        if (activeLineIndex != -1) {
          currentLine = lyricsState.parsedLines[activeLineIndex].fullText;
          if (activeLineIndex + 1 < lyricsState.parsedLines.length) {
            nextLine = lyricsState.parsedLines[activeLineIndex + 1].text;
          }
        }
      }

      final accentColor = ref.read(settingsProvider).accentColor;

      await HomeWidget.saveWidgetData<String>(
        'title',
        song?.title ?? currentL10n().noSongPlaying,
      );
      await HomeWidget.saveWidgetData<String>('artist', song?.artist ?? '');
      await HomeWidget.saveWidgetData<bool>('isPlaying', state.isPlayingHere);
      await HomeWidget.saveWidgetData<bool>('isShuffle', state.isShuffle);
      await HomeWidget.saveWidgetData<int>(
        'repeatMode',
        state.repeatMode.index,
      );
      await HomeWidget.saveWidgetData<String>('lyrics', currentLine);
      await HomeWidget.saveWidgetData<String>('nextLyrics', nextLine);
      // Widgets decode a local file only; online songs keep a thumbnail URL.
      var artPath = song?.artPath ?? '';
      if (artPath.startsWith('http')) {
        try {
          artPath = (await artFile(artPath)).path;
        } catch (_) {
          artPath = '';
        }
      }
      await HomeWidget.saveWidgetData<String>('artPath', artPath);
      await HomeWidget.saveWidgetData<int>('accentColor', accentColor);
      await HomeWidget.saveWidgetData<int>(
        'position',
        currentPosition.inMilliseconds,
      );
      await HomeWidget.saveWidgetData<int>(
        'duration',
        state.duration.inMilliseconds,
      );

      for (final name in _pinnedHomeWidgetProviders) {
        await HomeWidget.updateWidget(
          name: name,
          qualifiedAndroidName: 'com.looper.player.$name',
        );
      }
    } catch (e) {}
  }

  InterruptionPolicy _getInterruptionPolicy() {
    final settings = ref.read(settingsProvider);
    if (!settings.audioFocus) {
      return InterruptionPolicy.keepPlaying;
    }
    // audioFocusRestartOnGain used to be ANDed in here too, but it has no
    // UI any more - a stale `false` from an older build would have silently
    // disabled resume-after-call with no way to turn it back on.
    return settings.resumeAfterCall
        ? InterruptionPolicy.pauseAndResume
        : InterruptionPolicy.pauseOnly;
  }

  /// Persists [song]'s current listening position for "Keep Song Progress".
  /// A song that's essentially finished (within 3s of its own end) gets its
  /// saved position cleared back to 0 instead of stored near-the-end, so
  /// replaying a track that played through naturally starts fresh rather
  /// than immediately re-ending.
  Future<void> _savePerSongProgress(
    Song? song,
    Duration position,
    Duration duration,
  ) async {
    if (song == null) return;
    if (!ref.read(settingsProvider).keepSongProgress) return;

    final remaining = duration - position;
    final isFinished =
        duration > Duration.zero && remaining <= const Duration(seconds: 3);
    final valueMs = isFinished ? 0 : position.inMilliseconds;

    if (song.lastPositionMs == valueMs) return;
    song.lastPositionMs = valueMs;

    await DbService.isar.writeTxn(() async {
      final dbSong = await DbService.isar.songs.get(song.id);
      if (dbSong != null) {
        dbSong.lastPositionMs = valueMs;
        await DbService.isar.songs.put(dbSong);
      }
    });
  }

  Future<void> _saveQueueState() async {
    if (isRemoteUpdate || state.isRemoteControl) return;
    await _savePlaybackSession();
    final settings = ref.read(settingsProvider);
    if (!settings.persistQueue) return;
    final songIds = _playlist.map((s) => s.id).toList();
    await ref
        .read(settingsProvider.notifier)
        .updateLastQueueState(
          songIds,
          _currentIndex,
          state.currentSong?.id,
          positionMs: state.position.inMilliseconds,
        );
  }

  Future<void> _savePlaybackSession({
    int? positionMs,
    bool capturePlayerPosition = false,
    bool flush = false,
  }) async {
    if (!_hasRestored ||
        _isRestoring ||
        isRemoteUpdate ||
        state.isRemoteControl) {
      return;
    }

    final currentSong = state.currentSong;
    // The dynamic queue may be seeded before the user has selected anything.
    // That is not an active session and must not replace a real saved session.
    if (currentSong == null) return;

    var sessionQueue = List<Song>.from(_playlist);
    if (!sessionQueue.any((song) => song.path == currentSong.path)) {
      final insertAt = _currentIndex.clamp(0, sessionQueue.length).toInt();
      sessionQueue.insert(insertAt, currentSong);
    }

    var queueIndex =
        _currentIndex >= 0 &&
            _currentIndex < sessionQueue.length &&
            sessionQueue[_currentIndex].path == currentSong.path
        ? _currentIndex
        : sessionQueue.indexWhere((song) => song.path == currentSong.path);
    if (queueIndex < 0 && sessionQueue.isNotEmpty) {
      queueIndex = _currentIndex.clamp(0, sessionQueue.length - 1).toInt();
    }

    var savedPositionMs = positionMs ?? state.position.inMilliseconds;
    if (capturePlayerPosition &&
        !state.isRemoteControl &&
        !_isTransitioning &&
        DateTime.now().difference(_lastSeekTime) >
            const Duration(milliseconds: 400)) {
      try {
        savedPositionMs = player.state.playback.position.inMilliseconds;
        if (player.state.playback.completed) savedPositionMs = 0;
      } catch (_) {}
    }
    savedPositionMs = PlaybackSessionState.clampPositionMs(
      savedPositionMs,
      durationMs: state.duration > Duration.zero
          ? state.duration.inMilliseconds
          : null,
    );

    final session = PlaybackSessionState(
      queue: sessionQueue
          .map((song) => PlaybackSessionTrack(id: song.id, path: song.path))
          .toList(growable: false),
      currentTrackId: currentSong.id,
      currentTrackPath: currentSong.path,
      queueIndex: queueIndex,
      positionMs: savedPositionMs,
      shuffleEnabled: state.isShuffle,
      repeatMode: state.repeatMode.name,
      volume: state.volume,
      updatedAt: DateTime.now(),
      queueContextId: _queueContextId,
    );
    _lastSessionCheckpointPositionMs = savedPositionMs;
    _sessionCoordinator.schedule(session);
    if (flush) await _sessionCoordinator.flush();
  }

  Future<void> _ensureDynamicQueue() async {
    if (isRemoteUpdate || state.isRemoteControl) return;
    if (_soloQueue) return;
    const int bufferSize = 5;
    // Loading the whole library on every skip was the main skip-spam cost.
    if (_playlist.isNotEmpty &&
        _playlist.length - 1 - _currentIndex >= bufferSize) {
      return;
    }
    await NotInterestedStore.load();
    final library = await DbService.isar.songs.where().findAll();
    final wanted = [
      for (final s in library)
        if (!NotInterestedStore.isPathHidden(s.path)) s,
    ];
    final allSongs = wanted.isEmpty ? library : wanted;
    if (allSongs.isEmpty) return;
    final scorer = TasteScorer(
      await TasteProfileStore.getOrBuild(),
      mood: ListeningSession.mood,
    );

    bool playlistChanged = false;

    // 1. If playlist is empty, populate it with a random song
    if (_playlist.isEmpty) {
      final randomSong = pickFromLibrary(allSongs, scorer)!;
      _autoAdded.clear();
      _playlist = [randomSong];
      _originalPlaylist = [randomSong];
      _currentIndex = 0;
      _manualQueueCount = 0;
      playlistChanged = true;
    }

    // 2. Ensure we have at least 5 songs ahead of the current index (dynamic queue auto-fill)
    while (_playlist.length - 1 - _currentIndex < bufferSize) {
      final lastSong = _playlist.isNotEmpty ? _playlist.last : null;
      var candidates = allSongs;
      if (lastSong != null) {
        candidates = allSongs.where((s) => s.path != lastSong.path).toList();
      }
      if (candidates.isEmpty) {
        candidates = allSongs;
      }
      final nextSong =
          pickFromLibrary(
            candidates,
            scorer,
            exclude: {for (final s in _playlist) s.path},
          ) ??
          candidates[math.Random().nextInt(candidates.length)];
      _autoAdded.add(nextSong);
      _playlist.add(nextSong);
      _originalPlaylist.add(nextSong);
      playlistChanged = true;
    }

    if (playlistChanged) {
      state = state.copyWith(queue: List.from(_playlist));
      await _saveQueueState();
    }
  }

  /// Duration of the play/pause/stop fade, or zero when fading is off.
  Duration _fadeLength({bool forResume = false}) {
    final settings = ref.read(settingsProvider);
    if (!settings.fadePlayPauseStop || settings.playPauseStopFadeLength <= 0) {
      return Duration.zero;
    }
    if (forResume && !ref.read(crossmixSettingsProvider).fadeInOnResume) {
      return Duration.zero;
    }
    return Duration(milliseconds: settings.playPauseStopFadeLength);
  }

  /// Brings the fade gain back to full, fading if fades are enabled.
  void _fadeIn({bool forResume = false}) {
    unawaited(_fader.fadeTo(1.0, _fadeLength(forResume: forResume)));
  }
}

/// http(s) sources stream; everything else is a local file.
bool isUrlPath(String path) =>
    path.startsWith('http://') || path.startsWith('https://');

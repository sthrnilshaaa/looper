import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/logger_helper.dart';

import 'connect_discovery_service.dart';
import 'connect_lan_cache.dart';
import 'connect_media_share.dart';
import 'connect_mesh.dart';
import 'connect_pairing_service.dart';
import 'connect_peer.dart';
import 'connect_playback_protocol.dart';
import 'connect_profile.dart';
import 'connect_room.dart';
import 'connect_link.dart';
import 'connect_group.dart';
import 'connect_heartbeat.dart';
import 'connect_history.dart';
import 'connect_requests.dart';
import 'connect_sync_math.dart';
import 'device_identity_service.dart';

/// Which way music flows on a Connect connection.
enum ConnectDirection {
  /// Both devices play the same song in sync; either can control.
  bothWays,

  /// Only the other device plays; this one is the remote.
  toThere,

  /// The other device's playback moves to this one; it becomes the remote.
  toHere,
}

/// Why the "sync settings / likes" toggles changed.
enum PrefsSyncOrigin { loaded, user, peer }

class ConnectDeviceTarget {
  const ConnectDeviceTarget({
    required this.device,
    this.peer,
    this.isConnected = false,
    this.meshHops = 0,
    this.isAway = false,
  });

  final TrustedDevice device;
  final ConnectPeer? peer;
  final bool isConnected;

  /// Number of relay hops when reached through the mesh (`0` = direct).
  final int meshHops;

  bool get isRelayed => isConnected && meshHops > 0;

  /// Was linked and has been gone too long to be a short drop. [peer] is kept
  /// for dialling, but an address once seen doesn't mean it is still there.
  final bool isAway;

  bool get isAvailable => isConnected || (peer != null && !isAway);
}

class _ConnectPeerSession {
  _ConnectPeerSession({
    required this.device,
    required this.peer,
    required this.socket,
  });

  final TrustedDevice device;
  ConnectPeer peer;
  final ConnectSessionChannel socket;
  StreamSubscription<dynamic>? subscription;
  Future<void> messageTail = Future<void>.value();
}

/// Which paired devices are linked, to tell the user once when one comes
/// online. A link that drops and returns within [_blip] is not news.
class ConnectPresence {
  static const _blip = Duration(seconds: 30);
  final Set<String> _online = {};
  final Map<String, DateTime> _leftAt = {};

  /// Takes the devices linked now; returns the ones that just came online.
  List<String> update(Set<String> linked, DateTime now) {
    for (final id in _online.difference(linked)) {
      _leftAt[id] = now;
    }
    final arrived = [
      for (final id in linked.difference(_online))
        if (_leftAt[id] == null || now.difference(_leftAt[id]!) > _blip) id,
    ];
    _online
      ..clear()
      ..addAll(linked);
    return arrived;
  }

  /// Devices away for so long that it is no short drop; each one once.
  List<String> gone(DateTime now) {
    final ids = [
      for (final MapEntry(:key, :value) in _leftAt.entries)
        if (!_online.contains(key) && now.difference(value) > _blip) key,
    ];
    ids.forEach(_leftAt.remove);
    return ids;
  }

  /// Linked, or away for too short to call it gone.
  bool isAround(String id) => _online.contains(id) || _leftAt.containsKey(id);

  bool get someoneLeft => _leftAt.keys.any((id) => !_online.contains(id));

  void clear() {
    _online.clear();
    _leftAt.clear();
  }
}

/// Persistent Connect listener, active controller target, and session router.
class ConnectRuntime extends ChangeNotifier {
  ConnectRuntime._() {
    pairing.onAuthenticatedMessage = _handleAuthenticatedMessage;
    pairing.onAuthenticatedSession = (deviceId) {
      _heartbeat.heard(deviceId);
      return _sendInitialAuthenticatedState(deviceId);
    };
    pairing.onHeard = _heardFrom;
    pairing.onAuthenticatedSessionClosed = _handleAuthenticatedSessionClosed;
    pairing.onTrustedDevicesChanged = () =>
        unawaited(notifyTrustedDevicesChanged());
    profiles.onLocalChanged = () {
      unawaited(_broadcastConnectSettings());
      group.update();
    };
  }

  static final ConnectRuntime instance = ConnectRuntime._();
  static const _enabledKey = 'connect_enabled_v1';
  static const _maxStartRetryAttempts = 6;
  static const _listenTogetherKey = 'connect_listen_together_v1';
  static const _shareFilesKey = 'connect_share_files_v1';
  static const _zeroLatencyKey = 'connect_zero_latency_v1';
  static const _meshEnabledKey = 'connect_mesh_enabled_v1';
  static const _settingsUpdatedAtKey = 'connect_settings_updated_at_v1';
  static const _syncPlaybackKey = 'connect_sync_playback_v1';
  static const _syncLikesKey = 'connect_sync_likes_on_v1';

  /// Protocol features this build understands; sent in every snapshot.
  static const features = [
    'clock',
    'lan_media',
    'online_link',
    'settings_sync',
    'position_sync',
    'direction_sync',
    'mesh',
    'profile',
    'room',
    'invite',
    'group',
    'typing',
    'seen',
    'alive',
  ];

  final DeviceIdentityService identity = DeviceIdentityService.instance;
  final ConnectPairingService pairing = ConnectPairingService.instance;
  final ConnectDiscoveryService discovery = ConnectDiscoveryService.instance;
  final ConnectMeshRouter _mesh = ConnectMeshRouter();
  final ConnectProfiles profiles = ConnectProfiles.instance;

  final Set<String> _photoRequested = {};

  final Map<String, _ConnectPeerSession> _peerSessions = {};
  final Map<String, Future<_ConnectPeerSession?>> _connectingPeers = {};
  final Map<String, int> _reconnectAttempts = {};
  final Map<String, DateTime> _retryAfter = {};
  final Map<String, ConnectPeer> _latestPeers = {};
  final Set<String> _trustedDeviceIds = {};
  final Set<String> _blockedControllers = {};
  final Set<String> _legacyControllers = {};
  final Map<String, ConnectDirection> _syncedDirections = {};
  final Map<String, String> _syncedHostByPeer = {};
  final Map<String, int> _directionUpdatedAtByPeer = {};
  final LinkedHashMap<String, ConnectTrackMedia> _trackMediaCache =
      LinkedHashMap<String, ConnectTrackMedia>();
  final Map<String, String> _sentMediaTrackByPeer = {};
  final Map<String, String> _requestedMedia = {};
  final Map<String, Future<void>> _mediaSends = {};
  String? _appliedRemoteMediaKey;
  Timer? _peerDiscoveryTimer;
  Timer? _meshGossipTimer;
  StreamSubscription<ConnectPeer>? _peerEventsSubscription;
  Timer? _startRetryTimer;
  Future<void>? _startInProgress;
  Future<List<ConnectPeer>>? _peerScan;
  bool _scanningForPeers = false;
  bool _userSelectedLocal = false;
  bool _enabledRequested = false;
  bool _startComplete = false;
  int _startRetryAttempts = 0;
  int _connectionEpoch = 0;

  /// Incremented whenever paired devices change (pair, unpair, auth) so UI
  /// screens reload their trusted-device list automatically.
  int trustedDevicesVersion = 0;

  final history = ConnectHistory();

  Set<String> get listeningPeerIds => {
    for (final target in availableTargets)
      if (target.isConnected &&
          directionFor(target.device.deviceId) == ConnectDirection.bothWays)
        target.device.deviceId,
  };

  TrustedDevice? activeDevice;
  ConnectSessionChannel? _targetSocket;
  List<ConnectDeviceTarget> _availableTargets = const [];
  ConnectPlaybackSnapshot? remoteSnapshot;
  String? lastError;
  bool isConnecting = false;
  bool isRemoteUpdate = false;
  int _outgoingSequence = 0;

  /// Saved default: when this device attaches to another one on its own
  /// (the other started playing), also play its audio here, in sync.
  bool listenTogether = false;

  /// Continuously sync exact millisecond playback progress over Wi-Fi.
  bool zeroLatencySync = false;

  /// Enable multi-hop mesh relay and peer gossip across 3+ paired devices.
  bool meshEnabled = false;

  /// Keep playback & audio settings the same on devices linked over Wi-Fi.
  bool syncPlaybackSettings = false;

  /// Keep liked songs the same on devices linked over Wi-Fi.
  bool syncLikes = false;

  void Function(PrefsSyncOrigin origin)? onPrefsSyncChanged;

  /// A paired device just came online (see [ConnectPresence]).
  void Function(ConnectDeviceTarget target)? onDeviceOnline;

  /// The user picked a sync mode on the other device; [direction] is this
  /// device's side of it, null when they ended the session.
  void Function(TrustedDevice device, ConnectDirection? direction)?
  onModeChangedByPeer;
  final ConnectPresence _presence = ConnectPresence();

  final ConnectHeartbeat _heartbeat = ConnectHeartbeat();
  Timer? _aliveTimer;
  int _aliveTurn = 0;

  /// Devices whose build says "I'm online" by itself. An older one may be
  /// quiet for minutes, so its silence means nothing.
  final Set<String> _alivePeers = {};
  Timer? _goneTimer;

  /// Devices whose build has chat and activity; an older one answers a
  /// message it doesn't know with an error.
  final Set<String> _roomPeers = {};

  final Set<String> _typingPeers = {};
  final Set<String> _seenPeers = {};

  /// Everyone in the group, and who is linked to whom.
  late final ConnectGroup group = ConnectGroup(
    send: (deviceId, message) => unawaited(
      _sendToDevice(deviceId, message).catchError(
        (Object error) => LoggerHelper.write('Connect group not sent', error),
      ),
    ),
    neighbours: () => [
      for (final target in _availableTargets)
        if (target.isConnected && !target.isRelayed)
          (
            id: target.device.deviceId,
            name: target.device.deviceName,
            platform: target.device.platform,
            internet: false,
          ),
    ],
    describe: () => {
      'name': identity.identity?.name ?? '',
      'platform': identity.identity?.platform ?? '',
      'profile': profiles.local?.toWire(),
    },
    onProfile: (deviceId, profile, via) =>
        unawaited(_keepGroupProfile(deviceId, profile, via)),
  );

  /// The picture of someone who isn't linked with this device: [via], who
  /// told us about them, has it or is getting it.
  Future<void> _keepGroupProfile(
    String deviceId,
    Object? profile,
    String via,
  ) async {
    // Linked ones send their own.
    if (_hasDirectConnection(deviceId)) return;
    if (!await profiles.ingestPeer(deviceId, profile)) return;
    if (!_photoRequested.add(deviceId)) return;
    for (final wait in const [0, 5, 20]) {
      await Future<void>.delayed(Duration(seconds: wait));
      final known = profiles.peer(deviceId);
      if (known == null || !known.hasPhoto || known.photoPath != null) break;
      await _sendToDevice(via, {'type': 'group_photo_request', 'id': deviceId});
    }
    _photoRequested.remove(deviceId);
  }

  Future<void> _answerGroupPhoto(String toId, Object? wantedId) async {
    // Only people the other side can see in the group anyway.
    if (wantedId is! String || group.member(wantedId) == null) return;
    final profile = profiles.peer(wantedId);
    final path = profile?.photoPath;
    if (path == null) return;
    await _sendToDevice(toId, {
      'type': 'group_photo',
      'id': wantedId,
      'hash': profile!.photoHash,
      'data': base64Encode(await File(path).readAsBytes()),
    });
  }

  /// Devices whose build asks its user when invited; an older one is
  /// connected right away.
  final Set<String> _invitePeers = {};

  /// Invites, and coming back to a session after a restart.
  late final ConnectRequests requests = ConnectRequests(
    send: _sendToDevice,
    join: (deviceId) => joinTogether(_reachableTarget(deviceId)),
    resume: _resumeSession,
    leave: (deviceId, held) async {
      _noteDirectionTime(deviceId, held);
      _blockedControllers.add(deviceId);
      await _sendSessionDirection(deviceId, null);
    },
    onChanged: notifyListeners,
  );

  ConnectDeviceTarget _reachableTarget(String deviceId) =>
      _availableTargets
          .where((t) => t.device.deviceId == deviceId && t.isAvailable)
          .firstOrNull ??
      (throw StateError('${_nameOf(deviceId)} is not reachable.'));

  /// So that what is sent next counts as newer than [message], also when the
  /// other device's clock runs ahead.
  void _noteDirectionTime(String deviceId, Map<String, dynamic>? message) {
    final sent = (message?['updatedAtMs'] as num?)?.toInt() ?? 0;
    final last = _directionUpdatedAtByPeer[deviceId] ?? 0;
    _directionUpdatedAtByPeer[deviceId] = math.max(sent, last);
  }

  /// Back into the session [held] describes, in the same mode. The other
  /// device is told, not asked.
  Future<void> _resumeSession(
    String deviceId,
    Map<String, dynamic> held,
  ) async {
    await _applySessionDirection(deviceId, held);
    final mode = _syncedDirections[deviceId];
    if (mode == null) throw StateError('Could not join the session again.');
    await _sendSessionDirection(
      deviceId,
      mode,
      hostDeviceId: _syncedHostByPeer[deviceId],
    );
  }

  /// Asks the user of [target] to listen together; it starts once they
  /// accept (see [ConnectRequests.onAnswer]).
  Future<void> invite(ConnectDeviceTarget target) async {
    final id = target.device.deviceId;
    await _ensurePeerConnection(target);
    // Just linked: what it can do arrives a moment later.
    for (
      var i = 0;
      i < 20 && !_invitePeers.contains(id) && !_roomPeers.contains(id);
      i++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (_invitePeers.contains(id)) return requests.invite(id);
    await joinTogether(target);
    requests.onAnswer?.call(id, ConnectInviteAnswer.accepted);
  }

  /// [target] and this device play in sync, with any others that already do.
  Future<void> joinTogether(ConnectDeviceTarget target) {
    final leader = activeDevice?.deviceId;
    // Following another device: all join a group led from here.
    return leader != null && leader != target.device.deviceId
        ? addToZone(target)
        : connect(target, ConnectDirection.bothWays);
  }

  @override
  void notifyListeners() {
    requests.remember({..._syncedDirections.keys, ?activeDevice?.deviceId});
    super.notifyListeners();
  }

  /// Chat, and who paused, skipped, liked... on the connected devices.
  late final ConnectRoom room = ConnectRoom(
    send: (deviceId, message) => unawaited(
      _sendToDevice(deviceId, message).catchError(
        (Object error) =>
            LoggerHelper.write('Connect room message not sent', error),
      ),
    ),
    leaderId: () => activeDevice?.deviceId,
    followers: () => {
      for (final id in {..._syncedDirections.keys, ..._legacyControllers})
        if (_isReachable(id)) id,
    },
    linked: () => {
      for (final id in _roomPeers)
        if (_isReachable(id)) id,
    },
    typingPeers: () => {
      for (final id in _typingPeers)
        if (_isReachable(id)) id,
    },
    seenPeers: () => {
      for (final id in _seenPeers)
        if (_isReachable(id)) id,
    },
    nameOf: (deviceId, fallback) {
      final profile = profiles.peer(deviceId)?.name.trim() ?? '';
      if (profile.isNotEmpty) return profile;
      for (final target in _availableTargets) {
        if (target.device.deviceId == deviceId) return target.device.deviceName;
      }
      return fallback;
    },
    localName: () {
      final profile = profiles.local?.name.trim() ?? '';
      return profile.isNotEmpty ? profile : identity.identity?.name ?? '';
    },
  );

  /// [linkedNow]: the device sends this right after linking, so it gets the
  /// chat messages it missed.
  Future<void> _notePeerFeatures(
    String deviceId,
    Object? features, {
    bool linkedNow = false,
  }) async {
    if (features is! List) return;
    if (features.contains('invite')) _invitePeers.add(deviceId);
    if (features.contains('typing')) _typingPeers.add(deviceId);
    if (features.contains('seen')) _seenPeers.add(deviceId);
    if (features.contains('alive')) _alivePeers.add(deviceId);
    if (linkedNow && features.contains('group')) group.peerJoined(deviceId);
    if (!features.contains('room')) return;
    if (_roomPeers.add(deviceId) || linkedNow) await room.resendTo(deviceId);
  }

  /// Another device's playback is moving here: going back to local must keep
  /// the song on screen, not bring this device's old one back for a moment.
  bool isTakingOver = false;

  /// A paired device is linked over Wi-Fi and ready for settings and likes.
  void Function(String deviceId)? onLanPeerReady;
  void Function(String deviceId, Map<String, dynamic> message)? onPrefsMessage;

  /// Last-write-wins timestamp (epoch ms) for synced Connect settings.
  int _settingsUpdatedAtMs = 0;

  /// The direction chosen for the current connection; null = the default.
  bool? _sessionPlayAlong;

  /// While controlling another device, also play its audio here, in sync.
  bool get playAlong => _sessionPlayAlong ?? listenTogether;

  /// The current connection's direction, for the UI. Null when local.
  ConnectDirection? get direction => activeDevice == null
      ? null
      : playAlong
      ? ConnectDirection.bothWays
      : ConnectDirection.toThere;

  /// Inverts a direction from the sender's point of view to the receiver's.
  static ConnectDirection invertDirection(ConnectDirection value) =>
      switch (value) {
        ConnectDirection.toThere => ConnectDirection.toHere,
        ConnectDirection.toHere => ConnectDirection.toThere,
        ConnectDirection.bothWays => ConnectDirection.bothWays,
      };

  /// Synced direction with [deviceId] from this device's point of view.
  ConnectDirection? directionFor(String deviceId) {
    final synced = _syncedDirections[deviceId];
    if (synced != null) return synced;
    if (activeDevice?.deviceId == deviceId) return direction;
    return null;
  }

  /// True when this device is acting as the playback host for [deviceId].
  bool isHostFor(String deviceId) {
    final localId = identity.identity?.deviceId;
    if (localId != null && _syncedHostByPeer[deviceId] == localId) return true;
    return activeDevice == null &&
        _syncedDirections[deviceId] == ConnectDirection.toHere;
  }

  /// Hop count to [deviceId]: `0` if direct, `1..maxHops` if via mesh, `null`
  /// if not currently reachable.
  int? meshHopsFor(String deviceId) {
    final direct = _directPeerIds();
    if (direct.contains(deviceId)) return 0;
    if (!meshEnabled) return null;
    return _mesh.hopsFor(deviceId, directPeerIds: direct);
  }

  /// Direct peers that are really there: linked, and not gone silent.
  Set<String> _directPeerIds() =>
      _openPeerIds()..removeWhere(_heartbeat.isSilent);

  /// Direct peer IDs with an open authenticated socket (deduplicated).
  Set<String> _openPeerIds() {
    final ids = <String>{...pairing.authenticatedDeviceIds};
    for (final entry in _peerSessions.entries) {
      if (entry.value.socket.isOpen) ids.add(entry.key);
    }
    return ids;
  }

  bool _hasDirectConnection(String deviceId) =>
      !_heartbeat.isSilent(deviceId) &&
      (_peerSessions[deviceId]?.socket.isOpen == true ||
          pairing.hasAuthenticatedDevice(deviceId));

  bool _isReachable(String deviceId) =>
      _hasDirectConnection(deviceId) ||
      (meshEnabled &&
          _mesh.nextHopFor(deviceId, directPeerIds: _directPeerIds()) != null);

  /// Count of currently reachable peers (direct + relayed via mesh).
  int get reachablePeerCount {
    final direct = _directPeerIds();
    if (!meshEnabled) return direct.length;
    return {
      ...direct,
      ..._mesh.activeRoutes(directPeerIds: direct).keys,
    }.length;
  }

  /// Count of peers reachable only through a mesh relay hop.
  int get relayedPeerCount {
    if (!meshEnabled) return 0;
    return _mesh.activeRoutes(directPeerIds: _directPeerIds()).length;
  }

  /// True when this device is controlling, hosting, or listening with a peer.
  bool get hasActiveSession =>
      isControllingRemote || _syncedDirections.isNotEmpty;

  /// The same with a device that is really there. A session is kept while its
  /// device is offline, so it can link again, but nothing is in use then: the
  /// buttons must not look active. A short drop doesn't count, or they blink.
  bool get hasLiveSession =>
      {..._syncedDirections.keys, ?activeDevice?.deviceId}.any(
        (id) =>
            !requests.isRejoining(id) &&
            (_isReachable(id) || _presence.isAround(id)),
      );

  /// True when at least one peer is currently listening or controlling us.
  bool get _hasActiveListeners =>
      _syncedDirections.values.any(
        (d) => d == ConnectDirection.toHere || d == ConnectDirection.bothWays,
      ) ||
      _legacyControllers.isNotEmpty;

  /// Lamport-style hybrid logical timestamp: never goes backward even when
  /// another device's wall clock is ahead of ours.
  static int nextLogicalTimestamp(int lastTs, {int? nowMs}) {
    final now = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return now > lastTs ? now : lastTs + 1;
  }

  /// Deterministic last-write-wins check resistant to skewed wall clocks.
  static bool shouldAcceptLww({
    required int incomingTs,
    required int lastTs,
    required String sourceDeviceId,
    required String localDeviceId,
  }) {
    if (incomingTs <= 0 && lastTs > 0) return false;
    if (incomingTs > lastTs) return true;
    if (incomingTs < lastTs) return false;
    return sourceDeviceId.compareTo(localDeviceId) < 0;
  }

  String? _pendingHandoffFrom;
  Completer<void>? _handoffWaiter;
  String? _pendingHandoffPushTo;
  Completer<void>? _handoffPushWaiter;

  /// Builds this device's state with every queued song shareable, for a
  /// handoff to another device ("Play here" there).
  Map<String, Object?>? Function()? localHandoffBuilder;

  /// Takes over another device's playback (its queue, song and position).
  Future<void> Function(Map<String, dynamic> handoff)? onHandoff;

  /// Ends [pausedHere] and plays along with the others again.
  Future<void> Function()? onPlayHere;
  void Function(bool paused)? onPausedHereChanged;

  /// Let paired devices stream this device's local files over Wi-Fi.
  bool get shareLocalFiles => ConnectMediaShare.instance.enabled;

  /// Estimated (peer clock - local clock) for [activeDevice], in ms.
  final ConnectClock _clock = ConnectClock();
  Timer? _clockTimer;
  bool _clockTimerFast = false;
  bool _settingsLoaded = false;

  /// Whether at least one peer is reachable (direct socket or mesh route).
  bool get hasConnectedPeers =>
      _directPeerIds().isNotEmpty ||
      (meshEnabled &&
          _mesh.activeRoutes(directPeerIds: _directPeerIds()).isNotEmpty);

  /// The active device's wall clock now (epoch ms), as best we can tell.
  int get peerNowMs => DateTime.now().millisecondsSinceEpoch + _clock.offsetMs;

  /// How old a message stamped [sentAtMs] by the other device is. Slightly
  /// negative when the clock estimate is a few ms off; dropping those would
  /// bias every reading late. Null until the clocks have been compared.
  int? peerElapsedMs(int? sentAtMs) {
    if (sentAtMs == null || !_clock.isReady) return null;
    final elapsed = peerNowMs - sentAtMs;
    return elapsed > -1000 && elapsed < 10000 ? elapsed : null;
  }

  bool get isClockReady => _clock.isReady;

  /// The URL a paired device can stream [path] from (local file, cached online
  /// file, or registered online stream proxy), when sharing is on.
  String? lanUrlFor(String path) =>
      ConnectMediaShare.instance.urlForSongPath(path);

  /// Registers a resolved song source so paired devices without the file or
  /// online resolver can stream it directly over the LAN.
  String? registerResolvedMedia({
    required String songPath,
    required String resolvedPath,
    required bool streamed,
    String? userAgent,
    Map<String, String> headers = const {},
    String? name,
  }) => ConnectMediaShare.instance.registerResolved(
    songPath: songPath,
    resolvedPath: resolvedPath,
    streamed: streamed,
    userAgent: userAgent,
    headers: headers,
    name: name,
  );

  Future<void> Function(String sourceDeviceId, Map<String, dynamic> message)?
  onRemoteCommand;
  Future<void> Function(bool isRemoteTarget)? onTargetChanged;
  void Function(ConnectPlaybackSnapshot? snapshot)? onRemoteSnapshot;
  Map<String, Object?>? Function()? localSnapshotBuilder;
  Future<Map<String, Object?>?> Function(String trackKey)?
  localTrackMediaBuilder;
  bool Function()? localPlaybackIsPlaying;
  void Function(ConnectTrackMedia media)? onRemoteTrackMedia;
  void Function(bool enabled)? onListenTogetherChanged;
  void Function(bool enabled)? onZeroLatencyChanged;
  void Function(String trackKey, int positionMs, bool isPlaying, int? sentAtMs)?
  onRemotePositionSync;

  bool get isEnabled => pairing.isRunning;
  bool get isEnabledRequested => _enabledRequested;
  bool get isControllingRemote => activeDevice != null;

  /// Commands to the device being followed or controlled can arrive.
  bool get isActiveReachable =>
      (activeDevice != null && _isReachable(activeDevice!.deviceId));
  String? get activeDeviceId => activeDevice?.deviceId;
  String get activeDeviceName {
    final device = activeDevice;
    if (device == null) return 'This Device';
    return connectLooperName(profiles.peer(device.deviceId)?.name) ??
        connectLooperName(device.deviceName) ??
        device.deviceName;
  }

  List<ConnectDeviceTarget> get availableTargets => _availableTargets;

  void attachPlayback({
    required Future<void> Function(
      String sourceDeviceId,
      Map<String, dynamic> message,
    )
    onCommand,
    required Future<void> Function(bool isRemoteTarget) onTargetChanged,
    required void Function(ConnectPlaybackSnapshot? snapshot) onSnapshot,
    required Map<String, Object?>? Function() snapshotBuilder,
    required Future<Map<String, Object?>?> Function(String trackKey)
    trackMediaBuilder,
    required bool Function() isLocalPlaying,
    required void Function(ConnectTrackMedia media) onTrackMedia,
  }) {
    onRemoteCommand = onCommand;
    this.onTargetChanged = onTargetChanged;
    onRemoteSnapshot = onSnapshot;
    localSnapshotBuilder = snapshotBuilder;
    localTrackMediaBuilder = trackMediaBuilder;
    localPlaybackIsPlaying = isLocalPlaying;
    onRemoteTrackMedia = onTrackMedia;
    unawaited(
      Future<void>.microtask(
        _resendInitialStateToAuthenticatedPeers,
      ).catchError((Object error, StackTrace stack) {
        LoggerHelper.write(
          'Connect could not send its current state to existing peers.',
          error,
          stack,
        );
      }),
    );
  }

  void detachPlayback() {
    onRemoteCommand = null;
    onTargetChanged = null;
    onRemoteSnapshot = null;
    localSnapshotBuilder = null;
    localTrackMediaBuilder = null;
    localPlaybackIsPlaying = null;
    onRemoteTrackMedia = null;
    onListenTogetherChanged = null;
    onZeroLatencyChanged = null;
    onRemotePositionSync = null;
    localHandoffBuilder = null;
    onHandoff = null;
    onPlayHere = null;
    onPausedHereChanged = null;
    localTrackFinder = null;
  }

  void _startHeartbeat() {
    _aliveTimer?.cancel();
    _aliveTimer = Timer.periodic(ConnectHeartbeat.tick, (_) => heartbeat());
  }

  /// Looper is on screen again: say so now, not at the next turn.
  void cameToFront() {
    if (isEnabled) _sayAlive(_openPeerIds());
  }

  void _sayAlive(Iterable<String> ids) {
    for (final id in ids) {
      if (!_alivePeers.contains(id)) continue;
      unawaited(
        _sendToDirectPeer(id, const {
          'type': 'alive',
        }).catchError((Object _) {}),
      );
    }
  }

  /// Says "I'm online" every other turn, and marks who didn't as offline.
  @visibleForTesting
  void heartbeat() {
    final linked = _openPeerIds().where(_alivePeers.contains).toList();
    final lost = _heartbeat.check(linked);
    // A silent one is called every turn, so it is back sooner.
    final all = _aliveTurn++ % 2 == 0;
    _sayAlive(all ? linked : linked.where(_heartbeat.isSilent));
    _noteSeen();
    for (final id in lost) {
      LoggerHelper.record('Connect: no sign of life, marked offline');
      // A new link is made in a second, so drop the dead one.
      pairing.dropDevice(id);
      final session = _peerSessions[id];
      if (session != null) {
        unawaited(_peerDisconnected(session));
        unawaited(
          session.socket
              .close(WebSocketStatus.goingAway, 'No sign of life')
              .catchError((Object _) {}),
        );
      }
      _handleAuthenticatedSessionClosed(id);
    }
  }

  DateTime _seenSavedAt = DateTime(0);

  /// "Last seen" is when a device was last linked, not when it was paired.
  /// Saved once a minute: the app can be killed without a goodbye.
  void _noteSeen() {
    final now = DateTime.now();
    if (now.difference(_seenSavedAt) < const Duration(minutes: 1)) return;
    final here = _openPeerIds()..removeWhere(_heartbeat.isSilent);
    if (here.isEmpty) return;
    _seenSavedAt = now;
    for (final target in availableTargets) {
      if (here.contains(target.device.deviceId)) target.device.lastSeenAt = now;
    }
    unawaited(pairing.markSeen(here.toSet(), now));
  }

  void _heardFrom(String deviceId) {
    if (_heartbeat.heard(deviceId)) unawaited(_cameBack(deviceId));
  }

  /// Silent, and now there again over the same link: it missed what was sent
  /// meanwhile, and so did we.
  Future<void> _cameBack(String deviceId) async {
    LoggerHelper.record('Connect: online again');
    final session = _peerSessions[deviceId];
    if (session != null && session.socket.isOpen) {
      final localId = (await identity.load()).deviceId;
      if (activeDevice?.deviceId == deviceId) lastError = null;
      _sendInitialStateToSession(session, localId, forceMedia: false);
      session.socket.add(
        jsonEncode({'type': 'request_snapshot', 'originDeviceId': localId}),
      );
    }
    await refreshAvailableTargets();
  }

  final Set<String> _reaching = {};
  final Set<String> _unreached = {};

  /// Devices the chat calls disconnected, until they are linked or announce
  /// themselves again.
  final Set<String> _away = {};

  /// The user's "Reconnect" is running for this device.
  bool isReaching(String deviceId) => _reaching.contains(deviceId);

  /// The last "Reconnect" didn't get through, and nothing has since.
  bool isUnreached(String deviceId) =>
      _unreached.contains(deviceId) && !_isReachable(deviceId);

  /// Looks for a paired device now, on this network, without the growing
  /// waits between automatic tries. It only links:
  /// nothing starts to play.
  Future<bool> reachDevice(TrustedDevice device) async {
    final id = device.deviceId;
    if (_isReachable(id)) return true;
    if (!_reaching.add(id)) return false;
    _unreached.remove(id);
    _retryAfter.remove(id);
    notifyListeners();
    final ok = await _reachNearby(device);
    _reaching.remove(id);
    if (!ok) _unreached.add(id);
    LoggerHelper.record('Connect: reconnect ${ok ? 'worked' : 'failed'}');
    notifyListeners();
    await refreshAvailableTargets();
    return ok;
  }

  Future<bool> _reachNearby(TrustedDevice device) async {
    final id = device.deviceId;
    try {
      final peers = await _scanPeers(
        const Duration(seconds: 4),
      ).timeout(const Duration(seconds: 8));
      await _ensurePeerConnection(
        ConnectDeviceTarget(
          device: device,
          // Not every router passes the search on: also where it was last.
          peer:
              peers.where((p) => p.deviceId == id).firstOrNull ??
              _latestPeers[id],
        ),
      ).timeout(const Duration(seconds: 12));
    } catch (error) {
      LoggerHelper.record('Connect: not on this network ($error)');
    }
    return _isReachable(id);
  }

  /// The link behind the pairing QR; works for devices on the same Wi-Fi.
  Future<String> qrLink() async => ConnectInvite.fromPayload(
    await pairing.pairingQrPayload(),
  ).toUri().toString();

  Future<void> _loadSettings() async {
    if (_settingsLoaded) return;
    _settingsLoaded = true;
    listenTogether = await LocalJsonStore.read(_listenTogetherKey) == true;
    ConnectMediaShare.instance.enabled =
        await LocalJsonStore.read(_shareFilesKey) != false;
    zeroLatencySync = await LocalJsonStore.read(_zeroLatencyKey) == true;
    meshEnabled = await LocalJsonStore.read(_meshEnabledKey) == true;
    final storedUpdatedAt = await LocalJsonStore.read(_settingsUpdatedAtKey);
    if (storedUpdatedAt is num) {
      _settingsUpdatedAtMs = storedUpdatedAt.toInt();
    }
    syncPlaybackSettings = await LocalJsonStore.read(_syncPlaybackKey) == true;
    syncLikes = await LocalJsonStore.read(_syncLikesKey) == true;
    onPrefsSyncChanged?.call(PrefsSyncOrigin.loaded);
  }

  Future<void> setListenTogether(bool value) async {
    await _loadSettings();
    if (listenTogether == value) return;
    final before = playAlong;
    listenTogether = value;
    _settingsUpdatedAtMs = nextLogicalTimestamp(_settingsUpdatedAtMs);
    await LocalJsonStore.write(_listenTogetherKey, value);
    await LocalJsonStore.write(_settingsUpdatedAtKey, _settingsUpdatedAtMs);
    _updateClockSync();
    notifyListeners();
    if (playAlong != before) onListenTogetherChanged?.call(playAlong);
    unawaited(_broadcastConnectSettings());
  }

  Future<void> setPrefsSync({bool? playbackSettings, bool? likes}) async {
    await _loadSettings();
    syncPlaybackSettings = playbackSettings ?? syncPlaybackSettings;
    syncLikes = likes ?? syncLikes;
    _settingsUpdatedAtMs = nextLogicalTimestamp(_settingsUpdatedAtMs);
    await LocalJsonStore.write(_syncPlaybackKey, syncPlaybackSettings);
    await LocalJsonStore.write(_syncLikesKey, syncLikes);
    await LocalJsonStore.write(_settingsUpdatedAtKey, _settingsUpdatedAtMs);
    notifyListeners();
    // The toggle goes first, so the others are ready for the values.
    await _broadcastConnectSettings();
    onPrefsSyncChanged?.call(PrefsSyncOrigin.user);
  }

  /// Linked directly, not through the mesh.
  bool _isLanPeer(String deviceId) {
    final socket = _peerSessions[deviceId]?.socket;
    return (socket != null && socket.isOpen) ||
        pairing.hasAuthenticatedDevice(deviceId);
  }

  Future<void> sendToLanPeers(
    Map<String, Object?> message, {
    String? only,
    String? except,
  }) async {
    if (!isEnabled) return;
    for (final deviceId in _directPeerIds()) {
      if (deviceId == except || (only != null && deviceId != only)) continue;
      if (_isLanPeer(deviceId)) await _sendToDevice(deviceId, message);
    }
  }

  Future<void> setZeroLatencySync(bool value) async {
    await _loadSettings();
    if (zeroLatencySync == value) return;
    zeroLatencySync = value;
    _settingsUpdatedAtMs = nextLogicalTimestamp(_settingsUpdatedAtMs);
    await LocalJsonStore.write(_zeroLatencyKey, value);
    await LocalJsonStore.write(_settingsUpdatedAtKey, _settingsUpdatedAtMs);
    _updateClockSync();
    notifyListeners();
    onZeroLatencyChanged?.call(value);
    unawaited(_broadcastConnectSettings());
  }

  Future<void> setMeshEnabled(bool value) async {
    await _loadSettings();
    if (meshEnabled == value) return;
    meshEnabled = value;
    _settingsUpdatedAtMs = nextLogicalTimestamp(_settingsUpdatedAtMs);
    await LocalJsonStore.write(_meshEnabledKey, value);
    await LocalJsonStore.write(_settingsUpdatedAtKey, _settingsUpdatedAtMs);
    if (value) {
      _startMeshGossip();
      unawaited(_broadcastMeshPeers());
    } else {
      _stopMeshGossip();
      _mesh.clear();
    }
    notifyListeners();
    unawaited(refreshAvailableTargets());
    unawaited(_broadcastConnectSettings());
  }

  Map<String, Object?> _buildConnectSettingsMessage() => {
    'type': 'connect_settings',
    'features': features,
    if (identity.identity != null)
      'deviceName':
          connectLooperName(profiles.local?.name) ?? identity.identity!.name,
    if (profiles.local != null) 'profile': profiles.local!.toWire(),
    'listenTogether': listenTogether,
    'shareLocalFiles': ConnectMediaShare.instance.enabled,
    'zeroLatencySync': zeroLatencySync,
    'meshEnabled': meshEnabled,
    'syncPlaybackSettings': syncPlaybackSettings,
    'syncLikes': syncLikes,
    'settingsUpdatedAtMs': _settingsUpdatedAtMs,
  };

  Future<void> _broadcastConnectSettings({String? exceptDeviceId}) async {
    if (!isEnabled || !hasConnectedPeers) return;
    await _broadcastMessage(
      _buildConnectSettingsMessage(),
      exceptDeviceId: exceptDeviceId,
    );
  }

  Future<void> _applyRemoteConnectSettings(
    String sourceDeviceId,
    Map<String, dynamic> message,
  ) async {
    await _loadSettings();
    final localId = (await identity.load()).deviceId;
    final incomingTs = (message['settingsUpdatedAtMs'] as num?)?.toInt() ?? 0;
    // Hybrid logical LWW: immune to skewed device wall clocks.
    if (!shouldAcceptLww(
      incomingTs: incomingTs,
      lastTs: _settingsUpdatedAtMs,
      sourceDeviceId: sourceDeviceId,
      localDeviceId: localId,
    )) {
      return;
    }

    var changed = false;
    var shareChanged = false;
    var meshChanged = false;
    final playAlongBefore = playAlong;
    var zeroLatencyChanged = false;

    final incomingListen = message['listenTogether'];
    if (incomingListen is bool && incomingListen != listenTogether) {
      listenTogether = incomingListen;
      await LocalJsonStore.write(_listenTogetherKey, incomingListen);
      changed = true;
    }

    final incomingShare = message['shareLocalFiles'];
    if (incomingShare is bool &&
        incomingShare != ConnectMediaShare.instance.enabled) {
      ConnectMediaShare.instance.enabled = incomingShare;
      if (!incomingShare) ConnectMediaShare.instance.clear();
      await LocalJsonStore.write(_shareFilesKey, incomingShare);
      changed = true;
      shareChanged = true;
    }

    final incomingZero = message['zeroLatencySync'];
    if (incomingZero is bool && incomingZero != zeroLatencySync) {
      zeroLatencySync = incomingZero;
      await LocalJsonStore.write(_zeroLatencyKey, incomingZero);
      changed = true;
      zeroLatencyChanged = true;
    }

    final incomingMesh = message['meshEnabled'];
    if (incomingMesh is bool && incomingMesh != meshEnabled) {
      meshEnabled = incomingMesh;
      await LocalJsonStore.write(_meshEnabledKey, incomingMesh);
      changed = true;
      meshChanged = true;
    }

    var prefsSyncChanged = false;
    final incomingSyncPlayback = message['syncPlaybackSettings'];
    if (incomingSyncPlayback is bool &&
        incomingSyncPlayback != syncPlaybackSettings) {
      syncPlaybackSettings = incomingSyncPlayback;
      await LocalJsonStore.write(_syncPlaybackKey, incomingSyncPlayback);
      changed = prefsSyncChanged = true;
    }
    final incomingSyncLikes = message['syncLikes'];
    if (incomingSyncLikes is bool && incomingSyncLikes != syncLikes) {
      syncLikes = incomingSyncLikes;
      await LocalJsonStore.write(_syncLikesKey, incomingSyncLikes);
      changed = prefsSyncChanged = true;
    }

    if (incomingTs > _settingsUpdatedAtMs) {
      _settingsUpdatedAtMs = incomingTs;
      await LocalJsonStore.write(_settingsUpdatedAtKey, _settingsUpdatedAtMs);
    }

    if (!changed) return;
    if (prefsSyncChanged) onPrefsSyncChanged?.call(PrefsSyncOrigin.peer);
    if (meshChanged) {
      if (meshEnabled) {
        _startMeshGossip();
        unawaited(_broadcastMeshPeers());
      } else {
        _stopMeshGossip();
        _mesh.clear();
      }
      unawaited(refreshAvailableTargets());
    }
    _updateClockSync();
    notifyListeners();
    if (playAlong != playAlongBefore) {
      onListenTogetherChanged?.call(playAlong);
    }
    if (zeroLatencyChanged) {
      onZeroLatencyChanged?.call(zeroLatencySync);
    }
    if (shareChanged) {
      final snapshot = localSnapshotBuilder?.call();
      if (snapshot != null) unawaited(broadcastPlaybackSnapshot(snapshot));
    }
  }

  Future<void> _sendSessionDirection(
    String deviceId,
    ConnectDirection? localDirection, {
    String? hostDeviceId,
    int? updatedAtMs,
  }) async {
    final ts =
        updatedAtMs ??
        nextLogicalTimestamp(_directionUpdatedAtByPeer[deviceId] ?? 0);
    _directionUpdatedAtByPeer[deviceId] = ts;
    if (localDirection == null) {
      _syncedDirections.remove(deviceId);
      _syncedHostByPeer.remove(deviceId);
    } else {
      _syncedDirections[deviceId] = localDirection;
      if (hostDeviceId != null) {
        _syncedHostByPeer[deviceId] = hostDeviceId;
      }
      _legacyControllers.remove(deviceId);
    }
    await _sendToDevice(deviceId, {
      'type': 'session_direction',
      'direction': localDirection?.name ?? 'none',
      'hostDeviceId': hostDeviceId,
      'updatedAtMs': ts,
    });
  }

  Future<void> _applySessionDirection(
    String sourceDeviceId,
    Map<String, dynamic> message,
  ) async {
    final localId = (await identity.load()).deviceId;
    final incomingTs = (message['updatedAtMs'] as num?)?.toInt() ?? 0;
    final lastTs = _directionUpdatedAtByPeer[sourceDeviceId] ?? 0;
    if (!shouldAcceptLww(
      incomingTs: incomingTs,
      lastTs: lastTs,
      sourceDeviceId: sourceDeviceId,
      localDeviceId: localId,
    )) {
      // It still thinks we play along: we went on alone while it was away
      // ([continueHere]), so tell it now.
      if (message['replay'] == true &&
          !_syncedDirections.containsKey(sourceDeviceId)) {
        unawaited(_sendSessionDirection(sourceDeviceId, null));
      }
      return;
    }
    final nextTs = incomingTs > lastTs
        ? incomingTs
        : nextLogicalTimestamp(lastTs);

    final rawDir = message['direction'];
    // Sent again after a reconnect: nobody changed anything just now.
    final byUser = message['replay'] != true;
    _logMode(
      '${byUser ? 'picked there' : 'repeated after a reconnect'}: '
      '${rawDir ?? 'none'}',
      _nameOf(sourceDeviceId),
    );
    if (rawDir == 'none' || rawDir == null) {
      final hadSession =
          _syncedDirections.containsKey(sourceDeviceId) ||
          activeDevice?.deviceId == sourceDeviceId;
      _directionUpdatedAtByPeer[sourceDeviceId] = nextTs;
      _syncedDirections.remove(sourceDeviceId);
      _syncedHostByPeer.remove(sourceDeviceId);
      _legacyControllers.remove(sourceDeviceId);
      if (activeDevice?.deviceId == sourceDeviceId) {
        await selectLocal(notifyPeers: false);
      } else {
        notifyListeners();
      }
      if (byUser && hadSession) {
        final device = await _findTrustedDevice(sourceDeviceId);
        if (device != null) {
          onModeChangedByPeer?.call(device, null);
          room.deviceEvent(
            ConnectActivityKind.modeChanged,
            device.deviceId,
            device.deviceName,
          );
        }
      }
      return;
    }

    final senderDirection = switch (rawDir) {
      'toThere' => ConnectDirection.toThere,
      'toHere' => ConnectDirection.toHere,
      'bothWays' => ConnectDirection.bothWays,
      _ => null,
    };
    if (senderDirection == null) return;

    final localDirection = invertDirection(senderDirection);
    final rawHost = message['hostDeviceId'];
    final hostId = rawHost is String && rawHost.isNotEmpty
        ? rawHost
        : (localDirection == ConnectDirection.toThere
              ? sourceDeviceId
              : localId);

    // Save previous state so a failed selectTarget rolls back cleanly.
    final prevDir = _syncedDirections[sourceDeviceId];
    final prevHost = _syncedHostByPeer[sourceDeviceId];
    final prevPlayAlong = _sessionPlayAlong;
    final prevUserSelectedLocal = _userSelectedLocal;

    _directionUpdatedAtByPeer[sourceDeviceId] = nextTs;
    _syncedDirections[sourceDeviceId] = localDirection;
    _syncedHostByPeer[sourceDeviceId] = hostId;
    _blockedControllers.remove(sourceDeviceId);
    _legacyControllers.remove(sourceDeviceId);

    final peerDevice =
        _peerSessions[sourceDeviceId]?.device ??
        await _findTrustedDevice(sourceDeviceId);
    final target = peerDevice == null
        ? null
        : ConnectDeviceTarget(
            device: peerDevice,
            peer:
                _peerSessions[sourceDeviceId]?.peer ??
                _latestPeers[sourceDeviceId],
            isConnected: _isReachable(sourceDeviceId),
            meshHops: meshHopsFor(sourceDeviceId) ?? 0,
          );

    try {
      switch (localDirection) {
        case ConnectDirection.toHere:
          // We are the playback host; peer is remote-only.
          if (activeDevice?.deviceId == sourceDeviceId) {
            await selectLocal(notifyPeers: false);
          } else {
            _userSelectedLocal = true;
          }
          final snapshot = localSnapshotBuilder?.call();
          if (snapshot != null) {
            await _sendToDevice(sourceDeviceId, {
              ...snapshot,
              'type': 'state_snapshot',
            });
          }
        case ConnectDirection.toThere:
          // Peer is host; we are remote-only.
          _setSessionPlayAlong(false);
          if (target != null && activeDevice?.deviceId != sourceDeviceId) {
            _userSelectedLocal = false;
            await selectTarget(target, sendDirection: false);
          }
        case ConnectDirection.bothWays:
          if (hostId == localId) {
            // We stay the host and send our state so the peer plays along.
            if (activeDevice?.deviceId == sourceDeviceId) {
              await selectLocal(notifyPeers: false);
            } else {
              _userSelectedLocal = true;
            }
            final snapshot = localSnapshotBuilder?.call();
            if (snapshot != null) {
              await _sendToDevice(sourceDeviceId, {
                ...snapshot,
                'type': 'state_snapshot',
              });
            }
          } else if (target != null) {
            // Peer is host; we attach and play along in sync.
            _setSessionPlayAlong(true);
            if (activeDevice?.deviceId != sourceDeviceId) {
              _userSelectedLocal = false;
              await selectTarget(target, sendDirection: false);
            }
          }
      }
      if (byUser && peerDevice != null) {
        onModeChangedByPeer?.call(peerDevice, localDirection);
        room.deviceEvent(
          ConnectActivityKind.modeChanged,
          peerDevice.deviceId,
          peerDevice.deviceName,
        );
      }
    } catch (error, stack) {
      LoggerHelper.write(
        'Connect direction switch failed; rolling back',
        error,
        stack,
      );
      _directionUpdatedAtByPeer[sourceDeviceId] = lastTs;
      if (prevDir == null) {
        _syncedDirections.remove(sourceDeviceId);
      } else {
        _syncedDirections[sourceDeviceId] = prevDir;
      }
      if (prevHost == null) {
        _syncedHostByPeer.remove(sourceDeviceId);
      } else {
        _syncedHostByPeer[sourceDeviceId] = prevHost;
      }
      _userSelectedLocal = prevUserSelectedLocal;
      _setSessionPlayAlong(prevPlayAlong);
    }
    notifyListeners();
  }

  void _setSessionPlayAlong(bool? value) {
    final before = playAlong;
    _sessionPlayAlong = value;
    if (playAlong == before) return;
    _updateClockSync();
    notifyListeners();
    onListenTogetherChanged?.call(playAlong);
  }

  /// Connects to [target] in [direction] and syncs the direction with the
  /// connected device:
  /// - [ConnectDirection.bothWays]: both devices play, both control.
  /// - [ConnectDirection.toThere]: only [target] plays; this is the remote.
  /// - [ConnectDirection.toHere]: [target]'s playback moves here; it becomes
  ///   the remote.
  Future<void> connect(
    ConnectDeviceTarget target,
    ConnectDirection direction,
  ) async {
    final deviceId = target.device.deviceId;
    _logMode('picked here: ${direction.name}', target.device.deviceName);
    await identity.load(); // isHostFor compares with it.
    if (direction == ConnectDirection.toThere) {
      // This device stops leading, so nothing would drive the others.
      for (final id in zoneMembers.difference({deviceId})) {
        await removeFromZone(id);
      }
    }
    _blockedControllers.remove(deviceId);

    switch (direction) {
      case ConnectDirection.bothWays:
        final weAreHost =
            activeDevice == null &&
            (isHostFor(deviceId) ||
                zoneMembers.isNotEmpty ||
                localPlaybackIsPlaying?.call() == true);
        if (weAreHost) {
          await _hostTogether(target);
          await onPlayHere?.call();
          return;
        }
        // "Both" includes this phone, also after a pause meant only for it.
        pausedHere = false;
        _setSessionPlayAlong(true);
        await selectTarget(target, sendDirection: false);
        await _sendSessionDirection(
          deviceId,
          ConnectDirection.bothWays,
          hostDeviceId: deviceId,
        );
        notifyListeners();
      case ConnectDirection.toThere:
        final switchingHostToPeer =
            activeDevice == null &&
            (isHostFor(deviceId) || localPlaybackIsPlaying?.call() == true);
        if (switchingHostToPeer) {
          await _pushHandoffTo(target);
          return;
        }
        _setSessionPlayAlong(false);
        await selectTarget(target, sendDirection: false);
        await _sendSessionDirection(
          deviceId,
          ConnectDirection.toThere,
          hostDeviceId: deviceId,
        );
        notifyListeners();
      case ConnectDirection.toHere:
        await pullFrom(target);
    }
  }

  /// What changed the mode and what it was before, for the activity log.
  void _logMode(String cause, String device) => LoggerHelper.record(
    '[connect] $cause, device "$device" (was: '
    '${activeDevice == null ? 'playing here' : '${direction?.name} with "${activeDevice!.deviceName}"'}'
    ', zone of ${zoneMembers.length}, here playing: '
    '${localPlaybackIsPlaying?.call()})',
  );

  String _nameOf(String deviceId) =>
      _availableTargets
          .where((t) => t.device.deviceId == deviceId)
          .firstOrNull
          ?.device
          .deviceName ??
      deviceId;

  /// [target] plays along with this device, next to any others that do.
  Future<void> _hostTogether(ConnectDeviceTarget target) async {
    final deviceId = target.device.deviceId;
    final localId = (await identity.load()).deviceId;
    await _ensurePeerConnection(target);
    _blockedControllers.remove(deviceId);
    _userSelectedLocal = true;
    await _sendSessionDirection(
      deviceId,
      ConnectDirection.bothWays,
      hostDeviceId: localId,
    );
    final snapshot = localSnapshotBuilder?.call();
    if (snapshot != null) {
      await _sendToDevice(deviceId, {...snapshot, 'type': 'state_snapshot'});
    }
    notifyListeners();
  }

  /// The devices playing in sync with this one.
  Set<String> get zoneMembers => {
    for (final MapEntry(:key, :value) in _syncedDirections.entries)
      if (value == ConnectDirection.bothWays) key,
  };

  /// The [zoneMembers] that are linked right now.
  Set<String> get liveZone => zoneMembers.where(_isReachable).toSet();

  /// At least one device playing in sync with this one is linked right now.
  bool get hasLiveZone => zoneMembers.any(_isReachable);

  /// Paused from the notification: this phone is silent, the others play on.
  bool get pausedHere => _pausedHere;
  bool _pausedHere = false;
  set pausedHere(bool value) {
    if (_pausedHere == value) return;
    _pausedHere = value;
    onPausedHereChanged?.call(value);
    notifyListeners();
  }

  /// Adds [target] to the devices playing together. A device can follow only
  /// one other, so this one leads: playback it was following moves here
  /// first, and the device it came from plays along.
  Future<void> addToZone(ConnectDeviceTarget target) async {
    _logMode('added to the zone', target.device.deviceName);
    final leaderId = activeDevice?.deviceId;
    if (leaderId != null) {
      final leader = _availableTargets
          .where((t) => t.device.deviceId == leaderId)
          .firstOrNull;
      if (leader == null) {
        throw StateError('The device that is playing is not reachable.');
      }
      await pullFrom(leader);
      await _hostTogether(leader);
      if (leaderId == target.device.deviceId) return;
    }
    await _hostTogether(target);
  }

  Future<void> removeFromZone(String deviceId) async {
    _logMode('taken out of the zone', _nameOf(deviceId));
    if (activeDevice?.deviceId == deviceId) return selectLocal();
    await _sendSessionDirection(deviceId, null);
    await _sendControlMessageTo(deviceId, 'release_control');
    notifyListeners();
  }

  /// This device's own file of a song another device asks for.
  Future<ConnectTrackDescriptor?> Function(ConnectTrackDescriptor track)?
  localTrackFinder;
  final Map<String, Completer<ConnectTrackDescriptor?>> _trackQueries = {};
  int _trackQuerySeq = 0;

  /// The connected devices with their own file of [track], and where to
  /// stream it from. Older versions don't answer and are left out.
  Future<List<({TrustedDevice device, ConnectTrackDescriptor track})>>
  findOnDevices(ConnectTrackDescriptor track) async {
    final found = await Future.wait([
      for (final target in _availableTargets)
        if (target.isConnected)
          () async {
            final id = '${++_trackQuerySeq}';
            final key = '${target.device.deviceId}|$id';
            final answer = _trackQueries[key] = Completer();
            try {
              await _sendToDevice(target.device.deviceId, {
                'type': 'track_query',
                'id': id,
                'track': track.toJson(),
              });
              final theirs = await answer.future.timeout(
                const Duration(seconds: 4),
              );
              return theirs?.lanUrl == null
                  ? null
                  : (device: target.device, track: theirs!);
            } catch (_) {
              return null; // No answer: that device just isn't listed.
            } finally {
              _trackQueries.remove(key);
            }
          }(),
    ]);
    return found.nonNulls.toList();
  }

  Future<void> _answerTrackQuery(
    String deviceId,
    Map<String, dynamic> message,
  ) async {
    ConnectTrackDescriptor? own;
    try {
      own = await localTrackFinder?.call(
        ConnectTrackDescriptor.fromJson(message['track']),
      );
    } catch (error, stack) {
      LoggerHelper.write('Connect track query failed', error, stack);
    }
    await _sendToDevice(deviceId, {
      'type': 'track_offer',
      'id': message['id'],
      'track': own?.toJson(),
    });
  }

  /// Pushes this device's current playback to [target] and switches this
  /// device to be its silent remote ("Forward" while playing here).
  Future<void> _pushHandoffTo(ConnectDeviceTarget target) async {
    final deviceId = target.device.deviceId;
    final previousWaiter = _handoffPushWaiter;
    if (previousWaiter != null && !previousWaiter.isCompleted) {
      previousWaiter.complete();
    }
    isConnecting = true;
    lastError = null;
    notifyListeners();
    try {
      await _ensurePeerConnection(target);
      final state = localHandoffBuilder?.call() ?? localSnapshotBuilder?.call();
      if (state != null) {
        final waiter = Completer<void>();
        _handoffPushWaiter = waiter;
        _pendingHandoffPushTo = deviceId;
        await _sendToDevice(deviceId, {
          ...state,
          'type': 'handoff_push',
          'features': features,
        });
        // Wait briefly for the peer to finish applying the pushed queue so our
        // follow-up request_snapshot doesn't return the old song. Older peers
        // don't send handoff_push_ack, so fall back gracefully on timeout.
        await waiter.future.timeout(
          const Duration(seconds: 5),
          onTimeout: () {},
        );
      }
      _setSessionPlayAlong(false);
      _userSelectedLocal = false;
      await selectTarget(target, sendDirection: false);
      await _sendSessionDirection(
        deviceId,
        ConnectDirection.toThere,
        hostDeviceId: deviceId,
      );
      notifyListeners();
    } catch (error) {
      lastError =
          'Could not move playback to ${target.device.deviceName}: $error';
      rethrow;
    } finally {
      _pendingHandoffPushTo = null;
      _handoffPushWaiter = null;
      isConnecting = false;
      notifyListeners();
    }
  }

  /// "Play here": asks [target] for its playback, plays it on this device,
  /// and [target] switches to controlling this one.
  Future<void> pullFrom(ConnectDeviceTarget target) async {
    final deviceId = target.device.deviceId;
    final localId = (await identity.load()).deviceId;
    final previousWaiter = _handoffWaiter;
    if (previousWaiter != null && !previousWaiter.isCompleted) {
      previousWaiter.completeError(StateError('Replaced by a newer handoff.'));
    }
    isConnecting = true;
    lastError = null;
    notifyListeners();
    try {
      final previous = activeDevice?.deviceId;
      // Already controlling [target]: stay so until its playback arrives
      // (_takeOver), so the screen never shows anything else in between.
      if (previous != null && previous != deviceId) {
        await _sendSessionDirection(previous, null);
        await _sendControlMessageTo(previous, 'release_control');
        await selectLocal(notifyPeers: false);
      }
      _blockedControllers.remove(deviceId);
      await _ensurePeerConnection(target);
      final waiter = Completer<void>();
      _handoffWaiter = waiter;
      _pendingHandoffFrom = deviceId;
      await _sendToDevice(deviceId, {'type': 'handoff_request'});
      await waiter.future.timeout(
        const Duration(seconds: 12),
        onTimeout: () => throw StateError(
          '${target.device.deviceName} did not answer. It may need a newer '
          'Looper version for "Play here".',
        ),
      );
      await _sendSessionDirection(
        deviceId,
        ConnectDirection.toHere,
        hostDeviceId: localId,
      );
    } catch (error) {
      lastError = 'Could not move playback here: $error';
      rethrow;
    } finally {
      _pendingHandoffFrom = null;
      _handoffWaiter = null;
      isConnecting = false;
      notifyListeners();
    }
  }

  /// Dials [device], or lets it dial us when that is its part. Null when
  /// there is no link, or it came the other way round.
  Future<_ConnectPeerSession?> _linkOverLan(
    TrustedDevice device,
    ConnectPeer peer,
  ) async {
    final id = device.deviceId;
    final localId = (await identity.load()).deviceId;
    try {
      if (!_shouldInitiate(localId, id)) {
        final session = await _waitForPeerSession(
          id,
          timeout: const Duration(seconds: 2),
        );
        if (session != null) return session;
      }
      return await _connectTrustedPeer(device, peer, ignoreBackoff: true);
    } on TimeoutException catch (error) {
      // A computer's firewall drops us without a word. It may have linked to
      // us meanwhile; if not, say what to do instead of "TimeoutException".
      LoggerHelper.write('Connect: no answer from the device', error);
      if (_isReachable(id)) return null;
      throw StateError(
        '${device.deviceName} did not answer. If it is a computer, allow '
        'Looper through its firewall.',
      );
    }
  }

  /// Makes sure an authenticated route to [target] exists (direct socket, or
  /// via mesh relay when [meshEnabled]).
  Future<void> _ensurePeerConnection(ConnectDeviceTarget target) async {
    final deviceId = target.device.deviceId;
    if (_isReachable(deviceId)) return;
    final peer = target.peer;
    if (peer == null || peer.port == 0) {
      throw StateError('${target.device.deviceName} is not available nearby.');
    }
    final session = await _linkOverLan(target.device, peer);
    if ((session == null || !session.socket.isOpen) &&
        !_isReachable(deviceId)) {
      throw StateError('Could not reach ${target.device.deviceName}.');
    }
  }

  /// Plays another device's playback here, leaving remote control first so
  /// it isn't sent on to the device being controlled.
  Future<void> _takeOver(Map<String, dynamic> message) async {
    isTakingOver = true;
    try {
      if (activeDevice != null) await selectLocal(notifyPeers: false);
      await onHandoff?.call(message);
    } finally {
      isTakingOver = false;
    }
  }

  /// The followed device is unreachable: this one leaves it and goes on with
  /// [playback] (its last known queue), or with its own song without one.
  Future<void> continueHere(Map<String, dynamic>? playback) async {
    final id = activeDevice?.deviceId;
    if (id == null) return;
    _syncedDirections.remove(id);
    _syncedHostByPeer.remove(id);
    _blockedControllers.add(id);
    // Newer than what it repeats when it comes back, or it would pull this
    // device in again.
    _directionUpdatedAtByPeer[id] = nextLogicalTimestamp(
      _directionUpdatedAtByPeer[id] ?? 0,
    );
    if (playback == null) {
      await selectLocal(notifyPeers: false);
    } else {
      await _takeOver(playback);
    }
  }

  /// Handoff messages ("Play here" / "Forward"). Returns true when handled.
  Future<bool> _handleHandoffMessage(
    String deviceId,
    Map<String, dynamic> message,
  ) async {
    switch (message['type']) {
      case 'handoff_request':
        final state =
            localHandoffBuilder?.call() ?? localSnapshotBuilder?.call();
        await _sendToDevice(deviceId, {
          ...?state,
          'type': 'handoff',
          'features': features,
        });
        final device = await _findTrustedDevice(deviceId);
        if (device == null) return true;
        // Playback moved there: this device becomes its silent remote.
        _blockedControllers.remove(deviceId);
        _userSelectedLocal = false;
        _setSessionPlayAlong(false);
        _syncedDirections[deviceId] = ConnectDirection.toThere;
        _syncedHostByPeer[deviceId] = deviceId;
        unawaited(
          selectTarget(
            ConnectDeviceTarget(
              device: device,
              peer: _peerSessions[deviceId]?.peer ?? _latestPeers[deviceId],
              isConnected: true,
              meshHops: meshHopsFor(deviceId) ?? 0,
            ),
            sendDirection: false,
          ).catchError((Object error) {
            LoggerHelper.write('Connect handoff: could not attach', error);
          }),
        );
        return true;
      case 'handoff':
        if (deviceId != _pendingHandoffFrom) return true;
        try {
          await _takeOver(message);
          _handoffWaiter?.complete();
        } catch (error, stack) {
          _handoffWaiter?.completeError(error, stack);
        }
        return true;
      case 'handoff_push':
        // Would start playing before the user has said yes.
        if (requests.isWaiting(deviceId)) return true;
        final localId = (await identity.load()).deviceId;
        _blockedControllers.remove(deviceId);
        // Release any device we were remote-controlling (even a 3rd device C)
        // so onHandoff plays locally instead of routing the song to C.
        final previousTargetId = activeDevice?.deviceId;
        if (previousTargetId != null && previousTargetId != deviceId) {
          await _sendSessionDirection(previousTargetId, null);
          await _sendControlMessageTo(previousTargetId, 'release_control');
        }
        _userSelectedLocal = true;
        _syncedDirections[deviceId] = ConnectDirection.toHere;
        _syncedHostByPeer[deviceId] = localId;
        try {
          await _takeOver(message);
        } catch (error, stack) {
          LoggerHelper.write('Connect handoff push failed', error, stack);
        }
        await _sendToDevice(deviceId, {'type': 'handoff_push_ack'});
        notifyListeners();
        return true;
      case 'handoff_push_ack':
        if (deviceId == _pendingHandoffPushTo &&
            _handoffPushWaiter != null &&
            !_handoffPushWaiter!.isCompleted) {
          _handoffPushWaiter!.complete();
        }
        return true;
    }
    return false;
  }

  Future<void> setShareLocalFiles(bool value) async {
    await _loadSettings();
    if (ConnectMediaShare.instance.enabled == value) return;
    ConnectMediaShare.instance.enabled = value;
    if (!value) ConnectMediaShare.instance.clear();
    _settingsUpdatedAtMs = nextLogicalTimestamp(_settingsUpdatedAtMs);
    await LocalJsonStore.write(_shareFilesKey, value);
    await LocalJsonStore.write(_settingsUpdatedAtKey, _settingsUpdatedAtMs);
    notifyListeners();
    // Peers pick up (or drop) the LAN URL with the next snapshot.
    final snapshot = localSnapshotBuilder?.call();
    if (snapshot != null) unawaited(broadcastPlaybackSnapshot(snapshot));
    unawaited(_broadcastConnectSettings());
  }

  /// Loads the saved toggles without starting Connect, for the settings UI.
  Future<void> loadSettings() async {
    await _loadSettings();
    notifyListeners();
  }

  Future<void> start({bool promptForPermission = true}) async {
    _enabledRequested = true;
    notifyListeners();
    _startRetryTimer?.cancel();
    _startRetryTimer = null;
    _startRetryAttempts = 0;

    try {
      await LocalJsonStore.write(_enabledKey, true, throwOnError: true);
      LoggerHelper.write('Connect enable requested; saved $_enabledKey=true.');
      if (_startComplete) return;
      await _startServicesSingleFlight(
        promptForPermission: promptForPermission,
      );
    } catch (error, stack) {
      if (error is ConnectLocalNetworkDenied) {
        lastError = error.toString();
        LoggerHelper.write(
          'Connect startup paused because local network permission was denied.',
          error,
          stack,
        );
      } else {
        lastError = 'Waiting to start Looper Connect: $error';
        LoggerHelper.write(
          'Connect startup failed; the saved enabled preference is retained and '
          'startup will be retried.',
          error,
          stack,
        );
        _scheduleStartRetry();
      }
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _startServicesSingleFlight({
    bool promptForPermission = false,
  }) async {
    if (!_enabledRequested || _startComplete) return;
    final pending = _startInProgress;
    if (pending != null) {
      await pending;
      if (_enabledRequested && !_startComplete) {
        await _startServicesSingleFlight();
      }
      return;
    }

    late final Future<void> starting;
    starting = () async {
      try {
        await _startServices(promptForPermission: promptForPermission);
      } finally {
        if (identical(_startInProgress, starting)) _startInProgress = null;
      }
    }();
    _startInProgress = starting;
    await starting;
  }

  Future<void> _startServices({bool promptForPermission = false}) async {
    if (!_enabledRequested || _startComplete) return;
    await _loadSettings();
    if (!await discovery.localNetworkAllowed(prompt: promptForPermission)) {
      throw const ConnectLocalNetworkDenied();
    }
    final startEpoch = _connectionEpoch;
    final deviceIdentity = await identity.load();
    unawaited(ConnectLanCache.instance.init());
    await profiles.load();
    room.localId = deviceIdentity.deviceId;
    requests.localId = deviceIdentity.deviceId;
    group.localId = deviceIdentity.deviceId;
    await requests.load();
    unawaited(room.load());
    if (!_enabledRequested || startEpoch != _connectionEpoch) return;
    final port = await pairing.start();
    if (!_enabledRequested || startEpoch != _connectionEpoch) {
      await pairing.stop();
      return;
    }
    try {
      await discovery.startAdvertising(identity: deviceIdentity, port: port);
    } catch (_) {
      await pairing.stop();
      rethrow;
    }
    if (!_enabledRequested || startEpoch != _connectionEpoch) {
      await discovery.stop();
      await pairing.stop();
      return;
    }
    _startComplete = true;
    _startRetryAttempts = 0;
    _userSelectedLocal = false;
    _connectionEpoch++;
    await _peerEventsSubscription?.cancel();
    _peerEventsSubscription = discovery.peers.listen(
      (peer) => unawaited(_onPeerDiscovered(peer)),
    );
    _startPeerDiscovery();
    if (meshEnabled) _startMeshGossip();
    _startHeartbeat();
    lastError = null;
    unawaited(refreshAvailableTargets());
    LoggerHelper.write('Connect started successfully on port $port.');
    notifyListeners();
  }

  void _scheduleStartRetry() {
    if (!_enabledRequested ||
        _startComplete ||
        _startRetryTimer?.isActive == true) {
      return;
    }
    if (_startRetryAttempts >= _maxStartRetryAttempts) {
      lastError =
          'Looper Connect could not start after $_maxStartRetryAttempts retries.';
      LoggerHelper.write(
        'Connect automatic startup retries stopped after '
        '$_maxStartRetryAttempts attempts.',
      );
      notifyListeners();
      return;
    }

    final shift = _startRetryAttempts.clamp(0, 5).toInt();
    final seconds = math.min(60, 2 << shift).toInt();
    _startRetryAttempts++;
    _startRetryTimer = Timer(Duration(seconds: seconds), () async {
      _startRetryTimer = null;
      if (!_enabledRequested || _startComplete) return;
      try {
        await LocalJsonStore.write(_enabledKey, true, throwOnError: true);
        await _startServicesSingleFlight();
      } catch (error, stack) {
        if (error is ConnectLocalNetworkDenied) {
          lastError = error.toString();
          LoggerHelper.write(
            'Connect automatic startup paused because local network '
            'permission was denied.',
            error,
            stack,
          );
          notifyListeners();
          return;
        }
        lastError = 'Waiting to start Looper Connect: $error';
        LoggerHelper.write(
          'Connect automatic startup retry failed; enabled remains saved.',
          error,
          stack,
        );
        notifyListeners();
        _scheduleStartRetry();
      }
    });
  }

  Future<void> stop() async {
    _enabledRequested = false;
    _startComplete = false;
    _startRetryAttempts = 0;
    _startRetryTimer?.cancel();
    _startRetryTimer = null;
    LoggerHelper.write('Connect disabled by user; stopping services.');
    _connectionEpoch++;
    _peerDiscoveryTimer?.cancel();
    _peerDiscoveryTimer = null;
    _aliveTimer?.cancel();
    _aliveTimer = null;
    _heartbeat.clear();
    _alivePeers.clear();
    _stopMeshGossip();
    await _peerEventsSubscription?.cancel();
    _peerEventsSubscription = null;

    try {
      await selectLocal();
      await discovery.stop();
      await _disconnectAllPeerSessions();
      await pairing.stop();
    } finally {
      try {
        await LocalJsonStore.write(_enabledKey, false, throwOnError: true);
        LoggerHelper.write('Connect stopped; saved $_enabledKey=false.');
      } finally {
        _mesh.clear();
        _latestPeers.clear();
        _unreached.clear();
        _away.clear();
        _legacyControllers.clear();
        _syncedDirections.clear();
        _syncedHostByPeer.clear();
        _directionUpdatedAtByPeer.clear();
        _availableTargets = const [];
        _presence.clear();
        _goneTimer?.cancel();
        _roomPeers.clear();
        _typingPeers.clear();
        _seenPeers.clear();
        _invitePeers.clear();
        requests.clear();
        group.clear();
        room.clearActivity();
        notifyListeners();
      }
    }
  }

  Future<void> restoreIfEnabled() async {
    try {
      final savedValue = await LocalJsonStore.read(
        _enabledKey,
        throwOnError: true,
      );
      LoggerHelper.write(
        'Connect restore checked $_enabledKey: ${savedValue != false}.',
      );
      if (savedValue == false) {
        _enabledRequested = false;
        return;
      }
      _enabledRequested = true;
      notifyListeners();
      await start(promptForPermission: false);
    } catch (error, stack) {
      if (error is ConnectLocalNetworkDenied) {
        lastError = error.toString();
        LoggerHelper.write(
          'Connect restore paused because local network permission was denied; '
          'the saved enabled preference is retained.',
          error,
          stack,
        );
      } else {
        lastError = 'Waiting to start Looper Connect: $error';
        LoggerHelper.write(
          'Connect restore/start failed; $_enabledKey is not being cleared.',
          error,
          stack,
        );
        _scheduleStartRetry();
      }
      notifyListeners();
    }
  }

  void _startPeerDiscovery() {
    _peerDiscoveryTimer?.cancel();
    unawaited(_scanAndConnectTrustedPeers());
    _peerDiscoveryTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      unawaited(_scanAndConnectTrustedPeers());
    });
  }

  Future<void> _onPeerDiscovered(ConnectPeer peer) async {
    if (!isEnabled) return;
    final localId = (await identity.load()).deviceId;
    if (peer.deviceId == localId) return;
    _latestPeers[peer.deviceId] = peer;
    _away.remove(peer.deviceId);
    final trusted = await _findTrustedDevice(peer.deviceId);
    if (trusted != null &&
        _shouldInitiate(localId, peer.deviceId) &&
        !pairing.hasAuthenticatedDevice(peer.deviceId) &&
        _peerSessions[peer.deviceId]?.socket.isOpen != true) {
      unawaited(
        _connectTrustedPeer(trusted, peer).catchError((Object error) {
          LoggerHelper.write(
            'Connect session unavailable for ${trusted.deviceName}: $error',
          );
          return null;
        }),
      );
    }
    await refreshAvailableTargets();
  }

  void _startMeshGossip() {
    _meshGossipTimer?.cancel();
    _meshGossipTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!isEnabled || !meshEnabled) return;
      unawaited(_broadcastMeshPeers());
      // Drops devices whose route ran out.
      unawaited(refreshAvailableTargets());
    });
  }

  void _stopMeshGossip() {
    _meshGossipTimer?.cancel();
    _meshGossipTimer = null;
  }

  Future<void> _broadcastMeshPeers({String? exceptDeviceId}) async {
    if (!isEnabled || !meshEnabled) return;
    final direct = _directPeerIds();
    if (direct.isEmpty) return;
    final meta =
        <
          String,
          ({String name, String platform, String host, int port, String pubKey})
        >{};
    for (final id in direct) {
      final peer = _peerSessions[id]?.peer ?? _latestPeers[id];
      if (peer == null) continue;
      meta[id] = (
        name: peer.name,
        platform: peer.platform,
        host: peer.host,
        port: peer.port,
        pubKey: peer.publicKeyBase64,
      );
    }
    for (final id in direct) {
      if (id == exceptDeviceId) continue;
      await _sendToDevice(id, {
        'type': 'mesh_peers',
        'peers': _mesh.buildAdvertisement(
          directPeerIds: direct,
          forDeviceId: id,
          directMetadata: meta,
        ),
      });
    }
  }

  void _handleAuthenticatedSessionClosed(String deviceId) {
    if (!_hasDirectConnection(deviceId)) {
      _mesh.removeRoutesVia(deviceId);
      _mesh.clearPeerSequences(deviceId);
      _legacyControllers.remove(deviceId);
      if (activeDevice?.deviceId == deviceId && !_isReachable(deviceId)) {
        lastError =
            'The selected Looper Connect device disconnected; reconnecting…';
      }
      unawaited(_broadcastMeshPeers()); // The others lost it through us.
    }
    unawaited(refreshAvailableTargets());
  }

  Future<bool> isDeviceTrusted(String deviceId) async =>
      await _findTrustedDevice(deviceId) != null;

  ConnectDeviceTarget _targetFor(
    TrustedDevice device,
    Set<String> direct, [
    ConnectPeer? found,
  ]) {
    final id = device.deviceId;
    final session = _peerSessions[id];
    final hops = direct.contains(id) || !meshEnabled
        ? null
        : _mesh.hopsFor(id, directPeerIds: direct);
    return ConnectDeviceTarget(
      device: device,
      peer: found ?? session?.peer ?? _latestPeers[id],
      isConnected: direct.contains(id) || hops != null,
      meshHops: hops ?? 0,
      isAway: _away.contains(id),
    );
  }

  /// Links a device over [socket] as if it had just connected.
  @visibleForTesting
  Future<void> linkForTest(
    TrustedDevice device,
    ConnectPeer peer,
    ConnectSessionChannel socket,
  ) async {
    _registerPeerSession(
      device,
      peer,
      socket,
      (await identity.load()).deviceId,
    );
    _availableTargets = [
      ..._availableTargets,
      _targetFor(device, _directPeerIds()),
    ];
    notifyListeners();
  }

  /// Adds a paired device that isn't linked.
  @visibleForTesting
  void addTargetForTest(ConnectDeviceTarget target) {
    _availableTargets = [..._availableTargets, target];
    notifyListeners();
  }

  /// The order of every device list. "Last seen" changes with each link and
  /// made the rows jump while the user was about to tap one.
  static int byPairing(TrustedDevice a, TrustedDevice b) {
    final byTime = a.pairedAt.compareTo(b.pairedAt);
    return byTime != 0 ? byTime : a.deviceId.compareTo(b.deviceId);
  }

  /// Rebuilds [availableTargets] immediately from paired devices, cached
  /// mDNS peers, open sockets, and mesh routes (does not wait for a scan).
  Future<void> refreshAvailableTargets() async {
    try {
      final trusted = await DbService.withRecovery<List<TrustedDevice>>(
        operation: 'loading paired devices',
        action: (database) => database.trustedDevices.where().findAll(),
      );
      trusted.sort(byPairing);
      _trustedDeviceIds
        ..clear()
        ..addAll(trusted.map((device) => device.deviceId));
      for (final peer in discovery.discoveredPeers) {
        _latestPeers[peer.deviceId] = peer;
      }
      final direct = _directPeerIds();
      _availableTargets = [
        for (final device in trusted) _targetFor(device, direct),
      ];
      for (final target in _availableTargets) {
        if (!target.isConnected) requests.unlinked(target.device.deviceId);
      }
      group.update();
      final now = DateTime.now();
      final arrived = _presence.update({
        for (final target in _availableTargets)
          if (target.isConnected) target.device.deviceId,
      }, now);
      for (final target in _availableTargets) {
        // Just paired: "Paired with ..." has already said it.
        if (arrived.contains(target.device.deviceId) &&
            now.difference(target.device.pairedAt) >
                const Duration(seconds: 15)) {
          onDeviceOnline?.call(target);
        }
        if (arrived.contains(target.device.deviceId)) {
          room.deviceEvent(
            ConnectActivityKind.connected,
            target.device.deviceId,
            target.device.deviceName,
          );
        }
      }
      final gone = _presence.gone(now);
      _away
        ..addAll(gone)
        ..removeAll([
          for (final target in _availableTargets)
            if (target.isConnected) target.device.deviceId,
        ]);
      if (gone.isNotEmpty) {
        _availableTargets = [
          for (final device in trusted) _targetFor(device, direct),
        ];
      }
      for (final target in _availableTargets) {
        if (gone.contains(target.device.deviceId)) {
          room.deviceEvent(
            ConnectActivityKind.disconnected,
            target.device.deviceId,
            target.device.deviceName,
          );
        }
      }
      _goneTimer?.cancel();
      _goneTimer = _presence.someoneLeft
          ? Timer(const Duration(seconds: 31), () {
              if (isEnabled) unawaited(refreshAvailableTargets());
            })
          : null;
      notifyListeners();
    } catch (error, stack) {
      LoggerHelper.write('Connect target refresh failed', error, stack);
    }
  }

  /// Called after pairing or unpairing so UI lists update immediately and a
  /// newly paired device connects without waiting for the next scan timer.
  Future<void> notifyTrustedDevicesChanged() async {
    trustedDevicesVersion++;
    await refreshAvailableTargets();
    if (isEnabled) {
      unawaited(_scanAndConnectTrustedPeers());
    }
  }

  Future<List<ConnectPeer>> _scanPeers(Duration duration) async {
    final running = _peerScan;
    if (running != null) return running;
    final scan = discovery.discoverOnce(duration: duration);
    _peerScan = scan;
    try {
      return await scan;
    } finally {
      if (identical(_peerScan, scan)) _peerScan = null;
    }
  }

  Future<void> _scanAndConnectTrustedPeers() async {
    if (!isEnabled || _scanningForPeers) return;
    _scanningForPeers = true;
    final scanEpoch = _connectionEpoch;
    try {
      final trusted = await DbService.withRecovery<List<TrustedDevice>>(
        operation: 'loading paired devices for discovery',
        action: (database) => database.trustedDevices.where().findAll(),
      );
      if (trusted.isEmpty) return;
      final trustedById = {
        for (final device in trusted) device.deviceId: device,
      };
      final localId = (await identity.load()).deviceId;
      final peers = await _scanPeers(const Duration(seconds: 4));
      if (!isEnabled || scanEpoch != _connectionEpoch) return;
      for (final peer in peers) {
        if (!isEnabled || scanEpoch != _connectionEpoch) return;
        _latestPeers[peer.deviceId] = peer;
        final device = trustedById[peer.deviceId];
        if (device == null ||
            !shouldDial(localId, peer.deviceId) ||
            pairing.hasAuthenticatedDevice(peer.deviceId)) {
          continue;
        }
        unawaited(
          _connectTrustedPeer(device, peer).catchError((Object error) {
            LoggerHelper.write(
              'Connect session unavailable for ${device.deviceName}: $error',
            );
            return null;
          }),
        );
      }
    } catch (error, stack) {
      LoggerHelper.write('Connect peer discovery failed', error, stack);
    } finally {
      _scanningForPeers = false;
    }
  }

  static bool _shouldInitiate(String localDeviceId, String peerDeviceId) =>
      localDeviceId.compareTo(peerDeviceId) < 0;

  /// After a scan, which gave the other device seconds to link to us. A
  /// computer then dials whatever the order: its firewall may drop the other
  /// device, and waiting for it meant never being linked at all.
  @visibleForTesting
  static bool shouldDial(String localId, String peerId, {bool? onComputer}) =>
      (onComputer ?? !Platform.isAndroid) || _shouldInitiate(localId, peerId);

  Future<_ConnectPeerSession?> _connectTrustedPeer(
    TrustedDevice device,
    ConnectPeer peer, {
    bool ignoreBackoff = false,
  }) async {
    _latestPeers[device.deviceId] = peer;
    final existing = _peerSessions[device.deviceId];
    if (existing != null) {
      if (existing.socket.isOpen) {
        existing.peer = peer;
        return existing;
      }
      _peerSessions.remove(device.deviceId);
      await existing.subscription?.cancel();
    }
    final connecting = _connectingPeers[device.deviceId];
    if (connecting != null) return connecting;
    final retry = _retryAfter[device.deviceId];
    if (!ignoreBackoff && retry != null && DateTime.now().isBefore(retry)) {
      return null;
    }

    final connectionFuture = _openPeerSession(device, peer);
    _connectingPeers[device.deviceId] = connectionFuture;
    try {
      return await connectionFuture;
    } finally {
      if (identical(_connectingPeers[device.deviceId], connectionFuture)) {
        _connectingPeers.remove(device.deviceId);
      }
    }
  }

  /// Registers an open, authenticated link and starts
  /// reading its messages.
  _ConnectPeerSession _registerPeerSession(
    TrustedDevice device,
    ConnectPeer peer,
    ConnectSessionChannel socket,
    String localDeviceId,
  ) {
    final session = _ConnectPeerSession(
      device: device,
      peer: peer,
      socket: socket,
    );
    _peerSessions[device.deviceId] = session;
    _heartbeat.heard(device.deviceId);
    if (activeDevice?.deviceId == device.deviceId) {
      _targetSocket = socket;
      lastError = null;
    }
    session.subscription = socket.messages.listen(
      (message) {
        _heardFrom(device.deviceId);
        session.messageTail = session.messageTail
            .then((_) => _handlePeerMessage(session, message))
            .catchError((Object error, StackTrace stack) {
              LoggerHelper.write(
                'Connect session message failed for ${device.deviceName}',
                error,
                stack,
              );
            });
      },
      onDone: () => unawaited(_peerDisconnected(session)),
      onError: (Object error, StackTrace stack) =>
          unawaited(_peerDisconnected(session, error: error)),
      cancelOnError: true,
    );
    _sendInitialStateToSession(session, localDeviceId);
    socket.add(
      jsonEncode({'type': 'request_snapshot', 'originDeviceId': localDeviceId}),
    );

    unawaited(refreshAvailableTargets());
    notifyListeners();
    return session;
  }

  Future<_ConnectPeerSession> _openPeerSession(
    TrustedDevice device,
    ConnectPeer peer,
  ) async {
    final epoch = _connectionEpoch;
    try {
      final localIdentity = await identity.load();
      final socket = await pairing.connectTrustedDevice(
        peer: peer,
        localDeviceId: localIdentity.deviceId,
      );
      if (epoch != _connectionEpoch) {
        await socket.close(WebSocketStatus.goingAway, 'Connect stopped');
        throw StateError('Connect session was cancelled.');
      }
      final session = _registerPeerSession(
        device,
        peer,
        socket,
        localIdentity.deviceId,
      );
      _reconnectAttempts.remove(device.deviceId);
      _retryAfter.remove(device.deviceId);
      return session;
    } catch (error) {
      final attempts = (_reconnectAttempts[device.deviceId] ?? 0) + 1;
      _reconnectAttempts[device.deviceId] = attempts;
      final shift = (attempts - 1).clamp(0, 6).toInt();
      final seconds = math.min(60, 1 << shift).toInt();
      _retryAfter[device.deviceId] = DateTime.now().add(
        Duration(seconds: seconds),
      );
      rethrow;
    }
  }

  void _sendInitialStateToSession(
    _ConnectPeerSession session,
    String localDeviceId, {
    bool forceMedia = true,
  }) {
    final deviceId = session.device.deviceId;
    if (session.socket.isOpen) {
      session.socket.add(
        jsonEncode({
          ..._buildConnectSettingsMessage(),
          'originDeviceId': localDeviceId,
          'sequence': ++_outgoingSequence,
          'msgId': '$localDeviceId:$_outgoingSequence',
          'ttl': meshEnabled ? _mesh.maxHops : 1,
        }),
      );
      final syncedDir = _syncedDirections[deviceId];
      if (syncedDir != null) {
        session.socket.add(
          jsonEncode({
            'type': 'session_direction',
            'direction': syncedDir.name,
            'hostDeviceId': _syncedHostByPeer[deviceId],
            'updatedAtMs': _directionUpdatedAtByPeer[deviceId] ?? 0,
            'replay': true,
            'originDeviceId': localDeviceId,
            'sequence': ++_outgoingSequence,
            'msgId': '$localDeviceId:$_outgoingSequence',
            'ttl': 1,
          }),
        );
      }
    }
    if (meshEnabled) unawaited(_broadcastMeshPeers());
    if (_isLanPeer(deviceId)) onLanPeerReady?.call(deviceId);
    final snapshot = localSnapshotBuilder?.call();
    if (snapshot == null || !session.socket.isOpen) return;
    session.socket.add(
      jsonEncode({
        ...snapshot,
        'type': 'state_snapshot',
        'originDeviceId': localDeviceId,
        'sequence': ++_outgoingSequence,
        'msgId': '$localDeviceId:$_outgoingSequence',
        'ttl': meshEnabled ? _mesh.maxHops : 1,
      }),
    );
    final trackKey = _trackKeyFromSnapshot(snapshot);
    if (trackKey != null) {
      _sendTrackMediaInBackground(
        deviceId,
        trackKey,
        session: session,
        force: forceMedia,
      );
    }
  }

  Future<void> _sendInitialAuthenticatedState(
    String deviceId, {
    bool forceMedia = true,
  }) async {
    final localIdentity = await identity.load();
    if (activeDevice?.deviceId == deviceId) {
      lastError = null;
      notifyListeners();
    }
    await _sendToDirectPeer(deviceId, {
      ..._buildConnectSettingsMessage(),
      'originDeviceId': localIdentity.deviceId,
      'sequence': ++_outgoingSequence,
      'msgId': '${localIdentity.deviceId}:$_outgoingSequence',
      'ttl': meshEnabled ? _mesh.maxHops : 1,
    });
    final syncedDir = _syncedDirections[deviceId];
    if (syncedDir != null) {
      await _sendToDirectPeer(deviceId, {
        'type': 'session_direction',
        'direction': syncedDir.name,
        'hostDeviceId': _syncedHostByPeer[deviceId],
        'updatedAtMs': _directionUpdatedAtByPeer[deviceId] ?? 0,
        'replay': true,
        'originDeviceId': localIdentity.deviceId,
        'sequence': ++_outgoingSequence,
        'msgId': '${localIdentity.deviceId}:$_outgoingSequence',
        'ttl': 1,
      });
    }
    if (activeDevice?.deviceId == deviceId) {
      await _sendToDirectPeer(deviceId, {
        'type': 'request_snapshot',
        'originDeviceId': localIdentity.deviceId,
        'sequence': ++_outgoingSequence,
        'msgId': '${localIdentity.deviceId}:$_outgoingSequence',
        'ttl': 1,
      });
    }
    unawaited(refreshAvailableTargets());
    if (meshEnabled) unawaited(_broadcastMeshPeers());
    if (_isLanPeer(deviceId)) onLanPeerReady?.call(deviceId);
    final snapshot = localSnapshotBuilder?.call();
    if (snapshot == null) return;
    await _sendToDirectPeer(deviceId, {
      ...snapshot,
      'type': 'state_snapshot',
      'originDeviceId': localIdentity.deviceId,
      'sequence': ++_outgoingSequence,
      'msgId': '${localIdentity.deviceId}:$_outgoingSequence',
      'ttl': meshEnabled ? _mesh.maxHops : 1,
    });
    final trackKey = _trackKeyFromSnapshot(snapshot);
    if (trackKey != null) {
      _sendTrackMediaInBackground(deviceId, trackKey, force: forceMedia);
    }
  }

  Future<void> _resendInitialStateToAuthenticatedPeers() async {
    if (!isEnabled || localSnapshotBuilder == null) return;
    final localId = (await identity.load()).deviceId;
    final sentIds = <String>{};
    for (final session in _peerSessions.values.toList()) {
      sentIds.add(session.device.deviceId);
      _sendInitialStateToSession(session, localId, forceMedia: false);
    }
    for (final deviceId in pairing.authenticatedDeviceIds) {
      if (sentIds.contains(deviceId)) continue;
      await _sendInitialAuthenticatedState(deviceId, forceMedia: false);
    }
  }

  String? _trackKeyFromSnapshot(Map<String, Object?> snapshot) {
    final track = snapshot['track'];
    if (track is! Map) return null;
    final key = track['trackKey'];
    return key is String && key.isNotEmpty ? key : null;
  }

  Future<void> _sendTrackMediaToPeer(
    String deviceId,
    String trackKey, {
    _ConnectPeerSession? session,
    bool force = false,
  }) async {
    if (isRemoteUpdate || !isEnabled) return;
    if (!force && _sentMediaTrackByPeer[deviceId] == trackKey) return;
    final sendKey = '$deviceId:$trackKey';
    final pending = _mediaSends[sendKey];
    if (pending != null) return pending;
    final send = () async {
      final builder = localTrackMediaBuilder;
      if (builder == null) return;
      final media = await builder(trackKey);
      if (media == null || media['trackKey'] != trackKey) return;
      await _sendToDevice(deviceId, {...media, 'type': 'track_media'});
      _sentMediaTrackByPeer[deviceId] = trackKey;
    }();
    _mediaSends[sendKey] = send;
    try {
      await send;
    } finally {
      if (identical(_mediaSends[sendKey], send)) {
        _mediaSends.remove(sendKey);
      }
    }
  }

  void _sendTrackMediaInBackground(
    String deviceId,
    String trackKey, {
    _ConnectPeerSession? session,
    bool force = false,
  }) {
    unawaited(
      _sendTrackMediaToPeer(
        deviceId,
        trackKey,
        session: session,
        force: force,
      ).catchError((Object error, StackTrace stack) {
        LoggerHelper.write(
          'Connect track media send failed for $deviceId',
          error,
          stack,
        );
      }),
    );
  }

  Future<void> _requestTrackMedia(
    String deviceId,
    String trackKey, {
    _ConnectPeerSession? session,
  }) async {
    if (_trackMediaCache.containsKey(trackKey) ||
        _requestedMedia[deviceId] == trackKey) {
      return;
    }
    _requestedMedia[deviceId] = trackKey;
    await _sendToDevice(deviceId, {
      'type': 'request_track_media',
      'trackKey': trackKey,
    });
  }

  ConnectTrackMedia? cachedTrackMedia(String trackKey) {
    final media = _trackMediaCache.remove(trackKey);
    if (media != null) _trackMediaCache[trackKey] = media;
    return media;
  }

  void _cacheTrackMedia(ConnectTrackMedia media) {
    _trackMediaCache.remove(media.trackKey);
    _trackMediaCache[media.trackKey] = media;
    while (_trackMediaCache.length > 6) {
      _trackMediaCache.remove(_trackMediaCache.keys.first);
    }
  }

  Future<void> _receiveTrackMedia(
    String sourceDeviceId,
    Map<String, dynamic> message,
  ) async {
    try {
      final media = ConnectTrackMedia.fromJson(message);
      _cacheTrackMedia(media);
      if (activeDeviceId == sourceDeviceId &&
          remoteSnapshot?.track?.trackKey == media.trackKey) {
        final appliedKey = '$sourceDeviceId:${media.trackKey}';
        final handler = onRemoteTrackMedia;
        if (handler != null && _appliedRemoteMediaKey != appliedKey) {
          _appliedRemoteMediaKey = appliedKey;
          final previous = isRemoteUpdate;
          isRemoteUpdate = true;
          try {
            handler(media);
          } finally {
            isRemoteUpdate = previous;
          }
        }
      }
    } on FormatException catch (error) {
      LoggerHelper.write('Connect rejected track media: $error');
    }
  }

  void _syncRemoteTrackMedia(
    String deviceId,
    ConnectPlaybackSnapshot snapshot, {
    _ConnectPeerSession? session,
  }) {
    final trackKey = snapshot.track?.trackKey;
    if (trackKey == null || activeDevice?.deviceId != deviceId) return;
    final cached = cachedTrackMedia(trackKey);
    if (cached != null) {
      final appliedKey = '$deviceId:$trackKey';
      final handler = onRemoteTrackMedia;
      if (handler != null && _appliedRemoteMediaKey != appliedKey) {
        _appliedRemoteMediaKey = appliedKey;
        final previous = isRemoteUpdate;
        isRemoteUpdate = true;
        try {
          handler(cached);
        } finally {
          isRemoteUpdate = previous;
        }
      }
      return;
    }
    unawaited(
      _requestTrackMedia(deviceId, trackKey, session: session).catchError((
        Object error,
        StackTrace stack,
      ) {
        LoggerHelper.write(
          'Connect track media request failed for $deviceId',
          error,
          stack,
        );
      }),
    );
  }

  Future<void> _handlePeerMessage(
    _ConnectPeerSession session,
    dynamic rawMessage,
  ) async {
    final message = _decodeMessage(rawMessage);
    if (message == null) return;
    await _handleIncomingMessage(
      session.device.deviceId,
      message,
      session: session,
    );
  }

  Future<void> _handleAuthenticatedMessage(
    String sourceDeviceId,
    Map<String, dynamic> message,
  ) => _handleIncomingMessage(sourceDeviceId, message);

  Future<void> _handleIncomingMessage(
    String viaDeviceId,
    Map<String, dynamic> message, {
    _ConnectPeerSession? session,
  }) async {
    final type = message['type'];
    if (type == 'alive') return; // Heard when it arrived.
    final localId = (await identity.load()).deviceId;
    final rawOrigin = message['originDeviceId'];
    final originDeviceId = rawOrigin is String && rawOrigin.isNotEmpty
        ? rawOrigin
        : viaDeviceId;

    // Ignore looped packets reflected back to us or seen before.
    if (originDeviceId == localId) return;
    final rawMsgId = message['msgId'];
    if (rawMsgId is String &&
        rawMsgId.isNotEmpty &&
        !_mesh.markSeen(rawMsgId)) {
      return;
    }

    // Only accept relayed traffic from trusted devices.
    if (originDeviceId != viaDeviceId &&
        !_trustedDeviceIds.contains(originDeviceId) &&
        await _findTrustedDevice(originDeviceId) == null) {
      return;
    }

    final ttl = (message['ttl'] as num?)?.toInt() ?? 1;
    final rawTarget = message['targetDeviceId'];
    final targetDeviceId = rawTarget is String && rawTarget.isNotEmpty
        ? rawTarget
        : null;

    // Targeted mesh relay: forward toward another paired device without
    // processing locally.
    if (targetDeviceId != null && targetDeviceId != localId) {
      if (meshEnabled && ttl > 1) {
        final nextHop = _mesh.nextHopFor(
          targetDeviceId,
          directPeerIds: _directPeerIds(),
        );
        if (nextHop != null && nextHop != viaDeviceId) {
          await _sendToDirectPeer(nextHop, {...message, 'ttl': ttl - 1});
        }
      }
      return;
    }

    // Broadcast mesh relay: flood safe state/settings/gossip messages to
    // other directly connected neighbors (TTL + seen-ID prevent loops).
    if (targetDeviceId == null &&
        meshEnabled &&
        ttl > 1 &&
        ConnectMeshRouter.broadcastRelayTypes.contains(type)) {
      final forwarded = <String, dynamic>{...message, 'ttl': ttl - 1};
      final encoded = jsonEncode(forwarded);
      for (final peerId in _directPeerIds()) {
        if (peerId == viaDeviceId || peerId == originDeviceId) continue;
        await _sendToDirectPeer(peerId, forwarded, encoded: encoded);
      }
    }

    final sourceDeviceId = originDeviceId;
    final activeSession = session ?? _peerSessions[sourceDeviceId];

    // Looper Music's addresses for internet links, which this app doesn't have.
    if (type == 'link_endpoints') return;

    if (type == 'mesh_peers') {
      final peers = message['peers'];
      if (meshEnabled && peers is List) {
        if (_trustedDeviceIds.isEmpty) {
          final trusted = await DbService.withRecovery<List<TrustedDevice>>(
            operation: 'loading paired devices for mesh gossip',
            action: (database) => database.trustedDevices.where().findAll(),
          );
          _trustedDeviceIds.addAll(trusted.map((device) => device.deviceId));
        }
        final changed = _mesh.ingestAdvertisements(
          localDeviceId: localId,
          viaDeviceId: viaDeviceId,
          entries: peers,
          isTrusted: (id) => _trustedDeviceIds.contains(id),
        );
        for (final entry in peers) {
          if (entry is! Map) continue;
          final id = entry['deviceId'];
          final host = entry['host'];
          final port = (entry['port'] as num?)?.toInt();
          final pubKey = entry['pubKey'];
          if (id is String &&
              id != localId &&
              host is String &&
              port != null &&
              port > 0 &&
              pubKey is String &&
              _trustedDeviceIds.contains(id)) {
            _latestPeers.putIfAbsent(
              id,
              () => ConnectPeer(
                deviceId: id,
                name: entry['name'] is String
                    ? entry['name'] as String
                    : 'Looper device',
                platform: entry['platform'] is String
                    ? entry['platform'] as String
                    : '',
                host: host,
                port: port,
                publicKeyBase64: pubKey,
              ),
            );
          }
        }
        if (changed) {
          await refreshAvailableTargets();
          // Re-advertise our updated route table so downstream nodes see
          // accurate hop counts (each node increments hops by +1).
          if (ttl > 1) {
            unawaited(_broadcastMeshPeers(exceptDeviceId: viaDeviceId));
          }
        }
      }
      return;
    }

    if (await _handleClockMessage(sourceDeviceId, message)) return;
    if (await _handleHandoffMessage(sourceDeviceId, message)) return;
    if (type == 'profile_photo_request') {
      final photo = profiles.localPhoto;
      final hash = profiles.local?.photoHash;
      if (photo != null && hash != null) {
        await _sendToDevice(sourceDeviceId, {
          'type': 'profile_photo',
          'hash': hash,
          'data': base64Encode(photo),
        });
      }
      return;
    }
    if (type == 'profile_photo') {
      final hash = message['hash'];
      final data = message['data'];
      if (hash is String && data is String) {
        await profiles.ingestPeerPhoto(sourceDeviceId, hash, data);
        notifyListeners();
      }
      return;
    }
    if (type == 'connect_settings') {
      await _renamePeer(sourceDeviceId, message['deviceName']);
      await _notePeerFeatures(
        sourceDeviceId,
        message['features'],
        linkedNow: true,
      );
      requests.linked(sourceDeviceId);
      // The sender's own profile (not last-write-wins like the settings).
      if (message['profile'] != null) {
        final wantsPhoto = await profiles.ingestPeer(
          sourceDeviceId,
          message['profile'],
        );
        if (wantsPhoto && _photoRequested.add(sourceDeviceId)) {
          await _sendToDevice(sourceDeviceId, {
            'type': 'profile_photo_request',
          });
          Timer(const Duration(seconds: 30), () {
            _photoRequested.remove(sourceDeviceId);
          });
        }
        notifyListeners();
      }
      await _applyRemoteConnectSettings(sourceDeviceId, message);
      return;
    }
    if (await room.receive(sourceDeviceId, message)) return;
    if (type == 'playback_prefs' || type == 'liked_songs') {
      if (_isLanPeer(sourceDeviceId)) {
        onPrefsMessage?.call(sourceDeviceId, message);
      }
      return;
    }
    if (type == 'track_query') {
      // Not awaited: a library search must not hold up position messages.
      unawaited(
        _answerTrackQuery(sourceDeviceId, message).catchError((Object _) {}),
      );
      return;
    }
    if (type == 'track_offer') {
      final answer = _trackQueries['$sourceDeviceId|${message['id']}'];
      if (answer != null && !answer.isCompleted) {
        answer.complete(
          message['track'] == null
              ? null
              : ConnectTrackDescriptor.fromJson(message['track']),
        );
      }
      return;
    }
    if (requests.receive(sourceDeviceId, message)) return;
    if (group.receive(sourceDeviceId, message)) return;
    if (type == 'group_photo_request') {
      await _answerGroupPhoto(sourceDeviceId, message['id']);
      return;
    }
    if (type == 'group_photo') {
      final id = message['id'], hash = message['hash'], data = message['data'];
      if (id is String &&
          hash is String &&
          data is String &&
          !_hasDirectConnection(id)) {
        await profiles.ingestPeerPhoto(id, hash, data);
      }
      return;
    }
    if (type == 'session_direction') {
      final isNew =
          !_syncedDirections.containsKey(sourceDeviceId) &&
          (_directionUpdatedAtByPeer[sourceDeviceId] ?? 0) == 0;
      if (await requests.hold(sourceDeviceId, message, isNew: isNew)) return;
      await _applySessionDirection(sourceDeviceId, message);
      return;
    }
    if (type == 'position_sync') {
      if (activeDevice?.deviceId == sourceDeviceId) {
        final seq = (message['sequence'] as num?)?.toInt();
        if (!_mesh.acceptPositionSequence(sourceDeviceId, seq)) return;
        final trackKey = message['trackKey'];
        final posMs = (message['positionMs'] as num?)?.toInt();
        final sentAtMs = (message['sentAtMs'] as num?)?.toInt();
        if (trackKey is String && posMs != null) {
          onRemotePositionSync?.call(
            trackKey,
            posMs.clamp(0, 1 << 60).toInt(),
            message['isPlaying'] == true,
            sentAtMs,
          );
        }
      }
      return;
    }

    if (type == 'request_snapshot') {
      final snapshot = localSnapshotBuilder?.call();
      if (snapshot != null) {
        await _sendToDevice(sourceDeviceId, {
          ...snapshot,
          'type': 'state_snapshot',
        });
        final trackKey = _trackKeyFromSnapshot(snapshot);
        if (trackKey != null) {
          _sendTrackMediaInBackground(
            sourceDeviceId,
            trackKey,
            session: activeSession,
          );
        }
      }
      return;
    }
    if (type == 'claim_control') {
      if (!requests.isWaiting(sourceDeviceId)) {
        await _handleClaimControl(sourceDeviceId);
      }
      await _sendToDevice(sourceDeviceId, {
        'type': 'command_result',
        'ok': true,
        'snapshot': localSnapshotBuilder?.call(),
      });
      return;
    }
    if (type == 'release_control') {
      await _handleReleaseControl(sourceDeviceId);
      return;
    }
    if (type == 'request_track_media') {
      final trackKey = message['trackKey'];
      if (trackKey is String && trackKey.isNotEmpty) {
        _sendTrackMediaInBackground(
          sourceDeviceId,
          trackKey,
          session: activeSession,
          force: true,
        );
      }
      return;
    }
    if (type == 'track_media') {
      await _receiveTrackMedia(sourceDeviceId, message);
      return;
    }
    if (_commandTypes.contains(type)) {
      final wasRemoteUpdate = isRemoteUpdate;
      isRemoteUpdate = true;
      Object? commandError;
      try {
        if (_blockedControllers.contains(sourceDeviceId) ||
            requests.isWaiting(sourceDeviceId)) {
          throw StateError(
            'This device switched to local playback and released this controller.',
          );
        }
        final handler = onRemoteCommand;
        if (handler == null) {
          throw StateError(
            'Playback is not ready to receive Connect commands.',
          );
        }
        final wasPlaying = localPlaybackIsPlaying?.call() ?? false;
        room.commandStarting(sourceDeviceId, message);
        await handler(sourceDeviceId, message);
        room.commandDone(sourceDeviceId, message, wasPlaying: wasPlaying);
      } catch (error) {
        commandError = error;
      } finally {
        isRemoteUpdate = wasRemoteUpdate;
      }
      final snapshot = localSnapshotBuilder?.call();
      await _sendToDevice(sourceDeviceId, {
        'type': 'command_result',
        'ok': commandError == null,
        if (commandError != null) 'error': commandError.toString(),
        'snapshot': snapshot,
      });
      if (commandError == null) {
        await _broadcastSnapshotToOthers(sourceDeviceId);
      }
      return;
    }
    if (type == 'state_snapshot') {
      unawaited(_notePeerFeatures(sourceDeviceId, message['features']));
      final seq = (message['sequence'] as num?)?.toInt();
      if (!_mesh.acceptSnapshotSequence(sourceDeviceId, seq)) return;
      final snapshot = ConnectPlaybackSnapshot.fromJson(message);
      if (activeDevice?.deviceId == sourceDeviceId) {
        await _applyRemoteSnapshot(message);
        _syncRemoteTrackMedia(sourceDeviceId, snapshot, session: activeSession);
      } else if (_canAutoAttach(snapshot, sourceDeviceId: sourceDeviceId)) {
        final device =
            activeSession?.device ?? await _findTrustedDevice(sourceDeviceId);
        if (device != null) {
          await _autoAttachRemoteTarget(
            device,
            activeSession?.socket,
            snapshot,
          );
        }
      }
      return;
    }
    if (type == 'command_result' && activeDevice?.deviceId == sourceDeviceId) {
      if (message['ok'] == false) {
        lastError = message['error'] as String? ?? 'Remote command failed.';
        notifyListeners();
      } else if (message['snapshot'] is Map) {
        final seq = (message['sequence'] as num?)?.toInt();
        _mesh.acceptSnapshotSequence(sourceDeviceId, seq);
        final snapshotMap = Map<String, dynamic>.from(
          message['snapshot'] as Map,
        )..['type'] = 'state_snapshot';
        final parsed = ConnectPlaybackSnapshot.fromJson(snapshotMap);
        await _applyRemoteSnapshot(snapshotMap);
        _syncRemoteTrackMedia(sourceDeviceId, parsed, session: activeSession);
      }
      return;
    }
    await _sendToDevice(sourceDeviceId, {
      'type': 'command_result',
      'ok': false,
      'error': 'Unsupported Connect message.',
    });
  }

  bool _canAutoAttach(
    ConnectPlaybackSnapshot snapshot, {
    String? sourceDeviceId,
  }) =>
      // Only with "Play along automatically" on; otherwise it takes an invite.
      listenTogether &&
      (sourceDeviceId == null || !requests.isWaiting(sourceDeviceId)) &&
      snapshot.isPlaying &&
      activeDevice == null &&
      !_userSelectedLocal &&
      (sourceDeviceId == null ||
          !_blockedControllers.contains(sourceDeviceId)) &&
      localPlaybackIsPlaying?.call() != true;

  Future<void> _autoAttachRemoteTarget(
    TrustedDevice device,
    ConnectSessionChannel? socket,
    ConnectPlaybackSnapshot snapshot,
  ) async {
    if (!_canAutoAttach(snapshot, sourceDeviceId: device.deviceId)) return;
    _logMode('joined by itself, it is playing', device.deviceName);
    _resetClockSync();
    activeDevice = device;
    _targetSocket = socket;
    remoteSnapshot = snapshot;
    _updateClockSync();
    await onTargetChanged?.call(true);
    onRemoteSnapshot?.call(snapshot);
    _syncRemoteTrackMedia(
      device.deviceId,
      snapshot,
      session: _peerSessions[device.deviceId],
    );
    notifyListeners();
  }

  /// Saves the name a paired device has now; the one stored at pairing may be
  /// an old "Looper on Android".
  Future<void> _renamePeer(String deviceId, Object? raw) async {
    if (raw is! String) return;
    final name = raw.trim();
    if (name.isEmpty || name.length > 100) return;
    final device = await _findTrustedDevice(deviceId);
    if (device == null || device.deviceName == name) return;
    device.deviceName = name;
    await DbService.withRecovery<void>(
      operation: 'renaming a paired device',
      action: (database) => database.writeTxn(() async {
        await database.trustedDevices.put(device);
      }),
    );
    _peerSessions[deviceId]?.device.deviceName = name;
    if (activeDevice?.deviceId == deviceId) activeDevice!.deviceName = name;
    trustedDevicesVersion++;
    await refreshAvailableTargets();
  }

  Future<TrustedDevice?> _findTrustedDevice(String deviceId) async {
    return DbService.withRecovery<TrustedDevice?>(
      operation: 'finding a trusted device',
      action: (database) async {
        final devices = await database.trustedDevices.where().findAll();
        for (final device in devices) {
          if (device.deviceId == deviceId) return device;
        }
        return null;
      },
    );
  }

  Future<_ConnectPeerSession?> _waitForPeerSession(
    String deviceId, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final session = _peerSessions[deviceId];
      if (session?.socket.isOpen == true) return session;
      if (pairing.hasAuthenticatedDevice(deviceId)) return null;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return null;
  }

  Future<void> _peerDisconnected(
    _ConnectPeerSession session, {
    Object? error,
  }) async {
    if (!identical(_peerSessions[session.device.deviceId], session)) return;
    _peerSessions.remove(session.device.deviceId);
    _sentMediaTrackByPeer.remove(session.device.deviceId);
    _requestedMedia.remove(session.device.deviceId);
    if (!_hasDirectConnection(session.device.deviceId)) {
      _mesh.removeRoutesVia(session.device.deviceId);
      _mesh.clearPeerSequences(session.device.deviceId);
      _legacyControllers.remove(session.device.deviceId);
      unawaited(_broadcastMeshPeers()); // The others lost it through us.
    }
    final attempts = (_reconnectAttempts[session.device.deviceId] ?? 0) + 1;
    _reconnectAttempts[session.device.deviceId] = attempts;
    final shift = (attempts - 1).clamp(0, 6).toInt();
    final seconds = math.min(60, 1 << shift).toInt();
    _retryAfter[session.device.deviceId] = DateTime.now().add(
      Duration(seconds: seconds),
    );
    if (activeDevice?.deviceId == session.device.deviceId) {
      _targetSocket = null;
      if (!_isReachable(session.device.deviceId)) {
        lastError = error == null
            ? 'The selected Looper Connect device disconnected; reconnecting…'
            : 'The selected Looper Connect device disconnected; reconnecting: $error';
      }
    }
    unawaited(refreshAvailableTargets());
    notifyListeners();
  }

  Future<void> _disconnectAllPeerSessions() async {
    final sessions = _peerSessions.values.toList();
    _peerSessions.clear();
    for (final session in sessions) {
      await session.subscription?.cancel();
      await session.socket.close();
    }
  }

  Future<List<ConnectDeviceTarget>> discoverTrustedTargets({
    Duration duration = const Duration(seconds: 4),
  }) async {
    await refreshAvailableTargets();
    final trusted = await DbService.withRecovery<List<TrustedDevice>>(
      operation: 'loading paired devices',
      action: (database) => database.trustedDevices.where().findAll(),
    );
    trusted.sort(byPairing);
    final discovered = await _scanPeers(duration);
    final peerById = {for (final peer in discovered) peer.deviceId: peer};
    final trustedById = {for (final device in trusted) device.deviceId: device};
    final localId = (await identity.load()).deviceId;
    for (final peer in discovered) {
      _latestPeers[peer.deviceId] = peer;
      final device = trustedById[peer.deviceId];
      if (device != null &&
          shouldDial(localId, peer.deviceId) &&
          !pairing.hasAuthenticatedDevice(peer.deviceId)) {
        unawaited(
          _connectTrustedPeer(device, peer).catchError((Object error) {
            LoggerHelper.write(
              'Connect auto-attach failed for ${device.deviceName}: $error',
            );
            return null;
          }),
        );
      }
    }
    final direct = _directPeerIds();
    _availableTargets = [
      for (final device in trusted)
        _targetFor(device, direct, peerById[device.deviceId]),
    ];
    notifyListeners();
    return _availableTargets;
  }

  Future<void> selectLocal({bool notifyPeers = true}) async {
    final wasRemote = isControllingRemote;
    if (wasRemote || notifyPeers) {
      _logMode('back to this device', activeDevice?.deviceName ?? '-');
    }
    _userSelectedLocal = true;
    _appliedRemoteMediaKey = null;
    if (notifyPeers) {
      final previousPeers = <String>{
        ..._directPeerIds(),
        ..._syncedDirections.keys,
      };
      _blockedControllers.addAll(previousPeers);
      _legacyControllers.clear();
      _syncedDirections.clear();
      _syncedHostByPeer.clear();
      try {
        final trusted = await DbService.withRecovery<List<TrustedDevice>>(
          operation: 'locking local playback target',
          action: (database) => database.trustedDevices.where().findAll(),
        );
        _blockedControllers.addAll(trusted.map((device) => device.deviceId));
      } catch (error, stack) {
        LoggerHelper.write(
          'Connect could not load paired devices while switching local.',
          error,
          stack,
        );
      }
      await _broadcastMessage({
        'type': 'session_direction',
        'direction': 'none',
        'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
      });
      await _broadcastControlMessage('release_control');
    }
    activeDevice = null;
    _targetSocket = null;
    remoteSnapshot = null;
    lastError = null;
    _resetClockSync();
    _sessionPlayAlong = null;
    if (wasRemote) await onTargetChanged?.call(false);
    notifyListeners();
  }

  Future<void> _broadcastControlMessage(
    String type, {
    String? exceptDeviceId,
  }) async {
    await _broadcastMessage({'type': type}, exceptDeviceId: exceptDeviceId);
  }

  Future<void> _handleClaimControl(String sourceDeviceId) async {
    _logMode('controlled from the other side', _nameOf(sourceDeviceId));
    _blockedControllers.remove(sourceDeviceId);
    if (!_syncedDirections.containsKey(sourceDeviceId)) {
      _legacyControllers.add(sourceDeviceId);
    }
    final previousTargetId = activeDevice?.deviceId;
    if (previousTargetId != null) {
      if (previousTargetId != sourceDeviceId) {
        _blockedControllers.add(previousTargetId);
        await _sendSessionDirection(previousTargetId, null);
        await _sendControlMessageTo(previousTargetId, 'release_control');
      }
      await selectLocal(notifyPeers: false);
    }
    _userSelectedLocal = true;
  }

  Future<void> _handleReleaseControl(String sourceDeviceId) async {
    _logMode('let go by the other side', _nameOf(sourceDeviceId));
    _blockedControllers.add(sourceDeviceId);
    _legacyControllers.remove(sourceDeviceId);
    _syncedDirections.remove(sourceDeviceId);
    _syncedHostByPeer.remove(sourceDeviceId);
    if (activeDevice?.deviceId == sourceDeviceId) {
      await selectLocal(notifyPeers: false);
    } else {
      notifyListeners();
    }
  }

  Future<void> _sendControlMessageTo(String deviceId, String type) =>
      _sendToDevice(deviceId, {'type': type});

  Future<void> selectTarget(
    ConnectDeviceTarget target, {
    bool sendDirection = true,
  }) async {
    final targetId = target.device.deviceId;
    final peer = target.peer;
    final existingSession = _peerSessions[targetId];
    final existing = existingSession?.socket.isOpen == true
        ? existingSession
        : null;
    final inbound = pairing.hasAuthenticatedDevice(targetId);
    final viaMesh =
        meshEnabled &&
        _mesh.nextHopFor(targetId, directPeerIds: _directPeerIds()) != null;
    final lanPeer = peer != null && peer.port > 0 ? peer : null;
    if (lanPeer == null && existing == null && !inbound && !viaMesh) {
      throw StateError('${target.device.deviceName} is not available nearby.');
    }
    if (activeDevice?.deviceId == targetId &&
        (existing?.socket.isOpen == true || inbound || viaMesh)) {
      if (sendDirection) {
        await _sendSessionDirection(
          targetId,
          playAlong ? ConnectDirection.bothWays : ConnectDirection.toThere,
          hostDeviceId: targetId,
        );
      }
      return;
    }

    isConnecting = true;
    lastError = null;
    final wasRemote = isControllingRemote;
    notifyListeners();
    try {
      final localId = (await identity.load()).deviceId;
      Future<_ConnectPeerSession?> overLan() async {
        if (lanPeer == null) return null;
        return _linkOverLan(target.device, lanPeer);
      }

      final session =
          existing ?? ((inbound || viaMesh) ? null : await overLan());
      if ((session == null || !session.socket.isOpen) &&
          !_isReachable(targetId)) {
        throw StateError(
          'Waiting for the paired device to establish its Connect session timed out.',
        );
      }
      _userSelectedLocal = false;
      _appliedRemoteMediaKey = null;
      _requestedMedia.remove(targetId);
      final previousTargetId = activeDevice?.deviceId;
      if (previousTargetId != null && previousTargetId != targetId) {
        _blockedControllers.add(previousTargetId);
        await _sendSessionDirection(previousTargetId, null);
        await _sendControlMessageTo(previousTargetId, 'release_control');
      }
      _targetSocket = session?.socket;
      if (activeDevice?.deviceId != targetId) _resetClockSync();
      activeDevice = target.device;
      remoteSnapshot = null;
      if (!wasRemote) await onTargetChanged?.call(true);
      onRemoteSnapshot?.call(null);
      await _sendToDevice(targetId, {'type': 'claim_control'});
      await _sendToDevice(targetId, {'type': 'request_snapshot'});
      if (sendDirection) {
        await _sendSessionDirection(
          targetId,
          playAlong ? ConnectDirection.bothWays : ConnectDirection.toThere,
          hostDeviceId: targetId,
        );
      }
      notifyListeners();
    } catch (error) {
      lastError = 'Could not connect to ${target.device.deviceName}: $error';
      notifyListeners();
      rethrow;
    } finally {
      isConnecting = false;
      notifyListeners();
    }
  }

  Future<void> sendCommand(
    String command, {
    Map<String, Object?> arguments = const {},
  }) async {
    final active = activeDevice;
    if (active == null) {
      throw StateError('The selected Looper Connect device is disconnected.');
    }
    if (!_isReachable(active.deviceId)) {
      lastError =
          'The selected Looper Connect device is offline; reconnecting.';
      notifyListeners();
      throw StateError('The selected Looper Connect device is disconnected.');
    }
    await _sendToDevice(active.deviceId, {...arguments, 'type': command});
  }

  /// Sends a lightweight playback progress tick. [positionMs] was read at
  /// [sentAtMs] on this device's clock.
  Future<void> broadcastPositionSync({
    required String trackKey,
    required int positionMs,
    required bool isPlaying,
    required int sentAtMs,
  }) async {
    if (isRemoteUpdate ||
        !isEnabled ||
        !hasConnectedPeers ||
        !_hasActiveListeners) {
      return;
    }
    await _broadcastMessage({
      'type': 'position_sync',
      'trackKey': trackKey,
      'positionMs': positionMs,
      'isPlaying': isPlaying,
      'sentAtMs': sentAtMs,
    });
  }

  Future<void> broadcastPlaybackSnapshot(Map<String, Object?> snapshot) async {
    if (isRemoteUpdate || !isEnabled || !hasConnectedPeers) return;
    await _broadcastMessage({...snapshot, 'type': 'state_snapshot'});
    final trackKey = _trackKeyFromSnapshot(snapshot);
    if (trackKey != null) {
      _broadcastTrackMedia(trackKey);
    }
  }

  void _broadcastTrackMedia(String trackKey) {
    final peerIds = _directPeerIds();
    for (final deviceId in peerIds) {
      _sendTrackMediaInBackground(deviceId, trackKey);
    }
  }

  Future<void> _broadcastSnapshotToOthers(String exceptDeviceId) async {
    final snapshot = localSnapshotBuilder?.call();
    if (snapshot == null) return;
    await _broadcastMessage({
      ...snapshot,
      'type': 'state_snapshot',
    }, exceptDeviceId: exceptDeviceId);
    final trackKey = _trackKeyFromSnapshot(snapshot);
    if (trackKey != null) {
      final peerIds = _directPeerIds()..remove(exceptDeviceId);
      for (final deviceId in peerIds) {
        _sendTrackMediaInBackground(deviceId, trackKey);
      }
    }
  }

  /// Sends a message once to a directly connected peer (prefers outbound
  /// session socket, else inbound authenticated socket — never duplicates).
  Future<void> _sendToDirectPeer(
    String deviceId,
    Map<String, dynamic> message, {
    String? encoded,
  }) async {
    final session = _peerSessions[deviceId]?.socket;
    if (session?.isOpen == true) {
      session!.add(encoded ?? jsonEncode(message));
      return;
    }
    if (pairing.hasAuthenticatedDevice(deviceId)) {
      await pairing.sendToAuthenticatedDevice(deviceId, message);
    }
  }

  /// Sends a stamped message once to every direct peer (except
  /// [exceptDeviceId]). When [meshEnabled], hops up to [_mesh.maxHops].
  Future<void> _broadcastMessage(
    Map<String, Object?> message, {
    String? exceptDeviceId,
  }) async {
    final localIdentity = await identity.load();
    final seq = ++_outgoingSequence;
    final msgId = '${localIdentity.deviceId}:$seq';
    _mesh.markSeen(msgId);
    final full = <String, dynamic>{
      ...message,
      'originDeviceId': localIdentity.deviceId,
      'sequence': seq,
      'msgId': msgId,
      'ttl': meshEnabled ? _mesh.maxHops : 1,
    };
    final encoded = jsonEncode(full);
    for (final peerId in _directPeerIds()) {
      if (peerId == exceptDeviceId) continue;
      await _sendToDirectPeer(peerId, full, encoded: encoded);
    }
  }

  /// Clock sync for Listen together: NTP-style ping/pong over the Connect
  /// socket. Returns true when [message] was a clock message.
  Future<bool> _handleClockMessage(
    String deviceId,
    Map<String, dynamic> message,
  ) async {
    switch (message['type']) {
      case 'time_ping':
        final t0 = message['t0'];
        if (t0 is! num) return true;
        await _sendToDevice(deviceId, {
          'type': 'time_pong',
          't0': t0,
          't1': DateTime.now().millisecondsSinceEpoch,
        });
        return true;
      case 'time_pong':
        final t0 = (message['t0'] as num?)?.toInt();
        final t1 = (message['t1'] as num?)?.toInt();
        if (t0 == null || t1 == null || deviceId != activeDevice?.deviceId) {
          return true;
        }
        _clock.add(t0, t1, DateTime.now().millisecondsSinceEpoch);
        return true;
    }
    return false;
  }

  Future<void> _sendToDevice(
    String deviceId,
    Map<String, Object?> message,
  ) async {
    final localIdentity = await identity.load();
    final seq = ++_outgoingSequence;
    final msgId = '${localIdentity.deviceId}:$seq';
    _mesh.markSeen(msgId);
    final full = <String, dynamic>{
      ...message,
      'originDeviceId': localIdentity.deviceId,
      'targetDeviceId': deviceId,
      'sequence': seq,
      'msgId': msgId,
      'ttl': meshEnabled ? _mesh.maxHops : 1,
    };
    if (_hasDirectConnection(deviceId)) {
      await _sendToDirectPeer(deviceId, full);
      return;
    }
    if (meshEnabled) {
      final nextHop = _mesh.nextHopFor(
        deviceId,
        directPeerIds: _directPeerIds(),
      );
      if (nextHop != null) {
        await _sendToDirectPeer(nextHop, full);
      }
    }
  }

  void _updateClockSync() {
    final device = activeDevice;
    final supported = remoteSnapshot?.features.contains('clock') ?? false;
    final wantSync =
        device != null && (playAlong || zeroLatencySync) && supported;
    if (!wantSync) {
      _clockTimer?.cancel();
      _clockTimer = null;
      _clockTimerFast = false;
      return;
    }
    if (_clockTimer != null && _clockTimerFast == zeroLatencySync) return;
    _clockTimer?.cancel();
    _clockTimerFast = zeroLatencySync;
    final refreshInterval = zeroLatencySync
        ? const Duration(seconds: 5)
        : const Duration(seconds: 15);
    var sent = 0;
    void ping() {
      final target = activeDevice;
      if (target == null) return;
      sent++;
      unawaited(
        _sendToDevice(target.deviceId, {
          'type': 'time_ping',
          't0': DateTime.now().millisecondsSinceEpoch,
        }).catchError((Object _) {}),
      );
    }

    // A quick burst for a good first estimate, then a slow refresh. The
    // second ping of a pair finds the Wi-Fi radio already awake.
    ping();
    _clockTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (sent >= 8) {
        timer.cancel();
        _clockTimer = Timer.periodic(refreshInterval, (_) {
          ping();
          Future<void>.delayed(const Duration(milliseconds: 50), ping);
        });
        return;
      }
      ping();
    });
  }

  void _resetClockSync() {
    _clockTimer?.cancel();
    _clockTimer = null;
    _clockTimerFast = false;
    _clock.reset();
  }

  Future<void> _applyRemoteSnapshot(Map<String, dynamic> message) async {
    final snapshot = ConnectPlaybackSnapshot.fromJson(message);
    remoteSnapshot = snapshot;
    _updateClockSync();
    final wasRemoteUpdate = isRemoteUpdate;
    isRemoteUpdate = true;
    try {
      onRemoteSnapshot?.call(snapshot);
    } finally {
      isRemoteUpdate = wasRemoteUpdate;
    }
    notifyListeners();
  }

  static const _commandTypes = {
    'play',
    'pause',
    'toggle_play_pause',
    'seek',
    'next',
    'previous',
    'set_volume',
    'toggle_shuffle',
    'cycle_repeat',
    'play_queue',
    'jump_to_index',
    'add_to_queue',
    'remove_from_queue',
    'reorder_queue',
  };

  static Map<String, dynamic>? _decodeMessage(dynamic value) {
    if (value is! String || value.length > 2 * 1024 * 1024) return null;
    try {
      final decoded = jsonDecode(value);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }
}

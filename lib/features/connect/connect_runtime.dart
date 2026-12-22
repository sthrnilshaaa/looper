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
import 'package:looper_player/features/analyze/data/analytics_sync_service.dart';

import 'connect_discovery_service.dart';
import 'connect_pairing_service.dart';
import 'connect_peer.dart';
import 'connect_playback_protocol.dart';
import 'device_identity_service.dart';

class ConnectDeviceTarget {
  const ConnectDeviceTarget({
    required this.device,
    this.peer,
    this.isConnected = false,
  });

  final TrustedDevice device;
  final ConnectPeer? peer;
  final bool isConnected;

  bool get isAvailable => peer != null || isConnected;
}

class _ConnectPeerSession {
  _ConnectPeerSession({
    required this.device,
    required this.peer,
    required this.socket,
  });

  final TrustedDevice device;
  ConnectPeer peer;
  final ConnectWebSocketSession socket;
  StreamSubscription<dynamic>? subscription;
  Future<void> messageTail = Future<void>.value();
}

/// Persistent Connect listener, active controller target, and session router.
class ConnectRuntime extends ChangeNotifier {
  ConnectRuntime._() {
    pairing.onAuthenticatedMessage = _handleAuthenticatedMessage;
    pairing.onAuthenticatedSession = _sendInitialAuthenticatedState;
    pairing.onAuthenticatedDisconnected = (deviceId) {
      if (_peerSessions[deviceId]?.socket.isOpen != true) {
        AnalyticsSyncService.peerDisconnected(deviceId);
      }
    };
  }

  static final ConnectRuntime instance = ConnectRuntime._();
  static const _enabledKey = 'connect_enabled_v1';

  final DeviceIdentityService identity = DeviceIdentityService.instance;
  final ConnectPairingService pairing = ConnectPairingService.instance;
  final ConnectDiscoveryService discovery = ConnectDiscoveryService.instance;

  final Map<String, _ConnectPeerSession> _peerSessions = {};
  final Map<String, Future<_ConnectPeerSession?>> _connectingPeers = {};
  final Map<String, int> _reconnectAttempts = {};
  final Map<String, DateTime> _retryAfter = {};
  final Map<String, ConnectPeer> _latestPeers = {};
  final Set<String> _blockedControllers = {};
  final LinkedHashMap<String, ConnectTrackMedia> _trackMediaCache =
      LinkedHashMap<String, ConnectTrackMedia>();
  final Map<String, String> _sentMediaTrackByPeer = {};
  final Map<String, String> _requestedMedia = {};
  final Map<String, Future<void>> _mediaSends = {};
  String? _appliedRemoteMediaKey;
  Timer? _peerDiscoveryTimer;
  Timer? _startRetryTimer;
  Future<List<ConnectPeer>>? _peerScan;
  bool _scanningForPeers = false;
  bool _userSelectedLocal = false;
  bool _enabledRequested = false;
  bool _startComplete = false;
  int _startRetryAttempts = 0;
  int _connectionEpoch = 0;

  TrustedDevice? activeDevice;
  ConnectWebSocketSession? _targetSocket;
  List<ConnectDeviceTarget> _availableTargets = const [];
  ConnectPlaybackSnapshot? remoteSnapshot;
  String? lastError;
  bool isConnecting = false;
  bool isRemoteUpdate = false;
  int _outgoingSequence = 0;

  Future<void> Function(String sourceDeviceId, Map<String, dynamic> message)?
  onRemoteCommand;
  Future<void> Function(bool isRemoteTarget)? onTargetChanged;
  void Function(ConnectPlaybackSnapshot? snapshot)? onRemoteSnapshot;
  Map<String, Object?>? Function()? localSnapshotBuilder;
  Future<Map<String, Object?>?> Function(String trackKey)?
  localTrackMediaBuilder;
  bool Function()? localPlaybackIsPlaying;
  void Function(ConnectTrackMedia media)? onRemoteTrackMedia;

  bool get isEnabled => pairing.isRunning;
  bool get isEnabledRequested => _enabledRequested;
  bool get isControllingRemote => activeDevice != null;
  String? get activeDeviceId => activeDevice?.deviceId;
  String get activeDeviceName => activeDevice?.deviceName ?? 'This Device';
  List<ConnectDeviceTarget> get availableTargets => _availableTargets;

  /// Requests cursor-based analytics deltas from every live authenticated peer.
  Future<int> syncAnalyticsWithPeers() async {
    if (!isEnabled) {
      throw StateError('Looper Connect is not enabled.');
    }
    final peers = <String>{
      ...pairing.authenticatedDeviceIds,
      for (final entry in _peerSessions.entries)
        if (entry.value.socket.isOpen) entry.key,
    };
    if (peers.isEmpty) {
      throw StateError('No paired Looper Connect devices are connected.');
    }
    for (final deviceId in peers) {
      await _requestAnalyticsSync(deviceId, force: true);
    }
    return peers.length;
  }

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
  }

  Future<void> start() async {
    _enabledRequested = true;
    notifyListeners();
    _startRetryTimer?.cancel();
    _startRetryTimer = null;

    try {
      await LocalJsonStore.write(_enabledKey, true, throwOnError: true);
      LoggerHelper.write('Connect enable requested; saved $_enabledKey=true.');
      if (_startComplete) return;
      await _startServices();
    } catch (error, stack) {
      lastError = 'Waiting to start Looper Connect: $error';
      LoggerHelper.write(
        'Connect startup failed; the saved enabled preference is retained and '
        'startup will be retried.',
        error,
        stack,
      );
      _scheduleStartRetry();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> _startServices() async {
    if (!_enabledRequested || _startComplete) return;
    final startEpoch = _connectionEpoch;
    final deviceIdentity = await identity.load();
    if (!_enabledRequested || startEpoch != _connectionEpoch) return;
    final port = await pairing.start();
    if (!_enabledRequested || startEpoch != _connectionEpoch) {
      await pairing.stop();
      return;
    }
    await discovery.startAdvertising(identity: deviceIdentity, port: port);
    if (!_enabledRequested || startEpoch != _connectionEpoch) {
      await discovery.stop();
      await pairing.stop();
      return;
    }
    _startComplete = true;
    _startRetryAttempts = 0;
    _userSelectedLocal = false;
    _connectionEpoch++;
    _startPeerDiscovery();
    lastError = null;
    LoggerHelper.write('Connect started successfully on port $port.');
    notifyListeners();
  }

  void _scheduleStartRetry() {
    if (!_enabledRequested || _startRetryTimer?.isActive == true) return;
    final shift = _startRetryAttempts.clamp(0, 5).toInt();
    final seconds = math.min(60, 2 << shift).toInt();
    _startRetryAttempts++;
    _startRetryTimer = Timer(Duration(seconds: seconds), () async {
      _startRetryTimer = null;
      if (!_enabledRequested || _startComplete) return;
      try {
        await LocalJsonStore.write(_enabledKey, true, throwOnError: true);
        await _startServices();
      } catch (error, stack) {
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
    for (final deviceId in {
      ...pairing.authenticatedDeviceIds,
      ..._peerSessions.keys,
    }) {
      AnalyticsSyncService.peerDisconnected(deviceId);
    }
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
        _availableTargets = const [];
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
        'Connect restore checked $_enabledKey: ${savedValue == true}.',
      );
      if (savedValue != true) {
        _enabledRequested = false;
        return;
      }
      _enabledRequested = true;
      notifyListeners();
      await start();
    } catch (error, stack) {
      lastError = 'Waiting to start Looper Connect: $error';
      LoggerHelper.write(
        'Connect restore/start failed; $_enabledKey is not being cleared.',
        error,
        stack,
      );
      _scheduleStartRetry();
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
            !_shouldInitiate(localId, peer.deviceId) ||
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

  bool _shouldInitiate(String localDeviceId, String peerDeviceId) =>
      localDeviceId.compareTo(peerDeviceId) < 0;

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
      final session = _ConnectPeerSession(
        device: device,
        peer: peer,
        socket: socket,
      );
      _peerSessions[device.deviceId] = session;
      if (activeDevice?.deviceId == device.deviceId) {
        _targetSocket = socket;
        lastError = null;
      }
      session.subscription = socket.messages.listen(
        (message) {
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
      _reconnectAttempts.remove(device.deviceId);
      _retryAfter.remove(device.deviceId);
      _sendInitialStateToSession(session, localIdentity.deviceId);
      unawaited(
        _requestAnalyticsSync(device.deviceId, session: session).catchError((
          Object error,
          StackTrace stack,
        ) {
          return LoggerHelper.write(
            'Connect analytics sync request failed for ${device.deviceName}.',
            error,
            stack,
          );
        }),
      );
      socket.add(
        jsonEncode({
          'type': 'request_snapshot',
          'originDeviceId': localIdentity.deviceId,
        }),
      );
      notifyListeners();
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
    final snapshot = localSnapshotBuilder?.call();
    if (snapshot == null || !session.socket.isOpen) return;
    session.socket.add(
      jsonEncode({
        ...snapshot,
        'type': 'state_snapshot',
        'originDeviceId': localDeviceId,
        'sequence': ++_outgoingSequence,
      }),
    );
    final trackKey = _trackKeyFromSnapshot(snapshot);
    if (trackKey != null) {
      _sendTrackMediaInBackground(
        session.device.deviceId,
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
    final snapshot = localSnapshotBuilder?.call();
    if (snapshot != null) {
      final localIdentity = await identity.load();
      await pairing.sendToAuthenticatedDevice(deviceId, {
        ...snapshot,
        'type': 'state_snapshot',
        'originDeviceId': localIdentity.deviceId,
        'sequence': ++_outgoingSequence,
      });
      final trackKey = _trackKeyFromSnapshot(snapshot);
      if (trackKey != null) {
        _sendTrackMediaInBackground(deviceId, trackKey, force: forceMedia);
      }
    }
    await _requestAnalyticsSync(deviceId);
  }

  Future<void> _requestAnalyticsSync(
    String deviceId, {
    _ConnectPeerSession? session,
    bool force = false,
  }) async {
    final localDeviceId = (await identity.load()).deviceId;
    await AnalyticsSyncService.requestPeerDelta(
      localDeviceId,
      peerDeviceId: deviceId,
      force: force,
      send: (message) async {
        if (session?.socket.isOpen == true) {
          session!.socket.add(jsonEncode(message));
          return;
        }
        final sent = await pairing.trySendToAuthenticatedDevice(
          deviceId,
          message,
        );
        if (!sent) {
          throw StateError('The Looper Connect peer disconnected.');
        }
      },
    );
  }

  Future<void> _resendInitialStateToAuthenticatedPeers() async {
    if (!isEnabled || localSnapshotBuilder == null) return;
    final localId = (await identity.load()).deviceId;
    for (final session in _peerSessions.values.toList()) {
      _sendInitialStateToSession(session, localId, forceMedia: false);
    }
    for (final deviceId in pairing.authenticatedDeviceIds) {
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
      final localIdentity = await identity.load();
      final message = <String, Object?>{
        ...media,
        'type': 'track_media',
        'originDeviceId': localIdentity.deviceId,
        'sequence': ++_outgoingSequence,
      };
      final currentSession = session ?? _peerSessions[deviceId];
      if (currentSession?.socket.isOpen == true) {
        currentSession!.socket.add(jsonEncode(message));
      } else {
        await pairing.sendToAuthenticatedDevice(
          deviceId,
          Map<String, dynamic>.from(message),
        );
      }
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
    final localIdentity = await identity.load();
    final message = jsonEncode({
      'type': 'request_track_media',
      'trackKey': trackKey,
      'originDeviceId': localIdentity.deviceId,
      'sequence': ++_outgoingSequence,
    });
    final currentSession = session ?? _peerSessions[deviceId];
    if (currentSession?.socket.isOpen == true) {
      currentSession!.socket.add(message);
    } else {
      await pairing.sendToAuthenticatedDevice(deviceId, {
        'type': 'request_track_media',
        'trackKey': trackKey,
        'originDeviceId': localIdentity.deviceId,
        'sequence': _outgoingSequence,
      });
    }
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
    final type = message['type'];
    if (type == 'analytics_sync_request' || type == 'analytics_sync_delta') {
      await AnalyticsSyncService.handlePeerMessage(
        localDeviceId: (await identity.load()).deviceId,
        peerDeviceId: session.device.deviceId,
        message: message,
        send: (reply) async {
          if (!session.socket.isOpen) {
            throw StateError('The Looper Connect peer disconnected.');
          }
          session.socket.add(jsonEncode(reply));
        },
      );
      return;
    }
    if (type == 'request_snapshot') {
      final snapshot = localSnapshotBuilder?.call();
      if (snapshot != null) {
        final localIdentity = await identity.load();
        session.socket.add(
          jsonEncode({
            ...snapshot,
            'type': 'state_snapshot',
            'originDeviceId': localIdentity.deviceId,
            'sequence': ++_outgoingSequence,
          }),
        );
        final trackKey = _trackKeyFromSnapshot(snapshot);
        if (trackKey != null) {
          _sendTrackMediaInBackground(
            session.device.deviceId,
            trackKey,
            session: session,
          );
        }
      }
      return;
    }
    if (type == 'claim_control') {
      await _handleClaimControl(session.device.deviceId);
      final localIdentity = await identity.load();
      session.socket.add(
        jsonEncode({
          'type': 'command_result',
          'ok': true,
          'originDeviceId': localIdentity.deviceId,
          'sequence': ++_outgoingSequence,
          'snapshot': localSnapshotBuilder?.call(),
        }),
      );
      return;
    }
    if (type == 'release_control') {
      await _handleReleaseControl(session.device.deviceId);
      return;
    }
    if (type == 'request_track_media') {
      final trackKey = message['trackKey'];
      if (trackKey is String && trackKey.isNotEmpty) {
        _sendTrackMediaInBackground(
          session.device.deviceId,
          trackKey,
          session: session,
          force: true,
        );
      }
      return;
    }
    if (type == 'track_media') {
      await _receiveTrackMedia(session.device.deviceId, message);
      return;
    }
    if (_commandTypes.contains(type)) {
      final wasRemoteUpdate = isRemoteUpdate;
      isRemoteUpdate = true;
      Object? commandError;
      try {
        if (_blockedControllers.contains(session.device.deviceId)) {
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
        await handler(session.device.deviceId, message);
      } catch (error) {
        commandError = error;
      } finally {
        isRemoteUpdate = wasRemoteUpdate;
      }
      final localIdentity = await identity.load();
      final snapshot = localSnapshotBuilder?.call();
      session.socket.add(
        jsonEncode({
          'type': 'command_result',
          'ok': commandError == null,
          'originDeviceId': localIdentity.deviceId,
          'sequence': ++_outgoingSequence,
          if (commandError != null) 'error': commandError.toString(),
          'snapshot': snapshot,
        }),
      );
      if (commandError == null) {
        await _broadcastSnapshotToOthers(session.device.deviceId);
      }
      return;
    }
    if (type == 'state_snapshot') {
      final snapshot = ConnectPlaybackSnapshot.fromJson(message);
      if (activeDevice?.deviceId == session.device.deviceId) {
        await _applyRemoteSnapshot(message);
        _syncRemoteTrackMedia(
          session.device.deviceId,
          snapshot,
          session: session,
        );
      } else if (_canAutoAttach(
        snapshot,
        sourceDeviceId: session.device.deviceId,
      )) {
        await _autoAttachRemoteTarget(session.device, session.socket, snapshot);
      }
    } else if (message['type'] == 'command_result' &&
        activeDevice?.deviceId == session.device.deviceId) {
      if (message['ok'] == false) {
        lastError = message['error'] as String? ?? 'Remote command failed.';
        notifyListeners();
      } else if (message['snapshot'] is Map) {
        final snapshot = Map<String, dynamic>.from(message['snapshot'] as Map)
          ..['type'] = 'state_snapshot';
        await _applyRemoteSnapshot(snapshot);
        _syncRemoteTrackMedia(
          session.device.deviceId,
          ConnectPlaybackSnapshot.fromJson(snapshot),
          session: session,
        );
      }
    }
  }

  bool _canAutoAttach(
    ConnectPlaybackSnapshot snapshot, {
    String? sourceDeviceId,
  }) =>
      snapshot.isPlaying &&
      activeDevice == null &&
      !_userSelectedLocal &&
      (sourceDeviceId == null ||
          !_blockedControllers.contains(sourceDeviceId)) &&
      localPlaybackIsPlaying?.call() != true;

  Future<void> _autoAttachRemoteTarget(
    TrustedDevice device,
    ConnectWebSocketSession? socket,
    ConnectPlaybackSnapshot snapshot,
  ) async {
    if (!_canAutoAttach(snapshot, sourceDeviceId: device.deviceId)) return;
    activeDevice = device;
    _targetSocket = socket;
    remoteSnapshot = snapshot;
    await onTargetChanged?.call(true);
    onRemoteSnapshot?.call(snapshot);
    _syncRemoteTrackMedia(
      device.deviceId,
      snapshot,
      session: _peerSessions[device.deviceId],
    );
    notifyListeners();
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
    AnalyticsSyncService.peerDisconnected(session.device.deviceId);
    _peerSessions.remove(session.device.deviceId);
    _sentMediaTrackByPeer.remove(session.device.deviceId);
    _requestedMedia.remove(session.device.deviceId);
    final attempts = (_reconnectAttempts[session.device.deviceId] ?? 0) + 1;
    _reconnectAttempts[session.device.deviceId] = attempts;
    final shift = (attempts - 1).clamp(0, 6).toInt();
    final seconds = math.min(60, 1 << shift).toInt();
    _retryAfter[session.device.deviceId] = DateTime.now().add(
      Duration(seconds: seconds),
    );
    if (activeDevice?.deviceId == session.device.deviceId) {
      _targetSocket = null;
      if (!pairing.hasAuthenticatedDevice(session.device.deviceId)) {
        lastError = error == null
            ? 'The selected Looper Connect device disconnected; reconnecting…'
            : 'The selected Looper Connect device disconnected; reconnecting: $error';
      }
    }
    notifyListeners();
  }

  Future<void> _disconnectAllPeerSessions() async {
    final sessions = _peerSessions.values.toList();
    _peerSessions.clear();
    for (final session in sessions) {
      AnalyticsSyncService.peerDisconnected(session.device.deviceId);
      await session.subscription?.cancel();
      await session.socket.close();
    }
  }

  Future<List<ConnectDeviceTarget>> discoverTrustedTargets({
    Duration duration = const Duration(seconds: 4),
  }) async {
    final trusted = await DbService.withRecovery<List<TrustedDevice>>(
      operation: 'loading paired devices',
      action: (database) => database.trustedDevices.where().findAll(),
    );
    final discovered = await _scanPeers(duration);
    final peerById = {for (final peer in discovered) peer.deviceId: peer};
    final trustedById = {for (final device in trusted) device.deviceId: device};
    final localId = (await identity.load()).deviceId;
    for (final peer in discovered) {
      _latestPeers[peer.deviceId] = peer;
      final device = trustedById[peer.deviceId];
      if (device != null &&
          _shouldInitiate(localId, peer.deviceId) &&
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
    _availableTargets = [
      for (final device in trusted)
        ConnectDeviceTarget(
          device: device,
          peer:
              peerById[device.deviceId] ??
              _peerSessions[device.deviceId]?.peer ??
              _latestPeers[device.deviceId],
          isConnected:
              pairing.hasAuthenticatedDevice(device.deviceId) ||
              _peerSessions[device.deviceId]?.socket.isOpen == true,
        ),
    ];
    notifyListeners();
    return _availableTargets;
  }

  Future<void> selectLocal({bool notifyPeers = true}) async {
    final wasRemote = isControllingRemote;
    _userSelectedLocal = true;
    _appliedRemoteMediaKey = null;
    if (notifyPeers) {
      _blockedControllers
        ..addAll(pairing.authenticatedDeviceIds)
        ..addAll(_peerSessions.keys);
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
      await _broadcastControlMessage('release_control');
    }
    activeDevice = null;
    _targetSocket = null;
    remoteSnapshot = null;
    lastError = null;
    if (wasRemote) await onTargetChanged?.call(false);
    notifyListeners();
  }

  Future<void> _broadcastControlMessage(
    String type, {
    String? exceptDeviceId,
  }) async {
    final localIdentity = await identity.load();
    final message = <String, dynamic>{
      'type': type,
      'originDeviceId': localIdentity.deviceId,
      'sequence': ++_outgoingSequence,
    };
    await pairing.broadcastToAuthenticatedPeers(
      message,
      exceptDeviceId: exceptDeviceId,
    );
    final encoded = jsonEncode(message);
    for (final entry in _peerSessions.entries) {
      if (entry.key != exceptDeviceId && entry.value.socket.isOpen) {
        entry.value.socket.add(encoded);
      }
    }
  }

  Future<void> _handleClaimControl(String sourceDeviceId) async {
    _blockedControllers.remove(sourceDeviceId);
    final previousTargetId = activeDevice?.deviceId;
    if (previousTargetId != null) {
      if (previousTargetId != sourceDeviceId) {
        _blockedControllers.add(previousTargetId);
        await _sendControlMessageTo(previousTargetId, 'release_control');
      }
      await selectLocal(notifyPeers: false);
    }
    _userSelectedLocal = true;
  }

  Future<void> _handleReleaseControl(String sourceDeviceId) async {
    _blockedControllers.add(sourceDeviceId);
    if (activeDevice?.deviceId == sourceDeviceId) {
      await selectLocal(notifyPeers: false);
    }
  }

  Future<void> _sendControlMessageTo(String deviceId, String type) async {
    final localIdentity = await identity.load();
    final message = <String, dynamic>{
      'type': type,
      'originDeviceId': localIdentity.deviceId,
      'sequence': ++_outgoingSequence,
    };
    final session = _peerSessions[deviceId]?.socket;
    if (session?.isOpen == true) {
      session!.add(jsonEncode(message));
    } else {
      await pairing.sendToAuthenticatedDevice(deviceId, message);
    }
  }

  Future<void> selectTarget(ConnectDeviceTarget target) async {
    final peer = target.peer;
    final existingSession = _peerSessions[target.device.deviceId];
    final existing = existingSession?.socket.isOpen == true
        ? existingSession
        : null;
    final inbound = pairing.hasAuthenticatedDevice(target.device.deviceId);
    if (peer == null && existing == null && !inbound) {
      throw StateError('${target.device.deviceName} is not available nearby.');
    }
    if (activeDevice?.deviceId == target.device.deviceId &&
        (existing?.socket.isOpen == true || inbound)) {
      return;
    }

    isConnecting = true;
    lastError = null;
    final wasRemote = isControllingRemote;
    notifyListeners();
    try {
      final localId = (await identity.load()).deviceId;
      final session =
          existing ??
          (inbound
              ? null
              : _shouldInitiate(localId, target.device.deviceId)
              ? await _connectTrustedPeer(
                  target.device,
                  peer!,
                  ignoreBackoff: true,
                )
              : await _waitForPeerSession(target.device.deviceId));
      final inboundAlreadyAuthenticated = pairing.hasAuthenticatedDevice(
        target.device.deviceId,
      );
      if ((session == null || !session.socket.isOpen) &&
          !inboundAlreadyAuthenticated) {
        throw StateError(
          'Waiting for the paired device to establish its Connect session timed out.',
        );
      }
      _userSelectedLocal = false;
      _appliedRemoteMediaKey = null;
      _requestedMedia.remove(target.device.deviceId);
      final previousTargetId = activeDevice?.deviceId;
      if (previousTargetId != null &&
          previousTargetId != target.device.deviceId) {
        _blockedControllers.add(previousTargetId);
        await _sendControlMessageTo(previousTargetId, 'release_control');
      }
      _targetSocket = session?.socket;
      activeDevice = target.device;
      remoteSnapshot = null;
      if (!wasRemote) await onTargetChanged?.call(true);
      onRemoteSnapshot?.call(null);
      final claim = <String, dynamic>{
        'type': 'claim_control',
        'originDeviceId': localId,
      };
      final request = <String, dynamic>{
        'type': 'request_snapshot',
        'originDeviceId': localId,
      };
      if (session?.socket.isOpen == true) {
        session!.socket
          ..add(jsonEncode(claim))
          ..add(jsonEncode(request));
      } else {
        await pairing.sendToAuthenticatedDevice(target.device.deviceId, claim);
        await pairing.sendToAuthenticatedDevice(
          target.device.deviceId,
          request,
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
    final socket = _targetSocket;
    final active = activeDevice;
    if (active == null) {
      throw StateError('The selected Looper Connect device is disconnected.');
    }
    final localIdentity = await identity.load();
    final message = <String, dynamic>{
      ...arguments,
      'type': command,
      'originDeviceId': localIdentity.deviceId,
      'sequence': ++_outgoingSequence,
    };
    if (socket?.isOpen == true) {
      socket!.add(jsonEncode(message));
      return;
    }
    if (pairing.hasAuthenticatedDevice(active.deviceId)) {
      await pairing.sendToAuthenticatedDevice(active.deviceId, message);
      return;
    }
    lastError = 'The selected Looper Connect device is offline; reconnecting.';
    notifyListeners();
    throw StateError('The selected Looper Connect device is disconnected.');
  }

  Future<void> broadcastPlaybackSnapshot(Map<String, Object?> snapshot) async {
    if (isRemoteUpdate ||
        !isEnabled ||
        (!pairing.hasAuthenticatedPeers && _peerSessions.isEmpty)) {
      return;
    }
    final localIdentity = await identity.load();
    final message = <String, Object?>{
      ...snapshot,
      'type': 'state_snapshot',
      'originDeviceId': localIdentity.deviceId,
      'sequence': ++_outgoingSequence,
    };
    await pairing.broadcastToAuthenticatedPeers(message);
    final encoded = jsonEncode(message);
    for (final session in _peerSessions.values) {
      if (session.socket.isOpen) session.socket.add(encoded);
    }
    final trackKey = _trackKeyFromSnapshot(snapshot);
    if (trackKey != null) {
      _broadcastTrackMedia(trackKey);
    }
  }

  void _broadcastTrackMedia(String trackKey) {
    final peerIds = <String>{
      ...pairing.authenticatedDeviceIds,
      ..._peerSessions.keys,
    };
    for (final deviceId in peerIds) {
      _sendTrackMediaInBackground(deviceId, trackKey);
    }
  }

  Future<void> _broadcastSnapshotToOthers(String exceptDeviceId) async {
    final snapshot = localSnapshotBuilder?.call();
    if (snapshot == null) return;
    final localIdentity = await identity.load();
    final message = <String, Object?>{
      ...snapshot,
      'type': 'state_snapshot',
      'originDeviceId': localIdentity.deviceId,
      'sequence': ++_outgoingSequence,
    };
    await pairing.broadcastToAuthenticatedPeers(
      message,
      exceptDeviceId: exceptDeviceId,
    );
    final encoded = jsonEncode(message);
    for (final entry in _peerSessions.entries) {
      if (entry.key != exceptDeviceId && entry.value.socket.isOpen) {
        entry.value.socket.add(encoded);
      }
    }
    final trackKey = _trackKeyFromSnapshot(snapshot);
    if (trackKey != null) {
      final peerIds = <String>{
        ...pairing.authenticatedDeviceIds,
        ..._peerSessions.keys,
      }..remove(exceptDeviceId);
      for (final deviceId in peerIds) {
        _sendTrackMediaInBackground(deviceId, trackKey);
      }
    }
  }

  Future<void> _handleAuthenticatedMessage(
    String sourceDeviceId,
    Map<String, dynamic> message,
  ) async {
    final type = message['type'];
    if (type == 'analytics_sync_request' || type == 'analytics_sync_delta') {
      await AnalyticsSyncService.handlePeerMessage(
        localDeviceId: (await identity.load()).deviceId,
        peerDeviceId: sourceDeviceId,
        message: message,
        send: (reply) async {
          final sent = await pairing.trySendToAuthenticatedDevice(
            sourceDeviceId,
            reply,
          );
          if (!sent) {
            throw StateError('The Looper Connect peer disconnected.');
          }
        },
      );
      return;
    }
    if (type == 'request_snapshot') {
      final snapshot = localSnapshotBuilder?.call();
      if (snapshot != null) {
        final localIdentity = await identity.load();
        await pairing.sendToAuthenticatedDevice(sourceDeviceId, {
          ...snapshot,
          'type': 'state_snapshot',
          'originDeviceId': localIdentity.deviceId,
          'sequence': ++_outgoingSequence,
        });
        final trackKey = _trackKeyFromSnapshot(snapshot);
        if (trackKey != null) {
          _sendTrackMediaInBackground(sourceDeviceId, trackKey);
        }
      }
      return;
    }

    if (type == 'request_track_media') {
      final trackKey = message['trackKey'];
      if (trackKey is String && trackKey.isNotEmpty) {
        _sendTrackMediaInBackground(sourceDeviceId, trackKey, force: true);
      }
      return;
    }

    if (type == 'track_media') {
      await _receiveTrackMedia(sourceDeviceId, message);
      return;
    }

    if (type == 'claim_control') {
      await _handleClaimControl(sourceDeviceId);
      final localIdentity = await identity.load();
      await pairing.sendToAuthenticatedDevice(sourceDeviceId, {
        'type': 'command_result',
        'ok': true,
        'originDeviceId': localIdentity.deviceId,
        'sequence': ++_outgoingSequence,
        'snapshot': localSnapshotBuilder?.call(),
      });
      return;
    }

    if (type == 'release_control') {
      await _handleReleaseControl(sourceDeviceId);
      return;
    }

    if (type == 'state_snapshot') {
      final snapshot = ConnectPlaybackSnapshot.fromJson(message);
      if (sourceDeviceId == activeDevice?.deviceId) {
        await _applyRemoteSnapshot(message);
        _syncRemoteTrackMedia(sourceDeviceId, snapshot);
      } else if (_canAutoAttach(snapshot, sourceDeviceId: sourceDeviceId)) {
        final device = await _findTrustedDevice(sourceDeviceId);
        if (device != null) {
          await _autoAttachRemoteTarget(
            device,
            _peerSessions[sourceDeviceId]?.socket,
            snapshot,
          );
        }
      }
      return;
    }

    if (type == 'command_result' && sourceDeviceId == activeDevice?.deviceId) {
      if (message['ok'] == false) {
        lastError = message['error'] as String? ?? 'Remote command failed.';
        notifyListeners();
      } else if (message['snapshot'] is Map) {
        final snapshot = Map<String, dynamic>.from(message['snapshot'] as Map)
          ..['type'] = 'state_snapshot';
        await _applyRemoteSnapshot(snapshot);
        _syncRemoteTrackMedia(
          sourceDeviceId,
          ConnectPlaybackSnapshot.fromJson(snapshot),
        );
      }
      return;
    }

    if (_commandTypes.contains(type)) {
      final wasRemoteUpdate = isRemoteUpdate;
      isRemoteUpdate = true;
      Object? commandError;
      try {
        if (_blockedControllers.contains(sourceDeviceId)) {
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
        await handler(sourceDeviceId, message);
      } catch (error) {
        commandError = error;
      } finally {
        isRemoteUpdate = wasRemoteUpdate;
      }

      final localIdentity = await identity.load();
      if (commandError != null) {
        await pairing.sendToAuthenticatedDevice(sourceDeviceId, {
          'type': 'command_result',
          'ok': false,
          'originDeviceId': localIdentity.deviceId,
          'sequence': ++_outgoingSequence,
          'error': commandError.toString(),
        });
      } else {
        final snapshot = localSnapshotBuilder?.call();
        await pairing.sendToAuthenticatedDevice(sourceDeviceId, {
          'type': 'command_result',
          'ok': true,
          'originDeviceId': localIdentity.deviceId,
          'sequence': ++_outgoingSequence,
          'snapshot': snapshot,
        });
      }
      await _broadcastSnapshotToOthers(sourceDeviceId);
      return;
    }

    await pairing.sendToAuthenticatedDevice(sourceDeviceId, {
      'type': 'command_result',
      'ok': false,
      'error': 'Unsupported Connect message.',
    });
  }

  Future<void> _applyRemoteSnapshot(Map<String, dynamic> message) async {
    final snapshot = ConnectPlaybackSnapshot.fromJson(message);
    remoteSnapshot = snapshot;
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

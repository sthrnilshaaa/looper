import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/utils/logger_helper.dart';

import 'connect_media_share.dart';
import 'connect_peer.dart';
import 'device_identity_service.dart';

/// An authenticated link to a paired device: a WebSocket on the local
/// network.
abstract class ConnectSessionChannel {
  Stream<dynamic> get messages;
  bool get isOpen;

  void add(Object? message);

  Future<void> close([int? code, String? reason]);
}

/// An authenticated WebSocket session whose underlying socket has exactly one
/// listener for the entire handshake and message lifetime.
class ConnectWebSocketSession implements ConnectSessionChannel {
  const ConnectWebSocketSession._(this._socket, this._pump);

  final WebSocket _socket;
  final _WebSocketMessagePump _pump;

  @override
  Stream<dynamic> get messages => _pump.messages;
  @override
  bool get isOpen => _socket.readyState == WebSocket.open;

  @override
  void add(Object? message) => _socket.add(message);

  @override
  Future<void> close([int? code, String? reason]) =>
      _pump.close(code: code, reason: reason);
}

/// Multiplexes handshake reads and post-auth messages over one WebSocket
/// subscription. The single-subscription output stream buffers messages until
/// the authenticated-session owner starts listening.
class _WebSocketMessagePump {
  _WebSocketMessagePump(this.socket) {
    _socketSubscription = socket.listen(
      _onData,
      onError: _onError,
      onDone: _onDone,
      cancelOnError: true,
    );
  }

  final WebSocket socket;
  final StreamController<dynamic> _messages = StreamController<dynamic>();
  final Queue<dynamic> _buffered = Queue<dynamic>();
  final Queue<Completer<dynamic>> _waiters = Queue<Completer<dynamic>>();
  late final StreamSubscription<dynamic> _socketSubscription;

  bool _forwarding = false;
  bool _closed = false;

  Stream<dynamic> get messages => _messages.stream;

  Future<dynamic> next() {
    if (_forwarding) {
      return Future<dynamic>.error(
        StateError('Handshake reads ended when forwarding started.'),
      );
    }
    if (_buffered.isNotEmpty) {
      return Future<dynamic>.value(_buffered.removeFirst());
    }
    if (_closed) {
      return Future<dynamic>.error(
        StateError('The authenticated WebSocket is closed.'),
      );
    }
    final waiter = Completer<dynamic>();
    _waiters.addLast(waiter);
    return waiter.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {
        _waiters.remove(waiter);
        throw TimeoutException('Timed out waiting for a WebSocket message.');
      },
    );
  }

  Stream<dynamic> startForwarding() {
    if (_forwarding) {
      throw StateError('WebSocket message forwarding already started.');
    }
    _forwarding = true;
    while (_buffered.isNotEmpty) {
      _messages.add(_buffered.removeFirst());
    }
    if (_closed && !_messages.isClosed) {
      unawaited(_messages.close());
    }
    return _messages.stream;
  }

  void _onData(dynamic message) {
    if (_forwarding) {
      _messages.add(message);
      return;
    }
    if (_waiters.isNotEmpty) {
      _waiters.removeFirst().complete(message);
    } else {
      _buffered.addLast(message);
    }
  }

  void _onError(Object error, StackTrace stack) {
    _finish(error, stack);
  }

  void _onDone() {
    _finish(StateError('The authenticated WebSocket was closed.'));
  }

  void _finish(Object error, [StackTrace? stack]) {
    if (_closed) return;
    _closed = true;
    while (_waiters.isNotEmpty) {
      final waiter = _waiters.removeFirst();
      if (!waiter.isCompleted) waiter.completeError(error, stack);
    }
    if (!_messages.isClosed) {
      if (_forwarding) _messages.addError(error, stack);
      unawaited(_messages.close());
    }
  }

  Future<void> close({int? code, String? reason}) async {
    try {
      await socket.close(code, reason);
    } finally {
      _finish(StateError('The authenticated WebSocket was closed.'));
      await _socketSubscription.cancel();
    }
  }
}

/// Local HTTP/WebSocket server and one-time PIN pairing protocol.
class ConnectPairingService {
  ConnectPairingService._();

  static final ConnectPairingService instance = ConnectPairingService._();

  final DeviceIdentityService _identityService = DeviceIdentityService.instance;
  final Random _random = Random.secure();
  final Set<WebSocket> _sockets = {};
  final Map<WebSocket, String> _authenticatedSockets = {};
  final Map<WebSocket, Future<void>> _authenticatedMessageTails = {};
  final Map<String, List<DateTime>> _attemptsByAddress = {};

  Future<void> Function(String deviceId, Map<String, dynamic> message)?
  onAuthenticatedMessage;
  Future<void> Function(String deviceId)? onAuthenticatedSession;
  void Function(String deviceId)? onAuthenticatedSessionClosed;
  void Function()? onTrustedDevicesChanged;

  /// Anything arrived from a device linked to this one's server.
  void Function(String deviceId)? onHeard;

  HttpServer? _server;
  StreamSubscription<HttpRequest>? _requests;
  String? _pin;
  DateTime? _pinExpiresAt;
  bool _pairingInProgress = false;

  int get port => _server?.port ?? 0;
  String? get pin => _pin;
  DateTime? get pinExpiresAt => _pinExpiresAt;
  bool get isRunning => _server != null;
  bool get hasAuthenticatedPeers => _authenticatedSockets.isNotEmpty;
  Set<String> get authenticatedDeviceIds =>
      _authenticatedSockets.values.toSet();
  bool hasAuthenticatedDevice(String deviceId) =>
      _authenticatedSockets.values.contains(deviceId);

  Future<int> start() async {
    if (_server != null) return port;
    await _identityService.load();
    final server = await bind();
    _server = server;
    _requests = server.listen(
      (request) => unawaited(_handleRequest(request)),
      onError: (_) {},
    );
    rotatePin();
    await ConnectMediaShare.instance.start(server.port);
    return server.port;
  }

  /// On a computer always the same port, so its firewall can allow it.
  static const desktopPort = 28732;

  @visibleForTesting
  static Future<HttpServer> bind() async {
    if (!Platform.isAndroid) {
      try {
        return await HttpServer.bind(InternetAddress.anyIPv4, desktopPort);
      } on SocketException catch (error) {
        LoggerHelper.write('Connect: port $desktopPort is taken', error);
      }
    }
    return HttpServer.bind(InternetAddress.anyIPv4, 0);
  }

  void rotatePin() {
    _pin = _random.nextInt(1000000).toString().padLeft(6, '0');
    _pinExpiresAt = DateTime.now().add(const Duration(minutes: 5));
  }

  Future<Map<String, Object>> pairingQrPayload() async {
    final identity = await _identityService.load();
    if (!isRunning) {
      throw StateError('Enable Looper Connect before showing a pairing code.');
    }
    final host = await ConnectMediaShare.lanAddress() ?? Platform.localHostname;
    return {
      'deviceId': identity.deviceId,
      'name': identity.name,
      'platform': identity.platform,
      'host': host,
      'port': port,
      'pin': pin ?? '',
      'pubKey': identity.publicKeyBase64,
    };
  }

  Future<TrustedDevice> pairWithPeer({
    required ConnectPeer peer,
    required String pin,
  }) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw const FormatException('Enter a 6-digit PIN.');
    }
    final identity = await _identityService.load();
    final socket = await WebSocket.connect(
      Uri(
        scheme: 'ws',
        host: peer.host,
        port: peer.port,
        path: '/pair',
      ).toString(),
    ).timeout(const Duration(seconds: 10));
    socket.pingInterval = const Duration(seconds: 20);
    final iterator = StreamIterator<dynamic>(socket);
    try {
      socket.add(
        jsonEncode({
          'type': 'hello',
          'deviceId': identity.deviceId,
          'name': identity.name,
          'platform': identity.platform,
          'ed25519PublicKey': identity.publicKeyBase64,
          'x25519PublicKey': identity.exchangePublicKeyBase64,
          'pin': pin,
        }),
      );
      final challengeData = await _nextMessage(iterator, socket: socket);
      if (challengeData['type'] != 'challenge') {
        throw const FormatException('The device rejected the pairing request.');
      }

      final serverId = _string(challengeData, 'deviceId');
      final serverName = _string(challengeData, 'name');
      final serverPlatform = _string(challengeData, 'platform');
      final serverEdKey = _string(challengeData, 'ed25519PublicKey');
      final serverXKey = _string(challengeData, 'x25519PublicKey');
      final nonce = _string(challengeData, 'nonce');
      if (serverId != peer.deviceId || serverEdKey != peer.publicKeyBase64) {
        throw const FormatException('The discovered device identity changed.');
      }
      final transcript = _pairTranscript(
        nonce: nonce,
        serverId: serverId,
        clientId: identity.deviceId,
        serverEdKey: serverEdKey,
        clientEdKey: identity.publicKeyBase64,
        serverXKey: serverXKey,
        clientXKey: identity.exchangePublicKeyBase64,
      );
      final serverSignature = _decodeBase64(
        _string(challengeData, 'signature'),
      );
      if (!await DeviceIdentityService.verifySignature(
        publicKeyBase64: peer.publicKeyBase64,
        message: transcript,
        signatureBytes: serverSignature,
      )) {
        throw const FormatException('Could not authenticate the device.');
      }
      socket.add(
        jsonEncode({
          'type': 'prove',
          'deviceId': identity.deviceId,
          'signature': base64Encode(await _identityService.sign(transcript)),
        }),
      );
      final result = await _nextMessage(iterator, socket: socket);
      if (result['type'] != 'paired') {
        throw const FormatException('The device could not complete pairing.');
      }

      final secret = await _identityService.deriveSharedSecret(
        remotePublicKeyBase64: serverXKey,
        nonce: _decodeBase64(nonce),
        context: _sharedSecretContext(identity.deviceId, serverId),
      );
      final device = TrustedDevice()
        ..deviceId = serverId
        ..deviceName = serverName
        ..platform = serverPlatform
        ..publicKeyBase64 = serverEdKey
        ..sharedSecretBase64 = base64Encode(secret)
        ..pairedAt = DateTime.now()
        ..lastSeenAt = DateTime.now();
      await _saveTrustedDevice(device);
      onTrustedDevicesChanged?.call();
      return device;
    } finally {
      await iterator.cancel();
      await socket.close();
    }
  }

  /// Opens a WebSocket only after verifying the remote device's signed
  /// challenge and proving this installation's own trusted identity.
  Future<ConnectWebSocketSession> connectTrustedDevice({
    required ConnectPeer peer,
    required String localDeviceId,
  }) async {
    final trusted = await _findTrustedDevice(peer.deviceId);
    if (trusted == null) {
      throw StateError('This device is not paired.');
    }
    final identity = await _identityService.load();
    if (identity.deviceId != localDeviceId) {
      throw StateError('The local device identity has changed.');
    }

    final socket = await WebSocket.connect(
      Uri(
        scheme: 'ws',
        host: peer.host,
        port: peer.port,
        path: '/ws',
        queryParameters: {'deviceId': localDeviceId},
      ).toString(),
    ).timeout(const Duration(seconds: 10));
    socket.pingInterval = const Duration(seconds: 20);
    final pump = _WebSocketMessagePump(socket);
    try {
      final challengeData = await _nextPumpedMessage(pump);
      if (challengeData['type'] != 'challenge') {
        throw const FormatException('The remote device rejected this socket.');
      }
      final remoteId = _string(challengeData, 'deviceId');
      final nonce = _string(challengeData, 'nonce');
      final remoteSignature = _decodeBase64(
        _string(challengeData, 'signature'),
      );
      final serverMessage = utf8.encode(
        'looper-connect-ws-server-v1|$nonce|$remoteId|$localDeviceId',
      );
      if (remoteId != peer.deviceId ||
          !await DeviceIdentityService.verifySignature(
            publicKeyBase64: trusted.publicKeyBase64,
            message: serverMessage,
            signatureBytes: remoteSignature,
          )) {
        throw const FormatException('The remote device identity is invalid.');
      }

      final clientMessage = utf8.encode(
        'looper-connect-ws-client-v1|$nonce|$localDeviceId|$remoteId',
      );
      socket.add(
        jsonEncode({
          'type': 'auth',
          'deviceId': localDeviceId,
          'signature': base64Encode(await _identityService.sign(clientMessage)),
        }),
      );
      final response = await _nextPumpedMessage(pump);
      if (response['type'] != 'auth_ok') {
        throw const FormatException('The remote device did not authenticate.');
      }
      pump.startForwarding();
      return ConnectWebSocketSession._(socket, pump);
    } catch (_) {
      await pump.close();
      rethrow;
    }
  }

  /// Closes the links of a device that went silent. They count as gone at
  /// once: closing a dead socket takes seconds.
  void dropDevice(String deviceId) {
    for (final socket in _authenticatedSockets.keys.toList()) {
      if (_authenticatedSockets[socket] != deviceId) continue;
      _authenticatedSockets.remove(socket);
      unawaited(
        socket
            .close(WebSocketStatus.goingAway, 'No sign of life')
            .catchError((Object _) {}),
      );
    }
  }

  Future<void> sendToAuthenticatedDevice(
    String deviceId,
    Map<String, dynamic> message,
  ) async {
    for (final entry in _authenticatedSockets.entries) {
      if (entry.value == deviceId && entry.key.readyState == WebSocket.open) {
        entry.key.add(jsonEncode(message));
        return;
      }
    }
  }

  Future<void> broadcastToAuthenticatedPeers(
    Map<String, dynamic> message, {
    String? exceptDeviceId,
  }) async {
    final encoded = jsonEncode(message);
    for (final entry in _authenticatedSockets.entries.toList()) {
      if (entry.value == exceptDeviceId ||
          entry.key.readyState != WebSocket.open) {
        continue;
      }
      entry.key.add(encoded);
    }
  }

  Future<void> stop() async {
    _pin = null;
    _pinExpiresAt = null;
    await _requests?.cancel();
    _requests = null;
    for (final socket in _sockets.toList()) {
      try {
        await socket.close(WebSocketStatus.goingAway, 'Connect disabled');
      } catch (_) {}
    }
    _sockets.clear();
    _authenticatedSockets.clear();
    _authenticatedMessageTails.clear();
    ConnectMediaShare.instance.stop();
    final server = _server;
    _server = null;
    await server?.close(force: true);
  }

  Future<void> _handleRequest(HttpRequest request) async {
    if (ConnectMediaShare.isRoute(request.uri.path)) {
      try {
        await ConnectMediaShare.instance.serve(request);
      } catch (_) {
        try {
          await request.response.close();
        } catch (_) {}
      }
      return;
    }
    if (!WebSocketTransformer.isUpgradeRequest(request)) {
      request.response
        ..statusCode = HttpStatus.badRequest
        ..write('WebSocket upgrade required');
      await request.response.close();
      return;
    }
    try {
      switch (request.uri.path) {
        case '/pair':
          await _handlePair(
            await WebSocketTransformer.upgrade(request),
            request,
          );
        case '/ws':
          final deviceId = request.uri.queryParameters['deviceId'];
          if (deviceId == null || await _findTrustedDevice(deviceId) == null) {
            request.response
              ..statusCode = HttpStatus.forbidden
              ..write('Not paired');
            await request.response.close();
            return;
          }
          await _handleAuthenticatedSocket(
            await WebSocketTransformer.upgrade(request),
            deviceId,
          );
        default:
          request.response
            ..statusCode = HttpStatus.notFound
            ..write('Not found');
          await request.response.close();
      }
    } catch (_) {
      // The request may already have been upgraded, in which case there is
      // no HTTP response to write. Client errors are handled by closing the
      // WebSocket with a policy error.
      try {
        await request.response.close();
      } catch (_) {}
    }
  }

  Future<void> _handlePair(WebSocket socket, HttpRequest request) async {
    _sockets.add(socket);
    final iterator = StreamIterator<dynamic>(socket);
    try {
      final remoteAddress =
          request.connectionInfo?.remoteAddress.address ?? 'unknown';
      if (!_allowPairAttempt(remoteAddress)) {
        await socket.close(WebSocketStatus.policyViolation, 'Try again later');
        return;
      }
      final hello = await _nextMessage(iterator);
      final identity = await _identityService.load();
      final clientId = _string(hello, 'deviceId');
      final clientName = _string(hello, 'name');
      final clientPlatform = _string(hello, 'platform');
      final clientEdKey = _string(hello, 'ed25519PublicKey');
      final clientXKey = _string(hello, 'x25519PublicKey');
      final presentedPin = _string(hello, 'pin');
      if (hello['type'] != 'hello' ||
          clientId == identity.deviceId ||
          clientName.length > 100 ||
          clientPlatform.length > 40 ||
          !_validPublicKey(clientEdKey) ||
          !_validPublicKey(clientXKey) ||
          _pairingInProgress) {
        await socket.close(WebSocketStatus.policyViolation, 'Pairing denied');
        return;
      }
      if (_pin == null ||
          _pinExpiresAt == null ||
          DateTime.now().isAfter(_pinExpiresAt!) ||
          presentedPin != _pin) {
        await socket.close(
          WebSocketStatus.policyViolation,
          'Wrong or expired PIN',
        );
        return;
      }

      _pairingInProgress = true;
      final nonce = base64Url.encode(_secureBytes(32));
      final transcript = _pairTranscript(
        nonce: nonce,
        serverId: identity.deviceId,
        clientId: clientId,
        serverEdKey: identity.publicKeyBase64,
        clientEdKey: clientEdKey,
        serverXKey: identity.exchangePublicKeyBase64,
        clientXKey: clientXKey,
      );
      socket.add(
        jsonEncode({
          'type': 'challenge',
          'deviceId': identity.deviceId,
          'name': identity.name,
          'platform': identity.platform,
          'ed25519PublicKey': identity.publicKeyBase64,
          'x25519PublicKey': identity.exchangePublicKeyBase64,
          'nonce': nonce,
          'signature': base64Encode(await _identityService.sign(transcript)),
        }),
      );
      final proof = await _nextMessage(iterator);
      final signature = _decodeBase64(_string(proof, 'signature'));
      if (proof['type'] != 'prove' ||
          proof['deviceId'] != clientId ||
          presentedPin != _pin ||
          _pinExpiresAt == null ||
          DateTime.now().isAfter(_pinExpiresAt!) ||
          !await DeviceIdentityService.verifySignature(
            publicKeyBase64: clientEdKey,
            message: transcript,
            signatureBytes: signature,
          )) {
        await socket.close(WebSocketStatus.policyViolation, 'Pairing denied');
        return;
      }

      final secret = await _identityService.deriveSharedSecret(
        remotePublicKeyBase64: clientXKey,
        nonce: _decodeBase64(nonce),
        context: _sharedSecretContext(identity.deviceId, clientId),
      );
      final now = DateTime.now();
      final trusted = TrustedDevice()
        ..deviceId = clientId
        ..deviceName = clientName
        ..platform = clientPlatform
        ..publicKeyBase64 = clientEdKey
        ..sharedSecretBase64 = base64Encode(secret)
        ..pairedAt = now
        ..lastSeenAt = now;
      await _saveTrustedDevice(trusted);
      socket.add(jsonEncode({'type': 'paired'}));
      onTrustedDevicesChanged?.call();
      // Consume a PIN only after the client proved possession of its signing
      // key and the trusted-device record has been persisted.
      _pin = null;
      _pinExpiresAt = null;
      rotatePin();
    } on TimeoutException {
      await socket.close(WebSocketStatus.goingAway, 'Pairing timed out');
    } catch (_) {
      try {
        await socket.close(WebSocketStatus.policyViolation, 'Pairing failed');
      } catch (_) {}
    } finally {
      _pairingInProgress = false;
      await iterator.cancel();
      _sockets.remove(socket);
      try {
        await socket.close();
      } catch (_) {}
    }
  }

  Future<void> _handleAuthenticatedSocket(
    WebSocket socket,
    String? deviceId,
  ) async {
    if (deviceId == null) {
      await socket.close(WebSocketStatus.policyViolation, 'Identity required');
      return;
    }
    final trusted = await _findTrustedDevice(deviceId);
    if (trusted == null) {
      await socket.close(WebSocketStatus.policyViolation, 'Not paired');
      return;
    }
    _sockets.add(socket);
    final pump = _WebSocketMessagePump(socket);
    var authenticated = false;
    try {
      final identity = await _identityService.load();
      final nonce = base64Url.encode(_secureBytes(32));
      final serverMessage = utf8.encode(
        'looper-connect-ws-server-v1|$nonce|${identity.deviceId}|$deviceId',
      );
      socket.add(
        jsonEncode({
          'type': 'challenge',
          'deviceId': identity.deviceId,
          'nonce': nonce,
          'signature': base64Encode(await _identityService.sign(serverMessage)),
        }),
      );
      final auth = await _nextPumpedMessage(pump);
      final clientMessage = utf8.encode(
        'looper-connect-ws-client-v1|$nonce|$deviceId|${identity.deviceId}',
      );
      if (auth['type'] != 'auth' ||
          auth['deviceId'] != deviceId ||
          !await DeviceIdentityService.verifySignature(
            publicKeyBase64: trusted.publicKeyBase64,
            message: clientMessage,
            signatureBytes: _decodeBase64(_string(auth, 'signature')),
          )) {
        await socket.close(
          WebSocketStatus.policyViolation,
          'Authentication failed',
        );
        return;
      }
      await DbService.withRecovery(
        operation: 'updating trusted-device activity',
        action: (database) => database.writeTxn(() async {
          trusted.lastSeenAt = DateTime.now();
          await database.trustedDevices.put(trusted);
        }),
      );
      socket.add(jsonEncode({'type': 'auth_ok'}));

      _authenticatedSockets[socket] = deviceId;
      authenticated = true;
      pump.startForwarding().listen(
        (message) {
          onHeard?.call(deviceId);
          final data = _decodeMessage(message);
          if (data == null) {
            unawaited(
              socket.close(WebSocketStatus.policyViolation, 'Invalid message'),
            );
          } else if (data['type'] == 'ping') {
            socket.add(jsonEncode({'type': 'pong'}));
          } else if (data['type'] == 'pong') {
            return;
          } else {
            final handler = onAuthenticatedMessage;
            if (handler == null) return;
            _authenticatedMessageTails[socket] =
                (_authenticatedMessageTails[socket] ?? Future<void>.value())
                    .then((_) => handler(deviceId, data))
                    .catchError((Object _) {});
          }
        },
        onDone: () {
          _authenticatedSockets.remove(socket);
          _authenticatedMessageTails.remove(socket);
          _sockets.remove(socket);
          onAuthenticatedSessionClosed?.call(deviceId);
        },
        onError: (_) {
          _authenticatedSockets.remove(socket);
          _authenticatedMessageTails.remove(socket);
          _sockets.remove(socket);
          onAuthenticatedSessionClosed?.call(deviceId);
        },
        cancelOnError: true,
      );
      final sessionHandler = onAuthenticatedSession;
      if (sessionHandler != null) {
        unawaited(sessionHandler(deviceId).catchError((Object _) {}));
      }
    } on TimeoutException {
      await socket.close(WebSocketStatus.goingAway, 'Authentication timed out');
    } catch (_) {
      try {
        await socket.close(
          WebSocketStatus.policyViolation,
          'Authentication failed',
        );
      } catch (_) {}
    } finally {
      if (!authenticated || socket.closeCode != null) {
        await pump.close();
        _authenticatedSockets.remove(socket);
        _sockets.remove(socket);
      }
    }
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

  Future<void> markSeen(Set<String> deviceIds, DateTime at) async {
    try {
      await DbService.withRecovery<void>(
        operation: 'updating when devices were last seen',
        action: (database) => database.writeTxn(() async {
          for (final device
              in await database.trustedDevices.where().findAll()) {
            if (!deviceIds.contains(device.deviceId)) continue;
            device.lastSeenAt = at;
            await database.trustedDevices.put(device);
          }
        }),
      );
    } catch (error, stack) {
      LoggerHelper.write('Connect: could not save last seen', error, stack);
    }
  }

  Future<void> _saveTrustedDevice(TrustedDevice device) async {
    await DbService.withRecovery<void>(
      operation: 'saving a trusted device',
      action: (database) async {
        await database.writeTxn(() async {
          // Linked again: it keeps its place in the device lists, which are
          // ordered by when a device was first paired.
          final known = await database.trustedDevices.where().findAll();
          for (final old in known) {
            if (old.deviceId == device.deviceId) device.pairedAt = old.pairedAt;
          }
          await database.trustedDevices.put(device);
        });
      },
    );
  }

  bool _allowPairAttempt(String address) {
    final now = DateTime.now();
    final recent = (_attemptsByAddress[address] ?? [])
        .where((time) => now.difference(time) < const Duration(minutes: 1))
        .toList();
    if (recent.length >= 5) {
      _attemptsByAddress[address] = recent;
      return false;
    }
    recent.add(now);
    _attemptsByAddress[address] = recent;
    return true;
  }

  List<int> _secureBytes(int count) =>
      List<int>.generate(count, (_) => _random.nextInt(256));

  static List<int> _pairTranscript({
    required String nonce,
    required String serverId,
    required String clientId,
    required String serverEdKey,
    required String clientEdKey,
    required String serverXKey,
    required String clientXKey,
  }) => utf8.encode(
    jsonEncode([
      'looper-connect-pair-v1',
      nonce,
      serverId,
      clientId,
      serverEdKey,
      clientEdKey,
      serverXKey,
      clientXKey,
    ]),
  );

  static List<int> _sharedSecretContext(String firstId, String secondId) {
    final ids = [firstId, secondId]..sort();
    return utf8.encode('looper-connect-shared-v1|${ids.join('|')}');
  }

  static String _string(Map<String, dynamic> data, String key) {
    final value = data[key];
    if (value is! String || value.isEmpty || value.length > 4096) {
      throw FormatException('Invalid $key');
    }
    return value;
  }

  static bool _validPublicKey(String value) {
    try {
      return base64Decode(value).length == 32;
    } on FormatException {
      return false;
    }
  }

  static List<int> _decodeBase64(String value) {
    try {
      return base64Decode(value);
    } on FormatException {
      return base64Url.decode(base64Url.normalize(value));
    }
  }

  static Map<String, dynamic>? _decodeMessage(dynamic value) {
    try {
      if (value is! String || value.length > 2 * 1024 * 1024) return null;
      final decoded = jsonDecode(value);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> _nextMessage(
    StreamIterator<dynamic> iterator, {
    WebSocket? socket,
  }) async {
    if (!await iterator.moveNext().timeout(const Duration(seconds: 15))) {
      final reason = socket?.closeReason;
      if (reason != null && reason.isNotEmpty) {
        throw FormatException(reason);
      }
      throw const FormatException('The connection closed unexpectedly.');
    }
    if (iterator.current is! String ||
        (iterator.current as String).length > 8192) {
      throw const FormatException('Invalid message size.');
    }
    final data = _decodeMessage(iterator.current);
    if (data == null) {
      throw const FormatException('Invalid message.');
    }
    return data;
  }

  static Future<Map<String, dynamic>> _nextPumpedMessage(
    _WebSocketMessagePump pump,
  ) async {
    final data = _decodeMessage(await pump.next());
    if (data == null) {
      throw const FormatException('Invalid WebSocket message.');
    }
    return data;
  }
}

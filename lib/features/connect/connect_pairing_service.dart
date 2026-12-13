import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';

import 'connect_peer.dart';
import 'device_identity_service.dart';

/// Local HTTP/WebSocket server and one-time PIN pairing protocol.
class ConnectPairingService {
  ConnectPairingService._();

  static final ConnectPairingService instance = ConnectPairingService._();

  final DeviceIdentityService _identityService = DeviceIdentityService.instance;
  final Random _random = Random.secure();
  final Set<WebSocket> _sockets = {};
  final Map<String, List<DateTime>> _attemptsByAddress = {};

  HttpServer? _server;
  StreamSubscription<HttpRequest>? _requests;
  String? _pin;
  DateTime? _pinExpiresAt;
  bool _pairingInProgress = false;

  int get port => _server?.port ?? 0;
  String? get pin => _pin;
  DateTime? get pinExpiresAt => _pinExpiresAt;
  bool get isRunning => _server != null;

  Future<int> start() async {
    if (_server != null) return port;
    await _identityService.load();
    final server = await HttpServer.bind(
      InternetAddress.anyIPv4,
      0,
      shared: false,
    );
    _server = server;
    _requests = server.listen(
      (request) => unawaited(_handleRequest(request)),
      onError: (_) {},
    );
    rotatePin();
    return server.port;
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
    final addresses = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    final hostAddresses = [
      for (final interface in addresses)
        for (final address in interface.addresses)
          if (!address.isLoopback) address.address,
    ];
    final host = hostAddresses.firstWhere(
      (address) =>
          address.startsWith('192.168.') ||
          address.startsWith('10.') ||
          _isPrivate172(address),
      orElse: () => hostAddresses.firstOrNull ?? Platform.localHostname,
    );
    return {
      'deviceId': identity.deviceId,
      'name': identity.name,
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
      final challengeData = await _nextMessage(iterator);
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
      final result = await _nextMessage(iterator);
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
      return device;
    } finally {
      await iterator.cancel();
      await socket.close();
    }
  }

  /// Opens a WebSocket only after verifying the remote device's signed
  /// challenge and proving this installation's own trusted identity.
  Future<WebSocket> connectTrustedDevice({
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
    final iterator = StreamIterator<dynamic>(socket);
    try {
      final challengeData = await _nextMessage(iterator);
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
      final response = await _nextMessage(iterator);
      if (response['type'] != 'auth_ok') {
        throw const FormatException('The remote device did not authenticate.');
      }
      await iterator.cancel();
      return socket;
    } catch (_) {
      await iterator.cancel();
      await socket.close();
      rethrow;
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
    final server = _server;
    _server = null;
    await server?.close(force: true);
  }

  Future<void> _handleRequest(HttpRequest request) async {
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
          _pairingInProgress ||
          _pin == null ||
          _pinExpiresAt == null ||
          DateTime.now().isAfter(_pinExpiresAt!) ||
          presentedPin != _pin) {
        await socket.close(WebSocketStatus.policyViolation, 'Pairing denied');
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
    final iterator = StreamIterator<dynamic>(socket);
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
      final auth = await _nextMessage(iterator);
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

      await iterator.cancel();
      socket.listen(
        (message) {
          final data = _decodeMessage(message);
          if (data?['type'] == 'ping') {
            socket.add(jsonEncode({'type': 'pong'}));
          } else {
            unawaited(
              socket.close(
                WebSocketStatus.policyViolation,
                'Unsupported message',
              ),
            );
          }
        },
        onDone: () => _sockets.remove(socket),
        onError: (_) => _sockets.remove(socket),
        cancelOnError: true,
      );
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
      await iterator.cancel();
      if (socket.closeCode != null) _sockets.remove(socket);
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

  Future<void> _saveTrustedDevice(TrustedDevice device) async {
    await DbService.withRecovery<void>(
      operation: 'saving a trusted device',
      action: (database) async {
        await database.writeTxn(() async {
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
      final decoded = jsonDecode(value as String);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> _nextMessage(
    StreamIterator<dynamic> iterator,
  ) async {
    if (!await iterator.moveNext().timeout(const Duration(seconds: 15))) {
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

  static bool _isPrivate172(String address) {
    final octets = address.split('.');
    if (octets.length != 4 || octets.first != '172') return false;
    final second = int.tryParse(octets[1]);
    return second != null && second >= 16 && second <= 31;
  }
}

import 'dart:async';
import 'dart:io';

import 'package:bonsoir/bonsoir.dart';
import 'package:flutter/services.dart';

import 'connect_peer.dart';
import 'device_identity_service.dart';

class ConnectDiscoveryService {
  ConnectDiscoveryService._();

  static final ConnectDiscoveryService instance = ConnectDiscoveryService._();
  static const serviceType = '_looper-connect._tcp';
  static const _multicastChannel = MethodChannel(
    'com.looper.player/connect_network',
  );

  BonsoirBroadcast? _broadcast;
  BonsoirDiscovery? _discovery;
  StreamSubscription<BonsoirDiscoveryEvent>? _discoverySubscription;
  final StreamController<ConnectPeer> _peerEvents =
      StreamController<ConnectPeer>.broadcast();
  void Function(ConnectPeer peer)? _onPeerFound;
  bool _multicastLockHeld = false;

  Stream<ConnectPeer> get peers => _peerEvents.stream;

  Future<void> startAdvertising({
    required DeviceIdentity identity,
    required int port,
  }) async {
    if (_broadcast != null) return;
    final service = BonsoirService(
      // The service type intentionally follows DNS-SD's `_service._tcp`
      // syntax. Only the instance label is sanitized for Avahi hostname rules.
      name: DeviceIdentityService.sanitizeMdnsIdentifier(identity.name),
      type: serviceType,
      port: port,
      // bonsoir_linux passes hostAddresses.first as Avahi AddService's `host`
      // argument. That argument is a hostname, not a numeric interface
      // address; an empty host asks Avahi to use this machine's own hostname.
      hostAddresses: Platform.isLinux ? const [] : await _localAddresses(),
      hostname: null,
      attributes: {
        'deviceId': identity.deviceId,
        'deviceName': identity.name,
        'platform': identity.platform,
        'pubKey': identity.publicKeyBase64,
      },
    );
    final broadcast = BonsoirBroadcast(service: service);
    await broadcast.initialize();
    await broadcast.start();
    _broadcast = broadcast;
  }

  Future<void> startDiscovery({
    required void Function(ConnectPeer peer) onPeerFound,
  }) async {
    if (_discovery != null) return;
    _onPeerFound = onPeerFound;
    if (Platform.isAndroid) {
      try {
        await _multicastChannel.invokeMethod<void>('acquireMulticastLock');
        _multicastLockHeld = true;
      } on PlatformException {
        // NSD can still work without the lock on newer Android releases.
      } on MissingPluginException {
        // Non-Android embeddings do not register this channel.
      }
    }

    try {
      final discovery = BonsoirDiscovery(type: serviceType);
      await discovery.initialize();
      _discoverySubscription = discovery.eventStream?.listen((event) {
        if (event is BonsoirDiscoveryServiceFoundEvent) {
          final service = event.service;
          unawaited(service.resolve(discovery.serviceResolver));
        } else if (event is BonsoirDiscoveryServiceResolvedEvent) {
          _publishService(event.service);
        } else if (event is BonsoirDiscoveryServiceUpdatedEvent) {
          _publishService(event.service);
        } else if (event is BonsoirDiscoveryServiceLostEvent) {
          // A subsequent scan refreshes the list. Keeping a discovered entry
          // avoids UI flicker during transient mDNS announcements.
        }
      });
      await discovery.start();
      _discovery = discovery;
    } catch (_) {
      await _releaseMulticastLock();
      rethrow;
    }
  }

  Future<List<ConnectPeer>> discoverOnce({
    Duration duration = const Duration(seconds: 4),
  }) async {
    final wasAlreadyRunning = _discovery != null;
    final peers = <String, ConnectPeer>{};
    final subscription = _peerEvents.stream.listen(
      (peer) => peers[peer.deviceId] = peer,
    );
    try {
      await startDiscovery(onPeerFound: (_) {});
      await Future<void>.delayed(duration);
    } finally {
      await subscription.cancel();
      if (!wasAlreadyRunning) await stopDiscovery();
    }
    return peers.values.toList(growable: false);
  }

  Future<void> stopDiscovery() async {
    final discovery = _discovery;
    _discovery = null;
    await _discoverySubscription?.cancel();
    _discoverySubscription = null;
    _onPeerFound = null;
    if (discovery != null) {
      try {
        await discovery.stop();
      } catch (_) {}
    }
    await _releaseMulticastLock();
  }

  Future<void> stopAdvertising() async {
    final broadcast = _broadcast;
    _broadcast = null;
    if (broadcast != null) {
      try {
        await broadcast.stop();
      } catch (_) {}
    }
  }

  Future<void> stop() async {
    await stopDiscovery();
    await stopAdvertising();
  }

  void _publishService(BonsoirService service) {
    final attributes = service.attributes;
    final deviceId = attributes['deviceId'];
    final publicKey = attributes['pubKey'];
    final host = service.hostAddresses.isNotEmpty
        ? service.hostAddresses.first
        : service.hostAddress ?? service.hostname;
    if (deviceId == null ||
        publicKey == null ||
        host == null ||
        service.port <= 0) {
      return;
    }
    final peer = ConnectPeer(
      deviceId: deviceId,
      name: attributes['deviceName'] ?? service.name,
      platform: attributes['platform'] ?? 'Unknown',
      host: host,
      port: service.port,
      publicKeyBase64: publicKey,
    );
    _peerEvents.add(peer);
    _onPeerFound?.call(peer);
  }

  Future<void> _releaseMulticastLock() async {
    if (!_multicastLockHeld) return;
    _multicastLockHeld = false;
    try {
      await _multicastChannel.invokeMethod<void>('releaseMulticastLock');
    } on PlatformException {
      // The Activity may have been recreated since the lock was acquired.
    } on MissingPluginException {
      // Ignore when running in a non-Android test embedding.
    }
  }

  static Future<List<String>> _localAddresses() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      return [
        for (final interface in interfaces)
          for (final address in interface.addresses)
            if (!address.isLoopback) address.address,
      ];
    } on SocketException {
      return const [];
    }
  }
}

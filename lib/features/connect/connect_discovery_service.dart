import 'dart:async';
import 'dart:io';

import 'package:bonsoir/bonsoir.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/utils/l10n.dart';

import 'connect_peer.dart';
import 'device_identity_service.dart';

/// Android 17+ refuses LAN traffic until the user allows local network access.
class ConnectLocalNetworkDenied implements Exception {
  const ConnectLocalNetworkDenied();

  static String get message => currentL10n().connectLocalNetworkDenied;

  @override
  String toString() => message;
}

class ConnectDiscoveryService {
  ConnectDiscoveryService._();

  static final ConnectDiscoveryService instance = ConnectDiscoveryService._();
  static const serviceType = '_looper-connect._tcp';

  /// How long a screen searches before it stops by itself: scanning keeps
  /// the Wi-Fi radio awake, and nearby devices answer within seconds.
  static const screenScanTime = Duration(seconds: 30);
  static const _multicastChannel = MethodChannel(
    'com.looper.player/connect_network',
  );

  BonsoirBroadcast? _broadcast;
  BonsoirDiscovery? _discovery;
  StreamSubscription<BonsoirDiscoveryEvent>? _discoverySubscription;
  final StreamController<ConnectPeer> _peerEvents =
      StreamController<ConnectPeer>.broadcast();
  final Map<String, ConnectPeer> _recentPeers = {};
  void Function(ConnectPeer peer)? _onPeerFound;
  bool _multicastLockHeld = false;
  int _discoveryHolders = 0;

  Stream<ConnectPeer> get peers => _peerEvents.stream;
  List<ConnectPeer> get discoveredPeers =>
      _recentPeers.values.toList(growable: false);

  /// Whether Android lets us use the local network. Only [prompt] shows the
  /// system dialog.
  Future<bool> localNetworkAllowed({required bool prompt}) async {
    if (!Platform.isAndroid) return true;
    try {
      return await _multicastChannel.invokeMethod<bool>(
            prompt
                ? 'requestLocalNetworkPermission'
                : 'hasLocalNetworkPermission',
          ) ??
          false;
    } on MissingPluginException {
      return true; // No Activity attached; starting reports any real failure.
    }
  }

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
    _discoveryHolders++;
    _onPeerFound = onPeerFound;
    if (_discovery != null) {
      // Replay already-discovered peers so new listeners update immediately.
      for (final peer in _recentPeers.values.toList()) {
        onPeerFound(peer);
      }
      return;
    }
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

    BonsoirDiscovery? starting;
    try {
      final discovery = starting = BonsoirDiscovery(type: serviceType);
      await discovery.initialize();
      _discoverySubscription = discovery.eventStream?.listen((event) {
        if (event is BonsoirDiscoveryServiceFoundEvent) {
          final service = event.service;
          unawaited(
            // Discovery may stop while this is on its way.
            service.resolve(discovery.serviceResolver).catchError((Object _) {}),
          );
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
      _discoveryHolders = (_discoveryHolders - 1).clamp(0, 1 << 30).toInt();
      await _discoverySubscription?.cancel();
      _discoverySubscription = null;
      try {
        await starting?.stop();
      } catch (_) {}
      await _releaseMulticastLock();
      rethrow;
    }
  }

  Future<List<ConnectPeer>> discoverOnce({
    Duration duration = const Duration(seconds: 4),
  }) async {
    final peers = <String, ConnectPeer>{
      for (final peer in _recentPeers.values) peer.deviceId: peer,
    };
    final subscription = _peerEvents.stream.listen(
      (peer) => peers[peer.deviceId] = peer,
    );
    var started = false;
    try {
      await startDiscovery(onPeerFound: (peer) => peers[peer.deviceId] = peer);
      started = true;
      await Future<void>.delayed(duration);
    } finally {
      await subscription.cancel();
      if (started) await stopDiscovery();
    }
    return peers.values.toList(growable: false);
  }

  Future<void> stopDiscovery({bool force = false}) async {
    if (force) {
      _discoveryHolders = 0;
    } else if (_discoveryHolders > 0) {
      _discoveryHolders--;
      if (_discoveryHolders > 0) return;
    }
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
    await stopDiscovery(force: true);
    await stopAdvertising();
    _recentPeers.clear();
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
    _recentPeers[peer.deviceId] = peer;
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

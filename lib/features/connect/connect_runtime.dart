import 'package:looper_player/core/services/storage/local_json_store.dart';

import 'connect_discovery_service.dart';
import 'connect_pairing_service.dart';
import 'device_identity_service.dart';

/// Starts/stops the persistent Connect listener and mDNS advertisement.
class ConnectRuntime {
  ConnectRuntime._();

  static final ConnectRuntime instance = ConnectRuntime._();
  static const _enabledKey = 'connect_enabled_v1';

  final DeviceIdentityService identity = DeviceIdentityService.instance;
  final ConnectPairingService pairing = ConnectPairingService.instance;
  final ConnectDiscoveryService discovery = ConnectDiscoveryService.instance;

  bool get isEnabled => pairing.isRunning;

  Future<void> start() async {
    if (isEnabled) return;
    final deviceIdentity = await identity.load();
    final port = await pairing.start();
    try {
      await discovery.startAdvertising(identity: deviceIdentity, port: port);
      await LocalJsonStore.write(_enabledKey, true);
    } catch (_) {
      await pairing.stop();
      rethrow;
    }
  }

  Future<void> stop() async {
    await discovery.stop();
    await pairing.stop();
    await LocalJsonStore.write(_enabledKey, false);
  }

  Future<void> restoreIfEnabled() async {
    if (await LocalJsonStore.read(_enabledKey) != true) return;
    try {
      await start();
    } catch (_) {
      await LocalJsonStore.write(_enabledKey, false);
    }
  }
}

import 'dart:async';
import 'dart:io';

import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:looper_player/features/settings/presentation/widgets/style_sheet_controls.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../connect_chat_notification.dart';
import '../connect_discovery_service.dart';
import '../connect_peer.dart';
import '../connect_profile.dart';
import '../connect_runtime.dart';
import '../device_identity_service.dart';
import 'connect_device_picker.dart';
import 'connect_scan_screen.dart';
import 'connect_sheets.dart';
import 'connect_ui.dart';
import 'connect_pill.dart';

/// Looper Connect settings, in the settings cards' design. A standalone
/// card group: it lays out its own cards.
class ConnectSettingsSection extends ConsumerStatefulWidget
    implements SettingsStandaloneCard {
  const ConnectSettingsSection({super.key});

  @override
  ConsumerState<ConnectSettingsSection> createState() =>
      _ConnectSettingsSectionState();
}

class _ConnectSettingsSectionState
    extends ConsumerState<ConnectSettingsSection> {
  final ConnectRuntime _runtime = ConnectRuntime.instance;
  final Map<String, ConnectPeer> _nearby = {};
  Timer? _pinTimer;
  Timer? _scanTimer;
  StreamSubscription<ConnectPeer>? _peerSubscription;
  DeviceIdentity? _identity;
  List<TrustedDevice> _trusted = const [];
  int _lastTrustedVersion = -1;
  String? _qrPayload;
  String? _qrPin;
  String? _error;
  bool _enabled = false;
  bool _loading = true;
  bool _busy = false;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    _runtime.addListener(_onRuntimeChanged);
    unawaited(_initialize());
  }

  @override
  void dispose() {
    _runtime.removeListener(_onRuntimeChanged);
    _pinTimer?.cancel();
    _scanTimer?.cancel();
    unawaited(_peerSubscription?.cancel());
    if (_scanning) unawaited(_runtime.discovery.stopDiscovery());
    super.dispose();
  }

  void _onRuntimeChanged() {
    if (!mounted) return;
    final version = _runtime.trustedDevicesVersion;
    if (version != _lastTrustedVersion) {
      _lastTrustedVersion = version;
      unawaited(_reloadTrustedDevices());
    }
    if (_enabled != _runtime.isEnabled && !_loading && !_busy) {
      _enabled = _runtime.isEnabled;
      if (_enabled) {
        unawaited(_refreshQr());
        _startPinTicker();
        unawaited(_startDiscovery());
      } else {
        _pinTimer?.cancel();
        unawaited(_stopDiscovery());
        _nearby.clear();
        _qrPayload = null;
      }
      setState(() {});
    }
  }

  Future<void> _initialize() async {
    try {
      final identity = await _runtime.identity.load();
      await _runtime.loadSettings();
      await ConnectChatNotification.load();
      if (!mounted) return;
      setState(() {
        _identity = identity;
        _enabled = _runtime.isEnabled;
        _lastTrustedVersion = _runtime.trustedDevicesVersion;
        _loading = false;
      });
      await _reloadTrustedDevices();
      if (_enabled) {
        await _runtime.refreshAvailableTargets();
        await _refreshQr();
        _startPinTicker();
        unawaited(_startDiscovery());
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not initialize Looper Connect: $error';
        _loading = false;
      });
    }
  }

  Future<void> _setEnabled(bool enabled) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (enabled) {
        await _runtime.start();
        await _refreshQr();
        _startPinTicker();
        unawaited(_startDiscovery());
      } else {
        await _stopDiscovery();
        await _runtime.stop();
        _pinTimer?.cancel();
        _nearby.clear();
        _qrPayload = null;
      }
      if (mounted) setState(() => _enabled = enabled);
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Connect could not be changed: $error');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _makingQr = false;

  Future<void> _refreshQr() async {
    if (_makingQr) return;
    _makingQr = true;
    try {
      final link = await _runtime.qrLink();
      if (!mounted) return;
      setState(() {
        _qrPayload = link;
        _qrPin = _runtime.pairing.pin;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not create pairing QR: $error');
      }
    } finally {
      _makingQr = false;
    }
  }

  void _startPinTicker() {
    _pinTimer?.cancel();
    _pinTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      // Only the countdown changes each second, and it redraws itself.
      if (mounted && _enabled && _qrPin != _runtime.pairing.pin) {
        unawaited(_refreshQr());
      }
    });
  }

  Future<void> _startDiscovery() async {
    if (!_enabled || _scanning) return;
    setState(() {
      _scanning = true;
      _error = null;
    });
    _scanTimer?.cancel();
    _scanTimer = Timer(
      ConnectDiscoveryService.screenScanTime,
      () => unawaited(_stopDiscovery()),
    );
    try {
      void handlePeer(ConnectPeer peer) {
        if (!mounted ||
            peer.deviceId == _identity?.deviceId ||
            _trusted.any((d) => d.deviceId == peer.deviceId)) {
          return;
        }
        // Devices announce themselves over and over.
        final known = _nearby[peer.deviceId];
        if (known != null &&
            known.name == peer.name &&
            known.host == peer.host &&
            known.port == peer.port &&
            known.publicKeyBase64 == peer.publicKeyBase64) {
          return;
        }
        setState(() => _nearby[peer.deviceId] = peer);
      }

      _peerSubscription?.cancel();
      _peerSubscription = _runtime.discovery.peers.listen(handlePeer);
      await _runtime.discovery.startDiscovery(onPeerFound: handlePeer);
    } catch (error) {
      _scanTimer?.cancel();
      if (mounted) {
        setState(() {
          _scanning = false;
          _error = 'Could not discover nearby devices: $error';
        });
      }
    }
  }

  Future<void> _stopDiscovery() async {
    _scanTimer?.cancel();
    final wasScanning = _scanning;
    _scanning = false;
    await _peerSubscription?.cancel();
    _peerSubscription = null;
    if (wasScanning) {
      await _runtime.discovery.stopDiscovery();
    }
    if (mounted) setState(() {});
  }

  Future<void> _discover() async {
    if (!_enabled || _busy) return;
    if (_scanning) {
      await _stopDiscovery();
      return;
    }
    setState(() => _nearby.clear());
    await _startDiscovery();
  }

  Future<void> _pair(ConnectPeer peer) async {
    final pin = await showConnectInputSheet(
      context,
      title: 'Pair with ${peer.name}',
      subtitle: 'Type the 6-digit PIN shown on the other device.',
      action: 'Pair',
      pin: true,
    );
    if (pin == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _runtime.pairing.pairWithPeer(peer: peer, pin: pin);
      await _runtime.notifyTrustedDevicesChanged();
      await _reloadTrustedDevices();
      if (mounted) {
        setState(() => _nearby.remove(peer.deviceId));
        ConnectPill.show(
          'Paired',
          title: connectUserName(peer.deviceId, peer.name),
          deviceId: peer.deviceId,
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = 'Pairing failed: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reloadTrustedDevices() async {
    final devices = await DbService.withRecovery<List<TrustedDevice>>(
      operation: 'loading trusted devices',
      action: (database) => database.trustedDevices.where().findAll(),
    );
    devices.sort(ConnectRuntime.byPairing);
    final trustedIds = devices.map((d) => d.deviceId).toSet();
    if (mounted) {
      setState(() {
        _trusted = devices;
        _nearby.removeWhere((id, _) => trustedIds.contains(id));
      });
    }
  }

  Future<void> _connectWithDirection(
    ConnectDeviceTarget target,
    ConnectDirection direction,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _runtime.connect(target, direction);
      if (mounted) {
        ConnectPill.showMode(direction, target.device);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not connect: $error');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unpair(TrustedDevice device) async {
    try {
      await DbService.withRecovery<void>(
        operation: 'unpairing ${device.deviceName}',
        action: (database) async {
          await database.writeTxn(
            () => database.trustedDevices.delete(device.id),
          );
        },
      );
      await ConnectProfiles.instance.forget(device.deviceId);
      await _runtime.room.forget(device.deviceId);
      await _runtime.notifyTrustedDevicesChanged();
      await _runtime.history.forget(device.deviceId);
      await _reloadTrustedDevices();
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not unpair this device: $error');
      }
    }
  }

  Future<void> _retryDatabase() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await DbService.reopen();
      await _runtime.identity.load();
      await _reloadTrustedDevices();
      if (_enabled) await _refreshQr();
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Database retry failed: $error');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pin = _runtime.pairing.pin;
    return ListenableBuilder(
      listenable: _runtime,
      builder: (context, _) {
        // Options only show while they can do something.
        final targets = _runtime.availableTargets;
        final linked = _enabled && targets.any((t) => t.isAvailable);
        final onWifi =
            _enabled && targets.any((t) => t.isAvailable && !t.isRelayed);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SettingsCardBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SettingsSwitchTile(
                    title: const Text('Looper Connect'),
                    subtitle: Text(
                      _enabled
                          ? 'On. ${_identity == null ? 'This device' : connectLocalTitle(_identity!.name)} is visible '
                                'to paired devices on this Wi-Fi.'
                          : 'Play, control and listen together with your other '
                                'devices on the same Wi-Fi.',
                    ),
                    value: _enabled,
                    onChanged: _loading || _busy ? null : _setEnabled,
                  ),
                  if (linked) ...[
                    const _Hairline(),
                    SettingsSwitchTile(
                      title: const Text('Play along automatically'),
                      subtitle: const Text(
                        'When a paired device starts playing and takes this one '
                        'as its remote, play the same song here too, in sync. '
                        'Synced across connected devices.',
                      ),
                      value: _runtime.listenTogether,
                      onChanged: _loading
                          ? null
                          : (value) =>
                                unawaited(_runtime.setListenTogether(value)),
                    ),
                  ],
                  if (_enabled && Platform.isAndroid) ...[
                    const _Hairline(),
                    ValueListenableBuilder(
                      valueListenable: ConnectChatNotification.enabled,
                      builder: (context, on, _) => SettingsSwitchTile(
                        title: Text(context.l10n.connectChatNotify),
                        subtitle: Text(context.l10n.connectChatNotifyHint),
                        value: on,
                        onChanged: (value) => unawaited(
                          ConnectChatNotification.setEnabled(value),
                        ),
                      ),
                    ),
                    const _Hairline(),
                    ValueListenableBuilder(
                      valueListenable: ConnectChatNotification.sound,
                      builder: (context, on, _) => SettingsSwitchTile(
                        title: Text(context.l10n.connectChatSound),
                        subtitle: Text(context.l10n.connectChatSoundHint),
                        value: on,
                        onChanged: (value) =>
                            unawaited(ConnectChatNotification.setSound(value)),
                      ),
                    ),
                  ],
                  if (onWifi) ...[
                    const _Hairline(),
                    SettingsSwitchTile(
                      title: const Text('0ms latency sync'),
                      subtitle: const Text(
                        'Sync exact millisecond song progress continuously between '
                        'connected devices over Wi-Fi. Synced both ways.',
                      ),
                      value: _runtime.zeroLatencySync,
                      onChanged: _loading
                          ? null
                          : (value) =>
                                unawaited(_runtime.setZeroLatencySync(value)),
                    ),
                  ],
                  if (onWifi) ...[
                    const _Hairline(),
                    SettingsSwitchTile(
                      title: const Text('Share local files over Wi-Fi'),
                      subtitle: const Text(
                        'A paired device that doesn\'t have a song can stream it '
                        'from this one while it buffers. Synced across connected '
                        'devices.',
                      ),
                      value: _runtime.shareLocalFiles,
                      onChanged: _loading
                          ? null
                          : (value) =>
                                unawaited(_runtime.setShareLocalFiles(value)),
                    ),
                  ],
                  if (onWifi) ...[
                    const _Hairline(),
                    SettingsSwitchTile(
                      title: const Text('Sync playback & audio settings'),
                      subtitle: const Text(
                        'Fades, crossfade, equalizer and the other playback '
                        'settings stay the same on devices linked over Wi-Fi. '
                        'Turning it on copies this device\'s settings to them.',
                      ),
                      value: _runtime.syncPlaybackSettings,
                      onChanged: _loading
                          ? null
                          : (value) => unawaited(
                              _runtime.setPrefsSync(playbackSettings: value),
                            ),
                    ),
                  ],
                  if (onWifi) ...[
                    const _Hairline(),
                    SettingsSwitchTile(
                      title: const Text('Sync liked songs'),
                      subtitle: const Text(
                        'Like or unlike a song on one device and it changes on '
                        'the others over Wi-Fi. Existing likes are combined.',
                      ),
                      value: _runtime.syncLikes,
                      onChanged: _loading
                          ? null
                          : (value) =>
                                unawaited(_runtime.setPrefsSync(likes: value)),
                    ),
                  ],
                  if (_enabled && _trusted.length > 1) ...[
                    const _Hairline(),
                    SettingsSwitchTile(
                      title: const Text('Mesh networking'),
                      subtitle: const Text(
                        'Relay songs, controls and direction settings across 3+ '
                        'paired devices and hops when not directly connected. '
                        'Synced across connected devices.',
                      ),
                      value: _runtime.meshEnabled,
                      onChanged: _loading
                          ? null
                          : (value) =>
                                unawaited(_runtime.setMeshEnabled(value)),
                    ),
                  ],
                  if (_loading || _busy)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.s20,
                        0,
                        AppSpacing.s20,
                        AppSpacing.s16,
                      ),
                      child: ConnectProgressBar(),
                    ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.s10),
              ConnectNotice(
                text: _error!,
                error: true,
                action: ConnectIconButton(
                  icon: LucideIcons.refreshCw,
                  tooltip: 'Retry',
                  onPressed: _busy ? null : _retryDatabase,
                ),
              ),
            ],
            if (_enabled) ...[
              const SizedBox(height: AppSpacing.s10),
              _pairCard(pin),
              const SizedBox(height: AppSpacing.s10),
              _nearbyCard(),
              const SizedBox(height: AppSpacing.s10),
              _trustedCard(),
            ],
            const SizedBox(height: AppSpacing.s10),
            const ConnectAbout(),
          ],
        );
      },
    );
  }

  Widget _pairCard(String? pin) => SettingsCardBox(
    padding: const EdgeInsets.all(AppSpacing.s20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ConnectDeviceBadge(
              icon: connectPlatformIcon(_identity?.platform ?? ''),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pair a new device', style: kSettingsRowTitle),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    context.l10n.connectQrLocal,
                    style: kSettingsRowSubtitle,
                  ),
                ],
              ),
            ),
            ConnectIconButton(
              icon: LucideIcons.refreshCw,
              tooltip: 'New PIN',
              onPressed: _busy
                  ? null
                  : () {
                      _runtime.pairing.rotatePin();
                      unawaited(_refreshQr());
                      setState(() {});
                    },
            ),
          ],
        ),
        if (_qrPayload != null) ...[
          const SizedBox(height: AppSpacing.s20),
          Center(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.s12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.xxl),
              ),
              child: ConnectQr(data: _qrPayload!),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s20),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PIN', style: kSettingsRowSubtitle),
                  Text(
                    pin ?? '------',
                    style: AppFonts.settingsStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ).copyWith(letterSpacing: 6),
                  ),
                ],
              ),
            ),
            const _PinExpiry(),
          ],
        ),
        if (canScanConnectCode) ...[
          const SizedBox(height: AppSpacing.s20),
          ConnectButton(
            label: context.l10n.connectScanQr,
            icon: LucideIcons.scanLine,
            onPressed: () => scanConnectCode(context),
          ),
        ],
      ],
    ),
  );

  Widget _nearbyCard() => SettingsCardBox(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: const Text('Nearby devices'),
          subtitle: Text(
            _scanning
                ? 'Searching this network…'
                : _nearby.isEmpty
                ? 'Pair by PIN with a device that can\'t scan'
                : '${_nearby.length} found',
          ),
          trailing: ConnectButton(
            label: _scanning ? 'Stop' : 'Search',
            icon: _scanning ? LucideIcons.square : LucideIcons.search,
            primary: false,
            height: 38,
            onPressed: _busy ? null : _discover,
          ),
        ),
        if (_scanning)
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s20,
              0,
              AppSpacing.s20,
              AppSpacing.s12,
            ),
            child: ConnectProgressBar(),
          ),
        for (final peer in _nearby.values) ...[
          const _Hairline(),
          ListTile(
            leading: ConnectDeviceBadge(
              icon: connectPlatformIcon(peer.platform),
            ),
            title: Text(connectPeerTitle(peer.deviceId, peer.name)),
            subtitle: Text('${peer.platform} · ${peer.host}'),
            trailing: ConnectButton(
              label: 'Pair',
              height: 36,
              onPressed: _busy ? null : () => _pair(peer),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _trustedCard() => SettingsCardBox(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: const Text('Paired devices'),
          subtitle: Text(
            _trusted.isEmpty
                ? 'Devices you pair appear here'
                : _runtime.meshEnabled && _runtime.reachablePeerCount > 0
                ? '${_trusted.length} paired · ${_runtime.reachablePeerCount} in mesh'
                      '${_runtime.relayedPeerCount > 0 ? ' (${_runtime.relayedPeerCount} relayed)' : ''}'
                : '${_trusted.length} paired',
          ),
        ),
        for (final device in _trusted) ...[
          const _Hairline(),
          Builder(
            builder: (context) {
              final target =
                  _runtime.availableTargets
                      .where((t) => t.device.deviceId == device.deviceId)
                      .firstOrNull ??
                  ConnectDeviceTarget(device: device);
              final syncedDir = _runtime.directionFor(device.deviceId);
              final active = syncedDir != null;
              final connected = target.isConnected;
              final available = target.isAvailable;
              final status = switch (syncedDir) {
                ConnectDirection.toThere => 'Forward',
                ConnectDirection.toHere => 'Current',
                ConnectDirection.bothWays => 'Both · synced',
                null =>
                  connected
                      ? 'Connected'
                      : target.peer != null
                      ? 'Nearby'
                      : 'Last seen ${_formatDate(device.lastSeenAt)}',
              };
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    onTap: available
                        ? () => showConnectDevicePicker(context)
                        : null,
                    leading: ConnectOnlineDot(
                      online: connected,
                      child: ConnectPeerAvatar(
                        deviceId: device.deviceId,
                        fallbackIcon: connectPlatformIcon(device.platform),
                        active: active || connected,
                      ),
                    ),
                    title: Text(
                      connectPeerTitle(device.deviceId, device.deviceName),
                    ),
                    subtitle: Text(
                      [
                        if (connected) connectLinkType(target),
                        if (connectPeerTitle(
                              device.deviceId,
                              device.deviceName,
                            ) !=
                            device.deviceName)
                          device.deviceName,
                        device.platform,
                        status,
                      ].join(' · '),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!connected) ...[
                          ConnectReconnectButton(device: device),
                          const SizedBox(width: AppSpacing.s8),
                        ],
                        ConnectIconButton(
                          icon: LucideIcons.unlink,
                          tooltip: 'Unpair',
                          onPressed: () => _confirmUnpair(device),
                        ),
                      ],
                    ),
                  ),
                  if (!connected) ConnectReconnectFailed(device: device),
                  // The modes are for a device in use; the row opens the
                  // sheet to connect one.
                  if (active && available)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        0,
                        AppSpacing.s16,
                        AppSpacing.s12,
                      ),
                      child: ConnectDirectionButtons(
                        enabled: !_busy,
                        current: syncedDir,
                        onChoose: (direction) =>
                            unawaited(_connectWithDirection(target, direction)),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    ),
  );

  Future<void> _confirmUnpair(TrustedDevice device) async {
    final ok = await showConnectConfirmSheet(
      context,
      title: 'Unpair ${device.deviceName}?',
      subtitle: 'It will need to be paired again to connect.',
      action: 'Unpair',
    );
    if (ok) await _unpair(device);
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    final date =
        '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
    final time =
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }
}

/// Unfolds what Looper Connect does and what it can't do.
class ConnectAbout extends StatelessWidget {
  const ConnectAbout({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final time = Motion.reducedOf(context)
        ? Duration.zero
        : AppDurations.medium2;
    List<Widget> part(String title, String lines) => [
      Text(title, style: kSettingsRowTitle),
      for (final line in lines.split('\n'))
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('•', style: kSettingsRowSubtitle),
              const SizedBox(width: AppSpacing.s8),
              Expanded(child: Text(line, style: kSettingsRowSubtitle)),
            ],
          ),
        ),
    ];
    return SettingsCardBox(
      child: ExpansionTile(
        leading: const Icon(LucideIcons.info),
        title: Text('Looper Connect', style: kSettingsRowTitle),
        subtitle: Text(l10n.connectAboutHint, style: kSettingsRowSubtitle),
        shape: const Border(),
        collapsedShape: const Border(),
        iconColor: Colors.white,
        collapsedIconColor: Colors.white,
        expansionAnimationStyle: AnimationStyle(duration: time),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s4,
          AppSpacing.s20,
          AppSpacing.s20,
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        // The last row of the screen: it would unfold out of sight.
        onExpansionChanged: (open) {
          if (!open) return;
          // Only once it is fully open: a scroll ends at the height of then.
          Future<void>.delayed(time + AppDurations.short2, () {
            if (!context.mounted) return;
            Scrollable.ensureVisible(
              context,
              duration: time,
              curve: AppCurves.standard,
            );
          });
        },
        children: [
          ...part(
            l10n.connectAboutHowTitle,
            l10n.connectAboutHow(
              l10n.connectForward,
              l10n.connectCurrent,
              l10n.connectBoth,
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          ...part(l10n.connectAboutLimitsTitle, l10n.connectAboutLimits),
        ],
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    indent: 20,
    endIndent: 20,
    color: kSettingsSubDivider,
  );
}

/// Time left on the current PIN, ticking on its own so the rest of the
/// screen isn't rebuilt every second.
class _PinExpiry extends StatefulWidget {
  const _PinExpiry();

  @override
  State<_PinExpiry> createState() => _PinExpiryState();
}

class _PinExpiryState extends State<_PinExpiry> {
  late final Timer _timer = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _text {
    final expires = ConnectRuntime.instance.pairing.pinExpiresAt;
    if (expires == null) return 'No active PIN';
    final seconds = expires.difference(DateTime.now()).inSeconds;
    if (seconds <= 0) return 'PIN expired';
    return 'Expires in ${seconds ~/ 60}:'
        '${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => SettingsValuePill(label: _text);
}

/// On an offline device's row: look for it now.
class ConnectReconnectButton extends StatelessWidget {
  const ConnectReconnectButton({super.key, required this.device});

  final TrustedDevice device;

  @override
  Widget build(BuildContext context) {
    final runtime = ConnectRuntime.instance;
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: runtime,
      builder: (context, _) {
        final trying = runtime.isReaching(device.deviceId);
        return ConnectIconButton(
          icon: LucideIcons.refreshCw,
          tooltip: trying ? l10n.connectReconnecting : l10n.connectReconnect,
          busy: trying,
          onPressed: trying
              ? null
              : () => unawaited(runtime.reachDevice(device)),
        );
      },
    );
  }
}

/// Under an offline device, once reconnecting failed: why. The pairing
/// itself is never lost by going offline.
class ConnectReconnectFailed extends StatelessWidget {
  const ConnectReconnectFailed({super.key, required this.device});

  final TrustedDevice device;

  @override
  Widget build(BuildContext context) {
    final runtime = ConnectRuntime.instance;
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: runtime,
      builder: (context, _) {
        if (!runtime.isUnreached(device.deviceId)) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            0,
            AppSpacing.s16,
            AppSpacing.s16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConnectNotice(
                text: l10n.connectReconnectFailed(
                  connectPeerTitle(device.deviceId, device.deviceName),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

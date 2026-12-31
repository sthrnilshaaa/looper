import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_chat_notification.dart';
import '../connect_lan_cache.dart';
import '../connect_discovery_service.dart';
import '../connect_peer.dart';
import '../connect_profile.dart';
import '../connect_runtime.dart';
import '../device_identity_service.dart';
import 'connect_device_sheet.dart';
import 'connect_hero.dart';
import 'connect_pair_sheet.dart';
import 'connect_scan_screen.dart';
import 'connect_sheets.dart';
import 'connect_ui.dart';
import 'connect_pill.dart';

/// Looper Connect settings, in the settings cards' design. A standalone
/// card group: it lays out its own cards.
class ConnectSettingsSection extends ConsumerStatefulWidget
    implements SettingsStandaloneCard {
  const ConnectSettingsSection({super.key, this.sheet = false});

  /// In a bottom sheet, which has its own title and no room for the switch
  /// beside it ([ConnectPowerSwitch]).
  final bool sheet;

  @override
  ConsumerState<ConnectSettingsSection> createState() =>
      _ConnectSettingsSectionState();
}

class _ConnectSettingsSectionState
    extends ConsumerState<ConnectSettingsSection> {
  final ConnectRuntime _runtime = ConnectRuntime.instance;
  final Map<String, ConnectPeer> _nearby = {};
  Timer? _scanTimer;
  StreamSubscription<ConnectPeer>? _peerSubscription;
  DeviceIdentity? _identity;
  List<TrustedDevice> _trusted = const [];
  int _lastTrustedVersion = -1;
  String? _error;
  bool _enabled = false;
  bool _loading = true;
  bool _busy = false;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    unawaited(ConnectLanCache.instance.init());
    _runtime.addListener(_onRuntimeChanged);
    unawaited(_initialize());
  }

  @override
  void dispose() {
    _runtime.removeListener(_onRuntimeChanged);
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
        unawaited(_startDiscovery());
      } else {
        unawaited(_stopDiscovery());
        _nearby.clear();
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
        if (!mounted) return;
        // First: the search does nothing while this is off.
        setState(() => _enabled = true);
        unawaited(_startDiscovery());
      } else {
        await _stopDiscovery();
        await _runtime.stop();
        _nearby.clear();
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

  /// Runs [action] with the page busy, and says what went wrong.
  Future<bool> _run(Future<void> Function() action) async {
    if (_busy) return false;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      return true;
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not connect: $error');
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openDevice(
    ConnectDeviceTarget target,
    String name,
    String status,
  ) async {
    final device = target.device;
    final id = device.deviceId;
    final choice = await showConnectDeviceSheet(
      context,
      name: name,
      status: status,
      mode: _runtime.directionFor(id),
      available: target.isAvailable,
    );
    if (choice == null || !mounted) return;
    switch (choice.action) {
      case ConnectDeviceAction.setMode:
        final mode = choice.mode!;
        if (mode == _runtime.directionFor(id)) return;
        if (await _run(() => _runtime.connect(target, mode))) {
          ConnectPill.showMode(mode, device);
        }
      case ConnectDeviceAction.connect:
        // The music starts once the other device's user accepts.
        await _run(() => _runtime.invite(target));
      case ConnectDeviceAction.disconnect:
        final l10n = context.l10n;
        final ok = await showConnectConfirmSheet(
          context,
          title: l10n.connectDisconnectTitle(name),
          subtitle: l10n.connectDisconnectHint,
          action: l10n.connectDisconnect,
        );
        if (ok && mounted) await _run(() => _runtime.removeFromZone(id));
      case ConnectDeviceAction.unpair:
        await _confirmUnpair(device);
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
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        listTileTheme: theme.listTileTheme.copyWith(
          titleTextStyle: connectTitleStyle,
          subtitleTextStyle: _subtitle,
        ),
      ),
      child: ListenableBuilder(
        listenable: _runtime,
        builder: (context, _) {
          // Options only show while they can do something.
          final targets = _runtime.availableTargets;
          final linked = _enabled && targets.any((t) => t.isAvailable);
          final onWifi =
              _enabled && targets.any((t) => t.isAvailable && !t.isRelayed);
          final online = targets.where((t) => t.isConnected).length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              ConnectHero(
                // Read from the runtime, which knows before this page has
                // loaded its list, so the picture does not shrink on opening.
                compact:
                    _runtime.isEnabled &&
                    (targets.isNotEmpty || _trusted.isNotEmpty),
                heading: !widget.sheet || (_enabled && online > 0)
                    ? Column(
                        children: [
                          if (!widget.sheet)
                            Semantics(
                              header: true,
                              child: Text(
                                'Looper Connect',
                                textAlign: TextAlign.center,
                                style: connectText(
                                  size: 30,
                                  weight: 600,
                                  tracking: -3.5,
                                ),
                              ),
                            ),
                          if (_enabled && online > 0) ...[
                            const SizedBox(height: AppSpacing.s4),
                            Text(
                              l10n.connectOnlineCount(online),
                              textAlign: TextAlign.center,
                              style: _subtitle,
                            ),
                          ],
                        ],
                      )
                    : null,
              ),
              const SizedBox(height: AppSpacing.s20),
              if (_enabled)
                Row(
                  children: [
                    Expanded(
                      child: ConnectButton(
                        label: l10n.connectPairDevice,
                        icon: LucideIcons.qrCode,
                        onPressed: () => showConnectPairSheet(context),
                      ),
                    ),
                    if (canScanConnectCode) ...[
                      const SizedBox(width: AppSpacing.s10),
                      ConnectIconButton(
                        icon: LucideIcons.scanLine,
                        tooltip: l10n.connectScanQr,
                        size: 50,
                        onPressed: () => scanConnectCode(context),
                      ),
                    ],
                  ],
                )
              else
                ConnectButton(
                  label: l10n.connectTurnOn,
                  busy: _busy,
                  onPressed: _loading ? null : () => _setEnabled(true),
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
              if (_enabled && _busy) ...[
                const SizedBox(height: AppSpacing.s16),
                const ConnectProgressBar(),
              ],
              if (_enabled) ...[
                _label(l10n.connectYourDevices),
                _trustedCard(),
                const SizedBox(height: AppSpacing.s10),
                _nearbyCard(),
                ..._group(l10n.connectTogether, [
                  if (linked)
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
                  if (onWifi)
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
                  if (_trusted.length > 1)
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
                ]),
                ..._group(l10n.connectSyncSharing, [
                  if (onWifi)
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
                  if (onWifi)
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
                  if (onWifi)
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
                  ValueListenableBuilder(
                    valueListenable: ConnectLanCache.instance.enabled,
                    builder: (context, on, _) => SettingsSwitchTile(
                      title: const Text('Save songs from connected devices'),
                      subtitle: const Text(
                        'Cache songs streamed over Wi-Fi on this device for offline playback.',
                      ),
                      value: on,
                      onChanged: (value) =>
                          unawaited(ConnectLanCache.instance.setEnabled(value)),
                    ),
                  ),
                ]),
                if (Platform.isAndroid || Platform.isLinux || Platform.isMacOS)
                  ..._group(l10n.connectChat, [
                    ValueListenableBuilder(
                      valueListenable: ConnectChatNotification.online,
                      builder: (context, on, _) => SettingsSwitchTile(
                        title: Text(context.l10n.connectChatOnline),
                        subtitle: Text(context.l10n.connectChatOnlineHint),
                        value: on,
                        onChanged: (value) =>
                            unawaited(ConnectChatNotification.setOnline(value)),
                      ),
                    ),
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
                  ]),
              ],
              const SizedBox(height: AppSpacing.s28),
              const ConnectAbout(),
              if (widget.sheet && _enabled) ...[
                const SizedBox(height: AppSpacing.s10),
                SettingsCardBox(
                  child: SettingsSwitchTile(
                    title: const Text('Looper Connect'),
                    value: true,
                    onChanged: _loading || _busy ? null : _setEnabled,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  static final _subtitle = connectSubtitleStyle.copyWith(
    color: Colors.white.withValues(alpha: 0.55),
    height: 19 / 14,
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s28),
    child: ConnectSectionLabel(text),
  );

  /// A titled card of switches; nothing at all while none applies.
  List<Widget> _group(String title, List<Widget> tiles) => [
    if (tiles.isNotEmpty) ...[
      _label(title),
      SettingsCardBox(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, tile) in tiles.indexed) ...[
              if (i > 0) const _Hairline(),
              tile,
            ],
          ],
        ),
      ),
    ],
  ];

  Widget _nearbyCard() => SettingsCardBox(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const ConnectDeviceBadge(icon: LucideIcons.radar),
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
        if (_trusted.isEmpty)
          ListTile(
            leading: const ConnectDeviceBadge(icon: LucideIcons.monitorSpeaker),
            title: Text(context.l10n.connectNonePaired),
          ),
        if (_runtime.meshEnabled && _runtime.reachablePeerCount > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s14,
              AppSpacing.s20,
              AppSpacing.s4,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${_runtime.reachablePeerCount} in mesh'
                '${_runtime.relayedPeerCount > 0 ? ' (${_runtime.relayedPeerCount} relayed)' : ''}',
                style: _subtitle,
              ),
            ),
          ),
        ..._deviceRows(),
      ],
    ),
  );

  /// Live devices on top, then those only online, then the rest.
  List<Widget> _deviceRows() {
    final online = {
      for (final t in _runtime.availableTargets)
        if (t.isConnected) t.device.deviceId,
    };
    bool live(TrustedDevice d) =>
        online.contains(d.deviceId) && _runtime.isLive(d.deviceId);
    final groups = [
      (context.l10n.connectLive, _trusted.where(live).toList()),
      (
        context.l10n.connectOnline,
        _trusted.where((d) => online.contains(d.deviceId) && !live(d)).toList(),
      ),
      (null, _trusted.where((d) => !online.contains(d.deviceId)).toList()),
    ];
    final rows = <Widget>[];
    for (final (title, devices) in groups) {
      if (devices.isEmpty) continue;
      if (rows.isNotEmpty) rows.add(const _Hairline());
      if (title != null) {
        rows.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s14,
              AppSpacing.s20,
              0,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('$title · ${devices.length}', style: _subtitle),
            ),
          ),
        );
      }
      for (final (i, device) in devices.indexed) {
        if (i > 0) rows.add(const _Hairline());
        rows.add(_deviceRow(device));
      }
    }
    return rows;
  }

  Widget _deviceRow(TrustedDevice device) {
    final target =
        _runtime.availableTargets
            .where((t) => t.device.deviceId == device.deviceId)
            .firstOrNull ??
        ConnectDeviceTarget(device: device);
    final mode = _runtime.directionFor(device.deviceId);
    final connected = target.isConnected;
    final name = connectPeerTitle(device.deviceId, device.deviceName);
    final status = [
      if (connected) connectLinkType(target),
      // The name already says it unless its owner set one of their own.
      if (connectUserName(device.deviceId, device.deviceName) !=
          device.deviceName)
        device.deviceName,
      if (!connected)
        target.peer != null
            ? context.l10n.connectNearby
            : 'Last seen ${_formatDate(device.lastSeenAt)}',
    ].join(' · ');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          onTap: _busy
              ? null
              : () => unawaited(_openDevice(target, name, status)),
          leading: ConnectOnlineDot(
            online: connected,
            child: ConnectPeerAvatar(
              deviceId: device.deviceId,
              fallbackIcon: connectPlatformIcon(device.platform),
              active: mode != null || connected,
            ),
          ),
          title: Text(name),
          subtitle: Text(status),
          trailing: !connected
              ? ConnectReconnectButton(device: device)
              : mode != null
              ? _ModePill(connectModeLabel(mode))
              : _runtime.requests.isInviting(device.deviceId)
              ? _ModePill(context.l10n.connectInviting(name))
              : ConnectButton(
                  label: context.l10n.connectInviteButton,
                  height: 36,
                  onPressed: _busy
                      ? null
                      : () => unawaited(_run(() => _runtime.invite(target))),
                ),
        ),
        if (!connected) ConnectReconnectFailed(device: device),
      ],
    );
  }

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
      Text(title, style: connectTitleStyle),
      for (final line in lines.split('\n'))
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('•', style: _ConnectSettingsSectionState._subtitle),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: Text(
                  line,
                  style: _ConnectSettingsSectionState._subtitle,
                ),
              ),
            ],
          ),
        ),
    ];
    return SettingsCardBox(
      child: ExpansionTile(
        leading: const ConnectDeviceBadge(icon: LucideIcons.info),
        title: Text('Looper Connect', style: connectTitleStyle),
        subtitle: Text(
          l10n.connectAboutHint,
          style: _ConnectSettingsSectionState._subtitle,
        ),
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

/// What tapping a connected device's row is about: its mode, or Connect.
class _ModePill extends StatelessWidget {
  const _ModePill(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.white8,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s13,
        vertical: AppSpacing.s8,
      ),
      child: Text(label, style: connectText(size: 13)),
    ),
  );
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

/// Turns Looper Connect on and off, at the top of its screen.
class ConnectPowerSwitch extends StatefulWidget {
  const ConnectPowerSwitch({super.key});

  @override
  State<ConnectPowerSwitch> createState() => _ConnectPowerSwitchState();
}

class _ConnectPowerSwitchState extends State<ConnectPowerSwitch> {
  bool _busy = false;

  Future<void> _set(bool on) async {
    setState(() => _busy = true);
    final runtime = ConnectRuntime.instance;
    try {
      await (on ? runtime.start() : runtime.stop());
    } catch (error) {
      LoggerHelper.write('Connect could not be changed', error);
      ConnectPill.show('Connect could not be changed: $error', isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ConnectRuntime.instance,
    builder: (context, _) => Semantics(
      label: 'Looper Connect',
      child: SettingsSwitch(
        value: ConnectRuntime.instance.isEnabled,
        onChanged: _busy ? null : _set,
      ),
    ),
  );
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

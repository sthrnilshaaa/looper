import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../connect_discovery_service.dart';
import '../connect_pairing_service.dart';
import '../connect_peer.dart';
import '../connect_runtime.dart';
import '../device_identity_service.dart';

class ConnectSettingsSection extends ConsumerStatefulWidget {
  const ConnectSettingsSection({super.key});

  @override
  ConsumerState<ConnectSettingsSection> createState() =>
      _ConnectSettingsSectionState();
}

class _ConnectSettingsSectionState
    extends ConsumerState<ConnectSettingsSection> {
  final ConnectRuntime _runtime = ConnectRuntime.instance;
  final Map<String, ConnectPeer> _nearby = {};
  Timer? _scanTimer;
  Timer? _pinTimer;
  StreamSubscription<ConnectPeer>? _peerSubscription;
  DeviceIdentity? _identity;
  List<TrustedDevice> _trusted = const [];
  String? _qrPayload;
  String? _qrPin;
  String? _error;
  bool _enabled = false;
  bool _loading = true;
  bool _busy = false;
  bool _scanning = false;
  bool _wasRunning = false;

  @override
  void initState() {
    super.initState();
    _runtime.addListener(_onRuntimeChanged);
    unawaited(_initialize());
  }

  void _onRuntimeChanged() {
    if (!mounted) return;
    if (_enabled != _runtime.isEnabledRequested) {
      setState(() => _enabled = _runtime.isEnabledRequested);
    }
    final running = _runtime.isEnabled;
    if (running && !_wasRunning && _runtime.isEnabledRequested) {
      unawaited(_refreshQr());
      _startPinTicker();
    }
    _wasRunning = running;
  }

  @override
  void dispose() {
    _runtime.removeListener(_onRuntimeChanged);
    _scanTimer?.cancel();
    _pinTimer?.cancel();
    unawaited(_peerSubscription?.cancel());
    if (_scanning) unawaited(_runtime.discovery.stopDiscovery());
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      final identity = await _runtime.identity.load();
      if (!mounted) return;
      setState(() {
        _identity = identity;
        _enabled = _runtime.isEnabledRequested;
        _loading = false;
      });
      await _reloadTrustedDevices();
      if (_enabled) {
        await _refreshQr();
        _startPinTicker();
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
      } else {
        _scanTimer?.cancel();
        await _runtime.discovery.stopDiscovery();
        await _runtime.stop();
        _pinTimer?.cancel();
        _nearby.clear();
        _qrPayload = null;
      }
      if (mounted) setState(() => _enabled = enabled);
    } catch (error) {
      if (mounted) {
        setState(() {
          _enabled = _runtime.isEnabledRequested;
          _error = 'Connect could not be changed: $error';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refreshQr() async {
    try {
      final payload = await _runtime.pairing.pairingQrPayload();
      if (mounted) {
        setState(() {
          _qrPayload = jsonEncode(payload);
          _qrPin = payload['pin'] as String?;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not create pairing QR: $error');
      }
    }
  }

  void _startPinTicker() {
    _pinTimer?.cancel();
    _pinTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_enabled && _qrPin != _runtime.pairing.pin) {
        unawaited(_refreshQr());
      }
    });
  }

  Future<void> _discover() async {
    if (!_enabled || _busy) return;
    if (_scanning) {
      _scanTimer?.cancel();
      await _peerSubscription?.cancel();
      _peerSubscription = null;
      await _runtime.discovery.stopDiscovery();
      if (mounted) setState(() => _scanning = false);
      return;
    }
    setState(() {
      _nearby.clear();
      _scanning = true;
      _error = null;
    });
    try {
      _peerSubscription = _runtime.discovery.peers.listen((peer) {
        if (!mounted || peer.deviceId == _identity?.deviceId) return;
        setState(() => _nearby[peer.deviceId] = peer);
      });
      await _runtime.discovery.startDiscovery(onPeerFound: (_) {});
      _scanTimer = Timer(const Duration(seconds: 20), () async {
        await _peerSubscription?.cancel();
        _peerSubscription = null;
        await _runtime.discovery.stopDiscovery();
        if (mounted) setState(() => _scanning = false);
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _scanning = false;
          _error = 'Could not discover nearby devices: $error';
        });
      }
    }
  }

  Future<void> _pair(ConnectPeer peer) async {
    final controller = TextEditingController();
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pair with ${peer.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: '6-digit PIN',
            hintText: 'Shown on the other device',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Pair'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (pin == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _runtime.pairing.pairWithPeer(peer: peer, pin: pin);
      await _reloadTrustedDevices();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Paired with ${peer.name}.')));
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
    devices.sort((a, b) => b.lastSeenAt.compareTo(a.lastSeenAt));
    if (mounted) setState(() => _trusted = devices);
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

  String _pinExpiryText() {
    final expires = _runtime.pairing.pinExpiresAt;
    if (expires == null) return 'No active PIN';
    final seconds = expires.difference(DateTime.now()).inSeconds;
    if (seconds <= 0) return 'PIN expired';
    return 'Expires in ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pin = _runtime.pairing.pin;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          title: const Text('Enable Looper Connect'),
          subtitle: Text(
            _enabled
                ? (_runtime.lastError?.startsWith('Waiting to start') == true
                      ? 'Enabled; waiting to start network advertising.'
                      : 'Advertising this device on your local network.')
                : 'Pair with trusted devices on your local network.',
          ),
          value: _enabled,
          onChanged: _loading || _busy ? null : _setEnabled,
        ),
        if (_loading || _busy)
          const Padding(
            padding: EdgeInsets.all(16),
            child: LinearProgressIndicator(),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                TextButton.icon(
                  onPressed: _busy ? null : _retryDatabase,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        if (_enabled) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _identity?.name ?? 'This device',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  _identity?.platform ?? '',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(child: Text('One-time pairing PIN')),
                    IconButton(
                      tooltip: 'Generate a new PIN',
                      onPressed: _busy
                          ? null
                          : () {
                              _runtime.pairing.rotatePin();
                              unawaited(_refreshQr());
                              setState(() {});
                            },
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                Text(
                  pin ?? '------',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    letterSpacing: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _pinExpiryText(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
                if (_qrPayload != null) ...[
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      color: Colors.white,
                      child: QrImageView(
                        data: _qrPayload!,
                        size: 184,
                        backgroundColor: Colors.white,
                        errorCorrectionLevel: QrErrorCorrectLevel.M,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scan this QR on the device you want to pair.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Nearby devices'),
            subtitle: Text(
              _scanning
                  ? 'Searching your local network…'
                  : '${_nearby.length} device${_nearby.length == 1 ? '' : 's'} found',
            ),
            trailing: OutlinedButton.icon(
              onPressed: _busy ? null : _discover,
              icon: Icon(_scanning ? Icons.stop : Icons.search),
              label: Text(_scanning ? 'Stop' : 'Discover'),
            ),
          ),
          if (_nearby.isEmpty && !_scanning)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'Discover devices to pair with them using their PIN.',
              ),
            ),
          for (final peer in _nearby.values)
            ListTile(
              leading: const Icon(Icons.devices),
              title: Text(peer.name),
              subtitle: Text('${peer.platform} · ${peer.host}:${peer.port}'),
              trailing: TextButton(
                onPressed: _busy ? null : () => _pair(peer),
                child: const Text('Pair'),
              ),
            ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Trusted devices (${_trusted.length})',
              style: theme.textTheme.titleSmall,
            ),
          ),
          if (_trusted.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text('Paired devices will appear here.'),
            ),
          for (final device in _trusted)
            ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: Text(device.deviceName),
              subtitle: Text(
                '${device.platform} · Last seen ${_formatDate(device.lastSeenAt)}',
              ),
              trailing: IconButton(
                tooltip: 'Unpair device',
                onPressed: () => _unpair(device),
                icon: const Icon(Icons.link_off),
              ),
            ),
        ],
      ],
    );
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

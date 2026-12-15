import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';

import '../connect_runtime.dart';

class ConnectDevicePickerButton extends StatelessWidget {
  const ConnectDevicePickerButton({
    super.key,
    this.iconOnly = false,
    this.color,
  });

  final bool iconOnly;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final runtime = ConnectRuntime.instance;
    return ListenableBuilder(
      listenable: runtime,
      builder: (context, _) {
        final remote = runtime.isControllingRemote;
        final label = remote ? runtime.activeDeviceName : 'Devices';
        final icon = Icon(
          remote ? Icons.devices_other : Icons.devices_outlined,
          color:
              color ?? (remote ? Theme.of(context).colorScheme.primary : null),
        );
        if (iconOnly) {
          return IconButton(
            tooltip: 'Connect · $label',
            onPressed: () => showConnectDevicePicker(context),
            icon: icon,
          );
        }
        return OutlinedButton.icon(
          onPressed: () => showConnectDevicePicker(context),
          icon: icon,
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}

Future<void> showConnectDevicePicker(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _ConnectDevicePickerSheet(),
    );

class _ConnectDevicePickerSheet extends ConsumerStatefulWidget {
  const _ConnectDevicePickerSheet();

  @override
  ConsumerState<_ConnectDevicePickerSheet> createState() =>
      _ConnectDevicePickerSheetState();
}

class _ConnectDevicePickerSheetState
    extends ConsumerState<_ConnectDevicePickerSheet> {
  final ConnectRuntime _runtime = ConnectRuntime.instance;
  List<ConnectDeviceTarget> _targets = const [];
  String? _error;
  bool _discovering = true;
  bool _connecting = false;

  @override
  void initState() {
    super.initState();
    unawaited(_discover());
  }

  Future<void> _discover() async {
    setState(() {
      _discovering = true;
      _error = null;
    });
    try {
      final targets = await _runtime.discoverTrustedTargets();
      if (mounted) setState(() => _targets = targets);
    } catch (error) {
      if (mounted) setState(() => _error = 'Discovery failed: $error');
    } finally {
      if (mounted) setState(() => _discovering = false);
    }
  }

  Future<void> _chooseLocal() async {
    setState(() => _connecting = true);
    try {
      await _runtime.selectLocal();
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not switch to this device: $error');
      }
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  Future<void> _chooseTarget(ConnectDeviceTarget target) async {
    setState(() {
      _connecting = true;
      _error = null;
    });
    try {
      await _runtime.selectTarget(target);
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  void _openSettings() {
    Navigator.of(context, rootNavigator: true).pop();
    ref
        .read(appNavigationProvider.notifier)
        .showSettingsCategory(id: 'connect', title: 'Looper Connect');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Playback device',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Discover paired devices',
                    onPressed: _discovering || _connecting ? null : _discover,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.phone_android),
                title: const Text('This Device'),
                subtitle: Text(
                  _runtime.isControllingRemote
                      ? 'Switch playback back to this device'
                      : 'Playback is local',
                ),
                trailing: _runtime.isControllingRemote
                    ? null
                    : Icon(Icons.check, color: theme.colorScheme.primary),
                onTap: _connecting ? null : _chooseLocal,
              ),
              if (_discovering) const LinearProgressIndicator(),
              if (_targets.isEmpty && !_discovering)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('No paired devices found nearby.'),
                ),
              for (final target in _targets)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.devices_other),
                  title: Text(target.device.deviceName),
                  subtitle: Text(
                    target.peer != null
                        ? '${target.device.platform} · ${target.peer!.host}'
                        : target.isConnected
                        ? '${target.device.platform} · Connected'
                        : '${target.device.platform} · Not found on this network',
                  ),
                  trailing: _runtime.activeDeviceId == target.device.deviceId
                      ? Icon(Icons.check, color: theme.colorScheme.primary)
                      : target.isAvailable
                      ? null
                      : const Icon(Icons.wifi_off, size: 18),
                  enabled: target.isAvailable && !_connecting,
                  onTap: target.isAvailable && !_connecting
                      ? () => _chooseTarget(target)
                      : null,
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              if (_connecting) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(),
              ],
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _connecting ? null : _openSettings,
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Manage Looper Connect devices'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

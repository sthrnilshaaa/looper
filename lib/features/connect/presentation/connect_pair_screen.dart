import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_discovery_service.dart';
import '../connect_link.dart';
import '../connect_runtime.dart';
import 'connect_ui.dart';
import 'connect_pill.dart';

/// Opened by a scanned pairing QR (looper://connect/pair?...): shows which
/// device it is, pairs with the PIN the QR carried, then offers to start.
class ConnectPairScreen extends StatefulWidget {
  const ConnectPairScreen({super.key, required this.invite});

  final ConnectInvite invite;

  @override
  State<ConnectPairScreen> createState() => _ConnectPairScreenState();
}

enum _Stage { ready, pairing, paired }

class _ConnectPairScreenState extends State<ConnectPairScreen> {
  final _runtime = ConnectRuntime.instance;
  late final _pin = TextEditingController(text: widget.invite.pin);
  _Stage _stage = _Stage.ready;
  TrustedDevice? _device;
  String? _statusMessage;
  String? _error;
  bool _starting = false;

  ConnectInvite get _invite => widget.invite;

  @override
  void initState() {
    super.initState();
    unawaited(_checkExistingPairing());
  }

  Future<void> _checkExistingPairing() async {
    await _runtime.refreshAvailableTargets();
    final existing = _runtime.availableTargets
        .where((t) => t.device.deviceId == _invite.deviceId)
        .firstOrNull;
    if (!mounted || existing == null) return;
    setState(() {
      _device = existing.device;
      _stage = _Stage.paired;
      _statusMessage = 'Already paired with ${_invite.name}. Choose how to connect.';
    });
  }

  void _showPill(String message, {bool isError = false}) =>
      ConnectPill.show(message, isError: isError);

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _pair() async {
    final pin = _pin.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      const msg = 'Enter the 6-digit PIN shown on the other device.';
      setState(() {
        _error = msg;
        _statusMessage = null;
      });
      _showPill(msg, isError: true);
      return;
    }
    setState(() {
      _stage = _Stage.pairing;
      _error = null;
      _statusMessage = null;
    });
    try {
      // Connect has to run here too, or the devices can't reach each other
      // after pairing.
      if (!_runtime.isEnabled) await _runtime.start();
      // The QR's public key is checked during the handshake: a different
      // device answering at that address fails here.
      final device = await _runtime.pairing.pairWithPeer(
        peer: _invite.peer,
        pin: pin,
      );
      await _runtime.notifyTrustedDevicesChanged();
      HapticFeedback.mediumImpact();
      final msg = 'Paired with ${_invite.name}. Choose how to connect.';
      _showPill('Paired with ${_invite.name}!');
      if (mounted) {
        setState(() {
          _device = device;
          _stage = _Stage.paired;
          _statusMessage = msg;
        });
      }
    } catch (error) {
      final msg = _friendly(error);
      _showPill(msg, isError: true);
      if (mounted) {
        setState(() {
          _stage = _Stage.ready;
          _error = msg;
          _statusMessage = null;
        });
      }
    }
  }

  String _friendly(Object error) {
    if (error is ConnectLocalNetworkDenied) return error.toString();
    final text = error.toString();
    final lower = text.toLowerCase();
    if (lower.contains('wrong or expired pin') || lower.contains('pin')) {
      return 'The PIN was not accepted or expired. Scan the new QR code.';
    }
    if (lower.contains('identity changed')) {
      return 'The device at ${_invite.host} does not match this QR code.';
    }
    if (lower.contains('try again later')) {
      return 'Too many pairing attempts. Wait a minute and try again.';
    }
    if (text.contains('SocketException') ||
        text.contains('TimeoutException') ||
        lower.contains('connection refused') ||
        lower.contains('network is unreachable')) {
      return 'Could not reach ${_invite.name}. Make sure both devices are on '
          'the same Wi-Fi and Looper Connect is on there.';
    }
    return 'Pairing failed: $text';
  }

  Future<void> _start(ConnectDirection direction) async {
    final device = _device;
    if (device == null) return;
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      if (!_runtime.isEnabled) await _runtime.start();
      await _runtime.connect(
        ConnectDeviceTarget(device: device, peer: _invite.peer),
        direction,
      );
      final message = switch (direction) {
        ConnectDirection.bothWays => 'Listening together with ${_invite.name}.',
        ConnectDirection.toThere => 'Connected to ${_invite.name}.',
        ConnectDirection.toHere =>
          'Moved playback from ${_invite.name} to this device.',
      };
      _showPill(message);
      // Not if the user already went back: that would close the screen below.
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      final msg = 'Could not connect to ${_invite.name}: $error';
      _showPill(msg, isError: true);
      if (mounted) setState(() => _error = msg);
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final paired = _stage == _Stage.paired;
    return Theme(
      data: settingsTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s12,
              AppSpacing.s20,
              AppSpacing.s32,
            ),
            children: [
              SettingsHeader(
                title: paired ? 'Paired' : 'Pair device',
                onBack: () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(height: AppSpacing.s32),
              Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: paired
                      ? const ConnectDeviceBadge(
                          key: ValueKey('ok'),
                          icon: LucideIcons.check,
                          active: true,
                          size: 88,
                        )
                      : ConnectDeviceBadge(
                          key: const ValueKey('device'),
                          icon: connectPlatformIcon(_invite.platform),
                          size: 88,
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.s20),
              Text(
                _invite.name,
                textAlign: TextAlign.center,
                style: AppFonts.settingsStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.s6),
              Text(
                [
                  if (_invite.platform.isNotEmpty) _invite.platform,
                  _invite.host,
                ].join(' · '),
                textAlign: TextAlign.center,
                style: kSettingsRowSubtitle,
              ),
              const SizedBox(height: AppSpacing.s32),
              if (!paired) ..._pairCard() else ..._startCard(),
              if (_statusMessage != null && _error == null) ...[
                const SizedBox(height: AppSpacing.s16),
                ConnectNotice(text: _statusMessage!, success: true),
              ],
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.s16),
                ConnectNotice(text: _error!, error: true),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _pairCard() => [
    SettingsCardBox(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Pairing PIN', style: kSettingsRowTitle),
          const SizedBox(height: AppSpacing.s4),
          Text(
            _invite.pin.isEmpty
                ? 'Type the PIN shown under the QR code on the other device.'
                : 'Filled in from the QR code. Check it matches the other device.',
            style: kSettingsRowSubtitle,
          ),
          const SizedBox(height: AppSpacing.s16),
          TextField(
            controller: _pin,
            enabled: _stage == _Stage.ready,
            autofocus: _invite.pin.isEmpty,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: AppFonts.settingsStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ).copyWith(letterSpacing: 10),
            cursorColor: Colors.white,
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
              hintText: '••••••',
              hintStyle: AppFonts.settingsStyle(
                color: Colors.white24,
                fontSize: 30,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => _pair(),
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.s20),
    ConnectButton(
      label: _stage == _Stage.pairing ? 'Pairing…' : 'Pair',
      icon: LucideIcons.link,
      busy: _stage == _Stage.pairing,
      onPressed: _pair,
    ),
    const SizedBox(height: AppSpacing.s12),
    Text(
      'Both devices need to be on the same Wi-Fi network.',
      textAlign: TextAlign.center,
      style: kSettingsRowSubtitle,
    ),
  ];

  List<Widget> _startCard() => [
    Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.s4,
        bottom: AppSpacing.s10,
      ),
      child: Text('How should they connect?', style: kSettingsRowSubtitle),
    ),
    SettingsCardBox(
      child: Column(
        children: [
          for (final (i, option) in connectDirectionOptions(
            _invite.name,
          ).indexed) ...[
            if (i > 0)
              const Divider(
                height: 1,
                indent: 20,
                endIndent: 20,
                color: kSettingsSubDivider,
              ),
            ConnectDirectionTile(
              option: option,
              onTap: _starting ? null : () => _start(option.direction),
            ),
          ],
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.s20),
    ConnectButton(
      label: 'Done',
      primary: false,
      busy: _starting,
      onPressed: () => Navigator.of(context).pop(),
    ),
  ];
}

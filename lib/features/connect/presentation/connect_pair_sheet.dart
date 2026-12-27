import 'dart:async';

import 'package:flutter/material.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_runtime.dart';
import 'connect_scan_screen.dart';
import 'connect_ui.dart';

/// This device's QR code and PIN, for another device to pair with.
Future<void> showConnectPairSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ConnectPairSheet(),
    );

class ConnectPairSheet extends StatefulWidget {
  const ConnectPairSheet({super.key});

  @override
  State<ConnectPairSheet> createState() => _ConnectPairSheetState();
}

class _ConnectPairSheetState extends State<ConnectPairSheet> {
  final _runtime = ConnectRuntime.instance;
  late final Timer _ticker;
  String? _payload;
  String? _pin;
  String? _error;
  bool _making = false;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      // Only the countdown changes each second, and it redraws itself. After
      // a failure, only the refresh button tries again.
      if (_error == null &&
          _runtime.isEnabled &&
          _pin != _runtime.pairing.pin) {
        unawaited(_refresh());
      }
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_making) return;
    _making = true;
    try {
      // A PIN changed meanwhile isn't in this link; the ticker sees that.
      final pin = _runtime.pairing.pin;
      final link = await _runtime.qrLink();
      if (!mounted) return;
      setState(() {
        _payload = link;
        _pin = pin;
        _error = null;
      });
    } catch (error) {
      LoggerHelper.write('Connect pairing QR failed', error);
      if (mounted) {
        setState(() => _error = 'Could not create pairing QR: $error');
      }
    } finally {
      _making = false;
    }
  }

  void _newPin() {
    _runtime.pairing.rotatePin();
    setState(() => _error = null);
    unawaited(_refresh());
  }

  void _scan() {
    // The camera opens over the screen below, not over a closed sheet.
    final navigator = Navigator.of(context)..pop();
    unawaited(scanConnectCode(navigator.context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppBottomSheetContainer(
      child: Theme(
        data: settingsTheme(Theme.of(context)),
        child: Flexible(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConnectSheetTitle(
                  title: l10n.connectPairDevice,
                  subtitle: l10n.connectQrLocal,
                ),
                const SizedBox(height: AppSpacing.s20),
                Center(child: ConnectQr(data: _payload, maxSize: 280)),
                const SizedBox(height: AppSpacing.s16),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: ConnectColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s18,
                      AppSpacing.s12,
                      AppSpacing.s12,
                      AppSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('PIN', style: connectSubtitleStyle),
                              FittedBox(
                                child: Text(
                                  _runtime.pairing.pin ?? '------',
                                  style: connectText(
                                    size: 26,
                                    weight: 600,
                                    tracking: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        const _PinExpiry(),
                        const SizedBox(width: AppSpacing.s8),
                        ConnectIconButton(
                          icon: LucideIcons.refreshCw,
                          tooltip: 'New PIN',
                          onPressed: _newPin,
                        ),
                      ],
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.s10),
                  ConnectNotice(text: _error!, error: true),
                ],
                if (canScanConnectCode) ...[
                  const SizedBox(height: AppSpacing.s16),
                  ConnectButton(
                    label: l10n.connectScanQr,
                    icon: LucideIcons.scanLine,
                    onPressed: _scan,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Centred title and grey line on top of a Connect sheet.
class ConnectSheetTitle extends StatelessWidget {
  const ConnectSheetTitle({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        title,
        textAlign: TextAlign.center,
        style: connectText(size: 20, weight: 600, tracking: -2),
      ),
      const SizedBox(height: AppSpacing.s6),
      Text(
        subtitle,
        textAlign: TextAlign.center,
        style: connectSubtitleStyle.copyWith(height: 20 / 14),
      ),
    ],
  );
}

/// Time left on the current PIN, ticking on its own so the rest of the
/// sheet isn't rebuilt every second.
class _PinExpiry extends StatefulWidget {
  const _PinExpiry();

  @override
  State<_PinExpiry> createState() => _PinExpiryState();
}

class _PinExpiryState extends State<_PinExpiry> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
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
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => SettingsValuePill(label: _text);
}

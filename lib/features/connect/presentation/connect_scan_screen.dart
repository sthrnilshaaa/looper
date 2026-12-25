import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../connect_link.dart';
import 'connect_ui.dart';

/// The scanner needs the phone's camera; a computer pairs by PIN.
bool get canScanConnectCode => Platform.isAndroid;

/// Opens the camera; a Looper code found there opens its screen.
Future<void> scanConnectCode(BuildContext context) async {
  final code = await Navigator.of(
    context,
  ).push<String>(MaterialPageRoute(builder: (_) => const ConnectScanScreen()));
  if (code != null) ConnectLinkHandler.open(code);
}

/// Scans pairing QRs. Pops with the code.
class ConnectScanScreen extends StatefulWidget {
  const ConnectScanScreen({super.key});

  @override
  State<ConnectScanScreen> createState() => _ConnectScanScreenState();
}

class _ConnectScanScreenState extends State<ConnectScanScreen>
    with WidgetsBindingObserver {
  /// Null while Android's dialog is up.
  PermissionStatus? _camera;
  bool _wrongCode = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_askCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from Android's settings, perhaps with access allowed there.
    if (state == AppLifecycleState.resumed && _camera?.isGranted == false) {
      unawaited(_checkCamera());
    }
  }

  Future<void> _checkCamera() async {
    if (await Permission.camera.isGranted && mounted) {
      setState(() => _camera = PermissionStatus.granted);
    }
  }

  Future<void> _askCamera() async {
    final status = await Permission.camera.request();
    if (mounted) setState(() => _camera = status);
  }

  Future<void> _allowCamera() async {
    if (_camera?.isPermanentlyDenied ?? false) {
      await openAppSettings();
    } else {
      await _askCamera();
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done || !mounted) return;
    final texts = capture.barcodes.map((b) => b.rawValue).nonNulls.toList();
    for (final text in texts) {
      if (ConnectInvite.tryParse(text) != null) {
        _done = true;
        HapticFeedback.mediumImpact();
        Navigator.of(context).pop(text);
        return;
      }
    }
    if (texts.isNotEmpty && !_wrongCode) setState(() => _wrongCode = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final camera = _camera;
    return Theme(
      data: settingsTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s12,
              AppSpacing.s20,
              AppSpacing.s32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsHeader(
                  title: l10n.connectScanQr,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: AppSpacing.s20),
                if (camera == null)
                  const Spacer()
                else if (!camera.isGranted) ...[
                  ConnectNotice(text: l10n.connectCameraDenied, error: true),
                  const SizedBox(height: AppSpacing.s12),
                  ConnectButton(
                    label: camera.isPermanentlyDenied
                        ? l10n.accountOpenSettings
                        : l10n.connectCameraAllow,
                    icon: LucideIcons.camera,
                    onPressed: _allowCamera,
                  ),
                ] else ...[
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      child: MobileScanner(
                        onDetect: _onDetect,
                        errorBuilder: (_, _) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.s20),
                            child: ConnectNotice(
                              text: l10n.connectCameraFailed,
                              error: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  ConnectNotice(
                    text: _wrongCode
                        ? l10n.connectScanWrong
                        : l10n.connectScanHint,
                    error: _wrongCode,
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

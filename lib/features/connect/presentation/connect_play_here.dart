import 'dart:async';

import 'package:flutter/material.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';

import '../connect_runtime.dart';
import 'connect_ui.dart';

/// The snackbar with a "Play here" button: this phone was paused from its
/// notification while the others play on, or the device it follows is gone.
/// The same button is on the Looper Connect notification.
abstract final class ConnectPlayHere {
  static AppLifecycleListener? _lifecycle;
  static bool _toldPaused = false;
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _bar;

  static void start() {
    if (_lifecycle != null) return;
    // The pause mostly happens outside the app: said when it is opened.
    _lifecycle = AppLifecycleListener(onResume: _update);
    ConnectRuntime.instance.addListener(_update);
    _update();
  }

  static void _update() {
    final runtime = ConnectRuntime.instance;
    if (!runtime.pausedHere) {
      if (_toldPaused) {
        _toldPaused = false;
        _bar?.close();
      }
      return;
    }
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (_toldPaused ||
        (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
      return;
    }
    final names = [
      for (final target in runtime.availableTargets)
        if (target.device.deviceId == runtime.activeDevice?.deviceId ||
            runtime.zoneMembers.contains(target.device.deviceId))
          connectPeerTitle(target.device.deviceId, target.device.deviceName),
    ];
    if (names.isEmpty) return;
    _toldPaused = _show(
      currentL10n().connectStatusPausedHere(names.join(', ')),
    );
  }

  /// The followed device did not react to a tap, or is offline.
  static void showNoAnswer() {
    final device = ConnectRuntime.instance.activeDevice;
    if (device == null) return;
    _show(
      currentL10n().connectNoAnswer(
        connectPeerTitle(device.deviceId, device.deviceName),
      ),
    );
  }

  static bool _show(String message) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) return false;
    messenger.clearSnackBars();
    final bar = _bar = messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 8),
        // A snackbar with a button would else stay until it is tapped.
        persist: false,
        action: SnackBarAction(
          label: currentL10n().connectPlayHere,
          onPressed: () {
            AppHaptics.medium();
            unawaited(
              Future<void>.value(
                ConnectRuntime.instance.onPlayHere?.call(),
              ).catchError((Object error, StackTrace stack) {
                LoggerHelper.write('"Play here" failed', error, stack);
              }),
            );
          },
        ),
      ),
    );
    bar.closed.whenComplete(() {
      if (identical(_bar, bar)) _bar = null;
    });
    return true;
  }
}

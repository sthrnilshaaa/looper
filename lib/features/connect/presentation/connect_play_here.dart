import 'dart:async';

import 'package:flutter/material.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';

import '../connect_runtime.dart';
import 'connect_request_sheet.dart';
import 'connect_ui.dart';

/// Asks "Play here?" in a sheet: this phone was paused from its notification
/// while the others play on, or the device it follows is gone. It stays until
/// the user picks, or there is nothing left to ask. The same button is on the
/// Looper Connect notification.
abstract final class ConnectPlayHere {
  static AppLifecycleListener? _lifecycle;
  static bool _toldPaused = false;
  static bool _open = false;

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
      _toldPaused = false; // An open sheet closes itself.
      return;
    }
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (_toldPaused ||
        (lifecycle != null && lifecycle != AppLifecycleState.resumed)) {
      return;
    }
    final playing = [
      for (final target in runtime.availableTargets)
        if (target.device.deviceId == runtime.activeDevice?.deviceId ||
            runtime.zoneMembers.contains(target.device.deviceId))
          target.device,
    ];
    if (playing.isEmpty) return;
    _toldPaused = _ask(
      deviceId: playing.first.deviceId,
      title: [
        for (final d in playing) connectPeerTitle(d.deviceId, d.deviceName),
      ].join(', '),
      message: (names) => currentL10n().connectStatusPausedHere(names),
      stillOpen: () => runtime.pausedHere,
    );
  }

  /// The followed device did not react to a tap, or is offline.
  static void showNoAnswer() {
    final runtime = ConnectRuntime.instance;
    final device = runtime.activeDevice;
    if (device == null) return;
    _ask(
      deviceId: device.deviceId,
      title: connectPeerTitle(device.deviceId, device.deviceName),
      message: (name) => currentL10n().connectNoAnswer(name),
      stillOpen: () => runtime.activeDevice?.deviceId == device.deviceId,
    );
  }

  static bool _ask({
    required String deviceId,
    required String title,
    required String Function(String name) message,
    required bool Function() stillOpen,
  }) {
    if (_open || rootNavigatorKey.currentState == null) return false;
    _open = true;
    // May be called while a frame is being built.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) async {
        try {
          final context = rootNavigatorKey.currentContext;
          if (context == null || !context.mounted || !stillOpen()) return;
          final play = await showModalBottomSheet<bool>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => ConnectPromptSheet(
              deviceId: deviceId,
              title: title,
              subtitle: message(title),
              accept: context.l10n.connectPlayHere,
              stillOpen: stillOpen,
            ),
          );
          if (play == true) await ConnectRuntime.instance.onPlayHere?.call();
        } catch (error, stack) {
          LoggerHelper.write('"Play here" failed', error, stack);
        } finally {
          _open = false;
        }
      })
      ..ensureVisualUpdate();
    return true;
  }
}

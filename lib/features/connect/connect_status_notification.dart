import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/features/connect/connect_runtime.dart';
import 'package:looper_player/features/connect/presentation/connect_ui.dart';

/// Shows and updates the Android "Looper Connect" notification
/// (ConnectService.kt), which also keeps the link open in the background.
class ConnectStatusNotification {
  ConnectStatusNotification._();
  static final ConnectStatusNotification instance =
      ConnectStatusNotification._();

  static const _channel = MethodChannel('com.looper.player/connect_network');

  /// The service runs for as long as Connect is on: once stopped, Android
  /// doesn't let it start again until the app is opened, and the others can't
  /// reach a frozen app. After a lost link the phone is kept awake this long,
  /// to link again; later it may sleep, so waiting costs little battery.
  static const awakeTime = Duration(minutes: 2);

  final ConnectRuntime _runtime = ConnectRuntime.instance;
  AppLifecycleListener? _lifecycle;
  Timer? _awakeTimer;
  String _lastNames = '';
  bool _keepAwake = false;
  ({String text, bool linked, bool playHere})? _shown;
  Future<void> _tail = Future<void>.value();

  void start() {
    if (!Platform.isAndroid) return;
    startForTest();
  }

  @visibleForTesting
  void startForTest() {
    if (_lifecycle != null) return;
    // Retries a start Android refused while the app was in the background.
    _lifecycle = AppLifecycleListener(onResume: _update);
    _runtime.addListener(_update);
    _update();
  }

  void _update() {
    final wanted = _wanted();
    if (wanted == _shown) return;
    _shown = wanted;
    _tail = _tail.then((_) => _send(wanted));
  }

  ({String text, bool linked, bool playHere})? _wanted() {
    final l10n = currentL10n();
    final linked = [
      for (final target in _runtime.availableTargets)
        if (target.isConnected)
          connectPeerTitle(target.device.deviceId, target.device.deviceName),
    ];
    if (linked.isNotEmpty) {
      _awakeTimer?.cancel();
      _awakeTimer = null;
      _keepAwake = true;
      _lastNames = linked.join(', ');
      final playing = [
        for (final target in _runtime.availableTargets)
          if (target.isConnected &&
              (target.device.deviceId == _runtime.activeDeviceId ||
                  _runtime.zoneMembers.contains(target.device.deviceId)))
            connectPeerTitle(target.device.deviceId, target.device.deviceName),
      ];
      return (
        text: _runtime.pausedHere && playing.isNotEmpty
            ? l10n.connectStatusPausedHere(playing.join(', '))
            : l10n.connectStatusLinked(_lastNames),
        linked: true,
        playHere: _runtime.pausedHere,
      );
    }
    // Connect is off, or no device is paired.
    if (!_runtime.isEnabled || _runtime.availableTargets.isEmpty) {
      _awakeTimer?.cancel();
      _awakeTimer = null;
      _keepAwake = false;
      _lastNames = '';
      return null;
    }
    if (_keepAwake) {
      _awakeTimer ??= Timer(awakeTime, () {
        _keepAwake = false;
        _update();
      });
    }
    // Nothing linked since the start: every paired device is waited for.
    final names = _lastNames.isNotEmpty
        ? _lastNames
        : [
            for (final target in _runtime.availableTargets)
              connectPeerTitle(
                target.device.deviceId,
                target.device.deviceName,
              ),
          ].join(', ');
    return (
      text: l10n.connectStatusWaiting(names),
      linked: _keepAwake,
      playHere: _runtime.pausedHere,
    );
  }

  Future<void> _send(
    ({String text, bool linked, bool playHere})? status,
  ) async {
    try {
      if (status == null) {
        await _channel.invokeMethod<void>('hideConnectStatus');
        return;
      }
      final shown = await _channel.invokeMethod<bool>('showConnectStatus', {
        'text': status.text,
        'linked': status.linked,
        if (status.playHere) 'playHere': currentL10n().connectPlayHere,
      });
      // Not shown: forget it, so the next change or app start tries again.
      if (shown != true && _shown == status) _shown = null;
    } catch (error, stack) {
      LoggerHelper.write('Connect notification failed', error, stack);
    }
  }
}

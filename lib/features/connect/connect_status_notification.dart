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

  /// After a lost link the service stays this long: once stopped, Android
  /// doesn't let it start again until the app is opened. No locks are held
  /// meanwhile, so it costs little battery.
  static const waitTime = Duration(hours: 2);

  final ConnectRuntime _runtime = ConnectRuntime.instance;
  AppLifecycleListener? _lifecycle;
  Timer? _waitTimer;
  String _lastNames = '';
  bool _waitedOut = false;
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
      _waitTimer?.cancel();
      _waitTimer = null;
      _waitedOut = false;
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
    // Nothing was linked, Connect is off, or the last device was unpaired.
    if (_shown == null || _lastNames.isEmpty || _waitedOut || _runtime.availableTargets.isEmpty) {
      _waitTimer?.cancel();
      _waitTimer = null;
      return null;
    }
    _waitTimer ??= Timer(waitTime, () {
      _waitedOut = true;
      _update();
    });
    // A dropped link gets time to come back, and so does the button.
    return (
      text: l10n.connectStatusWaiting(_lastNames),
      linked: false,
      playHere: _runtime.pausedHere,
    );
  }

  Future<void> _send(({String text, bool linked, bool playHere})? status) async {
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

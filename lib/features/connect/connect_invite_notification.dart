import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';

import 'connect_desktop_notifications.dart';
import 'connect_profile.dart';
import 'connect_requests.dart';
import 'connect_runtime.dart';
import 'presentation/connect_ui.dart';

/// Android notification for an invite while Looper isn't on screen
/// (ConnectInviteNotification.kt), with "Connect" and "Not now". In the app
/// the invite is a sheet (ConnectRequestPrompt).
abstract final class ConnectInviteNotification {
  static const _channel = MethodChannel('com.looper.player/connect_network');
  static AppLifecycleListener? _lifecycle;
  static String? _shownId;

  static void start() {
    if (Platform.isAndroid || Platform.isLinux || Platform.isMacOS) {
      startForTest();
    }
  }

  @visibleForTesting
  static void startForTest() {
    if (_lifecycle != null) return;
    // Also when the user leaves the app with the question still open.
    _lifecycle = AppLifecycleListener(onStateChange: (_) => _update());
    ConnectRuntime.instance.addListener(_update);
    _update();
  }

  static void _update() {
    final runtime = ConnectRuntime.instance;
    // On Android an inactive activity can still be showing the invite sheet.
    final away = switch (WidgetsBinding.instance.lifecycleState) {
      AppLifecycleState.inactive =>
        defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS,
      AppLifecycleState.hidden ||
      AppLifecycleState.paused ||
      AppLifecycleState.detached => true,
      _ => false,
    };
    final request = away ? runtime.requests.incoming : null;
    final id = request?.inviteId;
    if (id == _shownId) return;
    _shownId = id;
    if (request == null || id == null) {
      unawaited(_call('hideInvite'));
      return;
    }
    final deviceId = request.deviceId;
    final name = runtime.availableTargets
        .where((t) => t.device.deviceId == deviceId)
        .firstOrNull
        ?.device
        .deviceName;
    final l10n = currentL10n();
    unawaited(
      _call('showInvite', {
        'id': id,
        'from': connectPeerTitle(deviceId, name ?? 'Looper'),
        'text': l10n.connectInviteText,
        'accept': l10n.connectConnect,
        'decline': l10n.connectNotNow,
        'photo': ConnectProfiles.instance.peer(deviceId)?.photoPath,
        // Android takes it away even if Looper is closed meanwhile.
        'timeoutMs': ConnectRequests.timeout.inMilliseconds,
      }),
    );
  }

  /// A button of the notification. Only for the invite it was shown for: a
  /// late tap must not accept a newer one.
  static Future<void> answer(Object? arguments) async {
    if (arguments case {'id': final String id, 'accept': final bool accept}) {
      final requests = ConnectRuntime.instance.requests;
      final request = requests.incoming;
      if (request?.inviteId != id) return;
      await requests.answer(request!, accept: accept);
    }
  }

  static Future<void> _call(
    String method, [
    Map<String, Object?> arguments = const {},
  ]) async {
    try {
      if (defaultTargetPlatform == TargetPlatform.linux) {
        await ConnectDesktopNotifications.instance.update(method, arguments);
      } else {
        await _channel.invokeMethod<void>(method, arguments);
      }
    } catch (error, stack) {
      LoggerHelper.write('Connect invite notification failed', error, stack);
    }
  }
}

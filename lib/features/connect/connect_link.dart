import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:looper_player/core/motion/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'connect_chat_notification.dart';
import 'connect_invite_notification.dart';
import 'connect_lan_cache.dart';
import 'connect_music_code.dart';
import 'connect_peer.dart';
import 'connect_requests.dart';
import 'presentation/connect_chat_sheet.dart';
import 'presentation/connect_pair_screen.dart';
import 'connect_runtime.dart';
import 'presentation/connect_pill.dart';
import 'presentation/connect_play_here.dart';
import 'presentation/connect_request_sheet.dart';
import 'presentation/connect_ui.dart';

/// What a pairing QR carries: enough to reach the device and prove it is the
/// one shown (its public key), plus the one-time PIN.
class ConnectInvite {
  const ConnectInvite({
    required this.deviceId,
    required this.name,
    required this.platform,
    required this.host,
    required this.port,
    required this.pin,
    required this.publicKeyBase64,
  });

  final String deviceId;
  final String name;
  final String platform;
  final String host;
  final int port;
  final String pin;
  final String publicKeyBase64;

  ConnectPeer get peer => ConnectPeer(
    deviceId: deviceId,
    name: name,
    platform: platform,
    host: host,
    port: port,
    publicKeyBase64: publicKeyBase64,
  );

  /// `looper://connect/pair?...` - a phone camera opens it in the app.
  Uri toUri() => Uri(
    scheme: 'looper',
    host: 'connect',
    path: '/pair',
    queryParameters: {
      'id': deviceId,
      'n': name,
      'pl': platform,
      'h': host,
      'p': '$port',
      'pin': pin,
      'k': publicKeyBase64,
    },
  );

  factory ConnectInvite.fromPayload(Map<String, Object?> payload) =>
      ConnectInvite(
        deviceId: payload['deviceId'] as String,
        name: payload['name'] as String,
        platform: (payload['platform'] as String?) ?? '',
        host: payload['host'] as String,
        port: payload['port'] as int,
        pin: (payload['pin'] as String?) ?? '',
        publicKeyBase64: payload['pubKey'] as String,
      );

  /// The Wi-Fi half of the QR that Looper Music shows, or null. Its other half
  /// is an internet link, which only works between two Looper Music phones.
  static ConnectInvite? _fromLooperMusic(String text) {
    final local = RegExp(
      r'&h=([0-9A-Fa-f.:]+)&p=(\d{1,5})&pin=(\d{6})',
    ).firstMatch(text);
    final owner = readLooperMusicCode(text);
    if (local == null || owner == null) return null;
    return _validated(
      deviceId: owner.deviceId,
      name: owner.name,
      platform: owner.platform,
      host: local[1],
      port: int.parse(local[2]!),
      pin: local[3],
      key: owner.publicKeyBase64,
    );
  }

  /// Reads a pairing link, Looper Music's QR, or the JSON older builds used.
  static ConnectInvite? tryParse(String text) {
    final trimmed = text.trim();
    try {
      if (trimmed.startsWith('{')) {
        final json = jsonDecode(trimmed);
        if (json is! Map) return null;
        return _validated(
          deviceId: json['deviceId'],
          name: json['name'],
          platform: json['platform'] ?? '',
          host: json['host'],
          port: json['port'],
          pin: json['pin'] ?? '',
          key: json['pubKey'],
        );
      }
      final music = _fromLooperMusic(trimmed);
      if (music != null) return music;
      final uri = Uri.parse(trimmed);
      if (uri.scheme != 'looper' || uri.host != 'connect') return null;
      final q = uri.queryParameters;
      return _validated(
        deviceId: q['id'],
        name: q['n'],
        platform: q['pl'] ?? '',
        host: q['h'],
        port: int.tryParse(q['p'] ?? ''),
        pin: q['pin'] ?? '',
        key: q['k'],
      );
    } catch (_) {
      return null;
    }
  }

  static ConnectInvite? _validated({
    required Object? deviceId,
    required Object? name,
    required Object? platform,
    required Object? host,
    required Object? port,
    required Object? pin,
    required Object? key,
  }) {
    if (deviceId is! String || deviceId.isEmpty || deviceId.length > 128) {
      return null;
    }
    if (host is! String || InternetAddress.tryParse(host) == null) return null;
    if (port is! int || port <= 0 || port > 65535) return null;
    if (key is! String || key.isEmpty || key.length > 256) return null;
    final safePin = pin is String && RegExp(r'^\d{6}$').hasMatch(pin)
        ? pin
        : '';
    final safeName = name is String && name.trim().isNotEmpty
        ? name.trim()
        : 'Looper device';
    return ConnectInvite(
      deviceId: deviceId,
      name: safeName.length > 64 ? safeName.substring(0, 64) : safeName,
      platform: platform is String ? platform : '',
      host: host,
      port: port,
      pin: safePin,
      publicKeyBase64: key,
    );
  }
}

/// Opens the pair screen when a pairing QR link launches or reaches the app
/// (Android: MainActivity's `connect_link` channel). On macOS the channel only
/// carries the notification answers (ConnectNotifications.swift).
class ConnectLinkHandler with WidgetsBindingObserver {
  ConnectLinkHandler._();

  static final ConnectLinkHandler _instance = ConnectLinkHandler._();
  static const _channel = MethodChannel('com.looper.player/connect_link');
  static GlobalKey<NavigatorState>? _navigator;
  static bool _started = false;
  static String? _lastHandledKey;
  static DateTime? _lastHandledAt;

  static void start(GlobalKey<NavigatorState> navigator) {
    _navigator = navigator;
    ConnectPlayHere.start();
    ConnectLanCache.instance.onSaved = (name) =>
        ConnectPill.show('Received “$name”', icon: Icons.download_done_rounded);
    // Nobody is looking: don't leave a stale message for later.
    bool visible() {
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      return lifecycle == null || lifecycle == AppLifecycleState.resumed;
    }

    ConnectRequestPrompt.start(navigator);
    ConnectInviteNotification.start();
    ConnectRuntime.instance
      ..requests.onError = ((error) {
        if (visible()) _showNotice(connectErrorText(error));
      })
      ..requests.onAnswer = ((deviceId, answer) {
        if (!visible()) return;
        final runtime = ConnectRuntime.instance;
        final device = runtime.availableTargets
            .where((t) => t.device.deviceId == deviceId)
            .firstOrNull
            ?.device;
        if (device == null) return;
        final name = connectUserName(deviceId, device.deviceName);
        switch (answer) {
          case ConnectInviteAnswer.accepted:
            final mode = runtime.directionFor(deviceId);
            if (mode != null) ConnectPill.showMode(mode, device);
          case ConnectInviteAnswer.declined:
            ConnectPill.show(
              currentL10n().connectInviteDeclined,
              title: name,
              icon: LucideIcons.x,
              deviceId: deviceId,
            );
          case ConnectInviteAnswer.noAnswer:
            ConnectPill.show(
              currentL10n().connectNoAnswer(name),
              icon: LucideIcons.x,
              deviceId: deviceId,
            );
        }
      })
      ..onDeviceOnline = (target) {
        if (!visible()) return;
        final device = target.device;
        final link = connectLinkType(target);
        ConnectPill.show(
          [currentL10n().connectOnline, if (link.isNotEmpty) link].join(' · '),
          title: connectUserName(device.deviceId, device.deviceName),
          icon: LucideIcons.wifi,
          deviceId: device.deviceId,
        );
      }
      ..onModeChangedByPeer = (device, direction) {
        if (!visible()) return;
        ConnectPill.showMode(direction, device);
      }
      ..room.onActivity = (activity) {
        if (activity.isMine || !activity.kind.inPlayer || !visible()) return;
        // Already in the list the user is looking at.
        if (ConnectRuntime.instance.room.isOnScreen) return;
        ConnectPill.show(
          connectActivityAction(activity),
          title: switch (activity.byId) {
            final id? => connectUserName(id, activity.byName),
            null => null,
          },
          icon: connectActivityIcon(activity.kind),
          deviceId: activity.byId,
          // Both pictures while listening together, as when "Both" is picked.
          withFace: ConnectRuntime.instance.zoneMembers.contains(activity.byId),
          isMinor: true,
        );
      }
      ..room.onMessage = (message) {
        if (Platform.isLinux || Platform.isMacOS || !visible()) {
          unawaited(ConnectChatNotification.show(message));
          return;
        }
        if (ConnectRuntime.instance.room.isOnScreen) return;
        unawaited(ConnectChatNotification.playSound());
        ConnectPill.show(
          message.text,
          title: message.fromName,
          icon: LucideIcons.messageCircle,
          deviceId: message.fromId,
          isPrivate: true,
          onTap: _openChat,
        );
      };
    if (!Platform.isAndroid && !Platform.isLinux && !Platform.isMacOS) return;
    if (!_started) {
      _started = true;
      WidgetsBinding.instance.addObserver(_instance);
      if (Platform.isLinux) return;
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onLink' && call.arguments is String) {
          open(call.arguments as String);
        } else if (call.method == 'onInviteAnswer') {
          await ConnectInviteNotification.answer(call.arguments);
        } else if (call.method == 'onChatReply') {
          return ConnectChatNotification.reply(call.arguments);
        } else if (call.method == 'onChatRead') {
          ConnectChatNotification.markRead();
        }
        return null;
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(checkPendingLink());
    });
  }

  /// Checks Android for a launch/pending QR link (handles cold starts and
  /// Activity recreation on a cached Flutter engine).
  static Future<void> checkPendingLink() async {
    if (!Platform.isAndroid) return;
    try {
      final link = await _channel.invokeMethod<String>('takeInitialLink');
      if (link != null && link.isNotEmpty) open(link);
    } catch (error) {
      LoggerHelper.write('Connect link: no initial link', error);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (ConnectRuntime.instance.room.isOnScreen) {
        ConnectChatNotification.hide();
        ConnectRuntime.instance.room.markRead();
      }
      ConnectRuntime.instance.cameToFront();
      unawaited(checkPendingLink());
    }
  }

  static void _showNotice(String message) {
    ConnectPill.show(message, isError: true);
  }

  static void _openChat() => WidgetsBinding.instance
    ..addPostFrameCallback((_) {
      final context = _navigator?.currentContext;
      if (context == null || ConnectRuntime.instance.room.isOnScreen) return;
      unawaited(showConnectChatSheet(context));
    })
    ..ensureVisualUpdate();

  static void open(String link) {
    // A tap on a chat notification.
    if (Uri.tryParse(link)?.path == '/chat' && link.startsWith('looper:')) {
      _openChat();
      return;
    }
    final invite = ConnectInvite.tryParse(link);
    if (invite == null) {
      LoggerHelper.write('Connect link ignored: not a pairing link');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showNotice('Invalid or unsupported Looper Connect link.');
      });
      return;
    }
    // Avoid pushing the same QR twice if onNewIntent + resumed both fire.
    final key =
        '${invite.deviceId}:${invite.host}:${invite.port}:${invite.pin}';
    final now = DateTime.now();
    if (_lastHandledKey == key &&
        _lastHandledAt != null &&
        now.difference(_lastHandledAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastHandledKey = key;
    _lastHandledAt = now;
    LoggerHelper.write(
      'Connect link opened for ${invite.name} (${invite.host}:${invite.port})',
    );
    _push(ConnectPairScreen(invite: invite), invite.name);
  }

  static void _push(Widget screen, String what) {
    var attempts = 0;
    void push() {
      final navigator = _navigator?.currentState;
      if (navigator == null) {
        // The app is still starting: try again next frame, for a while.
        if (++attempts > 300) {
          _showNotice('Could not open pairing screen for $what.');
          return;
        }
        WidgetsBinding.instance.addPostFrameCallback((_) => push());
        WidgetsBinding.instance.scheduleFrame();
        return;
      }
      unawaited(navigator.push(drillRoute<void>(screen)));
    }

    push();
  }
}

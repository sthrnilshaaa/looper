import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:window_manager/window_manager.dart';

import 'connect_desktop_notifications.dart';
import 'connect_profile.dart';
import 'connect_room.dart';
import 'connect_runtime.dart';

/// Chat notifications and sound preferences for Looper Connect.
abstract final class ConnectChatNotification {
  static const _channel = MethodChannel('com.looper.player/connect_network');
  static const _key = 'connect_chat_notifications_v1';
  static const _soundKey = 'connect_chat_sound_v1';
  static bool _shown = false;
  static DateTime? _soundAt;

  static final enabled = ValueNotifier(true);
  static final sound = ValueNotifier(true);

  /// Chat with devices that are online but not Live, on every platform.
  static const _onlineKey = 'connect_chat_online_v1';
  static final online = ValueNotifier(true);

  static Future<void> setOnline(bool value) async {
    online.value = value;
    await LocalJsonStore.write(_onlineKey, value);
  }

  static Future<void> load() async {
    enabled.value = await LocalJsonStore.read(_key) != false;
    sound.value = await LocalJsonStore.read(_soundKey) != false;
    online.value = await LocalJsonStore.read(_onlineKey) != false;
  }

  static Future<void> setSound(bool value) async {
    sound.value = value;
    _soundAt = null;
    // Lets the user hear what they just turned on.
    if (value) unawaited(_playSound());
    await LocalJsonStore.write(_soundKey, value);
  }

  static Future<void> playSound() async {
    if (!Platform.isAndroid && !Platform.isLinux && !Platform.isMacOS) return;
    await load();
    await _playSound();
  }

  static Future<void> _playSound() async {
    if (!sound.value) return;
    // A device that links again brings all it missed at once: one sound.
    final now = DateTime.now(), last = _soundAt;
    if (last != null && now.difference(last).abs().inMilliseconds < 1500) {
      return;
    }
    _soundAt = now;
    if (Platform.isLinux || Platform.isMacOS) {
      await SystemSound.play(SystemSoundType.alert);
    } else if (Platform.isAndroid) {
      await _call('playChatSound');
    }
  }

  static Future<void> setEnabled(bool value) async {
    enabled.value = value;
    if (!value) hide();
    await LocalJsonStore.write(_key, value);
  }

  static Future<void> show(ConnectChatMessage message) async {
    if (!Platform.isAndroid && !Platform.isLinux && !Platform.isMacOS) return;
    if (Platform.isLinux || Platform.isMacOS) {
      try {
        if (await windowManager.isFocused()) return;
      } catch (error, stack) {
        LoggerHelper.write(
          'Could not check chat notification focus',
          error,
          stack,
        );
        return;
      }
    }
    // Read again: the app may have started without opening the settings.
    await load();
    if (!enabled.value) return;
    _shown = true;
    if (Platform.isAndroid) unawaited(_playSound());
    final l10n = currentL10n();
    await _call('showChatMessage', {
      'channel': l10n.connectChat,
      'sound': sound.value,
      'you': l10n.connectChatYou,
      'reply': l10n.connectChatReply,
      'read': l10n.connectChatMarkRead,
      'offline': l10n.connectChatNobody,
      'group': ConnectRuntime.instance.room.linked().length > 1,
      'fromId': message.fromId,
      'from': message.fromName,
      'text': message.text,
      'photo': ConnectProfiles.instance.peer(message.fromId)?.photoPath,
    });
  }

  /// Written in the notification. False when nobody is linked to get it.
  static Future<bool> reply(Object? text) async {
    if (text is! String) return false;
    final room = ConnectRuntime.instance.room;
    final sent = await room.sendMessage(text) != null;
    if (sent) room.markRead();
    return sent;
  }

  /// "Mark as read" in the notification, which is gone by then.
  static void markRead() {
    _shown = false;
    ConnectRuntime.instance.room.markRead();
  }

  /// The chat was read in the app.
  static void hide() {
    if (!_shown) return;
    _shown = false;
    unawaited(_call('hideChatMessages'));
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
      LoggerHelper.write('Connect chat notification failed', error, stack);
    }
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:dbus/dbus.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:window_manager/window_manager.dart';

import 'connect_chat_notification.dart';
import 'connect_invite_notification.dart';
import 'connect_link.dart';

/// Uses the Linux desktop's notification service. A chat and an invitation
/// have independent lifetimes, so replying cannot dismiss a pending invite.
class ConnectDesktopNotifications {
  static final instance = ConnectDesktopNotifications._();
  static const _service = 'org.freedesktop.Notifications';
  final _server = DBusRemoteObject(
    DBusClient.session(),
    name: _service,
    path: DBusObjectPath('/org/freedesktop/Notifications'),
  );
  int _chat = 0, _invite = 0;
  String? _inviteId;
  final _messages = <String>[];
  Future<void> _pending = Future.value();

  ConnectDesktopNotifications._() {
    for (final name in ['ActionInvoked', 'NotificationClosed']) {
      DBusRemoteObjectSignalStream(
        object: _server,
        interface: _service,
        name: name,
        signature: DBusSignature(name == 'ActionInvoked' ? 'us' : 'uu'),
      ).listen((signal) {
        final id = signal.values.first.asUint32();
        if (name == 'NotificationClosed') {
          if (id == _chat) {
            _chat = 0;
            _messages.clear();
          }
          if (id == _invite) _invite = 0;
        } else {
          unawaited(
            _action(id, signal.values.last.asString()).catchError(_log),
          );
        }
      }, onError: _log);
    }
  }

  static void _log(Object error, StackTrace stack) =>
      LoggerHelper.write('Desktop Connect notification failed', error, stack);

  Future<void> _action(int id, String action) async {
    if (id == _chat) {
      if (action == 'read') {
        ConnectChatNotification.hide();
        ConnectChatNotification.markRead();
      } else if (action == 'default' || action == 'reply') {
        await _present();
        ConnectLinkHandler.open('looper://connect/chat');
      }
    } else if (id == _invite) {
      if (action == 'default') {
        await _present();
      } else if (action == 'accept:$_inviteId' ||
          action == 'decline:$_inviteId') {
        await ConnectInviteNotification.answer({
          'id': _inviteId,
          'accept': action.startsWith('accept:'),
        });
      }
    }
  }

  Future<void> _present() async {
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
  }

  // Serialize replacements and withdrawals, including bursts of chat messages.
  Future<void> update(String method, Map<String, Object?> args) {
    return _pending = _pending
        .then((_) => _update(method, args))
        .catchError(_log);
  }

  Future<void> _update(String method, Map<String, Object?> args) async {
    final chat = method == 'showChatMessage' || method == 'hideChatMessages';
    final previous = chat ? _chat : _invite;
    if (method.startsWith('hide')) {
      if (chat) {
        _chat = 0;
        _messages.clear();
      } else {
        _invite = 0;
        _inviteId = null;
      }
      if (previous != 0) {
        await _server.callMethod(_service, 'CloseNotification', [
          DBusUint32(previous),
        ]);
      }
      return;
    }
    if (chat && await windowManager.isFocused()) return;
    final from = args['from'] as String, text = args['text'] as String;
    final actions = ['default', chat ? args['channel'] as String : from];
    if (chat) {
      _messages.add('$from: $text');
      if (_messages.length > 5) _messages.removeAt(0);
      actions.addAll([
        'reply',
        args['reply'] as String,
        'read',
        args['read'] as String,
      ]);
    } else {
      actions.addAll([
        'decline:${args['id']}',
        args['decline'] as String,
        'accept:${args['id']}',
        args['accept'] as String,
      ]);
    }
    final body = chat ? _messages.join('\n') : text;
    final result = await _server.callMethod(_service, 'Notify', [
      DBusString('Looper Player'),
      DBusUint32(previous),
      DBusString(args['photo'] as String? ?? 'looper-player'),
      DBusString(chat ? args['channel'] as String : from),
      DBusString(const HtmlEscape(HtmlEscapeMode.element).convert(body)),
      DBusArray.string(actions),
      DBusDict.stringVariant({
        'category': DBusString(chat ? 'im.received' : 'network'),
        'urgency': DBusByte(chat ? 1 : 2),
        if (chat && args['sound'] == false) 'suppress-sound': DBusBoolean(true),
        if (chat && args['sound'] == true)
          'sound-name': DBusString('message-new-instant'),
      }),
      DBusInt32(chat ? -1 : args['timeoutMs'] as int),
    ], replySignature: DBusSignature('u'));
    final id = result.returnValues.single.asUint32();
    if (chat) {
      _chat = id;
    } else {
      _invite = id;
      _inviteId = args['id'] as String;
    }
  }
}

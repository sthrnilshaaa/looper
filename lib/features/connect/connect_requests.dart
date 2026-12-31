import 'dart:async';
import 'dart:math' as math;

import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/logger_helper.dart';

enum ConnectInviteAnswer { accepted, declined, noAnswer }

/// A question for the user of this device: join [deviceId]?
class ConnectRequest {
  const ConnectRequest(this.deviceId, {this.inviteId});

  final String deviceId;

  /// Null when this is about the session from before Looper was closed.
  final String? inviteId;
  bool get isRejoin => inviteId == null;
}

enum _Past { waiting, allowed, declined }

/// Asks before devices play together: an invite has to be accepted on the
/// other device, and a session from before a restart on this one.
class ConnectRequests {
  ConnectRequests({
    required this.send,
    required this.join,
    required this.resume,
    required this.leave,
    required this.onChanged,
  });

  static const timeout = Duration(minutes: 1);

  /// An older session is not brought up again.
  static const _keep = Duration(hours: 24);
  static const _key = 'connect_last_session_v1';

  final Future<void> Function(String deviceId, Map<String, Object?> message)
  send;

  /// Starts listening together with a device.
  final Future<void> Function(String deviceId) join;

  /// Takes up the session in a `session_direction` message that was held.
  final Future<void> Function(String deviceId, Map<String, dynamic> held)
  resume;

  /// Tells a device that this one is not coming back to its session.
  final Future<void> Function(String deviceId, Map<String, dynamic>? held)
  leave;
  final void Function() onChanged;

  /// The user said yes to [deviceId], or it said yes to us.
  void Function(String deviceId)? onAllowed;

  /// How an invite sent from here, or a rejoin, ended.
  void Function(String deviceId, ConnectInviteAnswer answer)? onAnswer;
  void Function(Object error)? onError;

  String localId = '';
  final Map<String, ({String id, Timer timer})> _sent = {};
  final Map<String, ({ConnectRequest request, Timer timer})> _received = {};

  /// Devices of the session before the restart, and what the user decided.
  final Map<String, _Past> _past = {};
  final Map<String, Map<String, dynamic>> _held = {};
  final Map<String, ConnectRequest> _rejoins = {};
  final Set<String> _linked = {};

  /// The other side of a rejoin: devices that were restarted and are asking
  /// their user whether to come back to the session still on here.
  final Set<String> _rejoining = {};

  /// Last session: device id to when it was last seen in use (epoch ms).
  Map<String, int> _saved = {};
  bool _loaded = false;

  bool isInviting(String deviceId) => _sent.containsKey(deviceId);

  /// Invites waited on by [ask]: the caller joins, not [join].
  final Map<String, Completer<bool>> _asking = {};

  /// Invites [deviceId] and says whether it accepted, without joining.
  Future<bool> ask(String deviceId) async {
    if (_asking[deviceId] case final waiting?) return waiting.future;
    final answer = _asking[deviceId] = Completer();
    try {
      await invite(deviceId);
    } catch (_) {
      _asking.remove(deviceId);
      rethrow;
    }
    return answer.future;
  }

  void _answerAsk(String deviceId, bool accepted) =>
      _asking.remove(deviceId)?.complete(accepted);

  /// [deviceId] was restarted, and its user has not said yet whether it comes
  /// back.
  bool isRejoining(String deviceId) => _rejoining.contains(deviceId);
  bool get hasSentInvite => _sent.isNotEmpty;

  /// Nothing from [deviceId] may start playback here until the user answers.
  bool isWaiting(String deviceId) => _past[deviceId] == _Past.waiting;

  /// The question to show now; null when there is none.
  ConnectRequest? get incoming =>
      _received.values.firstOrNull?.request ??
      _past.entries
          .where((e) => e.value == _Past.waiting && _linked.contains(e.key))
          .map((e) => _rejoins[e.key] ??= ConnectRequest(e.key))
          .firstOrNull;

  bool isOpen(ConnectRequest request) => request.isRejoin
      ? isWaiting(request.deviceId)
      : identical(_received[request.deviceId]?.request, request);

  // ---- Invites ----

  Future<void> invite(String deviceId) async {
    if (isInviting(deviceId)) return;
    if (isWaiting(deviceId)) {
      // The other device is still in that session: this is a yes to it.
      return answer(ConnectRequest(deviceId), accept: true);
    }
    final id =
        '${DateTime.now().microsecondsSinceEpoch}'
        '-${math.Random().nextInt(1 << 32)}';
    _sent[deviceId] = (
      id: id,
      timer: Timer(timeout, () {
        cancelInvite(deviceId);
        onAnswer?.call(deviceId, ConnectInviteAnswer.noAnswer);
      }),
    );
    onChanged();
    try {
      await send(deviceId, {'type': 'connect_invite', 'id': id});
    } catch (_) {
      _endSent(deviceId);
      rethrow;
    }
  }

  void cancelInvite(String deviceId) {
    final id = _endSent(deviceId);
    _answerAsk(deviceId, false);
    if (id == null) return;
    _trySend(deviceId, {'type': 'connect_invite_cancel', 'id': id});
  }

  String? _endSent(String deviceId) {
    final sent = _sent.remove(deviceId);
    if (sent == null) return null;
    sent.timer.cancel();
    onChanged();
    return sent.id;
  }

  void _endReceived(String deviceId) {
    final received = _received.remove(deviceId);
    if (received == null) return;
    received.timer.cancel();
    onChanged();
  }

  /// Handles an invite message; false when [message] is something else.
  bool receive(String deviceId, Map<String, dynamic> message) {
    final id = message['id'];
    switch (message['type']) {
      case 'connect_rejoin_asking':
        if (_rejoining.add(deviceId)) onChanged();
        return true;
      case 'connect_invite':
        if (id is! String) return true;
        if (isInviting(deviceId)) {
          // Both invited each other, so both want it. Only one may start the
          // session, or each would follow the other.
          _endSent(deviceId);
          _past.remove(deviceId);
          onAllowed?.call(deviceId);
          if (_asking.containsKey(deviceId)) {
            _answerAsk(deviceId, true);
            return true;
          }
          if (localId.compareTo(deviceId) < 0) unawaited(_join(deviceId));
          return true;
        }
        _received.remove(deviceId)?.timer.cancel();
        _received[deviceId] = (
          request: ConnectRequest(deviceId, inviteId: id),
          timer: Timer(timeout, () => _endReceived(deviceId)),
        );
        onChanged();
        return true;
      case 'connect_invite_cancel':
        if (_received[deviceId]?.request.inviteId == id) {
          _endReceived(deviceId);
        }
        return true;
      case 'connect_invite_reply':
        // Late, or to an invite taken back since: it no longer counts.
        if (id is! String || _sent[deviceId]?.id != id) return true;
        _endSent(deviceId);
        if (message['accept'] == true) {
          onAllowed?.call(deviceId);
          if (_asking.containsKey(deviceId)) {
            _answerAsk(deviceId, true);
          } else {
            // Not awaited: joining waits for more messages from this device.
            unawaited(_join(deviceId));
          }
        } else if (_asking.containsKey(deviceId)) {
          _answerAsk(deviceId, false);
        } else {
          onAnswer?.call(deviceId, ConnectInviteAnswer.declined);
        }
        return true;
    }
    return false;
  }

  Future<void> _join(String deviceId) => _try(() async {
    await join(deviceId);
    onAnswer?.call(deviceId, ConnectInviteAnswer.accepted);
  });

  Future<void> _try(Future<void> Function() action) async {
    try {
      await action();
    } catch (error, stack) {
      LoggerHelper.write('Connect: joining failed', error, stack);
      onError?.call(error);
    }
  }

  void _trySend(String deviceId, Map<String, Object?> message) => unawaited(
    send(deviceId, message).catchError(
      (Object error) => LoggerHelper.write('Connect invite not sent', error),
    ),
  );

  // ---- The session from before a restart ----

  Future<void> load() async {
    final raw = await LocalJsonStore.read(_key);
    final oldest = DateTime.now().subtract(_keep).millisecondsSinceEpoch;
    _saved = {
      if (raw is Map)
        for (final MapEntry(:key, :value) in raw.entries)
          if (key is String && value is num && value > oldest)
            key: value.toInt(),
    };
    for (final id in _saved.keys) {
      _past[id] = _Past.waiting;
    }
    _loaded = true;
  }

  /// Keeps the devices in use on disk, for after a restart.
  void remember(Set<String> active) {
    _rejoining.removeWhere((id) => !active.contains(id));
    if (!_loaded) return;
    for (final id in active) {
      _past.remove(id);
      _held.remove(id);
      _rejoins.remove(id);
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final kept = {
      for (final id in active) id: now,
      for (final MapEntry(:key, :value) in _saved.entries)
        if (_past[key] == _Past.waiting || _past[key] == _Past.allowed)
          key: value,
    };
    final same =
        kept.length == _saved.length && kept.keys.every(_saved.containsKey);
    final fresh = active.every(
      (id) =>
          now - (_saved[id] ?? 0) < const Duration(minutes: 10).inMilliseconds,
    );
    if (same && fresh) return;
    _saved = kept;
    unawaited(
      LocalJsonStore.write(_key, kept).catchError(
        (Object error) =>
            LoggerHelper.write('Connect session not saved', error),
      ),
    );
  }

  /// [deviceId] just linked: ask now if it was in the last session.
  void linked(String deviceId) {
    if (!_linked.add(deviceId)) return;
    if (_past[deviceId] == _Past.allowed) {
      // Its own message about the session comes first, with the mode.
      Timer(const Duration(seconds: 2), () {
        if (_past[deviceId] == _Past.allowed) unawaited(_join(deviceId));
      });
    } else if (isWaiting(deviceId)) {
      onChanged();
    }
  }

  void unlinked(String deviceId) {
    _linked.remove(deviceId);
    // It asks again once it is back.
    if (_rejoining.remove(deviceId)) onChanged();
  }

  /// Whether a `session_direction` [message] must wait for the user. [isNew]:
  /// this device knows of no session with [deviceId] since it started, so a
  /// repeated one is from before the restart.
  Future<bool> hold(
    String deviceId,
    Map<String, dynamic> message, {
    required bool isNew,
  }) async {
    // Its user answered: back in, or not.
    if (_rejoining.remove(deviceId)) onChanged();
    final past = _past[deviceId];
    if (message['direction'] == null || message['direction'] == 'none') {
      if (past == _Past.waiting) _dropPast(deviceId);
      return false;
    }
    if (past == null && !(isNew && message['replay'] == true)) return false;
    switch (past) {
      case _Past.allowed:
        await _try(() => resume(deviceId, message));
        onAnswer?.call(deviceId, ConnectInviteAnswer.accepted);
      case _Past.declined:
        // Picked there again just now: not the old session any more.
        if (message['replay'] != true) {
          _past.remove(deviceId);
          return false;
        }
        await leave(deviceId, message);
      case _Past.waiting || null:
        _past[deviceId] = _Past.waiting;
        _held[deviceId] = message;
        _linked.add(deviceId);
        onChanged();
        // Or the other device goes on showing this one as playing along.
        _trySend(deviceId, {'type': 'connect_rejoin_asking'});
    }
    return true;
  }

  void _dropPast(String deviceId) {
    _past.remove(deviceId);
    _held.remove(deviceId);
    _rejoins.remove(deviceId);
    onChanged();
  }

  // ---- The user's answer ----

  Future<void> answer(ConnectRequest request, {required bool accept}) async {
    final deviceId = request.deviceId;
    if (request.inviteId case final id?) {
      if (!identical(_received[deviceId]?.request, request)) return;
      if (accept) {
        _past.remove(deviceId);
        _held.remove(deviceId);
        onAllowed?.call(deviceId);
      }
      _endReceived(deviceId);
      _trySend(deviceId, {
        'type': 'connect_invite_reply',
        'id': id,
        'accept': accept,
      });
      return;
    }
    // One answer for the whole session, also for devices that link later.
    final asked = [
      for (final e in _past.entries)
        if (e.value == _Past.waiting) e.key,
    ];
    for (final id in asked) {
      _past[id] = accept ? _Past.allowed : _Past.declined;
    }
    onChanged();
    for (final id in asked) {
      if (!_linked.contains(id)) continue;
      final held = _held.remove(id);
      if (!accept) {
        await _try(() => leave(id, held));
      } else if (held == null) {
        await _join(id);
      } else {
        await _try(() async {
          await resume(id, held);
          onAnswer?.call(id, ConnectInviteAnswer.accepted);
        });
      }
    }
  }

  void clear() {
    for (final sent in _sent.values) {
      sent.timer.cancel();
    }
    for (final received in _received.values) {
      received.timer.cancel();
    }
    _sent.clear();
    _received.clear();
    _past.clear();
    _held.clear();
    _rejoins.clear();
    _linked.clear();
    _rejoining.clear();
  }
}

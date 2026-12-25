import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/activity_log.dart';

/// What somebody did while devices are connected.
enum ConnectActivityKind {
  played(inPlayer: true),
  paused(inPlayer: true),
  seeked(inPlayer: true),
  next(inPlayer: true),
  previous(inPlayer: true),
  restarted(inPlayer: true),
  picked(inPlayer: true),
  liked(inPlayer: true),
  queued(inPlayer: true),
  cleared(inPlayer: true),
  disconnected(inPlayer: true),

  // Kept in the list only: too frequent, or already visible on screen.
  songChanged,
  unliked,
  queueChanged,
  shuffle,
  repeat,
  volume,

  // The connection code shows its own message for these two.
  connected,
  modeChanged;

  const ConnectActivityKind({this.inPlayer = false});

  /// Worth a short message on Now Playing when somebody else did it.
  final bool inPlayer;
}

class ConnectActivity {
  const ConnectActivity({
    required this.id,
    required this.kind,
    required this.byId,
    required this.byName,
    required this.isMine,
    required this.at,
    this.title,
    this.position,
  });

  final String id;
  final ConnectActivityKind kind;

  /// Who did it; null when the song simply ended and the next one began.
  final String? byId;
  final String byName;
  final bool isMine;
  final DateTime at;

  /// The song it is about, when there is one.
  final String? title;

  /// Where a seek went.
  final Duration? position;
}

/// The message another one answers. A copy, not only its id: whoever joined
/// later never got the original.
class ConnectChatQuote {
  const ConnectChatQuote({
    required this.id,
    required this.fromId,
    required this.fromName,
    required this.text,
  });

  final String id;
  final String fromId;
  final String fromName;
  final String text;

  static const _maxLength = 200;

  static ConnectChatQuote of(ConnectChatMessage m) => ConnectChatQuote(
    id: m.id,
    fromId: m.fromId,
    fromName: m.fromName,
    text: ConnectRoom._cut(m.text, _maxLength),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'from': fromId,
    'name': fromName,
    'text': text,
  };

  /// Also from the network, so nothing in [json] is trusted.
  static ConnectChatQuote? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], from = json['from'], text = json['text'];
    if (id is! String || id.length > 200) return null;
    if (from is! String || from.length > 200) return null;
    if (text is! String || text.trim().isEmpty) return null;
    return ConnectChatQuote(
      id: id,
      fromId: from,
      fromName: ConnectRoom._name(json['name']),
      text: ConnectRoom._cut(text.trim(), _maxLength),
    );
  }
}

typedef ConnectTyper = ({String id, String name});

class ConnectChatMessage {
  ConnectChatMessage({
    required this.id,
    required this.fromId,
    required this.fromName,
    required this.text,
    required this.at,
    required this.isMine,
    this.toId,
    this.replyTo,
    Set<String>? waitingFor,
  }) : waitingFor = waitingFor ?? {};

  final String id;
  final String fromId;
  final String fromName;
  final String text;
  final DateTime at;
  final bool isMine;

  /// The one device it was sent to; null for everyone linked.
  final String? toId;

  /// What it answers, if anything.
  final ConnectChatQuote? replyTo;

  /// Devices this one still has to hand it to: for an own message everyone
  /// who hasn't confirmed it, for another's those it is passed on to.
  final Set<String> waitingFor;
  bool get isDelivered => waitingFor.isEmpty;

  Map<String, Object?> toJson() => {
    'id': id,
    'from': fromId,
    'name': fromName,
    'text': text,
    'at': at.millisecondsSinceEpoch,
    'mine': isMine,
    'to': toId,
    if (replyTo != null) 'reply': replyTo!.toJson(),
    'waiting': waitingFor.toList(),
  };

  static ConnectChatMessage? fromJson(Object? json) {
    try {
      final map = json! as Map;
      return ConnectChatMessage(
        id: map['id'] as String,
        fromId: map['from'] as String,
        fromName: map['name'] as String,
        text: map['text'] as String,
        at: DateTime.fromMillisecondsSinceEpoch(map['at'] as int),
        isMine: map['mine'] == true,
        toId: map['to'] as String?,
        replyTo: ConnectChatQuote.fromJson(map['reply']),
        waitingFor: {...(map['waiting'] as List).cast<String>()},
      );
    } catch (_) {
      return null;
    }
  }
}

/// Chat and "who did what" between connected devices. The screen is
/// `connect_chat_sheet.dart`; listen to
/// this for [messages], [unread] and [activity], or to [onMessage] and
/// [onActivity] for one at a time.
///
/// The device whose player leads decides what happened and tells the others,
/// so every device has the same list, and an action that failed is never
/// announced. Chat goes to each linked device, which passes it on to its own:
/// two phones linked only to the same third one still share one group chat.
class ConnectRoom extends ChangeNotifier {
  ConnectRoom({
    required this.send,
    required this.leaderId,
    required this.followers,
    required this.linked,
    required this.nameOf,
    required this.localName,
    Set<String> Function()? typingPeers,
  }) : typingPeers = typingPeers ?? linked;

  final void Function(String deviceId, Map<String, Object?> message) send;

  /// The device this one follows or controls; null when this one leads.
  final String? Function() leaderId;

  /// Linked devices sharing this one's playback.
  final Set<String> Function() followers;

  /// Linked devices whose build knows these messages.
  final Set<String> Function() linked;

  /// Linked devices whose build knows `chat_typing`; the others would answer
  /// it with an error.
  final Set<String> Function() typingPeers;

  /// The name to show for a device, or [fallback] when it isn't paired here.
  final String Function(String deviceId, String fallback) nameOf;

  /// This device's own name, as the others see it.
  final String Function() localName;
  String localId = '';

  void Function(ConnectActivity activity)? onActivity;
  void Function(ConnectChatMessage message)? onMessage;

  static const maxTextLength = 1000;
  static const _maxMessages = 200;
  static const _maxActivity = 200;
  static const _chatKey = 'connect_chat_v1';

  // ---- Chat ----------------------------------------------------------------

  final List<ConnectChatMessage> _messages = [];
  List<ConnectChatMessage> get messages => List.unmodifiable(_messages);

  int _unread = 0;
  int get unread => _unread;

  /// The chat is open: new messages are read, and need no pill over them.
  bool isOnScreen = false;
  Future<void>? _loading;
  Future<void> _saving = Future.value();
  int _counter = 0;

  String _newId() =>
      '$localId:${DateTime.now().microsecondsSinceEpoch}'
      ':${_counter++}';

  /// Brings back earlier messages; safe to call again.
  Future<void> load() => _loading ??= () async {
    final saved = await LocalJsonStore.read(_chatKey);
    if (saved is! List) return;
    final known = {for (final m in _messages) m.id};
    _messages.insertAll(0, [
      for (final m in saved.map(ConnectChatMessage.fromJson).nonNulls)
        if (!known.contains(m.id)) m,
    ]);
    notifyListeners();
  }();

  void _save() {
    final data = [for (final m in _messages) m.toJson()];
    // One after another: two writes at once could mix in the file.
    _saving = _saving.then((_) => LocalJsonStore.write(_chatKey, data));
  }

  /// Sends [text] to everyone linked, or only to [toDeviceId]. Null when
  /// there is nothing to send or nobody to get it.
  Future<ConnectChatMessage?> sendMessage(
    String text, {
    String? toDeviceId,
    ConnectChatMessage? replyTo,
  }) async {
    await load();
    final clean = _cut(text.trim(), maxTextLength);
    final to = {
      for (final id in linked())
        if (toDeviceId == null || id == toDeviceId) id,
    };
    if (clean.isEmpty || to.isEmpty) return null;
    final message = ConnectChatMessage(
      id: _newId(),
      fromId: localId,
      fromName: localName(),
      text: clean,
      at: DateTime.now(),
      isMine: true,
      toId: toDeviceId,
      replyTo: replyTo == null ? null : ConnectChatQuote.of(replyTo),
      waitingFor: to,
    );
    // It arriving ends "typing" on the other side by itself.
    _typingSentAt = null;
    _addMessage(message);
    // Never the text itself: logs get exported and shared.
    ActivityLog.log(
      '[chat] sent to ${to.length}, ${clean.runes.length} letters',
    );
    for (final id in to.toList()) {
      send(id, _wire(message));
    }
    return message;
  }

  Map<String, Object?> _wire(ConnectChatMessage m) => {
    'type': 'chat',
    'id': m.id,
    'name': m.fromName,
    'text': m.text,
    if (m.toId != null) 'private': true,
    if (m.replyTo != null) 'reply': m.replyTo!.toJson(),
    // Passed on for somebody else.
    if (!m.isMine) 'from': m.fromId,
  };

  void _addMessage(ConnectChatMessage message) {
    _messages.add(message);
    if (_messages.length > _maxMessages) {
      _messages.removeRange(0, _messages.length - _maxMessages);
    }
    _save();
    notifyListeners();
  }

  /// [deviceId] is linked (again): sends what it missed. It ignores a message
  /// it already has.
  Future<void> resendTo(String deviceId) async {
    await load();
    for (final m in _messages.toList()) {
      if (m.waitingFor.contains(deviceId)) {
        send(deviceId, _wire(m));
      }
    }
  }

  void markRead() {
    if (_unread == 0) return;
    _unread = 0;
    notifyListeners();
  }

  Future<void> clearChat() async {
    await load();
    _messages.clear();
    _unread = 0;
    _save();
    notifyListeners();
  }

  /// [deviceId] was unpaired: its messages go, and nothing more is sent to it.
  Future<void> forget(String deviceId) async {
    await load();
    _messages.removeWhere((m) => m.fromId == deviceId || m.toId == deviceId);
    for (final m in _messages) {
      m.waitingFor.remove(deviceId);
    }
    _save();
    notifyListeners();
  }

  /// Handles a message from a paired device; false if it isn't for the room.
  Future<bool> receive(String fromId, Map<String, dynamic> message) async {
    switch (message['type']) {
      case 'chat':
        await _receiveChat(fromId, message);
      case 'chat_ack':
        await load();
        for (final m in _messages) {
          if (m.id == message['id'] && m.waitingFor.remove(fromId)) {
            _save();
            notifyListeners();
          }
        }
      case 'chat_typing':
        _receiveTyping(fromId, message);
      case 'room_activity':
        _receiveActivity(fromId, message);
      default:
        return false;
    }
    return true;
  }

  Future<void> _receiveChat(String fromId, Map<String, dynamic> message) async {
    final id = message['id'];
    final raw = message['text'];
    if (id is! String || id.length > 200 || raw is! String) return;
    final text = _cut(raw.trim(), maxTextLength);
    if (text.isEmpty) return;
    final origin = message['from'];
    final author = origin is String && origin.length <= 200 ? origin : fromId;
    final private = message['private'] == true;
    await load();
    send(fromId, {'type': 'chat_ack', 'id': id});
    // The same message can come straight and passed on by another device.
    if (author == localId || _messages.any((m) => m.id == id)) return;
    final received = ConnectChatMessage(
      id: id,
      fromId: author,
      fromName: nameOf(author, _name(message['name'])),
      text: text,
      at: DateTime.now(),
      isMine: false,
      toId: private ? localId : null,
      replyTo: ConnectChatQuote.fromJson(message['reply']),
      waitingFor: private ? null : (linked()..removeAll({fromId, author})),
    );
    _setTyping(author, null);
    if (!isOnScreen) _unread++;
    ActivityLog.log('[chat] received, ${text.runes.length} letters');
    _addMessage(received);
    for (final other in received.waitingFor.toList()) {
      send(other, _wire(received));
    }
    onMessage?.call(received);
  }

  // ---- Typing --------------------------------------------------------------

  static const _typingEvery = Duration(seconds: 3);

  /// Longer than two of the above, so one lost message doesn't end it.
  static const _typingLasts = Duration(seconds: 7);

  /// Who is writing right now. Apart from the room's own listeners: it
  /// changes often, and must not rebuild the messages.
  final typing = ValueNotifier<List<ConnectTyper>>(const []);
  final Map<String, Timer> _typingTimers = {};

  /// The newest `n` of each writer. Devices linked in a circle would pass the
  /// same one round for ever without it.
  final Map<String, int> _typingSeen = {};
  DateTime? _typingSentAt;
  int _typingStamp = 0;

  /// The user is writing ([on]) or emptied the field. Call it on every key;
  /// the others are told every few seconds at most.
  void setTyping(bool on) {
    final now = DateTime.now();
    final last = _typingSentAt;
    if (on
        ? last != null && now.difference(last) < _typingEvery
        : last == null) {
      return;
    }
    _typingSentAt = on ? now : null;
    final ms = now.millisecondsSinceEpoch;
    _typingStamp = ms > _typingStamp ? ms : _typingStamp + 1;
    for (final id in typingPeers()) {
      send(id, {
        'type': 'chat_typing',
        'on': on,
        'n': _typingStamp,
        'name': localName(),
      });
    }
  }

  void _receiveTyping(String fromId, Map<String, dynamic> message) {
    final origin = message['from'];
    final author = origin is String && origin.length <= 200 ? origin : fromId;
    final n = message['n'];
    if (author == localId || n is! int) return;
    if (n <= (_typingSeen[author] ?? 0)) return;
    _typingSeen
      ..remove(author) // To the end: the longest silent one goes first.
      ..[author] = n;
    // Far more than a group can have.
    if (_typingSeen.length > 64) _typingSeen.remove(_typingSeen.keys.first);
    final on = message['on'] == true;
    final name = nameOf(author, _name(message['name']));
    _setTyping(author, on ? name : null);
    for (final id in typingPeers()) {
      if (id == fromId || id == author) continue;
      send(id, {
        'type': 'chat_typing',
        'on': on,
        'n': n,
        'name': name,
        'from': author,
      });
    }
  }

  void _setTyping(String id, String? name) {
    _typingTimers.remove(id)?.cancel();
    if (name != null) {
      // Whoever goes offline in the middle of a word stops typing too.
      _typingTimers[id] = Timer(_typingLasts, () => _setTyping(id, null));
    }
    final before = typing.value;
    final known = before.any((t) => t.id == id);
    if (known == (name != null)) return;
    typing.value = [
      for (final t in before)
        if (t.id != id) t,
      if (name != null) (id: id, name: name),
    ];
  }

  static String _name(Object? raw) =>
      raw is String && raw.trim().isNotEmpty ? _cut(raw.trim(), 100) : 'Looper';

  /// By whole characters: half an emoji can't be sent.
  static String _cut(String text, int max) => text.runes.length <= max
      ? text
      : String.fromCharCodes(text.runes.take(max));

  // ---- Activity ------------------------------------------------------------

  final List<ConnectActivity> _activity = [];

  /// Oldest first.
  List<ConnectActivity> get activity => List.unmodifiable(_activity);

  /// Who asked for another song; named once that song is there.
  ({String by, ConnectActivityKind kind, DateTime at})? _pendingSong;
  Timer? _restartTimer;
  DateTime? _songChangedAt;
  final Map<String, ({Timer timer, ConnectActivityKind kind})> _settling = {};

  /// This phone's user did something in the app.
  void byUser(ConnectActivityKind kind, {String? title, Duration? position}) =>
      _act(localId, kind, title: title, position: position);

  void _act(
    String by,
    ConnectActivityKind kind, {
    String? title,
    Duration? position,
  }) {
    final leader = leaderId();
    if (leader != null) {
      // The leader sees every command by itself; a like happens here.
      if (_isLike(kind) && linked().contains(leader)) {
        send(leader, {
          'type': 'room_activity',
          'kind': kind.name,
          'title': title,
        });
      }
      return;
    }
    if (followers().isEmpty) return;
    switch (kind) {
      case ConnectActivityKind.next ||
          ConnectActivityKind.previous ||
          ConnectActivityKind.picked:
        _pendingSong = (by: by, kind: kind, at: DateTime.now());
        _restartTimer?.cancel();
        if (kind == ConnectActivityKind.previous) {
          // Past the first seconds, "previous" starts the same song again.
          _restartTimer = Timer(const Duration(milliseconds: 1500), () {
            if (_pendingSong == null) return;
            _pendingSong = null;
            _publish(by, ConnectActivityKind.restarted);
          });
        }
      case ConnectActivityKind.seeked:
        // Part of starting or restarting a song, not something a user did.
        final changed = _songChangedAt;
        if (_pendingSong != null ||
            changed != null &&
                DateTime.now().difference(changed) <
                    const Duration(seconds: 2)) {
          return;
        }
        _settle('$by seek', by, kind, position: position);
      case ConnectActivityKind.volume:
        _settle('$by volume', by, kind);
      case ConnectActivityKind.queued || ConnectActivityKind.queueChanged:
        // An album added song by song is one change of the queue.
        final many = _settling.containsKey('$by queue');
        _settle(
          '$by queue',
          by,
          many ? ConnectActivityKind.queueChanged : kind,
          title: many ? null : title,
        );
      default:
        _publish(by, kind, title: title, position: position);
    }
  }

  static bool _isLike(ConnectActivityKind kind) =>
      kind == ConnectActivityKind.liked || kind == ConnectActivityKind.unliked;

  /// Dragging a slider sends many values: only the last one is told.
  void _settle(
    String key,
    String by,
    ConnectActivityKind kind, {
    String? title,
    Duration? position,
  }) {
    _settling[key]?.timer.cancel();
    _settling[key] = (
      kind: kind,
      timer: Timer(const Duration(milliseconds: 600), () {
        _settling.remove(key);
        _publish(by, kind, title: title, position: position);
      }),
    );
  }

  /// The leading player moved to another song.
  void songChanged(String title) {
    if (leaderId() != null) return;
    _songChangedAt = DateTime.now();
    final asked = _pendingSong;
    _pendingSong = null;
    _restartTimer?.cancel();
    final byUser =
        asked != null &&
        DateTime.now().difference(asked.at) < const Duration(seconds: 10);
    _publish(
      byUser ? asked.by : null,
      byUser ? asked.kind : ConnectActivityKind.songChanged,
      title: title,
    );
  }

  /// A command from another device is about to run on this player.
  void commandStarting(String fromId, Map<String, dynamic> command) {
    final kind = switch (command['type']) {
      'next' => ConnectActivityKind.next,
      'previous' => ConnectActivityKind.previous,
      'play' || 'jump_to_index' => ConnectActivityKind.picked,
      'play_queue' when !_isEmptyQueue(command) => ConnectActivityKind.picked,
      _ => null,
    };
    if (kind != null) _act(fromId, kind);
  }

  /// It ran without an error. [wasPlaying] is from before it.
  void commandDone(
    String fromId,
    Map<String, dynamic> command, {
    required bool wasPlaying,
  }) {
    final positionMs = command['positionMs'];
    final track = command['track'];
    final title = track is Map ? track['title'] : null;
    final kind = switch (command['type']) {
      'pause' => ConnectActivityKind.paused,
      'toggle_play_pause' =>
        wasPlaying ? ConnectActivityKind.paused : ConnectActivityKind.played,
      'seek' => ConnectActivityKind.seeked,
      'toggle_shuffle' => ConnectActivityKind.shuffle,
      'cycle_repeat' => ConnectActivityKind.repeat,
      'set_volume' => ConnectActivityKind.volume,
      'add_to_queue' => ConnectActivityKind.queued,
      'remove_from_queue' ||
      'reorder_queue' => ConnectActivityKind.queueChanged,
      'play_queue' when _isEmptyQueue(command) => ConnectActivityKind.cleared,
      _ => null,
    };
    if (kind == null) return;
    _act(
      fromId,
      kind,
      title: title is String ? title : null,
      position: kind == ConnectActivityKind.seeked && positionMs is num
          ? Duration(milliseconds: positionMs.toInt().clamp(0, 1 << 40))
          : null,
    );
  }

  static bool _isEmptyQueue(Map<String, dynamic> command) {
    final queue = command['queueSummary'];
    return queue is! List || queue.isEmpty;
  }

  /// A paired device came online, went away, or changed the sync mode.
  void deviceEvent(ConnectActivityKind kind, String deviceId, String name) =>
      _add(
        ConnectActivity(
          id: _newId(),
          kind: kind,
          byId: deviceId,
          byName: nameOf(deviceId, name),
          isMine: false,
          at: DateTime.now(),
        ),
      );

  void _publish(
    String? by,
    ConnectActivityKind kind, {
    String? title,
    Duration? position,
  }) {
    final others = followers();
    if (others.isEmpty) return;
    final activity = ConnectActivity(
      id: _newId(),
      kind: kind,
      byId: by,
      byName: by == null || by == localId ? localName() : nameOf(by, 'Looper'),
      isMine: by == localId,
      at: DateTime.now(),
      title: title == null ? null : _cut(title, 200),
      position: position,
    );
    final known = linked();
    for (final id in others.intersection(known)) {
      send(id, {
        'type': 'room_activity',
        'id': activity.id,
        'kind': kind.name,
        'by': by,
        'name': activity.byName,
        'title': activity.title,
        'positionMs': position?.inMilliseconds,
      });
    }
    _add(activity);
  }

  void _receiveActivity(String fromId, Map<String, dynamic> message) {
    final kind = ConnectActivityKind.values.asNameMap()[message['kind']];
    if (kind == null) return; // From a newer build.
    final rawTitle = message['title'];
    final title = rawTitle is String ? _cut(rawTitle, 200) : null;
    final leader = leaderId();
    if (leader == null) {
      // A device playing along may only speak for itself, and only of likes.
      if (_isLike(kind) && followers().contains(fromId)) {
        _publish(fromId, kind, title: title);
      }
      return;
    }
    if (leader != fromId) return;
    final by = message['by'];
    final positionMs = message['positionMs'];
    _add(
      ConnectActivity(
        id: message['id'] is String ? message['id'] as String : _newId(),
        kind: kind,
        byId: by is String ? by : null,
        byName: by == localId
            ? localName()
            : by is String
            ? nameOf(by, _name(message['name']))
            : '',
        isMine: by == localId,
        at: DateTime.now(),
        title: title,
        position: positionMs is num
            ? Duration(milliseconds: positionMs.toInt().clamp(0, 1 << 40))
            : null,
      ),
    );
  }

  void _add(ConnectActivity activity) {
    _activity.add(activity);
    if (_activity.length > _maxActivity) _activity.removeAt(0);
    ActivityLog.log(
      '[room] ${activity.byId == null ? 'by itself' : activity.byName}: '
      '${activity.kind.name}'
      '${activity.title == null ? '' : ' “${activity.title}”'}'
      '${activity.position == null ? '' : ' to ${activity.position!.inSeconds} s'}',
    );
    onActivity?.call(activity);
    notifyListeners();
  }

  /// Connect was switched off: the list belongs to that session.
  void clearActivity() {
    _pendingSong = null;
    _restartTimer?.cancel();
    for (final s in _settling.values) {
      s.timer.cancel();
    }
    _settling.clear();
    _activity.clear();
    for (final id in _typingTimers.keys.toList()) {
      _setTyping(id, null);
    }
    _typingSentAt = null;
    notifyListeners();
  }
}

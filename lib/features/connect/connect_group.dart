import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Someone in the group: linked to this device, or to one that is.
@immutable
class ConnectGroupMember {
  const ConnectGroupMember({
    required this.id,
    required this.name,
    required this.platform,
    required this.steps,
  });

  final String id;
  final String name;
  final String platform;

  /// Links between it and this device: 0 is this device, 1 a direct link.
  final int steps;
}

typedef ConnectGroupLink = ({String a, String b, bool internet});

/// A device this one is linked with right now.
typedef ConnectNeighbour = ({
  String id,
  String name,
  String platform,
  bool internet,
});

/// Who is linked to whom across the whole group, also between devices that
/// never paired with each other. Every device describes its own links and
/// passes on what it was told, so a phone joining over the internet sees the
/// two that share a Wi-Fi, by the names they have there.
class ConnectGroup extends ChangeNotifier {
  ConnectGroup({
    required this.send,
    required this.neighbours,
    required this.describe,
    this.onProfile,
  });

  /// Sends to a linked device whose build knows about groups.
  final void Function(String deviceId, Map<String, Object?> message) send;
  final List<ConnectNeighbour> Function() neighbours;

  /// This device: name, platform and profile.
  final Map<String, Object?> Function() describe;

  /// A profile of somebody further away, and who told us about them.
  final void Function(String deviceId, Object? profile, String via)? onProfile;

  static const _maxMembers = 32;

  String localId = '';
  final Set<String> _peers = {};
  final Map<String, Map<String, dynamic>> _nodes = {};
  String _own = '';

  List<ConnectGroupMember> _members = const [];
  List<ConnectGroupLink> _links = const [];

  /// This device first, then by distance; the same order everywhere else.
  List<ConnectGroupMember> get members => _members;
  List<ConnectGroupLink> get links => _links;

  ConnectGroupMember? member(String id) =>
      _members.where((m) => m.id == id).firstOrNull;

  /// [deviceId] just linked, with a build that knows about groups.
  void peerJoined(String deviceId) {
    _peers.add(deviceId);
    if (!update()) _tell(deviceId);
  }

  /// Call when a link, name or picture of this device may have changed. True
  /// when the others were told.
  bool update() {
    if (localId.isEmpty) return false;
    final around = neighbours()..sort((a, b) => a.id.compareTo(b.id));
    final node = <String, Object?>{
      ...describe(),
      'id': localId,
      'links': [
        for (final n in around)
          {
            'id': n.id,
            'name': n.name,
            'platform': n.platform,
            'internet': n.internet,
          },
      ],
    };
    final encoded = jsonEncode(node);
    if (encoded == _own) return false;
    _own = encoded;
    final last = _nodes[localId]?['rev'] as int? ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    _nodes[localId] = {
      ...jsonDecode(encoded) as Map<String, dynamic>,
      'rev': now > last ? now : last + 1,
    };
    _rebuild();
    _tellAll();
    return true;
  }

  /// Handles a `group_map` message; false when it is something else.
  bool receive(String fromId, Map<String, dynamic> message) {
    if (message['type'] != 'group_map') return false;
    final nodes = message['nodes'];
    if (nodes is! List) return true;
    var changed = false;
    for (final raw in nodes.take(_maxMembers)) {
      final node = _checked(raw);
      if (node == null) continue;
      final id = node['id'] as String;
      if (id == localId) continue; // Nobody else knows our links better.
      if ((node['rev'] as int) <= (_nodes[id]?['rev'] as int? ?? 0)) continue;
      _nodes[id] = node;
      changed = true;
      if (node['profile'] != null) onProfile?.call(id, node['profile'], fromId);
    }
    if (changed) {
      _rebuild();
      _tellAll(except: fromId);
    }
    return true;
  }

  static String _text(Object? value, int max) {
    final text = value is String ? value.trim() : '';
    return text.length > max ? text.substring(0, max) : text;
  }

  static Map<String, dynamic>? _checked(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'], rev = raw['rev'], links = raw['links'];
    if (id is! String || id.isEmpty || id.length > 200) return null;
    if (rev is! int || links is! List) return null;
    return {
      'id': id,
      'rev': rev,
      'name': _text(raw['name'], 64),
      'platform': _text(raw['platform'], 20),
      if (raw['profile'] is Map) 'profile': raw['profile'],
      'links': [
        for (final link in links.take(_maxMembers))
          if (link is Map &&
              link['id'] is String &&
              (link['id'] as String).length <= 200)
            {
              'id': link['id'],
              'name': _text(link['name'], 64),
              'platform': _text(link['platform'], 20),
              'internet': link['internet'] == true,
            },
      ],
    };
  }

  void _tellAll({String? except}) {
    for (final n in neighbours()) {
      if (n.id != except && _peers.contains(n.id)) _tell(n.id);
    }
  }

  void _tell(String deviceId) => send(deviceId, {
    'type': 'group_map',
    'nodes': [for (final m in _members) ?_nodes[m.id]],
  });

  /// Walks the links outwards from here. Whoever can't be reached any more is
  /// left out, so a device that vanished needs no goodbye.
  void _rebuild() {
    Iterable<Map<String, dynamic>> linksOf(String id) =>
        (_nodes[id]?['links'] as List? ?? const [])
            .cast<Map<String, dynamic>>();
    // Both ends must agree, unless one has an older build and says nothing.
    bool agreed(String a, String b) =>
        !_nodes.containsKey(b) || linksOf(b).any((l) => l['id'] == a);

    final members = [
      ConnectGroupMember(
        id: localId,
        name: _nodes[localId]?['name'] as String? ?? '',
        platform: _nodes[localId]?['platform'] as String? ?? '',
        steps: 0,
      ),
    ];
    final found = {localId};
    final links = <String, ConnectGroupLink>{};
    for (var i = 0; i < members.length; i++) {
      final from = members[i];
      final around = linksOf(from.id).toList()
        ..sort((a, b) => (a['id'] as String).compareTo(b['id'] as String));
      for (final link in around) {
        final id = link['id'] as String;
        if (id == from.id || !agreed(from.id, id)) continue;
        if (!found.contains(id)) {
          if (members.length >= _maxMembers) continue;
          found.add(id);
          final own = _nodes[id];
          members.add(
            ConnectGroupMember(
              id: id,
              name: (own ?? link)['name'] as String,
              platform: (own ?? link)['platform'] as String,
              steps: from.steps + 1,
            ),
          );
        }
        final pair = from.id.compareTo(id) < 0 ? (from.id, id) : (id, from.id);
        final key = jsonEncode([pair.$1, pair.$2]);
        links[key] = (
          a: pair.$1,
          b: pair.$2,
          internet: link['internet'] == true || (links[key]?.internet ?? false),
        );
      }
    }
    // Kept a while: what someone says can arrive before the link that leads
    // to them. An old entry shows nothing, as the other end must agree.
    if (_nodes.length > 2 * _maxMembers) {
      _nodes.removeWhere((id, _) => !found.contains(id));
    }
    _members = members;
    _links = links.values.toList();
    notifyListeners();
  }

  void clear() {
    _peers.clear();
    _nodes.clear();
    _own = '';
    _members = const [];
    _links = const [];
    notifyListeners();
  }
}

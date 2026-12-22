import 'dart:convert';

import 'package:looper_player/features/library/domain/models/models.dart';

/// Canonical metadata shared with other devices. File paths are deliberately
/// not part of this model or its matching key.
class AnalyticsTrack {
  const AnalyticsTrack({
    required this.title,
    required this.artist,
    required this.album,
    required this.durationMs,
    this.genre,
  });

  final String title;
  final String? artist;
  final String? album;
  final int? durationMs;
  final String? genre;

  factory AnalyticsTrack.fromPlayEvent(PlayEvent event) => AnalyticsTrack(
    title: event.songTitle,
    artist: event.artist,
    album: event.album,
    durationMs: event.durationMs,
    genre: event.genre,
  );

  void applyToPlayEvent(PlayEvent event) {
    event
      ..songTitle = title
      ..artist = artist
      ..album = album
      ..durationMs = durationMs
      ..genre = genre;
  }

  factory AnalyticsTrack.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    final artist = json['artist'];
    final album = json['album'];
    final durationMs = json['durationMs'];
    final genre = json['genre'];
    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('Analytics track is missing its title.');
    }
    if ((artist != null && artist is! String) ||
        (album != null && album is! String) ||
        (genre != null && genre is! String) ||
        (durationMs != null && durationMs is! int)) {
      throw const FormatException('Invalid analytics track metadata.');
    }
    return AnalyticsTrack(
      title: title,
      artist: artist as String?,
      album: album as String?,
      durationMs: durationMs as int?,
      genre: genre as String?,
    );
  }

  Map<String, Object?> toJson() => {
    'title': title,
    'artist': artist,
    'album': album,
    'durationMs': durationMs,
    'genre': genre,
  };

  /// Metadata identity mirrors Looper's existing trim + case-insensitive
  /// track matching. Duration is not identity because tags can differ slightly
  /// between platforms or encoders.
  String get canonicalKey => jsonEncode([
    _normalize(title),
    _normalize(artist ?? ''),
    _normalize(album ?? ''),
  ]);
}

class AnalyticsDeltaExportPage<T> {
  const AnalyticsDeltaExportPage({
    required this.events,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<T> events;
  final int nextCursor;
  final bool hasMore;
}

/// Selects one cursor page without skipping a still-active local play event.
AnalyticsDeltaExportPage<T> prepareAnalyticsDeltaExportPage<T>({
  required Iterable<T> candidates,
  required int cursor,
  required int highWater,
  required int pageSize,
  required int? activeEventId,
  required int Function(T event) eventId,
  required int Function(T event) sequence,
}) {
  final available = candidates.toList(growable: false);
  final activeIndex = activeEventId == null
      ? -1
      : available.indexWhere((event) => eventId(event) == activeEventId);
  if (activeIndex >= 0 && activeIndex < pageSize) {
    final page = available.take(activeIndex).toList(growable: false);
    return AnalyticsDeltaExportPage(
      events: page,
      nextCursor: page.isEmpty ? cursor : sequence(page.last),
      // Stop here rather than immediately requesting the same active event.
      hasMore: false,
    );
  }

  final hasMore = available.length > pageSize;
  final page = available.take(pageSize).toList(growable: false);
  final pageCursor = page.isEmpty ? cursor : sequence(page.last);
  return AnalyticsDeltaExportPage(
    events: page,
    nextCursor: hasMore
        ? pageCursor
        : (highWater > pageCursor ? highWater : pageCursor),
    hasMore: hasMore,
  );
}

class AnalyticsSyncEvent {
  const AnalyticsSyncEvent({
    required this.key,
    required this.deviceId,
    this.sequence,
    required this.timestamp,
    required this.durationPlayedMs,
    required this.track,
  });

  final String key;
  final String deviceId;
  final int? sequence;
  final DateTime timestamp;
  final int durationPlayedMs;
  final AnalyticsTrack track;

  factory AnalyticsSyncEvent.fromJson(Map<String, dynamic> json) {
    final key = json['key'];
    final deviceId = json['deviceId'];
    final sequence = json['sequence'];
    final timestamp = json['timestamp'];
    final durationPlayedMs = json['durationPlayedMs'];
    final track = json['track'];
    if (key is! String ||
        key.isEmpty ||
        deviceId is! String ||
        deviceId.isEmpty ||
        (sequence != null && sequence is! int) ||
        (sequence is int && sequence < 1) ||
        timestamp is! String ||
        durationPlayedMs is! int ||
        durationPlayedMs < 0 ||
        track is! Map<String, dynamic>) {
      throw const FormatException('Invalid analytics event.');
    }
    return AnalyticsSyncEvent(
      key: key,
      deviceId: deviceId,
      sequence: sequence as int?,
      timestamp: DateTime.parse(timestamp),
      durationPlayedMs: durationPlayedMs,
      track: AnalyticsTrack.fromJson(track),
    );
  }

  Map<String, Object?> toJson() => {
    'key': key,
    'deviceId': deviceId,
    if (sequence != null) 'sequence': sequence,
    'timestamp': timestamp.toUtc().toIso8601String(),
    'durationPlayedMs': durationPlayedMs,
    'track': track.toJson(),
  };
}

class AnalyticsSyncPayload {
  const AnalyticsSyncPayload({required this.deviceId, required this.events});

  static const version = 1;
  final String deviceId;
  final List<AnalyticsSyncEvent> events;

  factory AnalyticsSyncPayload.fromJson(Map<String, dynamic> json) {
    if (json['version'] != version ||
        json['deviceId'] is! String ||
        (json['deviceId'] as String).isEmpty ||
        json['events'] is! List) {
      throw const FormatException('Unsupported analytics sync file.');
    }
    final deviceId = json['deviceId'] as String;
    final events = (json['events'] as List)
        .map((value) {
          if (value is! Map<String, dynamic>) {
            throw const FormatException('Invalid analytics event.');
          }
          // deviceId on the payload names its exporter; each event retains
          // its origin device so the file can safely include repeated/shared
          // records and deduplicate them using the original stable key.
          return AnalyticsSyncEvent.fromJson(value);
        })
        .toList(growable: false);
    return AnalyticsSyncPayload(deviceId: deviceId, events: events);
  }

  factory AnalyticsSyncPayload.decode(String contents) {
    final decoded = jsonDecode(contents);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid analytics sync file.');
    }
    return AnalyticsSyncPayload.fromJson(decoded);
  }

  String encode() {
    final sorted = [...events]
      ..sort((a, b) {
        final byTime = a.timestamp.compareTo(b.timestamp);
        return byTime != 0 ? byTime : a.key.compareTo(b.key);
      });
    return const JsonEncoder.withIndent('  ').convert({
      'version': version,
      'deviceId': deviceId,
      'events': sorted.map((event) => event.toJson()).toList(),
    });
  }
}

/// One cursor-bounded page of events from a Looper Connect peer.
class AnalyticsSyncDelta {
  const AnalyticsSyncDelta({
    required this.deviceId,
    required this.afterCursor,
    required this.nextCursor,
    required this.hasMore,
    required this.events,
  });

  static const version = 1;
  final String deviceId;
  final int afterCursor;
  final int nextCursor;
  final bool hasMore;
  final List<AnalyticsSyncEvent> events;

  factory AnalyticsSyncDelta.fromJson(Map<String, dynamic> json) {
    final deviceId = json['deviceId'];
    final afterCursor = json['afterCursor'];
    final nextCursor = json['nextCursor'];
    final hasMore = json['hasMore'];
    final rawEvents = json['events'];
    if (json['version'] != version ||
        deviceId is! String ||
        deviceId.isEmpty ||
        afterCursor is! int ||
        afterCursor < 0 ||
        nextCursor is! int ||
        nextCursor < afterCursor ||
        hasMore is! bool ||
        (hasMore && nextCursor == afterCursor) ||
        rawEvents is! List) {
      throw const FormatException('Invalid analytics sync delta.');
    }

    final events = <AnalyticsSyncEvent>[];
    for (final rawEvent in rawEvents) {
      if (rawEvent is! Map<String, dynamic>) {
        throw const FormatException('Invalid analytics delta event.');
      }
      final event = AnalyticsSyncEvent.fromJson(rawEvent);
      final sequence = event.sequence;
      if (event.deviceId != deviceId ||
          sequence == null ||
          sequence <= afterCursor ||
          sequence > nextCursor ||
          event.key != '$deviceId:$sequence') {
        throw const FormatException('Invalid analytics delta event cursor.');
      }
      events.add(event);
    }
    return AnalyticsSyncDelta(
      deviceId: deviceId,
      afterCursor: afterCursor,
      nextCursor: nextCursor,
      hasMore: hasMore,
      events: events,
    );
  }

  factory AnalyticsSyncDelta.fromMessage(Map<String, dynamic> message) {
    if (message['type'] != 'analytics_sync_delta') {
      throw const FormatException('Not an analytics sync delta.');
    }
    return AnalyticsSyncDelta.fromJson(message);
  }

  Map<String, Object?> toMessage() => {
    'type': 'analytics_sync_delta',
    'originDeviceId': deviceId,
    'version': version,
    'deviceId': deviceId,
    'afterCursor': afterCursor,
    'nextCursor': nextCursor,
    'hasMore': hasMore,
    'events': events.map((event) => event.toJson()).toList(),
  };
}

class AnalyticsDeltaApplyPlan {
  const AnalyticsDeltaApplyPlan({
    required this.newEvents,
    required this.nextCursor,
    required this.requestCursor,
  });

  final List<AnalyticsSyncEvent> newEvents;
  final int nextCursor;
  final int? requestCursor;
}

/// Plans an idempotent page merge. Events can be merged in any arrival order,
/// but the durable cursor advances only when a page starts at the current
/// cursor. A late/out-of-order page is merged by key and then requested again
/// from the still-current cursor.
AnalyticsDeltaApplyPlan planAnalyticsDeltaApply({
  required int currentCursor,
  required AnalyticsSyncDelta delta,
  Set<String> existingKeys = const {},
}) {
  final newEvents = mergeAnalyticsPayloads([
    AnalyticsSyncPayload(deviceId: delta.deviceId, events: delta.events),
  ], existingKeys: existingKeys);
  final ordered = delta.afterCursor == currentCursor;
  final nextCursor = ordered ? delta.nextCursor : currentCursor;
  final requestCursor = delta.hasMore || !ordered ? nextCursor : null;
  return AnalyticsDeltaApplyPlan(
    newEvents: newEvents,
    nextCursor: nextCursor,
    requestCursor: requestCursor,
  );
}

/// Combines files in caller-provided deterministic order. The first
/// occurrence of an event key wins, so overlapping exports never double-count.
List<AnalyticsSyncEvent> mergeAnalyticsPayloads(
  Iterable<AnalyticsSyncPayload> payloads, {
  Set<String> existingKeys = const {},
}) {
  final seen = {...existingKeys};
  final merged = <AnalyticsSyncEvent>[];
  for (final payload in payloads) {
    for (final event in payload.events) {
      if (seen.add(event.key)) merged.add(event);
    }
  }
  return merged;
}

String _normalize(String value) => value.trim().toLowerCase();

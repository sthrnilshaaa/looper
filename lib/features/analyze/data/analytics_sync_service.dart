import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/utils/logger_helper.dart';

import 'analytics_sync_format.dart';

typedef AnalyticsPeerSend = Future<void> Function(Map<String, dynamic> message);

/// Coordinates cursor-based analytics delta exchange over authenticated
/// Looper Connect sessions. It owns no sockets and never transports Isar files.
class AnalyticsSyncService {
  AnalyticsSyncService._();

  static const _pageSize = 64;
  static final Map<String, int> _outstandingRequests = {};

  /// Starts or resumes the outbound delta exchange with one authenticated
  /// peer. Repeated lifecycle/manual triggers at the same cursor are coalesced.
  static Future<void> requestPeerDelta(
    String localDeviceId, {
    required String peerDeviceId,
    required AnalyticsPeerSend send,
    bool force = false,
  }) async {
    final cursor = await _readCursor(peerDeviceId);
    if (!force && _outstandingRequests[peerDeviceId] == cursor) return;
    _outstandingRequests[peerDeviceId] = cursor;
    try {
      await send({
        'type': 'analytics_sync_request',
        'version': AnalyticsSyncDelta.version,
        'cursor': cursor,
        'originDeviceId': localDeviceId,
      });
    } catch (error, stack) {
      if (_outstandingRequests[peerDeviceId] == cursor) {
        _outstandingRequests.remove(peerDeviceId);
      }
      await LoggerHelper.write(
        'Analytics sync request to $peerDeviceId failed at cursor $cursor.',
        error,
        stack,
      );
      rethrow;
    }
    await LoggerHelper.write(
      'Analytics sync request sent to $peerDeviceId at cursor $cursor.',
    );
  }

  /// Handles analytics messages inside ConnectRuntime's authenticated router.
  /// Returns false for messages owned by another Connect feature.
  static Future<bool> handlePeerMessage({
    required String localDeviceId,
    required String peerDeviceId,
    required Map<String, dynamic> message,
    required AnalyticsPeerSend send,
  }) async {
    try {
      switch (message['type']) {
        case 'analytics_sync_request':
          await _sendDelta(localDeviceId, peerDeviceId, message, send);
          return true;
        case 'analytics_sync_delta':
          await _receiveDelta(localDeviceId, peerDeviceId, message, send);
          return true;
        default:
          return false;
      }
    } catch (error, stack) {
      await LoggerHelper.write(
        'Analytics sync message ${message['type']} failed for peer $peerDeviceId.',
        error,
        stack,
      );
      rethrow;
    }
  }

  static void peerDisconnected(String peerDeviceId) {
    _outstandingRequests.remove(peerDeviceId);
  }

  static Future<void> _sendDelta(
    String localDeviceId,
    String peerDeviceId,
    Map<String, dynamic> request,
    AnalyticsPeerSend send,
  ) async {
    final cursor = request['cursor'];
    if (request['version'] != AnalyticsSyncDelta.version ||
        request['originDeviceId'] != peerDeviceId ||
        cursor is! int ||
        cursor < 0) {
      await LoggerHelper.write(
        'Ignored invalid analytics sync request from peer $peerDeviceId.',
      );
      return;
    }
    final source = await _prepareLocalSource(localDeviceId);
    final eligible = source.events
        .where((event) => event.sequence! > cursor)
        .toList(growable: false);
    final page = eligible.take(_pageSize).toList(growable: false);
    final nextCursor = page.isNotEmpty
        ? page.last.sequence!
        : (source.highWater > cursor ? source.highWater : cursor);
    final delta = AnalyticsSyncDelta(
      deviceId: localDeviceId,
      afterCursor: cursor,
      nextCursor: nextCursor,
      hasMore: eligible.length > page.length,
      events: page,
    );
    await send(delta.toMessage());
    await LoggerHelper.write(
      'Analytics sync delta sent to $peerDeviceId: '
      '${page.length} events, $cursor→$nextCursor, more=${delta.hasMore}.',
    );
  }

  static Future<void> _receiveDelta(
    String localDeviceId,
    String peerDeviceId,
    Map<String, dynamic> message,
    AnalyticsPeerSend send,
  ) async {
    late final AnalyticsSyncDelta delta;
    try {
      delta = AnalyticsSyncDelta.fromMessage(message);
    } on FormatException {
      _outstandingRequests.remove(peerDeviceId);
      rethrow;
    }
    if (delta.deviceId != peerDeviceId ||
        message['originDeviceId'] != peerDeviceId) {
      _outstandingRequests.remove(peerDeviceId);
      await LoggerHelper.write(
        'Ignored analytics sync delta with unexpected origin from peer $peerDeviceId.',
      );
      return;
    }
    await LoggerHelper.write(
      'Analytics sync delta received from $peerDeviceId: '
      '${delta.events.length} events, ${delta.afterCursor}→${delta.nextCursor}, '
      'more=${delta.hasMore}.',
    );

    final isar = DbService.isar;
    late AnalyticsDeltaApplyPlan plan;
    await isar.writeTxn(() async {
      final cursors = await isar.analyticsSyncCursors.where().findAll();
      final storedCursor = cursors
          .where((entry) => entry.peerDeviceId == peerDeviceId)
          .firstOrNull;
      final currentCursor = storedCursor?.cursor ?? 0;
      final existingEvents = await isar.playEvents.where().findAll();
      final existingKeys = existingEvents
          .map((event) => event.syncEventKey)
          .whereType<String>()
          .toSet();
      existingKeys.addAll(
        (await isar.analyticsSyncKeys.where().findAll()).map(
          (entry) => entry.key,
        ),
      );
      plan = planAnalyticsDeltaApply(
        currentCursor: currentCursor,
        delta: delta,
        existingKeys: existingKeys,
      );

      final songs = await isar.songs.where().findAll();
      final songsByCanonicalTrack = <String, Song>{};
      for (final song in songs) {
        songsByCanonicalTrack.putIfAbsent(_canonicalSongKey(song), () => song);
      }

      final importedEvents = <PlayEvent>[];
      final importedKeys = <AnalyticsSyncKey>[];
      final changedSongs = <int, Song>{};
      for (final event in plan.newEvents) {
        final song = songsByCanonicalTrack[event.track.canonicalKey];
        importedEvents.add(
          PlayEvent()
            ..songId = song?.id
            ..songPath = song?.path ?? ''
            ..songTitle = event.track.title
            ..artist = event.track.artist
            ..album = event.track.album
            ..durationMs = event.track.durationMs
            ..listenedMs = event.durationPlayedMs
            ..playedAt = event.timestamp
            ..deviceId = event.deviceId
            ..syncEventKey = event.key,
        );
        importedKeys.add(AnalyticsSyncKey()..key = event.key);
        if (song != null) {
          song.playCount++;
          song.totalListenedMs += event.durationPlayedMs;
          if (song.lastPlayed == null ||
              event.timestamp.isAfter(song.lastPlayed!)) {
            song.lastPlayed = event.timestamp;
          }
          changedSongs[song.id] = song;
        }
      }
      if (importedEvents.isNotEmpty) {
        await isar.playEvents.putAll(importedEvents);
        await isar.analyticsSyncKeys.putAll(importedKeys);
        if (changedSongs.isNotEmpty) {
          await isar.songs.putAll(changedSongs.values.toList());
        }
      }

      if (plan.nextCursor > currentCursor) {
        final cursorEntry = storedCursor ?? AnalyticsSyncCursor();
        cursorEntry.peerDeviceId = peerDeviceId;
        cursorEntry.cursor = plan.nextCursor;
        await isar.analyticsSyncCursors.put(cursorEntry);
      }
    });

    final requestedCursor = _outstandingRequests[peerDeviceId];
    if (requestedCursor == delta.afterCursor) {
      _outstandingRequests.remove(peerDeviceId);
    }
    await LoggerHelper.write(
      'Analytics sync merge from $peerDeviceId: '
      '${plan.newEvents.length} merged, '
      '${delta.events.length - plan.newEvents.length} duplicate(s) skipped, '
      'cursor=${plan.nextCursor}'
      '${plan.requestCursor == null ? '' : ', requesting=${plan.requestCursor}'}.',
    );
    final cursorToRequest = plan.requestCursor;
    if (cursorToRequest != null) {
      await _requestAtCursor(
        localDeviceId,
        peerDeviceId,
        cursorToRequest,
        send,
      );
    } else {
      _outstandingRequests.remove(peerDeviceId);
    }
  }

  static Future<void> _requestAtCursor(
    String localDeviceId,
    String peerDeviceId,
    int cursor,
    AnalyticsPeerSend send,
  ) async {
    if (_outstandingRequests[peerDeviceId] == cursor) return;
    _outstandingRequests[peerDeviceId] = cursor;
    try {
      await send({
        'type': 'analytics_sync_request',
        'version': AnalyticsSyncDelta.version,
        'cursor': cursor,
        'originDeviceId': localDeviceId,
      });
    } catch (error, stack) {
      if (_outstandingRequests[peerDeviceId] == cursor) {
        _outstandingRequests.remove(peerDeviceId);
      }
      await LoggerHelper.write(
        'Analytics sync request to $peerDeviceId failed at cursor $cursor.',
        error,
        stack,
      );
      rethrow;
    }
    await LoggerHelper.write(
      'Analytics sync request sent to $peerDeviceId at cursor $cursor.',
    );
  }

  static Future<int> _readCursor(String peerDeviceId) async {
    final cursors = await DbService.isar.analyticsSyncCursors.where().findAll();
    return cursors
            .where((entry) => entry.peerDeviceId == peerDeviceId)
            .firstOrNull
            ?.cursor ??
        0;
  }

  static Future<_LocalAnalyticsSource> _prepareLocalSource(
    String deviceId,
  ) async {
    final isar = DbService.isar;
    return isar.writeTxn(() async {
      final allEvents = await isar.playEvents.where().findAll();
      final knownKeys = (await isar.analyticsSyncKeys.where().findAll())
          .map((entry) => entry.key)
          .toSet();
      final sourceEvents = <PlayEvent>[];
      final newKeys = <AnalyticsSyncKey>[];
      var highWater = 0;
      for (final event in allEvents) {
        if (event.deviceId != null && event.deviceId != deviceId) continue;
        event.deviceId = deviceId;
        event.syncEventKey ??= _localEventKey(deviceId, event.id);
        final sequence = _sequenceForKey(event.syncEventKey!, deviceId);
        if (sequence == null) {
          event.syncEventKey = _localEventKey(deviceId, event.id);
        }
        final actualSequence = _sequenceForKey(event.syncEventKey!, deviceId)!;
        highWater = actualSequence > highWater ? actualSequence : highWater;
        if (knownKeys.add(event.syncEventKey!)) {
          newKeys.add(AnalyticsSyncKey()..key = event.syncEventKey!);
        }
        sourceEvents.add(event);
      }
      for (final key in knownKeys) {
        final sequence = _sequenceForKey(key, deviceId);
        if (sequence != null && sequence > highWater) highWater = sequence;
      }
      if (sourceEvents.isNotEmpty) await isar.playEvents.putAll(sourceEvents);
      if (newKeys.isNotEmpty) await isar.analyticsSyncKeys.putAll(newKeys);

      final events =
          sourceEvents
              .map(
                (event) => AnalyticsSyncEvent(
                  key: event.syncEventKey!,
                  deviceId: deviceId,
                  sequence: _sequenceForKey(event.syncEventKey!, deviceId)!,
                  timestamp: event.playedAt,
                  durationPlayedMs: event.listenedMs < 0 ? 0 : event.listenedMs,
                  track: AnalyticsTrack(
                    title: event.songTitle,
                    artist: event.artist,
                    album: event.album,
                    durationMs: event.durationMs,
                  ),
                ),
              )
              .toList(growable: false)
            ..sort((a, b) => a.sequence!.compareTo(b.sequence!));
      return _LocalAnalyticsSource(events: events, highWater: highWater);
    });
  }

  static String _localEventKey(String deviceId, int localId) =>
      '$deviceId:$localId';

  static int? _sequenceForKey(String key, String deviceId) {
    final prefix = '$deviceId:';
    if (!key.startsWith(prefix)) return null;
    final sequence = int.tryParse(key.substring(prefix.length));
    return sequence != null && sequence > 0 ? sequence : null;
  }

  static String _canonicalSongKey(Song song) => AnalyticsTrack(
    title: song.title,
    artist: song.artist,
    album: song.album,
    durationMs: song.duration,
  ).canonicalKey;
}

class _LocalAnalyticsSource {
  const _LocalAnalyticsSource({required this.events, required this.highWater});

  final List<AnalyticsSyncEvent> events;
  final int highWater;
}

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
    await _requestAtCursor(
      localDeviceId,
      peerDeviceId,
      cursor,
      send,
      force: force,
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

    final isar = DbService.isar;
    final highWater = await _prepareLocalSource(localDeviceId);
    final candidates = await isar.playEvents
        .where()
        .deviceIdEqualToSyncSequenceGreaterThan(localDeviceId, cursor)
        .sortBySyncSequence()
        .limit(_pageSize + 1)
        .findAll();
    final hasMore = candidates.length > _pageSize;
    final page = candidates.take(_pageSize).toList(growable: false);
    final pageCursor = page.isEmpty ? cursor : page.last.syncSequence!;
    // Advance over tombstones for local events which have since aged out of
    // PlayEvent. The indexed event range proves there are no live rows skipped.
    final nextCursor = hasMore
        ? pageCursor
        : (highWater > pageCursor ? highWater : pageCursor);
    final delta = AnalyticsSyncDelta(
      deviceId: localDeviceId,
      afterCursor: cursor,
      nextCursor: nextCursor,
      hasMore: hasMore,
      events: page
          .map(
            (event) => AnalyticsSyncEvent(
              key: event.syncEventKey!,
              deviceId: localDeviceId,
              sequence: event.syncSequence!,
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
          .toList(growable: false),
    );
    await send(delta.toMessage());
    await LoggerHelper.write(
      'Analytics sync delta sent to $peerDeviceId: '
      '${page.length} events, $cursor→$nextCursor, more=$hasMore.',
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
      final storedCursor = await isar.analyticsSyncCursors
          .where()
          .peerDeviceIdEqualTo(peerDeviceId)
          .findFirst();
      final currentCursor = storedCursor?.cursor ?? 0;
      final existingKeys = <String>{};
      for (final event in delta.events) {
        if (existingKeys.contains(event.key)) continue;
        final existing = await isar.analyticsSyncKeys
            .where()
            .keyEqualTo(event.key)
            .findFirst();
        if (existing != null) existingKeys.add(event.key);
      }
      plan = planAnalyticsDeltaApply(
        currentCursor: currentCursor,
        delta: delta,
        existingKeys: existingKeys,
      );

      final importedEvents = <PlayEvent>[];
      final importedKeys = <AnalyticsSyncKey>[];
      final changedSongs = <int, Song>{};
      final songLookup = <String, Song?>{};
      for (final event in plan.newEvents) {
        final canonicalKey = event.track.canonicalKey;
        final song = songLookup.containsKey(canonicalKey)
            ? songLookup[canonicalKey]
            : await _findSongByMetadata(isar, event.track);
        songLookup[canonicalKey] = song;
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
            ..syncSequence = event.sequence
            ..syncEventKey = event.key,
        );
        importedKeys.add(
          AnalyticsSyncKey()
            ..key = event.key
            ..deviceId = event.deviceId
            ..sequence = event.sequence!,
        );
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

  static Future<Song?> _findSongByMetadata(
    Isar isar,
    AnalyticsTrack track,
  ) async {
    for (final title in {track.title, track.title.trim()}) {
      final candidates = await isar.songs.where().titleEqualTo(title).findAll();
      for (final song in candidates) {
        if (_canonicalSongKey(song) == track.canonicalKey) return song;
      }
    }
    return null;
  }

  static Future<void> _requestAtCursor(
    String localDeviceId,
    String peerDeviceId,
    int cursor,
    AnalyticsPeerSend send, {
    bool force = false,
  }) async {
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

  static Future<int> _readCursor(String peerDeviceId) async {
    final cursor = await DbService.isar.analyticsSyncCursors
        .where()
        .peerDeviceIdEqualTo(peerDeviceId)
        .findFirst();
    return cursor?.cursor ?? 0;
  }

  /// Backfills unassigned local events once, then pages by the composite
  /// (deviceId, syncSequence) index. The returned high-water mark comes from
  /// indexed tombstones so pruned rows don't stall future cursors.
  static Future<int> _prepareLocalSource(String deviceId) async {
    final isar = DbService.isar;
    await isar.writeTxn(() async {
      final unassigned = await isar.playEvents
          .where()
          .deviceIdIsNullAnySyncSequence()
          .findAll();
      if (unassigned.isEmpty) return;

      final keys = <AnalyticsSyncKey>[];
      for (final event in unassigned) {
        final sequence = event.id;
        event
          ..deviceId = deviceId
          ..syncSequence = sequence
          ..syncEventKey = _localEventKey(deviceId, sequence);
        keys.add(
          AnalyticsSyncKey()
            ..key = event.syncEventKey!
            ..deviceId = deviceId
            ..sequence = sequence,
        );
      }
      await isar.playEvents.putAll(unassigned);
      await isar.analyticsSyncKeys.putAll(keys);
    });

    final highWaterKey = await isar.analyticsSyncKeys
        .where()
        .deviceIdEqualToAnySequence(deviceId)
        .sortBySequenceDesc()
        .findFirst();
    return highWaterKey?.sequence ?? 0;
  }

  static String _localEventKey(String deviceId, int localId) =>
      '$deviceId:$localId';

  static String _canonicalSongKey(Song song) => AnalyticsTrack(
    title: song.title,
    artist: song.artist,
    album: song.album,
    durationMs: song.duration,
  ).canonicalKey;
}

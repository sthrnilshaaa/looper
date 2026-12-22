import 'package:flutter_test/flutter_test.dart';
import 'package:looper_player/features/analyze/data/analytics_sync_format.dart';
import 'package:looper_player/features/library/domain/models/models.dart';

void main() {
  group('AnalyticsSyncPayload', () {
    test('exports a deterministic per-device payload without file paths', () {
      final later = _event(
        key: 'device-a:2',
        deviceId: 'device-a',
        timestamp: DateTime.utc(2025, 2, 1, 10),
        title: 'Second',
      );
      final earlier = _event(
        key: 'device-a:1',
        deviceId: 'device-a',
        timestamp: DateTime.utc(2025, 2, 1, 9),
        title: 'First',
      );
      final payload = AnalyticsSyncPayload(
        deviceId: 'device-a',
        events: [later, earlier],
      );

      final encoded = payload.encode();
      expect(encoded, payload.encode());
      expect(encoded.indexOf('First'), lessThan(encoded.indexOf('Second')));
      expect(encoded, contains('"deviceId": "device-a"'));
      expect(encoded, contains('"durationPlayedMs": 42000'));
      expect(encoded, isNot(contains('/storage/emulated')));
      expect(encoded, isNot(contains('/home/')));
      expect(AnalyticsSyncPayload.decode(encoded).events, hasLength(2));
    });

    test('merges two devices and drops overlapping event keys', () {
      final firstDevice = AnalyticsSyncPayload(
        deviceId: 'device-a',
        events: [
          _event(
            key: 'device-a:1',
            deviceId: 'device-a',
            timestamp: DateTime.utc(2025),
            title: 'Shared event',
          ),
          _event(
            key: 'device-a:2',
            deviceId: 'device-a',
            timestamp: DateTime.utc(2025, 1, 2),
            title: 'A only',
          ),
        ],
      );
      final secondDevice = AnalyticsSyncPayload(
        deviceId: 'device-b',
        events: [
          _event(
            key: 'device-a:1',
            deviceId: 'device-a',
            timestamp: DateTime.utc(2025),
            title: 'Shared event',
          ),
          _event(
            key: 'device-b:1',
            deviceId: 'device-b',
            timestamp: DateTime.utc(2025, 1, 3),
            title: 'B only',
          ),
        ],
      );

      final merged = mergeAnalyticsPayloads([firstDevice, secondDevice]);
      expect(merged, hasLength(3));
      expect(merged.map((event) => event.key).toSet(), {
        'device-a:1',
        'device-a:2',
        'device-b:1',
      });
    });

    test('matches metadata across Linux and Android file paths', () {
      // Paths differ by platform, but aren't part of the sync model or key.
      const linuxPath = '/home/listener/Music/song.flac';
      const androidPath = '/storage/emulated/0/Music/song.flac';
      const linuxTrack = AnalyticsTrack(
        title: '  Song Title ',
        artist: 'Example Artist',
        album: 'Example Album',
        durationMs: 180000,
      );
      const androidTrack = AnalyticsTrack(
        title: 'song title',
        artist: ' example artist ',
        album: 'EXAMPLE ALBUM',
        durationMs: 180120,
      );

      expect(linuxPath, isNot(androidPath));
      expect(linuxTrack.canonicalKey, androidTrack.canonicalKey);
    });

    test('genre round-trips through track export and import', () {
      final source = PlayEvent()
        ..songPath = '/music/song.flac'
        ..songTitle = 'Song'
        ..artist = 'Artist'
        ..album = 'Album'
        ..durationMs = 180000
        ..genre = 'Jazz';
      final syncEvent = AnalyticsSyncEvent(
        key: 'device-a:1',
        deviceId: 'device-a',
        sequence: 1,
        timestamp: DateTime.utc(2025),
        durationPlayedMs: 42000,
        track: AnalyticsTrack.fromPlayEvent(source),
      );

      final decoded = AnalyticsSyncEvent.fromJson(syncEvent.toJson());
      final imported = PlayEvent()
        ..songPath = ''
        ..songTitle = '';
      decoded.track.applyToPlayEvent(imported);

      expect(decoded.track.toJson()['genre'], 'Jazz');
      expect(imported.genre, 'Jazz');
      expect(imported.durationMs, 180000);
    });

    test('genre missing or null remains compatible with older peers', () {
      final missingGenre = AnalyticsTrack.fromJson({'title': 'Legacy'});
      final nullGenre = AnalyticsTrack.fromJson({
        'title': 'Legacy',
        'genre': null,
      });

      expect(missingGenre.genre, isNull);
      expect(nullGenre.genre, isNull);
      expect(missingGenre.toJson()['genre'], isNull);
    });

    test('re-syncing duplicate payload is idempotent after pruning', () {
      final first = AnalyticsSyncPayload(
        deviceId: 'device-a',
        events: [
          _event(
            key: 'device-a:1',
            deviceId: 'device-a',
            timestamp: DateTime.utc(2025),
            title: 'First',
          ),
        ],
      );
      final second = AnalyticsSyncPayload(
        deviceId: 'device-b',
        events: [
          _event(
            key: 'device-b:1',
            deviceId: 'device-b',
            timestamp: DateTime.utc(2025, 1, 2),
            title: 'Second',
          ),
        ],
      );
      final sharedPayloads = [first, second];

      final imported = mergeAnalyticsPayloads(sharedPayloads);
      // AnalyticsSyncKey keeps these tombstones after older PlayEvent rows
      // leave the bounded history table.
      final syncKeyTombstones = imported.map((event) => event.key).toSet();
      final reimported = mergeAnalyticsPayloads(
        sharedPayloads,
        existingKeys: syncKeyTombstones,
      );

      expect(imported, hasLength(2));
      expect(reimported, isEmpty);
    });

    test('serializes a cursor-bounded Connect delta', () {
      final delta = AnalyticsSyncDelta(
        deviceId: 'device-a',
        afterCursor: 4,
        nextCursor: 5,
        hasMore: true,
        events: [
          _event(
            key: 'device-a:5',
            deviceId: 'device-a',
            sequence: 5,
            timestamp: DateTime.utc(2025, 1, 5),
            title: 'Delta event',
          ),
        ],
      );

      final decoded = AnalyticsSyncDelta.fromMessage(
        Map<String, dynamic>.from(delta.toMessage()),
      );
      expect(decoded.deviceId, 'device-a');
      expect(decoded.afterCursor, 4);
      expect(decoded.nextCursor, 5);
      expect(decoded.hasMore, isTrue);
      expect(decoded.events.single.sequence, 5);
    });

    test('delta export holds its cursor before the active event', () {
      final events = [(id: 1, sequence: 1), (id: 2, sequence: 2)];

      final activePage = prepareAnalyticsDeltaExportPage(
        candidates: events,
        cursor: 0,
        highWater: 2,
        pageSize: 64,
        activeEventId: 2,
        eventId: (event) => event.id,
        sequence: (event) => event.sequence,
      );

      expect(activePage.events, [events.first]);
      expect(activePage.nextCursor, 1);
      expect(activePage.hasMore, isFalse);

      final completedPage = prepareAnalyticsDeltaExportPage(
        candidates: events.where(
          (event) => event.sequence > activePage.nextCursor,
        ),
        cursor: activePage.nextCursor,
        highWater: 2,
        pageSize: 64,
        activeEventId: null,
        eventId: (event) => event.id,
        sequence: (event) => event.sequence,
      );

      expect(completedPage.events, [events.last]);
      expect(completedPage.nextCursor, 2);
    });

    test(
      'merges out-of-order and duplicate Connect pages without cursor gaps',
      () {
        final eventOne = _event(
          key: 'device-a:1',
          deviceId: 'device-a',
          sequence: 1,
          timestamp: DateTime.utc(2025, 1, 1),
          title: 'One',
        );
        final eventTwo = _event(
          key: 'device-a:2',
          deviceId: 'device-a',
          sequence: 2,
          timestamp: DateTime.utc(2025, 1, 2),
          title: 'Two',
        );
        final firstPage = AnalyticsSyncDelta(
          deviceId: 'device-a',
          afterCursor: 0,
          nextCursor: 1,
          hasMore: true,
          events: [eventOne],
        );
        final secondPage = AnalyticsSyncDelta(
          deviceId: 'device-a',
          afterCursor: 1,
          nextCursor: 2,
          hasMore: false,
          events: [eventTwo],
        );

        final seen = <String>{};
        final outOfOrder = planAnalyticsDeltaApply(
          currentCursor: 0,
          delta: secondPage,
          existingKeys: seen,
        );
        seen.addAll(outOfOrder.newEvents.map((event) => event.key));
        expect(outOfOrder.newEvents, [eventTwo]);
        expect(outOfOrder.nextCursor, 0);
        expect(outOfOrder.requestCursor, 0);

        final inOrder = planAnalyticsDeltaApply(
          currentCursor: 0,
          delta: firstPage,
          existingKeys: seen,
        );
        seen.addAll(inOrder.newEvents.map((event) => event.key));
        expect(inOrder.nextCursor, 1);
        expect(inOrder.requestCursor, 1);

        final resumed = planAnalyticsDeltaApply(
          currentCursor: 1,
          delta: secondPage,
          existingKeys: seen,
        );
        expect(resumed.newEvents, isEmpty);
        expect(resumed.nextCursor, 2);
        expect(resumed.requestCursor, isNull);

        final duplicate = planAnalyticsDeltaApply(
          currentCursor: 2,
          delta: secondPage,
          existingKeys: seen,
        );
        expect(duplicate.newEvents, isEmpty);
        expect(duplicate.nextCursor, 2);
      },
    );
  });
}

AnalyticsSyncEvent _event({
  required String key,
  required String deviceId,
  int? sequence,
  required DateTime timestamp,
  required String title,
}) => AnalyticsSyncEvent(
  key: key,
  deviceId: deviceId,
  sequence: sequence,
  timestamp: timestamp,
  durationPlayedMs: 42000,
  track: AnalyticsTrack(
    title: title,
    artist: 'Artist',
    album: 'Album',
    durationMs: 180000,
  ),
);

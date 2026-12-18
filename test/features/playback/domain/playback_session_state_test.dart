import 'package:flutter_test/flutter_test.dart';
import 'package:looper_player/features/playback/domain/playback_session_state.dart';

void main() {
  group('PlaybackSessionState', () {
    final updatedAt = DateTime.utc(2025, 1, 2, 3, 4, 5);
    final session = PlaybackSessionState(
      queue: const [
        PlaybackSessionTrack(id: 12, path: '/music/first.flac'),
        PlaybackSessionTrack(id: 15, path: '/music/second.flac'),
      ],
      currentTrackId: 15,
      currentTrackPath: '/music/second.flac',
      queueIndex: 1,
      positionMs: 125678,
      shuffleEnabled: true,
      repeatMode: 'all',
      volume: 0.65,
      queueContextId: 42,
      updatedAt: updatedAt,
    );

    test('round trips the versioned session snapshot', () {
      final restored = PlaybackSessionState.fromJson(session.toJson());

      expect(restored, isNotNull);
      expect(
        restored!.schemaVersion,
        PlaybackSessionState.currentSchemaVersion,
      );
      expect(restored.queue.map((track) => track.path), [
        '/music/first.flac',
        '/music/second.flac',
      ]);
      expect(restored.currentTrackId, 15);
      expect(restored.currentTrackPath, '/music/second.flac');
      expect(restored.queueIndex, 1);
      expect(restored.positionMs, 125678);
      expect(restored.shuffleEnabled, isTrue);
      expect(restored.repeatMode, 'all');
      expect(restored.volume, 0.65);
      expect(restored.queueContextId, 42);
      expect(restored.updatedAt, updatedAt);
    });

    test('migrates the original unversioned JSON shape', () {
      final migrated = PlaybackSessionState.fromJson({
        'queue': [
          {'id': 8, 'path': '/music/old.ogg'},
        ],
        'currentTrackId': 8,
        'currentTrackPath': '/music/old.ogg',
        'queueIndex': 0,
        'positionMs': 900,
        'shuffleEnabled': false,
        'repeatMode': 'one',
        'volume': 0.25,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
      });

      expect(migrated, isNotNull);
      expect(
        migrated!.schemaVersion,
        PlaybackSessionState.currentSchemaVersion,
      );
      expect(migrated.queue.single.id, 8);
      expect(migrated.volume, 0.25);
      expect(migrated.repeatMode, 'one');
    });

    test('rejects unknown newer schemas and malformed values', () {
      expect(
        PlaybackSessionState.fromJson({
          'schemaVersion': PlaybackSessionState.currentSchemaVersion + 1,
        }),
        isNull,
      );
      expect(PlaybackSessionState.fromJson('not json'), isNull);
    });

    test('clamps negative, oversized, unknown, and empty-stream positions', () {
      expect(PlaybackSessionState.clampPositionMs(-10), 0);
      expect(PlaybackSessionState.clampPositionMs(1000), 1000);
      expect(PlaybackSessionState.clampPositionMs(1000, durationMs: 900), 899);
      expect(PlaybackSessionState.clampPositionMs(1000, durationMs: 0), 0);
    });
  });
}

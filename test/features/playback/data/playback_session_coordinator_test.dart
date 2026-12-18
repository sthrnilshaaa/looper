import 'package:flutter_test/flutter_test.dart';
import 'package:looper_player/features/playback/data/playback_session_coordinator.dart';
import 'package:looper_player/features/playback/domain/playback_session_state.dart';

PlaybackSessionState _snapshot(int positionMs) => PlaybackSessionState(
  queue: const [PlaybackSessionTrack(id: 1, path: '/music/test.flac')],
  currentTrackId: 1,
  currentTrackPath: '/music/test.flac',
  queueIndex: 0,
  positionMs: positionMs,
  shuffleEnabled: false,
  repeatMode: 'off',
  updatedAt: DateTime.utc(2025),
);

void main() {
  group('PlaybackSessionCoordinator', () {
    test(
      'debounces rapid checkpoints and writes the newest snapshot',
      () async {
        final writes = <int>[];
        final coordinator = PlaybackSessionCoordinator(
          debounce: const Duration(milliseconds: 35),
          write: (snapshot) async {
            writes.add(snapshot.positionMs);
          },
        );

        coordinator.schedule(_snapshot(100));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        coordinator.schedule(_snapshot(200));
        await Future<void>.delayed(const Duration(milliseconds: 60));

        expect(writes, [200]);
        await coordinator.dispose();
      },
    );

    test(
      'flush persists pending data immediately and dispose drains writes',
      () async {
        final writes = <int>[];
        final coordinator = PlaybackSessionCoordinator(
          debounce: const Duration(seconds: 5),
          write: (snapshot) async {
            writes.add(snapshot.positionMs);
          },
        );

        coordinator.schedule(_snapshot(300));
        await coordinator.flush();
        coordinator.schedule(_snapshot(400));
        await coordinator.dispose();

        expect(writes, [300, 400]);
      },
    );
  });
}

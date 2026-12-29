import 'package:flutter_test/flutter_test.dart';
import 'package:looper_player/features/analyze/domain/year_in_review.dart';
import 'package:looper_player/features/library/domain/models/models.dart';

void main() {
  group('YearInReview', () {
    test('uses the year boundaries and selects the earliest intro track', () {
      final review = YearInReview.fromEvents(
        year: 2025,
        events: [
          _event(id: 2, title: 'Opening track', playedAt: DateTime(2025, 1, 1)),
          _event(
            id: 1,
            title: 'Previous year',
            playedAt: DateTime(2024, 12, 31, 23, 59, 59),
          ),
          _event(
            id: 3,
            title: 'Later track',
            playedAt: DateTime(2025, 1, 1, 0, 0, 1),
          ),
          _event(id: 4, title: 'Next year', playedAt: DateTime(2026, 1, 1)),
        ],
      );

      expect(review.introTrack?.title, 'Opening track');
      expect(review.introTrack?.timestamp, DateTime(2025, 1, 1));
      expect(review.playCount, 2);
    });

    test(
      'aggregates totals and normalized track, artist, and album rankings',
      () {
        final review = YearInReview.fromEvents(
          year: 2025,
          events: [
            _event(
              id: 1,
              title: '  Blue Hour ',
              artist: 'Nova',
              album: 'Night Drive',
              listenedMs: 120000,
              playedAt: DateTime(2025, 1, 4),
            ),
            _event(
              id: 2,
              title: 'blue hour',
              artist: ' nova ',
              album: ' night drive ',
              listenedMs: 60000,
              playedAt: DateTime(2025, 1, 8),
            ),
            _event(
              id: 3,
              title: 'Second Song',
              artist: 'Nova',
              album: 'Night Drive',
              listenedMs: 30000,
              playedAt: DateTime(2025, 3, 10),
            ),
          ],
        );

        expect(review.totalListeningMs, 210000);
        expect(review.playCount, 3);
        expect(review.topTracks, hasLength(2));
        expect(review.topTracks.first.title.trim().toLowerCase(), 'blue hour');
        expect(review.topTracks.first.playCount, 2);
        expect(review.topTracks.first.totalListeningMs, 180000);
        expect(review.topArtists.single.name.toLowerCase(), 'nova');
        expect(review.topArtists.single.playCount, 3);
        expect(review.topAlbums.single.album?.toLowerCase(), 'night drive');
        expect(review.topAlbums.single.playCount, 3);
      },
    );

    test('builds twelve monthly buckets and monthly receipt rankings', () {
      final review = YearInReview.fromEvents(
        year: 2025,
        events: [
          _event(
            id: 1,
            title: 'January favorite',
            artist: 'Artist A',
            album: 'Album A',
            listenedMs: 120000,
            playedAt: DateTime(2025, 1, 4),
          ),
          _event(
            id: 2,
            title: 'January favorite',
            artist: 'Artist A',
            album: 'Album A',
            listenedMs: 60000,
            playedAt: DateTime(2025, 1, 8),
          ),
          _event(
            id: 3,
            title: 'March track',
            artist: 'Artist B',
            album: 'Album B',
            listenedMs: 30000,
            playedAt: DateTime(2025, 3, 10),
          ),
        ],
      );

      expect(review.months, hasLength(12));
      expect(review.months[0].playCount, 2);
      expect(review.months[0].totalListeningMs, 180000);
      expect(review.months[0].topTracks.single.title, 'January favorite');
      expect(review.months[0].topArtists.single.name, 'Artist A');
      expect(review.months[0].topAlbums.single.album, 'Album A');
      expect(review.months[1].playCount, 0);
      expect(review.months[1].topTracks, isEmpty);
      expect(review.months[2].playCount, 1);
    });

    test(
      'deduplicates repeated event ids and clamps negative listening time',
      () {
        final review = YearInReview.fromEvents(
          year: 2025,
          events: [
            _event(
              id: 1,
              title: 'Counted once',
              listenedMs: 50000,
              playedAt: DateTime(2025, 2, 1),
            ),
            _event(
              id: 1,
              title: 'Duplicate row',
              listenedMs: 90000,
              playedAt: DateTime(2025, 2, 1),
            ),
            _event(
              id: 2,
              title: 'Negative duration',
              listenedMs: -100,
              playedAt: DateTime(2025, 2, 2),
            ),
          ],
        );

        expect(review.playCount, 2);
        expect(review.totalListeningMs, 50000);
        expect(review.topTracks.map((track) => track.title), [
          'Counted once',
          'Negative duration',
        ]);
      },
    );
  });

  group('YearInReviewComparison', () {
    test('compares listening time and shared/new top rankings', () {
      final current = YearInReview.fromEvents(
        year: 2025,
        events: [
          _event(
            id: 1,
            title: 'Shared Song',
            artist: 'Shared Artist',
            listenedMs: 180000,
            playedAt: DateTime(2025, 2, 1),
          ),
          _event(
            id: 2,
            title: 'New Song',
            artist: 'New Artist',
            listenedMs: 60000,
            playedAt: DateTime(2025, 3, 1),
          ),
        ],
      );
      final previous = YearInReview.fromEvents(
        year: 2024,
        events: [
          _event(
            id: 3,
            title: 'Shared Song',
            artist: 'Shared Artist',
            listenedMs: 120000,
            playedAt: DateTime(2024, 2, 1),
          ),
        ],
      );

      final comparison = YearInReviewComparison.between(current, previous);

      expect(comparison.hasPreviousYearData, isTrue);
      expect(comparison.totalListeningDeltaMs, 120000);
      expect(comparison.sharedTopTrackKeys, hasLength(1));
      expect(comparison.sharedTopArtistKeys, hasLength(1));
      expect(comparison.newTopTrackTitles, contains('New Song'));
      expect(comparison.newTopArtistNames, contains('New Artist'));
    });

    test('handles a missing prior year', () {
      final current = YearInReview.fromEvents(
        year: 2025,
        events: [
          _event(
            id: 1,
            title: 'A song',
            listenedMs: 90000,
            playedAt: DateTime(2025, 5, 1),
          ),
        ],
      );
      final previous = YearInReview.fromEvents(year: 2024, events: const []);

      final comparison = YearInReviewComparison.between(current, previous);

      expect(comparison.hasPreviousYearData, isFalse);
      expect(comparison.totalListeningDeltaMs, 90000);
      expect(comparison.sharedTopTrackKeys, isEmpty);
      expect(comparison.sharedTopArtistKeys, isEmpty);
    });
  });
}

PlayEvent _event({
  required int id,
  required String title,
  String? artist,
  String? album,
  int listenedMs = 0,
  required DateTime playedAt,
}) => PlayEvent()
  ..id = id
  ..songPath = '/music/$id.mp3'
  ..songTitle = title
  ..artist = artist
  ..album = album
  ..durationMs = 240000
  ..listenedMs = listenedMs
  ..playedAt = playedAt;

import 'package:flutter_test/flutter_test.dart';
import 'package:looper_player/features/analyze/domain/year_in_review.dart';
import 'package:looper_player/features/library/domain/models/models.dart';

void main() {
  group('YearInReview', () {
    test('selects the earliest event at the Jan 1 boundary', () {
      final review = YearInReview.fromEvents(
        year: 2025,
        events: [
          _event(
            id: 2,
            title: 'Boundary track',
            playedAt: DateTime(2025, 1, 1),
          ),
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

      expect(review.introTrack?.title, 'Boundary track');
      expect(review.introTrack?.timestamp, DateTime(2025, 1, 1));
      expect(review.playCount, 2);
    });

    test(
      'aggregates year totals, normalized rankings, and all month buckets',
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
        expect(review.topAlbums.single.album?.toLowerCase(), 'night drive');
        expect(review.months, hasLength(12));
        expect(review.months[0].playCount, 2);
        expect(review.months[0].totalListeningMs, 180000);
        expect(review.months[1].playCount, 0);
        expect(review.months[2].playCount, 1);
      },
    );

    test(
      'splits multi-artist listening and play credits without duplication',
      () {
        final review = YearInReview.fromEvents(
          year: 2025,
          events: [
            _event(
              id: 1,
              title: 'Collaboration',
              artist: 'Artist A, Artist B feat. Artist C',
              listenedMs: 120001,
              playedAt: DateTime(2025, 6, 12),
            ),
          ],
        );
        final creditedDuration = review.topArtists.fold<int>(
          0,
          (sum, artist) => sum + artist.totalListeningMs,
        );
        final creditedPlays = review.topArtists.fold<double>(
          0,
          (sum, artist) => sum + artist.playCredit,
        );
        final month = review.months[5];
        final monthlyCreditedDuration = month.topArtists.fold<int>(
          0,
          (sum, artist) => sum + artist.totalListeningMs,
        );

        expect(review.topArtists, hasLength(3));
        expect(creditedDuration, 120001);
        expect(creditedPlays, closeTo(1, 0.000001));
        expect(monthlyCreditedDuration, 120001);
        expect(
          review.topArtists.fold<double>(
            0,
            (sum, artist) => sum + artist.share,
          ),
          closeTo(1, 0.000001),
        );
        expect(review.topArtists.map((artist) => artist.name), [
          'Artist A',
          'Artist B',
          'Artist C',
        ]);
      },
    );
  });

  group('YearInReviewComparison', () {
    test('compares listening time and top track/artist overlap', () {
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

    test('gracefully represents a missing prior year', () {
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

  group('YearInReview genres', () {
    test(
      'normalizes multi-genre tags, weights credits, and picks the most-played local preview',
      () {
        final mostPlayed = _song(
          id: 1,
          path: '/local/most-played.mp3',
          title: 'Most Played',
          artist: 'Artist A',
          album: 'Album A',
          genre: '  ROCK ; Indie, rock ',
        );
        final longer = _song(
          id: 2,
          path: '/local/longer.mp3',
          title: 'Longer Track',
          artist: 'Artist B',
          album: 'Album B',
          genre: 'rock',
        );
        final review = YearInReview.fromEvents(
          year: 2025,
          localSongs: [mostPlayed, longer],
          events: [
            _event(
              id: 1,
              title: 'Most Played',
              artist: 'Artist A',
              album: 'Album A',
              listenedMs: 30000,
              playedAt: DateTime(2025, 3, 1),
            ),
            _event(
              id: 2,
              title: 'Most Played',
              artist: 'Artist A',
              album: 'Album A',
              listenedMs: 30000,
              playedAt: DateTime(2025, 3, 2),
            ),
            _event(
              id: 3,
              title: 'Longer Track',
              artist: 'Artist B',
              album: 'Album B',
              listenedMs: 90000,
              playedAt: DateTime(2025, 3, 3),
            ),
          ],
        );
        final rock = review.topGenres.first;

        expect(parseAnalyticsGenres(' Rock ; indie, ROCK / '), [
          'Rock',
          'indie',
        ]);
        expect(review.topGenres.map((genre) => genre.key), ['rock', 'indie']);
        expect(rock.totalListeningMs, 120000);
        expect(rock.playCredit, closeTo(2, 0.000001));
        expect(rock.share, closeTo(0.8, 0.000001));
        expect(rock.previewCandidates.first.path, mostPlayed.path);
        expect(
          review.topGenres.fold<int>(
            0,
            (sum, genre) => sum + genre.totalListeningMs,
          ),
          review.totalListeningMs,
        );
      },
    );
  });

  group('ListeningAge', () {
    test('calculates a duration-weighted average release year', () {
      final olderSong = _song(
        id: 1,
        path: '/local/older.mp3',
        title: 'Older Song',
        artist: 'Artist',
        album: 'Album',
        year: 2000,
      );
      final newerSong = _song(
        id: 2,
        path: '/local/newer.mp3',
        title: 'Newer Song',
        artist: 'Artist',
        album: 'Album',
        year: 2010,
      );
      final review = YearInReview.fromEvents(
        year: 2025,
        currentYear: 2026,
        localSongs: [olderSong, newerSong],
        events: [
          _event(
            id: 1,
            title: olderSong.title,
            artist: olderSong.artist,
            album: olderSong.album,
            listenedMs: 180000,
            playedAt: DateTime(2025, 1, 1),
          ),
          _event(
            id: 2,
            title: newerSong.title,
            artist: newerSong.artist,
            album: newerSong.album,
            listenedMs: 60000,
            playedAt: DateTime(2025, 1, 2),
          ),
        ],
      );

      expect(review.listeningAge?.averageReleaseYear, closeTo(2002.5, 0.0001));
      expect(review.listeningAge?.eraLabel, '00s Crate Digger');
      expect(review.listeningAge?.distinctTrackCount, 2);
    });

    test(
      'omits the listening age when release-year metadata is insufficient',
      () {
        final valid = _song(
          id: 1,
          path: '/local/valid.mp3',
          title: 'Valid Year',
          artist: 'Artist',
          album: 'Album',
          year: 1998,
        );
        final invalid = _song(
          id: 2,
          path: '/local/invalid.mp3',
          title: 'Invalid Year',
          artist: 'Artist',
          album: 'Album',
          year: 2099,
        );
        final review = YearInReview.fromEvents(
          year: 2025,
          currentYear: 2026,
          localSongs: [valid, invalid],
          events: [
            _event(
              id: 1,
              title: valid.title,
              artist: valid.artist,
              album: valid.album,
              listenedMs: 100000,
              playedAt: DateTime(2025, 1, 1),
            ),
            _event(
              id: 2,
              title: invalid.title,
              artist: invalid.artist,
              album: invalid.album,
              listenedMs: 100000,
              playedAt: DateTime(2025, 1, 2),
            ),
          ],
        );

        expect(review.listeningAge, isNull);
      },
    );
  });

  group('SoundStatus and yearbook title', () {
    test('combines peak periods with genres and repeats deterministically', () {
      final repeatedLateNightEvents = [
        _event(
          id: 1,
          title: 'Looped Track',
          artist: 'Artist',
          listenedMs: 120000,
          playedAt: DateTime(2025, 6, 1, 23),
        ),
        _event(
          id: 2,
          title: 'Looped Track',
          artist: 'Artist',
          listenedMs: 120000,
          playedAt: DateTime(2025, 6, 2, 22),
        ),
      ];
      final status = deriveSoundStatus(
        events: repeatedLateNightEvents,
        topGenre: 'indie',
      )!;
      final firstTitle = buildYearBookTitle(
        year: 2025,
        topGenre: 'indie',
        listeningAge: null,
        soundStatus: status,
      );
      final secondTitle = buildYearBookTitle(
        year: 2025,
        topGenre: 'indie',
        listeningAge: null,
        soundStatus: deriveSoundStatus(
          events: repeatedLateNightEvents,
          topGenre: 'indie',
        ),
      );

      expect(status.peakPeriod, ListeningPeriod.lateNight);
      expect(status.label, 'Late-Night Indie Looper');
      expect(status.repeatRatio, 0.5);
      expect(firstTitle, '2025: Late-Night Indie Chapters');
      expect(secondTitle, firstTitle);
    });

    test(
      'uses each daypart and a repeat-based persona when genre is absent',
      () {
        final cases = {
          6: (ListeningPeriod.morning, 'Morning Sound Seeker'),
          13: (ListeningPeriod.afternoon, 'Afternoon Sound Seeker'),
          18: (ListeningPeriod.evening, 'Evening Sound Seeker'),
          22: (ListeningPeriod.lateNight, 'Late-Night Sound Seeker'),
        };
        for (final entry in cases.entries) {
          final status = deriveSoundStatus(
            events: [
              _event(
                id: entry.key,
                title: 'Track ${entry.key}',
                listenedMs: 30000,
                playedAt: DateTime(2025, 4, 1, entry.key),
              ),
            ],
          )!;
          expect(status.peakPeriod, entry.value.$1);
          expect(status.label, entry.value.$2);
          expect(
            buildYearBookTitle(
              year: 2025,
              topGenre: null,
              listeningAge: null,
              soundStatus: status,
            ),
            '2025: ${entry.value.$1.label} Listening Chapters',
          );
        }

        final repeatStatus = deriveSoundStatus(
          events: [
            _event(
              id: 10,
              title: 'Repeat',
              listenedMs: 30000,
              playedAt: DateTime(2025, 4, 1, 14),
            ),
            _event(
              id: 11,
              title: 'Repeat',
              listenedMs: 30000,
              playedAt: DateTime(2025, 4, 2, 14),
            ),
          ],
        )!;
        expect(repeatStatus.label, 'Afternoon Deep Diver');
      },
    );
  });
}

PlayEvent _event({
  required int id,
  required String title,
  String? artist,
  String? album,
  String? genre,
  int listenedMs = 0,
  required DateTime playedAt,
}) => PlayEvent()
  ..id = id
  ..songPath = '/music/$id.mp3'
  ..songTitle = title
  ..artist = artist
  ..album = album
  ..genre = genre
  ..durationMs = 240000
  ..listenedMs = listenedMs
  ..playedAt = playedAt
  ..syncEventKey = 'test-device:$id';

Song _song({
  required int id,
  required String path,
  required String title,
  required String artist,
  required String album,
  String? genre,
  int? year,
}) => Song()
  ..id = id
  ..path = path
  ..title = title
  ..artist = artist
  ..album = album
  ..genre = genre
  ..year = year
  ..dateAdded = DateTime(2020);

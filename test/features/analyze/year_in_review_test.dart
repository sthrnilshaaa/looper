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

  group('YearInReview genres', () {
    test(
      'normalizes genre tags and uses matching local metadata as fallback',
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

        expect(parseYearReviewGenres(' Rock ; indie, ROCK / '), [
          'Rock',
          'indie',
        ]);
        expect(review.topGenres.map((genre) => genre.key), ['rock', 'indie']);
        expect(rock.totalListeningMs, 120000);
        expect(rock.playCredit, closeTo(2, 0.000001));
        expect(rock.share, closeTo(0.8, 0.000001));
        // Preview ordering prefers the track heard on more separate plays.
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

    test(
      'skips missing preview candidates and retains available fallbacks',
      () async {
        final missing = _song(
          id: 1,
          path: '/missing.mp3',
          title: 'Missing',
          artist: 'Artist',
          album: 'Album',
        );
        final available = _song(
          id: 2,
          path: '/available.mp3',
          title: 'Available',
          artist: 'Artist',
          album: 'Album',
        );

        final candidates = await availableGenrePreviewSongs([
          missing,
          available,
        ], isAvailable: (path) async => path == available.path);

        expect(candidates, [available]);
      },
    );
  });

  group('ListeningAge', () {
    test('calculates a duration-weighted release age from distinct tracks', () {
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
      expect(review.listeningAge?.eraDecade, 2000);
      expect(review.listeningAge?.distinctTrackCount, 2);
    });

    test('omits the age if fewer than two valid local release years match', () {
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
    });
  });

  group('SoundStatus and yearbook title', () {
    test(
      'combines peak listening period, genre, repeats, and title inputs',
      () {
        final repeatedEvents = [
          _event(
            id: 1,
            title: 'Looped Track',
            artist: 'Artist',
            genre: 'indie',
            listenedMs: 120000,
            playedAt: DateTime(2025, 6, 1, 23),
          ),
          _event(
            id: 2,
            title: 'Looped Track',
            artist: 'Artist',
            genre: 'indie',
            listenedMs: 120000,
            playedAt: DateTime(2025, 6, 2, 22),
          ),
        ];
        final review = YearInReview.fromEvents(
          year: 2025,
          events: repeatedEvents,
        );

        expect(review.soundStatus?.peakPeriod, ListeningPeriod.lateNight);
        expect(review.soundStatus?.repeatRatio, 0.5);
        expect(review.soundStatus?.genre, 'indie');
        expect(review.bookTitle?.year, 2025);
        expect(review.bookTitle?.genre, 'indie');
        expect(review.bookTitle?.peakPeriod, ListeningPeriod.lateNight);
      },
    );

    test(
      'classifies all dayparts and uses play starts when durations are zero',
      () {
        final cases = {
          6: ListeningPeriod.morning,
          13: ListeningPeriod.afternoon,
          18: ListeningPeriod.evening,
          22: ListeningPeriod.lateNight,
        };
        for (final entry in cases.entries) {
          final status = deriveSoundStatus(
            events: [
              _event(
                id: entry.key,
                title: 'Track ${entry.key}',
                playedAt: DateTime(2025, 4, 1, entry.key),
              ),
            ],
          )!;
          expect(status.peakPeriod, entry.value);
          expect(status.repeatRatio, 0);
        }

        final repeatStatus = deriveSoundStatus(
          events: [
            _event(id: 10, title: 'Repeat', playedAt: DateTime(2025, 4, 1, 14)),
            _event(id: 11, title: 'Repeat', playedAt: DateTime(2025, 4, 2, 14)),
          ],
        )!;
        expect(repeatStatus.peakPeriod, ListeningPeriod.afternoon);
        expect(repeatStatus.repeatRatio, 0.5);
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
  ..playedAt = playedAt;

Song _song({
  required int id,
  required String path,
  required String title,
  String? artist,
  String? album,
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

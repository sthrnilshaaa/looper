import 'dart:convert';

import 'package:looper_player/features/library/domain/models/models.dart';

/// Year-scoped listening totals derived from play history.
class YearInReview {
  const YearInReview({
    required this.year,
    required this.introTrack,
    required this.playCount,
    required this.totalListeningMs,
    required this.topTracks,
    required this.topArtists,
    required this.topAlbums,
    required this.topGenres,
    required this.months,
    required this.listeningAge,
    required this.soundStatus,
    required this.bookTitle,
  });

  final int year;
  final YearIntroTrack? introTrack;
  final int playCount;
  final int totalListeningMs;
  final List<YearTrackRanking> topTracks;
  final List<YearArtistRanking> topArtists;
  final List<YearAlbumRanking> topAlbums;
  final List<YearGenreRanking> topGenres;
  final List<YearMonthReview> months;
  final ListeningAge? listeningAge;
  final YearSoundStatus? soundStatus;
  final YearBookTitle? bookTitle;

  bool get hasEvents => playCount > 0;

  factory YearInReview.fromEvents({
    required int year,
    required Iterable<PlayEvent> events,
    Iterable<Song> localSongs = const [],
    int? currentYear,
  }) {
    final yearStart = DateTime(year);
    final nextYearStart = DateTime(year + 1);
    final eventsById = <int, PlayEvent>{};
    for (final event in events) {
      if (event.playedAt.isBefore(yearStart) ||
          !event.playedAt.isBefore(nextYearStart)) {
        continue;
      }
      eventsById.putIfAbsent(event.id, () => event);
    }

    final yearEvents = eventsById.values.toList()
      ..sort((a, b) {
        final byTime = a.playedAt.compareTo(b.playedAt);
        return byTime != 0 ? byTime : a.id.compareTo(b.id);
      });
    final trackTotals = <String, _TrackTotals>{};
    final artistTotals = <String, _ArtistTotals>{};
    final albumTotals = <String, _AlbumTotals>{};
    final genreTotals = <String, _GenreTotals>{};
    final monthTotals = List.generate(12, (index) => _MonthTotals(index + 1));
    final localSongList = localSongs.toList(growable: false);
    final songsByTrackKey = <String, List<Song>>{};
    for (final song in localSongList) {
      songsByTrackKey.putIfAbsent(_songTrackKey(song), () => []).add(song);
    }
    var totalListeningMs = 0;

    for (final event in yearEvents) {
      final listenedMs = event.listenedMs < 0 ? 0 : event.listenedMs;
      totalListeningMs += listenedMs;
      final month = monthTotals[event.playedAt.toLocal().month - 1];
      month.playCount++;
      month.totalListeningMs += listenedMs;

      final trackKey = _trackKey(
        title: event.songTitle,
        artist: event.artist,
        album: event.album,
      );
      trackTotals
          .putIfAbsent(
            trackKey,
            () => _TrackTotals(
              key: trackKey,
              title: event.songTitle,
              artist: event.artist,
              album: event.album,
            ),
          )
          .add(listenedMs);
      month.tracks
          .putIfAbsent(
            trackKey,
            () => _TrackTotals(
              key: trackKey,
              title: event.songTitle,
              artist: event.artist,
              album: event.album,
            ),
          )
          .add(listenedMs);

      final localTrackMatches = songsByTrackKey[trackKey] ?? const <Song>[];
      final genres = parseYearReviewGenres(
        _eventGenre(event.genre, localTrackMatches),
      );
      if (genres.isNotEmpty) {
        final baseDuration = listenedMs ~/ genres.length;
        final remainder = listenedMs % genres.length;
        final playCredit = 1 / genres.length;
        for (var index = 0; index < genres.length; index++) {
          final name = genres[index];
          final key = _normalize(name);
          genreTotals
              .putIfAbsent(key, () => _GenreTotals(key: key, name: name))
              .add(
                durationMs: baseDuration + (index < remainder ? 1 : 0),
                playCredit: playCredit,
                trackKey: trackKey,
                trackTitle: event.songTitle,
                localSongs: localTrackMatches,
              );
        }
      }

      final artist = event.artist?.trim();
      if (artist != null && artist.isNotEmpty) {
        final artistKey = _normalize(artist);
        artistTotals
            .putIfAbsent(
              artistKey,
              () => _ArtistTotals(key: artistKey, name: artist),
            )
            .add(listenedMs);
        month.artists
            .putIfAbsent(
              artistKey,
              () => _ArtistTotals(key: artistKey, name: artist),
            )
            .add(listenedMs);
      }

      final albumKey = _albumKey(event.album, event.artist);
      albumTotals
          .putIfAbsent(
            albumKey,
            () => _AlbumTotals(
              key: albumKey,
              album: event.album,
              artist: event.artist,
            ),
          )
          .add(listenedMs);
      month.albums
          .putIfAbsent(
            albumKey,
            () => _AlbumTotals(
              key: albumKey,
              album: event.album,
              artist: event.artist,
            ),
          )
          .add(listenedMs);
    }

    final intro = yearEvents.isEmpty ? null : yearEvents.first;
    final topGenres = _rankGenres(
      genreTotals.values,
      shareOfMs: totalListeningMs,
    );
    final listeningAge = calculateListeningAge(
      events: yearEvents,
      localSongs: localSongList,
      currentYear: currentYear ?? DateTime.now().year,
    );
    final soundStatus = deriveSoundStatus(
      events: yearEvents,
      topGenre: topGenres.isEmpty ? null : topGenres.first.name,
    );
    return YearInReview(
      year: year,
      introTrack: intro == null
          ? null
          : YearIntroTrack(
              title: intro.songTitle,
              artist: intro.artist,
              album: intro.album,
              timestamp: intro.playedAt,
            ),
      playCount: yearEvents.length,
      totalListeningMs: totalListeningMs,
      topTracks: _rankTracks(trackTotals.values),
      topArtists: _rankArtists(
        artistTotals.values,
        shareOfMs: totalListeningMs,
      ),
      topAlbums: _rankAlbums(albumTotals.values),
      topGenres: topGenres,
      months: [
        for (final month in monthTotals)
          YearMonthReview(
            month: month.month,
            playCount: month.playCount,
            totalListeningMs: month.totalListeningMs,
            topTracks: _rankTracks(month.tracks.values, limit: 3),
            topArtists: _rankArtists(
              month.artists.values,
              limit: 3,
              shareOfMs: month.totalListeningMs,
            ),
            topAlbums: _rankAlbums(month.albums.values, limit: 3),
          ),
      ],
      listeningAge: listeningAge,
      soundStatus: soundStatus,
      bookTitle: yearEvents.isEmpty
          ? null
          : YearBookTitle(
              year: year,
              genre: topGenres.isEmpty ? null : topGenres.first.name,
              eraDecade: listeningAge?.eraDecade,
              peakPeriod: soundStatus?.peakPeriod,
            ),
    );
  }
}

class YearIntroTrack {
  const YearIntroTrack({
    required this.title,
    required this.artist,
    required this.album,
    required this.timestamp,
  });

  final String title;
  final String? artist;
  final String? album;
  final DateTime timestamp;
}

class YearTrackRanking {
  const YearTrackRanking({
    required this.key,
    required this.title,
    required this.artist,
    required this.album,
    required this.playCount,
    required this.totalListeningMs,
    required this.share,
  });

  final String key;
  final String title;
  final String? artist;
  final String? album;
  final int playCount;
  final int totalListeningMs;
  final double share;
}

class YearArtistRanking {
  const YearArtistRanking({
    required this.key,
    required this.name,
    required this.playCount,
    required this.totalListeningMs,
    required this.share,
  });

  final String key;
  final String name;
  final int playCount;
  final int totalListeningMs;
  final double share;
}

class YearAlbumRanking {
  const YearAlbumRanking({
    required this.key,
    required this.album,
    required this.artist,
    required this.playCount,
    required this.totalListeningMs,
    required this.share,
  });

  final String key;
  final String? album;
  final String? artist;
  final int playCount;
  final int totalListeningMs;
  final double share;
}

class YearGenreRanking {
  const YearGenreRanking({
    required this.key,
    required this.name,
    required this.totalListeningMs,
    required this.playCredit,
    required this.share,
    required this.previewCandidates,
  });

  final String key;
  final String name;
  final int totalListeningMs;
  final double playCredit;
  final double share;
  final List<Song> previewCandidates;
}

class ListeningAge {
  const ListeningAge({
    required this.averageReleaseYear,
    required this.distinctTrackCount,
    required this.eraDecade,
  });

  final double averageReleaseYear;
  final int distinctTrackCount;
  final int eraDecade;
}

enum ListeningPeriod { morning, afternoon, evening, lateNight }

class YearSoundStatus {
  const YearSoundStatus({
    required this.peakPeriod,
    required this.repeatRatio,
    required this.genre,
  });

  final ListeningPeriod peakPeriod;
  final double repeatRatio;
  final String? genre;
}

class YearBookTitle {
  const YearBookTitle({
    required this.year,
    required this.genre,
    required this.eraDecade,
    required this.peakPeriod,
  });

  final int year;
  final String? genre;
  final int? eraDecade;
  final ListeningPeriod? peakPeriod;
}

class YearMonthReview {
  const YearMonthReview({
    required this.month,
    required this.playCount,
    required this.totalListeningMs,
    required this.topTracks,
    required this.topArtists,
    required this.topAlbums,
  });

  final int month;
  final int playCount;
  final int totalListeningMs;
  final List<YearTrackRanking> topTracks;
  final List<YearArtistRanking> topArtists;
  final List<YearAlbumRanking> topAlbums;
}

class YearInReviewComparison {
  const YearInReviewComparison({
    required this.year,
    required this.previousYear,
    required this.totalListeningDeltaMs,
    required this.sharedTopTrackKeys,
    required this.sharedTopArtistKeys,
    required this.newTopTrackTitles,
    required this.newTopArtistNames,
    required this.hasPreviousYearData,
  });

  final int year;
  final int previousYear;
  final int totalListeningDeltaMs;
  final Set<String> sharedTopTrackKeys;
  final Set<String> sharedTopArtistKeys;
  final List<String> newTopTrackTitles;
  final List<String> newTopArtistNames;
  final bool hasPreviousYearData;

  factory YearInReviewComparison.between(
    YearInReview current,
    YearInReview previous,
  ) {
    final previousTrackKeys = previous.topTracks
        .map((item) => item.key)
        .toSet();
    final previousArtistKeys = previous.topArtists
        .map((item) => item.key)
        .toSet();
    final currentTrackKeys = current.topTracks.map((item) => item.key).toSet();
    final currentArtistKeys = current.topArtists
        .map((item) => item.key)
        .toSet();

    return YearInReviewComparison(
      year: current.year,
      previousYear: previous.year,
      totalListeningDeltaMs:
          current.totalListeningMs - previous.totalListeningMs,
      sharedTopTrackKeys: currentTrackKeys.intersection(previousTrackKeys),
      sharedTopArtistKeys: currentArtistKeys.intersection(previousArtistKeys),
      newTopTrackTitles: [
        for (final track in current.topTracks)
          if (!previousTrackKeys.contains(track.key)) track.title,
      ],
      newTopArtistNames: [
        for (final artist in current.topArtists)
          if (!previousArtistKeys.contains(artist.key)) artist.name,
      ],
      hasPreviousYearData: previous.hasEvents,
    );
  }
}

class _MonthTotals {
  _MonthTotals(this.month);

  final int month;
  int playCount = 0;
  int totalListeningMs = 0;
  final Map<String, _TrackTotals> tracks = {};
  final Map<String, _ArtistTotals> artists = {};
  final Map<String, _AlbumTotals> albums = {};
}

class _TrackTotals {
  _TrackTotals({
    required this.key,
    required this.title,
    required this.artist,
    required this.album,
  });

  final String key;
  final String title;
  final String? artist;
  final String? album;
  int playCount = 0;
  int totalListeningMs = 0;

  void add(int listenedMs) {
    playCount++;
    totalListeningMs += listenedMs;
  }
}

class _ArtistTotals {
  _ArtistTotals({required this.key, required this.name});

  final String key;
  final String name;
  int playCount = 0;
  int totalListeningMs = 0;

  void add(int listenedMs) {
    playCount++;
    totalListeningMs += listenedMs;
  }
}

class _AlbumTotals {
  _AlbumTotals({required this.key, required this.album, required this.artist});

  final String key;
  final String? album;
  final String? artist;
  int playCount = 0;
  int totalListeningMs = 0;

  void add(int listenedMs) {
    playCount++;
    totalListeningMs += listenedMs;
  }
}

class _GenreTotals {
  _GenreTotals({required this.key, required this.name});

  final String key;
  final String name;
  int totalListeningMs = 0;
  double playCredit = 0;
  final Map<String, _GenreTrackTotals> tracks = {};

  void add({
    required int durationMs,
    required double playCredit,
    required String trackKey,
    required String trackTitle,
    required List<Song> localSongs,
  }) {
    totalListeningMs += durationMs;
    this.playCredit += playCredit;
    tracks
        .putIfAbsent(trackKey, () => _GenreTrackTotals(title: trackTitle))
        .add(durationMs, localSongs);
  }

  List<Song> sortedPreviewCandidates() {
    final orderedTracks = tracks.values.toList()
      ..sort((a, b) {
        final byPlays = b.playCount.compareTo(a.playCount);
        if (byPlays != 0) return byPlays;
        final byDuration = b.totalListeningMs.compareTo(a.totalListeningMs);
        return byDuration != 0 ? byDuration : a.title.compareTo(b.title);
      });
    final songs = <Song>[];
    final seenPaths = <String>{};
    for (final track in orderedTracks) {
      for (final song in track.localSongs.values) {
        if (song.path.trim().isNotEmpty && seenPaths.add(song.path)) {
          songs.add(song);
        }
      }
    }
    return songs;
  }
}

class _GenreTrackTotals {
  _GenreTrackTotals({required this.title});

  final String title;
  int playCount = 0;
  int totalListeningMs = 0;
  final Map<String, Song> localSongs = {};

  void add(int durationMs, List<Song> candidates) {
    playCount++;
    totalListeningMs += durationMs;
    for (final song in candidates) {
      localSongs.putIfAbsent(song.path, () => song);
    }
  }
}

List<YearTrackRanking> _rankTracks(
  Iterable<_TrackTotals> totals, {
  int limit = 5,
}) {
  final items = totals.toList()
    ..sort((a, b) {
      final byTime = b.totalListeningMs.compareTo(a.totalListeningMs);
      if (byTime != 0) return byTime;
      final byPlays = b.playCount.compareTo(a.playCount);
      return byPlays != 0 ? byPlays : a.title.compareTo(b.title);
    });
  final totalListeningMs = items.fold<int>(
    0,
    (total, item) => total + item.totalListeningMs,
  );
  return [
    for (final item in items.take(limit))
      YearTrackRanking(
        key: item.key,
        title: item.title,
        artist: item.artist,
        album: item.album,
        playCount: item.playCount,
        totalListeningMs: item.totalListeningMs,
        share: totalListeningMs == 0
            ? 0
            : item.totalListeningMs / totalListeningMs,
      ),
  ];
}

List<YearArtistRanking> _rankArtists(
  Iterable<_ArtistTotals> totals, {
  int limit = 5,
  int? shareOfMs,
}) {
  final items = totals.toList()
    ..sort((a, b) {
      final byTime = b.totalListeningMs.compareTo(a.totalListeningMs);
      return byTime != 0 ? byTime : a.name.compareTo(b.name);
    });
  final totalListeningMs =
      shareOfMs ??
      items.fold<int>(0, (total, item) => total + item.totalListeningMs);
  return [
    for (final item in items.take(limit))
      YearArtistRanking(
        key: item.key,
        name: item.name,
        playCount: item.playCount,
        totalListeningMs: item.totalListeningMs,
        share: totalListeningMs == 0
            ? 0
            : item.totalListeningMs / totalListeningMs,
      ),
  ];
}

List<YearAlbumRanking> _rankAlbums(
  Iterable<_AlbumTotals> totals, {
  int limit = 5,
}) {
  final items = totals.toList()
    ..sort((a, b) {
      final byTime = b.totalListeningMs.compareTo(a.totalListeningMs);
      if (byTime != 0) return byTime;
      final byPlays = b.playCount.compareTo(a.playCount);
      return byPlays != 0 ? byPlays : (a.album ?? '').compareTo(b.album ?? '');
    });
  final totalListeningMs = items.fold<int>(
    0,
    (total, item) => total + item.totalListeningMs,
  );
  return [
    for (final item in items.take(limit))
      YearAlbumRanking(
        key: item.key,
        album: item.album,
        artist: item.artist,
        playCount: item.playCount,
        totalListeningMs: item.totalListeningMs,
        share: totalListeningMs == 0
            ? 0
            : item.totalListeningMs / totalListeningMs,
      ),
  ];
}

List<YearGenreRanking> _rankGenres(
  Iterable<_GenreTotals> totals, {
  required int shareOfMs,
  int limit = 5,
}) {
  final items = totals.toList()
    ..sort((a, b) {
      final byDuration = b.totalListeningMs.compareTo(a.totalListeningMs);
      if (byDuration != 0) return byDuration;
      final byCredit = b.playCredit.compareTo(a.playCredit);
      return byCredit != 0 ? byCredit : a.name.compareTo(b.name);
    });
  return [
    for (final item in items.take(limit))
      YearGenreRanking(
        key: item.key,
        name: item.name,
        totalListeningMs: item.totalListeningMs,
        playCredit: item.playCredit,
        share: shareOfMs == 0 ? 0 : item.totalListeningMs / shareOfMs,
        previewCandidates: item.sortedPreviewCandidates(),
      ),
  ];
}

String _trackKey({
  required String title,
  required String? artist,
  required String? album,
}) => jsonEncode([
  _normalize(title),
  _normalize(artist ?? ''),
  _normalize(album ?? ''),
]);

String _albumKey(String? album, String? artist) =>
    jsonEncode([_normalize(album ?? ''), _normalize(artist ?? '')]);

String _normalize(String value) => value.trim().toLowerCase();

/// Split and normalize common multi-genre tags, retaining the first display
/// spelling for each case-insensitive genre.
List<String> parseYearReviewGenres(String? rawGenre) {
  if (rawGenre == null || rawGenre.trim().isEmpty) return const [];
  final result = <String>[];
  final seen = <String>{};
  for (final value in rawGenre.split(RegExp(r'[;,/]'))) {
    final name = value.trim();
    if (name.isNotEmpty && seen.add(_normalize(name))) result.add(name);
  }
  return result;
}

/// Return only local preview candidates that are currently available.
/// Playback can still fail after this check, so callers may attempt each
/// returned song in order.
Future<List<Song>> availableGenrePreviewSongs(
  Iterable<Song> candidates, {
  required Future<bool> Function(String path) isAvailable,
}) async {
  final available = <Song>[];
  for (final song in candidates) {
    if (song.path.trim().isNotEmpty && await isAvailable(song.path)) {
      available.add(song);
    }
  }
  return available;
}

String? _eventGenre(String? eventGenre, List<Song> localSongs) {
  if (parseYearReviewGenres(eventGenre).isNotEmpty) return eventGenre;
  final genres = <String>[];
  final seen = <String>{};
  for (final song in localSongs) {
    final genre = song.genre?.trim();
    if (genre != null && genre.isNotEmpty && seen.add(_normalize(genre))) {
      genres.add(genre);
    }
  }
  return genres.isEmpty ? null : genres.join('; ');
}

String _songTrackKey(Song song) =>
    _trackKey(title: song.title, artist: song.artist, album: song.album);

String _eventTrackKey(PlayEvent event) =>
    _trackKey(title: event.songTitle, artist: event.artist, album: event.album);

/// Average release year weighted by actual listening duration across distinct
/// local tracks. A single tagged track is not enough to infer a listening age.
ListeningAge? calculateListeningAge({
  required Iterable<PlayEvent> events,
  required Iterable<Song> localSongs,
  required int currentYear,
}) {
  final yearsByTrack = <String, int>{};
  final orderedSongs = localSongs.toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final song in orderedSongs) {
    final releaseYear = song.year;
    if (releaseYear == null ||
        releaseYear < 1900 ||
        releaseYear > currentYear) {
      continue;
    }
    yearsByTrack.putIfAbsent(_songTrackKey(song), () => releaseYear);
  }

  final distinctTracks = <String>{};
  var weightedYearSum = 0.0;
  var totalWeight = 0;
  for (final event in events) {
    final key = _eventTrackKey(event);
    final releaseYear = yearsByTrack[key];
    final durationMs = event.listenedMs < 0 ? 0 : event.listenedMs;
    if (releaseYear == null || durationMs == 0) continue;
    distinctTracks.add(key);
    weightedYearSum += releaseYear * durationMs;
    totalWeight += durationMs;
  }
  if (distinctTracks.length < 2 || totalWeight == 0) return null;

  final average = weightedYearSum / totalWeight;
  return ListeningAge(
    averageReleaseYear: average,
    distinctTrackCount: distinctTracks.length,
    eraDecade: average.floor() ~/ 10 * 10,
  );
}

YearSoundStatus? deriveSoundStatus({
  required Iterable<PlayEvent> events,
  String? topGenre,
}) {
  final eventList = events.toList(growable: false);
  if (eventList.isEmpty) return null;
  final durationByPeriod = List<int>.filled(ListeningPeriod.values.length, 0);
  final playsByPeriod = List<int>.filled(ListeningPeriod.values.length, 0);
  final playsByTrack = <String, int>{};
  var totalDuration = 0;

  for (final event in eventList) {
    final period = _periodForHour(event.playedAt.toLocal().hour);
    playsByPeriod[period.index]++;
    final durationMs = event.listenedMs < 0 ? 0 : event.listenedMs;
    durationByPeriod[period.index] += durationMs;
    totalDuration += durationMs;
    final trackKey = _eventTrackKey(event);
    playsByTrack[trackKey] = (playsByTrack[trackKey] ?? 0) + 1;
  }

  final weights = totalDuration > 0 ? durationByPeriod : playsByPeriod;
  var peakIndex = 0;
  for (var index = 1; index < weights.length; index++) {
    if (weights[index] > weights[peakIndex]) peakIndex = index;
  }
  final repeatedPlays = playsByTrack.values.fold<int>(
    0,
    (total, count) => total + (count > 1 ? count - 1 : 0),
  );
  return YearSoundStatus(
    peakPeriod: ListeningPeriod.values[peakIndex],
    repeatRatio: repeatedPlays / eventList.length,
    genre: topGenre?.trim().isEmpty == true ? null : topGenre?.trim(),
  );
}

ListeningPeriod _periodForHour(int hour) {
  if (hour >= 5 && hour < 12) return ListeningPeriod.morning;
  if (hour >= 12 && hour < 17) return ListeningPeriod.afternoon;
  if (hour >= 17 && hour < 21) return ListeningPeriod.evening;
  return ListeningPeriod.lateNight;
}

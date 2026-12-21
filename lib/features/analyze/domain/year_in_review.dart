import 'dart:convert';

import 'package:looper_player/features/analyze/data/analytics_sync_format.dart';
import 'package:looper_player/features/library/domain/models/models.dart';

/// Pure year-scoped analytics derived from durable play-event history.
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
  final String? bookTitle;

  bool get hasEvents => playCount > 0;
  double get totalListeningMinutes => totalListeningMs / 60000;

  factory YearInReview.fromEvents({
    required int year,
    required Iterable<PlayEvent> events,
    Iterable<Song> localSongs = const [],
    int? currentYear,
  }) {
    final yearStart = DateTime(year);
    final nextYearStart = DateTime(year + 1);
    final uniqueEvents = <PlayEvent>[];
    final seenKeys = <String>{};
    var fallbackIndex = 0;
    for (final event in events) {
      final inYear =
          !event.playedAt.isBefore(yearStart) &&
          event.playedAt.isBefore(nextYearStart);
      if (!inYear) continue;

      final key = event.syncEventKey ?? 'local:${event.id}:${fallbackIndex++}';
      if (seenKeys.add(key)) uniqueEvents.add(event);
    }

    uniqueEvents.sort((a, b) {
      final byTime = a.playedAt.compareTo(b.playedAt);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });

    final monthBuilders = List.generate(
      12,
      (index) => _MonthBuilder(index + 1),
    );
    final tracks = <String, _TrackBuilder>{};
    final artists = <String, _ArtistBuilder>{};
    final albums = <String, _AlbumBuilder>{};
    final genres = <String, _GenreBuilder>{};
    final localSongList = localSongs.toList(growable: false);
    final songsByTrackKey = <String, List<Song>>{};
    for (final song in localSongList) {
      songsByTrackKey
          .putIfAbsent(_songTrackKey(song), () => <Song>[])
          .add(song);
    }
    var totalListeningMs = 0;

    for (final event in uniqueEvents) {
      final durationMs = event.listenedMs < 0 ? 0 : event.listenedMs;
      totalListeningMs += durationMs;
      final localPlayedAt = event.playedAt.toLocal();
      final month = monthBuilders[localPlayedAt.month - 1];
      month.playCount++;
      month.totalListeningMs += durationMs;

      final track = AnalyticsTrack(
        title: event.songTitle,
        artist: event.artist,
        album: event.album,
        durationMs: event.durationMs,
      );
      final trackBuilder = tracks.putIfAbsent(
        track.canonicalKey,
        () => _TrackBuilder(
          key: track.canonicalKey,
          title: event.songTitle,
          artist: event.artist,
          album: event.album,
        ),
      );
      trackBuilder.add(durationMs);
      final localTrackMatches =
          songsByTrackKey[track.canonicalKey] ?? const <Song>[];
      final genreValue = _eventGenre(event.genre, localTrackMatches);
      final parsedGenres = parseAnalyticsGenres(genreValue);
      if (parsedGenres.isNotEmpty) {
        final baseDuration = durationMs ~/ parsedGenres.length;
        final remainder = durationMs % parsedGenres.length;
        final playCredit = 1 / parsedGenres.length;
        for (var index = 0; index < parsedGenres.length; index++) {
          final genreName = parsedGenres[index];
          final genreKey = normalizeAnalyticsMetadata(genreName);
          final creditedDuration = baseDuration + (index < remainder ? 1 : 0);
          final genreBuilder = genres.putIfAbsent(
            genreKey,
            () => _GenreBuilder(key: genreKey, name: genreName),
          );
          genreBuilder.add(
            durationMs: creditedDuration,
            playCredit: playCredit,
            trackKey: track.canonicalKey,
            trackTitle: event.songTitle,
            localSongs: localTrackMatches,
          );
        }
      }
      final monthTrack = month.tracks.putIfAbsent(
        track.canonicalKey,
        () => _TrackBuilder(
          key: track.canonicalKey,
          title: event.songTitle,
          artist: event.artist,
          album: event.album,
        ),
      );
      monthTrack.add(durationMs);

      final albumKey = _albumKey(event.album, event.artist);
      final albumBuilder = albums.putIfAbsent(
        albumKey,
        () => _AlbumBuilder(
          key: albumKey,
          album: event.album,
          artist: event.artist,
        ),
      );
      albumBuilder.add(durationMs);
      final monthAlbum = month.albums.putIfAbsent(
        albumKey,
        () => _AlbumBuilder(
          key: albumKey,
          album: event.album,
          artist: event.artist,
        ),
      );
      monthAlbum.add(durationMs);

      final parsedArtists = parseAnalyticsArtists(event.artist);
      if (parsedArtists.isNotEmpty) {
        final baseDuration = durationMs ~/ parsedArtists.length;
        final remainder = durationMs % parsedArtists.length;
        for (var index = 0; index < parsedArtists.length; index++) {
          final artistName = parsedArtists[index];
          final artistKey = normalizeAnalyticsMetadata(artistName);
          final creditedDuration = baseDuration + (index < remainder ? 1 : 0);
          final playCredit = 1 / parsedArtists.length;
          final artistBuilder = artists.putIfAbsent(
            artistKey,
            () => _ArtistBuilder(key: artistKey, name: artistName),
          );
          artistBuilder.add(creditedDuration, playCredit);
          month.artists
              .putIfAbsent(
                artistKey,
                () => _ArtistBuilder(key: artistKey, name: artistName),
              )
              .add(creditedDuration, playCredit);
        }
      }
    }

    final introEvent = uniqueEvents.isEmpty ? null : uniqueEvents.first;
    final rankedGenres = _rankGenres(
      genres.values,
      shareOfMs: totalListeningMs,
    );
    final listeningAge = calculateListeningAge(
      events: uniqueEvents,
      localSongs: localSongList,
      currentYear: currentYear ?? DateTime.now().year,
    );
    final soundStatus = deriveSoundStatus(
      events: uniqueEvents,
      topGenre: rankedGenres.isEmpty ? null : rankedGenres.first.name,
    );
    return YearInReview(
      year: year,
      introTrack: introEvent == null
          ? null
          : YearIntroTrack(
              title: introEvent.songTitle,
              artist: introEvent.artist,
              album: introEvent.album,
              timestamp: introEvent.playedAt,
            ),
      playCount: uniqueEvents.length,
      totalListeningMs: totalListeningMs,
      topTracks: _rankTracks(tracks.values),
      topArtists: _rankArtists(artists.values, shareOfMs: totalListeningMs),
      topAlbums: _rankAlbums(albums.values),
      topGenres: rankedGenres,
      months: [
        for (final month in monthBuilders)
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
      bookTitle: buildYearBookTitle(
        year: year,
        topGenre: rankedGenres.isEmpty ? null : rankedGenres.first.name,
        listeningAge: listeningAge,
        soundStatus: soundStatus,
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
    required this.totalListeningMs,
    required this.playCredit,
    required this.share,
  });

  final String key;
  final String name;
  final int totalListeningMs;
  final double playCredit;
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

  /// Local tracks in this genre, ordered by play count then listened time.
  /// The first available item is the preferred local preview target.
  final List<Song> previewCandidates;
}

class ListeningAge {
  const ListeningAge({
    required this.averageReleaseYear,
    required this.distinctTrackCount,
    required this.eraLabel,
    required this.eraTitle,
  });

  final double averageReleaseYear;
  final int distinctTrackCount;
  final String eraLabel;
  final String eraTitle;
}

enum ListeningPeriod {
  morning('Morning'),
  afternoon('Afternoon'),
  evening('Evening'),
  lateNight('Late-Night');

  const ListeningPeriod(this.label);

  final String label;
}

class YearSoundStatus {
  const YearSoundStatus({
    required this.peakPeriod,
    required this.repeatRatio,
    required this.label,
  });

  final ListeningPeriod peakPeriod;
  final double repeatRatio;
  final String label;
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

  double get totalListeningMinutes => totalListeningMs / 60000;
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

  double get totalListeningDeltaMinutes => totalListeningDeltaMs / 60000;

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

/// Splits common multi-artist tag forms while keeping each listening event's
/// duration and play credit conserved across its attributed artists.
List<String> parseAnalyticsArtists(String? rawArtist) {
  if (rawArtist == null || rawArtist.trim().isEmpty) return const [];
  final names = rawArtist
      .split(
        RegExp(
          r'\s*(?:,|;|/|&|\bfeaturing\b|\bfeat\b\.?|\bft\b\.?|\bwith\b)\s*',
          caseSensitive: false,
        ),
      )
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty);
  final result = <String>[];
  final seen = <String>{};
  for (final name in names) {
    if (seen.add(normalizeAnalyticsMetadata(name))) result.add(name);
  }
  return result;
}

/// Splits, trims, and case-insensitively deduplicates common genre tags.
List<String> parseAnalyticsGenres(String? rawGenre) {
  if (rawGenre == null || rawGenre.trim().isEmpty) return const [];
  final names = rawGenre
      .split(RegExp(r'[;,/]'))
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty);
  final result = <String>[];
  final seen = <String>{};
  for (final name in names) {
    if (seen.add(normalizeAnalyticsMetadata(name))) result.add(name);
  }
  return result;
}

String normalizeAnalyticsMetadata(String value) => value.trim().toLowerCase();

/// Computes the duration-weighted average release year for distinct local
/// tracks. At least two year-tagged tracks are required to avoid a misleading
/// label based on one recording.
ListeningAge? calculateListeningAge({
  required Iterable<PlayEvent> events,
  required Iterable<Song> localSongs,
  required int currentYear,
}) {
  final yearsByTrack = <String, int>{};
  final orderedSongs = localSongs.toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final song in orderedSongs) {
    final year = song.year;
    if (year == null || year < 1900 || year > currentYear) continue;
    yearsByTrack.putIfAbsent(_songTrackKey(song), () => year);
  }

  final weightedTracks = <String, int>{};
  var weightedYearSum = 0.0;
  var totalWeight = 0;
  for (final event in events) {
    final key = _eventTrackKey(event);
    final year = yearsByTrack[key];
    final durationMs = event.listenedMs < 0 ? 0 : event.listenedMs;
    if (year == null || durationMs == 0) continue;
    weightedTracks.putIfAbsent(key, () => year);
    weightedYearSum += year * durationMs;
    totalWeight += durationMs;
  }
  if (weightedTracks.length < 2 || totalWeight == 0) return null;

  final average = weightedYearSum / totalWeight;
  final decade = average.floor() ~/ 10 * 10;
  final eraTitle = _eraTitle(decade);
  return ListeningAge(
    averageReleaseYear: average,
    distinctTrackCount: weightedTracks.length,
    eraLabel: _eraLabel(decade),
    eraTitle: eraTitle,
  );
}

/// Chooses a peak listening period by listened duration, falling back to play
/// starts when all event durations are zero.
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
    final index = period.index;
    playsByPeriod[index]++;
    final durationMs = event.listenedMs < 0 ? 0 : event.listenedMs;
    durationByPeriod[index] += durationMs;
    totalDuration += durationMs;
    final key = _eventTrackKey(event);
    playsByTrack[key] = (playsByTrack[key] ?? 0) + 1;
  }

  final weights = totalDuration > 0 ? durationByPeriod : playsByPeriod;
  var peakIndex = 0;
  for (var index = 1; index < weights.length; index++) {
    if (weights[index] > weights[peakIndex]) peakIndex = index;
  }
  final repeatedPlays = playsByTrack.values.fold<int>(
    0,
    (sum, count) => sum + (count > 1 ? count - 1 : 0),
  );
  final repeatRatio = repeatedPlays / eventList.length;
  final period = ListeningPeriod.values[peakIndex];
  final normalizedGenre = topGenre?.trim();
  final label = normalizedGenre != null && normalizedGenre.isNotEmpty
      ? '${period.label} ${_capitalize(normalizedGenre)} '
            '${repeatRatio >= 0.35 ? 'Looper' : 'Explorer'}'
      : '${period.label} '
            '${repeatRatio >= 0.35 ? 'Deep Diver' : 'Sound Seeker'}';
  return YearSoundStatus(
    peakPeriod: period,
    repeatRatio: repeatRatio,
    label: label,
  );
}

/// Builds a stable human-readable title without randomness or external data.
String buildYearBookTitle({
  required int year,
  required String? topGenre,
  required ListeningAge? listeningAge,
  required YearSoundStatus? soundStatus,
}) {
  final subject = topGenre != null && topGenre.trim().isNotEmpty
      ? _capitalize(topGenre.trim())
      : listeningAge?.eraTitle ?? 'Listening';
  final period = soundStatus?.peakPeriod.label;
  if (period == null && subject == 'Listening') {
    return '$year: Listening Chapters';
  }
  return period == null
      ? '$year: $subject Listening Chapters'
      : '$year: $period $subject Chapters';
}

ListeningPeriod _periodForHour(int hour) {
  if (hour >= 5 && hour < 12) return ListeningPeriod.morning;
  if (hour >= 12 && hour < 17) return ListeningPeriod.afternoon;
  if (hour >= 17 && hour < 21) return ListeningPeriod.evening;
  return ListeningPeriod.lateNight;
}

String _eraTitle(int decade) {
  if (decade >= 2000) return '${decade}s';
  if (decade >= 1970) return '${(decade % 100).toString().padLeft(2, '0')}s';
  return '${decade}s';
}

String _eraLabel(int decade) {
  if (decade >= 2010) return '${decade}s Kid';
  if (decade >= 1990) {
    return '${(decade % 100).toString().padLeft(2, '0')}s Crate Digger';
  }
  if (decade >= 1970) {
    return '${(decade % 100).toString().padLeft(2, '0')}s Time Traveler';
  }
  return '${decade}s Archivist';
}

String _capitalize(String value) =>
    value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

String _albumKey(String? album, String? artist) => jsonEncode([
  normalizeAnalyticsMetadata(album ?? ''),
  normalizeAnalyticsMetadata(artist ?? ''),
]);

String _eventTrackKey(PlayEvent event) => AnalyticsTrack(
  title: event.songTitle,
  artist: event.artist,
  album: event.album,
  durationMs: event.durationMs,
).canonicalKey;

String _songTrackKey(Song song) => AnalyticsTrack(
  title: song.title,
  artist: song.artist,
  album: song.album,
  durationMs: song.duration,
).canonicalKey;

String? _eventGenre(String? eventGenre, List<Song> localSongs) {
  if (eventGenre != null && eventGenre.trim().isNotEmpty) return eventGenre;
  final genres = localSongs
      .map((song) => song.genre)
      .whereType<String>()
      .map((genre) => genre.trim())
      .where((genre) => genre.isNotEmpty)
      .toSet();
  return genres.isEmpty ? null : genres.join('; ');
}

List<YearGenreRanking> _rankGenres(
  Iterable<_GenreBuilder> builders, {
  required int shareOfMs,
  int limit = 5,
}) {
  final items = builders.toList()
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

List<YearTrackRanking> _rankTracks(
  Iterable<_TrackBuilder> builders, {
  int limit = 5,
}) {
  final items = builders.toList()
    ..sort((a, b) {
      final byDuration = b.totalListeningMs.compareTo(a.totalListeningMs);
      if (byDuration != 0) return byDuration;
      final byPlays = b.playCount.compareTo(a.playCount);
      return byPlays != 0 ? byPlays : a.title.compareTo(b.title);
    });
  final total = items.fold<int>(0, (sum, item) => sum + item.totalListeningMs);
  return [
    for (final item in items.take(limit))
      YearTrackRanking(
        key: item.key,
        title: item.title,
        artist: item.artist,
        album: item.album,
        playCount: item.playCount,
        totalListeningMs: item.totalListeningMs,
        share: total == 0 ? 0 : item.totalListeningMs / total,
      ),
  ];
}

List<YearArtistRanking> _rankArtists(
  Iterable<_ArtistBuilder> builders, {
  int limit = 5,
  int? shareOfMs,
}) {
  final items = builders.toList()
    ..sort((a, b) {
      final byDuration = b.totalListeningMs.compareTo(a.totalListeningMs);
      return byDuration != 0 ? byDuration : a.name.compareTo(b.name);
    });
  final total =
      shareOfMs ??
      items.fold<int>(0, (sum, item) => sum + item.totalListeningMs);
  return [
    for (final item in items.take(limit))
      YearArtistRanking(
        key: item.key,
        name: item.name,
        totalListeningMs: item.totalListeningMs,
        playCredit: item.playCredit,
        share: total == 0 ? 0 : item.totalListeningMs / total,
      ),
  ];
}

List<YearAlbumRanking> _rankAlbums(
  Iterable<_AlbumBuilder> builders, {
  int limit = 5,
}) {
  final items = builders.toList()
    ..sort((a, b) {
      final byDuration = b.totalListeningMs.compareTo(a.totalListeningMs);
      if (byDuration != 0) return byDuration;
      final byPlays = b.playCount.compareTo(a.playCount);
      return byPlays != 0 ? byPlays : (a.album ?? '').compareTo(b.album ?? '');
    });
  final total = items.fold<int>(0, (sum, item) => sum + item.totalListeningMs);
  return [
    for (final item in items.take(limit))
      YearAlbumRanking(
        key: item.key,
        album: item.album,
        artist: item.artist,
        playCount: item.playCount,
        totalListeningMs: item.totalListeningMs,
        share: total == 0 ? 0 : item.totalListeningMs / total,
      ),
  ];
}

class _MonthBuilder {
  _MonthBuilder(this.month);

  final int month;
  int playCount = 0;
  int totalListeningMs = 0;
  final Map<String, _TrackBuilder> tracks = {};
  final Map<String, _ArtistBuilder> artists = {};
  final Map<String, _AlbumBuilder> albums = {};
}

class _GenreBuilder {
  _GenreBuilder({required this.key, required this.name});

  final String key;
  final String name;
  int totalListeningMs = 0;
  double playCredit = 0;
  final Map<String, _GenreTrackBuilder> tracks = {};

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
        .putIfAbsent(trackKey, () => _GenreTrackBuilder(title: trackTitle))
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

class _GenreTrackBuilder {
  _GenreTrackBuilder({required this.title});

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

class _TrackBuilder {
  _TrackBuilder({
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

  void add(int durationMs) {
    playCount++;
    totalListeningMs += durationMs;
  }
}

class _ArtistBuilder {
  _ArtistBuilder({required this.key, required this.name});

  final String key;
  final String name;
  int totalListeningMs = 0;
  double playCredit = 0;

  void add(int durationMs, double playCredit) {
    totalListeningMs += durationMs;
    this.playCredit += playCredit;
  }
}

class _AlbumBuilder {
  _AlbumBuilder({required this.key, required this.album, required this.artist});

  final String key;
  final String? album;
  final String? artist;
  int playCount = 0;
  int totalListeningMs = 0;

  void add(int durationMs) {
    playCount++;
    totalListeningMs += durationMs;
  }
}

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
    required this.months,
  });

  final int year;
  final YearIntroTrack? introTrack;
  final int playCount;
  final int totalListeningMs;
  final List<YearTrackRanking> topTracks;
  final List<YearArtistRanking> topArtists;
  final List<YearAlbumRanking> topAlbums;
  final List<YearMonthReview> months;

  bool get hasEvents => playCount > 0;

  factory YearInReview.fromEvents({
    required int year,
    required Iterable<PlayEvent> events,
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
    final monthTotals = List.generate(12, (index) => _MonthTotals(index + 1));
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

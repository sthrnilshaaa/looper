import 'package:flutter/material.dart';
import 'package:looper_player/features/library/domain/models/models.dart';

/// A coarse bucket of the day, used to group [PlayEvent]s for the "when do
/// you listen most" activity heatmap.
enum DayPart {
  morning, // 05:00 - 11:59
  afternoon, // 12:00 - 16:59
  evening, // 17:00 - 20:59
  night; // 21:00 - 04:59

  static DayPart fromHour(int hour) {
    if (hour >= 5 && hour < 12) return DayPart.morning;
    if (hour >= 12 && hour < 17) return DayPart.afternoon;
    if (hour >= 17 && hour < 21) return DayPart.evening;
    return DayPart.night;
  }

  String get label => switch (this) {
    DayPart.morning => 'Morning',
    DayPart.afternoon => 'Afternoon',
    DayPart.evening => 'Evening',
    DayPart.night => 'Night',
  };
}

/// A single ranked song entry in the "Top Songs" report.
class SongStat {
  final int rank;
  final Song song;
  final int playCount;

  /// Real time actually spent listening to this song ([Song.totalListenedMs]).
  final int listenedMs;

  /// How much the song was really listened to, measured in full plays - the
  /// ranking key (see [AnalyzeSnapshot.listenScore]).
  final double score;

  /// [score] relative to the #1 song, in [0, 1] — drives proportional bar
  /// widths in the ranked list.
  final double share;

  const SongStat({
    required this.rank,
    required this.song,
    required this.playCount,
    required this.share,
    this.listenedMs = 0,
    this.score = 0,
  });
}

/// A ranked artist entry, aggregated across every song credited to them.
class ArtistStat {
  final int rank;
  final String name;
  final int totalPlays;
  final int songCount;
  final String? imagePath;
  final String? imageUrl;
  final double share;

  const ArtistStat({
    required this.rank,
    required this.name,
    required this.totalPlays,
    required this.songCount,
    required this.share,
    this.imagePath,
    this.imageUrl,
  });
}

/// A ranked album entry, aggregated across its tracks.
class AlbumStat {
  final int rank;
  final String name;
  final String? artist;
  final int totalPlays;
  final int songCount;
  final String? artPath;
  final double share;

  const AlbumStat({
    required this.rank,
    required this.name,
    required this.totalPlays,
    required this.songCount,
    required this.share,
    this.artist,
    this.artPath,
  });
}

/// A genre slice for the donut breakdown, aggregated across its tracks.
class GenreStat {
  final String name;
  final int totalPlays;
  final int songCount;
  final double fraction; // share of listening across all genres, [0, 1]
  final Color color;

  const GenreStat({
    required this.name,
    required this.totalPlays,
    required this.songCount,
    required this.fraction,
    required this.color,
  });

  /// Slice colors by rank. A name hash (the old approach) often landed
  /// neighbouring slices on near-identical hues, which made the donut
  /// unreadable; a fixed, well-spread palette keeps every slice distinct.
  static const palette = [
    Color(0xFF7AA2FF), // blue
    Color(0xFFFF7A9C), // pink
    Color(0xFF5FD4A0), // green
    Color(0xFFFFC857), // amber
    Color(0xFFB18CFF), // violet
    Color(0xFF4FC9E0), // cyan
  ];

  static Color colorAt(int rank) => palette[rank % palette.length];
}

/// Play count for a single calendar day, used by the listening-trend chart.
class DailyCount {
  final DateTime date; // normalized to midnight, local time
  final int plays;

  const DailyCount({required this.date, required this.plays});
}

/// Play count for one (weekday, day-part) cell of the activity heatmap.
/// [weekday] follows [DateTime.weekday] (1 = Monday .. 7 = Sunday).
class DayPartCount {
  final int weekday;
  final DayPart part;
  final int plays;

  const DayPartCount({
    required this.weekday,
    required this.part,
    required this.plays,
  });
}

/// Current and longest run of consecutive calendar days with at least one
/// play, computed from the [PlayEvent] log.
class StreakInfo {
  final int current;
  final int longest;

  const StreakInfo({required this.current, required this.longest});

  static const zero = StreakInfo(current: 0, longest: 0);
}

/// A fully computed snapshot of everything Looper Analyze shows, derived
/// once per rebuild from the current song library and play-event log. Pure
/// synchronous Dart — no Isar/async calls — so it's cheap to recompute
/// reactively and trivial to unit test.
class AnalyzeSnapshot {
  final int totalPlays;
  final int totalListenedMs;
  final int uniqueSongsPlayed;
  final int totalSongsInLibrary;
  final List<SongStat> topSongs; // capped at 20, rank order
  final List<ArtistStat> topArtists; // capped at 8
  final List<AlbumStat> topAlbums; // capped at 8
  final List<GenreStat> topGenres; // top 6 + rolled-up "Other"
  final List<DailyCount> dailyCounts; // last 30 days, oldest -> newest
  final List<DayPartCount> activityGrid; // 7 weekdays x 4 dayparts
  final StreakInfo streak;

  const AnalyzeSnapshot({
    required this.totalPlays,
    required this.totalListenedMs,
    required this.uniqueSongsPlayed,
    required this.totalSongsInLibrary,
    required this.topSongs,
    required this.topArtists,
    required this.topAlbums,
    required this.topGenres,
    required this.dailyCounts,
    required this.activityGrid,
    required this.streak,
  });

  bool get hasHistory => totalPlays > 0;

  String? get topGenreName =>
      topGenres.isEmpty || topGenres.first.name == 'Other'
      ? null
      : topGenres.first.name;

  /// The day in the trend window with the most plays (the latest one on a
  /// tie), or null when the window has no plays.
  DailyCount? get busiestDay {
    DailyCount? best;
    for (final d in dailyCounts) {
      if (d.plays > 0 && (best == null || d.plays >= best.plays)) best = d;
    }
    return best;
  }

  /// The (weekday, day-part) cell with the most plays, or null when the
  /// activity grid is empty.
  DayPartCount? get peakSlot {
    DayPartCount? best;
    for (final c in activityGrid) {
      if (c.plays > 0 && (best == null || c.plays > best.plays)) best = c;
    }
    return best;
  }

  /// Share of the library played at least once, in [0, 1].
  double get libraryExplored => totalSongsInLibrary == 0
      ? 0
      : (uniqueSongsPlayed / totalSongsInLibrary).clamp(0.0, 1.0);

  static const empty = AnalyzeSnapshot(
    totalPlays: 0,
    totalListenedMs: 0,
    uniqueSongsPlayed: 0,
    totalSongsInLibrary: 0,
    topSongs: [],
    topArtists: [],
    topAlbums: [],
    topGenres: [],
    dailyCounts: [],
    activityGrid: [],
    streak: StreakInfo.zero,
  );

  factory AnalyzeSnapshot.compute({
    required List<Song> songs,
    required List<PlayEvent> events,
    List<Artist> artists = const [],
    String unknownLabel = 'Unknown',
    DateTime? now,
  }) {
    // Plays that have real listened time on record, per song. Anything in
    // playCount beyond this predates listen tracking (or never got past the
    // first checkpoint) and is credited by [_untrackedPlayCredit] instead.
    final trackedPlays = <String, int>{};
    for (final e in events) {
      if (e.listenedMs > 0) {
        trackedPlays[e.songPath] = (trackedPlays[e.songPath] ?? 0) + 1;
      }
    }
    // One row per path: a cached online song comes in with the library list
    // and again with the played online songs, and counted twice.
    final rows = {for (final s in songs) s.path: s}.values.toList();

    // Then one entry per track: the file, its download and the online song
    // are separate rows but one song to the listener.
    final groups = _sameTracks([
      for (final s in rows)
        if (s.playCount > 0 || s.totalListenedMs > 0) s,
    ]);
    final plays = <String, int>{};
    final listened = <String, int>{};
    final scores = <String, double>{};
    final lastPlayed = <String, DateTime>{};
    final playedSongs = <Song>[];
    for (final group in groups) {
      // The one shown and played: the most played.
      group.sort((a, b) => b.playCount.compareTo(a.playCount));
      final path = group.first.path;
      playedSongs.add(group.first);
      for (final s in group) {
        plays[path] = (plays[path] ?? 0) + s.playCount;
        listened[path] = (listened[path] ?? 0) + s.totalListenedMs;
        scores[path] =
            (scores[path] ?? 0) +
            listenScore(s, trackedPlays: trackedPlays[s.path] ?? 0);
        final at = s.lastPlayed;
        if (at != null && at.isAfter(lastPlayed[path] ?? DateTime(0))) {
          lastPlayed[path] = at;
        }
      }
    }
    double scoreOf(Song s) => scores[s.path] ?? 0;
    int playsOf(Song s) => plays[s.path] ?? 0;

    // Ranked by how much each song was actually listened to, not by how often
    // it was started: ten 5-second skips must not outrank three full listens.
    // Ties fall back to raw plays, then to the more recently played song.
    playedSongs.sort((a, b) {
      final byScore = scoreOf(b).compareTo(scoreOf(a));
      if (byScore != 0) return byScore;
      final byPlays = playsOf(b).compareTo(playsOf(a));
      if (byPlays != 0) return byPlays;
      return (lastPlayed[b.path] ?? DateTime(0)).compareTo(
        lastPlayed[a.path] ?? DateTime(0),
      );
    });

    final totalPlays = rows.fold<int>(0, (sum, s) => sum + s.playCount);
    // Real, tracked listening time - a sum of Song.totalListenedMs, which is
    // topped up from actual mpv playback (see PlaybackNotifier's listen-
    // segment tracking), never assumed from playCount * duration. A song
    // played for 2 seconds then skipped only ever contributes ~2000ms here.
    final totalListenedMs = rows.fold<int>(
      0,
      (sum, s) => sum + s.totalListenedMs,
    );

    final topScore = playedSongs.isNotEmpty ? scoreOf(playedSongs.first) : 0;
    final topSongs = <SongStat>[
      for (var i = 0; i < playedSongs.length && i < 20; i++)
        SongStat(
          rank: i + 1,
          song: playedSongs[i],
          playCount: playsOf(playedSongs[i]),
          listenedMs: listened[playedSongs[i].path] ?? 0,
          score: scoreOf(playedSongs[i]),
          share: topScore == 0 ? 0 : scoreOf(playedSongs[i]) / topScore,
        ),
    ];

    final artistImages = <String, Artist>{for (final a in artists) a.name: a};
    final topArtists = _rankBy<ArtistStat>(
      playedSongs,
      scoreOf: scoreOf,
      playsOf: playsOf,
      keyOf: (s) => artistOf(s.artist, artistImages),
      cap: 8,
      build: (name, plays, count, share, rank, sample) => ArtistStat(
        rank: rank,
        name: name,
        totalPlays: plays,
        songCount: count,
        share: share,
        imagePath: sample.artPath,
        imageUrl: artistImages[name]?.artistImageUrl,
      ),
    );

    final topAlbums = _rankBy<AlbumStat>(
      playedSongs,
      scoreOf: scoreOf,
      playsOf: playsOf,
      keyOf: (s) => _named(s.album),
      cap: 8,
      build: (name, plays, count, share, rank, sample) => AlbumStat(
        rank: rank,
        name: name,
        artist: sample.artist,
        totalPlays: plays,
        songCount: count,
        share: share,
        artPath: sample.artPath,
      ),
    );

    final topGenres = _computeGenres(
      playedSongs,
      scoreOf,
      playsOf,
      unknownLabel,
    );

    final dailyCounts = _computeDailyCounts(events, now: now);
    final activityGrid = _computeActivityGrid(events);
    final streak = _computeStreak(events, now: now);

    return AnalyzeSnapshot(
      totalPlays: totalPlays,
      totalListenedMs: totalListenedMs,
      uniqueSongsPlayed: playedSongs.length,
      totalSongsInLibrary: songs.length,
      topSongs: topSongs,
      topArtists: topArtists,
      topAlbums: topAlbums,
      topGenres: topGenres,
      dailyCounts: dailyCounts,
      activityGrid: activityGrid,
      streak: streak,
    );
  }

  /// Credit given to a play with no listened time on record - plays from
  /// before listen tracking existed. Roughly an average partial listen, so a
  /// long pre-tracking history still counts without beating real full plays.
  static const _untrackedPlayCredit = 0.5;

  /// Assumed track length when a song's duration is unknown.
  static const _fallbackDurationMs = 210000;

  /// How much [song] was really listened to, in full plays: real listened
  /// time divided by the track length, plus [_untrackedPlayCredit] for each
  /// play without tracked time ([trackedPlays] = plays that have some).
  ///
  /// Like scrobbling on Last.fm or a stream counting on Spotify, a play only
  /// matters as far as it was actually heard: a skip after 5s of a 3-minute
  /// song is worth ~0.03, a full listen 1.0. Dividing by the track length
  /// keeps long songs from winning on minutes alone, and repeat-one loops
  /// (which never start a new play) still count every time through.
  static double listenScore(Song song, {required int trackedPlays}) {
    final durationMs = (song.duration ?? 0) > 0
        ? song.duration!
        : _fallbackDurationMs;
    final fullListens = song.totalListenedMs / durationMs;
    final untrackedPlays = song.playCount - trackedPlays;
    return fullListens +
        (untrackedPlays > 0 ? untrackedPlays * _untrackedPlayCredit : 0);
  }

  static String? _named(String? value) {
    final name = value?.trim() ?? '';
    const blank = {
      '',
      '<unknown>',
      'unknown',
      'unknown artist',
      'unknown album',
    };
    return blank.contains(name.toLowerCase()) ? null : name;
  }

  static final _guests = RegExp(
    r'\s*[,;]\s*|\s+(?:feat\.?|ft\.?|featuring)\s+',
    caseSensitive: false,
  );

  /// The main artist of a tag, so "A, B" doesn't rank beside "A". A name the
  /// library knows stays whole ("Tyler, The Creator"), and so does "&".
  static String? _primaryArtist(String? tag, Map<String, Artist> known) {
    final name = _named(tag);
    if (name == null || known.containsKey(name)) return name;
    return _named(name.split(_guests).first);
  }

  /// The entry [tag]'s songs are ranked under in Top Artists.
  static String artistOf(String? tag, Map<String, Artist> known) =>
      _primaryArtist(tag, known) ?? 'Unknown Artist';

  // "(From "Film")", "[Official Video]": the same recording under another name.
  static final _titleNoise = RegExp(
    r'[(\[][^)\]]*\b(?:from|feat|ft|official|video|audio|lyrics?)\b[^)\]]*[)\]]',
    caseSensitive: false,
  );
  static final _notWord = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

  static String _plain(String text) =>
      text.toLowerCase().replaceAll(_notWord, '');

  /// [songs] grouped by track: same title and main artist, and lengths within
  /// 10 s when both are known. Other takes (Remix, Live) keep their own title
  /// and so their own entry. A song with no artist is never merged.
  static List<List<Song>> _sameTracks(List<Song> songs) {
    final byName = <String, List<List<Song>>>{};
    final groups = <List<Song>>[];
    for (final song in songs) {
      final artist = _primaryArtist(song.artist, const {});
      final title = _plain(song.title.replaceAll(_titleNoise, ''));
      if (artist == null || title.isEmpty) {
        groups.add([song]);
        continue;
      }
      final same = byName.putIfAbsent('$title|${_plain(artist)}', () => []);
      final length = song.duration ?? 0;
      final group = same.where((g) {
        final other = g.first.duration ?? 0;
        return length == 0 || other == 0 || (length - other).abs() <= 10000;
      }).firstOrNull;
      if (group != null) {
        group.add(song);
      } else {
        final created = [song];
        same.add(created);
        groups.add(created);
      }
    }
    return groups;
  }

  /// Groups [songs] by a string key, sums their play counts and listen
  /// scores, sorts by score descending, and hands each group (plus a
  /// representative "sample" song for art/metadata) to [build]. Shared by the
  /// artist/album rankings.
  static List<T> _rankBy<T>(
    List<Song> songs, {
    required double Function(Song) scoreOf,
    required int Function(Song) playsOf,
    // Null leaves the song out: "unknown" isn't an artist or an album.
    required String? Function(Song) keyOf,
    required int cap,
    required T Function(
      String name,
      int totalPlays,
      int songCount,
      double share,
      int rank,
      Song sample,
    )
    build,
  }) {
    final plays = <String, int>{};
    final scores = <String, double>{};
    final counts = <String, int>{};
    final samples = <String, Song>{};
    final names = <String, String>{};
    for (final song in songs) {
      final name = keyOf(song);
      if (name == null) continue;
      // "Arijit Singh" and "arijit singh" are one entry.
      final key = name.toLowerCase();
      names.putIfAbsent(key, () => name);
      plays[key] = (plays[key] ?? 0) + playsOf(song);
      scores[key] = (scores[key] ?? 0) + scoreOf(song);
      counts[key] = (counts[key] ?? 0) + 1;
      // Prefer a sample that has artwork, for a nicer thumbnail.
      final existing = samples[key];
      if (existing == null ||
          (existing.artPath == null && song.artPath != null)) {
        samples[key] = song;
      }
    }

    final keys = plays.keys.toList()..sort(_byScoreThenPlays(scores, plays));
    final topScore = keys.isNotEmpty ? scores[keys.first]! : 0;

    return [
      for (var i = 0; i < keys.length && i < cap; i++)
        build(
          names[keys[i]]!,
          plays[keys[i]]!,
          counts[keys[i]]!,
          topScore == 0 ? 0 : scores[keys[i]]! / topScore,
          i + 1,
          samples[keys[i]]!,
        ),
    ];
  }

  /// Orders group keys by listen score, then by raw plays.
  static int Function(String, String) _byScoreThenPlays(
    Map<String, double> scores,
    Map<String, int> plays,
  ) {
    return (a, b) {
      final byScore = scores[b]!.compareTo(scores[a]!);
      return byScore != 0 ? byScore : plays[b]!.compareTo(plays[a]!);
    };
  }

  static List<GenreStat> _computeGenres(
    List<Song> songs,
    double Function(Song) scoreOf,
    int Function(Song) playsOf,
    String unknownLabel,
  ) {
    final plays = <String, int>{};
    final scores = <String, double>{};
    final counts = <String, int>{};
    for (final song in songs) {
      final key = (song.genre == null || song.genre!.trim().isEmpty)
          ? unknownLabel
          : song.genre!;
      plays[key] = (plays[key] ?? 0) + playsOf(song);
      scores[key] = (scores[key] ?? 0) + scoreOf(song);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    if (plays.isEmpty) return [];

    // Slices are sized by share of real listening, not by raw plays.
    final keys = plays.keys.toList()..sort(_byScoreThenPlays(scores, plays));
    final totalScore = scores.values.fold<double>(0, (a, b) => a + b);

    const maxSlices = 6;
    final result = <GenreStat>[];
    var otherPlays = 0;
    var otherScore = 0.0;
    var otherSongs = 0;
    for (var i = 0; i < keys.length; i++) {
      final key = keys[i];
      if (i < maxSlices || keys.length == maxSlices + 1) {
        result.add(
          GenreStat(
            name: key,
            totalPlays: plays[key]!,
            songCount: counts[key]!,
            fraction: totalScore == 0 ? 0 : scores[key]! / totalScore,
            color: GenreStat.colorAt(result.length),
          ),
        );
      } else {
        otherPlays += plays[key]!;
        otherScore += scores[key]!;
        otherSongs += counts[key]!;
      }
    }
    if (otherPlays > 0) {
      result.add(
        GenreStat(
          name: 'Other',
          totalPlays: otherPlays,
          songCount: otherSongs,
          fraction: totalScore == 0 ? 0 : otherScore / totalScore,
          color: Colors.white.withValues(alpha: 0.25),
        ),
      );
    }
    return result;
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The calendar day [days] before (negative) or after [date], at local
  /// midnight. Adding a Duration would land an hour off on the 23- or
  /// 25-hour days of a daylight-saving change.
  static DateTime _addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  /// Days since the epoch, by calendar date: two consecutive calendar days
  /// differ by 1 however long each of them is.
  static int _dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  static List<DailyCount> _computeDailyCounts(
    List<PlayEvent> events, {
    DateTime? now,
  }) {
    final today = _dateOnly(now ?? DateTime.now());
    final counts = <int, int>{};
    for (final e in events) {
      final key = _dayNumber(e.playedAt);
      counts[key] = (counts[key] ?? 0) + 1;
    }

    return [
      for (var i = 29; i >= 0; i--)
        DailyCount(
          date: _addDays(today, -i),
          plays: counts[_dayNumber(_addDays(today, -i))] ?? 0,
        ),
    ];
  }

  static List<DayPartCount> _computeActivityGrid(List<PlayEvent> events) {
    final grid = <int, int>{}; // key = weekday * 10 + dayPartIndex
    for (final e in events) {
      final part = DayPart.fromHour(e.playedAt.hour);
      final key = e.playedAt.weekday * 10 + part.index;
      grid[key] = (grid[key] ?? 0) + 1;
    }

    return [
      for (var weekday = 1; weekday <= 7; weekday++)
        for (final part in DayPart.values)
          DayPartCount(
            weekday: weekday,
            part: part,
            plays: grid[weekday * 10 + part.index] ?? 0,
          ),
    ];
  }

  static StreakInfo _computeStreak(List<PlayEvent> events, {DateTime? now}) {
    if (events.isEmpty) return StreakInfo.zero;

    final days = events.map((e) => _dateOnly(e.playedAt)).toSet().toList()
      ..sort();

    var longest = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      if (_dayNumber(days[i]) - _dayNumber(days[i - 1]) == 1) {
        run++;
        if (run > longest) longest = run;
      } else {
        run = 1;
      }
    }

    final today = _dateOnly(now ?? DateTime.now());
    final daySet = days.map(_dayNumber).toSet();
    var current = 0;
    var cursor = today;
    // A streak is still "current" if today OR yesterday has a play (so it
    // doesn't reset to 0 the moment midnight passes before today's first
    // listen), then walks backward while consecutive days have a play.
    if (!daySet.contains(_dayNumber(cursor))) cursor = _addDays(today, -1);
    while (daySet.contains(_dayNumber(cursor))) {
      current++;
      cursor = _addDays(cursor, -1);
    }

    return StreakInfo(current: current, longest: longest);
  }
}

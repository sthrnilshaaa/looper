import 'package:looper_player/features/analyze/domain/analyze_models.dart';
import 'package:looper_player/features/library/domain/models/models.dart';

enum HistoryGroupBy { day, artist, album }

enum HistoryWhen {
  any,
  today,
  week,
  month;

  /// The first moment shown; null for no limit. Same days as Looper Analyze.
  DateTime? since(DateTime now) => switch (this) {
    any => null,
    today => DateTime(now.year, now.month, now.day),
    week => AnalyzePeriod.week.since(now),
    month => AnalyzePeriod.month.since(now),
  };
}

/// One time a song was played; [at] is null where that isn't known.
typedef HistoryPlay = ({Song song, DateTime? at});

class HistoryGroup {
  HistoryGroup({this.day, this.name});

  /// Grouped by day: the day, or null for plays without a date.
  final DateTime? day;

  /// Grouped by artist or album: its name, or null for untagged songs.
  final String? name;
  int plays = 0;
}

/// A song within a [group]: shown once, with its latest play there.
class HistoryRow {
  HistoryRow(this.song, this.at, this.group);

  final Song song;
  final DateTime? at;
  final HistoryGroup group;
  int plays = 0;
}

/// Every play on record, newest first. [events] is the play log; a song with
/// a last-played date but no event (older than the log) counts once.
List<HistoryPlay> historyPlays(List<PlayEvent> events, List<Song> songs) {
  final byPath = {for (final s in songs) s.path: s};
  final byId = {for (final s in songs) s.id: s};
  final logged = <String>{};
  final plays = <HistoryPlay>[];
  for (final e in events) {
    var song = byPath[e.songPath];
    if (song == null) {
      // Renamed or moved since: same id, and the length guards a reused one.
      final row = byId[e.songId];
      if (row != null && row.duration == e.durationMs) song = row;
    }
    // Its file was deleted since.
    if (song == null) continue;
    logged.add(song.path);
    plays.add((song: song, at: e.playedAt));
  }
  for (final s in songs) {
    if (s.lastPlayed != null && !logged.contains(s.path)) {
      plays.add((song: s, at: s.lastPlayed));
    }
  }
  return plays..sort((a, b) => b.at!.compareTo(a.at!));
}

/// [plays] (newest first) as rows, group after group. The group with the
/// latest play comes first; the one without a date or name comes last.
List<HistoryRow> groupHistory(List<HistoryPlay> plays, HistoryGroupBy by) {
  final groups = <Object?, (HistoryGroup, Map<String, HistoryRow>)>{};
  for (final (:song, :at) in plays) {
    final day = at == null ? null : DateTime(at.year, at.month, at.day);
    final name = switch (by) {
      HistoryGroupBy.day => null,
      HistoryGroupBy.artist => AnalyzeSnapshot.artistOf(song.artist, const {}),
      HistoryGroupBy.album => AnalyzeSnapshot.albumNameOf(song),
    };
    final (group, rows) = groups.putIfAbsent(
      by == HistoryGroupBy.day ? day : name?.toLowerCase(),
      () => (
        by == HistoryGroupBy.day
            ? HistoryGroup(day: day)
            : HistoryGroup(name: name),
        {},
      ),
    );
    group.plays++;
    (rows[song.path] ??= HistoryRow(song, at, group)).plays++;
  }
  final last = groups.remove(null);
  return [
    for (final (_, rows) in groups.values) ...rows.values,
    ...?last?.$2.values,
  ];
}

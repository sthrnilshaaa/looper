import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/features/analyze/domain/analyze_models.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analyze_notifier.g.dart';

/// Recent play-event log, newest first, capped generously so the trend
/// chart, streaks, and activity heatmap have plenty of history to work with
/// without ever loading the entire (pruned) table into memory.
@Riverpod(keepAlive: true)
Stream<List<PlayEvent>> playEvents(Ref ref) {
  return DbService.isar.playEvents
      .where()
      .sortByPlayedAtDesc()
      .limit(5000)
      .watch(fireImmediately: true);
}

/// Year-bounded play-event stream for the year-in-review report. Isar watches
/// the indexed timestamp range, so Connect delta inserts refresh the report.
@riverpod
Stream<List<PlayEvent>> yearPlayEvents(Ref ref, int year) {
  final start = DateTime(year);
  final end = DateTime(year + 1);
  return DbService.isar.playEvents
      .where()
      .playedAtBetween(start, end, includeUpper: false)
      .sortByPlayedAt()
      .watch(fireImmediately: true);
}

/// The full computed Looper Analyze report, recomputed whenever the library
/// or play-event log changes. Reuses [libraryProvider] instead of watching
/// songs a second time.
@Riverpod(keepAlive: true)
AnalyzeSnapshot analyzeSnapshot(Ref ref) {
  final library = ref.watch(libraryProvider);
  final events = ref.watch(playEventsProvider).value ?? [];

  if (!library.isInitialized) return AnalyzeSnapshot.empty;

  return AnalyzeSnapshot.compute(
    songs: library.songs,
    events: events,
    artists: library.artists,
  );
}

/// The Top Songs list toggle: 10 or 20 entries shown.
@Riverpod(keepAlive: true)
class AnalyzeTopSongsLimit extends _$AnalyzeTopSongsLimit {
  @override
  int build() => 10;

  void set(int value) => state = value;
}

/// Selected local-calendar year for the year-in-review cards.
@Riverpod(keepAlive: true)
class AnalyzeSelectedYear extends _$AnalyzeSelectedYear {
  @override
  int build() => DateTime.now().year;

  void select(int year) => state = year;
}

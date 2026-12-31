import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/features/analyze/domain/analyze_models.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analyze_notifier.g.dart';

/// Play-event log, newest first, behind the trend chart, streaks and heatmap.
// ponytail: 50,000 plays is years of listening; aggregate per day past that.
@Riverpod(keepAlive: true)
Stream<List<PlayEvent>> playEvents(Ref ref) {
  return DbService.isar.playEvents
      .where()
      .sortByPlayedAtDesc()
      .limit(50000)
      .watch(fireImmediately: true);
}

/// The full computed Looper Analyze report, recomputed whenever the library
/// or play-event log changes. Reuses [libraryProvider] instead of watching
/// songs a second time.
@Riverpod(keepAlive: true)
AnalyzeSnapshot analyzeSnapshot(Ref ref) => _compute(ref, AnalyzePeriod.all);

/// The period picked on the Analyze screen.
@Riverpod(keepAlive: true)
class AnalyzePeriodChoice extends _$AnalyzePeriodChoice {
  @override
  AnalyzePeriod build() => AnalyzePeriod.all;

  void set(AnalyzePeriod value) => state = value;
}

/// The report for the picked period. Other screens keep the all-time one.
@riverpod
AnalyzeSnapshot analyzePeriodSnapshot(Ref ref) {
  final period = ref.watch(analyzePeriodChoiceProvider);
  return period == AnalyzePeriod.all
      ? ref.watch(analyzeSnapshotProvider)
      : _compute(ref, period);
}

AnalyzeSnapshot _compute(Ref ref, AnalyzePeriod period) {
  final library = ref.watch(libraryProvider);
  final eventLog = ref.watch(playEventsProvider);

  if (!library.isInitialized || (eventLog.isLoading && !eventLog.hasValue)) {
    return AnalyzeSnapshot.loading;
  }
  final events = eventLog.value ?? [];

  return AnalyzeSnapshot.compute(
    period: period,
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

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analyze_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Play-event log, newest first, behind the trend chart, streaks and heatmap.
// ponytail: 50,000 plays is years of listening; aggregate per day past that.

@ProviderFor(playEvents)
final playEventsProvider = PlayEventsProvider._();

/// Play-event log, newest first, behind the trend chart, streaks and heatmap.
// ponytail: 50,000 plays is years of listening; aggregate per day past that.

final class PlayEventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PlayEvent>>,
          List<PlayEvent>,
          Stream<List<PlayEvent>>
        >
    with $FutureModifier<List<PlayEvent>>, $StreamProvider<List<PlayEvent>> {
  /// Play-event log, newest first, behind the trend chart, streaks and heatmap.
  // ponytail: 50,000 plays is years of listening; aggregate per day past that.
  PlayEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playEventsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playEventsHash();

  @$internal
  @override
  $StreamProviderElement<List<PlayEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PlayEvent>> create(Ref ref) {
    return playEvents(ref);
  }
}

String _$playEventsHash() => r'18784d01b9b00362e42fbdda671eef004fc77f5f';

/// The full computed Looper Analyze report, recomputed whenever the library
/// or play-event log changes. Reuses [libraryProvider] instead of watching
/// songs a second time.

@ProviderFor(analyzeSnapshot)
final analyzeSnapshotProvider = AnalyzeSnapshotProvider._();

/// The full computed Looper Analyze report, recomputed whenever the library
/// or play-event log changes. Reuses [libraryProvider] instead of watching
/// songs a second time.

final class AnalyzeSnapshotProvider
    extends
        $FunctionalProvider<AnalyzeSnapshot, AnalyzeSnapshot, AnalyzeSnapshot>
    with $Provider<AnalyzeSnapshot> {
  /// The full computed Looper Analyze report, recomputed whenever the library
  /// or play-event log changes. Reuses [libraryProvider] instead of watching
  /// songs a second time.
  AnalyzeSnapshotProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyzeSnapshotProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyzeSnapshotHash();

  @$internal
  @override
  $ProviderElement<AnalyzeSnapshot> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AnalyzeSnapshot create(Ref ref) {
    return analyzeSnapshot(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnalyzeSnapshot value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AnalyzeSnapshot>(value),
    );
  }
}

String _$analyzeSnapshotHash() => r'a80785ac52129e6d34e566aee79441c59c8c9765';

/// The period picked on the Analyze screen.

@ProviderFor(AnalyzePeriodChoice)
final analyzePeriodChoiceProvider = AnalyzePeriodChoiceProvider._();

/// The period picked on the Analyze screen.
final class AnalyzePeriodChoiceProvider
    extends $NotifierProvider<AnalyzePeriodChoice, AnalyzePeriod> {
  /// The period picked on the Analyze screen.
  AnalyzePeriodChoiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyzePeriodChoiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyzePeriodChoiceHash();

  @$internal
  @override
  AnalyzePeriodChoice create() => AnalyzePeriodChoice();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnalyzePeriod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AnalyzePeriod>(value),
    );
  }
}

String _$analyzePeriodChoiceHash() =>
    r'cb07fd779693825330d4e2529dd7210f4e72a9d0';

/// The period picked on the Analyze screen.

abstract class _$AnalyzePeriodChoice extends $Notifier<AnalyzePeriod> {
  AnalyzePeriod build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AnalyzePeriod, AnalyzePeriod>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AnalyzePeriod, AnalyzePeriod>,
              AnalyzePeriod,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The report for the picked period. Other screens keep the all-time one.

@ProviderFor(analyzePeriodSnapshot)
final analyzePeriodSnapshotProvider = AnalyzePeriodSnapshotProvider._();

/// The report for the picked period. Other screens keep the all-time one.

final class AnalyzePeriodSnapshotProvider
    extends
        $FunctionalProvider<AnalyzeSnapshot, AnalyzeSnapshot, AnalyzeSnapshot>
    with $Provider<AnalyzeSnapshot> {
  /// The report for the picked period. Other screens keep the all-time one.
  AnalyzePeriodSnapshotProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyzePeriodSnapshotProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyzePeriodSnapshotHash();

  @$internal
  @override
  $ProviderElement<AnalyzeSnapshot> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AnalyzeSnapshot create(Ref ref) {
    return analyzePeriodSnapshot(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnalyzeSnapshot value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AnalyzeSnapshot>(value),
    );
  }
}

String _$analyzePeriodSnapshotHash() =>
    r'ff1e733f1bfb030c9bf5ff5101953a1b570eb4e5';

/// The Top Songs list toggle: 10 or 20 entries shown.

@ProviderFor(AnalyzeTopSongsLimit)
final analyzeTopSongsLimitProvider = AnalyzeTopSongsLimitProvider._();

/// The Top Songs list toggle: 10 or 20 entries shown.
final class AnalyzeTopSongsLimitProvider
    extends $NotifierProvider<AnalyzeTopSongsLimit, int> {
  /// The Top Songs list toggle: 10 or 20 entries shown.
  AnalyzeTopSongsLimitProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyzeTopSongsLimitProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyzeTopSongsLimitHash();

  @$internal
  @override
  AnalyzeTopSongsLimit create() => AnalyzeTopSongsLimit();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$analyzeTopSongsLimitHash() =>
    r'07f63367f17a67dc09bc0334c17bedf08e619f44';

/// The Top Songs list toggle: 10 or 20 entries shown.

abstract class _$AnalyzeTopSongsLimit extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

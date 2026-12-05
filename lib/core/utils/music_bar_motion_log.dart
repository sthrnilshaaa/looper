import 'dart:ui' show Offset;

import 'logger_helper.dart';

// TODO(temp): remove temporary musicbar motion capture when gesture tuning is done.

/// Temporary in-memory ring buffer capturing the last [maxActions] music bar
/// expand/collapse/drag interactions (finger deltas, velocities, accelerations,
/// gesture/collapse counters, and inter-action/feedback/completion timings)
/// for inclusion in exported diagnostic logs.
abstract final class MusicBarMotionLog {
  static const int maxActions = 100;
  static const int _maxSamplesPerAction = 80;
  static const int _minSampleIntervalUs = 12000; // ~83 Hz cap per action

  static final List<_RecordedAction> _actions = <_RecordedAction>[];
  static int _seq = 0;
  static _ActiveMotion? _active;
  static int? _lastActionEndUs;
  static int? _lastPointerDownUs;
  static bool _lastPointerCaught = false;

  // Counters across the session (reset on clear()).
  static int totalGestures = 0;
  static int collapsedCount = 0;
  static int notCollapsedCount = 0;
  static int expandedCount = 0;
  static int dismissedCount = 0;
  static int horizontalCount = 0;
  static int cancelledCount = 0;
  static int noopCount = 0;

  static bool get isNotEmpty => _actions.isNotEmpty;

  static List<String> get actions =>
      List.unmodifiable(_actions.map((a) => a.render()));

  static void notePointerDown({bool caughtAnimation = false}) {
    _lastPointerDownUs = DateTime.now().microsecondsSinceEpoch;
    _lastPointerCaught = caughtAnimation;
  }

  static void startAction({
    required String kind,
    required double startProgress,
    Offset? globalPosition,
  }) {
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    final int? gapMs = _lastActionEndUs == null
        ? null
        : ((nowUs - _lastActionEndUs!) / 1000.0).round();
    final int? arenaDelayMs =
        (_lastPointerDownUs != null && (nowUs - _lastPointerDownUs!) < 2000000)
        ? ((nowUs - _lastPointerDownUs!) / 1000.0).round()
        : null;
    final bool caught = arenaDelayMs != null && _lastPointerCaught;
    _lastPointerDownUs = null;
    _lastPointerCaught = false;

    totalGestures++;
    _active = _ActiveMotion(
      seq: ++_seq,
      startedAtIso: DateTime.now().toIso8601String(),
      kind: kind,
      startProgress: startProgress,
      startUs: nowUs,
      lastSampleUs: nowUs,
      lastRecordedSampleUs: nowUs,
      gapSincePrevMs: gapMs,
      arenaDelayMs: arenaDelayMs,
      caughtInFlight: caught,
      startPos: globalPosition,
    );
  }

  static void noteVisualFeedback() {
    final active = _active;
    if (active == null || active.firstVisualFeedbackMs != null) return;
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    active.firstVisualFeedbackMs = ((nowUs - active.startUs) / 1000.0).round();
  }

  static void noteHapticFeedback(String type) {
    final active = _active;
    if (active == null) return;
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    final ms = ((nowUs - active.startUs) / 1000.0).round();
    active.hapticEvents.add('$type@${ms}ms');
  }

  static void recordSample({
    required double dx,
    required double dy,
    required double progress,
    String? axis,
    Offset? globalPosition,
  }) {
    final active = _active;
    if (active == null) return;

    final nowUs = DateTime.now().microsecondsSinceEpoch;
    final dtUs = nowUs - active.lastSampleUs;
    active.totalDx += dx;
    active.totalDy += dy;
    active.sampleCount++;
    if (axis != null && axis != 'none') {
      active.axis = axis;
    }

    double? vx;
    double? vy;
    double? ax;
    double? ay;

    // Guard against zero/near-zero dt on batched or synthetic pointer events.
    if (dtUs >= 500) {
      final dt = dtUs / 1000000.0;
      vx = dx / dt;
      vy = dy / dt;
      active.recordVelocity(vx, vy);

      if (active.hasPrevVel) {
        ax = (vx - active.prevVx) / dt;
        ay = (vy - active.prevVy) / dt;
        active.recordAcceleration(ax, ay);
      }
      active.prevVx = vx;
      active.prevVy = vy;
      active.hasPrevVel = true;
      active.lastSampleUs = nowUs;
    }

    final sinceLastRecorded = nowUs - active.lastRecordedSampleUs;
    if (active.samples.length < _maxSamplesPerAction &&
        (active.samples.isEmpty || sinceLastRecorded >= _minSampleIntervalUs)) {
      active.lastRecordedSampleUs = nowUs;
      final tMs = ((nowUs - active.startUs) / 1000.0).round();
      final posStr = globalPosition == null
          ? ''
          : ' pos=(${globalPosition.dx.toStringAsFixed(1)},${globalPosition.dy.toStringAsFixed(1)})';
      final vStr = vy == null ? '' : ' v=(${vx!.round()},${vy.round()})px/s';
      final aStr = ay == null ? '' : ' a=(${ax!.round()},${ay.round()})px/s2';
      active.samples.add(
        '  +${tMs}ms d=(${dx.toStringAsFixed(1)},${dy.toStringAsFixed(1)})'
        '${axis != null ? ' [$axis]' : ''} r=${progress.toStringAsFixed(3)}'
        '$vStr$aStr$posStr',
      );
    }
  }

  /// Ends the active drag/pan gesture and returns its sequence ID so callers
  /// can attach settle/animation completion timing via [markActionCompleted].
  static int? endAction({
    required String outcome,
    required double endProgress,
    double? endVx,
    double? endVy,
    double? progressVelocity,
    double? settleTarget,
    String? note,
  }) {
    final active = _active;
    _active = null;
    if (active == null) return null;

    final nowUs = DateTime.now().microsecondsSinceEpoch;
    final durMs = ((nowUs - active.startUs) / 1000.0).round();
    _lastActionEndUs = nowUs;
    _countOutcome(outcome);

    final summary =
        '#${active.seq} [${active.startedAtIso}] ${active.kind}(${active.axis}) -> $outcome '
        '(gestureDur=${durMs}ms, r=${active.startProgress.toStringAsFixed(3)}->${endProgress.toStringAsFixed(3)}'
        '${settleTarget != null ? ', target=${settleTarget.toStringAsFixed(1)}' : ''}, '
        'samples=${active.sampleCount}'
        '${active.caughtInFlight ? ', caught=true' : ''})';

    final timingParts = <String>[
      if (active.gapSincePrevMs != null) 'gap=${active.gapSincePrevMs}ms',
      if (active.arenaDelayMs != null) 'arena=${active.arenaDelayMs}ms',
      if (active.firstVisualFeedbackMs != null)
        'visualFb=${active.firstVisualFeedbackMs}ms',
      if (active.hapticEvents.isNotEmpty)
        'haptics=[${active.hapticEvents.join(',')}]',
    ];

    final metrics =
        '  travel=(${active.totalDx.toStringAsFixed(1)},${active.totalDy.toStringAsFixed(1)})px'
        '${endVx != null && endVy != null ? ', endV=(${endVx.round()},${endVy.round()})px/s' : ''}'
        '${progressVelocity != null ? ', progV=${progressVelocity.toStringAsFixed(2)}/s' : ''}'
        '${active.hasVel ? ', peakVy=[${active.minVy.round()}..${active.maxVy.round()}]px/s' : ''}'
        '${active.hasAcc ? ', peakAy=[${active.minAy.round()}..${active.maxAy.round()}]px/s2' : ''}'
        '${timingParts.isNotEmpty ? ', ${timingParts.join(', ')}' : ''}'
        '${note != null ? ', note=$note' : ''}';

    final recorded = _RecordedAction(
      seq: active.seq,
      startUs: active.startUs,
      releaseUs: nowUs,
      gapMs: active.gapSincePrevMs,
      arenaDelayMs: active.arenaDelayMs,
      visualFeedbackMs: active.firstVisualFeedbackMs,
      header: summary,
      metrics: metrics,
      samples: active.samples,
    );
    _push(recorded);
    LoggerHelper.record('[musicbar_motion] $summary | $metrics');
    return active.seq;
  }

  /// Logs a non-drag action (tap, collapse trigger, catch release, etc.) and
  /// returns its sequence ID for optional completion timing via
  /// [markActionCompleted].
  static int logInstantAction({
    required String kind,
    required String outcome,
    required double startProgress,
    double? settleTarget,
    double? velocity,
    String? note,
  }) {
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    final int? gapMs = _lastActionEndUs == null
        ? null
        : ((nowUs - _lastActionEndUs!) / 1000.0).round();
    _lastActionEndUs = nowUs;

    totalGestures++;
    _countOutcome(outcome);

    final seq = ++_seq;
    final ts = DateTime.now().toIso8601String();
    final summary =
        '#$seq [$ts] $kind -> $outcome '
        '(r=${startProgress.toStringAsFixed(3)}'
        '${settleTarget != null ? ', target=${settleTarget.toStringAsFixed(1)}' : ''}'
        '${velocity != null ? ', v=${velocity.toStringAsFixed(1)}' : ''}'
        '${gapMs != null ? ', gap=${gapMs}ms' : ''}'
        '${note != null ? ', note=$note' : ''})';

    _push(
      _RecordedAction(
        seq: seq,
        startUs: nowUs,
        releaseUs: nowUs,
        gapMs: gapMs,
        header: summary,
      ),
    );
    LoggerHelper.record('[musicbar_motion] $summary');
    return seq;
  }

  static void markActionCompleted(
    int? seq, {
    required double finalProgress,
    required bool interrupted,
  }) {
    if (seq == null) return;
    final nowUs = DateTime.now().microsecondsSinceEpoch;
    for (int i = _actions.length - 1; i >= 0; i--) {
      final a = _actions[i];
      if (a.seq == seq) {
        a.settleMs = ((nowUs - a.releaseUs) / 1000.0).round();
        a.totalMs = ((nowUs - a.startUs) / 1000.0).round();
        a.finalProgress = finalProgress;
        a.completionState = interrupted ? 'interrupted' : 'completed';
        _lastActionEndUs = nowUs;
        break;
      }
    }
  }

  static void _countOutcome(String outcome) {
    if (outcome == 'collapse') {
      collapsedCount++;
      return;
    }
    notCollapsedCount++;
    if (outcome == 'expand') {
      expandedCount++;
    } else if (outcome == 'dismiss') {
      dismissedCount++;
    } else if (outcome.startsWith('cancel')) {
      cancelledCount++;
    } else if (outcome.contains('swipe') ||
        outcome == 'next' ||
        outcome == 'prev') {
      horizontalCount++;
    } else {
      noopCount++;
    }
  }

  static void _push(_RecordedAction entry) {
    if (_actions.length >= maxActions) {
      _actions.removeAt(0);
    }
    _actions.add(entry);
  }

  static String formatForExport() {
    if (_actions.isEmpty && totalGestures == 0) return '';
    final buffer = StringBuffer()
      ..writeln(
        '===== MusicBar Motion Capture (last ${_actions.length}/$maxActions actions, temp) =====',
      )
      ..writeln(
        'Stats: totalGestures=$totalGestures, collapsed=$collapsedCount, '
        'notCollapsed=$notCollapsedCount '
        '(expanded=$expandedCount, dismissed=$dismissedCount, '
        'horizontal=$horizontalCount, cancelled=$cancelledCount, noop/stay=$noopCount)',
      );

    final gapAvg = _avg(_actions.map((a) => a.gapMs));
    final arenaAvg = _avg(_actions.map((a) => a.arenaDelayMs));
    final visualAvg = _avg(_actions.map((a) => a.visualFeedbackMs));
    final settleAvg = _avg(_actions.map((a) => a.settleMs));
    final totalAvg = _avg(_actions.map((a) => a.totalMs));
    buffer.writeln(
      'Timing avgs: gapBetween=${gapAvg ?? '?'}ms, '
      'arenaDelay=${arenaAvg ?? '?'}ms, '
      'visualFeedback=${visualAvg ?? '?'}ms, '
      'settleComplete=${settleAvg ?? '?'}ms, '
      'totalAction=${totalAvg ?? '?'}ms',
    );

    for (final action in _actions) {
      buffer.writeln(action.render());
    }
    buffer.writeln(
      '======================================================================',
    );
    return buffer.toString();
  }

  static int? _avg(Iterable<int?> values) {
    int sum = 0;
    int count = 0;
    for (final v in values) {
      if (v != null) {
        sum += v;
        count++;
      }
    }
    return count == 0 ? null : (sum / count).round();
  }

  static void clear() {
    _actions.clear();
    _active = null;
    _lastActionEndUs = null;
    _lastPointerDownUs = null;
    _lastPointerCaught = false;
    totalGestures = 0;
    collapsedCount = 0;
    notCollapsedCount = 0;
    expandedCount = 0;
    dismissedCount = 0;
    horizontalCount = 0;
    cancelledCount = 0;
    noopCount = 0;
  }
}

class _RecordedAction {
  _RecordedAction({
    required this.seq,
    required this.startUs,
    required this.releaseUs,
    required this.header,
    this.gapMs,
    this.arenaDelayMs,
    this.visualFeedbackMs,
    this.metrics,
    this.samples = const <String>[],
  });

  final int seq;
  final int startUs;
  final int releaseUs;
  final int? gapMs;
  final int? arenaDelayMs;
  final int? visualFeedbackMs;
  final String header;
  final String? metrics;
  final List<String> samples;

  int? settleMs;
  int? totalMs;
  double? finalProgress;
  String? completionState;

  String render() {
    final sb = StringBuffer()..writeln(header);
    if (metrics != null) {
      sb.writeln(metrics);
    }
    if (completionState != null) {
      sb.writeln(
        '  complete: state=$completionState, settle=${settleMs}ms, '
        'total=${totalMs}ms, finalR=${finalProgress?.toStringAsFixed(3)}',
      );
    }
    for (final s in samples) {
      sb.writeln(s);
    }
    return sb.toString().trimRight();
  }
}

class _ActiveMotion {
  _ActiveMotion({
    required this.seq,
    required this.startedAtIso,
    required this.kind,
    required this.startProgress,
    required this.startUs,
    required this.lastSampleUs,
    required this.lastRecordedSampleUs,
    this.gapSincePrevMs,
    this.arenaDelayMs,
    this.caughtInFlight = false,
    this.startPos,
  });

  final int seq;
  final String startedAtIso;
  final String kind;
  final double startProgress;
  final int startUs;
  final int? gapSincePrevMs;
  final int? arenaDelayMs;
  final bool caughtInFlight;
  final Offset? startPos;

  int lastSampleUs;
  int lastRecordedSampleUs;
  int? firstVisualFeedbackMs;
  final List<String> hapticEvents = <String>[];
  String axis = 'none';
  double totalDx = 0.0;
  double totalDy = 0.0;
  int sampleCount = 0;

  bool hasPrevVel = false;
  double prevVx = 0.0;
  double prevVy = 0.0;

  bool hasVel = false;
  double minVx = 0.0;
  double maxVx = 0.0;
  double minVy = 0.0;
  double maxVy = 0.0;

  bool hasAcc = false;
  double minAx = 0.0;
  double maxAx = 0.0;
  double minAy = 0.0;
  double maxAy = 0.0;

  final List<String> samples = <String>[];

  void recordVelocity(double vx, double vy) {
    if (!hasVel) {
      hasVel = true;
      minVx = maxVx = vx;
      minVy = maxVy = vy;
      return;
    }
    if (vx < minVx) minVx = vx;
    if (vx > maxVx) maxVx = vx;
    if (vy < minVy) minVy = vy;
    if (vy > maxVy) maxVy = vy;
  }

  void recordAcceleration(double ax, double ay) {
    if (!hasAcc) {
      hasAcc = true;
      minAx = maxAx = ax;
      minAy = maxAy = ay;
      return;
    }
    if (ax < minAx) minAx = ax;
    if (ax > maxAx) maxAx = ax;
    if (ay < minAy) minAy = ay;
    if (ay > maxAy) maxAy = ay;
  }
}

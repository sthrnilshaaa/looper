import 'dart:math' as math;
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';

/// Available transition blend styles for Crossmix.
enum TransitionStyle {
  /// Equal-power sinusoidal crossfade (sin/cos curves, total power = 1.0).
  equalPower,

  /// Bass hand-off: lowpass / highpass crossover at 200 Hz.
  bassSwap,

  /// Filter ride: exponential frequency sweep across the overlap.
  filterRide,

  /// Gapless transition for consecutive album tracks.
  gapless,

  /// Clean direct cut.
  cut,
}

/// User-selectable crossfade volume curve shapes.
enum CrossfadeCurve {
  /// Constant acoustic power: cos(t*pi/2) out, sin(t*pi/2) in.
  equalPower,

  /// Outgoing holds full until 25% then cosine-fades; incoming enters over 0..75%.
  subtleHold,

  /// Soft linear blend: (1 - t) out, t in.
  gentleEase,

  /// Smooth Hermite S-curve: s = t^2 * (3 - 2t), zero slope at both ends.
  smoothSCurve;

  static CrossfadeCurve fromName(String? name) => CrossfadeCurve.values
      .firstWhere((e) => e.name == name, orElse: () => CrossfadeCurve.equalPower);
}

/// Settings for Crossmix audio transitions.
class CrossmixSettings {
  const CrossmixSettings({
    this.crossfadeEnabled = AppDefaults.crossfadeEnabled,
    this.durationSeconds = AppDefaults.crossmixDurationSeconds,
    this.smartTransitions = AppDefaults.crossmixSmartTransitions,
    this.beatMixing = AppDefaults.crossmixBeatMixing,
    this.curve = CrossfadeCurve.equalPower,
    this.trueOverlap = AppDefaults.crossmixTrueOverlap,
    this.overlapCurve = CrossfadeCurve.smoothSCurve,
    this.fadeOnSeek = false,
    this.fadeOnSeekMs = 150,
    this.fadeOutOnPause = true,
    this.fadeInOnResume = true,
  });

  /// Master switch for crossfade transitions between songs.
  final bool crossfadeEnabled;

  /// Duration of the transition in seconds (clamped to 1.0 .. 12.0).
  final double durationSeconds;

  /// Stage 2: Cue points without beat matching (skips silence, respects lyrics lines).
  final bool smartTransitions;

  /// Stage 3: Beat-matched transitions (experimental, off by default).
  final bool beatMixing;

  /// Volume curve shape of the classic crossfade.
  final CrossfadeCurve curve;

  /// One song melts into the next at constant loudness; off = classic.
  final bool trueOverlap;

  /// Volume curve shape of True Overlap, kept apart from [curve].
  final CrossfadeCurve overlapCurve;

  /// The curve of the method in use.
  CrossfadeCurve get activeCurve => trueOverlap ? overlapCurve : curve;

  /// Whether seeking fades out/in smoothly around the jump.
  final bool fadeOnSeek;

  /// Duration of the seek fade in milliseconds (20 .. 1000).
  final int fadeOnSeekMs;

  /// Whether pausing fades volume out before pausing.
  final bool fadeOutOnPause;

  /// Whether resuming fades volume in after unpausing.
  final bool fadeInOnResume;

  Duration get duration =>
      Duration(milliseconds: (durationSeconds.clamp(1.0, 12.0) * 1000).round());

  CrossmixSettings copyWith({
    bool? crossfadeEnabled,
    double? durationSeconds,
    bool? smartTransitions,
    bool? beatMixing,
    CrossfadeCurve? curve,
    bool? trueOverlap,
    CrossfadeCurve? overlapCurve,
    bool? fadeOnSeek,
    int? fadeOnSeekMs,
    bool? fadeOutOnPause,
    bool? fadeInOnResume,
  }) => CrossmixSettings(
    crossfadeEnabled: crossfadeEnabled ?? this.crossfadeEnabled,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    smartTransitions: smartTransitions ?? this.smartTransitions,
    beatMixing: beatMixing ?? this.beatMixing,
    curve: curve ?? this.curve,
    trueOverlap: trueOverlap ?? this.trueOverlap,
    overlapCurve: overlapCurve ?? this.overlapCurve,
    fadeOnSeek: fadeOnSeek ?? this.fadeOnSeek,
    fadeOnSeekMs: (fadeOnSeekMs ?? this.fadeOnSeekMs).clamp(20, 1000),
    fadeOutOnPause: fadeOutOnPause ?? this.fadeOutOnPause,
    fadeInOnResume: fadeInOnResume ?? this.fadeInOnResume,
  );

  Map<String, dynamic> toJson() => {
    'crossfadeEnabled': crossfadeEnabled,
    'durationSeconds': durationSeconds,
    'smartTransitions': smartTransitions,
    'beatMixing': beatMixing,
    'curve': curve.name,
    'trueOverlap': trueOverlap,
    'overlapCurve': overlapCurve.name,
    'fadeOnSeek': fadeOnSeek,
    'fadeOnSeekMs': fadeOnSeekMs,
    'fadeOutOnPause': fadeOutOnPause,
    'fadeInOnResume': fadeInOnResume,
  };

  factory CrossmixSettings.fromJson(Map<String, dynamic> json) =>
      CrossmixSettings(
        crossfadeEnabled: json['crossfadeEnabled'] as bool? ?? false,
        durationSeconds:
            (json['durationSeconds'] as num?)?.toDouble().clamp(1.0, 12.0) ??
            6.0,
        smartTransitions: json['smartTransitions'] as bool? ?? true,
        beatMixing: json['beatMixing'] as bool? ?? true,
        curve: CrossfadeCurve.fromName(json['curve'] as String?),
        trueOverlap:
            json['trueOverlap'] as bool? ?? AppDefaults.crossmixTrueOverlap,
        overlapCurve: CrossfadeCurve.fromName(
          json['overlapCurve'] as String? ?? CrossfadeCurve.smoothSCurve.name,
        ),
        fadeOnSeek: json['fadeOnSeek'] as bool? ?? false,
        fadeOnSeekMs: (json['fadeOnSeekMs'] as num?)?.toInt().clamp(20, 1000) ?? 150,
        fadeOutOnPause: json['fadeOutOnPause'] as bool? ?? true,
        fadeInOnResume: json['fadeInOnResume'] as bool? ?? true,
      );
}

/// Cached analysis data for a song (Stage 2 cue points & Stage 3 beat info).
class CrossmixAnalysis {
  const CrossmixAnalysis({
    required this.songId,
    required this.leadInMs,
    required this.leadOutMs,
    required this.hasFadeOut,
    this.bpm,
    this.tempoConfidence,
    this.beatGridMs = const [],
    this.energyProfile = const [],
    this.fileSize,
    this.analyzedAt,
  });

  final int songId;

  /// First sound timestamp in milliseconds (skips silent intro).
  final int leadInMs;

  /// Last real-music timestamp in milliseconds (-45 dB below peak, skips silent outro).
  final int leadOutMs;

  /// True if the song's ending naturally fades out.
  final bool hasFadeOut;

  /// Estimated tempo in BPM (beats per minute).
  final double? bpm;

  /// Confidence of tempo estimate (0.0 to 1.0). Below 0.35, beat matching is skipped.
  final double? tempoConfidence;

  /// Periodic beat timestamps in milliseconds around mix regions.
  final List<int> beatGridMs;

  /// Per-second RMS energy values normalized relative to peak (0.0 to 1.0).
  final List<double> energyProfile;

  final int? fileSize;
  final int? analyzedAt;

  Duration get leadIn => Duration(milliseconds: math.max(0, leadInMs));
  Duration get leadOut => Duration(milliseconds: math.max(0, leadOutMs));

  Map<String, dynamic> toJson() => {
    'songId': songId,
    'leadInMs': leadInMs,
    'leadOutMs': leadOutMs,
    'hasFadeOut': hasFadeOut,
    if (bpm != null) 'bpm': bpm,
    if (tempoConfidence != null) 'tempoConfidence': tempoConfidence,
    if (beatGridMs.isNotEmpty) 'beatGridMs': beatGridMs,
    if (energyProfile.isNotEmpty) 'energyProfile': energyProfile,
    if (fileSize != null) 'fileSize': fileSize,
    if (analyzedAt != null) 'analyzedAt': analyzedAt,
  };

  factory CrossmixAnalysis.fromJson(Map<String, dynamic> json) =>
      CrossmixAnalysis(
        songId: json['songId'] as int? ?? 0,
        leadInMs: json['leadInMs'] as int? ?? 0,
        leadOutMs: json['leadOutMs'] as int? ?? 0,
        hasFadeOut: json['hasFadeOut'] as bool? ?? false,
        bpm: (json['bpm'] as num?)?.toDouble(),
        tempoConfidence: (json['tempoConfidence'] as num?)?.toDouble(),
        beatGridMs:
            (json['beatGridMs'] as List?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            const [],
        energyProfile:
            (json['energyProfile'] as List?)
                ?.map((e) => (e as num).toDouble())
                .toList() ??
            const [],
        fileSize: json['fileSize'] as int?,
        analyzedAt: json['analyzedAt'] as int?,
      );
}

/// An executable transition plan between two consecutive songs.
class TransitionPlan {
  const TransitionPlan({
    required this.outgoingSong,
    required this.incomingSong,
    required this.style,
    required this.outgoingTriggerOffset,
    required this.incomingStartOffset,
    required this.overlapDuration,
    this.curve = CrossfadeCurve.equalPower,
    this.speedAdjustment = 1.0,
    this.swapProgress = 0.5,
    this.filterCutoffHz,
    this.incomingBpm,
    this.trueOverlap = false,
  });

  final Song outgoingSong;
  final Song incomingSong;
  final TransitionStyle style;
  final CrossfadeCurve curve;

  /// Playback position on the outgoing song when the transition should begin.
  final Duration outgoingTriggerOffset;

  /// Start position within the incoming song (skipping silent lead-in).
  final Duration incomingStartOffset;

  /// Duration of the dual-player audio overlap.
  final Duration overlapDuration;

  /// Tempo adjustment factor applied to slower song (between 1.0 and 1.10).
  final double speedAdjustment;

  /// Progress fraction (0.0 to 1.0) where now-playing and media session swap occurs.
  final double swapProgress;

  /// Filter crossover cutoff frequency in Hz for bass swap / filter ride.
  final double? filterCutoffHz;

  /// The incoming song's tempo, for easing a beat-match speed-up back.
  final double? incomingBpm;

  /// Constant-loudness blend ([overlapGains]) instead of the classic fade.
  final bool trueOverlap;

  /// Volume gain for outgoing player at normalized progress t (0.0 .. 1.0).
  static double calculateOutgoingGain(
    double t, {
    CrossfadeCurve curve = CrossfadeCurve.equalPower,
  }) {
    final p = t.clamp(0.0, 1.0);
    return switch (curve) {
      CrossfadeCurve.equalPower => math.cos(p * math.pi / 2.0),
      CrossfadeCurve.subtleHold => math.cos(
        ((p - 0.25) / 0.75).clamp(0.0, 1.0) * math.pi / 2.0,
      ),
      CrossfadeCurve.gentleEase => 1.0 - p,
      CrossfadeCurve.smoothSCurve => 1.0 - (p * p * (3.0 - 2.0 * p)),
    };
  }

  /// Volume gain for incoming player at normalized progress t (0.0 .. 1.0).
  static double calculateIncomingGain(
    double t, {
    CrossfadeCurve curve = CrossfadeCurve.equalPower,
  }) {
    final p = t.clamp(0.0, 1.0);
    return switch (curve) {
      CrossfadeCurve.equalPower => math.sin(p * math.pi / 2.0),
      CrossfadeCurve.subtleHold => math.sin(
        (p / 0.75).clamp(0.0, 1.0) * math.pi / 2.0,
      ),
      CrossfadeCurve.gentleEase => p,
      CrossfadeCurve.smoothSCurve => p * p * (3.0 - 2.0 * p),
    };
  }

  /// Both songs' real amplitudes (0..1) for True Overlap: [curve]'s shape,
  /// scaled so the two together always have the power of one song.
  static ({double outgoing, double incoming}) overlapGains(
    double t, {
    required CrossfadeCurve curve,
  }) {
    final o = calculateOutgoingGain(t, curve: curve);
    final i = calculateIncomingGain(t, curve: curve);
    final s = 1 / math.sqrt(o * o + i * i); // never 0: the curves overlap
    return (outgoing: o * s, incoming: i * s);
  }

  /// Whether this plan is an active crossfade overlap.
  bool get hasOverlap =>
      overlapDuration > Duration.zero &&
      style != TransitionStyle.gapless &&
      style != TransitionStyle.cut;
}

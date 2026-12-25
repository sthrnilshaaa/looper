import 'dart:math' as math;
import 'dart:typed_data';

/// Turns raw (unsmoothed) spectrum frames into levels that move with the
/// song's rhythm, for the artwork visualizer.
///
/// Three things make it rhythmic where a plain smoothed spectrum isn't:
/// * **Adaptive range per band.** Each band is measured against its own
///   recent floor and peak, so a kick reads as a jump even in a loud master
///   where the absolute level barely moves (and would sit pinned near max).
///   A share of the absolute level is kept so sustained sound still shows.
/// * **Short smoothing.** Bands rise almost at once and fall within ~0.15s,
///   so they drop between beats instead of hovering.
/// * **Drum hits.** [beat] jumps when the low bands leap nearly as far as
///   their biggest leaps of the last seconds, and decays over ~0.25s. (A
///   plain "bass went up" test fired about 200 times a minute on any song.)
/// * **The voice.** [voice] follows the singing, word by word. It lifts the
///   bands voices sit in, and in passages without drums each sung phrase
///   gives a softer [beat], so every effect follows the singer too.
/// * **Sections.** [section] counts up when the sound of the song changes
///   for a while (verse to chorus), for effects that change scene.
///
/// [presence] eases to 1 while playing and 0 on pause, so effects fade in
/// and out instead of popping. Kept free of Flutter so it can be unit tested.
class VisualizerLevels {
  VisualizerLevels([int bandCount = 16])
    : bands = Float32List(bandCount),
      _targets = Float32List(bandCount),
      _floor = Float32List(bandCount),
      _peak = Float32List(bandCount),
      _before = Float32List(bandCount),
      _before2 = Float32List(bandCount),
      _recent = Float32List(bandCount),
      _usual = Float32List(bandCount);

  /// Bands below this frequency count as bass.
  static const double bassMaxHz = 180;

  static const double _bandAttackTau = 0.025;
  static const double _bandReleaseTau = 0.15;
  static const double _bassAttackTau = 0.03;
  static const double _bassReleaseTau = 0.18;
  static const double _energyAttackTau = 0.05;
  static const double _energyReleaseTau = 0.3;
  static const double _beatDecayTau = 0.25;
  static const double _presenceTau = 0.5;
  static const double _revealTau = 0.35;

  // Adaptive range: the peak falls back and the floor creeps up over a few
  // seconds, so the range follows the song's current section.
  static const double _peakDecayTau = 4;
  static const double _floorRiseTau = 3;
  // Below this range a band is treated as steady (avoids blowing up noise).
  static const double _minRange = 0.12;
  // How much of a band's value is its absolute level vs. its movement.
  static const double _absoluteShare = 0.35;

  /// Levels, low to high, each in `[0, 1]`.
  final Float32List bands;
  final Float32List _targets;
  final Float32List _floor;
  final Float32List _peak;
  // The raw bands one and two frames ago.
  final Float32List _before;
  final Float32List _before2;
  // The raw bands averaged over a few seconds and over a longer while.
  final Float32List _recent;
  final Float32List _usual;
  bool _primed = false;

  double _bassTarget = 0;
  double _energyTarget = 0;
  double _voiceTarget = 0;
  double _leftTarget = 0;
  double _rightTarget = 0;
  double _singing = 0;
  double _voiceSince = 1;
  double _lastVoiceLevel = 0;
  double _noteAge = 0;
  double _age = 0;
  double _sectionAge = 0;
  final _Hits _kicks = _Hits(0.24);
  final _Hits _hats = _Hits(0.12);
  final _Range _voiceRange = _Range();
  final _Range _toneRange = _Range();
  final _Range _loudRange = _Range();

  double bass = 0;
  double energy = 0;

  /// Stereo RMS levels (post-DSP), `[0, 1]`.
  double left = 0;
  double right = 0;

  /// Latest mono oscilloscope waveform snapshot, `[-1, 1]`.
  final Float32List wave = Float32List(37);

  /// `[0, 1]`: jumps on a kick (or a sung phrase when there are no drums),
  /// decays in ~0.25s.
  double beat = 0;
  double presence = 0;

  /// The singing, `[0, 1]`: 0 in instrumental parts, moving with the words.
  double voice = 0;

  /// The sound's brightness and loudness within the song's own recent range.
  double tone = 0;
  double loud = 0;

  /// The main note (MIDI), 0 = none.
  int note = 0;

  /// Counts up with each new part of the song.
  int section = 0;

  /// Strength of a kick, hi-hat or sung phrase that started since
  /// [takeEvents], 0 = none.
  double kick = 0;
  double hat = 0;
  double phrase = 0;

  void takeEvents() => kick = hat = phrase = 0;

  /// Eases 0 -> 1 after [clear] (the effect coming back into view), so
  /// even the parts that stay while paused (the aura's resting glow) fade
  /// in rather than pop.
  double reveal = 0;

  /// Seconds of motion so far; slows to a stop with [presence].
  double time = 0;

  /// Energy- and beat-driven clock: moves faster in energetic passages and
  /// kicks, slower in quiet ones.
  double flow = 0;

  /// Feeds one raw spectrum frame (log-spaced bands from [lowHz] to
  /// [highHz], each in `[0, 1]`), [dt] seconds after the previous one.
  void addFrame(
    Float32List input,
    double lowHz,
    double highHz, {
    double dt = 0.05,
    double voice = 0,
    double voiceLevel = 0,
    int note = 0,
    double? left,
    double? right,
    Float32List? wave,
  }) {
    final int m = input.length;
    final int n = bands.length;
    if (m == 0 || n == 0) return;
    final double peakK = _k(dt, _peakDecayTau);
    final double floorK = _k(dt, _floorRiseTau);
    double sum = 0, weighted = 0, shift = 0;
    final bool first = !_primed;
    _age += dt;
    _sectionAge += dt;
    final double recentK = math.max(_k(dt, 2.5), dt / _age);
    final double usualK = math.max(_k(dt, 14), dt / _age);
    _followVoice(voice, voiceLevel, dt);
    for (int i = 0; i < n; i++) {
      final double pos = n == 1 ? 0 : i * (m - 1) / (n - 1);
      final int lo = pos.floor();
      final int hi = math.min(lo + 1, m - 1);
      final double f = pos - lo;
      final double v = input[lo] * (1 - f) + input[hi] * f;
      if (!_primed) {
        _floor[i] = math.min(v * 0.35, 0.25);
        _peak[i] = v;
      }
      _peak[i] = v > _peak[i] ? v : _peak[i] + (v - _peak[i]) * peakK;
      _floor[i] = v < _floor[i] ? v : _floor[i] + (v - _floor[i]) * floorK;
      final double range = math.max(_peak[i] - _floor[i], _minRange);
      final double moving = ((v - _floor[i]) / range).clamp(0.0, 1.0);
      // Highs carry far less energy than lows; tilt the absolute part so
      // the whole spectrum shows, not just its left end.
      final double tilt = 1 + 0.8 * (n == 1 ? 0 : i / (n - 1));
      final double absolute = (v * tilt).clamp(0.0, 1.0);
      _targets[i] = _absoluteShare * absolute + (1 - _absoluteShare) * moving;
      sum += _targets[i];
      weighted += _targets[i] * i;
      _recent[i] += (v - _recent[i]) * recentK;
      _usual[i] += (v - _usual[i]) * usualK;
      final double d = _recent[i] - _usual[i];
      shift += d * d;
      final double leap = math.max(0.0, v - math.min(_before[i], _before2[i]));
      _before2[i] = first ? v : _before[i];
      _before[i] = v;
      final double at = i / n;
      // Bands 0..3 (~40..179 Hz, matching bassMaxHz = 180).
      if (at < 0.25) _kicks.add(leap);
      if (at >= 0.75 && at < 0.93) _hats.add(leap);
      // About 250 to 3500 Hz: the singer comes forward.
      if (at >= 0.3 && at < 0.75) {
        _targets[i] += (1 - _targets[i]) * 0.4 * _voiceTarget;
      }
    }
    _primed = true;
    _energyTarget = math.max(sum / n, 0.6 * sum / n + 0.4 * _voiceTarget);
    _leftTarget = (left ?? _energyTarget).clamp(0.0, 1.0);
    _rightTarget = (right ?? _energyTarget).clamp(0.0, 1.0);
    if (wave != null && wave.isNotEmpty) {
      final int wn = this.wave.length;
      for (int i = 0; i < wn; i++) {
        final int idx = (i * (wave.length - 1) / (wn - 1)).round();
        this.wave[i] = wave[idx].clamp(-1.0, 1.0);
      }
    }
    if (sum > 0) {
      tone += (_toneRange.at(weighted / sum / n, dt) - tone) * _k(dt, 0.07);
    }
    loud += (_loudRange.at(sum / n, dt) - loud) * _k(dt, 0.07);
    if (note > 0) {
      this.note = note;
      _noteAge = 0;
    } else {
      _noteAge += dt;
      if (_noteAge > 0.6) this.note = 0;
    }
    // A part ends when the sound has moved away from how it usually is, and
    // after 45 s at the latest.
    if ((shift / n > 0.055 * 0.055 && _sectionAge > 12) || _sectionAge > 45) {
      section++;
      _sectionAge = 0;
      _usual.setAll(0, _recent);
    }

    // Bass: the levels of every band below bassMaxHz.
    double bassSum = 0;
    int bassCount = 0;
    if (lowHz > 0 && highHz > lowHz) {
      final double ratio = math.pow(highHz / lowHz, 1 / n).toDouble();
      double edge = lowHz;
      for (int i = 0; i < n; i++) {
        final double center = edge * math.sqrt(ratio);
        edge *= ratio;
        if (center >= bassMaxHz) break;
        bassSum += _targets[i];
        bassCount++;
      }
    }
    final double bassRaw = bassCount == 0 ? _targets[0] : bassSum / bassCount;
    _bassTarget = bassRaw;

    final double drum = _kicks.take(dt, learn: !first);
    if (drum > 0) {
      kick = drum;
      beat = math.max(beat, drum);
    }
    hat = math.max(hat, _hats.take(dt, learn: !first));
  }

  /// Keeps [_voiceTarget] on the words and spots the start of a phrase.
  void _followVoice(double likely, double level, double dt) {
    _singing += (likely - _singing) * _k(dt, 0.3);
    final double words = _voiceRange.at(level, dt);
    // Below about even odds it's more likely an instrument.
    final double sure = ((_singing - 0.4) / 0.3).clamp(0.0, 1.0);
    _voiceTarget = sure * (0.25 + 0.75 * words);
    _voiceSince += dt;
    if (sure > 0.5 && level - _lastVoiceLevel > 0.06 && _voiceSince > 0.3) {
      _voiceSince = 0;
      phrase = words.clamp(0.3, 1.0);
      if (_kicks.since > 0.9) beat = math.max(beat, 0.6 * phrase);
    }
    _lastVoiceLevel += (level - _lastVoiceLevel) * _k(dt, 0.06);
  }

  /// Advances the smoothing by [dt] seconds. While not [playing] no frames
  /// arrive, so every target falls to zero and it all settles.
  void step(double dt, {required bool playing}) {
    if (dt <= 0) return;
    if (!playing) {
      _targets.fillRange(0, _targets.length, 0);
      _bassTarget = 0;
      _energyTarget = 0;
      _voiceTarget = 0;
      _leftTarget = 0;
      _rightTarget = 0;
      final double decay = math.exp(-dt / 0.12);
      for (int i = 0; i < wave.length; i++) {
        wave[i] *= decay;
      }
    }
    voice = _ease(voice, _voiceTarget, dt, 0.04, 0.2);
    for (int i = 0; i < bands.length; i++) {
      bands[i] = _ease(
        bands[i],
        _targets[i],
        dt,
        _bandAttackTau,
        _bandReleaseTau,
      );
    }
    bass = _ease(bass, _bassTarget, dt, _bassAttackTau, _bassReleaseTau);
    energy = _ease(
      energy,
      _energyTarget,
      dt,
      _energyAttackTau,
      _energyReleaseTau,
    );
    left = _ease(left, _leftTarget, dt, _bandAttackTau, _bandReleaseTau);
    right = _ease(right, _rightTarget, dt, _bandAttackTau, _bandReleaseTau);
    beat *= math.exp(-dt / _beatDecayTau);
    presence += ((playing ? 1.0 : 0.0) - presence) * _k(dt, _presenceTau);
    reveal += (1 - reveal) * _k(dt, _revealTau);
    time += dt * presence;
    flow += dt * presence * (0.45 + 1.35 * energy + 0.6 * beat);
  }

  /// The spectrum at [u] in `[0, 1]` (0 = lowest band), interpolated.
  double bandAt(double u) {
    final int n = bands.length;
    if (n == 0) return 0;
    final double pos = u.clamp(0.0, 1.0) * (n - 1);
    final int lo = pos.floor();
    final int hi = math.min(lo + 1, n - 1);
    final double f = pos - lo;
    return bands[lo] * (1 - f) + bands[hi] * f;
  }

  /// True once paused, every level has faded out and [reveal] is done, so
  /// the caller can stop ticking.
  bool get settled {
    if (presence >= 0.01 || bass >= 0.005 || energy >= 0.005) return false;
    if (voice >= 0.005 || left >= 0.005 || right >= 0.005) return false;
    if (beat >= 0.005 || reveal < 0.99) return false;
    for (final double b in bands) {
      if (b >= 0.005) return false;
    }
    return true;
  }

  /// Drops everything to rest at once (e.g. when the effect was hidden or the
  /// song changed). All adaptive ranges and hit detectors restart cleanly.
  void clear() {
    bands.fillRange(0, bands.length, 0);
    _targets.fillRange(0, _targets.length, 0);
    _floor.fillRange(0, _floor.length, 0);
    _peak.fillRange(0, _peak.length, 0);
    _recent.fillRange(0, _recent.length, 0);
    _usual.fillRange(0, _usual.length, 0);
    wave.fillRange(0, wave.length, 0);
    _primed = false;
    _bassTarget = 0;
    _energyTarget = 0;
    _voiceTarget = 0;
    _leftTarget = 0;
    _rightTarget = 0;
    _singing = 0;
    _voiceSince = 1;
    _lastVoiceLevel = 0;
    _noteAge = 0;
    _age = 0;
    _sectionAge = 0;
    _kicks.reset();
    _hats.reset();
    _voiceRange.reset();
    _toneRange.reset();
    _loudRange.reset();
    _before.fillRange(0, _before.length, 0);
    _before2.fillRange(0, _before2.length, 0);
    takeEvents();
    voice = 0;
    bass = 0;
    energy = 0;
    left = 0;
    right = 0;
    beat = 0;
    tone = 0;
    loud = 0;
    note = 0;
    section = 0;
    presence = 0;
    reveal = 0;
    flow = 0;
  }

  static double _k(double dt, double tau) => 1 - math.exp(-dt / tau);

  static double _ease(
    double current,
    double target,
    double dt,
    double attack,
    double release,
  ) =>
      current +
      (target - current) * _k(dt, target > current ? attack : release);
}

/// Finds drum hits: the bands leap nearly as far as their biggest leaps of
/// the last seconds, and not right after another hit.
class _Hits {
  final double gap;
  double since = 1;
  double _sum = 0;
  int _count = 0;
  double _top = 0.08;
  double _last = 0;

  _Hits(this.gap);

  void add(double leap) {
    _sum += leap;
    _count++;
  }

  void reset() {
    since = 1;
    _sum = 0;
    _count = 0;
    _top = 0.08;
    _last = 0;
  }

  /// The strength of a hit in the frame just added, or 0. The jump out of
  /// silence when a song starts says nothing about its drums, so it doesn't
  /// count towards the biggest leap ([learn] false).
  double take(double dt, {required bool learn}) {
    final double leap = _count == 0 ? 0 : _sum / _count;
    _sum = 0;
    _count = 0;
    since += dt;
    _top *= math.exp(-dt / 5);
    if (learn) _top = math.max(leap, _top);
    final bool hit =
        since > gap && leap > 0.035 && leap > _top * 0.55 && leap >= _last;
    _last = leap;
    if (!hit) return 0;
    since = 0;
    return (leap / _top).clamp(0.0, 1.0);
  }
}

/// Where a value sits between its own recent low and high, `[0, 1]`.
class _Range {
  double? _low;
  double? _high;

  void reset() {
    _low = null;
    _high = null;
  }

  double at(double v, double dt) {
    final double k = 1 - math.exp(-dt / 9);
    double low = _low ?? v, high = _high ?? v;
    low = v < low ? v : low + (v - low) * k;
    high = v > high ? v : high + (v - high) * k;
    _low = low;
    _high = high;
    return ((v - low) / math.max(high - low, 0.06)).clamp(0.0, 1.0);
  }
}

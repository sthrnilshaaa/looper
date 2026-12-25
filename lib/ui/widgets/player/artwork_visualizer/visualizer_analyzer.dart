import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:mpv_audio_kit/mpv_audio_kit.dart';
import 'package:looper_player/ui/widgets/player/player_spectrum.dart';

/// Number of downsampled mono samples attached to each [VisualizerFrame] for
/// real oscilloscope rendering.
const int kVisualizerWaveSamples = 37;

/// One analysed moment of the song, the input of `VisualizerLevels`.
class VisualizerFrame {
  /// When this part of the song went out, on the clock of
  /// [PcmFrame.timestamp].
  final Duration at;

  final Float32List bands;
  final double lowHz;
  final double highHz;

  /// How likely it is that someone is singing, `[0, 1]`.
  final double voice;

  /// Level of the centre of the mix where voices sit, `[0, 1]`.
  final double voiceLevel;

  /// The main note (the voice's while singing) as a MIDI number, 0 = none.
  final int note;

  /// Stereo RMS levels (post-DSP), normalized `[0, 1]` over `-60..0 dB`.
  final double left;
  final double right;

  /// Downsampled mono waveform snapshot in `[-1, 1]`, length
  /// [kVisualizerWaveSamples].
  final Float32List? wave;

  const VisualizerFrame({
    required this.at,
    required this.bands,
    required this.lowHz,
    required this.highHz,
    this.voice = 0,
    this.voiceLevel = 0,
    this.note = 0,
    this.left = 0,
    this.right = 0,
    this.wave,
  });
}

/// Listens to the player's PCM for the visualizer: the 16 bands, and the
/// voice.
///
/// Android's output takes the song in pieces of up to 150 ms, and the tap
/// shows only the last 4096 samples of each. So a piece is analysed in short
/// steps, each with the moment it plays ([VisualizerFrame.at]): taken as one
/// moment it would be 7 updates a second, up to 150 ms off the beat.
/// shortcut: what the tap leaves out (a third of a 150 ms piece) is never
/// analysed, until the plugin can hand over a longer window.
///
/// Voices are nearly always mixed in the centre and are strongly harmonic,
/// so two measures are combined: how much louder the centre is than the
/// sides between 200 and 800 Hz, and how clearly one harmonic series stands
/// out of the centre. The weights were fitted on 31 songs with timed lyrics
/// (2026-12: ROC AUC 0.82 on songs left out of the fit, about 74% of moments
/// right). A lead instrument in the centre can still pass for a voice.
class VisualizerAnalyzer {
  VisualizerAnalyzer(SpectrumSettings bands, {this.hearsVoice = true})
    : _bandsSettings = bands,
      _bands = BandProcessor(bands),
      _mid = BandProcessor(_fine),
      _side = BandProcessor(_fine);

  // 4096 points (11 Hz bins) to tell the harmonics of a low voice apart.
  static const SpectrumSettings _fine = SpectrumSettings(
    fftSize: 4096,
    bandCount: 1,
    overlapFactor: 4,
    minDb: -90,
    maxDb: 0,
  );
  static const int _notes = 73; // quarter tones, 110 to 880 Hz

  /// Off for listeners that only follow the beat: the voice is most of the
  /// work.
  bool hearsVoice;

  final SpectrumSettings _bandsSettings;
  BandProcessor _bands;
  BandProcessor _mid;
  BandProcessor _side;
  final Float32List _centre = Float32List(2048);

  static const int _step = 1024;
  PcmFrame? _last;
  // The steady clock: when the piece before went out, and its length (s).
  double _out = 0;
  double _length = 0;

  /// Drops buffered audio and timing state (e.g. on song change or player swap).
  void reset() {
    _bands = BandProcessor(_bandsSettings);
    _mid = BandProcessor(_fine);
    _side = BandProcessor(_fine);
    _last = null;
    _out = 0;
    _length = 0;
    _voice = (likely: 0, level: 0, note: 0);
  }

  /// The frames for the audio in [pcm] that wasn't there last time, oldest
  /// first. Empty while there is too little audio yet.
  List<VisualizerFrame> process(PcmFrame pcm) {
    final int total = pcm.samplesPerChannel;
    if (total == 0 || pcm.sampleRate <= 0) return const [];
    final int fresh = _freshIn(pcm);
    if (fresh == 0) return const [];
    _keepTime(pcm, fresh);
    _last = pcm;

    final _Voice voice = hearsVoice ? _voiceIn(pcm) : _voice;
    final List<VisualizerFrame> frames = [];
    // After a hole in the audio the first step fills the whole FFT, so it
    // never spans the hole.
    int from = total - fresh;
    int to = fresh == total ? math.min(total, 2 * _step) : from + _step;
    while (from < total) {
      to = math.min(to, total);
      final Float32List slice = Float32List.sublistView(
        pcm.samples,
        from * pcm.channels,
        to * pcm.channels,
      );
      final FftFrame? fft = _bands.process(
        PcmFrame(
          samples: slice,
          // The same time for all: each step is new audio.
          timestamp: Duration.zero,
          sampleRate: pcm.sampleRate,
          channels: pcm.channels,
        ),
      );
      if (fft != null) {
        final double at = _out + _length - (total - to) / pcm.sampleRate;
        final (double left, double right, Float32List wave) = _metersOf(
          slice,
          pcm.channels,
        );
        frames.add(
          VisualizerFrame(
            at: Duration(microseconds: (at * 1e6).round()),
            bands: fft.bands,
            lowHz: fft.bandLowHz,
            highHz: fft.bandHighHz,
            voice: voice.likely,
            voiceLevel: voice.level,
            note: voice.note,
            left: left,
            right: right,
            wave: wave,
          ),
        );
      }
      from = to;
      to += _step;
    }
    return frames;
  }

  /// True stereo L/R RMS (normalized over `-60..0 dB`) and a compact mono
  /// waveform snapshot for oscilloscope drawing.
  static (double, double, Float32List) _metersOf(
    Float32List samples,
    int channels,
  ) {
    final int n = channels <= 0 ? 0 : samples.length ~/ channels;
    final Float32List wave = Float32List(kVisualizerWaveSamples);
    if (n <= 0) return (0, 0, wave);
    double sumL = 0, sumR = 0;
    for (int i = 0; i < n; i++) {
      final int base = i * channels;
      final double l = samples[base].isFinite ? samples[base] : 0;
      final double r = channels >= 2
          ? (samples[base + 1].isFinite ? samples[base + 1] : 0)
          : l;
      sumL += l * l;
      sumR += r * r;
    }
    double norm(double sumSq) {
      final double db = 10 * math.log(sumSq / n + 1e-12) / math.ln10;
      return ((db + 60) / 60).clamp(0.0, 1.0);
    }

    for (int k = 0; k < kVisualizerWaveSamples; k++) {
      final int idx = (k * (n - 1) / (kVisualizerWaveSamples - 1)).round();
      final int base = idx * channels;
      double mono = 0;
      for (int c = 0; c < channels; c++) {
        final double s = samples[base + c];
        if (s.isFinite) mono += s;
      }
      wave[k] = (mono / channels).clamp(-1.0, 1.0);
    }
    return (norm(sumL), norm(sumR), wave);
  }

  /// How many samples at the end of [pcm] the frame before didn't have.
  int _freshIn(PcmFrame pcm) {
    final PcmFrame? last = _last;
    final int total = pcm.samplesPerChannel, channels = pcm.channels;
    if (last == null ||
        last.channels != channels ||
        last.sampleRate != pcm.sampleRate) {
      return total;
    }
    final double elapsed =
        (pcm.timestamp - last.timestamp).inMicroseconds / 1e6;
    final int guess = (elapsed * pcm.sampleRate).round();
    if (elapsed == 0) return 0; // read again, as after a reopening
    if (elapsed < 0 || guess >= 2 * total) return total;
    // The clock is a little off the samples: the samples decide.
    for (int d = 0; d < total; d++) {
      if (guess - d > 0 && _follows(last, pcm, guess - d)) return guess - d;
      if (d > 0 && guess + d > 0 && _follows(last, pcm, guess + d)) {
        return guess + d;
      }
    }
    return total;
  }

  /// Whether [pcm] is [last] moved on by [fresh] samples.
  static bool _follows(PcmFrame last, PcmFrame pcm, int fresh) {
    final int same = (pcm.samplesPerChannel - fresh) * pcm.channels;
    final int base = last.samples.length - same;
    if (same < 64 || base < 0) return false;
    for (int i = same - 1; i >= 0; i--) {
      if (pcm.samples[i] != last.samples[base + i]) return false;
    }
    return true;
  }

  /// Moves the clock on to the piece [pcm] ends with. Pieces go out at an
  /// uneven pace but play one right after the other, so the clock runs by
  /// their usual length and only leans towards the times they come in.
  void _keepTime(PcmFrame pcm, int fresh) {
    final double now = pcm.timestamp.inMicroseconds / 1e6;
    final double seen = fresh / pcm.sampleRate;
    final PcmFrame? last = _last;
    final double passed = last == null
        ? double.infinity
        : now - last.timestamp.inMicroseconds / 1e6;
    final double due = _out + _length;
    if (passed <= 0 || passed > 0.25) {
      // A start, a seek or a pause.
      _out = now;
      _length = math.max(_length, seen);
      return;
    }
    if (fresh < pcm.samplesPerChannel) {
      _length = seen;
    } else {
      _length += (math.max(passed, seen) - _length) * 0.2;
    }
    _out = (now - due).abs() > 0.06 ? now : due + (now - due) * 0.15;
  }

  _Voice _voiceIn(PcmFrame pcm) {
    final FftFrame? mid = _mid.process(pcm);
    final FftFrame? side = pcm.channels < 2
        ? null
        : _side.process(_sideOf(pcm));
    if (mid == null) return _voice;

    final double hz = mid.sampleRate / 4096;
    int bin(double f) => (f / hz).round().clamp(1, 2047);
    final int top = bin(8000);
    double centreSum = 0, sideSum = 0, presenceSum = 0;
    final int lo = bin(200), split = bin(800), hi = bin(3000);
    for (int i = 1; i <= top; i++) {
      final double m = _power(mid.bins[i]);
      final double s = side == null ? 0 : _power(side.bins[i]);
      final double c = math.max(0.0, m - s);
      // -70..0 dB as 0..1
      _centre[i] = ((_db(c) + 70) / 70).clamp(0.0, 1.0);
      if (i >= lo && i < split) {
        centreSum += c;
        sideSum += s;
      }
      if (i >= lo && i < hi) presenceSum += c;
    }

    double best = 0;
    int note = 0;
    for (int n = 0; n < _notes; n++) {
      final double f = 110 * math.pow(2, n / 24).toDouble();
      double score = 0;
      for (int h = 1; h <= 8; h++) {
        score += _centre[bin(h * f)] - _centre[bin((h + 0.5) * f)];
      }
      score /= 8;
      if (score > best) {
        best = score;
        note = 45 + (n / 2).round(); // 110 Hz = A2 = 45
      }
    }

    // True mono has no stereo width signal; avoid slamming width to 25 dB
    // (which biases harmonic instruments toward "voice").
    final double width = side == null
        ? 0
        : math.min(
            25,
            _db(centreSum / (split - lo) + 1e-9) -
                _db(sideSum / (split - lo) + 1e-9),
          );
    final double level = _db(presenceSum / (hi - lo));
    final double voice = level < -75
        ? 0
        : 1 / (1 + math.exp(4.2 - 17.9 * best - 0.079 * width));
    return _voice = (
      likely: voice,
      level: ((level + 75) / 55).clamp(0.0, 1.0),
      note: best > 0.05 ? note : 0,
    );
  }

  _Voice _voice = (likely: 0, level: 0, note: 0);

  static PcmFrame _sideOf(PcmFrame pcm) {
    final int n = pcm.samplesPerChannel, channels = pcm.channels;
    final Float32List out = Float32List(n);
    for (int i = 0; i < n; i++) {
      out[i] = (pcm.samples[i * channels] - pcm.samples[i * channels + 1]) / 2;
    }
    return PcmFrame(
      samples: out,
      timestamp: pcm.timestamp,
      sampleRate: pcm.sampleRate,
      channels: 1,
    );
  }

  // A bin of [_fine] (-90..0 dB as 0..1) back to power.
  static double _power(double bin) =>
      bin <= 0 ? 0 : math.pow(10, (bin * 90 - 90) / 10).toDouble();

  static double _db(double power) => 10 * math.log(power + 1e-12) / math.ln10;
}

/// What [VisualizerFrame] says about the voice.
typedef _Voice = ({double likely, double level, int note});

/// One shared PCM subscription and [VisualizerAnalyzer] per [Player], so the
/// artwork visualizer, seek bar, beat-reactive buttons, and preview sheet
/// don't duplicate FFT/voice work on the UI isolate.
class VisualizerAudioFeed {
  VisualizerAudioFeed._(this._player, this._settings);

  static final Expando<VisualizerAudioFeed> _byPlayer =
      Expando<VisualizerAudioFeed>('visualizerAudioFeed');

  static VisualizerAudioFeed of(Player player, SpectrumSettings settings) =>
      _byPlayer[player] ??= VisualizerAudioFeed._(player, settings);

  final Player _player;
  final SpectrumSettings _settings;
  final Set<VisualizerAudioSubscription> _subs = {};
  final Stopwatch _clock = Stopwatch()..start();
  StreamSubscription<PcmFrame>? _pcmSub;
  VisualizerAnalyzer? _analyzer;
  Duration? _clockGap;
  int _largeGapCount = 0;

  Duration get elapsed => _clock.elapsed;
  Duration get clockGap => _clockGap ?? Duration.zero;

  VisualizerAudioSubscription subscribe({
    required bool wantsVoice,
    required void Function(VisualizerFrame frame) onFrame,
  }) {
    final sub = VisualizerAudioSubscription._(this, wantsVoice, onFrame);
    _subs.add(sub);
    _syncVoice();
    if (_pcmSub == null) {
      PlayerSpectrum.ensureConfigured(_player);
      _pcmSub = _player.stream.pcm.listen(_onPcm);
    }
    return sub;
  }

  void _unsubscribe(VisualizerAudioSubscription sub) {
    _subs.remove(sub);
    _syncVoice();
    if (_subs.isEmpty) {
      _pcmSub?.cancel();
      _pcmSub = null;
      _analyzer?.reset();
      _clockGap = null;
      _largeGapCount = 0;
    }
  }

  void _syncVoice() {
    final bool anyVoice = _subs.any((s) => s.wantsVoice);
    _analyzer?.hearsVoice = anyVoice;
  }

  /// Drops buffered analysis state on track switch without cancelling listeners.
  void reset() {
    _analyzer?.reset();
    _clockGap = null;
    _largeGapCount = 0;
  }

  void _onPcm(PcmFrame pcm) {
    final Duration gap = _clock.elapsed - pcm.timestamp;
    final Duration? known = _clockGap;
    if (known == null || gap < known) {
      _clockGap = gap;
      _largeGapCount = 0;
    } else if (gap - known > const Duration(milliseconds: 300)) {
      // Recover if system suspend / clock skew leaves the old minimum stale.
      if (++_largeGapCount >= 6) {
        _clockGap = gap;
        _largeGapCount = 0;
      }
    } else {
      _largeGapCount = 0;
    }
    final analyzer = _analyzer ??= VisualizerAnalyzer(
      _settings,
      hearsVoice: _subs.any((s) => s.wantsVoice),
    );
    final List<VisualizerFrame> frames = analyzer.process(pcm);
    if (frames.isEmpty) return;
    for (final sub in List<VisualizerAudioSubscription>.of(_subs)) {
      for (final f in frames) {
        sub._onFrame(f);
      }
    }
  }

  /// Drains due frames from [pending] using **audio timestamp deltas**
  /// (`frame.at`) instead of wall-clock burst arrival time.
  static Duration? releaseDue(
    Queue<VisualizerFrame> pending,
    Duration now,
    Duration clockGap,
    Duration heardAfter,
    Duration? lastAt,
    void Function(VisualizerFrame frame, double dt) consume,
  ) {
    final Duration out = now - clockGap - heardAfter;
    while (pending.isNotEmpty && pending.first.at <= out) {
      final VisualizerFrame f = pending.removeFirst();
      final double dt = lastAt == null || f.at <= lastAt
          ? 0.025
          : ((f.at - lastAt).inMicroseconds / 1e6).clamp(0.01, 0.2);
      lastAt = f.at;
      consume(f, dt);
    }
    return lastAt;
  }
}

class VisualizerAudioSubscription {
  VisualizerAudioSubscription._(this._feed, this.wantsVoice, this._onFrame);

  final VisualizerAudioFeed _feed;
  final bool wantsVoice;
  final void Function(VisualizerFrame frame) _onFrame;
  bool _cancelled = false;

  VisualizerAudioFeed get feed => _feed;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _feed._unsubscribe(this);
  }
}

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:mpv_audio_kit/mpv_audio_kit.dart';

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

  const VisualizerFrame({
    required this.at,
    required this.bands,
    required this.lowHz,
    required this.highHz,
    this.voice = 0,
    this.voiceLevel = 0,
    this.note = 0,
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
    : _bands = BandProcessor(bands),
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
  final bool hearsVoice;

  final BandProcessor _bands;
  final BandProcessor _mid;
  final BandProcessor _side;
  final Float32List _centre = Float32List(2048);

  static const int _step = 1024;
  PcmFrame? _last;
  // The steady clock: when the piece before went out, and its length (s).
  double _out = 0;
  double _length = 0;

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
      final FftFrame? fft = _bands.process(
        PcmFrame(
          samples: Float32List.sublistView(
            pcm.samples,
            from * pcm.channels,
            to * pcm.channels,
          ),
          // The same time for all: each step is new audio.
          timestamp: Duration.zero,
          sampleRate: pcm.sampleRate,
          channels: pcm.channels,
        ),
      );
      if (fft != null) {
        final double at = _out + _length - (total - to) / pcm.sampleRate;
        frames.add(
          VisualizerFrame(
            at: Duration(microseconds: (at * 1e6).round()),
            bands: fft.bands,
            lowHz: fft.bandLowHz,
            highHz: fft.bandHighHz,
            voice: voice.likely,
            voiceLevel: voice.level,
            note: voice.note,
          ),
        );
      }
      from = to;
      to += _step;
    }
    return frames;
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
    final double elapsed = (pcm.timestamp - last.timestamp).inMicroseconds / 1e6;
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

    // Mono has no sides at all; past 25 dB wider says nothing more.
    final double width = math.min(
      25,
      _db(centreSum / (split - lo) + 1e-9) - _db(sideSum / (split - lo) + 1e-9),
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

import 'dart:async';

import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';

/// Where a song's music really starts and ends.
typedef MusicCues = ({Duration start, Duration end});

/// -40 and -26 dB under the song's loud level.
const _startRatio = 0.01;
const _endRatio = 0.05;

/// The cues of a finished scan; null while it runs, for silence, or when
/// mpv gives no loudness.
MusicCues? cuesFromWaveform(WaveformData wave) {
  final rms = wave.rms;
  if (wave.decoding || wave.live || rms == null || rms.isEmpty) return null;
  final loudness = <double>[
    for (var i = 0; i < rms.length; i++)
      if (wave.filled[i] == 1) rms[i],
  ];
  // An envelope that grows with playback is only filled up to the playhead.
  if (loudness.length < rms.length * 0.99) return null;
  loudness.sort();
  final loud = loudness[((loudness.length - 1) * 0.95).round()];
  if (loud < 0.001) return null;

  final bins = rms.length;
  var first = 0;
  while (wave.filled[first] != 1 || rms[first] < loud * _startRatio) {
    first++;
  }
  // A fade-out has ended once it is too quiet to cover a song change.
  var last = bins - 1;
  while (wave.filled[last] != 1 || rms[last] < loud * _endRatio) {
    last--;
  }
  return (
    start: wave.start + wave.duration * (first / bins),
    end: wave.start + wave.duration * ((last + 1) / bins),
  );
}

/// Finds [MusicCues] of the last opened song with mpv's waveform scan.
///
/// mpv runs one scan per process and shows it on every player, so a wave
/// only counts when its length is that of the song opened last.
class CueScanner {
  final _found = <String, MusicCues>{};
  Player? _player;
  String? _path;
  WaveformData? _wave;
  StreamSubscription<WaveformData?>? _sub;
  Completer<MusicCues?>? _result;

  /// [player] has just opened [path]: scan it.
  void opened(Player player, String path) {
    stop();
    if (_found.containsKey(path)) return;
    _player = player;
    _path = path;
    _result = Completer<MusicCues?>();
    _sub = player.stream.waveform.listen((wave) {
      if (wave == null || wave.decoding) return;
      _wave = wave;
      _accept();
    });
  }

  /// The cues of [path], waiting up to [timeout] for its running scan.
  Future<MusicCues?> cuesFor(
    String path, {
    Duration timeout = Duration.zero,
  }) async {
    if (path == _path) _accept();
    final known = _found[path];
    if (known != null || path != _path || timeout <= Duration.zero) {
      return known;
    }
    return _result?.future.timeout(timeout, onTimeout: () => null);
  }

  void _accept() {
    final wave = _wave, player = _player, path = _path;
    if (wave == null || player == null || path == null) return;
    final off = wave.duration - player.state.playback.duration;
    if (off.abs() > const Duration(seconds: 1)) return;
    final cues = cuesFromWaveform(wave);
    if (cues == null) return;
    _found[path] = cues;
    LoggerHelper.write(
      'CueScanner: music ${cues.start.inMilliseconds}-'
      '${cues.end.inMilliseconds}ms of ${wave.duration.inMilliseconds}ms',
    );
    _result?.complete(cues);
    _result = null;
    stop(); // the scan costs nothing once nobody listens
  }

  void stop() {
    unawaited(_sub?.cancel());
    _sub = null;
    _player = null;
    _path = null;
    _wave = null;
    _result?.complete(null);
    _result = null;
  }
}

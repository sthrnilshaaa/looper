import 'dart:async';

import 'package:mpv_audio_kit/mpv_audio_kit.dart';

/// The one spectrum preset for everything that reacts to the music (the
/// animated gradient, the artwork visualizer).
///
/// Light on purpose: a fraction of the plugin's default cost (2048-pt, 4x
/// overlap, 30 Hz), since the pipeline runs on the UI isolate. The plugin
/// only runs it while something listens to `player.stream.fft` (a broadcast
/// stream), so several listeners share one pipeline.
abstract final class PlayerSpectrum {
  static const SpectrumSettings settings = SpectrumSettings(
    fftSize: 1024,
    bandCount: 16,
    overlapFactor: 1,
    emitInterval: Duration(milliseconds: 25),
  );

  static final Expando<bool> _configured = Expando<bool>('playerSpectrum');

  /// Applies [settings] once per [Player] instance; call before listening.
  static void ensureConfigured(Player player) {
    if (_configured[player] == true) return;
    _configured[player] = true;
    player.setSpectrum(settings);
  }
}

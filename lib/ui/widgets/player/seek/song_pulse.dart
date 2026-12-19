import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' hide PlaybackState;

import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/artwork_visualizer.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/visualizer_analyzer.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/visualizer_levels.dart';
import 'package:looper_player/ui/widgets/player/player_spectrum.dart';

/// The beat of what's heard right now, for the seek bars: the artwork
/// visualizer's analysis and timing ([ArtworkVisualizer.heardAfter]) without
/// its voice part.
class SongPulse {
  SongPulse({this.demo = false, this.onHeard});

  /// Called when sound arrives to be followed.
  final VoidCallback? onHeard;

  /// A made-up 112 BPM beat instead of the player (the settings preview).
  final bool demo;

  final VisualizerLevels levels = VisualizerLevels();

  /// Strength of a beat that landed in the last [advance], 0 = none.
  double hit = 0;

  /// True in the [advance] a new part of the song started.
  bool newPart = false;

  /// Whether sound is waiting for its moment.
  bool get waiting => _pending.isNotEmpty;

  Player? _player;
  StreamSubscription<PcmFrame>? _sub;
  VisualizerAnalyzer? _analyzer;
  final Queue<VisualizerFrame> _pending = Queue();
  final Stopwatch _clock = Stopwatch()..start();
  Duration? _clockGap;
  Duration? _lastFed;
  int _section = 0;
  double _demoTime = 0;

  /// Listens to [player], or to nothing.
  void listen(Player? player) {
    if (identical(player, _player)) return;
    _sub?.cancel();
    _sub = null;
    _pending.clear();
    _player = player;
    if (player == null) return;
    PlayerSpectrum.ensureConfigured(player);
    _sub = player.stream.pcm.listen(_onPcm);
  }

  void _onPcm(PcmFrame pcm) {
    final Duration gap = _clock.elapsed - pcm.timestamp;
    final Duration? known = _clockGap;
    _clockGap = known == null || gap < known ? gap : known;
    _pending.addAll(
      (_analyzer ??= VisualizerAnalyzer(
        ArtworkVisualizer.analysis,
        hearsVoice: false,
      )).process(pcm),
    );
    while (_pending.length > 40) {
      _pending.removeFirst();
    }
    if (waiting) onHeard?.call();
  }

  void advance(double dt, {required bool playing}) {
    hit = 0;
    if (demo) {
      _advanceDemo(dt, playing: playing);
      return;
    }
    final Duration now = _clock.elapsed;
    final Duration out =
        now - (_clockGap ?? Duration.zero) - ArtworkVisualizer.heardAfter;
    while (_pending.isNotEmpty && _pending.first.at <= out) {
      final VisualizerFrame f = _pending.removeFirst();
      final Duration? last = _lastFed;
      _lastFed = now;
      levels.addFrame(
        f.bands,
        f.lowHz,
        f.highHz,
        dt: last == null
            ? 0.05
            : ((now - last).inMicroseconds / 1e6).clamp(0.01, 0.2),
      );
    }
    levels.step(dt, playing: playing);
    if (playing) hit = levels.kick;
    levels.takeEvents();
    newPart = playing && levels.section != _section;
    _section = levels.section;
  }

  void _advanceDemo(double dt, {required bool playing}) {
    const double beat = 60 / 112;
    final double before = _demoTime;
    if (playing) _demoTime += dt;
    levels.step(dt, playing: playing);
    if (!playing) return;
    if ((before / beat).floor() != (_demoTime / beat).floor()) {
      hit = (_demoTime / beat).floor().isEven ? 1 : 0.7;
      levels.beat = hit;
    }
    final double since = _demoTime % beat;
    levels
      ..bass = 0.25 + 0.65 * math.exp(-since * 7)
      ..loud = 0.5 + 0.35 * math.sin(_demoTime * 0.7);
  }

  void dispose() => listen(null);
}

/// Rebuilds [builder] with the beat, `[0, 1]`: 1 as it lands, then falling
/// away. For the bars that only swell with the song. 0 while [enabled] is
/// off, animations are turned off, or nothing plays.
class BeatBuilder extends ConsumerStatefulWidget {
  final bool enabled;

  /// Whether to follow the made-up beat, and while it "plays".
  final bool demo;
  final bool demoPlaying;

  final Widget Function(BuildContext context, double beat) builder;

  const BeatBuilder({
    super.key,
    required this.enabled,
    this.demo = false,
    this.demoPlaying = false,
    required this.builder,
  });

  @override
  ConsumerState<BeatBuilder> createState() => _BeatBuilderState();
}

class _BeatBuilderState extends ConsumerState<BeatBuilder>
    with SingleTickerProviderStateMixin {
  late final SongPulse _pulse = SongPulse(demo: widget.demo, onHeard: _run);
  late final Ticker _ticker = createTicker(_onTick);
  final ValueNotifier<double> _beat = ValueNotifier(0);
  Duration? _last;
  bool _playing = false;

  void _onTick(Duration elapsed) {
    final Duration? last = _last;
    _last = elapsed;
    if (last == null) return;
    final double dt = ((elapsed - last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _pulse.advance(dt, playing: _playing);
    final double beat = _pulse.levels.beat;
    // Small steps can't be seen, and each one is a rebuild.
    if ((beat - _beat.value).abs() > 0.03) {
      _beat.value = beat;
    } else if (beat < 0.03 && _beat.value != 0) {
      _beat.value = 0;
    }
    // Rests without sound: paused, or a stream still loading.
    final bool more = _playing && (widget.demo || _pulse.waiting);
    if (!more && _beat.value == 0) _ticker.stop();
  }

  void _run() {
    if (!mounted || !_playing || _ticker.isActive) return;
    _last = null;
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _pulse.dispose();
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool on =
        widget.enabled &&
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context);
    _playing =
        on &&
        (widget.demo
            ? widget.demoPlaying
            : ref.watch(playbackProvider.select((p) => p.isPlaying)));
    if (!widget.demo) {
      // Crossfades swap players: look again with each song.
      ref.watch(playbackProvider.select((p) => p.currentSong?.id));
      _pulse.listen(_playing ? playerOf(ref) : null);
    }
    if (widget.demo) _run();
    return ValueListenableBuilder(
      valueListenable: _beat,
      builder: (context, beat, _) => widget.builder(context, on ? beat : 0),
    );
  }
}

/// The player to listen to; null where there is none (tests).
Player? playerOf(WidgetRef ref) {
  try {
    return ref.read(audioServiceProvider).player;
  } catch (e) {
    debugPrint('Seek bar beat: $e');
    return null;
  }
}

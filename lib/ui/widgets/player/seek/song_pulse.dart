import 'package:looper_player/core/motion/paced_ticker.dart';
import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' hide PlaybackState;

import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/artwork_visualizer.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/visualizer_analyzer.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/visualizer_levels.dart';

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
  VisualizerAudioSubscription? _sub;
  final Queue<VisualizerFrame> _pending = Queue();
  Duration? _lastFrameAt;
  int _section = 0;
  double _demoTime = 0;

  /// Listens to [player], or to nothing.
  void listen(Player? player) {
    if (identical(player, _player)) return;
    _sub?.cancel();
    _sub = null;
    _pending.clear();
    _lastFrameAt = null;
    _player = player;
    if (player == null) return;
    _sub = VisualizerAudioFeed.of(
      player,
      ArtworkVisualizer.analysis,
    ).subscribe(wantsVoice: false, onFrame: _onFrame);
  }

  /// Drops buffered state when the active track changes on the same player.
  void reset() {
    _pending.clear();
    _lastFrameAt = null;
    _section = 0;
    levels.clear();
    _sub?.feed.reset();
  }

  void _onFrame(VisualizerFrame frame) {
    _pending.add(frame);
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
    final sub = _sub;
    if (sub != null) {
      final feed = sub.feed;
      _lastFrameAt = VisualizerAudioFeed.releaseDue(
        _pending,
        feed.elapsed,
        feed.clockGap,
        ArtworkVisualizer.heardAfter,
        _lastFrameAt,
        (f, fdt) => levels.addFrame(
          f.bands,
          f.lowHz,
          f.highHz,
          dt: fdt,
          left: f.left,
          right: f.right,
          wave: f.wave,
        ),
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
  late final PacedTicker _ticker = PacedTicker(
    this,
    _onTick,
    interval: const Duration(milliseconds: 16),
  );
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

  String? _lastSongId;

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
            : ref.watch(playbackProvider.select((p) => p.isPlayingHere)));
    if (!widget.demo) {
      // Crossfades swap players and track switches need a clean reset.
      final String? songId = ref.watch(
        playbackProvider.select((p) => p.currentSong?.id.toString()),
      );
      if (songId != _lastSongId) {
        _lastSongId = songId;
        _pulse.reset();
      }
      _pulse.listen(_playing ? playerOf(ref) : null);
    }
    if (!on) {
      _ticker.stop();
    } else if (widget.demo || !widget.demo && _playing) {
      // Also picks up again after TickerMode was off.
      _run();
    }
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

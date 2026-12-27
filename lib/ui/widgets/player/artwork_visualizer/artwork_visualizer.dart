import 'package:looper_player/core/motion/paced_ticker.dart';
import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' hide PlaybackState;

import 'package:looper_player/core/providers/player_expand_provider.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/ui/android/shell/music_bar/fluid_player_motion.dart'
    show kFluidHandoff;
import 'package:looper_player/core/utils/artwork_colors.dart';
import 'package:looper_player/ui/widgets/common/cover_resize_image.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/domain/artwork_visualizer_style.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/android/player/expanded/visualizer_full_screen.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';

import 'visualizer_analyzer.dart';
import 'visualizer_levels.dart';
import 'visualizer_scenes.dart';

import 'package:looper_player/core/theme/app_tokens.dart';
part 'visualizer_painters.dart';

/// Wraps the Now Playing artwork with a music-reactive effect (the "Artwork
/// visualizer" setting): a glow or spectrum ring around it, a wave or bars
/// over its bottom edge, or the cover gently breathing with the bass.
///
/// Built to stay cheap, like the animated gradient:
/// * only the effect's own small layers repaint (capped at ~30 fps), the
///   artwork itself is never rebuilt - except the breathing scale, which
///   only rebuilds a Transform;
/// * it runs its own raw analysis ([ArtworkVisualizer.analysis]) on the player's PCM feed
///   (shared with the gradient's FFT, one poll): unclipped and unsmoothed,
///   so [VisualizerLevels] can follow the rhythm, then held back by
///   [ArtworkVisualizer.heardAfter] so it lands with what's heard;
/// * the ticker and the PCM subscription only run while the effect is on
///   and visible (tickers enabled, app resumed, animations not disabled,
///   not [suspended]); on pause everything eases out and the ticker stops;
/// * with the effect off it's a plain pass-through: no ticker, no FFT.
///
/// A scene ([ArtworkVisualizerType.scenes]) covers the artwork while the
/// music plays and gives it back on pause.
///
/// The widget tree is the same for every effect (including none), so
/// switching effects never remounts the artwork.
class ArtworkVisualizer extends ConsumerStatefulWidget {
  final Widget child;

  /// The artwork file, for the "Artwork" colors.
  final String? artPath;

  /// Hide the effect for now (e.g. while the cover is swiped aside).
  final bool suspended;

  final double borderRadius;

  /// Optional custom border radius (for Arc, Asymmetric, etc.).
  final BorderRadius? borderRadiusGeometry;

  /// Optional custom clipper for M3 Expressive / Scallop shapes.
  final CustomClipper<Path>? frontClipper;

  /// True for circular artwork (Disc style).
  final bool isCircle;

  /// Overrides the player layout style used to resolve the active effect.
  final String? playerStyle;

  /// Overrides the style from settings (the settings preview).
  final ArtworkVisualizerStyle? style;

  /// Drive the effect from a made-up spectrum that always "plays", instead
  /// of the player - for the settings preview.
  final bool demo;

  /// Pause PCM/FFT/shader work while the player expand animation is in flight.
  /// Always enabled automatically inside `VisualizerControls` and [fullScreen].
  final bool followExpandProgress;

  /// The full-screen backdrop: the scene stays while paused.
  final bool fullScreen;

  /// How far up from its bottom edge the artwork fades out (the immersive
  /// players), so a scene over it fades the same way.
  final double fadeHeight;

  /// Only draw scenes here, not the effects made for framed covers.
  final bool scenesOnly;

  const ArtworkVisualizer({
    super.key,
    required this.child,
    this.artPath,
    this.suspended = false,
    this.borderRadius = 12,
    this.borderRadiusGeometry,
    this.frontClipper,
    this.isCircle = false,
    this.playerStyle,
    this.style,
    this.demo = false,
    this.followExpandProgress = false,
    this.fullScreen = false,
    this.fadeHeight = 0,
    this.scenesOnly = false,
  });

  /// How long after the player sends a moment of the song out it is heard:
  /// Android's output buffer and mixer (228 ms on a Nothing Phone 1), less
  /// the ~30 ms the analysis and the smoothing take.
  /// shortcut: one value for every output, so Bluetooth runs early; measure
  /// the route's latency if that bothers anyone.
  static const Duration heardAfter = Duration(milliseconds: 200);

  /// The visualizer's own analysis of the player's PCM feed, separate from
  /// the shared FFT preset (which the gradient's calm tuning depends on):
  /// * the full dB range up to 0 dBFS (a full-scale sine reads about
  ///   -6 dB here) - with the plugin's default -30 dB ceiling a loudly
  ///   mastered song's bass sits at max the whole time, so kicks don't
  ///   register;
  /// * no plugin smoothing - its slow release (~0.5 s) kept levels from
  ///   dropping between beats; VisualizerLevels smooths briefly instead;
  /// * 2048 points (23 Hz bins at 48 kHz) so the bass bands each span
  ///   several bins instead of one noisy one, and a 40 Hz floor so the
  ///   lowest band isn't the DC bin.
  static const SpectrumSettings analysis = SpectrumSettings(
    fftSize: 2048,
    bandCount: 16,
    bandLowHz: 40,
    bandHighHz: 16000,
    overlapFactor: 2,
    attackSmoothing: 1,
    releaseSmoothing: 1,
    minDb: -70,
    maxDb: 0,
  );

  @override
  ConsumerState<ArtworkVisualizer> createState() => _ArtworkVisualizerState();
}

class _ArtworkVisualizerState extends ConsumerState<ArtworkVisualizer>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  // ~45 fps so transient kicks and rhythmic pulses land with the audio.
  static const Duration _paintInterval = Duration(milliseconds: 22);
  // A scene moves all over, where 45 fps shows.
  static const Duration _scenePaintInterval = Duration(milliseconds: 15);

  PacedTicker? _ticker;
  late final AnimationController _colorAnim = AnimationController(
    vsync: this,
    duration: AppDurations.extraLong1,
  );
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  late final Listenable _repaint = Listenable.merge([_frame, _colorAnim]);
  final _VisualizerScene _scene = _VisualizerScene();
  final Float32List _demoBands = Float32List(16);
  double _demoSince = 0;

  VisualizerAudioSubscription? _audioSub;
  late final SceneInput _input = SceneInput(_scene.levels);
  VisualizerScene? _picture;
  ArtworkVisualizerType? _pictureType;
  List<Color>? _wantedPalette;
  SceneCover? _cover;
  String? _coverPath;
  Player? _subscribedPlayer;
  // Analysed frames waiting to be heard, oldest first.
  final Queue<VisualizerFrame> _pending = Queue<VisualizerFrame>();
  Duration? _lastFrameAt;
  Duration? _lastElapsed;
  Duration _lastPaint = Duration.zero;
  Object? _lastSongId;
  bool _awaitingSongPosition = false;

  _ScenePalette? _fromPalette;
  _ScenePalette? _toPalette;
  ArtworkColors? _artColors;
  String? _artColorsPath;
  int _artToken = 0;

  ArtworkVisualizerStyle _style = const ArtworkVisualizerStyle();
  bool _playing = false;
  bool _tickerModeOn = true;
  bool _resumed = true;
  bool _reduceMotion = false;
  // Hold PCM/FFT/shader work while the Fluid Player is collapsed or mid-motion
  // (same pattern as AnimatedPlayerGradient.followExpandProgress).
  ValueNotifier<double>? _expand;
  bool _expandAllows = true;
  bool _syncQueued = false;

  bool get _enabled =>
      _style.type != ArtworkVisualizerType.none && !_reduceMotion;

  bool get _active =>
      _enabled &&
      _tickerModeOn &&
      _resumed &&
      _expandAllows &&
      !widget.suspended &&
      !_stoodIn;

  bool get _hardHidden =>
      !_tickerModeOn ||
      !_resumed ||
      widget.suspended ||
      _stoodIn ||
      (_expand != null && _expand!.value <= 0.01);

  // Whether this is the cover on the real player while the full-screen
  // visualizer stands in for it.
  bool _stoodIn = false;

  bool get _isPlaying => widget.demo || _playing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _resumed = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (!widget.demo) _listenPlayback();
    _colorAnim.addListener(() {
      _scene.palette = _ScenePalette.lerp(
        _fromPalette!,
        _toPalette!,
        AppCurves.inOut.transform(_colorAnim.value),
      );
    });
  }

  bool _listeningPlayback = false;

  void _listenPlayback() {
    if (_listeningPlayback) return;
    _listeningPlayback = true;
    _playing = ref.read(playbackProvider).isPlayingHere;
    ref.listenManual(playbackProvider.select((s) => s.isPlayingHere), (
      _,
      playing,
    ) {
      _playing = playing;
      _sync();
    });
    // Crossmix swaps between two Player instances on song transitions; re-check
    // `audioServiceProvider.player` and reset track-local state cleanly.
    _lastSongId = ref.read(playbackProvider).currentSong?.id;
    ref.listenManual(playbackProvider.select((s) => s.currentSong?.id), (
      _,
      songId,
    ) {
      if (songId == _lastSongId) return;
      _lastSongId = songId;
      _input.position = 0;
      _awaitingSongPosition = true;
      _pending.clear();
      _lastFrameAt = null;
      _audioSub?.feed.reset();
      _scene.levels.clear();
      _sync();
    });
  }

  bool _followExpand = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerModeOn = TickerMode.of(context);
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool shouldFollow =
        !widget.demo &&
        (widget.followExpandProgress ||
            widget.fullScreen ||
            VisualizerControls.isPlayer(context));
    if (shouldFollow != _followExpand || (shouldFollow && _expand == null)) {
      _syncExpandListener(shouldFollow);
    }
  }

  void _syncExpandListener(bool shouldFollow) {
    _followExpand = shouldFollow;
    if (!shouldFollow) {
      _expand?.removeListener(_onExpand);
      _expand = null;
      _expandAllows = true;
      return;
    }
    if (_expand != null) return;
    final expand = ref.read(playerExpandProgressProvider)
      ..addListener(_onExpand);
    _expand = expand;
    _expandAllows = expand.value >= kFluidHandoff;
  }

  void _onExpand() {
    final bool allows = _expand!.value >= kFluidHandoff;
    if (allows != _expandAllows) {
      _expandAllows = allows;
      // Kick cover/color extraction once settled open if deferred mid-flight.
      if (allows && _enabled) {
        if (_style.colors == ArtworkVisualizerColors.artwork &&
            _artColorsPath != widget.artPath) {
          _loadArtColors();
        }
        if (_style.type.isScene && _coverPath != widget.artPath) {
          _loadCover();
        }
      }
      _sync();
    } else if (!allows && _expand!.value <= 0.01 && _scene.levels.reveal > 0) {
      _sync();
    }
  }

  @override
  void didUpdateWidget(covariant ArtworkVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The settings preview switches from its demo to the real audio when a
    // song starts playing.
    if (!widget.demo) _listenPlayback();
    if (oldWidget.demo != widget.demo ||
        oldWidget.followExpandProgress != widget.followExpandProgress ||
        oldWidget.fullScreen != widget.fullScreen) {
      final bool shouldFollow =
          !widget.demo &&
          (widget.followExpandProgress ||
              widget.fullScreen ||
              VisualizerControls.isPlayer(context));
      _syncExpandListener(shouldFollow);
    }
    if (oldWidget.suspended != widget.suspended ||
        oldWidget.demo != widget.demo) {
      _sync();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _sync();
  }

  /// Picks the effect colors for the current style and artwork, loading the
  /// artwork's colors when needed. Until they arrive the theme's stay.
  void _updatePalette() {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final _ScenePalette next;
    switch (_style.colors) {
      case ArtworkVisualizerColors.white:
        next = const _ScenePalette(Colors.white, Color(0xFFE6E6E6));
      case ArtworkVisualizerColors.theme:
        next = _ScenePalette(
          readableOnDark(scheme.primary),
          readableOnDark(scheme.tertiary),
        );
      case ArtworkVisualizerColors.artwork:
        // Only extract while the effect is on and settled: isolate work per song.
        if (_enabled && _expandAllows && _artColorsPath != widget.artPath) {
          _loadArtColors();
        }
        final ArtworkColors? art = _artColors;
        next = art == null
            ? _ScenePalette(
                readableOnDark(scheme.primary),
                readableOnDark(scheme.tertiary),
              )
            : _ScenePalette(
                readableOnDark(art.primary),
                readableOnDark(art.secondary),
              );
    }
    if (_toPalette == null) {
      _fromPalette = _toPalette = _scene.palette = next;
      return;
    }
    if (next == _toPalette) return;
    // Cross-fade from wherever the current fade has got to.
    _fromPalette = _scene.palette;
    _toPalette = next;
    _colorAnim.forward(from: 0);
  }

  Future<void> _loadArtColors() async {
    final String? path = widget.artPath;
    _artColorsPath = path;
    final int token = ++_artToken;
    if (path == null) {
      _artColors = null;
      return;
    }
    try {
      final ArtworkColors? art = await ArtworkColors.fromProvider(
        artImage(path),
      );
      if (!mounted || token != _artToken) return;
      _artColors = art;
      _updatePalette();
    } catch (_) {
      // Keep the theme colors.
    }
  }

  /// Gets the scene for the picked style going, with the cover it draws.
  void _updateScene() {
    final ArtworkVisualizerType type = _style.type;
    if (!_enabled || !type.isScene) {
      _picture = null;
      _pictureType = null;
      return;
    }
    if (_pictureType != type) {
      _pictureType = type;
      _picture = widget.demo
          ? VisualizerScene.create(type)
          : VisualizerScene.shared(type);
    }
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final List<Color> base = switch (_style.colors) {
      ArtworkVisualizerColors.white => const [
        Colors.white,
        Color(0xFFBDBDBD),
        Color(0xFFE6E6E6),
        Color(0xFF8C8C8C),
      ],
      ArtworkVisualizerColors.artwork when _artColors != null =>
        _artColors!.accents,
      _ => [scheme.primary, scheme.tertiary, scheme.secondary],
    };
    _wantedPalette = [
      for (int i = 0; i < 4; i++)
        // Covers with fewer colors repeat them, lighter.
        Color.lerp(
          readableOnDark(base[i % base.length]),
          Colors.white,
          i < base.length ? 0 : 0.35,
        )!,
      Color.lerp(Colors.black, readableOnDark(base.first), 0.13)!,
    ];
    _input.gain = _style.gain;
    if (_expandAllows && _coverPath != widget.artPath) _loadCover();
  }

  Future<void> _loadCover() async {
    final String? path = widget.artPath;
    _coverPath = path;
    if (path == null) return;
    try {
      final ui.Image whole = await ArtworkColors.load(
        CoverResizeImage(artImage(path), width: 512, height: 512),
      );
      final ui.Image image = await _square(whole, 512);
      final ui.Image tiny = await _square(whole, SceneCover.size);
      whole.dispose();
      final ByteData? pixels = await tiny.toByteData();
      if (!mounted || path != _coverPath || pixels == null) {
        image.dispose();
        tiny.dispose();
        return;
      }
      _input.cover?.dispose();
      _input.cover = _cover = SceneCover(
        image,
        tiny,
        pixels.buffer.asUint8List(),
      );
      _frame.value++;
    } catch (_) {
      // No cover to draw: those scenes show their backdrop.
    }
  }

  /// The middle square of [image] (a video thumbnail is wider than tall).
  static Future<ui.Image> _square(ui.Image image, int side) async {
    final double cut = math.min(image.width, image.height).toDouble();
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      image,
      Rect.fromCenter(
        center: Offset(image.width / 2, image.height / 2),
        width: cut,
        height: cut,
      ),
      Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()),
      Paint()..filterQuality = FilterQuality.medium,
    );
    final ui.Picture picture = recorder.endRecording();
    try {
      return await picture.toImage(side, side);
    } finally {
      picture.dispose();
    }
  }

  /// Moves the scene on by [dt] seconds.
  void _stepScene(double dt) {
    final VisualizerScene? picture = _picture;
    final List<Color>? wanted = _wantedPalette;
    if (picture == null || wanted == null) return;
    final VisualizerLevels levels = _scene.levels;
    _input.flow += dt * levels.presence * (0.35 + 1.5 * levels.energy);
    final double k = 1 - math.exp(-dt / 0.4);
    _input.palette = [
      for (int i = 0; i < 5; i++) Color.lerp(_input.palette[i], wanted[i], k)!,
    ];
    if (widget.demo) {
      _input.position += dt;
    } else {
      final PlaybackState playback = ref.read(playbackProvider);
      _input.song = playback.currentSong?.id;
      // The player reports its position a few times a second at most: run
      // on between reports and only follow real jumps. Wait for position to
      // actually reset after a song switch so stale timestamps don't stamp
      // Bloom petals at the old song's offset.
      final double real = playback.position.inMicroseconds / 1e6;
      if (_awaitingSongPosition) {
        if (real < 1.5) {
          _awaitingSongPosition = false;
          _input.position = real;
        } else if (_playing) {
          _input.position += dt;
        }
      } else {
        if (_playing) _input.position += dt;
        if ((real - _input.position).abs() > 1.2) _input.position = real;
      }
    }
    picture.advance(dt, _input);
  }

  /// Starts or stops the FFT subscription and the ticker to match what is
  /// actually needed right now.
  void _sync() {
    if (!mounted) return;
    final bool wantAudio = _active && _isPlaying && !widget.demo;
    if (wantAudio) {
      final player = ref.read(audioServiceProvider).player;
      if (!identical(_subscribedPlayer, player) || _audioSub == null) {
        _audioSub?.cancel();
        _pending.clear();
        _lastFrameAt = null;
        _subscribedPlayer = player;
        _audioSub = VisualizerAudioFeed.of(
          player,
          ArtworkVisualizer.analysis,
        ).subscribe(wantsVoice: true, onFrame: _onFrame);
      }
    } else if (_audioSub != null) {
      _audioSub!.cancel();
      _audioSub = null;
      _subscribedPlayer = null;
      _pending.clear();
      _lastFrameAt = null;
    }

    if (!_active && _hardHidden && _scene.levels.reveal > 0) {
      // Hidden: nothing to ease out on screen, so rest at once and come
      // back fading in. While mid-close (0.01 < p < kFluidHandoff), keep the
      // last frame visible as the panel shrinks instead of flashing empty.
      _scene.levels.clear();
      _pending.clear();
      _lastFrameAt = null;
      _frame.value++;
    }

    final bool wantTick = _active && (_isPlaying || !_scene.levels.settled);
    final interval = _style.type.isScene ? _scenePaintInterval : _paintInterval;
    if (_ticker?.interval != interval) {
      _ticker?.dispose();
      _ticker = PacedTicker(this, _onTick, interval: interval);
    }
    final ticker = _ticker!;
    if (wantTick && !ticker.isActive) {
      _lastElapsed = null;
      _lastPaint = Duration.zero;
      ticker.start();
    } else if (!wantTick && ticker.isActive) {
      ticker.stop();
    }
  }

  void _onFrame(VisualizerFrame frame) {
    _pending.add(frame);
    // A burst after a hitch shouldn't pile up; the newest frames matter.
    while (_pending.length > 40) {
      _pending.removeFirst();
    }
  }

  /// Feeds the analysed frames that are heard by now.
  void _releaseDue() {
    final sub = _audioSub;
    if (sub == null) return;
    final feed = sub.feed;
    _lastFrameAt = VisualizerAudioFeed.releaseDue(
      _pending,
      feed.elapsed,
      feed.clockGap,
      ArtworkVisualizer.heardAfter,
      _lastFrameAt,
      (f, dt) => _scene.levels.addFrame(
        f.bands,
        f.lowHz,
        f.highHz,
        dt: dt,
        voice: f.voice,
        voiceLevel: f.voiceLevel,
        note: f.note,
        left: f.left,
        right: f.right,
        wave: f.wave,
      ),
    );
  }

  void _onTick(Duration elapsed) {
    final Duration? last = _lastElapsed;
    _lastElapsed = elapsed;
    if (last == null) return;
    // Clamped so a long frame hitch never makes the effect jump.
    final double dt = ((elapsed - last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    final levels = _scene.levels;
    if (widget.demo) {
      _feedDemo(elapsed.inMicroseconds / 1e6, dt);
    } else {
      _releaseDue();
    }
    levels.step(dt, playing: _isPlaying);
    _stepScene(dt);
    levels.takeEvents();

    if (elapsed - _lastPaint >=
        (_picture == null ? _paintInterval : _scenePaintInterval)) {
      _lastPaint = elapsed;
      _frame.value++;
    }
    if (!_isPlaying && levels.settled) {
      _frame.value++;
      _sync();
    }
  }

  /// A made-up but music-like spectrum: a bass line thumping at ~2 beats
  /// a second over slowly wandering mids and highs.
  final Float32List _demoWave = Float32List(kVisualizerWaveSamples);

  void _feedDemo(double t, double dt) {
    // Match the real feed's 40 frames/sec cadence so onsets look the same.
    _demoSince += dt;
    if (_demoSince < 0.025) return;
    final double frameDt = _demoSince;
    _demoSince = 0;
    final double beat = math
        .pow(0.5 + 0.5 * math.cos(t * 2 * math.pi * 1.9), 6)
        .toDouble();
    for (int i = 0; i < _demoBands.length; i++) {
      final double x = i / (_demoBands.length - 1);
      final double wander = 0.5 + 0.5 * math.sin(t * (1.3 + x * 2.1) + i * 1.7);
      final double v =
          (1 - x) * (0.35 + 0.55 * beat) + x * 0.45 * wander + 0.08;
      _demoBands[i] = (v * (1 - 0.35 * x)).clamp(0.0, 1.0);
    }
    for (int i = 0; i < _demoWave.length; i++) {
      final double u = i / (_demoWave.length - 1);
      _demoWave[i] =
          (math.sin(u * 16 + t * 9) * (0.25 + 0.55 * beat) +
                  0.2 * math.sin(u * 38 - t * 14))
              .clamp(-1.0, 1.0);
    }
    // A singer who comes and goes every few seconds, on a slow tune.
    final double sings = math.sin(t * 0.8) > -0.3 ? 1 : 0;
    _scene.levels.addFrame(
      _demoBands,
      40,
      16000,
      dt: frameDt,
      voice: sings,
      voiceLevel: sings * (0.5 + 0.4 * math.sin(t * 7).abs()),
      note: 57 + const [0, 3, 5, 7, 10][(t * 0.7).floor() % 5],
      left: (0.45 + 0.45 * beat + 0.1 * math.sin(t * 2.3)).clamp(0.0, 1.0),
      right: (0.45 + 0.45 * beat - 0.1 * math.sin(t * 2.3)).clamp(0.0, 1.0),
      wave: _demoWave,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _expand?.removeListener(_onExpand);
    _audioSub?.cancel();
    _cover?.dispose();
    _ticker?.dispose();
    _colorAnim.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _style =
        widget.style ??
        ref.watch(settingsProvider.select(ArtworkVisualizerStyle.fromSettings));
    final String activePlayerStyle =
        widget.playerStyle ??
        ref.watch(settingsProvider.select((s) => s.playerStyle));
    final StyleVisualizerEffect? effect = _enabled && !widget.scenesOnly
        ? _style.resolveEffect(activePlayerStyle)
        : null;
    final BorderRadius resolvedRadius =
        widget.borderRadiusGeometry ??
        BorderRadius.circular(widget.borderRadius);
    _scene
      ..effect = effect
      ..gain = _style.gain
      ..radius = widget.borderRadius
      ..resolvedRadius = resolvedRadius
      ..isCircle = widget.isCircle
      ..light = Theme.of(context).brightness == Brightness.light;
    final bool onPlayer =
        !widget.fullScreen && VisualizerControls.isPlayer(context);
    _stoodIn = onPlayer && ref.watch(visualizerFullScreenProvider).isOn;
    _updatePalette();
    _updateScene();
    // Start/stop after this frame: _sync can bump the repaint notifier.
    if (!_syncQueued) {
      _syncQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _syncQueued = false;
        _sync();
      });
    }

    final bool hasBack = effect != null && _VisualizerPainter.hasBack(effect);
    final VisualizerScene? picture = _picture;
    final bool hasFront =
        picture != null ||
        (effect != null && _VisualizerPainter.hasFront(effect));

    Widget clipFront(Widget child) {
      if (widget.frontClipper != null) {
        return ClipPath(clipper: widget.frontClipper, child: child);
      }
      if (widget.isCircle) {
        return ClipOval(child: child);
      }
      return ClipRRect(borderRadius: resolvedRadius, child: child);
    }

    Widget layer(bool front, bool show) => Positioned.fill(
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: show && !widget.suspended && !_stoodIn ? 1 : 0,
          duration: AppDurations.medium1,
          child: show
              ? RepaintBoundary(
                  child: front
                      ? clipFront(
                          CustomPaint(
                            painter: picture != null
                                ? _ScenePainter(
                                    picture: picture,
                                    input: _input,
                                    solid: widget.fullScreen,
                                    fadeHeight: widget.fadeHeight,
                                    repaint: _repaint,
                                  )
                                : _VisualizerPainter(
                                    scene: _scene,
                                    effect: effect!,
                                    front: true,
                                    repaint: _repaint,
                                  ),
                          ),
                        )
                      : CustomPaint(
                          painter: _VisualizerPainter(
                            scene: _scene,
                            effect: effect!,
                            front: false,
                            repaint: _repaint,
                          ),
                        ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );

    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        layer(false, hasBack),
        if (onPlayer) HiddenInVisualizer(child: widget.child) else widget.child,
        layer(true, hasFront),
      ],
    );
  }
}

/// Paints a scene over the artwork, or on its own when [solid].
class _ScenePainter extends CustomPainter {
  final VisualizerScene picture;
  final SceneInput input;
  final bool solid;
  final double fadeHeight;

  _ScenePainter({
    required this.picture,
    required this.input,
    required this.solid,
    required this.fadeHeight,
    required Listenable repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    input.tall = size.height / size.width;
    // Pausing gives the cover back.
    final double alpha = solid
        ? 1
        : Curves.easeInOut.transform(
            (input.levels.presence * 1.15 * input.levels.reveal).clamp(
              0.0,
              1.0,
            ),
          );
    if (alpha < 0.01) return;
    final Rect box = Offset.zero & size;
    canvas.save();
    canvas.clipRect(box);
    final bool layered = alpha < 0.99 || fadeHeight > 0;
    if (layered) {
      canvas.saveLayer(
        box,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
    picture.paint(canvas, size, input);
    if (fadeHeight > 0) {
      canvas.drawRect(
        box,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(
            Offset(0, math.max(0, size.height - fadeHeight)),
            Offset(0, size.height),
            const [Colors.white, Colors.transparent],
          ),
      );
    }
    if (layered) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.picture != picture ||
      old.solid != solid ||
      old.fadeHeight != fadeHeight;
}

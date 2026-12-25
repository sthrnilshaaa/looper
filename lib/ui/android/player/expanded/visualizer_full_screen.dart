import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/providers/player_expand_provider.dart';
import 'package:looper_player/core/services/system_navigation_bar.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/domain/artwork_visualizer_style.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/features/settings/presentation/widgets/artwork_visualizer_sheet.dart';
import 'package:looper_player/ui/android/player/expanded/styled_player_layout.dart';
import 'package:looper_player/ui/widgets/player/artwork_visualizer/artwork_visualizer.dart';

/// The full-screen visualizer is a mode of the player, not another screen:
/// the visualizer takes the place of the background, the cover steps aside,
/// and the selected player style keeps its own title, buttons, seek bar,
/// lyrics and colors. They leave after a few seconds of playing without a
/// touch and come back on a tap.
enum VisualizerFullScreen {
  off,
  controls,
  clean;

  bool get isOn => this != off;
}

class VisualizerFullScreenNotifier extends Notifier<VisualizerFullScreen> {
  static const Duration _rest = Duration(seconds: 4);
  Timer? _timer;

  @override
  VisualizerFullScreen build() {
    ref.onDispose(() => _timer?.cancel());
    // Paused, the controls come back and stay.
    ref.listen(
      playbackProvider.select((s) => s.isPlayingHere),
      (_, _) => wake(),
    );
    ref.listen(playbackProvider.select((s) => s.currentSong == null), (
      _,
      gone,
    ) {
      if (gone) exit();
    });
    return VisualizerFullScreen.off;
  }

  void toggle() {
    if (state.isOn) return exit();
    state = VisualizerFullScreen.controls;
    SystemNavigationBar.setFullscreen(this, true);
    wake();
  }

  void exit() {
    _timer?.cancel();
    if (!state.isOn) return;
    state = VisualizerFullScreen.off;
    SystemNavigationBar.setFullscreen(this, false);
  }

  /// Shows the controls, and starts the wait for hiding them again.
  void wake() {
    _timer?.cancel();
    if (!state.isOn) return;
    state = VisualizerFullScreen.controls;
    _timer = Timer(_rest, () async {
      final Timer? waited = _timer;
      final bool needsControls = await SystemNavigationBar.isScreenReaderOn();
      // A touch during the question starts a new wait.
      if (!ref.mounted || _timer != waited) return;
      if (needsControls || !ref.read(playbackProvider).isPlayingHere) return;
      hide();
    });
  }

  void hide() {
    _timer?.cancel();
    if (state.isOn) state = VisualizerFullScreen.clean;
  }
}

final visualizerFullScreenProvider =
    NotifierProvider<VisualizerFullScreenNotifier, VisualizerFullScreen>(
      VisualizerFullScreenNotifier.new,
    );

/// The visualizer behind the player's controls while the mode is on.
class VisualizerBackdrop extends ConsumerStatefulWidget {
  final Song song;

  const VisualizerBackdrop({super.key, required this.song});

  @override
  ConsumerState<VisualizerBackdrop> createState() => _VisualizerBackdropState();
}

class _VisualizerBackdropState extends ConsumerState<VisualizerBackdrop> {
  late final ValueNotifier<double> _expand = ref.read(
    playerExpandProgressProvider,
  );
  double _lastExpand = 1;

  @override
  void initState() {
    super.initState();
    _expand.addListener(_onExpand);
  }

  @override
  void dispose() {
    _expand.removeListener(_onExpand);
    super.dispose();
  }

  // Leave full-screen visualizer only once the player has fully collapsed:
  // exiting at 0.98 triggered SystemNavigationBar.setFullscreen(false) and
  // AnimatedSwitcher/HiddenInVisualizer transitions mid-close, causing an
  // inset jump and briefly running two visualizers at once. Matches
  // StyledLandscapeLayout._syncFullscreen().
  void _onExpand() {
    final double now = _expand.value;
    if (now < _lastExpand && now <= 0.01) {
      ref.read(visualizerFullScreenProvider.notifier).exit();
    }
    _lastExpand = now;
  }

  @override
  Widget build(BuildContext context) {
    final VisualizerFullScreen mode = ref.watch(visualizerFullScreenProvider);
    final ArtworkVisualizerStyle style = ref.watch(
      settingsProvider.select(ArtworkVisualizerStyle.fromSettings),
    );
    ref.listen(
      settingsProvider.select(
        (s) => ArtworkVisualizerStyle.fromSettings(s).isEnabled,
      ),
      (_, enabled) {
        if (!enabled) ref.read(visualizerFullScreenProvider.notifier).exit();
      },
    );
    final bool controls = mode == VisualizerFullScreen.controls;
    return AnimatedSwitcher(
      duration: AppDurations.medium4,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: !mode.isOn
          ? const SizedBox.shrink()
          : GestureDetector(
              key: ValueKey(style.type),
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final notifier = ref.read(
                  visualizerFullScreenProvider.notifier,
                );
                controls ? notifier.hide() : notifier.wake();
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (style.type.isScene)
                    ArtworkVisualizer(
                      fullScreen: true,
                      borderRadius: 0,
                      artPath: widget.song.artPath,
                      child: const SizedBox.expand(),
                    )
                  else
                    _framed(style, controls),
                  // Keeps the player's text readable over a bright picture.
                  IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: controls ? 1 : 0,
                      duration: AppDurations.medium4,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: [0, 0.18, 0.4, 0.75],
                            colors: [
                              Colors.black45,
                              Colors.transparent,
                              Colors.black12,
                              Colors.black54,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  /// The effects made for a framed cover play around a large one, on the
  /// player's own background. It moves to the middle when it's alone.
  Widget _framed(ArtworkVisualizerStyle style, bool controls) {
    final PlayerLayoutStyle player = PlayerLayoutStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.playerStyle)),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        nowPlayingBackground(context, ref, widget.song, player),
        AnimatedAlign(
          alignment: controls ? const Alignment(0, -0.5) : Alignment.center,
          duration: AppDurations.medium4,
          curve: AppCurves.emphasized,
          child: LayoutBuilder(
            builder: (context, box) => StyledVisualizerCover(
              artPath: widget.song.artPath,
              playerStyle: player,
              visualizerStyle: style,
              demo: false,
              followExpandProgress: true,
              size: box.biggest.shortestSide * 0.74,
            ),
          ),
        ),
      ],
    );
  }
}

/// Marks the real player (not a preview of one) for the visualizers inside
/// it, and lets its controls come and go in full screen.
class VisualizerControls extends ConsumerWidget {
  final Widget child;

  const VisualizerControls({super.key, required this.child});

  static bool isPlayer(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_PlayerScope>() != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool hidden =
        ref.watch(visualizerFullScreenProvider) == VisualizerFullScreen.clean;
    return _PlayerScope(
      child: IgnorePointer(
        ignoring: hidden,
        child: ExcludeSemantics(
          excluding: hidden,
          child: Listener(
            onPointerDown: (_) =>
                ref.read(visualizerFullScreenProvider.notifier).wake(),
            child: AnimatedOpacity(
              opacity: hidden ? 0 : 1,
              duration: AppDurations.medium4,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerScope extends InheritedWidget {
  const _PlayerScope({required super.child});

  @override
  bool updateShouldNotify(_PlayerScope oldWidget) => false;
}

/// Something the full-screen visualizer takes the place of: the player
/// style's background, the cover.
class HiddenInVisualizer extends ConsumerWidget {
  final Widget child;

  const HiddenInVisualizer({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AnimatedOpacity(
    opacity: ref.watch(visualizerFullScreenProvider).isOn ? 0 : 1,
    duration: AppDurations.medium4,
    child: child,
  );
}

/// What a tap on the cover does: opens the lyrics, or in full screen, where
/// the cover is gone, hides the controls.
void visualizerCoverTap(WidgetRef ref, VoidCallback openLyrics) =>
    ref.read(visualizerFullScreenProvider).isOn
    ? ref.read(visualizerFullScreenProvider.notifier).hide()
    : openLyrics();

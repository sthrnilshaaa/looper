import 'dart:io';

import 'package:looper_player/features/connect/presentation/desktop_connect_state.dart';
import 'package:looper_player/ui/android/player/expanded/player_style_picker.dart';
import 'package:looper_player/ui/android/player/expanded/visualizer_full_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/utils/ui_scale_steps.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/features/playback/presentation/widgets/lyrics/lyrics_scale.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';

/// The Cmd combinations [KeyboardHandler] uses itself on macOS.
final _macCommandKeys = {
  LogicalKeyboardKey.equal,
  LogicalKeyboardKey.add,
  LogicalKeyboardKey.numpadAdd,
  LogicalKeyboardKey.minus,
  LogicalKeyboardKey.numpadSubtract,
  LogicalKeyboardKey.digit0,
  LogicalKeyboardKey.numpad0,
  LogicalKeyboardKey.keyF,
};

class KeyboardHandler extends ConsumerStatefulWidget {
  final Widget child;
  const KeyboardHandler({super.key, required this.child});

  @override
  ConsumerState<KeyboardHandler> createState() => _KeyboardHandlerState();
}

class _KeyboardHandlerState extends ConsumerState<KeyboardHandler> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _isEditing() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) return false;

    // Direct check against our search focus node
    if (focus == ref.read(searchFocusNodeProvider)) return true;

    // The focused node hangs inside its EditableText. Debug labels don't tell:
    // a field with its own FocusNode has none, so moving the cursor in the
    // chat (keyboards send arrow keys for that) seeked the song.
    final context = focus.context;
    return context != null &&
        (context.widget is EditableText ||
            context.findAncestorWidgetOfExactType<EditableText>() != null);
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    final key = event.logicalKey;
    if (UiUtils.isDesktop) {
      final focus = FocusManager.instance.primaryFocus?.context;
      if (focus?.findAncestorWidgetOfExactType<PlayerStylePickerScreen>() !=
          null) {
        return false;
      }
      if (key == LogicalKeyboardKey.escape) {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) return false;
        if (ref.read(desktopConnectOpenProvider)) {
          FocusManager.instance.primaryFocus?.unfocus();
          ref.read(desktopConnectOpenProvider.notifier).close();
          return true;
        }
        if (ref.read(visualizerFullScreenProvider).isOn) {
          ref.read(visualizerFullScreenProvider.notifier).exit();
          return true;
        }
        if (ref.read(appNavigationProvider).isPlayerExpanded) {
          ref.read(appNavigationProvider.notifier).setPlayerExpansion(false);
          return true;
        }
      }
    }

    // If we're typing, ignore all playback shortcuts so they can reach the text field
    if (_isEditing()) {
      // Exception: Escape key should still work to unfocus
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        if (FocusManager.instance.primaryFocus ==
            ref.read(searchFocusNodeProvider)) {
          FocusManager.instance.primaryFocus?.unfocus();
          return true;
        }
      }
      return false; // Let it bubble to TextField
    }

    // Shortcuts use Cmd on macOS and Ctrl elsewhere.
    final keyboard = HardwareKeyboard.instance;
    final bool commandPressed = Platform.isMacOS
        ? keyboard.isMetaPressed
        : keyboard.isControlPressed;
    // Leave Cmd+Q, Cmd+M and the like to the macOS menu bar; without this
    // they would open the queue or mute.
    if (Platform.isMacOS && commandPressed && !_macCommandKeys.contains(key)) {
      return false;
    }

    final playback = ref.read(playbackProvider.notifier);
    final nav = ref.read(appNavigationProvider.notifier);

    // Desktop sizing: Ctrl +/-/0 for the whole UI, plain +/- for the lyrics
    // text while the lyrics view is open.
    if (UiUtils.isDesktop) {
      final settings = ref.read(settingsProvider);
      final settingsNotifier = ref.read(settingsProvider.notifier);
      final bool larger =
          key == LogicalKeyboardKey.equal ||
          key == LogicalKeyboardKey.add ||
          key == LogicalKeyboardKey.numpadAdd;
      final bool smaller =
          key == LogicalKeyboardKey.minus ||
          key == LogicalKeyboardKey.numpadSubtract;

      if (commandPressed) {
        if (larger) {
          settingsNotifier.updateDesktopUiScale(
            UiScaleSteps.next(settings.desktopUiScale),
          );
          return true;
        }
        if (smaller) {
          settingsNotifier.updateDesktopUiScale(
            UiScaleSteps.previous(settings.desktopUiScale),
          );
          return true;
        }
        if (key == LogicalKeyboardKey.digit0 ||
            key == LogicalKeyboardKey.numpad0) {
          settingsNotifier.updateDesktopUiScale(1.0);
          return true;
        }
      } else if ((larger || smaller) &&
          ref.read(appNavigationProvider).activeItem == NavItem.lyrics) {
        settingsNotifier.updateLyricsFontScale(
          LyricsScale.stepBy(settings.lyricsFontScale, larger ? 1 : -1),
        );
        return true;
      }
    }

    // Global Playback Shortcuts
    if (key == LogicalKeyboardKey.space) {
      playback.togglePlay();
      return true;
    }
    if (key == LogicalKeyboardKey.mediaPlayPause) {
      playback.togglePlay();
      return true;
    }
    if (key == LogicalKeyboardKey.mediaTrackNext) {
      playback.skipNext();
      return true;
    }
    if (key == LogicalKeyboardKey.mediaTrackPrevious) {
      playback.skipPrevious();
      return true;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      playback.seekRelative(5);
      return true;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      playback.seekRelative(-5);
      return true;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      playback.adjustVolume(0.05);
      return true;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      playback.adjustVolume(-0.05);
      return true;
    }

    // Functional Shortcuts
    if (key == LogicalKeyboardKey.slash ||
        (key == LogicalKeyboardKey.keyF && commandPressed)) {
      if (UiUtils.isDesktop) nav.setPlayerExpansion(false);
      nav.setItem(NavItem.search);
      ref.read(searchFocusNodeProvider).requestFocus();
      return true;
    }
    if (key == LogicalKeyboardKey.keyM) {
      playback.toggleMute();
      return true;
    }
    if (key == LogicalKeyboardKey.keyS) {
      playback.toggleShuffle();
      return true;
    }
    if (key == LogicalKeyboardKey.keyR) {
      playback.nextRepeatMode();
      return true;
    }
    if (key == LogicalKeyboardKey.keyL) {
      if (UiUtils.isDesktop) nav.setPlayerExpansion(false);
      nav.toggleItem(NavItem.lyrics);
      return true;
    }
    if (key == LogicalKeyboardKey.keyQ) {
      if (UiUtils.isDesktop) nav.setPlayerExpansion(false);
      nav.toggleItem(NavItem.queue);
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

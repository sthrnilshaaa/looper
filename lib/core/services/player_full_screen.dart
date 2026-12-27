import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';

/// Now Playing's "Full screen": hides the status and navigation bars while
/// the player is open. A swipe from an edge peeks at them.
///
/// The bars only change while the player is at rest: hiding them as it began
/// to open changed the screen's insets every frame and relaid the whole
/// player out mid-motion, which stuttered.
abstract final class PlayerFullScreen {
  static const _key = 'player_full_screen';
  static final ValueNotifier<bool> enabled = ValueNotifier(
    LocalJsonStore.readSync(_key) == true,
  );
  static final Set<Object> _openPlayers = {};
  static bool _hidden = false;
  static ValueListenable<double>? _progress;
  // Fully open, until it is fully closed again.
  static bool _landed = false;

  static void toggle() {
    enabled.value = !enabled.value;
    unawaited(LocalJsonStore.write(_key, enabled.value));
    _apply();
  }

  /// [player] says whether it is on screen; [progress] is how far the player
  /// is open (0 mini bar, 1 full).
  static void set(
    Object player,
    bool open, [
    ValueListenable<double>? progress,
  ]) {
    open ? _openPlayers.add(player) : _openPlayers.remove(player);
    if (progress != null && progress != _progress) {
      _progress?.removeListener(_onProgress);
      _progress = progress..addListener(_onProgress);
    }
    _onProgress();
  }

  static void _onProgress() {
    final p = _progress?.value ?? 0;
    if (p >= 0.99) _landed = true;
    if (p <= 0.01) _landed = false;
    _apply();
  }

  static void _apply() {
    final hide = enabled.value && _openPlayers.isNotEmpty && _landed;
    if (hide == _hidden) return;
    _hidden = hide;
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        hide ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
      ),
    );
  }
}

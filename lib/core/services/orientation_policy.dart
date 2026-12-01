import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Phones stay portrait except on Now Playing and the lyrics screen, which
/// have landscape layouts. Tablets (shortest side >= 600 dp) rotate freely.
abstract final class OrientationPolicy {
  static bool _playerOpen = false;
  static int _lyrics = 0;
  static bool? _free;
  static ValueListenable<double>? _progress;

  /// Locks a phone to portrait from the start, before any player exists.
  static void init() => _apply();

  /// Follows the player's expand progress (0 collapsed .. 1 open). Unlocks
  /// once fully open and locks again only once fully closed, so a drag
  /// never flips the screen halfway.
  static void attach(ValueListenable<double> progress) {
    if (identical(_progress, progress)) return;
    _progress?.removeListener(_onProgress);
    _progress = progress..addListener(_onProgress);
    _onProgress();
  }

  static void _onProgress() {
    final v = _progress!.value;
    if (v >= 0.99) {
      _playerOpen = true;
    } else if (v <= 0.01) {
      _playerOpen = false;
    }
    _apply();
  }

  /// The lyrics screen is up (counted: it can be stacked).
  static void lyricsShown() {
    _lyrics++;
    _apply();
  }

  static void lyricsHidden() {
    _lyrics = math.max(0, _lyrics - 1);
    _apply();
  }

  static void _apply() {
    if (!Platform.isAndroid) return;
    final view = PlatformDispatcher.instance.implicitView;
    if (view == null) return;
    final tablet =
        view.physicalSize.shortestSide / view.devicePixelRatio >= 600;
    final free = tablet || _playerOpen || _lyrics > 0;
    if (free == _free) return;
    _free = free;
    SystemChrome.setPreferredOrientations(
      free ? const [] : const [DeviceOrientation.portraitUp],
    );
  }
}

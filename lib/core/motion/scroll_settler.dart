import 'dart:async';

/// Tracks whether a primary scroll view is actively dragging or flinging so
/// heavy background data fills can wait for the scroll to settle instead of
/// dropping frames mid-fling.
abstract final class ScrollSettler {
  static bool _scrolling = false;
  static Completer<void>? _idle;

  static void setScrolling(bool active) {
    if (_scrolling == active) return;
    _scrolling = active;
    if (!active) {
      _idle?.complete();
      _idle = null;
    }
  }

  /// Resolves immediately if idle, or waits until scrolling stops (capped at
  /// [timeout] so long continuous drags don't starve data updates).
  static Future<void> waitUntilIdle({
    Duration timeout = const Duration(milliseconds: 350),
  }) {
    if (!_scrolling) return Future<void>.value();
    final completer = _idle ??= Completer<void>();
    return completer.future.timeout(timeout, onTimeout: () {});
  }
}

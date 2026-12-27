import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:looper_player/core/motion/tab_jelly.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// Motion vocabulary for routes: pages you drill into slide in from the side
/// ([drillRoute]); tasks - editors, tools, dialogs - rise
/// from below. Each is one movement, and both reverse along the same path
/// when popped or interrupted mid-way.

/// A page that follows Android's back gesture (predictive back). It has no
/// look of its own: the finger moves the page along the first part of its
/// normal back animation, and letting go plays the rest.
class _BackGestureRoute<T> extends PageRouteBuilder<T> {
  _BackGestureRoute({
    super.settings,
    super.opaque,
    super.transitionDuration,
    super.reverseTransitionDuration,
    required super.pageBuilder,
    super.transitionsBuilder,
    this.exitCurve = Curves.linear,
  });

  /// The reverseCurve [transitionsBuilder] uses. A gesture is linear, so it is
  /// undone here; else a small swipe would already hide most of the page.
  final Curve exitCurve;

  /// How far a full swipe takes the page. The rest is for letting go.
  static const _reach = 0.4;

  late final _BackGesture _gesture = _BackGesture(this);

  @override
  void install() {
    super.install();
    WidgetsBinding.instance.addObserver(_gesture);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_gesture);
    super.dispose();
  }

  bool get _canStart {
    final navigator = this.navigator;
    if (navigator == null || !isCurrent || !popGestureEnabled) return false;
    // Under the open player: back closes the player, not this page.
    if (!TickerMode.getValuesNotifier(navigator.context).value.enabled) {
      return false;
    }
    // The tabs have their own navigator: something may cover all of it.
    final root = _root(navigator);
    return identical(root, navigator) || !root.canPop();
  }

  static NavigatorState _root(NavigatorState navigator) =>
      Navigator.of(navigator.context, rootNavigator: true);

  void _follow(double progress) {
    final controller = this.controller;
    if (controller == null || !isCurrent) return;
    final target = 1 - _reach * progress.clamp(0.0, 1.0);
    var low = 0.0, high = 1.0;
    if (target >= 1) {
      low = 1;
    } else {
      for (var i = 0; i < 20; i++) {
        final middle = (low + high) / 2;
        exitCurve.transform(middle) < target ? low = middle : high = middle;
      }
    }
    // reverse() only sets the direction, so the exit curve is used; setting
    // the value stops it again.
    if (controller.status != AnimationStatus.reverse) controller.reverse();
    controller.value = high;
  }

  /// The normal back, not a pop of this page: the main screen decides what
  /// back does and keeps its history in step.
  void _commit() {
    final navigator = this.navigator;
    if (navigator == null || !isCurrent) return _restore();
    unawaited(_root(navigator).maybePop());
    // Back did something else: the page stays, so put it back in place.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _restore())
      ..ensureVisualUpdate();
  }

  void _restore() {
    if (isActive) controller?.forward();
  }
}

/// Apart from the route: both have a method called handleStartBackGesture.
class _BackGesture with WidgetsBindingObserver {
  _BackGesture(this._route);

  final _BackGestureRoute<dynamic> _route;

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) {
    if (backEvent.isButtonEvent || !_route._canStart) return false;
    _route._follow(backEvent.progress);
    return true;
  }

  @override
  void handleUpdateBackGestureProgress(PredictiveBackEvent backEvent) =>
      _route._follow(backEvent.progress);

  @override
  void handleCancelBackGesture() => _route._restore();

  @override
  void handleCommitBackGesture() => _route._commit();
}

/// A page you drill into (album, artist, settings page): slides a short way
/// in from the right over a solid backdrop. Back plays the same path faster.
Route<T> drillRoute<T>(Widget page, {RouteSettings? settings}) {
  // System animations off: a short plain crossfade, no slide.
  if (Motion.reduced) {
    return _BackGestureRoute<T>(
      settings: settings,
      opaque: true,
      transitionDuration: AppDurations.short2,
      reverseTransitionDuration: AppDurations.short2,
      pageBuilder: (context, animation, secondaryAnimation) =>
          SheetBackdrop(child: page),
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          FadeTransition(opacity: animation, child: child),
    );
  }
  return _BackGestureRoute<T>(
    exitCurve: AppCurves.emphasizedExit,
    settings: settings,
    opaque: true,
    transitionDuration: AppDurations.medium4,
    reverseTransitionDuration: AppDurations.medium4,
    pageBuilder: (context, animation, secondaryAnimation) =>
        SheetBackdrop(child: page),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final enter = CurvedAnimation(
        parent: animation,
        curve: AppCurves.emphasized,
        reverseCurve: AppCurves.emphasizedExit,
      );
      // Match push and pop curves across backdrop, content, and the covered
      // route below so leavingOpacity + returningOpacity stays ~1.0 throughout
      // with zero mid-transition black dip or flash.
      final backdrop = CurvedAnimation(
        parent: animation,
        curve: AppCurves.emphasized,
        reverseCurve: AppCurves.emphasizedExit,
      );
      final content = CurvedAnimation(
        parent: animation,
        curve: AppCurves.emphasized,
        reverseCurve: AppCurves.emphasizedExit,
      );
      return Stack(
        children: [
          Positioned.fill(
            child: FadeTransition(
              opacity: backdrop,
              child: ColoredBox(color: Theme.of(context).colorScheme.surface),
            ),
          ),
          pageJellyTransition(
            animation,
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(enter),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.98, end: 1.0).animate(enter),
                child: FadeTransition(
                  opacity: content,
                  child: _coveredTransitionWithEnter(
                    secondaryAnimation,
                    child,
                    enterAnimation: animation,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// How a page moves while a [drillRoute] covers it (push) or uncovers it
/// (pop). Uses the same curve as the route above it so both travel together.
Widget coveredTransition(Animation<double> secondaryAnimation, Widget child) =>
    _coveredTransitionWithEnter(secondaryAnimation, child);

Widget _coveredTransitionWithEnter(
  Animation<double> secondaryAnimation,
  Widget child, {
  Animation<double>? enterAnimation,
}) {
  final covered = CurvedAnimation(
    parent: secondaryAnimation,
    // Same curve as the page coming over it, so the two travel together.
    curve: AppCurves.emphasized,
    reverseCurve: AppCurves.emphasizedExit,
  );
  // No jelly here: two pages wobbling over each other read as a glitch.
  return SlideTransition(
    position: Tween<Offset>(
      begin: Offset.zero,
      end: Motion.reduced ? Offset.zero : const Offset(-0.06, 0),
    ).animate(covered),
    child: FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0).animate(covered),
      child: FrozenByAnimations(
        animations: [covered],
        reverseOnlyAnimations: [?enterAnimation],
        child: child,
      ),
    ),
  );
}

/// Plain fade route whose page is frozen into a `ui.Image` while fading in/out.
Route<T> fadeRoute<T>(
  Widget page, {
  RouteSettings? settings,
  Duration? duration,
  Duration? reverseDuration,
  bool wrapInSheetBackdrop = true,
}) {
  return _BackGestureRoute<T>(
    settings: settings,
    transitionDuration: duration ?? AppDurations.medium2,
    reverseTransitionDuration: reverseDuration ?? AppDurations.medium1,
    pageBuilder: (context, animation, secondaryAnimation) =>
        wrapInSheetBackdrop ? SheetBackdrop(child: page) : page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
          opacity: animation,
          child: FrozenByAnimations(animations: [animation], child: child),
        ),
  );
}

/// `AnimatedSwitcher` `transitionBuilder` that fades while freezing [child]
/// into a `ui.Image` snapshot during the transition.
Widget frozenFadeTransition(Widget child, Animation<double> animation) =>
    FadeTransition(
      opacity: animation,
      child: FrozenByAnimations(animations: [animation], child: child),
    );

/// A full-screen task (equalizer, tag editor): rises a short way from below
/// while fading in.
Route<T> riseRoute<T>(Widget page, {RouteSettings? settings}) {
  final bool reduced = Motion.reduced;
  return _BackGestureRoute<T>(
    exitCurve: AppCurves.emphasizedExit,
    settings: settings,
    transitionDuration: Duration(milliseconds: reduced ? 120 : 300),
    reverseTransitionDuration: Duration(milliseconds: reduced ? 120 : 250),
    pageBuilder: (context, animation, secondaryAnimation) =>
        SheetBackdrop(child: page),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        pageJellyTransition(
          animation,
          _rise(animation, child, reduced: reduced, distance: 0.08),
          axis: Axis.vertical,
        ),
  );
}

/// [showDialog] with the task motion: the dialog rises a little as it fades
/// in, instead of Material's scale. Same theming as [showDialog].
Future<T?> showTaskDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) {
  final NavigatorState navigator = Navigator.of(
    context,
    rootNavigator: useRootNavigator,
  );
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: navigator.context,
  );
  return navigator.push<T>(
    _RiseDialogRoute<T>(
      context: context,
      builder: builder,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      themes: themes,
    ),
  );
}

class _RiseDialogRoute<T> extends DialogRoute<T> {
  _RiseDialogRoute({
    required super.context,
    required super.builder,
    super.barrierDismissible,
    super.barrierLabel,
    super.themes,
  });

  @override
  Duration get transitionDuration =>
      Duration(milliseconds: Motion.reduced ? 100 : 260);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _rise(animation, child, reduced: Motion.reduced, distance: 0.04);
}

Widget _rise(
  Animation<double> animation,
  Widget child, {
  required bool reduced,
  required double distance,
}) {
  final CurvedAnimation curved = CurvedAnimation(
    parent: animation,
    curve: AppCurves.emphasized,
    reverseCurve: AppCurves.emphasizedExit,
  );
  final frozenChild = FrozenByAnimations(animations: [curved], child: child);
  if (reduced) return FadeTransition(opacity: curved, child: frozenChild);
  return FadeTransition(
    opacity: curved,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: Offset(0, distance),
        end: Offset.zero,
      ).animate(curved),
      child: frozenChild,
    ),
  );
}

/// Freezes [child] into a `ui.Image` snapshot while any animation in
/// [animations] is in flight (`0 < value < 1`), or while any animation in
/// [reverseOnlyAnimations] is reversing (`0 < value < 1`).
class FrozenByAnimations extends StatefulWidget {
  const FrozenByAnimations({
    super.key,
    required this.animations,
    this.reverseOnlyAnimations = const [],
    required this.child,
  });

  final List<Animation<double>> animations;
  final List<Animation<double>> reverseOnlyAnimations;
  final Widget child;

  @override
  State<FrozenByAnimations> createState() => _FrozenByAnimationsState();
}

class _FrozenByAnimationsState extends State<FrozenByAnimations> {
  late bool _frozen = _shouldFreeze();

  bool _shouldFreeze() =>
      widget.animations.any((a) => a.value > 0.0 && a.value < 1.0) ||
      widget.reverseOnlyAnimations.any(
        (a) =>
            a.status == AnimationStatus.reverse &&
            a.value > 0.0 &&
            a.value < 1.0,
      );

  void _onTick() {
    final next = _shouldFreeze();
    if (next != _frozen) {
      setState(() => _frozen = next);
    }
  }

  @override
  void initState() {
    super.initState();
    for (final a in widget.animations) {
      a.addListener(_onTick);
    }
    for (final a in widget.reverseOnlyAnimations) {
      a.addListener(_onTick);
    }
  }

  @override
  void didUpdateWidget(FrozenByAnimations oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animations != widget.animations ||
        oldWidget.reverseOnlyAnimations != widget.reverseOnlyAnimations) {
      for (final a in oldWidget.animations) {
        a.removeListener(_onTick);
      }
      for (final a in oldWidget.reverseOnlyAnimations) {
        a.removeListener(_onTick);
      }
      for (final a in widget.animations) {
        a.addListener(_onTick);
      }
      for (final a in widget.reverseOnlyAnimations) {
        a.addListener(_onTick);
      }
      _frozen = _shouldFreeze();
    }
  }

  @override
  void dispose() {
    for (final a in widget.animations) {
      a.removeListener(_onTick);
    }
    for (final a in widget.reverseOnlyAnimations) {
      a.removeListener(_onTick);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FrozenSnapshot(frozen: _frozen, child: widget.child);
}

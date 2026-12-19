import 'package:flutter/material.dart';

import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// Motion vocabulary for routes: pages you drill into slide in from the side
/// ([drillRoute]); tasks - editors, tools, dialogs - rise
/// from below. Each is one movement, and both reverse along the same path
/// when popped or interrupted mid-way.

/// A page you drill into (album, artist, settings page): slides a short way
/// in from the right over a solid backdrop. Back plays the same path faster.
Route<T> drillRoute<T>(Widget page, {RouteSettings? settings}) {
  // System animations off: a short plain crossfade, no slide.
  if (Motion.reduced) {
    return PageRouteBuilder<T>(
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
  return PageRouteBuilder<T>(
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
  return PageRouteBuilder<T>(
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
  return PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: Duration(milliseconds: reduced ? 120 : 300),
    reverseTransitionDuration: Duration(milliseconds: reduced ? 120 : 250),
    pageBuilder: (context, animation, secondaryAnimation) =>
        SheetBackdrop(child: page),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        _rise(animation, child, reduced: reduced, distance: 0.08),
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

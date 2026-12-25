import 'package:flutter/material.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/motion.dart';

// The outgoing screen is gone before the incoming one shows: panes are
// see-through, so a plain cross-fade drew both on top of each other.
const _leave = Interval(0.0, 0.35, curve: AppCurves.easeOut);
const _enter = Interval(0.3, 1.0, curve: AppCurves.emphasized);

/// Fades between desktop pages (keyed children): the old one out, then the
/// new one in with a short rise.
class DesktopPageSwitcher extends StatelessWidget {
  const DesktopPageSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Motion.reducedOf(context) ? Duration.zero : AppDurations.medium4,
    switchInCurve: _enter,
    // Runs backwards, from 1 to 0: this is [_leave] seen from the end.
    switchOutCurve: const Interval(0.65, 1.0, curve: AppCurves.easeIn),
    layoutBuilder: (current, previous) => Stack(
      fit: StackFit.expand,
      children: [
        // On its way out a page must not take clicks meant for the new one.
        for (final page in previous)
          IgnorePointer(key: page.key, ignoring: true, child: page),
        if (current != null)
          IgnorePointer(key: current.key, ignoring: false, child: current),
      ],
    ),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    ),
    child: child,
  );
}

/// Swaps the page and music bar ([child]) for the full player. [child] stays
/// mounted underneath, so closing the player returns to the same scroll
/// position; it is not painted or ticking while covered.
class DesktopPlayerReveal extends StatefulWidget {
  const DesktopPlayerReveal({
    super.key,
    required this.open,
    required this.player,
    required this.child,
  });

  final bool open;
  final Widget player;
  final Widget child;

  @override
  State<DesktopPlayerReveal> createState() => _DesktopPlayerRevealState();
}

class _DesktopPlayerRevealState extends State<DesktopPlayerReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.medium4,
    reverseDuration: AppDurations.medium2,
    value: widget.open ? 1 : 0,
  );
  late final Animation<double> _page = ReverseAnimation(
    CurvedAnimation(parent: _controller, curve: _leave),
  );
  late final Animation<double> _player = CurvedAnimation(
    parent: _controller,
    curve: _enter,
  );
  late final Animation<Offset> _rise = Tween(
    begin: const Offset(0, 0.04),
    end: Offset.zero,
  ).animate(_player);

  @override
  void didUpdateWidget(DesktopPlayerReveal old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    if (Motion.reducedOf(context)) {
      _controller.value = widget.open ? 1 : 0;
    } else if (widget.open) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    // Built once per parent build; only the wrappers follow the animation.
    child: widget.child,
    builder: (context, child) {
      final covered = _controller.isCompleted;
      final showPlayer = widget.open || !_controller.isDismissed;
      return Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: covered,
            child: TickerMode(
              enabled: !covered,
              child: IgnorePointer(
                ignoring: widget.open,
                child: ExcludeFocus(
                  excluding: widget.open,
                  child: FadeTransition(opacity: _page, child: child),
                ),
              ),
            ),
          ),
          if (showPlayer)
            IgnorePointer(
              ignoring: !widget.open,
              child: FadeTransition(
                opacity: _player,
                child: SlideTransition(position: _rise, child: widget.player),
              ),
            ),
        ],
      );
    },
  );
}

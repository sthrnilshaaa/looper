import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/ui/widgets/common/app_skeleton.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Top bar with avatar and action buttons skeleton.
class HomeHeaderSkeleton extends StatelessWidget {
  const HomeHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Bone.circle(size: 38),
          Spacer(),
          Bone(width: 48, height: 48, uniRadius: 24),
          SizedBox(width: 5),
          Bone(width: 48, height: 48, uniRadius: 24),
        ],
      ),
    );
  }
}

/// Quick Picks section skeleton, 100% matching `_buildQuickPicksSlivers` (3x2 grid).
class QuickPicksSkeleton extends StatelessWidget {
  const QuickPicksSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Bone.text(fontSize: 24, width: 140),
                  SizedBox(height: 6),
                  Bone.text(fontSize: 14, width: 110),
                ],
              ),
              Bone.circle(size: 40),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.count(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: List.generate(
              6,
              (_) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const Stack(
                  children: [
                    Positioned.fill(child: Bone(uniRadius: 8)),
                    Positioned(
                      left: 8,
                      bottom: 8,
                      right: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Bone.text(fontSize: 13, width: 55),
                          SizedBox(height: 4),
                          Bone.text(fontSize: 10, width: 35),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Bone(width: 16, height: 6, uniRadius: 3),
            SizedBox(width: 6),
            Bone(width: 6, height: 6, uniRadius: 3),
            SizedBox(width: 6),
            Bone(width: 6, height: 6, uniRadius: 3),
          ],
        ),
      ],
    );
  }
}

/// Offline card row skeleton, 100% matching `_buildAlbumItem` / `_buildArtistItem` / `PlaylistCard`.
class OfflineCardRowSkeleton extends StatelessWidget {
  const OfflineCardRowSkeleton({super.key, required this.circle});

  final bool circle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Row(
            children: [
              Bone.text(fontSize: 22, width: 120),
              Spacer(),
              Bone(width: 90, height: 40, uniRadius: 20),
            ],
          ),
        ),
        SizedBox(
          height: circle ? 108 : 190,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (var i = 0; i < 5; i++)
                Container(
                  width: circle ? 90 : 128,
                  margin: EdgeInsets.symmetric(horizontal: circle ? 4 : 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: circle
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      circle
                          ? const Bone.circle(size: 60)
                          : const Bone.square(size: 128, uniRadius: 5),
                      SizedBox(height: circle ? 10 : 8),
                      Bone.text(fontSize: 14, width: circle ? 64 : 90),
                      if (!circle) ...[
                        const SizedBox(height: 4),
                        const Bone.text(fontSize: 14, width: 56),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Full layout skeleton for Offline Home mode.
class OfflineHomeSkeleton extends StatelessWidget {
  const OfflineHomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: const [
        HomeHeaderSkeleton(),
        QuickPicksSkeleton(),
        SizedBox(height: 16),
        OfflineCardRowSkeleton(circle: false),
        SizedBox(height: 16),
        OfflineCardRowSkeleton(circle: true),
        SizedBox(height: 16),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Bone.text(fontSize: 24, width: 90),
              Bone(width: 76, height: 36, uniRadius: 18),
            ],
          ),
        ),
        SongRowSkeleton(index: 0),
        SongRowSkeleton(index: 1),
        SongRowSkeleton(index: 2),
        SizedBox(height: 24),
      ],
    );
  }
}

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(child: AppSkeleton(child: OfflineHomeSkeleton()));
  }
}

/// Shown on the Songs tab while the saved library loads after a cold start.
class SongsSkeleton extends StatelessWidget {
  const SongsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AppSkeleton(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  Bone(width: 48, height: 48, uniRadius: 24),
                  Spacer(),
                  Bone.text(fontSize: 24, width: 120),
                  Spacer(),
                  Bone(width: 48, height: 48, uniRadius: 24),
                ],
              ),
            ),
            for (var i = 0; i < 14; i++) SongRowSkeleton(index: i),
          ],
        ),
      ),
    );
  }
}

/// One song row's bones (artwork, title, artist). Wrap in [AppSkeleton].
class SongRowSkeleton extends StatelessWidget {
  const SongRowSkeleton({super.key, this.index = 0});

  final int index;

  static const List<(double, double)> _widths = [
    (190, 120),
    (150, 95),
    (220, 140),
    (170, 80),
    (205, 125),
    (135, 105),
    (180, 90),
    (160, 130),
  ];

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = _widths[index % _widths.length];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Bone.square(size: 52, uniRadius: 4),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Bone.text(fontSize: 15, width: title),
              const SizedBox(height: 6),
              Bone.text(fontSize: 12, width: subtitle),
            ],
          ),
        ],
      ),
    );
  }
}

/// One Home card row (artists, albums, playlists) whose data is still loading.
class HomeCardRowSkeleton extends StatelessWidget {
  const HomeCardRowSkeleton({super.key, required this.circle});

  final bool circle;

  @override
  Widget build(BuildContext context) {
    return AppSkeleton(child: OfflineCardRowSkeleton(circle: circle));
  }
}

/// Cross-fades a tab between its load states (skeleton, scanning, empty,
/// content). Delays showing the `'loading'` skeleton by 150 ms so fast local
/// database loads never flash a skeleton frame.
class LoadStateSwitcher extends StatefulWidget {
  const LoadStateSwitcher({
    super.key,
    required this.state,
    required this.child,
  });

  final String state;
  final Widget child;

  @override
  State<LoadStateSwitcher> createState() => _LoadStateSwitcherState();
}

class _LoadStateSwitcherState extends State<LoadStateSwitcher> {
  static const _skeletonDelay = Duration(milliseconds: 150);
  Timer? _delayTimer;
  bool _showLoadingSkeleton = false;

  @override
  void initState() {
    super.initState();
    _syncDelay();
  }

  @override
  void didUpdateWidget(LoadStateSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncDelay();
    }
  }

  void _syncDelay() {
    _delayTimer?.cancel();
    _delayTimer = null;
    if (widget.state == 'loading') {
      _showLoadingSkeleton = false;
      _delayTimer = Timer(_skeletonDelay, () {
        if (mounted && widget.state == 'loading') {
          setState(() => _showLoadingSkeleton = true);
        }
      });
    } else {
      _showLoadingSkeleton = false;
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveState = widget.state == 'loading' && !_showLoadingSkeleton
        ? 'loading-wait'
        : widget.state;
    final effectiveChild = widget.state == 'loading' && !_showLoadingSkeleton
        ? const SizedBox.shrink()
        : widget.child;

    // In a hidden tab the tickers are off, so a fade would stay stuck at 0 and
    // a swipe to that tab would show (and freeze) an empty page. Switch at once.
    final bool tickersOn = TickerMode.valuesOf(context).enabled;

    return AnimatedSwitcher(
      duration: tickersOn ? AppDurations.medium2 : Duration.zero,
      switchInCurve: AppCurves.standard,
      switchOutCurve: AppCurves.exit,
      transitionBuilder: frozenFadeTransition,
      layoutBuilder: (current, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?current]),
      child: KeyedSubtree(
        key: ValueKey(effectiveState),
        child: effectiveChild,
      ),
    );
  }
}

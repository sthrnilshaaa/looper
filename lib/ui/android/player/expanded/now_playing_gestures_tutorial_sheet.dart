import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';

const _kNowPlayingTutorialSeenKey = 'now_playing_gesture_tutorial_seen_v1';

bool hasSeenNowPlayingGesturesTutorialSync() =>
    LocalJsonStore.readSync(_kNowPlayingTutorialSeenKey) == true;

Future<bool> hasSeenNowPlayingGesturesTutorial() async {
  if (hasSeenNowPlayingGesturesTutorialSync()) return true;
  return await LocalJsonStore.read(_kNowPlayingTutorialSeenKey) == true;
}

class _NowPlayingTip {
  final IconData icon;
  final String title;
  final String description;

  const _NowPlayingTip({
    required this.icon,
    required this.title,
    required this.description,
  });
}

List<_NowPlayingTip> _nowPlayingGestureTips(BuildContext context) {
  final l10n = context.l10n;
  return [
    _NowPlayingTip(
      icon: LucideIcons.pointer,
      title: 'Tap Artwork',
      description: 'Open full-screen ${l10n.lyrics.toLowerCase()} anytime.',
    ),
    const _NowPlayingTip(
      icon: LucideIcons.fastForward,
      title: 'Double-Tap Sides',
      description: 'Double-tap left or right of the cover to seek ±10s.',
    ),
    const _NowPlayingTip(
      icon: LucideIcons.moveHorizontal,
      title: 'Swipe Artwork',
      description: 'Swipe left or right on the cover to skip tracks.',
    ),
    const _NowPlayingTip(
      icon: LucideIcons.sparkles,
      title: 'Hold Artwork (3s)',
      description: 'Press and hold for ~3s to open the Player Style picker.',
    ),
    const _NowPlayingTip(
      icon: LucideIcons.hand,
      title: 'Long-Press Artwork',
      description: 'Quickly open song options, info, and stream details.',
    ),
  ];
}

List<_NowPlayingTip> _nowPlayingHiddenTips(BuildContext context) {
  final l10n = context.l10n;
  return [
    const _NowPlayingTip(
      icon: LucideIcons.alignLeft,
      title: 'Long-Press Inline Lyrics',
      description: 'Press and hold the lyrics snippet to jump to full lyrics.',
    ),
    _NowPlayingTip(
      icon: LucideIcons.chevronUp,
      title: 'Arrow Menu → ${l10n.lyrics}',
      description:
          'Tap to toggle inline lyrics; long-press to open full lyrics.',
    ),
    _NowPlayingTip(
      icon: Icons.style_outlined,
      title: 'Arrow Menu → ${l10n.playerStyle}',
      description: 'Preview and switch between all Now Playing styles.',
    ),
    const _NowPlayingTip(
      icon: LucideIcons.chevronsDown,
      title: 'Swipe Down',
      description: 'Drag down anywhere on Now Playing to collapse it.',
    ),
  ];
}

/// Shows the "hidden actions & gestures" guide for the Now Playing screen.
/// Marks it as seen immediately so it is only auto-shown once.
Future<void> showNowPlayingGesturesTutorial(BuildContext context) {
  LocalJsonStore.write(_kNowPlayingTutorialSeenKey, true);

  return showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (context) => const _NowPlayingGesturesTutorialSheet(),
  );
}

class _NowPlayingGesturesTutorialSheet extends StatefulWidget {
  const _NowPlayingGesturesTutorialSheet();

  @override
  State<_NowPlayingGesturesTutorialSheet> createState() =>
      _NowPlayingGesturesTutorialSheetState();
}

class _NowPlayingGesturesTutorialSheetState
    extends State<_NowPlayingGesturesTutorialSheet> {
  bool _actionsTab = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gestures = _nowPlayingGestureTips(context);
    final longPress = gestures[4];
    final quick = [gestures[0], gestures[1], gestures[2], gestures[3]];

    Widget tab(String label, bool actions) {
      final selected = _actionsTab == actions;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _actionsTab = actions),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                label,
                style: AppFonts.jostStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected
                      ? Colors.black
                      : Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return AppBottomSheetContainer(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.gestureTips,
                style: AppFonts.jostStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  tab(l10n.lyricsTipsGestures, false),
                  const SizedBox(width: 4),
                  tab(l10n.lyricsTipsMenu, true),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _actionsTab
                      ? _TipList(
                          key: const ValueKey('actions'),
                          tips: _nowPlayingHiddenTips(context),
                        )
                      : Column(
                          key: const ValueKey('gestures'),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var row = 0; row < 2; row++) ...[
                              if (row > 0) const SizedBox(height: 10),
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: _TipCard(tip: quick[row * 2]),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _TipCard(tip: quick[row * 2 + 1]),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            _TipCard(tip: longPress, wide: true),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  l10n.gotIt,
                  style: AppFonts.jostStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final _NowPlayingTip tip;
  final bool wide;

  const _TipCard({required this.tip, this.wide = false});

  @override
  Widget build(BuildContext context) {
    final iconTile = Container(
      height: wide ? 56 : 64,
      width: wide ? 56 : null,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(tip.icon, color: Colors.white, size: 26),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          tip.title,
          style: AppFonts.jostStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          tip.description,
          style: AppFonts.jostStyle(
            fontSize: 12,
            height: 1.35,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sheetCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: wide
          ? Row(
              children: [
                iconTile,
                const SizedBox(width: 14),
                Expanded(child: text),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [iconTile, const SizedBox(height: 14), text],
            ),
    );
  }
}

class _TipList extends StatelessWidget {
  final List<_NowPlayingTip> tips;

  const _TipList({super.key, required this.tips});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.sheetCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < tips.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 66,
                endIndent: 16,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(tips[i].icon, color: Colors.white, size: 19),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tips[i].title,
                          style: AppFonts.jostStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          tips[i].description,
                          style: AppFonts.jostStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

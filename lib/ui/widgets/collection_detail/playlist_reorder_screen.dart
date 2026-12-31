import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:looper_player/core/motion/reorder_lift.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/playlists/data/services/playlist_service.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/widgets/collection_detail/collection_detail_view.dart';
import 'package:looper_player/ui/widgets/collection_detail/collection_hero.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Drag a playlist's songs into a new order. Done saves it; X or back leaves
/// the playlist as it was.
class PlaylistReorderScreen extends ConsumerStatefulWidget {
  const PlaylistReorderScreen({
    super.key,
    required this.playlistId,
    required this.songs,
    this.save = PlaylistService.saveOrder,
  });

  final int playlistId;

  /// In the playlist's own saved order, whatever sort the page shows.
  final List<Song> songs;
  final Future<void> Function(int playlistId, List<String> order) save;

  @override
  ConsumerState<PlaylistReorderScreen> createState() =>
      _PlaylistReorderScreenState();
}

class _PlaylistReorderScreenState extends ConsumerState<PlaylistReorderScreen> {
  // With the first position as the row's key: a song can be listed twice.
  late final List<(int, Song)> _rows = widget.songs.indexed.toList();
  bool _saving = false;

  void _move(int from, int to) => setState(() {
    // `to` still counts the dragged row.
    _rows.insert(to > from ? to - 1 : to, _rows.removeAt(from));
  });

  Future<void> _done() async {
    if (_saving) return;
    AppHaptics.light();
    final moved = _rows.indexed.any((row) => row.$1 != row.$2.$1);
    if (moved) {
      _saving = true;
      try {
        await widget.save(widget.playlistId, [
          for (final (_, song) in _rows) song.path,
        ]);
      } catch (e, stack) {
        LoggerHelper.write('Saving the playlist order failed', e, stack);
        _saving = false;
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.failedToSaveChanges),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      if (!mounted) return;
      // Any other sort would hide the order just made.
      await ref
          .read(settingsProvider.notifier)
          .updateCollectionSortOptionIndex(
            CollectionSortOption.defaultOrder.index,
          );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Widget _row(int index) {
    final (id, song) = _rows[index];
    return Padding(
      key: ValueKey(id),
      padding: const EdgeInsets.only(left: AppSpacing.s8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 68),
        child: Row(
          children: [
            SizedBox(
              width: AppSpacing.s20,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${index + 1}',
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            OptimizedImage(
              imagePath: song.artPath,
              width: 52,
              height: 52,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            const SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.jostStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    song.artist ?? context.l10n.unknownArtist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.jostStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 14,
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            ReorderableDragStartListener(
              index: index,
              child: const SizedBox(
                width: 56,
                height: 68,
                child: Icon(LucideIcons.menu, size: 22, color: Colors.white60),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s16,
                AppSpacing.s12,
              ),
              child: Row(
                children: [
                  HeroRoundButton(
                    icon: LucideIcons.x,
                    size: 48,
                    semanticLabel: l10n.cancel,
                    onTap: () {
                      AppHaptics.light();
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.reorderSongs,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.jostStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          l10n.reorderSongsDragHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.jostStyle(
                            color: Colors.white54,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  FilledButton(
                    onPressed: _done,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(0, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s18,
                      ),
                      textStyle: AppFonts.jostStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(l10n.done),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: Colors.white.withValues(alpha: 0.06)),
            Expanded(
              child: ReorderableListView.builder(
                physics: const LooperScrollPhysics(),
                buildDefaultDragHandles: false,
                padding: EdgeInsets.fromLTRB(
                  0,
                  AppSpacing.s8,
                  0,
                  AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
                ),
                proxyDecorator: reorderLift,
                prototypeItem: _row(0),
                itemCount: _rows.length,
                itemBuilder: (_, index) => _row(index),
                onReorderStart: (_) => AppHaptics.selection(),
                onReorderEnd: (_) => AppHaptics.light(),
                onReorder: _move,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

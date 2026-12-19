import 'package:looper_player/ui/android/player/expanded/visualizer_full_screen.dart';
import 'package:looper_player/features/settings/domain/artwork_visualizer_style.dart';
import 'package:looper_player/features/settings/presentation/widgets/artwork_visualizer_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:looper_player/ui/widgets/common/info_circle_button.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'package:looper_player/ui/widgets/common/queue_add_icon.dart';
import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/taste/data/not_interested_store.dart';
import 'package:looper_player/features/taste/data/taste_profile_engine.dart'
    show SongFeedback;
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'dart:async';
import 'dart:math' as math;


import 'package:looper_player/core/utils/song_metadata.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:looper_player/ui/widgets/common/app_loading_indicator.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:looper_player/features/playlists/presentation/screens/playlist_view.dart';
import 'package:looper_player/ui/widgets/common/song_artwork.dart';
import 'package:looper_player/ui/android/widgets/song_details_bottom_sheet.dart';
import 'package:looper_player/ui/android/song_info/song_info_screen.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/ui/android/widgets/premium_section.dart';
import 'package:looper_player/features/playlists/data/services/playlist_service.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/ui/android/player/equalizer/android_equalizer_screen.dart';
import 'package:looper_player/ui/android/player/expanded/player_style_picker.dart';
import 'package:looper_player/features/settings/presentation/screens/settings_category_screen.dart'
    show showSettingsCategorySheet;
import 'package:looper_player/ui/android/player/expanded/styled_player_layout.dart'
    show showM3CloverLyricsPopupSheet;

// Extracted modular components
import 'package:looper_player/ui/widgets/common/menu_option_tile.dart';
import 'package:looper_player/ui/widgets/sheets/edit_song_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/add_to_playlist_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/sleep_timer_sheet_content.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/features/artwork/data/animated_artwork_service.dart';
import 'package:looper_player/features/artwork/domain/animated_artwork_models.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

void showSongOptionsBottomSheet({
  required BuildContext context,
  required WidgetRef ref,
  required Song song,
  Playlist? playlist,
  bool showDeleteOption = true,
  bool showRenameOption = true,
  bool showEqualizerAndTechnicalInfoOptions = true,
  // The Now Playing menu (Figma player sheet) applied app-wide to three-dot clicks.
  bool styled = true,
  bool showPlayerStyleOption = false,
}) {
  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    isScrollControlled: true,
    builder: (modalContext) =>
        (styled ? _PlayerSongOptionsSheet.new : _SongOptionsSheetContent.new)(
          song: song,
          playlist: playlist,
          showDeleteOption: showDeleteOption,
          showRenameOption: showRenameOption,
          showEqualizerAndTechnicalInfoOptions:
              showEqualizerAndTechnicalInfoOptions,
          showPlayerStyleOption: showPlayerStyleOption,
          parentContext: context,
        ),
  );
}

typedef _FeedbackOption = ({
  SongFeedback kind,
  IconData icon,
  String label,
  String done,
});

List<_FeedbackOption> _feedbackOptions(AppLocalizations l10n) => [
  (
    kind: SongFeedback.interested,
    icon: LucideIcons.thumbsUp,
    label: l10n.interested,
    done: l10n.moreLikeThisComing,
  ),
  (
    kind: SongFeedback.notInterested,
    icon: LucideIcons.eyeOff,
    label: l10n.notInterested,
    done: l10n.notInterestedSongHidden,
  ),
  (
    kind: SongFeedback.dislike,
    icon: LucideIcons.thumbsDown,
    label: l10n.dislike,
    done: l10n.lessLikeThisComing,
  ),
];

/// Saves what the user thinks of [song] (tapping the current answer takes it
/// back) and moves on from a rejected song.
Future<void> _rateSong(
  BuildContext context,
  BuildContext parentContext,
  WidgetRef ref,
  Song song,
  _FeedbackOption option,
) async {
  AppHaptics.light();
  final l10n = AppLocalizations.of(parentContext)!;
  final messenger = ScaffoldMessenger.of(parentContext);
  final playback = ref.read(playbackProvider.notifier);
  final isPlaying = ref.read(playbackProvider).currentSong?.path == song.path;
  final library = ref.read(libraryProvider.notifier);
  Navigator.pop(context);

  await NotInterestedStore.load();
  final before = NotInterestedStore.kindOf(song.path);
  final after = before == option.kind ? null : option.kind;
  final unheart = after == SongFeedback.dislike && song.isFavorite;

  if (unheart) await library.toggleFavorite(song);
  await NotInterestedStore.rate(song, after);
  if (isPlaying && (after?.hides ?? false)) {
    unawaited(playback.skipNext(isManual: false));
  }
  if (after == null || !messenger.mounted) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(option.done),
      behavior: SnackBarBehavior.floating,
      action: SnackBarAction(
        label: l10n.undo,
        onPressed: () async {
          await NotInterestedStore.rate(song, before);
          if (unheart) await library.toggleFavorite(song);
        },
      ),
    ),
  );
}

/// A menu icon from assets/icons/player_styles (Frame 68016), tinted.
Widget _menuIcon(String name, Color color, [double size = 18]) =>
    SvgPicture.asset(
      'assets/icons/player_styles/$name.svg',
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );

class _SongOptionsSheetContent extends ConsumerWidget {
  final Song song;
  final Playlist? playlist;
  final bool showDeleteOption;
  final bool showRenameOption;
  final bool showEqualizerAndTechnicalInfoOptions;
  final bool showPlayerStyleOption;
  final BuildContext parentContext;

  const _SongOptionsSheetContent({
    required this.song,
    this.playlist,
    required this.showDeleteOption,
    required this.showRenameOption,
    required this.showEqualizerAndTechnicalInfoOptions,
    this.showPlayerStyleOption = false,
    required this.parentContext,
  });

  /// Shows the advanced Edit Song sheet (bottom sheet).
  void _showEditSongSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      isScrollControlled: true,
      builder: (ctx) => EditSongSheet(song: song),
    );
  }

  /// Shows a confirmation dialog for deleting a song.
  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(playbackProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    showTaskDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        bool isDeleting = false;
        return StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            backgroundColor: AppColors.grey1E,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.xxxl),
            ),
            title: Row(
              children: [
                const Icon(
                  LucideIcons.trash2,
                  color: Colors.redAccent,
                  size: 22,
                ),
                const SizedBox(width: AppSpacing.s10),
                Text(
                  l10n.deleteSong,
                  style: AppFonts.jostStyle(color: Colors.white),
                ),
              ],
            ),
            content: Text(
              l10n.deleteSongConfirm,
              style: AppFonts.jostStyle(color: Colors.white60, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: isDeleting
                    ? null
                    : () => Navigator.pop(dialogContext),
                child: Text(
                  l10n.cancel,
                  style: AppFonts.jostStyle(color: Colors.white54),
                ),
              ),
              ElevatedButton(
                onPressed: isDeleting
                    ? null
                    : () async {
                        setDialogState(() => isDeleting = true);
                        final result = await notifier.deleteSong(song);
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        String message;
                        Color bgColor;
                        if (result == FileActionResult.success) {
                          message = l10n.songDeletedSuccess;
                          bgColor = Colors.green.shade800;
                        } else if (result == FileActionResult.dbOnly) {
                          message = l10n.songDeletedDbOnly;
                          bgColor = Colors.orange.shade800;
                        } else {
                          message = l10n.songDeleteFailed;
                          bgColor = Colors.red.shade800;
                        }
                        scaffoldMessengerKey.currentState?.clearSnackBars();
                        scaffoldMessengerKey.currentState?.showSnackBar(
                          SnackBar(
                            content: Text(
                              message,
                              style: AppFonts.jostStyle(color: Colors.white),
                            ),
                            backgroundColor: bgColor,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: isDeleting
                    ? const AppLoadingIndicator(size: 36)
                    : Text(l10n.delete),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showPlaylistSelector(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final name = await showAddToPlaylistSheet(context, [song]);
    if (name == null) return;
    scaffoldMessengerKey.currentState?.clearSnackBars();
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(l10n.addedTo(name)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showAlbum = watchShowAlbum(ref);
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final (
      isSleepTimerActive,
      sleepTimerDurationRemaining,
      sleepTimerSongsRemaining,
    ) = ref.watch(
      playbackProvider.select(
        (s) => (
          s.isSleepTimerActive,
          s.sleepTimerDurationRemaining,
          s.sleepTimerSongsRemaining,
        ),
      ),
    );
    final useBlur = settings.sheetShouldBlur;
    final isPureBlack = settings.darkTheme;
    final accentColor = settings.accent;

    // Blur wins over Pure Black, as in AppBottomSheetContainer.
    final sheetBg = useBlur
        ? Colors.black.withValues(alpha: 0.6)
        : (isPureBlack ? Colors.black : AppColors.grey1E);

    Widget sheetContent = Container(
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: AppRadius.sheetTop,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.s15),
          const SheetDragHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s24,
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s16,
            ),
            child: Row(
              children: [
                SongArtwork(
                  song: song,
                  showIndicator: false,
                  size: 52,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  placeholder: Container(
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    child: const Icon(LucideIcons.music, color: Colors.white54),
                  ),
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        song.title,
                        style: AppFonts.jostStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text(
                        artistAlbumLabel(song, l10n, showAlbum: showAlbum),
                        style: AppFonts.jostStyle(
                          fontSize: 12,
                          color: Colors.white54,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 1),
          Flexible(
            child: SingleChildScrollView(
              physics: const LooperScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8,
                  vertical: AppSpacing.s8,
                ),
                child: Builder(
                  builder: (context) {
                    final options = <Widget>[
                      MenuOptionTile(
                        label: l10n.playNext,
                        iconWidget: _menuIcon('play', accentColor, 16),
                        iconColor: accentColor,
                        onTap: () {
                          AppHaptics.light();
                          ref.read(playbackProvider.notifier).addNext(song);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.willPlayNext),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      MenuOptionTile(
                        label: l10n.addToQueue,
                        iconWidget: _menuIcon('menu_queue', accentColor),
                        iconColor: accentColor,
                        onTap: () {
                          AppHaptics.light();
                          ref.read(playbackProvider.notifier).addToQueue(song);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.addedToQueue),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                      MenuOptionTile(
                        label: l10n.addToPlaylists,
                        iconWidget: _menuIcon('menu_playlist', accentColor),
                        iconColor: accentColor,
                        onTap: () {
                          AppHaptics.light();
                          Navigator.pop(context);
                          _showPlaylistSelector(parentContext, l10n);
                        },
                      ),
                      MenuOptionTile(
                        label: isSleepTimerActive
                            ? l10n.sleepTimerWithRemaining(
                                formatSleepTimerRemaining(
                                  l10n,
                                  durationRemaining:
                                      sleepTimerDurationRemaining,
                                  songsRemaining: sleepTimerSongsRemaining,
                                ),
                              )
                            : l10n.sleepTimer,
                        icon: LucideIcons.timer,
                        iconColor: isSleepTimerActive
                            ? Colors.white70
                            : accentColor,
                        onTap: () {
                          AppHaptics.light();
                          Navigator.pop(context);
                          showSleepTimerBottomSheet(parentContext, ref);
                        },
                      ),
                      MenuOptionTile(
                        label: song.isFavorite
                            ? l10n.removeFromFavorites
                            : l10n.addToFavorites,
                        icon: song.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        iconColor: song.isFavorite
                            ? Colors.redAccent
                            : accentColor,
                        onTap: () {
                          AppHaptics.light();
                          ref
                              .read(libraryProvider.notifier)
                              .toggleFavorite(song);
                          Navigator.pop(context);
                        },
                      ),
                      if (playlist != null)
                        MenuOptionTile(
                          label: l10n.removeFromPlaylist,
                          icon: LucideIcons.trash2,
                          iconColor: Colors.redAccent,
                          onTap: () async {
                            AppHaptics.medium();
                            final messenger = ScaffoldMessenger.of(context);
                            await PlaylistService.removeSongFromPlaylist(
                              playlist!,
                              song,
                            );
                            if (context.mounted) {
                              Navigator.pop(context);
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(l10n.removedFromPlaylist),
                                ),
                              );
                            }
                          },
                        ),
                      if (showRenameOption)
                        MenuOptionTile(
                          label: l10n.editSongInfo,
                          icon: LucideIcons.edit3,
                          iconColor: accentColor,
                          onTap: () {
                            AppHaptics.light();
                            Navigator.pop(context);
                            _showEditSongSheet(parentContext, ref);
                          },
                        ),
                      if (showEqualizerAndTechnicalInfoOptions)
                        MenuOptionTile(
                          label: l10n.equalizer,
                          iconWidget: _menuIcon('menu_eq', accentColor),
                          iconColor: accentColor,
                          onTap: () {
                            AppHaptics.light();
                            Navigator.pop(context);
                            Navigator.push(
                              parentContext,
                              riseRoute(const AndroidEqualizerScreen()),
                            );
                          },
                        ),
                      MenuOptionTile(
                        label: l10n.songDetails,
                        iconWidget: _menuIcon('menu_info', accentColor),
                        iconColor: accentColor,
                        onTap: () {
                          AppHaptics.light();
                          Navigator.pop(context);
                          showModalBottomSheet(
                            context: context,
                            useRootNavigator: true,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) =>
                                SongDetailsBottomSheet(song: song),
                          );
                        },
                      ),
                      if (showEqualizerAndTechnicalInfoOptions)
                        MenuOptionTile(
                          label: l10n.technicalInfoFrequency,
                          icon: LucideIcons.activity,
                          iconColor: accentColor,
                          onTap: () {
                            AppHaptics.light();
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              riseRoute(SongInfoScreen(song: song)),
                            );
                          },
                        ),
                      MenuOptionTile(
                        label: l10n.share,
                        icon: LucideIcons.share2,
                        iconColor: accentColor,
                        onTap: () {
                          AppHaptics.light();
                          ref.read(playbackProvider.notifier).shareSong(song);
                          Navigator.pop(context);
                        },
                      ),
                      for (final f in _feedbackOptions(l10n))
                        MenuOptionTile(
                          label: f.label,
                          icon: f.icon,
                          iconColor: NotInterestedStore.kindOf(song.path) ==
                                  f.kind
                              ? Colors.white
                              : Colors.white70,
                          onTap: () =>
                              _rateSong(context, parentContext, ref, song, f),
                        ),
                      if (showDeleteOption)
                        MenuOptionTile(
                          label: l10n.deleteFile,
                          icon: LucideIcons.trash2,
                          iconColor: Colors.redAccent,
                          onTap: () {
                            AppHaptics.warning();
                            Navigator.pop(context);
                            _showDeleteDialog(parentContext, ref);
                          },
                        ),
                    ];

                    return PremiumSection(
                      borderRadius: BorderRadius.circular(AppRadius.xxl),
                      padding: EdgeInsets.zero,
                      useExpanded: false,
                      backgroundColor: sheetBg,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(options.length * 2 - 1, (
                          index,
                        ) {
                          if (index.isOdd) {
                            return Divider(
                              height: 1,
                              thickness: 0.8,
                              color: Colors.white.withValues(alpha: 0.04),
                              indent: 20,
                              endIndent: 20,
                            );
                          }
                          return options[index ~/ 2];
                        }),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
      ),
    );

    if (useBlur) {
      final blurSigma = settings.sheetBlurSigma;
      return RepaintBoundary(
        child: ClipRRect(
          borderRadius: AppRadius.sheetTop,
          child: SheetBackdropBlur(sigma: blurSigma, child: sheetContent),
        ),
      );
    }

    return sheetContent;
  }
}

/// The Now Playing menu (Figma): a few big tiles up top, full-width rows
/// below and Edit / Delete side by side at the bottom. Same actions as the
/// list sheet it extends.
class _PlayerSongOptionsSheet extends _SongOptionsSheetContent {
  const _PlayerSongOptionsSheet({
    required super.song,
    super.playlist,
    required super.showDeleteOption,
    required super.showRenameOption,
    required super.showEqualizerAndTechnicalInfoOptions,
    super.showPlayerStyleOption,
    required super.parentContext,
  });

  static const _icons = 'assets/icons/player_styles';

  static TextStyle _label(double size) => TextStyle(
    fontFamily: 'Stack Sans Text',
    fontWeight: FontWeight.w500,
    fontSize: size,
    letterSpacing: -0.02 * size,
    color: Colors.white,
  );

  static Widget _svg(String name, {Color? color, double? size}) =>
      SvgPicture.asset(
        '$_icons/$name.svg',
        width: size,
        height: size,
        colorFilter: color == null
            ? null
            : ColorFilter.mode(color, BlendMode.srcIn),
      );

  static Widget _surface({
    required double height,
    required VoidCallback onTap,
    required Widget child,
    BoxBorder? border,
  }) => Material(
    color: Colors.white.withValues(alpha: 0.05),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.ml),
      side: border is Border ? border.top : BorderSide.none,
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(height: height, child: child),
    ),
  );

  /// Square-ish tile: icon top left, label bottom left.
  static Widget _gridTile(Widget icon, String label, VoidCallback onTap) =>
      _surface(
        height: 69,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s13,
            AppSpacing.s15,
            AppSpacing.s8,
            AppSpacing.s14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(height: AppSpacing.s12, child: icon),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _label(12),
              ),
            ],
          ),
        ),
      );

  /// Full-width row: icon then label.
  static Widget _rowTile(
    Widget icon,
    String label,
    VoidCallback onTap, {
    BoxBorder? border,
  }) => _surface(
    height: 62,
    onTap: onTap,
    border: border,
    child: Row(
      children: [
        const SizedBox(width: AppSpacing.s20),
        SizedBox.square(dimension: 18, child: Center(child: icon)),
        const SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _label(14),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool visualizerOn = ref.watch(
      settingsProvider.select(
        (s) => ArtworkVisualizerStyle.fromSettings(s).isEnabled,
      ),
    );
    final bool fullScreen = ref.watch(visualizerFullScreenProvider).isOn;
    final l10n = AppLocalizations.of(context)!;
    final (
      isSleepTimerActive,
      sleepTimerDurationRemaining,
      sleepTimerSongsRemaining,
    ) = ref.watch(
      playbackProvider.select(
        (s) => (
          s.isSleepTimerActive,
          s.sleepTimerDurationRemaining,
          s.sleepTimerSongsRemaining,
        ),
      ),
    );
    final playback = ref.read(playbackProvider.notifier);
    const bool local = true;

    void snack(String text) {
      if (!parentContext.mounted) return;
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
      );
    }

    final download = _gridTile(_svg('play', size: 12), l10n.playNext, () {
      AppHaptics.light();
      playback.addNext(song);
      Navigator.pop(context);
      snack(l10n.willPlayNext);
    });

    final rows = <Widget>[
      _rowTile(_svg('menu_queue'), l10n.addToQueue, () {
        AppHaptics.light();
        playback.addToQueue(song);
        Navigator.pop(context);
        snack(l10n.addedToQueue);
      }),
      _rowTile(
        _svg(
          'star',
          size: 18,
          color: Colors.white.withValues(alpha: song.isFavorite ? 1 : 0.3),
        ),
        song.isFavorite ? l10n.removeFromFavorites : l10n.addToFavorites,
        () {
          AppHaptics.light();
          ref.read(libraryProvider.notifier).toggleFavorite(song);
          Navigator.pop(context);
        },
      ),
      _rowTile(
        _svg('menu_sleep'),
        isSleepTimerActive
            ? l10n.sleepTimerWithRemaining(
                formatSleepTimerRemaining(
                  l10n,
                  durationRemaining: sleepTimerDurationRemaining,
                  songsRemaining: sleepTimerSongsRemaining,
                ),
              )
            : l10n.sleepTimer,
        () {
          AppHaptics.light();
          Navigator.pop(context);
          showSleepTimerBottomSheet(parentContext, ref);
        },
      ),
      _rowTile(_svg('menu_share'), l10n.share, () {
        AppHaptics.light();
        playback.shareSong(song);
        Navigator.pop(context);
      }),
      if (showPlayerStyleOption) ...[
        _rowTile(
          const Icon(LucideIcons.layoutTemplate, size: 18, color: Colors.white),
          l10n.playerStyle,
          () {
            AppHaptics.light();
            Navigator.pop(context);
            openPlayerStylePicker(parentContext);
          },
        ),
        if (visualizerOn) ...[
          _rowTile(
            Icon(
              fullScreen ? LucideIcons.minimize2 : LucideIcons.maximize2,
              size: 18,
              color: Colors.white,
            ),
            fullScreen ? l10n.visExitFullScreen : l10n.visFullScreen,
            () {
              AppHaptics.light();
              Navigator.pop(context);
              ref.read(visualizerFullScreenProvider.notifier).toggle();
            },
          ),
          if (fullScreen)
            _rowTile(
              const Icon(LucideIcons.sparkles, size: 18, color: Colors.white),
              l10n.visChange,
              () {
                AppHaptics.light();
                Navigator.pop(context);
                showArtworkVisualizerSheet(parentContext);
              },
            ),
        ],
        _rowTile(
          const Icon(
            LucideIcons.slidersHorizontal,
            size: 18,
            color: Colors.white,
          ),
          '${l10n.nowPlaying} ${l10n.settings}',
          () {
            AppHaptics.light();
            final currentStyle = ref.read(settingsProvider).playerStyle;
            Navigator.pop(context);
            showSettingsCategorySheet(
              parentContext,
              categoryId: 'now_playing',
              title: l10n.nowPlaying,
              playerStyleOverride: currentStyle,
            );
          },
        ),
        _rowTile(
          const Icon(
            LucideIcons.messageSquareQuote,
            size: 18,
            color: Colors.white,
          ),
          'Lyrics Sheet',
          () {
            AppHaptics.light();
            Navigator.pop(context);
            showM3CloverLyricsPopupSheet(parentContext);
          },
        ),
      ],
      if (playlist != null)
        _rowTile(
          const Icon(LucideIcons.listX, size: 18, color: Colors.white),
          l10n.removeFromPlaylist,
          () async {
            AppHaptics.medium();
            await PlaylistService.removeSongFromPlaylist(playlist!, song);
            if (context.mounted) Navigator.pop(context);
            snack(l10n.removedFromPlaylist);
          },
        ),
      if (showEqualizerAndTechnicalInfoOptions && local)
        _rowTile(
          const Icon(LucideIcons.activity, size: 18, color: Colors.white),
          l10n.technicalInfoFrequency,
          () {
            AppHaptics.light();
            Navigator.pop(context);
            Navigator.push(
              parentContext,
              riseRoute(SongInfoScreen(song: song)),
            );
          },
        ),
      for (final f in _feedbackOptions(l10n))
        _rowTile(
          Icon(
            f.icon,
            size: 18,
            color: Colors.white.withValues(
              alpha: switch (NotInterestedStore.kindOf(song.path)) {
                null => 1,
                final kind => kind == f.kind ? 1 : 0.3,
              },
            ),
          ),
          f.label,
          () => _rateSong(context, parentContext, ref, song, f),
        ),
    ];

    final bool canEdit = showRenameOption && local;
    final bool canDelete = showDeleteOption && local;

    final isWide = Responsive.isLandscape(MediaQuery.sizeOf(context));

    final bool useBlur = ref.watch(
      settingsProvider.select((s) => s.sheetShouldBlur),
    );
    final Color sheetColor = useBlur
        ? Colors.black.withValues(alpha: 0.6)
        : AppColors.grey08;
    final double blurSigma = useBlur
        ? ref.watch(settingsProvider.select((s) => s.sheetBlurSigma))
        : 0;

    return _TwoStopSheet(
      builder: (controller, contentKey) {
        Widget body = Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: sheetColor,
            borderRadius: AppRadius.sheetTop,
          ),
          child: SafeArea(
            top: false,
            child: Stack(
              children: [
                // Header and options scroll together under the pinned handle
                // (Figma Frame 68016).
                _ScrollFade(
                  controller: controller,
                  color: sheetColor,
                  // Translucent blur sheet: fade the content itself, an
                  // overlay band would only half hide it.
                  mask: useBlur,
                  child: SingleChildScrollView(
                    controller: controller,
                    physics: const LooperScrollPhysics(),
                    child: Column(
                      key: contentKey,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          height: AppSpacing.s22,
                        ), // handle: 15 + 7
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s22,
                            AppSpacing.s21,
                            AppSpacing.s36,
                            AppSpacing.s20,
                          ),
                          child: Row(
                            children: [
                              SongArtwork(
                                song: song,
                                showIndicator: false,
                                size: 52,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.xs,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (final (text, alpha) in [
                                      (song.title, 1.0),
                                      (
                                        artistAlbumLabel(
                                          song,
                                          l10n,
                                          showAlbum: false,
                                        ),
                                        0.3,
                                      ),
                                    ])
                                      Text(
                                        text,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Space Grotesk',
                                          fontWeight: FontWeight.w700,
                                          fontSize: 18,
                                          height: 23 / 18,
                                          letterSpacing: -0.36,
                                          color: Colors.white.withValues(
                                            alpha: alpha,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              InfoCircleButton(
                                tooltip: l10n.songDetails,
                                onTap: () {
                                  AppHaptics.light();
                                  Navigator.pop(context);
                                  showModalBottomSheet(
                                    context: parentContext,
                                    useRootNavigator: true,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        SongDetailsBottomSheet(song: song),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 1,
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s30,
                          ),
                          color: Colors.white.withValues(alpha: 0.02),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.s22,
                            AppSpacing.s16,
                            AppSpacing.s22,
                            37,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _gridTile(
                                      _svg('menu_playlist'),
                                      l10n.addToPlaylists,
                                      () {
                                        AppHaptics.light();
                                        Navigator.pop(context);
                                        _showPlaylistSelector(
                                          parentContext,
                                          l10n,
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.s10),
                                  Expanded(child: download),
                                  if (showEqualizerAndTechnicalInfoOptions) ...[
                                    const SizedBox(width: AppSpacing.s10),
                                    Expanded(
                                      child: _gridTile(
                                        _svg('menu_eq'),
                                        l10n.equalizer,
                                        () {
                                          AppHaptics.light();
                                          Navigator.pop(context);
                                          Navigator.push(
                                            parentContext,
                                            riseRoute(
                                              const AndroidEqualizerScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s13),
                              _ArtworkCard(song: song, label: _label),
                              for (final row in rows) ...[
                                const SizedBox(height: AppSpacing.s13),
                                row,
                              ],
                              if (canEdit || canDelete) ...[
                                const SizedBox(height: AppSpacing.s16),
                                Row(
                                  children: [
                                    if (canEdit)
                                      Expanded(
                                        flex: 234,
                                        child: _rowTile(
                                          _svg('menu_edit'),
                                          l10n.editSongInfo,
                                          () {
                                            AppHaptics.light();
                                            Navigator.pop(context);
                                            _showEditSongSheet(
                                              parentContext,
                                              ref,
                                            );
                                          },
                                        ),
                                      ),
                                    if (canEdit && canDelete)
                                      const SizedBox(width: AppSpacing.s9),
                                    if (canDelete)
                                      Expanded(
                                        flex: 115,
                                        child: _rowTile(
                                          _svg('menu_delete'),
                                          l10n.delete,
                                          () {
                                            AppHaptics.warning();
                                            Navigator.pop(context);
                                            _showDeleteDialog(
                                              parentContext,
                                              ref,
                                            );
                                          },
                                          border: Border.all(
                                            color: AppColors.pinkGlow,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Positioned(
                  top: 15,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(child: SheetDragHandle()),
                ),
              ],
            ),
          ),
        );

        if (useBlur) {
          body = RepaintBoundary(
            child: ClipRRect(
              borderRadius: AppRadius.sheetTop,
              child: SheetBackdropBlur(sigma: blurSigma, child: body),
            ),
          );
        }

        if (isWide) {
          body = Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: body,
            ),
          );
        }

        return body;
      },
    );
  }
}

/// Where the song's cover and moving artwork come from, or that there is
/// none, in the player options sheet.
class _ArtworkCard extends ConsumerWidget {
  final Song song;
  final TextStyle Function(double size) label;
  const _ArtworkCard({required this.song, required this.label});

  static String coverSource(String? path, AppLocalizations l10n) {
    if (path == null || path.isEmpty) return l10n.artworkNotAvailable;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      final host = Uri.tryParse(path)?.host ?? '';
      if (host.contains('ytimg') || host.contains('googleusercontent')) {
        return 'YouTube Music';
      }
      return host.isEmpty ? path : host;
    }
    final name = path.split('/').last;
    if (path.contains('/album_art/')) {
      // shortcut: covers downloaded before the itunes_ prefix read as
      // embedded; a rescan or re-download corrects them.
      return name.startsWith('itunes_') ? 'iTunes' : l10n.artworkEmbedded;
    }
    return '${l10n.artworkFolderImage} · $name';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final motionOff = ref.watch(
      animatedArtworkSettingsProvider.select(
        (s) => s.mode == AnimatedArtworkMode.never,
      ),
    );
    final String motion;
    if (motionOff) {
      motion = l10n.artworkMotionOff;
    } else {
      final art = ref.watch(animatedArtworkForSongProvider(song));
      motion = switch (art) {
        AsyncData(value: final a?) when a.hasMotion =>
          a.key.startsWith('ytv:') ? 'YouTube video' : 'Apple Music',
        AsyncLoading() => '…',
        _ => l10n.artworkNotAvailable,
      };
    }
    final dim = label(12).copyWith(color: Colors.white.withValues(alpha: 0.4));
    Widget row(String name, String value) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      child: Row(
        children: [
          SizedBox(width: 64, child: Text(name, style: dim)),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: label(12),
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s14,
        AppSpacing.s20,
        AppSpacing.s14,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.ml),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.image, size: 16, color: Colors.white),
              const SizedBox(width: AppSpacing.s10),
              Text(l10n.artworkDetails, style: label(14)),
            ],
          ),
          row(l10n.artworkCover, coverSource(song.artPath, l10n)),
          row(l10n.artworkMotion, motion),
        ],
      ),
    );
  }
}

/// Opens at 60 % of the screen (less when the options fit), drags up to
/// 95 % and then scrolls; pulled below the resting stop it closes (the
/// bottom sheet pops when the inner sheet reaches its min size).
class _TwoStopSheet extends StatefulWidget {
  const _TwoStopSheet({required this.builder});

  final Widget Function(ScrollController controller, GlobalKey contentKey)
  builder;

  @override
  State<_TwoStopSheet> createState() => _TwoStopSheetState();
}

class _TwoStopSheetState extends State<_TwoStopSheet>
    with SingleTickerProviderStateMixin {
  static const _maxSize = 0.6;

  final _contentKey = GlobalKey();
  // The sheet's own drag, as 0..1 of the resting stop: with the route's
  // animation it drives the handle bend and the page zoom behind.
  late final _extent = AnimationController(vsync: this, value: 1);
  Animation<double>? _progress;
  double _fit = _maxSize;

  double get _rest => math.min(_maxSize, _fit);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (_progress == null && route?.animation != null) {
      _progress = AnimationMin<double>(route!.animation!, _extent);
      SheetBackdrop.setProgress(route, _progress!);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  // Short option lists get a content-sized sheet instead of blank space.
  void _measure() {
    final box = _contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (!mounted || box == null || !box.hasSize) return;
    final media = MediaQuery.of(context);
    final fit = (box.size.height + media.padding.bottom) / media.size.height;
    if (fit < _maxSize) setState(() => _fit = fit);
  }

  bool _onExtent(DraggableScrollableNotification n) {
    _extent.value = (n.extent / _rest).clamp(0.0, 1.0);
    return false;
  }

  @override
  void dispose() {
    _extent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<DraggableScrollableNotification>(
        onNotification: _onExtent,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: _rest,
          minChildSize: 0,
          maxChildSize: _rest,
          snap: true,
          builder: (context, controller) => SheetProgress(
            progress: _progress,
            child: widget.builder(controller, _contentKey),
          ),
        ),
      );
}

/// Once the content scrolls, it fades out under the pinned handle: a 61 dp
/// band from the sheet colour to clear (Figma Frame 68016). Nothing at the
/// top, so the resting sheet looks as before.
class _ScrollFade extends StatefulWidget {
  const _ScrollFade({
    required this.controller,
    required this.color,
    required this.mask,
    required this.child,
  });

  static const _height = 61.0;

  final ScrollController controller;
  final Color color;
  final bool mask;
  final Widget child;

  @override
  State<_ScrollFade> createState() => _ScrollFadeState();
}

class _ScrollFadeState extends State<_ScrollFade> {
  final ValueNotifier<double> _fade = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
    _onScroll();
  }

  @override
  void didUpdateWidget(_ScrollFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
      _onScroll();
    }
  }

  void _onScroll() {
    final t = widget.controller.hasClients
        ? (widget.controller.offset / 20).clamp(0.0, 1.0)
        : 0.0;
    if (_fade.value != t) {
      _fade.value = t;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = RepaintBoundary(child: widget.child);
    if (widget.mask) {
      return ValueListenableBuilder<double>(
        valueListenable: _fade,
        child: content,
        builder: (context, t, child) {
          if (t == 0) return child!;
          return ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 1 - t),
                Colors.white,
              ],
              stops: [0, math.min(1, _ScrollFade._height / rect.height)],
            ).createShader(rect),
            child: child,
          );
        },
      );
    }
    return Stack(
      children: [
        content,
        ValueListenableBuilder<double>(
          valueListenable: _fade,
          builder: (context, t, _) {
            if (t == 0) return const SizedBox.shrink();
            return Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _ScrollFade._height,
              child: IgnorePointer(
                child: Opacity(
                  opacity: t,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [widget.color, widget.color.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

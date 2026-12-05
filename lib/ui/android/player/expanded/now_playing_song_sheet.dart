import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/providers/collection_navigation.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/providers/player_expand_provider.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/utils/song_metadata.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/android/player/expanded/quality_details_sheet.dart';
import 'package:looper_player/ui/android/widgets/song_details_bottom_sheet.dart';
import 'package:looper_player/features/library/data/services/artist_catalog.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';
import 'package:looper_player/ui/widgets/common/song_artwork.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'now_playing_gestures_tutorial_sheet.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// Opens the small song sheet from the now playing title or artist.
Future<void> showNowPlayingSongSheet({
  required BuildContext context,
  required WidgetRef ref,
  required Song song,
  required bool enableSlide,
}) async {
  final String albumName = song.album?.trim() ?? '';
  // Looked up first so the sheet opens at its final height.
  final Album? album = albumName.isEmpty
      ? null
      : await DbService.isar.albums.filter().nameEqualTo(albumName).findFirst();
  final names = (song.artist?.trim().isEmpty ?? true)
      ? const <String>[]
      : await ArtistCatalog.namesForSong(song);
  final artists = [
    for (final name in names)
      (
        name: name,
        image: await ArtistCatalog.find(
          name,
        ).then((a) => a?.artistImageUrl ?? a?.artPath),
      ),
  ];
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;

  void leavePlayer() {
    if (enableSlide) {
      ref.read(playerCollapseTriggerProvider.notifier).bump();
    } else {
      Navigator.pop(context);
    }
  }

  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (sheetContext) {
      void close() => Navigator.pop(sheetContext);
      return NowPlayingSongSheet(
        song: song,
        pureBlack: ref.read(settingsProvider).darkTheme,
        artists: artists,
        onViewArtist: (name) async {
          close();
          final navigation = ref.read(appNavigationProvider.notifier);
          leavePlayer();
          if (!context.mounted) return;
          await navigation.showArtistNamed(
            name,
            subtitle: l10n.artists,
            fallbackArt: song.artPath,
          );
        },
        onViewAlbum: album == null
            ? null
            : () async {
                close();
                final navigation = ref.read(appNavigationProvider.notifier);
                leavePlayer();
                await navigation.showAlbum(
                  album,
                  unknownArtist: l10n.unknownArtist,
                );
              },
        onAbout: () {
          close();
          showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => SongDetailsBottomSheet(song: song),
          );
        },
        onStreamInfo: () {
          close();
          showQualityDetailsSheet(context, song);
        },
      );
    },
  );
}

/// Laid out after Figma "Frame 67985": the song, a rule, one chip per
/// artist, the album card, then the other actions in the same card style.
class NowPlayingSongSheet extends StatelessWidget {
  const NowPlayingSongSheet({
    super.key,
    required this.song,
    required this.artists,
    required this.onViewArtist,
    required this.onViewAlbum,
    required this.onAbout,
    required this.onStreamInfo,
    this.pureBlack = true,
    @visibleForTesting this.artworkBuilder,
  });

  /// Pure Black on: a black sheet; off: the app's usual dark sheet.
  final bool pureBlack;

  final Song song;

  /// The credited artists, main first; [image] is the saved artist photo.
  final List<({String name, String? image})> artists;
  final ValueChanged<String> onViewArtist;

  /// Null hides the row: the album isn't in the library.
  final VoidCallback? onViewAlbum;
  final VoidCallback onAbout;
  final VoidCallback onStreamInfo;
  final Widget Function(double size, BorderRadius radius)? artworkBuilder;

  // Translucent so the cards read on both sheet colors.
  static const Color _card = AppColors.white10;
  static const BorderRadius _cardRadius = BorderRadius.all(
    Radius.circular(AppRadius.ml),
  );

  static TextStyle _text(double size, {double alpha = 1}) => TextStyle(
    fontFamily: 'Space Grotesk',
    fontWeight: FontWeight.w700,
    fontSize: size,
    height: 1.2,
    letterSpacing: -0.02 * size,
    color: Colors.white.withValues(alpha: alpha),
  );

  Widget _art(double size, BorderRadius radius) =>
      artworkBuilder?.call(size, radius) ??
      SongArtwork(
        song: song,
        size: size,
        borderRadius: radius,
        showIndicator: false,
      );

  Widget _tappable({
    required VoidCallback onTap,
    required EdgeInsets padding,
    required Widget child,
  }) => Material(
    color: _card,
    borderRadius: _cardRadius,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () {
        AppHaptics.light();
        onTap();
      },
      child: Padding(padding: padding, child: child),
    ),
  );

  Widget _artistChip(({String name, String? image}) artist) {
    final String? image = artist.image;
    final bool http = image?.startsWith('http') ?? false;
    return _tappable(
      onTap: () => onViewArtist(artist.name),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s10,
        AppSpacing.s11,
        AppSpacing.s16,
        AppSpacing.s11,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          image == null
              ? _art(46, BorderRadius.circular(AppRadius.xxxl))
              : ClipOval(
                  child: OptimizedImage(
                    imageUrl: http ? image : null,
                    imagePath: http ? null : image,
                    width: 46,
                    height: 46,
                    placeholder: _art(
                      46,
                      BorderRadius.circular(AppRadius.xxxl),
                    ),
                  ),
                ),
          const SizedBox(width: AppSpacing.s12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(
              artist.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _text(16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row({
    required Widget leading,
    String? overline,
    required String label,
    required VoidCallback onTap,
  }) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s13),
    child: _tappable(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.s10),
      child: Row(
        children: [
          SizedBox.square(dimension: 46, child: leading),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (overline != null)
                  Text('$overline  >', style: _text(12, alpha: 0.45)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(16),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _iconTile(IconData icon) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Icon(icon, size: 20, color: Colors.white70),
  );

  /// [_iconTile] with an assets/icons/app SVG.
  Widget _svgTile(String name) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    child: Center(
      child: SvgPicture.asset(
        'assets/icons/app/$name.svg',
        height: 17,
        colorFilter: const ColorFilter.mode(Colors.white70, BlendMode.srcIn),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final String album = song.album?.trim() ?? '';
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: pureBlack ? Colors.black : AppColors.grey1E,
            borderRadius: AppRadius.sheetTop,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s23,
                AppSpacing.s15,
                AppSpacing.s23,
                AppSpacing.s20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SheetDragHandle(),
                  const SizedBox(height: AppSpacing.s18),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s6,
                    ),
                    child: Row(
                      children: [
                        _art(46, BorderRadius.circular(AppRadius.md)),
                        const SizedBox(width: AppSpacing.s13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                song.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _text(17),
                              ),
                              Text(
                                artistAlbumLabel(song, l10n, showAlbum: false),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _text(14, alpha: 0.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s17),
                  const Divider(height: 1, thickness: 1.5, color: _card),
                  if (artists.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s20),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        children: [
                          for (int i = 0; i < artists.length; i++) ...[
                            if (i > 0) const SizedBox(width: AppSpacing.s13),
                            _artistChip(artists[i]),
                          ],
                        ],
                      ),
                    ),
                  ] else
                    const SizedBox(height: AppSpacing.s7),
                  if (onViewAlbum != null && album.isNotEmpty)
                    _row(
                      leading: _art(46, BorderRadius.circular(AppRadius.sm)),
                      overline: l10n.album,
                      label: album,
                      onTap: onViewAlbum!,
                    ),
                  _row(
                    leading: _svgTile('info'),
                    label: l10n.aboutSong,
                    onTap: onAbout,
                  ),
                  _row(
                    leading: _svgTile('stream'),
                    label: l10n.streamInfo,
                    onTap: onStreamInfo,
                  ),
                  _row(
                    leading: _iconTile(LucideIcons.hand),
                    label: l10n.gestureTips,
                    onTap: () {
                      Navigator.of(context).pop();
                      showNowPlayingGesturesTutorial(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

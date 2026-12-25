import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';
import 'package:looper_player/ui/widgets/common/premium_section.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// A genre as a gradient card - its name, song count and a tilted cover in
/// the corner - that opens the genre's songs on tap. Used by the genres grid
/// and the home tab's genre row; [hapticOnTap] is the home row's tap tick.
///
/// A card is [aspectRatio] wide to tall unless its text needs more height, so
/// whoever gives a card its width asks [heightFor] how tall it must be there.
class GenreCard extends ConsumerWidget {
  /// A card's width divided by its height when its text fits.
  static const double aspectRatio = 1.35;

  // The card's text starts this far inside its edge; the far side also
  // leaves room so text doesn't overlap the album art too much.
  static const double _inset = 16;
  static const double _coverRoom = 56;

  /// How tall a card [width] wide must be to show [genre] and its song count
  /// at the current text size: [width] / [aspectRatio], or taller when the
  /// name (at most two lines) and the count do not fit in that.
  static double heightFor(
    BuildContext context, {
    required double width,
    required String genre,
    required int songCount,
  }) {
    // The border takes a pixel of the width on each side.
    final textWidth = width - 2 - _inset - _coverRoom;
    final name = AppFonts.textHeight(
      context,
      genre,
      _nameStyle(),
      maxWidth: textWidth,
      maxLines: 2,
    );
    final count = AppFonts.textHeight(
      context,
      _countLabel(AppLocalizations.of(context)!, songCount),
      _countStyle(),
      maxWidth: textWidth,
    );
    return math.max(width / aspectRatio, 2 + 2 * _inset + name + count);
  }

  final String genre;
  final List<Song> songs;
  final bool hapticOnTap;

  const GenreCard({
    super.key,
    required this.genre,
    required this.songs,
    this.hapticOnTap = false,
  });

  static String _countLabel(AppLocalizations l10n, int count) =>
      '$count ${l10n.songs}';

  // Built at each use: they follow the app font and weight the user picked.
  static TextStyle _nameStyle() => AppFonts.jostStyle(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.3,
  );

  static TextStyle _countStyle() => AppFonts.jostStyle(
    color: Colors.white.withValues(alpha: 0.75),
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    // Hash the genre string to produce a consistent vibrant color gradient
    final int hash = genre.hashCode;
    final double hue = (hash.abs() % 360).toDouble();
    final Color startColor = HSLColor.fromAHSL(1.0, hue, 0.70, 0.35).toColor();
    final Color endColor = HSLColor.fromAHSL(
      1.0,
      (hue + 45) % 360,
      0.80,
      0.18,
    ).toColor();

    // The first song with art doubles as the genre cover.
    final firstSongWithArt = songs.firstWhere(
      (s) => s.artPath != null,
      orElse: () => songs.first,
    );

    return BouncyTap(
      onTap: () {
        if (hapticOnTap) AppHaptics.light();
        ref
            .read(appNavigationProvider.notifier)
            .showCollection(
              title: genre,
              subtitle: l10n.genre,
              art: firstSongWithArt.artPath,
              songs: songs,
            );
      },
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Rotated Album Art in the bottom right corner
            if (firstSongWithArt.artPath != null)
              Positioned(
                bottom: -12,
                right: -12,
                child: Transform.rotate(
                  angle: 0.25,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(2, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: OptimizedImage(
                        imagePath: firstSongWithArt.artPath,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              )
            else
              Positioned(
                bottom: -10,
                right: -10,
                child: Transform.rotate(
                  angle: 0.25,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      LucideIcons.music,
                      size: 28,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),

            // Genre info on the left side
            Positioned(
              left: _inset,
              top: _inset,
              bottom: _inset,
              right: _coverRoom,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    genre,
                    style: _nameStyle(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(_countLabel(l10n, songs.length), style: _countStyle()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:looper_player/core/motion/list_wave.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/android/widgets/genre_card.dart';
import 'library_categories_views.dart';

class GenresGridView extends ConsumerWidget {
  const GenresGridView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Isar doesn't have a distinct query easily for genres if they are just
    // strings in Songs, so the grouping itself is cached in
    // songsByGenreProvider (memoized on the song list, not this screen's
    // build cycle) - only the localized "Unknown" label is applied here.
    final l10n = AppLocalizations.of(context)!;
    final songsByGenre = ref.watch(songsByGenreProvider);
    final genresMap = <String, List<Song>>{};
    for (final entry in songsByGenre.entries) {
      final genre = entry.key ?? l10n.unknown;
      genresMap.putIfAbsent(genre, () => []).addAll(entry.value);
    }

    final sortOptionIndex = ref.watch(
      settingsProvider.select((s) => s.genreSortOptionIndex),
    );
    final sortOption = GenreSortOption
        .values[sortOptionIndex.clamp(0, GenreSortOption.values.length - 1)];
    final q = CategorySearch.of(context);
    final genres = genresMap.keys
        .where((g) => CategorySearch.matches(q, [g]))
        .toList();
    sortGenresList(genres, genresMap, sortOption);

    return ListWave(
      child: GridView.builder(
        padding: const EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: 200,
        ),
        gridDelegate: _GenreGridDelegate(
          // Every card is as tall as the tallest genre's text needs.
          cardHeight: (width) => genres.fold(
            width / GenreCard.aspectRatio,
            (tallest, genre) => math.max(
              tallest,
              GenreCard.heightFor(
                context,
                width: width,
                genre: genre,
                songCount: genresMap[genre]!.length,
              ),
            ),
          ),
        ),
        itemCount: genres.length,
        itemBuilder: waveItems((context, index) {
          final genre = genres[index];
          return GenreCard(genre: genre, songs: genresMap[genre]!);
        }),
      ),
    );
  }
}

/// The genres grid's tiles: at most 220 px wide and [GenreCard.aspectRatio]
/// wide to tall, and taller when [cardHeight] says the cards' text needs it.
class _GenreGridDelegate extends SliverGridDelegateWithMaxCrossAxisExtent {
  _GenreGridDelegate({required this.cardHeight})
    : super(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 20,
        crossAxisSpacing: 20,
        childAspectRatio: GenreCard.aspectRatio,
      );

  /// How tall a card [width] wide must be here.
  final double Function(double width) cardHeight;

  // The grid asks on every scroll frame, so the text is measured once per
  // width. Each build of the grid brings a new delegate, so a new text size,
  // app font or genre list is measured again.
  double? _measuredWidth;
  double _measuredHeight = 0;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final tiles = super.getLayout(constraints) as SliverGridRegularTileLayout;
    final width = tiles.childCrossAxisExtent;
    if (_measuredWidth != width) {
      _measuredWidth = width;
      _measuredHeight = cardHeight(width);
    }
    return SliverGridRegularTileLayout(
      crossAxisCount: tiles.crossAxisCount,
      mainAxisStride: _measuredHeight + mainAxisSpacing,
      crossAxisStride: tiles.crossAxisStride,
      childMainAxisExtent: _measuredHeight,
      childCrossAxisExtent: tiles.childCrossAxisExtent,
      reverseCrossAxis: tiles.reverseCrossAxis,
    );
  }
}

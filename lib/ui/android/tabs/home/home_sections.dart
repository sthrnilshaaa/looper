part of 'android_home_tab.dart';

extension _HomeTabSections on _AndroidHomeTabState {
  Widget _buildHorizontalSection({
    required String title,
    required String actionText,
    required VoidCallback onActionTap,
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    // One card plus its margins: the row snaps a card at a time.
    required double snapExtent,
    double listHeight = 170,
    String? label,
    // Artist rows page with ← → instead of a View All pill.
    bool arrows = false,
    // App start: the section's data isn't in yet, so it shows card bones
    // (circles for artists) and cross-fades to the cards when it arrives.
    bool loading = false,
    bool circleSkeleton = false,
  }) {
    if (!loading && itemCount == 0) return const SizedBox.shrink();
    return SliverToBoxAdapter(
      // Keyed so the skeleton-to-cards fade stays with its own section when
      // another section appears above it during loading.
      key: ValueKey('home-section-$title'),
      child: AnimatedSwitcher(
        duration: AppDurations.medium2,
        switchInCurve: AppCurves.standard,
        switchOutCurve: AppCurves.exit,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [...previous, ?current],
        ),
        child: loading
            ? HomeCardRowSkeleton(
                key: const ValueKey('skeleton'),
                circle: circleSkeleton,
              )
            : _horizontalSectionBody(
                title: title,
                actionText: actionText,
                onActionTap: onActionTap,
                itemCount: itemCount,
                itemBuilder: itemBuilder,
                listHeight: listHeight,
                snapExtent: snapExtent,
                label: label,
                arrows: arrows,
              ),
      ),
    );
  }

  Widget _horizontalSectionBody({
    required String title,
    required String actionText,
    required VoidCallback onActionTap,
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    required double listHeight,
    required double snapExtent,
    String? label,
    bool arrows = false,
  }) {
    return KeyedSubtree(
      key: const ValueKey('content'),
      child: ScrollControllerScope(
        builder: (context, controller) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeSectionHeader(
              title: title,
              label: label,
              trailing: arrows
                  ? HomeRowArrows(controller: controller, extent: snapExtent)
                  : HomeViewAllPill(label: actionText, onTap: onActionTap),
            ),
            SizedBox(
              height: listHeight,
              child: ListView.builder(
                controller: controller,
                scrollDirection: Axis.horizontal,
                physics: CardSnapPhysics(extent: snapExtent),
                // Cards' own margins bring the first one to x = 23.
                padding: const EdgeInsets.symmetric(horizontal: 14.5),
                itemCount: itemCount,
                itemBuilder: itemBuilder,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _homeSectionHeader({
    required String title,
    required VoidCallback onViewAll,
  }) => HomeSectionHeader(
    title: title,
    trailing: HomeViewAllPill(
      label: AppLocalizations.of(context)!.viewAll,
      onTap: onViewAll,
    ),
  );

  /// "For You": the mix in columns of 4 rows (42px cover, title, artist,
  /// menu), paged sideways like the design.
  Widget _buildPicksPager(
    List<Song> picks,
    AppLocalizations l10n, {
    required bool showAlbum,
  }) {
    const rows = 4, columnWidth = 312.0;
    // A row is 56 px: its 42 px cover with 7 px above and below it, or its
    // title and artist lines with 6 px above and below them. Larger text
    // makes every row of the pager as tall as its tallest text.
    var rowHeight = 56.0;
    for (final song in picks) {
      final subtitle = artistAlbumLabel(song, l10n, showAlbum: showAlbum);
      var textHeight = AppFonts.textHeight(
        context,
        song.title,
        homeCardTitle(),
        maxWidth: double.infinity,
        maxLines: 1,
      );
      if (subtitle.isNotEmpty) {
        textHeight += AppFonts.textHeight(
          context,
          subtitle,
          homeCardSub(),
          maxWidth: double.infinity,
        );
      }
      rowHeight = math.max(rowHeight, textHeight + 12);
    }
    final columns = (picks.length / rows).ceil();
    return SizedBox(
      height: rows * rowHeight,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        // Snaps a column at a time, like the other shelves.
        physics: const CardSnapPhysics(extent: columnWidth),
        padding: const EdgeInsets.only(left: 25, right: AppSpacing.s8),
        itemCount: columns,
        itemExtent: columnWidth,
        itemBuilder: (context, c) => Column(
          children: [
            for (
              var i = c * rows;
              i < math.min((c + 1) * rows, picks.length);
              i++
            )
              SizedBox(
                height: rowHeight,
                child: _PickRow(
                  song: picks[i],
                  subtitle: artistAlbumLabel(
                    picks[i],
                    l10n,
                    showAlbum: showAlbum,
                  ),
                  onTap: () => ref
                      .read(playbackProvider.notifier)
                      .setPlaylist(picks, initialIndex: i),
                  onMore: () => _showSongOptions(context, picks[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildArtistItem(Artist artist, AppLocalizations l10n) {
    return Container(
      width: 90,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
      child: InkWell(
        onTap: () {
          ref
              .read(appNavigationProvider.notifier)
              .showArtist(artist, subtitle: l10n.artist);
        },
        borderRadius: BorderRadius.circular(AppRadius.x4l),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: ClipOval(
                child: OptimizedImage(
                  imageUrl:
                      artist.artistImageUrl != null &&
                          artist.artistImageUrl!.startsWith('http')
                      ? artist.artistImageUrl
                      : null,
                  imagePath:
                      artist.artistImageUrl != null &&
                          !artist.artistImageUrl!.startsWith('http')
                      ? artist.artistImageUrl
                      : artist.artPath,
                  fit: BoxFit.cover,
                  placeholder: Container(
                    color: Colors.white.withValues(alpha: 0.05),
                    child: const Center(
                      child: Icon(
                        LucideIcons.user,
                        size: 22,
                        color: Colors.white38,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s10),
            Text(
              artist.name,
              style: AppFonts.jostStyle(color: Colors.white, fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumItem(Album album, AppLocalizations l10n) {
    return Container(
      width: 128,
      margin: const EdgeInsets.symmetric(horizontal: 8.5),
      child: InkWell(
        onTap: () async {
          AppHaptics.light();
          await ref
              .read(appNavigationProvider.notifier)
              .showAlbum(album, unknownArtist: l10n.unknownArtist);
        },
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AspectRatio(
              aspectRatio: 1.0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: OptimizedImage(
                  imagePath: album.artPath,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.s3),
              child: Text(
                album.name,
                style: homeCardTitle(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: AppSpacing.s3),
              child: Text(
                // The design's album cards show the year under the name.
                album.year?.toString() ?? album.artist ?? l10n.unknownArtist,
                style: homeCardSub(size: 15),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Same size and shape as a card on the Genres screen (two columns on a
  /// phone, 1.35 wide to tall). Taller when a genre's text needs it: the
  /// cards are as tall as [GenreCard.heightFor] says for the widest name.
  static const double _genreCardWidth = 172;
  static const double _genreCardHeight =
      _genreCardWidth / GenreCard.aspectRatio;

  /// How tall the home row's genre cards are for the first [shown] of
  /// [genres], each with its songs in [genresMap].
  double _tallestGenreCard(
    Map<String, List<Song>> genresMap,
    List<String> genres,
    int shown,
  ) {
    var height = _HomeTabSections._genreCardHeight;
    for (final genre in genres.take(shown)) {
      final needed = GenreCard.heightFor(
        context,
        width: _HomeTabSections._genreCardWidth,
        genre: genre,
        songCount: genresMap[genre]!.length,
      );
      if (needed > height) height = needed;
    }
    return height;
  }

  /// The row is 8 px around its cards. When it ends with a View all card,
  /// whose caption hangs 8 px below a card, the row is that much taller, so
  /// the caption is inside the row at any text size.
  double _genreRowHeight(double cardHeight, {required bool withEndCard}) {
    var height = cardHeight + 2 * AppSpacing.s8;
    if (withEndCard) {
      final l10n = AppLocalizations.of(context)!;
      height +=
          AppSpacing.s8 +
          AppFonts.textHeight(
            context,
            l10n.viewAll,
            _viewAllCaptionStyle(),
            maxWidth: _HomeTabSections._genreCardWidth - 2 * AppSpacing.s6,
          );
    }
    return height;
  }

  static TextStyle _viewAllCaptionStyle() => AppFonts.jostStyle(
    color: Colors.white,
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  /// The row's last card: an arrow box as wide as [width], with a "View All"
  /// caption under it. [boxHeight] overrides the box's height (the genres
  /// row keeps it level with its cards).
  Widget _buildViewAllEndCard({
    required VoidCallback onTap,
    required AppLocalizations l10n,
    double width = 120,
    bool circle = false,
    double? boxHeight,
  }) {
    return Container(
      width: width,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onTap();
        },
        borderRadius: BorderRadius.circular(circle ? 30 : 5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: circle ? 60 : width,
              height: circle
                  ? 60
                  : (boxHeight ?? (width > 140 ? _genreCardHeight : width)),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                shape: circle ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: circle
                    ? null
                    : BorderRadius.circular(AppRadius.xs),
                border: Border.all(color: Colors.white12),
              ),
              child: const Center(
                child: Icon(
                  LucideIcons.arrowRight,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              l10n.viewAll,
              style: _viewAllCaptionStyle(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenreItem(
    String genre,
    List<Song> genreSongs,
    double cardHeight,
  ) {
    return Container(
      width: _genreCardWidth,
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s6,
        vertical: AppSpacing.s8,
      ),
      // At the top of the row, level with the View all card: the row is
      // taller than the cards when that card shows its caption.
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: cardHeight,
        child: GenreCard(genre: genre, songs: genreSongs, hapticOnTap: true),
      ),
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.song,
    required this.subtitle,
    required this.onTap,
    required this.onMore,
  });

  final Song song;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: () {
        AppHaptics.medium();
        onMore();
      },
      borderRadius: BorderRadius.circular(AppRadius.xs),
      child: Row(
        children: [
          SongArtwork(
            song: song,
            size: 42,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            indicatorSize: 18,
          ),
          const SizedBox(width: AppSpacing.s12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: homeCardTitle(),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: homeCardSub(),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: onMore,
            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
            icon: const Icon(
              Icons.more_vert_rounded,
              size: 22,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/motion/list_wave.dart';
import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:looper_player/ui/widgets/common/app_refresh_indicator.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/sort_menu_sheet.dart';

import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/services/storage/media_store_write_service.dart';

import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/android/widgets/enrichment_indicator.dart';
import 'package:looper_player/ui/android/widgets/library_skeletons.dart';
import 'package:looper_player/ui/widgets/common/app_skeleton.dart';
import 'package:looper_player/ui/android/widgets/premium_section.dart';
import 'package:looper_player/ui/android/widgets/large_tab_header.dart';
import 'package:looper_player/ui/android/tabs/library/categories/category_detail_wrapper.dart'
    show CategorySearch;
import 'package:looper_player/features/playlists/data/services/playlist_service.dart';
import 'package:looper_player/features/playlists/presentation/screens/playlist_view.dart'
    show playlistProvider;
import 'package:looper_player/features/library/domain/song_full_plays.dart';
import 'package:looper_player/ui/widgets/common/fast_scroller.dart';
import 'package:looper_player/ui/widgets/common/momentum_scroll_controller.dart';

import 'song_tile.dart';

import 'package:looper_player/core/utils/ui_utils.dart';

import 'song_columns.dart';

import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/ui/widgets/sheets/add_to_playlist_sheet.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';

import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
export 'song_tile.dart';
part 'sort_bottom_sheet.dart';

/// A run of [length] rows under a title that stays on top while they scroll.
typedef SongSection = ({String title, String detail, int length});

/// When a row's song was played, and how often.
typedef SongPlayed = ({String? at, int plays});

class SongsList extends ConsumerStatefulWidget {
  final List<Song> songs;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final String? searchQuery;
  final Playlist? playlist;
  final ScrollController? controller;
  final bool showEnrichmentIndicator;

  /// The library's songs are still loading at app start and [songs] is the
  /// part loaded so far: skeleton rows follow it (scrolling ends there),
  /// the header shows [totalCount], taps queue the whole list once it is in,
  /// and selection waits.
  final bool loading;
  final int? totalCount;

  /// False when the list cross-fades in over a loading skeleton: that fade
  /// is the arrival animation, so the rows don't wave in on top of it.
  final bool wave;

  /// Called when the user scrolls within 20 rows of the end (for paging).
  final VoidCallback? onEndReached;

  /// Custom refresh callback (e.g. for re-querying smart views without
  /// a full folder disk scan). Defaults to [LibraryNotifier.refreshLibrary].
  final Future<void> Function()? onRefresh;

  /// Callback to resolve the complete queue for playback when a song is tapped,
  /// instead of only the currently loaded page.
  final Future<List<Song>> Function()? resolveQueue;

  /// A last row after the songs (e.g. a page switcher). The header then
  /// counts [totalCount] instead of the rows shown.
  final Widget? footer;

  /// Titles over the rows, in order; their lengths add up to [songs]. A song
  /// may then be listed in more than one.
  final List<SongSection>? sections;

  /// What the row at an index says about its plays, one per song.
  final List<SongPlayed>? played;

  const SongsList({
    super.key,
    required this.songs,
    this.shrinkWrap = false,
    this.physics,
    this.searchQuery,
    this.playlist,
    this.controller,
    this.showEnrichmentIndicator = false,
    this.loading = false,
    this.totalCount,
    this.wave = true,
    this.onEndReached,
    this.onRefresh,
    this.resolveQueue,
    this.footer,
    this.sections,
    this.played,
  });

  @override
  ConsumerState<SongsList> createState() => _SongsListState();
}

// Selection lives here as plain widget state rather than a provider: nothing
// outside this list needs to know which rows are checked, and it must reset
// itself for free whenever the list is torn down (switching tabs, closing a
// playlist) instead of leaking a stale selection into the next screen.
class _SongsListState extends ConsumerState<SongsList> {
  final Set<String> _selectedPaths = {};

  // The fast scroller needs the list's controller; lists embedded without
  // one get their own.
  ScrollController? _ownController;
  ScrollController get _scrollController =>
      widget.controller ?? (_ownController ??= MomentumScrollController());

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_checkEndReached);
  }

  void _checkEndReached() {
    if (widget.onEndReached == null) return;
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.extentAfter < 1280) {
      widget.onEndReached!();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_checkEndReached);
    _ownController?.dispose();
    super.dispose();
  }

  bool get _isSelecting => _selectedPaths.isNotEmpty;

  /// Skeleton rows after the loaded part while [SongsList.loading].
  static const int _skeletonRows = 6;

  int get _rowCount =>
      widget.songs.length +
      (widget.loading ? _skeletonRows : 0) +
      (_hasFooter ? 1 : 0);

  bool get _hasFooter => widget.footer != null && !widget.loading;

  // Rows from this index on were skeletons until the last part arrived and
  // fade in when they are built.
  int _revealFrom = 1 << 30;

  @override
  void didUpdateWidget(SongsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loading && widget.songs.length > oldWidget.songs.length) {
      _revealFrom = oldWidget.songs.length;
    }
  }

  // By path: a song in two sections is still one song.
  List<Song> get _selectedSongs => {
    for (final s in widget.songs)
      if (_selectedPaths.contains(s.path)) s.path: s,
  }.values.toList();

  void _enterSelection(Song song) {
    setState(() => _selectedPaths.add(song.path));
  }

  void _toggleSelected(Song song) {
    setState(() {
      if (!_selectedPaths.remove(song.path)) {
        _selectedPaths.add(song.path);
      }
    });
  }

  void _clearSelection() => setState(_selectedPaths.clear);

  void _selectAll() {
    setState(() => _selectedPaths.addAll(widget.songs.map((s) => s.path)));
  }

  Future<void> _bulkFavorite() async {
    final selected = _selectedSongs;
    // Mixed selections favorite everything rather than toggling each song
    // independently - a per-song toggle would be unpredictable to the user
    // when some of the picked songs are already favorites and some aren't.
    final makeFavorite = selected.any((s) => !s.isFavorite);
    await ref
        .read(libraryProvider.notifier)
        .setFavorite(selected, makeFavorite);
    _clearSelection();
  }

  Future<void> _bulkAddToPlaylist(AppLocalizations l10n) async {
    final selected = _selectedSongs;
    final chosen = await showAddToPlaylistSheet(context, selected);
    if (chosen == null) return;
    if (!mounted) return;
    _clearSelection();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.addedTo(chosen)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _bulkShare() {
    ref.read(playbackProvider.notifier).shareSongs(_selectedSongs);
    _clearSelection();
  }

  Future<void> _bulkDelete(AppLocalizations l10n) async {
    final selected = _selectedSongs;
    final confirmed = await showTaskDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteSong),
        content: Text('${l10n.deleteSongConfirm} (${selected.length})'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              l10n.delete,
              style: AppFonts.jostStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    if (Platform.isAndroid) {
      // One MediaStore consent dialog covering every selected file at once
      // (API 30+) instead of the per-song dialog deleteSong() below would
      // otherwise trigger for each one. Whatever this can't cover (no batch
      // consent API before Android 11, or a file it couldn't resolve) is
      // simply left on disk for deleteSong() to prompt for individually.
      await MediaStoreWriteService.deleteFilesBatch(
        selected.map((s) => s.path).toList(),
      );
    }

    final notifier = ref.read(playbackProvider.notifier);
    // Sequential, reusing the same single-song path deleteSong() already
    // takes (file removal, DB row, queue/orphan bookkeeping) - a bulk-only
    // fast path isn't worth duplicating that logic for what's normally a
    // handful of songs at a time.
    for (final song in selected) {
      await notifier.deleteSong(song);
    }
    if (!mounted) return;
    _clearSelection();
  }

  Widget _buildSelectionBar(AppLocalizations l10n) {
    final accentColor = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(LucideIcons.x, size: 20),
            onPressed: _clearSelection,
            tooltip: l10n.cancel,
          ),
          Expanded(
            child: Text(
              '${_selectedPaths.length}',
              style: AppFonts.jostStyle(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: _selectAll,
            child: Text(context.l10n.selectAll),
          ),
          IconButton(
            icon: const Icon(LucideIcons.heart, size: 20),
            color: accentColor,
            tooltip: l10n.addToFavorites,
            onPressed: _bulkFavorite,
          ),
          IconButton(
            icon: const Icon(LucideIcons.listMusic, size: 20),
            color: accentColor,
            tooltip: l10n.addToPlaylists,
            onPressed: () => _bulkAddToPlaylist(l10n),
          ),
          IconButton(
            icon: const Icon(LucideIcons.share2, size: 20),
            color: accentColor,
            tooltip: l10n.share,
            onPressed: _bulkShare,
          ),
          IconButton(
            icon: const Icon(LucideIcons.trash2, size: 20),
            color: Colors.redAccent,
            tooltip: l10n.delete,
            onPressed: () => _bulkDelete(l10n),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n) {
    if (_isSelecting) return _buildSelectionBar(l10n);
    // Category screens show the count and sort button in their hero.
    if (CategorySearch.inScope(context)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 20, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${widget.loading || widget.footer != null ? (widget.totalCount ?? widget.songs.length) : widget.songs.length} ${l10n.songs}',
            style: AppFonts.jostStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.showEnrichmentIndicator)
            const Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: EnrichmentIndicator(),
                  ),
                ),
              ),
            ),
          RoundIconButton(
            icon: Icons.filter_list_rounded,
            tooltip: l10n.sortBy,
            onTap: () => showSongSortSheet(context, ref, l10n),
          ),
        ],
      ),
    );
  }

  /// The list every platform had before two-column mode; moved here
  /// unchanged so the desktop path can choose between it and the grid.
  Widget _buildSingleColumnList(AppLocalizations l10n) {
    if (!UiUtils.isDesktop) {
      // Touch screens have no scrollbar to grab, so a long list gets a
      // draggable thumb; desktop keeps its own scrollbar.
      return FastScroller(
        controller: _scrollController,
        itemCount: _rowCount,
        labelBuilder: _scrollLabelBuilder(),
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 180),
        child: widget.sections == null
            ? _buildSingleColumnListView(l10n, _scrollController)
            : _buildSectionedList(l10n, _scrollController),
      );
    }
    return widget.sections == null
        ? _buildSingleColumnListView(l10n, widget.controller)
        : _buildSectionedList(l10n, widget.controller);
  }

  /// The fast scroller's bubble text for a row - only where the order makes
  /// one meaningful: the library's own list, sorted by a name, year or play
  /// count.
  String? Function(int index)? _scrollLabelBuilder() {
    final library = ref.read(libraryProvider);
    if (!identical(widget.songs, library.songs)) return null;
    final songs = widget.songs;
    String? at(int i, String? Function(Song s) label) =>
        i < songs.length ? label(songs[i]) : null;
    return switch (library.sortStrategy) {
      SongSortStrategy.title => (i) => at(i, (s) => fastScrollLetter(s.title)),
      SongSortStrategy.artist => (i) => at(
        i,
        (s) => fastScrollLetter(s.artist),
      ),
      SongSortStrategy.album => (i) => at(i, (s) => fastScrollLetter(s.album)),
      SongSortStrategy.year => (i) => at(i, (s) => s.year?.toString() ?? '#'),
      SongSortStrategy.playCount => (i) => at(i, (s) => '${s.playCount}'),
      SongSortStrategy.fullPlays => (i) => at(
        i,
        (s) => songFullPlays(s).toStringAsFixed(1),
      ),
      _ => null,
    };
  }

  Widget _buildSingleColumnListView(
    AppLocalizations l10n,
    ScrollController? controller,
  ) {
    return ListView.builder(
      controller: controller,
      shrinkWrap: false,
      physics:
          widget.physics ??
          const AlwaysScrollableScrollPhysics(parent: LooperScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 180),
      itemCount: _rowCount,
      // Every row is the same fixed-height SongTile, so give the
      // sliver one real instance to measure once instead of
      // re-measuring each row as it scrolls into view - this is
      // the list a fast fling scroll actually has to keep up with.
      // A footer row has its own height, so it opts out.
      prototypeItem: _hasFooter ? null : _buildPrototypeRow(l10n),
      itemBuilder: (context, index) => _buildRow(index, l10n),
    );
  }

  Widget _buildSectionedList(
    AppLocalizations l10n,
    ScrollController? controller,
  ) {
    final surface = Theme.of(context).colorScheme.surface;
    var first = 0;
    final slivers = <Widget>[];
    for (final section in widget.sections!) {
      final start = first;
      first += section.length;
      final title = Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s12,
          AppSpacing.s20,
          AppSpacing.s8,
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  section.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.jostStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Text(
              section.detail,
              style: AppFonts.jostStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ),
      );
      slivers.add(
        SliverMainAxisGroup(
          slivers: [
            // The desktop shell shows its artwork behind the list, so a
            // solid title bar would cut through it; there it scrolls away.
            if (UiUtils.isDesktop)
              SliverToBoxAdapter(child: title)
            else
              PinnedHeaderSliver(
                child: ColoredBox(color: surface, child: title),
              ),
            SliverPrototypeExtentList.builder(
              prototypeItem: _buildPrototypeRow(l10n),
              itemCount: section.length,
              itemBuilder: (context, i) => _buildRow(start + i, l10n),
            ),
          ],
        ),
      );
    }
    return CustomScrollView(
      controller: controller,
      physics:
          widget.physics ??
          const AlwaysScrollableScrollPhysics(parent: LooperScrollPhysics()),
      slivers: [
        ...slivers,
        if (_hasFooter) SliverToBoxAdapter(child: widget.footer),
        const SliverPadding(padding: EdgeInsets.only(bottom: 180)),
      ],
    );
  }

  /// One real, inert row for a list's `prototypeItem` to measure.
  Widget _buildPrototypeRow(AppLocalizations l10n) => SongTile(
    showAlbum: true,
    song: widget.songs.first,
    l10n: l10n,
    songs: widget.songs,
    searchQuery: widget.searchQuery,
    playlist: widget.playlist,
    selectionMode: false,
    selected: false,
    onToggleSelect: () {},
    onEnterSelection: () {},
  );

  Widget _buildRow(int index, AppLocalizations l10n) {
    if (widget.onEndReached != null && index >= widget.songs.length - 20) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onEndReached?.call();
      });
    }
    if (_hasFooter && index == widget.songs.length) return widget.footer!;
    if (index >= widget.songs.length) {
      return AppSkeleton(child: SongRowSkeleton(index: index));
    }
    final song = widget.songs[index];
    final played = widget.played?[index];
    final tile = WaveItem(
      key: ValueKey(song.path),
      child: SongTile(
        showAlbum: true,
        song: song,
        l10n: l10n,
        songs: widget.songs,
        searchQuery: widget.searchQuery,
        playlist: widget.playlist,
        selectionMode: _isSelecting,
        selected: _selectedPaths.contains(song.path),
        onToggleSelect: () => _toggleSelected(song),
        onEnterSelection: widget.loading ? null : () => _enterSelection(song),
        playedAt: played?.at,
        plays: played?.plays ?? 1,
        resolveQueue:
            widget.resolveQueue ??
            (widget.loading
                ? ref.read(libraryProvider.notifier).loadedSongs
                : null),
      ),
    );
    return _RowReveal(
      key: ValueKey(song.path),
      animate: widget.loading && index >= _revealFrom,
      child: tile,
    );
  }

  /// Pinned section titles stay at the top edge, where the fade would hide
  /// them.
  Widget _edge(Widget list) => widget.sections == null || UiUtils.isDesktop
      ? TabHeaderFade(child: list)
      : list;

  /// Desktop only: the same rows laid out two across. 64 is the height of
  /// a two-line SongTile.
  Widget _buildTwoColumnGrid(AppLocalizations l10n) {
    return GridView.builder(
      controller: widget.controller,
      physics:
          widget.physics ??
          const AlwaysScrollableScrollPhysics(parent: LooperScrollPhysics()),
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 180),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 64,
        crossAxisSpacing: 24,
      ),
      itemCount: widget.songs.length + (_hasFooter ? 1 : 0),
      itemBuilder: (context, index) => _buildRow(index, l10n),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final list = Column(
      children: [
        _buildHeader(context, l10n),
        if (widget.shrinkWrap)
          ListView.builder(
            controller: widget.controller,
            shrinkWrap: true,
            physics: widget.physics ?? const LooperScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 180),
            itemCount: widget.songs.length,
            // Every row is the same fixed-height SongTile, so give the
            // sliver one real instance to measure once instead of
            // re-measuring each row as it scrolls into view.
            prototypeItem: _buildPrototypeRow(l10n),
            itemBuilder: (context, index) => _buildRow(index, l10n),
          )
        else
          Expanded(
            child: _edge(
              AppRefreshIndicator(
                onRefresh:
                    widget.onRefresh ??
                    () => ref
                        .read(libraryProvider.notifier)
                        .refreshLibrary(showVisualIndicator: false),
                child: UiUtils.isDesktop && widget.sections == null
                    ? LayoutBuilder(
                        builder: (context, constraints) =>
                            songColumnsFor(
                                  constraints.maxWidth,
                                  desktop: true,
                                  searching:
                                      widget.searchQuery?.isNotEmpty ?? false,
                                ) ==
                                2
                            ? _buildTwoColumnGrid(l10n)
                            : _buildSingleColumnList(l10n),
                      )
                    : _buildSingleColumnList(l10n),
              ),
            ),
          ),
      ],
    );
    // Rows arrive as one wave when the list first appears on screen.
    return widget.wave ? ListWave(child: list) : list;
  }
}

/// Fades a row in when it replaces a loading skeleton row; otherwise it is
/// just [child]. Decided once, when the row is first built.
class _RowReveal extends StatefulWidget {
  const _RowReveal({super.key, required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  State<_RowReveal> createState() => _RowRevealState();
}

class _RowRevealState extends State<_RowReveal>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 260),
      )..forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) return widget.child;
    return FadeTransition(
      opacity: CurvedAnimation(parent: controller, curve: Curves.easeOut),
      child: widget.child,
    );
  }
}

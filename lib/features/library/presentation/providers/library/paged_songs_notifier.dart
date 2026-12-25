import 'package:looper_player/features/connect/connect_playback_protocol.dart';
import 'package:looper_player/features/connect/connect_runtime.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';

enum PagedQueryKind { favorites, history }

class PagedSongs {
  final List<Song> items;
  final int total;

  /// Favorites / History show one page at a time.
  final int page;

  /// Summed duration of all [total] songs, in milliseconds.
  final int totalMs;

  const PagedSongs({
    required this.items,
    required this.total,
    this.totalMs = 0,
    this.page = 0,
  });

  int get pageCount => (total / PagedSongsNotifier.pageSize).ceil();
}

final pagedSongsProvider =
    AsyncNotifierProvider.family<
      PagedSongsNotifier,
      PagedSongs,
      PagedQueryKind
    >(PagedSongsNotifier.new);

class PagedSongsNotifier extends AsyncNotifier<PagedSongs> {
  PagedSongsNotifier(this.kind);
  final PagedQueryKind kind;

  static const int pageSize = 100;
  StreamSubscription? _sub;
  Timer? _debounce;
  bool _disposed = false;
  int _page = 0;
  String? _deviceId;
  String? get deviceId => _deviceId;
  int _request = 0;
  Future<List<Song>>? _deviceMatches;

  Future<List<Song>> _readDeviceSongs(String deviceId) async {
    final history = ConnectRuntime.instance.history;
    await history.load();
    final tracks = history.tracksFor(deviceId);
    if (tracks.isEmpty) return const [];
    final trackSet = tracks.toSet();
    final matches = <String, Song>{};
    for (final song in await DbService.isar.songs.where().findAll()) {
      final key = ConnectTrackDescriptor.fromSong(song).trackKey;
      if (trackSet.contains(key)) matches.putIfAbsent(key, () => song);
    }
    return [
      for (final key in tracks)
        if (matches[key] case final song?) song,
    ];
  }

  Future<void> setDevice(String? deviceId) async {
    if (kind != PagedQueryKind.history || deviceId == _deviceId) return;
    _deviceId = deviceId;
    _deviceMatches = null;
    _page = 0;
    await refresh();
  }

  QueryBuilder<Song, Song, QAfterFilterCondition> _filterQuery({
    String? search,
  }) {
    var q = switch (kind) {
      PagedQueryKind.favorites =>
        DbService.isar.songs.filter().isFavoriteEqualTo(true),
      PagedQueryKind.history =>
        DbService.isar.songs.filter().lastPlayedIsNotNull(),
    };
    if (search != null && search.trim().isNotEmpty) {
      final term = search.trim();
      q = q.and().group(
        (g) => g
            .titleContains(term, caseSensitive: false)
            .or()
            .artistContains(term, caseSensitive: false),
      );
    }
    return q;
  }

  QueryBuilder<Song, Song, QAfterSortBy> _sortedQuery({String? search}) {
    final filtered = _filterQuery(search: search);
    return switch (kind) {
      PagedQueryKind.favorites => filtered.sortByTitle(),
      PagedQueryKind.history => filtered.sortByLastPlayedDesc(),
    };
  }

  /// The current page.
  Future<PagedSongs> _load() async {
    final deviceId = _deviceId;
    if (deviceId != null) {
      final songs = await (_deviceMatches ??= _readDeviceSongs(deviceId));
      final page = _page
          .clamp(0, math.max(0, (songs.length - 1) ~/ pageSize))
          .toInt();
      return PagedSongs(
        items: songs.skip(page * pageSize).take(pageSize).toList(),
        total: songs.length,
        totalMs: songs.fold(0, (sum, song) => sum + (song.duration ?? 0)),
        page: page,
      );
    }
    final total = await _filterQuery().count();
    final totalMs = (await _filterQuery().durationProperty().findAll())
        .fold<int>(0, (sum, d) => sum + (d ?? 0));
    final page = _page.clamp(0, math.max(0, (total - 1) ~/ pageSize)).toInt();
    final items = await _sortedQuery()
        .offset(page * pageSize)
        .limit(pageSize)
        .findAll();
    return PagedSongs(items: items, total: total, totalMs: totalMs, page: page);
  }

  @override
  Future<PagedSongs> build() async {
    if (kind == PagedQueryKind.history) {
      final history = ConnectRuntime.instance.history;
      void onHistory() {
        _deviceMatches = null;
        if (_deviceId != null && !_disposed) unawaited(refresh());
      }

      history.addListener(onHistory);
      ref.onDispose(() => history.removeListener(onHistory));
    }
    ref.onDispose(() {
      _disposed = true;
      _sub?.cancel();
      _debounce?.cancel();
    });

    _sub ??= DbService.isar.songs.watchLazy().listen((_) {
      _deviceMatches = null;
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), () {
        if (!_disposed) {
          unawaited(refresh());
        }
      });
    });
    return _load();
  }

  Future<void> refresh() async {
    final request = ++_request;
    final result = await AsyncValue.guard(_load);
    if (_disposed || request != _request) return;
    if (result case AsyncData(:final value)) {
      _page = value.page;
    } else {
      _deviceMatches = null;
    }
    state = result;
  }

  Future<void> goToPage(int page) async {
    _page = page;
    await refresh();
  }

  /// Every song of the current filter, for the play queue.
  Future<List<Song>> fetchAll({String? search}) async {
    final id = _deviceId;
    if (id != null) return _deviceMatches ??= _readDeviceSongs(id);
    return _sortedQuery(search: search).findAll();
  }
}

/// Backwards compatibility provider for [favorites].
final favoritesProvider = Provider.autoDispose<AsyncValue<List<Song>>>((ref) {
  return ref
      .watch(pagedSongsProvider(PagedQueryKind.favorites))
      .whenData((p) => p.items);
});

/// Backwards compatibility provider for [recentlyPlayedScreen].
final recentlyPlayedScreenProvider =
    Provider.autoDispose<AsyncValue<List<Song>>>((ref) {
      return ref
          .watch(pagedSongsProvider(PagedQueryKind.history))
          .whenData((p) => p.items);
    });

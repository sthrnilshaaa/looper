import 'package:looper_player/features/connect/connect_playback_protocol.dart';
import 'package:looper_player/features/connect/connect_runtime.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/features/library/domain/play_history.dart';

enum PagedQueryKind { favorites, history }

class PagedSongs {
  final List<Song> items;
  final int total;

  /// Favorites / History show one page at a time.
  final int page;

  /// Summed duration of all [total] songs, in milliseconds.
  final int totalMs;

  /// History only: what each of [items] is, in its group. A song can be in
  /// several groups, so there can be more rows ([rowTotal]) than songs.
  final List<HistoryRow> rows;
  final int? rowTotal;
  final HistoryGroupBy groupBy;
  final HistoryWhen when;

  bool get isFiltered =>
      groupBy != HistoryGroupBy.day || when != HistoryWhen.any;

  const PagedSongs({
    required this.items,
    required this.total,
    this.totalMs = 0,
    this.page = 0,
    this.rows = const [],
    this.rowTotal,
    this.groupBy = HistoryGroupBy.day,
    this.when = HistoryWhen.any,
  });

  int get pageCount =>
      ((rowTotal ?? total) / PagedSongsNotifier.pageSize).ceil();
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
  Future<List<HistoryPlay>>? _deviceMatches;
  HistoryGroupBy _groupBy = HistoryGroupBy.day;
  HistoryWhen _when = HistoryWhen.any;
  static const _groupKey = 'history_group_v1';

  /// What was heard along with [deviceId] and is in this library.
  Future<List<HistoryPlay>> _readDevicePlays(String deviceId) async {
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
        if (matches[key] case final song?)
          (song: song, at: history.playedAt(deviceId, key)),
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

  /// History with the current device, filter and grouping, as rows.
  Future<List<HistoryRow>> _historyRows({String? search}) async {
    final since = _when.since(DateTime.now());
    final List<HistoryPlay> plays;
    if (_deviceId case final deviceId?) {
      plays = await (_deviceMatches ??= _readDevicePlays(deviceId));
    } else {
      final db = DbService.isar;
      final events = await db.playEvents
          .where()
          .playedAtGreaterThan(since ?? DateTime(1970), include: true)
          .findAll();
      final songs = await db.songs
          .filter()
          .lastPlayedIsNotNull()
          .or()
          .playCountGreaterThan(0)
          .findAll();
      plays = historyPlays(events, songs);
    }
    final term = search?.trim().toLowerCase() ?? '';
    return groupHistory([
      for (final play in plays)
        if ((since == null || !(play.at?.isBefore(since) ?? true)) &&
            (play.song.title.toLowerCase().contains(term) ||
                (play.song.artist?.toLowerCase().contains(term) ?? false)))
          play,
    ], _groupBy);
  }

  Future<PagedSongs> _loadHistory() async {
    final rows = await _historyRows();
    // A song can have a row on several days; the header counts songs.
    final songs = {for (final r in rows) r.song.path: r.song}.values;
    final page = _page
        .clamp(0, math.max(0, (rows.length - 1) ~/ pageSize))
        .toInt();
    final shown = rows.skip(page * pageSize).take(pageSize).toList();
    return PagedSongs(
      items: [for (final r in shown) r.song],
      rows: shown,
      rowTotal: rows.length,
      total: songs.length,
      totalMs: songs.fold(0, (sum, s) => sum + (s.duration ?? 0)),
      page: page,
      groupBy: _groupBy,
      when: _when,
    );
  }

  /// The current page.
  Future<PagedSongs> _load() async {
    if (kind == PagedQueryKind.history) return _loadHistory();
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
    // Riverpod keeps this notifier across rebuilds but runs onDispose on each
    // one, so every build must undo it.
    _disposed = false;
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

    if (kind == PagedQueryKind.history) {
      final saved = await LocalJsonStore.read(_groupKey);
      _groupBy = HistoryGroupBy.values.asNameMap()[saved] ?? HistoryGroupBy.day;
      if (_disposed) return _load();
    }

    _sub = DbService.isar.songs.watchLazy().listen((_) {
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

  Future<void> setGroupBy(HistoryGroupBy value) async {
    if (value == _groupBy) return;
    _groupBy = value;
    _page = 0;
    unawaited(LocalJsonStore.write(_groupKey, value.name));
    await refresh();
  }

  Future<void> setWhen(HistoryWhen value) async {
    if (value == _when) return;
    _when = value;
    _page = 0;
    await refresh();
  }

  /// Every song of the current filter, for the play queue.
  Future<List<Song>> fetchAll({String? search}) async {
    if (kind == PagedQueryKind.history) {
      // In the order shown.
      final rows = await _historyRows(search: search);
      return {for (final r in rows) r.song.path: r.song}.values.toList();
    }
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

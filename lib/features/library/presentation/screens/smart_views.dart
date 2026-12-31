import 'package:looper_player/features/connect/connect_runtime.dart';
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/features/library/domain/play_history.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:looper_player/features/library/presentation/widgets/songs/songs_list.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/common/filter_pill.dart';
import 'package:looper_player/ui/widgets/common/app_loading_indicator.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:looper_player/features/library/presentation/providers/library/paged_songs_notifier.dart';
import 'package:looper_player/ui/android/tabs/library/categories/category_detail_wrapper.dart'
    show CategorySearch;
export 'package:looper_player/features/library/presentation/providers/library/paged_songs_notifier.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) => _PagedSongsView(
    kind: PagedQueryKind.favorites,
    emptyIcon: LucideIcons.heart,
    emptyText: AppLocalizations.of(context)!.noFavoritesYet,
  );
}

class RecentlyPlayedView extends StatelessWidget {
  const RecentlyPlayedView({super.key});

  @override
  Widget build(BuildContext context) => _PagedSongsView(
    kind: PagedQueryKind.history,
    emptyIcon: LucideIcons.clock,
    emptyText: AppLocalizations.of(context)!.noHistoryYet,
  );
}

/// Favorites / History: one page of songs, and a page switcher at the end of the list.
class _PagedSongsView extends ConsumerWidget {
  const _PagedSongsView({
    required this.kind,
    required this.emptyIcon,
    required this.emptyText,
  });

  final PagedQueryKind kind;
  final IconData emptyIcon;
  final String emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = pagedSongsProvider(kind);
    final pagedAsync = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final q = CategorySearch.of(context);

    return pagedAsync.when(
      data: (paged) {
        final list = q.isNotEmpty
            ? _SearchedSongs(
                key: ValueKey(notifier.deviceId),
                query: q,
                fetch: notifier.fetchAll,
              )
            : paged.items.isEmpty
            ? _buildEmpty(
                context,
                emptyIcon,
                paged.when == HistoryWhen.any
                    ? emptyText
                    : context.l10n.analyzeNothingInPeriod,
              )
            : SongsList(
                // New page: fresh list scrolled to the top.
                key: ValueKey((
                  notifier.deviceId,
                  paged.page,
                  paged.groupBy,
                  paged.when,
                )),
                songs: paged.items,
                sections: kind == PagedQueryKind.history
                    ? _sections(context, paged)
                    : null,
                played: kind == PagedQueryKind.history
                    ? _played(context, paged)
                    : null,
                totalCount: paged.total,
                onRefresh: notifier.refresh,
                resolveQueue: notifier.fetchAll,
                footer: paged.pageCount > 1
                    ? _PageBar(
                        page: paged.page,
                        pageCount: paged.pageCount,
                        onPage: notifier.goToPage,
                      )
                    : null,
              );
        if (kind != PagedQueryKind.history) return list;
        final connect = ConnectRuntime.instance;
        return ListenableBuilder(
          listenable: connect,
          child: list,
          builder: (context, child) {
            final devices = connect.availableTargets;
            if (devices.isEmpty && notifier.deviceId == null) return child!;
            return Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: Text(context.l10n.allSongsEyebrow),
                        selected: notifier.deviceId == null,
                        onSelected: (_) => unawaited(notifier.setDevice(null)),
                      ),
                      for (final target in devices)
                        FilterChip(
                          label: Text(target.device.deviceName),
                          selected: notifier.deviceId == target.device.deviceId,
                          onSelected: (_) => unawaited(
                            notifier.setDevice(target.device.deviceId),
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(child: child!),
              ],
            );
          },
        );
      },
      loading: () => const AppLoadingIndicator(),
      error: (e, s) => Center(child: Text(context.l10n.errorWithDetails('$e'))),
    );
  }
}

List<SongSection> _sections(BuildContext context, PagedSongs paged) {
  final l10n = context.l10n;
  String title(HistoryGroup group) => switch (paged.groupBy) {
    HistoryGroupBy.artist => group.name ?? l10n.unknownArtist,
    HistoryGroupBy.album => group.name ?? l10n.unknownAlbum,
    HistoryGroupBy.day => switch (group.day) {
      final day? => _dayLabel(context, day),
      _ => l10n.historyEarlier,
    },
  };
  final sections = <SongSection>[];
  HistoryGroup? current;
  for (final HistoryRow(:group) in paged.rows) {
    if (identical(group, current)) {
      final last = sections.removeLast();
      sections.add((
        title: last.title,
        detail: last.detail,
        length: last.length + 1,
      ));
    } else {
      current = group;
      sections.add((
        title: title(group),
        detail: l10n.playsCount(group.plays),
        length: 1,
      ));
    }
  }
  return sections;
}

/// The time under a day, else the day.
List<SongPlayed> _played(BuildContext context, PagedSongs paged) => [
  for (final HistoryRow(:at, :plays) in paged.rows)
    (
      at: at == null
          ? null
          : paged.groupBy == HistoryGroupBy.day
          ? TimeOfDay.fromDateTime(at).format(context)
          : _dayLabel(context, at, short: true),
      plays: plays,
    ),
];

String _dayLabel(BuildContext context, DateTime at, {bool short = false}) {
  final today = DateUtils.dateOnly(DateTime.now());
  final day = DateUtils.dateOnly(at);
  if (day == today) return context.l10n.connectChatToday;
  if (day == DateUtils.addDaysToDate(today, -1)) {
    return context.l10n.connectChatYesterday;
  }
  final locale = Localizations.localeOf(context).toString();
  final sameYear = day.year == today.year;
  final format = short
      ? (sameYear ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale))
      : (sameYear ? DateFormat.MMMMEEEEd(locale) : DateFormat.yMMMMd(locale));
  return format.format(day);
}

/// History's filter button: when it was played, and how it is grouped.
/// Stays open, so both can be set at once.
void showHistoryFilterSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _HistoryFilterSheet(),
  );
}

class _HistoryFilterSheet extends ConsumerWidget {
  const _HistoryFilterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = pagedSongsProvider(PagedQueryKind.history);
    final paged = ref.watch(provider).value;
    final notifier = ref.read(provider.notifier);
    final accent = ref.watch(settingsProvider).accent;

    Widget choices<T>(
      String title,
      T? picked,
      List<(T, String)> options,
      void Function(T) onPick,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s12,
      children: [
        Text(
          title,
          style: AppFonts.jostStyle(
            color: Colors.white60,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final (value, label) in options)
              FilterPill(
                label: label,
                isSelected: picked == value,
                accent: accent,
                onTap: () => onPick(value),
              ),
          ],
        ),
      ],
    );

    return AppBottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s24,
        children: [
          choices(l10n.historyWhen, paged?.when, [
            (HistoryWhen.any, l10n.historyAnyTime),
            (HistoryWhen.today, l10n.connectChatToday),
            (HistoryWhen.week, l10n.last7Days),
            (HistoryWhen.month, l10n.last30Days),
          ], notifier.setWhen),
          choices(l10n.historyGroupBy, paged?.groupBy, [
            (HistoryGroupBy.day, l10n.historyDay),
            (HistoryGroupBy.artist, l10n.artist),
            (HistoryGroupBy.album, l10n.album),
          ], notifier.setGroupBy),
        ],
      ),
    );
  }
}

class _PageBar extends StatelessWidget {
  const _PageBar({
    required this.page,
    required this.pageCount,
    required this.onPage,
  });

  final int page;
  final int pageCount;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    void go(int p) {
      AppHaptics.selection();
      onPage(p);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(LucideIcons.chevronLeft, size: 20),
            tooltip: 'Previous page',
            onPressed: page > 0 ? () => go(page - 1) : null,
          ),
          const SizedBox(width: 8),
          Text(
            'Page ${page + 1} of $pageCount',
            style: AppFonts.jostStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(LucideIcons.chevronRight, size: 20),
            tooltip: 'Next page',
            onPressed: page < pageCount - 1 ? () => go(page + 1) : null,
          ),
        ],
      ),
    );
  }
}

Widget _buildEmpty(BuildContext context, IconData icon, String text) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 64, color: Colors.grey.withValues(alpha: 0.2)),
        const SizedBox(height: 16),
        Text(text),
      ],
    ),
  );
}

/// Every song of a paged list matching [query] (title or artist), not just
/// the page on screen.
class _SearchedSongs extends StatefulWidget {
  const _SearchedSongs({super.key, required this.query, required this.fetch});

  final String query;
  final Future<List<Song>> Function({String? search}) fetch;

  @override
  State<_SearchedSongs> createState() => _SearchedSongsState();
}

class _SearchedSongsState extends State<_SearchedSongs> {
  late Future<List<Song>> _results = _load();

  Future<List<Song>> _load() async => [
    for (final s in await widget.fetch(search: widget.query))
      if (CategorySearch.matches(widget.query, [s.title, s.artist])) s,
  ];

  @override
  void didUpdateWidget(_SearchedSongs old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query) _results = _load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Song>>(
      future: _results,
      builder: (context, snap) {
        final songs = snap.data;
        if (songs == null) return const AppLoadingIndicator();
        if (songs.isEmpty) {
          return _buildEmpty(
            context,
            LucideIcons.searchX,
            context.l10n.noSongsFound,
          );
        }
        return SongsList(songs: songs, searchQuery: widget.query);
      },
    );
  }
}

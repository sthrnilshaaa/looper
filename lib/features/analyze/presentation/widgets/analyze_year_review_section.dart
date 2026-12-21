import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/analyze/domain/year_in_review.dart';
import 'package:looper_player/features/analyze/presentation/providers/analyze_notifier.dart';
import 'package:looper_player/features/analyze/presentation/widgets/analyze_common.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Year-scoped Analyze report. Its inputs are indexed Isar streams, so remote
/// Connect merges update the intro, rankings, receipts, and comparison live.
class AnalyzeYearReviewSection extends ConsumerWidget {
  const AnalyzeYearReviewSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final year = ref.watch(analyzeSelectedYearProvider);
    final currentEvents = ref.watch(yearPlayEventsProvider(year));
    final previousEvents = ref.watch(yearPlayEventsProvider(year - 1));
    final localSongs = ref.watch(
      libraryProvider.select((library) => library.songs),
    );
    final accent = Theme.of(context).colorScheme.primary;

    if (currentEvents.isLoading || previousEvents.isLoading) {
      return const AnalyzeCard(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (currentEvents.hasError) {
      return AnalyzeCard(
        child: Text(
          'Could not load listening history for $year.',
          style: AppFonts.jostStyle(color: Colors.white70),
        ),
      );
    }

    final review = YearInReview.fromEvents(
      year: year,
      events: currentEvents.requireValue,
      localSongs: localSongs,
    );
    final previous = YearInReview.fromEvents(
      year: year - 1,
      events: previousEvents.asData?.value ?? const [],
    );
    final comparison = YearInReviewComparison.between(review, previous);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnalyzeSectionHeader(
          title: 'Year in Review',
          subtitle: 'A closer look at your listening',
          trailing: _YearSelector(
            year: year,
            maxYear: DateTime.now().year,
            onChanged: ref.read(analyzeSelectedYearProvider.notifier).select,
          ),
        ),
        AnalyzeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!review.hasEvents)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No listening history in $year yet.',
                    style: AppFonts.jostStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                )
              else ...[
                _IntroTrackCard(track: review.introTrack!, accent: accent),
                const SizedBox(height: 18),
                _TotalsRow(review: review),
                const SizedBox(height: 20),
                _YearHeuristics(review: review, accent: accent),
                const SizedBox(height: 16),
                _RankingGroup(
                  title: 'Top tracks',
                  children: [
                    for (final item in review.topTracks)
                      _RankingLine(
                        rank: review.topTracks.indexOf(item) + 1,
                        title: item.title,
                        subtitle: _metadataLine(item.artist, item.album),
                        value: formatListeningTime(
                          context,
                          item.totalListeningMs,
                        ),
                      ),
                  ],
                ),
                _RankingGroup(
                  title: 'Top artists',
                  children: [
                    for (
                      var index = 0;
                      index < review.topArtists.length;
                      index++
                    )
                      _RankingLine(
                        rank: index + 1,
                        title: review.topArtists[index].name,
                        subtitle:
                            '${review.topArtists[index].playCredit.toStringAsFixed(1)} '
                            'play credits',
                        value: formatListeningTime(
                          context,
                          review.topArtists[index].totalListeningMs,
                        ),
                      ),
                  ],
                ),
                _RankingGroup(
                  title: 'Top albums',
                  children: [
                    for (
                      var index = 0;
                      index < review.topAlbums.length;
                      index++
                    )
                      _RankingLine(
                        rank: index + 1,
                        title: _unknown(review.topAlbums[index].album),
                        subtitle: review.topAlbums[index].artist ?? '',
                        value: formatListeningTime(
                          context,
                          review.topAlbums[index].totalListeningMs,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                _MonthlyBreakdown(months: review.months, accent: accent),
                const SizedBox(height: 10),
                _GenrePreviewPanel(genres: review.topGenres, accent: accent),
                const SizedBox(height: 10),
                _ListeningReceipts(months: review.months),
              ],
              const SizedBox(height: 18),
              _TimeMachine(
                comparison: comparison,
                previousLoadError: previousEvents.hasError,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _YearSelector extends StatelessWidget {
  const _YearSelector({
    required this.year,
    required this.maxYear,
    required this.onChanged,
  });

  final int year;
  final int maxYear;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Previous year',
        visualDensity: VisualDensity.compact,
        onPressed: () => onChanged(year - 1),
        icon: const Icon(Icons.chevron_left, color: Colors.white70),
      ),
      Text(
        '$year',
        style: AppFonts.jostStyle(
          color: Colors.white,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      IconButton(
        tooltip: 'Next year',
        visualDensity: VisualDensity.compact,
        onPressed: year >= maxYear ? null : () => onChanged(year + 1),
        icon: const Icon(Icons.chevron_right, color: Colors.white70),
      ),
    ],
  );
}

class _IntroTrackCard extends StatelessWidget {
  const _IntroTrackCard({required this.track, required this.accent});

  final YearIntroTrack track;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.yMMMd(locale).format(track.timestamp.toLocal());
    final time = DateFormat.jm(locale).format(track.timestamp.toLocal());
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.28),
            Colors.white.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(LucideIcons.sparkles, color: accent, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your intro track',
                  style: AppFonts.jostStyle(
                    color: accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.jostStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _metadataLine(track.artist, track.album),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$date\n$time',
            textAlign: TextAlign.end,
            style: AppFonts.jostStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow({required this.review});

  final YearInReview review;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _Metric(
          label: 'LISTENING TIME',
          value: formatListeningTime(context, review.totalListeningMs),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _Metric(
          label: 'PLAYS',
          value: formatCount(context, review.playCount),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _Metric(
          label: 'MONTHS ACTIVE',
          value:
              '${review.months.where((month) => month.playCount > 0).length}',
        ),
      ),
    ],
  );
}

class _YearHeuristics extends StatelessWidget {
  const _YearHeuristics({required this.review, required this.accent});

  final YearInReview review;
  final Color accent;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final halfWidth = (constraints.maxWidth - 8) / 2;
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (review.listeningAge case final age?)
            SizedBox(
              width: halfWidth,
              child: _HeuristicTile(
                icon: Icons.access_time_rounded,
                title: 'Listening age',
                value: age.eraLabel,
                detail: 'Avg release year ${age.averageReleaseYear.round()}',
                accent: accent,
              ),
            ),
          if (review.soundStatus case final status?)
            SizedBox(
              width: halfWidth,
              child: _HeuristicTile(
                icon: Icons.graphic_eq_rounded,
                title: 'Sound status',
                value: status.label,
                detail: '${(status.repeatRatio * 100).round()}% repeat plays',
                accent: accent,
              ),
            ),
          if (review.bookTitle case final title?)
            SizedBox(
              width: constraints.maxWidth,
              child: _HeuristicTile(
                icon: Icons.menu_book_rounded,
                title: 'Your yearbook',
                value: title,
                accent: accent,
              ),
            ),
        ],
      );
    },
  );
}

class _HeuristicTile extends StatelessWidget {
  const _HeuristicTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? detail;
  final Color accent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: 0.075),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: accent.withValues(alpha: 0.12)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: accent),
            const SizedBox(width: 5),
            Text(
              title.toUpperCase(),
              style: AppFonts.jostStyle(
                color: Colors.white.withValues(alpha: 0.48),
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppFonts.jostStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (detail != null)
          Text(
            detail!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.jostStyle(
              color: Colors.white.withValues(alpha: 0.45),
              fontSize: 10,
            ),
          ),
      ],
    ),
  );
}

class _GenrePreviewPanel extends ConsumerWidget {
  const _GenrePreviewPanel({required this.genres, required this.accent});

  final List<YearGenreRanking> genres;
  final Color accent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playbackState = ref.watch(
      playbackProvider.select(
        (state) => (
          currentPath: state.currentSong?.path,
          isPlaying: state.isPlaying,
          isRemoteControl: state.isRemoteControl,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Subheading('Genre tapping'),
        const SizedBox(height: 4),
        Text(
          'Tap a genre for a local preview',
          style: AppFonts.jostStyle(
            color: Colors.white.withValues(alpha: 0.46),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        if (genres.isEmpty)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.035),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'No genre tags in this year’s listening yet.',
              style: AppFonts.jostStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12,
              ),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final genre in genres)
                Builder(
                  builder: (context) {
                    final previewing =
                        genre.previewCandidates.any(
                          (song) => song.path == playbackState.currentPath,
                        ) &&
                        playbackState.isPlaying;
                    return ActionChip(
                      avatar: Icon(
                        previewing ? Icons.pause_rounded : Icons.play_arrow,
                        size: 17,
                        color: accent,
                      ),
                      label: Text(
                        '${genre.name} · ${(genre.share * 100).round()}%',
                      ),
                      labelStyle: AppFonts.jostStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: accent.withValues(alpha: 0.13),
                      side: BorderSide(color: accent.withValues(alpha: 0.2)),
                      onPressed: () =>
                          unawaited(_previewGenre(context, ref, genre)),
                    );
                  },
                ),
            ],
          ),
        if (genres.isNotEmpty) ...[
          const SizedBox(height: 3),
          for (final genre in genres)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                genre.previewCandidates.isEmpty
                    ? '${genre.name}: no matching local track'
                    : '${genre.name}: ${genre.previewCandidates.first.title}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.jostStyle(
                  color: Colors.white.withValues(alpha: 0.42),
                  fontSize: 10,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

Future<void> _previewGenre(
  BuildContext context,
  WidgetRef ref,
  YearGenreRanking genre,
) async {
  if (ref.read(playbackProvider).isRemoteControl) {
    _showGenreMessage(context, 'Switch to this device for local previews.');
    return;
  }

  for (final song in genre.previewCandidates) {
    if (!await _isLocalTrackAvailable(song.path)) continue;
    if (!context.mounted) return;
    try {
      final playback = ref.read(playbackProvider.notifier);
      final state = ref.read(playbackProvider);
      if (state.currentSong?.path == song.path) {
        await playback.togglePlay();
      } else {
        await playback.playOnly(song);
      }
      if (state.currentSong?.path == song.path ||
          ref.read(playbackProvider).currentSong?.path == song.path) {
        return;
      }
    } catch (_) {
      // Try the next local duplicate if this candidate became unavailable.
    }
  }
  _showGenreMessage(
    context,
    'No playable local track is available for this genre.',
  );
}

Future<bool> _isLocalTrackAvailable(String path) async {
  if (path.trim().isEmpty) return false;
  try {
    final uri = Uri.tryParse(path);
    final scheme = uri?.scheme.toLowerCase();
    if (scheme == 'content') return true;
    if (scheme == 'http' || scheme == 'https') return false;
    final filePath = scheme == 'file' ? uri!.toFilePath() : path;
    return await File(filePath).exists();
  } catch (_) {
    return false;
  }
}

void _showGenreMessage(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppFonts.jostStyle(
          color: Colors.white.withValues(alpha: 0.42),
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppFonts.jostStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class _RankingGroup extends StatelessWidget {
  const _RankingGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_Subheading(title), const SizedBox(height: 7), ...children],
      ),
    );
  }
}

class _RankingLine extends StatelessWidget {
  const _RankingLine({
    required this.rank,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final int rank;
  final String title;
  final String subtitle;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        SizedBox(
          width: 23,
          child: Text(
            '$rank',
            style: AppFonts.jostStyle(
              color: Colors.white.withValues(alpha: 0.38),
              fontSize: 12,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.jostStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.42),
                    fontSize: 10,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: AppFonts.jostStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}

class _MonthlyBreakdown extends StatelessWidget {
  const _MonthlyBreakdown({required this.months, required this.accent});

  final List<YearMonthReview> months;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final maxListeningMs = months.fold<int>(
      0,
      (maxValue, month) =>
          month.totalListeningMs > maxValue ? month.totalListeningMs : maxValue,
    );
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Subheading('Monthly listening'),
        const SizedBox(height: 9),
        for (final month in months)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(
                  width: 36,
                  child: Text(
                    DateFormat.MMM(locale).format(DateTime(2024, month.month)),
                    style: AppFonts.jostStyle(
                      color: Colors.white.withValues(alpha: 0.48),
                      fontSize: 10,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      value: maxListeningMs == 0
                          ? 0
                          : month.totalListeningMs / maxListeningMs,
                      backgroundColor: Colors.white.withValues(alpha: 0.07),
                      color: accent.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 40,
                  child: Text(
                    month.totalListeningMs == 0
                        ? '—'
                        : formatListeningTime(context, month.totalListeningMs),
                    textAlign: TextAlign.end,
                    style: AppFonts.jostStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 9,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ListeningReceipts extends StatelessWidget {
  const _ListeningReceipts({required this.months});

  final List<YearMonthReview> months;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final activeMonths = months.where((month) => month.playCount > 0);
    if (activeMonths.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Subheading('Listening receipts · Why'),
        const SizedBox(height: 4),
        Text(
          'Monthly favorites and their share of your listening time',
          style: AppFonts.jostStyle(
            color: Colors.white.withValues(alpha: 0.46),
            fontSize: 11,
          ),
        ),
        for (final month in activeMonths)
          Theme(
            data: Theme.of(context).copyWith(
              dividerColor: Colors.transparent,
              splashColor: Colors.white.withValues(alpha: 0.04),
            ),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: Text(
                DateFormat.MMMM(locale).format(DateTime(2024, month.month)),
                style: AppFonts.jostStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${formatListeningTime(context, month.totalListeningMs)} · ${month.playCount} plays',
                style: AppFonts.jostStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                  fontSize: 10,
                ),
              ),
              children: [
                if (month.topTracks.isNotEmpty)
                  _ReceiptRows(
                    label: 'Tracks',
                    rows: [
                      for (final item in month.topTracks)
                        _ReceiptRowData(
                          title: item.title,
                          subtitle: _metadataLine(item.artist, item.album),
                          share: item.share,
                          listeningMs: item.totalListeningMs,
                        ),
                    ],
                  ),
                if (month.topArtists.isNotEmpty)
                  _ReceiptRows(
                    label: 'Artists · weighted credits',
                    rows: [
                      for (final item in month.topArtists)
                        _ReceiptRowData(
                          title: item.name,
                          subtitle:
                              '${item.playCredit.toStringAsFixed(1)} play credits',
                          share: item.share,
                          listeningMs: item.totalListeningMs,
                        ),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReceiptRowData {
  const _ReceiptRowData({
    required this.title,
    required this.subtitle,
    required this.share,
    required this.listeningMs,
  });

  final String title;
  final String subtitle;
  final double share;
  final int listeningMs;
}

class _ReceiptRows extends StatelessWidget {
  const _ReceiptRows({required this.label, required this.rows});

  final String label;
  final List<_ReceiptRowData> rows;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: AppFonts.jostStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${row.title} · ${_percentage(row.share)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.jostStyle(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 11,
                    ),
                  ),
                ),
                Text(
                  formatListeningTime(context, row.listeningMs),
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _TimeMachine extends StatelessWidget {
  const _TimeMachine({
    required this.comparison,
    required this.previousLoadError,
  });

  final YearInReviewComparison comparison;
  final bool previousLoadError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.history, size: 16, color: Colors.white70),
              const SizedBox(width: 7),
              const Expanded(child: _Subheading('Time Machine')),
              Text(
                '${comparison.previousYear} → ${comparison.year}',
                style: AppFonts.jostStyle(
                  color: Colors.white.withValues(alpha: 0.42),
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          if (previousLoadError)
            Text(
              'Could not load the previous year’s history.',
              style: AppFonts.jostStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12,
              ),
            )
          else if (!comparison.hasPreviousYearData)
            Text(
              'Available after another year of listening',
              style: AppFonts.jostStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12,
              ),
            )
          else ...[
            Text(
              '${comparison.totalListeningDeltaMs >= 0 ? '+' : '−'}'
              '${formatListeningTime(context, comparison.totalListeningDeltaMs.abs())} '
              'vs ${comparison.previousYear}',
              style: AppFonts.jostStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${comparison.sharedTopArtistKeys.length} top artists and '
              '${comparison.sharedTopTrackKeys.length} top tracks returned.',
              style: AppFonts.jostStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 11,
              ),
            ),
            if (comparison.newTopArtistNames.isNotEmpty)
              Text(
                'New top artists: ${comparison.newTopArtistNames.take(3).join(', ')}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.jostStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
            if (comparison.newTopTrackTitles.isNotEmpty)
              Text(
                'New top tracks: ${comparison.newTopTrackTitles.take(3).join(', ')}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.jostStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Subheading extends StatelessWidget {
  const _Subheading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: AppFonts.jostStyle(
      color: Colors.white.withValues(alpha: 0.88),
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
  );
}

String _metadataLine(String? artist, String? album) {
  final parts = [
    if (artist != null && artist.trim().isNotEmpty) artist.trim(),
    if (album != null && album.trim().isNotEmpty) album.trim(),
  ];
  return parts.isEmpty ? 'Unknown artist' : parts.join(' · ');
}

String _unknown(String? value) =>
    value == null || value.trim().isEmpty ? 'Unknown album' : value;

String _percentage(double share) => '${(share * 100).round()}%';

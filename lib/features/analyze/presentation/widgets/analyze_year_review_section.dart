import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/analyze/domain/year_in_review.dart';
import 'package:looper_player/features/analyze/presentation/providers/analyze_notifier.dart';
import 'package:looper_player/features/analyze/presentation/widgets/analyze_common.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Year-scoped report backed by indexed play-event date ranges.
class AnalyzeYearReviewSection extends ConsumerWidget {
  const AnalyzeYearReviewSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final year = ref.watch(analyzeSelectedYearProvider);
    final reviewAsync = ref.watch(yearInReviewProvider(year));
    final previousAsync = ref.watch(yearInReviewProvider(year - 1));
    final earliestAsync = ref.watch(earliestPlayEventDateProvider);
    final accent = Theme.of(context).colorScheme.primary;

    if (reviewAsync.isLoading ||
        previousAsync.isLoading ||
        earliestAsync.isLoading) {
      return const AnalyzeCard(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (reviewAsync.hasError) {
      return AnalyzeCard(
        child: Text(
          l10n.yearReviewLoadError(year),
          style: AppFonts.jostStyle(color: Colors.white70),
        ),
      );
    }

    final review = reviewAsync.requireValue;
    final earliestEvent = earliestAsync.asData?.value;
    final historyIncomplete =
        earliestAsync.hasError ||
        (earliestEvent != null && earliestEvent.isAfter(DateTime(year - 1)));
    final previous = previousAsync.asData?.value;
    final comparison = previous == null || historyIncomplete
        ? null
        : YearInReviewComparison.between(review, previous);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnalyzeSectionHeader(
          title: l10n.yearReviewTitle,
          subtitle: l10n.yearReviewSubtitle,
          trailing: _YearSelector(
            year: year,
            maxYear: DateTime.now().year,
            earliestYear: earliestEvent?.year,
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
                    l10n.yearReviewEmpty(year),
                    style: AppFonts.jostStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                )
              else ...[
                _IntroTrackCard(track: review.introTrack!, accent: accent),
                const SizedBox(height: 18),
                _TotalsRow(review: review),
                _RankingGroup(
                  title: l10n.yearReviewTopTracks,
                  children: [
                    for (
                      var index = 0;
                      index < review.topTracks.length;
                      index++
                    )
                      _RankingLine(
                        rank: index + 1,
                        title: review.topTracks[index].title,
                        subtitle: _metadataLine(
                          l10n,
                          review.topTracks[index].artist,
                          review.topTracks[index].album,
                        ),
                        value: formatListeningTime(
                          context,
                          review.topTracks[index].totalListeningMs,
                        ),
                      ),
                  ],
                ),
                _RankingGroup(
                  title: l10n.yearReviewTopArtists,
                  children: [
                    for (
                      var index = 0;
                      index < review.topArtists.length;
                      index++
                    )
                      _RankingLine(
                        rank: index + 1,
                        title: review.topArtists[index].name,
                        subtitle: l10n.playsCount(
                          review.topArtists[index].playCount,
                        ),
                        value: formatListeningTime(
                          context,
                          review.topArtists[index].totalListeningMs,
                        ),
                      ),
                  ],
                ),
                _RankingGroup(
                  title: l10n.yearReviewTopAlbums,
                  children: [
                    for (
                      var index = 0;
                      index < review.topAlbums.length;
                      index++
                    )
                      _RankingLine(
                        rank: index + 1,
                        title: _unknownAlbum(
                          l10n,
                          review.topAlbums[index].album,
                        ),
                        subtitle: review.topAlbums[index].artist ?? '',
                        value: formatListeningTime(
                          context,
                          review.topAlbums[index].totalListeningMs,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _MonthlyBreakdown(months: review.months, accent: accent),
                const SizedBox(height: 12),
                _ListeningReceipts(months: review.months),
              ],
              const SizedBox(height: 18),
              _TimeMachine(
                year: year,
                comparison: comparison,
                previousLoadError: previousAsync.hasError,
                historyIncomplete: historyIncomplete,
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
    required this.earliestYear,
    required this.onChanged,
  });

  final int year;
  final int maxYear;
  final int? earliestYear;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.yearReviewPreviousYear,
          visualDensity: VisualDensity.compact,
          onPressed: earliestYear != null && year > earliestYear!
              ? () => onChanged(year - 1)
              : null,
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
          tooltip: l10n.yearReviewNextYear,
          visualDensity: VisualDensity.compact,
          onPressed: year >= maxYear ? null : () => onChanged(year + 1),
          icon: const Icon(Icons.chevron_right, color: Colors.white70),
        ),
      ],
    );
  }
}

class _IntroTrackCard extends StatelessWidget {
  const _IntroTrackCard({required this.track, required this.accent});

  final YearIntroTrack track;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                  l10n.yearReviewIntroTrack,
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
                  _metadataLine(l10n, track.artist, track.album),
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeMonths = review.months.where((month) => month.playCount > 0);
    return Row(
      children: [
        Expanded(
          child: _Metric(
            label: l10n.yearReviewListeningTime,
            value: formatListeningTime(context, review.totalListeningMs),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Metric(
            label: l10n.yearReviewPlays,
            value: formatCount(context, review.playCount),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _Metric(
            label: l10n.yearReviewMonthsActive,
            value: formatCount(context, activeMonths.length),
          ),
        ),
      ],
    );
  }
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
        children: [
          Text(
            title,
            style: AppFonts.jostStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          ...children,
        ],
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
    final l10n = AppLocalizations.of(context)!;
    final maxListeningMs = months.fold<int>(
      0,
      (maxValue, month) =>
          month.totalListeningMs > maxValue ? month.totalListeningMs : maxValue,
    );
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.yearReviewMonthlyListening,
          style: AppFonts.jostStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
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
                  width: 44,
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
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final activeMonths = months.where((month) => month.playCount > 0);
    if (activeMonths.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.yearReviewListeningReceipts,
          style: AppFonts.jostStyle(
            color: Colors.white.withValues(alpha: 0.88),
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.yearReviewReceiptsSubtitle,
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
                '${formatListeningTime(context, month.totalListeningMs)} · '
                '${l10n.playsCount(month.playCount)}',
                style: AppFonts.jostStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                  fontSize: 10,
                ),
              ),
              children: [
                if (month.topTracks.isNotEmpty)
                  _ReceiptRows(
                    label: l10n.yearReviewTracks,
                    rows: [
                      for (final item in month.topTracks)
                        _ReceiptRowData(
                          title: item.title,
                          subtitle: _metadataLine(
                            l10n,
                            item.artist,
                            item.album,
                          ),
                          share: item.share,
                          listeningMs: item.totalListeningMs,
                        ),
                    ],
                  ),
                if (month.topArtists.isNotEmpty)
                  _ReceiptRows(
                    label: l10n.yearReviewArtists,
                    rows: [
                      for (final item in month.topArtists)
                        _ReceiptRowData(
                          title: item.name,
                          subtitle: l10n.playsCount(item.playCount),
                          share: item.share,
                          listeningMs: item.totalListeningMs,
                        ),
                    ],
                  ),
                if (month.topAlbums.isNotEmpty)
                  _ReceiptRows(
                    label: l10n.yearReviewAlbums,
                    rows: [
                      for (final item in month.topAlbums)
                        _ReceiptRowData(
                          title: _unknownAlbum(l10n, item.album),
                          subtitle: item.artist ?? '',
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${row.title} · ${_percentage(row.share)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.jostStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: 11,
                        ),
                      ),
                      if (row.subtitle.isNotEmpty)
                        Text(
                          row.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.jostStyle(
                            color: Colors.white.withValues(alpha: 0.45),
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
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
    required this.year,
    required this.comparison,
    required this.previousLoadError,
    required this.historyIncomplete,
  });

  final int year;
  final YearInReviewComparison? comparison;
  final bool previousLoadError;
  final bool historyIncomplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final comparison = this.comparison;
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
              Expanded(
                child: Text(
                  l10n.yearReviewTimeMachine,
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${year - 1} → $year',
                style: AppFonts.jostStyle(
                  color: Colors.white.withValues(alpha: 0.42),
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          if (previousLoadError)
            _TimeMachineMessage(text: l10n.yearReviewPreviousHistoryError)
          else if (historyIncomplete)
            _TimeMachineMessage(text: l10n.yearReviewIncompleteHistory)
          else if (comparison == null || !comparison.hasPreviousYearData)
            _TimeMachineMessage(text: l10n.yearReviewPriorYearUnavailable)
          else ...[
            Text(
              l10n.yearReviewDeltaVs(
                '${comparison.totalListeningDeltaMs >= 0 ? '+' : '−'}'
                '${formatListeningTime(context, comparison.totalListeningDeltaMs.abs())}',
                comparison.previousYear,
              ),
              style: AppFonts.jostStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              l10n.yearReviewSharedCounts(
                comparison.sharedTopArtistKeys.length,
                comparison.sharedTopTrackKeys.length,
              ),
              style: AppFonts.jostStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 11,
              ),
            ),
            if (comparison.newTopArtistNames.isNotEmpty)
              _TimeMachineMessage(
                text: l10n.yearReviewNewTopArtists(
                  comparison.newTopArtistNames.take(3).join(', '),
                ),
              ),
            if (comparison.newTopTrackTitles.isNotEmpty)
              _TimeMachineMessage(
                text: l10n.yearReviewNewTopTracks(
                  comparison.newTopTrackTitles.take(3).join(', '),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _TimeMachineMessage extends StatelessWidget {
  const _TimeMachineMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppFonts.jostStyle(
      color: Colors.white.withValues(alpha: 0.55),
      fontSize: 11,
    ),
  );
}

String _metadataLine(AppLocalizations l10n, String? artist, String? album) {
  final parts = [
    if (artist != null && artist.trim().isNotEmpty) artist.trim(),
    if (album != null && album.trim().isNotEmpty) album.trim(),
  ];
  return parts.isEmpty ? l10n.yearReviewUnknownArtist : parts.join(' · ');
}

String _unknownAlbum(AppLocalizations l10n, String? value) =>
    value == null || value.trim().isEmpty ? l10n.yearReviewUnknownAlbum : value;

String _percentage(double share) => '${(share * 100).round()}%';

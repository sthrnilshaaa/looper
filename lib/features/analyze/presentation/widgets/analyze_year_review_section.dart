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
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Year-scoped report backed by indexed play-event date ranges.
class AnalyzeYearReviewSection extends ConsumerWidget {
  const AnalyzeYearReviewSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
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
          l10n.yearReviewLoadError(year),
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
          title: l10n.yearReviewTitle,
          subtitle: l10n.yearReviewSubtitle,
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
                const SizedBox(height: 20),
                _YearHeuristics(review: review, accent: accent),
                const SizedBox(height: 16),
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.yearReviewPreviousYear,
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

class _YearHeuristics extends StatelessWidget {
  const _YearHeuristics({required this.review, required this.accent});

  final YearInReview review;
  final Color accent;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final l10n = AppLocalizations.of(context)!;
      final halfWidth = (constraints.maxWidth - 8) / 2;
      final age = review.listeningAge;
      final status = review.soundStatus;
      final book = review.bookTitle;
      final subject =
          book?.genre ??
          (book?.eraDecade == null
              ? l10n.yearReviewListening
              : _eraTitle(l10n, book!.eraDecade!));
      final statusLabel = status == null
          ? null
          : _soundStatusLabel(l10n, status);
      final bookTitle = book == null
          ? null
          : book.peakPeriod == null
          ? l10n.yearReviewBookTitle(book.year, subject)
          : l10n.yearReviewBookTitleWithPeriod(
              book.year,
              _periodName(l10n, book.peakPeriod!),
              subject,
            );

      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (age != null)
            SizedBox(
              width: halfWidth,
              child: _HeuristicTile(
                icon: Icons.access_time_rounded,
                title: l10n.yearReviewListeningAge,
                value: _eraLabel(l10n, age.eraDecade),
                detail: l10n.yearReviewAverageReleaseYear(
                  age.averageReleaseYear.round(),
                ),
                accent: accent,
              ),
            ),
          if (status != null)
            SizedBox(
              width: halfWidth,
              child: _HeuristicTile(
                icon: Icons.graphic_eq_rounded,
                title: l10n.yearReviewSoundStatus,
                value: statusLabel!,
                detail: l10n.yearReviewRepeatPlays(
                  (status.repeatRatio * 100).round(),
                ),
                accent: accent,
              ),
            ),
          if (bookTitle != null)
            SizedBox(
              width: constraints.maxWidth,
              child: _HeuristicTile(
                icon: Icons.menu_book_rounded,
                title: l10n.yearReviewYearbook,
                value: bookTitle,
                accent: accent,
              ),
            ),
        ],
      );
    },
  );
}

String _periodName(AppLocalizations l10n, ListeningPeriod period) =>
    switch (period) {
      ListeningPeriod.morning => l10n.yearReviewPeriodMorning,
      ListeningPeriod.afternoon => l10n.yearReviewPeriodAfternoon,
      ListeningPeriod.evening => l10n.yearReviewPeriodEvening,
      ListeningPeriod.lateNight => l10n.yearReviewPeriodLateNight,
    };

String _eraTitle(AppLocalizations l10n, int decade) => l10n.yearReviewEraTitle(
  decade >= 2000 ? '$decade' : (decade % 100).toString().padLeft(2, '0'),
);

String _eraLabel(AppLocalizations l10n, int decade) {
  final decadeNumber = decade >= 2010
      ? '$decade'
      : (decade % 100).toString().padLeft(2, '0');
  if (decade >= 2010) return l10n.yearReviewEraKid(decadeNumber);
  if (decade >= 1990) return l10n.yearReviewEraCrateDigger(decadeNumber);
  if (decade >= 1970) return l10n.yearReviewEraTimeTraveler(decadeNumber);
  return l10n.yearReviewEraArchivist(decadeNumber);
}

String _soundStatusLabel(AppLocalizations l10n, YearSoundStatus status) {
  final period = _periodName(l10n, status.peakPeriod);
  final genre = status.genre;
  final repeats = status.repeatRatio >= 0.35;
  if (genre != null) {
    return repeats
        ? l10n.yearReviewGenreLooper(period, genre)
        : l10n.yearReviewGenreExplorer(period, genre);
  }
  return repeats
      ? l10n.yearReviewDeepDiver(period)
      : l10n.yearReviewSoundSeeker(period);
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
    final l10n = AppLocalizations.of(context)!;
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
        Text(
          l10n.yearReviewGenrePreviews,
          style: AppFonts.jostStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.yearReviewGenrePreviewSubtitle,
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
              l10n.yearReviewNoGenres,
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
                        l10n.yearReviewGenreShare(
                          genre.name,
                          (genre.share * 100).round(),
                        ),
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
                    ? l10n.yearReviewGenreNoLocalTrack(genre.name)
                    : l10n.yearReviewGenrePreviewSong(
                        genre.name,
                        genre.previewCandidates.first.title,
                      ),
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
  final l10n = AppLocalizations.of(context)!;
  if (ref.read(playbackProvider).isRemoteControl) {
    _showGenreMessage(context, l10n.yearReviewRemotePreviewUnavailable);
    return;
  }

  final candidates = await availableGenrePreviewSongs(
    genre.previewCandidates,
    isAvailable: _isLocalTrackAvailable,
  );
  for (final song in candidates) {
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
  _showGenreMessage(context, l10n.yearReviewNoPlayableGenreTrack);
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
    required this.comparison,
    required this.previousLoadError,
  });

  final YearInReviewComparison comparison;
  final bool previousLoadError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
            _TimeMachineMessage(text: l10n.yearReviewPreviousHistoryError)
          else if (!comparison.hasPreviousYearData)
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

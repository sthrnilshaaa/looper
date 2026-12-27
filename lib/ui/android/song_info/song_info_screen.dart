import 'package:looper_player/features/playback/domain/lyric_models.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'dart:io';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/ui/widgets/common/app_loading_indicator.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/playback/data/audio_analyzer.dart';
import 'package:looper_player/features/playback/data/lyrics_fetcher.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/ui/widgets/common/song_artwork.dart';
import 'package:intl/intl.dart';
import 'package:looper_player/ui/android/widgets/audio_analysis/audio_analysis_widget.dart';
import 'package:looper_player/ui/android/widgets/premium_section.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

class SongInfoScreen extends ConsumerStatefulWidget {
  final Song song;

  const SongInfoScreen({super.key, required this.song});

  @override
  ConsumerState<SongInfoScreen> createState() => _SongInfoScreenState();
}

class _SongInfoScreenState extends ConsumerState<SongInfoScreen> {
  late Future<AudioAnalysis?> _analysisFuture;
  late Future<String?> _lyricsFuture;
  bool _lyricsExpanded = false;

  @override
  void initState() {
    super.initState();
    _analysisFuture = AudioAnalyzer.analyze(widget.song.path);
    _lyricsFuture = LyricsFetcher.fetchLyrics(widget.song);
  }

  String _cleanLyrics(String rawLrc) => LrcParser.plainText(rawLrc);

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final l10n = AppLocalizations.of(context)!;
    final isLandscape = Responsive.isLandscape(MediaQuery.sizeOf(context));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Blurred Background
          if (settings.enableDynamicTheming &&
              !settings.disableBlur &&
              widget.song.artPath != null)
            Positioned.fill(
              child: RepaintBoundary(
                child: Stack(
                  children: [
                    ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Image.file(
                        File(widget.song.artPath!),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        cacheWidth: 100,
                        cacheHeight: 100,
                        gaplessPlayback: true,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                    Container(color: Colors.black.withValues(alpha: 0.85)),
                  ],
                ),
              ),
            )
          else
            Container(color: theme.colorScheme.surface),

          SafeArea(
            child: Column(
              children: [
                // Top Bar
                _buildTopBar(context),

                Expanded(
                  // In landscape, cap the reading width and center it instead
                  // of stretching every info row edge-to-edge across the
                  // whole window.
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isLandscape ? 700 : double.infinity,
                      ),
                      child: SingleChildScrollView(
                        physics: const LooperScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s20,
                          AppSpacing.s10,
                          AppSpacing.s20,
                          AppSpacing.s30,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildHeroSection(primaryColor),
                            const SizedBox(height: AppSpacing.s32),

                            // FutureBuilder for FFprobe Metadata
                            FutureBuilder<AudioAnalysis?>(
                              future: _analysisFuture,
                              builder: (context, snapshot) {
                                final analysis = snapshot.data;
                                final isLoading =
                                    snapshot.connectionState ==
                                    ConnectionState.waiting;

                                // Dynamic Format
                                final format = widget.song.path
                                    .split('.')
                                    .last
                                    .toUpperCase();

                                return Column(
                                  children: [
                                    // Complete Metadata details card
                                    _buildInfoSection(
                                      title: l10n.metadataDetails,
                                      icon: LucideIcons.tags,
                                      isLoading: isLoading,
                                      items: [
                                        _InfoItem(
                                          l10n.trackTitle,
                                          widget.song.title,
                                        ),
                                        _InfoItem(
                                          l10n.artist,
                                          widget.song.artist ??
                                              l10n.unknownArtist,
                                        ),
                                        _InfoItem(
                                          l10n.album,
                                          widget.song.album ??
                                              l10n.unknownAlbum,
                                        ),
                                        if (analysis?.composer != null &&
                                            analysis!.composer!.isNotEmpty)
                                          _InfoItem(
                                            l10n.composer,
                                            analysis.composer!,
                                          ),
                                        _InfoItem(
                                          l10n.genre,
                                          widget.song.genre ??
                                              l10n.unknownGenre,
                                        ),
                                        if (widget.song.year != null &&
                                            widget.song.year! > 0)
                                          _InfoItem(
                                            l10n.releaseYear,
                                            widget.song.year.toString(),
                                          ),
                                        _InfoItem(
                                          'ISRC',
                                          (analysis?.isrc == null ||
                                                  analysis!.isrc!.isEmpty)
                                              ? l10n.notAvailable
                                              : analysis.isrc!,
                                        ),
                                        _InfoItem(
                                          l10n.recordLabel,
                                          (analysis?.label == null ||
                                                  analysis!.label!.isEmpty)
                                              ? l10n.notAvailable
                                              : analysis.label!,
                                        ),
                                        _InfoItem(
                                          l10n.copyright,
                                          (analysis?.copyright == null ||
                                                  analysis!.copyright!.isEmpty)
                                              ? l10n.notAvailable
                                              : analysis.copyright!,
                                          isLong: true,
                                        ),
                                        _InfoItem(
                                          l10n.encoder,
                                          (analysis?.encoder == null ||
                                                  analysis!.encoder!.isEmpty)
                                              ? l10n.notAvailable
                                              : analysis.encoder!,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.s24),

                                    // File info card
                                    _buildInfoSection(
                                      title: l10n.fileInformation,
                                      icon: LucideIcons.fileText,
                                      isLoading: false,
                                      items: [
                                        _InfoItem(
                                          l10n.fileName,
                                          widget.song.path
                                              .split(Platform.pathSeparator)
                                              .last,
                                        ),
                                        _InfoItem(l10n.fileFormat, format),
                                        _InfoItem(
                                          l10n.fileSize,
                                          _formatFileSize(widget.song.path),
                                        ),
                                        _InfoItem(
                                          l10n.dateAdded,
                                          DateFormat.yMMMd(
                                            Localizations.localeOf(
                                              context,
                                            ).toString(),
                                          ).add_jm().format(
                                            widget.song.dateAdded,
                                          ),
                                        ),
                                        _InfoItem(
                                          l10n.absolutePath,
                                          widget.song.path,
                                          isLong: true,
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.s24),

                            // Lyrics card
                            _buildLyricsSection(),
                            const SizedBox(height: AppSpacing.s24),

                            // Live audio quality analysis card
                            Text(
                              l10n.acousticSpectralAnalysis,
                              style: AppFonts.jostStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s12),
                            AudioAnalysisCard(filePath: widget.song.path),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s10,
        vertical: AppSpacing.s8,
      ),
      child: Row(
        children: [
          PremiumSection(
            useExpanded: false,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            width: 44,
            height: 44,
            onTap: () => Navigator.pop(context),
            child: const Icon(
              LucideIcons.chevronLeft,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          Text(
            l10n.songDetails,
            style: AppFonts.jostStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildHeroSection(Color primaryColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            child: SongArtwork(
              song: widget.song,
              size: 120,
              showIndicator: false,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.song.title,
                style: AppFonts.jostStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.s6),
              Text(
                widget.song.artist ?? context.l10n.unknownArtist,
                style: AppFonts.jostStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: AppSpacing.s4),
              Text(
                widget.song.album ?? context.l10n.unknownAlbum,
                style: AppFonts.jostStyle(
                  color: primaryColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLyricsSection() {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<String?>(
      future: _lyricsFuture,
      builder: (context, snapshot) {
        final rawLyrics = snapshot.data;
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        if (isLoading) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xxxl),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.s24),
              color: Colors.white.withValues(alpha: 0.04),
              child: const AppLoadingIndicator(),
            ),
          );
        }

        if (rawLyrics == null || rawLyrics.trim().isEmpty) {
          return const SizedBox.shrink();
        }

        final cleanedLyrics = _cleanLyrics(rawLyrics);
        final lines = cleanedLyrics.split('\n');
        final hasManyLines = lines.length > 5;
        final displayedLines = _lyricsExpanded || !hasManyLines
            ? lines
            : lines.take(5).toList();

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xxxl),
          child: _buildCard(
            icon: LucideIcons.fileKey,
            title: l10n.lyrics,
            children: [
              Text(
                displayedLines.join('\n'),
                style: AppFonts.familyStyle(
                  AppFonts.activeFontFamily,
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              if (hasManyLines) ...[
                const SizedBox(height: AppSpacing.s16),
                Divider(color: Colors.white.withValues(alpha: 0.08)),
                const SizedBox(height: AppSpacing.s8),
                InkWell(
                  onTap: () {
                    setState(() {
                      _lyricsExpanded = !_lyricsExpanded;
                    });
                  },
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.s8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _lyricsExpanded ? l10n.showLess : l10n.showMore,
                          style: AppFonts.jostStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s4),
                        Icon(
                          _lyricsExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: Theme.of(context).colorScheme.primary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// The bordered, faintly gradient card both sections sit on: an icon +
  /// [title] header (with a spinner while [isLoading]) above [children].
  Widget _buildCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
    bool isLoading = false,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xxxl),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.04),
            Colors.white.withValues(alpha: 0.01),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: Colors.white.withValues(alpha: 0.5),
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.s12),
                Text(
                  title,
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isLoading) ...[
                  const SizedBox(width: AppSpacing.s12),
                  const AppLoadingIndicator(size: 24),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.s20),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required List<_InfoItem> items,
    bool isLoading = false,
  }) {
    final card = _buildCard(
      icon: icon,
      title: title,
      isLoading: isLoading,
      children: [
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label.toUpperCase(),
                  style: AppFonts.jostStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  item.value,
                  style: AppFonts.jostStyle(color: Colors.white, fontSize: 14),
                  maxLines: item.isLong ? 5 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ],
    );

    final useBlur = ref.watch(
      settingsProvider.select((s) => s.sheetShouldBlur),
    );
    if (!useBlur) return card;
    final blurSigma = ref.watch(
      settingsProvider.select((s) => s.sheetBlurSigma),
    );

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xxxl),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: card,
        ),
      ),
    );
  }

  String _formatFileSize(String path) {
    try {
      final file = File(path);
      final bytes = file.lengthSync();
      if (bytes <= 0) return "0 B";
      const suffixes = ["B", "KB", "MB", "GB", "TB"];
      var i = (math.log(bytes) / math.log(1024)).floor();
      return '${(bytes / math.pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
    } catch (_) {
      return "N/A";
    }
  }
}

class _InfoItem {
  final String label;
  final String value;
  final bool isLong;

  _InfoItem(this.label, this.value, {this.isLong = false});
}

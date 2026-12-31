import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/features/analyze/domain/analyze_models.dart';
import 'package:looper_player/features/analyze/presentation/widgets/analyze_common.dart';
import 'package:looper_player/ui/widgets/common/song_artwork.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// A preview of the summary card, and a button that shares it as a picture.
Future<void> showAnalyzeShareSheet(
  BuildContext context,
  AnalyzeSnapshot snapshot,
) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (_) => AnalyzeShareSheet(snapshot: snapshot),
);

class AnalyzeShareSheet extends StatefulWidget {
  const AnalyzeShareSheet({super.key, required this.snapshot});

  final AnalyzeSnapshot snapshot;

  @override
  State<AnalyzeShareSheet> createState() => _AnalyzeShareSheetState();
}

class _AnalyzeShareSheetState extends State<AnalyzeShareSheet> {
  final _card = GlobalKey();
  bool _sharing = false;

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    AppHaptics.medium();
    final failed = context.l10n.couldNotGenerateShareImage;
    final title = context.l10n.analyzeShare;
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (UiUtils.isDesktop) {
        // Desktops have no share menu for pictures: save it instead.
        await FilePicker.saveFile(
          dialogTitle: title,
          fileName: 'looper_stats.png',
          bytes: bytes!.buffer.asUint8List(),
        );
        return;
      }
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/looper_stats.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (error, stack) {
      LoggerHelper.write('Could not share the listening card', error, stack);
      messenger?.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return AppBottomSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.analyzeShare,
            style: AppFonts.jostStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppSpacing.s14),
          Flexible(
            child: SingleChildScrollView(
              child: RepaintBoundary(
                key: _card,
                child: _Card(snapshot: widget.snapshot, accent: accent),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s14),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _sharing ? null : _share,
            child: Text(context.l10n.analyzeShareImage),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.snapshot, required this.accent});

  final AnalyzeSnapshot snapshot;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final song = snapshot.topSongs.firstOrNull?.song;
    final genre = snapshot.topGenreName;
    final dim = AppFonts.jostStyle(color: Colors.white70, fontSize: 12);
    Widget line(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: dim),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.jostStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        // Opaque: the picture has no sheet behind it.
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(accent.withValues(alpha: 0.35), Colors.black),
            const Color(0xFF0F0F11),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              snapshot.period == AnalyzePeriod.all
                  ? l10n.analyzeShareTitleAll
                  : l10n.analyzeShareTitle(
                      analyzePeriodLabel(context, snapshot.period),
                    ),
              style: dim,
            ),
            Text(
              formatListeningTime(context, snapshot.totalListenedMs),
              style: AppFonts.jostStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(l10n.playsCount(snapshot.totalPlays), style: dim),
            if (song != null) ...[
              const SizedBox(height: AppSpacing.s14),
              SongArtwork(
                song: song,
                size: 120,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              line(l10n.analyzeYourTopSong, song.title),
            ],
            if (snapshot.topArtists.firstOrNull case final artist?)
              line(l10n.topArtists, artist.name),
            if (genre != null)
              line(l10n.analyzeTopGenre, genreLabel(context, genre)),
            const SizedBox(height: AppSpacing.s16),
            Text('Looper Player', style: dim),
          ],
        ),
      ),
    );
  }
}

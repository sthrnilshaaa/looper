import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';
import 'package:looper_player/ui/widgets/common/song_playback_overlay.dart';

/// Artwork that keeps identifying the loaded song when playback is paused.
class SongArtwork extends ConsumerWidget {
  const SongArtwork({
    super.key,
    required this.song,
    required this.size,
    this.borderRadius = BorderRadius.zero,
    this.placeholder,
    this.cacheWidth,
    this.cacheHeight,
    this.indicatorSize = 24,
    this.showIndicator = true,
  });

  final Song song;
  final double size;
  final BorderRadius borderRadius;
  final Widget? placeholder;
  final int? cacheWidth;
  final int? cacheHeight;
  final double indicatorSize;

  /// Off in menus and sheets: the playing animation is for lists only.
  final bool showIndicator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCurrent =
        showIndicator &&
        ref.watch(
          playbackProvider.select((s) => s.currentSong?.path == song.path),
        );
    final isPlaying =
        isCurrent && ref.watch(playbackProvider.select((s) => s.isPlayingHere));
    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            SongArtworkImage(
              song: song,
              width: size,
              height: size,
              placeholder: placeholder,
              cacheWidth: cacheWidth,
              cacheHeight: cacheHeight,
            ),
            if (isCurrent)
              SongPlaybackOverlay(
                isPlaying: isPlaying,
                indicatorSize: indicatorSize,
              ),
          ],
        ),
      ),
    );
  }
}

/// Artwork for the current song, preferring Connect's received thumbnail when
/// the track is a remote placeholder with no local audio/art file.
class SongArtworkImage extends ConsumerWidget {
  const SongArtworkImage({
    super.key,
    required this.song,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.cacheWidth,
    this.cacheHeight,
  });

  final Song song;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final int? cacheWidth;
  final int? cacheHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remoteBytes = ref.watch(
      playbackProvider.select(
        (state) => state.currentSong?.path == song.path
            ? state.remoteArtworkBytes
            : null,
      ),
    );
    if (remoteBytes != null && remoteBytes.isNotEmpty) {
      return Image.memory(
        remoteBytes,
        width: width,
        height: height,
        fit: fit,
        gaplessPlayback: true,
        cacheWidth: cacheWidth,
        cacheHeight: cacheHeight,
        errorBuilder: (_, _, _) => placeholder ?? const SizedBox.shrink(),
      );
    }
    return OptimizedImage(
      imagePath: song.artPath,
      width: width,
      height: height,
      fit: fit,
      placeholder: placeholder,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/ui/widgets/common/song_artwork.dart';

/// The Now Playing cover: the whole picture, at full resolution.
///
/// The picture is contained, never cropped; where its shape differs from the
/// box (tall immersive art) a blurred copy fills the rest.
class PlayerCover extends StatelessWidget {
  const PlayerCover({
    super.key,
    required this.song,
    required this.cacheWidth,
    this.placeholder,
  });

  final Song song;
  final int cacheWidth;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final picture = SongArtworkImage(
      song: song,
      fit: BoxFit.contain,
      cacheWidth: cacheWidth,
      placeholder: placeholder,
    );

    return LayoutBuilder(
      builder: (context, box) {
        final tall = box.maxHeight > box.maxWidth * 1.05;
        final square = !tall && box.maxWidth <= box.maxHeight * 1.05;
        // Album art is square: in a square box it needs no backdrop (a live
        // blur, redone every frame).
        if (square) {
          return picture;
        }
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: 24,
                    sigmaY: 24,
                    tileMode: TileMode.clamp,
                  ),
                  child: SongArtworkImage(song: song, cacheWidth: 64),
                ),
              ),
              if (tall)
                // Centred square, where the player's morph art lands; its
                // top and bottom melt into the backdrop.
                Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (rect) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black,
                          Colors.black,
                          Colors.transparent,
                        ],
                        stops: [0, 0.08, 0.92, 1],
                      ).createShader(rect),
                      child: picture,
                    ),
                  ),
                )
              else
                picture,
            ],
          ),
        );
      },
    );
  }
}

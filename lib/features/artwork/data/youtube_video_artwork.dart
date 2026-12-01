import 'package:looper_player/features/artwork/domain/animated_artwork_models.dart';
import 'package:looper_player/features/library/domain/models/models.dart';

/// Offline stand-in for Looper Music's YouTube video artwork: Looper Player
/// plays local files only, so there is never a YouTube video to show.
class YoutubeArtworkVideo {
  final String videoId;
  final String userAgent;
  final bool synced;
  const YoutubeArtworkVideo({
    required this.videoId,
    required this.userAgent,
    this.synced = false,
  });
}

abstract final class YoutubeVideoArtwork {
  static YoutubeArtworkVideo? infoFor(String url) => null;
  static Future<AnimatedArtwork?> resolve(Song song) async => null;
}

/// Offline stand-in: never used, since [YoutubeVideoArtwork.infoFor] is null.
abstract final class YoutubeVideoProxy {
  static Future<String> urlFor(String url, String userAgent) async => url;
}

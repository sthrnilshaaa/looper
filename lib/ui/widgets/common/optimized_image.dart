import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:looper_player/ui/widgets/common/cover_resize_image.dart';

/// Disk cache for every network cover. The default manager keeps only 200
/// files, so a browsed library evicted most covers and showed none offline.
/// Same store key as [DefaultCacheManager], so covers cached before stay;
/// nothing else may create a DefaultCacheManager (two managers on one store).
class _ArtCacheManager extends CacheManager with ImageCacheManager {
  _ArtCacheManager()
    : super(
        Config(
          DefaultCacheManager.key,
          stalePeriod: const Duration(days: 120),
          maxNrOfCacheObjects: 4000,
        ),
      );
}

final BaseCacheManager artCacheManager = _ArtCacheManager();

/// Cache key for a cover URL. YouTube thumbnails carry a signature query
/// (`sqp`, `rs`) that changes between responses for the same picture, so a
/// fresh URL missed the cached copy; key them by path alone.
String artCacheKey(String url) {
  final q = url.indexOf('?');
  if (q < 0) return url;
  final host = Uri.tryParse(url)?.host ?? '';
  return host.endsWith('ytimg.com') ? url.substring(0, q) : url;
}

/// The cached cover file for [url]: the copy on disk straight away (even
/// past its expiry, refreshed in the background), else a download.
Future<File> artFile(String url) =>
    artCacheManager.getSingleFile(url, key: artCacheKey(url));

/// An image provider for an artwork path: a network URL (online songs keep
/// their thumbnail URL in `artPath`) or a local file.
ImageProvider artImage(String path) =>
    path.startsWith('http://') || path.startsWith('https://')
    ? CachedNetworkImageProvider(
        path,
        cacheKey: artCacheKey(path),
        cacheManager: artCacheManager,
      )
    : FileImage(File(path));

/// Whether [path] is worth trying to load: a URL, or a file that exists.
Future<bool> artAvailable(String path) async =>
    path.startsWith('http') || await File(path).exists();

class OptimizedImage extends StatelessWidget {
  final String? imagePath;
  final String? imageUrl;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final BoxFit fit;
  final int? cacheWidth;
  final int? cacheHeight;

  const OptimizedImage({
    super.key,
    this.imagePath,
    this.imageUrl,
    this.width,
    this.height,
    this.borderRadius,
    this.placeholder,
    this.fit = BoxFit.cover,
    this.cacheWidth,
    this.cacheHeight,
  });

  @override
  Widget build(BuildContext context) {
    final fallback =
        placeholder ??
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.04),
            borderRadius: borderRadius,
          ),
          child: Center(
            child: Icon(
              Icons.music_note_rounded,
              color: Colors.white.withValues(alpha: 0.3),
              size: (width != null && width!.isFinite)
                  ? (width! * 0.5).clamp(16, 48)
                  : 32,
            ),
          ),
        );

    final String? resolvedImageUrl =
        imageUrl ??
        ((imagePath != null &&
                (imagePath!.startsWith('http://') ||
                    imagePath!.startsWith('https://')))
            ? imagePath
            : null);
    final String? resolvedImagePath = (resolvedImageUrl == null)
        ? imagePath
        : null;

    Widget imageWidget;

    final double dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final double? finiteW =
        _finite(width ?? 0) ?? MediaQuery.maybeSizeOf(context)?.width;
    final int computedCacheWidth =
        cacheWidth ??
        (finiteW != null && finiteW.isFinite ? (finiteW * dpr).round() : 400);
    final int? computedCacheHeight =
        cacheHeight ??
        ((height != null && height!.isFinite) ? (height! * dpr).round() : null);

    if (resolvedImagePath != null &&
        resolvedImagePath.isNotEmpty &&
        cacheWidth == null &&
        cacheHeight == null) {
      // Decode for the box actually on screen (measured when no size was
      // given), covering it on both sides - see [CoverResizeImage].
      Widget sized(double boxWidth, double boxHeight) => Image(
        image: CoverResizeImage(
          FileImage(File(resolvedImagePath)),
          width: _bucket(boxWidth * dpr),
          height: _bucket(boxHeight * dpr),
        ),
        width: width,
        height: height,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
      // Measure only when the size wasn't given (a LayoutBuilder can't
      // answer intrinsic-size queries).
      imageWidget =
          (width != null && width!.isFinite) &&
              (height != null && height!.isFinite)
          ? sized(width!, height!)
          : LayoutBuilder(
              builder: (context, constraints) {
                double? boxWidth =
                    _finite(width ?? 0) ?? _finite(constraints.maxWidth);
                double? boxHeight =
                    _finite(height ?? 0) ?? _finite(constraints.maxHeight);
                boxWidth ??= boxHeight ?? 200;
                boxHeight ??= boxWidth;
                return sized(boxWidth, boxHeight);
              },
            );
    } else if (resolvedImagePath != null && resolvedImagePath.isNotEmpty) {
      imageWidget = Image.file(
        File(resolvedImagePath),
        width: width,
        height: height,
        fit: fit,
        gaplessPlayback: true,
        cacheWidth: computedCacheWidth,
        cacheHeight: computedCacheHeight,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    } else if (resolvedImageUrl != null && resolvedImageUrl.isNotEmpty) {
      imageWidget = CachedNetworkImage(
        imageUrl: resolvedImageUrl,
        cacheKey: artCacheKey(resolvedImageUrl),
        cacheManager: artCacheManager,
        // A cached cover shows at once; don't fade it in like a download.
        fadeInDuration: Duration.zero,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => fallback,
        errorWidget: (context, url, error) => fallback,
        // One side only: both squash a 16:9 YouTube thumbnail into the box
        // before `fit` gets to crop it. By height, a wide picture keeps
        // enough pixels to cover the box sharply.
        memCacheWidth: computedCacheHeight == null ? computedCacheWidth : null,
        memCacheHeight: computedCacheHeight,
      );
    } else {
      imageWidget = fallback;
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: SizedBox(width: width, height: height, child: imageWidget),
      );
    }

    return SizedBox(width: width, height: height, child: imageWidget);
  }

  static double? _finite(double value) =>
      value.isFinite && value > 0 ? value : null;

  /// Rounds a decode size up to a few fixed steps, so a picture whose box
  /// animates (hero flights, the player expanding) decodes a handful of
  /// times instead of once per frame, and the image cache can reuse them.
  static int _bucket(double pixels) {
    if (!pixels.isFinite || pixels <= 0) return 400;
    const steps = [96, 160, 256, 384, 512, 768, 1024, 1536, 2048];
    for (final step in steps) {
      if (pixels <= step) return step;
    }
    return pixels.ceil();
  }
}

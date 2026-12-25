import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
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
    final url = imageUrl ?? imagePath ?? '';
    final Widget cover = _CoverSwap(
      id: url.startsWith('http') ? artCacheKey(url) : url,
      builder: _cover,
    );
    final sized = SizedBox(width: width, height: height, child: cover);
    return borderRadius == null
        ? sized
        : ClipRRect(borderRadius: borderRadius!, child: sized);
  }

  /// [replacing]: another cover is still shown underneath, so nothing is
  /// drawn over it until this one is ready.
  Widget _cover(BuildContext context, bool replacing) {
    final fallback = replacing
        ? const SizedBox.shrink()
        : placeholder ??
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
        frameBuilder: _fadeInFrame,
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
        frameBuilder: _fadeInFrame,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    } else if (resolvedImageUrl != null && resolvedImageUrl.isNotEmpty) {
      imageWidget = CachedNetworkImage(
        imageUrl: resolvedImageUrl,
        cacheKey: artCacheKey(resolvedImageUrl),
        cacheManager: artCacheManager,
        // A cover in memory shows at once; one from disk or the network
        // fades in quickly, or a page of them pops in one by one.
        fadeInDuration: _coverFade,
        fadeOutDuration: _coverFade,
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

    return imageWidget;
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

const _coverFade = AppDurations.short4;

Widget _fadeInFrame(BuildContext _, Widget child, int? frame, bool sync) =>
    _FrameFade(ready: frame != null, instant: sync, child: child);

/// Fades a cover in when its first frame is decoded. One already in memory
/// shows at once, and a cover once shown stays: re-decoding it at another
/// size (hero flights) must not fade it again.
class _FrameFade extends StatefulWidget {
  const _FrameFade({
    required this.ready,
    required this.instant,
    required this.child,
  });

  final bool ready;
  final bool instant;
  final Widget child;

  @override
  State<_FrameFade> createState() => _FrameFadeState();
}

class _FrameFadeState extends State<_FrameFade> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    _shown = _shown || widget.ready;
    return AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: widget.instant ? Duration.zero : _coverFade,
      curve: AppCurves.easeOut,
      child: widget.child,
    );
  }
}

/// Keeps the previous cover underneath while the next one loads and fades in,
/// so changing a cover never shows an empty box.
class _CoverSwap extends StatefulWidget {
  const _CoverSwap({required this.id, required this.builder});

  final String id;
  final Widget Function(BuildContext context, bool replacing) builder;

  @override
  State<_CoverSwap> createState() => _CoverSwapState();
}

class _CoverSwapState extends State<_CoverSwap> {
  Widget? _current;
  Widget? _previous;
  Timer? _drop;

  @override
  void didUpdateWidget(_CoverSwap old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id) return;
    _previous = _current;
    _drop?.cancel();
    // Long enough for a decode from disk plus the fade.
    _drop = Timer(AppDurations.long4, () {
      if (mounted) setState(() => _previous = null);
    });
  }

  @override
  void dispose() {
    _drop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _current = KeyedSubtree(
      key: ValueKey(widget.id),
      child: widget.builder(context, _previous != null),
    );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        // Back to the cover it came from: one copy only.
        if (_previous != null && _previous!.key != current.key) _previous!,
        current,
      ],
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/features/artwork/data/animated_artwork_service.dart';
import 'package:looper_player/features/artwork/presentation/widgets/animated_artwork_widget.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

// Hero layout, bottom-anchored: [title, 8, meta ~20, 24, actions 48, 16].
const double collectionHeroHeight = 440;
const double _heroActionsTop = collectionHeroHeight - 16 - 48;
const double _heroTitleBottom = _heroActionsTop - 24 - 20 - 8;

/// Full-bleed artwork fading into the page, with the title, the meta line
/// and the action row on top of it. Shared by the online and library
/// album / playlist / artist pages.
class CollectionHero extends ConsumerWidget {
  const CollectionHero({
    super.key,
    required this.title,
    required this.meta,
    required this.still,
    required this.actions,
    this.isArtist = false,
    this.albumArtist,
    this.album,
    this.heroTag,
  });

  final String title;
  final String meta;

  /// Tag of the cover that opened this page: the artwork flies from it.
  final String? heroTag;

  /// Artwork shown when there is no motion art (or banner still).
  final Widget still;

  /// The 48-px action row.
  final Widget actions;

  /// Artist pages use the artist's wide banner.
  final bool isArtist;

  /// Album pages look up square motion art by these.
  final String? albumArtist;
  final String? album;

  Widget _flying(Widget art) {
    final String? tag = heroTag;
    if (tag == null) return art;
    return Hero(
      tag: tag,
      // Flies the grid's thumbnail both ways - already decoded, so nothing
      // loads mid-flight - and squares its corners off as it lands.
      flightShuttleBuilder: (context, animation, direction, from, to) {
        final Hero cover =
            (direction == HeroFlightDirection.push ? from : to).widget as Hero;
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) => ClipRRect(
            borderRadius: BorderRadius.circular(16 * (1 - animation.value)),
            child: child,
          ),
          child: cover.child,
        );
      },
      child: art,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surface = Theme.of(context).colorScheme.surface;
    String? mediaSrc;
    Widget image = still;
    if (isArtist) {
      final banner = ref
          .watch(animatedArtworkForArtistProvider(title))
          .asData
          ?.value;
      mediaSrc = banner?.bestWideMedia;
      final bannerStill = banner?.stillUrl;
      if (bannerStill != null) {
        image = OptimizedImage(
          imageUrl: bannerStill,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        );
      }
    } else if (album != null) {
      mediaSrc = ref
          .watch(
            animatedArtworkForCollectionProvider((
              artist: albumArtist,
              album: album,
            )),
          )
          .asData
          ?.value
          ?.bestSquareMedia;
    }

    return SizedBox(
      height: collectionHeroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _flying(
            mediaSrc != null
                ? AnimatedArtworkWidget(
                    mediaSource: mediaSrc,
                    staticFallback: image,
                    fit: BoxFit.cover,
                  )
                : image,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              // Artists: the photo fades out evenly from the top, as in the
              // design's mask; it is gone just above the action row.
              gradient: isArtist
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [surface.withValues(alpha: 0), surface],
                      stops: const [0.0, 0.92],
                    )
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        Colors.transparent,
                        surface.withValues(alpha: 0.85),
                        surface,
                      ],
                      stops: const [0.0, 0.3, 0.8, 1.0],
                    ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: Column(
              crossAxisAlignment: isArtist
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: isArtist ? 0 : AppSpacing.s4),
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: isArtist ? TextAlign.center : TextAlign.start,
                    style: isArtist
                        ? artistLogoStyle(title)
                        : AppFonts.jostStyle(
                            fontSize: 36,
                            height: 1.1,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: const [
                              Shadow(color: Colors.black38, blurRadius: 12),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                if (meta.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(
                      left: isArtist ? 0 : AppSpacing.s4,
                    ),
                    child: Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: isArtist ? TextAlign.center : TextAlign.start,
                      style: AppFonts.jostStyle(
                        fontSize: 14,
                        color: isArtist
                            ? const Color(0xFFD1D1D1)
                            : Colors.white.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.s24),
                SizedBox(
                  height: 48,
                  child: isArtist ? _LightHeroButtons(child: actions) : actions,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Display faces an artist name can wear as its "logo". shortcut: real logo
// fonts are unknown, so each artist gets a stable pick from this list (plus
// a few hand-matched names); add names to _artistLogoFonts to pin more.
const _logoFonts = [
  'Instrument Serif',
  'Bebas Neue',
  'Abril Fatface',
  'Righteous',
  'Bungee',
  'Pacifico',
  'Anton',
  'Lobster',
  'Permanent Marker',
  'Cinzel',
  'Archivo Black',
  'DM Serif Display',
  'Yeseva One',
  'Bodoni Moda',
  'Unbounded',
  'Shrikhand',
  'Black Ops One',
  'Alfa Slab One',
  'Gloock',
  'Caveat Brush',
];

const _artistLogoFonts = {
  'miley cyrus': 'Instrument Serif',
  'the weeknd': 'Cinzel',
  'taylor swift': 'Bodoni Moda',
  'drake': 'Anton',
  'the beatles': 'Bungee',
  'billie eilish': 'Permanent Marker',
  'metallica': 'Black Ops One',
  'ariana grande': 'Abril Fatface',
};

/// The artist's big hero name: a logo-like face picked per artist, the
/// same one every time.
TextStyle artistLogoStyle(String artist) {
  final key = artist.trim().toLowerCase();
  final font =
      _artistLogoFonts[key] ??
      _logoFonts[key.codeUnits.fold<int>(
            0,
            (h, c) => (h * 31 + c) & 0x7fffffff,
          ) %
          _logoFonts.length];
  return GoogleFonts.getFont(
    font,
    fontSize: 56,
    height: 1.05,
    color: Colors.white,
    shadows: const [Shadow(color: Colors.black38, blurRadius: 12)],
  );
}

/// Floats over a [CollectionHero]: only the back button (and [action]) at
/// first; a background, a small cover and the title fade in once the big
/// title scrolls under it, and [trailing] (Follow) slides in once the hero's
/// action row has.
class CollectionHeroBar extends StatelessWidget {
  const CollectionHeroBar({
    super.key,
    required this.controller,
    required this.title,
    required this.meta,
    required this.cover,
    required this.onBack,
    this.trailing,
    this.action,
  });

  final ScrollController controller;
  final String title;
  final String meta;

  /// 42-px cover beside the small title.
  final Widget cover;
  final VoidCallback onBack;
  final Widget? trailing;

  /// Always-visible button at the right end.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final barHeight = top + 8 + 48 + 8;
    double ramp(double offset, double start, double length) =>
        ((offset - start) / length).clamp(0.0, 1.0);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final offset = controller.hasClients ? controller.offset : 0.0;
        final titleStart = _heroTitleBottom - barHeight - 20;
        final background = ramp(offset, titleStart - 80, 80);
        final reveal = AppCurves.standard.transform(
          ramp(offset, titleStart, 40),
        );
        final follow = AppCurves.standard.transform(
          ramp(offset, _heroActionsTop + 48 - barHeight - 24, 32),
        );
        return HeaderBackdrop(
          progress: background,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.s20,
              top + AppSpacing.s8,
              AppSpacing.s20,
              AppSpacing.s8,
            ),
            child: SizedBox(
              height: 48,
              child: Row(
                children: [
                  HeroRoundButton(
                    icon: LucideIcons.arrowLeft,
                    size: 40,
                    onTap: onBack,
                    fill: Color.lerp(
                      AppColors.black20,
                      _buttonFill,
                      background,
                    )!,
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Expanded(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: reveal,
                        child: Transform.translate(
                          offset: Offset(0, 10 * (1 - reveal)),
                          child: Row(
                            children: [
                              cover,
                              const SizedBox(width: AppSpacing.s16),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppFonts.jostStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (meta.isNotEmpty)
                                      Text(
                                        meta,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppFonts.jostStyle(
                                          fontSize: 13,
                                          color: Colors.white.withValues(
                                            alpha: 0.65,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (trailing != null)
                    // Grows from zero width so the title keeps the room until
                    // Follow actually arrives.
                    ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: follow,
                        child: IgnorePointer(
                          ignoring: follow < 1,
                          child: Opacity(
                            opacity: follow,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                left: AppSpacing.s8,
                              ),
                              child: trailing,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (action != null) ...[
                    const SizedBox(width: AppSpacing.s8),
                    action!,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The fill behind a scrolled page header, faded in by [progress]: frosted
/// glass whenever sheets blur (Dynamic Theming's blur toggle, or "Always
/// blur" when Dynamic Theming is off), otherwise a black fade.
class HeaderBackdrop extends ConsumerWidget {
  const HeaderBackdrop({
    super.key,
    required this.progress,
    required this.child,
  });

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (progress <= 0) return child;
    final blur = ref.watch(settingsProvider.select((s) => s.pageHeaderBlur));
    final blurSigma = ref.watch(
      settingsProvider.select((s) => s.headerBlurSigma),
    );
    final p = progress;
    // Faded through color and blur strength, not an Opacity: a
    // BackdropFilter under an Opacity costs an extra offscreen pass.
    final Widget fill = blur
        ? ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: blurSigma * p,
                sigmaY: blurSigma * p,
              ),
              child: ColoredBox(
                color: Theme.of(
                  context,
                ).colorScheme.surface.withValues(alpha: 0.55 * p),
              ),
            ),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.95 * p),
                  Colors.black.withValues(alpha: 0.8 * p),
                  Colors.black.withValues(alpha: 0),
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The black fade runs a little past the bar so it has no hard edge.
        Positioned(
          left: 0,
          top: 0,
          right: 0,
          bottom: blur ? 0 : -28,
          child: fill,
        ),
        child,
      ],
    );
  }
}

const _buttonFill = AppColors.white9;

// Artist hero buttons in the design: light grey with near-black content.
const _lightFill = AppColors.greyE9;
const _lightFillOn = Color(0xFFBDBDBD);
const _lightContent = AppColors.grey1D;

/// Turns the [HeroRoundButton]s and [HeroPillButton]s below it light.
class _LightHeroButtons extends InheritedWidget {
  const _LightHeroButtons({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LightHeroButtons>() != null;

  @override
  bool updateShouldNotify(_LightHeroButtons oldWidget) => false;
}

class HeroRoundButton extends StatelessWidget {
  const HeroRoundButton({
    super.key,
    required this.icon,
    required this.size,
    required this.onTap,
    this.fill = _buttonFill,
    this.semanticLabel,
  });
  final IconData icon;
  final double size;
  final VoidCallback onTap;
  final Color fill;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final light = _LightHeroButtons.of(context);
    return Material(
      // A custom fill marks a toggled button (shuffle on).
      color: light ? (fill == _buttonFill ? _lightFill : _lightFillOn) : fill,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Icon(
            icon,
            color: light ? _lightContent : Colors.white,
            size: size * 0.45,
            semanticLabel: semanticLabel,
          ),
        ),
      ),
    );
  }
}

class HeroPillButton extends StatelessWidget {
  const HeroPillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.height = 48,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final light = _LightHeroButtons.of(context);
    final content = light ? _lightContent : Colors.white;
    return Material(
      color: light ? _lightFill : _buttonFill,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // Follow <-> Following: the pill eases to its new width while the
        // icon and label swap in.
        child: AnimatedSize(
          duration: _swap,
          curve: AppCurves.standard,
          child: Container(
            height: height,
            padding: EdgeInsets.symmetric(horizontal: height / AppSpacing.s2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: _swap,
                  transitionBuilder: (child, a) => ScaleTransition(
                    scale: a,
                    child: FadeTransition(opacity: a, child: child),
                  ),
                  child: Icon(
                    icon,
                    key: ValueKey(icon),
                    color: content,
                    size: height * 0.5,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: _swap,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.centerLeft,
                      children: [...previous, ?current],
                    ),
                    child: Text(
                      label,
                      key: ValueKey(label),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.jostStyle(
                        fontSize: height * 0.36,
                        fontWeight: FontWeight.w500,
                        color: content,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _swap = Duration(milliseconds: 260);
}

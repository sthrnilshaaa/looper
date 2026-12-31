import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:looper_player/core/theme/app_tokens.dart';

/// The blur behind a top bar and the status bar, as on Home. [t] (0-1) is how
/// far the page has scrolled under it.
class TopBarBlur extends StatelessWidget {
  const TopBarBlur({
    super.key,
    required this.blur,
    required this.t,
    required this.sigma,
  });

  /// False (status bar blur off): a deeper black fade instead.
  final bool blur;
  final double t;
  final double sigma;

  // The Frosted Music Bar's frost (PremiumMusicBarState.frostBarColor):
  // an even, light tint over the single BackdropFilter pass.
  static const _frostTint = AppColors.white5;

  @override
  Widget build(BuildContext context) {
    // Quantized so scrolling doesn't resize the blur kernel on every pixel;
    // the gradient scrim handles the smooth visual fade.
    final step = sigma * ((t * 4).ceil() / 4);
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (blur && t > 0)
            ClipRect(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: step, sigmaY: step),
                child: const SizedBox.expand(),
              ),
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              // At rest, the soft shade that keeps the buttons readable;
              // scrolled, a light white frost over the blur.
              gradient: blur
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, 0.7, 1],
                      colors: [
                        Color.lerp(AppColors.black35, _frostTint, t)!,
                        Color.lerp(const Color(0x1A000000), _frostTint, t)!,
                        AppColors.whiteClear,
                      ],
                    )
                  // No blur to hide the page behind the buttons: near-solid
                  // black at the status bar, holding dark past the buttons
                  // before it fades.
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, 0.6, 1],
                      colors: [
                        Color.lerp(
                          AppColors.black35,
                          const Color(0xF2000000),
                          t,
                        )!,
                        Color.lerp(
                          const Color(0x26000000),
                          const Color(0xB3000000),
                          t,
                        )!,
                        const Color(0x00000000),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

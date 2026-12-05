import 'package:flutter/material.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'lyrics_scale.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// A− / 100% / A+ pill for the lyrics text size, shown in the lyrics menu.
class LyricsSizeControl extends StatelessWidget {
  /// The user's lyrics scale (1.0 = 100%), before the automatic scale.
  final double scale;
  final VoidCallback onSmaller;
  final VoidCallback onLarger;
  final VoidCallback onReset;

  const LyricsSizeControl({
    super.key,
    required this.scale,
    required this.onSmaller,
    required this.onLarger,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canShrink = scale > LyricsScale.min + 0.001;
    final canGrow = scale < LyricsScale.max - 0.001;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.x5l),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SizeButton(
            key: const ValueKey('lyrics-size-smaller'),
            label: 'A−',
            fontSize: 12,
            tooltip: l10n.lyricsSizeSmaller,
            onTap: canShrink ? onSmaller : null,
          ),
          Tooltip(
            message: l10n.reset,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              onTap: onReset,
              child: Container(
                width: 52,
                height: 32,
                alignment: Alignment.center,
                child: Text(
                  '${(scale * 100).round()}%',
                  style: AppFonts.jostStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          _SizeButton(
            key: const ValueKey('lyrics-size-larger'),
            label: 'A+',
            fontSize: 15,
            tooltip: l10n.lyricsSizeLarger,
            onTap: canGrow ? onLarger : null,
          ),
        ],
      ),
    );
  }
}

class _SizeButton extends StatelessWidget {
  final String label;
  final double fontSize;
  final String tooltip;
  final VoidCallback? onTap;

  const _SizeButton({
    super.key,
    required this.label,
    required this.fontSize,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        onTap: onTap,
        child: Container(
          width: 36,
          height: 32,
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppFonts.jostStyle(
              color: onTap == null ? Colors.white24 : Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

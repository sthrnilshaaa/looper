import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/android/player/expanded/m3_art_shape.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../settings_widgets.dart';
import '../../style_sheet_controls.dart';

/// Shape, size and animation of one M3 style's cover.
List<Widget> m3ArtTiles(String style) => [
  M3ArtShapeTile(style: style),
  M3ArtSizeTile(style: style),
  M3ArtMotionTile(style: style),
];

const _cardPadding = EdgeInsets.all(AppSpacing.s20);

class M3ArtShapeTile extends ConsumerWidget implements SettingsStandaloneCard {
  const M3ArtShapeTile({super.key, required this.style});

  final String style;

  static String _name(AppLocalizations l10n, M3ArtShape s) => switch (s) {
    M3ArtShape.auto => l10n.m3ShapeAuto,
    M3ArtShape.edge => l10n.m3ShapeEdge,
    M3ArtShape.squircle => l10n.m3ShapeSquircle,
    M3ArtShape.scallop => l10n.m3ShapeScallop,
    M3ArtShape.clover => l10n.m3ShapeClover,
    M3ArtShape.burst => l10n.m3ShapeBurst,
    M3ArtShape.arch => l10n.m3ShapeArch,
    M3ArtShape.cookie => l10n.m3ShapeCookie,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final options = ref.watch(m3ArtProvider.select((m) => m[style]!));
    final accent = Theme.of(context).colorScheme.primary;
    return SettingsCardBox(
      padding: _cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.m3ArtShape, style: kSettingsRowTitle),
          const SizedBox(height: AppSpacing.s14),
          LayoutBuilder(
            builder: (context, box) => Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final shape in M3ArtShape.values)
                  if (shape != M3ArtShape.edge || style == 'm3scallop')
                    _cell(
                      ref,
                      options,
                      shape,
                      _name(l10n, shape),
                      ((box.maxWidth - 3 * AppSpacing.s8) / 4).floorToDouble(),
                      accent,
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(
    WidgetRef ref,
    M3ArtOptions options,
    M3ArtShape shape,
    String name,
    double width,
    Color accent,
  ) {
    final selected = options.shape == shape;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (selected) return;
          AppHaptics.selection();
          ref
              .read(m3ArtProvider.notifier)
              .update(style, (o) => o.copyWith(shape: shape));
        },
        child: Container(
          width: width,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s10,
          ),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: selected ? accent : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              SizedBox.square(
                dimension: 38,
                child: shape == M3ArtShape.auto
                    ? Icon(LucideIcons.shuffle, color: accent, size: 26)
                    : ClipPath(
                        clipper: m3ShapeClipper(shape),
                        child: ColoredBox(color: accent),
                      ),
              ),
              const SizedBox(height: AppSpacing.s6),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.settingsStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class M3ArtSizeTile extends ConsumerWidget implements SettingsStandaloneCard {
  const M3ArtSizeTile({super.key, required this.style});

  final String style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options = ref.watch(m3ArtProvider.select((m) => m[style]!));
    void set(double v, {required bool save}) => ref
        .read(m3ArtProvider.notifier)
        .update(style, (o) => o.copyWith(size: v / 100), save: save);
    return SettingsSliderTile(
      icon: LucideIcons.scaling,
      title: context.l10n.playerArtShapeSize,
      subtitle: '',
      value: options.size * 100,
      min: M3ArtOptions.minSize * 100,
      max: M3ArtOptions.maxSize * 100,
      divisions: 28,
      suffix: '%',
      defaultValue: M3ArtOptions.defaultsFor(style).size * 100,
      onChanged: (v) => set(v, save: false),
      onChangeEnd: (v) => set(v, save: true),
    );
  }
}

class M3ArtMotionTile extends ConsumerWidget implements SettingsStandaloneCard {
  const M3ArtMotionTile({super.key, required this.style});

  final String style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final options = ref.watch(m3ArtProvider.select((m) => m[style]!));
    void update(M3ArtOptions Function(M3ArtOptions) change) =>
        ref.read(m3ArtProvider.notifier).update(style, change);
    final edge = options.shape == M3ArtShape.edge;
    return SettingsCardBox(
      padding: _cardPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.m3ArtMotion, style: kSettingsRowTitle),
          const SizedBox(height: AppSpacing.s14),
          StyleSegmentedChoice<M3ArtMotion>(
            values: [
              for (final m in M3ArtMotion.values)
                if (!edge || m == M3ArtMotion.off || m == M3ArtMotion.pulse) m,
            ],
            selected: options.motion,
            label: (m) => switch (m) {
              M3ArtMotion.off => l10n.off,
              M3ArtMotion.spin => l10n.m3MotionSpin,
              M3ArtMotion.pulse => l10n.m3MotionPulse,
              M3ArtMotion.morph => l10n.m3MotionMorph,
            },
            accent: Colors.white,
            onSelected: (m) => update((o) => o.copyWith(motion: m)),
          ),
          if (options.motion == M3ArtMotion.spin ||
              options.motion == M3ArtMotion.morph) ...[
            const SizedBox(height: AppSpacing.s10),
            StyleSegmentedChoice<double>(
              values: const [0.5, 1, 2],
              selected: options.speed,
              label: (v) => v < 1
                  ? l10n.m3SpeedSlow
                  : v > 1
                  ? l10n.m3SpeedFast
                  : l10n.m3SpeedNormal,
              accent: Colors.white,
              onSelected: (v) => update((o) => o.copyWith(speed: v)),
            ),
          ],
        ],
      ),
    );
  }
}

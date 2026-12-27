import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/ui/widgets/common/info_circle_button.dart';
import 'dart:math' as math;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:looper_player/features/library/data/services/saf_folder_service.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/theme/app_assets.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

class ColorCircle extends StatelessWidget {
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const ColorCircle({
    super.key,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        AppHaptics.light();
        onTap();
      },
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: isSelected
              ? Border.all(color: Colors.white, width: 2)
              : Border.all(color: Colors.white24, width: 1),
        ),
      ),
    );
  }
}

class MaintainerTile extends StatelessWidget {
  final String name;
  final String role;
  final String avatar;
  final String github;
  final String telegram;

  const MaintainerTile({
    super.key,
    required this.name,
    required this.role,
    required this.avatar,
    required this.github,
    required this.telegram,
  });

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {}
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s6,
      ),
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: Colors.white10,
        backgroundImage: AssetImage(avatar),
      ),
      title: Text(
        name,
        style: AppFonts.settingsStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      subtitle: Text(
        role,
        style: AppFonts.settingsStyle(color: Colors.white54, fontSize: 12),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: SvgPicture.asset(
              AppAssets.github,
              width: 18,
              height: 18,
              colorFilter: const ColorFilter.mode(
                Colors.white54,
                BlendMode.srcIn,
              ),
            ),
            onPressed: () => _launchUrl(github),
          ),
          IconButton(
            icon: const Icon(LucideIcons.send, size: 18, color: Colors.white54),
            onPressed: () => _launchUrl(telegram),
          ),
        ],
      ),
    );
  }
}

class LibraryFoldersList extends ConsumerWidget {
  const LibraryFoldersList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folders = ref.watch(settingsProvider).libraryFolders;

    if (folders.isEmpty) {
      return ListTile(
        title: Text(context.l10n.noIndexedFoldersYet, style: kSettingsRowTitle),
        subtitle: Text(
          context.l10n.noIndexedFoldersYetDesc,
          style: kSettingsRowSubtitle,
        ),
      );
    }

    return Column(
      children: folders
          .map(
            (path) => ListTile(
              title: Text(path.split('/').last, style: kSettingsRowTitle),
              subtitle: Text(
                path,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: kSettingsRowSubtitle,
              ),
              trailing: IconButton(
                icon: const Icon(LucideIcons.x, size: 18, color: Colors.white),
                onPressed: () async {
                  if (Platform.isAndroid) {
                    SafFolderService.releaseFolder(path);
                  }
                  final newFolders = List<String>.from(folders)..remove(path);
                  await ref
                      .read(settingsProvider.notifier)
                      .updateLibraryFolders(newFolders);
                  // Also records it as excluded, not just dropped from this
                  // list - otherwise MediaStore's device-wide index (merged
                  // into every scan regardless of which folder was
                  // requested) would just rediscover these same songs and
                  // re-add the folder on the very next refresh. This also
                  // deletes the folder's already-indexed songs immediately,
                  // instead of waiting for a scan to notice they're gone.
                  await ref.read(excludedFoldersProvider.notifier).add(path);
                },
              ),
            ),
          )
          .toList(),
    );
  }
}

/// Slider card (Figma "Now Playing setting"): title with a reset button,
/// a thumbless 5 px track, and Low · value · Max under it.
class SettingsSliderTile extends StatelessWidget
    implements SettingsStandaloneCard {
  final IconData icon;
  final String title;
  final String subtitle;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String suffix;
  final ValueChanged<double> onChanged;

  /// Called once when the drag ends (for settings too costly to apply on
  /// every step).
  final ValueChanged<double>? onChangeEnd;

  /// Extra content (e.g. a live preview) shown under the track.
  final Widget? expandedChild;

  /// Shows the reset button while the value differs from it.
  final double? defaultValue;

  /// A switch in the title row instead of reset ("Enable blur", Figma
  /// 673); the track shows only while it is on.
  final bool? toggleValue;
  final ValueChanged<bool>? onToggle;

  const SettingsSliderTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    this.divisions = 100,
    required this.suffix,
    required this.onChanged,
    this.onChangeEnd,
    this.expandedChild,
    this.defaultValue,
    this.toggleValue,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final showTrack = toggleValue ?? true;
    final v = value.clamp(min, max).toDouble();
    final dflt = defaultValue?.clamp(min, max).toDouble();
    final canReset = dflt != null && (v - dflt).abs() > 0.001;
    final valueText = '${v.round()}$suffix';
    return SettingsCardBox(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s20,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // As tall as the title's text needs, at least the reset button or
          // the switch beside it.
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: toggleValue == null ? 24 : 28,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kSettingsRowTitle,
                  ),
                ),
                if (toggleValue != null)
                  SettingsSwitch(value: toggleValue!, onChanged: onToggle)
                else if (canReset)
                  Semantics(
                    button: true,
                    label: l10n.reset,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        AppHaptics.selection();
                        onChanged(dflt);
                        onChangeEnd?.call(dflt);
                      },
                      child: const Icon(
                        LucideIcons.rotateCcw,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (subtitle.isNotEmpty && SettingsDescriptions.shownOf(context)) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(subtitle, style: kSettingsRowSubtitle),
          ],
          if (showTrack) ...[
            const SizedBox(height: AppSpacing.s17),
            SettingsSlider(
              value: v,
              min: min,
              max: max,
              divisions: divisions,
              valueText: valueText,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ],
          ?expandedChild,
        ],
      ),
    );
  }
}

/// The design's track (5 px, no thumb) with Low · value · Max under it,
/// the value sitting under the end of the fill.
class SettingsSlider extends StatelessWidget {
  const SettingsSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.valueText,
    required this.onChanged,
    this.divisions,
    this.onChangeEnd,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String valueText;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final v = value.clamp(min, max).toDouble();
    final t = max > min ? (v - min) / (max - min) : 0.0;
    final label = AppFonts.settingsStyle(
      color: Colors.white.withValues(alpha: 0.2),
      fontSize: 16,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 29,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 5,
              activeTrackColor: Colors.white,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.05),
              thumbShape: SliderComponentShape.noThumb,
              overlayShape: SliderComponentShape.noOverlay,
              trackShape: const RoundedRectSliderTrackShape(),
              activeTickMarkColor: Colors.transparent,
              inactiveTickMarkColor: Colors.transparent,
              padding: EdgeInsets.zero,
            ),
            child: Slider(
              value: v,
              min: min,
              max: max,
              divisions: divisions,
              label: valueText,
              onChanged: onChanged,
              onChangeEnd: onChangeEnd,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s4),
        _SliderCaptions(
          fraction: t,
          low: Text(l10n.sliderLow, style: label),
          value: Text(valueText, style: label.copyWith(color: Colors.white)),
          max: Text(l10n.sliderMax, style: label),
        ),
      ],
    );
  }
}

/// Low · value · Max under a slider's track: [low] and [max] at its two ends
/// and [value] under the end of the fill.
///
/// The row lays the three captions out itself, so nothing measures their
/// text a second time: they keep their places at any text size and under
/// the system's text settings, and the row is as tall as its tallest caption.
class _SliderCaptions extends MultiChildRenderObjectWidget {
  _SliderCaptions({
    required this.fraction,
    required Widget low,
    required Widget value,
    required Widget max,
  }) : super(children: [low, value, max]);

  /// How far along the track the fill ends, from 0 (its low end) to 1.
  final double fraction;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliderCaptions(
        fraction: fraction,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliderCaptions renderObject,
  ) {
    renderObject
      ..fraction = fraction
      ..textDirection = Directionality.of(context);
  }
}

class _SliderCaptionParentData extends ContainerBoxParentData<RenderBox> {
  /// Whether the row leaves this caption out because the value covers it.
  bool hidden = false;
}

class _RenderSliderCaptions extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _SliderCaptionParentData> {
  _RenderSliderCaptions({
    required double fraction,
    required TextDirection textDirection,
  }) : _fraction = fraction,
       _textDirection = textDirection;

  double _fraction;
  double get fraction => _fraction;
  set fraction(double value) {
    if (value == _fraction) return;
    _fraction = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SliderCaptionParentData) {
      child.parentData = _SliderCaptionParentData();
    }
  }

  // The captions in the order the widget lists them: Low, value, Max.
  RenderBox get _low => firstChild!;
  RenderBox get _value => childAfter(firstChild!)!;
  RenderBox get _max => childAfter(childAfter(firstChild!)!)!;

  // The row's size once [sizeOf] has given each caption its size: as wide
  // as it may be, and no shorter than the design's row or its tallest caption.
  Size _rowSize(
    BoxConstraints constraints,
    Size Function(RenderBox caption) sizeOf,
  ) {
    var contentWidth = 0.0;
    var tallest = AppSpacing.s21;
    RenderBox? child = firstChild;
    while (child != null) {
      final captionSize = sizeOf(child);
      contentWidth = math.max(contentWidth, captionSize.width);
      tallest = math.max(tallest, captionSize.height);
      child = childAfter(child);
    }
    return constraints.constrain(
      Size(
        constraints.hasBoundedWidth ? constraints.maxWidth : contentWidth,
        tallest,
      ),
    );
  }

  @override
  void performLayout() {
    final constraints = this.constraints;
    // A caption may take the row's width, so a value too wide for the row
    // wraps instead of running past its end.
    final captionConstraints = BoxConstraints(maxWidth: constraints.maxWidth);
    size = _rowSize(constraints, (caption) {
      caption.layout(captionConstraints, parentUsesSize: true);
      return caption.size;
    });

    final low = _low;
    final value = _value;
    final max = _max;
    final w = size.width;
    // How far the value's near edge sits from the track's low end: the
    // start edge, so the caption follows the track when the layout direction
    // mirrors it.
    final fromLow = (fraction * w - value.size.width / 2).clamp(
      0.0,
      (w - value.size.width).clamp(0.0, w),
    );
    // Low and Max step aside when the value reaches them.
    _place(low, 0, hidden: fromLow < low.size.width + AppSpacing.s8);
    _place(value, fromLow, hidden: false);
    _place(
      max,
      w - max.size.width,
      hidden: fromLow + value.size.width > w - max.size.width - AppSpacing.s8,
    );
  }

  // Puts [child]'s start edge [fromStart] from the row's own start edge and
  // centres it on the row's line. A hidden caption keeps its place but is
  // neither painted nor read out.
  void _place(RenderBox child, double fromStart, {required bool hidden}) {
    final data = child.parentData as _SliderCaptionParentData;
    data.offset = Offset(
      textDirection == TextDirection.ltr
          ? fromStart
          : size.width - fromStart - child.size.width,
      (size.height - child.size.height) / 2,
    );
    data.hidden = hidden;
  }

  // The largest [extent] of the captions, or [least] if that is larger.
  double _largest(double least, double Function(RenderBox caption) extent) {
    var largest = least;
    RenderBox? child = firstChild;
    while (child != null) {
      largest = math.max(largest, extent(child));
      child = childAfter(child);
    }
    return largest;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _largest(0, (caption) => caption.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _largest(0, (caption) => caption.getMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) => _largest(
    AppSpacing.s21,
    (caption) => caption.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _largest(
    AppSpacing.s21,
    (caption) => caption.getMaxIntrinsicHeight(width),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final captionConstraints = BoxConstraints(maxWidth: constraints.maxWidth);
    return _rowSize(
      constraints,
      (caption) => caption.getDryLayout(captionConstraints),
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final value = _value;
    final valueBaseline = value.getDistanceToActualBaseline(baseline);
    if (valueBaseline == null) return null;
    return valueBaseline +
        (value.parentData as _SliderCaptionParentData).offset.dy;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final captionConstraints = BoxConstraints(maxWidth: constraints.maxWidth);
    final valueBaseline = _value.getDryBaseline(captionConstraints, baseline);
    if (valueBaseline == null) return null;
    final valueHeight = _value.getDryLayout(captionConstraints).height;
    return valueBaseline +
        (computeDryLayout(constraints).height - valueHeight) / 2;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    RenderBox? child = firstChild;
    while (child != null) {
      final data = child.parentData as _SliderCaptionParentData;
      if (!data.hidden) {
        context.paintChild(child, offset + data.offset);
      }
      child = childAfter(child);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    RenderBox? child = lastChild;
    while (child != null) {
      final data = child.parentData as _SliderCaptionParentData;
      if (!data.hidden &&
          result.addWithPaintOffset(
            offset: data.offset,
            position: position,
            hitTest: (result, transformed) =>
                child!.hitTest(result, position: transformed),
          )) {
        return true;
      }
      child = childBefore(child);
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    RenderBox? child = firstChild;
    while (child != null) {
      if (!(child.parentData as _SliderCaptionParentData).hidden) {
        visitor(child);
      }
      child = childAfter(child);
    }
  }
}

/// The design's card: #181819, radius 15. A [Material] so ripples paint.
class SettingsCardBox extends StatelessWidget {
  const SettingsCardBox({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Material(
    // Inside a sub-option panel the panel is the card: no box in a box.
    color: SettingsNested.of(context)
        ? Colors.transparent
        : settingsSubCardColor(context),
    borderRadius: BorderRadius.circular(UiUtils.cardCorner(AppRadius.xl)),
    clipBehavior: Clip.antiAlias,
    child: padding == null ? child : Padding(padding: padding!, child: child),
  );
}

/// Current-value pill on a card's title row: "Bare", "Vista", "Blur".
class SettingsValuePill extends StatelessWidget {
  const SettingsValuePill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    // 33 px at the default text size: a 23 px line with 5 px above and below
    // it. Taller when larger text makes the line taller.
    constraints: const BoxConstraints(minWidth: 74, minHeight: 33),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s18,
      vertical: AppSpacing.s5,
    ),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(16.5),
    ),
    // No taller or wider than the label: a parent that offers a height must
    // not stretch the pill to it.
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        label,
        maxLines: 1,
        style: AppFonts.settingsStyle(color: AppColors.grey80, fontSize: 16),
      ),
    ),
  );
}

/// Picker card (Figma 673 / Now Playing): title + value pill, a hairline,
/// then [child] (a sideways strip of skeletons). [bottomPadding] 0 lets
/// tall thumbnails run off the card's bottom edge as in the design.
class SettingsPickerCard extends StatelessWidget {
  const SettingsPickerCard({
    super.key,
    required this.title,
    required this.value,
    required this.child,
    this.onTitleTap,
    this.divider = true,
    this.bottomPadding = 23,
  });

  final String title;
  final String value;
  final Widget child;
  final VoidCallback? onTitleTap;
  final bool divider;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    Widget header = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        AppSpacing.s17,
        AppSpacing.s18,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: kSettingsRowTitle,
            ),
          ),
          const SizedBox(width: AppSpacing.s12),
          SettingsValuePill(label: value),
        ],
      ),
    );
    if (onTitleTap != null) {
      header = InkWell(onTap: onTitleTap, child: header);
    }
    return SettingsCardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          if (divider) ...[
            const SizedBox(height: AppSpacing.s16),
            const Divider(
              height: 1,
              indent: 20,
              endIndent: 20,
              color: kSettingsSubDivider,
            ),
            const SizedBox(height: AppSpacing.s19),
          ] else
            const SizedBox(height: AppSpacing.s17),
          child,
          SizedBox(height: bottomPadding),
        ],
      ),
    );
  }
}

/// The design's switch: 46 × 28, white knob of 18 on a half-white track.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({super.key, required this.value, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reducedOf(context);
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      enabled: enabled,
      child: GestureDetector(
        onTap: enabled
            ? () {
                AppHaptics.selection();
                onChanged!(!value);
              }
            : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: AnimatedContainer(
            duration: Duration(milliseconds: reduced ? 0 : 180),
            curve: AppCurves.standard,
            width: 46,
            height: 28,
            padding: const EdgeInsets.all(AppSpacing.s5),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: value ? 0.5 : 0.1),
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: value ? 1 : 0.5),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// [SwitchListTile] in the design's look: no leading icon, [SettingsSwitch]
/// on the right, the whole row toggles. Takes SwitchListTile's arguments so
/// tiles swap over by name; [secondary] and the colours are ignored.
class SettingsSwitchTile extends StatelessWidget {
  const SettingsSwitchTile({
    super.key,
    this.secondary,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.contentPadding,
    this.activeThumbColor,
    this.activeTrackColor,
  });

  final Widget? secondary;
  final Widget title;
  final Widget? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final EdgeInsetsGeometry? contentPadding;
  final Color? activeThumbColor;
  final Color? activeTrackColor;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: contentPadding,
    title: title,
    subtitle: subtitle,
    enabled: onChanged != null,
    trailing: SettingsSwitch(value: value, onChanged: onChanged),
    onTap: onChanged == null
        ? null
        : () {
            AppHaptics.selection();
            onChanged!(!value);
          },
  );
}

/// Row title / description in the design (DM Sans 16 white, 13 grey).
final kSettingsRowTitle = AppFonts.settingsStyle(
  color: Colors.white,
  fontSize: 16,
  fontWeight: FontWeight.w500,
);
final kSettingsRowSubtitle = AppFonts.settingsStyle(
  color: Colors.white.withValues(alpha: 0.4),
  fontSize: 13,
);

class SettingsSearchItem {
  final String title;
  final String subtitle;
  final String category;
  final Widget widget;

  SettingsSearchItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.widget,
  });
}

/// Card fill for the settings screens (Figma devvlooper). Neutral on
/// purpose: settings chrome never takes the accent colour.
const kSettingsCard = AppColors.grey10;
const kSettingsDivider = AppColors.white6;

/// Sub-screen cards and their hairlines (Figma 673 / Now Playing setting).
const kSettingsSubCard = AppColors.sheetCard;
const kSettingsSubDivider = Color(0x05FFFFFF);

/// Card fill lifted off `#11110E` when Pure Black is off, keeping the same
/// contrast that [kSettingsCard] has on `#000000`.
Color settingsCardColor(BuildContext context) =>
    Theme.of(context).colorScheme.surface == Colors.black
    ? kSettingsCard
    : const Color(0xFF1B1B18);

/// Sub-screen card fill lifted off `#11110E` when Pure Black is off.
Color settingsSubCardColor(BuildContext context) =>
    Theme.of(context).colorScheme.surface == Colors.black
    ? kSettingsSubCard
    : const Color(0xFF232320);

/// The line between groups of cards on a sub-screen.
const kSettingsGroupLine = AppColors.white5;

/// Whether settings rows show their descriptions: the header's "i" button.
/// One value for every settings screen, kept between launches.
final ValueNotifier<bool> settingsDescriptionsShown = ValueNotifier(false)
  ..addListener(() {
    LocalJsonStore.write(_kDescriptionsKey, settingsDescriptionsShown.value);
  });
const _kDescriptionsKey = 'settings_descriptions_shown';
bool _descriptionsLoaded = false;

/// Put over a settings screen: rows below it hide their descriptions until
/// the "i" button turns them on. Rows outside one (search results, sheets)
/// always show them.
class SettingsDescriptions extends InheritedNotifier<ValueNotifier<bool>> {
  SettingsDescriptions({super.key, required super.child})
    : super(notifier: settingsDescriptionsShown) {
    if (!_descriptionsLoaded) {
      _descriptionsLoaded = true;
      LocalJsonStore.read(_kDescriptionsKey).then((v) {
        if (v is bool) settingsDescriptionsShown.value = v;
      });
    }
  }

  /// Always shows them (search results, which match on descriptions).
  SettingsDescriptions.always({super.key, required super.child})
    : super(notifier: _always);
  static final _always = ValueNotifier(true);

  static bool shownOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SettingsDescriptions>()
          ?.notifier
          ?.value ??
      true;
}

/// [description] while descriptions are shown, else null (a one-line row).
Widget? settingsDesc(BuildContext context, Widget? description) =>
    SettingsDescriptions.shownOf(context) ? description : null;

/// The "i" button: shows or hides every option's description.
class SettingsInfoButton extends StatelessWidget {
  const SettingsInfoButton({super.key});

  @override
  Widget build(BuildContext context) {
    final on = SettingsDescriptions.shownOf(context);
    final l10n = context.l10n;
    return Semantics(
      button: true,
      toggled: on,
      label: l10n.settingsShowDescriptions,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          AppHaptics.selection();
          settingsDescriptionsShown.value = !settingsDescriptionsShown.value;
        },
        child: AnimatedContainer(
          duration: AppDurations.short4,
          width: 41,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? Colors.white : settingsCardColor(context),
          ),
          alignment: Alignment.center,
          child: infoGlyph(height: 16, color: on ? Colors.black : Colors.white),
        ),
      ),
    );
  }
}

/// A tile that is its own card (Figma 669: Haptic feedback, App icons). A
/// settings section made only of these shows them as separate cards, with
/// no section title or shared group card around them.
abstract interface class SettingsStandaloneCard {}

/// Icons exported from the Figma devvlooper settings/account screens.
abstract final class SettingsIcons {
  static const _d = 'assets/icons/settings';
  static const backButton = '$_d/back_button.svg';
  static const arrow = '$_d/arrow.svg';
  static const chevron = '$_d/chevron.svg';
  static const search = '$_d/search.svg';
  static const gear = '$_d/gear.svg';
  static const headerGear = '$_d/header_gear.svg';
  static const userCircle = '$_d/user_circle.svg';
  static const connect = '$_d/connect.svg';
  static const edit = '$_d/edit.svg';
  static const forward = '$_d/forward.svg';
  static const palette = '$_d/palette.svg';
  static const musicManage = '$_d/music_manage.svg';
  static const gesture = '$_d/gesture.svg';
  static const info = '$_d/info.svg';
  static const check = '$_d/check.svg';
}

/// Circle back button + title, used by Settings and every sub-screen.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.centerTitle = false,
    this.trailing,
  });

  final String title;
  final VoidCallback onBack;
  final bool centerTitle;

  /// Top right, e.g. [SettingsInfoButton].
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    return Row(
      children: [
        Semantics(
          button: true,
          label: material.backButtonTooltip,
          child: InkWell(
            onTap: onBack,
            customBorder: const CircleBorder(),
            child: SvgPicture.asset(
              SettingsIcons.backButton,
              width: 41,
              height: 40,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s14),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: centerTitle ? TextAlign.center : TextAlign.start,
            style: AppFonts.settingsStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.s14),
          trailing!,
        ]
        // Balances the back button so a centred title sits truly centred.
        else if (centerTitle)
          const SizedBox(width: 55),
      ],
    );
  }
}

/// Rounded neutral card; children are separated by inset hairlines.
class SettingsGroupCard extends StatelessWidget {
  const SettingsGroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: settingsCardColor(context),
      borderRadius: BorderRadius.circular(UiUtils.cardCorner(AppRadius.xl)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: kSettingsDivider,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

/// Icon + title/subtitle + chevron row that opens a settings sub-screen.
class SettingsNavRow extends StatelessWidget {
  const SettingsNavRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.svg,
  });

  final IconData icon;

  /// Figma icon; takes precedence over [icon] when set.
  final String? svg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          AppSpacing.s14,
          AppSpacing.s20,
          AppSpacing.s14,
        ),
        child: Row(
          children: [
            SizedBox(
              width: AppSpacing.s24,
              height: 24,
              child: Center(
                child: svg != null
                    ? SvgPicture.asset(svg!, width: 20, height: 20)
                    : Icon(icon, color: Colors.white, size: 22),
              ),
            ),
            const SizedBox(width: AppSpacing.s13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.settingsStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                  if (SettingsDescriptions.shownOf(context)) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.settingsStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            const Icon(LucideIcons.chevronRight, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}

/// Theme for settings sub-screens: neutral white/grey switches, sliders
/// and icons instead of the accent colour (Figma devvlooper 2162:1359).
/// [t] in DM Sans with zero letter spacing, for text in settings that
/// doesn't set its own style (chips, dialogs, default list text).
TextTheme _settingsText(TextTheme t) {
  TextStyle? z(TextStyle? s) =>
      s?.copyWith(fontFamily: AppFonts.activeFontFamily);
  return t.copyWith(
    displayLarge: z(t.displayLarge),
    displayMedium: z(t.displayMedium),
    displaySmall: z(t.displaySmall),
    headlineLarge: z(t.headlineLarge),
    headlineMedium: z(t.headlineMedium),
    headlineSmall: z(t.headlineSmall),
    titleLarge: z(t.titleLarge),
    titleMedium: z(t.titleMedium),
    titleSmall: z(t.titleSmall),
    bodyLarge: z(t.bodyLarge),
    bodyMedium: z(t.bodyMedium),
    bodySmall: z(t.bodySmall),
    labelLarge: z(t.labelLarge),
    labelMedium: z(t.labelMedium),
    labelSmall: z(t.labelSmall),
  );
}

ThemeData settingsTheme(ThemeData base) => base.copyWith(
  textTheme: _settingsText(base.textTheme),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.grey3A,
    ),
    trackColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected)
          ? Colors.white.withValues(alpha: 0.5)
          : Colors.white.withValues(alpha: 0.05),
    ),
    trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    thumbIcon: const WidgetStatePropertyAll(null),
  ),
  sliderTheme: base.sliderTheme.copyWith(
    trackHeight: 5,
    activeTrackColor: Colors.white,
    inactiveTrackColor: Colors.white.withValues(alpha: 0.05),
    thumbColor: Colors.white,
    overlayColor: Colors.white.withValues(alpha: 0.08),
    activeTickMarkColor: Colors.transparent,
    inactiveTickMarkColor: Colors.transparent,
    valueIndicatorColor: kSettingsCard,
  ),
  listTileTheme: base.listTileTheme.copyWith(
    iconColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
    // Rows as in the design: 70 tall, title in DM Sans 16.
    minTileHeight: 70,
    minVerticalPadding: 12,
    titleTextStyle: kSettingsRowTitle,
    subtitleTextStyle: kSettingsRowSubtitle,
  ),
  radioTheme: RadioThemeData(
    fillColor: const WidgetStatePropertyAll(Colors.white),
  ),
  checkboxTheme: CheckboxThemeData(
    fillColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? Colors.white : null,
    ),
    checkColor: const WidgetStatePropertyAll(Colors.black),
  ),
  progressIndicatorTheme: const ProgressIndicatorThemeData(color: Colors.white),
);

/// A row's dropdown in the design's look ("Apple Music ▾"): grey value,
/// white filled caret, no underline. Takes [DropdownButton]'s arguments so
/// tiles swap over by name; [underline] and [style] are ignored.
class SettingsDropdown<T> extends StatelessWidget {
  const SettingsDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.underline,
    this.dropdownColor,
    this.style,
  });

  final T? value;
  final List<DropdownMenuItem<T>>? items;
  final ValueChanged<T?>? onChanged;
  final Widget? underline;
  final Color? dropdownColor;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => DropdownButton<T>(
    value: value,
    items: items,
    onChanged: onChanged,
    underline: const SizedBox.shrink(),
    dropdownColor: kSettingsSubCard,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    style: AppFonts.settingsStyle(color: AppColors.grey80, fontSize: 16),
    icon: const Padding(
      padding: EdgeInsets.only(left: AppSpacing.s10),
      child: Icon(Icons.arrow_drop_down_rounded, color: Colors.white, size: 30),
    ),
  );
}

/// The white tick on a picked skeleton (Figma "Now Playing setting").
class SettingsCheckBadge extends StatelessWidget {
  const SettingsCheckBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    decoration: const BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
    ),
    child: const Icon(Icons.check_rounded, size: 18, color: AppColors.grey18),
  );
}

/// Marks options shown in a parent toggle's inset panel, so cards drawn
/// inside it ([SettingsCardBox]) stay flat.
class SettingsNested extends InheritedWidget {
  const SettingsNested({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsNested>() != null;

  @override
  bool updateShouldNotify(SettingsNested oldWidget) => false;
}

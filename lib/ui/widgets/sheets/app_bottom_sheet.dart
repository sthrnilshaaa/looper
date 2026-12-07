import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/android/widgets/premium_section.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

class AppBottomSheetContainer extends ConsumerWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final bool showDragHandle;
  final bool useBlurBG;
  final bool? overrideUseBlur;

  const AppBottomSheetContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.s24,
      vertical: AppSpacing.s20,
    ),
    this.height,
    this.showDragHandle = true,
    this.useBlurBG = false,
    this.overrideUseBlur,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    // Either "Always Blur Sheets" or "Disable Blur Effects" is shown to the
    // user in settings at a time, depending on Dynamic Theming:
    // - When Dynamic Theming is ON: blur follows `!disableBlur`.
    // - When Dynamic Theming is OFF: blur follows `alwaysBlurSheets`.
    final useBlur = overrideUseBlur ?? settings.sheetShouldBlur;

    // On a landscape phone/tablet a bottom sheet stretched edge-to-edge
    // reads as a wall of controls - cap the content's width and center it,
    // the same way the rest of the landscape work caps other panes rather
    // than letting them stretch just because the window is wide.
    final isLandscape = Responsive.isLandscape(MediaQuery.sizeOf(context));
    final constrainedChild = isLandscape
        ? Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child,
            ),
          )
        : child;

    final double padTop = padding?.resolve(Directionality.of(context)).top ?? 0;
    final sheetBody = Container(
      height: height,
      decoration: BoxDecoration(
        color: useBlur
            ? const Color.fromARGB(50, 0, 0, 0)
            : settings.darkTheme
            ? const Color.fromARGB(255, 0, 0, 0)
            // Was 0xFF161613, a rogue shade matching neither of the
            // theme's own two canonical near-black colors
            // (theme_provider.dart) - use the same 0xFF1E1E1E every
            // other non-OLED sheet/dialog in the app already uses, so
            // this widely-shared sheet shell (11+ call sites) is
            // visually consistent with the rest.
            : AppColors.grey1E,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.x4l),
          topRight: Radius.circular(AppRadius.x4l),
        ),
      ),
      padding: padding,
      child: _desktopInk(
        SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDragHandle) ...[
                // 15 from the sheet's top edge whatever the padding: a deeper
                // padding is made up by drawing the handle higher.
                SizedBox(height: math.max(0, 15 - padTop)),
                Transform.translate(
                  offset: Offset(0, math.min(0, 15 - padTop)),
                  child: const SheetDragHandle(),
                ),
                const SizedBox(height: AppSpacing.s20),
              ],
              if (height != null)
                Expanded(child: constrainedChild)
              else
                constrainedChild,
            ],
          ),
        ),
      ),
    );

    // BackdropFilter forces an offscreen saveLayer/composite pass every
    // frame regardless of the blur sigma, so it must be skipped entirely
    // (not just given sigma 0) when blur is disabled — otherwise every
    // bottom sheet in the app pays the full blur cost for no visual effect.
    final blurSigma = settings.sheetBlurSigma;
    Widget content = ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(AppRadius.x4l),
        topRight: Radius.circular(AppRadius.x4l),
      ),
      child: useBlur
          ? SheetBackdropBlur(sigma: blurSigma, child: sheetBody)
          : sheetBody,
    );

    if (useBlur) {
      return PremiumSection(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.x4l),
          topRight: Radius.circular(AppRadius.x4l),
        ),
        useBlur: true,
        blurAmount: blurSigma,
        forceBlur: true,
        useExpanded: false,
        useCenter: false,
        child: content,
      );
    }
    return content;
  }
}

/// The sheet's blur, live only while the sheet rests. While it opens, closes
/// or is dragged, a sheet straight over the page slides over a blur of the
/// page baked once (same look, no per-frame blur); any other sheet drops the
/// blur for a dark fill while moving and fades the blur back in at rest.
class SheetBackdropBlur extends StatefulWidget {
  const SheetBackdropBlur({
    super.key,
    required this.sigma,
    required this.child,
  });

  final double sigma;
  final Widget child;

  @override
  State<SheetBackdropBlur> createState() => SheetBackdropBlurState();
}

class SheetBackdropBlurState extends State<SheetBackdropBlur>
    with SingleTickerProviderStateMixin {
  ModalRoute<dynamic>? _route;
  bool _moving = false;
  ui.Image? _baked;
  double _bakedRatio = 1;

  // Fallback fade-in of the live blur after the sheet settles.
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: AppDurations.short4,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) return;
    _route?.animation?.removeStatusListener(_onStatus);
    _route = route;
    route?.animation?.addStatusListener(_onStatus);
    _onStatus(
      route?.animation?.status ?? AnimationStatus.completed,
      rebuild: false,
    );
  }

  void _onStatus(AnimationStatus status, {bool rebuild = true}) {
    final moving =
        status == AnimationStatus.forward || status == AnimationStatus.reverse;
    if (moving == _moving && (_baked != null || !moving)) return;
    _baked?.dispose();
    _baked = null;
    if (moving) {
      final baked = SheetBackdrop.blurredPage(
        _route!,
        widget.sigma,
        View.of(context).physicalSize.width,
      );
      if (baked != null) {
        _baked = baked.$1;
        _bakedRatio = baked.$2;
      }
      if (_baked == null) _settle.value = 0;
    } else if (_settle.value < 1) {
      _settle.forward();
    }
    _moving = moving;
    if (rebuild && mounted) setState(() {});
  }

  @override
  void dispose() {
    _route?.animation?.removeStatusListener(_onStatus);
    _baked?.dispose();
    _settle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = _route;
    final child = RepaintBoundary(child: widget.child);
    if (_moving && _baked != null && route is PopupRoute) {
      return _BakedBackdrop(
        image: _baked!,
        ratio: _bakedRatio,
        route: route,
        animation: route.animation!,
        barrierColor: route.barrierColor ?? Colors.transparent,
        barrierCurve: route.barrierCurve,
        child: child,
      );
    }
    return AnimatedBuilder(
      animation: _settle,
      child: child,
      builder: (context, child) {
        final t = _moving ? 0.0 : _settle.value;
        final sigma = widget.sigma * t;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6 * (1 - t)),
          ),
          child: t == 0
              ? child
              : BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                  child: child,
                ),
        );
      },
    );
  }
}

/// Paints what the live blur would show behind the sheet: the baked page
/// where the zoomed page is right now, its dim, and the route's barrier.
class _BakedBackdrop extends SingleChildRenderObjectWidget {
  const _BakedBackdrop({
    required this.image,
    required this.ratio,
    required this.route,
    required this.animation,
    required this.barrierColor,
    required this.barrierCurve,
    super.child,
  });

  final ui.Image image;
  final double ratio;
  final ModalRoute<dynamic> route;
  final Animation<double> animation;
  final Color barrierColor;
  final Curve barrierCurve;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBakedBackdrop(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderBakedBackdrop renderObject,
  ) => renderObject.config = this;
}

class _RenderBakedBackdrop extends RenderProxyBox {
  _RenderBakedBackdrop(this._config);

  _BakedBackdrop _config;
  set config(_BakedBackdrop value) {
    if (identical(value, _config)) return;
    if (attached) _config.animation.removeListener(markNeedsPaint);
    _config = value;
    if (attached) _config.animation.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  // Repainted every frame of the move: the sheet slides and the page zooms
  // under it, so the snapshot must be re-placed, never cached with the sheet.
  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _config.animation.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _config.animation.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final page = SheetBackdrop.pageBoxFor(_config.route);
    final toScreen = Matrix4.tryInvert(getTransformTo(null));
    if (page != null && page.attached && toScreen != null) {
      final canvas = context.canvas;
      final rect = offset & size;
      canvas
        ..save()
        ..clipRect(rect)
        ..drawRect(rect, Paint()..color = Colors.black)
        ..translate(offset.dx, offset.dy)
        ..transform((toScreen..multiply(page.getTransformTo(null))).storage)
        ..scale(1 / _config.ratio)
        ..drawImage(
          _config.image,
          Offset.zero,
          Paint()..filterQuality = FilterQuality.medium,
        )
        ..restore();
      // Dim and barrier are flat colours: over the blur they equal blurring
      // them (black under the dim stays black).
      canvas.drawRect(
        rect,
        Paint()
          ..color = Colors.black.withValues(
            alpha: SheetBackdrop.dimAlphaFor(_config.route),
          ),
      );
      final c = _config.barrierColor;
      canvas.drawRect(
        rect,
        Paint()
          ..color = c.withValues(
            alpha:
                c.a * _config.barrierCurve.transform(_config.animation.value),
          ),
      );
    }
    super.paint(context, offset);
  }
}

/// Desktop only (Android unchanged): list tiles need a Material above the
/// sheet's coloured box, or their ink is hidden and debug asserts.
Widget _desktopInk(Widget child) => UiUtils.isDesktop
    ? Material(type: MaterialType.transparency, child: child)
    : child;

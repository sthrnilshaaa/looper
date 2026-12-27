import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/core/motion/tab_jelly.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// The one look every bottom sheet wears: [AppColors.sheet] (at 60 % over
/// the blur when sheets blur), rounded top, and a picture standing
/// in for the content while the sheet slides. Sheets fill it with their own
/// layout; [AppBottomSheetContainer] adds the usual handle and padding.
class SheetSurface extends ConsumerWidget {
  const SheetSurface({
    super.key,
    required this.child,
    this.useBlur,
    this.color = AppColors.sheet,
    this.jelly = true,
  });

  final Widget child;

  /// The wobble at the sheet's top as it lands and leaves.
  final bool jelly;

  /// Overrides the user's sheet blur setting.
  final bool? useBlur;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool blur =
        useBlur ?? ref.watch(settingsProvider.select((s) => s.sheetShouldBlur));
    final sigma = ref.watch(settingsProvider.select((s) => s.sheetBlurSigma));
    final routeAnim = ModalRoute.of(context)?.animation;

    Widget body = ColoredBox(
      color: color.withValues(alpha: blur ? 0.6 : 1),
      // Ink (list tiles, buttons) must draw above the fill, not under it.
      child: Material(type: MaterialType.transparency, child: child),
    );
    if (blur) {
      // Skipped entirely when off: a BackdropFilter costs a full composite
      // pass whatever its sigma. It freezes the body itself while moving.
      body = SheetBackdropBlur(sigma: sigma, child: body);
    } else if (routeAnim != null) {
      body = FrozenByAnimations(animations: [routeAnim], child: body);
    }
    body = RepaintBoundary(
      child: ClipRRect(borderRadius: AppRadius.sheetTop, child: body),
    );
    if (jelly) body = SheetJelly(child: body);

    // Edge to edge in landscape a sheet reads as a wall of controls.
    if (!Responsive.isLandscape(MediaQuery.sizeOf(context))) return body;
    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: body,
      ),
    );
  }
}

class AppBottomSheetContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final bool showDragHandle;
  final bool? overrideUseBlur;
  final Color? handleColor;
  final Color color;

  const AppBottomSheetContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.s24,
      vertical: AppSpacing.s20,
    ),
    this.height,
    this.showDragHandle = true,
    this.overrideUseBlur,
    this.handleColor,
    this.color = AppColors.sheet,
    this.jelly = true,
  });

  final bool jelly;

  @override
  Widget build(BuildContext context) {
    final double padTop = padding?.resolve(Directionality.of(context)).top ?? 0;
    return SheetSurface(
      useBlur: overrideUseBlur,
      color: color,
      jelly: jelly,
      child: Container(
        height: height,
        padding: padding,
        child: SafeArea(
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
                  child: handleColor == null
                      ? const SheetDragHandle()
                      : SheetDragHandle(color: handleColor!),
                ),
                const SizedBox(height: AppSpacing.s20),
              ],
              if (height != null) Expanded(child: child) else child,
            ],
          ),
        ),
      ),
    );
  }
}

/// The song menu's drag, for any scrolling sheet: opens at [size] of the
/// screen (less when the content keyed by contentKey fits), optionally drags
/// on up to [expandedSize], and never rests in between: let go below [size]
/// it snaps back or slides away. The handle's bend and the page zoom behind
/// follow the finger.
class SnapSheet extends StatefulWidget {
  const SnapSheet({
    super.key,
    this.size = 0.6,
    this.expandedSize,
    required this.builder,
  });

  final double size;
  final double? expandedSize;
  final Widget Function(ScrollController controller, GlobalKey contentKey)
  builder;

  @override
  State<SnapSheet> createState() => _SnapSheetState();
}

class _SnapSheetState extends State<SnapSheet>
    with SingleTickerProviderStateMixin {
  final _contentKey = GlobalKey();
  // The sheet's own drag, as 0..1 of the resting stop: with the route's
  // animation it drives the handle bend and the page zoom behind.
  late final _extent = AnimationController(vsync: this, value: 1);
  Animation<double>? _progress;
  late double _fit = widget.size;

  double get _rest => math.min(widget.size, _fit);

  // Built once per update of the sheet: the LayoutBuilders below run again on
  // every frame of a drag or of the keyboard, and rebuilt all of it each time.
  Widget? _content;
  ScrollController? _contentFor;
  Widget _contentWith(ScrollController controller) {
    if (_content == null || _contentFor != controller) {
      _contentFor = controller;
      _content = widget.builder(controller, _contentKey);
    }
    return _content!;
  }

  @override
  void didUpdateWidget(SnapSheet old) {
    super.didUpdateWidget(old);
    _content = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (_progress == null && route?.animation != null) {
      _progress = AnimationMin<double>(route!.animation!, _extent);
      SheetBackdrop.setProgress(route, _progress!);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  // Short option lists get a content-sized sheet instead of blank space.
  void _measure() {
    final box = _contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (!mounted || box == null || !box.hasSize) return;
    final media = MediaQuery.of(context);
    final fit = (box.size.height + media.padding.bottom) / media.size.height;
    if (fit < widget.size) setState(() => _fit = fit);
  }

  bool _onExtent(DraggableScrollableNotification n) {
    _extent.value = (n.extent / _rest).clamp(0.0, 1.0);
    return false;
  }

  @override
  void dispose() {
    _extent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, screen) {
      final expanded = math.max(_rest, widget.expandedSize ?? _rest);
      return NotificationListener<DraggableScrollableNotification>(
        onNotification: _onExtent,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: _rest,
          minChildSize: 0,
          maxChildSize: expanded,
          snap: true,
          snapSizes: expanded > _rest ? [_rest] : null,
          builder: (context, controller) => SheetProgress(
            progress: _progress,
            // Below the resting stop the content keeps its height and slides
            // off the screen, instead of being squeezed into what is left.
            child: LayoutBuilder(
              builder: (context, box) {
                final height = math.max(
                  box.maxHeight,
                  _rest * screen.maxHeight,
                );
                return OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: height,
                  maxHeight: height,
                  child: _contentWith(controller),
                );
              },
            ),
          ),
        ),
      );
    },
  );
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

  void _releaseBaked() {
    final old = _baked;
    if (old == null) return;
    _baked = null;
    // Defer disposal so the texture isn't freed while the current frame's
    // display list still references it.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _onStatus(AnimationStatus status, {bool rebuild = true}) {
    final moving =
        status == AnimationStatus.forward || status == AnimationStatus.reverse;
    if (moving == _moving && (_baked != null || !moving)) return;
    _releaseBaked();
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
    _releaseBaked();
    _settle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = _route;
    final routeAnim = route?.animation;
    // Freeze sheet body while route moves; _BakedBackdrop stays outside so it
    // can re-place the baked page image every frame.
    final Widget inner = widget.child is FrozenByAnimations || routeAnim == null
        ? widget.child
        : FrozenByAnimations(animations: [routeAnim], child: widget.child);
    final child = RepaintBoundary(child: inner);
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

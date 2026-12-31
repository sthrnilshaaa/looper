import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// The page behind an open bottom sheet recedes into a dimmed, rounded card
/// (docs/sheet-motion PLAN Phase 1b) and grows back as the sheet is dragged
/// down or closed. It follows each sheet route's animation, which the sheet's
/// drag moves, so it tracks the finger with no work at the call sites.
///
/// Wrap any full-screen route's body in [SheetBackdrop] (both `home:` and pushed
/// routes like style pickers) so sheets opened over that route zoom it out.
class SheetBackdrop extends StatefulWidget {
  const SheetBackdrop({super.key, required this.child});

  final Widget child;

  /// Route name of a sheet that keeps the page behind it frozen while open,
  /// not just while moving. Redrawing that page on every scroll frame held the
  /// chat at 64 fps over the player on a 120 Hz phone.
  static const holdStill = 'sheet_hold_still';

  /// Register on the root navigator.
  static final NavigatorObserver observer = _SheetObserver();

  /// 0 = no sheet, 1 = a sheet fully open on the root page.
  static final ValueNotifier<double> depth = ValueNotifier(0);

  static final Map<Route<dynamic>, _SheetBackdropState> _hosts = {};
  static final Map<Route<dynamic>, _SheetBackdropState> _sheetOwner = {};
  static final Expando<Animation<double>> _overrides = Expando();

  /// A sheet that moves itself instead of through its route (a
  /// DraggableScrollableSheet) hands its own 0..1 progress here.
  static void setProgress(Route<dynamic> route, Animation<double> progress) {
    _overrides[route] = progress;
    _sheetOwner[route]?._setProgress(route, progress);
  }

  /// The page's render box for [route]'s host, for painting a snapshot where
  /// the page is now.
  static RenderRepaintBoundary? pageBoxFor(Route<dynamic>? route) =>
      (route != null ? _sheetOwner[route] : _rootHost)?._pageBox;

  /// The dim the page behind [route] wears right now (drawn over its card).
  static double dimAlphaFor(Route<dynamic>? route) =>
      (route != null ? _sheetOwner[route] : _rootHost)?._dimAlpha ?? 0;

  static _SheetBackdropState? get _rootHost {
    for (final entry in _hosts.entries) {
      if (entry.key.isFirst) return entry.value;
    }
    return null;
  }

  /// The page behind [route], blurred once at screen resolution so a moving
  /// sheet can slide over it instead of re-blurring every frame. [sigma] is
  /// the sheet's live blur; it is baked larger by the zoom so that, drawn at
  /// the open card's scale, it equals the live blur. Returns its pixel ratio
  /// with it. Null when [route] isn't straight over the page.
  static (ui.Image, double)? blurredPage(
    Route<dynamic> route,
    double sigma,
    double physicalWidth,
  ) {
    final owner = _sheetOwner[route];
    if (owner == null) return null;
    final box = owner._pageBox;
    if (!owner._direct.contains(route) || box == null || !box.hasSize) {
      return null;
    }
    final ratio = physicalWidth / box.size.width;
    final ui.Image page;
    try {
      page = box.toImageSync(pixelRatio: ratio);
    } catch (_) {
      return null;
    }
    final s = sigma * ratio / (1 - _scaleDrop);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImage(
      page,
      Offset.zero,
      // Decal: the card's edges blur into the black around it, as live.
      Paint()
        ..imageFilter = ui.ImageFilter.blur(
          sigmaX: s,
          sigmaY: s,
          tileMode: TileMode.decal,
        ),
    );
    final blurred = recorder.endRecording().toImageSync(
      page.width,
      page.height,
    );
    page.dispose();
    return (blurred, ratio);
  }

  static const _scaleDrop =
      0.08; // the card is ~92 % wide (video: 23 px of 576 a side)
  static const _radius = 24.0;
  static const _dim = 0.25;

  @override
  State<SheetBackdrop> createState() => _SheetBackdropState();
}

class _SheetBackdropState extends State<SheetBackdrop> {
  final ValueNotifier<double> _depth = ValueNotifier(0);
  final GlobalKey _pageKey = GlobalKey();
  final Map<Route<dynamic>, Animation<double>> _sheets = {};
  final Set<Route<dynamic>> _direct = {};
  Route<dynamic>? _ownerRoute;

  RenderRepaintBoundary? get _pageBox =>
      _pageKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

  double get _dimAlpha =>
      SheetBackdrop._dim *
      AppCurves.inOutCubic.transform(_depth.value.clamp(0.0, 1.0));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _ownerRoute) return;
    if (_ownerRoute != null && SheetBackdrop._hosts[_ownerRoute] == this) {
      SheetBackdrop._hosts.remove(_ownerRoute);
    }
    _ownerRoute = route;
    if (route != null) {
      SheetBackdrop._hosts[route] = this;
    }
  }

  @override
  void dispose() {
    if (_ownerRoute != null && SheetBackdrop._hosts[_ownerRoute] == this) {
      SheetBackdrop._hosts.remove(_ownerRoute);
    }
    for (final entry in _sheets.entries) {
      entry.value.removeListener(_update);
      if (SheetBackdrop._sheetOwner[entry.key] == this) {
        SheetBackdrop._sheetOwner.remove(entry.key);
      }
    }
    _sheets.clear();
    _direct.clear();
    if (_ownerRoute?.isFirst == true) {
      SheetBackdrop.depth.value = 0;
    }
    _depth.dispose();
    super.dispose();
  }

  void _setProgress(Route<dynamic> route, Animation<double> progress) {
    final old = _sheets[route];
    if (old == null) return;
    old.removeListener(_update);
    _sheets[route] = progress..addListener(_update);
    _update();
  }

  void _add(ModalRoute<dynamic> route, {required bool direct}) {
    final animation = SheetBackdrop._overrides[route] ?? route.animation;
    if (animation == null || _sheets.containsKey(route)) return;
    if (direct) _direct.add(route);
    _sheets[route] = animation..addListener(_update);
    // Drop it once the close animation is over, not at pop, so the page
    // zooms back in step with the sheet.
    route.animation!.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) _remove(route);
    });
    _update();
  }

  void _remove(Route<dynamic> route) {
    _direct.remove(route);
    _sheets.remove(route)?.removeListener(_update);
    if (SheetBackdrop._sheetOwner[route] == this) {
      SheetBackdrop._sheetOwner.remove(route);
    }
    _update();
  }

  void _update() {
    final next = _sheets.values.fold(0.0, (m, a) => math.max(m, a.value));
    _depth.value = next;
    if (_ownerRoute?.isFirst == true) {
      SheetBackdrop.depth.value = next;
    }
  }

  @override
  Widget build(BuildContext context) => RecedingPage(
    depth: _depth,
    // Eased both ways: the route value is linear, which started and stopped
    // the zoom abruptly on open and close.
    curve: AppCurves.inOutCubic,
    pageKey: _pageKey,
    holdAtRest: () =>
        _sheets.keys.any((r) => r.settings.name == SheetBackdrop.holdStill),
    child: widget.child,
  );
}

/// A page that recedes into a dimmed, rounded card as [depth] goes 0 to 1
/// (a sheet opening over it, the player expanding over it). While [depth]
/// is between the ends, a picture of the page taken once stands in for it:
/// the page's own blurs and animated backgrounds would otherwise all re-run
/// every frame of the move. The page stays laid out underneath, so nothing
/// loses state, and it is live again at rest.
class RecedingPage extends StatefulWidget {
  const RecedingPage({
    super.key,
    required this.depth,
    required this.child,
    this.curve = Curves.linear,
    this.pageKey,
    this.backdropColor = Colors.black,
    this.alignment,
    this.forceFreeze = false,
    this.holdAtRest,
  });

  final ValueListenable<double> depth;
  final Curve curve;
  final GlobalKey? pageKey;
  final Widget child;
  final Color? backdropColor;
  final AlignmentGeometry? alignment;
  final bool forceFreeze;

  /// Asked at [depth] 1: whether the picture stays instead of the live page.
  final ValueGetter<bool>? holdAtRest;

  @override
  State<RecedingPage> createState() => _RecedingPageState();
}

class _RecedingPageState extends State<RecedingPage> {
  late final GlobalKey _pageKey = widget.pageKey ?? GlobalKey();

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final topPad = MediaQuery.paddingOf(context).top;
    final height = MediaQuery.sizeOf(context).height;
    const scaleDrop = SheetBackdrop._scaleDrop;
    // Scale about the point that puts the card's top just under the status bar.
    final originY = (-1 + 2 * topPad / (scaleDrop * height)).clamp(-1.0, 1.0);
    final resolvedAlignment = widget.alignment ?? Alignment(0, originY);
    final content = ValueListenableBuilder<double>(
      valueListenable: widget.depth,
      // The page itself is cached while a drag moves the card.
      child: RepaintBoundary(key: _pageKey, child: widget.child),
      builder: (context, raw, page) {
        final t = widget.curve.transform(raw.clamp(0.0, 1.0));
        // Same tree at rest (keeps the page's state); every layer is a no-op at t = 0.
        return Transform.scale(
          scale: 1 - scaleDrop * t,
          alignment: resolvedAlignment,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(SheetBackdrop._radius * t),
            clipBehavior: t == 0 ? Clip.none : Clip.antiAlias,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: t == 0
                  ? const BoxDecoration()
                  : BoxDecoration(
                      color: Colors.black.withValues(
                        alpha: SheetBackdrop._dim * t,
                      ),
                    ),
              child: FrozenSnapshot(
                frozen:
                    widget.forceFreeze ||
                    raw > 0 &&
                        (raw < 1 || (widget.holdAtRest?.call() ?? false)),
                boundaryKey: _pageKey,
                child: page!,
              ),
            ),
          ),
        );
      },
    );
    if (widget.backdropColor == null) return content;
    return ColoredBox(color: widget.backdropColor!, child: content);
  }
}

/// Substitutes a one-shot `ui.Image` snapshot (`RawImage`) for [child] while
/// [frozen] is true so moving routes/tabs/switchers transform a single GPU
/// texture instead of repainting blurs, lists, and painters every frame.
///
/// Taken after the first moving frame paints, not from the frame before: a
/// page hidden at rest (under the open Fluid Player, offstage tab, or opacity 0)
/// has nothing painted until it shows again, which would freeze a black picture.
class FrozenSnapshot extends StatefulWidget {
  const FrozenSnapshot({
    super.key,
    required this.frozen,
    required this.child,
    this.boundaryKey,
  });

  final bool frozen;
  final Widget child;

  /// Optional external [RepaintBoundary] key when [child] is already wrapped
  /// in one (e.g. `SheetBackdrop`'s `_pageKey`).
  final GlobalKey? boundaryKey;

  @override
  State<FrozenSnapshot> createState() => _FrozenSnapshotState();
}

class _FrozenSnapshotState extends State<FrozenSnapshot> {
  late final GlobalKey _ownKey = widget.boundaryKey ?? GlobalKey();
  ui.Image? _image;
  double _ratio = 1;
  bool _capturing = false;

  void _syncCapture() {
    if (widget.frozen && _image == null && !_capturing) {
      _capturing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _capturing = false;
        if (!mounted || !widget.frozen || _image != null) return;
        final box =
            _ownKey.currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        if (box == null || !box.hasSize) return;
        final ratio = math.min(MediaQuery.devicePixelRatioOf(context), 2.0);
        try {
          _image = box.toImageSync(pixelRatio: ratio);
          _ratio = ratio;
          setState(() {});
        } catch (_) {}
      });
    } else if (!widget.frozen && _image != null) {
      _release();
    }
  }

  void _release() {
    final old = _image!;
    _image = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    if (_image != null) _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_image != null) _release();
      return widget.child;
    }
    _syncCapture();
    final content = widget.boundaryKey != null
        ? widget.child
        : RepaintBoundary(key: _ownKey, child: widget.child);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Offstage(offstage: _image != null, child: content),
        if (_image != null)
          RawImage(
            image: _image,
            scale: _ratio,
            alignment: Alignment.topLeft,
            fit: BoxFit.none,
            filterQuality: FilterQuality.medium,
          ),
      ],
    );
  }
}

class _SheetObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is! ModalBottomSheetRoute || previousRoute == null) return;
    // Direct sheet over a route wrapped in SheetBackdrop, or a sheet stacked
    // over an already-tracked sheet.
    final host = SheetBackdrop._hosts[previousRoute];
    final owner = host ?? SheetBackdrop._sheetOwner[previousRoute];
    if (owner == null) return;
    SheetBackdrop._sheetOwner[route] = owner;
    owner._add(route, direct: host != null);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      SheetBackdrop._sheetOwner.remove(route)?._remove(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) {
      SheetBackdrop._sheetOwner.remove(oldRoute)?._remove(oldRoute);
    }
  }
}

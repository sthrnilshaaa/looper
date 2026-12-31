part of 'styled_player_layout.dart';

// Studio player: the finalized design (Figma "iPhone 17 - 643..646" and the
// approved HTML mockup). Fully standalone: its own background, lyrics, queue
// panel and menu. Positions are in the 402 x 874 design frame.

const _studioCircle = AppColors.white5; // white 5%
const _studioGrey = Color(0xB3FFFFFF); // white 70%: flat grey looked disabled
// Design status bar height: top parts are measured from below it.
const double _studioStatusH = 44;
const _studioDur = Duration(milliseconds: 380);
const _studioCurve = AppCurves.standard;

enum _StudioMode { player, lyrics, queue }

class _StudioLayout extends ConsumerStatefulWidget {
  final Song song;
  final Widget Function(Widget child, FluidSectionMotion motion) fade;
  final Widget Function(Widget art) decorateArt;
  final Widget artImage;
  final CoverSwipe? coverSwipe;

  /// Portrait: drives the bending song change of the full-width art.
  final CoverBendController? bend;
  final VoidCallback onShowLyrics;
  final VoidCallback onShowOptions;
  final VoidCallback onShowSongInfo;

  /// Landscape: artwork (or lyrics / queue) left, the controls right.
  final bool landscape;

  /// Vista (Figma "iPhone 17 - 654..657"): Studio with a left-aligned title
  /// row, one segmented pill for lyrics / queue / menu, square art, and in
  /// immersive the bottom of the cover blurred as the background.
  final bool vista;

  /// Vista family: Immersive style (true) or plain Vista (false).
  final bool immersiveStyle;

  const _StudioLayout({
    this.landscape = false,
    this.vista = false,
    this.immersiveStyle = false,
    required this.song,
    required this.fade,
    required this.decorateArt,
    required this.artImage,
    this.coverSwipe,
    this.bend,
    required this.onShowLyrics,
    required this.onShowOptions,
    required this.onShowSongInfo,
  });

  @override
  ConsumerState<_StudioLayout> createState() => _StudioLayoutState();
}

class _StudioLayoutState extends ConsumerState<_StudioLayout>
    with TickerProviderStateMixin {
  _StudioMode _mode = _StudioMode.player;
  bool _menu = false;

  /// Lyrics full screen: the controls are hidden until the next touch.
  bool _clean = false;
  Timer? _idle;
  bool _navHidden = false;
  late final ValueNotifier<double> _expandProgress = ref.read(
    playerExpandProgressProvider,
  );
  late final AnimationController _menuCtrl = AnimationController(
    vsync: this,
    // At 150/100 ms the dim behind the menu read as a flash.
    duration: AppDurations.medium1,
    reverseDuration: AppDurations.short4,
  );
  late final CurvedAnimation _menuCurve = CurvedAnimation(
    parent: _menuCtrl,
    curve: AppCurves.standard,
    reverseCurve: AppCurves.exit,
  );
  final ValueNotifier<bool> _menuSettled = ValueNotifier(false);
  // The menu's one wobble per open or close; outlasts [_menuCtrl].
  late final AnimationController _menuJelly;

  Playback get _playback => ref.read(playbackProvider.notifier);

  @override
  void initState() {
    super.initState();
    _expandProgress.addListener(_closeMenuWhenCollapsed);
    coverBend.addListener(_rebuild);
    CoverBend.ready.addListener(_rebuild);
    unawaited(CoverBend.load());
    _menuCtrl.addStatusListener(_onMenuStatus);
    _menuJelly = AnimationController(vsync: this, duration: kMenuJellyDuration);
  }

  @override
  void dispose() {
    _expandProgress.removeListener(_closeMenuWhenCollapsed);
    coverBend.removeListener(_rebuild);
    CoverBend.ready.removeListener(_rebuild);
    _menuCtrl.removeStatusListener(_onMenuStatus);
    _menuSettled.dispose();
    _menuCurve.dispose();
    _menuCtrl.dispose();
    _menuJelly.dispose();
    _idle?.cancel();
    if (_navHidden) SystemNavigationBar.setHidden(false);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  void _onMenuStatus(AnimationStatus status) {
    final settled = status == AnimationStatus.completed;
    if (_menuSettled.value != settled) _menuSettled.value = settled;
    // Unmount _StudioMenu once its hide animation completes.
    if (status == AnimationStatus.dismissed && !_menu && mounted) {
      setState(() {});
    }
  }

  // The menu doesn't survive closing the player.
  void _closeMenuWhenCollapsed() {
    if (_expandProgress.value <= 0.01 && (_menu || _menuCtrl.value > 0)) {
      _menu = false;
      _menuSettled.value = false;
      _menuCtrl.value = 0;
      if (mounted) setState(() {});
    }
  }

  void _syncMenuAnim(bool open) {
    if (Motion.reducedOf(context)) {
      _menuCtrl.value = open ? 1 : 0;
      _menuSettled.value = open;
      return;
    }
    _menuJelly.forward(from: 0);
    if (open) {
      _menuCtrl.forward();
    } else {
      _menuSettled.value = false;
      _menuCtrl.reverse();
    }
  }

  // Any touch brings the controls back; in lyrics they hide again after 3 s.
  void _wake() {
    _idle?.cancel();
    if (_clean) setState(() => _clean = false);
    if (_mode == _StudioMode.lyrics && !_menu && !widget.landscape) {
      _idle = Timer(const Duration(seconds: 3), () {
        if (mounted && _mode == _StudioMode.lyrics && !_menu) {
          setState(() => _clean = true);
        }
      });
    }
  }

  void _setMode(_StudioMode m) {
    AppHaptics.selection();
    final hadMenu = _menu;
    setState(() {
      _mode = _mode == m ? _StudioMode.player : m;
      _clean = false;
      _menu = false;
    });
    if (hadMenu) _syncMenuAnim(false);
    _wake();
  }

  void _toggleLyrics() {
    _setMode(_StudioMode.lyrics);
  }

  void _setMenu(bool open) {
    AppHaptics.selection();
    if (_menu == open) return;
    setState(() => _menu = open);
    _syncMenuAnim(open);
    _wake();
  }

  void _fullScreen() {
    AppHaptics.selection();
    _idle?.cancel();
    setState(() => _clean = true);
  }

  @override
  Widget build(BuildContext context) {
    final song = widget.song;
    final fade = widget.fade;
    final l10n = AppLocalizations.of(context)!;
    final hasLines = ref.watch(_playerLyricsProvider).lines.isNotEmpty;
    final activeColor = ref.watch(_fullAccentColorProvider);
    final useAccentColor = activeColor != Colors.white;
    final onActiveColor =
        ThemeData.estimateBrightnessForColor(activeColor) == Brightness.light
        ? Colors.black
        : Colors.white;
    final accentFilter = useAccentColor
        ? ColorFilter.mode(activeColor, BlendMode.srcIn)
        : null;
    final lyrics = _mode == _StudioMode.lyrics && hasLines;
    final queue = _mode == _StudioMode.queue;
    final sub = lyrics || queue;
    final clean = lyrics && _clean && !widget.landscape;
    // Full-screen lyrics also hide the Android navigation bar, but only while
    // the player is open (collapsed, the Fluid layer turns tickers off).
    final hideNav = clean && TickerMode.valuesOf(context).enabled;
    if (hideNav != _navHidden) {
      _navHidden = hideNav;
      SystemNavigationBar.setHidden(hideNav);
    }
    final paused = !ref.watch(playbackProvider.select((p) => p.isPlayingHere));
    final isFav = ref.watch(
      playbackProvider.select((p) => p.currentSong?.isFavorite ?? false),
    );
    final motion = ref.watch(animatedArtworkSettingsProvider);
    // Vista / Immersive are set by the style; Studio follows the toggle.
    final immersive = widget.vista
        ? widget.immersiveStyle
        : motion.immersiveBackground;
    final showBadge = ref.watch(
      settingsProvider.select((s) => s.showQualityBadge),
    );
    // Small header over queue and lyrics, immersive or not.
    final header = sub;

    return LayoutBuilder(
      builder: (context, box) {
        final double w = box.maxWidth;
        final double h = box.maxHeight;
        final double sx = w / _designW;
        final pad = MediaQuery.paddingOf(context);
        final double s = widget.landscape
            ? math.min((w - pad.horizontal) / _landW, h / _landH)
            : math.min(
                sx,
                (h - pad.bottom - pad.top) /
                    (_designH - _designBottomInset - _studioStatusH),
              );
        // Design y -> screen y: lower parts hug the bottom, upper the top.
        double yb(double y) =>
            h - pad.bottom - (_designH - _designBottomInset - y) * s;
        double yt(double y) => pad.top + (y - _studioStatusH) * s;
        double x(double dx) => dx * sx;

        Widget circle(
          String icon,
          double size,
          VoidCallback onTap,
          String label, {
          bool active = false,
          double opacity = 1,
        }) => Semantics(
          button: true,
          selected: active,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppDurations.short4,
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? activeColor : _studioCircle,
              ),
              alignment: Alignment.center,
              child: AnimatedOpacity(
                opacity: opacity,
                duration: AppDurations.short4,
                child: SvgPicture.asset(
                  '$_icons/${icon.startsWith('vista_') ? icon : 'studio_$icon'}.svg',
                  height: _studioIconH[icon]! * s,
                  colorFilter: active
                      ? ColorFilter.mode(onActiveColor, BlendMode.srcIn)
                      : accentFilter,
                ),
              ),
            ),
          ),
        );

        // Arc's star (glow, celebration and all), scaled to the slot.
        Widget arcStar(double size) => SizedBox.square(
          dimension: size,
          child: FittedBox(
            child: SizedBox.square(
              dimension: 56,
              child: FavoriteButtonWithGlow(
                song: song,
                ref: ref,
                useBlur: false,
              ),
            ),
          ),
        );

        Widget shown(bool on, Widget child, {bool slide = false}) =>
            IgnorePointer(
              ignoring: !on,
              child: AnimatedOpacity(
                opacity: on ? 1 : 0,
                duration: _studioDur,
                curve: _studioCurve,
                child: slide
                    ? AnimatedSlide(
                        offset: Offset(0, on ? 0 : 0.04),
                        duration: _studioDur,
                        curve: _studioCurve,
                        child: child,
                      )
                    : child,
              ),
            );
        // Everything under the lyrics hides with the full-screen lyrics.
        Widget controls(Widget child) => shown(!clean, child, slide: true);

        final artist = artistAlbumLabel(song, l10n, showAlbum: false);
        final v = widget.vista;
        // Design y of each row (Vista moves the title row down for its
        // bigger two-line title).
        // Vista follows Figma 666: rows 18-23 higher than 656.
        final double rowY = v ? 464 : 452;
        final double rowH = (v ? 54 : 46) * s;
        final double seekY = v ? 540 : 529;
        final double transportY = v ? 625 : 631;
        final double bottomY = v ? 783 : 791;
        // Lyrics / queue panels end 17 above the seek bar.
        final double panelBottomY = seekY - 17;
        // Vista rounds its artwork like Studio.
        final double artR = DesktopPlayerScope.coverRadiusOf(context, 5 * s);
        final songRowContent = v
            ? Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onShowSongInfo,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _studioText(
                            song.title,
                            23 * s,
                            Colors.white,
                            align: TextAlign.left,
                            headline: true,
                            scroll: true,
                          ),
                          // 2 px closer to the title than its line box puts it.
                          Transform.translate(
                            offset: Offset(0, -4 * s),
                            child: _studioText(
                              artist,
                              18 * s,
                              const Color(0x99FFFFFF), // white 60%
                              align: TextAlign.left,
                              headline: true,
                              scroll: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 10 * s),
                  arcStar(56 * s),
                ],
              )
            : Row(
                children: [
                  circle(
                    'chevron',
                    40 * s,
                    () => _setMode(_StudioMode.queue),
                    l10n.queue,
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onShowSongInfo,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.s10 * s,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _studioText(
                              song.title,
                              18 * s,
                              Colors.white,
                              headline: true,
                              scroll: true,
                            ),
                            _studioText(
                              artist,
                              18 * s,
                              _studioGrey,
                              headline: true,
                              scroll: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  arcStar(56 * s),
                ],
              );
        final headerContent = Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(5 * s),
              child: SizedBox.square(
                dimension: 52 * s,
                child: _studioArt(song, 52 * s),
              ),
            ),
            SizedBox(width: 12 * s),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onShowSongInfo,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _studioText(
                      song.title,
                      16 * s,
                      Colors.white,
                      align: TextAlign.left,
                      headline: true,
                      scroll: true,
                    ),
                    _studioText(
                      artist,
                      15 * s,
                      _studioGrey,
                      align: TextAlign.left,
                      headline: true,
                      scroll: true,
                    ),
                  ],
                ),
              ),
            ),
            arcStar(48 * s),
            SizedBox(width: 10 * s),
            circle('more', 36 * s, () => _setMenu(true), 'Menu'),
          ],
        );
        // Vista: each button centred where the design puts it (design x).
        Widget at(double cx, Widget child) => Positioned(
          left: x(cx) - 35 * s,
          width: 70 * s,
          top: 0,
          bottom: 0,
          child: Center(child: child),
        );
        Widget vistaButton(String icon, String label, VoidCallback onTap) =>
            _IconTap(
              semanticLabel: label,
              size: 60 * s, // the 50-unit wide icon at full size
              onTap: () {
                AppHaptics.light();
                onTap();
              },
              child: SvgPicture.asset(
                '$_icons/vista_$icon.svg',
                height: 31.8 * s,
                colorFilter: accentFilter,
              ),
            );
        final transportRow = v && !widget.landscape
            ? Stack(
                children: [
                  at(
                    107.15,
                    vistaButton(
                      'prev',
                      'Previous',
                      () => _playback.skipPrevious(force: true),
                    ),
                  ),
                  at(201.25, _StudioPlayPause(scale: s, vista: true)),
                  at(
                    295.35,
                    vistaButton('next', 'Next', () => _playback.skipNext()),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _studioButton(
                    'prev',
                    s,
                    'Previous',
                    () => _playback.skipPrevious(force: true),
                    colorFilter: accentFilter,
                  ),
                  _StudioPlayPause(scale: s),
                  _studioButton(
                    'next',
                    s,
                    'Next',
                    () => _playback.skipNext(),
                    colorFilter: accentFilter,
                  ),
                ],
              );
        final tones = v
            ? ref.watch(_vistaTonesProvider(song.artPath ?? '')).asData?.value
            : null;
        void openConnect() {
          AppHaptics.selection();
          showConnectDevicePicker(context);
        }

        Widget connectIcon(bool active) => Center(
          widthFactor: 1,
          heightFactor: 1,
          child: ConnectNewsDot(
            child: Icon(
              LucideIcons.radio,
              size: 17 * s,
              color: !active
                  ? activeColor
                  : useAccentColor
                  ? onActiveColor
                  : (tones?.$2 ?? Colors.black),
            ),
          ),
        );
        // Each part of the pill: (highlight from, to, icon centre, icon
        // height), in design units from the pill's left edge.
        Widget part(
          (double, double, double, double) g,
          String icon,
          VoidCallback onTap,
          String label,
          bool active,
        ) {
          final (from, to, cx, ih) = g;
          return Positioned(
            left: from * s,
            width: (to - from) * s,
            top: 0,
            bottom: 0,
            child: Semantics(
              button: true,
              selected: active,
              label: label,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: AnimatedContainer(
                  duration: AppDurations.short4,
                  color: active ? activeColor : Colors.transparent,
                  child: Stack(
                    children: [
                      Positioned(
                        left: (cx - from) * s - 10 * s,
                        width: 20 * s,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: icon == 'connect'
                              ? connectIcon(active)
                              : SvgPicture.asset(
                                  '$_icons/vista_$icon.svg',
                                  height: ih * s,
                                  colorFilter: active
                                      ? ColorFilter.mode(
                                          useAccentColor
                                              ? onActiveColor
                                              : (tones?.$2 ?? Colors.black),
                                          BlendMode.srcIn,
                                        )
                                      : accentFilter,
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

        // One part of the split pill; its icon asset is drawn at the part's
        // size, so it sits exactly where the design puts it.
        Widget seg(
          double width,
          BorderRadius radius,
          String icon,
          VoidCallback onTap,
          String label,
          bool active,
        ) => Semantics(
          button: true,
          selected: active,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppDurations.short4,
              width: width * s,
              height: 41 * s,
              decoration: BoxDecoration(
                color: active ? activeColor : _studioCircle,
                borderRadius: radius,
              ),
              child: icon == 'connect'
                  ? connectIcon(active)
                  : SvgPicture.asset(
                      '$_icons/pill_$icon.svg',
                      width: width * s,
                      height: 41 * s,
                      colorFilter: active
                          ? ColorFilter.mode(
                              useAccentColor
                                  ? onActiveColor
                                  : (tones?.$2 ?? Colors.black),
                              BlendMode.srcIn,
                            )
                          : accentFilter,
                    ),
            ),
          ),
        );

        final bottomRow = v && !widget.immersiveStyle
            ? Center(
                // The clip rounds only the outer ends of the end parts.
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.5 * s),
                  child: Container(
                    width: 183 * s,
                    height: 41 * s,
                    color: _studioCircle,
                    child: Stack(
                      children: [
                        part(
                          (0, 49, 29.45, 12),
                          'quote',
                          _toggleLyrics,
                          l10n.lyrics,
                          _mode == _StudioMode.lyrics,
                        ),
                        part(
                          (49, 91, 70.2, 12.2),
                          'queue',
                          () => _setMode(_StudioMode.queue),
                          l10n.queue,
                          queue,
                        ),
                        ConnectStatusBuilder(
                          builder: (context, active, label) => part(
                            (91, 133, 110.6, 0),
                            'connect',
                            openConnect,
                            label,
                            active,
                          ),
                        ),
                        part(
                          (133, 183, 151, 3.2),
                          'more',
                          () => _setMenu(!_menu),
                          'Menu',
                          _menu,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : Center(
                // Studio / Immersive: four separate parts, 3 apart, only the
                // outer ends fully round.
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    seg(
                      48,
                      BorderRadius.horizontal(
                        left: Radius.circular(20.5 * s),
                        right: Radius.circular(4 * s),
                      ),
                      'quote',
                      _toggleLyrics,
                      l10n.lyrics,
                      _mode == _StudioMode.lyrics,
                    ),
                    SizedBox(width: 3 * s),
                    seg(
                      43,
                      BorderRadius.circular(4 * s),
                      'queue',
                      () => _setMode(_StudioMode.queue),
                      l10n.queue,
                      queue,
                    ),
                    SizedBox(width: 3 * s),
                    ConnectStatusBuilder(
                      builder: (context, active, label) => seg(
                        43,
                        BorderRadius.circular(4 * s),
                        'connect',
                        openConnect,
                        label,
                        active,
                      ),
                    ),
                    SizedBox(width: 3 * s),
                    seg(
                      48,
                      BorderRadius.horizontal(
                        left: Radius.circular(4 * s),
                        right: Radius.circular(20.5 * s),
                      ),
                      'more',
                      () => _setMenu(!_menu),
                      'Menu',
                      _menu,
                    ),
                  ],
                ),
              );
        // Black / accent / gradient backgrounds from Player Style settings
        // win over Vista's own immersive blur, as on every styled player.
        final customBackground = ref.watch(
          settingsProvider.select(
            (s) => s.cardBlackBackground || s.cardAccentBackground,
          ),
        );
        final background = fade(
          v && !customBackground
              ? _VistaBackground(song: song)
              : _StudioBackground(song: song),
          FluidSectionMotion.backgroundFill,
        );
        final roundedArt = AnimatedScale(
          scale: v && paused ? 0.92 : 1,
          duration: AppDurations.long1,
          curve: AppCurves.overshoot,
          child: widget.decorateArt(
            ArtworkVisualizer(
              artPath: song.artPath,
              borderRadius: artR,
              playerStyle: v
                  ? (widget.immersiveStyle ? 'immersive' : 'vista')
                  : 'studio',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(artR),
                  boxShadow: v
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            offset: Offset(0, 40 * s),
                            blurRadius: 35 * s,
                          ),
                        ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(artR),
                  child: widget.artImage,
                ),
              ),
            ),
          ),
        );
        // Same lyrics as the other styled players (M3 Wavy...): their font,
        // word sync, colours and blur; long press opens the lyrics screen.
        final lyricsView = lyrics
            ? GestureDetector(
                onLongPress: () {
                  AppHaptics.medium();
                  widget.onShowLyrics();
                },
                child: _LyricsBlock(scale: s, studio: true),
              )
            : const SizedBox.shrink();
        final queueView = queue
            ? _StudioQueue(scale: s, l10n: l10n)
            : const SizedBox.shrink();
        final menuLayer = [
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !_menu,
              child: AnimatedBuilder(
                animation: _menuCtrl,
                builder: (context, _) {
                  final t = _menuCtrl.value;
                  if (t == 0) return const SizedBox.shrink();
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _setMenu(false),
                    child: ColoredBox(
                      color: Colors.black.withValues(
                        alpha: 0.3 * Curves.easeInOut.transform(t),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            right: widget.landscape ? pad.right + 40 * s : x(22),
            bottom: widget.landscape
                ? pad.bottom + 46 * s
                : h - yb(bottomY) + 12 * s,
            width: 226 * s,
            // Only mount _StudioMenu while open/closing, and keep its live
            // BackdropFilter off while moving so open/hide stays smooth.
            child: IgnorePointer(
              ignoring: !_menu,
              child: AnimatedBuilder(
                animation: Listenable.merge([_menuCtrl, _menuJelly]),
                builder: (context, child) {
                  if (_menuCtrl.value == 0) return const SizedBox.shrink();
                  final t = _menuCurve.value;
                  final zoom = 0.88 + 0.12 * t;
                  final jelly = menuJelly(_menuJelly.value);
                  return Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scaleX: zoom * (1 - jelly * 0.4),
                      scaleY: zoom * (1 + jelly),
                      alignment: const Alignment(0.7, 1),
                      child: child,
                    ),
                  );
                },
                child: (_menu || _menuCtrl.value > 0)
                    ? _StudioMenu(
                        key: const ValueKey('studio_menu'),
                        scale: s,
                        l10n: l10n,
                        allowBlur: _menuSettled,
                        onClose: () => _setMenu(false),
                        onLyrics: _toggleLyrics,
                        onMoreOptions: widget.onShowOptions,
                      )
                    : null,
              ),
            ),
          ),
        ];

        if (widget.landscape) {
          // Same rect the Fluid Player morph aims at.
          final Rect artRect = styledLandscapeArtRect(
            Size(w, h),
            pad,
            v ? PlayerLayoutStyle.vista : PlayerLayoutStyle.studio,
          );
          final double colLeft = artRect.right + 54 * s;
          final leftColumn = Rect.fromLTRB(
            artRect.left,
            pad.top + 16 * s,
            colLeft - 24 * s,
            h - pad.bottom - 16 * s,
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              background,
              Positioned.fromRect(
                rect: artRect,
                child: shown(!sub, roundedArt),
              ),
              Positioned.fromRect(
                rect: leftColumn,
                child: shown(lyrics, lyricsView),
              ),
              Positioned.fromRect(
                rect: leftColumn,
                child: shown(queue, queueView),
              ),
              Positioned(
                left: colLeft,
                right: pad.right + 34 * s,
                top: 0,
                bottom: 0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    fade(
                      SizedBox(height: rowH, child: songRowContent),
                      FluidSectionMotion.songInfo,
                    ),
                    SizedBox(height: 26 * s),
                    fade(
                      SizedBox(
                        height: 50 * s,
                        child: _StudioSeek(scale: s),
                      ),
                      FluidSectionMotion.seekBar,
                    ),
                    SizedBox(height: 16 * s),
                    fade(
                      SizedBox(
                        height: 60 * s,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.s24 * s,
                          ),
                          child: transportRow,
                        ),
                      ),
                      FluidSectionMotion.transportRow,
                    ),
                    SizedBox(height: 12 * s),
                    fade(
                      SizedBox(
                        height: 30 * s,
                        child: _StudioVolume(scale: s),
                      ),
                      FluidSectionMotion.transportRow,
                    ),
                    SizedBox(height: 16 * s),
                    fade(
                      SizedBox(height: 41 * s, child: bottomRow),
                      FluidSectionMotion.utilityRow,
                    ),
                  ],
                ),
              ),
              ...menuLayer,
            ],
          );
        }

        // Portrait.
        final double rowTop = yb(rowY);
        final double artTop = yt(v ? 90 : 68);
        final double studioScaleFit = math.min(
          1.0,
          (rowTop - 24 * s - artTop) / (351 * s),
        );
        final double artW = v
            ? math.min(344 * sx, rowTop - 53 * s - artTop)
            : 346.735 * s * studioScaleFit;
        final double artH = v ? artW : 351 * s * studioScaleFit;
        final bend = widget.bend;
        final bool bends =
            bend != null &&
            immersive &&
            coverBend.value &&
            CoverBend.ready.value != null &&
            !Motion.reducedOf(context);
        // Vista (Figma 667): a 485 square attached to the top, fading out
        // from 242 to 436.5. Studio ends the art 398 down the frame. Whole
        // device pixels: on a fractional edge the ShaderMask leaves the last
        // pixel row unfaded, a 1 px line.
        final double heroH = _snap(context, v ? 436.5 * s : rowTop - 54 * s);
        ImmersiveHeroArt heroArt(Song song, {bool still = false}) =>
            ImmersiveHeroArt(
              song: song,
              still: still,
              fadeHeight: (v ? 194.5 : 149) * s,
              // Vista: 4 px smaller each side while paused.
              zoom: v
                  ? 485 / 402 * (paused ? 477 / 485 : 1)
                  : (paused ? 1 : 1.03),
              whole: v,
              zoomAlignment: v ? Alignment.topCenter : Alignment.center,
              swipe: still || bends ? null : widget.coverSwipe,
            );
        final Widget art = immersive
            ? Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: heroH,
                child: widget.decorateArt(
                  ArtworkVisualizer(
                    artPath: song.artPath,
                    borderRadius: 0,
                    fadeHeight: (v ? 194.5 : 149) * s,
                    playerStyle: v
                        ? (widget.immersiveStyle ? 'immersive' : 'vista')
                        : 'studio',
                    child: heroArt(song),
                  ),
                ),
              )
            : Positioned(
                left: (w - artW) / 2,
                top: artTop,
                width: artW,
                height: artH,
                child: roundedArt,
              );
        // Lyrics: under the header, or in the art's place (immersive).
        // Full screen while the controls are hidden.
        final double lyricsTop = header ? yt(130) : yt(82);
        final double lyricsBottom = clean
            ? h - pad.bottom - 30 * s
            : header
            ? yb(panelBottomY)
            : rowTop - 14 * s;

        final stack = Stack(
          fit: StackFit.expand,
          children: [
            if (!bends) ...[
              background,
              shown(!sub, Stack(fit: StackFit.expand, children: [art])),
            ] else
              CoverBend(
                controller: bend,
                song: song,
                prev: widget.coverSwipe?.prev,
                next: widget.coverSwipe?.next,
                expand: _expandProgress,
                enabled: !sub,
                scene: (song, active) => Stack(
                  fit: StackFit.expand,
                  children: [
                    // The art's blur takes a moment to bake, so it is made
                    // ahead; the plain backgrounds only when they show.
                    if (v && !customBackground)
                      _VistaBackground(song: song)
                    else if (active)
                      _StudioBackground(song: song),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: heroH,
                      child: heroArt(song, still: true),
                    ),
                  ],
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    background,
                    shown(!sub, Stack(fit: StackFit.expand, children: [art])),
                  ],
                ),
              ),
            Positioned(
              left: x(27),
              right: x(28),
              top: yt(62),
              height: 52 * s,
              child: shown(
                header,
                fade(headerContent, FluidSectionMotion.topBar),
              ),
            ),
            AnimatedPositioned(
              duration: _studioDur,
              curve: _studioCurve,
              left: x(27),
              right: x(27),
              top: lyricsTop,
              height: math.max(0, lyricsBottom - lyricsTop),
              child: shown(lyrics, lyricsView),
            ),
            Positioned(
              left: x(27),
              right: x(27),
              top: yt(130),
              height: math.max(0, yb(panelBottomY) - yt(130)),
              child: shown(queue, queueView),
            ),
            // Full-screen lyrics (design 646), bottom right of the lyrics.
            Positioned(
              right: x(34),
              top: lyricsBottom - 30 * s,
              width: 30 * s,
              height: 30 * s,
              child: controls(
                shown(
                  lyrics,
                  Semantics(
                    button: true,
                    label: 'Full screen lyrics',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _fullScreen,
                      child: Center(
                        child: SvgPicture.asset(
                          '$_icons/studio_fullscreen.svg',
                          height: 22 * s,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: x(v ? 28 : 27),
              right: x(v ? 27 : 28),
              top: rowTop,
              height: rowH,
              child: controls(
                shown(
                  !header,
                  fade(songRowContent, FluidSectionMotion.songInfo),
                ),
              ),
            ),
            Positioned(
              left: x(28),
              right: x(27),
              top: yb(seekY),
              height: 50 * s,
              child: controls(
                fade(_StudioSeek(scale: s), FluidSectionMotion.seekBar),
              ),
            ),
            Positioned(
              // Vista places its buttons in screen x itself.
              left: v ? 0 : x(60),
              right: v ? 0 : x(60),
              top: yb(transportY),
              height: 60 * s,
              child: controls(
                fade(transportRow, FluidSectionMotion.transportRow),
              ),
            ),
            Positioned(
              left: x(v ? 28 : 30),
              right: x(v ? 28 : 30),
              top: yb(736),
              height: 30 * s,
              child: controls(
                fade(_StudioVolume(scale: s), FluidSectionMotion.transportRow),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: yb(bottomY),
              height: 41 * s,
              child: controls(fade(bottomRow, FluidSectionMotion.utilityRow)),
            ),
            // Vista / Immersive: the quality badge, top left until dragged. Last
            // of the controls, so it stays above them while it moves.
            if (v && showBadge)
              Positioned.fill(
                child: _DraggableBadge(
                  home: Offset(x(29), yt(63)),
                  minTop: pad.top + 4,
                  maxBottom: h - pad.bottom - 4,
                  blocked: [
                    (rowTop, rowTop + rowH),
                    (yb(seekY), yb(seekY) + 50 * s),
                    (yb(transportY), yb(transportY) + 60 * s),
                    (yb(736), yb(736) + 30 * s),
                    (yb(bottomY), yb(bottomY) + 41 * s),
                  ],
                  wrap: (badge) => controls(
                    shown(!sub, fade(badge, FluidSectionMotion.topBar)),
                  ),
                  child: _StyledQualityBadge(
                    song: song,
                    scale: s,
                    solid: true,
                    solidText: tones?.$1,
                  ),
                ),
              ),
            // Pull handle while the controls are hidden.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: pad.bottom + 40 * s,
              child: shown(
                clean,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _wake,
                  onVerticalDragEnd: (_) => _wake(),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: AppSpacing.s12 * s),
                      child: Container(
                        width: 40 * s,
                        height: 5 * s,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(3 * s),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ...menuLayer,
          ],
        );

        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) {
            if (lyrics) _wake();
          },
          child: stack,
        );
      },
    );
  }
}

/// The quality badge on Vista / Immersive: hold it, then drag it anywhere. On
/// release it slides to the nearest spot that covers no control, and stays.
class _DraggableBadge extends StatefulWidget {
  const _DraggableBadge({
    required this.home,
    required this.minTop,
    required this.maxBottom,
    required this.blocked,
    required this.wrap,
    required this.child,
  });

  /// Top left of the badge until the user moves it.
  final Offset home;
  final double minTop;
  final double maxBottom;

  /// Rows of controls (top, bottom) the badge may not rest on.
  final List<(double, double)> blocked;

  /// Hides and fades the badge with the rest of the controls.
  final Widget Function(Widget badge) wrap;
  final Widget child;

  @override
  State<_DraggableBadge> createState() => _DraggableBadgeState();
}

class _DraggableBadgeState extends State<_DraggableBadge>
    with SingleTickerProviderStateMixin {
  // The badge is tiny: this much more around it takes the hold too.
  static const double _reach = 12;
  static const double _edge = 8;
  static const double _snapWithin = 8;

  final _box = GlobalKey();
  // Badge top left while held or sliding to rest; null = at its saved spot.
  final _moving = ValueNotifier<Offset?>(null);
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: AppDurations.medium1,
  )..addListener(_onSettle);
  Offset _from = Offset.zero;
  Offset _to = Offset.zero;
  Offset _grabbedAt = Offset.zero;
  bool _held = false;
  bool _snapped = false;

  @override
  void dispose() {
    _settle.dispose();
    _moving.dispose();
    super.dispose();
  }

  void _onSettle() => _moving.value = Offset.lerp(
    _from,
    _to,
    AppCurves.standard.transform(_settle.value),
  );

  Size get _area => context.size!;
  Size get _badge {
    final size = _box.currentContext!.size!;
    return Size(size.width - 2 * _reach, size.height - 2 * _reach);
  }

  /// Room for the badge's top left corner.
  Rect _room(Size area, Size badge) => Rect.fromLTRB(
    _edge,
    widget.minTop,
    math.max(_edge, area.width - badge.width - _edge),
    math.max(widget.minTop, widget.maxBottom - badge.height),
  );

  Offset _inside(Offset p, Rect room) => Offset(
    p.dx.clamp(room.left, room.right),
    p.dy.clamp(room.top, room.bottom),
  );

  Offset _free(Offset p, Rect room, Size badge) => Offset(
    p.dx,
    freeBadgeTop(p.dy, badge.height, room.top, room.bottom, widget.blocked),
  );

  Offset _rest(Size area, Size badge) {
    final room = _room(area, badge);
    final spot = qualityBadgeSpot.value;
    return _free(
      spot == null
          ? _inside(widget.home, room)
          : Offset(
              room.left + spot.dx * room.width,
              room.top + spot.dy * room.height,
            ),
      room,
      badge,
    );
  }

  void _start(LongPressStartDetails _) {
    _settle.stop();
    AppHaptics.medium();
    _grabbedAt = _moving.value ?? _rest(_area, _badge);
    _moving.value = _grabbedAt;
    _snapped = false;
    setState(() => _held = true);
  }

  void _move(LongPressMoveUpdateDetails d) {
    final badge = _badge;
    final room = _room(_area, badge);
    var p = _inside(_grabbedAt + d.localOffsetFromOrigin, room);
    // Lines up with the side margins and the middle.
    var snapped = false;
    for (final line in [
      widget.home.dx,
      room.center.dx,
      _area.width - widget.home.dx - badge.width,
    ]) {
      if ((p.dx - line).abs() > _snapWithin) continue;
      p = Offset(line, p.dy);
      snapped = true;
      break;
    }
    if (snapped && !_snapped) AppHaptics.snap();
    _snapped = snapped;
    _moving.value = p;
  }

  void _end() {
    if (!_held) return;
    setState(() => _held = false);
    final badge = _badge;
    final room = _room(_area, badge);
    _from = _moving.value ?? _rest(_area, badge);
    _to = _free(_from, room, badge);
    double share(double v, double start, double size) =>
        size <= 0 ? 0 : ((v - start) / size).clamp(0.0, 1.0);
    // Held without dragging: still the design's spot (or the saved one).
    if (_from != _grabbedAt) {
      setQualityBadgeSpot(
        Offset(
          share(_to.dx, room.left, room.width),
          share(_to.dy, room.top, room.height),
        ),
      );
    }
    if (_from == _to || Motion.reduced) {
      _moving.value = null;
      return;
    }
    _settle.forward(from: 0).then((_) {
      if (mounted) _moving.value = null;
    });
  }

  @override
  Widget build(BuildContext context) => CustomSingleChildLayout(
    delegate: _BadgeLayout(this),
    child: KeyedSubtree(
      key: _box,
      child: widget.wrap(
        // Translucent: a tap in the extra reach still gets to the buttons.
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onLongPressStart: _start,
          onLongPressMoveUpdate: _move,
          onLongPressEnd: (_) => _end(),
          onLongPressCancel: _end,
          child: Padding(
            padding: const EdgeInsets.all(_reach),
            child: AnimatedScale(
              scale: _held ? 1.2 : 1,
              duration: AppDurations.short4,
              curve: AppCurves.standard,
              child: widget.child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Moves the badge without rebuilding it.
class _BadgeLayout extends SingleChildLayoutDelegate {
  _BadgeLayout(this.state)
    : super(relayout: Listenable.merge([state._moving, qualityBadgeSpot]));

  final _DraggableBadgeState state;

  // Unbounded: the badge would fill any width it is offered.
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    const reach = _DraggableBadgeState._reach;
    final badge = Size(
      childSize.width - 2 * reach,
      childSize.height - 2 * reach,
    );
    return (state._moving.value ?? state._rest(size, badge)) -
        const Offset(reach, reach);
  }

  // A rebuild can bring new rows or margins.
  @override
  bool shouldRelayout(_BadgeLayout oldDelegate) => true;
}

/// Icon heights (design units) of the studio_* assets, 1 unit padding each.
const Map<String, double> _studioIconH = {
  'chevron': 7.73,
  'quote': 14,
  'queue': 12,
  'more': 6,
  'fullscreen': 22,
};

/// Rounds a length down to whole device pixels.
double _snap(BuildContext context, double v) {
  final dpr = MediaQuery.devicePixelRatioOf(context);
  return (v * dpr).floorToDouble() / dpr;
}

/// Vista's two art tones (Figma 656): the badge text takes the colour of the
/// art's top left, where the badge sits (#224899 there), the active pill icon
/// that of its bottom 30%, which the immersive background shows (#6C3519).
final _vistaTonesProvider = FutureProvider.autoDispose
    .family<(Color, Color)?, String>((ref, path) async {
      if (path.isEmpty) return null;
      try {
        final bytes = path.startsWith('http')
            ? await (await artFile(path)).readAsBytes()
            : await File(path).readAsBytes();
        final codec = await ui.instantiateImageCodec(
          bytes,
          targetWidth: 20,
          targetHeight: 20,
        );
        final image = (await codec.getNextFrame()).image;
        codec.dispose();
        final data = await image.toByteData();
        image.dispose();
        if (data == null) return null;
        Color average(int x1, int y0, int y1) {
          int r = 0, g = 0, b = 0, n = 0;
          for (int y = y0; y < y1; y++) {
            for (int x = 0; x < x1; x++) {
              final i = (y * 20 + x) * 4;
              r += data.getUint8(i);
              g += data.getUint8(i + 1);
              b += data.getUint8(i + 2);
              n++;
            }
          }
          return Color.fromARGB(255, r ~/ n, g ~/ n, b ~/ n);
        }

        // The design's tones are deep shades of these areas.
        Color deep(Color c, double l) =>
            HSLColor.fromColor(c).withLightness(l).toColor();
        return (deep(average(10, 0, 5), 0.37), deep(average(20, 14, 20), 0.26));
      } catch (_) {
        return null;
      }
    });

Widget _studioText(
  String text,
  double size,
  Color color, {
  TextAlign align = TextAlign.center,
  FontWeight weight = FontWeight.w900,
  bool headline = false,
  // The song's title / artist: -4% letter spacing, and long text fades at
  // the end and scrolls once instead of "...".
  bool scroll = false,
}) {
  final style = TextStyle(
    fontFamily: headline
        ? AppFonts.activeFontFamily
        : AppFonts.activeFontFamily,
    fontWeight: headline ? FontWeight.w700 : weight,
    fontSize: size,
    height: 1.2,
    letterSpacing: scroll ? -0.04 * size : -0.2,
    color: color,
  );
  if (scroll) {
    return ScrollingText(
      text: text,
      style: style,
      textAlign: align,
      fadeEnd: true,
      // Figma 667: the last ~44 of the 292-wide title box fade out.
      fadeWidth: 44 * size / 22,
    );
  }
  return Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    textAlign: align,
    style: style,
  );
}

Widget _studioArt(Song song, double size) {
  final art = song.artPath;
  return OptimizedImage(
    imagePath: art != null && !art.startsWith('http') ? art : null,
    imageUrl: art != null && art.startsWith('http') ? art : null,
    fit: BoxFit.cover,
    cacheWidth: (size * 3).round(),
  );
}

/// The styled players' background: black, accent or gradient when chosen
/// in Player Style settings, else the design's blurred art.
class _StudioBackground extends ConsumerWidget {
  final Song song;
  const _StudioBackground({required this.song});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      _buildStyledBackground(context, ref, song, PlayerLayoutStyle.studio);
}

/// Vista (Figma 654/656), immersive or not: the bottom 30% of the cover,
/// stretched over the screen and blurred (Gaussian 50); the design shows
/// only the middle 55% of its width. Baked once per song like
/// _FigmaBackground.
class _VistaBackground extends ConsumerWidget {
  final Song song;
  const _VistaBackground({required this.song});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (DesktopPlayerScope.shellBackdropOf(context)) {
      return const SizedBox.expand();
    }
    final blur = ref.watch(settingsProvider.select((s) => s.playerStyleBlur));
    final override = playerBlurOverride(ref, ArtBlurStyle.vista);
    if (blur && override != null) {
      return PlayerBackgroundSwitcher(
        child: ArtBlurBackground(
          key: ValueKey(override),
          song: song,
          style: override,
          darkness: _musicDarkness(ref),
        ),
      );
    }
    if (song.artPath == null) return const ColoredBox(color: Colors.black);
    // Kept baked while the blur is off and only faded: building it on the
    // switch showed black until the bake finished.
    return ColoredBox(
      color: Colors.black,
      child: AnimatedOpacity(
        opacity: blur ? 1 : 0,
        duration: kPlayerBackgroundFade,
        curve: kPlayerBackgroundCurve,
        child: _vistaArt(context, song),
      ),
    );
  }
}

Widget _vistaArt(BuildContext context, Song song) => BlurredBackgroundArt(
  song: song,
  motion: false,
  // Figma "iPhone 17 - 667": Gaussian 30 over the slice of the cover
  // its fill shows on screen (its fill image, matched against the
  // cover, is the cover's x 0.11-0.89 / y 0.01-0.91 crop).
  sigma: 30,
  resolution: MediaQuery.devicePixelRatioOf(context),
  artCrop: const Rect.fromLTRB(0.219, 0.662, 0.783, 0.894),
  placeholder: false,
  crossfade: true,
  adjust: const (
    exposure: 0.01,
    contrast: 0.15,
    saturation: 0,
    highlights: -0.6,
    shadows: -0.6,
  ),
);

Widget _studioButton(
  String icon,
  double s,
  String label,
  VoidCallback onTap, {
  ColorFilter? colorFilter,
}) => _IconTap(
  semanticLabel: label,
  onTap: () {
    AppHaptics.light();
    onTap();
  },
  child: SvgPicture.asset(
    '$_icons/studio_$icon.svg',
    height: 31.41 * s,
    colorFilter: colorFilter,
  ),
);

class _StudioPlayPause extends ConsumerWidget {
  final double scale;
  final bool vista;
  const _StudioPlayPause({required this.scale, this.vista = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(
      playbackProvider.select((p) => p.isPlayingHere),
    );
    final isBuffering =
        !SeekBufferingScope.isEnabled(context) &&
        ref.watch(playbackProvider.select((p) => p.isBuffering));
    final activeColor = ref.watch(_fullAccentColorProvider);
    final l10n = AppLocalizations.of(context)!;
    return _IconTap(
      semanticLabel: isPlaying ? l10n.pause : l10n.play,
      onTap: () {
        AppHaptics.medium();
        ref.read(playbackProvider.notifier).togglePlay();
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedSwitcher(
            duration: AppDurations.short4,
            transitionBuilder: (child, a) => ScaleTransition(
              scale: a,
              child: FadeTransition(opacity: a, child: child),
            ),
            child: SvgPicture.asset(
              // Vista: its pause, and Arc's play triangle at the same height.
              vista
                  ? '$_icons/${isPlaying ? 'vista_pause' : 'play'}.svg'
                  : '$_icons/studio_${isPlaying ? 'pause' : 'play'}.svg',
              key: ValueKey(isPlaying),
              height: (vista ? 32.6 : 35) * scale,
              colorFilter: activeColor == Colors.white
                  ? null
                  : ColorFilter.mode(activeColor, BlendMode.srcIn),
            ),
          ),
          if (isBuffering)
            SizedBox.square(
              dimension: 46 * scale,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: activeColor.withValues(alpha: 0.54),
              ),
            ),
        ],
      ),
    );
  }
}

/// 8 px pill track (white 5%) with a white (or accent) fill; thickens while dragged.
Widget _studioTrack(
  double fraction,
  double s, {
  bool thick = false,
  Color fillColor = Colors.white,
}) => AnimatedContainer(
  duration: AppDurations.short3,
  height: (thick ? 13 : 8) * s,
  decoration: BoxDecoration(
    color: _studioCircle,
    borderRadius: BorderRadius.circular(8 * s),
  ),
  alignment: Alignment.centerLeft,
  child: FractionallySizedBox(
    widthFactor: math.max(fraction, 0.0001),
    child: Container(
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(8 * s),
      ),
    ),
  ),
);

class _StudioSeek extends ConsumerStatefulWidget {
  final double scale;
  const _StudioSeek({required this.scale});

  @override
  ConsumerState<_StudioSeek> createState() => _StudioSeekState();
}

class _StudioSeekState extends ConsumerState<_StudioSeek>
    with _Scrubbing<_StudioSeek> {
  bool _touching = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final position = ref.watch(playbackProvider.select((p) => p.position));
    final duration = ref.watch(playbackProvider.select((p) => p.duration));
    final ms = duration.inMilliseconds;
    final f =
        dragFraction ??
        (ms <= 0 ? 0.0 : (position.inMilliseconds / ms).clamp(0.0, 1.0));
    final shown = dragFraction != null ? duration * dragFraction! : position;
    final time = TextStyle(
      fontFamily: AppFonts.activeFontFamily,
      fontWeight: FontWeight.w500,
      fontVariations: const [FontVariation.weight(500)],
      fontSize: 15 * s,
      color: Colors.white,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final showRemaining = ref.watch(
      settingsProvider.select((s) => s.showRemainingTime ?? false),
    );
    final pbStyle = ref.watch(
      settingsProvider.select(ProgressBarStyle.fromSettings),
    );
    final isPlaying = ref.watch(
      playbackProvider.select((p) => p.isPlayingHere),
    );
    final fillColor = ref.watch(_fullAccentColorProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pbStyle.hasCustomDesign)
          _seekHero(
            StyledSeekTrack(
              design: pbStyle.design,
              fraction: f,
              isPlaying: isPlaying,
              activeColor: fillColor,
              inactiveOpacity: pbStyle.inactiveOpacity,
              height: 24 * s,
              scale: s,
              style: pbStyle,
              onTapSeek: tapSeek,
              onScrubStart: scrubStart,
              onScrubUpdate: scrubUpdate,
              onScrubEnd: scrubEnd,
            ),
          )
        else
          LayoutBuilder(
            builder: (context, box) {
              double at(Offset p) => (p.dx / box.maxWidth).clamp(0.0, 1.0);
              return Listener(
                onPointerDown: (_) => setState(() => _touching = true),
                onPointerUp: (_) => setState(() => _touching = false),
                onPointerCancel: (_) => setState(() => _touching = false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => tapSeek(at(d.localPosition)),
                  onHorizontalDragStart: (d) => scrubStart(at(d.localPosition)),
                  onHorizontalDragUpdate: (d) =>
                      scrubUpdate(at(d.localPosition)),
                  onHorizontalDragEnd: (_) => scrubEnd(),
                  onHorizontalDragCancel: scrubEnd,
                  child: SizedBox(
                    height: 24 * s,
                    child: Center(
                      child: _seekHero(
                        BeatBuilder(
                          enabled: pbStyle.wave,
                          builder: (context, beat) => Transform.scale(
                            scaleY: 1 + 0.4 * beat,
                            child: SeekBuffering.mask(
                              child: _studioTrack(
                                f,
                                s,
                                thick: _touching || dragFraction != null,
                                fillColor: fillColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4 * s),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(UiUtils.formatPlaybackDuration(shown), style: time),
              Text(
                UiUtils.formatTotalOrRemaining(
                  shown,
                  duration,
                  showRemaining: showRemaining,
                ),
                style: time,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StudioVolume extends ConsumerStatefulWidget {
  final double scale;
  const _StudioVolume({required this.scale});

  @override
  ConsumerState<_StudioVolume> createState() => _StudioVolumeState();
}

class _StudioVolumeState extends ConsumerState<_StudioVolume> {
  bool _touching = false;

  /// The finger's value while dragging. Android stores the volume in whole
  /// steps and reports the rounded value back, so drawing the reported one
  /// made the bar jump between the finger and the nearest step.
  double? _dragValue;

  // Haptics: one detent per Android volume step, whatever the reported
  // volume lags behind, so a step never ticks twice.
  int? _step;
  double _lastV = 0;
  Duration? _lastAt;
  final Stopwatch _clock = Stopwatch()..start();

  /// Firmer as the volume rises (a spring tightening), lighter under a fast
  /// drag, and a hard stop at either end that lands harder the faster it hits.
  void _feel(double v, double current) {
    final now = _clock.elapsed;
    final last = _lastAt;
    final double dt = last == null
        ? 1
        : ((now - last).inMicroseconds / 1e6).clamp(0.008, 1.0);
    final double speed = last == null ? 0 : (v - _lastV).abs() / dt;
    _lastV = v;
    _lastAt = now;
    final n = _SystemVolume.steps;
    final step = (v * n).round();
    final from = _step ?? (current * n).round();
    _step = step;
    if (step == from) return;
    final double fast = (speed / 4).clamp(0.0, 1.0); // 4 = full bar in 1/4 s
    if (step == 0 || step == n) {
      AppHaptics.detent(0.7 + 0.3 * fast);
    } else {
      AppHaptics.detent((0.2 + 0.55 * v) * (1 - 0.6 * fast));
    }
  }

  void _release() => setState(() {
    _touching = false;
    _dragValue = null;
    _step = null;
    _lastAt = null;
  });

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    // Android: the phone's media volume; elsewhere the player's own.
    final system = Platform.isAndroid;
    final reported = system
        ? ref.watch(_systemVolumeProvider)
        : ref.watch(playbackProvider.select((p) => p.volume));
    final volume = _dragValue ?? reported;
    final playback = ref.read(playbackProvider.notifier);
    void setVolume(double v) {
      _feel(v, volume);
      system
          ? ref.read(_systemVolumeProvider.notifier).set(v)
          : playback.setVolume(v);
    }

    final activeColor = ref.watch(_fullAccentColorProvider);
    final accentFilter = activeColor == Colors.white
        ? null
        : ColorFilter.mode(activeColor, BlendMode.srcIn);
    // Right speaker: its two waves light up with the live level.
    Widget wave(String name, double opacity) => AnimatedOpacity(
      opacity: opacity.clamp(0.2, 1.0),
      duration: AppDurations.short3,
      child: SvgPicture.asset(
        '$_icons/$name.svg',
        height: 18 * s,
        colorFilter: accentFilter,
      ),
    );
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            setVolume(0);
            _step = null;
            _lastAt = null;
          },
          child: SvgPicture.asset(
            '$_icons/studio_vol_lo.svg',
            height: 18 * s,
            colorFilter: accentFilter,
          ),
        ),
        SizedBox(width: 14 * s),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              void set(Offset p) {
                final v = (p.dx / box.maxWidth).clamp(0.0, 1.0);
                setVolume(v);
                if (_touching) setState(() => _dragValue = v);
              }

              return Listener(
                onPointerDown: (_) => setState(() => _touching = true),
                onPointerUp: (_) => _release(),
                onPointerCancel: (_) => _release(),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => set(d.localPosition),
                  onHorizontalDragStart: (d) => set(d.localPosition),
                  onHorizontalDragUpdate: (d) => set(d.localPosition),
                  child: SizedBox(
                    height: 30 * s,
                    child: Center(
                      child: _studioTrack(
                        volume,
                        s,
                        thick: _touching,
                        fillColor: activeColor,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(width: 14 * s),
        GestureDetector(
          onTap: () {
            setVolume(1);
            _step = null;
            _lastAt = null;
          },
          child: Stack(
            children: [
              SvgPicture.asset(
                '$_icons/studio_vol_spk.svg',
                height: 18 * s,
                colorFilter: accentFilter,
              ),
              // Three waves light up a third of the volume each.
              wave('studio_vol_w1', volume / 0.33),
              wave('studio_vol_w2', (volume - 0.33) / 0.33),
              wave('studio_vol_w3', (volume - 0.66) / 0.34),
            ],
          ),
        ),
      ],
    );
  }
}

/// Queue panel: Shuffle / Repeat / Reshuffle pills, then Up Next.
class _StudioQueue extends ConsumerWidget {
  final double scale;
  final AppLocalizations l10n;
  const _StudioQueue({required this.scale, required this.l10n});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = scale;
    final playback = ref.read(playbackProvider.notifier);
    final shuffle = ref.watch(playbackProvider.select((p) => p.isShuffle));
    final repeat = ref.watch(playbackProvider.select((p) => p.repeatMode));
    final queue = ref.watch(playbackProvider.select((p) => p.queue));
    final current = ref.watch(playbackProvider.select((p) => p.currentSong));
    final int cur = current == null
        ? -1
        : queue.indexWhere((q) => q.path == current.path);
    // The songs after the current one, wrapping like the queue sheet.
    final upcoming = <(int, Song)>[
      for (int i = 1; i < queue.length + (cur < 0 ? 1 : 0); i++)
        ((cur + i) % queue.length, queue[(cur + i) % queue.length]),
    ];

    final activeColor = ref.watch(_fullAccentColorProvider);
    final onActiveColor =
        ThemeData.estimateBrightnessForColor(activeColor) == Brightness.light
        ? Colors.black
        : Colors.white;
    Widget pill(IconData icon, bool on, String label, VoidCallback onTap) =>
        Expanded(
          child: Semantics(
            button: true,
            selected: on,
            label: label,
            child: GestureDetector(
              onTap: () {
                AppHaptics.selection();
                onTap();
              },
              child: AnimatedContainer(
                duration: AppDurations.short4,
                height: 40 * s,
                decoration: BoxDecoration(
                  color: on ? activeColor : _studioCircle,
                  borderRadius: BorderRadius.circular(20 * s),
                ),
                child: Icon(
                  icon,
                  size: 18 * s,
                  color: on ? onActiveColor : activeColor,
                ),
              ),
            ),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            pill(
              Icons.shuffle_rounded,
              shuffle,
              'Shuffle',
              playback.toggleShuffle,
            ),
            SizedBox(width: 10 * s),
            pill(
              repeat == RepeatMode.one
                  ? Icons.repeat_one_rounded
                  : Icons.repeat_rounded,
              repeat != RepeatMode.off,
              'Repeat',
              playback.nextRepeatMode,
            ),
            SizedBox(width: 10 * s),
            pill(
              Icons.casino_outlined,
              false,
              l10n.reshuffleQueue,
              () => playback.shuffleUpcomingQueue(
                rotationSongPath: current?.path,
              ),
            ),
          ],
        ),
        SizedBox(height: 22 * s),
        Row(
          children: [
            Expanded(
              child: _studioText(
                'Up Next',
                17 * s,
                Colors.white,
                align: TextAlign.left,
                weight: FontWeight.w700,
              ),
            ),
            GestureDetector(
              onTap: upcoming.isEmpty
                  ? null
                  : () {
                      AppHaptics.medium();
                      playback.clearUpNext();
                    },
              child: _studioText(l10n.clearQueue, 14 * s, _studioGrey),
            ),
          ],
        ),
        SizedBox(height: 10 * s),
        Expanded(
          child: upcoming.isEmpty
              ? Center(
                  child: _studioText(
                    "There's no music in the queue",
                    15 * s,
                    _studioGrey,
                  ),
                )
              : ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Colors.white, Colors.transparent],
                    stops: [0, 0.85, 1],
                  ).createShader(rect),
                  child: FluidScrollKeepsDown(
                    child: ListView.builder(
                      padding: EdgeInsets.only(bottom: AppSpacing.s40 * s),
                      itemCount: upcoming.length,
                      itemBuilder: (context, i) {
                        final (index, song) = upcoming[i];
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            AppHaptics.light();
                            playback.playAtIndex(index);
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.s8 * s,
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5 * s),
                                  child: SizedBox.square(
                                    dimension: 44 * s,
                                    child: _studioArt(song, 44 * s),
                                  ),
                                ),
                                SizedBox(width: 12 * s),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _studioText(
                                        song.title,
                                        15 * s,
                                        Colors.white,
                                        align: TextAlign.left,
                                        headline: true,
                                      ),
                                      _studioText(
                                        artistAlbumLabel(
                                          song,
                                          l10n,
                                          showAlbum: false,
                                        ),
                                        13 * s,
                                        _studioGrey,
                                        align: TextAlign.left,
                                        headline: true,
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    AppHaptics.light();
                                    playback.removeFromQueue(index);
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.all(AppSpacing.s6 * s),
                                    child: Icon(
                                      Icons.remove_circle_outline_rounded,
                                      size: 18 * s,
                                      color: _studioGrey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

/// The bottom-right button's menu, as in the mockup.
class _StudioMenu extends ConsumerWidget {
  final double scale;
  final AppLocalizations l10n;
  final ValueListenable<bool> allowBlur;
  final VoidCallback onClose;
  final VoidCallback onLyrics;
  final VoidCallback onMoreOptions;
  const _StudioMenu({
    super.key,
    required this.scale,
    required this.l10n,
    required this.allowBlur,
    required this.onClose,
    required this.onLyrics,
    required this.onMoreOptions,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = scale;
    final playback = ref.read(playbackProvider.notifier);
    final shuffle = ref.watch(playbackProvider.select((p) => p.isShuffle));
    final repeat = ref.watch(playbackProvider.select((p) => p.repeatMode));
    final sheetSettings = ref.watch(
      settingsProvider.select(
        (x) => (
          useBlur: x.sheetShouldBlur,
          pureBlack: x.darkTheme,
          blurSigma: x.sheetBlurSigma,
        ),
      ),
    );
    final useBlur = sheetSettings.useBlur;
    final isPureBlack = sheetSettings.pureBlack;
    final blurSigma = sheetSettings.blurSigma;
    // Match AppBottomSheetContainer / SongOptionsBottomSheet / SleepTimerSheetContent.
    final sheetBg = useBlur
        ? Colors.black.withValues(alpha: 0.6)
        : (isPureBlack ? Colors.black : AppColors.grey1E);
    final borderColor = isPureBlack
        ? Colors.white10
        : Colors.white.withValues(alpha: 0.08);
    final radius = BorderRadius.circular(20 * s);

    Widget item(
      IconData icon,
      String label,
      VoidCallback onTap, {
      String? value,
      bool on = false,
      bool close = true,
    }) => InkWell(
      borderRadius: BorderRadius.circular(13 * s),
      onTap: () {
        AppHaptics.selection();
        if (close) onClose();
        onTap();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.s10 * s,
          vertical: AppSpacing.s8 * s,
        ),
        child: Row(
          children: [
            Container(
              width: 30 * s,
              height: 30 * s,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white7,
              ),
              child: Icon(icon, size: 15 * s, color: Colors.white),
            ),
            SizedBox(width: 12 * s),
            Expanded(
              child: _studioText(
                label,
                14 * s,
                Colors.white,
                align: TextAlign.left,
              ),
            ),
            if (value != null)
              _studioText(value, 12 * s, on ? Colors.white : _studioGrey),
          ],
        ),
      ),
    );

    final body = RepaintBoundary(
      child: Container(
        padding: EdgeInsets.all(AppSpacing.s6 * s),
        decoration: BoxDecoration(
          color: sheetBg,
          borderRadius: radius,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(
                Icons.shuffle_rounded,
                'Shuffle',
                playback.toggleShuffle,
                value: shuffle ? l10n.on : l10n.off,
                on: shuffle,
                close: false,
              ),
              item(
                repeat == RepeatMode.one
                    ? Icons.repeat_one_rounded
                    : Icons.repeat_rounded,
                'Repeat',
                playback.nextRepeatMode,
                value: switch (repeat) {
                  RepeatMode.off => l10n.off,
                  RepeatMode.all => 'All',
                  RepeatMode.one => 'One',
                },
                on: repeat != RepeatMode.off,
                close: false,
              ),
              item(Icons.format_quote_rounded, l10n.lyrics, onLyrics),
              Container(
                height: 1,
                margin: EdgeInsets.symmetric(
                  horizontal: AppSpacing.s8 * s,
                  vertical: AppSpacing.s4 * s,
                ),
                color: AppColors.white7,
              ),
              item(
                Icons.bedtime_outlined,
                l10n.sleepTimer,
                () => showSleepTimerBottomSheet(context, ref),
              ),
              item(Icons.more_horiz_rounded, 'More Options', onMoreOptions),
              item(
                Icons.info_outline_rounded,
                'Gesture Tips',
                () => showNowPlayingGesturesTutorial(context),
              ),
            ],
          ),
        ),
      ),
    );

    if (!useBlur || blurSigma <= 0) {
      return ClipRRect(borderRadius: radius, child: body);
    }

    return ClipRRect(
      borderRadius: radius,
      child: ValueListenableBuilder<bool>(
        valueListenable: allowBlur,
        child: body,
        builder: (context, settled, child) {
          if (!settled) return child!;
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
            child: child,
          );
        },
      ),
    );
  }
}

/// The phone's media volume (0..1) over MainActivity's volume channel; it
/// follows the hardware keys too.
class _SystemVolume extends Notifier<double> {
  static const _channel = MethodChannel('com.looper.player/volume');

  /// The phone's media volume steps (15 on most phones, 16 on some).
  static int steps = 15;

  @override
  double build() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') state = (call.arguments as num).toDouble();
    });
    _channel.invokeMethod<int>('steps').then((n) {
      if (n != null && n > 0) steps = n;
    });
    _channel.invokeMethod<double>('get').then((v) {
      if (v != null) state = v;
    });
    return 0.5;
  }

  void set(double v) {
    if ((v - state).abs() < 0.001) return;
    state = v;
    _channel.invokeMethod('set', v);
  }
}

final _systemVolumeProvider = NotifierProvider<_SystemVolume, double>(
  _SystemVolume.new,
);

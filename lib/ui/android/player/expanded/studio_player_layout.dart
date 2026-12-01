part of 'styled_player_layout.dart';

// Studio player: the finalized design (Figma "iPhone 17 - 643..646" and the
// approved HTML mockup). Fully standalone: its own background, lyrics, queue
// panel and menu. Positions are in the 402 x 874 design frame.

const _studioFont = 'Plus Jakarta Sans';
const _studioHeadline = 'Stack Sans Headline';
const _studioCircle = Color(0x0DFFFFFF); // white 5%
const _studioGrey = Color(0xB3FFFFFF); // white 70%: flat grey looked disabled
// Design status bar height: top parts are measured from below it.
const double _studioStatusH = 44;
const _studioDur = Duration(milliseconds: 380);
const _studioCurve = Curves.easeOutCubic;

enum _StudioMode { player, lyrics, queue }

class _StudioLayout extends ConsumerStatefulWidget {
  final Song song;
  final Widget Function(Widget child, FluidSectionMotion motion) fade;
  final Widget Function(Widget art) decorateArt;
  final Widget artImage;
  final VoidCallback onShowLyrics;
  final VoidCallback onShowOptions;
  final VoidCallback? onShowSongInfo;

  /// Landscape: artwork (or lyrics / queue) left, the controls right.
  final bool landscape;

  /// Vista (Figma "iPhone 17 - 654..657"): Studio with a left-aligned title
  /// row, one segmented pill for lyrics / queue / menu, square art, and in
  /// immersive the bottom of the cover blurred as the background.
  final bool vista;

  const _StudioLayout({
    this.landscape = false,
    this.vista = false,
    required this.song,
    required this.fade,
    required this.decorateArt,
    required this.artImage,
    required this.onShowLyrics,
    required this.onShowOptions,
    this.onShowSongInfo,
  });

  @override
  ConsumerState<_StudioLayout> createState() => _StudioLayoutState();
}

class _StudioLayoutState extends ConsumerState<_StudioLayout> {
  _StudioMode _mode = _StudioMode.player;
  bool _menu = false;

  /// Lyrics full screen: the controls are hidden until the next touch.
  bool _clean = false;
  Timer? _idle;
  bool _navHidden = false;

  Playback get _playback => ref.read(playbackProvider.notifier);

  @override
  void dispose() {
    _idle?.cancel();
    if (_navHidden) SystemNavigationBar.setHidden(false);
    super.dispose();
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
    setState(() {
      _mode = _mode == m ? _StudioMode.player : m;
      _clean = false;
      _menu = false;
    });
    _wake();
  }

  void _toggleLyrics(bool hasLines) {
    // No lyrics loaded yet: the lyrics screen finds or fetches them.
    if (!hasLines && _mode != _StudioMode.lyrics) {
      AppHaptics.selection();
      return widget.onShowLyrics();
    }
    _setMode(_StudioMode.lyrics);
  }

  void _setMenu(bool open) {
    AppHaptics.selection();
    setState(() => _menu = open);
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
    final paused = !ref.watch(playbackProvider.select((p) => p.isPlaying));
    final isFav = ref.watch(
      playbackProvider.select((p) => p.currentSong?.isFavorite ?? false),
    );
    final motion = ref.watch(animatedArtworkSettingsProvider);
    // The artwork follows the Immersive toggle, like the classic player.
    final immersive =
        motion.immersiveBackground && motion.mode != AnimatedArtworkMode.never;
    // Small header for queue, and for lyrics unless immersive (646 keeps
    // the title row there).
    final header = queue || (lyrics && !immersive);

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
              duration: const Duration(milliseconds: 200),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? Colors.white : _studioCircle,
              ),
              alignment: Alignment.center,
              child: AnimatedOpacity(
                opacity: opacity,
                duration: const Duration(milliseconds: 200),
                child: SvgPicture.asset(
                  '$_icons/${icon.startsWith('vista_') ? icon : 'studio_$icon'}.svg',
                  height: _studioIconH[icon]! * s,
                  colorFilter: active
                      ? const ColorFilter.mode(Colors.black, BlendMode.srcIn)
                      : null,
                ),
              ),
            ),
          ),
        );

        void toggleFav() {
          AppHaptics.light();
          _playback.toggleFavorite();
        }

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
        final double rowY = v ? 487 : 452;
        final double rowH = (v ? 54 : 40) * s;
        final double seekY = v ? 558 : 529;
        final double transportY = v ? 641 : 631;
        final double bottomY = v ? 783 : 791;
        // Lyrics / queue panels end 17 above the seek bar.
        final double panelBottomY = seekY - 17;
        // Vista rounds its artwork like Studio.
        final double artR = 5 * s;
        final songRowContent = v
            ? Row(
                children: [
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
                            22 * s,
                            Colors.white,
                            align: TextAlign.left,
                            headline: true,
                          ),
                          _studioText(
                            artist,
                            22 * s,
                            const Color(0x99FFFFFF), // white 60%
                            align: TextAlign.left,
                            headline: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 10 * s),
                  circle(
                    'vista_star',
                    40 * s,
                    toggleFav,
                    'Favorite',
                    active: isFav,
                  ),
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
                        padding: EdgeInsets.symmetric(horizontal: 10 * s),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _studioText(
                              song.title,
                              18 * s,
                              Colors.white,
                              headline: true,
                            ),
                            _studioText(
                              artist,
                              18 * s,
                              _studioGrey,
                              headline: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  circle(
                    'star',
                    40 * s,
                    toggleFav,
                    'Favorite',
                    opacity: isFav ? 1 : 0.35,
                  ),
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
                    ),
                    _studioText(
                      artist,
                      15 * s,
                      _studioGrey,
                      align: TextAlign.left,
                      headline: true,
                    ),
                  ],
                ),
              ),
            ),
            circle(
              'star',
              36 * s,
              toggleFav,
              'Favorite',
              opacity: isFav ? 1 : 0.35,
            ),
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
                  ),
                  _StudioPlayPause(scale: s),
                  _studioButton('next', s, 'Next', () => _playback.skipNext()),
                ],
              );
        final tones = v
            ? ref.watch(_vistaTonesProvider(song.artPath ?? '')).asData?.value
            : null;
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
                  duration: const Duration(milliseconds: 200),
                  color: active ? Colors.white : Colors.transparent,
                  child: Stack(
                    children: [
                      Positioned(
                        left: (cx - from) * s - 10 * s,
                        width: 20 * s,
                        top: 0,
                        bottom: 0,
                        child: Center(
                          child: SvgPicture.asset(
                            '$_icons/vista_$icon.svg',
                            height: ih * s,
                            colorFilter: active
                                ? ColorFilter.mode(
                                    tones?.$2 ?? Colors.black,
                                    BlendMode.srcIn,
                                  )
                                : null,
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

        final bottomRow = v
            ? Center(
                // The clip rounds only the outer ends of the end parts.
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20.5 * s),
                  child: Container(
                    width: 141 * s,
                    height: 41 * s,
                    color: _studioCircle,
                    child: Stack(
                      children: [
                        part(
                          (0, 49, 29.45, 12),
                          'quote',
                          () => _toggleLyrics(hasLines),
                          l10n.lyrics,
                          lyrics,
                        ),
                        part(
                          (49, 91, 70.2, 12.2),
                          'queue',
                          () => _setMode(_StudioMode.queue),
                          l10n.queue,
                          queue,
                        ),
                        part(
                          (91, 141, 109, 3.2),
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
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  circle(
                    'quote',
                    39 * s,
                    () => _toggleLyrics(hasLines),
                    l10n.lyrics,
                    active: lyrics,
                  ),
                  SizedBox(width: 20 * s),
                  circle(
                    'queue',
                    39 * s,
                    () => _setMode(_StudioMode.queue),
                    l10n.queue,
                    active: queue,
                  ),
                  SizedBox(width: 20 * s),
                  circle(
                    'more',
                    39 * s,
                    () => _setMenu(!_menu),
                    'Menu',
                    active: _menu,
                  ),
                ],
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
          scale: paused ? 0.92 : 1,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutBack,
          child: widget.decorateArt(
            ClipRRect(
              borderRadius: BorderRadius.circular(artR),
              child: widget.artImage,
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
            child: shown(
              _menu,
              GestureDetector(
                onTap: () => _setMenu(false),
                child: const ColoredBox(color: Color(0x80000000)),
              ),
            ),
          ),
          Positioned(
            right: widget.landscape ? pad.right + 40 * s : x(22),
            bottom: widget.landscape
                ? pad.bottom + 46 * s
                : h - yb(bottomY) + 12 * s,
            width: 226 * s,
            child: IgnorePointer(
              ignoring: !_menu,
              child: AnimatedScale(
                scale: _menu ? 1 : 0.5,
                alignment: const Alignment(0.7, 1),
                duration: const Duration(milliseconds: 280),
                curve: _studioCurve,
                child: AnimatedOpacity(
                  opacity: _menu ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: _StudioMenu(
                    scale: s,
                    l10n: l10n,
                    onClose: () => _setMenu(false),
                    onLyrics: () => _toggleLyrics(hasLines),
                    onMoreOptions: widget.onShowOptions,
                  ),
                ),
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
                          padding: EdgeInsets.symmetric(horizontal: 24 * s),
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
                    SizedBox(height: 14 * s),
                    fade(
                      SizedBox(height: (v ? 41 : 39) * s, child: bottomRow),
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
        final double side = math.min(
          (v ? 344 : 347) * sx,
          rowTop - (v ? 53 : 39) * s - artTop,
        );
        final Widget art = immersive
            ? Positioned(
                left: 0,
                right: 0,
                top: 0,
                // Both designs end the art 398 down the frame. Whole device
                // pixels: on a fractional edge the ShaderMask leaves the last
                // pixel row of the art unfaded, a sharp 1 px line.
                height: _snap(context, rowTop - (v ? 89 : 54) * s),
                child: widget.decorateArt(
                  // Only the picture zooms (a little) while playing; the box
                  // and its fade stay put.
                  ImmersiveHeroArt(
                    song: song,
                    fadeHeight: 149 * s,
                    zoom: paused ? 1 : 1.03,
                  ),
                ),
              )
            : Positioned(
                left: (w - side) / 2,
                top: artTop,
                width: side,
                height: side,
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
            background,
            shown(!sub, Stack(fit: StackFit.expand, children: [art])),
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
            // Vista immersive: the quality badge over the art, top left.
            if (v && immersive)
              Positioned(
                left: x(28),
                top: yt(62),
                child: controls(
                  shown(
                    !sub,
                    fade(
                      _StyledQualityBadge(
                        song: song,
                        scale: s,
                        solid: true,
                        solidText: tones?.$1,
                      ),
                      FluidSectionMotion.topBar,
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
              height: (v ? 41 : 39) * s,
              child: controls(fade(bottomRow, FluidSectionMotion.utilityRow)),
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
                      padding: EdgeInsets.only(top: 12 * s),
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

/// Icon heights (design units) of the studio_* assets, 1 unit padding each.
const Map<String, double> _studioIconH = {
  'chevron': 7.73,
  'star': 16,
  'quote': 14,
  'queue': 12,
  'more': 6,
  'fullscreen': 22,
  'vista_star': 14,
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
            ? await (await DefaultCacheManager().getSingleFile(
                path,
              )).readAsBytes()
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
  FontWeight weight = FontWeight.w600,
  bool headline = false,
}) => Text(
  text,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  textAlign: align,
  style: TextStyle(
    fontFamily: headline ? _studioHeadline : _studioFont,
    fontWeight: headline ? FontWeight.w700 : weight,
    // Headline is a variable font: drive its wght axis explicitly.
    fontVariations: headline ? [const FontVariation.weight(700)] : null,
    fontSize: size,
    height: 1.2,
    letterSpacing: -0.2,
    color: color,
  ),
);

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

/// Vista (Figma 660), immersive or not: the lower part of the cover,
/// stretched over the screen, colour-adjusted and blurred (Gaussian 50).
/// Baked once per song like _FigmaBackground.
class _VistaBackground extends ConsumerWidget {
  final Song song;
  const _VistaBackground({required this.song});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blur = ref.watch(settingsProvider.select((s) => s.playerStyleBlur));
    return PlayerBackgroundSwitcher(
      child: blur && song.artPath != null
          ? ColoredBox(
              key: const ValueKey('vista'),
              color: Colors.black,
              child: BlurredBackgroundArt(
                song: song,
                motion: false,
                sigma: 50,
                resolution: MediaQuery.devicePixelRatioOf(context),
                // Figma "iPhone 17 - 660": the part of the cover its blurred
                // fill shows on screen, measured against the embedded art.
                artCrop: const Rect.fromLTRB(0.268, 0.623, 0.734, 0.871),
                placeholder: false,
                crossfade: true,
                // Fitted to the design's adjusted fill (mean error 6.6/255).
                adjust: const (
                  exposure: -0.25,
                  contrast: 0.25,
                  saturation: 0.0,
                  highlights: -1.0,
                  shadows: -1.0,
                ),
              ),
            )
          : const ColoredBox(key: ValueKey('none'), color: Colors.black),
    );
  }
}

Widget _studioButton(String icon, double s, String label, VoidCallback onTap) =>
    _IconTap(
      semanticLabel: label,
      onTap: () {
        AppHaptics.light();
        onTap();
      },
      child: SvgPicture.asset('$_icons/studio_$icon.svg', height: 31.41 * s),
    );

class _StudioPlayPause extends ConsumerWidget {
  final double scale;
  final bool vista;
  const _StudioPlayPause({required this.scale, this.vista = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPlaying = ref.watch(playbackProvider.select((p) => p.isPlaying));
    final isBuffering = ref.watch(
      playbackProvider.select((p) => p.isBuffering),
    );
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
            duration: const Duration(milliseconds: 180),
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
            ),
          ),
          if (isBuffering)
            SizedBox.square(
              dimension: 46 * scale,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white54,
              ),
            ),
        ],
      ),
    );
  }
}

/// 8 px pill track (white 5%) with a white fill; thickens while dragged.
Widget _studioTrack(double fraction, double s, {bool thick = false}) =>
    AnimatedContainer(
      duration: const Duration(milliseconds: 150),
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
            color: Colors.white,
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
      fontFamily: _studioFont,
      fontWeight: FontWeight.w500,
      fontSize: 15 * s,
      color: Colors.white,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                onHorizontalDragUpdate: (d) => scrubUpdate(at(d.localPosition)),
                onHorizontalDragEnd: (_) => scrubEnd(),
                onHorizontalDragCancel: scrubEnd,
                child: SizedBox(
                  height: 24 * s,
                  child: Center(
                    child: _seekHero(
                      _studioTrack(
                        f,
                        s,
                        thick: _touching || dragFraction != null,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4 * s),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(UiUtils.formatPlaybackDuration(shown), style: time),
              Text(UiUtils.formatPlaybackDuration(duration), style: time),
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

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    // Android: the phone's media volume; elsewhere the player's own.
    final system = Platform.isAndroid;
    final volume = system
        ? ref.watch(_systemVolumeProvider)
        : ref.watch(playbackProvider.select((p) => p.volume));
    final playback = ref.read(playbackProvider.notifier);
    void setVolume(double v) => system
        ? ref.read(_systemVolumeProvider.notifier).set(v)
        : playback.setVolume(v);
    // Right speaker: its two waves light up with the live level.
    Widget wave(String name, double opacity) => AnimatedOpacity(
      opacity: opacity.clamp(0.2, 1.0),
      duration: const Duration(milliseconds: 150),
      child: SvgPicture.asset('$_icons/$name.svg', height: 18 * s),
    );
    return Row(
      children: [
        GestureDetector(
          onTap: () => setVolume(0),
          child: SvgPicture.asset('$_icons/studio_vol_lo.svg', height: 18 * s),
        ),
        SizedBox(width: 14 * s),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              void set(Offset p) =>
                  setVolume((p.dx / box.maxWidth).clamp(0.0, 1.0));
              return Listener(
                onPointerDown: (_) => setState(() => _touching = true),
                onPointerUp: (_) => setState(() => _touching = false),
                onPointerCancel: (_) => setState(() => _touching = false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: (d) => set(d.localPosition),
                  onHorizontalDragStart: (d) => set(d.localPosition),
                  onHorizontalDragUpdate: (d) => set(d.localPosition),
                  child: SizedBox(
                    height: 30 * s,
                    child: Center(
                      child: _studioTrack(volume, s, thick: _touching),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(width: 14 * s),
        GestureDetector(
          onTap: () => setVolume(1),
          child: Stack(
            children: [
              SvgPicture.asset('$_icons/studio_vol_spk.svg', height: 18 * s),
              wave('studio_vol_w1', volume / 0.4),
              wave('studio_vol_w2', (volume - 0.4) / 0.4),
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
                duration: const Duration(milliseconds: 200),
                height: 40 * s,
                decoration: BoxDecoration(
                  color: on ? Colors.white : _studioCircle,
                  borderRadius: BorderRadius.circular(20 * s),
                ),
                child: Icon(
                  icon,
                  size: 18 * s,
                  color: on ? Colors.black : Colors.white,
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
                  child: ListView.builder(
                    padding: EdgeInsets.only(bottom: 40 * s),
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
                          padding: EdgeInsets.symmetric(vertical: 8 * s),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                  padding: EdgeInsets.all(6 * s),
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
      ],
    );
  }
}

/// The bottom-right button's menu, as in the mockup.
class _StudioMenu extends ConsumerWidget {
  final double scale;
  final AppLocalizations l10n;
  final VoidCallback onClose;
  final VoidCallback onLyrics;
  final VoidCallback onMoreOptions;
  const _StudioMenu({
    required this.scale,
    required this.l10n,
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
        padding: EdgeInsets.symmetric(horizontal: 10 * s, vertical: 8 * s),
        child: Row(
          children: [
            Container(
              width: 30 * s,
              height: 30 * s,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x12FFFFFF),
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(20 * s),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: Container(
          padding: EdgeInsets.all(6 * s),
          color: const Color(0xDB26221E),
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
                    horizontal: 8 * s,
                    vertical: 4 * s,
                  ),
                  color: const Color(0x12FFFFFF),
                ),
                item(
                  Icons.contrast_rounded,
                  l10n.playerStyle,
                  () => openPlayerStylePicker(context),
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
      ),
    );
  }
}

/// The phone's media volume (0..1) over MainActivity's volume channel; it
/// follows the hardware keys too.
class _SystemVolume extends Notifier<double> {
  static const _channel = MethodChannel('com.looper.player/volume');

  @override
  double build() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') state = (call.arguments as num).toDouble();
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

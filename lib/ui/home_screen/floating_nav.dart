part of 'home_screen.dart';

/// The default desktop navigation: a floating icon-only pill above the music
/// bar. Settings > Interface > Sidebar Navigation brings the sidebar back.
class FloatingNavBar extends ConsumerWidget {
  const FloatingNavBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final active = ref.watch(appNavigationProvider.select((s) => s.activeItem));
    final accent = Theme.of(context).colorScheme.primary;

    Widget item({
      required String label,
      required Set<NavItem> pages,
      String? svg,
      IconData? icon,
    }) {
      final selected = pages.contains(active);
      final color = selected ? accent : Colors.white70;
      return Tooltip(
        message: label,
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () =>
                ref.read(appNavigationProvider.notifier).setItem(pages.first),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 44,
              decoration: BoxDecoration(
                color: selected
                    ? accent.withValues(alpha: 0.16)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
              ),
              alignment: Alignment.center,
              child: svg != null
                  ? SvgPicture.asset(
                      svg,
                      width: 22,
                      height: 22,
                      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                    )
                  : Icon(icon, size: 22, color: color),
            ),
          ),
        ),
      );
    }

    // Glass like the app's navbar: blurs what's behind it when the navbar
    // blur is on (always under Dynamic Theming's blur), else solid.
    final (blur, sigma) = ref.watch(
      settingsProvider.select((s) => (s.navbarShouldBlur, s.navbarBlurSigma)),
    );
    final bar = Material(
      color: blur ? const Color(0x59000000) : const Color(0xF0161618),
      shape: StadiumBorder(
        side: BorderSide(
          color: Colors.white.withValues(alpha: blur ? 0.14 : 0.08),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The sidebar's avatar/logo lives here while the sidebar is off.
            Tooltip(
              message: l10n.selectAvatars,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => showAvatarPickerSheet(context),
                child: ConstrainedBox(
                  // Wide (wordmark) avatars get room to read.
                  constraints: const BoxConstraints(
                    minWidth: 52,
                    minHeight: 44,
                    maxHeight: 44,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Center(
                      child:
                          ref.watch(
                                settingsProvider.select(
                                  (s) => s.selectedAvatarAsset,
                                ),
                              ) ==
                              defaultAvatarAsset
                          ? SvgPicture.asset(
                              AppAssets.logo,
                              height: 24,
                              colorMapper: AccentColorMapper(accent),
                            )
                          : const SelectedAvatar(size: 30, maxWidth: 96),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              color: Colors.white.withValues(alpha: 0.12),
            ),
            item(
              label: l10n.home,
              svg: AppIcons.home,
              pages: const {NavItem.home},
            ),
            item(
              label: l10n.songs,
              svg: AppIcons.songs,
              pages: const {NavItem.songs},
            ),
            // Library's own pages keep the Library icon lit.
            item(
              label: l10n.library,
              svg: AppIcons.library,
              pages: const {
                NavItem.library,
                NavItem.albums,
                NavItem.artists,
                NavItem.genres,
                NavItem.folders,
                NavItem.playlists,
                NavItem.favorites,
                NavItem.recentlyPlayed,
                NavItem.history,
                NavItem.collectionDetail,
              },
            ),
            item(
              label: l10n.search,
              svg: AppIcons.search,
              pages: const {NavItem.search},
            ),
            item(
              label: l10n.looperAnalyze,
              icon: LucideIcons.barChart3,
              pages: const {NavItem.analyze},
            ),
            item(
              label: l10n.settings,
              svg: AppIcons.settings,
              pages: const {
                NavItem.settings,
                NavItem.settingsCategory,
                NavItem.account,
              },
            ),
          ],
        ),
      ),
    );
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        shadows: [BoxShadow(color: Color(0x66000000), blurRadius: 24)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: blur && sigma > 0
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                child: bar,
              )
            : bar,
      ),
    );
  }
}

/// Puts the floating bar over [child]. With [autoHide] (the lyrics page) the
/// bar fades out after a moment without mouse movement and back in on move.
class FloatingNavLayer extends StatefulWidget {
  final bool show;
  final bool autoHide;
  final Widget child;

  const FloatingNavLayer({
    super.key,
    required this.show,
    required this.autoHide,
    required this.child,
  });

  @override
  State<FloatingNavLayer> createState() => _FloatingNavLayerState();
}

class _FloatingNavLayerState extends State<FloatingNavLayer> {
  static const _idle = Duration(milliseconds: 2500);
  Timer? _timer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _wake();
  }

  @override
  void didUpdateWidget(FloatingNavLayer old) {
    super.didUpdateWidget(old);
    if (old.autoHide != widget.autoHide) _wake();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wake() {
    _timer?.cancel();
    if (!_visible) setState(() => _visible = true);
    if (widget.autoHide) {
      _timer = Timer(_idle, () {
        if (mounted) setState(() => _visible = false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      opaque: false,
      onHover: (_) => _wake(),
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          if (widget.show)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Center(
                child: IgnorePointer(
                  ignoring: !_visible,
                  child: AnimatedSlide(
                    offset: _visible ? Offset.zero : const Offset(0, 0.6),
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    child: AnimatedOpacity(
                      opacity: _visible ? 1 : 0,
                      duration: const Duration(milliseconds: 220),
                      // Hovering the bar itself keeps it up.
                      child: MouseRegion(
                        onHover: (_) => _wake(),
                        child: const FloatingNavBar(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

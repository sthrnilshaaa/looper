import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';
import 'package:looper_player/core/utils/activity_log.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/ui/welcome/setup_exit_transition.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/features/settings/presentation/screens/settings_view/settings_view.dart';
import 'package:looper_player/features/settings/presentation/screens/account_view.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/android/shell/music_bar/premium_music_bar.dart';
import 'package:looper_player/ui/android/shell/music_bar/fluid_player_motion.dart';
import 'package:looper_player/ui/welcome/welcome_screen.dart';
import 'package:looper_player/ui/widgets/collection_detail/collection_detail_view.dart';
import 'package:looper_player/features/playlists/presentation/screens/playlist_view.dart';
import 'package:looper_player/ui/android/tabs/library/categories/library_categories_views.dart';

import '../tabs/home/android_home_tab.dart';
import 'package:looper_player/features/settings/domain/home_order.dart'
    show homeReorderCancel;
import '../tabs/search/android_search_tab.dart';
import '../tabs/library/android_library_tab.dart';
import '../tabs/songs/android_songs_tab.dart';

import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/core/providers/player_expand_provider.dart';
import 'package:looper_player/core/services/storage/storage_access.dart';

import 'bar_styles.dart';
import 'capsule_navbar.dart';
import 'classic_navbar.dart';
import 'minimal_navbar.dart';
import 'dock_navbar.dart';
import 'premium_navbar.dart';
import '../widgets/premium_section.dart';

import 'package:looper_player/features/library/presentation/screens/smart_views.dart';
import 'package:looper_player/features/library/presentation/screens/queue_view.dart';
import 'package:looper_player/features/analyze/presentation/screens/looper_analyze_view.dart';
import 'package:looper_player/ui/widgets/player/player_gradient/animated_player_gradient.dart';

import 'blurred_background_art.dart';
import 'package:looper_player/features/settings/domain/settings_visibility.dart';
import 'package:looper_player/ui/android/player/expanded/styled_player_layout.dart'
    show ArtBlurBackground, ArtBlurStyle;

import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/services/support_prompt.dart';
import 'package:looper_player/ui/widgets/sheets/support_us_sheet.dart';
import 'package:looper_player/core/utils/app_links.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:looper_player/core/theme/app_tokens.dart';
export 'blurred_background_art.dart';

part 'android_main_screen.g.dart';
part 'nav_depth_observer.dart';

@Riverpod(keepAlive: true)
GlobalKey<NavigatorState> androidNavigatorKey(Ref ref) =>
    GlobalKey<NavigatorState>();

/// The bottom-nav "root" tab (Home/Search/Songs/Library) currently active,
/// derived by walking back through navigation history when a pushed sub-view
/// (a collection, settings, ...) is on top. Used via `.select()` so
/// screens only rebuild when this actually changes value, not on every
/// NavigationState field (isPlayerExpanded, collectionSongs, ...).
/// The root tabs, in navbar (and tab stack) order.
const _rootTabs = [
  NavItem.home,
  NavItem.search,
  NavItem.songs,
  NavItem.library,
];

/// The Classic Navbar's tabs: there, Search is a screen pushed from the
/// top bars, as in Looper Player.
const _classicTabs = [NavItem.home, NavItem.songs, NavItem.library];

NavItem _rootNavItem(NavigationState nav, List<NavItem> tabs) {
  if (tabs.contains(nav.activeItem)) return nav.activeItem;
  for (final histState in nav.history.reversed) {
    if (tabs.contains(histState.activeItem)) return histState.activeItem;
  }
  return NavItem.home;
}

int _navItemTabIndex(NavItem item) => _rootTabs.indexOf(item);

class AndroidMainScreen extends ConsumerStatefulWidget {
  const AndroidMainScreen({super.key});

  @override
  ConsumerState<AndroidMainScreen> createState() => _AndroidMainScreenState();
}

class _AndroidMainScreenState extends ConsumerState<AndroidMainScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  // Set while setup shows, so home opens with the reveal right after it.
  bool _cameFromWelcome = false;
  DateTime? _lastBackPressTime;
  bool _permissionsGranted = true;

  bool _navAtRoot = true;
  late final _NavDepthObserver _navDepthObserver;
  final _activityObserver = ActivityNavObserver('tab');

  void _setNavAtRoot(bool atRoot) {
    if (_navAtRoot == atRoot) return;
    setState(() => _navAtRoot = atRoot);
  }

  // In _rootTabs order. With the Classic Navbar, Search is pushed instead,
  // so it isn't kept mounted here too (one search field, one focus node).
  List<Widget> _tabsFor(bool classic) => [
    const AndroidHomeTab(),
    classic ? const SizedBox.shrink() : const AndroidSearchTab(),
    const AndroidSongsTab(),
    const AndroidLibraryTab(),
  ];

  // The root tabs stay mounted permanently (see _buildTabStack) so
  // switching tabs no longer tears down and recreates their state - it used
  // to, via a PageTransitionSwitcher keyed by tab index, which meant e.g.
  // AndroidSongsTab was destroyed and rebuilt from scratch (new
  // ScrollController, fresh initState-triggered library rescan, brand new
  // ListView) on every single Home<->Songs switch. That rebuild landing
  // right as the user's first scroll gesture arrived was what caused the
  // stutter. _tabFadeController drives a manual crossfade reproducing
  // Material's "fade through" timing/curves (see _tabFadeOutOpacity /
  // _tabFadeInOpacity / _tabScaleIn below - lifted straight from the
  // `animations` package's FadeThroughTransition) so the transition looks
  // and feels the same as the old PageTransitionSwitcher did, without the
  // underlying destroy/rebuild.
  late final AnimationController _tabFadeController;
  int _currentTabIndex = 0;
  int? _previousTabIndex;

  // Outgoing tab: fades 1->0 over the first 30% of the transition with an
  // ease-in curve, then stays hidden.
  static final CurveTween _tabFadeOutCurve = CurveTween(
    curve: const Cubic(0.4, 0.0, 1.0, 1.0),
  );
  static final TweenSequence<double> _tabFadeOutOpacity =
      TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 0.0).chain(_tabFadeOutCurve),
          weight: 6 / 20,
        ),
        TweenSequenceItem(tween: ConstantTween(0.0), weight: 14 / 20),
      ]);

  // Incoming tab: stays hidden/scaled-down for the first 30%, then fades
  // 0->1 and scales 0.92->1.0 over the remaining 70% with a decelerate
  // curve. Scale only applies to the incoming tab, per the Material spec.
  static final CurveTween _tabFadeInCurve = CurveTween(
    curve: const Cubic(0.0, 0.0, 0.2, 1.0),
  );
  static final TweenSequence<double> _tabFadeInOpacity = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0.0), weight: 6 / 20),
    TweenSequenceItem(
      tween: Tween(begin: 0.0, end: 1.0).chain(_tabFadeInCurve),
      weight: 14 / 20,
    ),
  ]);
  static final TweenSequence<double> _tabScaleIn = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(0.92), weight: 6 / 20),
    TweenSequenceItem(
      tween: Tween(begin: 0.92, end: 1.0).chain(_tabFadeInCurve),
      weight: 14 / 20,
    ),
  ]);

  @override
  void initState() {
    super.initState();
    _navDepthObserver = _NavDepthObserver(onAtRootChanged: _setNavAtRoot);
    WidgetsBinding.instance.addObserver(this);
    _checkAndroidPermissions();
    _tabFadeController =
        AnimationController(
          vsync: this,
          duration: AppDurations.long2,
          value: 1.0,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _previousTabIndex = null;
          }
        });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(settingsProvider.notifier).initialization;
      _maybeShowSupportPrompt();
    });
  }

  bool _supportPromptPending = false;

  /// Opens the support sheet on first launch and then on SupportPrompt's
  /// 3 / 5 / 7-day schedule.
  Future<void> _maybeShowSupportPrompt() async {
    if (_supportPromptPending) return;
    _supportPromptPending = true;
    try {
      final allowInternet = ref.read(settingsProvider).enableInternet;
      final remoteMessage = await RemoteMessagePrompt.checkDue(
        allowInternet: allowInternet,
      );
      final supportSchedule = remoteMessage == null
          ? await SupportPrompt.checkDue(allowInternet: allowInternet)
          : SupportSchedule.skip;
      if (remoteMessage == null && !supportSchedule.shouldShow) return;
      // Let startup (permissions, library refresh) settle first.
      await Future<void>.delayed(const Duration(seconds: 8));
      if (!mounted ||
          !ref.read(welcomeBypassedProvider) ||
          ref.read(supportUsSheetVisibleProvider) ||
          ref.read(playerExpandProgressProvider).value > 0.01 ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return; // Try again on the next resume.
      }
      if (remoteMessage != null) {
        await showRemoteMessageSheet(context, ref, message: remoteMessage);
      } else {
        await showSupportUsSheet(
          context,
          ref,
          schedule: supportSchedule,
        );
      }
    } finally {
      _supportPromptPending = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabFadeController.dispose();
    super.dispose();
  }

  /// The navbar for [tabs]: the Classic Navbar's three, or all four.
  Widget _navbar(
    NavItem rootItem,
    List<NavItem> tabs,
    NavbarStyle navbarStyle,
  ) {
    final index = tabs.indexOf(rootItem).clamp(0, tabs.length - 1);
    void onTap(int i) =>
        ref.read(appNavigationProvider.notifier).setItem(tabs[i]);
    return switch (navbarStyle) {
      NavbarStyle.classic => ClassicNavbar(currentIndex: index, onTap: onTap),
      NavbarStyle.capsule => CapsuleNavbar(currentIndex: index, onTap: onTap),
      NavbarStyle.minimal => MinimalNavbar(currentIndex: index, onTap: onTap),
      NavbarStyle.premium => PremiumNavbar(currentIndex: index, onTap: onTap),
      NavbarStyle.dock => DockNavbar(currentIndex: index, onTap: onTap),
    };
  }

  Widget _buildTabStack(bool classic) {
    final tabs = _tabsFor(classic);
    return AnimatedBuilder(
      animation: _tabFadeController,
      builder: (context, _) {
        final double t = _tabFadeController.value;
        return Stack(
          children: List.generate(tabs.length, (i) {
            final bool isCurrent = i == _currentTabIndex;
            final bool isPrevious = i == _previousTabIndex;
            final bool participates = isCurrent || isPrevious;
            final double opacity = isCurrent
                ? _tabFadeInOpacity.transform(t)
                : (isPrevious ? _tabFadeOutOpacity.transform(t) : 0.0);
            final double scale = isCurrent && !Motion.reducedOf(context)
                ? _tabScaleIn.transform(t)
                : 1.0;

            // Every tab keeps the exact same wrapper shape across frames
            // (only these bool/double params change) so Flutter updates
            // each Element in place instead of tearing the subtree (and its
            // state) down when a tab moves in or out of the fade.
            return Offstage(
              key: ValueKey('root_tab_$i'),
              offstage: !participates,
              child: TickerMode(
                enabled: isCurrent,
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: IgnorePointer(
                      ignoring: !isCurrent,
                      child: TransitionStatusProvider(
                        isTransitioning:
                            _tabFadeController.isAnimating && participates,
                        child: tabs[i],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAndroidPermissions();
      ref.read(libraryProvider.notifier).refreshIfStale();
      _maybeShowSupportPrompt();
    }
  }

  Future<void> _checkAndroidPermissions() async {
    if (Platform.isAndroid) {
      int sdkInt = 0;
      try {
        final sdkMatch = RegExp(
          r'API\s+(\d+)',
        ).firstMatch(Platform.operatingSystemVersion);
        if (sdkMatch != null) {
          sdkInt = int.parse(sdkMatch.group(1)!);
        }
      } catch (_) {}

      final hasAudio = await Permission.audio.isGranted;
      final hasStorage = sdkInt < 33 && await Permission.storage.isGranted;
      // hasAllFilesAccess() is always false on the Play build.
      final isGranted =
          hasAudio || hasStorage || await StorageAccess.hasAllFilesAccess();
      if (mounted && _permissionsGranted != isGranted) {
        setState(() {
          _permissionsGranted = isGranted;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final song = ref.watch(playbackProvider.select((s) => s.currentSong));
    final navigatorKey = ref.read(androidNavigatorKeyProvider);
    final navbarStyle = ref.watch(
      settingsProvider.select((s) => NavbarStyle.fromSetting(s.navbarStyle)),
    );
    final classicNavbar = navbarStyle == NavbarStyle.classic;
    final barStyle = MusicBarStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.musicBarStyle)),
    );
    final navTabs = classicNavbar ? _classicTabs : _rootTabs;
    NavItem rootOf(NavigationState nav) => _rootNavItem(nav, navTabs);
    final rootItem = ref.watch(appNavigationProvider.select(rootOf));

    // Drives the tab crossfade (see _buildTabStack) whenever the active root
    // tab actually changes - kept separate from the sub-view Navigator
    // listener below since this is only about Home/Songs/Library, not the
    // full navigation stack.
    ref.listen(welcomeBypassedProvider, (previous, next) {
      if (next && previous != true) _maybeShowSupportPrompt();
    });
    ref.listen(appNavigationProvider.select(rootOf), (previous, next) {
      final int newIndex = _navItemTabIndex(next);
      if (newIndex == _currentTabIndex) return;
      _previousTabIndex = _currentTabIndex;
      _currentTabIndex = newIndex;
      _tabFadeController.forward(from: 0);
    });

    // Handle Sub-view Navigation via Navigator (to enable Hero)
    ref.listen(appNavigationProvider, (previous, next) {
      final isForward = next.history.length >= (previous?.history.length ?? 0);

      if (navTabs.contains(next.activeItem)) {
        navigatorKey.currentState?.popUntil((route) => route.isFirst);
      } else if (isForward && next.activeItem == NavItem.search) {
        // Only with the Classic Navbar: otherwise Search is a root tab.
        navigatorKey.currentState?.push(
          _createPremiumRoute(const AndroidSearchTab()),
        );
      } else if (isForward && next.activeItem == NavItem.playlists) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            CategoryDetailWrapper(title: 'Playlists', child: PlaylistView()),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.collectionDetail) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            CollectionDetailView(
              title: next.collectionTitle ?? context.l10n.unknown,
              subtitle: next.collectionSubtitle,
              artPath: next.collectionArt,
              imageUrl: next.collectionImageUrl,
              songs: next.collectionSongs,
              playlist: next.activePlaylist,
              album: next.activeAlbum,
              artist: next.activeArtist,
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.account) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(const AccountView()),
        );
      } else if (isForward && next.activeItem == NavItem.settings) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(const SettingsView()),
        );
      } else if (isForward && next.activeItem == NavItem.settingsCategory) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            SettingsCategoryScreen(
              categoryId: next.settingsCategoryId ?? '',
              title: next.settingsCategoryTitle ?? '',
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.favorites) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            const CategoryDetailWrapper(
              title: 'Favorites',
              child: FavoritesView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.albums) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            const CategoryDetailWrapper(
              title: 'Albums',
              child: AlbumsGridView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.artists) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            const CategoryDetailWrapper(
              title: 'Artists',
              child: ArtistsGridView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.genres) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            const CategoryDetailWrapper(
              title: 'Genres',
              child: GenresGridView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.folders) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            const CategoryDetailWrapper(
              title: 'Folders',
              child: FoldersListView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.queue) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            const CategoryDetailWrapper(title: 'Queue', child: QueueView()),
          ),
        );
      } else if (isForward &&
          (next.activeItem == NavItem.history ||
              next.activeItem == NavItem.recentlyPlayed)) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            const CategoryDetailWrapper(
              title: 'Recently Played',
              child: RecentlyPlayedView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.analyze) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(const LooperAnalyzeView()),
        );
      } else if (!isForward) {
        if (navigatorKey.currentState?.canPop() ?? false) {
          navigatorKey.currentState?.pop();
        }
      }
    });

    final settings = ref.watch(settingsProvider);
    final isWelcomeBypassed = ref.watch(welcomeBypassedProvider);
    // Stable ValueNotifier - watching it never rebuilds this screen.
    final expandProgress = ref.watch(playerExpandProgressProvider);
    final showSupportUsSheet = ref.watch(supportUsSheetVisibleProvider);
    // PremiumNavbar's real height, so the mini player's resting offset and
    // the navbar's off-screen slide distance both match it exactly.
    final bool isShortWindow = Responsive.isShort(MediaQuery.sizeOf(context));
    final double navbarHeight =
        switch (navbarStyle) {
          NavbarStyle.classic => ClassicNavbar.heightFor(
            compact: isShortWindow,
          ),
          NavbarStyle.capsule => CapsuleNavbar.heightFor(
            compact: isShortWindow,
          ),
          NavbarStyle.minimal => MinimalNavbar.heightFor(
            compact: isShortWindow,
          ),
          NavbarStyle.premium => PremiumNavbar.heightFor(
            compact: isShortWindow,
          ),
          NavbarStyle.dock => DockNavbar.heightFor(compact: isShortWindow),
        } +
        MediaQuery.of(context).padding.bottom;

    final baseTheme = Theme.of(context);
    final double systemBottom = MediaQuery.of(context).padding.bottom;
    // Mirrors the music bar slots below (resting bottom + its height).
    final double musicBarHeight = isShortWindow && !settings.enableSlideGesture
        ? 56.0
        : FluidPlayerGeometry.miniHeight;
    final double barsTop = song != null
        ? (_navAtRoot ? navbarHeight + 4.0 : 16.0 + systemBottom) +
              musicBarHeight
        : (_navAtRoot ? navbarHeight : systemBottom);
    // Scaffold adds the system inset itself.
    final double snackBarInset = barsTop - systemBottom + 10.0;

    final activeDarkness = () {
      final val = rootItem == NavItem.home
          ? settings.homeDarkness
          : rootItem == NavItem.songs
          ? settings.songsDarkness
          : rootItem == NavItem.library
          ? settings.libraryDarkness
          : 0.72;
      return val.isNaN ? 0.72 : val;
    }();

    final isSetupComplete = isWelcomeBypassed;

    if (!isSetupComplete) {
      _cameFromWelcome = true;
      return const WelcomeScreen();
    }

    return HomeReveal(
      play: _cameFromWelcome,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;

          // 1. If sliding player is open/expanded (vertical motion), collapse it
          final double slideProgress = ref
              .read(playerExpandProgressProvider)
              .value;
          if (settings.enableSlideGesture && slideProgress > 0.01) {
            _lastBackPressTime = null;
            ref.read(playerCollapseTriggerProvider.notifier).bump();
            return;
          }

          // 2. If non-sliding player is expanded, collapse it
          if (!settings.enableSlideGesture &&
              ref.read(appNavigationProvider).isPlayerExpanded) {
            _lastBackPressTime = null;
            ref.read(appNavigationProvider.notifier).setPlayerExpansion(false);
            return;
          }
          // Home reorder mode: back cancels it.
          if (homeReorderCancel != null) {
            homeReorderCancel!();
            return;
          }
          final bool canPopNavigator =
              navigatorKey.currentState?.canPop() ?? false;
          if (canPopNavigator) {
            // Screens opened with a plain Navigator.push (online artists and
            // albums) aren't in the nav history: pop them directly, or
            // goBack() would rewind the history and drop to Home.
            Route<dynamic>? top;
            navigatorKey.currentState!.popUntil((r) {
              top = r;
              return true;
            });
            if (top?.settings.name == _navHistoryRoute) {
              ref.read(appNavigationProvider.notifier).goBack();
            } else {
              navigatorKey.currentState!.pop();
            }
            return;
          }

          // 4. If we have tab history, navigate back through the tabs
          if (ref.read(appNavigationProvider).history.isNotEmpty) {
            ref.read(appNavigationProvider.notifier).goBack();
            return;
          }

          // 5. Double press to exit
          final now = DateTime.now();
          if (_lastBackPressTime == null ||
              now.difference(_lastBackPressTime!) >
                  const Duration(seconds: 2)) {
            _lastBackPressTime = now;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  l10n.pressBackExit,
                  style: AppFonts.jostStyle(color: Colors.white),
                ),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else {
            SystemNavigator.pop();
          }
        },
        // Floating snackbars sit above whatever is at the bottom: the navbar
        // (tab roots) and the music bar. Only the snackbar sees this theme;
        // the body gets the original back so nothing else rebuilds.
        child: Theme(
          data: baseTheme.copyWith(
            snackBarTheme: baseTheme.snackBarTheme.copyWith(
              insetPadding: EdgeInsets.fromLTRB(
                AppSpacing.s16,
                0,
                AppSpacing.s16,
                snackBarInset,
              ),
            ),
          ),
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: Theme.of(context).colorScheme.surface,
            body: Theme(
              data: baseTheme,
              child: Stack(
                children: [
                  // The page under the Fluid Player (background mode, tabs,
                  // navbar fade) recedes like the page under a sheet as the
                  // player expands, and is one still picture while it moves
                  // so its blurs and animated backgrounds don't redraw.
                  Positioned.fill(
                    child: RecedingPage(
                      depth: settings.enableSlideGesture
                          ? expandProgress
                          : _noDepth,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Dynamic Background / Gradient Layer
                          if (settings.enableDynamicTheming ||
                              settings.keepBackgroundGradient) ...[
                            // One switcher for art and gradient, so going between a
                            // song with a cover and one without fades instead of cutting.
                            Positioned.fill(
                              child: AnimatedSwitcher(
                                duration: AppDurations.extraLong2,
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                                child:
                                    song?.artPath != null &&
                                        settings.enableDynamicTheming
                                    ? SizedBox.expand(
                                        key: ValueKey((
                                          'art',
                                          song!.artPath,
                                          settings.appBlurStyle,
                                        )),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            // Fixed: Player blur is a Now Playing
                                            // setting and must not change Home.
                                            if (settings.appBlurStyle ==
                                                ArtBlurStyle.classic)
                                              BlurredBackgroundArt(
                                                song: song,
                                                sigma: AppDefaults
                                                    .playerBlurIntensity,
                                              )
                                            else
                                              ArtBlurBackground(
                                                song: song,
                                                style: settings.appBlurStyle,
                                              ),
                                            // Dark overlay
                                            ColoredBox(
                                              color: Colors.black.withValues(
                                                alpha: activeDarkness,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : settings.animateBackgroundGradient
                                    // Animated Background: the player's flowing
                                    // gradient, with the same per-screen darkness
                                    // sliders as its darkness layer.
                                    ? SizedBox.expand(
                                        key: const ValueKey('animatedGradient'),
                                        child: AnimatedPlayerGradient(
                                          darkness: activeDarkness,
                                          pauseUnderPlayer: true,
                                        ),
                                      )
                                    : SizedBox.expand(
                                        key: const ValueKey('gradient'),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 600,
                                              ),
                                              curve: AppCurves.inOut,
                                              decoration: BoxDecoration(
                                                gradient: RadialGradient(
                                                  center: Alignment.topRight,
                                                  radius: 1.5,
                                                  colors: [
                                                    Theme.of(context)
                                                        .colorScheme
                                                        .primary
                                                        .withValues(
                                                          alpha: 0.18,
                                                        ),
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.surface,
                                                  ],
                                                  stops: const [0.0, 1.0],
                                                ),
                                              ),
                                            ),
                                            // Dark overlay - same per-screen darkness
                                            // sliders as the dynamic-art background, so
                                            // they aren't dead controls in gradient mode.
                                            ColoredBox(
                                              color: Colors.black.withValues(
                                                alpha: activeDarkness,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                            ),
                          ],

                          Positioned.fill(
                            // Not painted (and its tickers paused) while the Fluid
                            // Player covers the whole screen: Home's list, images and
                            // GIFs were still drawn under the opaque player every
                            // frame.
                            child: _HiddenUnderFluidPlayer(
                              progress: expandProgress,
                              enabled: settings.enableSlideGesture,
                              child: Navigator(
                                key: navigatorKey,
                                observers: [
                                  _navDepthObserver,
                                  _activityObserver,
                                ],
                                onGenerateRoute: (settings) {
                                  return PageRouteBuilder(
                                    pageBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                        ) =>
                                            // This page is built once, so it watches
                                            // the setting itself: a captured value
                                            // would keep the start-up tab set.
                                            Consumer(
                                              builder: (context, ref, _) =>
                                                  _buildTabStack(
                                                    ref.watch(
                                                      settingsProvider.select(
                                                        (s) =>
                                                            NavbarStyle.fromSetting(
                                                              s.navbarStyle,
                                                            ) ==
                                                            NavbarStyle.classic,
                                                      ),
                                                    ),
                                                  ),
                                            ),
                                    // The tab stack gets the same covered/uncovered parallax
                                    // as pushed pages, so popping back to it eases it in
                                    // instead of snapping it on in the last frame.
                                    transitionsBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          child,
                                        ) => _coveredTransition(
                                          secondaryAnimation,
                                          child,
                                        ),
                                  );
                                },
                              ),
                            ),
                          ),
                          // Backdrop behind the navbar - always present and faded with it
                          // (same duration) rather than popping in/out out of sync with it.
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: IgnorePointer(
                              child: AnimatedOpacity(
                                opacity:
                                    (_navAtRoot ||
                                        (song != null &&
                                            barStyle == MusicBarStyle.bare))
                                    ? 1.0
                                    : 0.0,
                                duration: AppDurations.medium1,
                                curve: AppCurves.inOut,
                                // Starts behind the mini player's middle and is
                                // near-solid under the tabs, which have no surface.
                                // The Classic Navbar keeps its old, taller fade.
                                child: Container(
                                  height: classicNavbar
                                      ? 180
                                      : barStyle == MusicBarStyle.bare
                                      ? navbarHeight + 90.0
                                      : navbarHeight +
                                            4.0 +
                                            musicBarHeight / 2 +
                                            8,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: classicNavbar
                                          ? [
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                alpha: 0.45,
                                              ),
                                              Colors.black.withValues(
                                                alpha: 0.8,
                                              ),
                                              Colors.black,
                                            ]
                                          : [
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                alpha: 0.95,
                                              ),
                                            ],
                                      stops: classicNavbar
                                          ? const [0.0, 0.35, 0.7, 1.0]
                                          : barStyle == MusicBarStyle.bare
                                          ? const [0.0, 0.50]
                                          : const [0.0, 0.61],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (settings.enableSlideGesture)
                    Positioned.fill(
                      // Not a Consumer watching the expand progress anymore: that
                      // rebuilt this whole stack, navbar included, on every frame
                      // of a Fluid Player drag. The ValueListenableBuilders inside
                      // only rerun the Positioned/Opacity wrappers that move.
                      child: Stack(
                        children: [
                          Positioned(
                            key: const ValueKey('navbar_slot'),
                            left: 0,
                            right: 0,
                            bottom: MediaQuery.of(context).viewInsets.bottom > 0
                                ? -150
                                : 0,
                            child: IgnorePointer(
                              ignoring: !_navAtRoot,
                              // Discrete show/hide only (tab root, keyboard). The
                              // Fluid Player's expand fade is applied directly
                              // below - feeding a per-frame value into this
                              // AnimatedOpacity restarted its 300ms tween every
                              // frame, so the navbar trailed the finger.
                              child: AnimatedOpacity(
                                opacity: !_navAtRoot
                                    ? 0.0
                                    : (MediaQuery.of(
                                                context,
                                              ).viewInsets.bottom >
                                              0
                                          ? 0.0
                                          : 1.0),
                                duration: AppDurations.medium2,
                                curve: AppCurves.inOut,
                                child: AnimatedSlide(
                                  // Offset is a fraction of the navbar's own
                                  // size - 1.2 clears it fully off-screen
                                  // (previously 0.4, only 40% of its own
                                  // height, which just moved it partway while
                                  // fading, on a different clock than the
                                  // mini player's reposition below).
                                  offset: _navAtRoot
                                      ? Offset.zero
                                      : const Offset(0, 1.2),
                                  duration: AppDurations.medium2,
                                  curve: AppCurves.inOut,
                                  // Only this thin wrapper reruns per expand
                                  // frame; the navbar itself is built once.
                                  child: ValueListenableBuilder<double>(
                                    valueListenable: expandProgress,
                                    builder: (context, progress, child) {
                                      return Opacity(
                                        opacity: (1.0 - progress * 3.0).clamp(
                                          0.0,
                                          1.0,
                                        ),
                                        child: Transform.translate(
                                          offset: Offset(0.0, progress * 110.0),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: _navbar(
                                      rootItem,
                                      navTabs,
                                      navbarStyle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          if (song != null && !showSupportUsSheet)
                            // A fixed full-screen slot: the Fluid Player lays its panel out
                            // itself (fluid_player_motion.dart), so nothing here changes per
                            // frame. Only the resting gap's *target* is passed down; the bar
                            // animates it (same 300ms easeInOut as the navbar) without this
                            // host rebuilding it every frame.
                            Positioned.fill(
                              key: const ValueKey('music_bar_slot'),
                              child: Offstage(
                                // Hidden, not unmounted, while the keyboard is up, so the
                                // expanded player it keeps warm survives a search.
                                offstage:
                                    MediaQuery.of(context).viewInsets.bottom >
                                    0,
                                child: PremiumMusicBar(
                                  key: const ValueKey('music_bar'),
                                  restingBottom: _navAtRoot
                                      ? (navbarHeight + 4.0)
                                      : (16.0 +
                                            MediaQuery.of(
                                              context,
                                            ).padding.bottom),
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  else ...[
                    // Mini player and navbar each get their own AnimatedPositioned,
                    // on the same duration/curve, instead of both being stacked in
                    // one Column that an AnimatedSwitcher resized abruptly. That
                    // old version only animated *opacity* (AnimatedSwitcher doesn't
                    // animate its own layout box's size) while the Column's actual
                    // height snapped to the new value the instant the switch
                    // resolved - since the whole block was pinned by `bottom: 0`,
                    // that snap yanked the mini player to its new position in one
                    // frame. Now the navbar genuinely slides fully off-screen and
                    // the mini player genuinely slides down into the spot it
                    // vacates, in lockstep.
                    if (song != null && !showSupportUsSheet)
                      AnimatedPositioned(
                        // Keyed so the conditional `if` above never makes this
                        // slot's element get reused-by-index for the always-
                        // present navbar slot below when it disappears (that
                        // index shuffle was corrupting the navbar's own
                        // AnimatedPositioned - it would resume its animation from
                        // this widget's last position instead of its own,
                        // producing a visible pop on dismiss).
                        key: const ValueKey('music_bar_slot'),
                        duration: AppDurations.medium2,
                        curve: AppCurves.inOut,
                        left: 0,
                        right: 0,
                        bottom: MediaQuery.of(context).viewInsets.bottom > 0
                            ? -150
                            : (_navAtRoot
                                  ? navbarHeight + 4.0
                                  : 16.0 +
                                        MediaQuery.of(context).padding.bottom),
                        child: AnimatedOpacity(
                          opacity: MediaQuery.of(context).viewInsets.bottom > 0
                              ? 0.0
                              : 1.0,
                          duration: AppDurations.short4,
                          child: const PremiumMusicBar(
                            key: ValueKey('music_bar'),
                          ),
                        ),
                      ),
                    AnimatedPositioned(
                      key: const ValueKey('navbar_slot'),
                      duration: AppDurations.medium2,
                      curve: AppCurves.inOut,
                      left: 0,
                      right: 0,
                      bottom: MediaQuery.of(context).viewInsets.bottom > 0
                          ? -150
                          : (_navAtRoot ? 0 : -navbarHeight),
                      child: IgnorePointer(
                        ignoring: !_navAtRoot,
                        child: AnimatedOpacity(
                          opacity: MediaQuery.of(context).viewInsets.bottom > 0
                              ? 0.0
                              : (_navAtRoot ? 1.0 : 0.0),
                          duration: AppDurations.short4,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: AppSpacing.s4),
                              _navbar(rootItem, navTabs, navbarStyle),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How a page moves while another page covers it (push) or uncovers it
  /// (pop). The push keeps its original curve. On pop the page waits out
  /// the first 40% - while the leaving page and its backdrop clear - then
  /// decelerates back into place.
  static Widget _coveredTransition(
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final covered = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppCurves.exit,
      reverseCurve: const Interval(0.0, 0.6, curve: AppCurves.exit),
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: Motion.reduced ? Offset.zero : const Offset(-0.06, 0),
      ).animate(covered),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0).animate(covered),
        child: child,
      ),
    );
  }

  /// Names the routes pushed from appNavigationProvider's history, so Back
  /// can tell them from screens pushed straight onto the Navigator.
  static const _navHistoryRoute = 'nav-history';

  Route _createPremiumRoute(Widget page) {
    // System animations off: a short plain crossfade, no slide.
    if (Motion.reduced) {
      return PageRouteBuilder(
        settings: const RouteSettings(name: _navHistoryRoute),
        opaque: true,
        transitionDuration: AppDurations.short2,
        reverseTransitionDuration: AppDurations.short2,
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      );
    }
    return PageRouteBuilder(
      settings: const RouteSettings(name: _navHistoryRoute),
      opaque: true,
      transitionDuration: AppDurations.medium2,
      reverseTransitionDuration: AppDurations.medium3,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final enter = CurvedAnimation(
          parent: animation,
          curve: AppCurves.standard,
        );
        // Forward curves are unchanged. Reverse used to keep the solid
        // backdrop until the route was removed: the page faded out onto
        // near-black and the screen below snapped in on the last frame (the
        // "black flash"). Now on pop the backdrop clears in the first half,
        // the content fades out a little behind it, and the page below
        // eases in (see _coveredTransition).
        final backdrop = CurvedAnimation(
          parent: animation,
          curve: const Threshold(0.0),
          reverseCurve: const Interval(0.5, 1.0, curve: AppCurves.easeOut),
        );
        final content = CurvedAnimation(
          parent: animation,
          curve: AppCurves.standard,
          reverseCurve: const Interval(0.4, 1.0, curve: AppCurves.easeOut),
        );
        return Stack(
          children: [
            Positioned.fill(
              child: FadeTransition(
                opacity: backdrop,
                child: ColoredBox(color: Theme.of(context).colorScheme.surface),
              ),
            ),
            SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0),
                end: Offset.zero,
              ).animate(enter),
              child: FadeTransition(
                opacity: content,
                child: _coveredTransition(secondaryAnimation, child),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Hides [child] - no paint, tickers paused - while the Fluid Player is
/// fully open over it. Layout and state are kept, so collapsing shows it
/// again on the next frame.
/// Depth for [RecedingPage] when the player doesn't slide open.
final ValueNotifier<double> _noDepth = ValueNotifier(0);

class _HiddenUnderFluidPlayer extends StatelessWidget {
  const _HiddenUnderFluidPlayer({
    required this.progress,
    required this.enabled,
    required this.child,
  });

  final ValueNotifier<double> progress;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, p, child) {
        final bool covered = p >= kFluidHandoff;
        return Offstage(
          offstage: covered,
          child: TickerMode(enabled: !covered, child: child!),
        );
      },
      child: child,
    );
  }
}

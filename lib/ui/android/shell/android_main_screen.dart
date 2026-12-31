import 'dart:ui' show ImageFilter;
import 'package:looper_player/ui/android/player/expanded/visualizer_full_screen.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'package:looper_player/features/settings/domain/app_defaults.dart';
import 'package:looper_player/core/utils/activity_log.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/core/motion/tab_jelly.dart';
import 'package:looper_player/ui/welcome/setup_exit_transition.dart';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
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
import 'package:looper_player/features/settings/domain/nav_tab_order.dart';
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
import 'package:package_info_plus/package_info_plus.dart';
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
/// The root tabs, in fixed stack order (so reordering the navbar never
/// unmounts or recreates a tab's state).
const _rootTabs = defaultRootNavTabs;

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
  // The nested Navigator gets no HeroController from MaterialApp.
  final _heroController = HeroController();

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
  // stutter. _tabFadeController drives the navbar-tap switch by hand instead:
  // a jelly slide (tab_jelly.dart), or a plain crossfade with reduced motion.
  late final AnimationController _tabFadeController;
  int _currentTabIndex = 0;
  int? _previousTabIndex;

  // Interactive horizontal swipe state (when swipeToSwitchTabs is enabled).
  // Driven by an unbounded AnimationController + SpringSimulation and a
  // ValueNotifier so dragging and settling preserve finger velocity at 120Hz
  // without rebuilding AndroidMainScreen.
  late final AnimationController _swipeSettleController;
  final ValueNotifier<double> _swipeFraction = ValueNotifier<double>(0.0);
  late final List<ValueNotifier<double>> _tabDepths = List.generate(
    _rootTabs.length,
    (_) => ValueNotifier<double>(0.0),
  );
  bool _isSwipingTabs = false;
  int? _swipeTargetRootIndex;
  int? _swipeCommitTargetRootIndex;

  // The swiped pages' jelly: follows the finger, then wobbles on by itself
  // after the swipe is over. The current tab stretches from the edge at
  // _swipeAnchor (-1 left, 1 right), the other one from the opposite edge.
  late final AnimationController _swipeStretch;
  double _swipeAnchor = 1.0;

  // Landing on another tab: as quick, but runs about 1.5 % past, like a tap.
  static final SpringDescription _swipeLandSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 420, ratio: 0.8);

  static const SpringDescription _swipeSpring = SpringDescription(
    mass: 1.0,
    stiffness: 420.0,
    damping: 41.0, // Critically damped: fast, 120Hz-smooth, zero overshoot.
  );

  // Outgoing tab: fades 1->0 smoothly over the first 65% so it overlaps
  // cleanly with the incoming tab without a mid-transition dark flash.
  static final CurveTween _tabFadeOutCurve = CurveTween(
    curve: AppCurves.emphasized,
  );
  static final TweenSequence<double> _tabFadeOutOpacity =
      TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 0.0).chain(_tabFadeOutCurve),
          weight: 13 / 20,
        ),
        TweenSequenceItem(tween: ConstantTween(0.0), weight: 7 / 20),
      ]);

  // Incoming tab: starts fading in immediately with an emphasized ease-out so
  // tap switches never dip to blank.
  static final CurveTween _tabFadeInCurve = CurveTween(
    curve: AppCurves.emphasized,
  );
  static final TweenSequence<double> _tabFadeInOpacity = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 0.0, end: 1.0).chain(_tabFadeInCurve),
      weight: 1,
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
          duration: kTabJellyDuration,
          value: 1.0,
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _previousTabIndex = null;
          }
        });
    _swipeStretch = AnimationController.unbounded(vsync: this, value: 0);
    _swipeSettleController = AnimationController.unbounded(vsync: this)
      ..addListener(() {
        _swipeFraction.value = _swipeSettleController.value;
        _syncTabDepths();
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _finalizeSwipeSettle();
        }
      });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(settingsProvider.notifier).initialization;
      _maybeShowSupportPrompt();
    });
  }

  bool _supportPromptPending = false;

  /// Opens the support sheet on first launch and then on SupportPrompt's
  /// 3 / 5 / 7-day schedule, or one of [SupportMoments] when it is due.
  Future<void> _maybeShowSupportPrompt() async {
    if (_supportPromptPending) return;
    _supportPromptPending = true;
    try {
      final allowInternet = ref.read(settingsProvider).enableInternet;
      final remoteMessage = await RemoteMessagePrompt.checkDue(
        allowInternet: allowInternet,
      );
      int? age;
      var askEnjoying = false;
      var supportSchedule = SupportSchedule.skip;
      if (remoteMessage == null) {
        // One a day; a missed one is still due tomorrow.
        if (await SupportMoments.hadSheetToday()) return;
        final installed = (await PackageInfo.fromPlatform()).installTime;
        age = await SupportMoments.dueAge(installed: installed);
        askEnjoying =
            age == null &&
            await SupportMoments.isEnjoyDue(installed: installed);
        if (age == null && !askEnjoying) {
          supportSchedule = await SupportPrompt.checkDue(
            allowInternet: allowInternet,
          );
          if (!supportSchedule.shouldShow) return;
        }
      }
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
      } else if (age != null) {
        await showLooperAgeSheet(context, ref, months: age);
      } else if (askEnjoying) {
        await showEnjoyingSheet(context, ref);
      } else {
        await showSupportUsSheet(context, ref, schedule: supportSchedule);
      }
    } finally {
      _supportPromptPending = false;
    }
  }

  void _syncTabDepths() {
    if (!_isSwipingTabs || (mounted && Motion.reducedOf(context))) {
      for (final depth in _tabDepths) {
        if (depth.value != 0.0) depth.value = 0.0;
      }
      return;
    }
    final double progress = _swipeFraction.value.abs().clamp(0.0, 1.0);
    for (int i = 0; i < _tabDepths.length; i++) {
      if (i == _currentTabIndex) {
        _tabDepths[i].value = progress;
      } else if (i == _swipeTargetRootIndex) {
        _tabDepths[i].value = 1.0 - progress;
      } else if (_tabDepths[i].value != 0.0) {
        _tabDepths[i].value = 0.0;
      }
    }
  }

  void _finalizeSwipeSettle() {
    final commitTarget = _swipeCommitTargetRootIndex;
    if (commitTarget != null) {
      _currentTabIndex = commitTarget;
      _swipeAnchor = -_swipeAnchor; // The page that came in is current now.
      _previousTabIndex = null;
    }
    _isSwipingTabs = false;
    _swipeTargetRootIndex = null;
    _swipeCommitTargetRootIndex = null;
    _swipeFraction.value = 0.0;
    _syncTabDepths();
    if (commitTarget != null && mounted) {
      ref.read(appNavigationProvider.notifier).setItem(_rootTabs[commitTarget]);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabFadeController.dispose();
    _swipeSettleController.dispose();
    _swipeStretch.dispose();
    _swipeFraction.dispose();
    for (final depth in _tabDepths) {
      depth.dispose();
    }
    _heroController.dispose();
    super.dispose();
  }

  /// Resolves the neighbor tab in [navTabs] for a swipe in [direction]
  /// (`-1` = swiping left to the next tab, `+1` = swiping right to previous).
  int? _swipeNeighborRootIndex(
    List<NavItem> navTabs,
    int direction, {
    required bool infinite,
  }) {
    final currentNav = _rootTabs[_currentTabIndex];
    final orderPos = navTabs.indexOf(currentNav);
    if (orderPos == -1 || navTabs.length <= 1) return null;
    final int nextPos = direction < 0 ? orderPos + 1 : orderPos - 1;
    if (nextPos >= 0 && nextPos < navTabs.length) {
      return _navItemTabIndex(navTabs[nextPos]);
    }
    if (!infinite) return null;
    final wrappedPos = nextPos < 0 ? navTabs.length - 1 : 0;
    return _navItemTabIndex(navTabs[wrappedPos]);
  }

  void _onTabHorizontalDragStart(DragStartDetails details) {
    if (!_navAtRoot || homeReorderCancel != null) {
      return;
    }
    // Ensure any in-flight tap fade is settled before starting a swipe.
    if (_tabFadeController.isAnimating) {
      _tabFadeController.value = 1.0;
      _previousTabIndex = null;
    }
    // Catch mid-flight settle animations so rapid consecutive flicks feel instant.
    if (_swipeSettleController.isAnimating) {
      _swipeSettleController.stop();
      _finalizeSwipeSettle();
    }
    _isSwipingTabs = true;
    _swipeTargetRootIndex = null;
    _swipeCommitTargetRootIndex = null;
    _swipeFraction.value = 0.0;
  }

  void _onTabHorizontalDragUpdate(
    DragUpdateDetails details,
    List<NavItem> navTabs,
    bool infinite,
  ) {
    if (!_isSwipingTabs) return;
    final width = MediaQuery.sizeOf(context).width;
    if (width <= 0) return;
    final delta = (details.primaryDelta ?? 0.0) / width;
    final current = _swipeFraction.value;
    double next = (current + delta).clamp(-1.0, 1.0);
    final int direction = next < 0 ? -1 : 1;
    final target = next == 0.0
        ? null
        : _swipeNeighborRootIndex(navTabs, direction, infinite: infinite);
    if (target == null) {
      // Progressive rubber-band resistance at non-infinite edges.
      final resistance = (1.0 - (current.abs() / 0.14)).clamp(0.15, 1.0);
      next = (current + delta * 0.35 * resistance).clamp(-0.14, 0.14);
    }
    _swipeTargetRootIndex = target;
    if (next != 0.0) _swipeAnchor = next < 0 ? 1.0 : -1.0;
    _swipeStretch.value = swipeJelly(next.abs());
    _swipeFraction.value = next;
    _syncTabDepths();
  }

  void _onTabHorizontalDragEnd(
    DragEndDetails details,
    List<NavItem> navTabs,
    bool infinite,
  ) {
    if (!_isSwipingTabs) return;
    final velocity = details.primaryVelocity ?? 0.0;
    final fraction = _swipeFraction.value;
    int? commitDirection;
    if (velocity.abs() > 250) {
      final int velDir = velocity < 0 ? -1 : 1;
      // If the user already dragged a neighbor >8% onto screen and flicks back
      // in the opposite direction, treat it as a cancel back to current tab.
      if (fraction.abs() > 0.08 && velDir != (fraction < 0 ? -1 : 1)) {
        commitDirection = null;
      } else {
        commitDirection = velDir;
      }
    } else if (fraction.abs() > 0.22) {
      commitDirection = fraction < 0 ? -1 : 1;
    }
    final target = commitDirection == null
        ? null
        : _swipeNeighborRootIndex(navTabs, commitDirection, infinite: infinite);
    final double endFraction = target != null
        ? commitDirection!.toDouble()
        : 0.0;
    if (target != null) {
      _swipeTargetRootIndex = target;
      _swipeAnchor = -endFraction;
      AppHaptics.tick();
      FocusManager.instance.primaryFocus?.unfocus();
    }
    final width = MediaQuery.sizeOf(context).width;
    final double normalizedVel = width > 0
        ? (velocity / width).clamp(-6.0, 6.0)
        : 0.0;
    _swipeCommitTargetRootIndex = target;
    _swipeSettleController.animateWith(
      SpringSimulation(
        target != null ? _swipeLandSpring : _swipeSpring,
        fraction,
        endFraction,
        normalizedVel,
      ),
    );
    _swipeStretch.animateWith(
      swipeJellySettle(_swipeStretch.value, kick: target != null),
    );
  }

  void _onTabHorizontalDragCancel() {
    if (!_isSwipingTabs) return;
    _swipeCommitTargetRootIndex = null;
    _swipeSettleController.animateWith(
      SpringSimulation(_swipeSpring, _swipeFraction.value, 0.0, 0.0),
    );
    _swipeStretch.animateWith(
      swipeJellySettle(_swipeStretch.value, kick: false),
    );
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
      NavbarStyle.classic => ClassicNavbar(
        currentIndex: index,
        onTap: onTap,
        tabs: tabs,
      ),
      NavbarStyle.capsule => CapsuleNavbar(
        currentIndex: index,
        onTap: onTap,
        tabs: tabs,
      ),
      NavbarStyle.minimal => MinimalNavbar(
        currentIndex: index,
        onTap: onTap,
        tabs: tabs,
      ),
      NavbarStyle.premium => PremiumNavbar(
        currentIndex: index,
        onTap: onTap,
        tabs: tabs,
      ),
      NavbarStyle.dock => DockNavbar(
        currentIndex: index,
        onTap: onTap,
        tabs: tabs,
      ),
    };
  }

  Widget _buildTabStack(
    bool classic,
    List<NavItem> navTabs, {
    required bool swipeEnabled,
    required bool infiniteSwipe,
  }) {
    final tabs = _tabsFor(classic);
    final stack = AnimatedBuilder(
      animation: Listenable.merge([
        _tabFadeController,
        _swipeFraction,
        _swipeStretch,
      ]),
      builder: (context, _) {
        final double t = _tabFadeController.value;
        final double width = MediaQuery.sizeOf(context).width;
        final double fraction = _swipeFraction.value;
        final double progress = fraction.abs().clamp(0.0, 1.0);
        final bool swiping = _isSwipingTabs;
        final bool reducedMotion = Motion.reducedOf(context);
        const double pageGap = 16.0;
        final double stride = width + pageGap;
        final jelly = tabJelly(t);
        // Slides the way the tapped tab lies in the navbar.
        final previousTab = _previousTabIndex;
        final double tapDir =
            previousTab != null &&
                navTabs.indexOf(_rootTabs[_currentTabIndex]) <
                    navTabs.indexOf(_rootTabs[previousTab])
            ? -1.0
            : 1.0;

        return Stack(
          children: List.generate(tabs.length, (i) {
            final bool isCurrent = i == _currentTabIndex;
            final bool isPrevious =
                !swiping && t < 1.0 && i == _previousTabIndex;
            final bool isSwipeTarget = swiping && i == _swipeTargetRootIndex;
            final bool participates = isCurrent || isPrevious || isSwipeTarget;

            final double opacity;
            double stretch = 0.0;
            Alignment stretchFrom = Alignment.center;
            final double dx;
            if (swiping) {
              if (reducedMotion) {
                dx = 0.0;
                opacity = isCurrent
                    ? (1.0 - progress)
                    : (isSwipeTarget ? progress : 0.0);
              } else if (isCurrent) {
                // Keep opacity at 1.0 during swipe so Flutter never allocates
                // an offscreen saveLayer per frame; RecedingPage handles the
                // card zoom, rounded corners, dim, and ui.Image freeze.
                dx = fraction * stride;
                opacity = 1.0;
              } else if (isSwipeTarget) {
                final double offsetSign = fraction < 0 ? 1.0 : -1.0;
                dx = (fraction + offsetSign) * stride;
                opacity = 1.0;
              } else {
                dx = 0.0;
                opacity = 0.0;
              }
            } else if (reducedMotion || !jellyPlayer.value) {
              opacity = isCurrent
                  ? _tabFadeInOpacity.transform(t)
                  : (isPrevious ? _tabFadeOutOpacity.transform(t) : 0.0);
              dx = 0.0;
            } else {
              opacity = participates ? 1.0 : 0.0;
              dx = isCurrent
                  ? (1.0 - jelly.travel) * tapDir * stride
                  : (isPrevious ? -jelly.travel * tapDir * stride : 0.0);
              if (participates) {
                stretch = jelly.stretch;
                // Both pages stretch away from the seam between them, so
                // they never overlap (they have no background of their own).
                stretchFrom = Alignment(isCurrent ? -tapDir : tapDir, 0);
              }
            }
            // A swipe's jelly outlives the swipe; a tap stops it.
            if (!reducedMotion &&
                _swipeStretch.value != 0.0 &&
                (isCurrent || isSwipeTarget)) {
              stretch = _swipeStretch.value;
              stretchFrom = Alignment(
                isCurrent ? _swipeAnchor : -_swipeAnchor,
                0,
              );
            }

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
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(dx, 0),
                    child: Transform.scale(
                      scaleX: 1.0 + stretch,
                      scaleY: 1.0 - stretch * 0.4,
                      alignment: stretchFrom,
                      child: IgnorePointer(
                        ignoring: !isCurrent || swiping,
                        child: RecedingPage(
                          depth: _tabDepths[i],
                          curve: AppCurves.inOutCubic,
                          backdropColor: null,
                          alignment: Alignment.center,
                          // Live again for the last wobbles: a frozen page
                          // can't be tapped or scrolled.
                          forceFreeze:
                              !swiping &&
                              _tabFadeController.isAnimating &&
                              t < 0.5 &&
                              opacity > 0.0,
                          child: tabs[i],
                        ),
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

    if (!swipeEnabled) return stack;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _onTabHorizontalDragStart,
      onHorizontalDragUpdate: (d) =>
          _onTabHorizontalDragUpdate(d, navTabs, infiniteSwipe),
      onHorizontalDragEnd: (d) =>
          _onTabHorizontalDragEnd(d, navTabs, infiniteSwipe),
      onHorizontalDragCancel: _onTabHorizontalDragCancel,
      child: stack,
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
    final navTabs = resolveNavTabs(
      ref.watch(settingsProvider.select((s) => s.navTabOrder)),
      classic: classicNavbar,
    );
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
      if (_swipeSettleController.isAnimating || _isSwipingTabs) {
        _swipeSettleController.stop();
        _isSwipingTabs = false;
        _swipeTargetRootIndex = null;
        _swipeCommitTargetRootIndex = null;
        _swipeFraction.value = 0.0;
        _syncTabDepths();
      }
      _swipeStretch.value = 0.0;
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
            CategoryDetailWrapper(
              title: context.l10n.playlists,
              child: const PlaylistView(),
            ),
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
              heroTag: next.collectionHeroTag,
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
            CategoryDetailWrapper(
              title: context.l10n.favorites,
              child: const FavoritesView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.albums) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            CategoryDetailWrapper(
              title: context.l10n.albums,
              child: const AlbumsGridView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.artists) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            CategoryDetailWrapper(
              title: context.l10n.artists,
              child: const ArtistsGridView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.genres) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            CategoryDetailWrapper(
              title: context.l10n.genres,
              child: const GenresGridView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.folders) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            CategoryDetailWrapper(
              title: context.l10n.folders,
              child: const FoldersListView(),
            ),
          ),
        );
      } else if (isForward && next.activeItem == NavItem.queue) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            CategoryDetailWrapper(
              title: context.l10n.queue,
              child: const QueueView(),
            ),
          ),
        );
      } else if (isForward &&
          (next.activeItem == NavItem.history ||
              next.activeItem == NavItem.recentlyPlayed)) {
        navigatorKey.currentState?.push(
          _createPremiumRoute(
            CategoryDetailWrapper(
              title: context.l10n.recentlyPlayed,
              child: const RecentlyPlayedView(),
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
    if (song == null &&
        settings.enableSlideGesture &&
        expandProgress.value != 0.0) {
      // The song was cleared under the open player (by another Connect
      // device). The music bar below goes away with it, so it can't close
      // itself: left at 1, this kept the page hidden, a black screen.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ref.read(playbackProvider).currentSong == null) {
          expandProgress.value = 0.0;
        }
      });
    }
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
        MediaQuery.viewPaddingOf(context).bottom;

    final baseTheme = Theme.of(context);
    // Use viewPadding (physical system bar inset), not padding: padding.bottom
    // collapses to 0 mid-keyboard-animation, which jumped navbarHeight,
    // snackBarInset, and the mini bar's restingBottom on every keyboard frame.
    final double systemBottom = MediaQuery.viewPaddingOf(context).bottom;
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

          // 0. The full-screen visualizer goes back to the player.
          if (ref.read(visualizerFullScreenProvider).isOn) {
            _lastBackPressTime = null;
            ref.read(visualizerFullScreenProvider.notifier).exit();
            return;
          }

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
                          // Dynamic Background / Gradient Layer (kept as one
                          // fixed Stack slot so toggling Dark <-> Blur/Gradient
                          // doesn't shift the Navigator and navbar siblings).
                          Positioned.fill(
                            child:
                                (settings.enableDynamicTheming ||
                                    settings.keepBackgroundGradient)
                                ? Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      // One switcher for art and gradient, so going between a
                                      // song with a cover and one without fades instead of cutting.
                                      Positioned.fill(
                                        child: AnimatedSwitcher(
                                          duration: AppDurations.extraLong2,
                                          transitionBuilder:
                                              frozenFadeTransition,
                                          child:
                                              song?.artPath != null &&
                                                  settings.enableDynamicTheming
                                              ? SizedBox.expand(
                                                  key: ValueKey((
                                                    'art',
                                                    song!.artPath,
                                                    settings.appBlurStyle,
                                                  )),
                                                  child:
                                                      settings.appBlurStyle ==
                                                          ArtBlurStyle.classic
                                                      ? BlurredBackgroundArt(
                                                          song: song,
                                                          sigma: AppDefaults
                                                              .playerBlurIntensity,
                                                        )
                                                      : ArtBlurBackground(
                                                          song: song,
                                                          style: settings
                                                              .appBlurStyle,
                                                        ),
                                                )
                                              : settings
                                                    .animateBackgroundGradient
                                              // Animated Background: the player's flowing
                                              // gradient; darkness is applied once above.
                                              ? const SizedBox.expand(
                                                  key: ValueKey(
                                                    'animatedGradient',
                                                  ),
                                                  child: AnimatedPlayerGradient(
                                                    darkness: 0,
                                                    pauseUnderPlayer: true,
                                                  ),
                                                )
                                              : SizedBox.expand(
                                                  key: const ValueKey(
                                                    'gradient',
                                                  ),
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 600,
                                                    ),
                                                    curve: AppCurves.inOut,
                                                    decoration: BoxDecoration(
                                                      gradient: RadialGradient(
                                                        center:
                                                            Alignment.topRight,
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
                                                ),
                                        ),
                                      ),
                                      Positioned.fill(
                                        child: _buildDarknessOverlay((
                                          home: settings.homeDarkness,
                                          songs: settings.songsDarkness,
                                          library: settings.libraryDarkness,
                                        )),
                                      ),
                                    ],
                                  )
                                : const SizedBox.shrink(),
                          ),

                          Positioned.fill(
                            // Not painted (and its tickers paused) while the Fluid
                            // Player covers the whole screen: Home's list, images and
                            // GIFs were still drawn under the opaque player every
                            // frame.
                            child: _HiddenUnderFluidPlayer(
                              progress: expandProgress,
                              enabled: settings.enableSlideGesture,
                              child: HeroControllerScope(
                                controller: _heroController,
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
                                                builder: (context, ref, _) {
                                                  final s = ref.watch(
                                                    settingsProvider.select(
                                                      (s) => (
                                                        classic:
                                                            NavbarStyle.fromSetting(
                                                              s.navbarStyle,
                                                            ) ==
                                                            NavbarStyle.classic,
                                                        order: s.navTabOrder,
                                                        swipe:
                                                            s.swipeToSwitchTabs,
                                                        infinite:
                                                            s.infiniteTabSwipe,
                                                      ),
                                                    ),
                                                  );
                                                  return _buildTabStack(
                                                    s.classic,
                                                    resolveNavTabs(
                                                      s.order,
                                                      classic: s.classic,
                                                    ),
                                                    swipeEnabled: s.swipe,
                                                    infiniteSwipe: s.infinite,
                                                  );
                                                },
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
                                          ) => coveredTransition(
                                            secondaryAnimation,
                                            child,
                                          ),
                                    );
                                  },
                                ),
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
                                child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                    // Premium has no box of its own to blur:
                                    // blur the page up to the music bar's
                                    // bottom edge, under the black fade.
                                    if (navbarStyle == NavbarStyle.premium &&
                                        _navAtRoot)
                                      Consumer(
                                        builder: (context, ref, _) {
                                          final (blur, sigma) = ref.watch(
                                            settingsProvider.select(
                                              (s) => (
                                                s.navbarShouldBlur,
                                                s.navbarBlurSigma,
                                              ),
                                            ),
                                          );
                                          if (!blur) {
                                            return const SizedBox.shrink();
                                          }
                                          return ClipRect(
                                            child: BackdropFilter(
                                              filter: ImageFilter.blur(
                                                sigmaX: sigma,
                                                sigmaY: sigma,
                                              ),
                                              child: SizedBox(
                                                width: double.infinity,
                                                height: navbarHeight + 4.0,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    Container(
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
                                  ],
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
                          // Isolate viewInsets in _KeyboardOpenBuilder so the
                          // keyboard's 60-120Hz animation never rebuilds
                          // AndroidMainScreen, the blurred background, or the
                          // tabs on every frame.
                          _KeyboardOpenBuilder(
                            key: const ValueKey('navbar_slot'),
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
                              child: _navbar(rootItem, navTabs, navbarStyle),
                            ),
                            builder: (context, keyboardOpen, navbar) {
                              final bool showNavbar =
                                  _navAtRoot && !keyboardOpen;
                              return Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: IgnorePointer(
                                  ignoring: !showNavbar,
                                  // Discrete show/hide only (tab root, keyboard).
                                  // Slides and fades smoothly instead of snapping
                                  // bottom to -150 in one frame.
                                  child: AnimatedOpacity(
                                    opacity: showNavbar ? 1.0 : 0.0,
                                    duration: AppDurations.medium2,
                                    curve: AppCurves.inOut,
                                    child: AnimatedSlide(
                                      offset: showNavbar
                                          ? Offset.zero
                                          : const Offset(0, 1.2),
                                      duration: AppDurations.medium2,
                                      curve: AppCurves.inOut,
                                      child: navbar,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          if (song != null && !showSupportUsSheet)
                            // A fixed full-screen slot: the Fluid Player lays its panel out
                            // itself (fluid_player_motion.dart), so nothing here changes per
                            // frame. Only the resting gap's *target* is passed down; the bar
                            // animates it (same 300ms easeInOut as the navbar) without this
                            // host rebuilding it every frame.
                            _KeyboardOpenBuilder(
                              key: const ValueKey('music_bar_slot'),
                              child: PremiumMusicBar(
                                key: const ValueKey('music_bar'),
                                restingBottom: _navAtRoot
                                    ? (navbarHeight + 4.0)
                                    : (16.0 + systemBottom),
                              ),
                              builder: (context, keyboardOpen, bar) => Positioned.fill(
                                child: Offstage(
                                  // Hidden, not unmounted, while the keyboard is up, so the
                                  // expanded player it keeps warm survives a search.
                                  offstage: keyboardOpen,
                                  child: bar,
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
                      _KeyboardOpenBuilder(
                        // Keyed so the conditional `if` above never makes this
                        // slot's element get reused-by-index for the always-
                        // present navbar slot below when it disappears.
                        key: const ValueKey('music_bar_slot'),
                        child: const PremiumMusicBar(
                          key: ValueKey('music_bar'),
                        ),
                        builder: (context, keyboardOpen, bar) =>
                            AnimatedPositioned(
                              duration: AppDurations.medium2,
                              curve: AppCurves.inOut,
                              left: 0,
                              right: 0,
                              bottom: keyboardOpen
                                  ? -150
                                  : (_navAtRoot
                                        ? navbarHeight + 4.0
                                        : 16.0 + systemBottom),
                              child: AnimatedOpacity(
                                opacity: keyboardOpen ? 0.0 : 1.0,
                                duration: AppDurations.short4,
                                child: bar,
                              ),
                            ),
                      ),
                    _KeyboardOpenBuilder(
                      key: const ValueKey('navbar_slot'),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(height: AppSpacing.s4),
                          _navbar(rootItem, navTabs, navbarStyle),
                        ],
                      ),
                      builder: (context, keyboardOpen, navbar) =>
                          AnimatedPositioned(
                            duration: AppDurations.medium2,
                            curve: AppCurves.inOut,
                            left: 0,
                            right: 0,
                            bottom: keyboardOpen
                                ? -150
                                : (_navAtRoot ? 0 : -navbarHeight),
                            child: IgnorePointer(
                              ignoring: !_navAtRoot || keyboardOpen,
                              child: AnimatedOpacity(
                                opacity: keyboardOpen
                                    ? 0.0
                                    : (_navAtRoot ? 1.0 : 0.0),
                                duration: AppDurations.short4,
                                child: navbar,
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

  double _darknessForTabIndex(
    int index,
    ({double home, double songs, double library}) darkness,
  ) {
    final double val = switch (index) {
      0 => darkness.home,
      1 => darkness.songs,
      2 => darkness.library,
      _ => 0.72,
    };
    return (val.isNaN ? 0.72 : val).clamp(0.0, 1.0);
  }

  Widget _buildDarknessOverlay(
    ({double home, double songs, double library}) darkness,
  ) {
    return AnimatedBuilder(
      animation: Listenable.merge([_tabFadeController, _swipeFraction]),
      builder: (context, _) {
        final double currentD = _darknessForTabIndex(
          _currentTabIndex,
          darkness,
        );
        final double alpha;
        if (_isSwipingTabs && _swipeTargetRootIndex != null) {
          final double targetD = _darknessForTabIndex(
            _swipeTargetRootIndex!,
            darkness,
          );
          final double progress = _swipeFraction.value.abs().clamp(0.0, 1.0);
          alpha = currentD + (targetD - currentD) * progress;
        } else if (_tabFadeController.isAnimating &&
            _previousTabIndex != null) {
          final double prevD = _darknessForTabIndex(
            _previousTabIndex!,
            darkness,
          );
          final double t = AppCurves.emphasized.transform(
            _tabFadeController.value,
          );
          alpha = prevD + (currentD - prevD) * t;
        } else {
          alpha = currentD;
        }
        return ColoredBox(color: Colors.black.withValues(alpha: alpha));
      },
    );
  }

  /// Names the routes pushed from appNavigationProvider's history, so Back
  /// can tell them from screens pushed straight onto the Navigator.
  static const _navHistoryRoute = 'nav-history';

  Route _createPremiumRoute(Widget page) =>
      drillRoute(page, settings: const RouteSettings(name: _navHistoryRoute));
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
        // Keep underlying tickers paused through the whole open/close flight
        // too: FrozenSnapshot displays a still capture while moving, so waking
        // tab animations at p = 0.999 only caused a frame-1 hitch on close.
        return Offstage(
          offstage: covered,
          child: TickerMode(enabled: p <= 0.01, child: child!),
        );
      },
      child: child,
    );
  }
}

/// Scopes `MediaQuery.viewInsetsOf` to a single slot so keyboard open/close
/// animation frames never rebuild `AndroidMainScreen`, its blurred background,
/// or the tab stack.
class _KeyboardOpenBuilder extends StatelessWidget {
  const _KeyboardOpenBuilder({
    super.key,
    required this.child,
    required this.builder,
  });

  final Widget child;
  final Widget Function(BuildContext context, bool keyboardOpen, Widget child)
  builder;

  @override
  Widget build(BuildContext context) =>
      builder(context, MediaQuery.viewInsetsOf(context).bottom > 0, child);
}

import 'package:flutter/services.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'dart:math' as math;

import 'dart:async';

import 'package:looper_player/features/settings/presentation/screens/settings_category_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/providers/player_expand_provider.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';

import 'android_expanded_player.dart';
import 'expressive_player_widgets.dart';
import 'styled_player_layout.dart';

import 'package:looper_player/core/motion/app_routes.dart';
import 'package:looper_player/core/motion/pause_when_offscreen.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';

/// Opens the full-screen Player Style picker.
void openPlayerStylePicker(BuildContext context) {
  Navigator.of(context, rootNavigator: true).push(
    fadeRoute<void>(
      const PlayerStylePickerScreen(),
      wrapInSheetBackdrop: false,
    ),
  );
}

/// Holding the artwork for ~3 s opens the style picker. A shorter hold
/// still runs [onLongPress] (on release, so the two never both fire).
class HoldForPlayerStyles extends StatefulWidget {
  final Widget child;
  final VoidCallback? onLongPress;
  const HoldForPlayerStyles({super.key, required this.child, this.onLongPress});

  @override
  State<HoldForPlayerStyles> createState() => _HoldForPlayerStylesState();
}

class _HoldForPlayerStylesState extends State<HoldForPlayerStyles> {
  Timer? _timer;

  void _start() {
    _timer?.cancel();
    AppHaptics.selection();
    // The long press itself starts after 500 ms (kLongPressTimeout), so 2.5 s
    // lands at ~3.0 s of hold.
    _timer = Timer(const Duration(milliseconds: 2500), () {
      _timer = null;
      if (!mounted) return;
      AppHaptics.success();
      openPlayerStylePicker(context);
    });
  }

  void _end() {
    final t = _timer;
    if (t == null) return; // Already opened the picker.
    t.cancel();
    _timer = null;
    if (widget.onLongPress != null) {
      AppHaptics.medium();
      widget.onLongPress!();
    }
  }

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPressStart: (_) => _start(),
    onLongPressEnd: (_) => _end(),
    onLongPressCancel: _cancel,
    child: widget.child,
  );
}

/// Figma "Linear Style" (devvlooper 2162:1582): swipe between live previews
/// of each player style; the check saves, back discards.
class PlayerStylePickerScreen extends ConsumerStatefulWidget {
  const PlayerStylePickerScreen({super.key});

  @override
  ConsumerState<PlayerStylePickerScreen> createState() =>
      _PlayerStylePickerScreenState();
}

class _PlayerStylePickerScreenState
    extends ConsumerState<PlayerStylePickerScreen> {
  static final _styles = PlayerLayoutStyle.values
      .where(
        (s) =>
            s.isListed && (UiUtils.isDesktop || s != PlayerLayoutStyle.studio),
      )
      .toList();
  // Figma: 270-wide cards with 30 gaps on a 402 frame.
  static const double _cardFraction = 270 / 402;
  static const double _gapFraction = 30 / 402;

  PageController? _pages;
  bool? _wasLandscape;
  late int _index;
  late final int _initialStyleIndex;
  final ValueNotifier<bool> _scrolling = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _initialStyleIndex = math.max(
      0,
      _styles.indexOf(
        PlayerLayoutStyle.fromSetting(
          ref.read(settingsProvider).playerStyle,
        ).listedAs,
      ),
    );
    _index = _initialStyleIndex;
  }

  PageController _controllerFor(bool isLandscape) {
    if (_pages == null || _wasLandscape != isLandscape) {
      final old = _pages;
      if (old != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      }
      _wasLandscape = isLandscape;
      _pages = PageController(
        initialPage: _index,
        viewportFraction: isLandscape ? 0.62 : (_cardFraction + _gapFraction),
      );
    }
    return _pages!;
  }

  @override
  void dispose() {
    _pages?.dispose();
    _scrolling.dispose();
    super.dispose();
  }

  String _name(AppLocalizations l10n, PlayerLayoutStyle s) => switch (s) {
    PlayerLayoutStyle.classic => l10n.playerStyleClassic,
    PlayerLayoutStyle.arc => l10n.playerStyleArc,
    PlayerLayoutStyle.card => l10n.playerStyleCard,
    PlayerLayoutStyle.disc => l10n.playerStyleDisc,
    PlayerLayoutStyle.asymmetric => l10n.playerStyleAsymmetric,
    PlayerLayoutStyle.fullbleed => l10n.playerStyleFullbleed,
    PlayerLayoutStyle.capsule => l10n.playerStyleCapsule,
    PlayerLayoutStyle.m3wavy => l10n.playerStyleM3Wavy,
    PlayerLayoutStyle.m3scallop => l10n.playerStyleM3Scallop,
    PlayerLayoutStyle.m3clover => l10n.playerStyleM3Clover,
    PlayerLayoutStyle.m3burst => l10n.playerStyleM3Burst,
    PlayerLayoutStyle.studio => l10n.playerStyleStudio,
    PlayerLayoutStyle.vista => l10n.playerStyleVista,
    PlayerLayoutStyle.immersive => l10n.playerStyleImmersive,
  };

  void _save() {
    AppHaptics.success();
    // Unmoved: keep the saved style, which may be listed under another name.
    if (_index != _initialStyleIndex) {
      ref
          .read(settingsProvider.notifier)
          .updatePlayerStyle(_styles[_index].name);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final reduced = Motion.reducedOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 240);
    final bool isLandscape = mq.size.width > mq.size.height;
    final PageController pages = _controllerFor(isLandscape);
    // Previews match the phone's current orientation & aspect ratio in real time.
    final Size frame = mq.size;

    final view = SheetBackdrop(
      child: Scaffold(
        backgroundColor: AppColors.grey08,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  isLandscape ? AppSpacing.s10 : AppSpacing.s16,
                  AppSpacing.s16,
                  0,
                ),
                child: Row(
                  children: [
                    _CircleButton(
                      icon: Icons.arrow_back_rounded,
                      label: l10n.back,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        l10n.playerStyleTitle(_name(l10n, _styles[_index])),
                        textAlign: TextAlign.center,
                        style: AppFonts.jostStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // Every nowPlaying option, in a sheet over the preview.
                    _CircleButton(
                      icon: Icons.more_vert_rounded,
                      label: l10n.settings,
                      onTap: () => showSettingsCategorySheet(
                        context,
                        categoryId: 'now_playing',
                        title: l10n.nowPlaying,
                        playerStyleOverride: _styles[_index].name,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isLandscape ? 12 : 32),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (n.depth == 0) {
                      if (n is ScrollStartNotification) {
                        _scrolling.value = true;
                      } else if (n is ScrollEndNotification) {
                        _scrolling.value = false;
                      }
                    }
                    return false;
                  },
                  child: PageView.builder(
                    key: ValueKey(isLandscape),
                    controller: pages,
                    itemCount: _styles.length,
                    onPageChanged: (i) {
                      AppHaptics.selection();
                      setState(() => _index = i);
                    },
                    itemBuilder: (context, i) {
                      final isSelected = i == _index;
                      final isAlreadySet = i == _initialStyleIndex;
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal:
                              mq.size.width *
                              (isLandscape ? 0.025 : _gapFraction / 2),
                        ),
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: frame.width / frame.height,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (_index != i) {
                                  AppHaptics.selection();
                                  pages.animateToPage(
                                    i,
                                    duration: AppDurations.medium2,
                                    curve: AppCurves.standard,
                                  );
                                }
                              },
                              child: AnimatedScale(
                                scale: isSelected || reduced ? 1.0 : 0.94,
                                duration: duration,
                                curve: AppCurves.standard,
                                child: AnimatedOpacity(
                                  opacity: isSelected || reduced ? 1.0 : 0.65,
                                  duration: duration,
                                  curve: AppCurves.standard,
                                  child: FreezeWhileMoving(
                                    moving: _scrolling,
                                    tickerEnabled: isSelected,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.xxl,
                                        ),
                                      ),
                                      foregroundDecoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.xxl,
                                        ),
                                        border: Border.all(
                                          color: isAlreadySet
                                              ? AppColors.grey88
                                              : Colors.transparent,
                                          width: 2.0,
                                        ),
                                      ),
                                      child: _StylePreview(
                                        style: _styles[i],
                                        frame: frame,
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
                ),
              ),
              SizedBox(height: isLandscape ? 10 : 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0; i < _styles.length; i++)
                    AnimatedContainer(
                      duration: duration,
                      curve: AppCurves.standard,
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s3,
                      ),
                      width: i == _index ? 16 : 8,
                      height: 4,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(AppRadius.xxs),
                      ),
                    ),
                ],
              ),
              SizedBox(height: isLandscape ? 8 : 16),
              FilledButton.icon(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(140, 44),
                ),
                icon: const Icon(Icons.check_rounded, size: 20),
                label: Text(
                  l10n.save,
                  style: AppFonts.jostStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: isLandscape ? 8 : 20),
            ],
          ),
        ),
      ),
    );
    if (!UiUtils.isDesktop) return view;
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent || !pages.hasClients) {
          return KeyEventResult.ignored;
        }
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).pop();
          return KeyEventResult.handled;
        }
        final delta = switch (event.logicalKey) {
          LogicalKeyboardKey.arrowLeft => -1,
          LogicalKeyboardKey.arrowRight => 1,
          _ => 0,
        };
        if (delta == 0) return KeyEventResult.ignored;
        final next = (_index + delta).clamp(0, _styles.length - 1).toInt();
        if (duration == Duration.zero) {
          pages.jumpToPage(next);
        } else {
          unawaited(
            pages.animateToPage(
              next,
              duration: duration,
              curve: AppCurves.standard,
            ),
          );
        }
        return KeyEventResult.handled;
      },
      child: view,
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _CircleButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: Colors.white.withValues(alpha: 0.08),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 40,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    ),
  );
}

/// The real player, playing the current song, drawn at full phone size and
/// scaled into the card. Non-interactive and isolated from the live player:
/// no Heroes, and its art rect / expand progress go to a private scope.
class _StylePreview extends StatelessWidget {
  final PlayerLayoutStyle style;
  final Size frame;
  const _StylePreview({required this.style, required this.frame});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xxl),
      child: FittedBox(
        child: SizedBox.fromSize(
          size: frame,
          child: MediaQuery(
            data: mq.copyWith(size: frame),
            child: ProviderScope(
              overrides: [
                previewPlayerStyleProvider.overrideWithValue(style.name),
                playerArtworkRectProvider.overrideWith(PlayerArtworkRect.new),
                playerExpandProgressProvider.overrideWith((ref) {
                  final n = ValueNotifier<double>(1.0);
                  ref.onDispose(n.dispose);
                  return n;
                }),
              ],
              child: HeroMode(
                enabled: false,
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: AndroidExpandedPlayer(previewStyle: style),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

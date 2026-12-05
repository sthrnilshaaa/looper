import 'package:flutter/material.dart';
import 'package:looper_player/features/settings/presentation/screens/settings_category_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';

import 'android_lyrics_screen.dart';
import 'lyrics_screen_style.dart';

import 'package:looper_player/core/motion/pause_when_offscreen.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';

/// Opens the full-screen Lyrics Style preview and selection screen.
void openLyricsStylePicker(BuildContext context) {
  Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      transitionDuration: AppDurations.medium2,
      reverseTransitionDuration: AppDurations.medium1,
      pageBuilder: (_, _, _) => const LyricsStylePickerScreen(),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

String lyricsStyleLabel(AppLocalizations l10n, LyricsScreenStyle s) =>
    switch (s) {
      LyricsScreenStyle.classic => l10n.lyricsStyleClassic,
      LyricsScreenStyle.arc => l10n.lyricsStyleArc,
      LyricsScreenStyle.spatial => l10n.lyricsStyleSpatial,
      LyricsScreenStyle.vinyl => l10n.lyricsStyleVinyl,
      LyricsScreenStyle.editorial => l10n.lyricsStyleEditorial,
      LyricsScreenStyle.karaoke => l10n.lyricsStyleKaraoke,
      LyricsScreenStyle.poster => l10n.lyricsStylePoster,
      LyricsScreenStyle.oled => l10n.lyricsStyleOled,
      LyricsScreenStyle.m3 => l10n.lyricsStyleM3,
      LyricsScreenStyle.timeline => l10n.lyricsStyleTimeline,
      LyricsScreenStyle.zen => l10n.lyricsStyleZen,
      LyricsScreenStyle.bigtype => l10n.lyricsStyleBigType,
    };

/// Swipe between live previews of each of the 12 lyrics screen styles;
/// the check saves, back discards.
class LyricsStylePickerScreen extends ConsumerStatefulWidget {
  const LyricsStylePickerScreen({super.key});

  @override
  ConsumerState<LyricsStylePickerScreen> createState() =>
      _LyricsStylePickerScreenState();
}

class _LyricsStylePickerScreenState
    extends ConsumerState<LyricsStylePickerScreen> {
  static const _styles = LyricsScreenStyle.values;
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
    _initialStyleIndex = LyricsScreenStyle.fromSetting(
      ref.read(settingsProvider).lyricsStyle,
    ).index;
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

  void _save() {
    AppHaptics.success();
    ref.read(settingsProvider.notifier).updateLyricsStyle(_styles[_index].name);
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
    final Size frame = mq.size;

    return SheetBackdrop(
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
                      l10n.lyricsStyleTitle(
                        lyricsStyleLabel(l10n, _styles[_index]),
                      ),
                      textAlign: TextAlign.center,
                      style: AppFonts.jostStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (isLandscape) ...[
                    _CircleButton(
                      icon: Icons.shuffle_rounded,
                      label: l10n.shuffleTitle,
                      onTap: () {
                        AppHaptics.selection();
                        ref
                            .read(lyricsLandscapeLayoutProvider.notifier)
                            .cycle();
                      },
                    ),
                    const SizedBox(width: AppSpacing.s8),
                  ],
                  // Every lyrics option, in a sheet over the preview.
                  _CircleButton(
                    icon: Icons.more_vert_rounded,
                    label: l10n.settings,
                    onTap: () => showSettingsCategorySheet(
                      context,
                      categoryId: 'lyrics',
                      title: l10n.lyrics,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: isLandscape ? 12 : 28),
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
                                  child: _LyricsStylePreview(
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

class _LyricsStylePreview extends StatelessWidget {
  final LyricsScreenStyle style;
  final Size frame;
  const _LyricsStylePreview({required this.style, required this.frame});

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
            child: HeroMode(
              enabled: false,
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AndroidLyricsScreen(previewStyle: style),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

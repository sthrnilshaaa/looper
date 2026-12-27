import 'dart:math' as math;

import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/core/utils/song_metadata.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/ui/widgets/common/song_artwork.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import '../../../../features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/ui/widgets/common/color_maper.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import '../../../android/player/equalizer/android_equalizer_screen.dart';
import '../premium_progress_bar.dart';
import 'equal_height_track_shape.dart';
import 'package:looper_player/core/theme/app_assets.dart';
import 'package:looper_player/ui/desktop/shell/desktop_panel.dart';
import 'package:looper_player/ui/desktop/equalizer/desktop_equalizer_dialog.dart';
import 'package:looper_player/features/connect/presentation/connect_device_picker.dart';
part 'bouncy_tap.dart';

class PlayerBar extends ConsumerWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(playbackProvider.select((s) => s.currentSong));
    if (song == null) {
      return Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: const ConnectDevicePickerButton(),
        ),
      );
    }

    return const _PremiumPlayerBar();
  }
}

class _PremiumPlayerBar extends ConsumerWidget {
  const _PremiumPlayerBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final song = ref.watch(playbackProvider.select((s) => s.currentSong));
    if (song == null) return const SizedBox.shrink();

    final isFavorite = ref.watch(
      playbackProvider.select((s) => s.currentSong?.isFavorite ?? false),
    );
    final isShuffle = ref.watch(playbackProvider.select((s) => s.isShuffle));
    final repeatMode = ref.watch(playbackProvider.select((s) => s.repeatMode));
    final isPlaying = ref.watch(
      playbackProvider.select((s) => s.isPlayingHere),
    );
    final volume = ref.watch(playbackProvider.select((s) => s.volume));

    final isLyricsActive = ref.watch(
      appNavigationProvider.select((s) => s.activeItem == NavItem.lyrics),
    );
    final isQueueActive = ref.watch(
      appNavigationProvider.select((s) => s.activeItem == NavItem.queue),
    );

    final title = song.title;
    final artist = artistAlbumLabel(
      song,
      AppLocalizations.of(context)!,
      showAlbum: watchShowAlbum(ref),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrow = constraints.maxWidth < 900;
        final bool isVeryNarrow = constraints.maxWidth < 720;

        return SizedBox(
          height: 80.s,
          child: DesktopPanel(
            child: RepaintBoundary(
              child: Padding(
                padding: EdgeInsets.only(left: 12.s, right: 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: isVeryNarrow ? 3 : 4,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          kDesktopPanelRadius - 12,
                        ),
                        onTap: UiUtils.isDesktop
                            ? () => ref
                                  .read(appNavigationProvider.notifier)
                                  .setPlayerExpansion(true)
                            : null,
                        child: Semantics(
                          button: UiUtils.isDesktop,
                          label: UiUtils.isDesktop ? l10n.nowPlaying : null,
                          child: _buildSongInfo(
                            context,
                            title,
                            artist,
                            song,
                            isVeryNarrow,
                          ),
                        ),
                      ),
                    ),

                    if (!isVeryNarrow)
                      Container(
                        height: 40,
                        width: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: Colors.white10,
                      ),

                    _buildControls(
                      context,
                      ref,
                      colorScheme,
                      isPlaying,
                      isShuffle,
                      repeatMode,
                      isVeryNarrow,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      flex: isNarrow ? 4 : 6,
                      // Its own layer: the clock and wave move constantly.
                      child: RepaintBoundary(
                        child: Consumer(
                          builder: (context, ref, child) {
                            // 5 updates a second: on this short bar the 20
                            // position reports a second move less than a pixel.
                            ref.watch(
                              playbackProvider.select(
                                (s) => s.position.inMilliseconds ~/ 200,
                              ),
                            );
                            final position = ref
                                .read(playbackProvider)
                                .position;
                            final duration = ref.watch(
                              playbackProvider.select((s) => s.duration),
                            );
                            final isPlayingVal = ref.watch(
                              playbackProvider.select((s) => s.isPlayingHere),
                            );
                            final buffer = ref.watch(
                              playbackProvider.select((s) => s.buffer),
                            );
                            final isStreaming = ref.watch(
                              playbackProvider.select((s) => s.isStreaming),
                            );
                            return ExpressiveSlider(
                              position: position,
                              duration: duration,
                              isPlaying: isPlayingVal,
                              buffer: buffer,
                              isStreaming: isStreaming,
                              onSeek: (pos) =>
                                  ref.read(playbackProvider.notifier).seek(pos),
                              onSeekStart: () => ref
                                  .read(playbackProvider.notifier)
                                  .startScrubbing(),
                              onSeekEnd: () => ref
                                  .read(playbackProvider.notifier)
                                  .stopScrubbing(),
                              color: colorScheme.primary,
                            );
                          },
                        ),
                      ),
                    ),

                    if (!isVeryNarrow) ...[
                      const SizedBox(width: 24),
                      Container(
                        height: 40,
                        width: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        color: Colors.white10,
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (!isNarrow) ...[
                      const SizedBox(width: 16),
                      _buildVolumeControl(context, ref, volume),
                      const SizedBox(width: 16),
                    ],

                    const Spacer(),

                    _buildActions(
                      context,
                      ref,
                      colorScheme,
                      isFavorite,
                      isLyricsActive,
                      isQueueActive,
                      isVeryNarrow,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSongInfo(
    BuildContext context,
    String title,
    String artist,
    Song song,
    bool isVeryNarrow,
  ) {
    final artSize = (isVeryNarrow ? 40 : 56).s;
    // On a narrow window the slot can be smaller than the artwork: shrink the
    // artwork to fit and drop the text rather than overflow.
    return LayoutBuilder(
      builder: (context, constraints) {
        final art = artSize.clamp(0.0, constraints.maxWidth);
        final showText = constraints.maxWidth >= artSize + 12 + 24;
        return Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Container(
              width: art,
              height: art,
              child: SongArtwork(
                song: song,
                size: art,
                // Follows the pane's corner, 12 further in.
                borderRadius: BorderRadius.circular(
                  math.min(kDesktopPanelRadius - 12, art * 0.36),
                ),
                placeholder: Icon(
                  LucideIcons.music,
                  color: Colors.white24,
                  size: (isVeryNarrow ? 16 : 24).s,
                ),
              ),
            ),
            if (showText) const SizedBox(width: 12),
            if (showText)
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.normal,
                        fontSize: (isVeryNarrow ? 12 : 14).ts,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      artist,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: (isVeryNarrow ? 10 : 11).ts,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildControls(
    BuildContext context,
    WidgetRef ref,
    ColorScheme colorScheme,
    bool isPlaying,
    bool isShuffle,
    RepeatMode repeatMode,
    bool isVeryNarrow,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => ref.read(playbackProvider.notifier).skipPrevious(),
          icon: SvgPicture.asset(
            AppAssets.desktopPrevious,
            width: 12,
            height: 12,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          tooltip: l10n.previousLabel,
        ),
        const SizedBox(width: 4),
        Consumer(
          builder: (context, ref, _) {
            final isBuffering = ref.watch(
              playbackProvider.select((s) => s.isBuffering),
            );
            final buttonSize = (isVeryNarrow ? 28 : 36).s;
            return _BouncyTap(
              onTap: () => ref.read(playbackProvider.notifier).togglePlay(),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: buttonSize,
                    height: buttonSize,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: isPlaying
                        ? Icon(
                            Icons.pause,
                            color: Colors.white,
                            size: (isVeryNarrow ? 12 : 18).s,
                          )
                        : Icon(
                            Icons.play_arrow_sharp,
                            color: Colors.white,
                            size: (isVeryNarrow ? 12 : 18).s,
                          ),
                  ),
                  if (isBuffering)
                    SizedBox(
                      width: buttonSize,
                      height: buttonSize,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          colorScheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: () => ref.read(playbackProvider.notifier).skipNext(),
          icon: SvgPicture.asset(
            AppAssets.desktopNext,
            width: 12,
            height: 12,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          tooltip: l10n.nextLabel,
        ),
        if (!isVeryNarrow)
          Container(
            height: 40,
            width: 1,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: Colors.white10,
          ),

        if (!isVeryNarrow) ...[
          const SizedBox(width: 12),
          IconButton(
            onPressed: () =>
                ref.read(playbackProvider.notifier).toggleShuffle(),
            icon: SvgPicture.asset(
              AppAssets.desktopShuffle,
              width: 12,
              height: 12,
              colorFilter: ColorFilter.mode(
                isShuffle ? colorScheme.primary : Colors.white38,
                BlendMode.srcIn,
              ),
            ),
            tooltip: l10n.shuffleTitle,
          ),
        ],
        if (!isVeryNarrow)
          IconButton(
            onPressed: () =>
                ref.read(playbackProvider.notifier).nextRepeatMode(),
            icon: SvgPicture.asset(
              repeatMode == RepeatMode.one
                  ? AppAssets.desktopRepeatOne
                  : AppAssets.desktopRepeat,
              width: 12,
              height: 12,
              colorFilter: repeatMode == RepeatMode.one
                  ? null
                  : ColorFilter.mode(
                      repeatMode == RepeatMode.all
                          ? Colors.white
                          : Colors.white38,
                      BlendMode.srcIn,
                    ),
              colorMapper: repeatMode == RepeatMode.one
                  ? AccentColorMapper(colorScheme.primary)
                  : null,
            ),
            tooltip: l10n.repeatTooltip,
          ),
      ],
    );
  }

  Widget _buildVolumeControl(
    BuildContext context,
    WidgetRef ref,
    double volume,
  ) {
    return ClipRect(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () => ref.read(playbackProvider.notifier).toggleMute(),
            icon: SvgPicture.asset(
              volume == 0 ? AppAssets.desktopMute : AppAssets.desktopVolume,
              width: 12,
              height: 12,
              colorFilter: ColorFilter.mode(
                volume == 0 ? Colors.white38 : Colors.white,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: UiUtils.isDesktop ? 4.0 : 6.0,
                trackShape: const EqualHeightTrackShape(),
                thumbShape: LineThumbShape(
                  thumbHeight: UiUtils.isDesktop ? 8 : 0,
                  thumbWidth: 3,
                ),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: Theme.of(context).colorScheme.primary,
                inactiveTrackColor: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.1),
                thumbColor: Colors.white,
              ),
              child: Slider(
                value: volume,
                onChanged: (vol) =>
                    ref.read(playbackProvider.notifier).setVolume(vol),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    WidgetRef ref,
    ColorScheme colorScheme,
    bool isFavorite,
    bool isLyricsActive,
    bool isQueueActive,
    bool isVeryNarrow,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        if (!isVeryNarrow)
          IconButton(
            icon: SvgPicture.asset(
              isFavorite ? AppAssets.desktopLiked : AppAssets.desktopLike,
              width: 16,
              height: 16,
              colorFilter: ColorFilter.mode(
                isFavorite ? Colors.red : Colors.white54,
                BlendMode.srcIn,
              ),
            ),
            onPressed: () =>
                ref.read(playbackProvider.notifier).toggleFavorite(),
            tooltip: l10n.favoriteTooltip,
          ),
        const SizedBox(width: 4),
        IconButton(
          icon: SvgPicture.asset(
            AppAssets.desktopLyrics,
            width: 16,
            height: 16,
            colorFilter: ColorFilter.mode(
              isLyricsActive ? colorScheme.primary : Colors.white54,
              BlendMode.srcIn,
            ),
          ),
          onPressed: () => ref
              .read(appNavigationProvider.notifier)
              .toggleItem(NavItem.lyrics),
          tooltip: l10n.lyrics,
        ),
        const SizedBox(width: 4),
        IconButton(
          icon: Icon(
            LucideIcons.listMusic,
            size: 16,
            color: isQueueActive ? colorScheme.primary : Colors.white54,
          ),
          onPressed: () => ref
              .read(appNavigationProvider.notifier)
              .toggleItem(NavItem.queue),
          tooltip: l10n.queue,
        ),
        const SizedBox(width: 4),
        IconButton(
          icon: Icon(
            LucideIcons.sliders,
            size: 16,
            color: ref.watch(settingsProvider.select((s) => s.equalizerEnabled))
                ? colorScheme.primary
                : Colors.white54,
          ),
          onPressed: () {
            if (UiUtils.isDesktop) {
              showDesktopEqualizer(context);
              return;
            }
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const AndroidEqualizerScreen(),
            );
          },
          tooltip: l10n.equalizer,
        ),
        const ConnectDevicePickerButton(
          iconOnly: true,
          iconSize: 16,
          inactiveColor: Colors.white54,
        ),
      ],
    );
  }
}

import 'package:looper_player/features/connect/presentation/connect_cache_tile.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';
import 'package:looper_player/features/settings/presentation/widgets/tiles/animated_artwork_tiles.dart';

import 'dart:io';

import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/services/update/apk_installer.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/app_links.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/features/settings/domain/artwork_visualizer_style.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/features/settings/domain/settings_visibility.dart';
import 'package:looper_player/features/artwork/data/animated_artwork_service.dart';
import 'package:looper_player/features/artwork/domain/animated_artwork_models.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/android/widgets/premium_section.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/settings_widgets.dart';
import '../widgets/settings_previews.dart';
import '../widgets/tiles/theme/m3_art_tiles.dart';
import '../widgets/tiles/theme/theme_settings_tiles.dart';
import '../widgets/tiles/dashboard_settings_tiles.dart';
import '../widgets/tiles/playback_settings_tiles.dart';
import '../widgets/tiles/audio_playback_settings_tiles.dart';
import '../widgets/tiles/library_settings_tiles.dart';
import '../widgets/tiles/about_settings_tiles.dart';
import '../widgets/tiles/backup_logs_settings_tiles.dart';

import 'package:looper_player/core/theme/app_assets.dart';

import 'account_view.dart';

import 'package:looper_player/ui/widgets/common/setup_kit.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/features/playback/data/crossmix/crossmix_settings.dart';
import 'package:looper_player/ui/android/player/expanded/expressive_player_widgets.dart';
import 'package:looper_player/features/connect/presentation/connect_settings_section.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

class SettingsCategoryScreen extends ConsumerWidget {
  final String categoryId;
  final String title;

  /// Only the sections, scrolled by [scrollController] (the bottom sheet of
  /// [showSettingsCategorySheet]).
  final bool sheet;
  final ScrollController? scrollController;
  final String? playerStyleOverride;

  const SettingsCategoryScreen({
    super.key,
    required this.categoryId,
    required this.title,
    this.sheet = false,
    this.scrollController,
    this.playerStyleOverride,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final crossmix = ref.watch(crossmixSettingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final useBlur = settings.enableDynamicTheming && !settings.disableBlur;

    List<Widget> children = [];
    // Theme is split into titled cards; other categories use one card.
    List<({String title, List<Widget> tiles})> sections = [];
    // Section titles that start folded to keep long pages compact.
    var collapsed = <String>{};
    // Options that only apply while a parent option is on sit indented
    // under it (see _SubGroup).
    _SubGroup sub(bool visible, List<Widget> tiles) =>
        _SubGroup(visible: visible, children: tiles);
    // Long-press shows a looping demo of what the toggle does.
    Widget demo(SettingsDemoKind kind, Widget tile) =>
        SettingsDemo(kind: kind, accent: settings.accent, child: tile);
    if (categoryId == 'theme') {
      final dynamicTheming = settings.enableDynamicTheming;
      final appBackground = settings.appBackgroundMode;
      sections = [
        if (Platform.isAndroid) (title: '', tiles: const [AppIconTile()]),
        // Dynamic Theming second, right under the app icon.
        (
          title: l10n.themeGroupColors,
          tiles: [
            const AppBackgroundTile(),
            // Each card's own options sit under it.
            sub(appBackground == AppBackgroundMode.blur, const [
              AppBlurStyleTile(),
            ]),
            sub(appBackground == AppBackgroundMode.gradient, const [
              AnimateBackgroundGradientTile(),
            ]),
            // Blur takes the accent from the artwork; the others choose.
            sub(appBackground != AppBackgroundMode.blur, [
              const DynamicAccentColorTile(),
              sub(!settings.dynamicAccentColor, const [
                AccentColorTile(),
                CustomAccentColorTile(),
              ]),
            ]),
            sub(settings.showTabDarkness, [
              const HomeDarknessSlider(),
              // Desktop's one darkness: blur and animated gradient alike.
              if (UiUtils.isDesktop) const DesktopBackgroundDarknessSlider(),
              const SongsDarknessSlider(),
              const LibraryDarknessSlider(),
            ]),
            const AccentVibrancyTile(),
          ],
        ),
        // Figma 673: each bar's style picker with its "Enable blur" card.
        (
          title: 'music_bar',
          tiles: [
            const MusicBarStyleTile(),
            if (settings.showMusicBarBlur) const MusicBarBlurCard(),
            // Frost is a kind of the bar's blur: shown while it's on.
            if ((settings.musicBarStyle == 'pill' ||
                    settings.musicBarStyle == 'sections') &&
                settings.musicBarShouldBlur)
              const FrostedMusicBarTile(),
          ],
        ),
        (
          title: 'navbar',
          tiles: [
            const NavbarStyleTile(),
            if (settings.showNavbarBlur) const NavbarBlurCard(),
            const ReorderNavbarTabsTile(),
            const SwipeToSwitchTabsTile(),
            sub(settings.swipeToSwitchTabs, const [InfiniteTabSwipeTile()]),
          ],
        ),
        (
          title: l10n.themeGroupBlurBackgrounds,
          tiles: [
            if (dynamicTheming)
              const DisableBlurTile()
            else
              const AlwaysBlurSheetsTile(),
            sub(settings.showSheetBlurSliders, const [
              SheetBlurIntensitySlider(),
            ]),
            const PageHeaderBlurTile(),
            sub(settings.showHeaderBlurSlider, const [
              HeaderBlurIntensitySlider(),
            ]),
            const StatusBarBlurTile(),
            sub(settings.showStatusBarBlurSlider, const [
              StatusBarBlurIntensitySlider(),
            ]),
          ],
        ),
        (
          title: l10n.sectionDisplay,
          tiles: [
            // Desktop has no Account page: the sidebar avatar is picked here.
            if (UiUtils.isDesktop) const SelectAvatarsTile(),
            if (UiUtils.isDesktop) const DesktopSidebarNavTile(),
            if (Platform.isAndroid) const HighRefreshRateTile(),
            const GroupArtistByAlbumTile(),
            const ShowAlbumNextToArtistTile(),
            sub(settings.showAlbumNextToArtist, const [
              ShowAlbumInQuickPicksTile(),
            ]),
          ],
        ),
        (
          title: l10n.sectionHomeRows,
          tiles: const [
            ShowArtistsRowTile(),
            ShowAlbumsRowTile(),
            ShowGenresRowTile(),
            ShowRecentRowTile(),
            ShowPlaylistsRowTile(),
            ReorderDashboardSectionsTile(),
          ],
        ),
        (
          title: l10n.themeGroupFonts,
          tiles: [
            const UiScaleTile(),
            const LetterSpacingTile(),
            const UseNewFontTile(),
            const ImportFontTile(),
            sub(settings.useNewFont, const [
              FontFamilySelectionTile(),
              FontWeightSelectionTile(),
            ]),
            // Lyrics font and weight live in Lyrics > Text panel.
          ],
        ),
      ];
      collapsed = {l10n.themeGroupFonts, l10n.sectionHomeRows};
    } else if (categoryId == 'now_playing') {
      final playerStyle = playerStyleOverride ?? settings.playerStyle;
      final classic = settings.isClassicPlayer(playerStyle);
      final artwork = ref.watch(animatedArtworkSettingsProvider);
      final ambientGlowActive =
          artwork.mode != AnimatedArtworkMode.never && artwork.ambientGlow;
      // Arc / linear / card draw their own blurred background and show lyrics from
      // the player menu, so the classic background and line options don't
      // apply there. Dynamic background and the gradient are alternatives:
      // while one is on, the other is hidden.
      final dynamicBg = settings.playerDynamicBackground;
      final gradient = settings.enablePlayerGradient;
      // Figma "Now Playing setting" order: styles | background, blur and
      // darkness | animated artworks | the rest.
      sections = [
        // The style picker's sheet is already on the style screen, so it
        // omits the style card and starts with the focused style's options.
        if (!sheet) (title: 'player_styles', tiles: const [PlayerStyleTile()]),
        (
          title: l10n.sectionPlayerBackground,
          tiles: [
            ...buildPlayerStyleOptionTiles(
              context,
              ref,
              settings,
              playerStyle,
              part: true,
            ),
            // Classic and Studio have the toggle; Vista / Immersive are styles.
            if (settings.showImmersiveRow(playerStyle))
              const ImmersiveBackgroundTile(),
            if (classic &&
                !settings.enableDynamicTheming &&
                (dynamicBg || !gradient))
              const PlayerDynamicBackgroundTile(),
            if (classic && settings.showPlayerGradient(playerStyle)) ...[
              demo(SettingsDemoKind.gradient, const EnablePlayerGradientTile()),
              sub(gradient, const [AnimatePlayerGradientTile()]),
            ],
            if (settings.showPlayerBlurStyle(playerStyle))
              const PlayerBlurStyleTile(),
            if (settings.showPlayerBlur(
              style: playerStyle,
              ambientGlowActive: ambientGlowActive,
            ))
              const PlayerBlurIntensitySlider(),
            if (settings.showMusicDarkness(playerStyle))
              const MusicDarknessSlider(),
          ],
        ),
        (
          title: l10n.animatedArtworks,
          tiles: animatedArtworkTiles(ref, classic: classic),
        ),
        (
          title: l10n.sectionPlayer,
          tiles: [
            ...buildPlayerStyleOptionTiles(
              context,
              ref,
              settings,
              playerStyle,
              part: false,
            ),
            if (settings.showCoverBend(
              playerStyle,
              immersiveArt: ref.watch(
                animatedArtworkSettingsProvider.select(
                  (s) => s.immersiveBackground,
                ),
              ),
            ))
              const CoverBendTile(),
            if (!sheet) const FluidPlayerTile(),
            if (settings.enableSlideGesture) ...[
              const PlayerSlideUpTile(),
              const JellyPlayerTile(),
            ],
            if (settings.showPlayerLyricLine(playerStyle)) ...[
              demo(SettingsDemoKind.lyricLine, const PlayerLyricLineTile()),
              if (classic && settings.playerLyricLine)
                const PlayerLyricLineTransitionTile(),
            ],
            // Every style draws the badge.
            const ShowQualityBadgeTile(),
            if (settings.showQualityBadgePosition(playerStyle))
              const ResetBadgePositionTile(),
            sub(settings.showQualityBadgeStyle(playerStyle), const [
              QualityBadgeStyleTile(),
            ]),
            if (playerStyle.startsWith('m3')) ...m3ArtTiles(playerStyle),
            if (playerStyle == 'capsule')
              SettingsSliderTile(
                icon: LucideIcons.scaling,
                title: l10n.playerArtShapeSize,
                subtitle: '',
                value: ref.watch(playerArtScaleProvider) * 100,
                min: 70,
                max: 115,
                divisions: 18,
                suffix: '%',
                defaultValue: 100,
                onChanged: (v) =>
                    ref.read(playerArtScaleProvider.notifier).setScale(v / 100),
              ),
            const LikeCelebrationAnimationTile(),
            const ShowRemainingTimeTile(),
            const WaveStylesTile(),
            sub(!settings.disableSquiggle, const [ProgressBarStyleTile()]),
            const ArtworkVisualizerToggleTile(),
            sub(ArtworkVisualizerStyle.fromSettings(settings).isEnabled, const [
              ArtworkVisualizerTile(),
            ]),
            const KeepScreenAwakeTile(),
          ],
        ),
        if (classic)
          (
            title: l10n.sectionClassicLayout,
            tiles: [
              demo(
                SettingsDemoKind.segmentedButtons,
                const SegmentedUtilityButtonsTile(),
              ),
              const PlainTimestampsTile(),
            ],
          ),
      ];
    } else if (categoryId == 'lyrics') {
      sections = [
        (
          title: l10n.sectionLook,
          tiles: [
            if (!sheet) const LyricsStyleTile(),
            if (UiUtils.isDesktop) const LyricsAlignmentTile(),
            // Active line colour, intensity, inactive opacity + preview.
            const ActiveLyricsCard(),
            const LyricsTextPanelTile(),
            const LyricsLineGroupingTile(),
            const LyricsTranslationTile(),
            const LyricsRomanizationTile(),
          ],
        ),
        // Styles that paint their own background ignore all of this.
        if (settings.showLyricsBackgroundCard)
          (
            title: l10n.sectionBackground,
            tiles: [
              const LyricsFollowPlayerBackgroundTile(),
              if (settings.lyricsOwnBackground) const LyricsBackgroundTile(),
              if (settings.showLyricsGradientAnimate)
                const AnimatePlayerGradientTile(),
              if (settings.showLyricsBlurSlider)
                const LyricsBlurIntensitySlider(),
              // Following the player uses Music Darkness instead.
              if (settings.showLyricsDarkness) const LyricsDarknessSlider(),
            ],
          ),
        // Where lyrics come from (was under Online).
        (
          title: l10n.sectionSources,
          tiles: const [LyricsProviderTile(), SyncLyricsOfflineTile()],
        ),
      ];
    } else if (categoryId == 'library') {
      sections = [
        (
          title: l10n.sectionFolders,
          tiles: const [
            LibraryFoldersList(),
            AddFolderTile(),
            ExcludedFoldersTile(),
            IncludeSystemAndMessagingAudioTile(),
            RescanLibraryTile(),
            ResetLibraryTile(),
          ],
        ),
        (title: l10n.playlists, tiles: const [ImportM3uPlaylistTile()]),
      ];
    } else if (categoryId == 'audio_playback') {
      sections = [
        if (Platform.isAndroid)
          (
            title: l10n.sectionInterruptions,
            tiles: [
              const ManageAudioFocusTile(),
              sub(settings.audioFocus, const [
                ResumeAfterCallTile(),
                ResumeOnBluetoothConnectTile(),
              ]),
              const ResumeOnStartTile(),
            ],
          ),
        (
          title: l10n.sectionSound,
          tiles: [
            const EqualizerTile(),
            demo(SettingsDemoKind.fade, const FadePlayPauseStopTile()),
            sub(settings.fadePlayPauseStop, const [
              FadeDurationSlider(),
              FadeOutOnPauseTile(),
              FadeInOnResumeTile(),
            ]),
            const FadeOnSeekTile(),
            sub(crossmix.fadeOnSeek, const [FadeOnSeekDurationSlider()]),
            demo(SettingsDemoKind.crossfade, const CrossfadeTile()),
            sub(crossmix.crossfadeEnabled, const [
              TrueOverlapTile(),
              CrossfadeDurationSlider(),
              CrossfadeCurveTile(),
              SmartTransitionsTile(),
              BeatMixingTile(),
            ]),
          ],
        ),
        (
          title: l10n.queue,
          tiles: [
            const ShuffleTile(),
            const PersistQueueTile(),
            const SearchPlaysOnlySongTile(),
            const KeepSongProgressTile(),
          ],
        ),
      ];
    } else if (categoryId == 'online') {
      sections = [
        (
          title: l10n.sectionInternet,
          tiles: const [InternetModeTile(), DownloadMissingArtworkTile()],
        ),
      ];
    } else if (categoryId == 'connect') {
      sections = [
        (
          title: 'Looper Connect',
          tiles: [ConnectSettingsSection(sheet: sheet)],
        ),
      ];
    } else if (categoryId == 'playback') {
      // "Miscellaneous".
      sections = [
        if (Platform.isAndroid)
          (title: '', tiles: const [HapticFeedbackTile()]),
        (
          title: l10n.sectionApp,
          tiles: [
            const LanguageTile(),
            if (Platform.isAndroid) const StopServiceTile(),
          ],
        ),
        (
          title: l10n.sectionStorage,
          tiles: [
            const ClearLyricsCacheTile(),
            const ConnectCacheTile(),
            ...animatedArtworkCacheTiles(ref),
          ],
        ),
        (
          title: l10n.sectionBackupRestore,
          tiles: const [
            ExportBackupTile(),
            ImportBackupTile(),
            ExportLogsTile(),
            ClearLogsTile(),
          ],
        ),
      ];
    } else if (categoryId == 'account') {
      sections = [
        (
          title: l10n.accountProfile,
          tiles: const [
            ProfilePhotoTile(),
            HeaderProfilePhotoTile(),
            AccountNameTile(),
            SelectAvatarsTile(),
          ],
        ),
      ];
    } else if (categoryId == 'about') {
      children = [
        const LooperVersionTile(), //1
        const Divider(
          height: 1,
          indent: 20,
          endIndent: 20,
          color: kSettingsDivider,
        ), //2
        Padding(
          //3
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appInfoPrivacy.toUpperCase(),
                style: AppFonts.settingsStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              InfoSubTile(
                icon: LucideIcons.music,
                title: l10n.corePurpose,
                description: l10n.corePurposeDesc,
              ),
              const SizedBox(height: AppSpacing.s16),
              InfoSubTile(
                icon: LucideIcons.shieldCheck,
                title: l10n.whyPermissionsUsed,
                description: l10n.whyPermissionsUsedDesc,
              ),
              const SizedBox(height: AppSpacing.s16),
              InfoSubTile(
                icon: LucideIcons.globe,
                title: l10n.whyInternetUsed,
                description: l10n.whyInternetUsedDesc,
              ),
              const SizedBox(height: AppSpacing.s16),
              InfoSubTile(
                icon: LucideIcons.lock,
                title: l10n.privacySafety,
                description: l10n.privacySafetyDesc,
              ),
            ],
          ),
        ),
        const Divider(
          height: 1,
          indent: 20,
          endIndent: 20,
          color: kSettingsDivider,
        ), //4
        LyricsCreditsSection(accentColor: Colors.white), //5
      ];
    }

    if (UiUtils.isDesktop) {
      sections = [
        for (final section in sections)
          (
            title: section.title,
            tiles: [for (final tile in section.tiles) ?_desktopTile(tile)],
          ),
      ];
    }

    // A section whose options all depend on something that's off.
    sections = [
      for (final section in sections)
        if (section.tiles.isNotEmpty) section,
    ];

    if (sheet) {
      return SettingsDescriptions.always(
        child: Theme(
          data: settingsTheme(Theme.of(context)),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s22,
              AppSpacing.s4,
              AppSpacing.s22,
              AppSpacing.s40,
            ),
            physics: const LooperScrollPhysics(),
            children: _groups(sections, collapsed),
          ),
        ),
      );
    }

    final connect = categoryId == 'connect';
    Widget descriptions(Widget child) => connect
        ? SettingsDescriptions.always(child: child)
        : SettingsDescriptions(child: child);

    return descriptions(
      Theme(
        data: settingsTheme(Theme.of(context)),
        child: Scaffold(
          // See the comment on the main SettingsView's Scaffold above - same
          // reasoning applies here.
          // Pure black base (Figma 673 / Now Playing setting).
          backgroundColor: UiUtils.isDesktop
              ? Colors.transparent
              : Colors.black,
          body: _aboutBackground(
            categoryId == 'about',
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s22,
                      AppSpacing.s12,
                      AppSpacing.s22,
                      AppSpacing.s8,
                    ),
                    child: SettingsHeader(
                      // Connect shows its name under its picture.
                      title: connect ? '' : title,
                      trailing: categoryId == 'about'
                          ? null
                          : connect
                          ? const ConnectPowerSwitch()
                          : const SettingsInfoButton(),
                      onBack: () {
                        AppHaptics.light();
                        // Go through appNavigationProvider (not a raw Navigator
                        // pop) so its logical history stays in sync with the
                        // physical route stack -- see showSettingsCategory's
                        // call site for why that matters for the back button.
                        ref.read(appNavigationProvider.notifier).goBack();
                      },
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s22,
                        vertical: AppSpacing.s4,
                      ),
                      physics: const LooperScrollPhysics(),
                      children: categoryId == 'about'
                          ? [
                              const SizedBox(height: AppSpacing.s20),
                              const AboutHeroCard(),
                              const SizedBox(height: AppSpacing.s13),
                              const IntrinsicHeight(
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 176,
                                      child: AboutMaintainersCard(),
                                    ),
                                    SizedBox(width: AppSpacing.s18),
                                    Expanded(
                                      flex: 164,
                                      child: AboutStarsCard(),
                                    ),
                                  ],
                                ),
                              ),
                              const AboutStarstruckCard(),
                              const SizedBox(height: AppSpacing.s14),
                              const AboutSocialsCard(),
                              const SizedBox(height: AppSpacing.s14),
                              const AboutLooperMusicCard(),
                              const SizedBox(height: AppSpacing.s14),
                              const AboutKofiCard(),
                              if (ApkInstaller.supported) ...[
                                const SizedBox(height: AppSpacing.s14),
                                const CheckForUpdatesTile(card: true),
                              ],
                              const SizedBox(height: AppSpacing.s14),
                              AboutLicensesPrivacyCard(
                                content: [
                                  ...children.sublist(2),
                                  const Divider(
                                    height: 1,
                                    indent: 20,
                                    endIndent: 20,
                                    color: kSettingsDivider,
                                  ),
                                  const AppLicenseTile(),
                                  const OpenSourceLicensesTile(),
                                ],
                              ),
                              const SizedBox(height: 120),
                            ]
                          : sections.isNotEmpty
                          ? [
                              const SizedBox(height: AppSpacing.s12),
                              ..._groups(sections, collapsed),
                              const SizedBox(height: 120),
                            ]
                          : [
                              _SettingsCard(children: children),
                              const SizedBox(height: 120),
                            ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sub-screen's sections as groups of cards (Figma 673 / Now Playing
/// setting): no section titles, a 2 px line between groups.
List<Widget> _groups(
  List<({String title, List<Widget> tiles})> sections,
  Set<String> collapsed,
) => [
  for (final (i, section) in sections.indexed) ...[
    if (i > 0)
      Container(
        height: 2,
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.s18),
        decoration: BoxDecoration(
          color: kSettingsGroupLine,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    _Section(
      // Keyed by title so fold state survives the list changing above it.
      key: ValueKey(section.title),
      title: section.title,
      collapsible: collapsed.contains(section.title),
      tiles: section.tiles,
    ),
  ],
];

/// A section's tiles as cards, 10 apart: a [SettingsStandaloneCard] (a
/// slider, a picker) is its own card, runs of plain rows share one.
Widget _cards(List<Widget> tiles) {
  final chunks = <Widget>[];
  var run = <Widget>[];
  void flush() {
    if (run.isEmpty) return;
    chunks.add(
      _SettingsCard(
        children: [
          for (final (i, tile) in run.indexed) ...[
            if (i > 0 && tile is! _SubGroup) const _RowDivider(),
            tile,
          ],
        ],
      ),
    );
    run = [];
  }

  for (final tile in tiles) {
    if (tile is SettingsStandaloneCard) {
      flush();
      chunks.add(tile);
    } else {
      run.add(tile);
    }
  }
  flush();
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (i, c) in chunks.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.s10),
        c,
      ],
    ],
  );
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    indent: 20,
    endIndent: 20,
    color: kSettingsSubDivider,
  );
}

/// A group of cards. A collapsible one (Fonts, Home rows) is headed by a
/// card row with its title; it starts folded and the row opens it.
/// Android-only options: what they change isn't part of the desktop UI.
const _androidOnlyTiles = <Type>{
  AlwaysBlurSheetsTile,
  FrostedMusicBarTile,
  MusicBarBlurCard,
  MusicBarStyleTile,
  CoverBendTile,
  FluidPlayerTile,
  PlayerSlideUpTile,
  JellyPlayerTile,
  NavbarStyleTile,
  ReorderNavbarTabsTile,
  SwipeToSwitchTabsTile,
  InfiniteTabSwipeTile,
  StatusBarBlurTile,
  HomeDarknessSlider,
  SongsDarknessSlider,
  LibraryDarknessSlider,
  ShowAlbumInQuickPicksTile,
  ShowAlbumsRowTile,
  ReorderDashboardSectionsTile,
  LyricsBackgroundTile,
  LyricsDarknessSlider,
  // Desktop lyrics draw on the window background with one fixed layout.
  LyricsStyleTile,
  LyricsFollowPlayerBackgroundTile,
  StatusBarBlurIntensitySlider,
  HeaderBlurIntensitySlider,
  MusicBarBlurIntensitySlider,
  SheetBlurIntensitySlider,
  LyricsBlurIntensitySlider,
};

bool isAndroidOnlySetting(Widget tile) =>
    _androidOnlyTiles.contains(tile.runtimeType);

Widget? _desktopTile(Widget tile) {
  if (isAndroidOnlySetting(tile)) return null;
  if (tile is SettingsDemo && isAndroidOnlySetting(tile.child)) return null;
  if (tile is _SubGroup) {
    final kept = [for (final child in tile.children) ?_desktopTile(child)];
    return kept.isEmpty
        ? null
        : _SubGroup(visible: tile.visible, children: kept);
  }
  return tile;
}

class _Section extends StatefulWidget {
  final String title;
  final bool collapsible;
  final List<Widget> tiles;

  const _Section({
    super.key,
    required this.title,
    required this.collapsible,
    required this.tiles,
  });

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  late bool _open = !widget.collapsible;

  @override
  Widget build(BuildContext context) {
    if (!widget.collapsible) return _cards(widget.tiles);
    final reduced = Motion.reducedOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SettingsCardBox(
          child: Semantics(
            button: true,
            expanded: _open,
            child: ListTile(
              title: Text(widget.title),
              trailing: AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: Duration(milliseconds: reduced ? 0 : 220),
                child: const Icon(
                  LucideIcons.chevronDown,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              onTap: () {
                AppHaptics.selection();
                setState(() => _open = !_open);
              },
            ),
          ),
        ),
        AnimatedSize(
          duration: Duration(milliseconds: reduced ? 0 : 260),
          curve: AppCurves.standard,
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.s10),
                  child: _cards(widget.tiles),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Rounded neutral card holding a list of settings tiles.
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({this.children = const []});

  @override
  Widget build(BuildContext context) => SettingsCardBox(
    child: Column(mainAxisSize: MainAxisSize.min, children: children),
  );
}

/// Options that only apply while the option above them is on: indented
/// under it with an accent rail, sliding open and shut with it.
class _SubGroup extends StatelessWidget {
  final bool visible;
  final List<Widget> children;

  const _SubGroup({required this.visible, required this.children});

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: Duration(milliseconds: Motion.reducedOf(context) ? 0 : 260),
      curve: AppCurves.standard,
      alignment: Alignment.topCenter,
      child: !visible
          ? const SizedBox(width: double.infinity)
          // Inset panel inside the parent's card: reads as "belongs to the
          // toggle above" without a rail. Nested ones step in again.
          : Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s12,
                0,
                AppSpacing.s12,
                AppSpacing.s12,
              ),
              child: SettingsNested(
                child: Material(
                  color: Colors.white.withValues(alpha: 0.035),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  clipBehavior: Clip.antiAlias,
                  child: ListTileTheme.merge(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    minTileHeight: 60,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (i, tile) in children.indexed) ...[
                          if (i > 0 && tile is! _SubGroup)
                            const Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: kSettingsSubDivider,
                            ),
                          tile,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// About wears the setup flow's animated logo backdrop.
// Desktop's settings page already sits on the shell's SetupBackground.
Widget _aboutBackground(bool about, Widget child) =>
    about && !UiUtils.isDesktop ? SetupBackground(child: child) : child;

/// A settings category's options in a draggable bottom sheet, for screens
/// that preview what they change (the Now Playing / Lyrics style pickers).
Future<void> showSettingsCategorySheet(
  BuildContext context, {
  required String categoryId,
  required String title,
  String? playerStyleOverride,
}) => showModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (context) => SnapSheet(
    size: 0.7,
    expandedSize: 0.95,
    builder: (controller, _) => AppBottomSheetContainer(
      padding: EdgeInsets.zero,
      height: double.infinity,
      showDragHandle: false,
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.s15),
          const SheetDragHandle(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s22,
              AppSpacing.s14,
              AppSpacing.s22,
              AppSpacing.s6,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: AppFonts.settingsStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            // Black surface: the cards keep the sheet's card colour with Pure
            // Black off too.
            child: Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(
                  context,
                ).colorScheme.copyWith(surface: Colors.black),
              ),
              child: SettingsCategoryScreen(
                categoryId: categoryId,
                title: title,
                sheet: true,
                scrollController: controller,
                playerStyleOverride: playerStyleOverride,
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);

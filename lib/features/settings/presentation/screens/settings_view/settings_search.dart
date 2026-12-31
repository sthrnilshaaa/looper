part of 'settings_view.dart';

extension _SettingsSearch on _SettingsViewState {
  Widget _buildSearchResults(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
    AppLocalizations l10n,
  ) {
    final query = _searchController.text.toLowerCase();
    final allSearchItems = _getSearchItems(context, ref, settings, l10n)
        .where(
          (item) => !UiUtils.isDesktop || !isAndroidOnlySetting(item.widget),
        )
        .toList();
    final filteredItems = allSearchItems.where((item) {
      return item.title.toLowerCase().contains(query) ||
          item.subtitle.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
    }).toList();

    if (query.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.search, size: 48, color: Colors.white24),
            const SizedBox(height: AppSpacing.s16),
            Text(
              l10n.typeToSearchSettings,
              style: AppFonts.settingsStyle(
                color: Colors.white38,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (filteredItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.alertCircle,
              size: 48,
              color: Colors.white24,
            ),
            const SizedBox(height: AppSpacing.s16),
            Text(
              l10n.noSettingsFoundFor(query),
              style: AppFonts.settingsStyle(
                color: Colors.white38,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s12,
      ),
      physics: const LooperScrollPhysics(),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        final useBlur = settings.enableDynamicTheming && !settings.disableBlur;

        return Container(
          margin: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
          child: PremiumSection(
            useBlur: useBlur,
            forceNoBlur: true,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            useExpanded: false,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.s16,
                    top: AppSpacing.s8,
                    bottom: AppSpacing.s4,
                  ),
                  child: Text(
                    item.category.toUpperCase(),
                    style: AppFonts.settingsStyle(
                      color: settings.accent.withValues(alpha: 0.8),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                item.widget,
              ],
            ),
          ),
        );
      },
    );
  }

  List<SettingsSearchItem> _getSearchItems(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
    AppLocalizations l10n,
  ) {
    return [
      // Theme
      SettingsSearchItem(
        title: l10n.dynamicTheming,
        subtitle: l10n.adaptColorsArtwork,
        category: '${l10n.catPlayerInterface} · ${l10n.themeGroupColors}',
        widget: const AppBackgroundTile(),
      ),
      if (settings.appBackgroundMode == AppBackgroundMode.blur)
        SettingsSearchItem(
          title: l10n.blurStyle,
          subtitle: l10n.blurStyleDesc,
          category: '${l10n.catPlayerInterface} · ${l10n.themeGroupColors}',
          widget: const AppBlurStyleTile(),
        ),
      if (settings.showPlayerBlurStyle())
        SettingsSearchItem(
          title: l10n.blurStyle,
          subtitle: l10n.blurStyleDesc,
          category: '${l10n.nowPlaying} · ${l10n.sectionPlayerBackground}',
          widget: const PlayerBlurStyleTile(),
        ),
      SettingsSearchItem(
        title: l10n.selectAvatars,
        subtitle: l10n.selectAvatarsDesc,
        category: '${l10n.account} · ${l10n.accountProfile}',
        widget: const SelectAvatarsTile(),
      ),
      SettingsSearchItem(
        title: l10n.musicBarStyle,
        subtitle: l10n.musicBarStyleDesc,
        category:
            '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
        widget: const MusicBarStyleTile(),
      ),
      SettingsSearchItem(
        title: l10n.navbarStyle,
        subtitle: l10n.navbarStyleDesc,
        category:
            '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
        widget: const NavbarStyleTile(),
      ),
      SettingsSearchItem(
        title: l10n.reorderNavbarTabs,
        subtitle: l10n.reorderNavbarTabsDesc,
        category:
            '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
        widget: const ReorderNavbarTabsTile(),
      ),
      SettingsSearchItem(
        title: l10n.swipeToSwitchTabs,
        subtitle: l10n.swipeToSwitchTabsDesc,
        category:
            '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
        widget: const SwipeToSwitchTabsTile(),
      ),
      if (settings.swipeToSwitchTabs)
        SettingsSearchItem(
          title: l10n.infiniteTabSwipe,
          subtitle: l10n.infiniteTabSwipeDesc,
          category:
              '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
          widget: const InfiniteTabSwipeTile(),
        ),
      if (settings.musicBarShouldBlur)
        SettingsSearchItem(
          title: l10n.frostedMusicBar,
          subtitle: l10n.frostedMusicBarDesc,
          category:
              '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
          widget: const FrostedMusicBarTile(),
        ),
      if (!settings.enableDynamicTheming && settings.showMusicBarBlur)
        SettingsSearchItem(
          title: l10n.blurMusicBar,
          subtitle: l10n.blurMusicBarDesc,
          category:
              '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
          widget: const BlurMusicBarTile(),
        ),
      if (settings.enableDynamicTheming)
        SettingsSearchItem(
          title: l10n.disableBlurEffects,
          subtitle: l10n.turnOffBlursOptimize,
          category:
              '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
          widget: const DisableBlurTile(),
        ),
      if (!settings.enableDynamicTheming) ...[
        SettingsSearchItem(
          title: l10n.dynamicAccentColor,
          subtitle: l10n.dynamicAccentColorDesc,
          category: '${l10n.catPlayerInterface} · ${l10n.themeGroupColors}',
          widget: const DynamicAccentColorTile(),
        ),
        SettingsSearchItem(
          title: l10n.alwaysBlurSheets,
          subtitle: l10n.alwaysBlurSheetsDesc,
          category:
              '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
          widget: const AlwaysBlurSheetsTile(),
        ),
        SettingsSearchItem(
          title: l10n.blurIntensityHeaders,
          subtitle: l10n.blurIntensityHeadersDesc,
          category:
              '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
          widget: const PageHeaderBlurTile(),
        ),
        SettingsSearchItem(
          title: l10n.statusBarBlur,
          subtitle: l10n.statusBarBlurDesc,
          category:
              '${l10n.catPlayerInterface} · ${l10n.themeGroupBlurBackgrounds}',
          widget: const StatusBarBlurTile(),
        ),
        if (!settings.dynamicAccentColor) ...[
          SettingsSearchItem(
            title: l10n.accentColor,
            subtitle: l10n.chooseQuickAccentColors,
            category: '${l10n.catPlayerInterface} · ${l10n.themeGroupColors}',
            widget: const AccentColorTile(),
          ),
          SettingsSearchItem(
            title: l10n.customAccentColor,
            subtitle: l10n.selectCustomColor,
            category: '${l10n.catPlayerInterface} · ${l10n.themeGroupColors}',
            widget: const CustomAccentColorTile(),
          ),
        ],
      ],
      if (settings.showLyricsBackgroundCard)
        SettingsSearchItem(
          title: l10n.lyricsFollowPlayerBackground,
          subtitle: l10n.lyricsFollowPlayerBackgroundDesc,
          category: '${l10n.lyrics} · ${l10n.sectionBackground}',
          widget: const LyricsFollowPlayerBackgroundTile(),
        ),
      if (settings.showLyricsBackgroundCard &&
          settings.lyricsOwnBackground) ...[
        SettingsSearchItem(
          title: l10n.lyricsBackground,
          // Also found by the old switch names.
          subtitle:
              '${l10n.lyricsBgAccentGradient} · ${l10n.lyricsBgArtworkColors} · '
              '${l10n.lyricsBgBlurredArtwork} · ${l10n.enableLyricsGradient} · '
              '${l10n.ambientColorBackground} · ${l10n.blurredArtworkForLyrics}',
          category: '${l10n.lyrics} · ${l10n.sectionBackground}',
          widget: const LyricsBackgroundTile(),
        ),
        if (settings.showLyricsBlurSlider)
          SettingsSearchItem(
            title: l10n.blurIntensityLyrics,
            subtitle: l10n.blurIntensityLyricsDesc,
            category: '${l10n.lyrics} · ${l10n.sectionBackground}',
            widget: const LyricsBlurIntensitySlider(),
          ),
      ],
      if (settings.showActiveLyricsColorRow)
        SettingsSearchItem(
          title: l10n.dynamicColorActiveLyrics,
          subtitle: l10n.dynamicColorActiveLyricsDesc,
          category: '${l10n.lyrics} · ${l10n.sectionLook}',
          widget: const DynamicColorActiveLyricsTile(),
        ),
      if (settings.showActiveLyricsColorRow &&
          !activeLyricsIsWhite(settings)) ...[
        SettingsSearchItem(
          title: l10n.activeLyricsIntensity,
          subtitle: l10n.activeLyricsIntensityDesc,
          category: '${l10n.lyrics} · ${l10n.sectionLook}',
          widget: const ActiveLyricsIntensityTile(),
        ),
      ],
      SettingsSearchItem(
        title: l10n.inactiveLyricsOpacity,
        subtitle: l10n.inactiveLyricsOpacityDesc,
        category: '${l10n.lyrics} · ${l10n.sectionLook}',
        widget: const InactiveLyricsOpacityTile(),
      ),
      SettingsSearchItem(
        title: l10n.lyricsLineGrouping,
        subtitle: l10n.lyricsLineGroupingDesc,
        category: '${l10n.lyrics} · ${l10n.sectionLook}',
        widget: const LyricsLineGroupingTile(),
      ),
      SettingsSearchItem(
        title: l10n.progressBarStyle,
        // Also found by the old "Flat progress bar" name - its switch now
        // lives in this sheet.
        subtitle:
            '${l10n.progressBarStyleDesc} · ${l10n.flatProgressBar} · '
            '${l10n.progressWaveHeight} · ${l10n.progressWaveLength} · '
            '${l10n.progressBarThickness} · ${l10n.progressThumb}',
        category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
        widget: const ProgressBarStyleTile(),
      ),
      SettingsSearchItem(
        title: l10n.artworkVisualizer,
        subtitle: l10n.artworkVisualizerDesc,
        category: '${l10n.nowPlaying} · ${l10n.sectionClassicLayout}',
        widget: const ArtworkVisualizerTile(),
      ),
      SettingsSearchItem(
        title: l10n.plainTimestamps,
        subtitle: l10n.useStaticTextTimestamps,
        category: '${l10n.nowPlaying} · ${l10n.sectionClassicLayout}',
        widget: const PlainTimestampsTile(),
      ),
      SettingsSearchItem(
        title: l10n.showRemainingTime,
        subtitle: l10n.showRemainingTimeDesc,
        category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
        widget: const ShowRemainingTimeTile(),
      ),
      if (!settings.isClassicPlayer() &&
          (settings.cardAccentColors || settings.playerStyleAccent))
        SettingsSearchItem(
          title: l10n.fullAccentColors,
          subtitle: l10n.fullAccentColorsDesc,
          category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
          widget: SettingsSwitchTile(
            secondary: const Icon(LucideIcons.paintBucket),
            title: Text(l10n.fullAccentColors),
            subtitle: Text(l10n.fullAccentColorsDesc),
            value: settings.fullAccentColors ?? false,
            onChanged: (v) =>
                ref.read(settingsProvider.notifier).updateFullAccentColors(v),
          ),
        ),
      SettingsSearchItem(
        title: l10n.showQualityBadge,
        subtitle: l10n.showQualityBadgeDesc,
        category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
        widget: const ShowQualityBadgeTile(),
      ),
      if (settings.showQualityBadgePosition())
        SettingsSearchItem(
          title: l10n.resetBadgePosition,
          subtitle: l10n.resetBadgePositionDesc,
          category: l10n.nowPlaying,
          widget: const ResetBadgePositionTile(),
        ),
      if (settings.enableSlideGesture)
        SettingsSearchItem(
          title: l10n.jellyPlayer,
          subtitle: l10n.jellyPlayerDesc,
          category: l10n.nowPlaying,
          widget: const JellyPlayerTile(),
        ),
      if (settings.showQualityBadgeStyle())
        SettingsSearchItem(
          title: l10n.qualityBadgeStyle,
          subtitle: l10n.qualityBadgeStyleDesc,
          category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
          widget: const QualityBadgeStyleTile(),
        ),
      SettingsSearchItem(
        title: l10n.playerStyle,
        subtitle: l10n.playerStyleDesc,
        category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
        widget: const PlayerStyleTile(),
      ),
      SettingsSearchItem(
        title: l10n.lyricsStyle,
        subtitle: l10n.lyricsStyleDesc,
        category: '${l10n.lyrics} · ${l10n.sectionLook}',
        widget: const LyricsStyleTile(),
      ),
      SettingsSearchItem(
        title: l10n.lyricsTextSection,
        subtitle: l10n.lyricsAlignmentDesc,
        category: '${l10n.lyrics} · ${l10n.sectionLook}',
        widget: const LyricsTextPanelTile(),
      ),
      SettingsSearchItem(
        title: l10n.segmentedUtilityButtons,
        subtitle: l10n.segmentedUtilityButtonsDesc,
        category: '${l10n.nowPlaying} · ${l10n.sectionClassicLayout}',
        widget: const SegmentedUtilityButtonsTile(),
      ),
      if (settings.showPlayerLyricLine())
        SettingsSearchItem(
          title: l10n.playerLyricLine,
          subtitle: l10n.playerLyricLineDesc,
          category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
          widget: const PlayerLyricLineTile(),
        ),
      SettingsSearchItem(
        title: l10n.keepScreenAwake,
        subtitle: l10n.keepScreenAwakeDesc,
        category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
        widget: const KeepScreenAwakeTile(),
      ),
      SettingsSearchItem(
        title: l10n.accentVibrancy,
        subtitle: l10n.accentVibrancyDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.themeGroupColors}',
        widget: const AccentVibrancyTile(),
      ),
      if (Platform.isAndroid)
        SettingsSearchItem(
          title: l10n.highRefreshRate,
          subtitle: l10n.highRefreshRateDesc,
          category: '${l10n.catPlayerInterface} · ${l10n.sectionDisplay}',
          widget: const HighRefreshRateTile(),
        ),
      SettingsSearchItem(
        title: l10n.groupByAlbum,
        subtitle: l10n.groupByAlbumDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.sectionDisplay}',
        widget: const GroupArtistByAlbumTile(),
      ),
      SettingsSearchItem(
        title: l10n.showAlbumNextToArtist,
        subtitle: l10n.showAlbumNextToArtistDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.sectionDisplay}',
        widget: const ShowAlbumNextToArtistTile(),
      ),
      if (settings.showAlbumNextToArtist)
        SettingsSearchItem(
          title: l10n.showAlbumInQuickPicks,
          subtitle: l10n.showAlbumInQuickPicksDesc,
          category: '${l10n.catPlayerInterface} · ${l10n.sectionDisplay}',
          widget: const ShowAlbumInQuickPicksTile(),
        ),
      if (settings.showPlayerGradient())
        SettingsSearchItem(
          title: l10n.enablePlayerGradient,
          subtitle: l10n.enablePlayerGradientDesc,
          category: '${l10n.nowPlaying} · ${l10n.sectionPlayerBackground}',
          widget: const EnablePlayerGradientTile(),
        ),
      if (settings.showPlayerGradient() && settings.enablePlayerGradient)
        SettingsSearchItem(
          title: l10n.animatePlayerGradient,
          subtitle: l10n.animatePlayerGradientDesc,
          category: '${l10n.nowPlaying} · ${l10n.sectionPlayerBackground}',
          widget: const AnimatePlayerGradientTile(),
        ),
      if (settings.appBackgroundMode == AppBackgroundMode.gradient)
        SettingsSearchItem(
          title: l10n.animateBackgroundGradient,
          subtitle: l10n.animateBackgroundGradientDesc,
          category: '${l10n.catPlayerInterface} · ${l10n.themeGroupColors}',
          widget: const AnimateBackgroundGradientTile(),
        ),
      SettingsSearchItem(
        title: l10n.uiScale,
        subtitle: l10n.uiScaleDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.themeGroupFonts}',
        widget: const UiScaleTile(),
      ),
      SettingsSearchItem(
        title: l10n.letterSpacing,
        subtitle: l10n.letterSpacingDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.themeGroupFonts}',
        widget: const LetterSpacingTile(),
      ),
      SettingsSearchItem(
        title: l10n.useCustomFont,
        subtitle: l10n.useCustomFontDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.themeGroupFonts}',
        widget: const UseNewFontTile(),
      ),
      SettingsSearchItem(
        title: l10n.importFont,
        subtitle: l10n.importFontDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.themeGroupFonts}',
        widget: const ImportFontTile(),
      ),
      if (settings.useNewFont) ...[
        SettingsSearchItem(
          title: l10n.selectFontFamily,
          subtitle: l10n.activeFont(settings.customFontFamily),
          category: '${l10n.catPlayerInterface} · ${l10n.themeGroupFonts}',
          widget: const FontFamilySelectionTile(),
        ),
        SettingsSearchItem(
          title: l10n.fontWeight,
          subtitle: l10n.changeBaseFontWeight,
          category: '${l10n.catPlayerInterface} · ${l10n.themeGroupFonts}',
          widget: const FontWeightSelectionTile(),
        ),
      ],

      // Dashboard
      SettingsSearchItem(
        title: l10n.showArtistsRow,
        subtitle: l10n.showArtistsRowDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.sectionHomeRows}',
        widget: const ShowArtistsRowTile(),
      ),
      SettingsSearchItem(
        title: l10n.showAlbumsRow,
        subtitle: l10n.showAlbumsRowDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.sectionHomeRows}',
        widget: const ShowAlbumsRowTile(),
      ),
      SettingsSearchItem(
        title: l10n.showGenresRow,
        subtitle: l10n.showGenresRowDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.sectionHomeRows}',
        widget: const ShowGenresRowTile(),
      ),
      SettingsSearchItem(
        title: l10n.showRecentRow,
        subtitle: l10n.showRecentRowDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.sectionHomeRows}',
        widget: const ShowRecentRowTile(),
      ),
      SettingsSearchItem(
        title: l10n.reorderDashboardSections,
        subtitle: l10n.reorderDashboardSectionsDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.sectionHomeRows}',
        widget: const ReorderDashboardSectionsTile(),
      ),
      if (settings.showCoverBend(null, immersiveArt: true))
        SettingsSearchItem(
          title: l10n.coverBend,
          subtitle: l10n.coverBendDesc,
          category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
          widget: const CoverBendTile(),
        ),
      SettingsSearchItem(
        title: l10n.playerSlideUp,
        subtitle: l10n.playerSlideUpDesc,
        category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
        widget: const PlayerSlideUpTile(),
      ),
      SettingsSearchItem(
        title: l10n.showPlaylistsRow,
        subtitle: l10n.showPlaylistsRowDesc,
        category: '${l10n.catPlayerInterface} · ${l10n.sectionHomeRows}',
        widget: const ShowPlaylistsRowTile(),
      ),

      // Playback
      SettingsSearchItem(
        title: l10n.language,
        subtitle: l10n.selectAppLanguage,
        category: '${l10n.catMisc} · ${l10n.sectionApp}',
        widget: const LanguageTile(),
      ),
      SettingsSearchItem(
        title: l10n.fluidPlayer,
        subtitle: l10n.fluidPlayerDesc,
        category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
        widget: const FluidPlayerTile(),
      ),
      if (!settings.enableDynamicTheming)
        SettingsSearchItem(
          title: l10n.playerDynamicBackground,
          subtitle: l10n.playerDynamicBackgroundDesc,
          category: '${l10n.nowPlaying} · ${l10n.sectionPlayer}',
          widget: const PlayerDynamicBackgroundTile(),
        ),
      if (Platform.isAndroid)
        SettingsSearchItem(
          title: l10n.hapticFeedback,
          subtitle: l10n.hapticFeedbackDesc,
          category: '${l10n.catMisc} · ${l10n.sectionApp}',
          widget: const HapticFeedbackTile(),
        ),
      SettingsSearchItem(
        title: l10n.equalizer,
        subtitle: l10n.equalizerSearchDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
        widget: const EqualizerTile(),
      ),
      if (Platform.isAndroid)
        SettingsSearchItem(
          title: l10n.stopServiceOnAppDismissal,
          subtitle: l10n.stopServiceSearchDesc,
          category: '${l10n.catMisc} · ${l10n.sectionApp}',
          widget: const StopServiceTile(),
        ),
      SettingsSearchItem(
        title: l10n.internetMode,
        subtitle: l10n.enableNetworkLyricsArt,
        category: '${l10n.catNetwork} · ${l10n.sectionInternet}',
        widget: const InternetModeTile(),
      ),
      SettingsSearchItem(
        title: l10n.downloadMissingArtwork,
        subtitle: l10n.downloadMissingArtworkDesc,
        category: '${l10n.catNetwork} · ${l10n.sectionInternet}',
        widget: const DownloadMissingArtworkTile(),
      ),

      // Audio Playback
      SettingsSearchItem(
        title: l10n.fadePlayPauseStop,
        subtitle: l10n.fadePlayPauseStopDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
        widget: const FadePlayPauseStopTile(),
      ),
      if (settings.fadePlayPauseStop) ...[
        SettingsSearchItem(
          title: l10n.fadeDuration,
          subtitle: l10n.fadeDurationDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const FadeDurationSlider(),
        ),
        SettingsSearchItem(
          title: l10n.fadeOutOnPause,
          subtitle: l10n.fadeOutOnPauseDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const FadeOutOnPauseTile(),
        ),
        SettingsSearchItem(
          title: l10n.fadeInOnResume,
          subtitle: l10n.fadeInOnResumeDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const FadeInOnResumeTile(),
        ),
      ],
      SettingsSearchItem(
        title: l10n.fadeOnSeek,
        subtitle: l10n.fadeOnSeekDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
        widget: const FadeOnSeekTile(),
      ),
      if (ref.watch(crossmixSettingsProvider).fadeOnSeek)
        SettingsSearchItem(
          title: l10n.fadeOnSeekDuration,
          subtitle: l10n.fadeOnSeekDurationDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const FadeOnSeekDurationSlider(),
        ),

      SettingsSearchItem(
        title: l10n.audioCrossfade,
        subtitle: l10n.audioCrossfadeDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
        widget: const CrossfadeTile(),
      ),
      if (ref.watch(crossmixSettingsProvider).crossfadeEnabled) ...[
        SettingsSearchItem(
          title: l10n.trueOverlap,
          subtitle: l10n.trueOverlapDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const TrueOverlapTile(),
        ),
        SettingsSearchItem(
          title: l10n.crossfadeDuration,
          subtitle: l10n.crossfadeDurationDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const CrossfadeDurationSlider(),
        ),
        SettingsSearchItem(
          title: l10n.crossfadeType,
          subtitle: l10n.crossfadeTypeDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const CrossfadeCurveTile(),
        ),
        SettingsSearchItem(
          title: l10n.smartTransitions,
          subtitle: l10n.smartTransitionsDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const SmartTransitionsTile(),
        ),
        SettingsSearchItem(
          title: l10n.beatMixing,
          subtitle: l10n.beatMixingDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionSound}',
          widget: const BeatMixingTile(),
        ),
      ],

      if (Platform.isAndroid) ...[
        SettingsSearchItem(
          title: l10n.manageAudioFocusTitle,
          subtitle: l10n.manageAudioFocusDesc,
          category: '${l10n.playbackAndAudio} · ${l10n.sectionInterruptions}',
          widget: const ManageAudioFocusTile(),
        ),
        if (settings.audioFocus) ...[
          SettingsSearchItem(
            title: l10n.resumeAfterCallTitle,
            subtitle: l10n.resumeAfterCallDesc,
            category: '${l10n.playbackAndAudio} · ${l10n.sectionInterruptions}',
            widget: const ResumeAfterCallTile(),
          ),
          SettingsSearchItem(
            title: l10n.resumeOnBluetoothConnectTitle,
            subtitle: l10n.resumeOnBluetoothConnectDesc,
            category: '${l10n.playbackAndAudio} · ${l10n.sectionInterruptions}',
            widget: const ResumeOnBluetoothConnectTile(),
          ),
        ],
      ],
      SettingsSearchItem(
        title: l10n.resumeOnStartTitle,
        subtitle: l10n.resumeOnStartDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.sectionInterruptions}',
        widget: const ResumeOnStartTile(),
      ),
      SettingsSearchItem(
        title: l10n.shuffleTitle,
        subtitle: l10n.shuffleSwitchingDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.queue}',
        widget: const ShuffleTile(),
      ),
      SettingsSearchItem(
        title: l10n.persistQueueTitle,
        subtitle: l10n.persistQueueDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.queue}',
        widget: const PersistQueueTile(),
      ),
      SettingsSearchItem(
        title: l10n.searchPlaysOnlySongTitle,
        subtitle: l10n.searchPlaysOnlySongDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.queue}',
        widget: const SearchPlaysOnlySongTile(),
      ),
      SettingsSearchItem(
        title: l10n.keepSongProgressTitle,
        subtitle: l10n.keepSongProgressDesc,
        category: '${l10n.playbackAndAudio} · ${l10n.queue}',
        widget: const KeepSongProgressTile(),
      ),

      // Library
      SettingsSearchItem(
        title: l10n.addFolder,
        subtitle: l10n.scanNewFolderDesc,
        category: '${l10n.catMusicManagement} · ${l10n.sectionFolders}',
        widget: const AddFolderTile(),
      ),
      SettingsSearchItem(
        title: l10n.syncLyricsOffline,
        subtitle: l10n.downloadingLyricsOffline,
        category: '${l10n.lyrics} · ${l10n.sectionSources}',
        widget: const SyncLyricsOfflineTile(),
      ),
      SettingsSearchItem(
        title: l10n.clearLyricsCache,
        subtitle: l10n.clearLyricsCacheDesc,
        category: '${l10n.catMisc} · ${l10n.sectionStorage}',
        widget: const ClearLyricsCacheTile(),
      ),
      SettingsSearchItem(
        title: l10n.rescanLibrary,
        subtitle: l10n.scanningLibrary,
        category: '${l10n.catMusicManagement} · ${l10n.sectionFolders}',
        widget: const RescanLibraryTile(),
      ),
      SettingsSearchItem(
        title: l10n.includeOtherDeviceAudioTitle,
        subtitle: l10n.includeOtherDeviceAudioShortDesc,
        category: '${l10n.catMusicManagement} · ${l10n.sectionFolders}',
        widget: const IncludeSystemAndMessagingAudioTile(),
      ),
      SettingsSearchItem(
        title: l10n.excludedFolders,
        subtitle: l10n.excludedFoldersSearchDesc,
        category: '${l10n.catMusicManagement} · ${l10n.sectionFolders}',
        widget: const ExcludedFoldersTile(),
      ),
      SettingsSearchItem(
        title: l10n.resetLibrary,
        subtitle: l10n.clearLibraryData,
        category: '${l10n.catMusicManagement} · ${l10n.sectionFolders}',
        widget: const ResetLibraryTile(),
      ),

      // About
      SettingsSearchItem(
        title: l10n.looperPlayerVersion,
        subtitle: l10n
            .versionLabel(ref.watch(appVersionProvider).value ?? '')
            .trim(),
        category: l10n.aboutAndMaintainers,
        widget: const LooperVersionTile(),
      ),
      if (ApkInstaller.supported)
        SettingsSearchItem(
          title: l10n.checkForUpdates,
          subtitle: l10n.updateAvailable,
          category: l10n.aboutAndMaintainers,
          widget: const CheckForUpdatesTile(),
        ),
      SettingsSearchItem(
        title: l10n.lyricsServices,
        subtitle: lyricsServiceChain(settings),
        category: '${l10n.lyrics} · ${l10n.sectionSources}',
        widget: const LyricsProviderTile(),
      ),
      SettingsSearchItem(
        title: l10n.lyricsSources,
        subtitle: lyricsCredits(l10n).map((c) => c.name).join(' · '),
        category: l10n.aboutAndMaintainers,
        widget: LyricsCreditsSection(accentColor: settings.accent),
      ),
    ];
  }
}

import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/ui/android/player/expanded/styled_player_layout.dart';
import 'package:looper_player/ui/android/player/lyrics/lyrics_screen_style.dart';
import 'package:looper_player/ui/android/player/lyrics/lyrics_styled_chrome.dart';

/// When a settings row is shown: one rule per row, used by the category page
/// and by settings search so the two can't drift. A row is hidden while the
/// thing it changes can't have any effect (docs/settings-audit §5).
///
/// [style] is the player style being edited (the style sheet passes the
/// focused one); null means the saved style.
/// What the lyrics screen draws behind its own background (the order it
/// resolves the three switches in: artwork colours, blurred, gradient).
enum LyricsBgKind { plain, accentGradient, artworkColors, blurredArtwork }

/// Dynamic Theming's background for Home, Songs and the other tabs.
enum AppBackgroundMode { pureBlack, dark, blur, gradient }

extension SettingsVisibility on AppSettings {
  LyricsBgKind get lyricsBgKind =>
      enableLyricsGradient && ambientColorBackground
      ? LyricsBgKind.artworkColors
      : blurredArtworkForLyrics
      ? LyricsBgKind.blurredArtwork
      : enableLyricsGradient
      ? LyricsBgKind.accentGradient
      : LyricsBgKind.plain;

  PlayerLayoutStyle _ps(String? style) =>
      PlayerLayoutStyle.fromSetting(style ?? playerStyle);

  bool isClassicPlayer([String? style]) =>
      _ps(style) == PlayerLayoutStyle.classic;

  AppBackgroundMode get appBackgroundMode => enableDynamicTheming
      ? AppBackgroundMode.blur
      : keepBackgroundGradient
      ? AppBackgroundMode.gradient
      : darkTheme
      ? AppBackgroundMode.pureBlack
      : AppBackgroundMode.dark;

  /// The tab background's blur (Theme > Blur Style).
  ArtBlurStyle get appBlurStyle =>
      ArtBlurStyle.fromSetting(appBlurStylePref) ?? ArtBlurStyle.classic;

  /// The blur [style]'s Now Playing draws: Blur Style, else the style's own.
  ArtBlurStyle playerBlurKind([String? style]) =>
      ArtBlurStyle.fromSetting(playerBlurStylePref) ??
      ArtBlurStyle.nativeFor(_ps(style));

  /// While Now Playing's background is the blurred art.
  bool showPlayerBlurStyle([String? style]) {
    final ps = _ps(style);
    if (ps == PlayerLayoutStyle.classic) {
      return enableDynamicTheming || playerDynamicBackground;
    }
    if (!playerStyleBlur || cardBlackBackground) return false;
    // M3 draws its blur under the Accent background too.
    return ps.isM3Expressive || !cardAccentBackground;
  }

  // Art Glow never blurs; with Dynamic Theming + Disable blur only Frosted does.
  bool get showMusicBarBlur =>
      musicBarStyle != 'artglow' &&
      (!enableDynamicTheming || !disableBlur || frostedMusicBar);

  // Every navbar style blurs (with Dynamic Theming or Enable blur).
  bool get showNavbarBlur => !enableDynamicTheming || !disableBlur;

  bool get showSheetBlurSliders => sheetShouldBlur;

  bool get showStatusBarBlurSlider => statusBarBlur;

  bool get showHeaderBlurSlider => pageHeaderBlur;

  bool get showTabDarkness => enableDynamicTheming || keepBackgroundGradient;

  // Only the Classic blur (and Classic's ambient glow) reads the slider.
  bool showPlayerBlur({String? style, required bool ambientGlowActive}) =>
      (isClassicPlayer(style) && ambientGlowActive) ||
      (showPlayerBlurStyle(style) &&
          playerBlurKind(style) == ArtBlurStyle.classic);

  // Classic: the gradient and Dynamic background are alternatives. Styled
  // players: only the Accent background has a gradient.
  bool showPlayerGradient([String? style]) => isClassicPlayer(style)
      ? enableDynamicTheming || !playerDynamicBackground
      : !cardBlackBackground && cardAccentBackground;

  // Darkens the Classic blur and the gradient; the other blurs have their own.
  bool showMusicDarkness([String? style]) {
    final classicBlur =
        showPlayerBlurStyle(style) &&
        playerBlurKind(style) == ArtBlurStyle.classic;
    return isClassicPlayer(style)
        ? (enableDynamicTheming || playerDynamicBackground
              ? classicBlur
              : enablePlayerGradient)
        : classicBlur ||
              (!cardBlackBackground &&
                  cardAccentBackground &&
                  enablePlayerGradient);
  }

  // Studio, Vista and Immersive keep their own badge look (user's call).
  bool showQualityBadgeStyle([String? style]) =>
      showQualityBadge && !_ps(style).isStudio;

  bool showQualityBadgePosition([String? style]) {
    final player = _ps(style);
    return showQualityBadge &&
        (player == PlayerLayoutStyle.vista ||
            player == PlayerLayoutStyle.immersive);
  }

  // Studio, Vista and Immersive have no one-line lyric.
  bool showPlayerLyricLine([String? style]) => !_ps(style).isStudio;

  /// The styles with full-width art; Studio only with its immersive art on.
  bool showCoverBend(String? style, {required bool immersiveArt}) =>
      _ps(style) == PlayerLayoutStyle.immersive ||
      (immersiveArt && _ps(style) == PlayerLayoutStyle.studio);

  bool showImmersiveRow([String? style]) => isClassicPlayer(style);

  bool get showLyricsBackgroundCard =>
      !lyricsStyleHasOwnBackground(LyricsScreenStyle.fromSetting(lyricsStyle));

  // vinyl and oled force their own active colour.
  bool get showActiveLyricsColorRow =>
      !const {'vinyl', 'oled'}.contains(lyricsStyle);

  bool get showLyricsGradientAnimate =>
      lyricsOwnBackground &&
      (lyricsBgKind == LyricsBgKind.accentGradient ||
          lyricsBgKind == LyricsBgKind.artworkColors);

  bool get showLyricsBlurSlider =>
      lyricsOwnBackground && lyricsBgKind == LyricsBgKind.blurredArtwork;

  bool get showLyricsDarkness =>
      lyricsOwnBackground && lyricsBgKind != LyricsBgKind.plain;
}

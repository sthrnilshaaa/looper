import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'imported_fonts.dart';

class AppFonts {
  static const String dmSans = 'DM Sans';
  static const String notoSansDevanagari = 'Noto Sans Devanagari';

  /// The one family the whole app is drawn in: DM Sans, or an imported font.
  static String activeFontFamily = dmSans;

  /// Fonts used per glyph when [family] lacks one, so mixed Hindi/English
  /// text keeps [family] for Latin. Other scripts fall to the system fonts.
  static List<String> scriptFallbackFor(String? family) => const [
    notoSansDevanagari,
  ];

  static const List<String> builtInFamilies = [dmSans];

  /// Families offered by both the app and lyrics font pickers. The built-in
  /// ones must be declared under `fonts:` in pubspec.yaml.
  static List<String> get selectableFamilies => [
    ...builtInFamilies,
    ...ImportedFonts.families.value,
  ];

  /// [family] if it can still be drawn, else DM Sans: a saved choice may be
  /// a font that is no longer bundled or imported.
  static String resolve(String? family) =>
      selectableFamilies.contains(family) ? family! : dmSans;

  // Centrally managed Font Weights (updated dynamically based on delta)
  static int appFontWeightDelta = 0;

  /// App-wide letter spacing in percent of the font size (the Font settings
  /// slider). Applied by [jostStyle] and [adjustTextTheme].
  static double appLetterSpacingPercent = -2.0;

  /// [base] plus the app-wide spacing for text of [fontSize].
  static double spacingFor(double? fontSize, [double? base]) =>
      (base ?? 0) + appLetterSpacingPercent / 100 * (fontSize ?? 14);
  static int lyricsFontWeightDelta = 0;

  static FontWeight getAdjustedWeight(FontWeight baseWeight, int delta) {
    if (delta == 0) return baseWeight;
    final baseIndex = (baseWeight.value ~/ 100) - 1;
    final targetIndex = (baseIndex + delta).clamp(0, 8);
    return FontWeight.values[targetIndex];
  }

  static TextTheme adjustTextTheme(
    TextTheme baseTheme,
    int delta, {
    double letterSpacingPercent = 0,
  }) {
    if (delta == 0 && letterSpacingPercent == 0) return baseTheme;

    TextStyle? adjust(TextStyle? style) => style?.copyWith(
      fontWeight: getAdjustedWeight(
        style.fontWeight ?? FontWeight.normal,
        delta,
      ),
      letterSpacing:
          (style.letterSpacing ?? 0) +
          letterSpacingPercent / 100 * (style.fontSize ?? 14),
    );

    return baseTheme.copyWith(
      displayLarge: adjust(baseTheme.displayLarge),
      displayMedium: adjust(baseTheme.displayMedium),
      displaySmall: adjust(baseTheme.displaySmall),
      headlineLarge: adjust(baseTheme.headlineLarge),
      headlineMedium: adjust(baseTheme.headlineMedium),
      headlineSmall: adjust(baseTheme.headlineSmall),
      titleLarge: adjust(baseTheme.titleLarge),
      titleMedium: adjust(baseTheme.titleMedium),
      titleSmall: adjust(baseTheme.titleSmall),
      bodyLarge: adjust(baseTheme.bodyLarge),
      bodyMedium: adjust(baseTheme.bodyMedium),
      bodySmall: adjust(baseTheme.bodySmall),
      labelLarge: adjust(baseTheme.labelLarge),
      labelMedium: adjust(baseTheme.labelMedium),
      labelSmall: adjust(baseTheme.labelSmall),
    );
  }

  /// How tall a [Text] with [style] is for [text] in [context], laid out in a
  /// box [maxWidth] wide and at most [maxLines] lines. [style] is read as
  /// [Text] reads it: over the default text style of [context], at the current
  /// text size and bold when the system asks for bold text. Lets a layout
  /// make room for its text.
  static double textHeight(
    BuildContext context,
    String text,
    TextStyle style, {
    required double maxWidth,
    int? maxLines,
  }) {
    var painted = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      painted = painted.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: painted),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxLines,
    )..layout(maxWidth: math.max(0.0, maxWidth));
    final height = painter.height;
    painter.dispose();
    return height;
  }

  /// Settings screens' text: the app font, like everywhere else.
  static TextStyle settingsStyle({
    Color? color,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? height,
    List<FontFeature>? fontFeatures,
  }) => familyStyle(
    activeFontFamily,
    weightDelta: appFontWeightDelta,
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    fontStyle: fontStyle,
    height: height,
    fontFeatures: fontFeatures,
    letterSpacing: spacingFor(fontSize),
  );

  /// The app's text style: the active app font, with the app weight delta
  /// applied. (Named for the font it started out as.)
  static TextStyle jostStyle({
    TextStyle? textStyle,
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<FontFeature>? fontFeatures,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
  }) {
    return familyStyle(
      activeFontFamily,
      weightDelta: appFontWeightDelta,
      textStyle: textStyle,
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: spacingFor(fontSize ?? textStyle?.fontSize, letterSpacing),
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      fontFeatures: fontFeatures,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
    );
  }

  /// A text style in a specific [fontFamily]. The weight is shifted by
  /// [weightDelta], the app's when left null.
  static TextStyle familyStyle(
    String fontFamily, {
    int? weightDelta,
    TextStyle? textStyle,
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<FontFeature>? fontFeatures,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
  }) {
    final delta = weightDelta ?? appFontWeightDelta;
    final resolvedWeight = getAdjustedWeight(
      fontWeight ?? textStyle?.fontWeight ?? FontWeight.normal,
      delta,
    );

    TextStyle style = TextStyle(
      fontFamily: fontFamily,
      fontFamilyFallback: scriptFallbackFor(fontFamily),
      color: color,
      backgroundColor: backgroundColor,
      fontSize: fontSize,
      fontWeight: resolvedWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      textBaseline: textBaseline,
      height: height,
      locale: locale,
      foreground: foreground,
      background: background,
      shadows: shadows,
      fontFeatures: fontFeatures,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
    );
    if (textStyle != null) {
      style = textStyle.merge(style).copyWith(fontWeight: resolvedWeight);
    }
    return style;
  }

  static TextStyle getLyricsStyle({
    required bool useNewFontLyrics,
    required String? family,
    required int weightDelta,
    required int activeWeightDelta,
    required bool isActive,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    Color? color,
    double? fontSize,
    double? height,
    List<Shadow>? shadows,
  }) {
    final activeFamily = useNewFontLyrics && selectableFamilies.contains(family)
        ? family!
        : activeFontFamily;
    final style = familyStyle(activeFamily);

    final delta = useNewFontLyrics ? activeWeightDelta : 0;
    final weight = fontWeight ?? getAdjustedWeight(FontWeight.w600, delta);

    return style.copyWith(
      fontSize: fontSize,
      fontWeight: weight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      color: color,
      height: height,
      shadows: shadows,
    );
  }
}

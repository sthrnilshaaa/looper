import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

/// The one place for the app's design values. Change a number here and
/// every widget using that token follows. Radius and motion values that
/// were within a pixel or a few ms of each other were folded into one
/// token; spacing kept its exact values so layouts don't shift.

/// Corner radii. Roles first (what to reach for), then the scale they use.
abstract final class AppRadius {
  // Roles
  /// Top-left and top-right corners of every bottom/menu sheet.
  static const double sheet = x4l;
  static const double dialog = x4l;
  static const double card = xl;
  static const double desktopPanel = 14;
  static const double tile = lg;
  static const double chip = md;
  static const double pill = full;

  // Scale
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 8;
  static const double ml = 10;
  static const double lg = 12;
  static const double xl = 16;
  static const double xxl = 20;
  static const double xxxl = 24;
  static const double x4l = 28;
  static const double x5l = 32;
  static const double x6l = 36;
  static const double x7l = 40;
  static const double full = 999;

  /// Shape for the top of a sheet: rounded top-left/top-right only.
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Gaps and paddings, named by their pixel value (s12 = 12 px).
abstract final class AppSpacing {
  static const double s2 = 2;
  static const double s3 = 3;
  static const double s4 = 4;
  static const double s5 = 5;
  static const double s6 = 6;
  static const double s7 = 7;
  static const double s8 = 8;
  static const double s9 = 9;
  static const double s10 = 10;
  static const double s11 = 11;
  static const double s12 = 12;
  static const double s13 = 13;
  static const double s14 = 14;
  static const double s15 = 15;
  static const double s16 = 16;
  static const double s17 = 17;
  static const double s18 = 18;
  static const double s19 = 19;
  static const double s20 = 20;
  static const double s21 = 21;
  static const double s22 = 22;
  static const double s23 = 23;
  static const double s24 = 24;
  static const double s28 = 28;
  static const double s30 = 30;
  static const double s32 = 32;
  static const double s36 = 36;
  static const double s40 = 40;
}

/// Animation durations (Material 3 motion steps).
abstract final class AppDurations {
  static const Duration short1 = Duration(milliseconds: 50);
  static const Duration short2 = Duration(milliseconds: 100);
  static const Duration short3 = Duration(milliseconds: 150);
  static const Duration short4 = Duration(milliseconds: 200);
  static const Duration medium1 = Duration(milliseconds: 250);
  static const Duration medium2 = Duration(milliseconds: 300);
  static const Duration medium3 = Duration(milliseconds: 350);
  static const Duration medium4 = Duration(milliseconds: 400);
  static const Duration long1 = Duration(milliseconds: 450);
  static const Duration long2 = Duration(milliseconds: 500);
  static const Duration long3 = Duration(milliseconds: 550);
  static const Duration long4 = Duration(milliseconds: 600);
  static const Duration extraLong1 = Duration(milliseconds: 700);
  static const Duration extraLong2 = Duration(milliseconds: 800);
  static const Duration extraLong3 = Duration(milliseconds: 900);
  static const Duration extraLong4 = Duration(milliseconds: 1000);
}

/// Animation curves.
abstract final class AppCurves {
  /// The app's default enter/settle curve.
  static const Curve standard = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve inOut = Curves.easeInOut;
  static const Curve inOutCubic = Curves.easeInOutCubic;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeIn = Curves.easeIn;
  static const Curve overshoot = Curves.easeOutBack;

  /// Strong ease-out for screen changes: moves at once, settles long.
  static const Curve emphasized = Cubic(0.23, 1, 0.32, 1);

  /// [emphasized] flipped, for a reverseCurve: a pop played backwards
  /// through it also starts fast instead of easing in.
  static const Curve emphasizedExit = Cubic(0.68, 0, 0.77, 0);

  /// iOS-style drawer curve, for full-screen panels rising from the bottom.
  static const Curve drawer = Cubic(0.32, 0.72, 0, 1);

  /// [drawer] flipped, for a reverseCurve (see [emphasizedExit]).
  static const Curve drawerExit = Cubic(1, 0, 0.68, 0.28);
}

/// Colors used in more than one place. Greys are named by their hex
/// lightness (grey1E = #1E1E1E); white/black overlays by alpha percent.
abstract final class AppColors {
  // Bottom sheets: every sheet's fill and the cards on it.
  static const Color sheet = grey0D;
  static const Color sheetCard = Color(0xFF181819);

  // Accents
  static const Color lime = Color(0xFFC0E200);
  static const Color sand = Color(0xFFF1D9AE);
  static const Color gold = Color(0xFFF5C469);
  static const Color goldMuted = Color(0xFFD9B97F);
  static const Color goldPale = Color(0xFFF7EAA6);
  static const Color amber = Color(0xFFFFD54F);
  static const Color green = Color(0xFF41C25E);
  static const Color red = Color(0xFFFF5252);
  static const Color purple30 = Color(0x4D973BB3);
  static const Color pinkGlow = Color(0x05FFAAAA);

  // Near-black and greys
  static const Color black05 = Color(0xFF050403);
  static const Color grey08 = Color(0xFF080808);
  static const Color grey0A = Color(0xFF0A0A0A);
  static const Color grey0D = Color(0xFF0D0D0D);
  static const Color warm0F = Color(0xFF0F0F0C);
  static const Color grey10 = Color(0xFF101010);
  static const Color warm11 = Color(0xFF11110E);
  static const Color grey11 = Color(0xFF111111);
  static const Color grey14 = Color(0xFF141414);
  static const Color grey15 = Color(0xFF151515);
  static const Color grey16 = Color(0xFF161616);
  static const Color grey18 = Color(0xFF181818);
  static const Color grey1A = Color(0xFF1A1A1A);
  static const Color iosGrey1C = Color(0xFF1C1C1E);
  static const Color grey1D = Color(0xFF1D1D1D);
  static const Color warm1E = Color(0xFF1E1E1B);
  static const Color grey1E = Color(0xFF1E1E1E);
  static const Color grey1F = Color(0xFF1F1F1F);
  static const Color grey23 = Color(0xFF232323);
  static const Color grey26 = Color(0xFF262626);
  static const Color grey28 = Color(0xFF282828);
  static const Color grey2A = Color(0xFF2A2A2A);
  static const Color grey38 = Color(0xFF383838);
  static const Color grey3A = Color(0xFF3A3A3A);
  static const Color grey43 = Color(0xFF434343);
  static const Color grey4D = Color(0xFF4D4D4D);
  static const Color grey80 = Color(0xFF808080);
  static const Color grey88 = Color(0xFF888888);
  static const Color greyD9 = Color(0xFFD9D9D9);
  static const Color greyE9 = Color(0xFFE9E9E9);
  static const Color grey61a30 = Color(0x4D616161);
  static const Color grey73Clear = Color(0x00737373);

  // Overlays
  static const Color whiteClear = Color(0x00FFFFFF);
  static const Color white5 = Color(0x0DFFFFFF);
  static const Color white6 = Color(0x0FFFFFFF);
  static const Color white7 = Color(0x12FFFFFF);
  static const Color white8 = Color(0x14FFFFFF);
  static const Color white9 = Color(0x17FFFFFF);
  static const Color white10 = Color(0x1AFFFFFF);
  static const Color white12 = Color(0x1FFFFFFF);
  static const Color white50 = Color(0x80FFFFFF);
  static const Color white72 = Color(0xB8FFFFFF);
  static const Color black20 = Color(0x33000000);
  static const Color black35 = Color(0x59000000);
}

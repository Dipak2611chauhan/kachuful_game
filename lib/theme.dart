import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// ===================================================================
/// Kachuful design system: colours, type, spacing, radius, shadows,
/// motion. Every screen uses these tokens, so the look stays consistent.
/// ===================================================================

/// Colours.
class KC {
  // Backgrounds (deep plum night).
  static const bg = Color(0xFF0C0711);
  static const bg2 = Color(0xFF150B1C);
  static const surface = Color(0xFF1D1126);
  static const surface2 = Color(0xFF281833);
  static const surface3 = Color(0xFF352040);
  static const stroke = Color(0x26FFD98C); // hairline gold
  static const strokeStrong = Color(0x4DFFD98C);

  // Brand gold.
  static const gold = Color(0xFFF7C948);
  static const gold2 = Color(0xFFFFE39A);
  static const goldDeep = Color(0xFFB9821C);
  static const goldInk = Color(0xFF3B2104); // text on gold

  // Status.
  static const success = Color(0xFF22C55E);
  static const successDeep = Color(0xFF0E7A3B);
  static const warning = Color(0xFFF5A524);
  static const danger = Color(0xFFF0435A);
  static const info = Color(0xFF3BA0FF);
  static const purple = Color(0xFF9B6BFF);

  // Text.
  static const ink = Color(0xFFFFF7EA);
  static const mute = Color(0xFFC9B8A8);
  static const dim = Color(0xFF8F7F86);

  // Card suits.
  static const red = Color(0xFFD7193A);
  static const black = Color(0xFF17131A);

  // Legacy names still used by a few widgets.
  static const darkText = goldInk;

  static const goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF1C2), Color(0xFFFAD269), Color(0xFFE8A631), Color(0xFFB9821C)],
    stops: [0.0, 0.32, 0.72, 1.0],
  );

  static const textGold = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFF8DC), Color(0xFFFFDD7A), Color(0xFFE2A23A), Color(0xFFFFE9A8)],
    stops: [0.0, 0.42, 0.7, 1.0],
  );

  static const greenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF6BF0A2), Color(0xFF22C55E), Color(0xFF0E7A3B)],
    stops: [0.0, 0.45, 1.0],
  );

  static const surfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2B1A36), Color(0xFF1A0F22)],
  );

  static const borderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE6A3), Color(0xFFB9821C), Color(0xFF6E4A12), Color(0xFFF7C948)],
    stops: [0.0, 0.4, 0.62, 1.0],
  );

  static const greyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF55505E), Color(0xFF2C2834)],
  );

  /// Page background: a soft spotlight from the top.
  static RadialGradient pageGradient(Color accent) => RadialGradient(
        center: const Alignment(0, -1.15),
        radius: 1.35,
        colors: [Color.lerp(accent, bg, .35)!, Color.lerp(accent, bg, .72)!, bg2, bg],
        stops: const [0.0, 0.3, 0.62, 1.0],
      );
}

/// Spacing scale (4-point grid).
class KS {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 20.0, xxl = 24.0, xxxl = 32.0;
}

/// Corner radius scale.
class KR {
  static const sm = 10.0, md = 14.0, lg = 20.0, xl = 26.0, pill = 999.0;
}

/// Shadows.
class KShadow {
  static const sm = [BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 3))];
  static const md = [BoxShadow(color: Color(0x80000000), blurRadius: 18, offset: Offset(0, 8))];
  static const lg = [BoxShadow(color: Color(0x99000000), blurRadius: 40, offset: Offset(0, 18))];
  static List<BoxShadow> glow(Color c, [double o = .45]) =>
      [BoxShadow(color: c.withValues(alpha: o), blurRadius: 24, spreadRadius: 1)];
}

/// Motion. Durations become zero when the phone asks for reduced motion.
class KMotion {
  static bool reduce = false;
  static Duration d(int ms) => reduce ? Duration.zero : Duration(milliseconds: ms);
  static Duration get fast => d(150);
  static Duration get base => d(250);
  static Duration get slow => d(400);
  static const curve = Curves.easeOutCubic;
  static const pop = Curves.easeOutBack;
}

/// Responsive type: sizes scale a little with the screen (0.88x on small phones, up to 1.15x on tablets).
class KT {
  static double scale = 1.0;

  static void update(Size size) {
    final s = min(size.width, size.height);
    scale = (s / 390).clamp(0.88, 1.15);
  }

  static double sz(double base) => base * scale;
}

List<String> _headFallback = const [];
List<String> _bodyFallback = const [];

/// Registers the bundled fonts for Gujarati, Bengali, Tamil and suit symbols (Hindi/Marathi are inside the main fonts).
void initFallbackFonts() {
  String? f(TextStyle s) => s.fontFamily;
  final sym = f(GoogleFonts.notoSansSymbols2());
  _headFallback = [
    for (final s in [
      GoogleFonts.balooBhai2(fontWeight: FontWeight.w800),
      GoogleFonts.balooDa2(fontWeight: FontWeight.w800),
      GoogleFonts.balooThambi2(fontWeight: FontWeight.w800),
    ])
      if (f(s) != null) f(s)!,
    if (sym != null) sym,
  ];
  _bodyFallback = [
    for (final s in [
      GoogleFonts.balooBhai2(fontWeight: FontWeight.w500),
      GoogleFonts.balooDa2(fontWeight: FontWeight.w500),
      GoogleFonts.balooThambi2(fontWeight: FontWeight.w500),
    ])
      if (f(s) != null) f(s)!,
    if (sym != null) sym,
  ];
}

/// Headline font: Baloo 2 (bold, friendly, made for Indian scripts).
TextStyle display(double size, {Color color = KC.ink, FontWeight weight = FontWeight.w800, double? height}) {
  final w = weight.value >= 700 ? FontWeight.w800 : FontWeight.w600;
  return GoogleFonts.baloo2(fontSize: KT.sz(size), fontWeight: w, color: color, height: height ?? 1.1)
      .copyWith(fontFamilyFallback: _headFallback);
}

/// Body font: Poppins (clear on small screens, has Hindi too).
TextStyle body(double size, {Color color = KC.ink, FontWeight weight = FontWeight.w500, double? height}) {
  final w = weight.value >= 700
      ? FontWeight.w700
      : weight.value >= 600
          ? FontWeight.w600
          : weight.value >= 500
              ? FontWeight.w500
              : FontWeight.w400;
  return GoogleFonts.poppins(fontSize: KT.sz(size), fontWeight: w, color: color, height: height ?? 1.3)
      .copyWith(fontFamilyFallback: _bodyFallback);
}

/// Numbers that should not jump around while counting.
TextStyle numStyle(double size, {Color color = KC.ink, FontWeight weight = FontWeight.w700}) =>
    body(size, color: color, weight: weight).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// Named text styles.
class Ty {
  static TextStyle get hero => display(40, height: 1.0);
  static TextStyle get h1 => display(26);
  static TextStyle get h2 => display(21);
  static TextStyle get h3 => display(17);
  static TextStyle get title => body(16, weight: FontWeight.w600);
  static TextStyle get bodyM => body(15);
  static TextStyle get bodyS => body(13, color: KC.mute);
  static TextStyle get caption => body(11.5, color: KC.mute);
  static TextStyle get button => display(17, color: KC.goldInk);
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: KC.bg,
    textTheme: base.textTheme.apply(
      fontFamily: GoogleFonts.poppins().fontFamily,
      fontFamilyFallback: _bodyFallback,
      bodyColor: KC.ink,
      displayColor: KC.ink,
    ),
    colorScheme: base.colorScheme.copyWith(primary: KC.gold, secondary: KC.gold2, surface: KC.surface),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: KC.gold, selectionColor: Color(0x55F7C948)),
    splashFactory: InkRipple.splashFactory,
  );
}

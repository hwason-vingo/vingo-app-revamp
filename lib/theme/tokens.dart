/// Vingo design tokens — transcribed 1:1 from the Figma "Tokens" page
/// (file 5O9okqX3nC2RU5GPTQ0YRO, node 2:3 / frame 20:68).
/// Primitives → semantic colour (Light / Dark) → dimension.
/// Do not hardcode hex values in screens; use `VTheme.of(context).colors`.
library;

import 'dart:math' as math;
import 'package:flutter/painting.dart';

// ── Primitive ramps (Figma 20:389) ────────────────────────────────────────
abstract final class Iris {
  static const c50 = Color(0xFFF4F1FF), c100 = Color(0xFFE8E2FF), c200 = Color(0xFFD0C4FF);
  static const c300 = Color(0xFFAE9AFF), c400 = Color(0xFF8B6CFF), c500 = Color(0xFF6E47FF);
  static const c600 = Color(0xFF5A2EF5), c700 = Color(0xFF4A20D6), c800 = Color(0xFF3A18A8);
  static const c900 = Color(0xFF24106B);
}

abstract final class Neutral {
  static const n0 = Color(0xFFFFFFFF), n25 = Color(0xFFF7F7F7), n50 = Color(0xFFF2F2F2);
  static const n100 = Color(0xFFEBEBEB), n200 = Color(0xFFDDDDDD), n300 = Color(0xFFB0B0B0);
  static const n400 = Color(0xFF929292), n500 = Color(0xFF6A6A6A), n600 = Color(0xFF484848);
  static const n700 = Color(0xFF3A3A3A), n800 = Color(0xFF2A2A2A), n850 = Color(0xFF1E1E1E);
  static const n900 = Color(0xFF222222), n950 = Color(0xFF121212), n1000 = Color(0xFF000000);
}

// ── Semantic colour (Light / Dark) ────────────────────────────────────────
class VColors {
  const VColors({
    required this.bgPrimary, required this.bgSecondary, required this.bgTertiary, required this.bgInverse,
    required this.bgBrand, required this.bgBrandPressed, required this.bgBrandSubtle,
    required this.bgLive, required this.bgLiveSubtle, required this.bgSuccessSubtle,
    required this.bgErrorSubtle, required this.bgWarningSubtle, required this.bgScrim, required this.bgGlass,
    required this.surfaceIris, required this.surfaceSky, required this.surfacePeach, required this.surfaceMint,
    required this.surfaceRose, required this.surfaceSun, required this.surfaceStone,
    required this.textPrimary, required this.textSecondary, required this.textTertiary, required this.textInverse,
    required this.textOnBrand, required this.textBrand, required this.textLive, required this.textSuccess,
    required this.textError, required this.textWarning,
    required this.borderDefault, required this.borderSubtle, required this.borderStrong, required this.borderBrand,
    required this.borderError,
    required this.iconPrimary, required this.iconSecondary, required this.iconTertiary, required this.iconInverse,
    required this.iconBrand, required this.iconLive, required this.iconSuccess,
  });

  // background
  final Color bgPrimary, bgSecondary, bgTertiary, bgInverse;
  final Color bgBrand, bgBrandPressed, bgBrandSubtle;
  final Color bgLive, bgLiveSubtle, bgSuccessSubtle, bgErrorSubtle, bgWarningSubtle;
  final Color bgScrim, bgGlass;
  // category surfaces
  final Color surfaceIris, surfaceSky, surfacePeach, surfaceMint, surfaceRose, surfaceSun, surfaceStone;
  // text
  final Color textPrimary, textSecondary, textTertiary, textInverse, textOnBrand, textBrand, textLive;
  final Color textSuccess, textError, textWarning;
  // border
  final Color borderDefault, borderSubtle, borderStrong, borderBrand, borderError;
  // icon
  final Color iconPrimary, iconSecondary, iconTertiary, iconInverse, iconBrand, iconLive, iconSuccess;

  /// Category surface by token name (data files keep the Figma token names).
  Color surface(Surface s) => switch (s) {
        Surface.iris => surfaceIris,
        Surface.sky => surfaceSky,
        Surface.peach => surfacePeach,
        Surface.mint => surfaceMint,
        Surface.rose => surfaceRose,
        Surface.sun => surfaceSun,
        Surface.stone => surfaceStone,
        Surface.brandSubtle => bgBrandSubtle,
        Surface.successSubtle => bgSuccessSubtle,
      };
}

/// Tint surfaces used by data (Figma `surface/category/*`, plus the two subtle backgrounds used by strips).
enum Surface { iris, sky, peach, mint, rose, sun, stone, brandSubtle, successSubtle }

const lightColors = VColors(
  bgPrimary: Color(0xFFFFFFFF), bgSecondary: Color(0xFFF7F7F7), bgTertiary: Color(0xFFEBEBEB), bgInverse: Color(0xFF222222),
  bgBrand: Color(0xFF5A2EF5), bgBrandPressed: Color(0xFF4A20D6), bgBrandSubtle: Color(0xFFF4F1FF),
  bgLive: Color(0xFFE8174A), bgLiveSubtle: Color(0xFFFFF0F3), bgSuccessSubtle: Color(0xFFEAF7EE),
  bgErrorSubtle: Color(0xFFFFF1EE), bgWarningSubtle: Color(0xFFFFF6E5),
  bgScrim: Color.fromRGBO(0, 0, 0, 0.4), bgGlass: Color.fromRGBO(255, 255, 255, 0.72),
  surfaceIris: Color(0xFFEEEAFF), surfaceSky: Color(0xFFE6F1FF), surfacePeach: Color(0xFFFFEEE2), surfaceMint: Color(0xFFE3F5EA),
  surfaceRose: Color(0xFFFFE9EF), surfaceSun: Color(0xFFFFF5D6), surfaceStone: Color(0xFFF1EEE9),
  textPrimary: Color(0xFF222222), textSecondary: Color(0xFF6A6A6A), textTertiary: Color(0xFF929292), textInverse: Color(0xFFFFFFFF),
  textOnBrand: Color(0xFFFFFFFF), textBrand: Color(0xFF5A2EF5), textLive: Color(0xFFE8174A), textSuccess: Color(0xFF008A05),
  textError: Color(0xFFC13515), textWarning: Color(0xFFB45F06),
  borderDefault: Color(0xFFDDDDDD), borderSubtle: Color(0xFFEBEBEB), borderStrong: Color(0xFF222222), borderBrand: Color(0xFF5A2EF5),
  borderError: Color(0xFFC13515),
  iconPrimary: Color(0xFF222222), iconSecondary: Color(0xFF6A6A6A), iconTertiary: Color(0xFFB0B0B0), iconInverse: Color(0xFFFFFFFF),
  iconBrand: Color(0xFF5A2EF5), iconLive: Color(0xFFE8174A), iconSuccess: Color(0xFF008A05),
);

const darkColors = VColors(
  bgPrimary: Color(0xFF121212), bgSecondary: Color(0xFF1E1E1E), bgTertiary: Color(0xFF2A2A2A), bgInverse: Color(0xFFFFFFFF),
  bgBrand: Color(0xFF6E47FF), bgBrandPressed: Color(0xFF5A2EF5), bgBrandSubtle: Color(0xFF24106B),
  bgLive: Color(0xFFE8174A), bgLiveSubtle: Color(0xFF3A1F28), bgSuccessSubtle: Color(0xFF1D3326),
  bgErrorSubtle: Color(0xFF3A1F28), bgWarningSubtle: Color(0xFF38311A),
  bgScrim: Color.fromRGBO(0, 0, 0, 0.6), bgGlass: Color.fromRGBO(255, 255, 255, 0.16),
  surfaceIris: Color(0xFF2A2346), surfaceSky: Color(0xFF1C2B3D), surfacePeach: Color(0xFF3A2A20), surfaceMint: Color(0xFF1D3326),
  surfaceRose: Color(0xFF3A1F28), surfaceSun: Color(0xFF38311A), surfaceStone: Color(0xFF2E2B27),
  textPrimary: Color(0xFFFFFFFF), textSecondary: Color(0xFFB0B0B0), textTertiary: Color(0xFF6A6A6A), textInverse: Color(0xFF222222),
  textOnBrand: Color(0xFFFFFFFF), textBrand: Color(0xFFAE9AFF), textLive: Color(0xFFE8174A), textSuccess: Color(0xFF3DBE5A),
  textError: Color(0xFFFF6B4A), textWarning: Color(0xFFF5A524),
  borderDefault: Color(0xFF3A3A3A), borderSubtle: Color(0xFF2A2A2A), borderStrong: Color(0xFFFFFFFF), borderBrand: Color(0xFF8B6CFF),
  borderError: Color(0xFFFF6B4A),
  iconPrimary: Color(0xFFFFFFFF), iconSecondary: Color(0xFFB0B0B0), iconTertiary: Color(0xFF484848), iconInverse: Color(0xFF222222),
  iconBrand: Color(0xFFAE9AFF), iconLive: Color(0xFFE8174A), iconSuccess: Color(0xFF3DBE5A),
);

// ── Spacing (Figma 20:542 — "page margin 24, section gap 40") ─────────────
abstract final class Spacing {
  static const double s2 = 2, s4 = 4, s6 = 6, s8 = 8, s12 = 12, s16 = 16, s20 = 20, s24 = 24;
  static const double s32 = 32, s40 = 40, s48 = 48, s64 = 64;
  static const double pageMargin = 24, sectionGap = 40;
}

// ── Radius (Figma 20:581) ─────────────────────────────────────────────────
abstract final class Radii {
  static const double none = 0, xs = 4, sm = 8, md = 12, lg = 16, xl = 20, x2l = 28, sheet = 32, full = 999;
}

// ── Elevation (Figma 20:611) ──────────────────────────────────────────────
// Each level = layered shadows exactly as in Figma (first = lowest), drawn on every platform.
enum Elevation { hairline, card, search, floating, sheet, glassChip }

class _Shadow {
  const _Shadow(this.x, this.y, this.blur, this.alpha, [this.spread = 0]);
  final double x, y, blur, alpha, spread;
}

const Map<Elevation, List<_Shadow>> _elevation = {
  Elevation.hairline: [_Shadow(0, 0, 0, 0.08, 1)],
  Elevation.card: [_Shadow(0, 1, 2, 0.06), _Shadow(0, 4, 16, 0.08)],
  Elevation.search: [_Shadow(0, 2, 6, 0.06), _Shadow(0, 6, 24, 0.10)],
  Elevation.floating: [_Shadow(0, 4, 12, 0.10), _Shadow(0, 12, 40, 0.16)],
  Elevation.sheet: [_Shadow(0, -4, 24, 0.12)],
  Elevation.glassChip: [_Shadow(0, 1, 3, 0.06), _Shadow(0, 4, 12, 0.10)],
};

/// CSS / Figma blur → Flutter blurRadius (Flutter sigma = r·0.57735 + 0.5, CSS sigma = blur / 2).
double _cssBlur(double blur) => blur <= 0 ? 0 : math.max(0, (blur / 2 - 0.5) / 0.57735);

/// Box shadows for an elevation token (same values as the web preview's CSS box-shadow).
List<BoxShadow> shadow(Elevation e) => [
      for (final l in _elevation[e]!)
        BoxShadow(
          color: Color.fromRGBO(0, 0, 0, l.alpha),
          offset: Offset(l.x, l.y),
          blurRadius: _cssBlur(l.blur),
          spreadRadius: l.spread,
        ),
    ];

// ── Typography (Figma 20:468 — Plus Jakarta Sans, Airbnb Cereal stand-in) ─
const String kFontFamily = 'PlusJakartaSans';

class VType {
  const VType(this.fontSize, this.lineHeight, this.weight, [this.letterSpacing = 0]);
  final double fontSize, lineHeight, letterSpacing;
  final FontWeight weight;

  TextStyle style(Color color) => TextStyle(
        fontFamily: kFontFamily,
        fontSize: fontSize,
        height: lineHeight / fontSize,
        leadingDistribution: TextLeadingDistribution.even,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color,
      );

  VType copyWith({double? fontSize, double? lineHeight, FontWeight? weight, double? letterSpacing}) => VType(
        fontSize ?? this.fontSize, lineHeight ?? this.lineHeight, weight ?? this.weight, letterSpacing ?? this.letterSpacing);
}

const _regular = FontWeight.w400, _medium = FontWeight.w500, _semi = FontWeight.w600, _bold = FontWeight.w700;

/// Figma text styles, camelCased (e.g. `T.bodyMediumStrong` = Body/Medium Strong).
abstract final class T {
  static const displayLarge = VType(34, 40, _bold, -0.8);
  static const displayNumber = VType(56, 60, _bold, -1.6);
  static const titleXL = VType(28, 32, _semi, -0.5);
  static const titleLarge = VType(24, 28, _semi, -0.4);
  static const titleMedium = VType(20, 24, _semi, -0.2);
  static const titleSmall = VType(18, 24, _semi, -0.2);
  static const headingSection = VType(20, 24, _semi, -0.3);
  static const headingCard = VType(15, 20, _semi, -0.1);
  static const bodyLarge = VType(16, 24, _regular);
  static const bodyLargeStrong = VType(16, 24, _semi);
  static const bodyMedium = VType(14, 20, _regular);
  static const bodyMediumStrong = VType(14, 20, _semi);
  static const bodySmall = VType(13, 18, _regular);
  static const bodySmallStrong = VType(13, 18, _semi);
  static const captionRegular = VType(12, 16, _regular);
  static const captionStrong = VType(12, 16, _semi);
  static const captionBadge = VType(11, 14, _bold, 0.1);
  static const labelTab = VType(10, 12, _medium, 0.1);
  static const labelButton = VType(16, 20, _semi);
  static const labelButtonSmall = VType(14, 18, _semi);
  static const labelChip = VType(14, 18, _medium);
  static const priceLarge = VType(18, 22, _semi, -0.2);
  static const priceMedium = VType(15, 20, _semi);
  static const priceBid = VType(40, 44, _bold, -1.2);

  /// Weight 800 is used only by the 'vingo' wordmark (Figma Welcome 13:54 / C 72:1922).
  static const wordmark = VType(36, 40, FontWeight.w800, -1.5);
}

/// Layout constants shared by every frame (Figma frames are 402 × 874).
abstract final class VLayout {
  static const double frameWidth = 402, frameHeight = 874;
  static const double statusBarHeight = 62, tabBarHeight = 83, homeIndicatorHeight = 34;
}

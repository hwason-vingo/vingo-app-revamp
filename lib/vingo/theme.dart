/// Tokens for the final Home + Events build, transcribed from the Figma pages
/// "Dev handoff · Final homepage" (714:15) and "Dev handoff - Final Events" (1327:16078),
/// file 5O9okqX3nC2RU5GPTQ0YRO. Names follow the Figma variable paths.
///
/// Everything in lib/vingo uses these — never hard-code a colour, font or shadow that exists here.
library;

import 'package:flutter/widgets.dart';

// ── Colour ───────────────────────────────────────────────────────────────
abstract final class VC {
  // Global semantic (vg/color/*)
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1A1A1A); // text/primary, bg/inverse, bg/action
  static const text2 = Color(0xFF5E5E5E); // text/secondary
  static const text3 = Color(0xFF8A8A8A); // text/tertiary
  static const bg2 = Color(0xFFF2F2F2); // bg/secondary
  static const wishCanvas = Color(0xFFF3F2F8); // Wish · Reeded glass page canvas (2481:1182)
  static const bg3 = Color(0xFFF6F6F6);
  static const line = Color(0xFFE8E8E8);
  static const slate700 = Color(0xFF3F4552);

  // Brand primitives (vg/brand/*)
  static const yellow500 = Color(0xFFFFDA2A);
  static const yellow200 = Color(0xFFFFE97F);
  static const yellow100 = Color(0xFFFFF4BF);
  static const yellow50 = Color(0xFFFFF5D6); // tint/yellow-50
  static const purple500 = Color(0xFFA875F4);
  static const purple200 = Color(0xFFCBACF8);
  static const purple100 = Color(0xFFE5D6FC);
  static const blue200 = Color(0xFF83CAFE);
  static const blue100 = Color(0xFFC1E5FF);
  static const green500 = Color(0xFF0ACE82);
  static const green200 = Color(0xFF6CE2B4);
  static const green100 = Color(0xFFB5F0D9);
  static const pink200 = Color(0xFFFDB9DF);
  static const pink100 = Color(0xFFFEDCEF);
  static const red500 = Color(0xFFFF4C36);
  static const red200 = Color(0xFFFF9486);
  static const sale = Color(0xFF008A05);
  static const sold = Color(0xFFE8174A);
}

// ── Type ─────────────────────────────────────────────────────────────────
/// Plus Jakarta Sans ships as static weights; Manrope and Onest are variable fonts, so the
/// weight is also passed as a `wght` font variation.
abstract final class VFont {
  static TextStyle pjs(double size, FontWeight w, Color c, {double? height, double? ls}) => TextStyle(
    fontFamily: 'PlusJakartaSans',
    fontSize: size,
    fontWeight: w,
    color: c,
    height: height,
    letterSpacing: ls,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  static TextStyle manrope(double size, FontWeight w, Color c, {double? height = 1.4, double? ls}) => TextStyle(
    fontFamily: 'Manrope',
    fontSize: size,
    fontWeight: w,
    fontVariations: [FontVariation('wght', w.value.toDouble())],
    color: c,
    height: height,
    letterSpacing: ls,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  static TextStyle onest(double size, FontWeight w, Color c, {double? height = 1.2, double? ls}) => TextStyle(
    fontFamily: 'Onest',
    fontSize: size,
    fontWeight: w,
    fontVariations: [FontVariation('wght', w.value.toDouble())],
    color: c,
    height: height,
    letterSpacing: ls,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  /// Geist (static weights 400 / 500 / 600) — Categories handoff meta, chips and sub-tile labels.
  static TextStyle geist(double size, FontWeight w, Color c, {double? height, double? ls}) => TextStyle(
    fontFamily: 'Geist',
    fontSize: size,
    fontWeight: w,
    color: c,
    height: height,
    letterSpacing: ls,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  // Named text styles from Figma ("Title/Large", "Body/Small Strong", …)
  static TextStyle get titleLarge => pjs(24, FontWeight.w600, VC.ink, height: 1.2, ls: -0.48);
  static TextStyle get bodySmallStrong => manrope(13, FontWeight.w700, VC.ink);
  static TextStyle get bodyMediumStrong => manrope(14, FontWeight.w700, VC.ink);
  static TextStyle get caption => manrope(12, FontWeight.w500, VC.text2);
}

// ── Shadow (Figma effect styles) ─────────────────────────────────────────
abstract final class VShadow {
  static const search = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 6), blurRadius: 20),
  ];
  static const pillSelected = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 10), blurRadius: 22),
  ];
  static const tabSelected = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 10), blurRadius: 20),
  ];
  static const navBar = [
    BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x1F1A1A1A), offset: Offset(0, 10), blurRadius: 28),
  ];
  static const navSelected = [
    BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x1A1A1A1A), offset: Offset(0, 4), blurRadius: 10),
  ];

  /// Drop card (Events) — scaled with the card.
  static List<BoxShadow> card([double k = 1]) => [
    BoxShadow(color: const Color(0x29000000), offset: Offset(0, 10.4 * k), blurRadius: 34.667 * k),
    BoxShadow(color: const Color(0x1A000000), offset: Offset(0, 3.467 * k), blurRadius: 10.4 * k),
  ];
  static const chip = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 3.467), blurRadius: 10.4),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 0.867), blurRadius: 2.6),
  ];
}

// ── Motion vocabulary ────────────────────────────────────────────────────
/// One place for timings so every screen moves the same way.
abstract final class VMotion {
  static const fast = Duration(milliseconds: 180);
  static const base = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 420);
  static const morph = Duration(milliseconds: 560); // Home ⇄ Events header morph
  static const theme = Duration(milliseconds: 250); // header canvas colour (Figma spec: 250 ms ease-out)
  static const Curve out = Cubic(0.22, 1, 0.36, 1); // ease-out-quint-ish, used for most entrances
  static const Curve inOut = Cubic(0.65, 0, 0.35, 1);
  static const Curve cue = Cubic(0.33, 0, 0.2, 1); // icon micro-cues
}

/// Figma frame = iPhone 16 Pro logical size.
abstract final class VFrame {
  static const double width = 402, height = 874;
  static const double figmaStatusBar = 47; // status bar height used in the handoff frames
}

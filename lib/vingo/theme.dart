/// Tokens for the final Home + Events build, transcribed from the Figma pages
/// "Dev handoff · Final homepage" (714:15) and "Dev handoff - Final Events" (1327:16078),
/// file 5O9okqX3nC2RU5GPTQ0YRO. Names follow the Figma variable paths.
///
/// Everything in lib/vingo uses these — never hard-code a colour, font or shadow that exists here.
library;

import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/widgets.dart';

// ── Theme mode ───────────────────────────────────────────────────────────
/// Light / dark switch. Light is the default; the only trigger for dark is the "Dark mode" switch on
/// the User tab (web deep link `&dark=1`). The phone's system setting is not followed.
///
/// Every token below is a getter that reads [dark], so a widget picks up the palette when it builds.
/// The app root remounts the whole tree when [mode] changes (lib/vingo/app.dart), so const widgets,
/// `initState` tweens and cached painters are rebuilt with the new palette too.
abstract final class VTheme {
  static final mode = ValueNotifier<bool>(false);
  static bool get dark => mode.value;

  /// Turns dark mode on or off — what the Dark mode switch calls. Before [mode] changes, the app
  /// root gets [beforeSwitch] to snapshot the current frame for its cross-fade.
  static Future<void> setDark(bool value) async {
    if (value == mode.value) return;
    await beforeSwitch?.call();
    mode.value = value;
  }

  /// Set by the app root (lib/vingo/app.dart) while it is mounted; see [setDark].
  static Future<void> Function()? beforeSwitch;

  /// [light] in light mode, [darkValue] in dark mode.
  static T pick<T>(T light, T darkValue) => mode.value ? darkValue : light;

  /// "Vingo 3D/*" art (Figma 3057:4797): [light] in light mode, its `<name>_dark.png` twin in dark.
  static String art3d(String light) => mode.value ? light.replaceFirst('.png', '_dark.png') : light;

  /// Status bar and Android navigation bar: transparent, dark icons in light, white in dark.
  static SystemUiOverlayStyle get systemUi => SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarIconBrightness: pick(Brightness.dark, Brightness.light),
    statusBarBrightness: pick(Brightness.light, Brightness.dark),
    systemNavigationBarColor: const Color(0x00000000),
    systemNavigationBarContrastEnforced: false,
    systemNavigationBarIconBrightness: pick(Brightness.dark, Brightness.light),
  );
}

// ── Colour ───────────────────────────────────────────────────────────────
/// Light values are the Dev handoff values; dark values are the Figma "Dark mode" variable mode
/// (Dark mode design system 2618:212, §05 Semantic tokens). The Figma variable each one follows is
/// named in the comment.
abstract final class VC {
  // Global semantic (vg/color/*)
  static Color get white => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF0F0F11)); // bg/primary, text/inverse
  static Color get ink => VTheme.pick(const Color(0xFF1A1A1A), const Color(0xFFF5F5F7)); // text/primary, bg/inverse, bg/action
  static Color get text2 => VTheme.pick(const Color(0xFF5E5E5E), const Color(0xFFB4B4BD)); // text/secondary
  static Color get text3 => VTheme.pick(const Color(0xFF8A8A8A), const Color(0xFF8E8E98)); // text/tertiary
  static Color get bg2 => VTheme.pick(const Color(0xFFF2F2F2), const Color(0xFF1A1A1D)); // bg/secondary
  static Color get wishCanvas => VTheme.pick(const Color(0xFFF3F2F8), const Color(0xFF0F0F11)); // Wish · Reeded glass page canvas (2481:1182) → night/50
  static Color get bg3 => VTheme.pick(const Color(0xFFF6F6F6), const Color(0xFF1A1A1D)); // collector-box/bg
  static Color get line => VTheme.pick(const Color(0xFFE8E8E8), const Color(0xFF2E2E33)); // border/subtle
  static Color get slate700 => VTheme.pick(const Color(0xFF3F4552), const Color(0xFFF5F5F7)); // nav/item/fg

  /// text/on-colour: white on photos, brand blocks and the pinned dark cards. Same in both modes.
  static const onColour = Color(0xFFFFFFFF);

  /// text/on-light-colour: ink on yellow, on white knobs and on pinned light cards. Same in both modes.
  static const onLightColour = Color(0xFF1A1A1A);

  // Brand primitives (vg/brand/*). Blocks of brand colour do not flip (surface/block/* "unchanged"),
  // so they stay const; the pale tints become the deep tints (surface/tint/*).
  static const yellow500 = Color(0xFFFFDA2A); // surface/block/yellow (unchanged)
  static Color get yellow200 => VTheme.pick(const Color(0xFFFFE97F), const Color(0xFF4A22B0)); // dark: Drops header violet top (never olive)
  static Color get yellow100 => VTheme.pick(const Color(0xFFFFF4BF), const Color(0xFF241052)); // bg/highlight, surface/tint/yellow; dark: violet 241052
  static Color get yellow50 => VTheme.pick(const Color(0xFFFFF5D6), const Color(0xFF241052)); // tint/yellow-50; dark: violet 241052
  static const purple500 = Color(0xFFA875F4); // surface/block/purple (unchanged)
  static const purple200 = Color(0xFFCBACF8);
  static Color get purple100 => VTheme.pick(const Color(0xFFE5D6FC), const Color(0xFF271C3A)); // surface/tint/purple
  static const blue200 = Color(0xFF83CAFE);
  static Color get blue100 => VTheme.pick(const Color(0xFFC1E5FF), const Color(0xFF1A243D)); // surface/tint/blue
  static const green500 = Color(0xFF0ACE82); // bg/trust (unchanged)
  static const green200 = Color(0xFF6CE2B4);
  static Color get green100 => VTheme.pick(const Color(0xFFB5F0D9), const Color(0xFF0F2E1C)); // surface/tint/green
  static const pink200 = Color(0xFFFDB9DF);
  static Color get pink100 => VTheme.pick(const Color(0xFFFEDCEF), const Color(0xFF38191F)); // surface/tint/pink
  static const red500 = Color(0xFFFF4C36); // bg/live (unchanged)
  static const red200 = Color(0xFFFF9486);
  static Color get sale => VTheme.pick(const Color(0xFF008A05), const Color(0xFF6CF394)); // card/save/fg, recent/discount
  static Color get sold => VTheme.pick(const Color(0xFFE8174A), const Color(0xFFF995AF)); // sold/ring, sold/item/price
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
/// In dark, shadows vanish on black: height comes from a lighter surface plus a hairline top edge
/// (Dark/Elevation 0–4, §06). The lists below are the drop-shadow parts of those effect styles; the
/// hairline is [VEdge].
abstract final class VShadow {
  static List<BoxShadow> get search => VTheme.pick(_search, _darkElevation2);
  static const _search = [
    BoxShadow(color: Color(0x0D000000), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 6), blurRadius: 20),
  ];
  static List<BoxShadow> get pillSelected => VTheme.pick(_pillSelected, _darkElevation2);
  static const _pillSelected = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 10), blurRadius: 22),
  ];
  static List<BoxShadow> get tabSelected => VTheme.pick(_tabSelected, _darkElevation2);
  static const _tabSelected = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 10), blurRadius: 20),
  ];
  static List<BoxShadow> get navBar => VTheme.pick(_navBar, _darkElevation3);
  static const _navBar = [
    BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x1F1A1A1A), offset: Offset(0, 10), blurRadius: 28),
  ];

  /// Home/Nav selected glass — the dark handoff keeps the same effect.
  static const navSelected = [
    BoxShadow(color: Color(0x0F1A1A1A), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x1A1A1A1A), offset: Offset(0, 4), blurRadius: 10),
  ];

  /// Drop card (Events) — scaled with the card. The card is pinned to light and the dark handoff
  /// keeps "Events/Drop card".
  static List<BoxShadow> card([double k = 1]) => [
    BoxShadow(color: const Color(0x29000000), offset: Offset(0, 10.4 * k), blurRadius: 34.667 * k),
    BoxShadow(color: const Color(0x1A000000), offset: Offset(0, 3.467 * k), blurRadius: 10.4 * k),
  ];

  /// Ink chip on the drop card (pinned to light, so it keeps its shadow).
  static const chip = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 3.467), blurRadius: 10.4),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 0.867), blurRadius: 2.6),
  ];

  // Drop-shadow parts of Dark/Elevation 1–4 (§06, 2635:1407).
  static const darkElevation1 = [BoxShadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 8)];
  static const _darkElevation2 = [
    BoxShadow(color: Color(0x4D000000), offset: Offset(0, 2), blurRadius: 6),
    BoxShadow(color: Color(0x73000000), offset: Offset(0, 6), blurRadius: 20),
  ];
  static const darkElevation2 = _darkElevation2;
  static const _darkElevation3 = [
    BoxShadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 8),
    BoxShadow(color: Color(0x8C000000), offset: Offset(0, 12), blurRadius: 32),
  ];
  static const darkElevation3 = _darkElevation3;
  static const darkElevation4 = [BoxShadow(color: Color(0x99000000), offset: Offset(0, -8), blurRadius: 40)];
}

/// The bright top hairline of Dark/Elevation 0–4 (an inner shadow `0 1 0` in Figma). Transparent in
/// light mode, so it can be added to any light decoration without changing it.
abstract final class VEdge {
  static Color get hairline => VTheme.pick(const Color(0x00FFFFFF), const Color(0x0FFFFFFF)); // Elevation 0 / 1
  static Color get search => VTheme.pick(const Color(0x00FFFFFF), const Color(0x14FFFFFF)); // Elevation 2
  static Color get floating => VTheme.pick(const Color(0x00FFFFFF), const Color(0x1AFFFFFF)); // Elevation 3 / 4

  /// Hairline around photos in dark ("Photos are never dimmed and get a hairline edge"): veil white-10.
  static Color get photo => VTheme.pick(const Color(0x00FFFFFF), const Color(0x1AFFFFFF));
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

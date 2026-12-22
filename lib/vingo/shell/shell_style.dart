/// Header + bottom-nav component tokens for dark mode (Figma "Dev handoff · Homepage dark mode"
/// 2695:4453 — 02 Header, 08 Bottom nav; Drops header: "Dev handoff - Final Events" dark page,
/// 09 Header & bottom nav · Events mode 2711:11005).
///
/// Every getter returns the value the light build already used (Dev handoff · Final homepage), so light
/// is unchanged; the dark branch is the Figma "Dark mode" / "Dark mode · Events" value.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

abstract final class ShellC {
  /// header/fg, header/tab/fg, nav/item/fg: tint for the single-colour SVGs that are drawn in ink
  /// (logo, pin, chevron, search, tab glyphs, nav icons). `null` in light = the SVG as exported.
  static Color? get icon => VTheme.dark ? const Color(0xFFF5F5F7) : null;

  // ── Search bar (header/search/*) ──
  static Color get searchBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF242428)); // night/200
  /// 1 px inside border, veil/white-10 (dark only).
  static Border? get searchBorder => VTheme.dark ? Border.all(color: const Color(0x1AFFFFFF)) : null;

  // ── Signed-in icon buttons (Home/Header icon button) ──
  static Color get iconButtonBg => VTheme.pick(const Color(0xE0FFFFFF), const Color(0xFF242428));
  static Color get iconButtonRim => VTheme.pick(const Color(0xFFFFFFFF), const Color(0x1AFFFFFF));
  static Color get unreadDotRim => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF242428));

  // ── Promo pills (header/pill/*) — dark: glass on the canvas, no shadow ──
  static Color get pillDefaultBg => VTheme.pick(const Color(0x8CFFFFFF), const Color(0x1AFFFFFF));
  static Color get pillSelectedBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0x33FFFFFF));
  static Color get pillSelectedBorder => VTheme.pick(const Color(0xFFFFFFFF), const Color(0x52FFFFFF));

  // ── Category tab (header/tab/selected/bg) — dark: white @20 %, no shadow ──
  static Color get tabSelectedBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0x33FFFFFF));

  // ── Canvas fade (Fade · 0 → 100 %) ──
  // Light: white 0 / 30 / 55 / 86 / 100 % at 0 / 45 / 70 / 88 / 100 %. Dark category themes:
  // night/50 0 / 30 / 58 / 88 / 100 % at 0 / 42 / 65 / 82 / 93 %; the dark Drops header keeps the light stops.
  static const fadeAlphas = [0x00, 0x4D, 0x8C, 0xDB, 0xFF];
  static const fadeStops = [0.0, .45, .7, .88, 1.0];
  static const darkFadeAlphas = [0x00, 0x4D, 0x94, 0xE0, 0xFF];
  static const darkFadeStops = [0.0, .42, .65, .82, .93];

  /// Dark Drops header (Home/Header · Drops selected, Dark mode · Events): a yellow sweep from the top
  /// right — start/yellow → deep/yellow/950 → 900 → 700 at 42° (CSS angle, stops 8 / 34 / 63 / 102 %
  /// of the 402 × 277 canvas) …
  static const dropsSweep = LinearGradient(
    begin: Alignment(-0.7927, 1.2721),
    end: Alignment(0.8270, -1.3270),
    colors: [Color(0xFF17180A), Color(0xFF2A240C), Color(0xFF5D530E), Color(0xFF7D6912)],
    stops: [0.0780, 0.3362, 0.6128, 1.0],
  );

  /// … that sinks into the #0F0F11 canvas before the tabs (night/50 0 / 10 / 75 / 100 %).
  static const dropsSink = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x000F0F11), Color(0x1A0F0F11), Color(0xBF0F0F11), Color(0xFF0F0F11)],
    stops: [0, .35, .7, 1],
  );

  /// The sweep's top row (x = 0 … 402 at y = 0): fills the pull-down run-up and the status-bar scrim
  /// above the dark Drops header so they continue its colour.
  static const dropsTopRow = [Color(0xFF3A330D), Color(0xFF544A0E), Color(0xFF64580F), Color(0xFF706010), Color(0xFF7B6812)];

  // ── Bottom nav (nav/*) ──
  static Color get navBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF242428)); // nav/bg
  /// 1 px inside border, veil/white-10 (dark only).
  static Border? get navBorder => VTheme.dark ? Border.all(color: const Color(0x1AFFFFFF)) : null;
  /// Glass rim of the selected chip (white; softened on dark, where Figma draws it 0.1 px).
  static Color get navChipRim => VTheme.pick(const Color(0xFFFFFFFF), const Color(0x33FFFFFF));
  /// Dark mode · Events: nav/item/selected/bg = veil/yellow-20; the icon stays #F5F5F7.
  static Color get eventsSelectedBg => VTheme.pick(const Color(0x33FFE97F), const Color(0x33FFDA2A));
  static Color get eventsSelectedFg => VTheme.pick(const Color(0xFF997400), const Color(0xFFF5F5F7));
}

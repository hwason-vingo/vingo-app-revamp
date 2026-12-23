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

  /// Dark Drops header (Home/Header · Drops selected, Events dark mode 2711:11008): violet
  /// #4A22B0 → #24124F @50 → #0F0F11 down the 402 × 277 canvas …
  static const dropsSweep = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF4A22B0), Color(0xFF24124F), Color(0xFF0F0F11)],
    stops: [0, .5, 1],
  );

  /// … with a pink glow top right and a blue glow top left ([DropsGlowPainter]) …
  /// … and a sink into the #0F0F11 canvas before the tabs (0 / 12 % / 100 %).
  static const dropsSink = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x000F0F11), Color(0x1F0F0F11), Color(0xFF0F0F11)],
    stops: [0, .5, 1],
  );

  /// The canvas' top row (x = 0 … 402 at y = 0): fills the pull-down run-up and the status-bar scrim
  /// above the dark Drops header so they continue its colour.
  static const dropsTopRow = [Color(0xFF4F43C9), Color(0xFF4E3AC2), Color(0xFF572EC0), Color(0xFF7632C9), Color(0xFFB757C9)];

  /// Drops underline (gold #FFCB2E in dark).
  static Color get dropsUnderline => VTheme.pick(VC.ink, const Color(0xFFFFCB2E));

  // ── Bottom nav (nav/*) ──
  static Color get navBg => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF242428)); // nav/bg
  /// 1 px inside border, veil/white-10 (dark only).
  static Border? get navBorder => VTheme.dark ? Border.all(color: const Color(0x1AFFFFFF)) : null;
  /// Glass rim of the selected chip (white; softened on dark, where Figma draws it 0.1 px).
  static Color get navChipRim => VTheme.pick(const Color(0xFFFFFFFF), const Color(0x33FFFFFF));
  /// Dark mode · Events (revised): the selected item is clear glass — white 6 % fill, white 8 % rim —
  /// with its icon and label in gold #FFD23F.
  static Color get eventsSelectedBg => VTheme.pick(const Color(0x33FFE97F), const Color(0x0FFFFFFF));
  static Color get eventsSelectedFg => VTheme.pick(const Color(0xFF997400), const Color(0xFFFFD23F));
  static Color get eventsSelectedRim => VTheme.pick(navChipRim, const Color(0x14FFFFFF));

  /// Pill padding around the items: 4 on every side. Dark draws a 1 px [navBorder] that the
  /// Container adds to the padding, so dark pads 3 to keep the 52-tall item centred (4 / 4).
  static EdgeInsets get navPadding => EdgeInsets.all(VTheme.pick(4.0, 3.0));
}

/// The two glows of the dark Drops header canvas (402 × 277 grid, scaled to the box): pink
/// #FF7AD9 60 % → #C44BFF 30 % @40 → 0 at the top-right corner (radii 287 × 146), blue #5A8BFF
/// 35 % → 0 at (22, 0) (radii 223 × 126).
class DropsGlowPainter extends CustomPainter {
  const DropsGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final kx = size.width / 402, ky = size.height / 277;
    void glow(Offset c, double rx, double ry, List<Color> colors, List<double> stops) {
      canvas
        ..save()
        ..translate(c.dx * kx, c.dy * ky)
        ..scale(rx * kx / (ry * ky), 1);
      final r = ry * ky;
      canvas
        ..drawCircle(
          Offset.zero,
          r,
          Paint()..shader = RadialGradient(colors: colors, stops: stops).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
        )
        ..restore();
    }

    glow(const Offset(402, 0), 287.14, 145.79, const [Color(0x99FF7AD9), Color(0x4DC44BFF), Color(0x007A3FF2)], const [0, .4, 1]);
    glow(const Offset(22.333, 0), 223.33, 125.91, const [Color(0x595A8BFF), Color(0x005A8BFF)], const [0, 1]);
  }

  @override
  bool shouldRepaint(DropsGlowPainter old) => false;
}

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Tokens for the "Make a wish" Orb flow (Figma Wish page 1918:2665, Orb row: "Wish · Orb · 01 Idle"
/// 2972:8782 … "13 Sheet · Match 3" 2978:9322, motion in "Wish · Orb · Animation" 2977:8668).
///
/// There is no dark Orb frame in Figma. Dark follows the Dark mode design system the way the rest of
/// the app does: the canvas is night/50 (#0F0F11), text #F5F5F7, the pastel aura and swirl keep their
/// hues (they read as glow on black), glass turns into a smoked veil with a faint white rim, and the
/// sheet's pastel tints become deep tints of the same hue.
abstract final class WishC {
  /// Page gradient behind the header and the aura (Figma frame fill: #CDBBF7 → #F1EEF8 @30 % → #F4F3F8).
  static List<Color> get page => VTheme.pick(
    const [Color(0xFFCDBBF7), Color(0xFFF1EEF8), Color(0xFFF4F3F8)],
    const [Color(0xFF2A2045), Color(0xFF15131B), Color(0xFF0F0F11)],
  );
  static const pageStops = [0.0, 0.3, 1.0];

  /// Aura / swirl blobs (muted: Violet, Sky, Amber, Rose).
  static const violet = Color(0xFFA898E6), sky = Color(0xFFA8BCE8), amber = Color(0xFFEDCDA4), rose = Color(0xFFE3B3CB);
  static double get auraOpacity => VTheme.pick(0.85, 0.5);

  /// Thinking-step icons (Figma #5A2EF5, brand iris). Dark: a lighter iris that holds on night/50.
  static Color get iris => VTheme.pick(const Color(0xFF5A2EF5), const Color(0xFFB7A3FF));

  /// Wish ball: pearl body, white inner glow, soft violet drop shadow.
  static Color get ballBody => VTheme.pick(const Color(0xFFF6F4FB), const Color(0xFF1D1A26));
  static Color get ballGlow => VTheme.pick(const Color(0xFFFFFFFF), const Color(0x33FFFFFF));
  static Color get ballShadow => VTheme.pick(const Color(0x298B7BD8), const Color(0x80000000));

  /// Glass (Figma "Glass/Floating"): wish dialog, close button, View deal.
  static Color get glassFill => VTheme.pick(const Color(0xA6FFFFFF), const Color(0xB81C1C21));
  static Color get glassFillStrong => VTheme.pick(const Color(0x99FFFFFF), const Color(0xCC1C1C21));
  static Color get glassRim => VTheme.pick(const Color(0xE6FFFFFF), const Color(0x1FFFFFFF));
  static List<BoxShadow> get glassShadow => VTheme.pick(
    const [
      BoxShadow(color: Color(0x1F000000), offset: Offset(0, 10), blurRadius: 32),
      BoxShadow(color: Color(0x0F000000), offset: Offset(0, 1), blurRadius: 3),
    ],
    const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 10), blurRadius: 32)],
  );

  /// Scrim over the page while the sheet is up (measured from frame 10: #F4F2F6 at 40 %).
  static Color get scrim => VTheme.pick(const Color(0x66F4F2F6), const Color(0x99000000));

  /// Sheet base, loading skeleton and the five per-match tints (top → 55 % → bottom).
  static Color get sheetBase => VTheme.pick(const Color(0xFFF4F1FA), const Color(0xFF16151A));
  static Color get skeleton => VTheme.pick(const Color(0xFFE6DFF4), const Color(0xFF24222B));
  static List<List<Color>> get tints => VTheme.pick(
    const [
      [Color(0xFFF5F2FC), Color(0xFFE2DAF7), Color(0xFFCEC2F1)],
      [Color(0xFFFBF3F7), Color(0xFFF1DCE7), Color(0xFFE6C6D7)],
      [Color(0xFFFBF6EF), Color(0xFFF2E4CF), Color(0xFFE8D2B0)],
      [Color(0xFFF1F5FC), Color(0xFFDBE5F5), Color(0xFFC3D3EE)],
      [Color(0xFFF1F7F4), Color(0xFFDAEBE2), Color(0xFFC1DDCF)],
    ],
    const [
      [Color(0xFF16151A), Color(0xFF1E1A2B), Color(0xFF2C2445)],
      [Color(0xFF16151A), Color(0xFF231A21), Color(0xFF3A2433)],
      [Color(0xFF16151A), Color(0xFF221E18), Color(0xFF3A2F20)],
      [Color(0xFF16151A), Color(0xFF181D27), Color(0xFF22304A)],
      [Color(0xFF16151A), Color(0xFF17201C), Color(0xFF1F3A2E)],
    ],
  );
  static Color get sheen => VTheme.pick(const Color(0x8CFFFFFF), const Color(0x0FFFFFFF));
  static Color get sheetShadow => VTheme.pick(const Color(0x1F5B4A9A), const Color(0x80000000));

  /// Card photo tone (Figma "Tone": clear to 45 %, #2A2340 @50 % at 72 %, @92 % at the bottom).
  static const tone = [Color(0x002A2340), Color(0x002A2340), Color(0x802A2340), Color(0xEB2A2340)];
  static const toneStops = [0.0, 0.45, 0.72, 1.0];
  static const cardChip = Color(0x3DFFFFFF);
  static Color get cardShadow => VTheme.pick(const Color(0x2E6B5CA8), const Color(0x80000000));
}

/// Motion of the Orb flow, in ms from the moment the wish is sent (Figma "Wish · Orb · Animation"
/// 2977:8668, latest cut: send 3.3 s, gather 3.5–4.2 s, ~2 s per thinking step, no burst ripple,
/// the ball softly opens back into the gradient and the sheet rises with it).
abstract final class WishT {
  static const uiOut = (0, 400); // hero + wish dialog fade away
  static const gather = (200, 900); // aura shrinks into the ball (scale 0.44, up to the ball centre)
  static const ballIn = (200, 1100); // ball springs in from 0.42
  static const stepsIn = (1150, 1500);
  static const stepStart = 1400, stepLen = 2000, steps = 3; // ≈ 2 s per step
  static const checkPop = 350;
  static const stepsOut = (7400, 7650);
  static const open = (7650, 8550); // ball opens back into the gradient
  static const sheetAt = 7900; // the sheet rises while the gradient opens
  static const total = 8600;

  static const Curve exp = Cubic(0.32, 0.72, 0, 1); // EXP
  static const Curve smooth = Cubic(0.65, 0, 0.35, 1); // SMOOTH
  static const Curve soft = Cubic(0.22, 1, 0.36, 1); // SOFT
  static const Curve sheet = Cubic(0.2, 0.9, 0.25, 1); // SHEET
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1); // ball / check pop (soft overshoot)

  /// Progress of [ms] through the window [w] (0 before, 1 after), through [curve].
  static double p(double ms, (int, int) w, [Curve curve = Curves.linear]) {
    final t = ((ms - w.$1) / (w.$2 - w.$1)).clamp(0.0, 1.0);
    return curve.transform(t);
  }
}

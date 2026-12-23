/// Dark-mode paint recipes for the Events flow (drops, PDP, bid, checkout, end of bid), from
/// "Dev handoff · Events dark mode" (2711:212) · 00 Read me + 01 Foundations (2711:11164).
///
/// Nothing here is used in light mode: callers pick these only when [VTheme.dark] is on, so the
/// light build keeps its exact paints.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// A CSS / Figma `linear-gradient(<deg>, …)` on any box: the gradient line runs through the
/// centre at [degrees] (0 = to top, 90 = to right) and is long enough to reach the corners, the
/// same as the `linear-gradient(133deg, …)` strings in the handoff.
class CssAngle extends GradientTransform {
  const CssAngle(this.degrees);
  final double degrees;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    if (bounds.width <= 0) return null;
    final t = degrees * math.pi / 180;
    final dx = math.sin(t), dy = -math.cos(t);
    final len = (bounds.width * dx).abs() + (bounds.height * dy).abs();
    final c = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..rotateZ(math.atan2(dy, dx))
      ..scaleByDouble(len / bounds.width, 1, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}

/// `linear-gradient(<degrees>, colors at stops)`.
LinearGradient cssGradient(double degrees, List<Color> colors, [List<double>? stops]) => LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: colors,
  stops: stops,
  transform: CssAngle(degrees),
);

/// Read me "Colour recipe": every coloured pill, chip and card is a diagonal sweep
/// `start/hue` → `deep/hue/950` → `deep/hue/900` → `deep/hue/700` with a 1 px `rim/hue` edge at
/// 12 % and `soft/hue` text. Green = winning, yellow = outbid / countdown, red = behind / live,
/// purple = verification, blue = condition, grey = neutral.
class DarkHue {
  const DarkHue(this.start, this.deep950, this.deep900, this.deep700, this.rim, this.soft, {this.deep800});
  final Color start, deep950, deep900, deep700, rim, soft;
  final Color? deep800;

  static const green = DarkHue(
    Color(0xFF0A1B11), Color(0xFF0F2E1C), Color(0xFF164C28), Color(0xFF1C8B46), Color(0xFF8CD8AA), Color(0xFFA6F2C3),
    deep800: Color(0xFF1A6836),
  );
  static const yellow = DarkHue(
    // Revised dark page: amber, never olive (gold stays bright; FFC933 rim, FFE27A text).
    Color(0xFF1C1205), Color(0xFF2E1D07), Color(0xFF4F3008), Color(0xFF7A4A0A), Color(0xFFFFC933), Color(0xFFFFE27A),
    deep800: Color(0xFF9A5E0C),
  );
  static const red = DarkHue(
    Color(0xFF211111), Color(0xFF371B1A), Color(0xFF5F272A), Color(0xFFAD3F42), Color(0xFFDCAEAE), Color(0xFFFAD1D2),
    deep800: Color(0xFF934447),
  );
  static const purple = DarkHue(
    Color(0xFF181121), Color(0xFF271C3A), Color(0xFF3D2C63), Color(0xFF6B50BB), Color(0xFFBFB3DB), Color(0xFFE5D8FB),
    deep800: Color(0xFF6143A3),
  );
  static const blue = DarkHue(
    Color(0xFF10151B), Color(0xFF1A243D), Color(0xFF243C5E), Color(0xFF466AA4), Color(0xFF98B0D6), Color(0xFFD1E4FC),
    deep800: Color(0xFF345288),
  );
  static const pink = DarkHue(
    Color(0xFF1E0F14), Color(0xFF38191F), Color(0xFF602332), Color(0xFFAF415E), Color(0xFFF5B0C3), Color(0xFFFAD1DD),
  );
  static const orange = DarkHue(
    Color(0xFF1E1010), Color(0xFF331918), Color(0xFF602625), Color(0xFFAB4246), Color(0xFFF5BABC), Color(0xFFF8CBCC),
  );
  static const grey = DarkHue(
    Color(0xFF141414), Color(0xFF232323), Color(0xFF373737), Color(0xFF696969), Color(0xFFD2D2D2), Color(0xFFE4E4E4),
    deep800: Color(0xFF4E4E4E),
  );

  /// The 1 px edge: `rim/hue` at 12 %.
  Color get edge => rim.withAlpha(0x1F);

  /// Pills and chips (Figma handle stops 8.3 / 33.3 / 62.5 / 91.7 %).
  LinearGradient pill([double degrees = 135]) =>
      cssGradient(degrees, [start, deep950, deep900, deep700], const [0.083333, 0.33333, 0.625, 0.916667]);

  /// Discs, avatars and the timer (stops 0 / 30 / 65 / 100 %).
  LinearGradient disc([double degrees = 135]) =>
      cssGradient(degrees, [start, deep950, deep900, deep700], const [0, 0.3, 0.65, 1]);

  /// Pill box: sweep + rim edge.
  BoxDecoration pillBox({double radius = 999, double degrees = 135, List<BoxShadow>? shadows}) => BoxDecoration(
    gradient: pill(degrees),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: edge),
    boxShadow: shadows,
  );

  /// Disc box: sweep + rim edge.
  BoxDecoration discBox({double degrees = 135, List<BoxShadow>? shadows}) => BoxDecoration(
    gradient: disc(degrees),
    shape: BoxShape.circle,
    border: Border.all(color: edge),
    boxShadow: shadows,
  );
}

/// Dark primitives the Events flow names (01 Foundations · "Dark primitives").
abstract final class DarkInk {
  static const night50 = Color(0xFF0F0F11);
  static const night100 = Color(0xFF1A1A1D);
  static const night200 = Color(0xFF242428);
  static const night300 = Color(0xFF2E2E33);
  static const night400 = Color(0xFF3A3A41);
  static const night500 = Color(0xFF5C5C66);
  static const night600 = Color(0xFF8E8E98);
  static const night700 = Color(0xFFB4B4BD);
  static const night900 = Color(0xFFF5F5F7);

  // Revised dark page: bright gold only (FFD84A / FFEFA6), never the old olive.
  static const accentYellow = Color(0xFFFFD84A);
  static const softYellow = Color(0xFFFFEFA6);
  static const accentGreen = Color(0xFF6CF394);
  static const accentRed = Color(0xFFF19B9A);

  static const veilWhite10 = Color(0x1AFFFFFF);
  static const veilWhite24 = Color(0x3DFFFFFF);

  /// Primary buttons in dark: accent/yellow → soft/yellow (the screens' "yellow" CTA).
  static LinearGradient cta([double degrees = 135]) =>
      cssGradient(degrees, const [accentYellow, softYellow], const [0.083333, 0.916667]);

  /// Dark/Elevation 3 Floating (bars, pills, CTAs, leader tile, reaction button) — drop shadows;
  /// the inner 0 1 0 white-10 hairline is [InsetHairline].
  static const elevation3 = [
    BoxShadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 8),
    BoxShadow(color: Color(0x8C000000), offset: Offset(0, 12), blurRadius: 32),
  ];

  /// Status pill / timer drop shadow (drop-shadow 0 2 4 #00000066, 0 12 16 #0000008C).
  static const pillDrop = [
    BoxShadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 4),
    BoxShadow(color: Color(0x8C000000), offset: Offset(0, 12), blurRadius: 16),
  ];

  /// Dark/Elevation 1 Card (info chips, similar cards).
  static const elevation1 = [BoxShadow(color: Color(0x66000000), offset: Offset(0, 2), blurRadius: 8)];

  /// Dark/Elevation 4 Sheet.
  static const elevation4 = [BoxShadow(color: Color(0x99000000), offset: Offset(0, -8), blurRadius: 40)];
}

/// The inner `0 1 0 #FFFFFF1A` top hairline of the dark elevation styles, painted over a rounded
/// box (use as a `foregroundDecoration`-like overlay).
class InsetHairline extends StatelessWidget {
  const InsetHairline({super.key, required this.radius, this.color = DarkInk.veilWhite10, this.child});
  final double radius;
  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(foregroundPainter: _HairlinePainter(radius, color), child: child);
}

class _HairlinePainter extends CustomPainter {
  _HairlinePainter(this.radius, this.color);
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(radius, size.shortestSide / 2);
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));
    canvas.save();
    canvas.clipRRect(rr);
    // Outer shape minus the shape moved down 1 px = a 1 px light lip along the top edge.
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(rr)
      ..addRRect(rr.shift(const Offset(0, 1)));
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HairlinePainter old) => old.radius != radius || old.color != color;
}

/// [light] in light mode; the transparent "Events 3D/*" export in dark (the light PNGs have a
/// white disc baked in). Covers the six icons the dark page re-exports.
String icon3dFor(String light) {
  if (!VTheme.dark) return light;
  const map = {
    'assets/vingo/bid/i3d_check.png': 'assets/vingo/bid/i3d_check_dark.png',
    'assets/vingo/bid/i3d_truck.png': 'assets/vingo/bid/i3d_truck_dark.png',
    'assets/vingo/bid/i3d_shield.png': 'assets/vingo/bid/i3d_shield_dark.png',
    'assets/vingo/bid/i3d_pin.png': 'assets/vingo/bid/i3d_pin_dark.png',
    'assets/vingo/bid/i3d_gavel.png': 'assets/vingo/bid/i3d_gavel_dark.png',
    'assets/vingo/bid/i3d_eye.png': 'assets/vingo/bid/i3d_eye_dark.png',
    'assets/vingo/bid/co_3d_check.png': 'assets/vingo/bid/i3d_check_dark.png',
    'assets/vingo/bid/co_3d_pin.png': 'assets/vingo/bid/i3d_pin_dark.png',
    'assets/vingo/bid/co_3d_truck.png': 'assets/vingo/bid/i3d_truck_dark.png',
    'assets/vingo/bid/co_3d_shield.png': 'assets/vingo/bid/i3d_shield_dark.png',
  };
  return map[light] ?? light;
}

/// Tint for a single-colour SVG icon: none in light (the asset's own colour), [dark] in dark.
Color? darkTint(Color dark) => VTheme.dark ? dark : null;

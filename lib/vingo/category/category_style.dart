/// Colour tokens and paint helpers shared by Categories, Explore and Pets that are not global `VC`
/// tokens. Light values are the "Dev handoff · Categories / Explore / Pets" values the screens were
/// built with; dark values are the "Dark mode" handoffs (Categories 2709:36503, Explore 2710:9721,
/// Pets 2744:212). Every getter is light-first, so light mode is unchanged.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme.dart';

abstract final class CatC {
  /// filter-card/label · sub-tile/stroke-selected · sub-tile/label-selected.
  static Color get label => VTheme.pick(const Color(0xFF171B24), const Color(0xFFF5F5F7));

  /// filter-card/meta · sub-tile/label.
  static Color get meta => VTheme.pick(const Color(0xFF5A616F), const Color(0xFFB4B4BD));

  /// Category/Chip default and Budget chip fill → bg/tertiary.
  static Color get chip => VTheme.pick(const Color(0xFFF2F2F4), const Color(0xFF242428));

  /// Selected chip / applied Filters button: label colour fill, inverse text.
  static Color get chipOn => label;
  static Color get chipOnFg => VC.white;

  /// Home/Carousel dots (dots/inactive · dots/active).
  static Color get dotIdle => VTheme.pick(const Color(0xFFD1D1D1), const Color(0xFF3A3A41));
  static Color get dotOn => VC.ink;

  /// Banner card fallback under the photo (banner/fallback).
  static Color get bannerFallback => VTheme.pick(const Color(0xFF222222), const Color(0xFF242428));

  /// Sheet (Pets/Live pets sheet): grabber, divider, secondary button stroke, fill.
  static Color get sheet => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF1A1A1D));
  static Color get grabber => VTheme.pick(const Color(0xFFD9DCE1), const Color(0xFF5C5C66));
  static Color get sheetStroke => VTheme.pick(const Color(0xFFD9DCE1), const Color(0xFF3A3A41));
  static Color get divider => VTheme.pick(const Color(0xFFEEF0F3), const Color(0xFF3A3A41));

  /// Secondary button fill on the sheet (cta/secondary/bg).
  static Color get secondaryFill => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF242428));

  /// bg/scrim behind sheets.
  static Color get scrim => VTheme.pick(VC.ink.withValues(alpha: 0.45), const Color(0xFF000000).withValues(alpha: 0.64));

  /// Policy link / rule icons on the sheet → accent/cyan in dark.
  static Color get accent => VTheme.pick(const Color(0xFF0E7A6A), const Color(0xFF53E5F2));

  /// Search field fill (header/search/bg) and the round back button on results (bg/tertiary).
  static Color get field => VTheme.pick(const Color(0xFFFFFFFF), const Color(0xFF242428));

  /// Glass tag fill on Explore posters and the Live pets card (`Explore/color/glass-fill`): white
  /// glass in light, solid bg/primary in dark.
  static Color glassFill(double lightAlpha) =>
      VTheme.pick(const Color(0xFFFFFFFF).withValues(alpha: lightAlpha), const Color(0xFF0F0F11));

  /// icon/secondary (clear button, …).
  static Color get iconSecondary => VTheme.pick(const Color(0xFF8A909C), const Color(0xFFB4B4BD));
}

/// CSS `linear-gradient(<angle>deg, …)` as Figma exports it: the gradient line runs through the
/// centre of the painted box at [angle] (0 = up, clockwise) and is long enough to reach the corners.
/// With no [angle] it is CSS "to bottom right" for the box being painted — the Category glow recipe
/// (`scrim → tint → theme`), whose angle depends on the card's aspect ratio.
class CssGradient extends LinearGradient {
  const CssGradient({this.angle, required super.colors, super.stops});

  /// Degrees; null = "to bottom right".
  final double? angle;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final deg = angle ?? 180 - math.atan2(rect.height, rect.width) * 180 / math.pi;
    final a = deg * math.pi / 180;
    final d = Offset(math.sin(a), -math.cos(a));
    final len = (rect.width * d.dx).abs() + (rect.height * d.dy).abs();
    final h = d * (len / 2);
    final s = stops ?? [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
    return ui.Gradient.linear(rect.center - h, rect.center + h, colors, s);
  }
}

/// The dark Category "glow": `scrim 0 % → tint [mid] → theme 100 %`, to bottom right unless [angle].
CssGradient catGlow(Color scrim, Color tint, Color theme, {double mid = 0.6, double? angle}) =>
    CssGradient(angle: angle, colors: [scrim, tint, theme], stops: [0, mid, 1]);

/// The bright top hairline of the dark elevation styles (Figma inner shadow `0 1 0`), drawn inside
/// a rounded rect. Paints nothing when [color] is transparent (light mode).
class TopEdgePainter extends CustomPainter {
  const TopEdgePainter({required this.color, required this.radius});
  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (color.a == 0) return;
    final r = radius.toRRect(Offset.zero & size);
    canvas
      ..save()
      ..clipRRect(r)
      ..drawDRRect(r.inflate(4), r.shift(const Offset(0, 1)), Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(TopEdgePainter o) => o.color != color || o.radius != radius;
}

/// A 1 px inside stroke whose colour follows a gradient (the lit rim of the dark Live pets card).
class GradientRimPainter extends CustomPainter {
  const GradientRimPainter({required this.gradient, required this.radius, this.width = 1});
  final Gradient gradient;
  final double radius, width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = RRect.fromRectAndRadius(rect.deflate(width / 2), Radius.circular(radius - width / 2));
    canvas.drawRRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = gradient.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GradientRimPainter o) => o.gradient != gradient || o.radius != radius || o.width != width;
}

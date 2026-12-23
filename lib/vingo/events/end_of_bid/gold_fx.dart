/// Shared pieces of the two gold celebration overlays (Figma "Dev handoff - Final Events"):
/// the Won sheet (Events/Won sheet 1787:1903) and the Bid live overlay with the Top bidder card
/// (Events/Bid live overlay 2122:3178, Events/Top bidder card 2564:3587).
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../theme.dart';

/// gold/* and the brand colours the overlays use (Primitives, resolved).
/// Dark mode (revised page): gold is only ever bright — FFF6D0 · FFE27A · FFC933 · E07B00 lip,
/// 1F1503 for the darkest ink. Never the old olive.
abstract final class Gold {
  static Color get g50 => VTheme.pick(const Color(0xFFFFF4CC), const Color(0xFFFFF6D0));
  static Color get g200 => VTheme.pick(const Color(0xFFF8D467), const Color(0xFFFFE27A));
  static Color get g400 => VTheme.pick(const Color(0xFFE7B238), const Color(0xFFFFC933));
  static Color get g700 => VTheme.pick(const Color(0xFFA06A08), const Color(0xFFE07B00));
  static Color get g900 => VTheme.pick(const Color(0xFF402A00), const Color(0xFF1F1503));
  static Color get rim => VTheme.pick(const Color(0xFFFFF7DB), const Color(0xFFFFF6D0)); // gold/rim
  static const plum950 = Color(0xFF1A0833); // overlay/plum-950
  static const purple700 = Color(0xFF420F8E); // brand/purple/700
  static const pink500 = Color(0xFFFB8BC9); // brand/pink/500
  static Color get bg3 => VTheme.pick(const Color(0xFFE8E8E8), const Color(0xFF242428)); // bg/tertiary
}

/// Frosted PDP behind both overlays: overlay/frost (alpha/white-88) + overlay/frost-tint
/// (alpha/black-5) over a 24 background blur. [t] fades it in / out.
class FrostBackdrop extends StatelessWidget {
  const FrostBackdrop({super.key, required this.t, this.darkVeil = const Color(0xE00F0F11)});
  final double t;

  /// Dark-mode fill at full strength, under a white 5 % tint: #0F0F11 at 88 % behind the won
  /// sheet (revised page); the bid-live overlay passes night/100 at 88 %.
  final Color darkVeil;

  @override
  Widget build(BuildContext context) {
    final s = t.clamp(0.0, 1.0);
    if (s == 0) return const SizedBox.expand();
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12 * s, sigmaY: 12 * s),
        // Dark: veil/black-80 (no white frost).
        child: VTheme.dark
            ? ColoredBox(
                color: darkVeil.withValues(alpha: darkVeil.a * s),
                child: ColoredBox(color: const Color(0xFFFFFFFF).withValues(alpha: 0.05 * s), child: const SizedBox.expand()),
              )
            : ColoredBox(
                color: const Color(0xFFFFFFFF).withValues(alpha: 0.88 * s),
                child: ColoredBox(color: const Color(0xFF000000).withValues(alpha: 0.05 * s), child: const SizedBox.expand()),
              ),
      ),
    );
  }
}

/// 0 → 1 rise: fades [child] in while it moves up [dy] pt.
class FadeUp extends StatelessWidget {
  const FadeUp({super.key, required this.t, required this.child, this.dy = 10});
  final double t, dy;
  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: t.clamp(0.0, 1.0),
    child: Transform.translate(offset: Offset(0, dy * (1 - t)), child: child),
  );
}

/// Figma 4-point star (pointCount 4, innerRadius 0.3) centred on [c].
Path starPath(Offset c, double size, {double inner = 0.3}) {
  final r = size / 2;
  final p = Path();
  for (var i = 0; i < 8; i++) {
    final a = -math.pi / 2 + i * math.pi / 4;
    final rr = i.isEven ? r : r * inner;
    final pt = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
    i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
  }
  return p..close();
}

/// A circular radial gradient squashed into [rect] (Figma radial fills on ellipses).
void paintOvalGlow(Canvas canvas, Rect rect, List<Color> colors, [List<double>? stops]) {
  canvas
    ..save()
    ..translate(rect.center.dx, rect.center.dy)
    ..scale(rect.width / rect.height, 1);
  final r = rect.height / 2;
  final circle = Rect.fromCircle(center: Offset.zero, radius: r);
  canvas
    ..drawCircle(Offset.zero, r, Paint()..shader = RadialGradient(colors: colors, stops: stops).createShader(circle))
    ..restore();
}

/// One pass of a soft white light band across a pill ([t] 0 → 1), for the CTA gloss sweep.
class SweepPainter extends CustomPainter {
  const SweepPainter(this.t, {this.radius = 28});
  final double t, radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas
      ..save()
      ..clipRRect(rr);
    const w = 56.0;
    final x = -w * 2 + (size.width + w * 3) * t;
    final band = Rect.fromLTWH(x, -size.height, w, size.height * 3);
    canvas
      ..translate(x + w / 2, size.height / 2)
      ..rotate(0.35)
      ..translate(-(x + w / 2), -size.height / 2)
      ..drawRect(
        band,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0x00FFFFFF), Color(0x8CFFFFFF), Color(0x00FFFFFF)],
          ).createShader(band),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(SweepPainter old) => old.t != t;
}

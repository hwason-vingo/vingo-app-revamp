import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// "Wish · Reeded glass" (Figma Wish page, frame 2481:1182): a soft S-shaped gradient ribbon
/// (pink → violet → blue → violet → pink) seen through vertical reeded glass.
///
/// Figma layers: Stage = 23 flutes 18 px wide, each showing the Ribbon (Wide: 150 px stroke,
/// blur 17; Core: 54 px stroke, blur 7) offset (+7, −6), a white→clear "Glass" gradient and a
/// 1 px white @70 % "Edge"; then a vertical "Fade" back to the #F3F2F8 canvas.
///
/// Dark (no dark Wish frame in Figma; Dark mode design system principles): the canvas is night/50
/// (#0F0F11) and the ribbon keeps its bright hues; the glass highlights drop to a faint white
/// (≈ veil/white-12) with a soft shadow on each flute's far side, and the flute edges become
/// veil/white-10 hairlines, so the reeds read as glass on black instead of white stripes.
///
/// Motion (prototype): one 10 s loop. Every animated term is sin/cos of an integer multiple of
/// the loop phase, so the last frame meets the first with no seam. The ribbon drifts and
/// undulates by ≤ 16 px, breathes ±6 % in width, and its hues slide a little along the stroke.
class ReededGlass extends StatefulWidget {
  const ReededGlass({super.key});

  static const period = Duration(seconds: 10);

  @override
  State<ReededGlass> createState() => _ReededGlassState();
}

class _ReededGlassState extends State<ReededGlass> with SingleTickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this, duration: ReededGlass.period)..repeat();

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: _ReededPainter(_loop), size: Size.infinite),
  );
}

class _ReededPainter extends CustomPainter {
  _ReededPainter(this.loop) : super(repaint: loop);
  final Animation<double> loop;

  static const _frameW = 402.0, _frameH = 874.0, _flute = 18.0;
  static const _wideColors = [Color(0xFFF2B7D6), Color(0xFFB9A8F4), Color(0xFF7DB6F6), Color(0xFF7B73F2), Color(0xFFC79BE6), Color(0xFFF3C2DF)];
  static const _wideStops = [0.0, 0.3, 0.48, 0.62, 0.85, 1.0];
  static const _coreColors = [Color(0xFFEFA3C8), Color(0xFF9C8CF0), Color(0xFF6EC0F2), Color(0xFF6A62EE), Color(0xFFB27CDB), Color(0xFFEBA9CF)];
  static const _coreStops = [0.0, 0.35, 0.5, 0.62, 0.85, 1.0];

  /// Per-flute glass gradient (left → right): highlight, clear, faint shade.
  static const _glassLight = [Color(0x8CFFFFFF), Color(0x14FFFFFF), Color(0x00FFFFFF), Color(0x0F5B4FC0)];
  static const _glassDark = [Color(0x1FFFFFFF), Color(0x08FFFFFF), Color(0x00FFFFFF), Color(0x40000000)];

  /// Ribbon centre line in Figma frame coordinates (already offset +7, −6 as in every flute).
  Path _ribbon(double p, double sx, double sy) {
    Offset o(double x, double y, double k) =>
        Offset((x + 7 + 10 * math.sin(p + k)) * sx, (y - 6 + 14 * math.sin(2 * p + k * 1.7) + 8 * math.cos(p)) * sy);
    final a = o(-30, 610, 0), b1 = o(80, 612, .4), b2 = o(150, 590, .9), b = o(178, 470, 1.4);
    final c1 = o(198, 380, 1.9), c2 = o(226, 330, 2.4), c = o(300, 318, 2.9);
    final d1 = o(350, 312, 3.4), d2 = o(400, 316, 3.9), d = o(440, 316, 4.4);
    return Path()
      ..moveTo(a.dx, a.dy)
      ..cubicTo(b1.dx, b1.dy, b2.dx, b2.dy, b.dx, b.dy)
      ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, c.dx, c.dy)
      ..cubicTo(d1.dx, d1.dy, d2.dx, d2.dy, d.dx, d.dy);
  }

  /// Hues drift: each stop leans a little toward its neighbour, out of phase with the others.
  static List<Color> _shift(List<Color> cs, double p) => [
    for (var i = 0; i < cs.length; i++) Color.lerp(cs[i], cs[(i + 1) % cs.length], .18 * (.5 + .5 * math.sin(p + i * 1.3)))!,
  ];

  Paint _stroke(List<Color> cs, List<double> stops, double width, double blur, double p, double sx, double s) {
    final slide = 36 * math.sin(p) * sx; // gradient slides along the ribbon
    return Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width * s
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur * s)
      ..shader = ui.Gradient.linear(Offset(7 * sx + slide, 0), Offset((7 + _frameW) * sx + slide, 0), _shift(cs, p), stops);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / _frameW, sy = size.height / _frameH, s = sx;
    final p = loop.value * 2 * math.pi;
    canvas.drawRect(Offset.zero & size, Paint()..color = VC.wishCanvas);

    final path = _ribbon(p, sx, sy);
    final breathe = 1 + .06 * math.sin(p + 1);
    canvas.drawPath(path, _stroke(_wideColors, _wideStops, 150 * breathe, 17, p, sx, s));
    canvas.drawPath(path, _stroke(_coreColors, _coreStops, 54 * breathe, 7, p + .6, sx, s));

    // Glass: the per-flute highlight as one horizontally repeating gradient, then the 1 px edges.
    final fw = _flute * sx;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(fw, 0),
          VTheme.pick(_glassLight, _glassDark),
          const [0, .35, .8, 1],
          TileMode.repeated,
        ),
    );
    final edge = Paint()..color = VTheme.pick(const Color(0xB3FFFFFF), const Color(0x1AFFFFFF));
    for (var x = 0.0; x < size.width; x += fw) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), edge);
    }

    // Fade back to the canvas at the top (under the header) and bottom (under the nav).
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          [VC.wishCanvas, VC.wishCanvas.withValues(alpha: .6), VC.wishCanvas.withValues(alpha: 0), VC.wishCanvas.withValues(alpha: 0), VC.wishCanvas],
          const [0, .2, .32, .8, .92],
        ),
    );
  }

  @override
  bool shouldRepaint(_ReededPainter old) => old.loop != loop;
}

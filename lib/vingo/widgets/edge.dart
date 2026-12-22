import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The bright top hairline of the Dark/Elevation effect styles: Figma's inner shadow `0 1 0 <color>`,
/// i.e. a 1 px band along the top inside edge of a rounded shape (Dark mode design system §06).
///
/// Pass a [VEdge] colour. In light those are transparent and [TopEdge] adds nothing to the tree, so a
/// light screen is painted exactly as before.
class TopEdge extends StatelessWidget {
  const TopEdge({super.key, required this.color, required this.child, this.radius = 999});
  final Color color;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (color.a == 0) return child;
    return CustomPaint(foregroundPainter: _TopEdgePainter(color, radius), child: child);
  }
}

/// The rounded shape minus itself shifted 1 px down.
class _TopEdgePainter extends CustomPainter {
  const _TopEdgePainter(this.color, this.radius);
  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(radius, size.shortestSide / 2);
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));
    final band = Path.combine(PathOperation.difference, Path()..addRRect(rr), Path()..addRRect(rr.shift(const Offset(0, 1))));
    canvas.drawPath(band, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TopEdgePainter old) => old.color != color || old.radius != radius;
}

/// "Photos are never dimmed and get a hairline edge" (Dark mode design system, 03 Principles): a 1 px
/// veil/white-10 line inside a photo's edge ([VEdge.photo]). Lay it over the photo in a Stack (it fills
/// the stack); add it only in dark (`if (VTheme.dark) const PhotoEdge(...)`).
class PhotoEdge extends StatelessWidget {
  const PhotoEdge({super.key, this.radius = 0, this.circle = false});
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: VEdge.photo),
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    ),
  );
}

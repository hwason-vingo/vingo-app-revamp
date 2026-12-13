import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

part 'icon_paths.dart';

/// One SVG path: filled, or stroked with round caps/joins.
class _P {
  const _P(this.d, this.fill);
  final String d;
  final bool fill;
}

/// Figma icon stroke (24 grid).
const double kIconStroke = 1.75;

/// Every icon name exported from the Figma Icons page.
List<String> get iconNames => _iconPaths.keys.toList(growable: false);

final Map<String, Path> _pathCache = {};
Path _path(String d) => _pathCache.putIfAbsent(d, () => parseSvgPathData(d));

/// Icons exported from Figma (Icons page, 24px grid, 1.75px outline).
///
/// `strokeWidth` is in 24-grid units. Default keeps the Figma behaviour: resizing an icon instance does NOT
/// scale its stroke, so the stroke stays 1.75px on screen at any size (12px check, 20px chevron...).
class VIcon extends StatelessWidget {
  const VIcon(this.name, {super.key, this.size = 24, this.color = const Color(0xFF222222), this.strokeWidth});

  final String name;
  final double size;
  final Color color;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    final paths = _iconPaths[name];
    assert(paths != null, 'Unknown icon "$name"');
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _IconPainter(paths ?? const [], color, strokeWidth ?? (kIconStroke * 24) / size),
      ),
    );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.paths, this.color, this.strokeWidth);
  final List<_P> paths;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    for (final p in paths) {
      canvas.drawPath(_path(p.d), p.fill ? fill : stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.paths != paths || old.color != color || old.strokeWidth != strokeWidth;
}

// ── Generic SVG drawing used by the category icons, laurels and status bar ──

/// A shape for [SvgShapes]: `d` path, filled and/or stroked in the shape's own viewBox units.
class SvgShape {
  const SvgShape(this.d, {this.fill, this.stroke, this.strokeWidth = 1, this.round = true});
  final String d;
  final Color? fill;
  final Color? stroke;
  final double strokeWidth;
  final bool round;
}

/// Draws [shapes] in a `viewBox` of [viewBox] scaled to [width] × [height] (like react-native-svg).
class SvgShapes extends StatelessWidget {
  const SvgShapes({super.key, required this.width, required this.height, required this.viewBox, required this.shapes});
  final double width, height;
  final Size viewBox;
  final List<SvgShape> shapes;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: width, height: height, child: CustomPaint(painter: _ShapesPainter(viewBox, shapes)));
}

class _ShapesPainter extends CustomPainter {
  _ShapesPainter(this.viewBox, this.shapes);
  final Size viewBox;
  final List<SvgShape> shapes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / viewBox.width, size.height / viewBox.height);
    for (final s in shapes) {
      final path = _path(s.d);
      if (s.fill != null) {
        canvas.drawPath(path, Paint()..color = s.fill!..isAntiAlias = true);
      }
      if (s.stroke != null) {
        canvas.drawPath(
          path,
          Paint()
            ..color = s.stroke!
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.strokeWidth
            ..strokeCap = s.round ? StrokeCap.round : StrokeCap.butt
            ..strokeJoin = s.round ? StrokeJoin.round : StrokeJoin.miter
            ..isAntiAlias = true,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShapesPainter old) => true;
}

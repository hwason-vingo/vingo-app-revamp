import 'dart:math' as math;

import 'package:flutter/widgets.dart';

enum SlabAxis { x, y }

/// A solid plate with real thickness, rotated in 3D: [front] and [back] faces plus an edge built
/// from stacked slices, painted far-to-near so the rim shows as it turns (a flipping chip, a
/// spinning coin).
///
/// [angle] 0 shows the front; π shows the back (drawn right-way-up). [axis] x flips top-over-
/// bottom, y spins left-right.
class Slab extends StatelessWidget {
  const Slab({
    super.key,
    required this.size,
    required this.radius,
    required this.angle,
    required this.front,
    required this.back,
    required this.edge,
    this.axis = SlabAxis.x,
    this.thickness = 10,
    this.perspective = 0.0022,
  });

  final Size size;
  final double radius, angle, thickness, perspective;
  final Widget front, back;
  final Color edge;
  final SlabAxis axis;

  Matrix4 _m(double z, {bool flipped = false}) {
    final m = Matrix4.identity()..setEntry(3, 2, perspective);
    if (axis == SlabAxis.x) {
      m.rotateX(angle);
    } else {
      m.rotateY(angle);
    }
    m.translateByDouble(0, 0, z, 1);
    if (flipped) {
      if (axis == SlabAxis.x) {
        m.rotateX(math.pi);
      } else {
        m.rotateY(math.pi);
      }
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final h = thickness / 2;
    final slices = math.max(2, (thickness * 3).ceil());
    final ca = math.cos(angle), sa = math.sin(angle);
    // (depth after rotation, matrix, widget). Negative z is toward the viewer: front face at -h.
    final layers = <(double, Matrix4, Widget)>[
      (-h * ca, _m(-h), front),
      (h * ca, _m(h, flipped: true), back),
    ];
    for (var i = 1; i < slices; i++) {
      final z = -h + thickness * i / slices;
      layers.add((
        z * ca,
        _m(z),
        DecoratedBox(
          decoration: BoxDecoration(color: edge, borderRadius: BorderRadius.circular(radius)),
        ),
      ));
    }
    // Solid side walls along the long edges, so the rim reads as one band when edge-on.
    final along = axis == SlabAxis.x ? size.height : size.width;
    for (final side in [-1.0, 1.0]) {
      final m = Matrix4.identity()..setEntry(3, 2, perspective);
      if (axis == SlabAxis.x) {
        m
          ..rotateX(angle)
          ..translateByDouble(0, side * along / 2, 0, 1)
          ..rotateX(math.pi / 2);
      } else {
        m
          ..rotateY(angle)
          ..translateByDouble(side * along / 2, 0, 0, 1)
          ..rotateY(math.pi / 2);
      }
      final depth = side * along / 2 * (axis == SlabAxis.x ? sa : -sa);
      final inset = radius * 0.55;
      layers.add((
        depth,
        m,
        Center(
          child: SizedBox(
            width: axis == SlabAxis.x ? size.width - 2 * inset : thickness,
            height: axis == SlabAxis.x ? thickness : size.height - 2 * inset,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(thickness / 2),
                gradient: LinearGradient(
                  begin: axis == SlabAxis.x ? Alignment.topCenter : Alignment.centerLeft,
                  end: axis == SlabAxis.x ? Alignment.bottomCenter : Alignment.centerRight,
                  colors: [
                    Color.lerp(edge, const Color(0xFF000000), 0.12)!,
                    Color.lerp(edge, const Color(0xFFFFFFFF), 0.18)!,
                    Color.lerp(edge, const Color(0xFF000000), 0.12)!,
                  ],
                ),
              ),
            ),
          ),
        ),
      ));
    }
    // Farthest first.
    layers.sort((a, b) => b.$1.compareTo(a.$1));
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (_, m, w) in layers)
            Positioned.fill(
              child: Transform(alignment: Alignment.center, transform: m, child: w),
            ),
        ],
      ),
    );
  }
}

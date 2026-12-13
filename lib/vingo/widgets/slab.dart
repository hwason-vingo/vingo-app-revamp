import 'dart:math' as math;

import 'package:flutter/widgets.dart';

enum SlabAxis { x, y }

/// A solid plate with real thickness, turned in 3D: a flipping chip (axis x, top over bottom)
/// or a spinning coin (axis y).
///
/// Drawn as one continuous body — no stacked slices — so nothing can peek through: the rim is
/// the plate's outline swept through its thickness (a single rounded shape that grows as the
/// plate turns edge-on), and the face turned toward the viewer sits on top of it, foreshortened
/// by cos(angle). [angle] 0 shows [front]; π shows [back] (right way up).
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
  });

  final Size size;
  final double radius, angle, thickness;
  final Widget front, back;
  final Color edge;
  final SlabAxis axis;

  @override
  Widget build(BuildContext context) {
    final c = math.cos(angle), s = math.sin(angle);
    final ac = c.abs();
    final showFront = c >= 0;
    final h = thickness / 2;
    // Where the visible face's centre lands along the turning direction (front at z = −h).
    final shift = (showFront ? h : -h) * s * (axis == SlabAxis.x ? 1 : -1);
    final sweep = thickness * s.abs();

    final isX = axis == SlabAxis.x;
    final rimW = isX ? size.width : size.width * ac + sweep;
    final rimH = isX ? size.height * ac + sweep : size.height;
    final rimRadius = isX
        ? Radius.elliptical(radius, math.min(rimH / 2, radius * ac + sweep / 2))
        : Radius.elliptical(math.min(rimW / 2, radius * ac + sweep / 2), radius);

    final dark = Color.lerp(edge, const Color(0xFF000000), 0.18)!;
    final light = Color.lerp(edge, const Color(0xFFFFFFFF), 0.22)!;

    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // The body: one rounded shape, shaded like a lit cylindrical edge.
          if (sweep > 0.01)
            SizedBox(
              width: rimW,
              height: rimH,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(rimRadius),
                  gradient: LinearGradient(
                    begin: isX ? Alignment.topCenter : Alignment.centerLeft,
                    end: isX ? Alignment.bottomCenter : Alignment.centerRight,
                    colors: [dark, edge, light, edge, dark],
                    stops: const [0, 0.2, 0.5, 0.8, 1],
                  ),
                ),
              ),
            ),
          // The face toward the viewer, foreshortened and riding on the body.
          if (ac > 0.002)
            Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..translateByDouble(isX ? 0 : shift, isX ? shift : 0, 0, 1)
                ..scaleByDouble(isX ? 1 : ac, isX ? ac : 1, 1, 1),
              child: SizedBox.fromSize(size: size, child: showFront ? front : back),
            ),
        ],
      ),
    );
  }
}

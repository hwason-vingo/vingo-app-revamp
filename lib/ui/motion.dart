/// Motion primitives matching the React Native `Animated` defaults the app was built with,
/// so speeds, easing and springiness are identical after the port.
library;

import 'dart:math' as math;

import 'package:flutter/animation.dart';
import 'package:flutter/physics.dart';

/// RN `Easing.out(Easing.cubic)`: 1 − (1 − t)³ (exact, not a bezier approximation).
class EaseOutCubicExact extends Curve {
  const EaseOutCubicExact();
  @override
  double transformInternal(double t) => 1 - math.pow(1 - t, 3).toDouble();
}

/// RN `Animated.timing` default easing: `Easing.inOut(Easing.ease)` where ease = bezier(0.42, 0, 1, 1).
class RnDefaultTimingCurve extends Curve {
  const RnDefaultTimingCurve();
  static const _ease = Cubic(0.42, 0, 1, 1);
  @override
  double transformInternal(double t) =>
      t < 0.5 ? _ease.transform(t * 2) / 2 : 1 - _ease.transform((1 - t) * 2) / 2;
}

double _stiffnessFromOrigami(double v) => v == 0 ? 0 : (v - 30) * 3.62 + 194;
double _dampingFromOrigami(double v) => v == 0 ? 0 : (v - 8) * 3 + 25;

/// RN `Animated.spring` with no config: tension 40, friction 7.
SpringDescription rnSpringDefault() =>
    SpringDescription(mass: 1, stiffness: _stiffnessFromOrigami(40), damping: _dampingFromOrigami(7));

/// RN `Animated.spring({ bounciness, speed })` (SpringConfig.fromBouncinessAndSpeed, ported verbatim).
SpringDescription rnSpring({double bounciness = 8, double speed = 12}) {
  double normalize(double v, double s, double e) => (v - s) / (e - s);
  double projectNormal(double n, double s, double e) => s + n * (e - s);
  double linear(double t, double s, double e) => t * e + (1 - t) * s;
  double quadOut(double t, double s, double e) => linear(2 * t - t * t, s, e);
  double f1(double x) => 0.0007 * math.pow(x, 3) - 0.031 * math.pow(x, 2) + 0.64 * x + 1.28;
  double f2(double x) => 0.000044 * math.pow(x, 3) - 0.006 * math.pow(x, 2) + 0.36 * x + 2;
  double f3(double x) => 0.00000045 * math.pow(x, 3) - 0.000332 * math.pow(x, 2) + 0.1078 * x + 5.84;
  double noBounce(double t) => t <= 18 ? f1(t) : (t <= 44 ? f2(t) : f3(t));

  var b = normalize(bounciness / 1.7, 0, 20);
  b = projectNormal(b, 0, 0.8);
  final s = normalize(speed / 1.7, 0, 20);
  final tension = projectNormal(s, 0.5, 200);
  final friction = quadOut(b, noBounce(tension), 0.01);
  return SpringDescription(mass: 1, stiffness: _stiffnessFromOrigami(tension), damping: _dampingFromOrigami(friction));
}

/// RN spring rest thresholds (restDisplacementThreshold / restSpeedThreshold 0.001).
const Tolerance rnSpringTolerance = Tolerance(distance: 0.001, velocity: 0.001);

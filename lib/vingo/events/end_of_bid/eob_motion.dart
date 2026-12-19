/// Motion for the end-of-bid screens (Figma "Dev handoff - Final Events", section 06 · End of bid,
/// "You bagged it · motion spec" 1780:2121 and the overlay specs 1782:2003 / 1788:1944).
///
/// Every entrance runs off one clock in milliseconds; values are keyframe tracks with the original
/// build's easings (RN `Easing.*`) and springs (RN origami tension / friction → stiffness / damping).
library;

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/widgets.dart';

/// RN `Easing` equivalents.
abstract final class Ease {
  static double linear(double t) => t;
  static double quad(double t) => t * t;
  static double cubic(double t) => t * t * t;
  static double sin(double t) => 1 - math.cos(t * math.pi / 2);
  static double Function(double) back([double s = 1.70158]) => (t) => t * t * ((s + 1) * t - s);
  static double Function(double) out(double Function(double) e) => (t) => 1 - e(1 - t);
  static double Function(double) inOut(double Function(double) e) =>
      (t) => t < 0.5 ? e(t * 2) / 2 : 1 - e((1 - t) * 2) / 2;

  static final outQuad = out(quad);
  static final outCubic = out(cubic);
  static final inOutQuad = inOut(quad);
  static final inOutSine = inOut(sin);
  static final inOutCubic = inOut(cubic);
  static double inCubic(double t) => cubic(t);

  /// RN `Easing.inOut(Easing.ease)`-style default for Animated.timing: bezier(.42, 0, 1, 1).
  static final timingDefault = const Cubic(0.42, 0, 1, 1).transform;
}

typedef Kf = (double ms, double v);

/// Piecewise keyframes on the clock; [ease] shapes each segment. Clamped at both ends.
class Track {
  const Track(this.keys, [this.ease]);
  final List<Kf> keys;
  final double Function(double)? ease;

  double at(double ms) {
    if (ms <= keys.first.$1) return keys.first.$2;
    if (ms >= keys.last.$1) return keys.last.$2;
    for (var i = 1; i < keys.length; i++) {
      final b = keys[i];
      if (ms <= b.$1) {
        final a = keys[i - 1];
        final span = b.$1 - a.$1;
        final t = span <= 0 ? 1.0 : (ms - a.$1) / span;
        final e = (ease ?? Ease.inOutQuad)(t);
        return a.$2 + (b.$2 - a.$2) * e;
      }
    }
    return keys.last.$2;
  }
}

/// 0 → 1 over [dur] starting at [delay].
double timeline(double ms, double delay, double dur, [double Function(double)? ease]) {
  final t = ((ms - delay) / dur).clamp(0.0, 1.0);
  return (ease ?? Ease.outCubic)(t);
}

/// Ping-pong 0 → 1 → 0 with [period] per leg, starting at [delay].
double loop(double ms, double period, [double delay = 0, double Function(double)? ease]) {
  if (ms < delay) return 0;
  final x = (ms - delay) / period;
  final leg = x.floor();
  final f = x - leg;
  final v = leg.isEven ? f : 1 - f;
  return (ease ?? Ease.inOutSine)(v);
}

/// 0 → a, .5 → b, 1 → c.
double lerp3(double t, double a, double b, double c) => t < 0.5 ? a + (b - a) * t * 2 : b + (c - b) * (t - 0.5) * 2;

/// RN springs.
abstract final class RnSpring {
  /// RN origami (friction, tension) → physical spring.
  static SpringDescription origami(double friction, double tension) =>
      SpringDescription(mass: 1, stiffness: (tension - 30) * 3.62 + 194, damping: (friction - 8) * 3 + 25);

  static const payIn = SpringDescription(mass: 1, stiffness: 220, damping: 20);
  static const payBack = SpringDescription(mass: 1, stiffness: 260, damping: 20);
  static final eyebrowPop = origami(6, 140);
  static final titleWord = origami(7, 120);
}

/// Position of [spring] going [from] → [to], [ms] after it started (clamped before start).
double springAt(SpringDescription spring, double ms, double from, double to) {
  if (ms <= 0) return from;
  final s = SpringSimulation(spring, from, to, 0, tolerance: const Tolerance(distance: 0.001, velocity: 0.001));
  final t = ms / 1000;
  return s.isDone(t) ? to : s.x(t);
}

/// A clock that runs from 0 to [end] ms once, then keeps ticking (for idle loops).
mixin EobClock<T extends StatefulWidget> on State<T>, TickerProvider {
  late final Ticker _ticker = createTicker(_tick);
  double ms = 0;
  double _offset = 0;

  void startClock([double from = 0]) {
    _offset = from;
    ms = from;
    _ticker
      ..stop()
      ..start();
  }

  void _tick(Duration d) {
    setState(() => ms = _offset + d.inMicroseconds / 1000);
    onClock(ms);
  }

  /// Called every frame after [ms] moved.
  void onClock(double ms) {}

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}

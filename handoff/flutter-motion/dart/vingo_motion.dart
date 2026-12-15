// Vingo · Freebie Friday motion, ported 1:1 from the React Native app (src/screens/events/**).
//
// Drop this file into lib/ (no dependencies beyond Flutter). Everything here is the app's exact maths:
//  • Curves are the RN `Easing` functions themselves, not Flutter's cubic-bezier look-alikes
//    (Flutter's Curves.easeOutCubic is a Penner approximation, up to ~2 % off the app's curve).
//  • Springs use the same physics as RN `Animated.spring` (mass/stiffness/damping, rest at 0.001).
//  • Keyframe tracks are copied verbatim from motion.tsx / GoldWin.tsx / BidResultScreen.tsx.
// Times are milliseconds on each screen's own clock (t = 0 when the screen / overlay mounts).
//
// See README.md for how each piece maps onto widgets and Lottie files.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

// ───────────────────────── RN Easing, exact ─────────────────────────

typedef Ease = double Function(double t);

/// React Native `Easing`, function for function.
abstract final class RnEasing {
  static double linear(double t) => t;
  static double quad(double t) => t * t;
  static double cubic(double t) => t * t * t;
  static double sin(double t) => 1 - math.cos(t * math.pi / 2);

  /// `Easing.back(s)`: t²((s + 1)t − s).
  static Ease back([double s = 1.70158]) => (t) => t * t * ((s + 1) * t - s);

  /// `Easing.bezier(x1, y1, x2, y2)` (same solver family as CSS / RN).
  static Ease bezier(double x1, double y1, double x2, double y2) => Cubic(x1, y1, x2, y2).transform;

  static Ease inn(Ease f) => f;
  static Ease out(Ease f) => (t) => 1 - f(1 - t);
  static Ease inOut(Ease f) => (t) => t < 0.5 ? f(t * 2) / 2 : 1 - f((1 - t) * 2) / 2;

  /// `Easing.ease` and the default easing of `Animated.timing` (= inOut(ease)).
  static final Ease ease = bezier(0.42, 0, 1, 1);
  static final Ease timingDefault = inOut(ease);

  static final Ease easeInQuad = quad;
  static final Ease easeOutQuad = out(quad);
  static final Ease easeInOutQuad = inOut(quad);
  static final Ease easeInCubic = cubic;
  static final Ease easeOutCubic = out(cubic);
  static final Ease easeInOutCubic = inOut(cubic);
  static final Ease easeInOutSine = inOut(sin);
  static Ease easeOutBack(double s) => out(back(s));
}

/// Use any [Ease] where Flutter wants a [Curve] (CurvedAnimation, Tween.animate, AnimatedFoo widgets).
class RnCurve extends Curve {
  const RnCurve(this.f);
  final Ease f;
  @override
  double transformInternal(double t) => f(t);
}

// ───────────────────────── keyframes on a clock ─────────────────────────

/// RN `interpolate` with per-segment easing (motion.tsx `kf`): keys are (ms, value), clamped at both ends.
class Track {
  const Track(this.keys, [this.easing = _soft]);
  final List<(double, double)> keys;
  final Ease easing;

  static double _soft(double t) => t < 0.5 ? 2 * t * t : 1 - 2 * (1 - t) * (1 - t); // inOut(quad), the kf default

  double at(double ms) {
    if (ms <= keys.first.$1) return keys.first.$2;
    if (ms >= keys.last.$1) return keys.last.$2;
    var i = 1;
    while (i < keys.length - 1 && keys[i].$1 < ms) {
      i++;
    }
    final (a, va) = keys[i - 1];
    final (b, vb) = keys[i];
    if (b == a) return vb;
    return va + easing((ms - a) / (b - a)) * (vb - va);
  }
}

/// motion.tsx `during`: 1 between [from] and [to] (1 ms linear edges), else 0.
double during(double ms, double from, [double? to]) {
  if (ms < from - 1 && from > 0) return 0;
  if (ms < from) return from > 0 ? ms - (from - 1) : 1;
  if (to == null || ms < to - 1) return 1;
  if (ms < to) return to - ms;
  return 0;
}

/// fx.tsx `useTimeline(delay, duration, easing)` / `Animated.timing` with a delay: 0→1 once.
double timeline(double ms, double delay, double duration, [Ease? easing]) {
  final e = easing ?? RnEasing.easeOutCubic;
  if (ms <= delay) return 0;
  if (ms >= delay + duration) return 1;
  return e((ms - delay) / duration);
}

/// fx.tsx `useLoop(duration, delay, easing)`: 0→1 over [period], restarting at 0.
double loop(double ms, double period, [double delay = 0, Ease easing = RnEasing.linear]) {
  if (ms <= delay) return 0;
  return easing(((ms - delay) % period) / period);
}

double lerp3(double v, double a, double b, double c) => v < 0.5 ? a + (b - a) * v * 2 : b + (c - b) * (v - 0.5) * 2;

// ───────────────────────── springs (RN Animated.spring) ─────────────────────────

/// RN spring configs as Flutter [SpringDescription]s (mass 1). Drive with [SpringSimulation] or
/// `controller.animateWith(...)`. RN stops a spring once |v| ≤ 0.001 and |x − to| ≤ 0.001 and snaps to `to`;
/// Flutter's default [Tolerance] (0.001 / 0.001) matches.
abstract final class RnSpring {
  /// `Animated.spring({ friction, tension })` (origami). Default config is friction 7, tension 40.
  static SpringDescription origami({double friction = 7, double tension = 40}) =>
      SpringDescription(mass: 1, stiffness: (tension - 30) * 3.62 + 194, damping: (friction - 8) * 3 + 25);

  /// `Animated.spring({ bounciness, speed })` (default speed 12).
  static SpringDescription bounciness(double bounciness, [double speed = 12]) {
    double normalize(double v, double s, double e) => (v - s) / (e - s);
    double projectNormal(double n, double s, double e) => s + n * (e - s);
    double lin(double t, double s, double e) => t * e + (1 - t) * s;
    double quadOut(double t, double s, double e) => lin(2 * t - t * t, s, e);
    double b3f1(double x) => 0.0007 * math.pow(x, 3) - 0.031 * math.pow(x, 2) + 0.64 * x + 1.28;
    double b3f2(double x) => 0.000044 * math.pow(x, 3) - 0.006 * math.pow(x, 2) + 0.36 * x + 2;
    double b3f3(double x) => 0.00000045 * math.pow(x, 3) - 0.000332 * math.pow(x, 2) + 0.1078 * x + 5.84;
    double b3(double t) => t <= 18 ? b3f1(t) : (t > 18 && t <= 44 ? b3f2(t) : b3f3(t));
    final b = normalize(bounciness / 1.7, 0, 20);
    final bProj = projectNormal(b, 0, 0.8);
    final s = normalize(speed / 1.7, 0, 20);
    final tension = projectNormal(s, 0.5, 200);
    final friction = quadOut(bProj, b3(tension), 0.01);
    return SpringDescription(mass: 1, stiffness: (tension - 30) * 3.62 + 194, damping: (friction - 8) * 3 + 25);
  }

  static const SpringDescription payIn = SpringDescription(mass: 1, stiffness: 220, damping: 20); // WonPayOverlay enter
  static const SpringDescription payBack = SpringDescription(mass: 1, stiffness: 260, damping: 20); // swipe released short
  static final SpringDescription eyebrowPop = origami(friction: 6, tension: 140); // k 592.2, c 19
  static final SpringDescription titleWord = origami(friction: 7, tension: 120); // k 519.8, c 22
  static final SpringDescription defaultSpring = origami(); // k 230.2, c 22
  static final SpringDescription slideSnapBack = bounciness(6); // SlideToConfirm released short
}

/// Position of an RN spring from [from] to [to], [ms] after it starts (null start = not started yet).
double springAt(SpringDescription s, double ms, double from, double to) {
  if (ms <= 0) return from;
  final sim = SpringSimulation(s, from, to, 0, tolerance: const Tolerance(distance: 0.001, velocity: 0.001));
  final t = ms / 1000;
  return sim.isDone(t) ? to : sim.x(t);
}

// ───────────────────────── 1 · "You won the bid!" pay-now overlay ─────────────────────────
// WonPayOverlay.tsx. Sheet bottom-anchored (bottom = safe area + 6), rests at translateY 0.

abstract final class PayNowMotion {
  static const double sheetTravel = 520; // translateY from 520 → 0
  /// Scrim opacity 0→1: 240 ms easeOutCubic. Rings + highlight: opacity 0→1, scale 0.9→1, 400 ms easeOutCubic after 120 ms.
  static double scrim(double ms) => timeline(ms, 0, 240);
  static double sheetY(double ms) => springAt(RnSpring.payIn, ms, sheetTravel, 0);
  static double rings(double ms) => timeline(ms, 120, 400);
  static double ringsScale(double ms) => 0.9 + 0.1 * rings(ms);
  static const int hapticSuccessAtMs = 320;

  // dismiss (tap CTA / scrim, or swipe down past 110 px or faster than 1 px/ms)
  static const double swipeDismissDistance = 110, swipeDismissVelocity = 1; // px, px/ms (RN gesture vy)
  static double dismissY(double ms, [double from = 0]) => from + (sheetTravel - from) * timeline(ms, 0, 220, RnEasing.easeInCubic);
  static double dismissScrim(double ms) => 1 - timeline(ms, 0, 200, RnEasing.timingDefault);
  // swipe released short: spring back with RnSpring.payBack (k 260, c 20) from the dragged offset
}

// ───────────────────────── 2 · "You bagged it!" ─────────────────────────
// GoldWin.tsx + motion.tsx. ONE linear clock t: 0 → 7900 ms (drive an AnimationController, duration 7900, linear).
// Layout unit u = min(h / 874, w / 390) × (h < 720 ? 0.92 : 1); multiply every px value below by u.

abstract final class BaggedItMotion {
  static const double end = 7900, readyAt = 5270, loopsAt = 5670, hapticSuccessAtMs = 1231;
  static const double drop = 96; // everything below the card sits this much lower until the slide up
  static const double cardW = 195, cardH = 275, cardCenterY = 257, perspective = 900;

  static final slideUp = Track(const [(3400, drop), (4070, 0)]); // rings, sparkles, card and the eyebrow+headline group
  static final washOpacity = Track(const [(1030, 0), (1130, 1)], RnEasing.linear);

  // card (transform order: perspective 900, translateY, translateX, rotate, rotateY, scaleX, scaleY)
  static final cardTy = Track(const [(0, -70), (530, 0), (1130, 0), (1260, -26), (1900, -32), (2110, -8), (2200, 10), (2300, -3), (2400, 0)]);
  static final cardShakeTx = Track([for (var i = 0; i < 13; i++) (560.0 + i * 40, i == 0 || i == 12 ? 0.0 : (i.isOdd ? 4.0 : -4.0))], RnEasing.linear);
  static final cardRotDeg = Track(const [(0, 12), (180, -10), (360, 5), (530, 0), (1130, 0), (1260, -5), (1900, -2), (2110, 0)]);
  static final cardRotYDeg = Track(const [(1130, 0), (1230, 90), (1231, -90), (1360, 14), (1480, 0)]);
  static final cardScaleX = Track(const [(0, 0.66), (530, 0.56), (1000, 0.52), (1130, 0.66), (1300, 1.24), (1420, 1.16), (2110, 1.1), (2200, 1.22), (2300, 1.11), (2400, 1.14), (3400, 1.14), (4070, 1)]);
  static final cardScaleY = Track(const [(0, 0.7), (530, 0.56), (1000, 0.5), (1130, 0.68), (1300, 1.18), (1420, 1.16), (2110, 1.2), (2200, 1.03), (2300, 1.17), (2400, 1.14), (3400, 1.14), (4070, 1)]);
  /// Back face (gold foil + wordmark) until 1231, front face (photo card) from 1231.
  static bool showBack(double ms) => ms < 1231;

  /// The card's full transform, about its centre, exactly like RN (incl. the 900 px perspective).
  static Matrix4 cardTransform(double ms, {double u = 1}) => Matrix4.identity()
    ..setEntry(3, 2, -1 / perspective)
    ..translateByDouble(cardShakeTx.at(ms) * u, (slideUp.at(ms) + cardTy.at(ms)) * u, 0, 1)
    ..rotateZ(cardRotDeg.at(ms) * math.pi / 180)
    ..rotateY(cardRotYDeg.at(ms) * math.pi / 180)
    ..scaleByDouble(cardScaleX.at(ms), cardScaleY.at(ms), 1, 1);

  // light sweep across the photo 1400→2000 (band 0.32w × 1.6h, rotated 24°, white 0 → 34 % → 0)
  static final sweepTx = Track(const [(1400, -cardW * 0.6), (2000, cardW * 1.6)]);

  // result pill inside the card: "Highest bid" rolls out, "Won at" rolls in (pill 33 tall, clipped)
  static final highestTy = Track(const [(2430, 0), (2560, 33)], RnEasing.quad);
  static final highestOpacity = Track(const [(2430, 1), (2560, 0)], RnEasing.linear);
  static final wonAtTy = Track(const [(2500, -33), (2650, 3), (2760, 0)], RnEasing.easeOutQuad);

  // rays: 10 bars (34 × 8, r4, #E9C25A) at the card centre + drop, each visible for 200 ms
  static const rayAngles = <double>[-38, 205, 20, 150, -80, 250, 98, -20, 185, 60];
  static double rayAt(int i) => 380.0 + i * 62;
  static Track rayTx(int i) => Track([(rayAt(i), 135), (rayAt(i) + 200, 40)], RnEasing.quad);
  static Track rayScaleX(int i) => Track([(rayAt(i), 0.25), (rayAt(i) + 110, 1.1), (rayAt(i) + 200, 0.5)]);

  // rings (r134 w2.4 · r156 w1 70 % · r180 w1.8 70 % dotted "0.1 7.44"): opacity 160 ms linear, scale 0.35 → 1.06 → 1
  static const ringStarts = <double>[1160, 1230, 1300];
  static Track ringOpacity(double at) => Track([(at, 0), (at + 160, 1)], RnEasing.linear);
  static Track ringScale(double at) => Track([(at, 0.35), (at + 420, 1.06), (at + 620, 1)], RnEasing.easeOutQuad);

  // sparkles: fly from 25 % of their spot at 1135, land at 1750 + (i % 5) × 80 (gold dots i, white dots i + 2, stars i + 1)
  static double sparkleLand(int i) => 1750.0 + (i % 5) * 80;
  static Track sparkleFly(double target, int i) => Track([(1135, target * 0.25), (sparkleLand(i), target)], RnEasing.easeOutCubic);
  static Track sparkleScale(int i) => Track([(1135, 0.4), (1300, 2.1), (sparkleLand(i) + 250, 1)]);
  static bool sparkleVisible(double ms) => ms >= 1135;

  // copy
  static final headlineOpacity = Track(const [(3200, 0), (3540, 1)]); // eyebrow + "You bagged it!" (also slides with slideUp)
  static final detailsOpacity = Track(const [(4200, 0), (4470, 1)]); // sub + paid chip
  static final buttonsOpacity = Track(const [(readyAt, 0), (5570, 1)]); // CTA + link; interactive from 5270

  // paid chip: shield jump (perspective 300) + 7-chip burst
  static final shieldTy = Track(const [(4500, 0), (4760, -22), (4900, -20), (5080, 0), (5230, -4), (5560, 0)]);
  static final shieldScale = Track(const [(4500, 1), (4700, 1.6), (4900, 1.5), (5080, 1), (5120, 0.85), (5230, 1)]);
  static final shieldRotXDeg = Track(const [(4500, 0), (5060, 720)]);
  static const chipsAt = 5090.0, chipsLife = 520.0;

  // idle loops (start at 5670 = readyAt + 400)
  /// Star twinkle 0→1→0, 1300 + 1300 ms easeInOutSine. Odd stars: opacity 1 → 0.35; even stars 0.35 → 1.
  static double twinkle(double msSinceLoops) {
    final p = msSinceLoops % 2600;
    return p < 1300 ? RnEasing.easeInOutSine(p / 1300) : 1 - RnEasing.easeInOutSine((p - 1300) / 1300);
  }

  /// Card sheen: wait 3200, sweep 1100 ms easeInOutQuad (x −0.6w → 1.6w), repeat (period 4300).
  static double sheen(double msSinceLoops) {
    final p = msSinceLoops % 4300;
    return p < 3200 ? 0 : RnEasing.easeInOutQuad(math.min(1, (p - 3200) / 1100));
  }
  // Skip (tap anywhere before 5270): jump the clock to 7900 and start the loops.
  // Reduce motion: no entrance, clock at 7900, twinkle fixed at 0.5, no loops.
}

// ───────────────────────── 3 · End of bid: next in line / lost ─────────────────────────
// BidResultScreen.tsx (direction 'final', HaloHero quiet). Everything starts at mount.

abstract final class EndOfBidMotion {
  static double glowOpacity(double ms) => timeline(ms, 60, 900);
  static double glowScale(double ms) => lerp3(loop(ms, 3200, 900, RnEasing.easeInOutSine), 1, 1.06, 1);
  static double ring(double ms, int k) => timeline(ms, 200 + 120.0 * k, 800, RnEasing.easeOutBack(1.3)); // k = 0, 1, 2
  static double ringOpacity(double ms, int k) => const [1.0, 0.7, 0.8][k] * (ring(ms, k) / 0.4).clamp(0.0, 1.0);
  static double ringScale(double ms, int k) => 0.55 + 0.45 * ring(ms, k);
  static double ring3TurnDeg(double ms) => 360 * loop(ms, 26000); // the dashed r180 ring, forever
  static double card(double ms) => timeline(ms, 380, 900, RnEasing.easeOutBack(1.25));
  static double cardOpacity(double ms) => (card(ms) / 0.3).clamp(0.0, 1.0);
  static double cardTy(double ms) => 140 * (1 - card(ms)) + lerp3(loop(ms, 3600, 1300, RnEasing.easeInOutSine), 0, -6, 0);
  static double cardScale(double ms) => 0.8 + 0.18 * card(ms);
  static double sheenTx(double ms, {double cardW = 194}) => -150 + timeline(ms, 1100, 900, RnEasing.easeInOutCubic) * (cardW + 240);

  // copy (at = 1150)
  static const double at = 1150;
  static double eyebrow(double ms) => springAt(RnSpring.eyebrowPop, ms - at, 0, 1); // opacity [0, .5] → [0, 1], scale 0.6 → 1
  static double word(double ms, int i) => springAt(RnSpring.titleWord, ms - (at + 120 + i * 90), 0, 1); // opacity [0, .6], ty 26 → 0, scale .85 → 1
  /// Rise: 560 ms easeOutCubic, opacity 0→1, translateY dy→0. sub +380 (dy 16), chip +520, rail (lost) +560, CTA block +680 (dy 30).
  static double rise(double ms, double delay) => timeline(ms, at + delay, 560);
}

// ───────────────────────── 4 · micro-interactions ─────────────────────────

abstract final class MicroMotion {
  static const double pressScale = 0.98; // buttons, cards, rail items: instant while pressed (no tween)
  static const double linkPressedOpacity = 0.6; // "View order"
  static const bottomSheetIn = Duration(milliseconds: 280); // BottomSheet translateY height → 0, easeOutCubic
  static const RnCurve bottomSheetCurve = RnCurve(_outCubic);
  static double _outCubic(double t) => 1 - math.pow(1 - t, 3).toDouble();

  // SlideToConfirm (bid sheet): drag follows the finger; release ≥ 85 % → 120 ms (RN default easing) to the end, then confirm;
  // release short → spring back (bounciness 6). Label opacity 1 → 0 over the first 60 % of the track.
  static const double slideThreshold = 0.85;
  static const slideFinish = Duration(milliseconds: 120);
  static final RnCurve slideFinishCurve = RnCurve(RnEasing.timingDefault);
  static double slideLabelOpacity(double x, double max) => (1 - x / (max * 0.6)).clamp(0.0, 1.0);
}

/// Convenience: an AnimationController-driven clock in ms for the screens above.
class MotionClock extends ChangeNotifier implements ValueListenable<double> {
  MotionClock(this.controller, this.lengthMs) {
    controller.addListener(notifyListeners);
  }
  final AnimationController controller;
  final double lengthMs;
  @override
  double get value => controller.value * lengthMs;
  @override
  void dispose() {
    controller.removeListener(notifyListeners);
    super.dispose();
  }
}

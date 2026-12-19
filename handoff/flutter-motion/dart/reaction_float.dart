// Vingo · Freebie Friday reactions: the subtle float.
//
// Tap an emoji in the picker → one small (24 dp), 85 %-opaque emoji rises 260 dp from the reaction button
// in 1.4 s, sways a little, and fades. Many taps (yours and everyone else's) read as a soft stream beside the
// button; nothing covers the page. Same maths as the app (src/screens/events/reactions/motion.ts).
//
// Two ways to draw a float, same motion:
//   • ReactionLayer (recommended): native widgets, one ticker for every float, cheap with 14 on screen.
//   • ReactionLottieFloat: plays lottie/reactions/ff_reaction_<emoji>.json (markers 'a' | 'b' | 'c').
//
// Needs: package:lottie (only for ReactionLottieFloat). Copy this file into lib/.

import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';

enum Reaction {
  fire('🔥', 'fire'),
  heartEyes('😍', 'heart_eyes'),
  wow('😮', 'wow'),
  clap('👏', 'clap'),
  money('💸', 'money');

  const Reaction(this.glyph, this.file);
  final String glyph;

  /// Lottie file key: `assets/motion/reactions/ff_reaction_<file>.json`
  final String file;
  String get lottieAsset => 'assets/motion/reactions/ff_reaction_$file.json';
}

/// Every number of the float, and the curves, 1:1 with the app.
abstract final class ReactionMotion {
  static const duration = Duration(milliseconds: 1400);
  static const double durationMs = 1400;
  static const double rise = 260; // dp
  static const double size = 24; // dp, your own taps
  static const double ambientSize = 20; // dp, other people's reactions
  static const double ambientOpacity = 0.75; // × peak, other people's reactions
  static const double peak = 0.85; // opacity
  static const double spawnAbove = 6; // dp above the button's top edge
  static const double jitterX = 6; // ± dp
  static const int maxAlive = 14; // the oldest float goes first
  static const ambientEveryMs = (350, 1200); // one of someone else's reactions every 350–1200 ms
  static const pickerIdle = Duration(milliseconds: 4000); // picker closes after this long without a tap
  static const pressScale = 0.9; // reaction button on tap, then springs back (buttonSpring)

  // Picker (05 Reactions): a white pill that grows from its right edge, next to the button (which turns into ×).
  static const pickerIn = Duration(milliseconds: 180); // opacity 0 → 1, scale 0.88 → 1, Cubic ease-out
  static const pickerOut = Duration(milliseconds: 140); // reverse, Quad ease-in
  static const double pickerScaleFrom = 0.88;
  static const double washOpacity = 0.62; // white wash over the page while the picker is open, same timing
  static const double cellPop = 1.25; // tapped emoji in the picker, then springs back (cellSpring)

  /// RN `Animated.spring({ friction: 4, tension: 260 })`.
  static const buttonSpring = SpringDescription(mass: 1, stiffness: 1026.6, damping: 13);

  /// RN `Animated.spring({ friction: 5, tension: 220 })`.
  static const cellSpring = SpringDescription(mass: 1, stiffness: 881.8, damping: 16);

  static const _tau = math.pi * 2;

  static double _easeOutBack(double x, [double s = 1.4]) => 1 + (s + 1) * math.pow(x - 1, 3) + s * math.pow(x - 1, 2);
  static double _easeInOut(double x) => x < 0.5 ? 2 * x * x : 1 - math.pow(-2 * x + 2, 2) / 2;

  /// Offset from the spawn point (dp, y up-negative) at progress t ∈ [0, 1].
  static double x(double t, FloatPath p) =>
      p.drift * math.pow(t, 1.2) + p.wobble * (math.sin(_tau * 1.1 * t + p.phase) - math.sin(p.phase));
  static double y(double t) => -rise * (0.6 * t + 0.4 * (1 - (1 - t) * (1 - t)));

  /// 0.5 → 1 with a small overshoot in the first 120 ms, holds, then 1 → 0.85 over the last 40 %.
  static double scale(double t) {
    final ms = t * durationMs;
    if (ms < 120) return 0.5 + 0.5 * _easeOutBack(ms / 120);
    if (t < 0.6) return 1;
    return 1 - 0.15 * _easeInOut((t - 0.6) / 0.4);
  }

  /// 0 → peak in 100 ms (ease-out), holds to 45 %, then ease-in to 0.
  static double opacity(double t, [double top = peak]) {
    final ms = t * durationMs;
    if (ms < 100) {
      final k = ms / 100;
      return top * (1 - (1 - k) * (1 - k));
    }
    if (t < 0.45) return top;
    final k = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
    return top * (1 - k * k);
  }

  /// Tilt in degrees.
  static double rotationDeg(double t, FloatPath p) => p.r0 + 6 * math.sin(_tau * 0.9 * t + p.phase2);
}

/// Per-float randomness, so a run of taps never looks like a copy-paste stack.
class FloatPath {
  const FloatPath({required this.drift, required this.wobble, required this.phase, required this.r0, required this.phase2, this.jitter = 0});
  final double drift; // dp, −26 … −8 (drifts left, away from the screen edge)
  final double wobble; // dp, 4 … 7
  final double phase; // rad
  final double r0; // deg, −10 … 10
  final double phase2; // rad
  final double jitter; // dp, spawn x offset

  static FloatPath random(math.Random r) => FloatPath(
        drift: -26 + r.nextDouble() * 18,
        wobble: 4 + r.nextDouble() * 3,
        phase: r.nextDouble() * math.pi * 2,
        r0: -10 + r.nextDouble() * 20,
        phase2: r.nextDouble() * math.pi * 2,
        jitter: (r.nextDouble() * 2 - 1) * ReactionMotion.jitterX,
      );

  /// The three paths baked into each Lottie file (markers a, b, c).
  static const a = FloatPath(drift: -18, wobble: 5, phase: 0, r0: -6, phase2: 1);
  static const b = FloatPath(drift: -8, wobble: 6, phase: 2.1, r0: 8, phase2: 3.3);
  static const c = FloatPath(drift: -26, wobble: 4, phase: 4.2, r0: -2, phase2: 5.1);
}

// ───────────────────────── native layer (recommended) ─────────────────────────

class ReactionLayerController {
  _ReactionLayerState? _state;

  /// Your own tap: 24 dp, full peak. Fires a selection haptic.
  void spawn(Reaction r) {
    HapticFeedback.selectionClick();
    _state?._add(r, mine: true);
  }

  /// Someone else's reaction (from the socket): 20 dp, 75 % of the peak.
  void spawnAmbient(Reaction r) => _state?._add(r, mine: false);
}

/// Put this in a Stack that covers the screen (it ignores touches). [origin] is the reaction button's
/// top-centre in this Stack's coordinates. [ambient]: also show made-up reactions from others (demo only;
/// in production call [ReactionLayerController.spawnAmbient] from your live feed).
class ReactionLayer extends StatefulWidget {
  const ReactionLayer({super.key, required this.controller, required this.origin, this.ambient = false, this.imageFor});

  final ReactionLayerController controller;
  final Offset origin;
  final bool ambient;

  /// Optional: draw an image instead of the system emoji font (e.g. the Noto PNGs in tools/emoji/), so
  /// every platform shows the same art. Null: Text with the emoji glyph.
  final ImageProvider Function(Reaction r)? imageFor;

  @override
  State<ReactionLayer> createState() => _ReactionLayerState();
}

class _Float {
  _Float(this.reaction, this.path, this.size, this.peak, this.born);
  final Reaction reaction;
  final FloatPath path;
  final double size;
  final double peak;
  final Duration born;
}

class _ReactionLayerState extends State<ReactionLayer> with SingleTickerProviderStateMixin {
  final _rng = math.Random();
  final _floats = <_Float>[];
  late final Ticker _ticker = createTicker((now) {
    _now = now;
    _floats.removeWhere((f) => now - f.born >= ReactionMotion.duration);
    if (widget.ambient && now >= _nextAmbient) {
      _add(_pickAmbient(), mine: false);
      final (lo, hi) = ReactionMotion.ambientEveryMs;
      _nextAmbient = now + Duration(milliseconds: lo + _rng.nextInt(hi - lo));
    }
    if (_floats.isEmpty && !widget.ambient) _ticker.stop();
    setState(() {});
  });
  Duration _now = Duration.zero;
  Duration _nextAmbient = const Duration(milliseconds: 600);

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
    if (widget.ambient) _ticker.start();
  }

  @override
  void didUpdateWidget(ReactionLayer old) {
    super.didUpdateWidget(old);
    old.controller._state = null;
    widget.controller._state = this;
    if (widget.ambient && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    widget.controller._state = null;
    _ticker.dispose();
    super.dispose();
  }

  void _add(Reaction r, {required bool mine}) {
    if (!_ticker.isActive) {
      _ticker.start(); // ticker time restarts at zero
      _now = Duration.zero;
      _nextAmbient = const Duration(milliseconds: 600);
      _floats.clear();
    }
    _floats.add(_Float(r, FloatPath.random(_rng), mine ? ReactionMotion.size : ReactionMotion.ambientSize,
        mine ? ReactionMotion.peak : ReactionMotion.peak * ReactionMotion.ambientOpacity, _now));
    if (_floats.length > ReactionMotion.maxAlive) _floats.removeAt(0);
  }

  Reaction _pickAmbient() =>
      _rng.nextDouble() < 0.55 ? Reaction.fire : Reaction.values[1 + _rng.nextInt(Reaction.values.length - 1)];

  @override
  Widget build(BuildContext context) {
    final o = widget.origin.translate(0, -ReactionMotion.spawnAbove);
    return IgnorePointer(
      child: Stack(clipBehavior: Clip.none, children: [
        for (final f in _floats) _buildFloat(f, o),
      ]),
    );
  }

  Widget _buildFloat(_Float f, Offset o) {
    final t = ((_now - f.born).inMicroseconds / 1000 / ReactionMotion.durationMs).clamp(0.0, 1.0);
    final s = f.size;
    final face = widget.imageFor != null
        ? Image(image: widget.imageFor!(f.reaction), width: s, height: s, filterQuality: FilterQuality.medium)
        : Text(f.reaction.glyph, textAlign: TextAlign.center, style: TextStyle(fontSize: s * 0.92, height: 1.0));
    // The emoji's bottom-centre starts at the spawn point; scale and tilt act about its centre.
    return Positioned(
      left: o.dx - s / 2 + f.path.jitter + ReactionMotion.x(t, f.path),
      top: o.dy - s + ReactionMotion.y(t),
      width: s,
      height: s,
      child: Opacity(
        opacity: ReactionMotion.opacity(t, f.peak),
        child: Transform.rotate(
          angle: ReactionMotion.rotationDeg(t, f.path) * math.pi / 180,
          child: Transform.scale(scale: ReactionMotion.scale(t), child: Center(child: face)),
        ),
      ),
    );
  }
}

// ───────────────────────── Lottie float ─────────────────────────

/// One float from the Lottie file: plays a random path (marker a, b or c) once, then calls [onDone].
/// Size it 96 × 300 and place it so canvas point (64, 292) sits on the reaction button's top-centre:
///
///   Positioned(left: buttonCentreX - 64, top: buttonTop - 292, width: 96, height: 300,
///              child: ReactionLottieFloat(reaction: r, onDone: () => remove(key)))
///
/// Add one per tap (they overlap freely); keep at most [ReactionMotion.maxAlive].
class ReactionLottieFloat extends StatefulWidget {
  const ReactionLottieFloat({super.key, required this.reaction, this.onDone, this.marker, this.ambient = false});

  final Reaction reaction;
  final VoidCallback? onDone;

  /// 'a' | 'b' | 'c'; null picks one at random.
  final String? marker;

  /// Other people's reaction: drawn at 20/24 size and 75 % opacity.
  final bool ambient;

  @override
  State<ReactionLottieFloat> createState() => _ReactionLottieFloatState();
}

class _ReactionLottieFloatState extends State<ReactionLottieFloat> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);
  static final _rng = math.Random();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _loaded(LottieComposition comp) {
    final name = widget.marker ?? const ['a', 'b', 'c'][_rng.nextInt(3)];
    final m = comp.getMarker(name)!;
    _c.duration = comp.duration;
    _c.value = m.start;
    _c.animateTo(m.end, duration: ReactionMotion.duration, curve: const Interval(0, 1)).whenComplete(() => widget.onDone?.call());
  }

  @override
  Widget build(BuildContext context) {
    Widget w = Lottie.asset(
      widget.reaction.lottieAsset,
      controller: _c,
      onLoaded: _loaded,
      width: 96,
      height: 300,
      options: LottieOptions(enableApplyingOpacityToLayers: true),
    );
    if (widget.ambient) {
      // shrink about the spawn point (64, 286), fade to 75 %
      w = Opacity(
        opacity: ReactionMotion.ambientOpacity,
        child: Transform.scale(
          scale: ReactionMotion.ambientSize / ReactionMotion.size,
          alignment: const Alignment(64 / 48 - 1, 286 / 150 - 1),
          child: w,
        ),
      );
    }
    return IgnorePointer(child: w);
  }
}

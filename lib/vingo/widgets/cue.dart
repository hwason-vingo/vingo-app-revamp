import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Icon micro-animations (subtle: ≤ ~3px / ~12°), played once each time an item becomes
/// selected. Same vocabulary as the RN build of the final homepage.
enum CueKind { hop, dance, wobble, pop, bounce, tilt, flash, sway, tap, step, beat }

class Cue extends StatefulWidget {
  const Cue({super.key, required this.kind, required this.active, required this.child, this.duration = const Duration(milliseconds: 620)});
  final CueKind kind;
  final bool active;
  final Widget child;
  final Duration duration;

  @override
  State<Cue> createState() => _CueState();
}

class _CueState extends State<Cue> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration, value: 1);

  @override
  void didUpdateWidget(Cue old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Piecewise-linear keyframes, like RN interpolate().
  static double _k(double t, List<double> i, List<double> o) {
    if (t <= i.first) return o.first;
    for (var n = 1; n < i.length; n++) {
      if (t <= i[n]) {
        final f = (t - i[n - 1]) / (i[n] - i[n - 1]);
        return o[n - 1] + (o[n] - o[n - 1]) * f;
      }
    }
    return o.last;
  }

  static const _deg = math.pi / 180;

  static Alignment _origin(CueKind k) => switch (k) {
    CueKind.hop || CueKind.bounce => const Alignment(0, 1),
    CueKind.dance => const Alignment(0, 0.4),
    CueKind.wobble => const Alignment(0, -0.8),
    CueKind.pop => const Alignment(0, 0.2),
    CueKind.tilt => const Alignment(0, 0.8),
    CueKind.sway => const Alignment(-0.4, 0.8),
    CueKind.tap => const Alignment(0.4, 0.5),
    CueKind.step => const Alignment(-0.6, 1),
    CueKind.flash || CueKind.beat => Alignment.center,
  };

  Matrix4 _m(double t) {
    final m = Matrix4.identity();
    switch (widget.kind) {
      case CueKind.hop:
        final s = _k(t, [0, .35, .7, 1], [1, 1.07, .98, 1]);
        m.translateByDouble(0, _k(t, [0, .35, .7, 1], [0, -3, .4, 0]), 0, 1);
        m.scaleByDouble(s, s, 1, 1);
      case CueKind.dance:
        m.translateByDouble(0, _k(t, [0, .2, .4, .6, 1], [0, -1.5, 0, -1, 0]), 0, 1);
        m.rotateZ(_k(t, [0, .2, .4, .6, .8, 1], [0, -10, 9, -5, 2, 0]) * _deg);
      case CueKind.wobble:
        m.rotateZ(_k(t, [0, .22, .46, .7, .88, 1], [0, 11, -8, 4, -1.5, 0]) * _deg);
      case CueKind.pop:
        final s = _k(t, [0, .3, .62, 1], [1, 1.12, .97, 1]);
        m.scaleByDouble(s, s, 1, 1);
      case CueKind.bounce:
        m.translateByDouble(0, _k(t, [0, .25, .5, .72, 1], [0, -3.5, 0, -1.2, 0]), 0, 1);
        m.scaleByDouble(1, _k(t, [0, .25, .5, .58, .75, 1], [1, 1.04, .92, .98, 1.01, 1]), 1, 1);
      case CueKind.tilt:
        m.rotateZ(_k(t, [0, .3, .6, 1], [0, -12, 4, 0]) * _deg);
      case CueKind.flash:
        final s = _k(t, [0, .15, .3, 1], [1, .9, 1.1, 1]);
        m.scaleByDouble(s, s, 1, 1);
      case CueKind.beat:
        final s = _k(t, [0, .18, .32, .5, .7, 1], [1, 1.1, 1, 1.07, 1, 1]);
        m.scaleByDouble(s, s, 1, 1);
      case CueKind.step:
        m.translateByDouble(_k(t, [0, .3, .6, 1], [0, 1.5, -.5, 0]), 0, 0, 1);
        m.rotateZ(_k(t, [0, .3, .6, 1], [0, -10, 3, 0]) * _deg);
      case CueKind.sway:
        m.rotateZ(_k(t, [0, .25, .5, .75, 1], [0, 8, -6, 3, 0]) * _deg);
      case CueKind.tap:
        m.rotateZ(_k(t, [0, .4, .55, .72, 1], [0, -22, 9, -2, 0]) * _deg);
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: VMotion.cue);
    return AnimatedBuilder(
      animation: a,
      builder: (_, child) => Transform(alignment: _origin(widget.kind), transform: _m(a.value), child: child),
      child: widget.child,
    );
  }
}

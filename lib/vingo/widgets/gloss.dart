import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'primitives.dart';

/// One inner shadow (CSS `inset` box-shadow).
class InsetShadow {
  const InsetShadow(this.color, this.offset, this.blur);
  final Color color;
  final Offset offset;
  final double blur;
}

/// Figma's "glossy" fill used by the bid flow's status row, slide bar, custom button and
/// clock bubble: `linear-gradient(180deg, #FFFFFF@sheen 0%, #FFFFFF00 60%)` over a flat fill,
/// with inset shadows `0 -4 8 #00000029` and `0 2 2 #FFFFFF99`.
class Gloss extends StatelessWidget {
  const Gloss({
    super.key,
    required this.color,
    required this.radius,
    this.sheen = 0.32,
    this.child,
    this.shadows = const [],
    this.width,
    this.height,
    this.padding,
    this.flat = false,
    this.gradient,
    this.rim,
    this.insetShadows,
  });

  /// Plain fill: no sheen and no inset shadows.
  final bool flat;

  /// Fill drawn instead of [color] when set (the dark-mode pill sweeps).
  final Gradient? gradient;

  /// 1 px edge drawn over the fill (dark-mode rim).
  final Color? rim;

  /// Replaces [insets] when set (dark mode uses a single 0 1 0 white-10 lip).
  final List<InsetShadow>? insetShadows;
  final Color color;
  final double radius;
  final double sheen;
  final Widget? child;
  final List<BoxShadow> shadows;
  final double? width, height;
  final EdgeInsetsGeometry? padding;

  /// Dark elevation styles' only inner shadow: `inset 0 1 0 #FFFFFF1A`.
  static const darkLip = [InsetShadow(Color(0x1AFFFFFF), Offset(0, 1), 0)];

  /// Paints the default yellow gloss pill behind [child] (which then draws no fill of its own).
  /// Dark-mode CTAs use the light gloss as-is (Events dark mode 04): no drop shadow, no lip.
  static Widget behind(Widget child, {double radius = 999}) => Stack(
    children: [
      Positioned.fill(child: Gloss(color: VC.yellow500, radius: radius)),
      child,
    ],
  );

  static const insets = [
    InsetShadow(Color(0x29000000), Offset(0, -4), 8),
    InsetShadow(Color(0x99FFFFFF), Offset(0, 2), 2),
  ];

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(borderRadius: r, boxShadow: shadows),
      child: ClipRRect(
        borderRadius: r,
        child: CustomPaint(
          painter: _GlossPainter(color, flat ? 0 : sheen, radius, gradient),
          foregroundPainter: flat && insetShadows == null && rim == null
              ? null
              : InsetShadowPainter(insetShadows ?? (flat ? const [] : insets), radius, rim: rim),
          child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
        ),
      ),
    );
  }
}

class _GlossPainter extends CustomPainter {
  _GlossPainter(this.color, this.sheen, this.radius, this.gradient);
  final Color color;
  final double sheen, radius;
  final Gradient? gradient;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final fill = Paint()..color = color;
    if (gradient != null) fill.shader = gradient!.createShader(Offset.zero & size);
    canvas.drawRRect(rr, fill);
    if (sheen <= 0) return;
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            VC.onColour.withValues(alpha: sheen),
            VC.onColour.withValues(alpha: 0),
          ],
          stops: const [0, 0.6],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_GlossPainter old) =>
      old.color != color || old.sheen != sheen || old.radius != radius || old.gradient != gradient;
}

/// Paints CSS-style inset shadows inside a rounded rect of [radius].
class InsetShadowPainter extends CustomPainter {
  const InsetShadowPainter(this.shadows, this.radius, {this.rim});
  final List<InsetShadow> shadows;
  final double radius;

  /// Optional 1 px edge stroked inside the shape after the shadows.
  final Color? rim;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rr);
    for (final s in shadows) {
      // A ring: big rect minus the (offset) shape, blurred, so only the edge bleeds in.
      final hole = rr.shift(s.offset);
      final path = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(s.blur * 3 + 20))
        ..addRRect(hole);
      final paint = Paint()..color = s.color;
      if (s.blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, s.blur / 2);
      canvas.drawPath(path, paint);
    }
    canvas.restore();
    if (rim != null) {
      canvas.drawRRect(
        rr.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = rim!,
      );
    }
  }

  @override
  bool shouldRepaint(InsetShadowPainter old) => old.radius != radius || old.shadows != shadows || old.rim != rim;
}

/// "Slide to bid ₹856" / "Slide to place bid": a 60-tall glossy yellow pill with a 52
/// white knob (arrow-right 20). Drag the knob past 82 % of the track to confirm; letting go
/// earlier springs it back (RN-equivalent spring). The label fades as the knob travels.
/// Same colours in light and dark (bid-bar/slide/* are "unchanged"): white knob, ink label.
class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.color = VC.yellow500,
    this.height = 60,
    this.enabled = true,
    this.doneLabel,
    this.glossy = true,
    this.labelInset = 10,
    this.gradient,
    this.shadows = const [],
    this.insetShadows,
  });

  /// Track fill drawn instead of [color] when set (dark mode: accent/yellow → soft/yellow).
  final Gradient? gradient;

  /// Drop shadows under the track (dark mode: Dark/Elevation 3 Floating).
  final List<BoxShadow> shadows;

  /// Replaces the glossy inset shadows when set (dark mode: the 0 1 0 white-10 lip).
  final List<InsetShadow>? insetShadows;

  final String label;
  final String? doneLabel;
  final Future<void> Function() onConfirmed;
  final Color color;
  final double height;
  final bool enabled;

  /// Glossy finish (PDP bottom bar) or flat fill (Review your bid, Figma 12).
  final bool glossy;

  /// Gap between the knob and the label (10 in the PDP bar, 16 on Review).
  final double labelInset;

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> with TickerProviderStateMixin {
  late final AnimationController _x = AnimationController.unbounded(vsync: this, value: 0);
  double _max = 1;
  bool _busy = false;
  bool _done = false;

  static const _knob = 52.0;
  static const _pad = 4.0;

  @override
  void dispose() {
    _x.dispose();
    super.dispose();
  }

  void _springTo(double v, {double velocity = 0}) {
    _x.animateWith(
      SpringSimulation(
        const SpringDescription(mass: 1, stiffness: 320, damping: 28),
        _x.value,
        v,
        velocity / math.max(_max, 1),
      ),
    );
  }

  Future<void> _release(double velocity) async {
    if (_busy) return;
    final p = _x.value;
    if (p > 0.82 || (p > 0.5 && velocity > 900)) {
      _busy = true;
      HapticFeedback.mediumImpact();
      _springTo(1);
      setState(() => _done = true);
      await widget.onConfirmed();
      if (!mounted) return;
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _done = false;
      });
      _springTo(0);
    } else {
      _springTo(0, velocity: velocity);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        _max = c.maxWidth - _knob - _pad * 2;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: widget.enabled && !_busy ? (_) => _x.stop() : null,
          onHorizontalDragUpdate: widget.enabled && !_busy
              ? (d) {
                  final before = _x.value;
                  _x.value = (_x.value + d.delta.dx / _max).clamp(0.0, 1.0);
                  if (before < 0.82 && _x.value >= 0.82) HapticFeedback.selectionClick();
                }
              : null,
          onHorizontalDragEnd: widget.enabled
              ? (d) => _release(d.velocity.pixelsPerSecond.dx)
              : null,
          onTap: widget.enabled && !_busy
              ? () {
                  // A tap nudges the knob to hint the gesture.
                  HapticFeedback.selectionClick();
                  _x.animateWith(
                    SpringSimulation(
                      const SpringDescription(mass: 1, stiffness: 300, damping: 14),
                      _x.value,
                      0,
                      2.4,
                    ),
                  );
                }
              : null,
          child: Gloss(
            color: widget.color,
            // Same gloss in light and dark (Events dark mode 04: "CTA as in light").
            gradient: widget.gradient,
            shadows: widget.shadows,
            insetShadows: widget.insetShadows,
            radius: widget.height / 2,
            height: widget.height,
            flat: !widget.glossy,
            child: AnimatedBuilder(
              animation: _x,
              builder: (context, _) {
                final p = _x.value.clamp(0.0, 1.0);
                final left = _pad + _max * _x.value.clamp(-0.05, 1.05);
                return Stack(
                  children: [
                    // Trail behind the knob.
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: left + _knob / 2,
                      child: Opacity(
                        opacity: (p * 1.6).clamp(0.0, 1.0) * 0.35,
                        child: DecoratedBox(decoration: BoxDecoration(color: VC.onColour)),
                      ),
                    ),
                    Positioned(
                      left: _pad + _knob + widget.labelInset,
                      right: 18,
                      top: 0,
                      bottom: 0,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Opacity(
                          opacity: _done ? 1 : (1 - p * 1.4).clamp(0.0, 1.0),
                          child: Transform.translate(
                            offset: Offset(p * 18, 0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    _done ? (widget.doneLabel ?? widget.label) : widget.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.clip,
                                    softWrap: false,
                                    style: VFont.onest(16, FontWeight.w600, VC.onLightColour),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: left,
                      top: (widget.height - _knob) / 2,
                      child: Container(
                        width: _knob,
                        height: _knob,
                        decoration: BoxDecoration(
                          color: VC.onColour,
                          borderRadius: BorderRadius.circular(_knob / 2),
                          boxShadow: p > 0.01
                              ? const [
                                  BoxShadow(
                                    color: Color(0x1F000000),
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: _done
                            ? const _Spinner()
                            : const VSvg('assets/vingo/common/ic_arrow_right.svg', size: 20),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _Spinner extends StatefulWidget {
  const _Spinner();
  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _c,
    child: CustomPaint(size: const Size(20, 20), painter: _ArcPainter()),
  );
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawArc(
      (Offset.zero & size).deflate(1),
      0,
      math.pi * 1.4,
      false,
      Paint()
        ..color = VC.onLightColour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => false;
}

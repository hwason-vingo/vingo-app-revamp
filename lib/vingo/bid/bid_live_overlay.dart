import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../events/end_of_bid/eob_parts.dart';
import '../events/end_of_bid/gold_sheet.dart';
import '../theme.dart';
import 'bid_models.dart';

/// "Events/Bid live overlay" (2122:3178, frame "Bid flow · 13b PDP · Bid is live (overlay)"):
/// shown over the PDP the moment a bid is accepted — no navigation. Scrim #000 30 % (fades in
/// 160 ms); a compact gold card springs from 0.92 (360 ms) with "YOU’RE #1", the amount counting
/// up from the previous bid (400 ms) and a success haptic; the rings ripple out once and 26
/// confetti pieces burst out (700 ms ease-out) then drift down 16 pt while fading. Dismisses
/// itself after 1.8 s (200 ms fade) or on tap.
class BidLiveOverlay extends StatefulWidget {
  const BidLiveOverlay({
    super.key,
    required this.amount,
    required this.from,
    required this.rank,
    required this.total,
    required this.onDone,
    this.autoDismiss = true,
  });

  /// False on the QA deep link: stays until tapped.
  final bool autoDismiss;

  final int amount, from, rank, total;
  final VoidCallback onDone;

  @override
  State<BidLiveOverlay> createState() => _BidLiveOverlayState();
}

class _BidLiveOverlayState extends State<BidLiveOverlay> with TickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
    ..forward();
  late final AnimationController _card = AnimationController.unbounded(vsync: this, value: 0);
  late final AnimationController _out = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
  Timer? _auto;

  static const _spring = SpringDescription(mass: 1, stiffness: 320, damping: 22);

  @override
  void initState() {
    super.initState();
    _card.animateWith(SpringSimulation(_spring, 0, 1, 0));
    HapticFeedback.mediumImpact();
    if (widget.autoDismiss) _auto = Timer(const Duration(milliseconds: 1800), _dismiss);
  }

  @override
  void dispose() {
    _auto?.cancel();
    _t.dispose();
    _card.dispose();
    _out.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    _auto?.cancel();
    if (_out.isAnimating || _out.value == 1) return;
    await _out.forward();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final lead = widget.rank == 1;
    final detail = lead
        ? 'You’re leading ${widget.total} bids. We’ll ping you the moment someone outbids you.'
        : 'You’re #${widget.rank} of ${widget.total}. Raise it any time to take the lead.';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _dismiss,
      child: AnimatedBuilder(
        animation: Listenable.merge([_t, _card, _out]),
        builder: (context, _) {
          final ms = _t.value * 1800;
          final scrim = (ms / 160).clamp(0.0, 1.0);
          final c = _card.value;
          final count = Curves.easeOutCubic.transform((ms / 400).clamp(0.0, 1.0));
          final shown = (widget.from + (widget.amount - widget.from) * count).round();
          final rings = Curves.easeOutCubic.transform((ms / 700).clamp(0.0, 1.0));
          final size = MediaQuery.sizeOf(context);
          final centre = Offset(size.width / 2, size.height / 2 - 10.1);
          return Opacity(
            opacity: 1 - _out.value,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: const Color(0x4D000000).withValues(alpha: 0.3 * scrim))),
                Positioned.fill(child: CustomPaint(painter: _ConfettiPainter(ms, centre, fade: widget.autoDismiss))),
                Center(
                  child: Transform.translate(
                    offset: const Offset(0, -10.1),
                    child: Opacity(
                      opacity: c.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 0.92 + 0.08 * c,
                        child: GoldSheet(
                          width: 300,
                          haloY: 126.8,
                          rings: rings,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              EobEyebrow(outcome: EobOutcome.won, text: 'You’re #${widget.rank}'),
                              const SizedBox(height: 10),
                              GoldAmount(inr(shown)),
                              const SizedBox(height: 14),
                              Text('Your bid is live', style: VFont.titleLarge),
                              const SizedBox(height: 8),
                              Text(
                                detail,
                                textAlign: TextAlign.center,
                                style: VFont.manrope(14, FontWeight.w500, VC.text2, height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

enum _Shape { bar, square, dot }

/// Confetti pieces as placed in the Figma frame: centre relative to the card centre, shape,
/// size, rotation and brand colour.
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.ms, this.c, {this.fade = true});
  final double ms;
  final Offset c;
  final bool fade;

  static const _y = VC.yellow500, _p = VC.purple500, _k = Color(0xFFFB8BC9), _g = VC.green500, _w = VC.white;

  // (x, y) are frame centres (402 × 874, card centre 201, 426.9).
  static const _pieces = <(double, double, _Shape, double, double, Color)>[
    (11.4, 437.7, _Shape.bar, 0, 71, _y),
    (18.7, 401.8, _Shape.dot, 6, -54, _p),
    (26.3, 391.8, _Shape.square, 7, -81, _k),
    (26.5, 360.6, _Shape.bar, 0, 10, _g),
    (17.6, 335.9, _Shape.dot, 7, -50, _y),
    (29.5, 309.0, _Shape.square, 7, -7, _p),
    (45.3, 300.1, _Shape.bar, 0, 23, _w),
    (62.4, 251.0, _Shape.dot, 8, -51, _y),
    (79.7, 241.6, _Shape.square, 7, -48, _p),
    (110.0, 244.3, _Shape.bar, 0, 35, _k),
    (128.6, 214.5, _Shape.dot, 6, 40, _g),
    (162.8, 202.1, _Shape.square, 7, 22, _y),
    (190.4, 196.6, _Shape.bar, 0, 58, _p),
    (215.3, 224.2, _Shape.dot, 8, -39, _w),
    (247.5, 230.8, _Shape.square, 7, 29, _y),
    (266.5, 223.9, _Shape.bar, 0, -14, _p),
    (300.1, 244.5, _Shape.dot, 6, 3, _k),
    (318.6, 268.6, _Shape.square, 7, 72, _g),
    (339.0, 271.4, _Shape.bar, 0, 73, _y),
    (347.5, 284.6, _Shape.dot, 8, -12, _p),
    (356.9, 298.1, _Shape.square, 7, -16, _w),
    (383.4, 338.0, _Shape.bar, 0, 24, _y),
    (388.1, 360.1, _Shape.dot, 6, 20, _p),
    (376.2, 393.6, _Shape.square, 7, 72, _k),
    (378.9, 398.4, _Shape.bar, 0, -87, _g),
    (372.5, 441.2, _Shape.dot, 7, -41, _y),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (ms <= 0) return;
    final burst = Curves.easeOut.transform((ms / 700).clamp(0.0, 1.0));
    final drift = fade ? ((ms - 700) / 1100).clamp(0.0, 1.0) : 0.0;
    final op = 1 - drift;
    if (op <= 0) return;
    for (final (i, (x, y, shape, s, deg, color)) in _pieces.indexed) {
      final to = Offset(x - 201, y - 426.9);
      final p = c + to * (0.2 + 0.8 * burst) + Offset(0, 16 * drift);
      final paint = Paint()..color = color.withValues(alpha: op);
      canvas
        ..save()
        ..translate(p.dx, p.dy)
        ..rotate((deg + (1 - burst) * (i.isEven ? -90 : 90)) * math.pi / 180);
      switch (shape) {
        case _Shape.bar:
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 4, height: 12), const Radius.circular(2)), paint);
        case _Shape.square:
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s, height: s), const Radius.circular(1.5)), paint);
        case _Shape.dot:
          canvas.drawCircle(Offset.zero, s / 2, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.ms != ms || old.c != c;
}

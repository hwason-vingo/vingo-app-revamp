import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bid/bid_models.dart';
import '../../theme.dart';
import '../../widgets/primitives.dart';
import '../../widgets/gloss.dart' show InsetShadow, InsetShadowPainter;
import 'eob_motion.dart';
import 'eob_parts.dart';

const _ev = 'assets/vingo/events';

/// "Events/Won sheet" surface shared by the Pay-now sheet (1777:1923) and the Bid live card
/// (2122:3178): radius 32, 1.5 white rim, gold fill #FFE280 → #FFF4CC (55 %) → #FFFDF5, white
/// radial glow (300) and five gold rings (430 … 150) centred on the amount.
class GoldSheet extends StatelessWidget {
  const GoldSheet({
    super.key,
    required this.child,
    required this.haloY,
    this.padding = EdgeInsets.zero,
    this.rings = 1,
    this.width,
  });

  final Widget child;

  /// Halo centre, from the sheet's top edge.
  final double haloY;
  final EdgeInsets padding;

  /// Ring entrance 0 → 1 (opacity, scale .9 → 1).
  final double rings;
  final double? width;

  static const shadows = [
    BoxShadow(color: Color(0x4D5E4100), offset: Offset(0, 24), blurRadius: 60),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 2), blurRadius: 8),
  ];

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(32);
    return Container(
      width: width,
      decoration: BoxDecoration(borderRadius: r, boxShadow: shadows),
      child: CustomPaint(
        foregroundPainter: const InsetShadowPainter([InsetShadow(Color(0xE6FFFFFF), Offset(0, 1), 0)], 32),
        child: ClipRRect(
          borderRadius: r,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: r,
              border: Border.all(color: VC.white, width: 1.5),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE280), Color(0xFFFFF4CC), Color(0xFFFFFDF5)],
                stops: [0, 0.55, 1],
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: LayoutBuilder(
                      builder: (_, c) => Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (final d in const [300.0, 430.0, 360.0, 290.0, 220.0, 150.0])
                            Positioned(
                              left: c.maxWidth / 2 - d / 2,
                              top: haloY - d / 2,
                              width: d,
                              height: d,
                              child: d == 300
                                  ? const VSvg('$_ev/pay_glow.svg', size: 300)
                                  : Opacity(
                                      opacity: rings.clamp(0.0, 1.0),
                                      child: Transform.scale(
                                        scale: 0.9 + 0.1 * rings,
                                        child: VSvg('$_ev/pay_ring${d.toInt()}.svg', size: d),
                                      ),
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Pay now ───────────────────────────────────────────────────────────────

/// "End of bid · Final · won · Pay now" (1777:1923): the PDP stays underneath, dimmed
/// (#161616 at 80 %, background blur) while the gold sheet springs up from the bottom with a
/// live 24-hour payment countdown. Swipe it down (or past 110 pt / fast flick) to dismiss.
class WonPayOverlay extends StatefulWidget {
  const WonPayOverlay({
    super.key,
    required this.amount,
    required this.onPay,
    required this.onClose,
    this.payWithin = const Duration(hours: 23, minutes: 59, seconds: 41),
  });
  final int amount;
  final Duration payWithin;
  final VoidCallback onPay, onClose;

  @override
  State<WonPayOverlay> createState() => _WonPayOverlayState();
}

class _WonPayOverlayState extends State<WonPayOverlay> with TickerProviderStateMixin {
  static const _travel = 520.0;
  late final AnimationController _y = AnimationController.unbounded(vsync: this, value: _travel);
  late final AnimationController _scrim = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));
  late final AnimationController _rings = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  late final DateTime _deadline = DateTime.now().add(widget.payWithin);
  Timer? _tick;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _scrim.forward();
    _y.animateWith(SpringSimulation(RnSpring.payIn, _travel, 0, 0));
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) _rings.forward();
    });
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) HapticFeedback.mediumImpact();
    });
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_left == Duration.zero) _close();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _y.dispose();
    _scrim.dispose();
    _rings.dispose();
    super.dispose();
  }

  Duration get _left {
    final d = _deadline.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  Future<void> _close() async {
    if (_closing) return;
    _closing = true;
    _scrim.duration = const Duration(milliseconds: 200);
    unawaited(_scrim.animateBack(0, curve: const Cubic(0.42, 0, 1, 1)));
    await _y.animateTo(_travel, duration: const Duration(milliseconds: 220), curve: Curves.easeInCubic);
    widget.onClose();
  }

  void _drag(DragUpdateDetails d) {
    if (_closing) return;
    _y.value = math.max(0, _y.value + d.delta.dy);
  }

  void _release(DragEndDetails d) {
    if (_closing) return;
    if (_y.value > 110 || d.velocity.pixelsPerSecond.dy > 1000) {
      _close();
    } else {
      _y.animateWith(SpringSimulation(RnSpring.payBack, _y.value, 0, d.velocity.pixelsPerSecond.dy));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final l = _left;
    String two(int v) => v.toString().padLeft(2, '0');
    final clock = '${two(l.inHours)}:${two(l.inMinutes % 60)}:${two(l.inSeconds % 60)}';
    final price = inr(widget.amount);

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: _close,
            child: AnimatedBuilder(
              animation: _scrim,
              builder: (_, _) {
                final s = Curves.easeOut.transform(_scrim.value);
                return BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6 * s, sigmaY: 6 * s),
                  child: ColoredBox(color: const Color(0xFF161616).withValues(alpha: 0.8 * s)),
                );
              },
            ),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: math.max(bottom, 8) + 6,
          child: AnimatedBuilder(
            animation: Listenable.merge([_y, _rings]),
            builder: (_, sheet) => Transform.translate(offset: Offset(0, _y.value), child: sheet),
            child: GestureDetector(
              onVerticalDragUpdate: _drag,
              onVerticalDragEnd: _release,
              child: AnimatedBuilder(
                animation: _rings,
                builder: (_, _) => GoldSheet(
                  haloY: 108.8,
                  rings: Curves.easeOutCubic.transform(_rings.value),
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
                  child: Column(
                    children: [
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(color: const Color(0x29000000), borderRadius: BorderRadius.circular(2)),
                      ),
                      const SizedBox(height: 28),
                      const EobEyebrow(outcome: EobOutcome.won, text: 'You won'),
                      const SizedBox(height: 10),
                      GoldAmount(price),
                      const SizedBox(height: 14),
                      Text('You won the bid!', style: VFont.titleLarge),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 290,
                        child: Text.rich(
                          TextSpan(
                            text: 'Pay within ',
                            children: [
                              TextSpan(
                                text: clock,
                                style: VFont.manrope(14, FontWeight.w700, VC.ink, height: 1.4)
                                    .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                              ),
                              const TextSpan(text: ' to make it yours. After that, it goes to the next in line.'),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: VFont.manrope(14, FontWeight.w500, VC.text2, height: 1.4),
                        ),
                      ),
                      const SizedBox(height: 28),
                      EobCta(label: 'Pay $price now', onTap: widget.onPay),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

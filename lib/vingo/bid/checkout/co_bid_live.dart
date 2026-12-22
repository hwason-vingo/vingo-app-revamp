import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../theme.dart';
import '../../widgets/primitives.dart';
import '../bid_models.dart';
import '../dark_paint.dart';
import 'checkout_data.dart';
import 'checkout_flow.dart';
import 'co_widgets.dart';

/// 13 Your bid is live (1553:33326). The badge springs in with a medium haptic, two yellow rings
/// pulse out of it and a short burst of brand-colour confetti falls away; the copy rises in after.
/// Not swipe-dismissable: leave with "Browse similar items" (→ PDP) or "Go Home" (→ first route).
class BidLivePage extends StatefulWidget {
  const BidLivePage({super.key, required this.session});
  final CheckoutSession session;

  @override
  State<BidLivePage> createState() => _BidLivePageState();
}

class _BidLivePageState extends State<BidLivePage> with TickerProviderStateMixin {
  static const _pop = SpringDescription(mass: 1, stiffness: 300, damping: 13); // visible overshoot
  late final AnimationController _badge = AnimationController.unbounded(vsync: this, value: 0);
  late final AnimationController _fx = AnimationController(vsync: this, duration: const Duration(milliseconds: 1700));
  late final List<_Confetto> _confetti = _Confetto.burst(math.Random(42), 38);

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 140), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _badge.animateWith(SpringSimulation(_pop, 0, 1, 0));
      _fx.forward();
    });
  }

  @override
  void dispose() {
    _badge.dispose();
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final p = s.product;
    final amount = inr(s.amount);
    final rank = p.bids + 1;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final badgeTop = coY(context, 150);
    Widget rise(int i, Widget child) => Entrance(delay: Duration(milliseconds: 260 + 60 * i), child: child);

    return PopScope(
      canPop: false,
      child: ColoredBox(
        color: VC.white,
        child: Stack(
          children: [
            Positioned(
              left: 20,
              right: 20,
              top: badgeTop,
              child: Column(
                children: [
                  SizedBox(
                    width: 88,
                    height: 88,
                    child: AnimatedBuilder(
                      animation: _badge,
                      builder: (context, child) => Transform.scale(
                        scale: _badge.value.clamp(0.0, 2.0),
                        child: Transform.rotate(angle: (1 - _badge.value) * -0.35, child: child),
                      ),
                      // Dark: accent/yellow ring (eob ring/won) around the transparent 3D check.
                      child: Container(
                        decoration: VTheme.dark
                            ? BoxDecoration(shape: BoxShape.circle, border: Border.all(color: DarkInk.accentYellow, width: 5))
                            : const BoxDecoration(color: VC.yellow500, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: const Co3D(CoAsset.check3d, size: 72),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  rise(0, Text(CoCopy.liveTitle, style: VFont.pjs(24, FontWeight.w600, VC.ink, height: 1.2, ls: -0.48))),
                  const SizedBox(height: 14),
                  rise(
                    1,
                    Text(
                      '$amount · You’re leading · #1 of $rank',
                      style: VFont.manrope(13, FontWeight.w700, VC.text2),
                    ),
                  ),
                  const SizedBox(height: 14 + 12),
                  rise(
                    2,
                    Row(
                      children: [
                        CoThumb(p.image, size: 56, radius: 14),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.title, style: VFont.manrope(13, FontWeight.w700, VC.ink)),
                              const SizedBox(height: 2),
                              Text('${CoCopy.yourBid} $amount', style: VFont.manrope(12, FontWeight.w500, VC.text2)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  rise(3, const CoDivider()),
                  const SizedBox(height: 14),
                  rise(
                    3,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(CoCopy.whatNow, style: VFont.manrope(14, FontWeight.w700, VC.ink)),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: double.infinity,
                          child: Text(
                            'Vingo reviews your bid alongside $rank others. If the seller accepts, you’ll have 24 hours to pay.',
                            style: VFont.manrope(13, FontWeight.w500, VC.text2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Rings + confetti, centred on the badge.
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _fx,
                  builder: (context, _) => CustomPaint(
                    painter: _CelebrationPainter(
                      t: _fx.value,
                      center: Offset(MediaQuery.sizeOf(context).width / 2, badgeTop + 44),
                      confetti: _confetti,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: bottom + 10,
              child: Entrance(
                delay: const Duration(milliseconds: 460),
                child: Column(
                  children: [
                    CoButton(label: CoCopy.browse, outline: true, onTap: () => s.browseSimilar(context)),
                    const SizedBox(height: 10),
                    CoButton(label: CoCopy.goHome, onTap: () => s.goHome(context)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Confetto {
  _Confetto(this.angle, this.speed, this.spin, this.color, this.round, this.size);
  final double angle, speed, spin, size;
  final Color color;
  final bool round;

  static const _colors = [VC.yellow500, VC.purple500, VC.purple200, VC.green500, VC.pink200, VC.blue200, VC.red200];

  static List<_Confetto> burst(math.Random r, int n) => [
    for (var i = 0; i < n; i++)
      _Confetto(
        // Mostly upward fan (−160° … −20°), a few sideways.
        -math.pi * (0.1 + 0.8 * r.nextDouble()),
        260 + r.nextDouble() * 260,
        (r.nextDouble() - 0.5) * 14,
        _colors[i % _colors.length],
        r.nextDouble() < 0.3,
        5 + r.nextDouble() * 3,
      ),
  ];
}

class _CelebrationPainter extends CustomPainter {
  _CelebrationPainter({required this.t, required this.center, required this.confetti});
  final double t;
  final Offset center;
  final List<_Confetto> confetti;

  static const _total = 1.7; // s

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final secs = t * _total;

    // Two rings pulse out of the badge (88 → 176), fading.
    for (final start in const [0.0, 0.22]) {
      final k = ((secs - start) / 0.9).clamp(0.0, 1.0);
      if (k <= 0 || k >= 1) continue;
      final e = const Cubic(0.22, 1, 0.36, 1).transform(k);
      canvas.drawCircle(
        center,
        44 + 44 * e,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - k) + 0.5
          ..color = VC.yellow500.withValues(alpha: 0.7 * (1 - k)),
      );
    }

    // Confetti: ballistic with drag + gravity, fading over the last 40 %.
    const g = 900.0;
    final fade = t < 0.6 ? 1.0 : (1 - (t - 0.6) / 0.4);
    for (final c in confetti) {
      final drag = math.exp(-1.6 * secs);
      final travel = c.speed * (1 - drag) / 1.6;
      final p = center +
          Offset(math.cos(c.angle) * travel, math.sin(c.angle) * travel + 0.5 * g * secs * secs * 0.55) +
          Offset(math.cos(c.angle) * 40, math.sin(c.angle) * 40);
      final paint = Paint()..color = c.color.withValues(alpha: fade.clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(c.spin * secs);
      if (c.round) {
        canvas.drawCircle(Offset.zero, c.size / 2, paint);
      } else {
        // Flip on one axis to suggest a tumbling paper strip.
        canvas.scale(1, math.cos(c.spin * secs * 1.7).abs() * 0.8 + 0.2);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: c.size, height: c.size * 1.6), const Radius.circular(1.5)),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter old) => old.t != t;
}

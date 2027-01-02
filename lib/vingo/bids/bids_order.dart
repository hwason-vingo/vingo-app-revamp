import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../widgets/primitives.dart';
import 'bids_kit.dart';

// Bids (mock) — the one payment screen (Order 2 · Payment 3427:1889, Paying 3427:2005) and
// "It's yours" (3427:2128). Payment is ONE button tap here (the user's call), unlike slide-to-pay
// elsewhere. Nothing is charged: the result is scripted.

enum PayResult { paid, failed }

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.amount,
    required this.off,
    required this.sellerName,
    required this.product,
    required this.seller,
    this.seconds,
    this.freePerks = true,
    this.fails = false,
    this.paying = false,
  });
  final int amount, off;
  final int? seconds;
  final bool freePerks, fails;
  final String sellerName, product, seller;

  /// Debug: open already paying (3427:2005).
  final bool paying;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static const _methods = [
    (icon: 'ic_phone.svg', title: 'UPI', line: 'GPay'),
    (icon: 'ic_card.svg', title: 'Card', line: 'Credit or debit'),
    (icon: 'ic_bank.svg', title: 'Net banking', line: 'All banks'),
    (icon: 'ic_wallet.svg', title: 'Wallet', line: 'Paytm and more'),
  ];
  int _method = 0;
  late bool _paying = widget.paying;
  late int? _seconds = widget.seconds;
  Timer? _tick, _done;

  @override
  void initState() {
    super.initState();
    if (_seconds != null && _seconds! > 0) {
      _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _seconds = math.max(0, _seconds! - 1)));
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _done?.cancel();
    super.dispose();
  }

  void _pay() {
    if (_paying) return;
    HapticFeedback.mediumImpact();
    setState(() => _paying = true);
    // Paying ~1.6 s (scripted).
    _done = Timer(const Duration(milliseconds: 1600), () async {
      if (!mounted) return;
      if (widget.fails) {
        HapticFeedback.heavyImpact();
        Navigator.of(context).pop(PayResult.failed);
        return;
      }
      HapticFeedback.heavyImpact();
      final saved = widget.off + (widget.freePerks ? 249 + 199 : 0);
      await fadePage(context, ItsYoursScreen(saved: saved));
      if (mounted) Navigator.of(context).pop(PayResult.paid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top - 47;
    final bottom = 20 + (MediaQuery.paddingOf(context).bottom - 20).clamp(0, 100).toDouble();
    return ColoredBox(
      color: BC.white,
      child: Stack(
        children: [
          const BidWash(tone: BidTone.green),
          Positioned(
            left: 20,
            right: 20,
            top: top + 52,
            child: ChatHeader(title: 'PS5, disc edition', line: 'From ${widget.sellerName}, to Home by Tuesday', product: widget.product, seller: widget.seller),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: top + 148,
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(rupees(widget.amount), style: bPjs(34, w: FontWeight.w700)),
                    const SizedBox(width: 8),
                    Text('${rupees(widget.off)} off', style: bMan(14, w: FontWeight.w700, c: BC.saving)),
                  ],
                ),
                const SizedBox(height: 6),
                widget.freePerks ? const Perks(size: 18) : const Perks(size: 18, delivery: 'Delivery ₹249', check: 'Check ₹199'),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: top + 280,
            child: Column(
              children: [
                for (var i = 0; i < _methods.length; i++)
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 260),
                    opacity: _paying && i != _method ? 0.35 : 1,
                    child: Pressable(
                      scale: 0.98,
                      onTap: _paying ? null : () => setState(() => _method = i),
                      child: SizedBox(
                        height: 64,
                        child: Row(
                          children: [
                            VSvg(bidAsset(_methods[i].icon), size: 22),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_methods[i].title, style: bMan(16)),
                                  const SizedBox(height: 1),
                                  Text(_methods[i].line, style: bMan(13, c: BC.text2)),
                                ],
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == _method ? BidTone.green.accent : BC.white,
                                border: i == _method ? null : Border.all(color: BC.choiceLine, width: 1.5),
                              ),
                              alignment: Alignment.center,
                              child: i == _method ? VSvg(bidAsset('ic_check_white.svg'), size: 12) : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: bottom,
            child: Pressable(
              onTap: _pay,
              child: Container(
                height: 60,
                decoration: BoxDecoration(color: BC.ink, borderRadius: BorderRadius.circular(30)),
                alignment: Alignment.center,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _paying
                      ? Row(
                          key: const ValueKey('paying'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const ThinkingBars(color: BC.white, height: 16),
                            const SizedBox(width: 12),
                            Text('Paying', style: bPjs(18, w: FontWeight.w700, c: BC.white)),
                          ],
                        )
                      : Row(
                          key: const ValueKey('pay'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Pay ${rupees(widget.amount)}', style: bPjs(18, w: FontWeight.w700, c: BC.white)),
                            if (_seconds != null && _seconds! > 0) ...[
                              const SizedBox(width: 10),
                              Text(clock(_seconds!), style: bMan(14, w: FontWeight.w700, c: BC.timer)),
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "It's yours": the check scales in and draws, 48 radial ticks burst outward with a slow ripple,
/// hold ~2 s, then back to the chat.
class ItsYoursScreen extends StatefulWidget {
  const ItsYoursScreen({super.key, required this.saved, this.autoClose = true});
  final int saved;
  final bool autoClose;
  @override
  State<ItsYoursScreen> createState() => _ItsYoursScreenState();
}

class _ItsYoursScreenState extends State<ItsYoursScreen> with TickerProviderStateMixin {
  late final _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final _ripple = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  Timer? _close;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_in.status != AnimationStatus.dismissed) return;
    if (reducedMotion(context)) {
      _in.value = 1;
    } else {
      _in.forward();
      _ripple.repeat();
    }
    if (widget.autoClose) {
      _close = Timer(const Duration(milliseconds: 2800), () {
        if (mounted) Navigator.of(context).maybePop();
      });
    }
  }

  @override
  void dispose() {
    _close?.cancel();
    _in.dispose();
    _ripple.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top - 47;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB4ECD4), Color(0xFFE3F8EF), BC.white],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: top + 240,
            child: Column(
              children: [
                SizedBox(
                  width: 240,
                  height: 240,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_in, _ripple]),
                    builder: (_, _) => CustomPaint(painter: _BurstPainter(_in.value, _ripple.value)),
                  ),
                ),
                const SizedBox(height: 18),
                Text('It’s yours', style: bPjs(30, w: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('You saved ${rupees(widget.saved)}', style: bMan(15, c: BC.saving)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.ripple);
  final double t, ripple;
  static const green = Color(0xFF0F9D68);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    // 48 radial ticks bursting outward (after the check lands), rippling slowly.
    final burst = Curves.easeOutCubic.transform(((t - 0.25) / 0.75).clamp(0.0, 1.0));
    if (burst > 0) {
      for (var i = 0; i < 48; i++) {
        final a = i / 48 * math.pi * 2 - math.pi / 2;
        final wave = 0.5 + 0.5 * math.sin(a * 3 + ripple * math.pi * 2);
        final len = (6 + 12 * wave) * burst;
        final r0 = 62 + 14 * burst;
        final p = Paint()
          ..color = green.withValues(alpha: (0.35 + 0.55 * wave) * burst)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * r0, c + Offset(math.cos(a), math.sin(a)) * (r0 + len), p);
      }
    }
    // Soft halo + check circle scaling in.
    final s = Curves.easeOutBack.transform((t / 0.4).clamp(0.0, 1.0));
    canvas.drawCircle(c, 60 * s, Paint()..color = const Color(0x330F9D68)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    canvas.drawCircle(c, 48 * s, Paint()..color = green);
    // The check draws itself.
    final d = ((t - 0.2) / 0.35).clamp(0.0, 1.0);
    if (d > 0) {
      final path = Path()
        ..moveTo(c.dx - 14, c.dy + 1)
        ..lineTo(c.dx - 4, c.dy + 11)
        ..lineTo(c.dx + 15, c.dy - 9);
      final m = path.computeMetrics().first;
      canvas.drawPath(
        m.extractPath(0, m.length * d),
        Paint()
          ..color = BC.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t || old.ripple != ripple;
}

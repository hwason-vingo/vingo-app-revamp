import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../events/end_of_bid/eob_motion.dart';
import '../events/end_of_bid/gold_fx.dart';
import '../theme.dart';
import 'dark_paint.dart';
import 'bid_models.dart';

/// "Events/Bid live overlay" (2122:3178, frame "Bid flow · 13b PDP · Bid is live (overlay)"):
/// shown over the PDP the moment a bid is accepted — no navigation. The PDP frosts over, the
/// headline "Your bid of ₹836 is leading the drop" rises in and the Events/Top bidder card
/// (2564:3587) lands under it. Dismisses itself after 2.4 s (220 ms fade + 0.96 scale) or on tap.
///
/// Motion (ms from mount): frost 0 → 1 in 200 ms; headline / sub fade up 12 pt (60 / 120 ms);
/// the card springs 0.86 → 1 from 40 pt below with a 12° backwards tilt (stiffness 260, damping
/// 20, +80 ms) onto a gold glow; the octagon spins in from −20° (spring 200 / 16, +140 ms); the
/// coin flips over on Y (560 ms ease-out-back, +260 ms) and lands with a success haptic; the
/// crown drops 8 pt into place (+640 ms); eyebrow, title (0.9 → 1) and chip follow (520 / 580 /
/// 680 ms) while the amount counts up from your previous bid; the foil sheen slides across
/// (+700 ms, 900 ms). Then the card floats ±2 pt and the glints twinkle.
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

class _BidLiveOverlayState extends State<BidLiveOverlay> with TickerProviderStateMixin, EobClock<BidLiveOverlay> {
  late final AnimationController _out = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  Timer? _auto;
  bool _buzzed = false;

  static const _cardSpring = SpringDescription(mass: 1, stiffness: 260, damping: 20);

  @override
  void initState() {
    super.initState();
    startClock();
    if (widget.autoDismiss) _auto = Timer(const Duration(milliseconds: 2400), _dismiss);
  }

  @override
  void onClock(double ms) {
    if (!_buzzed && ms >= 780) {
      _buzzed = true;
      HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _auto?.cancel();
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
    final count = timeline(ms, 560, 520);
    final shown = (widget.from + (widget.amount - widget.from) * count).round();
    final out = Curves.easeIn.transform(_out.value);

    final title = VFont.titleLarge;
    final gold = title.copyWith(
      foreground: Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: VTheme.pick([Gold.g400, Gold.g700], [DarkInk.softYellow, DarkInk.accentYellow]),
        ).createShader(const Rect.fromLTWH(0, 0, 322, 58)),
    );
    final price = inr(widget.amount);

    final s = springAt(_cardSpring, ms - 80, 0, 1);
    final float = -2 * math.sin((ms - 1400) / 3200 * 2 * math.pi) * timeline(ms, 1400, 800, Ease.inOutSine);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _dismiss,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: VTheme.pick(SystemUiOverlayStyle.dark, SystemUiOverlayStyle.light),
        child: Opacity(
          opacity: 1 - out,
          child: Stack(
            children: [
              Positioned.fill(
                child: FrostBackdrop(t: timeline(ms, 0, 200, Ease.outQuad), darkVeil: const Color(0xE01A1A1D)),
              ),
              Align(
                alignment: const Alignment(0, -0.16),
                child: Transform.scale(
                  scale: 1 - 0.04 * out,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeUp(
                        t: timeline(ms, 60, 320),
                        dy: 12,
                        child: SizedBox(
                          width: 322,
                          child: Text.rich(
                            TextSpan(
                              text: 'Your bid of ',
                              children: [
                                TextSpan(text: lead ? '$price is leading the drop' : price, style: gold),
                                if (!lead) const TextSpan(text: ' is live'),
                              ],
                            ),
                            textAlign: TextAlign.center,
                            style: title,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeUp(
                        t: timeline(ms, 120, 320),
                        dy: 12,
                        child: Text(
                          lead ? 'We’ll ping you the moment someone outbids you' : 'Raise it any time to take the lead',
                          textAlign: TextAlign.center,
                          style: VFont.manrope(14, FontWeight.w500, VC.text2),
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: 360,
                        height: 372,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // gold/200 glow under the card (360 × 170, 80 % → 0).
                            Positioned(
                              left: 0,
                              top: 278,
                              width: 360,
                              height: 170,
                              child: CustomPaint(painter: _GlowPainter(timeline(ms, 150, 500))),
                            ),
                            Positioned(
                              left: 40,
                              top: 0,
                              child: Opacity(
                                opacity: (s * 1.6).clamp(0.0, 1.0),
                                child: Transform.translate(
                                  offset: Offset(0, 40 * (1 - s) + float),
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.0012)
                                      ..rotateX(0.21 * (1 - s)),
                                    child: Transform.scale(
                                      scale: 0.86 + 0.14 * s,
                                      child: TopBidderCard(
                                        ms: ms,
                                        rank: widget.rank,
                                        total: widget.total,
                                        amount: inr(shown),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.t);
  final double t;

  /// gold/200; dark: deep/yellow/800.
  static Color get _glow => VTheme.pick(Gold.g200, const Color(0xFFFFC933));

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final k = 0.6 + 0.4 * t;
    paintOvalGlow(
      canvas,
      Rect.fromCenter(center: size.center(Offset.zero), width: size.width * k, height: size.height * k),
      [_glow.withValues(alpha: 0.8 * t), _glow.withValues(alpha: 0)],
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.t != t;
}

// ── Events/Top bidder card (2564:3587) ────────────────────────────────────

/// 280 × 372 gold card: bg/tertiary → bg/primary → gold/50 → gold/200 → gold/400, gold rim,
/// inner rim, foil sheen, purple octagon, gold coin with a crown (#1) or the rank (#2+),
/// eyebrow, Display/Large title and a meta chip. [ms] drives its entrance; pass a large value
/// (e.g. 5000) for the settled state.
class TopBidderCard extends StatelessWidget {
  const TopBidderCard({super.key, required this.ms, required this.rank, required this.total, required this.amount});
  final double ms;
  final int rank, total;

  /// Formatted bid, e.g. "₹836" (counts up while the overlay plays).
  final String amount;

  static const w = 280.0, h = 372.0;
  static const _r = BorderRadius.all(Radius.circular(28));

  @override
  Widget build(BuildContext context) {
    final lead = rank == 1;
    final g900 = Gold.g900;
    final dark = VTheme.dark;
    // Dark card ink (2711:17369, revised): light ivory-to-gold card, dark ink #1F1503.
    final eyebrowInk = dark ? const Color(0xFF6B4300) : g900;
    final titleInk = g900;
    final chipInk = dark ? const Color(0xFFFFE27A) : g900;
    final flip = timeline(ms, 260, 560, Ease.out(Ease.back(1.3)));
    final angle = math.pi * (1 - flip);
    final title = timeline(ms, 580, 360, Ease.out(Ease.back(1.4)));

    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: _r,
        // Events/Drop card; dark: glow 0 22 48 #FFAE00 32 % and a 5 px #D07A00 edge below.
        boxShadow: dark
            ? const [
                BoxShadow(color: Color(0x52FFAE00), offset: Offset(0, 22), blurRadius: 48),
                BoxShadow(color: Color(0xFFD07A00), offset: Offset(0, 5)),
              ]
            : const [
                BoxShadow(color: Color(0x1A000000), offset: Offset(0, 3.47), blurRadius: 10.4),
                BoxShadow(color: Color(0x29000000), offset: Offset(0, 10.4), blurRadius: 34.67),
              ],
      ),
      child: ClipRRect(
        borderRadius: _r,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: dark
                // #FFFBEA → #FFEFB0 32 → #FFD84A 70 → #FFB81C
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFFBEA), Color(0xFFFFEFB0), Color(0xFFFFD84A), Color(0xFFFFB81C)],
                    stops: [0, 0.32, 0.7, 1],
                  )
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Gold.bg3, VC.white, Gold.g50, Gold.g200, Gold.g400],
                    stops: const [0, 0.4, 0.58, 0.8, 1],
                  ),
          ),
          child: CustomPaint(
            foregroundPainter: const _RimPainter(),
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _CardPainter(ms))),
                // Coin 104 at 88, 76 — flips over on Y.
                Positioned(
                  left: 88,
                  top: 76,
                  width: 104,
                  height: 104,
                  child: Opacity(
                    opacity: timeline(ms, 240, 120),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0015)
                        ..rotateY(angle),
                      child: Transform.scale(
                        scale: 0.7 + 0.3 * timeline(ms, 240, 400),
                        child: Stack(
                          children: [
                            const Positioned.fill(child: CustomPaint(painter: _CoinPainter())),
                            if (math.cos(angle) > 0)
                              lead
                                  ? Positioned(
                                      left: 30,
                                      top: 34,
                                      width: 44,
                                      height: 36,
                                      child: CustomPaint(
                                        painter: _CrownPainter(timeline(ms, 640, 320, Ease.out(Ease.back(1.6)))),
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        '#$rank',
                                        style: VFont.pjs(28, FontWeight.w700, g900, height: 1.2, ls: -0.56).copyWith(
                                          shadows: const [Shadow(color: Color(0xD9FFF7DB), offset: Offset(0, 1))],
                                        ),
                                      ),
                                    ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 252,
                  child: FadeUp(
                    t: timeline(ms, 520, 260),
                    dy: 6,
                    child: Text(
                      lead ? 'YOU ARE NOW THE' : 'YOUR BID IS LIVE AT',
                      textAlign: TextAlign.center,
                      style: VFont.onest(11, FontWeight.w600, eyebrowInk.withValues(alpha: 0.75), height: 1.2, ls: 1.1),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 270,
                  child: Opacity(
                    opacity: title.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 0.9 + 0.1 * title,
                      child: Text(
                        lead ? 'top bidder' : amount,
                        textAlign: TextAlign.center,
                        style: VFont.pjs(34, FontWeight.w700, titleInk, height: 1.2, ls: -0.68).copyWith(
                          shadows: const [Shadow(color: Color(0xB3FFF7DB), offset: Offset(0, 1))],
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 322,
                  child: FadeUp(
                    t: timeline(ms, 680, 300),
                    dy: 8,
                    child: Center(
                      child: Container(
                        height: 26,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          // Dark: a #1F1503 chip with #FFE27A text.
                          color: dark ? const Color(0xFF1F1503) : VC.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(13),
                          border: dark ? null : Border.all(color: Gold.g700.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              lead ? amount : '#$rank of $total',
                              style: VFont.manrope(12, FontWeight.w700, chipInk).copyWith(
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 3,
                              height: 3,
                              decoration: BoxDecoration(color: chipInk.withValues(alpha: 0.5), shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              lead ? 'leading $total bids' : 'raise to lead',
                              style: VFont.manrope(12, FontWeight.w500, chipInk.withValues(alpha: 0.85)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 1.5 outer rim (bg/tertiary → gold/rim → gold/400) and the inner rim inset 7, r22
/// (white → gold/rim → gold/700, 1).
class _RimPainter extends CustomPainter {
  const _RimPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius((Offset.zero & size).deflate(0.75), const Radius.circular(27.25));
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Dark: ivory → gold rim.
          colors: VTheme.pick([Gold.bg3, Gold.rim, Gold.g400], const [Color(0xFFFFFFFF), Color(0xFFFFF6D0), Color(0xFFFFC933)]),
          stops: const [0, 0.45, 1],
        ).createShader(Offset.zero & size),
    );
    final inner = Rect.fromLTWH(7, 7, size.width - 14, size.height - 14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(inner.deflate(0.5), const Radius.circular(21.5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Dark: soft white inner rim.
          colors: VTheme.pick([VC.white, Gold.rim, Gold.g700], const [Color(0xE6FFFFFF), Color(0x99FFFFFF), Color(0x66FFFFFF)]),
          stops: const [0, 0.5, 1],
        ).createShader(inner),
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) => false;
}

/// Foil sheen, octagon, coin halo and the two glints.
class _CardPainter extends CustomPainter {
  _CardPainter(this.ms);
  final double ms;

  static const _oc = Offset(140, 128); // octagon + coin centre
  static const _octSpring = SpringDescription(mass: 1, stiffness: 200, damping: 16);

  @override
  void paint(Canvas canvas, Size size) {
    // Foil sheen: two white bands (45 % / 35 %, 32° clockwise) slide into place.
    final sweep = -260 * (1 - timeline(ms, 700, 900, Ease.outCubic));
    for (final (x, bw, a) in const [(150.0, 46.0, 0.45), (206.0, 16.0, 0.35)]) {
      canvas
        ..save()
        ..translate(x + sweep, -80)
        ..rotate(32 * math.pi / 180)
        ..drawRect(Rect.fromLTWH(0, 0, bw, 420), Paint()..color = VC.onColour.withValues(alpha: VTheme.pick(a, a * 0.7)))
        ..restore();
    }

    // Octagon 176, r18, overlay/plum-950 → brand/purple/700, spins in from −20°.
    final o = springAt(_octSpring, ms - 140, 0, 1);
    if (o > 0) {
      final path = _roundedPolygon(8, 88, 18);
      final a = (o * 1.5).clamp(0.0, 1.0);
      canvas
        ..save()
        ..translate(_oc.dx, _oc.dy)
        ..rotate(-20 * math.pi / 180 * (1 - o))
        ..scale(0.8 + 0.2 * o)
        ..drawPath(
          path.shift(const Offset(0, 8)),
          Paint()
            ..color = VTheme.pick(Gold.plum950, const Color(0xFFE07B00)).withValues(alpha: 0.35 * a)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
        )
        ..drawPath(
          path,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              // Dark: gold octagon #FFE27A → #FFC226 → #FF9F0A (no purple).
              colors: VTheme.dark
                  ? [const Color(0xFFFFE27A), const Color(0xFFFFC226), const Color(0xFFFF9F0A)].map((c) => c.withValues(alpha: a)).toList()
                  : [Gold.plum950.withValues(alpha: a), Gold.purple700.withValues(alpha: a)],
            ).createShader(Rect.fromCircle(center: Offset.zero, radius: 88)),
        )
        ..restore();
    }

    // Coin halo: gold/200 55 % → 0, 140; swells once when the coin lands.
    final h = timeline(ms, 480, 400);
    if (h > 0) {
      final pulse = 1 + 0.12 * math.sin(timeline(ms, 760, 500, Ease.linear) * math.pi);
      canvas.drawCircle(
        _oc,
        70 * pulse,
        Paint()
          ..shader = RadialGradient(
            colors: [Gold.g200.withValues(alpha: 0.55 * h), Gold.g200.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: _oc, radius: 70 * pulse)),
      );
    }

    // Glints (gold/rim): 14 at 182, 70 and 9 at 92, 168 (90 %), twinkling.
    final gi = timeline(ms, 820, 300);
    if (gi > 0) {
      for (final (i, (c, sz, a)) in const [(Offset(189, 77), 14.0, 1.0), (Offset(96.5, 172.5), 9.0, 0.9)].indexed) {
        final tw = 0.55 + 0.45 * (0.5 + 0.5 * math.sin(ms / 1500 * 2 * math.pi + i * 2.1));
        canvas
          ..save()
          ..translate(c.dx, c.dy)
          ..scale(gi * tw)
          ..drawPath(starPath(Offset.zero, sz), Paint()..color = Gold.rim.withValues(alpha: a * gi))
          ..restore();
      }
    }
  }

  /// Regular [n]-gon (vertex at the top) of circumradius [r] with corners rounded by [cr].
  static Path _roundedPolygon(int n, double r, double cr) {
    final pts = [
      for (var i = 0; i < n; i++)
        Offset(math.cos(-math.pi / 2 + i * 2 * math.pi / n) * r, math.sin(-math.pi / 2 + i * 2 * math.pi / n) * r),
    ];
    final interior = math.pi - 2 * math.pi / n;
    final d = cr / math.tan(interior / 2);
    final p = Path();
    for (var i = 0; i < n; i++) {
      final v = pts[i], prev = pts[(i - 1 + n) % n], next = pts[(i + 1) % n];
      final a = v + (prev - v) / (prev - v).distance * d;
      final b = v + (next - v) / (next - v).distance * d;
      i == 0 ? p.moveTo(a.dx, a.dy) : p.lineTo(a.dx, a.dy);
      p.arcToPoint(b, radius: Radius.circular(cr));
    }
    return p..close();
  }

  @override
  bool shouldRepaint(_CardPainter old) => old.ms != ms;
}

/// Coin 104: disc gold/50 → gold/200 → gold/400 → gold/700 (135°) with a soft shadow, milled
/// edge (gold/700 70 %, dash 1 / 2.2) and a face gold/200 → gold/400 with a gold/rim ring.
class _CoinPainter extends CustomPainter {
  const _CoinPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas
      ..drawCircle(
        c + const Offset(0, 6),
        r,
        Paint()
          ..color = const Color(0x66000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      )
      ..drawCircle(
        c,
        r,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            // Dark: ivory coin.
            colors: VTheme.dark
                ? const [Color(0xFFFFFFFF), Color(0xFFFFFBEA), Color(0xFFFFF6D0), Color(0xFFFFE9A0)]
                : [Gold.g50, Gold.g200, Gold.g400, Gold.g700],
            stops: const [0, 0.3, 0.65, 1],
          ).createShader(Offset.zero & size),
      );
    final mill = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = VTheme.pick(Gold.g700, const Color(0xFFFFC933)).withValues(alpha: 0.7);
    const mr = 47.0;
    final arc = Rect.fromCircle(center: c, radius: mr);
    const dash = 1 / mr, gap = 2.2 / mr;
    for (var a = 0.0; a < 2 * math.pi; a += dash + gap) {
      canvas.drawArc(arc, a, dash, false, mill);
    }
    final face = Rect.fromCircle(center: c, radius: 39);
    canvas
      ..drawCircle(
        c,
        39,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: VTheme.dark ? const [Color(0xFFFFF6D0), Color(0xFFFFFFFF)] : [Gold.g200, Gold.g400],
          ).createShader(face),
      )
      ..drawCircle(
        c,
        38.4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Gold.rim,
      );
  }

  @override
  bool shouldRepaint(_CoinPainter old) => false;
}

/// Embossed crown (44 × 36): body + band gold/700 → gold/900, three gold/900 pearls, 1 pt
/// gold/rim highlight underneath. [t] drops it 8 pt into place.
class _CrownPainter extends CustomPainter {
  _CrownPainter(this.t);
  final double t;

  static final _body = Path()
    ..moveTo(3, 30)
    ..lineTo(0, 12)
    ..lineTo(12, 20)
    ..lineTo(22, 6)
    ..lineTo(32, 20)
    ..lineTo(44, 12)
    ..lineTo(41, 30)
    ..close();
  static final _band = RRect.fromRectAndRadius(const Rect.fromLTWH(3, 30, 38, 5), const Radius.circular(1.5));
  static const _pearls = [Offset(0, 14), Offset(22, 4), Offset(44, 14)];

  void _shapes(Canvas canvas, Paint body, Paint pearl) {
    canvas
      ..drawPath(_body, body)
      ..drawRRect(_band, body);
    for (final p in _pearls) {
      canvas.drawCircle(p, 3, pearl);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final a = t.clamp(0.0, 1.0);
    canvas
      ..save()
      ..translate(0, -8 * (1 - t));
    final hi = Paint()..color = Gold.rim.withValues(alpha: 0.85 * a);
    canvas
      ..save()
      ..translate(0, 1);
    _shapes(canvas, hi, hi);
    canvas.restore();
    _shapes(
      canvas,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          // Dark: gold crown #FFC933 → #E07B00.
          colors: VTheme.dark
              ? [const Color(0xFFFFC933).withValues(alpha: a), const Color(0xFFE07B00).withValues(alpha: a)]
              : [Gold.g700.withValues(alpha: a), Gold.g900.withValues(alpha: a)],
        ).createShader(const Rect.fromLTWH(0, 6, 44, 29)),
      Paint()..color = VTheme.pick(Gold.g900, const Color(0xFFE07B00)).withValues(alpha: a),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CrownPainter old) => old.t != t;
}

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';

// ─────────────────────────────────────────────────────────────────────────────────────────────
// Bids — MOCK, NOT FINAL.
// Figma file 5O9okqX3nC2RU5GPTQ0YRO, page "Bids" 3379:2372 (not the older "Bids" page 2349:206).
// The user made an exception to "only Dev handoff pages get built" for this flow. Everything is
// scripted locally: no real payments, pushes or bidding. Light only (no dark design yet), so every
// colour here is a const light value and the flow stays light in dark mode (like the PDP mock).
// ─────────────────────────────────────────────────────────────────────────────────────────────

/// Pinned light colours of the Bids page.
abstract final class BC {
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1A1A1A); // text/primary, bg/inverse
  static const text2 = Color(0xFF5E5E5E); // text/secondary
  static const text3 = Color(0xFF8C8C8C); // text/tertiary
  static const saving = Color(0xFF0A7347); // "₹10,000 off", "Highest bid"
  static const behind = Color(0xFFB4540C); // "₹1,500 behind"
  static const urgent = Color(0xFFE0381F); // brand/red/600 — "11:42 left"
  static const timer = Color(0xFFFF9A8A); // timer on black buttons
  static const myTop = Color(0xFFDCEFFF), myBottom = Color(0xFFB9DFFC); // my bubble
  static const send = Color(0x73A9D1F9); // message bar send circle
  static const choiceLine = Color(0xFFCFD4D2);
  static const shade = Color(0xFF0B2A4A);
  static const navActive = Color(0x33A9D1F9);
  static const chipIdle = Color(0x99FFFFFF);
}

/// Card / page colour of a bid state. Outbid keeps the blue page; only the card is amber.
enum BidTone {
  blue(Color(0xFFD9EEFF), Color(0xFFA6D6FB), Color(0xFF93CAF5), Color(0xFF1B8FE8), Color(0xFFA9D8FB), Color(0xFFE0F0FD)),
  amber(Color(0xFFFFE8D3), Color(0xFFFFC797), Color(0xFFF9B67E), Color(0xFFE07A24), Color(0xFFA9D8FB), Color(0xFFE0F0FD)),
  green(Color(0xFFD5F4E6), Color(0xFF9FE2C5), Color(0xFF88D6B4), Color(0xFF0F9D68), Color(0xFFB4ECD4), Color(0xFFE3F8EF)),
  rose(Color(0xFFFFE0D9), Color(0xFFFFB5A8), Color(0xFFF8A193), Color(0xFFDD4A38), Color(0xFFFFC9BF), Color(0xFFFFEBE7));

  const BidTone(this.top, this.bottom, this.rim, this.accent, this.washTop, this.washMid);
  final Color top, bottom, rim, accent, washTop, washMid;
}

/// State changes cross-fade page wash and card colour (~500 ms, brief).
const kToneFade = Duration(milliseconds: 500);

bool reducedMotion(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// "₹35,500" (Indian grouping).
String rupees(int v) {
  final s = v.abs().toString();
  String out;
  if (s.length <= 3) {
    out = s;
  } else {
    final last3 = s.substring(s.length - 3);
    var rest = s.substring(0, s.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    out = '${parts.join(',')},$last3';
  }
  return '${v < 0 ? '−' : ''}₹$out';
}

String clock(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

// Text styles (Figma styles of the Bids page).
TextStyle bPjs(double s, {FontWeight w = FontWeight.w600, Color c = BC.ink, double ls = -0.02}) =>
    VFont.pjs(s, w, c, height: 1.2, ls: s * ls);
TextStyle bMan(double s, {FontWeight w = FontWeight.w500, Color c = BC.ink}) => VFont.manrope(s, w, c);
TextStyle bOnest(double s, {FontWeight w = FontWeight.w600, Color c = BC.ink}) => VFont.onest(s, w, c);

const kBidAssets = 'assets/vingo/bids';
String bidAsset(String name) => '$kBidAssets/$name';

/// Page wash: top 460 px, tone top → mid at 30% → white at 75%.
class BidWash extends StatelessWidget {
  const BidWash({super.key, required this.tone});
  final BidTone tone;
  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    top: 0,
    height: 460,
    child: IgnorePointer(
      child: AnimatedContainer(
        duration: reducedMotion(context) ? Duration.zero : kToneFade,
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tone.washTop, tone.washMid, BC.white, BC.white],
            stops: const [0, 0.3, 0.75, 1],
          ),
        ),
      ),
    ),
  );
}

const kCardRadius = BorderRadius.only(
  topLeft: Radius.circular(28),
  topRight: Radius.circular(28),
  bottomRight: Radius.circular(8),
  bottomLeft: Radius.circular(28),
);

/// One box per card: 316 wide, right-aligned, vertical gradient, 1 px rim at 45%, inner white glow.
class BidCardShell extends StatelessWidget {
  const BidCardShell({super.key, required this.tone, required this.child, this.width = 316, this.radius = kCardRadius, this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 16)});
  final BidTone tone;
  final Widget child;
  final double width;
  final BorderRadius radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final d = reducedMotion(context) ? Duration.zero : kToneFade;
    return SizedBox(
      width: width,
      child: AnimatedContainer(
        duration: d,
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [tone.top, tone.bottom]),
          border: Border.all(color: tone.rim.withValues(alpha: 0.45)),
        ),
        child: CustomPaint(
          foregroundPainter: InnerGlowPainter(radius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Figma inner shadows: white 70% blur 20 and white 60% spread 1.5.
class InnerGlowPainter extends CustomPainter {
  const InnerGlowPainter(this.radius, {this.glow = 0.7, this.rim = 0.6});
  final BorderRadius radius;
  final double glow, rim;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = radius.toRRect(Offset.zero & size);
    canvas.save();
    canvas.clipRRect(rr);
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(40))
      ..addRRect(rr);
    canvas.drawPath(
      outside,
      Paint()
        ..color = BC.white.withValues(alpha: glow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.restore();
    canvas.drawRRect(
      rr.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = BC.white.withValues(alpha: rim),
    );
  }

  @override
  bool shouldRepaint(InnerGlowPainter old) => old.radius != radius;
}

/// "₹30,000  ₹10,000 off" — price 28 + saving (asking price minus bid).
class CardPrice extends StatelessWidget {
  const CardPrice({super.key, required this.price, required this.off, this.size = 28});
  final int price, off;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      Text(rupees(price), style: bPjs(size)),
      if (off > 0) ...[
        const SizedBox(width: 8),
        Text('${rupees(off)} off', style: bMan(14, w: FontWeight.w700, c: BC.saving)),
      ],
    ],
  );
}

/// Black 44 pill inside cards ("Send bid", "Pay now 11:42").
class CardButton extends StatelessWidget {
  const CardButton({super.key, required this.label, this.timer, this.onTap, this.width = 280, this.height = 44, this.pulse = false});
  final String label;
  final String? timer;
  final VoidCallback? onTap;
  final double width, height;
  final bool pulse;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: BC.ink, borderRadius: BorderRadius.circular(height / 2)),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: bOnest(14, c: BC.white)),
          if (timer != null) ...[
            const SizedBox(width: 10),
            _Pulse(on: pulse, child: Text(timer!, style: bMan(14, w: FontWeight.w700, c: BC.timer))),
          ],
        ],
      ),
    ),
  );
}

/// Gentle pulse under 2 minutes (no flashing): a slow 1 → 0.55 opacity breath.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.on, required this.child});
  final bool on;
  final Widget child;
  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Pulse old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.on && !reducedMotion(context)) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: Tween(begin: 1.0, end: 0.55).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)), child: widget.child);
}

/// Truck "Free delivery" · shield "Free check" (or the paid amounts after the hold ends).
class Perks extends StatelessWidget {
  const Perks({super.key, this.delivery = 'Free delivery', this.check = 'Free check', this.size = 16});
  final String delivery, check;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      VSvg(bidAsset('ic_truck.svg'), size: size),
      const SizedBox(width: 6),
      Text(delivery, style: bMan(13)),
      const SizedBox(width: 16),
      VSvg(bidAsset('ic_shield_check.svg'), size: size),
      const SizedBox(width: 6),
      Text(check, style: bMan(13)),
    ],
  );
}

/// Round photo with an optional white ring.
class Face extends StatelessWidget {
  const Face(this.asset, {super.key, required this.size, this.ring = 0, this.radius});
  final String asset;
  final double size, ring;
  final double? radius;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius ?? size / 2),
      border: ring > 0 ? Border.all(color: BC.white, width: ring) : null,
      image: DecorationImage(image: AssetImage(asset), fit: BoxFit.cover),
    ),
  );
}

/// Product tile with the seller's face at the corner (list rows 66, chat header 44).
class ProductFace extends StatelessWidget {
  const ProductFace({super.key, required this.product, required this.seller, this.size = 66});
  final String product, seller;
  final double size;
  @override
  Widget build(BuildContext context) {
    final big = size >= 60;
    final face = big ? 22.0 : 20.0;
    return SizedBox(
      width: size + (big ? 4 : 5),
      height: size + (big ? 3 : 4),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(big ? 20 : 14),
            child: SizedBox(
              width: size,
              height: size,
              // Figma crops the product at 125% (list) / 131.58% (header), shifted up-left.
              child: OverflowBox(
                maxWidth: size * (big ? 1.25 : 1.3158),
                maxHeight: size * (big ? 1.25 : 1.3158),
                alignment: Alignment(big ? 0 : 0.0, big ? -0.3 : -0.2),
                child: Image.asset(product, fit: BoxFit.cover),
              ),
            ),
          ),
          Positioned(left: big ? 48 : 29, top: big ? 47 : 28, child: Face(seller, size: face, ring: 2)),
        ],
      ),
    );
  }
}

/// Seller photo + 7 small bars with a travelling wave, looping ("Thinking", Paying button).
class ThinkingBars extends StatefulWidget {
  const ThinkingBars({super.key, this.count = 7, this.color = const Color(0xFF1B8FE8), this.height = 14, this.gap = 2});
  final int count;
  final Color color;
  final double height, gap;
  @override
  State<ThinkingBars> createState() => _ThinkingBarsState();
}

class _ThinkingBarsState extends State<ThinkingBars> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reducedMotion(context)) {
      _c.stop();
      _c.value = 0.3;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) {
      final n = widget.count;
      return SizedBox(
        width: n * 3 + (n - 1) * widget.gap,
        height: widget.height,
        child: Row(
          children: [
            for (var i = 0; i < n; i++) ...[
              if (i > 0) SizedBox(width: widget.gap),
              () {
                // A crest travels left → right.
                final crest = _c.value * (n + 2) - 1;
                final d = (i - crest).abs();
                final k = math.exp(-d * d / 2.2);
                return Container(
                  width: 3,
                  height: widget.height * (0.36 + 0.64 * k),
                  decoration: BoxDecoration(color: widget.color.withValues(alpha: 0.5 + 0.5 * k), borderRadius: BorderRadius.circular(1.5)),
                );
              }(),
            ],
          ],
        ),
      );
    },
  );
}

/// The ticks slider (280 × 32): 35 ticks 3 px wide, height 7 + 18·exp(−d²/20) around the handle.
/// Filled ticks accent, the rest white 95%. Handle: plain white 20 × 32 pill with a 3 × 14 grip.
/// At the far right the handle becomes the seller's photo (take the seller's price).
class WaveSlider extends StatefulWidget {
  const WaveSlider({
    super.key,
    required this.min,
    required this.max,
    required this.value,
    required this.tone,
    required this.onChanged,
    this.sellerPhoto,
    this.step = 500,
  });
  final int min, max, value, step;
  final BidTone tone;
  final ValueChanged<int> onChanged;
  final String? sellerPhoto;

  @override
  State<WaveSlider> createState() => _WaveSliderState();
}

class _WaveSliderState extends State<WaveSlider> with TickerProviderStateMixin {
  static const w = 280.0, h = 32.0, handleW = 20.0;
  late final _swell = SpringValue(this, 0);
  late final _pos = SpringValue(this, _frac(widget.value), spring: const SpringDescription(mass: 1, stiffness: 420, damping: 34));
  bool _dragging = false;

  double _frac(int v) => widget.max == widget.min ? 1 : (v - widget.min) / (widget.max - widget.min);

  @override
  void didUpdateWidget(WaveSlider old) {
    super.didUpdateWidget(old);
    if (!_dragging && (old.value != widget.value || old.min != widget.min || old.max != widget.max)) {
      reducedMotion(context) ? _pos.jump(_frac(widget.value)) : _pos.to(_frac(widget.value));
    }
  }

  @override
  void dispose() {
    _swell.dispose();
    _pos.dispose();
    super.dispose();
  }

  void _set(double dx) {
    final f = ((dx - handleW / 2) / (w - handleW)).clamp(0.0, 1.0);
    _pos.jump(f);
    final raw = widget.min + f * (widget.max - widget.min);
    var v = (raw / widget.step).round() * widget.step;
    if (f >= 0.995) v = widget.max;
    v = v.clamp(widget.min, widget.max);
    if (v != widget.value) {
      v == widget.max ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick();
      widget.onChanged(v);
    }
  }

  void _down(double dx) {
    _dragging = true;
    reducedMotion(context) ? _swell.jump(1) : _swell.to(1);
    _set(dx);
  }

  void _up() {
    _dragging = false;
    reducedMotion(context) ? _swell.jump(0) : _swell.to(0);
    reducedMotion(context) ? _pos.jump(_frac(widget.value)) : _pos.to(_frac(widget.value));
  }

  @override
  Widget build(BuildContext context) {
    final atSeller = widget.value >= widget.max && widget.sellerPhoto != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (d) => _down(d.localPosition.dx),
      onHorizontalDragUpdate: (d) => _set(d.localPosition.dx),
      onHorizontalDragEnd: (_) => _up(),
      onHorizontalDragCancel: _up,
      onTapDown: (d) => _down(d.localPosition.dx),
      onTapUp: (_) => _up(),
      onTapCancel: _up,
      child: SizedBox(
        width: w,
        height: h,
        child: AnimatedBuilder(
          animation: Listenable.merge([_swell.controller, _pos.controller]),
          builder: (_, _) {
            final x = _pos.value.clamp(0.0, 1.0) * (w - handleW);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(child: CustomPaint(painter: _TicksPainter(handleCenter: x + handleW / 2, accent: widget.tone.accent, amp: 18 + 7 * _swell.value.clamp(0.0, 1.2)))),
                Positioned(
                  left: x - (atSeller ? 6 : 0),
                  top: atSeller ? 0 : 0,
                  child: AnimatedSwitcher(
                    duration: reducedMotion(context) ? Duration.zero : const Duration(milliseconds: 300),
                    transitionBuilder: (c, a) => ScaleTransition(scale: Tween(begin: 0.6, end: 1.0).animate(a), child: FadeTransition(opacity: a, child: c)),
                    child: atSeller
                        ? Container(
                            key: const ValueKey('photo'),
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: BC.white, width: 2),
                              boxShadow: [BoxShadow(color: widget.tone.accent.withValues(alpha: 0.34), blurRadius: 10, offset: const Offset(0, 4))],
                              image: DecorationImage(image: AssetImage(widget.sellerPhoto!), fit: BoxFit.cover),
                            ),
                          )
                        : Container(
                            key: const ValueKey('pill'),
                            width: handleW,
                            height: h,
                            decoration: BoxDecoration(
                              color: BC.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: [
                                BoxShadow(color: widget.tone.accent.withValues(alpha: 0.34), blurRadius: 10, offset: const Offset(0, 4)),
                                const BoxShadow(color: Color(0x240B2A4A), blurRadius: 2, offset: Offset(0, 1)),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: AnimatedContainer(
                              duration: kToneFade,
                              width: 3,
                              height: 14,
                              decoration: BoxDecoration(color: widget.tone.accent, borderRadius: BorderRadius.circular(1.5)),
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TicksPainter extends CustomPainter {
  _TicksPainter({required this.handleCenter, required this.accent, required this.amp});
  final double handleCenter, amp;
  final Color accent;
  static const n = 35;

  @override
  void paint(Canvas canvas, Size size) {
    final pitch = (size.width - 3) / (n - 1);
    final fill = Paint()..color = accent;
    final rest = Paint()..color = const Color(0xF2FFFFFF);
    for (var i = 0; i < n; i++) {
      final cx = i * pitch + 1.5;
      if ((cx - handleCenter).abs() < 14) continue; // ticks under the handle are hidden
      final d = (cx - handleCenter) / pitch;
      final th = 7 + amp * math.exp(-d * d / 20);
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(cx - 1.5, (size.height - th) / 2, 3, th), const Radius.circular(1.5));
      canvas.drawRRect(r, cx < handleCenter ? fill : rest);
    }
  }

  @override
  bool shouldRepaint(_TicksPainter old) => old.handleCenter != handleCenter || old.amp != amp || old.accent != accent;
}

/// Delivery wave: the same ticks, filled up to [progress] with a crest at the front.
class DeliveryWave extends StatelessWidget {
  const DeliveryWave({super.key, required this.progress, this.accent = const Color(0xFF0F9D68)});
  final double progress;
  final Color accent;
  @override
  Widget build(BuildContext context) => SizedBox(width: 280, height: 32, child: CustomPaint(painter: _DeliveryPainter(progress, accent)));
}

class _DeliveryPainter extends CustomPainter {
  _DeliveryPainter(this.p, this.accent);
  final double p;
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    const n = 35;
    final pitch = (size.width - 3) / (n - 1);
    final front = p * (n - 1);
    for (var i = 0; i < n; i++) {
      final cx = i * pitch + 1.5;
      final d = i - front;
      final th = 7 + 11 * math.exp(-d * d / 6);
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(cx - 1.5, (size.height - th) / 2, 3, th), const Radius.circular(1.5));
      canvas.drawRRect(r, Paint()..color = i <= front ? accent : const Color(0xF2FFFFFF));
    }
  }

  @override
  bool shouldRepaint(_DeliveryPainter old) => old.p != p;
}

/// White 40 circle back button with the soft header shadow.
class BackCircle extends StatelessWidget {
  const BackCircle({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap ?? () => Navigator.of(context).maybePop(),
    child: Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(color: BC.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0x120B2A4A), blurRadius: 14, offset: Offset(0, 4))]),
      alignment: Alignment.center,
      child: VSvg(bidAsset('ic_arrow_left.svg'), size: 20),
    ),
  );
}

/// Chat header: back · product with the seller's face · name + line.
class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key, required this.title, required this.line, required this.product, required this.seller, this.onBack});
  final String title, line, product, seller;
  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      BackCircle(onTap: onBack),
      const SizedBox(width: 12),
      ProductFace(product: product, seller: seller, size: 44),
      const SizedBox(width: 7),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: bOnest(15), maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 1),
            Text(line, style: bMan(13, c: BC.text2), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    ],
  );
}

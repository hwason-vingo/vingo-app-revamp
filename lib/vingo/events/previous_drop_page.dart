import 'dart:math' as math;
import 'dart:ui' show FontFeature, lerpDouble;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../bid/bid_models.dart' show inr;
import '../theme.dart';
import '../widgets/cue.dart';
import '../widgets/primitives.dart';
import 'events_data.dart';
import 'events_ui.dart';

const _ev = 'assets/vingo/events';

/// "Home H10 · Previous drop" (Figma 1461:29689): pushed from a Previous-drops tile.
/// 420 px photo hero (top scrim, "Ended" chip), glass back / share buttons, the result
/// (sold for, winner, price chart, top bidders, seller) and a sticky "Remind me" CTA.
class PreviousDropPage extends StatefulWidget {
  const PreviousDropPage({super.key, required this.drop});
  final PreviousDrop drop;

  @override
  State<PreviousDropPage> createState() => _PreviousDropPageState();
}

class _PreviousDropPageState extends State<PreviousDropPage> with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  final _offset = ValueNotifier<double>(0);
  bool _reminded = false;
  bool _following = false;

  /// Count-up of the sold price and the price line drawing in, once the push has landed.
  late final AnimationController _reveal = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  static const _hero = 420.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _offset.value = _scroll.offset);
    Future.delayed(const Duration(milliseconds: 320), () {
      if (mounted) _reveal.forward();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _offset.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.drop;
    final pad = MediaQuery.paddingOf(context);
    final barBody = 16 + 56 + 12 + pad.bottom; // white bar under the CTA (Figma 118 with a 34 inset)
    final event = d.round.split(' · ').first;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: VC.white,
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                controller: _scroll,
                clipBehavior: Clip.none,
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Hero(drop: d, height: _hero, offset: _offset),
                    _Content(drop: d, reveal: _reveal, following: _following, onFollow: () => setState(() => _following = !_following)),
                    SizedBox(height: 12 + barBody),
                  ],
                ),
              ),
            ),
            // Glass back + share (Figma x 16 / 350, y 54 under a 62 status bar).
            Positioned(
              left: 16,
              top: pad.top - 8,
              child: _GlassButton(icon: '$_ev/ic_arrow_left_white.svg', onTap: () => Navigator.of(context).maybePop()),
            ),
            Positioned(
              right: 12,
              top: pad.top - 8,
              child: _GlassButton(icon: '$_ev/ic_share_white_18.svg', onTap: () {}),
            ),
            // Sticky CTA: 32 px white fade, then a white bar with the 56 px yellow button.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Column(
                children: [
                  const IgnorePointer(
                    child: SizedBox(
                      height: 32,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x00FFFFFF), VC.white],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    color: VC.white,
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 12 + pad.bottom),
                    child: _RemindCta(on: _reminded, event: event, onTap: () => setState(() => _reminded = !_reminded)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 420 hero: ink, photo (width-fit, cropped like Figma), 150 px top scrim (ink 55 % → 0),
/// "Ended · Fri 5 Dec" glass chip 16 px from the bottom-left. Stretches on overscroll and drifts
/// slower than the page when scrolled up.
class _Hero extends StatelessWidget {
  const _Hero({required this.drop, required this.height, required this.offset});
  final PreviousDrop drop;
  final double height;
  final ValueListenable<double> offset;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: ValueListenableBuilder<double>(
      valueListenable: offset,
      builder: (_, off, child) {
        final stretch = math.max(0.0, -off);
        final drift = math.max(0.0, off) * 0.35;
        return ClipRect(
          clipBehavior: off > 0 ? Clip.hardEdge : Clip.none,
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: height + stretch,
            maxHeight: height + stretch,
            child: ColoredBox(
              color: VC.ink,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Transform.translate(
                    offset: Offset(0, drift),
                    child: Hero(
                      tag: 'prev-drop-${drop.id}',
                      child: Image.asset(drop.image, fit: BoxFit.cover, alignment: Alignment(0, drop.heroAlign)),
                    ),
                  ),
                  child!,
                ],
              ),
            ),
          ),
        );
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 150,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x8C1A1A1A), Color(0x001A1A1A)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 16,
            child: InkGlass(
              border: 1,
              shadows: EvC.glassChip,
              padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const VSvg('$_ev/ic_check_white.svg', size: 13),
                  const SizedBox(width: 6),
                  Text(drop.ended, style: VFont.manrope(12, FontWeight.w700, VC.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.icon, required this.onTap});
  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.9,
    child: InkGlass(size: 40, border: 1, shadows: EvC.glassChip, child: VSvg(icon, size: 18)),
  );
}

class _Content extends StatelessWidget {
  const _Content({required this.drop, required this.reveal, required this.following, required this.onFollow});
  final PreviousDrop drop;
  final Animation<double> reveal;
  final bool following;
  final VoidCallback onFollow;

  static const _gap = SizedBox(height: 18);
  static const _divider = SizedBox(
    width: double.infinity,
    height: 1,
    child: ColoredBox(color: EvC.border),
  );

  @override
  Widget build(BuildContext context) {
    final text2 = VFont.manrope(12, FontWeight.w700, VC.text2);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const VSvg('$_ev/ic_sparkle_grey.svg', size: 14),
              const SizedBox(width: 6),
              Text(drop.round, style: text2),
            ],
          ),
          _gap,
          Text(drop.title, style: VFont.titleLarge),
          _gap,
          // Sold for
          Text('Sold for', style: text2),
          const SizedBox(height: 2),
          AnimatedBuilder(
            animation: reveal,
            builder: (_, _) {
              final t = Curves.easeOutCubic.transform(reveal.value);
              final v = lerpDouble(1, drop.price.toDouble(), t)!.round();
              return Text(
                inr(v),
                style: VFont.pjs(
                  34,
                  FontWeight.w700,
                  VC.ink,
                  height: 1.2,
                  ls: -0.68,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              );
            },
          ),
          const SizedBox(height: 2),
          Text('started at ₹1 · ${drop.bids} bids · ${drop.bidders} bidders', style: VFont.manrope(13, FontWeight.w500, VC.text2)),
          _gap,
          _divider,
          _gap,
          _Winner(drop: drop),
          _gap,
          // Price chart
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('How the price moved', style: VFont.bodySmallStrong),
              Text(drop.duration, style: VFont.caption),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 90,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: reveal,
              builder: (_, _) => CustomPaint(painter: _PriceChart(Curves.easeInOutCubic.transform(reveal.value))),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('₹1 · 8:00 PM', style: VFont.caption),
              Text('${inr(drop.price)} · ${drop.endTime}', style: VFont.manrope(12, FontWeight.w700, VC.ink)),
            ],
          ),
          _gap,
          _divider,
          _gap,
          Text('Top bidders', style: VFont.bodySmallStrong),
          for (var i = 0; i < drop.top3.length; i++) _BidderRow(rank: i + 1, bidder: drop.top3[i]),
          _gap,
          _divider,
          _gap,
          _Seller(following: following, onFollow: onFollow),
        ],
      ),
    );
  }
}

/// Face from the Figma avatar sprite (4 faces side by side; Figma crops it at 400 % × 133 %).
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.face, required this.size});
  final int face;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -face * size,
            top: -0.0533 * size,
            width: 4 * size,
            height: 4 / 3 * size,
            child: Image.asset(kAvatars, fit: BoxFit.fill),
          ),
        ],
      ),
    ),
  );
}

class _Winner extends StatelessWidget {
  const _Winner({required this.drop});
  final PreviousDrop drop;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Avatar(face: drop.winner.avatar, size: 48),
            Positioned(
              left: 32,
              top: 30,
              child: Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: VC.yellow500,
                  shape: BoxShape.circle,
                  border: Border.all(color: VC.white, width: 2),
                ),
                child: const VSvg('$_ev/ic_trophy.svg', size: 11),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${drop.winner.handle} won it', style: VFont.bodyMediumStrong),
            const SizedBox(height: 1),
            Text(drop.held, style: VFont.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    ],
  );
}

class _BidderRow extends StatelessWidget {
  const _BidderRow({required this.rank, required this.bidder});
  final int rank;
  final Bidder bidder;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
    child: Row(
      children: [
        Text('$rank', style: VFont.manrope(12, FontWeight.w700, VC.text3)),
        const SizedBox(width: 12),
        Avatar(face: bidder.avatar, size: 32),
        const SizedBox(width: 12),
        Expanded(
          child: Text(bidder.handle, style: VFont.bodySmallStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const SizedBox(width: 12),
        Text(inr(bidder.amount), style: VFont.manrope(13, FontWeight.w700, VC.text2)),
      ],
    ),
  );
}

class _Seller extends StatelessWidget {
  const _Seller({required this.following, required this.onFollow});
  final bool following;
  final VoidCallback onFollow;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Avatar(face: 0, size: 40),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Dropped by rahul.diecast', style: VFont.bodySmallStrong),
                const SizedBox(width: 4),
                const VSvg('$_ev/ic_verified.svg', size: 14),
              ],
            ),
            Text('4.9 ★ · 112 sold', style: VFont.caption),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Pressable(
        onTap: onFollow,
        child: AnimatedContainer(
          duration: VMotion.fast,
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: following ? VC.ink : const Color(0x00FFFFFF),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: VC.ink),
          ),
          child: Text(following ? 'Following' : 'Follow', style: VFont.manrope(12, FontWeight.w700, following ? VC.white : VC.ink)),
        ),
      ),
    ],
  );
}

/// "Remind me · next Freebie Friday": 56 px yellow pill, bell 18 + Label/Button (Onest SemiBold 16).
class _RemindCta extends StatelessWidget {
  const _RemindCta({required this.on, required this.event, required this.onTap});
  final bool on;
  final String event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    scale: 0.97,
    child: Container(
      height: 56,
      decoration: BoxDecoration(color: VC.yellow500, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Cue(kind: CueKind.wobble, active: on, child: const VSvg('$_ev/ic_bell.svg', size: 18)),
          const SizedBox(width: 10),
          AnimatedSwitcher(
            duration: VMotion.fast,
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, .25), end: Offset.zero).animate(a),
                child: c,
              ),
            ),
            child: Text(
              on ? 'Reminder set · next $event' : 'Remind me · next $event',
              key: ValueKey(on),
              style: VFont.onest(16, FontWeight.w600, VC.ink),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Price line (Figma 1461:29725): 3 px yellow polyline in a 90 px box (line box 362 × 80 at y 6),
/// 1 px border-default baseline at y 89, 12 px end dot (ink, 2 px white ring). [t] draws it in.
class _PriceChart extends CustomPainter {
  _PriceChart(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 362;
    canvas.drawRect(Rect.fromLTWH(0, 89, size.width, 1), Paint()..color = EvC.border);
    final path = Path();
    for (var i = 0; i < kPriceLine.length; i++) {
      final (x, y) = kPriceLine[i];
      i == 0 ? path.moveTo(x * sx, y + 6) : path.lineTo(x * sx, y + 6);
    }
    final metric = path.computeMetrics().first;
    final len = metric.length * t;
    if (len <= 0) return;
    canvas.drawPath(
      metric.extractPath(0, len),
      Paint()
        ..color = VC.yellow500
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final head = metric.getTangentForOffset(len)!.position;
    canvas.drawCircle(head, 5, Paint()..color = VC.ink);
    canvas.drawCircle(
      head,
      5,
      Paint()
        ..color = VC.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_PriceChart old) => old.t != t;
}

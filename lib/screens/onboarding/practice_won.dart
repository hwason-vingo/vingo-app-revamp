import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import '../../ui/format.dart';
import 'data.dart';
import 'parts.dart';

// Figma "06 Practice auction" 13:280 — 30-second ghost auction. NOTE: the Figma frame is at 20%
// opacity (file leftover); built at full opacity.
// Mini simulation (no money moves): the rival (Bidder 2) leads at ₹2,600; the user sets a max bid
// with the stepper; Vingo's auto-bid answers with one increment (₹2,700) and keeps the lead
// "only as much as it takes", never above the max; the clock runs 0:24 -> 0:00; user wins and
// the result is handed to 07 You won via `flow.practice`.
class _Row {
  const _Row(this.who, this.amount, this.at, this.you);
  final String who;
  final int amount, at;
  final bool you;
}

const _autoBidAt = 1; // seconds after arming

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  int _max = Practice.defaultMax;
  bool _running = false;
  int _elapsed = 0;
  List<_Row> _rows = [for (final h in Practice.history) _Row(h.who, h.amount, -h.age, h.you)];
  bool _done = false;
  Timer? _tick, _finish;

  @override
  void dispose() {
    _tick?.cancel();
    _finish?.cancel();
    super.dispose();
  }

  void _start() {
    setState(() {
      _elapsed = 0;
      _running = true;
    });
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed++);
      _afterTick();
    });
  }

  void _afterTick() {
    // auto-bid: answers the rival with the smallest bid that takes the lead, never above max
    if (_running && _elapsed >= _autoBidAt) {
      final top = _rows.first;
      final next = top.amount + Practice.step;
      if (!top.you && next <= _max) {
        setState(() => _rows = [const _Row('You · auto-bid', 0, _autoBidAt, true).copyAmount(next), ..._rows]);
      }
    }
    final secondsLeft = math.max(0, Practice.startSeconds - _elapsed);
    if (_running && secondsLeft == 0 && !_done) {
      _done = true;
      flow.practice = PracticeResult(_max, _rows.first.amount);
      _finish = Timer(const Duration(milliseconds: 900), () {
        if (mounted) Nav.of(context).go(S.wonCredit);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final ch = Chrome.of(context);
    final lead = _rows.first;
    const minMax = Practice.rivalBid + Practice.step; // next valid bid (₹2,700)
    final secondsLeft = math.max(0, Practice.startSeconds - _elapsed);
    final finished = _running && secondsLeft == 0;
    final youLead = lead.you;

    String age(_Row r) {
      final s = math.max(0, _elapsed - r.at);
      return s < 1 ? 'just now' : '${s}s ago';
    }

    final clock = '0:${pad2(secondsLeft)}';
    final status = finished ? 'You won' : (youLead ? 'You lead' : '${lead.who} leads');
    final statusColor = youLead ? c.textBrand : c.textLive;

    return ScreenFrame(
      child: Stack(children: [
        ...stepHeader(context, step: 4, onBack: () => nav.go(S.area), onSkip: () => nav.go(S.explore)),
        Positioned(
          left: 24,
          top: ch.y(118),
          child: const VBadge(type: BadgeType.deal, label: 'Practice round · no money moves'),
        ),
        Positioned(left: 24, right: 24, top: ch.y(158), child: const VText('Try a 30-second auction', variant: T.titleXL)),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(208),
          height: 176,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.xl),
            child: Stack(fit: StackFit.expand, children: [
              Img(Photo.headphones.asset, fit: BoxFit.cover),
              Positioned(left: 12, top: 12, child: VBadge(type: BadgeType.live, label: 'LIVE · $clock')),
            ]),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(396),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const VText(Practice.item, variant: T.bodyMediumStrong),
              VText(Practice.condition, variant: T.captionRegular, color: c.textSecondary),
            ]),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              VText(rupees(lead.amount), variant: T.priceLarge),
              VText(status, variant: T.captionStrong, color: statusColor),
            ]),
          ]),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(448),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: c.bgSecondary, borderRadius: BorderRadius.circular(Radii.lg)),
            child: Column(
              children: gapped(10, [
                for (final r in _rows.take(3))
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    VText(r.who, variant: r.you ? T.bodySmallStrong : T.bodySmall, color: r.you ? c.textBrand : c.textPrimary),
                    VText('${rupees(r.amount)} · ${age(r)}', variant: T.bodySmall, color: c.textSecondary),
                  ]),
              ]),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(578),
          child: BidStepper(
            amount: rupees(_max),
            minusDisabled: _running || _max <= minMax,
            plusDisabled: _running || _max >= Practice.maxCeiling,
            onMinus: () => setState(() => _max = math.max(minMax, _max - Practice.step)),
            onPlus: () => setState(() => _max = math.min(Practice.maxCeiling, _max + Practice.step)),
          ),
        ),
        Positioned(
          left: 24,
          top: ch.y(690),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            VIcon('sparkle', size: 20, color: c.iconBrand),
            const SizedBox(width: 10),
            SizedBox(
              width: 320,
              child: VText(
                'Vingo bids for you, only as much as it takes to stay on top, never above your max.',
                variant: T.bodySmall,
                color: c.textSecondary,
              ),
            ),
          ]),
        ),
        bottomBlock(
          context,
          bottomEdge: 824,
          child: VButton(
            label: _running ? 'Bidding for you up to ${rupees(_max)}' : 'Set max bid ${rupees(_max)}',
            fullWidth: true,
            disabled: _running,
            onPress: _start,
          ),
        ),
      ]),
    );
  }
}

extension on _Row {
  _Row copyAmount(int amount) => _Row(who, amount, at, you);
}

// Figma "07 You won" 13:348. NOTE: the Figma frame is at 30% opacity (file leftover); built at full opacity.
// Copy is the Figma sample copy; the two amounts come from the practice round (default ₹2,700 / ₹3,000).
class WonCreditScreen extends StatelessWidget {
  const WonCreditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final ch = Chrome.of(context);
    final max = flow.practice.max, paid = flow.practice.paid;
    // Figma 03 says "A bit of both" = "Start in buying", so only Sell lands in new-listing; Buy / Both -> Explore.
    void exit() => nav.go(flow.intent == UserIntent.sell ? S.newListing : S.explore);

    final confetti = [
      (60.0, 150.0, 0.0, c.bgBrand),
      (325.0, 128.0, -30.0, c.bgLive),
      (95.0, 296.0, -60.0, c.surfaceSun),
      (301.0, 322.0, 20.0, c.bgBrand),
      (43.0, 230.0, -15.0, c.surfaceMint),
      (355.0, 245.0, -45.0, c.bgLive),
      (203.0, 113.0, 35.0, c.bgInverse),
      (154.0, 351.0, -10.0, c.surfacePeach),
    ];

    return ScreenFrame(
      child: Stack(children: [
        for (final (x, y, rot, col) in confetti)
          Positioned(
            left: x,
            top: ch.y(y),
            child: IgnorePointer(
              child: Transform.rotate(
                angle: rot * math.pi / 180,
                child: Container(
                  width: 10,
                  height: 18,
                  decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(3)),
                ),
              ),
            ),
          ),
        Positioned(
          left: 111,
          top: ch.y(150),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(90),
            child: Container(
              width: 180,
              height: 180,
              color: c.surfaceSun,
              child: Stack(children: [
                Positioned(left: 20, top: 12, child: MultiplyImage(Object3d.headphones.asset, width: 140, height: 157.5)),
              ]),
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(356),
          child: Column(children: [
            VText('You won it for ${rupees(paid)}', variant: T.titleXL, align: TextAlign.center),
            const SizedBox(height: 10),
            SizedBox(
              width: 330,
              child: VText(
                "Your max was ${rupees(max)}, but Vingo only bid what it took to stay ahead. That's proxy bidding, and it works the same on every real auction.",
                variant: T.bodyMedium,
                color: c.textSecondary,
                align: TextAlign.center,
              ),
            ),
          ]),
        ),
        Positioned(
          left: 24,
          right: 24,
          top: ch.y(530),
          height: 132,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.xl),
            child: ColoredBox(
              color: c.bgInverse,
              child: Stack(children: [
                Positioned(left: 0, top: 0, width: 354, height: 132, child: CustomPaint(painter: _GlowPainter(c.bgBrand))),
                Positioned(left: 24, top: 24, child: VText('₹200', variant: T.displayLarge, color: c.textInverse)),
                Positioned(
                  left: 24,
                  top: 72,
                  child: VText('First-bid credit · added to your wallet', variant: T.bodySmallStrong, color: c.textInverse),
                ),
                Positioned(
                  left: 24,
                  top: 94,
                  child: VText('Use it on any auction in the next 14 days', variant: T.captionRegular, color: c.textTertiary),
                ),
                Positioned(left: 302, top: 24, child: VIcon('verified', size: 28, color: c.iconInverse)),
              ]),
            ),
          ),
        ),
        bottomBlock(
          context,
          bottomEdge: 810,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            VButton(label: 'Start exploring', fullWidth: true, onPress: exit),
            const SizedBox(height: 22),
            Align(child: TextLink(label: "I'm here to sell instead", onPress: () => nav.go(S.newListing))),
          ]),
        ),
      ]),
    );
  }
}

/// SVG radialGradient (userSpaceOnUse cx 320 cy 50 r 145): brand solid to 55 %, fading to 0 at the edge.
class _GlowPainter extends CustomPainter {
  _GlowPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        const Offset(320, 50),
        145,
        [color, color.withValues(alpha: 0)],
        [0.55, 1],
      );
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.color != color;
}

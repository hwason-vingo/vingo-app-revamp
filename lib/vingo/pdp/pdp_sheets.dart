import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../bid/bid_models.dart' show inr;
import '../theme.dart';
import '../widgets/primitives.dart';
import 'pdp_kit.dart';

/// The sheets the general PDP opens (Figma "Dev handoff PDP", section B "What each row opens",
/// 06–14b, 17 and 18). Each one is a [PdpSheet] body shown with [showPdpSheet].

// ── 06 All bids (3100:1100) ────────────────────────────────────────────────
class PdpBid {
  const PdpBid(this.name, this.when, this.amount, this.color, {this.you = false});
  final String name, when;
  final int amount;
  final Color color;
  final bool you;
}

const pdpMockBids = [
  PdpBid('S••••i', '2 min ago', 10735, Color(0xFFFFE27A)),
  PdpBid('N••••a', '18 min ago', 10500, Color(0xFFD9C9FB)),
  PdpBid('M••••n', '1 hour ago', 10250, Color(0xFFBFE5FF)),
  PdpBid('R••••l', '2 hours ago', 9900, Color(0xFFC9F0DC)),
  PdpBid('A••••k', '3 hours ago', 9500, Color(0xFFFFD3CD)),
  PdpBid('K••••a', 'Yesterday', 9000, Color(0xFFFFE27A)),
  PdpBid('Z••••d', 'Yesterday', 8500, Color(0xFFD9C9FB)),
  PdpBid('P••••i', 'Yesterday', 8250, Color(0xFFBFE5FF)),
  PdpBid('V••••s', 'Yesterday', 8100, Color(0xFFC9F0DC)),
  PdpBid('D••••a', '2 days ago', 8050, Color(0xFFFFD3CD)),
  PdpBid('H••••n', '2 days ago', 8000, Color(0xFFFFE27A)),
  PdpBid('T••••r', '2 days ago', 7999, Color(0xFFD9C9FB)),
];

class BidsSheet extends StatefulWidget {
  const BidsSheet({super.key, required this.bids, required this.ask, required this.nextBid, required this.onBid});
  final List<PdpBid> bids;
  final int ask, nextBid;
  final VoidCallback onBid;

  @override
  State<BidsSheet> createState() => _BidsSheetState();
}

class _BidsSheetState extends State<BidsSheet> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final b = widget.bids;
    final top = b.first.amount;
    final over = ((top - widget.ask) * 100 / widget.ask).round();
    final shown = _all ? b : b.take(8).toList();
    return PdpSheet(
      title: '${b.length} bids',
      subtitle: 'Asked ${inr(widget.ask)}, top bid is $over% over',
      headerGap: 20,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSize(
            duration: VMotion.base,
            curve: VMotion.out,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                for (var i = 0; i < shown.length; i++)
                  Container(
                    height: 56,
                    decoration: BoxDecoration(
                      border: i < shown.length - 1 ? const Border(bottom: BorderSide(color: PdpC.line2)) : null,
                    ),
                    child: Row(
                      children: [
                        SizedBox(width: 16, child: Text('${i + 1}', style: onest(13, c: PdpC.text3))),
                        const SizedBox(width: 12),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: shown[i].color, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text(shown[i].you ? 'Y' : shown[i].name[0], style: onest(13)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(shown[i].you ? 'You' : shown[i].name, style: onest(14)),
                              const SizedBox(height: 1),
                              Text(shown[i].when, style: man(12)),
                            ],
                          ),
                        ),
                        Text(
                          inr(shown[i].amount),
                          style: pjs(16, FontWeight.w700, c: i == 0 ? PdpC.ink : PdpC.text2),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (b.length > 8)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Pressable(
                onTap: () => setState(() => _all = !_all),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_all ? 'Show fewer' : 'Show all ${b.length} bids', style: onest(13)),
                    const SizedBox(width: 4),
                    AnimatedRotation(
                      turns: _all ? 0.5 : 0,
                      duration: VMotion.base,
                      child: const VSvg('$pdpA/ic_chevron_down_14.svg', size: 14, color: PdpC.ink),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      footer: PdpButton(label: 'Bid ${inr(widget.nextBid)}', onTap: widget.onBid),
    );
  }
}

// ── 07 Details (3100:1316) ─────────────────────────────────────────────────
class DetailsSheet extends StatelessWidget {
  const DetailsSheet({super.key, required this.title});
  final String title;

  static const _rows = [
    ('Storage', '128 GB'),
    ('Colour', 'Starlight'),
    ('Battery health', '91%'),
    ('Launch year', '2021'),
    ('Face ID', 'Works'),
    ('Repairs', 'None'),
    ('Network', 'Unlocked, dual SIM'),
    ('Bill', 'Available'),
    ('In the box', 'Phone, cable, case'),
  ];

  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Details',
    subtitle: title,
    headerGap: 24,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Bought new in 2022 and used as a second phone. Always in a case, never opened or repaired.', style: man(15, c: PdpC.ink)),
        const SizedBox(height: 10),
        for (var i = 0; i < _rows.length; i++)
          Container(
            height: 44,
            decoration: BoxDecoration(border: i < _rows.length - 1 ? const Border(bottom: BorderSide(color: PdpC.line2)) : null),
            child: Row(
              children: [
                SizedBox(width: 132, child: Text(_rows[i].$1, style: man(14))),
                Expanded(child: Text(_rows[i].$2, style: man(14, c: PdpC.ink, w: FontWeight.w600))),
              ],
            ),
          ),
      ],
    ),
  );
}

// ── 08 Condition (3100:1532) ───────────────────────────────────────────────
class ConditionSheet extends StatelessWidget {
  const ConditionSheet({super.key});

  static const _checks = [
    ('Screen', 'No scratches', true),
    ('Battery', '91%', true),
    ('Cameras', 'Clear, all work', true),
    ('Face ID', 'Works', true),
    ('Speakers and mic', 'Clear', true),
    ('Buttons and port', 'Work', true),
    ('Water damage', 'None', true),
    ('Network', 'Unlocked', true),
    ('Body', 'One scuff', false),
  ];

  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Condition',
    subtitle: 'Like new, 8 of 9 checks passed',
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset('$pdpA/photo_5.jpg', height: 170, fit: BoxFit.cover),
        ),
        const SizedBox(height: 14),
        Text('One light scuff', style: pjs(16, FontWeight.w600)),
        const SizedBox(height: 2),
        Text('Lower corner, 4 mm. You feel it more than you see it.', style: man(13)),
        const SizedBox(height: 8),
        for (var i = 0; i < _checks.length; i++)
          Container(
            height: 42,
            decoration: BoxDecoration(border: i < _checks.length - 1 ? const Border(bottom: BorderSide(color: PdpC.line2)) : null),
            child: Row(
              children: [
                VSvg(_checks[i].$3 ? '$pdpA/ic_check_green.svg' : '$pdpA/ic_warn.svg', size: 16),
                const SizedBox(width: 12),
                Expanded(child: Text(_checks[i].$1, style: man(14, c: PdpC.ink, w: FontWeight.w700))),
                Text(_checks[i].$2, style: man(13)),
              ],
            ),
          ),
      ],
    ),
  );
}

// ── 09 Delivery and returns (3100:1748) ────────────────────────────────────
class DeliverySheet extends StatelessWidget {
  const DeliverySheet({super.key, required this.onChange, required this.onReturns});
  final VoidCallback onChange, onReturns;

  static const _steps = [
    ('Seller accepts your bid', 'You pay only after this'),
    ('Vingo collects it', 'From the seller’s door'),
    ('Our team checks it', 'Against this listing'),
    ('It reaches you', 'By Friday'),
  ];

  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Delivery and returns',
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PdpIconRow(
          art: '$pdpArt/i3d_pin.png',
          title: 'Deliver to Home',
          line: '100 Feet Road, Indiranagar, 560038',
          trailing: Pressable(onTap: onChange, child: Text('Change', style: man(13, c: PdpC.ink, w: FontWeight.w700))),
        ),
        const SizedBox(height: 16),
        const PdpIconRow(art: '$pdpArt/i3d_truck.png', title: 'Free delivery, by Friday', line: '₹249 Vingo covers it'),
        const SizedBox(height: 16),
        Container(height: 1, color: PdpC.line2),
        const SizedBox(height: 18),
        for (var i = 0; i < _steps.length; i++)
          SizedBox(
            height: i < _steps.length - 1 ? 60 : 42,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 32,
                  child: Column(
                    children: [
                      const SizedBox(height: 3),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFBDBDBD), width: 1.5)),
                      ),
                      if (i < _steps.length - 1) Expanded(child: Container(width: 1.5, margin: const EdgeInsets.symmetric(vertical: 4), color: PdpC.line)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_steps[i].$1, style: man(14, c: PdpC.ink, w: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(_steps[i].$2, style: man(13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Container(height: 1, color: PdpC.line2),
        const SizedBox(height: 14),
        Pressable(
          onTap: onReturns,
          scale: 0.98,
          child: const PdpIconRow(
            art: '$pdpArt/i3d_ret.png',
            title: 'Return it if you don’t like it',
            line: 'Within 3 days of delivery',
            trailing: VSvg('$pdpA/ic_chevron_16.svg', size: 16),
          ),
        ),
      ],
    ),
  );
}

// ── 10 Price breakdown (3100:1964) ─────────────────────────────────────────
class PriceSheet extends StatelessWidget {
  const PriceSheet({super.key, required this.bid});
  final int bid;

  Widget _row(String l, Widget r) => SizedBox(
    height: 40,
    child: Row(children: [Expanded(child: Text(l, style: man(14))), r]),
  );

  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Price breakdown',
    subtitle: 'If you win with the next bid',
    headerGap: 24,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _row('Your bid', Text(inr(bid), style: man(14, c: PdpC.ink, w: FontWeight.w700))),
        _row('Pickup and check', Text('Free', style: man(14, c: PdpC.ink, w: FontWeight.w700))),
        _row(
          'Delivery',
          Row(
            children: [
              Text('₹249', style: man(14, c: PdpC.text3).copyWith(decoration: TextDecoration.lineThrough, decorationColor: PdpC.text3)),
              const SizedBox(width: 8),
              Text('Free', style: man(14, c: PdpC.ink, w: FontWeight.w700)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Container(height: 1, color: PdpC.line2),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: Text('Total if accepted', style: pjs(17, FontWeight.w600))),
            Text(inr(bid), style: pjs(22, FontWeight.w700, ls: -0.4)),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFF6F6F6), borderRadius: BorderRadius.circular(16)),
          child: const PdpIconRow(
            art: '$pdpArt/i3d_shield.png',
            title: 'Nothing is charged now',
            line: 'Once the seller accepts, you have 24 hours to pay.',
          ),
        ),
      ],
    ),
    footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(context)),
  );
}

// ── 11 Reviews (3100:2180) ─────────────────────────────────────────────────
class ReviewsSheet extends StatelessWidget {
  const ReviewsSheet({super.key, required this.onSeller});
  final VoidCallback onSeller;

  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Reviews',
    subtitle: 'For Mustafa Khan',
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PdpRatingSummary(),
        const SizedBox(height: 8),
        for (var i = 0; i < pdpReviews.length; i++) PdpReview(r: pdpReviews[i], last: i == pdpReviews.length - 1),
      ],
    ),
    footer: PdpButton(label: 'See seller’s profile', outline: true, onTap: onSeller),
  );
}

// ── 12 How bidding works (3100:2429) ───────────────────────────────────────
class HowBiddingSheet extends StatelessWidget {
  const HowBiddingSheet({super.key});

  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'How bidding works',
    subtitle: 'The seller picks the bid they like',
    headerGap: 22,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PdpIconRow(art: '$pdpA/i3d_gavel.png', title: 'Place your bid', line: 'Name a price you’re happy with.'),
        const SizedBox(height: 22),
        const PdpIconRow(art: '$pdpArt/i3d_handshake.png', title: 'The seller accepts', line: 'The seller reviews the bids and accepts one.'),
        const SizedBox(height: 22),
        const PdpIconRow(art: '$pdpArt/i3d_card.png', title: 'Pay to confirm your order', line: 'Your order is confirmed as soon as you pay.'),
        const SizedBox(height: 22),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3, decoration: BoxDecoration(color: VC.yellow500, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 11),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text('You’re not paying now. You only pay if the seller accepts.', style: man(14, c: PdpC.ink, w: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Container(height: 1, color: PdpC.line2),
        const SizedBox(height: 22),
        Text(
          'After that, we take over. Vingo collects it from the seller, our team verifies it, and we ship it to you.',
          style: man(13),
        ),
      ],
    ),
    footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(context)),
  );
}

// ── 13 Returns (3100:2645) ─────────────────────────────────────────────────
class ReturnsSheet extends StatelessWidget {
  const ReturnsSheet({super.key});

  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Return it if you don’t like it',
    subtitle: 'Or if it doesn’t match the description',
    headerGap: 22,
    body: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PdpIconRow(art: '$pdpA/i3d_timer.png', title: 'Tell us within 3 days', line: 'Counted from the day it reaches you'),
        SizedBox(height: 22),
        PdpIconRow(art: '$pdpArt/i3d_truck.png', title: 'Vingo collects it', line: 'Keep the box and everything in it'),
        SizedBox(height: 22),
        PdpIconRow(art: '$pdpArt/i3d_card.png', title: 'Get a full refund', line: 'Back to the way you paid'),
      ],
    ),
    footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(context)),
  );
}

// ── 14 Report listing → 14b Report sent (3100:2861 / 3100:3077) ────────────
class ReportSheet extends StatefulWidget {
  const ReportSheet({super.key, this.sent = false});
  final bool sent;

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  static const _reasons = ['It looks fake', 'Photos don’t match the item', 'The price is misleading', 'It’s a banned item', 'Something else'];
  int? _pick;
  late bool _sent = widget.sent;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: VMotion.slow,
    curve: VMotion.out,
    alignment: Alignment.bottomCenter,
    child: AnimatedSwitcher(
      duration: VMotion.base,
      child: _sent ? _sentBody(context) : _form(context),
    ),
  );

  Widget _form(BuildContext context) => PdpSheet(
    key: const ValueKey('form'),
    title: 'Report listing',
    subtitle: 'The seller won’t know it was you',
    headerGap: 14,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _reasons.length; i++)
          Pressable(
            onTap: () => setState(() => _pick = i),
            scale: 1,
            child: Container(
              height: 52,
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: PdpC.line2))),
              child: Row(
                children: [
                  Expanded(child: Text(_reasons[i], style: man(14, c: PdpC.ink, w: FontWeight.w700))),
                  AnimatedContainer(
                    duration: VMotion.fast,
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _pick == i ? PdpC.ink : PdpC.bg,
                      border: Border.all(color: _pick == i ? PdpC.ink : const Color(0xFFC4C4C4), width: 1.2),
                    ),
                    alignment: Alignment.center,
                    child: _pick == i
                        ? Container(width: 8, height: 8, decoration: const BoxDecoration(color: PdpC.bg, shape: BoxShape.circle))
                        : null,
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Container(
          height: 88,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: PdpC.field)),
          child: EditableText(
            controller: _note,
            focusNode: _focus,
            style: man(14, c: PdpC.ink),
            cursorColor: PdpC.ink,
            backgroundCursorColor: PdpC.text3,
            maxLines: null,
          ),
        ),
      ],
    ),
    footer: PdpButton(
      label: 'Send report',
      enabled: _pick != null,
      onTap: () {
        HapticFeedback.mediumImpact();
        _focus.unfocus();
        setState(() => _sent = true);
      },
    ),
  );

  final _note = _HintController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _note.dispose();
    _focus.dispose();
    super.dispose();
  }

  Widget _sentBody(BuildContext context) => PdpSheet(
    key: const ValueKey('sent'),
    headerGap: 0,
    body: Column(
      children: [
        const _Pop(child: Art3d('$pdpArt/i3d_check.png', size: 72)),
        const SizedBox(height: 16),
        Text('Thanks, we’ll check it', textAlign: TextAlign.center, style: pdpTitleL),
        const SizedBox(height: 8),
        Text('Our team looks at every report. We’ll message you when it’s done.', textAlign: TextAlign.center, style: man(14)),
      ],
    ),
    footer: PdpButton(label: 'Done', onTap: () => closePdpSheet(context)),
  );
}

/// Shows "Add a note (optional)" while empty (EditableText has no hint).
class _HintController extends TextEditingController {
  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    if (text.isEmpty) return TextSpan(text: 'Add a note (optional)', style: style?.copyWith(color: PdpC.text3));
    return super.buildTextSpan(context: context, style: style, withComposing: withComposing);
  }
}

/// Spring pop-in for the 3D check.
class _Pop extends StatelessWidget {
  const _Pop({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 620),
    curve: const ElasticOutCurve(0.7),
    builder: (_, v, c) => Transform.scale(scale: 0.4 + 0.6 * v, child: Opacity(opacity: v.clamp(0, 1), child: c)),
    child: child,
  );
}

// ── 17 Verified seller (3100:3293) ─────────────────────────────────────────
class VerifiedSheet extends StatelessWidget {
  const VerifiedSheet({super.key});

  static const _tick = VSvg('$pdpA/ic_check_green.svg', size: 16);

  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Verified seller',
    subtitle: 'Mustafa Khan passed all three checks',
    headerGap: 16,
    body: const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PdpIconRow(art: '$pdpArt/i3d_eye.png', title: 'ID checked', line: 'Government ID, matched to a selfie', trailing: _tick),
        SizedBox(height: 18),
        PdpIconRow(art: '$pdpArt/i3d_pin.png', title: 'Address confirmed', line: 'Indiranagar, Bengaluru', trailing: _tick),
        SizedBox(height: 18),
        PdpIconRow(art: '$pdpArt/i3d_card.png', title: 'Bank account confirmed', line: 'Payouts go to the same name', trailing: _tick),
      ],
    ),
    footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(context)),
  );
}

// ── 18 Place a bid (3100:3581) ─────────────────────────────────────────────
/// Custom bid: ruler (₹50 a tick, 12 pt apart), +₹100 / +₹250 / +₹500, "Jump to top bid" and
/// Continue. Resolves the chosen amount (sheet pops with it) — the caller then runs checkout.
class PlaceBidSheet extends StatefulWidget {
  const PlaceBidSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.thumb,
    required this.topBid,
    required this.minBid,
    this.initial,
  });
  final String title, subtitle, thumb;
  final int topBid, minBid;
  final int? initial;

  @override
  State<PlaceBidSheet> createState() => _PlaceBidSheetState();
}

class _PlaceBidSheetState extends State<PlaceBidSheet> with SingleTickerProviderStateMixin {
  static const _tick = 50; // ₹ per tick
  static const _px = 12.0; // pt per tick
  late final AnimationController _pos = AnimationController.unbounded(
    vsync: this,
    value: (widget.initial ?? widget.minBid).toDouble(),
  )..addListener(_onMove);
  late int _shown = widget.initial ?? widget.minBid;

  int get _min => widget.minBid;
  int get _max => widget.topBid + 5000;

  int _snap(double v) => (_min + ((v - _min) / _tick).round() * _tick).clamp(_min, _max);

  void _onMove() {
    final s = _snap(_pos.value);
    if (s != _shown) {
      HapticFeedback.selectionClick();
      setState(() => _shown = s);
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  void _springTo(int target, {double velocity = 0}) => _pos.animateWith(
    SpringSimulation(const SpringDescription(mass: 1, stiffness: 220, damping: 26), _pos.value, target.toDouble(), velocity),
  );

  @override
  Widget build(BuildContext context) {
    final above = _shown - widget.topBid;
    return PdpSheet(
      title: 'Place a bid',
      subtitle: widget.subtitle,
      headerGap: 16,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(widget.thumb, width: 44, height: 44, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: man(13, c: PdpC.ink, w: FontWeight.w700)),
                    Text('Top bid ${inr(widget.topBid)}', style: man(12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text('Your bid', textAlign: TextAlign.center, style: man(12)),
          Text(inr(_shown), textAlign: TextAlign.center, style: pjs(34, FontWeight.w700, h: 1.2, ls: -1)),
          Text('${inr(above)} above the top bid', textAlign: TextAlign.center, style: man(12)),
          const SizedBox(height: 18),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => _pos.stop(),
            onHorizontalDragUpdate: (d) {
              var next = _pos.value - d.delta.dx * _tick / _px;
              if (next < _min || next > _max) next = _pos.value - d.delta.dx * 0.3 * _tick / _px;
              _pos.value = next;
            },
            onHorizontalDragEnd: (d) {
              final v = -d.velocity.pixelsPerSecond.dx * _tick / _px;
              _springTo(_snap(_pos.value + v * 0.3), velocity: v);
            },
            child: SizedBox(
              height: 74,
              child: AnimatedBuilder(
                animation: _pos,
                builder: (_, _) => CustomPaint(
                  size: const Size(double.infinity, 74),
                  painter: _Ruler(value: _pos.value, top: widget.topBid),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (i, a) in [100, 250, 500].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Pressable(
                    onTap: () => _springTo((_shown + a).clamp(_min, _max)),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: PdpC.ink, width: 1)),
                      alignment: Alignment.center,
                      child: Text('+${inr(a)}', style: man(13, c: PdpC.ink, w: FontWeight.w700)),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Pressable(
            onTap: () => _springTo(_min),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Jump to top bid · ${inr(_min)}', style: man(13, c: PdpC.ink, w: FontWeight.w700)),
                const SizedBox(width: 4),
                const VSvg('$pdpArt/ic_arrow_right_14.svg', size: 14, color: PdpC.ink),
              ],
            ),
          ),
        ],
      ),
      footer: PdpButton(
        label: 'Continue',
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.of(context).pop(_shown);
        },
      ),
    );
  }
}

/// Ruler: a tick every ₹50, labels every ₹250 counted from the top bid, the top bid tick long and
/// dark with "Top bid" under it, and the yellow needle fixed in the middle.
class _Ruler extends CustomPainter {
  _Ruler({required this.value, required this.top});
  final double value;
  final int top;

  @override
  void paint(Canvas canvas, Size size) {
    const px = 12.0, per = 50;
    final cx = size.width / 2;
    const tickTop = 22.0, tickH = 22.0;
    final thin = Paint()
      ..color = const Color(0xFFBDBDBD)
      ..strokeWidth = 1;
    final dark = Paint()
      ..color = PdpC.ink
      ..strokeWidth = 1.5;
    // Ticks are counted from the top bid so it (and every ₹250 label) lands on a tick.
    final first = top + ((value - cx / px * per - top) / per).floor() * per;
    for (var v = first; v <= value + cx / px * per + per; v += per) {
      final x = cx + (v - value) / per * px;
      if (x < 0 || x > size.width) continue;
      final isTop = v == top;
      canvas.drawLine(Offset(x, tickTop), Offset(x, tickTop + tickH), isTop ? dark : thin);
      // Labels every ₹250 from the top bid; the one under the needle is left out (it is the big readout).
      if ((v - top) % 250 == 0 && (v - top).abs() <= 1000 && (x - cx).abs() > 30) {
        final tp = TextPainter(
          text: TextSpan(text: inr(v), style: man(11, c: isTop ? PdpC.ink : PdpC.text3, w: isTop ? FontWeight.w600 : FontWeight.w500)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, 0));
      }
      if (isTop) {
        final tp = TextPainter(text: TextSpan(text: 'Top bid', style: man(12)), textDirection: TextDirection.ltr)..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, tickTop + tickH + 10));
      }
    }
    final needle = RRect.fromRectAndRadius(Rect.fromLTWH(cx - 2, tickTop - 4, 4, tickH + 8), const Radius.circular(2));
    canvas.drawRRect(needle, Paint()..color = VC.yellow500);
  }

  @override
  bool shouldRepaint(_Ruler old) => old.value != value || old.top != top;
}

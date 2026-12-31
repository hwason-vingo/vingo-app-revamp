import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/primitives.dart';
import 'pdp_kit.dart';
import 'pdp_model.dart';
import 'pdp_pages.dart';

/// The PDP's popups (Figma "Dev handoff PDP" B–F): 32 top corners, 40 × 5 handle, 20 side
/// padding, 45 % dark behind; close with the cross, a swipe down or a tap outside.
class PdpSheets {
  PdpSheets(this.context, this.l);
  final BuildContext context;
  final PdpListing l;

  Future<T?> _open<T>(Widget w) => showPdpSheet<T>(context, w);

  // ── B · Placing a bid ──────────────────────────────────────────────────
  /// 09 / 10 / 11 Place a bid. Returns the amount (≥ asking = buy now), or null.
  Future<int?> placeBid({required int start, required int highest}) =>
      _open<int>(_PlaceBid(l: l, start: start, highest: highest, sheets: this));

  /// 12 Type an amount.
  Future<int?> typeAmount(int start, {required int highest}) => _open<int>(_TypeAmount(start: start, highest: highest, ask: l.price));

  /// 13 Deliver to (choose a saved address; "Add a new address" opens 14).
  Future<bool?> deliverTo() => _open<bool>(const _DeliverTo());

  // ── C · After you bid ──────────────────────────────────────────────────
  /// 19 / 20 Your bid. Returns 'raise' or 'withdraw'.
  Future<String?> yourBid({required int mine, required bool outbid, required int top}) =>
      _open<String>(_YourBid(mine: mine, outbid: outbid, top: top, onAll: allBids));

  /// 21 Withdraw your bid?
  Future<bool?> withdraw(int mine) => _open<bool>(
    Builder(
      builder: (c) => PdpSheet(
        title: 'Withdraw your bid?',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PdpProductLine(photo: l.thumb, title: l.title, line: 'Your bid ${pdpRs(mine)}'),
            const SizedBox(height: 16),
            Text('Farhan won’t see it any more. You can place a new bid any time before one is picked.', style: man(15, h: 1.4)),
          ],
        ),
        footer: PdpButtonPair(
          secondary: 'Withdraw',
          onSecondary: () => Navigator.of(c).pop(true),
          primary: 'Keep my bid',
          onPrimary: () => closePdpSheet(c),
        ),
      ),
    ),
  );

  /// 22 Farhan picked your bid → slide to pay.
  Future<bool?> picked(int mine) => _open<bool>(
    Builder(
      builder: (c) => PdpSheet(
        title: 'Farhan picked your bid',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AmountCard(top: 'Pay within 48 hours', amount: mine, bottom: 'Delivery is free', art: PdpArt.handshake),
            const SizedBox(height: 16),
            Text('It comes to you 2 days after you pay. If you don’t pay in time, the drone goes back on sale.', style: man(14)),
          ],
        ),
        footer: PdpSlider(label: 'Slide to pay ${pdpRs(mine)}', onDone: () async => Navigator.of(c).pop(true)),
      ),
    ),
  );

  /// 24 Farhan picked another bid.
  Future<void> anotherPicked() => _open<void>(
    Builder(
      builder: (c) => PdpSheet(
        title: 'Farhan picked another bid',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              const Art3d(PdpArt.stateBid, size: 56),
              const SizedBox(width: 22),
              Expanded(child: Text('You weren’t charged. Here are a few like it.', style: man(16))),
            ]),
            const SizedBox(height: 18),
            Row(
              children: [
                for (final it in pdpSimilar.take(3)) ...[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(aspectRatio: 1, child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset(it.$4, fit: BoxFit.cover))),
                        const SizedBox(height: 8),
                        Text(it.$1, maxLines: 1, style: man(13, c: PdpC.ink)),
                        Text(pdpRs(it.$2), style: onest(15)),
                      ],
                    ),
                  ),
                  if (it != pdpSimilar[2]) const SizedBox(width: 12),
                ],
              ],
            ),
          ],
        ),
        footer: PdpButton(label: 'See similar drones', onTap: () => closePdpSheet(c)),
      ),
    ),
  );

  // ── D · What bids, delivery and paying open ────────────────────────────
  /// 25 All bids. Returns true for "Slide to bid".
  Future<bool?> allBids() => _open<bool>(
    Builder(
      builder: (c) => PdpSheet(
        title: '6 bids',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _AmountCard(top: 'Highest bid', amount: pdpHighest, bottom: 'Rohan, 2 min ago', art: PdpArt.gavel),
            const SizedBox(height: 14),
            for (var i = 1; i < pdpBids.length; i++) _BidRow(rank: i + 1, bid: pdpBids[i]),
            const SizedBox(height: 10),
            Text('Farhan picks one bid. It doesn’t have to be the highest.', style: man(13)),
          ],
        ),
        footer: PdpSlider(label: 'Slide to bid', onDone: () async => Navigator.of(c).pop(true)),
      ),
    ),
  );

  /// 26 How bidding works.
  Future<void> howBidding() => _info(
    title: 'How bidding works',
    steps: [
      (PdpArt.gavel, 'Pick your amount', 'Below the asking price of ${pdpRs(l.price)}'),
      (PdpArt.handshake, 'Farhan picks one bid', 'You can withdraw yours until then'),
      (PdpArt.securePay, 'Pay within 48 hours', 'Only if yours is picked'),
      (PdpArt.home, 'Check it at your door', 'Not as described? Reject it'),
    ],
    note: 'One open bid each. No timer.',
  );

  /// 27 Check your pincode → 28 / 29.
  Future<void> pincode() async {
    final pin = await _open<String>(const _Pincode());
    if (pin != null) await pincodeResult(pin);
  }

  /// 28 We deliver to … / 29 We don’t deliver there yet.
  Future<void> pincodeResult(String pin) {
    final ok = pin.startsWith('56');
    Widget field(BuildContext c) => Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(52), border: Border.all(color: PdpC.line, width: 1.5)),
      child: Row(children: [
        const VSvg('$pdpV/ic_pin.svg', size: 18, color: PdpC.ink),
        const SizedBox(width: 10),
        Expanded(child: Text(pin, style: man(16, c: PdpC.ink, w: FontWeight.w500))),
        Pressable(
          onTap: () {
            closePdpSheet(c);
            unawaited(pincode());
          },
          child: Text('Change', style: onest(14, c: PdpC.blue600)),
        ),
      ]),
    );
    if (!ok) {
      return _open<void>(
        Builder(
          builder: (c) => PdpSheet(
            title: 'We don’t deliver there yet',
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field(c),
                const SizedBox(height: 20),
                Row(children: [
                  const Art3d(PdpArt.stateLocation, size: 56),
                  const SizedBox(width: 22),
                  Expanded(child: Text('Vingo delivers only in Bengaluru for now. We can tell you when we reach $pin.', style: man(15))),
                ]),
              ],
            ),
            footer: PdpButton(label: 'Tell me', onTap: () {
              closePdpSheet(c);
              showPdpToast(context, 'We’ll tell you when we reach $pin');
            }),
          ),
        ),
      );
    }
    return _open<void>(
      Builder(
        builder: (c) => PdpSheet(
          title: 'We deliver to $pin',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              field(c),
              const SizedBox(height: 18),
              Row(children: [
                const Art3d(PdpArt.truck, size: 56),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Sat, 2 Jan', style: pjs(30, FontWeight.w600, h: 1.2, ls: -0.6)),
                  Text('₹249 Free if you buy today', style: man(14)),
                ]),
              ]),
              const PdpRule(pad: 16),
              const PdpSteps(gap: 14, steps: [
                (PdpArt.package, 'We collect it from Farhan', 'Fri, 1 Jan'),
                (PdpArt.shield, 'Vingo checks it', 'Fri, 1 Jan'),
                (PdpArt.home, 'You open it at your door', 'Sat, 2 Jan'),
              ]),
            ],
          ),
          footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(c)),
        ),
      ),
    );
  }

  /// 30 Vingo checks it first.
  Future<void> vingoChecks() => _open<void>(
    Builder(
      builder: (c) => PdpSheet(
        title: 'Vingo checks it first',
        subtitle: 'On Fri, 1 Jan, before it comes to you',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final r in const [
              ('It’s the same drone', 'Model, colour and parts match the listing'),
              ('The flaws match', 'One scuff on one leg, nothing new'),
              ('It works as listed', 'Camera, motors and both batteries'),
              ('Everything is in the box', 'Controller and 2 batteries'),
            ])
              Padding(padding: const EdgeInsets.only(bottom: 16), child: PdpRow(lead: const PdpTick(), gap: 14, title: r.$1, line: r.$2)),
            Text('If something doesn’t match, we tell you and you get a full refund.', style: man(13)),
          ],
        ),
        footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(c)),
      ),
    ),
  );

  /// 31 Not as described? Reject it.
  Future<void> reject() => _info(
    title: 'Not as described? Reject it',
    steps: const [
      (PdpArt.package, 'Open it at your door', 'Take your time and look it over'),
      (PdpArt.returns, 'Hand it back if it’s not right', 'Tell the delivery person why'),
      (PdpArt.securePay, 'Get a full refund', '2–3 business days to UPI or wallet, 5–7 to card or net banking'),
    ],
    note: 'Once you accept it at your door, it can’t be returned.',
  );

  /// 34 Paying.
  Future<void> paying() => _info(
    title: 'Paying',
    steps: const [
      (PdpArt.securePay, 'UPI, card, net banking or wallet', 'No cash on delivery'),
      (PdpArt.gavel, 'Bidding is free', 'Pay within 48 hours if your bid is picked'),
      (PdpArt.returns, 'Refunds go back the same way', '2–3 business days to UPI or wallet, 5–7 to card or net banking'),
    ],
  );

  Future<void> _info({required String title, required List<(String, String, String)> steps, String? note}) => _open<void>(
    Builder(
      builder: (c) => PdpSheet(
        title: title,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PdpSteps(steps: steps, gap: 16),
            if (note != null) ...[const SizedBox(height: 16), Text(note, style: man(13))],
          ],
        ),
        footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(c)),
      ),
    ),
  );

  // ── E · What condition, seller and reviews open ────────────────────────
  /// 32 Condition.
  Future<void> condition() => _open<void>(const _Condition());

  /// 33 All details.
  Future<void> details() => _open<void>(
    Builder(
      builder: (c) {
        const rows = [
          ('Condition', 'Like new', 'Brand', 'DJI'),
          ('Model', 'Mini 3', 'Video', '4K HDR'),
          ('Flight time', '38 minutes', 'Weight', '249 g'),
          ('Range', '10 km', 'Flights so far', '31'),
          ('Bought', 'January 2026', 'Bill', 'Yes, original'),
          ('Warranty', 'Until January 2027', 'Repairs', 'None'),
          ('Faults', 'Scuff on one leg', 'In the box', 'Controller, 2 batteries'),
        ];
        Widget cell(String a, String b) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(a, style: man(13)), const SizedBox(height: 1), Text(b, style: onest(15))]),
        );
        return PdpSheet(
          title: 'Details',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final r in rows)
                Padding(padding: const EdgeInsets.only(bottom: 16), child: Row(children: [cell(r.$1, r.$2), const SizedBox(width: 16), cell(r.$3, r.$4)])),
              const PdpRule(pad: 4),
              const SizedBox(height: 12),
              Text('From Farhan', style: onest(18)),
              const SizedBox(height: 4),
              Text('Bought in January 2026 for a road trip to Coorg. It flew 31 times and never crashed. Reset and unlinked from my DJI account.', style: man(15)),
            ],
          ),
        );
      },
    ),
  );

  /// 35 Reviews.
  Future<void> reviews({required VoidCallback onProfile}) => _open<void>(
    Builder(
      builder: (c) => PdpSheet(
        title: 'Reviews',
        subtitle: 'For Farhan',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Text('4.8', style: pjs(56, FontWeight.w700, h: 1.2, ls: -1.1)),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const PdpStars(size: 18), const SizedBox(height: 6), Text('11 reviews from buyers', style: man(14))]),
            ]),
            const SizedBox(height: 14),
            const PdpReviewList(),
          ],
        ),
        footer: PdpButtonPair(
          secondary: 'Ask Farhan',
          onSecondary: () {
            closePdpSheet(c);
            unawaited(askFarhan());
          },
          primary: 'See profile',
          onPrimary: () {
            closePdpSheet(c);
            onProfile();
          },
        ),
      ),
    ),
  );

  /// 38 Farhan is verified.
  Future<void> verified() => _open<void>(
    Builder(
      builder: (c) => PdpSheet(
        title: 'Farhan is verified',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PdpRow(lead: PdpTick(), gap: 14, title: 'KYC done', line: 'A government ID was checked'),
            const SizedBox(height: 16),
            const PdpRow(lead: PdpTick(), gap: 14, title: 'Phone confirmed', line: 'The number belongs to this account'),
            const SizedBox(height: 16),
            Text('This checks the person. Vingo checks the drone separately.', style: man(13)),
          ],
        ),
        footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(c)),
      ),
    ),
  );

  /// 39 Ask Farhan → WhatsApp.
  Future<void> askFarhan() => _open<void>(
    Builder(
      builder: (c) {
        void wa([String q = '']) {
          closePdpSheet(c);
          unawaited(launchUrl(Uri.parse('https://wa.me/?text=${Uri.encodeComponent('Hi Farhan, about your ${l.title} on Vingo. $q')}'), mode: LaunchMode.externalApplication));
        }

        return PdpSheet(
          title: 'Ask Farhan',
          subtitle: 'Replies in about 1 hour',
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PdpProductLine(photo: l.thumb, title: l.title, line: '${pdpRs(l.price)}, like new'),
              const SizedBox(height: 18),
              for (final q in const ['Is it still available?', 'Any repairs or crashes?', 'How old are the batteries?'])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Pressable(
                    onTap: () => wa(q),
                    scale: 0.98,
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(color: PdpC.blue50, borderRadius: BorderRadius.circular(25)),
                      child: Row(children: [
                        Expanded(child: Text(q, style: onest(15))),
                        Transform.rotate(angle: 2.356, child: const VSvg('$pdpV/ic_back.svg', size: 14, color: PdpC.ink)),
                      ]),
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              Text('Your number stays private.', style: man(13)),
            ],
          ),
          footer: PdpButton(label: 'Open WhatsApp', icon: '$pdpV/ic_whatsapp.svg', onTap: wa),
        );
      },
    ),
  );

  /// 40 Report listing. Returns true when sent.
  Future<bool?> report() => _open<bool>(const _Report());

  /// 41 Thanks, we’ll check it.
  Future<void> reportSent() => _open<void>(
    Builder(
      builder: (c) => PdpSheet(
        title: 'Thanks, we’ll check it',
        body: Row(children: [
          const Art3d(PdpArt.check, size: 56),
          const SizedBox(width: 22),
          Expanded(child: Text('Our team looks at every report. We’ll message you when it’s done.', style: man(15))),
        ]),
        footer: PdpButton(label: 'Done', onTap: () => closePdpSheet(c)),
      ),
    ),
  );

  // ── F · Buy now ────────────────────────────────────────────────────────
  /// 45 Payment didn’t go through. Returns 'retry' or 'change'.
  Future<String?> paymentFailed() => _open<String>(
    Builder(
      builder: (c) => PdpSheet(
        title: 'Payment didn’t go through',
        body: Row(children: [
          const Art3d(PdpArt.statePayment, size: 56),
          const SizedBox(width: 22),
          Expanded(
            child: Text('You weren’t charged. If money left your account, it comes back in 2–3 business days to UPI or wallet, 5–7 to card or net banking.', style: man(15)),
          ),
        ]),
        footer: PdpButtonPair(
          secondary: 'Change method',
          onSecondary: () => Navigator.of(c).pop('change'),
          primary: 'Try again',
          onPrimary: () => Navigator.of(c).pop('retry'),
        ),
      ),
    ),
  );
}

// ── Shared blocks ────────────────────────────────────────────────────────────

/// Camera / Motors / Batteries checks (02, 32).
class PdpChecks extends StatelessWidget {
  const PdpChecks({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final r in const [('Camera', 'Clear, steady'), ('Motors', 'All four smooth'), ('Batteries', 'Both hold charge')])
        SizedBox(
          height: 46,
          child: Row(children: [
            const PdpTick(size: 26),
            const SizedBox(width: 12),
            Expanded(child: Text(r.$1, style: onest(16))),
            Text(r.$2, style: man(15, h: 21 / 15)),
          ]),
        ),
    ],
  );
}

/// 4.8 rating · 11 reviews · 12 sold.
class PdpSellerStats extends StatelessWidget {
  const PdpSellerStats({super.key});
  @override
  Widget build(BuildContext context) {
    Widget s(String v, String l) => Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(v, style: pjs(28, FontWeight.w700, h: 34 / 28, ls: -0.56)), Text(l, style: man(13))]),
    );
    return Row(children: [s('4.8', 'rating'), s('11', 'reviews'), s('12', 'sold')]);
  }
}

/// "Ask Farhan" pill + reply note.
class PdpAskRow extends StatelessWidget {
  const PdpAskRow({super.key, required this.onAsk});
  final VoidCallback onAsk;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Pressable(
        onTap: onAsk,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(color: PdpC.blue50, borderRadius: BorderRadius.circular(46)),
          child: Row(children: [const VSvg('$pdpV/ic_whatsapp.svg', size: 20, color: PdpC.ink), const SizedBox(width: 8), Text('Ask Farhan', style: onest(15))]),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text('Replies in about 1 hour.\nYour number stays private.', style: man(13))),
    ],
  );
}

/// Dev and Meera, then "Show 9 more" (35, 37).
class PdpReviewList extends StatefulWidget {
  const PdpReviewList({super.key});
  @override
  State<PdpReviewList> createState() => _PdpReviewListState();
}

class _PdpReviewListState extends State<PdpReviewList> {
  bool _more = false;
  static const _extra = [
    ('Kabir', 'Bought a tripod', 'Quick to reply and packed it well.', '$pdpV/dev.jpg'),
    ('Tara', 'Bought a lens', 'Exactly as in the photos.', '$pdpV/meera.jpg'),
  ];
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final r in [...pdpReviews, if (_more) ..._extra])
        Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                ClipOval(child: Image.asset(r.$4, width: 40, height: 40, fit: BoxFit.cover)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(r.$1, style: onest(15)), Text(r.$2, style: man(13))])),
                const PdpStars(size: 12),
              ]),
              const SizedBox(height: 8),
              Text(r.$3, style: man(16, c: PdpC.ink)),
            ],
          ),
        ),
      if (!_more) Pressable(onTap: () => setState(() => _more = true), child: Text('Show 9 more', style: onest(15))),
    ],
  );
}

/// Blue wash card with a big amount and 3D art (19, 20, 22, 25).
class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.top, required this.amount, required this.bottom, required this.art});
  final String top, bottom, art;
  final int amount;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(21, 18, 21, 18),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: PdpC.cardLine),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [PdpC.tint, PdpC.blue50]),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(top, style: man(14, c: PdpC.ink)),
              Text(pdpRs(amount), style: pdpAmount(42)),
              Text(bottom, style: man(14, c: PdpC.ink)),
            ],
          ),
        ),
        Art3d(art, size: 64),
      ],
    ),
  );
}

class _BidRow extends StatelessWidget {
  const _BidRow({required this.rank, required this.bid});
  final int rank;
  final PdpBid bid;
  @override
  Widget build(BuildContext context) {
    final row = Row(
      children: [
        SizedBox(width: 24, child: Text('$rank', style: man(12))),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [bid.a, bid.b])),
          alignment: Alignment.center,
          child: Text(bid.initial, style: onest(bid.you ? 11 : 16)),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(bid.you ? 'You' : bid.name, style: onest(16)), Text(bid.ago, style: man(13))])),
        Text(pdpRs(bid.amount), style: pjs(18, FontWeight.w600, h: 1.2)),
      ],
    );
    return Container(
      height: 58,
      margin: EdgeInsets.symmetric(horizontal: bid.you ? 0 : 0),
      padding: EdgeInsets.symmetric(horizontal: bid.you ? 14 : 0),
      decoration: bid.you
          ? BoxDecoration(color: const Color(0xFFF2F9FF), borderRadius: BorderRadius.circular(18), border: Border.all(color: PdpC.tint))
          : null,
      child: row,
    );
  }
}

class _YourBid extends StatelessWidget {
  const _YourBid({required this.mine, required this.outbid, required this.top, required this.onAll});
  final int mine, top;
  final bool outbid;
  final Future<bool?> Function() onAll;
  @override
  Widget build(BuildContext context) {
    final rows = outbid
        ? [PdpBid('You', mine, '12 min ago', const Color(0xFF83CAFE), const Color(0xFF31A7FE), you: true), pdpBids[1], pdpBids[2]]
        : [pdpBids[0], pdpBids[1], pdpBids[2]];
    return PdpSheet(
      title: 'Your bid',
      subtitle: outbid ? '${pdpRs(top - mine)} behind' : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          outbid
              ? _AmountCard(top: 'Highest bid', amount: top, bottom: 'Rohan, 4 min ago', art: PdpArt.stateAlert)
              : _AmountCard(top: 'The highest of 7', amount: mine, bottom: 'Placed just now', art: PdpArt.gavel),
          const SizedBox(height: 10),
          for (var i = 0; i < rows.length; i++) _BidRow(rank: i + 2, bid: rows[i]),
          if (!outbid) ...[
            const SizedBox(height: 8),
            Pressable(
              onTap: () {
                closePdpSheet(context);
                unawaited(onAll());
              },
              child: Text('See all 7 bids', style: onest(14, c: PdpC.blue600)),
            ),
          ],
        ],
      ),
      footer: PdpButtonPair(
        secondary: 'Withdraw',
        onSecondary: () => Navigator.of(context).pop('withdraw'),
        primary: 'Raise your bid',
        onPrimary: () => Navigator.of(context).pop('raise'),
      ),
    );
  }
}

// ── 09–11 Place a bid ────────────────────────────────────────────────────────

class _PlaceBid extends StatefulWidget {
  const _PlaceBid({required this.l, required this.start, required this.highest, required this.sheets});
  final PdpListing l;
  final int start, highest;
  final PdpSheets sheets;
  @override
  State<_PlaceBid> createState() => _PlaceBidState();
}

class _PlaceBidState extends State<_PlaceBid> with SingleTickerProviderStateMixin {
  static const _step = 100; // ₹ per line
  static const _px = 12.0; // px per line
  late final AnimationController _pos = AnimationController.unbounded(vsync: this, value: widget.start.toDouble())..addListener(_tick);
  late int _last = widget.start;

  int get _ask => widget.l.price;
  int get _min => (widget.highest - 5000).clamp(100, _ask);
  int get _amount => ((_pos.value / _step).round() * _step).clamp(_min, _ask);

  void _tick() {
    final a = _amount;
    if (a != _last) {
      _last = a;
      HapticFeedback.selectionClick();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  void _to(int v) {
    final t = v.clamp(_min, _ask).toDouble();
    _pos.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 260, damping: 28), _pos.value, t, 0));
  }

  @override
  Widget build(BuildContext context) {
    final a = _amount, h = widget.highest;
    final atAsk = a >= _ask;
    final higher = pdpBids.where((b) => b.amount > a).length;
    final caption = atAsk
        ? 'That’s the asking price'
        : a > h
        ? '${pdpRs(a - h)} above the highest bid'
        : a == h
        ? 'Same as the highest bid'
        : '$higher ${higher == 1 ? 'bid is' : 'bids are'} higher than yours';
    return PdpSheet(
      title: 'Place a bid',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PdpProductLine(photo: widget.l.thumb, title: widget.l.title, line: 'Like new, asking ${pdpRs(_ask)}'),
          const SizedBox(height: 20),
          Center(child: Text('Your bid', style: man(14))),
          Pressable(
            scale: 0.98,
            onTap: () async {
              final v = await widget.sheets.typeAmount(a, highest: h);
              if (v != null && mounted) _to(v);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(pdpRs(a), style: pdpAmount()),
                const SizedBox(width: 8),
                const _Pencil(),
              ],
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(caption, key: ValueKey(caption), textAlign: TextAlign.center, style: onest(14, c: PdpC.blue600)),
          ),
          const SizedBox(height: 16),
          // Ruler: ₹100 per line, stops at the asking price.
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => _pos.stop(),
            onHorizontalDragUpdate: (d) => _pos.value = (_pos.value - d.delta.dx / _px * _step).clamp(_min.toDouble(), _ask.toDouble()),
            onHorizontalDragEnd: (d) {
              final v = -d.velocity.pixelsPerSecond.dx / _px * _step;
              final sim = FrictionSimulation(0.12, _pos.value, v);
              final end = (sim.finalX / _step).round() * _step;
              _to(end.clamp(_min, _ask));
            },
            child: SizedBox(
              height: 98,
              child: AnimatedBuilder(
                animation: _pos,
                builder: (_, _) => CustomPaint(painter: _Ruler(value: _pos.value, highest: h, ask: _ask, min: _min, px: _px, step: _step)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final inc in const [100, 500, 1000]) ...[
                Expanded(
                  child: Pressable(
                    onTap: () => _to(a + inc),
                    scale: 0.95,
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(color: PdpC.blue50, borderRadius: BorderRadius.circular(22)),
                      alignment: Alignment.center,
                      child: Text('+${pdpRs(inc)}', style: onest(15)),
                    ),
                  ),
                ),
                if (inc != 1000) const SizedBox(width: 10),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: a < h
                ? Pressable(
                    onTap: () => _to(h + 500),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('Jump to ${pdpRs((h + 500).clamp(0, _ask))}', style: onest(14)),
                      const SizedBox(width: 6),
                      Transform.flip(flipX: true, child: const VSvg('$pdpV/ic_back.svg', size: 14, color: PdpC.ink)),
                    ]),
                  )
                : Text(atAsk ? 'Buy it now and it’s yours, no waiting' : 'You pay only if Farhan picks your bid', style: man(14)),
          ),
        ],
      ),
      footer: PdpButton(label: atAsk ? 'Buy now ${pdpRs(_ask)}' : 'Continue', onTap: () => Navigator.of(context).pop(a)),
    );
  }
}

class _Pencil extends StatelessWidget {
  const _Pencil();
  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 20,
    height: 20,
    child: CustomPaint(painter: _PencilPainter()),
  );
}

class _PencilPainter extends CustomPainter {
  const _PencilPainter();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = PdpC.text2
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(4, 16)
      ..lineTo(4.6, 12.6)
      ..lineTo(13, 4.2)
      ..lineTo(15.8, 7)
      ..lineTo(7.4, 15.4)
      ..close()
      ..moveTo(11.4, 5.8)
      ..lineTo(14.2, 8.6);
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_PencilPainter old) => false;
}

class _Ruler extends CustomPainter {
  _Ruler({required this.value, required this.highest, required this.ask, required this.min, required this.px, required this.step});
  final double value, px;
  final int highest, ask, min, step;

  @override
  void paint(Canvas c, Size s) {
    final cx = s.width / 2;
    const tickTop = 30.0, tickBottom = 62.0;
    final first = ((value - cx / px * step) / step).floor() * step;
    final last = ((value + cx / px * step) / step).ceil() * step;
    for (var v = first; v <= last; v += step) {
      if (v < min || v > ask) continue;
      final x = cx + (v - value) / step * px;
      final fade = (1 - ((x - cx).abs() / cx)).clamp(0.0, 1.0);
      final major = v % 500 == 0;
      final isAsk = v == ask;
      final paint = Paint()
        ..color = (isAsk ? PdpC.blue : PdpC.ink).withValues(alpha: isAsk ? 1 : (major ? 0.55 : 0.22) * (0.35 + 0.65 * fade))
        ..strokeWidth = isAsk ? 2 : 1.2
        ..strokeCap = StrokeCap.round;
      final h = isAsk ? 32.0 : (major ? 22.0 : 14.0);
      c.drawLine(Offset(x, tickBottom - h), Offset(x, tickBottom), paint);
      if (major && (x - cx).abs() > 26) {
        _text(c, pdpRs(v), Offset(x, 8), man(11, c: PdpC.text2.withValues(alpha: 0.4 + 0.6 * fade)));
      }
      if (v == highest) _text(c, 'Highest', Offset(x, tickBottom + 12), onest(12, c: PdpC.ink));
      if (isAsk) _text(c, 'Asking', Offset(x, tickBottom + 12), onest(12, c: PdpC.ink));
    }
    // Needle
    final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, (tickTop + tickBottom) / 2 - 2), width: 4, height: 44), const Radius.circular(2));
    c.drawRRect(r, Paint()..color = PdpC.blue);
  }

  void _text(Canvas c, String t, Offset center, TextStyle st) {
    final tp = TextPainter(text: TextSpan(text: t, style: st), textDirection: TextDirection.ltr)..layout();
    tp.paint(c, Offset(center.dx - tp.width / 2, center.dy));
  }

  @override
  bool shouldRepaint(_Ruler o) => o.value != value || o.highest != highest;
}

// ── 12 / 27 keypads ──────────────────────────────────────────────────────────

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});
  final ValueChanged<String> onKey;
  @override
  Widget build(BuildContext context) {
    Widget key(String k) => Expanded(
      child: k.isEmpty
          ? const SizedBox(height: 46)
          : Pressable(
              onTap: () {
                HapticFeedback.selectionClick();
                onKey(k);
              },
              scale: 0.94,
              child: Container(
                height: 46,
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: k == '<' ? const Color(0x00000000) : PdpC.bg, borderRadius: BorderRadius.circular(10)),
                alignment: Alignment.center,
                child: k == '<' ? const _BackspaceGlyph() : Text(k, style: pjs(24, FontWeight.w500, h: 1.2)),
              ),
            ),
    );
    return Container(
      color: PdpC.blue50,
      padding: EdgeInsets.fromLTRB(4, 6, 4, 10 + MediaQuery.paddingOf(context).bottom * 0.6),
      child: Column(
        children: [
          for (final row in const [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['', '0', '<']]) Row(children: [for (final k in row) key(k)]),
        ],
      ),
    );
  }
}

class _BackspaceGlyph extends StatelessWidget {
  const _BackspaceGlyph();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 22,
    height: 16,
    child: DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: PdpC.ink, width: 1.5), borderRadius: BorderRadius.circular(3)),
      child: const Center(child: Text('×', style: TextStyle(fontSize: 12, height: 1, color: PdpC.ink))),
    ),
  );
}

class _TypeAmount extends StatefulWidget {
  const _TypeAmount({required this.start, required this.highest, required this.ask});
  final int start, highest, ask;
  @override
  State<_TypeAmount> createState() => _TypeAmountState();
}

class _TypeAmountState extends State<_TypeAmount> {
  late String _v = '${widget.start}';
  int get _n => int.tryParse(_v) ?? 0;
  @override
  Widget build(BuildContext context) {
    final n = _n, h = widget.highest;
    final cap = n >= widget.ask
        ? 'That’s the asking price'
        : n > h
        ? '${pdpRs(n - h)} above the highest bid'
        : 'Below the highest bid of ${pdpRs(h)}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PdpSheet(
          title: 'Your bid',
          bottom: 16,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(_v.isEmpty ? '₹' : pdpRs(n), style: pdpAmount()),
                const SizedBox(width: 2),
                const _Caret(),
              ]),
              Text(cap, style: onest(14, c: PdpC.blue600)),
            ],
          ),
          footer: PdpButton(label: 'Done', enabled: n > 0, onTap: () => Navigator.of(context).pop(n.clamp(100, widget.ask))),
        ),
        _Keypad(
          onKey: (k) => setState(() {
            if (k == '<') {
              if (_v.isNotEmpty) _v = _v.substring(0, _v.length - 1);
            } else if (_v.length < 6) {
              _v = _v == '0' ? k : _v + k;
            }
          }),
        ),
      ],
    );
  }
}

class _Caret extends StatefulWidget {
  const _Caret();
  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 530))..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _c.drive(CurveTween(curve: const Interval(0.4, 0.6))),
    child: const SizedBox(width: 2, height: 46, child: ColoredBox(color: PdpC.blue)),
  );
}

class _Pincode extends StatefulWidget {
  const _Pincode();
  @override
  State<_Pincode> createState() => _PincodeState();
}

class _PincodeState extends State<_Pincode> {
  String _v = '';

  Future<void> _submit(String pin) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (!mounted) return;
    Navigator.of(context).pop(pin);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PdpSheet(
        title: 'Check your pincode',
        subtitle: 'Bengaluru only, for now',
        bottom: 16,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(52), border: Border.all(color: PdpC.blue, width: 1.5)),
              child: Row(children: [
                const VSvg('$pdpV/ic_pin.svg', size: 18, color: PdpC.ink),
                const SizedBox(width: 10),
                Text(_v.isEmpty ? '' : _v, style: man(16, c: PdpC.ink)),
                const SizedBox(width: 2),
                const SizedBox(height: 22, child: _Caret()),
                const Spacer(),
                Pressable(
                  onTap: _v.length == 6 ? () => Navigator.of(context).pop(_v) : null,
                  child: Text('Check', style: onest(14, c: _v.length == 6 ? PdpC.blue600 : PdpC.blue200)),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            Pressable(
              onTap: () => Navigator.of(context).pop('560102'),
              child: Row(children: [
                const VSvg('$pdpV/ic_pin.svg', size: 16, color: PdpC.ink),
                const SizedBox(width: 10),
                Text('Use my current location', style: onest(14)),
              ]),
            ),
          ],
        ),
      ),
      _Keypad(
        onKey: (k) => setState(() {
          if (k == '<') {
            if (_v.isNotEmpty) _v = _v.substring(0, _v.length - 1);
          } else if (_v.length < 6) {
            _v += k;
            if (_v.length == 6) {
              unawaited(_submit(_v));
            }
          }
        }),
      ),
    ],
  );
}

// ── 13 Deliver to ────────────────────────────────────────────────────────────

class _DeliverTo extends StatefulWidget {
  const _DeliverTo();
  @override
  State<_DeliverTo> createState() => _DeliverToState();
}

class _DeliverToState extends State<_DeliverTo> {
  int _sel = 0;
  @override
  Widget build(BuildContext context) {
    Widget radio(bool on) => AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: on ? PdpC.blue : PdpC.text3, width: on ? 6 : 1.5)),
    );
    Widget addr(int i, String art, String t, String l) => Pressable(
      onTap: () => setState(() => _sel = i),
      scale: 0.98,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Art3d(art, size: 40),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: onest(16)), const SizedBox(height: 2), Text(l, style: man(14))])),
          const SizedBox(width: 12),
          radio(_sel == i),
        ]),
      ),
    );
    return PdpSheet(
      title: 'Deliver to',
      subtitle: 'Bengaluru only, for now',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          addr(0, PdpArt.home, 'Home', '12, 4th Cross, HSR Layout, 560102'),
          addr(1, PdpArt.package, 'Work', '3rd floor, 80 Feet Road, Koramangala, 560034'),
          const PdpRule(pad: 10),
          Pressable(
            onTap: () async {
              final ok = await pushPage<bool>(context, const AddAddressPage());
              if (ok == true && context.mounted) Navigator.of(context).pop(true);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [const VSvg('$pdpV/ic_plus.svg', size: 20, color: PdpC.ink), const SizedBox(width: 12), Text('Add a new address', style: onest(16))]),
            ),
          ),
        ],
      ),
      footer: PdpButton(label: 'Deliver here', onTap: () => Navigator.of(context).pop(true)),
    );
  }
}

// ── 32 Condition ─────────────────────────────────────────────────────────────

class _Condition extends StatelessWidget {
  const _Condition();
  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Like new',
    subtitle: 'Used a few times and kept with care',
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SizedBox(
            height: 206,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset('$pdpV/scuff.jpg', fit: BoxFit.cover, alignment: const Alignment(0, -0.1)),
              Center(
                child: Container(
                  width: 74,
                  height: 74,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: PdpC.bg, width: 2)),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Text('One scuff on one leg', style: onest(16)),
        Text('The only flaw Farhan reported, photo 4', style: man(14)),
        const SizedBox(height: 4),
        const PdpChecks(),
        const PdpRule(pad: 12),
        Text('Vingo’s scale', style: man(14)),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final g in const ['New', 'Like new', 'Good', 'Fair']) ...[
              Expanded(
                child: Container(
                  height: 40,
                  decoration: BoxDecoration(color: g == 'Like new' ? PdpC.blue : PdpC.blue50, borderRadius: BorderRadius.circular(20)),
                  alignment: Alignment.center,
                  child: Text(g, style: onest(14, c: g == 'Like new' ? PdpC.bg : PdpC.ink)),
                ),
              ),
              if (g != 'Fair') const SizedBox(width: 8),
            ],
          ],
        ),
      ],
    ),
    footer: PdpButton(label: 'Got it', onTap: () => closePdpSheet(context)),
  );
}

// ── 40 Report listing ────────────────────────────────────────────────────────

class _Report extends StatefulWidget {
  const _Report();
  @override
  State<_Report> createState() => _ReportState();
}

class _ReportState extends State<_Report> {
  int _sel = -1;
  static const _reasons = ['It looks fake', 'The photos don’t match', 'The price is misleading', 'It’s a banned item', 'Something else'];
  @override
  Widget build(BuildContext context) => PdpSheet(
    title: 'Report listing',
    subtitle: 'Farhan won’t know it was you',
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _reasons.length; i++)
          Pressable(
            onTap: () => setState(() => _sel = i),
            scale: 0.99,
            child: SizedBox(
              height: 52,
              child: Row(children: [
                Expanded(child: Text(_reasons[i], style: onest(16))),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _sel == i ? PdpC.blue : PdpC.text3, width: _sel == i ? 6 : 1.5)),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 8),
        Container(
          height: 84,
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: PdpC.line, width: 1.5)),
          child: EditableText(
            controller: _note,
            focusNode: _focus,
            maxLines: 3,
            style: man(15, c: PdpC.ink),
            cursorColor: PdpC.blue,
            backgroundCursorColor: PdpC.text3,
          ),
        ),
      ],
    ),
    footer: PdpButton(label: 'Send report', enabled: _sel >= 0, onTap: () => Navigator.of(context).pop(true)),
  );

  final _note = _HintController('Tell us more, if you like');
  final _focus = FocusNode();

  @override
  void dispose() {
    _note.dispose();
    _focus.dispose();
    super.dispose();
  }
}

class _HintController extends TextEditingController {
  _HintController(this.hint);
  final String hint;
  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) =>
      text.isEmpty ? TextSpan(text: hint, style: style?.copyWith(color: PdpC.text3)) : super.buildTextSpan(context: context, style: style, withComposing: withComposing);
}

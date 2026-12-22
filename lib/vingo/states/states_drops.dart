/// 04 · Drops, bids & checkout (light 2685:9090…, dark 2738:47804…): money and time are involved,
/// so every message says exactly what happened to the bid or the payment. Never let someone bid or
/// pay twice by accident: the bid bar locks while a bid is unknown, and Checking payment cannot be
/// dismissed for 60 s. CTAs here are yellow.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../bid/bid_bar.dart' show BidBottomBar;
import '../bid/checkout/checkout_flow.dart' show CheckoutSession;
import '../bid/checkout/co_address_details.dart';
import '../bid/checkout/co_review_bid.dart';
import '../bid/pdp_screen.dart';
import '../events/end_of_bid/similar_listings_page.dart';
import '../shell/bottom_nav.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'states_frames.dart';
import 'states_global.dart' show stFakeRequest;
import 'states_tokens.dart';
import 'states_widgets.dart';

/// Live drop · Couldn’t load (2685:9203): the PDP request failed with nothing to show yet.
class StLiveDropFailedPage extends StatelessWidget {
  const StLiveDropFailedPage({super.key});

  @override
  Widget build(BuildContext context) => StMessageFrame(
    wash: StWash.yellow,
    back: true,
    message: const StMessage(art: StAsset.server, title: 'This drop didn’t load', body: 'Try again, drops move fast.'),
    actions: StPageActions(
      cta: const StCta(label: 'Try again', tone: StTone.yellow, onTap: stFakeRequest),
      link: 'Back to drops',
      onLink: () => Navigator.of(context).maybePop(),
    ),
  );
}

/// Listing · No longer available (2685:9238): sold, taken down, or an old link (404 / 410).
class StListingGonePage extends StatelessWidget {
  const StListingGonePage({super.key});

  @override
  Widget build(BuildContext context) => StMessageFrame(
    wash: StWash.yellow,
    back: true,
    message: const StMessage(art: StAsset.gone, title: 'This one’s gone', body: 'It’s been sold or taken down.'),
    actions: StPageActions(
      cta: StCta(
        label: 'See similar items',
        tone: StTone.yellow,
        onPressed: () => pushPage(context, const SimilarListingsPage()),
      ),
      link: 'Back to home',
      onLink: () => Navigator.of(context).popUntil((r) => r.isFirst),
    ),
  );
}

/// Address · Map didn’t load (2685:9993): map tiles or location failed. Typing the address always
/// works.
class StMapFailedPage extends StatelessWidget {
  const StMapFailedPage({super.key});

  @override
  Widget build(BuildContext context) => StMessageFrame(
    wash: StWash.yellow,
    back: true,
    message: const StMessage(
      art: StAsset.location,
      title: 'The map didn’t load',
      body: 'Try again, or type your address instead.',
    ),
    actions: StPageActions(
      cta: const StCta(label: 'Try again', tone: StTone.yellow, onTap: stFakeRequest),
      link: 'Type my address',
      onLink: () => pushPage(context, AddressDetailsPage(session: CheckoutSession.demo())),
    ),
  );
}

/// Bids · Couldn’t load (2685:10613): the Bids tab request failed. The copy makes clear the bids
/// themselves are safe. (The Bids screen has no Dev handoff page yet; its title is a stand-in.)
class StBidsFailedPage extends StatelessWidget {
  const StBidsFailedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dy = stDy62(context);
    return StMessageFrame(
      wash: StWash.yellow,
      messageTop: 308,
      nav: NavTab.bids,
      message: const StMessage(
        size: StMessageSize.section,
        art: StAsset.bid,
        title: 'Your bids didn’t load',
        body: 'Your bids are saved. Try again to see them.',
        button: 'Try again',
        onButton: stFakeRequest,
      ),
      extra: [
        Positioned(
          left: 16,
          top: 66 + dy,
          child: Semantics(
            header: true,
            child: Text('Your bids', style: VFont.pjs(40, FontWeight.w800, VC.ink, height: 1.25, ls: -0.8)),
          ),
        ),
      ],
    );
  }
}

/// Live drop · Connection lost (2685:9273) and Checking your bid (2685:9517): the live PDP with
/// the bid bar locked. Connection lost: the price socket dropped for more than 3 s; the timer keeps
/// counting from the server end time and bidding unlocks once the price is fresh. Checking: a bid
/// was sent with no reply after 3 s — it is never resent; the bar unlocks as #1, #2 or Bid didn’t
/// go through.
class StBidLockedPage extends StatelessWidget {
  const StBidLockedPage({super.key, required this.state});
  final StBidLock state;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: BidPdpScreen(simulate: false)),
        Positioned(
          left: 16,
          right: 16,
          bottom: BidBottomBar.barBottom(context),
          child: AbsorbPointer(child: StBidBarLocked(state: state)),
        ),
      ],
    );
  }
}

/// Live drop · Bid didn’t go through (2685:9760): the server confirms the bid was not placed. The
/// CTA repeats the amount if it still beats the top bid, otherwise it uses the new minimum.
class StBidFailedPage extends StatelessWidget {
  const StBidFailedPage({super.key});

  @override
  Widget build(BuildContext context) => StSheetHost(
    background: const BidPdpScreen(simulate: false),
    sheet: (close) => StFailureSheet(
      art: StAsset.bid,
      title: 'Your bid didn’t go through',
      body: 'We couldn’t place your ₹836 bid. You haven’t been charged.',
      cta: 'Bid ₹836 again',
      ctaLoadingLabel: 'Placing your bid…',
      onCta: stFakeRequest,
      link: 'Not now',
      onLink: close,
    ),
  );
}

/// Review · Order didn’t go through (2685:10028): place order failed, or the server confirms
/// nothing was saved. Address and amount stay filled in.
class StOrderFailedPage extends StatelessWidget {
  const StOrderFailedPage({super.key});

  @override
  Widget build(BuildContext context) => StSheetHost(
    background: ReviewBidPage(session: CheckoutSession.demo()),
    sheet: (close) => StFailureSheet(
      art: StAsset.error,
      title: 'Your order didn’t go through',
      body: 'Nothing was charged. Your address and bid are still here.',
      cta: 'Try again',
      onCta: stFakeRequest,
      link: 'Not now',
      onLink: close,
    ),
  );
}

/// Pay now · Payment failed (2685:10100): the bank or UPI app reports a failure. The clock keeps
/// running, so it stays in the message.
class StPaymentFailedPage extends StatefulWidget {
  const StPaymentFailedPage({super.key});

  @override
  State<StPaymentFailedPage> createState() => _StPaymentFailedPageState();
}

class _StPaymentFailedPageState extends State<StPaymentFailedPage> {
  static const _left = Duration(hours: 22, minutes: 58, seconds: 41);
  late final DateTime _from = DateTime.now();
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  String get _clock {
    var d = _left - DateTime.now().difference(_from);
    if (d.isNegative) d = Duration.zero;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) => StSheetHost(
    background: const BidPdpScreen(initialState: BidDemo.winning, simulate: false),
    sheet: (close) => StFailureSheet(
      art: StAsset.payment,
      title: 'Payment didn’t go through',
      body: 'You still have $_clock to pay ₹836. If money left your account, your bank will usually return it in 5–7 days.',
      cta: 'Pay ₹836 again',
      onCta: stFakeRequest,
      link: 'Use another method',
      onLink: close,
    ),
  );
}

/// Pay now · Checking payment (2686:3886): back from the bank app with no clear result. Wait for the
/// payment webhook; never offer a second payment while the first is unknown. Cannot be dismissed
/// for the first 60 s; after that people can leave and get a push with the result.
class StCheckingPaymentPage extends StatelessWidget {
  const StCheckingPaymentPage({super.key});

  @override
  Widget build(BuildContext context) => StSheetHost(
    lockFor: StMotion.paymentLock,
    background: const BidPdpScreen(initialState: BidDemo.winning, simulate: false),
    sheet: (_) => const StFailureSheet(
      art: StAsset.slow,
      title: 'Checking your payment',
      body: 'This usually takes a few seconds. Please don’t pay again.',
      cta: 'Pay ₹836',
      ctaLoading: true,
      ctaLoadingLabel: 'Checking…',
    ),
  );
}

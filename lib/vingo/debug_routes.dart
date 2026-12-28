import 'package:flutter/widgets.dart';

import 'bid/checkout/checkout_flow.dart';
import 'category/category_debug.dart';
import 'bid/checkout/co_address_details.dart';
import 'bid/checkout/co_bid_live.dart';
import 'bid/checkout/co_debug.dart';
import 'bid/checkout/co_map_pin.dart';
import 'bid/checkout/co_review_bid.dart';
import 'events/end_of_bid/bagged_it_page.dart';
import 'events/end_of_bid/end_of_bid_page.dart';
import 'events/end_of_bid/eob_parts.dart' show EobOutcome;
import 'events/end_of_bid/similar_listings_page.dart';
import 'events/events_data.dart';
import 'events/previous_drop_page.dart';
import 'home/catch_up.dart';
import 'home/catch_up_demo.dart';
import 'bid/pdp_screen.dart';
import 'pdp/general_pdp.dart';
import 'states/states_debug.dart';
import 'wish/wish_debug.dart';

/// Inner pages reachable with the web deep link `?page=<id>` (QA screenshots). Each area adds its
/// own pages here: the key is a short id, the value builds the page with demo data.
final Map<String, Widget Function(BuildContext)> debugPages = {
  ...homeDebugPages,
  ...eventsDebugPages,
  ...bidDebugPages,
  ...checkoutDebugPages,
  ...categoryDebugPages,
  ...statesDebugPages,
  ...wishDebugPages,
  ...pdpDebugPages,
};

// Filled in by each area (keep these as the only edits to this file).
final Map<String, Widget Function(BuildContext)> homeDebugPages = {
  'home-catchup-a': (_) => const CatchUpDemoPage(variant: CatchUpVariant.section),
  'home-catchup-b': (_) => const CatchUpDemoPage(variant: CatchUpVariant.bar),
};
final Map<String, Widget Function(BuildContext)> pdpDebugPages = {
  'pdp-general': (_) => const GeneralPdpScreen(),
  'pdp-general-product': (_) => const GeneralPdpScreen(
    title: 'Sony WH-1000XM4', subtitle: 'Like new · Rohan S.', price: '₹14,500', was: '₹24,990', photo: 'assets/vingo/home/photo_speakers.jpg'),
};
final Map<String, Widget Function(BuildContext)> eventsDebugPages = {
  'previous-drop': (_) => PreviousDropPage(drop: kPreviousDrops[1]),
  'bagged-it': (_) => const BaggedItPage(),
  'eob-line': (_) => const EndOfBidPage(outcome: EobOutcome.line, rank: 2),
  'eob-lost': (_) => const EndOfBidPage(outcome: EobOutcome.lost, rank: 7),
  'similar-listings': (_) => const SimilarListingsPage(),
};
final Map<String, Widget Function(BuildContext)> checkoutDebugPages = {
  'checkout': (_) => const CheckoutDemoPage(),
  'map-pin': (_) => MapPinPage(session: CheckoutSession.demo()),
  'address-details': (_) => AddressDetailsPage(session: CheckoutSession.demo()),
  'review-bid': (_) => ReviewBidPage(session: CheckoutSession.demo()),
  'bid-live': (_) => BidLivePage(session: CheckoutSession.demo()),
};
final Map<String, Widget Function(BuildContext)> bidDebugPages = {
  'pdp': (_) => const BidPdpScreen(),
  'pdp-winning': (_) => const BidPdpScreen(initialState: BidDemo.winning, simulate: false),
  'pdp-live': (_) => const BidPdpScreen(initialState: BidDemo.winning),
  'pdp-outbid': (_) => const BidPdpScreen(initialState: BidDemo.outbid, simulate: false),
  'pdp-behind': (_) => const BidPdpScreen(initialState: BidDemo.behind, simulate: false),
  'custom-bid': (_) => const BidPdpScreen(initialOverlay: BidOverlay.customBid),
  'how-bidding': (_) => const BidPdpScreen(initialOverlay: BidOverlay.howBidding),
  'reactions': (_) => const BidPdpScreen(initialOverlay: BidOverlay.reactions),
  'reaction-burst': (_) => const BidPdpScreen(initialOverlay: BidOverlay.burst),
  'pdp-opens-soon': (_) => const BidPdpScreen(opensIn: Duration(hours: 4, minutes: 12, seconds: 36)),
  'pdp-bid-live': (_) => const BidPdpScreen(initialState: BidDemo.winning, simulate: false, initialOverlay: BidOverlay.bidLive),
  'pdp-bid-live-behind': (_) => const BidPdpScreen(initialState: BidDemo.behind, simulate: false, initialOverlay: BidOverlay.bidLive),
  'won-pay': (_) => const BidPdpScreen(initialState: BidDemo.winning, simulate: false, initialOverlay: BidOverlay.wonPay),
  'pdp-ending': (_) => const BidPdpScreen(initialState: BidDemo.winning, endsIn: Duration(seconds: 20)),
};

// Tabs are opened with `?tab=` rather than `?page=` (they are not pushed pages): `?tab=explore&cat=N`
// opens Explore on category N (0 Electronics … 16 Beauty) — handled in app.dart (VingoRoot).

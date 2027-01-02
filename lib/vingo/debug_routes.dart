import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'bid/checkout/checkout_flow.dart';
import 'bids/bids_debug.dart';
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
import 'home/drop_tag_demo.dart';
import 'bid/pdp_screen.dart';
import 'pdp/general_pdp.dart';
import 'pdp/pdp_model.dart';
import 'pdp/pdp_pages.dart';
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
  ...bidsDebugPages, // Bids (MOCK, not final): bids/bids_debug.dart
};

// Filled in by each area (keep these as the only edits to this file).
final Map<String, Widget Function(BuildContext)> homeDebugPages = {
  'home-catchup-a': (_) => const CatchUpDemoPage(variant: CatchUpVariant.section),
  'home-catchup-b': (_) => const CatchUpDemoPage(variant: CatchUpVariant.bar),
  'home-drop-tag': (_) => const DropTagDemoPage(),
};
final Map<String, Widget Function(BuildContext)> pdpDebugPages = {
  // Figma "Dev handoff PDP" 3077:26696 (v3) — see docs/VINGO_FINAL.md for the frame each one matches.
  'pdp-general': (_) => const GeneralPdpScreen(),
  'pdp-general-product': (_) => const GeneralPdpScreen(
    title: 'Sony WH-1000XM4', price: '₹14,500', was: '₹24,990', photo: 'assets/vingo/home/photo_speakers.jpg'),
  'pdp-scrolled': (_) => const GeneralPdpScreen(scrollTo: 560),
  // Any scroll position of the full page for QA: ?page=pdp-at&y=1500
  'pdp-at': (_) => GeneralPdpScreen(scrollTo: double.tryParse(kIsWeb ? Uri.base.queryParameters['y'] ?? '' : '') ?? 0, simulate: false),
  'pdp-photos': (_) => PhotoViewerPage(photos: const PdpListing().photos),
  'pdp-photos-scuff': (_) => PhotoViewerPage(photos: const PdpListing().photos, initial: 3),
  'pdp-video': (_) => const VideoPage(),
  'pdp-saved': (_) => const GeneralPdpScreen(demo: 'saved', simulate: false),
  'pdp-loading': (_) => const GeneralPdpScreen(loading: true),
  'pdp-sold': (_) => const GeneralPdpScreen(sold: true),
  'pdp-no-bids': (_) => const GeneralPdpScreen(initial: PdpStanding.noBids, simulate: false),
  'pdp-you-lead': (_) => const GeneralPdpScreen(initial: PdpStanding.leading, simulate: false),
  'pdp-you-outbid': (_) => const GeneralPdpScreen(initial: PdpStanding.outbid, simulate: false),
  'pdp-bid-picked': (_) => const GeneralPdpScreen(initial: PdpStanding.picked, simulate: false),
  for (final d in const ['place-bid', 'type', 'deliver-to', 'bids', 'how-bidding', 'pincode', 'pincode-ok', 'pincode-no', 'checks',
    'reject', 'paying', 'condition', 'details', 'reviews', 'verified', 'ask', 'report', 'report-sent', 'lost'])
    'pdp-$d': (_) => GeneralPdpScreen(demo: d, simulate: false),
  'pdp-your-bid': (_) => const GeneralPdpScreen(initial: PdpStanding.leading, demo: 'your-bid', simulate: false),
  'pdp-your-bid-outbid': (_) => const GeneralPdpScreen(initial: PdpStanding.outbid, demo: 'your-bid', simulate: false),
  'pdp-withdraw': (_) => const GeneralPdpScreen(initial: PdpStanding.leading, demo: 'withdraw', simulate: false),
  'pdp-picked': (_) => const GeneralPdpScreen(initial: PdpStanding.picked, demo: 'picked', simulate: false),
  'pdp-add-address': (_) => const AddAddressPage(),
  'pdp-review-bid': (_) => PdpReviewBidPage(listing: const PdpListing(), amount: 31000, onEdit: (_) async => null),
  'pdp-bid-placed': (_) => const BidPlacedPage(listing: PdpListing(), amount: 31000),
  'pdp-seller': (_) => SellerProfilePage(onAsk: () async {}, onVerified: () async {}),
  'pdp-seller-reviews': (_) => SellerProfilePage(reviews: true, onAsk: () async {}, onVerified: () async {}),
  'pdp-checkout': (_) => const CheckoutPage(listing: PdpListing(), amount: 32000),
  'pdp-pay-with': (_) => const PayWithPage(),
  'pdp-order-placed': (_) => const OrderPlacedPage(listing: PdpListing(), amount: 32000),
  'pdp-payment-failed': (_) => const GeneralPdpScreen(demo: 'payment-failed', simulate: false),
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

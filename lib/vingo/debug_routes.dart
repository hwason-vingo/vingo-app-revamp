import 'package:flutter/widgets.dart';

import 'bid/pdp_screen.dart';

/// Inner pages reachable with the web deep link `?page=<id>` (QA screenshots). Each area adds its
/// own pages here: the key is a short id, the value builds the page with demo data.
final Map<String, Widget Function(BuildContext)> debugPages = {
  ...homeDebugPages,
  ...eventsDebugPages,
  ...bidDebugPages,
  ...checkoutDebugPages,
};

// Filled in by each area (keep these as the only edits to this file).
final Map<String, Widget Function(BuildContext)> homeDebugPages = {};
final Map<String, Widget Function(BuildContext)> eventsDebugPages = {};
final Map<String, Widget Function(BuildContext)> bidDebugPages = {
  'pdp': (_) => const BidPdpScreen(),
  'pdp-winning': (_) => const BidPdpScreen(initialState: BidDemo.winning, simulate: false),
  'pdp-outbid': (_) => const BidPdpScreen(initialState: BidDemo.outbid, simulate: false),
  'pdp-behind': (_) => const BidPdpScreen(initialState: BidDemo.behind, simulate: false),
  'custom-bid': (_) => const BidPdpScreen(initialOverlay: BidOverlay.customBid),
  'how-bidding': (_) => const BidPdpScreen(initialOverlay: BidOverlay.howBidding),
  'reactions': (_) => const BidPdpScreen(initialOverlay: BidOverlay.reactions),
  'reaction-burst': (_) => const BidPdpScreen(initialOverlay: BidOverlay.burst),
};
final Map<String, Widget Function(BuildContext)> checkoutDebugPages = {};

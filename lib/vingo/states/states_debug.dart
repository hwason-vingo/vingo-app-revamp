/// Failure and loading states, reachable only through the web deep link `?page=state-<id>` (QA
/// screenshots against "Dev handoff · Failure states"). They are not wired into the app flow.
/// Add `&dark=1` for the dark page. The ids are listed in docs/VINGO_FINAL.md.
library;

import 'package:flutter/widgets.dart';

import '../shell/header.dart' show HomeHub;
import 'states_browse.dart';
import 'states_drops.dart';
import 'states_gallery.dart';
import 'states_global.dart';
import 'states_loading.dart';
import 'states_widgets.dart';

final Map<String, Widget Function(BuildContext)> statesDebugPages = {
  // 01 · Global
  'state-offline': (_) => const StOfflinePage(),
  'state-offline-saved': (_) => const StSavedFeedPage(status: StNoticeStatus.offline),
  'state-back-online': (_) => const StSavedFeedPage(status: StNoticeStatus.backOnline),
  'state-error': (_) => const StErrorPage(),
  'state-trying': (_) => const StErrorPage(trying: true),
  'state-down': (_) => const StDownPage(),
  'state-slow': (_) => const StSlowPage(),
  // 02 · Loading
  'state-loading-launch': (_) => const StLaunchPage(),
  'state-loading-home': (_) => const StHomeLoadingPage(),
  'state-loading-category': (_) => const StHomeLoadingPage(category: 1),
  'state-loading-results': (_) => const StResultsLoadingPage(),
  'state-loading-drops': (_) => const StHomeLoadingPage(hub: HomeHub.events),
  'state-loading-live-drop': (_) => const StLiveDropLoadingPage(),
  'state-loading-explore': (_) => const StExploreLoadingPage(),
  'state-loading-more': (_) => const StMoreResultsPage(),
  // 03 · Browse screens
  'state-home-section': (_) => const StSectionFailedPage(),
  'state-home-feed': (_) => const StFeedFailedPage(),
  'state-category': (_) => const StFeedFailedPage(category: 1),
  'state-results': (_) => const StResultsFailedPage(),
  'state-results-empty': (_) => const StResultsFailedPage(empty: true),
  'state-search-empty': (_) => const StSearchEmptyPage(),
  'state-explore': (_) => const StExploreFailedPage(),
  'state-results-photos': (_) => const StPhotosFailedPage(),
  // 04 · Drops, bids & checkout
  'state-drops': (_) => const StFeedFailedPage(hub: HomeHub.events),
  'state-live-drop': (_) => const StLiveDropFailedPage(),
  'state-listing-gone': (_) => const StListingGonePage(),
  'state-connection-lost': (_) => const StBidLockedPage(state: StBidLock.reconnecting),
  'state-checking-bid': (_) => const StBidLockedPage(state: StBidLock.checking),
  'state-bid-failed': (_) => const StBidFailedPage(),
  'state-map': (_) => const StMapFailedPage(),
  'state-order-failed': (_) => const StOrderFailedPage(),
  'state-payment-failed': (_) => const StPaymentFailedPage(),
  'state-checking-payment': (_) => const StCheckingPaymentPage(),
  'state-bids': (_) => const StBidsFailedPage(),
  // 05 · Failure components · 06 · Skeletons
  'state-components': (_) => const StComponentsPage(),
  'state-skeletons': (_) => const StSkeletonsPage(),
};

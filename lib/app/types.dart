import 'package:flutter/widgets.dart';

import '../components/components.dart';

/// onboarding  full-screen, no tab bar
/// tab         lives inside the Shell (status bar + TabBar are drawn by the Shell, NOT by the screen)
/// stack       full-screen page pushed over the tabs (draws its own chrome via [ScreenFrame])
/// sheet       bottom sheet over the previous screen (use [BottomSheet])
/// overlay     scrim + floating menu over the previous screen (use [Scrim])
enum ScreenKind { onboarding, tab, stack, sheet, overlay }

enum Mode { buying, selling }

/// Every screen in the app. One id per Figma frame (see docs/FIGMA_MAP.md).
abstract final class S {
  // Onboarding (Figma page "Onboarding")
  static const welcome = 'welcome', login = 'login', intent = 'intent', interests = 'interests', area = 'area';
  static const practice = 'practice', wonCredit = 'won-credit';
  static const welcomeC = 'welcome-c', loginC = 'login-c', interestsC = 'interests-c', areaC = 'area-c';
  // Buying tabs
  static const explore = 'explore', exploreEvents = 'explore-events', explorePicks = 'explore-picks';
  static const exploreNew = 'explore-new', watchlist = 'watchlist', bids = 'bids', messages = 'messages';
  static const profile = 'profile';
  // Selling tabs
  static const today = 'today', listings = 'listings', offers = 'offers';
  // Pushed screens
  static const categories = 'categories', searchResults = 'search-results', product = 'product';
  static const wonTracking = 'won-tracking', newListing = 'new-listing', exploreV1 = 'explore-v1';
  // Sheets / overlays
  static const bidSheet = 'bid-sheet', quickSwitch = 'quick-switch';

  /// Tab id → the tab screen it shows.
  static String forTab(TabId t) => switch (t) {
        TabId.explore => explore,
        TabId.watchlist => watchlist,
        TabId.bids => bids,
        TabId.messages => messages,
        TabId.profile => profile,
        TabId.today => today,
        TabId.listings => listings,
        TabId.offers => offers,
      };
}

class ScreenDef {
  const ScreenDef({
    required this.id,
    required this.title,
    required this.group,
    required this.kind,
    required this.figmaFrame,
    required this.figmaNodeId,
    required this.builder,
    this.mode,
    this.tab,
    this.statusBar,
    this.behind,
  });

  final String id;

  /// Human title shown in the gallery.
  final String title;

  /// Gallery group, e.g. "Onboarding", "Buy", "Sell & Switch", "Bidding", "Home page".
  final String group;
  final ScreenKind kind;

  /// Exact Figma frame name and node id (for the gallery + FIGMA_MAP).
  final String figmaFrame, figmaNodeId;
  final WidgetBuilder builder;

  /// Tab screens: which mode / tab this is.
  final Mode? mode;
  final TabId? tab;

  /// Status bar style the Figma frame uses.
  final StatusBarStyle? statusBar;

  /// Sheets / overlays: id of the screen drawn behind them in Figma.
  final String? behind;
}

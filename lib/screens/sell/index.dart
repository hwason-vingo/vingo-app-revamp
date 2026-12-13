import '../../app/types.dart';
import '../../components/components.dart';
import 'new_listing.dart';
import 'offers.dart';
import 'profile.dart';
import 'quick_switch.dart';
import 'today.dart';

/// Screens for Figma page "Sell & Switch" (2:10).
final List<ScreenDef> screens = [
  ScreenDef(
    id: S.profile, title: 'Profile · buying, with switch', group: 'Sell & Switch', kind: ScreenKind.tab, tab: TabId.profile,
    figmaFrame: 'Profile · buying, with switch', figmaNodeId: '18:2', builder: (_) => const ProfileScreen(),
  ),
  ScreenDef(
    id: S.quickSwitch, title: 'Quick switch · long-press Profile', group: 'Sell & Switch', kind: ScreenKind.overlay, behind: S.explore,
    figmaFrame: 'Quick switch · long-press Profile', figmaNodeId: '18:182', builder: (_) => const QuickSwitchOverlay(),
  ),
  ScreenDef(
    id: S.today, title: 'Selling · Today', group: 'Sell & Switch', kind: ScreenKind.tab, mode: Mode.selling, tab: TabId.today,
    figmaFrame: 'Selling · Today', figmaNodeId: '18:266', builder: (_) => const TodayScreen(),
  ),
  ScreenDef(
    id: S.offers, title: 'Selling · Offers', group: 'Sell & Switch', kind: ScreenKind.tab, mode: Mode.selling, tab: TabId.offers,
    figmaFrame: 'Selling · Offers', figmaNodeId: '18:382', builder: (_) => const OffersScreen(),
  ),
  ScreenDef(
    id: S.newListing, title: 'Selling · New listing, photos', group: 'Sell & Switch', kind: ScreenKind.stack,
    statusBar: StatusBarStyle.dark,
    figmaFrame: 'Selling · New listing, photos', figmaNodeId: '18:492', builder: (_) => const NewListingScreen(),
  ),
];

import '../../app/types.dart';
import '../../components/components.dart';
import 'bid_sheet.dart';
import 'bids.dart';
import 'product.dart';
import 'won_tracking.dart';

/// Figma page "Bidding" (2:11): product page → bid sheet → Bids tab → won & tracking.
final List<ScreenDef> screens = [
  ScreenDef(
    id: S.product, title: 'Product · auction (full scroll)', group: 'Bidding', kind: ScreenKind.stack,
    figmaFrame: 'Product · auction (full scroll)', figmaNodeId: '17:2', builder: (_) => const ProductScreen(),
    statusBar: StatusBarStyle.light,
  ),
  ScreenDef(
    id: S.bidSheet, title: 'Bid sheet · set max bid', group: 'Bidding', kind: ScreenKind.sheet,
    figmaFrame: 'Bid sheet · set max bid', figmaNodeId: '17:237', builder: (_) => const BidSheetScreen(),
    behind: S.product,
  ),
  ScreenDef(
    id: S.bids, title: 'Bids · live', group: 'Bidding', kind: ScreenKind.tab,
    figmaFrame: 'Bids · live', figmaNodeId: '17:314', builder: (_) => const BidsScreen(),
    mode: Mode.buying, tab: TabId.bids, statusBar: StatusBarStyle.dark,
  ),
  ScreenDef(
    id: S.wonTracking, title: 'Won · on its way', group: 'Bidding', kind: ScreenKind.stack,
    figmaFrame: 'Won · on its way', figmaNodeId: '17:445', builder: (_) => const WonTrackingScreen(),
    statusBar: StatusBarStyle.dark,
  ),
];

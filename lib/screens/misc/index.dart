import '../../app/types.dart';
import '../../components/components.dart';
import 'placeholder.dart';

final List<ScreenDef> screens = [
  ScreenDef(
    id: S.watchlist, title: 'Watchlist (no design yet)', group: 'Placeholders', kind: ScreenKind.tab, mode: Mode.buying,
    tab: TabId.watchlist, figmaFrame: '— (Product rules only)', figmaNodeId: '24:41',
    builder: (_) => const Placeholder(title: 'Watchlist', icon: 'heart', note: 'Listed in Product rules (Buying tab bar) but there is no Figma frame yet.'),
  ),
  ScreenDef(
    id: S.messages, title: 'Messages (no design yet)', group: 'Placeholders', kind: ScreenKind.tab, tab: TabId.messages,
    figmaFrame: '— (Product rules only)', figmaNodeId: '24:41',
    builder: (_) => const Placeholder(title: 'Messages', icon: 'message', note: 'Shared between Buying and Selling (Product rules) — no Figma frame yet.'),
  ),
  ScreenDef(
    id: S.listings, title: 'Listings (no design yet)', group: 'Placeholders', kind: ScreenKind.tab, mode: Mode.selling,
    tab: TabId.listings, figmaFrame: '— (Product rules only)', figmaNodeId: '24:41',
    builder: (_) => const Placeholder(title: 'Listings', icon: 'listings', note: 'Listed in Product rules (Selling tab bar) but there is no Figma frame yet.'),
  ),
];

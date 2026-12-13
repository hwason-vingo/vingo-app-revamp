import '../../app/types.dart';
import '../../components/components.dart';
import 'categories.dart';
import 'explore_v1.dart';
import 'search_results.dart';

/// Screens for Figma page "Buy" (2:9).
final List<ScreenDef> screens = [
  ScreenDef(
    id: S.exploreV1,
    title: 'Explore (v1 — superseded by Home page)',
    group: 'Buy',
    kind: ScreenKind.tab,
    mode: Mode.buying,
    tab: TabId.explore,
    figmaFrame: 'Explore · home (full scroll)',
    figmaNodeId: '15:82',
    builder: (_) => const ExploreV1Screen(),
    statusBar: StatusBarStyle.dark,
  ),
  ScreenDef(
    id: S.categories,
    title: 'Categories · hub',
    group: 'Buy',
    kind: ScreenKind.stack,
    figmaFrame: 'Categories · hub',
    figmaNodeId: '15:399',
    builder: (_) => const CategoriesScreen(),
    statusBar: StatusBarStyle.dark,
  ),
  ScreenDef(
    id: S.searchResults,
    title: 'Search · results',
    group: 'Buy',
    kind: ScreenKind.stack,
    figmaFrame: 'Search · results',
    figmaNodeId: '15:597',
    builder: (_) => const SearchResultsScreen(),
    statusBar: StatusBarStyle.dark,
  ),
];

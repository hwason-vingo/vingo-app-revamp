import '../../app/types.dart';
import '../../components/components.dart';
import 'data.dart';
import 'explore.dart';

/// Figma page "Home page" (43:2): the live Explore tab and its four feeds.
ScreenDef _feed(String id, String title, String node, FeedId feed, StatusBarStyle bar) => ScreenDef(
      id: id,
      title: title,
      group: 'Home page',
      kind: ScreenKind.tab,
      mode: Mode.buying,
      tab: TabId.explore,
      statusBar: bar,
      figmaFrame: title,
      figmaNodeId: node,
      builder: (_) => ExploreScreen(initialFeed: feed),
    );

final List<ScreenDef> screens = [
  _feed(S.explore, 'Home · Home', '46:607', FeedId.home, StatusBarStyle.light),
  _feed(S.exploreEvents, 'Home · Events', '48:265', FeedId.events, StatusBarStyle.dark),
  _feed(S.explorePicks, 'Home · Picks for you', '48:544', FeedId.picks, StatusBarStyle.dark),
  _feed(S.exploreNew, 'Home · New finds', '49:643', FeedId.newFinds, StatusBarStyle.dark),
];

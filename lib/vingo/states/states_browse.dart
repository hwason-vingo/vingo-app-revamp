/// 03 · Browse screens (light 2685:7708…, dark 2738:47657…): the header, tabs and bottom nav always
/// keep working. Only the part that failed is replaced.
library;

import 'package:flutter/widgets.dart';

import '../category/category_data.dart' show categoryNamed, kCatStateArt, kGamingConsoleResults;
import '../explore/explore_data.dart' show kExploreCategories;
import '../home/home_data.dart';
import '../home/rail_card.dart';
import '../home/sections.dart';
import '../shell/bottom_nav.dart';
import '../shell/header.dart';
import 'states_frames.dart';
import 'states_global.dart' show stFakeRequest;
import 'states_loading.dart' show StResultsGrid;
import 'states_tokens.dart';
import 'states_widgets.dart';

/// Section message for a failed Home body, by hub / category, with its top y in the Figma frame:
/// Home · Feed failed (y 426), Category · Couldn’t load (y 422), Drops · Couldn’t load (y 392).
(double, Widget) stFeedFailed(HomeHub hub, int category) => switch (hub) {
  HomeHub.topDeals when category == 0 => (
    426,
    const StMessage(
      size: StMessageSize.section,
      art: StAsset.server,
      title: 'We couldn’t load your feed',
      body: 'Pull down to refresh, or try again.',
      button: 'Try again',
      onButton: stFakeRequest,
    ),
  ),
  HomeHub.topDeals => (
    422,
    StMessage(
      key: ValueKey(category),
      size: StMessageSize.section,
      art: categoryNamed(kCategories[category])?.failedArt ?? '$kCatStateArt/more_finds_server.png',
      title: '${kCategories[category]} didn’t load',
      body: 'Try again, or pick another category above.',
      button: 'Try again',
      onButton: stFakeRequest,
    ),
  ),
  HomeHub.events || HomeHub.wish => (
    392,
    const StMessage(
      size: StMessageSize.section,
      art: StAsset.server,
      title: 'Drops didn’t load',
      body: 'Try again so you don’t miss the next one.',
      button: 'Try again',
      onButton: stFakeRequest,
    ),
  ),
};

/// Home · Feed failed (2685:7937), Category · Couldn’t load (2685:8097) and, with the Events hub,
/// Drops · Couldn’t load (2685:9094): the whole feed failed but the app is open.
class StFeedFailedPage extends StatelessWidget {
  const StFeedFailedPage({super.key, this.hub = HomeHub.topDeals, this.category = 0});
  final HomeHub hub;
  final int category;

  @override
  Widget build(BuildContext context) => StHomeFrame(hub: hub, category: category, body: stFeedFailed);
}

/// Home · One section failed (2685:7712): one rail failed; the rest of the feed is fine. The section
/// title stays and Inline retry replaces the rail. Retry loads it (180 ms cross-fade).
class StSectionFailedPage extends StatefulWidget {
  const StSectionFailedPage({super.key});

  @override
  State<StSectionFailedPage> createState() => _StSectionFailedPageState();
}

class _StSectionFailedPageState extends State<StSectionFailedPage> {
  bool _loaded = false;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final rail = homeContentFor(kCategories[0]).rails.first;
    return ColoredBox(
      color: StC.pageBg,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: pad.top + 21), // y 68 under the 47 status bar
                  RailSection(title: rail.title, items: rail.items),
                  const SizedBox(height: 32), // 40 below the 300 section frame = 32 below the cards
                  AnimatedSwitcher(
                    duration: StMotion.contentIn,
                    child: _loaded
                        ? const RailSection(key: ValueKey('recent'), title: 'Recently viewed', items: kRecentRail)
                        : Column(
                            key: const ValueKey('failed'),
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SectionHeader(title: 'Recently viewed'),
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: StInlineRetry(
                                  onRetry: () async {
                                    await stFakeRequest();
                                    if (mounted) setState(() => _loaded = true);
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 36),
                  const SellBannerSection(),
                  const SizedBox(height: 36),
                  const BrowseCategoriesSection(),
                  const SizedBox(height: 36),
                  const SellCategoriesSection(),
                  SizedBox(height: BottomNav.clearance + pad.bottom),
                ],
              ),
            ),
          ),
          // Status bar · scrolled: page/bg band behind the status bar (56 in the frame).
          Positioned(left: 0, right: 0, top: 0, height: pad.top + 9, child: ColoredBox(color: StC.pageBg)),
          stNav(context, NavTab.home),
        ],
      ),
    );
  }
}

/// Results · Couldn’t load (2685:8192) and Results · Nothing matches (2685:8301, [empty]): the
/// sub-category row and filters stay so people can switch; the message sits at y 394.
class StResultsFailedPage extends StatelessWidget {
  const StResultsFailedPage({super.key, this.empty = false});
  final bool empty;

  @override
  Widget build(BuildContext context) => StResultsFrame(
    body: (c, s) => Padding(
      padding: const EdgeInsets.only(top: 394 - 297),
      child: StMessage(
        key: ValueKey(s.label),
        size: StMessageSize.section,
        art: empty ? c.noResultsArt : c.failedArt,
        title: empty ? 'Nothing matches yet' : 'We couldn’t load ${s.label.toLowerCase()}',
        body: empty ? 'Try fewer filters to see more ${s.label.toLowerCase()}.' : 'Your filters are still on. Try again.',
        button: empty ? 'Clear filters' : 'Try again',
        onButton: stFakeRequest,
      ),
    ),
  );
}

/// Results · Photos failed (2685:8587): listings arrived but some photos did not. Retried twice in
/// the background, then the fallback shows; the card keeps its Trending tab and likes pill.
class StPhotosFailedPage extends StatelessWidget {
  const StPhotosFailedPage({super.key});

  @override
  Widget build(BuildContext context) => StResultsFrame(
    body: (c, s) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StResultsMeta(sub: s),
        const StResultsGrid(items: kGamingConsoleResults, failed: {1, 2}),
      ],
    ),
  );
}

/// Search · No results (2685:8410): the search worked, zero listings. Leads to Make a wish.
class StSearchEmptyPage extends StatelessWidget {
  const StSearchEmptyPage({super.key, this.query = 'leica m6'});
  final String query;

  @override
  Widget build(BuildContext context) {
    final dy = stDy47(context);
    return StPageBackground(
      child: Positioned.fill(
        child: Stack(
          children: [
            Positioned(left: 16, right: 16, top: 59 + dy, child: StSearchField(query: query)),
            Positioned(
              left: 0,
              right: 0,
              top: 308 + dy,
              child: StMessage(
                size: StMessageSize.section,
                art: StAsset.noResults,
                title: 'No results for “$query”',
                body: 'Check the spelling or try a shorter search. You can also make a wish and we’ll look out for it.',
                button: 'Make a wish',
                onButton: () async {},
              ),
            ),
            stNav(context, NavTab.home),
          ],
        ),
      ),
    );
  }
}

/// Explore · Couldn’t load (2685:8491): posters failed. Search and tabs stay live.
class StExploreFailedPage extends StatelessWidget {
  const StExploreFailedPage({super.key});

  @override
  Widget build(BuildContext context) => StExploreFrame(
    body: (i) => (
      338,
      StMessage(
        key: ValueKey(i),
        size: StMessageSize.section,
        art: kExploreCategories[i].failedArt,
        title: 'Explore didn’t load',
        body: 'Try again, or search for what you need.',
        button: 'Try again',
        onButton: stFakeRequest,
      ),
    ),
  );
}

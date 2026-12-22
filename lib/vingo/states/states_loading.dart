/// 02 · Loading (light 2685:5980…, dark 2738:47524…): header, tabs and bottom nav are local, so
/// they show at once; only the content waits. Skeletons match the real sections.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../category/category_data.dart';
import '../home/rail_card.dart';
import '../shell/bottom_nav.dart';
import '../shell/header.dart';
import '../theme.dart';
import '../widgets/primitives.dart';
import 'skeletons.dart';
import 'states_frames.dart';
import 'states_tokens.dart';
import 'states_widgets.dart';

/// The Home body skeleton for a hub / category, with its top y in the Figma frame.
(double, Widget) stHomeSkeleton(HomeHub hub, int category) => switch (hub) {
  HomeHub.topDeals when category == 0 => (
    345,
    const Column(children: [SkelBannerCarousel(), SizedBox(height: 28), SkelSectionRail()]),
  ),
  HomeHub.topDeals => (337, const Column(children: [SkelBannerCarousel(), SizedBox(height: 28), SkelFilterGrid()])),
  HomeHub.events => (288, const SkelDrops()),
  HomeHub.wish => (288, const SizedBox.shrink()),
};

/// Loading · 01 Launch (2685:5980): native splash on the purple page background with the wordmark;
/// hands over to Home as soon as the app is ready, never held on purpose.
class StLaunchPage extends StatelessWidget {
  const StLaunchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dy = stDy62(context);
    return StPageBackground(
      child: Positioned(
        left: 0,
        right: 0,
        top: 419 + dy,
        child: Center(child: Semantics(label: 'Vingo', child: VSvg(StAsset.logo, width: 120, height: 35.354, color: VC.ink))),
      ),
    );
  }
}

/// Loading · 02 Home (2685:6004), 03 Category (2685:6175) and 05 Drops (2685:6435): the real header
/// over the content skeletons. Switching hub or category swaps the skeleton to match.
class StHomeLoadingPage extends StatelessWidget {
  const StHomeLoadingPage({super.key, this.hub = HomeHub.topDeals, this.category = 0});
  final HomeHub hub;
  final int category;

  @override
  Widget build(BuildContext context) =>
      StShimmer(child: StHomeFrame(hub: hub, category: category, body: stHomeSkeleton));
}

/// Loading · 04 Results (2685:6273): sub-category opened or a filter changed. The header stays;
/// only the grid reloads.
class StResultsLoadingPage extends StatelessWidget {
  const StResultsLoadingPage({super.key});

  @override
  Widget build(BuildContext context) => StShimmer(child: StResultsFrame(body: (_, _) => const SkelResultsGrid()));
}

/// Loading · 06 Live drop (2685:6538): PDP opened. The bottom bar stays hidden until the live
/// price is known. (If the card photo is already loaded, it is reused in place of the grey block.)
class StLiveDropLoadingPage extends StatelessWidget {
  const StLiveDropLoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dy = stDy62(context);
    return StShimmer(
      child: ColoredBox(
        color: StC.pageBg,
        child: Stack(
          children: [
            const Positioned(left: 0, top: 0, right: 0, child: Align(alignment: Alignment.topLeft, child: SkelPdp())),
            Positioned(left: 16, top: 54 + dy, child: const StBackButton()),
          ],
        ),
      ),
    );
  }
}

/// Loading · 07 Explore (2685:6582): Explore opened for the first time — search and tabs live,
/// posters and the Jump into row as skeletons.
class StExploreLoadingPage extends StatelessWidget {
  const StExploreLoadingPage({super.key});

  @override
  Widget build(BuildContext context) => StShimmer(child: StExploreFrame(body: (_) => (176, const SkelExplore())));
}

/// A 2-column results grid of Home/Rail cards (179 wide, 148 photo), as in the Figma results
/// frames. Indices in [failed] show the photo fallback until tapped (retry).
class StResultsGrid extends StatefulWidget {
  const StResultsGrid({super.key, required this.items, this.trending = const {0, 1}, this.failed = const {}});
  final List<CatItem> items;
  final Set<int> trending, failed;

  @override
  State<StResultsGrid> createState() => _StResultsGridState();
}

class _StResultsGridState extends State<StResultsGrid> {
  late final Set<int> _failed = {...widget.failed};
  final Set<int> _retrying = {};

  Future<void> _retry(int i) async {
    if (_retrying.contains(i)) return;
    setState(() => _retrying.add(i));
    await Future<void>.delayed(StMotion.minLoading);
    if (mounted) {
      setState(() {
        _retrying.remove(i);
        _failed.remove(i);
      });
    }
  }

  Widget _card(int i) {
    final it = widget.items[i];
    final failed = _failed.contains(i);
    final card = RailCard(
      fill: true,
      photoSize: RailCard.photo,
      item: RailItem(
        name: it.name,
        photo: failed ? StAsset.photoFallback : it.asset,
        seller: it.seller,
        condition: it.condition,
        price: it.price,
        was: it.was,
        likes: it.likes,
        trending: widget.trending.contains(i),
      ),
    );
    if (!failed) return card;
    // Photo fallback (Rail size): icon centred on photo/bg; the Trending tab and likes pill stay.
    return Stack(
      children: [
        card,
        Positioned(
          left: 0,
          top: 0,
          width: RailCard.photo,
          height: RailCard.photo,
          child: Semantics(
            button: true,
            label: 'Photo didn’t load. Tap to retry',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _retry(i),
              child: Center(
                child: _retrying.contains(i)
                    ? StSpinner(size: 18, color: StC.photoIcon)
                    : VSvg(StAsset.imageOff24, size: 24, color: StC.photoIcon),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.items.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var r = 0; r < n; r += 2) ...[
            if (r > 0) const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _card(r)),
                const SizedBox(width: 12),
                Expanded(child: r + 1 < n ? _card(r + 1) : const SizedBox.shrink()),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Loading · 08 More results (2685:6696): the next page of a grid, requested 600 pt before the
/// end. Load more sits 16 under the last row; past 10 s it turns into "Couldn’t load more".
class StMoreResultsPage extends StatefulWidget {
  const StMoreResultsPage({super.key});

  @override
  State<StMoreResultsPage> createState() => _StMoreResultsPageState();
}

class _StMoreResultsPageState extends State<StMoreResultsPage> {
  final _scroll = ScrollController();
  bool _failed = false;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _wait();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _wait() {
    _t?.cancel();
    _t = Timer(StMotion.tooLong, () {
      if (mounted) setState(() => _failed = true);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: VC.white,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scroll,
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: pad.top + 16),
                  const StResultsGrid(items: [...kGamingConsoleResults, ...kGamingConsoleResults], trending: {0, 1, 4, 5}),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: VMotion.fast,
                    child: StLoadMore(
                      key: ValueKey(_failed),
                      failed: _failed,
                      onRetry: () {
                        setState(() => _failed = false);
                        _wait();
                      },
                    ),
                  ),
                  // Load more ends 124 above the frame bottom (24 over the nav).
                  SizedBox(height: pad.bottom + 90),
                ],
              ),
            ),
          ),
          // Top fade under the status bar.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: pad.top,
            child: IgnorePointer(
              child: DecoratedBox(decoration: BoxDecoration(gradient: stFade(VC.white, const [1, 0.85, 0], const [0, 0.6, 1]))),
            ),
          ),
          stNav(context, NavTab.home),
        ],
      ),
    );
  }
}

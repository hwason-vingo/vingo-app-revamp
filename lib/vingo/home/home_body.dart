import '../category/category_body.dart' show PullUp, CategoryBody;
import 'package:flutter/widgets.dart';

import '../widgets/primitives.dart';
import 'banner_carousel.dart';
import 'catch_up.dart';
import 'home_data.dart';
import 'home_style.dart';
import 'rail_card.dart';
import 'sections.dart';

/// Home feed under the header (Top Deals hub), Figma mocks 936:1181 (For You) and 1994:2745
/// (Catch-up section A):
/// Banner carousel (270 + 18 pager) → 28 → Catch-up (A) → Because you viewed × 2 → Recently viewed
/// (rail cards) → Sell banner → Browse categories → Sell categories → 36, with 36 between sections.
/// One light-purple palette (HC.forYou*), like the category pages.
///
/// The rail sections are 300 tall in Figma while their content is 308 (52 title + 16 + 240 card),
/// so the section after a rail starts 28 below the cards; [_railOverhang] keeps that rhythm.
///
/// Sections rise in (fade + 12 px, staggered 40 ms) the first time the feed is shown; category
/// changes only swap the content (home_feed.dart plays the feed "dip").
class HomeBody extends StatefulWidget {
  const HomeBody({super.key, required this.category});
  final String category;

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  /// Entrances play once per app run, not every time the hub switches back to Top Deals.
  static bool _entered = false;
  late final bool _animate = !_entered;

  static const _railOverhang = 8.0;

  @override
  void initState() {
    super.initState();
    _entered = true;
  }

  @override
  Widget build(BuildContext context) {
    final content = homeContentFor(widget.category);
    final scope = CatchUpScope.maybeOf(context);
    final variant = scope?.variant ?? CatchUpVariant.section;
    final sections = <(Widget, bool)>[
      if (variant == CatchUpVariant.section) (CatchUpSection(state: scope?.state ?? CatchUpState.paymentDue), false),
      for (final r in content.rails) (RailSection(key: ValueKey(r.title), title: r.title, items: r.items), true),
      // Every product card on the homepage is the Verified rail card (same as the category pages).
      (const RailSection(key: ValueKey('recent'), title: 'Recently viewed', items: kRecentRail), true),
      (const SellBannerSection(), false),
      (const BrowseCategoriesSection(), false),
      (const SellCategoriesSection(), false),
      // Collector boxes and Sold near you stay in sections.dart (and on the handoff page) but are not in the mock.
    ];
    Widget enter(int i, Widget child) =>
        _animate ? Entrance(delay: Duration(milliseconds: 40 * i), child: child) : child;

    // Same as the category pages: the banner starts right under the tab bar (the header's white
    // fade runs behind it), not below the full 394 px header canvas.
    return PullUp(
      by: CategoryBody.pullUp,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          enter(0, const BannerCarousel()),
          const SizedBox(height: HL.bodyTop),
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) SizedBox(height: HL.sectionGap - (sections[i - 1].$2 ? _railOverhang : 0)),
            enter(i + 1, sections[i].$1),
          ],
          const SizedBox(height: HL.bodyBottom),
          // Mock B: the floating catch-up bar needs 66 more px of clearance under the last section.
          if (variant == CatchUpVariant.bar) const SizedBox(height: CatchUpBar.clearance),
        ],
      ),
    );
  }
}

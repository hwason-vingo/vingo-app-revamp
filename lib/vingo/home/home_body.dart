import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/primitives.dart';
import 'banner_carousel.dart';
import 'home_data.dart';
import 'home_style.dart';
import 'sections.dart';

/// Home feed under the header (Top Deals hub), Figma mock 936:1181:
/// Banner carousel (220 + 18 pager) → 28 → Picked for you → Browse categories → Recently viewed →
/// Sell banner → Collector boxes → Sold near you → Sell categories → 36, with 36 between sections.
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

  @override
  void initState() {
    super.initState();
    _entered = true;
  }

  @override
  Widget build(BuildContext context) {
    final content = homeContentFor(widget.category);
    final sections = <Widget>[
      PickedForYouSection(subtitle: content.pickedSubtitle, products: content.picked),
      const BrowseCategoriesSection(),
      const RecentlyViewedSection(),
      const SellBannerSection(),
      const CollectorBoxesSection(),
      const SoldNearYouSection(),
      const SellCategoriesSection(),
    ];
    Widget enter(int i, Widget child) =>
        _animate ? Entrance(delay: Duration(milliseconds: 40 * i), child: child) : child;

    return ColoredBox(
      color: VC.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          enter(0, const BannerCarousel()),
          const SizedBox(height: HL.bodyTop),
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const SizedBox(height: HL.sectionGap),
            enter(i + 1, sections[i]),
          ],
          const SizedBox(height: HL.bodyBottom),
        ],
      ),
    );
  }
}

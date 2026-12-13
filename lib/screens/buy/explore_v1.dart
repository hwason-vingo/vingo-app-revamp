// Figma: "Explore · home (full scroll)" (15:82) — older Explore frame, kept as a gallery reference.
import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';
import 'trust_card.dart';

class ExploreV1Screen extends StatefulWidget {
  const ExploreV1Screen({super.key});
  @override
  State<ExploreV1Screen> createState() => _ExploreV1ScreenState();
}

class _ExploreV1ScreenState extends State<ExploreV1Screen> {
  String _tab = 'all';

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final chrome = Chrome.of(context);
    void toCategories() => nav.go(S.categories);
    void toResults() => nav.go(S.searchResults);

    Widget head(double top, Widget child) =>
        Padding(padding: EdgeInsets.only(top: top, bottom: 16, left: 24, right: 24), child: child);
    Widget block(List<Widget> children, {double bottom = 0}) => Padding(
          padding: EdgeInsets.only(top: 36, left: 24, right: 24, bottom: bottom),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(14, children)),
        );
    Widget spread(List<Widget> children) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        );

    return ColoredBox(
      color: c.bgPrimary,
      child: VScroll(
        padding: EdgeInsets.only(top: chrome.top, bottom: chrome.tabBar),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 16, left: 24, right: 24),
            child: VSearchBar(type: SearchBarType.home, onPress: toResults),
          ),
          DecoratedBox(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
            child: VScroll(
              horizontal: true,
              clip: false,
              padding: const EdgeInsets.only(left: 24, right: 24, top: 4, bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: gapped(8, [
                  for (final (key, label, icon) in exploreTabs)
                    CategoryTab(
                      label: label,
                      icon: icon,
                      selected: _tab == key,
                      padLeft: icon == null ? 18 : 6,
                      padRight: icon == null ? 18 : 16,
                      onPress: () => setState(() => _tab = key),
                    ),
                ], horizontal: true),
              ),
            ),
          ),
          head(28, SectionHeader(title: 'Ending soon near you', subtitle: 'Live auctions in Bengaluru, closing in the next 3 hours', onArrowPress: toCategories)),
          _Rail([
            for (final l in endingSoon)
              ListingCard(
                type: l.type, title: l.title, meta: l.meta, price: l.price, priceNote: l.priceNote, image: l.image,
                countdown: l.countdown ?? '2h 14m', onPress: () => nav.go(S.product),
              ),
          ]),
          head(36, SectionHeader(title: 'Shop by moment', subtitle: "Picked for what you're planning, not just what it is", onArrowPress: toCategories)),
          _Rail([for (final m in moments) MomentCard(theme: m, onPress: toResults)]),
          head(36, SectionHeader(title: 'Fresh near you', subtitle: 'Listed in the last 24 hours within 5 km', onArrowPress: toCategories)),
          _Rail([
            for (final l in fresh)
              ListingCard(
                type: l.type, title: l.title, meta: l.meta, price: l.price, priceNote: l.priceNote, image: l.image,
                onPress: () => nav.go(S.product),
              ),
          ]),
          block([
            SectionHeader(title: 'Shop by category', showSubtitle: false, onArrowPress: toCategories),
            for (final g in exploreCategoryGroups) ...[
              VText(g.title, variant: T.bodyMediumStrong, color: c.textSecondary),
              spread([
                for (final it in g.items)
                  CategoryTile(label: it.label, object: it.object, surface: it.surface, onPress: toResults),
              ]),
            ],
          ]),
          block([
            SectionHeader(title: 'Your shelves', showSubtitle: false, onArrowPress: toCategories),
            spread([
              for (final s in shelves)
                CollectionTile(label: s.label, more: s.more, images: s.images, surface: s.surface, onPress: toResults),
            ]),
          ]),
          block(const [Align(alignment: Alignment.centerLeft, child: TrustCard())], bottom: 140 - 83),
        ]),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => VScroll(
        horizontal: true,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: gapped(12, children, horizontal: true)),
      );
}

// Figma: "Categories · hub" (15:399) — pushed from Explore; own back arrow + Tab Bar at the bottom.
import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final chrome = Chrome.of(context);
    void toResults() => nav.go(S.searchResults);

    Widget spread(List<Widget> children) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        );
    Widget block(double top, List<Widget> children) => Padding(
          padding: EdgeInsets.only(top: top, left: 24, right: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(14, children)),
        );

    return ScreenFrame(
      statusBar: StatusBarStyle.dark,
      homeIndicator: false,
      child: Stack(fit: StackFit.expand, children: [
        VScroll(
          padding: EdgeInsets.only(top: chrome.top, bottom: chrome.tabBar + 57),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Tap(
                    semanticLabel: 'Back',
                    button: true,
                    hitSlop: 10,
                    onPress: nav.back,
                    child: VIcon('arrow-left', size: 22, color: c.iconPrimary),
                  ),
                  const SizedBox(width: 16),
                  const VText('All categories', variant: T.titleLarge),
                ]),
                const SizedBox(height: 16),
                VSearchBar(type: SearchBarType.home, onPress: toResults),
              ]),
            ),
            block(24, [
              SectionHeader(title: 'Shop by moment', subtitle: "Start from the plan, we'll find the gear", onArrowPress: toResults),
              Column(children: gapped(12, [
                for (final row in [moments.sublist(0, 2), moments.sublist(2)])
                  spread([for (final m in row) MomentCard(theme: m, width: 171, onPress: toResults)]),
              ])),
            ]),
            block(36, [
              SectionHeader(title: 'Shop by category', subtitle: '2,400+ re-verified listings in Bengaluru', onArrowPress: toResults),
              for (final g in hubCategoryGroups) ...[
                VText(g.title, variant: T.bodyMediumStrong, color: c.textSecondary),
                spread([
                  for (final it in g.items)
                    CategoryTile(label: it.label, object: it.object, surface: it.surface, onPress: toResults),
                ]),
              ],
            ]),
            block(36, [
              SectionHeader(title: 'Collections near you', subtitle: 'Hand-picked bundles of real listings', onArrowPress: toResults),
              for (final row in collections)
                spread([
                  for (final s in row)
                    CollectionTile(label: s.label, more: s.more, images: s.images, surface: s.surface, onPress: toResults),
                ]),
            ]),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: VTabBar(
            mode: TabBarMode.buying,
            active: TabId.explore,
            badges: const {TabId.bids: true},
            showHomeIndicator: kFakeChrome,
            onTabPress: nav.goTab,
          ),
        ),
      ]),
    );
  }
}

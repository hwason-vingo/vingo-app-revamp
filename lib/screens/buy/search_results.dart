// Figma: "Search · results" (15:597) — results list with filter chips, floating sort pill and Tab Bar.
import 'package:flutter/widgets.dart';

import '../../app/chrome.dart';
import '../../app/nav.dart';
import '../../app/types.dart';
import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/theme.dart';
import 'data.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});
  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final List<String> _selected = ['Auctions'];
  final Map<String, bool> _saved = {};

  void _toggle(String label) =>
      setState(() => _selected.contains(label) ? _selected.remove(label) : _selected.add(label));

  @override
  Widget build(BuildContext context) {
    final nav = Nav.of(context);
    final c = context.colors;
    final chrome = Chrome.of(context);
    void goProduct() => nav.go(S.product);

    return ScreenFrame(
      statusBar: StatusBarStyle.dark,
      homeIndicator: false,
      child: Stack(fit: StackFit.expand, children: [
        VScroll(
          padding: EdgeInsets.only(top: chrome.top, bottom: chrome.tabBar + 100),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 16, left: 24, right: 24),
              child: VSearchBar(type: SearchBarType.results, onPress: nav.back),
            ),
            DecoratedBox(
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.borderSubtle))),
              child: VScroll(
                horizontal: true,
                padding: const EdgeInsets.only(left: 24, right: 24, bottom: 14),
                child: Row(
                  children: gapped(8, [
                    for (final chip in searchChips)
                      VChip(label: chip, selected: _selected.contains(chip), onPress: () => _toggle(chip)),
                  ], horizontal: true),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16, left: 24, right: 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: gapped(24, [
                VText('184 iPhones near you · ending soonest first', variant: T.bodySmall, color: c.textSecondary),
                ListingCard(
                  size: ListingCardSize.full,
                  type: ListingType.auction,
                  image: Photo.phone,
                  title: 'iPhone 15 Pro, 256 GB',
                  meta: 'Like new · battery 96% · Indiranagar, 3 km',
                  price: '₹56,500',
                  priceNote: 'current bid · 11 bids',
                  countdown: '38m',
                  rating: '4.92 (52)',
                  saved: _saved['a'] ?? false,
                  onToggleSave: () => setState(() => _saved['a'] = !(_saved['a'] ?? false)),
                  width: double.infinity,
                  onPress: goProduct,
                ),
                ListingCard(
                  size: ListingCardSize.full,
                  type: ListingType.buyNow,
                  image: Photo.phone,
                  title: 'iPhone 15, 128 GB, blue',
                  meta: 'Excellent · with box · HSR Layout, 6 km',
                  price: '₹49,900',
                  priceNote: 'Buy now · 31% below new',
                  rating: '4.92 (52)',
                  saved: _saved['b'] ?? false,
                  onToggleSave: () => setState(() => _saved['b'] = !(_saved['b'] ?? false)),
                  width: double.infinity,
                  onPress: goProduct,
                ),
              ])),
            ),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: chrome.tabBar + 24,
          child: Center(
            child: Container(
              padding: const EdgeInsets.only(left: 18, right: 20, top: 13, bottom: 13),
              decoration: BoxDecoration(
                color: c.bgInverse,
                borderRadius: BorderRadius.circular(999),
                boxShadow: shadow(Elevation.floating),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                VIcon('swap', size: 18, color: c.iconInverse),
                const SizedBox(width: 8),
                VText('Sort: ending soonest', variant: T.labelButtonSmall, color: c.textInverse),
              ]),
            ),
          ),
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

import 'package:flutter/widgets.dart';

import 'category_data.dart';
import '../shell/bottom_nav.dart' show NavTab;
import 'live_pets.dart';
import 'quick_chips.dart' show ChipFilter;
import 'results_page.dart';

/// `?page=` deep links for the category screens (QA screenshots):
///   category-results                 Gaming › Consoles (§05 mock)
///   `category-results-<n>`           category n (1 = Electronics … 17 = Beauty), first sub-category
///   `category-results-<n>-<s>`       category n, sub-category s (0-based)
///   search / `search-<q>`             search screen (empty, or with query q, e.g. search-kitten)
///   pets-search                       Search · "puppy" · Live pets card (2471:225)
///   pets-consent                      same, with the consent sheet open (2471:315)
///   live-pets                         live pets listing (after "Yes, I agree")
///
/// Quick chips (light 2682:7957 · dark 2738:53163):
///   search-sony                       Search · "Sony" · no filters (2684:1039)
///   search-sony-hint                  first search after release: one-time hint (2684:737)
///   search-sony-bill                  Bill on (2684:1334)
///   search-sony-bill-warranty         Bill + Warranty on (2684:1539)
///   search-sony-scrolled              Bill on, scrolled 170: chips pinned (2684:1713)
///   search-sony-empty                 Warranty + max ₹2,000: nothing matches (2684:1917)
///   search-sony-sheet                 filter sheet from Search (2685:8914)
///   results-watches-analog            Watches › Analog · no filters
///   results-watches-analog-original   Original on
///   results-watches-analog-scrolled   Original on, scrolled: header + chips pinned
///   results-watches-sheet             filter sheet from Watches (2685:8981)
///   results-consoles                  Gaming › Consoles opened from Explore
///   results-consoles-box              Box on
final Map<String, Widget Function(BuildContext)> categoryDebugPages = {
  'search': (_) => const SearchPage(),
  for (final q in const ['puppy', 'kitten', 'parrot', 'dog', 'cat']) 'search-$q': (_) => SearchPage(query: q),
  'pets-search': (_) => const SearchPage(query: 'puppy'),
  'pets-consent': (_) => const _ConsentDemo(),
  'live-pets': (_) => const LivePetsPage(),
  'search-sony': (_) => const SearchPage(query: 'Sony', hint: false),
  'search-sony-hint': (_) => const SearchPage(query: 'Sony', hint: true),
  'search-sony-bill': (_) => SearchPage(query: 'Sony', hint: false, chips: ChipFilter(facts: {Fact.bill})),
  'search-sony-bill-warranty': (_) => SearchPage(query: 'Sony', hint: false, chips: ChipFilter(facts: {Fact.bill, Fact.warranty})),
  'search-sony-scrolled': (_) => SearchPage(query: 'Sony', hint: false, chips: ChipFilter(facts: {Fact.bill}), scroll: 170),
  'search-sony-empty': (_) => SearchPage(query: 'Sony', hint: false, chips: ChipFilter(facts: {Fact.warranty}, max: 2000)),
  'search-sony-sheet': (_) =>
      SearchPage(query: 'Sony', hint: false, chips: ChipFilter(facts: {Fact.bill, Fact.warranty}, min: 5000), openSheet: true),
  'results-watches-analog': (_) => CategoryResultsPage(category: categoryNamed('Watches')!, sub: 0),
  'results-watches-analog-original': (_) => CategoryResultsPage(category: categoryNamed('Watches')!, sub: 0, chips: ChipFilter(facts: {Fact.original})),
  'results-watches-analog-scrolled': (_) =>
      CategoryResultsPage(category: categoryNamed('Watches')!, sub: 0, chips: ChipFilter(facts: {Fact.original}), scroll: 170),
  'results-watches-sheet': (_) =>
      CategoryResultsPage(category: categoryNamed('Watches')!, sub: 0, chips: ChipFilter(facts: {Fact.original}), openSheet: true),
  'results-consoles': (_) => CategoryResultsPage(category: categoryNamed('Gaming')!, sub: 0, nav: NavTab.explore),
  'results-consoles-box': (_) =>
      CategoryResultsPage(category: categoryNamed('Gaming')!, sub: 0, nav: NavTab.explore, chips: ChipFilter(facts: {Fact.box})),
  'category-results': (_) => CategoryResultsPage(category: categoryNamed('Gaming')!, sub: 0),
  for (var n = 1; n <= kCategoryDefs.length; n++) ...{
    'category-results-$n': (_) => CategoryResultsPage(category: kCategoryDefs[n - 1], sub: 0),
    for (var s = 0; s < kCategoryDefs[n - 1].subs.length; s++)
      'category-results-$n-$s': (_) => CategoryResultsPage(category: kCategoryDefs[n - 1], sub: s),
  },
};

class _ConsentDemo extends StatefulWidget {
  const _ConsentDemo();
  @override
  State<_ConsentDemo> createState() => _ConsentDemoState();
}

class _ConsentDemoState extends State<_ConsentDemo> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => openLivePets(context));
  }

  @override
  Widget build(BuildContext context) => const SearchPage(query: 'puppy');
}

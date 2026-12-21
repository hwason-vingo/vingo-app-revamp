import 'package:flutter/widgets.dart';

import 'category_data.dart';
import 'live_pets.dart';
import 'results_page.dart';

/// `?page=` deep links for the category screens (QA screenshots):
///   category-results                 Gaming › Consoles (§05 mock)
///   `category-results-<n>`           category n (1 = Electronics … 17 = Beauty), first sub-category
///   `category-results-<n>-<s>`       category n, sub-category s (0-based)
///   search / `search-<q>`             search screen (empty, or with query q, e.g. search-kitten)
///   pets-search                       Search · "puppy" · Live pets card (2471:225)
///   pets-consent                      same, with the consent sheet open (2471:315)
///   live-pets                         live pets listing (after "Yes, I agree")
final Map<String, Widget Function(BuildContext)> categoryDebugPages = {
  'search': (_) => const SearchPage(),
  for (final q in const ['puppy', 'kitten', 'parrot', 'dog', 'cat']) 'search-$q': (_) => SearchPage(query: q),
  'pets-search': (_) => const SearchPage(query: 'puppy'),
  'pets-consent': (_) => const _ConsentDemo(),
  'live-pets': (_) => const LivePetsPage(),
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

import 'package:flutter/widgets.dart';

import 'category_data.dart';
import 'results_page.dart';

/// `?page=` deep links for the category screens (QA screenshots):
///   category-results                 Gaming › Consoles (§05 mock)
///   `category-results-<n>`           category n (1 = Electronics … 17 = Beauty), first sub-category
///   `category-results-<n>-<s>`       category n, sub-category s (0-based)
final Map<String, Widget Function(BuildContext)> categoryDebugPages = {
  'category-results': (_) => CategoryResultsPage(category: categoryNamed('Gaming')!, sub: 0),
  for (var n = 1; n <= kCategoryDefs.length; n++) ...{
    'category-results-$n': (_) => CategoryResultsPage(category: kCategoryDefs[n - 1], sub: 0),
    for (var s = 0; s < kCategoryDefs[n - 1].subs.length; s++)
      'category-results-$n-$s': (_) => CategoryResultsPage(category: kCategoryDefs[n - 1], sub: s),
  },
};

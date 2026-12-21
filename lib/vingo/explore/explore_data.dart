/// Explore tab data — Figma "Dev handoff · Explore" (2308:206). Colours are the Category theme
/// tokens (`Explore/header/fill`, `wash`, `sub-tile/from|to` alias `Category/theme|tint`), so the
/// categories, sub-categories and art come straight from `kCategoryDefs`.
library;

import '../category/category_data.dart';

const kExploreAssets = 'assets/vingo/explore';

/// Explore/* dimension tokens (§01 Foundations), in the 402 × 874 frame.
abstract final class XD {
  static const headerHeight = 280.0; // Explore/header/height
  static const searchTop = 56.0, searchHeight = 58.0; // header/search-top · Home/Search bar
  static const tabsTop = 128.0, tabHeight = 28.0, tabGap = 8.0, tabPadX = 12.0; // search + 14
  static const posterTop = 176.0, posterW = 306.0, posterH = 420.0, posterRadius = 28.0; // tabs + 20
  static const trackInset = 16.0, trackGap = 10.0;
  static const posterPad = 20.0, tagRow = 266.0, tagGap = 6.0, glassPadX = 12.0, glassPadY = 6.0;
  static const sectionGap = 20.0, titleGap = 12.0; // Explore/section/top-gap · title-gap
  static const tile = 86.0, tileRadius = 24.0, tileGap = 8.0, art = 120.0, artX = -17.0, artY = -14.0;

  /// One poster slot on the track (poster + gap): the paging step.
  static const step = posterW + trackGap;
}

/// Poster photo (§06 assets) and its focal x (0 = left edge, 1 = right edge of the 1280 × 1024 photo).
const _posters = <String, (String, double)>{
  'Gaming': ('gaming', 0.5),
  'Watches': ('watches', 0.5),
  'Electronics': ('electronics', 1),
  'Collectibles': ('collectibles', 0.5),
  'Photography': ('photography', 0.75),
  'Music': ('music', 0.55),
  'Kids & Baby': ('kids', 0.75),
  'Art & Handmade': ('art', 0.85),
  'Pets': ('pets', 0.85),
  'Gardening': ('gardening', 0.5),
};

extension ExplorePoster on CategoryDef {
  String get posterAsset => '$kExploreAssets/poster/${_posters[name]!.$1}.jpg';
  double get posterFocalX => _posters[name]!.$2;
}

/// The 10 browsable categories in Home tab order (More Finds is not on Explore).
List<CategoryDef> get kExploreCategories => kCategoryDefs;

/// Default tab on first open = most live listings (Collectibles in the mocks); remembered per session.
int exploreSessionIndex = 3;

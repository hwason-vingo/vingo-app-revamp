/// Explore tab data — Figma "Dev handoff · Explore" (2308:206). Colours are the Category theme
/// tokens (`Explore/header/fill`, `wash`, `sub-tile/from|to` alias `Category/theme|tint`), so the
/// categories, sub-categories and art come straight from `kCategoryDefs`.
library;

import 'package:flutter/widgets.dart';

import '../category/category_data.dart';
import '../theme.dart';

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

/// Poster photo = the category's campaign banner (§06 assets); its focal x lives on [CategoryDef].
extension ExplorePoster on CategoryDef {
  String get posterAsset => banners.first.asset;
}

/// The 17 browsable categories in Home tab order (More Finds is not on Explore).
List<CategoryDef> get kExploreCategories => kCategoryDefs;

/// Default tab on first open = most live listings (Collectibles in the mocks); remembered per session.
int exploreSessionIndex = 1;

/// Explore colours that are not category colours. Light values are the ones the light handoff
/// uses; dark values follow the dark Explore handoff (2710:9721 · §01 Foundations).
abstract final class XC {
  /// Explore/Tab fill: white 100 % / 50 % in light; Home/header/pill selected / default
  /// (white 20 % / 10 %) in dark.
  static Color tabFill(bool selected) => VTheme.pick(
    VC.white.withValues(alpha: selected ? 1 : 0.5),
    const Color(0xFFFFFFFF).withValues(alpha: selected ? 0.2 : 0.1),
  );

  /// Selected tab stroke in dark (header/pill/selected/border, white 32 %).
  static const tabStroke = Color(0x52FFFFFF);

  /// Rim stroke on posters and sub-tiles in dark: the family rim at 95 %.
  static Color rim(CatColors c) => c.rim.withValues(alpha: 0.95);
}

/// All copy and demo content for the home feed (Figma mock 936:1181 "For You" and 936:1482
/// "Gaming"). [homeContentFor] picks the per-category variant.
library;

import 'package:flutter/widgets.dart';

import 'home_style.dart';
import 'rail_card.dart';

// ── Models ───────────────────────────────────────────────────────────────

enum BannerKind { plum, forest, imageOnly }

class BannerData {
  const BannerData({required this.kind, required this.photo, this.eyebrow = '', this.title = '', this.body, this.cta = ''});
  final BannerKind kind;
  final String photo, eyebrow, title, cta;
  final String? body;
}

class Product {
  const Product({
    required this.title,
    required this.photo,
    required this.price,
    required this.was,
    required this.save,
    required this.condition,
  });
  final String title, photo, price, was, save;
  final Condition condition;

  /// "% off" pill on the grid card, worked out from the two prices (25 % for ₹22,000 / ₹29,500).
  String get offLabel {
    double v(String s) => double.parse(s.replaceAll(RegExp(r'[^0-9]'), ''));
    return '${(100 * (1 - v(price) / v(was))).round()}% off';
  }
}

class RecentItem {
  const RecentItem(this.name, this.photo, this.price, this.discount, this.condition);
  final String name, photo, price, discount;
  final Condition condition;
}

class CategoryShortcut {
  const CategoryShortcut(this.label, this.asset, this.circle);
  final String label, asset;
  final Color circle;
}

class CollectionData {
  const CollectionData(this.title, this.more, this.thumbs);
  final String title, more;
  final List<String> thumbs;
}

class CollectorTileData {
  const CollectorTileData(this.photo, this.initial, this.top, this.bottom);
  final String photo, initial;
  final Color top, bottom; // collector-box/tile/<tint>/top · bottom
}

class SoldItem {
  const SoldItem(this.name, this.photo, this.price);
  final String name, photo, price;
}

class SellCategory {
  const SellCategory(this.label, this.asset, this.tint);
  final String label, asset;
  final Color tint;
}

/// One "Because you viewed …" rail (Home/Section · Because you viewed 2056:3729).
class RailData {
  const RailData(this.title, this.items);
  final String title;
  final List<RailItem> items;
}

class HomeContent {
  const HomeContent({required this.rails, required this.pickedSubtitle, required this.picked});

  /// The two rails at the top of the feed (19 Dec: they replace the Picked for you grid).
  final List<RailData> rails;

  /// Picked for you grid — kept for the alternative layout, not shown in the feed.
  final String pickedSubtitle;
  final List<Product> picked;
}

// ── Copy ─────────────────────────────────────────────────────────────────

abstract final class HomeCopy {
  static const pickedTitle = 'Picked for you';
  static const browseTitle = 'Browse categories';
  static const recentTitle = 'Recently viewed';
  static const seeAll = 'See all';
  static const sellBannerTitle = 'Got gadgets lying around?';
  static const sellBannerSubtitle = 'Instant price. Free pickup.';
  static const sellBannerCta = 'Get a price';
  static const collectorTitle = 'Collector boxes';
  static const collectorSubtitle = 'From 4 sellers you follow';
  static const collectorMore = '•••';
  static const soldTitle = 'Sold near you this week';
  static const soldSubtitle = 'What your stuff could fetch';
  static const soldCta = 'Sell yours too';
  static const soldPill = 'SOLD';
  static const sellCatTitle = 'What do you want to sell?';
  static const sellCatSubtitle = 'Tap one, we’ll guide you';
  static const sellCatLink = 'Something else';
}

// ── Banner carousel (same for every category; Figma 929:912, 5 pager dots) ──

const kBanners = [
  BannerData(
    kind: BannerKind.plum,
    photo: HA.bannerHow,
    eyebrow: 'How Vingo works',
    title: 'Pre-owned tech, checked by Vingo first',
    cta: 'See how it works',
  ),
  BannerData(
    kind: BannerKind.forest,
    photo: HA.bannerBid,
    eyebrow: 'Bid smarter',
    title: 'Set a max. We bid for you.',
    body: 'Win it for less than retail.',
    cta: 'How bidding works',
  ),
  BannerData(
    kind: BannerKind.plum,
    photo: HA.bannerSell,
    eyebrow: 'Sell on Vingo',
    title: 'Your old. Their new.',
    cta: 'Sell in 2 minutes',
  ),
];

// ── Products ─────────────────────────────────────────────────────────────

abstract final class _P {
  static const speakers = Product(
    title: 'Avant 906i speakers',
    photo: HA.speakers,
    price: '₹22,000',
    was: '₹29,500',
    save: 'Save ₹7,500',
    condition: Condition.likeNew,
  );
  static const watchS9 = Product(
    title: 'Apple Watch Series 9',
    photo: HA.watchS9,
    price: '₹30,000',
    was: '₹51,900',
    save: 'Save ₹21,900',
    condition: Condition.likeNew,
  );
  static const galaxy = Product(
    title: 'Galaxy Watch 6 Classic',
    photo: HA.galaxyWatch,
    price: '₹7,500',
    was: '₹20,300',
    save: 'Save ₹12,800',
    condition: Condition.good,
  );
  static const casio = Product(
    title: 'Casio Edifice chrono',
    photo: HA.casio,
    price: '₹4,199',
    was: '₹8,100',
    save: 'Save ₹3,901',
    condition: Condition.fair,
  );
  static const ps5 = Product(
    title: 'PS5 Disc Edition',
    photo: HA.ps5,
    price: '₹36,500',
    was: '₹54,990',
    save: 'Save ₹18,490',
    condition: Condition.likeNew,
  );
  static const nintendoSwitch = Product(
    title: 'Nintendo Switch with dock',
    photo: HA.nintendoSwitch,
    price: '₹24,000',
    was: '₹27,900',
    save: 'Save ₹3,900',
    condition: Condition.good,
  );
  static const guitar = Product(
    title: 'Acoustic cutaway guitar',
    photo: HA.guitar,
    price: '₹6,500',
    was: '₹11,990',
    save: 'Save ₹5,490',
    condition: Condition.good,
  );
  static const lens = Product(
    title: 'Telephoto zoom lens',
    photo: HA.lens,
    price: '₹62,000',
    was: '₹1,09,000',
    save: 'Save ₹47,000',
    condition: Condition.good,
  );
  static const roadRunner = Product(
    title: 'Hot Wheels ’70 Road Runner',
    photo: HA.diecast,
    price: '₹450',
    was: '₹699',
    save: 'Save ₹249',
    condition: Condition.sealed,
  );
  static const datsun = Product(
    title: 'Hot Wheels Datsun 240Z',
    photo: HA.datsun,
    price: '₹550',
    was: '₹799',
    save: 'Save ₹249',
    condition: Condition.sealed,
  );
}

// ── Rail cards (Figma 04b · Home/Rail card 2056:3708) ────────────────────
// Seller names are the handoff's placeholders (Aditi, Rohan, Meera, Kabir).

abstract final class _R {
  static const watchS9 = RailItem(name: 'Apple Watch Series 9', photo: HA.watchS9, seller: 'Aditi', condition: 'Like new', price: '₹30,000', was: '₹51,900');
  static const watchS9Wished = RailItem(name: 'Apple Watch Series 9', photo: HA.watchS9, seller: 'Aditi', condition: 'Like new', price: '₹30,000', was: '₹51,900', likes: 2, wishlisted: true);
  static const galaxyWished = RailItem(name: 'Galaxy Watch 6 Classic', photo: HA.galaxyWatch, seller: 'Rohan', condition: 'Good', price: '₹7,500', was: '₹20,300', likes: 2, wishlisted: true);
  static const galaxy = RailItem(name: 'Galaxy Watch 6 Classic', photo: HA.galaxyWatch, seller: 'Rohan', condition: 'Good', price: '₹7,500', was: '₹20,300');
  static const casio = RailItem(name: 'Casio Edifice chrono', photo: HA.casio, seller: 'Meera', condition: 'Fair', price: '₹4,199', was: '₹8,100');
  static const speakers = RailItem(name: 'Avant 906i speakers', photo: HA.speakers, seller: 'Kabir', condition: 'Like new', price: '₹22,000', was: '₹29,500');
  static const ps5 = RailItem(name: 'PS5 Disc Edition', photo: HA.ps5, seller: 'Rohan', condition: 'Like new', price: '₹36,500', was: '₹54,990');
  static const nintendoSwitch = RailItem(name: 'Nintendo Switch with dock', photo: HA.nintendoSwitch, seller: 'Kabir', condition: 'Good', price: '₹24,000', was: '₹27,900', likes: 2, wishlisted: true);
  static const guitar = RailItem(name: 'Acoustic cutaway guitar', photo: HA.guitar, seller: 'Meera', condition: 'Good', price: '₹6,500', was: '₹11,990');
  static const lens = RailItem(name: 'Telephoto zoom lens', photo: HA.lens, seller: 'Aditi', condition: 'Good', price: '₹62,000', was: '₹1,09,000');
  static const roadRunner = RailItem(name: 'Hot Wheels ’70 Road Runner', photo: HA.diecast, seller: 'Kabir', condition: 'Sealed', price: '₹450', was: '₹699');
  static const datsun = RailItem(name: 'Hot Wheels Datsun 240Z', photo: HA.datsun, seller: 'Meera', condition: 'Sealed', price: '₹550', was: '₹799', likes: 2, wishlisted: true, drop: true);
}

/// Mock rails (936:1181 / 936:1482): watches first, then speakers.
const _watchRail = RailData('Because you viewed Apple Watch Series 9', [_R.watchS9, _R.galaxyWished, _R.casio]);
const _speakerRail = RailData('Because you viewed Avant 906i speakers', [_R.speakers, _R.watchS9Wished, _R.casio]);

const _forYou = HomeContent(
  rails: [_watchRail, _speakerRail],
  pickedSubtitle: 'Because you looked at speakers & watches',
  picked: [_P.speakers, _P.watchS9, _P.galaxy, _P.casio],
);

/// Per-category feed. For You and Gaming follow their mocks (Figma 936:1181 / 936:1482 — the
/// Gaming mock keeps the For You body, only the header theme changes). Other tabs lead with a
/// rail for something we have a real photo of in that category, then one of the mock rails.
HomeContent homeContentFor(String category) => switch (category) {
  'Watches' => const HomeContent(
    rails: [_watchRail, RailData('Because you viewed Galaxy Watch 6 Classic', [_R.galaxy, _R.watchS9Wished, _R.casio])],
    pickedSubtitle: 'Because you looked at watches',
    picked: [_P.watchS9, _P.galaxy, _P.casio, _P.speakers],
  ),
  'Electronics' => const HomeContent(
    rails: [RailData('Because you viewed PS5 Disc Edition', [_R.ps5, _R.nintendoSwitch, _R.speakers]), _speakerRail],
    pickedSubtitle: 'Because you looked at consoles & speakers',
    picked: [_P.ps5, _P.nintendoSwitch, _P.speakers, _P.watchS9],
  ),
  'Collectibles' => const HomeContent(
    rails: [RailData('Because you viewed Hot Wheels ’70 Road Runner', [_R.roadRunner, _R.datsun, _R.casio]), _watchRail],
    pickedSubtitle: 'Because you looked at die-cast cars',
    picked: [_P.roadRunner, _P.datsun, _P.casio, _P.guitar],
  ),
  'Cameras' => const HomeContent(
    rails: [RailData('Because you viewed Telephoto zoom lens', [_R.lens, _R.watchS9Wished, _R.casio]), _watchRail],
    pickedSubtitle: 'Because you looked at lenses & watches',
    picked: [_P.lens, _P.watchS9, _P.galaxy, _P.casio],
  ),
  'Audio' => const HomeContent(
    rails: [_speakerRail, RailData('Because you viewed Acoustic cutaway guitar', [_R.guitar, _R.speakers, _R.casio])],
    pickedSubtitle: 'Because you looked at speakers',
    picked: [_P.speakers, _P.guitar, _P.watchS9, _P.galaxy],
  ),
  'Music' => const HomeContent(
    rails: [RailData('Because you viewed Acoustic cutaway guitar', [_R.guitar, _R.speakers, _R.casio]), _speakerRail],
    pickedSubtitle: 'Because you looked at guitars & speakers',
    picked: [_P.guitar, _P.speakers, _P.watchS9, _P.casio],
  ),
  _ => _forYou,
};

// ── Browse categories (Figma 932:1032) ───────────────────────────────────

/// A getter, so the circles read the light or dark palette (VTheme).
List<CategoryShortcut> get kCategoryShortcuts => [
  CategoryShortcut('Phones', HA.phones3d, HC.forYouTint),
  CategoryShortcut('Watches', HA.watches3d, HC.forYouTint),
  CategoryShortcut('Gaming', HA.gaming3d, HC.forYouTint),
  CategoryShortcut('Audio', HA.audio3d, HC.forYouTint),
  CategoryShortcut('Cameras', HA.cameras3d, HC.forYouTint),
  CategoryShortcut('Laptops', HA.laptops3d, HC.forYouTint),
  CategoryShortcut('Sneakers', HA.sneakers3d, HC.sneakersCircle), // dark: category/circle/sneakers (night/200)
  CategoryShortcut('Music', HA.music3d, HC.forYouTint),
];

const kCollections = [
  CollectionData('Retro gaming', '+14 more', [HA.lens, HA.casio]),
  CollectionData('Desk setup', '+9 more', [HA.lens, HA.casio]),
  CollectionData('Film cameras', '+6 more', [HA.lens, HA.casio]),
  CollectionData('Watch rotation', '+21 more', [HA.lens, HA.casio]),
];

// ── Recently viewed (Figma 981:2050, Layout=Cards) ───────────────────────

const kRecent = [
  RecentItem('Apple Watch Series 9', HA.watchS9, '₹30,000', '42% off', Condition.likeNew),
  RecentItem('Avant 906i speakers', HA.speakers, '₹22,000', '25% off', Condition.likeNew),
  RecentItem('Nintendo Switch with dock', HA.nintendoSwitch, '₹24,000', '14% off', Condition.good),
  RecentItem('Casio Edifice chrono', HA.casio, '₹4,199', '48% off', Condition.fair),
];

// Recently viewed as rail cards (no Trending tab), same card as every other rail.
const kRecentRail = [
  RailItem(name: 'Apple Watch Series 9', photo: HA.watchS9, seller: 'Aditi', condition: 'Like new', price: '₹30,000', was: '₹51,900', trending: false),
  RailItem(name: 'Avant 906i speakers', photo: HA.speakers, seller: 'Kabir', condition: 'Like new', price: '₹22,000', was: '₹29,500', trending: false),
  RailItem(name: 'Galaxy Watch 6 Classic', photo: HA.galaxyWatch, seller: 'Rohan', condition: 'Good', price: '₹7,500', was: '₹20,300', likes: 2, wishlisted: true, trending: false),
  RailItem(name: 'Casio Edifice chrono', photo: HA.casio, seller: 'Meera', condition: 'Fair', price: '₹4,199', was: '₹8,100', trending: false),
];

// ── Collector boxes (Figma 984:2044) ─────────────────────────────────────

const kCollectorTiles = [
  CollectorTileData(HA.watchS9, 'A', Color(0xFF31A7FE), Color(0xFF2889D0)), // blue
  CollectorTileData(HA.ps5, 'R', Color(0xFF0ACE82), Color(0xFF08A96B)), // green
  CollectorTileData(HA.diecast, 'M', Color(0xFFFB8BC9), Color(0xFFCE72A5)), // pink
  CollectorTileData(HA.speakers, 'K', Color(0xFFFFDA2A), Color(0xFFD1B322)), // yellow
];

// ── Sold near you (Figma 983:2005) ───────────────────────────────────────

const kSold = [
  SoldItem('Speakers', HA.speakers, '₹8,400'),
  SoldItem('PS4 Slim', HA.ps4, '₹14,500'),
  SoldItem('Watch S9', HA.watchS9, '₹21,000'),
  SoldItem('Guitar', HA.guitar, '₹5,200'),
];

// ── Sell categories (Figma 994:2361) ─────────────────────────────────────

/// A getter, so the tiles read the light or dark palette (VTheme).
List<SellCategory> get kSellCategories => [
  SellCategory('Phone', HA.phones3d, HC.forYouTint),
  SellCategory('Watch', HA.watches3d, HC.forYouTint),
  SellCategory('Laptop', HA.laptops3d, HC.forYouTint),
  SellCategory('Console', HA.gaming3d, HC.forYouTint),
  SellCategory('Audio', HA.audio3d, HC.forYouTint),
  SellCategory('Camera', HA.cameras3d, HC.forYouTint),
];

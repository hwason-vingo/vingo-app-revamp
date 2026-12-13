/// All copy and demo content for the home feed (Figma mock 936:1181 "For You" and 936:1482
/// "Gaming"). [homeContentFor] picks the per-category variant.
library;

import 'package:flutter/widgets.dart';

import 'home_style.dart';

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
    required this.meta,
    required this.condition,
  });
  final String title, photo, price, was, save, meta;
  final Condition condition;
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

class HomeContent {
  const HomeContent({required this.pickedSubtitle, required this.picked});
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
    photo: HA.bannerPlum,
    eyebrow: 'How Vingo works',
    title: 'Pre-owned tech, checked by Vingo first',
    cta: 'See how it works',
  ),
  BannerData(kind: BannerKind.imageOnly, photo: HA.bannerImageOnly),
  BannerData(
    kind: BannerKind.forest,
    photo: HA.bannerForest,
    eyebrow: 'Bid smarter',
    title: 'Set a max. We bid for you.',
    body: 'Win it for less than retail.',
    cta: 'How bidding works',
  ),
  // The handoff shows 5 dots but only 3 creatives; two more education cards in the same types.
  BannerData(
    kind: BannerKind.plum,
    photo: HA.guitar,
    eyebrow: 'Sell on Vingo',
    title: 'Name your price. We pick it up.',
    cta: 'Get a price',
  ),
  BannerData(
    kind: BannerKind.forest,
    photo: HA.casio,
    eyebrow: 'Delivered tomorrow',
    title: 'Re-verified, packed, at your door',
    body: 'Free returns if it isn’t as described.',
    cta: 'Learn more',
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
    meta: '★ 4.8 · Near you',
    condition: Condition.likeNew,
  );
  static const watchS9 = Product(
    title: 'Apple Watch Series 9',
    photo: HA.watchS9,
    price: '₹30,000',
    was: '₹51,900',
    save: 'Save ₹21,900',
    meta: '★ 4.9 · Near you',
    condition: Condition.likeNew,
  );
  static const galaxy = Product(
    title: 'Galaxy Watch 6 Classic',
    photo: HA.galaxyWatch,
    price: '₹7,500',
    was: '₹20,300',
    save: 'Save ₹12,800',
    meta: '★ 4.7 · Near you',
    condition: Condition.good,
  );
  static const casio = Product(
    title: 'Casio Edifice chrono',
    photo: HA.casio,
    price: '₹4,199',
    was: '₹8,100',
    save: 'Save ₹3,901',
    meta: '★ 4.8 · 2 km',
    condition: Condition.fair,
  );
  static const ps5 = Product(
    title: 'PS5 Disc Edition',
    photo: HA.ps5,
    price: '₹36,500',
    was: '₹54,990',
    save: 'Save ₹18,490',
    meta: '★ 4.9 · 3 km',
    condition: Condition.likeNew,
  );
  static const nintendoSwitch = Product(
    title: 'Nintendo Switch with dock',
    photo: HA.nintendoSwitch,
    price: '₹24,000',
    was: '₹27,900',
    save: 'Save ₹3,900',
    meta: '★ 4.6 · Near you',
    condition: Condition.good,
  );
  static const guitar = Product(
    title: 'Acoustic cutaway guitar',
    photo: HA.guitar,
    price: '₹6,500',
    was: '₹11,990',
    save: 'Save ₹5,490',
    meta: '★ 4.7 · 4 km',
    condition: Condition.good,
  );
  static const lens = Product(
    title: 'Telephoto zoom lens',
    photo: HA.lens,
    price: '₹62,000',
    was: '₹1,09,000',
    save: 'Save ₹47,000',
    meta: '★ 4.8 · 6 km',
    condition: Condition.good,
  );
  static const roadRunner = Product(
    title: 'Hot Wheels ’70 Road Runner',
    photo: HA.diecast,
    price: '₹450',
    was: '₹699',
    save: 'Save ₹249',
    meta: '★ 5.0 · Near you',
    condition: Condition.sealed,
  );
  static const datsun = Product(
    title: 'Hot Wheels Datsun 240Z',
    photo: HA.datsun,
    price: '₹550',
    was: '₹799',
    save: 'Save ₹249',
    meta: '★ 4.9 · 2 km',
    condition: Condition.sealed,
  );
}

const _forYou = HomeContent(
  pickedSubtitle: 'Because you looked at speakers & watches',
  picked: [_P.speakers, _P.watchS9, _P.galaxy, _P.casio],
);

/// Per-category feed. For You and Gaming follow their mocks (Figma 936:1181 / 936:1482 — the
/// Gaming mock keeps the For You body). Other tabs lead "Picked for you" with items we have real
/// photos for; tabs without matching photos keep the For You picks.
HomeContent homeContentFor(String category) => switch (category) {
  'Gaming' => const HomeContent(
    pickedSubtitle: 'Because you looked at consoles',
    picked: [_P.ps5, _P.nintendoSwitch, _P.speakers, _P.watchS9],
  ),
  'Watches' => const HomeContent(
    pickedSubtitle: 'Because you looked at watches',
    picked: [_P.watchS9, _P.galaxy, _P.casio, _P.speakers],
  ),
  'Electronics' => const HomeContent(
    pickedSubtitle: 'Because you looked at consoles & speakers',
    picked: [_P.ps5, _P.nintendoSwitch, _P.speakers, _P.watchS9],
  ),
  'Collectibles' => const HomeContent(
    pickedSubtitle: 'Because you looked at die-cast cars',
    picked: [_P.roadRunner, _P.datsun, _P.casio, _P.guitar],
  ),
  'Cameras' => const HomeContent(
    pickedSubtitle: 'Because you looked at lenses & watches',
    picked: [_P.lens, _P.watchS9, _P.galaxy, _P.casio],
  ),
  'Audio' => const HomeContent(
    pickedSubtitle: 'Because you looked at speakers',
    picked: [_P.speakers, _P.guitar, _P.watchS9, _P.galaxy],
  ),
  'Music' => const HomeContent(
    pickedSubtitle: 'Because you looked at guitars & speakers',
    picked: [_P.guitar, _P.speakers, _P.watchS9, _P.casio],
  ),
  _ => _forYou,
};

// ── Browse categories (Figma 932:1032) ───────────────────────────────────

const kCategoryShortcuts = [
  CategoryShortcut('Phones', HA.phones3d, Color(0xFFE6F1FF)),
  CategoryShortcut('Watches', HA.watches3d, Color(0xFFE3F5EA)),
  CategoryShortcut('Gaming', HA.gaming3d, Color(0xFFFFE9EF)),
  CategoryShortcut('Audio', HA.audio3d, Color(0xFFFFEEE2)),
  CategoryShortcut('Cameras', HA.cameras3d, Color(0xFFEEEAFF)),
  CategoryShortcut('Laptops', HA.laptops3d, Color(0xFFFFF5D6)),
  CategoryShortcut('Sneakers', HA.sneakers3d, Color(0xFFF2F2F2)),
  CategoryShortcut('Music', HA.music3d, Color(0xFFFFF0F3)),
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

const kSellCategories = [
  SellCategory('Phone', HA.phones3d, Color(0xFFE6F1FF)),
  SellCategory('Watch', HA.watches3d, Color(0xFFE3F5EA)),
  SellCategory('Laptop', HA.laptops3d, Color(0xFFEEEAFF)),
  SellCategory('Console', HA.gaming3d, Color(0xFFFFE9EF)),
  SellCategory('Audio', HA.audio3d, Color(0xFFFFEEE2)),
  SellCategory('Camera', HA.cameras3d, Color(0xFFFFF5D6)),
];

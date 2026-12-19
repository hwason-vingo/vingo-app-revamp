/// Copy, colours and art for the category screens — Figma "Dev handoff · Categories" (2056:3709),
/// §06 recommended layouts. Theme colours are the `theme/ tint/ scrim/ eyebrow/<category>` variables.
library;

import 'package:flutter/widgets.dart';

const kCatAssets = 'assets/vingo/category';

/// `theme/<c>` header canvas · `tint/<c>` filter-card fill · `scrim/<c>` banner scrim + sell tile ·
/// `eyebrow/<c>` banner eyebrow.
class CatColors {
  const CatColors(this.theme, this.tint, this.scrim, this.eyebrow);
  final Color theme, tint, scrim, eyebrow;
}

/// The recommended filter layouts from the read-me (§06): A grid · B compact row + budget chips ·
/// C bento · D horizontal scroller.
enum CatLayout { a, b, c, d }

/// A sub-category: its filter-card label, art (square PNG with the tint baked in) and where the
/// art sits inside the card, as fractions of the card (left, top, width, height).
class CatSub {
  const CatSub(this.label, this.art, this.l, this.t, this.w, this.h, {this.meta, this.labelSize});
  final String label;
  final String art;
  final double l, t, w, h;
  final String? meta;

  /// Overrides the card size's label size where Figma does ("Smartwatches & Fitness Bands" 13).
  final double? labelSize;

  String get asset => '$kCatAssets/art/$art.jpg';
}

class CatBanner {
  const CatBanner(this.image, this.eyebrow, this.title, this.cta, {this.body});
  final String image, eyebrow, title, cta;
  final String? body;
  String get asset => '$kCatAssets/banner/$image.jpg';
}

/// Home/Rail card content.
class CatItem {
  const CatItem(this.image, this.name, this.seller, this.condition, this.price, {this.was, this.likes = 1});
  final String image, name, seller, condition, price;
  final String? was;
  final int likes;
  String get asset => '$kCatAssets/rail/$image.jpg';
}

class CatRailSpec {
  const CatRailSpec(this.title, this.items, {this.subtitle, this.trending = const {0}});
  final String title;
  final String? subtitle;
  final List<CatItem> items;

  /// Indices of the cards that carry the "Trending" tab.
  final Set<int> trending;
}

class CategoryDef {
  const CategoryDef({
    required this.name,
    required this.title,
    required this.colors,
    required this.search,
    required this.layout,
    required this.subs,
    this.sellTitle,
    required this.banners,
    required this.rails,
  });

  /// Tab label ("Gardening") and full category name ("Gardening & Plants").
  final String name, title;
  final CatColors colors;

  /// Header search placeholder term ("Search for `<search>`").
  final String search;
  final CatLayout layout;
  final List<CatSub> subs;

  /// Wide sell-tile title ("Got a console to sell?") — only the layouts that end on a wide tile.
  final String? sellTitle;
  final List<CatBanner> banners;
  final List<CatRailSpec> rails;

  /// Every listing in the category's rails (results grid demo data), first-seen order.
  List<CatItem> get listings {
    final seen = <String>{};
    return [
      for (final r in rails)
        for (final i in r.items)
          if (seen.add(i.image)) i,
    ];
  }
}

/// Generic Budget chips (layout B).
const kBudgetChips = ['Under ₹1,000', '₹1k – 5k', '₹5k – 20k', '₹20k +'];

const _bidSmarter = ('Bid smarter', 'Set a max. We bid for you.', 'Win it for less than retail.', 'How bidding works');

List<CatBanner> _banners(String img1, String eyebrow, String title, String cta, String img2, String title2) => [
  CatBanner(img1, eyebrow, title, cta),
  CatBanner(img2, 'New this week', title2, 'Explore', body: 'Fresh listings, checked by Vingo.'),
  CatBanner(img1, _bidSmarter.$1, _bidSmarter.$2, _bidSmarter.$4, body: _bidSmarter.$3),
];

// ── Listings ──────────────────────────────────────────────────────────────
const _ps4 = CatItem('7ffbc704aa2dd726', 'PS4 Slim + pad', 'Dev', 'Like new', '₹24,000', was: '₹32,000');
const _kishi = CatItem('1861bae62ce347ef', 'Razer Kishi V3', 'Isha', 'New', '₹10,999', was: '₹14,999', likes: 2);
const _vita = CatItem('248003b9d1ab2a45', 'PS Vita Console', 'Meera', 'Brand new', '₹7,500', was: '₹12,000');
const _rtx = CatItem('548518ac82ba2cc7', 'Zotac RTX 3080', 'Vikram', 'Like new', '₹40,000', was: '₹65,000');
const _wheel = CatItem('7004cb3fa7287bf0', 'Nitho Racing Wheel', 'Rohan', 'Like new', '₹3,000', was: '₹6,500');
const _redgear = CatItem('4e97f28108af9e44', 'Redgear Keyboard', 'Arjun', 'Like new', '₹700', was: '₹1,499');
const _wii = CatItem('fa23ccbd05807538', 'Wii Games Bundle', 'Nikhil', 'Good', '₹400', was: '₹900');
const _ds = CatItem('48017ec884cb6b24', 'Nintendo DS Lite', 'Zoya', 'Fair', '₹1,900', was: '₹3,500');
const _gta = CatItem('828be919d9c12329', 'PS4 Discs · GTA V', 'Kabir', 'Like new', '₹3,200', was: '₹5,000');
const _discs = CatItem('150e032643c166a8', '13 PS4 Game Discs', 'Aditi', 'Like new', '₹14,999', was: '₹25,000');

/// §05 "Category · Gaming › Consoles" results grid.
const kSwitch = CatItem('71476a2208a7cfbe', 'Switch with dock', 'Ananya', 'Like new', '₹18,500', was: '₹29,999');
const kGamingConsoleResults = [_ps4, kSwitch, _vita, _ds];

const _hamilton = CatItem('cadf536d141aa2e7', 'Hamilton Analog', 'Aarav', 'New', '₹90,000');
const _tommy = CatItem('0732727e4fa0b137', 'Tommy Hilfiger', 'Diya', 'New', '₹10,000');
const _hmt = CatItem('e55b7241b558b425', 'HMT Maurya', 'Kabir', 'Good', '₹2,500');
const _rado = CatItem('276dc2763160bef2', 'Rado Automatic', 'Meera', 'Like new', '₹26,999');
const _seiko = CatItem('92aec91e8ce07fe5', 'Vintage Seiko Chrono', 'Rohan', 'Like new', '₹12,500');

const _iphone = CatItem('5f753b37cdf4ef8f', 'iPhone 16 · 128 GB', 'Ananya', 'Like new', '₹56,000');
const _thinkpad = CatItem('028b8af2ea5e4b1f', 'ThinkPad T495', 'Ishaan', 'Like new', '₹28,000');
const _fold = CatItem('faf8283f6bfbb243', 'Galaxy Z Fold5', 'Sana', 'Like new', '₹55,000');
const _ram = CatItem('c82812bfa4161758', 'Kingston 4GB DDR4', 'Vikram', 'Like new', '₹3,000');
const _tplink = CatItem('e6a9ca3306a7676f', 'TP-Link Extender', 'Tara', 'New', '₹1,700');

const _skyline = CatItem('55bac680de27c4de', 'Skyline GTR R34', 'Nikhil', 'New', '₹750');
const _bugatti = CatItem('71f5cbd92a46389b', 'Mini GT Bugatti W16', 'Zoya', 'New', '₹1,799');
const _pokemon = CatItem('64e293550856d72f', 'Pokémon Yveltal EX', 'Arjun', 'New', '₹20');
const _merc = CatItem('f88ee23b24d51ead', 'Mercedes 540K', 'Priya', 'Like new', '₹4,800');
const _audi = CatItem('8c63743eb3405fc6', 'Audi R8 Spyder', 'Dev', 'New', '₹270');

const _canon = CatItem('7b5ed56bb25b209f', 'Canon EOS 1500D', 'Aarav', 'Like new', '₹23,000');
const _nikon = CatItem('47bf60645d299a91', 'Nikon D5200 + lens', 'Diya', 'Like new', '₹20,000');
const _dji = CatItem('407edb36c55bcebe', 'DJI Neo 2 combo', 'Kabir', 'Like new', '₹52,999');
const _fuji = CatItem('024c07fdd0ec474f', 'Fujifilm 35mm f/2', 'Meera', 'Like new', '₹12,000');
const _zenit = CatItem('67051b00b249a362', 'Soviet Zenit camera', 'Rohan', 'Good', '₹4,500');

const _acoustic = CatItem('76f3eb9e16a81635', 'Yamaha Acoustic', 'Ananya', 'Like new', '₹8,000');
const _keys = CatItem('8b070df7841d74c3', 'Yamaha 61 Keyboard', 'Ishaan', 'Good', '₹6,500');
const _senn = CatItem('25c784bb0a9fc96a', 'Sennheiser XS Mic', 'Sana', 'Like new', '₹18,999');
const _zabel = CatItem('4a8064742dc9e18c', 'Zabel Condenser Mic', 'Vikram', 'Good', '₹2,500');
const _hs5 = CatItem('9e89cfbfcbf94f95', 'Yamaha HS5 Monitor', 'Tara', 'Good', '₹20,000');

const _stroller = CatItem('5a2ca53572707d79', 'LuvLap Stroller', 'Nikhil', 'New', '₹2,000');
const _chairs = CatItem('4abcc400efa786ab', 'High Feeding Chairs', 'Zoya', 'Like new', '₹3,000');
const _carSeat = CatItem('06e3a08b3d58947c', 'Picaboo Car Seat', 'Arjun', 'Like new', '₹2,000');
const _schnell = CatItem('29df3c9e0800a015', 'Schnell Bicycle', 'Priya', 'Like new', '₹4,000');
const _moka = CatItem('3f4e75df05ac10f0', 'MOKA R/C Drift Car', 'Dev', 'New', '₹2,865');

const _sunset = CatItem('67444e0f8365076e', 'Sunset Wall Set of 4', 'Aarav', 'New', '₹3,099');
const _penguin = CatItem('ae53ee51ccb0e9b3', 'Christmas Penguin', 'Diya', 'New', '₹200');
const _pichwai = CatItem('8086fed3898e46b9', 'Pichwai Watercolor', 'Kabir', 'New', '₹1,500');
const _vase = CatItem('baf1f02be34cac3d', 'Vintage Chinese Vase', 'Meera', 'New', '₹1,999');
const _beach = CatItem('76d877465d7e5a6b', 'Beach Sunset Acrylic', 'Rohan', 'New', '₹650');

const _curved = CatItem('4615aae67685264a', 'Curved Aquarium', 'Ananya', 'Like new', '₹1,000');
const _ada = CatItem('f70f71303b3a1be0', 'ADA Aqua Soil', 'Ishaan', 'New', '₹4,000');
const _sunsun = CatItem('df91cb7800211027', 'Sunsun Canister Filter', 'Sana', 'Good', '₹2,200');
const _bluepet = CatItem('57895b832ae67829', 'Bluepet 150L Tank', 'Vikram', 'Good', '₹12,000');
const _glass = CatItem('74d08fdea3079b20', 'Glass Fish Tank', 'Tara', 'Good', '₹700');

const _blueLips = CatItem('2cc52daf9b99a52a', 'Blue Lips Plant', 'Nikhil', 'New', '₹599');
const _frp = CatItem('a75e568824eee0f9', 'Round FRP Planters', 'Zoya', 'New', '₹1,600');
const _ceramic = CatItem('a1b5f5b6cba508e9', 'Ceramic Planters', 'Arjun', 'Like new', '₹350');
const _seeds = CatItem('d54432d95db9e22f', 'Dwarf Cherry Seeds', 'Priya', 'New', '₹160');
const _swing = CatItem('40c264cda8e51d32', 'Hanging Swing Chair', 'Dev', 'Good', '₹4,000');

// ── Categories (tab order after "For You") ────────────────────────────────
const _sq = (-17.5, -4.62, 135.0, 112.5); // the common 3-col square crop

CatSub _s(String label, String art, (double, double, double, double) r, {String? meta, double? labelSize}) =>
    CatSub(label, art, r.$1 / 100, r.$2 / 100, r.$3 / 100, r.$4 / 100, meta: meta, labelSize: labelSize);

final kCategoryDefs = <CategoryDef>[
  CategoryDef(
    name: 'Gaming',
    title: 'Gaming',
    colors: const CatColors(Color(0xFFA3B8FF), Color(0xFFE0E7FC), Color(0xFF0B1A4A), Color(0xFFB9C8FF)),
    search: 'PS5 controller',
    layout: CatLayout.a,
    subs: [
      _s('Consoles', 'gaming_consoles', (4.42, -3.75, 91.15, 108.77)),
      _s('Games', 'gaming_games', (1.56, -9.28, 96.88, 115.61)),
      _s('Peripheral', 'gaming_peripheral', (-3.07, -17.8, 106.15, 126.67)),
      _s('Accessories', 'gaming_accessories', (5.79, -0.87, 88.42, 105.51)),
    ],
    sellTitle: 'Got a console to sell?',
    banners: const [
      CatBanner('b31fdc57c052647b', 'Gaming on Vingo', 'Level up for less. Every console checked.', 'Shop consoles'),
      CatBanner('74e0d41115236cba', 'Retro corner', 'Classics, tested & boxed', 'Explore retro', body: 'Handhelds, cartridges and more.'),
      CatBanner('5449feb4ada8fcc0', 'Bid smarter', 'Set a max. We bid for you.', 'How bidding works', body: 'Win it for less than retail.'),
    ],
    rails: const [
      CatRailSpec('Trending in Gaming', [_ps4, _kishi, _vita, _rtx, _wheel], trending: {0, 1, 2, 3, 4}),
      CatRailSpec('Under ₹5,000', [_redgear, _wii, _ds, _wheel, _gta], subtitle: 'Steals for every setup', trending: {}),
      CatRailSpec('Because you viewed PS4 Slim', [_discs, _gta, _kishi, _ps4], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Watches',
    title: 'Watches',
    colors: const CatColors(Color(0xFFE3CFA0), Color(0xFFF0E4D0), Color(0xFF2B1F06), Color(0xFFF1DDA8)),
    search: 'Seiko automatic',
    layout: CatLayout.c,
    subs: [
      _s('Analog', 'watches_analog', (-17.5, 10.82, 135, 95.89), meta: 'Seiko, Titan, Rado'),
      _s('Digital', 'watches_digital', (-17.5, 10.82, 135, 95.89), meta: 'Casio, G-Shock'),
    ],
    sellTitle: 'Got a watch to sell?',
    banners: _banners('d25e32030f041fc4', 'Watches on Vingo', 'Every watch, checked by Vingo.', 'Shop watches', 'c1d89601b7e62a9a', 'Fresh on the wrist'),
    rails: const [
      CatRailSpec('Trending in Watches', [_hamilton, _tommy, _hmt, _rado, _seiko]),
      CatRailSpec('Fresh on the wrist', [_rado, _seiko, _hmt, _tommy, _hamilton], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Electronics',
    title: 'Electronics',
    colors: const CatColors(Color(0xFFC1E5FF), Color(0xFFDCEEFB), Color(0xFF0A2540), Color(0xFFC1E5FF)),
    search: 'iPhone 15',
    layout: CatLayout.a,
    subs: [
      _s('Phones', 'electronics_phones', (-15.47, -1.98, 130.95, 109.12)),
      _s('Laptops', 'electronics_laptops', _sq),
      _s('Tablets', 'electronics_tablets', _sq),
      _s('Audio', 'electronics_audio', _sq),
      _s('Smartwatches & Fitness Bands', 'electronics_smartwatches', (-2.86, 18.07, 105.71, 88.1), labelSize: 13),
      _s('TVs & Monitors', 'electronics_tvs', (-12.86, 2.57, 125.71, 104.76)),
      _s('RAM & Storage', 'electronics_ram_wide', (-18.83, 9.59, 118.83, 101.85)),
    ],
    banners: _banners('b12ac16d1086e489', 'Electronics on Vingo', 'Flagship tech at second-hand prices', 'Shop electronics', '7cebf71a25e3281e', 'Flagships for less'),
    rails: const [
      CatRailSpec('Trending in Electronics', [_iphone, _thinkpad, _fold, _ram, _tplink]),
      CatRailSpec('Flagships for less', [_ram, _tplink, _fold, _thinkpad, _iphone], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Collectibles',
    title: 'Collectibles',
    colors: const CatColors(Color(0xFFFFB874), Color(0xFFFDE8CC), Color(0xFF3A1A04), Color(0xFFFFC891)),
    search: 'Hot Wheels',
    layout: CatLayout.d,
    subs: [
      _s('Hot Wheels & Die-cast', 'collectibles_hotwheels', (-15.66, 8.41, 131.31, 98.48), meta: '1:64, Mini GT'),
      _s('Trading Cards', 'collectibles_trading_cards', (-17.5, 5.84, 135, 101.25), meta: 'Pokémon, cricket'),
      _s('Action Figures & Figurines', 'collectibles_action_figures', (-6.21, 21.52, 112.32, 84.24), meta: 'Marvel, anime'),
      _s('Funko Pop', 'collectibles_funko', (-17.5, 5.84, 135, 101.25), meta: 'Vaulted & rare'),
      _s('LEGO', 'collectibles_lego', (-17.5, 5.84, 135, 101.25), meta: 'Sets & minifigs'),
      _s('Coins & Currency', 'collectibles_coins', (-5.56, 22.5, 111.11, 83.33), meta: 'Old & commemorative'),
      _s('Stamps', 'collectibles_stamps', (-17.5, 5.84, 135, 101.25), meta: 'First-day covers'),
      _s('Sports Memorabilia', 'collectibles_sports', (-3.82, 24.52, 107.78, 80.83), meta: 'Signed bats & jerseys'),
      _s('Other Collectibles', 'collectibles_other', (-15.66, 8.41, 131.31, 98.48), meta: 'Vintage finds'),
    ],
    banners: _banners('62521d843f1d5ebc', 'Collectibles', 'Rare finds from real collectors', 'Start collecting', '050b392ed10bea3d', 'Rare finds this week'),
    rails: const [
      CatRailSpec('Trending in Collectibles', [_skyline, _bugatti, _pokemon, _merc, _audi]),
      CatRailSpec('Rare finds this week', [_merc, _audi, _pokemon, _bugatti, _skyline], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Photography',
    title: 'Photography',
    colors: const CatColors(Color(0xFFEDE58A), Color(0xFFF4EEC4), Color(0xFF2E2A05), Color(0xFFEDE58A)),
    search: 'Canon DSLR',
    layout: CatLayout.b,
    subs: [
      _s('Cameras', 'photography_cameras', (-17.5, 7.97, 135, 98.96)),
      _s('Drone', 'photography_drone', (-17.5, 7.97, 135, 98.96)),
      _s('Photography Accessories', 'photography_accessories', (-17.5, 7.97, 135, 98.96), labelSize: 10),
    ],
    banners: _banners('0ff4b70e09e13bdd', 'Photography', 'Shoot more. Spend less.', 'Shop cameras', '4e943ff167a1e813', 'Starter kits under ₹25k'),
    rails: const [
      CatRailSpec('Trending in Photography', [_canon, _nikon, _dji, _fuji, _zenit]),
      CatRailSpec('Starter kits under ₹25k', [_fuji, _zenit, _dji, _nikon, _canon], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Music',
    title: 'Music',
    colors: const CatColors(Color(0xFFC4AEF5), Color(0xFFE9E4FB), Color(0xFF1C1040), Color(0xFFD3C3FA)),
    search: 'Yamaha guitar',
    layout: CatLayout.c,
    subs: [
      _s('Guitar / Bass', 'music_guitar', (-17.5, 10.82, 135, 95.89), meta: 'Acoustic, electric'),
      _s('Keyboard / Piano', 'music_keyboard_wide', (17.25, 26.18, 82.75, 82.29), meta: '61 & 88 keys', labelSize: 14.5),
      _s('Drums', 'music_drums', (-17.5, 12.64, 135, 93.94)),
      _s('Studio / DJ', 'music_studio', (-17.5, 12.64, 135, 93.94)),
      _s('Amp & Effects', 'music_amp', (-11.61, -10.77, 123.35, 118.56)),
      _s('Wind & Brass', 'music_wind', (-1.35, 7.81, 102.41, 98.43)),
      _s('Music Accessories', 'music_accessories', (-2.02, 7, 104.05, 100)),
    ],
    sellTitle: 'Got an instrument to sell?',
    banners: _banners('c20c19186a976c3f', 'Music', 'Instruments with a story', 'Shop instruments', '32ec70992c07ecdf', 'Studio picks'),
    rails: const [
      CatRailSpec('Trending in Music', [_acoustic, _keys, _senn, _zabel, _hs5]),
      CatRailSpec('Studio picks', [_zabel, _hs5, _senn, _keys, _acoustic], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Kids & Baby',
    title: 'Kids & Baby',
    colors: const CatColors(Color(0xFFFFC3D7), Color(0xFFFCE2EA), Color(0xFF3D0F22), Color(0xFFFFC3D7)),
    search: 'baby stroller',
    layout: CatLayout.a,
    subs: [
      _s('Strollers & Prams', 'kids_strollers', (-0.79, 20.17, 101.57, 84.65)),
      _s('Car Seats', 'kids_car_seats', _sq),
      _s('Baby Gear', 'kids_baby_gear', _sq),
      _s('Feeding & Nursing', 'kids_feeding', (-3.98, 14.04, 107.96, 89.96)),
      _s('Toys & Games', 'kids_toys', (-9.14, 7.59, 118.28, 98.57)),
      _s('Ride-ons & Cycles', 'kids_ride_ons', (-12.86, 2.57, 125.71, 104.76)),
      _s('Cribs & Furniture', 'kids_cribs', (-1.77, 17.71, 103.53, 87.26)),
      _s('Clothing & Footwear', 'kids_clothing', (-12.86, 2.57, 125.71, 104.76)),
    ],
    banners: _banners('236794f9a04b5145', 'Kids & Baby', 'Gently used. Loved twice.', 'Shop baby gear', 'b658540b0a31c8ee', 'Gently used, like new'),
    rails: const [
      CatRailSpec('Trending in Kids & Baby', [_stroller, _chairs, _carSeat, _schnell, _moka]),
      CatRailSpec('Gently used, like new', [_schnell, _moka, _carSeat, _chairs, _stroller], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Art & Handmade',
    title: 'Art & Handmade',
    colors: const CatColors(Color(0xFFEBA58C), Color(0xFFFDE4D6), Color(0xFF3A1408), Color(0xFFF4BCA6)),
    search: 'acrylic painting',
    layout: CatLayout.d,
    subs: [
      _s('Paintings', 'art_paintings', (-10.84, 14.23, 122.15, 91.61), meta: 'Acrylic, watercolour'),
      _s('Drawings & Sketches', 'art_drawings', (-15.66, 8.41, 131.31, 98.48), meta: 'Pencil & ink'),
      _s('Prints & Photography', 'art_prints', (-11.58, 13.09, 123.55, 92.66), meta: 'Framed prints'),
      _s('Pottery & Ceramics', 'art_pottery', (-15.66, 8.41, 131.31, 98.48), meta: 'Vases, planters'),
      _s('Sculptures & Carvings', 'art_sculptures', (-15.66, 8.41, 131.31, 98.48), meta: 'Wood & stone'),
      _s('Embroidery & Textile Art', 'art_embroidery', (-11.8, 13.3, 123.55, 92.66), meta: 'Hoops & tapestries'),
      _s('Folk & Traditional Art', 'art_folk', (-5.56, 22.5, 111.11, 83.33), meta: 'Madhubani, Pichwai'),
      _s('Handmade Décor & Craft', 'art_decor', (-11.52, 13.33, 123.55, 92.66), meta: 'Macramé, baskets'),
    ],
    banners: _banners('f4d4dcbe55a8d655', 'Art & Handmade', 'Original work from local artists', 'Discover art', '632f1249474dc2bf', 'Made by hand'),
    rails: const [
      CatRailSpec('Trending in Art', [_sunset, _penguin, _pichwai, _vase, _beach]),
      CatRailSpec('Made by hand', [_vase, _beach, _pichwai, _penguin, _sunset], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Pets',
    title: 'Pets',
    colors: const CatColors(Color(0xFF9FE0D6), Color(0xFFD9F2EE), Color(0xFF06302B), Color(0xFF9FE0D6)),
    search: 'aquarium',
    layout: CatLayout.b,
    subs: [
      _s('Aquariums & Supplies', 'pets_aquariums', (-17.5, 5.84, 135, 101.25)),
      _s('Food & Treats', 'pets_food', (-17.5, 5.84, 135, 101.25)),
      _s('Beds, Cages & Carriers', 'pets_beds', (-5.56, 22.5, 111.11, 83.33)),
      _s('Toys', 'pets_toys', (-17.5, 5.84, 135, 101.25)),
      _s('Grooming & Health', 'pets_grooming', (-17.5, 5.84, 135, 101.25)),
      _s('Accessories', 'pets_accessories', (-17.5, 5.84, 135, 101.25)),
      _s('Live Animals', 'pets_live_animals', (-11.61, 13.93, 123.21, 92.41)),
    ],
    banners: _banners('f2133b70764ce333', 'Pets', 'Everything for your pet, for less', 'Shop pet supplies', '9f866a30931abac2', 'Aquarium corner'),
    rails: const [
      CatRailSpec('Trending in Pets', [_curved, _ada, _sunsun, _bluepet, _glass]),
      CatRailSpec('Aquarium corner', [_bluepet, _glass, _sunsun, _ada, _curved], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Gardening',
    title: 'Gardening & Plants',
    colors: const CatColors(Color(0xFFC5E59A), Color(0xFFE7F0D2), Color(0xFF16300A), Color(0xFFC5E59A)),
    search: 'FRP planters',
    layout: CatLayout.a,
    subs: [
      _s('Indoor Plants', 'garden_indoor', _sq),
      _s('Outdoor Plants & Trees', 'garden_outdoor', (5.1, 30.12, 89.79, 74.83)),
      _s('Bonsai', 'garden_bonsai', _sq),
      _s('Pots & Planters', 'garden_pots', (-12.86, 2.57, 125.71, 104.76)),
      _s('Seeds & Bulbs', 'garden_seeds', (-12.86, 2.57, 125.71, 104.76)),
      _s('Soil, Compost & Fertiliser', 'garden_soil', (-9.14, 8.14, 118.28, 98.57)),
      _s('Garden Tools & Equipment', 'garden_tools', (-12.86, 2.57, 125.71, 104.76)),
      _s('Watering & Irrigation', 'garden_watering', (-12.86, 2.57, 125.71, 104.76)),
      _s('Garden Decor & Furniture', 'garden_decor', (-12.86, 2.57, 125.71, 104.76)),
    ],
    sellTitle: 'Got garden gear to sell?',
    banners: _banners('7d38c9e76c304e60', 'Gardening & Plants', 'Grow your green corner', 'Shop plants', '59f7f6f3056f854a', 'Balcony makeover'),
    rails: const [
      CatRailSpec('Trending in Gardening', [_blueLips, _frp, _ceramic, _seeds, _swing]),
      CatRailSpec('Balcony makeover', [_seeds, _swing, _ceramic, _frp, _blueLips], trending: {}),
    ],
  ),
];

/// Tab label → category (null for "For You" and "More Finds").
CategoryDef? categoryNamed(String name) {
  for (final c in kCategoryDefs) {
    if (c.name == name) return c;
  }
  return null;
}

/// Every listing across the categories — "More Finds" (no sub-categories, straight to listings).
List<CatItem> get kMoreFindsListings {
  final seen = <String>{};
  final lists = [for (final c in kCategoryDefs) c.listings];
  final out = <CatItem>[];
  // Interleave so the feed mixes categories.
  for (var i = 0; lists.any((l) => i < l.length); i++) {
    for (final l in lists) {
      if (i < l.length && seen.add(l[i].image)) out.add(l[i]);
    }
  }
  return out;
}

/// Quick-filter chips on the results page. Figma specifies them for Gaming › Consoles only;
/// other sub-categories get the generic condition / trust chips.
List<String> quickChips(CategoryDef c, CatSub s) {
  if (c.name == 'Gaming' && s.label == 'Consoles') return const ['PlayStation', 'Xbox', 'Nintendo', 'Handheld', 'Retro'];
  return const ['Like new', 'Verified sellers', 'Under ₹5,000', 'Near me'];
}

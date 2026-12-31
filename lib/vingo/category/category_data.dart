/// Copy, colours and art for the 17 category screens — Figma "Dev handoff · Categories" (2056:3709),
/// §06 mocks (final priority order). Theme colours are the `theme/ tint/ scrim/ eyebrow/<category>` variables.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../widgets/cue.dart';

const kCatAssets = 'assets/vingo/category';

/// Category-gradient state art (Figma 3317:1340): `<icon>_server.png`, `<icon>_no_results.png`, 396 px.
const kCatStateArt = 'assets/vingo/states/category';

/// `theme/<c>` header canvas · `tint/<c>` filter-card fill · `scrim/<c>` banner scrim + sell tile ·
/// `eyebrow/<c>` banner eyebrow. [dark] holds the "Dark mode" values of the same four variables
/// (Dark mode design system §05 Category, 2633:4964); the getters pick the set for the current mode.
///
/// The dark sets also carry the Explore colour family's `peak` (sub-tile bottom, poster and header
/// glow) and `rim` (poster / sub-tile stroke at 95 %) from the dark Explore handoff (2710:9721).
class CatColors {
  const CatColors(this._theme, this._tint, this._scrim, this._eyebrow, {this.dark, this._peak, this._rim});
  final Color _theme, _tint, _scrim, _eyebrow;
  final Color? _peak, _rim;
  final CatColors? dark;

  CatColors get _set => VTheme.dark ? (dark ?? this) : this;
  Color get theme => _set._theme;
  Color get tint => _set._tint;
  Color get scrim => _set._scrim;
  Color get eyebrow => _set._eyebrow;

  /// Explore glow peak (dark only; light falls back to [theme]).
  Color get peak => _set._peak ?? _set._theme;

  /// Explore rim stroke colour (dark only; light falls back to [eyebrow]).
  Color get rim => _set._rim ?? _set._eyebrow;
}

// Dark category colour families (Dark mode design system §05 Category, 2633:4964 · Explore 2710:9721):
// theme · tint · scrim (= start/<colour>) · eyebrow, + Explore peak and rim.
const _dCyan = CatColors(Color(0xFF256781), Color(0xFF1A3F4F), Color(0xFF0C1B1E), Color(0xFFA6F3F4), peak: Color(0xFF2E849F), rim: Color(0xFF6FCED4));
const _dOrange = CatColors(Color(0xFF843838), Color(0xFF602625), Color(0xFF1E1010), Color(0xFFF8CBCC), peak: Color(0xFFA74542), rim: Color(0xFFF5BABC));
const _dYellow = CatColors(Color(0xFF7E6F1A), Color(0xFF5D530E), Color(0xFF17180A), Color(0xFFECE3A3), peak: Color(0xFF826E15), rim: Color(0xFFE0D48A));
const _dLavender = CatColors(Color(0xFF3D458E), Color(0xFF2C3168), Color(0xFF10121F), Color(0xFFD5D7FC), peak: Color(0xFF5358B8), rim: Color(0xFFD2D2FF));
const _dPurple = CatColors(Color(0xFF6143A3), Color(0xFF3D2C63), Color(0xFF181121), Color(0xFFE5D8FB), peak: Color(0xFF735ABF), rim: Color(0xFFBFB3DB));
const _dPink = CatColors(Color(0xFF9D445A), Color(0xFF602332), Color(0xFF1E0F14), Color(0xFFFAD1DD), peak: Color(0xFFAE4160), rim: Color(0xFFF5B0C3));
const _dGreen = CatColors(Color(0xFF1A6836), Color(0xFF164C28), Color(0xFF0A1B11), Color(0xFFA6F2C3), peak: Color(0xFF1A8D42), rim: Color(0xFF8CD8AA));
const _dBlue = CatColors(Color(0xFF345288), Color(0xFF243C5E), Color(0xFF10151B), Color(0xFFD1E4FC), peak: Color(0xFF466AA8), rim: Color(0xFF98B0D6));
const _dGrey = CatColors(Color(0xFF4E4E4E), Color(0xFF373737), Color(0xFF141414), Color(0xFFE4E4E4), peak: Color(0xFF636363), rim: Color(0xFFD2D2D2));
const _dRed = CatColors(Color(0xFF934447), Color(0xFF5F272A), Color(0xFF211111), Color(0xFFFAD1D2), peak: Color(0xFFA93F43), rim: Color(0xFFDCAEAE));

/// The recommended filter layouts from the read-me (§06): A grid · B compact row + budget chips ·
/// C bento · D horizontal scroller.
enum CatLayout { a, b, c, d }

/// A sub-category: its filter-card label, art (square PNG with the tint baked in) and where the
/// art sits inside the card, as fractions of the card (left, top, width, height).
class CatSub {
  const CatSub(this.label, this.art, this.l, this.t, this.w, this.h, {this.meta, this.labelSize, this.padRight = 0});
  final String label;
  final String art;
  final double l, t, w, h;
  final String? meta;

  /// The label size Figma gives this card ("Smartwatches & Fitness Bands" 13 in a 14 grid).
  final double? labelSize;

  /// Right padding that keeps the label off the art on wide cards (Figma `pr`); 0 = the size padding.
  final double padRight;

  String get asset => '$kCatAssets/art/$art.jpg';

  /// Dark mode art: the same object as a transparent cut-out (drawn over the glow, normal blend).
  String get assetDark => '$kCatAssets/art_dark/$art.webp';

  /// The art for the current mode.
  String get artAsset => VTheme.pick(asset, assetDark);
}

class CatBanner {
  const CatBanner(this.asset, this.eyebrow, this.title, this.cta, {this.body, this.plum = false});

  /// Full asset path: a campaign photo in `banner/` or a sub-category art in `art/`.
  final String asset;
  final String eyebrow, title, cta;
  final String? body;

  /// "Bid smarter" card: keeps the Home banner's `scrim/for-you` + forest eyebrow.
  final bool plum;

  /// A sub-category art banner ("New this week") rather than a campaign photo.
  bool get isArt => asset.startsWith('$kCatAssets/art/');

  /// The image for the current mode: in dark an art banner uses the transparent cut-out (over the
  /// category glow); photos never change.
  String get image => isArt && VTheme.dark
      ? asset.replaceFirst('$kCatAssets/art/', '$kCatAssets/art_dark/').replaceFirst(RegExp(r'\.jpg$'), '.webp')
      : asset;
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
    required this.explore,
    required this.title,
    required this.colors,
    required this.search,
    required this.layout,
    required this.icon,
    required this.cue,
    required this.posterFocalX,
    required this.subs,
    this.sellTitle,
    required this.banners,
    required this.rails,
  });

  /// Home tab label ("Car & Bike"), Explore tab / CTA label and full category name
  /// ("Car & Bike Accessories").
  final String name, explore, title;
  final CatColors colors;

  /// Header search placeholder term ("Search for `<search>`").
  final String search;
  final CatLayout layout;

  /// Tab glyph (`tabs/<icon>.svg`) and the cue it plays when its tab is selected.
  final String icon;
  final CueKind cue;

  /// Explore poster photo focal x (0 = left, 1 = right edge), from the §06 crop-window guides.
  final double posterFocalX;
  final List<CatSub> subs;

  /// Wide sell-tile title ("Got a gadget to sell?") — only the sections that end on a wide tile.
  final String? sellTitle;
  final List<CatBanner> banners;
  final List<CatRailSpec> rails;

  /// "Couldn’t load" / "Nothing matches" art in the category's own gradient (Figma 3317:1340).
  String get failedArt => '$kCatStateArt/${icon}_server.png';
  String get noResultsArt => '$kCatStateArt/${icon}_no_results.png';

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

List<CatBanner> _banners(String photo, String eyebrow, String title, String cta, String art, String title2) => [
  CatBanner('$kCatAssets/banner/$photo.jpg', eyebrow, title, cta),
  CatBanner('$kCatAssets/art/$art.jpg', 'New this week', title2, 'Explore', body: 'Fresh listings, checked by Vingo.'),
  CatBanner('$kCatAssets/banner/$photo.jpg', 'Bid smarter', 'Set a max. We bid for you.', 'How bidding works', body: 'Win it for less than retail.', plum: true),
];

// ── Listings (§06 mock rails) ─────────────────────────────────────────────
const _iphone16128Gb = CatItem('e79db0e47e752379', 'iPhone 16 · 128 GB', 'Ananya', 'Like new', '₹56,000');
const _thinkpadT495 = CatItem('02978e5ee2720f66', 'ThinkPad T495', 'Ishaan', 'Like new', '₹28,000');
const _galaxyZFold5 = CatItem('23f4ffa184327b45', 'Galaxy Z Fold5', 'Sana', 'Like new', '₹55,000');
const _kingston4GbDdr4 = CatItem('cc607d14a7437389', 'Kingston 4GB DDR4', 'Vikram', 'Like new', '₹3,000');
const _tpLinkExtender = CatItem('fbf3754e792f6179', 'TP-Link Extender', 'Tara', 'New', '₹1,700');
const _skylineGtrR34 = CatItem('ac4f7e0da79409e4', 'Skyline GTR R34', 'Nikhil', 'New', '₹750');
const _miniGtBugattiW16 = CatItem('da3d786a427e75c5', 'Mini GT Bugatti W16', 'Zoya', 'New', '₹1,799');
const _pokmonYveltalEx = CatItem('007128cbf03a8e55', 'Pokémon Yveltal EX', 'Arjun', 'New', '₹20');
const _mercedes540K = CatItem('d40cdbe25610ac9f', 'Mercedes 540K', 'Priya', 'Like new', '₹4,800');
const _audiR8Spyder = CatItem('48c0cab4e45007e7', 'Audi R8 Spyder', 'Dev', 'New', '₹270');
const _hamiltonAnalog = CatItem('45d4fdace74dfe60', 'Hamilton Analog', 'Aarav', 'New', '₹90,000');
const _tommyHilfiger = CatItem('a711fcb2c21874cf', 'Tommy Hilfiger', 'Diya', 'New', '₹10,000');
const _hmtMaurya = CatItem('acdd8fd5cedfa477', 'HMT Maurya', 'Kabir', 'Good', '₹2,500');
const _radoAutomatic = CatItem('173d1acc4c4ace1c', 'Rado Automatic', 'Meera', 'Like new', '₹26,999');
const _vintageSeikoChrono = CatItem('6c7fbb954cc35335', 'Vintage Seiko Chrono', 'Rohan', 'Like new', '₹12,500');
const _ps4SlimPad = CatItem('23f80106ed5701bd', 'PS4 Slim + pad', 'Dev', 'Like new', '₹24,000', was: '₹32,000');
const _switchWithDock = CatItem('71476a2208a7cfbe', 'Switch with dock', 'Ananya', 'Like new', '₹18,500', was: '₹29,999', likes: 2);
const _psVitaConsole = CatItem('95ed756732daaa94', 'PS Vita Console', 'Meera', 'Brand new', '₹7,500', was: '₹12,000');
const _nintendoDsLite = CatItem('f046429ecfa76be2', 'Nintendo DS Lite', 'Zoya', 'Fair', '₹1,900', was: '₹3,500');
const _zotacRtx3080 = CatItem('392a84c8b5938e50', 'Zotac RTX 3080', 'Vikram', 'Like new', '₹40,000', was: '₹65,000');
const _ryzen5600XPc = CatItem('7141f3ff72cc5373', 'Ryzen 5600X PC', 'Tara', 'New', '₹65,000', was: '₹90,000');
const _avermediaCapture = CatItem('27b2dbafca7daa58', 'AVerMedia Capture', 'Sana', 'New', '₹13,000', was: '₹18,000');
const _redgearKeyboard = CatItem('04d386ec290d55b9', 'Redgear Keyboard', 'Arjun', 'Like new', '₹700', was: '₹1,499');
const _ps4GameDiscs13 = CatItem('04dab7f103e5e62c', '13 PS4 Game Discs', 'Aditi', 'Like new', '₹14,999', was: '₹25,000');
const _wiiGamesBundle = CatItem('b22fd48dc596aa3c', 'Wii Games Bundle', 'Nikhil', 'Good', '₹400', was: '₹900');
const _ps4DiscsGtaV = CatItem('33354e97a9617d4b', 'PS4 Discs · GTA V', 'Kabir', 'Like new', '₹3,200', was: '₹5,000');
const _canonEos1500D = CatItem('4609511c989d6796', 'Canon EOS 1500D', 'Aarav', 'Like new', '₹23,000');
const _nikonD5200Lens = CatItem('d7406b43dd547cf8', 'Nikon D5200 + lens', 'Diya', 'Like new', '₹20,000');
const _djiNeo2Combo = CatItem('867bb218e1d3ffec', 'DJI Neo 2 combo', 'Kabir', 'Like new', '₹52,999');
const _fujifilm35MmF2 = CatItem('4db47296712fb5a9', 'Fujifilm 35mm f/2', 'Meera', 'Like new', '₹12,000');
const _sovietZenitCamera = CatItem('4f38bb884785894f', 'Soviet Zenit camera', 'Rohan', 'Good', '₹4,500');
const _yamahaAcoustic = CatItem('f0014aad6628db44', 'Yamaha Acoustic', 'Ananya', 'Like new', '₹8,000');
const _yamaha61Keyboard = CatItem('61f9c76e350fb545', 'Yamaha 61 Keyboard', 'Ishaan', 'Good', '₹6,500');
const _sennheiserXsMic = CatItem('4b52560d19c41287', 'Sennheiser XS Mic', 'Sana', 'Like new', '₹18,999');
const _zabelCondenserMic = CatItem('d59f315a1775efed', 'Zabel Condenser Mic', 'Vikram', 'Good', '₹2,500');
const _yamahaHs5Monitor = CatItem('abe7be610ed98807', 'Yamaha HS5 Monitor', 'Tara', 'Good', '₹20,000');
const _luvlapStroller = CatItem('fca0c75c8974a651', 'LuvLap Stroller', 'Nikhil', 'New', '₹2,000');
const _highFeedingChairs = CatItem('6b82bb49fdfcd6fc', 'High Feeding Chairs', 'Zoya', 'Like new', '₹3,000');
const _picabooCarSeat = CatItem('066703f90d075ffe', 'Picaboo Car Seat', 'Arjun', 'Like new', '₹2,000');
const _schnellBicycle = CatItem('dc38f6effd290475', 'Schnell Bicycle', 'Priya', 'Like new', '₹4,000');
const _mokaRCDriftCar = CatItem('78e69e516dd283ae', 'MOKA R/C Drift Car', 'Dev', 'New', '₹2,865');
const _curvedAquarium = CatItem('5aac34ec0f239798', 'Curved Aquarium', 'Ananya', 'Like new', '₹1,000');
const _adaAquaSoil = CatItem('fdeff11b0f8deb84', 'ADA Aqua Soil', 'Ishaan', 'New', '₹4,000');
const _sunsunCanisterFilter = CatItem('13d391f2bb109fd8', 'Sunsun Canister Filter', 'Sana', 'Good', '₹2,200');
const _bluepet150LTank = CatItem('361c5fa78516a5e0', 'Bluepet 150L Tank', 'Vikram', 'Good', '₹12,000');
const _glassFishTank = CatItem('07d89ddbe9876271', 'Glass Fish Tank', 'Tara', 'Good', '₹700');
const _btwinRockriderSt100 = CatItem('671b388d7ec99ef5', 'Btwin Rockrider ST100', 'Aarav', 'Like new', '₹9,500');
const _dumbbellSet20Kg = CatItem('555f18bf3967c745', 'Dumbbell set 20 kg', 'Diya', 'Good', '₹3,200');
const _powermaxTdm98Treadmill = CatItem('61eaec51c860dcf4', 'Powermax TDM-98 treadmill', 'Kabir', 'Good', '₹18,000');
const _sgCricketKit = CatItem('63f5f42c924b9e6f', 'SG cricket kit', 'Meera', 'Like new', '₹4,500');
const _yonexAstrox88 = CatItem('81f10539d433941a', 'Yonex Astrox 88', 'Rohan', 'Like new', '₹6,800');
const _lg7KgFrontLoad = CatItem('bca34900411405fb', 'LG 7 kg front load', 'Ananya', 'Good', '₹14,500');
const _samsung253LFridge = CatItem('7da4589f7618731e', 'Samsung 253 L fridge', 'Ishaan', 'Good', '₹16,000');
const _daikin15TSplitAc = CatItem('524ae89d3db176aa', 'Daikin 1.5 T split AC', 'Zoya', 'Like new', '₹24,000');
const _ifb25LConvection = CatItem('7329a2ddb51bd674', 'IFB 25 L convection', 'Arjun', 'Like new', '₹6,500');
const _symphonyAirCooler = CatItem('7050d4ae15c927ec', 'Symphony air cooler', 'Nikhil', 'Good', '₹4,200');
const _steelbirdFullFace = CatItem('e4bae966e8e6feee', 'Steelbird full-face', 'Sara', 'Like new', '₹2,200');
const _alloysSetOf4 = CatItem('fb45ceb6fce2177b', '15" alloys, set of 4', 'Vikram', 'Good', '₹18,000');
const _pioneerCarStereo = CatItem('b626d7765c5ab68b', 'Pioneer car stereo', 'Aarav', 'Like new', '₹4,500');
const _reRidingJacket = CatItem('de42580efba38e9a', 'RE riding jacket', 'Diya', 'Good', '₹5,500');
const _cretaSeatCovers = CatItem('8fce5bf988bfe222', 'Creta seat covers', 'Kabir', 'New', '₹3,000');
const _philipsAirFryer = CatItem('b88669e3caf0c385', 'Philips air fryer', 'Meera', 'Like new', '₹4,200');
const _preethiMixerGrinder = CatItem('7b63f37a8657da7f', 'Preethi mixer grinder', 'Rohan', 'Good', '₹2,800');
const _deLonghiEspresso = CatItem('b4fa4cca6a9fd379', 'De\'Longhi espresso', 'Ananya', 'Like new', '₹11,500');
const _monsteraInCeramicPot = CatItem('ec3bed9f7403b7c0', 'Monstera in ceramic pot', 'Ishaan', 'New', '₹1,200');
const _brassPoojaThali = CatItem('3dbc59a5541a2208', 'Brass pooja thali', 'Zoya', 'Like new', '₹1,800');
const _boschGsb500WDrill = CatItem('552f5c4722a5ef8d', 'Bosch GSB 500 W drill', 'Arjun', 'Like new', '₹2,600');
const _honda2KvaGenerator = CatItem('181e5c5a6f31b9f4', 'Honda 2 kVA generator', 'Nikhil', 'Good', '₹38,000');
const _stanley60PcToolbox = CatItem('8628ccadba9a9ba7', 'Stanley 60-pc toolbox', 'Sara', 'Like new', '₹3,400');
const _tapariaHandToolSet = CatItem('ca2ea4f12a592c40', 'Taparia hand tool set', 'Vikram', 'Good', '₹1,500');
const _planetaryMixer7L = CatItem('59bde40478d85f48', '7 L planetary mixer', 'Aarav', 'Good', '₹22,000');
const _harryPotterBoxSet = CatItem('090f75ee5f673b48', 'Harry Potter box set', 'Diya', 'Like new', '₹2,400');
const _catanBoardGame = CatItem('eb593c327d1bb343', 'Catan board game', 'Kabir', 'Like new', '₹2,100');
const _celestron70Mm = CatItem('9a023719e45c3049', 'Celestron 70 mm', 'Meera', 'Good', '₹7,500');
const _abbeyRoadLp = CatItem('09b67d4f6d779f23', 'Abbey Road LP', 'Rohan', 'Good', '₹2,800');
const _onePieceVol110 = CatItem('99bb348060a01e97', 'One Piece vol. 1–10', 'Ananya', 'Good', '₹3,000');
const _fabricSofa3Seater = CatItem('ba87bf7c343cf4c6', '3-seater fabric sofa', 'Ishaan', 'Good', '₹14,000');
const _greenSoulErgoChair = CatItem('b9b8110083451185', 'Green Soul ergo chair', 'Zoya', 'Like new', '₹7,500');
const _studyDeskWithDrawer = CatItem('bbc376e66929e96f', 'Study desk with drawer', 'Arjun', 'Good', '₹4,500');
const _queenBedMattress = CatItem('35f26db36eaa9060', 'Queen bed + mattress', 'Nikhil', 'Good', '₹16,000');
const _woodenTvUnit = CatItem('029ca63eaf1ce567', 'Wooden TV unit', 'Sara', 'Like new', '₹5,200');
const _nikeDunkLowPanda = CatItem('c25f89957f6a60dc', 'Nike Dunk Low Panda', 'Vikram', 'Like new', '₹7,200');
const _coachToteBag = CatItem('099b2be6da274ae7', 'Coach tote bag', 'Aarav', 'Good', '₹9,500');
const _atCabinTrolley = CatItem('e676594ac18c70a5', 'AT cabin trolley', 'Diya', 'Like new', '₹3,800');
const _banarasiSilkSaree = CatItem('0dfa0de248d3fbfd', 'Banarasi silk saree', 'Kabir', 'Like new', '₹6,500');
const _leviSDenimJacket = CatItem('1a2a61b8093e5c3c', 'Levi\'s denim jacket', 'Meera', 'Good', '₹2,200');
const _dysonSupersonic = CatItem('a98da5d9c5d38ccc', 'Dyson Supersonic', 'Rohan', 'Like new', '₹22,000');
const _philipsOneblade = CatItem('ce958df549f02538', 'Philips OneBlade', 'Ananya', 'Like new', '₹1,800');
const _omronBpMonitor = CatItem('38430f89228abb01', 'Omron BP monitor', 'Ishaan', 'Good', '₹1,500');
const _lifelongMassageGun = CatItem('935e1a439aac5b0f', 'Lifelong massage gun', 'Zoya', 'Like new', '₹2,200');
const _diorSauvage100Ml = CatItem('f11e939c23cd04ef', 'Dior Sauvage 100 ml', 'Arjun', 'New', '₹7,800');

/// §05 "Category · Gaming › Consoles" results grid.
const kGamingConsoleResults = [_ps4SlimPad, _switchWithDock, _psVitaConsole, _nintendoDsLite];

// ── Categories (tab order after "For You") ────────────────────────────────
CatSub _s(String label, String art, (double, double, double, double) r, {String? meta, double? labelSize, double padRight = 0}) =>
    CatSub(label, art, r.$1 / 100, r.$2 / 100, r.$3 / 100, r.$4 / 100, meta: meta, labelSize: labelSize, padRight: padRight);

final kCategoryDefs = <CategoryDef>[
  CategoryDef(
    name: 'Electronics',
    explore: 'Electronics',
    title: 'Electronics',
    colors: const CatColors(Color(0xFFC1E5FF), Color(0xFFDCEEFB), Color(0xFF0A2540), Color(0xFFC1E5FF), dark: _dCyan),
    search: 'iPhone 15',
    layout: CatLayout.a,
    icon: 'electronics',
    cue: CueKind.pop,
    posterFocalX: 1.0,
    subs: [
      _s('Phones', 'electronics_phones', (-15.47, -1.98, 130.95, 109.12), labelSize: 14),
      _s('Laptops', 'electronics_laptops', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('PC Components', 'electronics_pc_components', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Audio', 'electronics_audio', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Peripherals', 'electronics_peripherals', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Smartwatches & Fitness Bands', 'electronics_smartwatches_fitness_bands', (-2.86, 18.07, 105.71, 88.1), labelSize: 13),
      _s('TVs & Monitors', 'electronics_tvs_monitors', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Tablets', 'electronics_tablets', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('RAM & Storage', 'electronics_ram_storage', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Desktops', 'electronics_desktops', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Chargers & Power Banks', 'electronics_chargers_power_banks', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Projectors', 'electronics_projectors', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Smart Home', 'electronics_smart_home', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('E-readers', 'electronics_e_readers', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Retro Tech', 'electronics_retro_tech', (-17.5, -4.62, 135, 112.5), labelSize: 14),
    ],
    sellTitle: 'Got a gadget to sell?',
    banners: _banners('b12ac16d1086e489', 'Electronics on Vingo', 'Checked tech, fair prices', 'Shop electronics', 'electronics_laptops', 'Flagships for less'),
    rails: const [
      CatRailSpec('Trending in Electronics', [_iphone16128Gb, _thinkpadT495, _galaxyZFold5, _kingston4GbDdr4, _tpLinkExtender]),
      CatRailSpec('Flagships for less', [_kingston4GbDdr4, _tpLinkExtender, _galaxyZFold5, _thinkpadT495, _iphone16128Gb], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Collectibles',
    explore: 'Collectibles & Art',
    title: 'Collectibles & Art',
    colors: const CatColors(Color(0xFFFFB874), Color(0xFFFDE8CC), Color(0xFF3A1A04), Color(0xFFFFC891), dark: _dOrange),
    search: 'Hot Wheels',
    layout: CatLayout.d,
    icon: 'collectibles',
    cue: CueKind.bounce,
    posterFocalX: 0.5,
    subs: [
      _s('Hot Wheels & Die-cast', 'collectibles_hot_wheels_die_cast', (-15.66, 8.41, 131.31, 98.48), meta: '1:64, Mini GT', labelSize: 15),
      _s('Trading Cards', 'collectibles_trading_cards', (-17.5, 5.84, 135, 101.25), meta: 'Pokémon, cricket', labelSize: 15),
      _s('Action Figures & Figurines', 'collectibles_action_figures_figurines', (-6.38, 21, 112.76, 84.57), meta: 'Marvel, anime', labelSize: 15),
      _s('LEGO', 'collectibles_lego', (-17.5, 5.84, 135, 101.25), meta: 'Sets & minifigs', labelSize: 15),
      _s('Funko Pop', 'collectibles_funko_pop', (-17.5, 5.84, 135, 101.25), meta: 'Vaulted & rare', labelSize: 15),
      _s('Anime Merch', 'collectibles_anime_merch', (-17.5, 5.84, 135, 101.25), meta: 'Figures, plushies', labelSize: 15),
      _s('Sports Memorabilia', 'collectibles_sports_memorabilia', (-3.89, 24.53, 107.78, 80.83), meta: 'Signed bats & jerseys', labelSize: 15),
      _s('Coins & Currency', 'collectibles_coins_currency', (-5.56, 22.5, 111.11, 83.33), meta: 'Old & commemorative', labelSize: 15),
      _s('Art & Handmade', 'collectibles_art_handmade', (-9.92, 15.85, 119.85, 89.88), meta: 'Paintings, crafts', labelSize: 15),
      _s('Stamps', 'collectibles_stamps', (-17.5, 5.84, 135, 101.25), meta: 'First-day covers', labelSize: 15),
      _s('Antiques', 'collectibles_antiques', (-14.91, 9.09, 129.82, 97.37), meta: 'Brass, clocks, decor', labelSize: 15),
      _s('Autographs', 'collectibles_autographs', (-16.92, 6.65, 133.84, 100.38), meta: 'Signed photos & books', labelSize: 15),
      _s('Other Collectibles', 'collectibles_other_collectibles', (-15.66, 8.41, 131.31, 98.48), meta: 'Vintage finds', labelSize: 15),
    ],
    banners: _banners('62521d843f1d5ebc', 'Collectibles & Art on Vingo', 'Rare finds from real collectors', 'Start collecting', 'collectibles_trading_cards', 'Rare finds this week'),
    rails: const [
      CatRailSpec('Trending in Collectibles', [_skylineGtrR34, _miniGtBugattiW16, _pokmonYveltalEx, _mercedes540K, _audiR8Spyder]),
      CatRailSpec('Rare finds this week', [_mercedes540K, _audiR8Spyder, _pokmonYveltalEx, _miniGtBugattiW16, _skylineGtrR34], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Watches',
    explore: 'Watches & Jewellery',
    title: 'Watches & Jewellery',
    colors: const CatColors(Color(0xFFE3CFA0), Color(0xFFF0E4D0), Color(0xFF2B1F06), Color(0xFFF1DDA8), dark: _dYellow),
    search: 'Seiko automatic',
    layout: CatLayout.c,
    icon: 'watches',
    cue: CueKind.wobble,
    posterFocalX: 0.5,
    subs: [
      _s('Analog', 'watches_analog', (-17.5, 10.82, 135, 95.89), meta: 'Seiko, Titan, Rado', labelSize: 17),
      _s('Luxury Watches', 'watches_luxury_watches', (35.43, -4.16, 75.08, 112), meta: 'Rolex, Omega, Tag', labelSize: 15, padRight: 98.77),
      _s('Digital', 'watches_digital', (-17.5, 12.64, 135, 93.94), labelSize: 12),
      _s('Straps & Parts', 'watches_straps_parts', (-17.5, 12.64, 135, 93.94), labelSize: 12),
      _s('Silver', 'watches_silver', (-11.68, -10.7, 123.35, 118.56), labelSize: 13),
      _s('Fashion Jewellery', 'watches_fashion_jewellery', (-2.02, 7, 104.05, 100), labelSize: 13),
      _s('Gold & Diamond', 'watches_gold_diamond', (-0.46, 9.43, 100.92, 97), labelSize: 13),
    ],
    sellTitle: 'Got a watch to sell?',
    banners: _banners('d25e32030f041fc4', 'Watches & Jewellery on Vingo', 'Every piece, checked by Vingo.', 'Shop watches', 'watches_digital', 'Fresh on the wrist'),
    rails: const [
      CatRailSpec('Trending in Watches', [_hamiltonAnalog, _tommyHilfiger, _hmtMaurya, _radoAutomatic, _vintageSeikoChrono]),
      CatRailSpec('Fresh on the wrist', [_radoAutomatic, _vintageSeikoChrono, _hmtMaurya, _tommyHilfiger, _hamiltonAnalog], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Gaming',
    explore: 'Gaming',
    title: 'Gaming Gear',
    colors: const CatColors(Color(0xFFA3B8FF), Color(0xFFE0E7FC), Color(0xFF0B1A4A), Color(0xFFB9C8FF), dark: _dLavender),
    search: 'PS5 controller',
    layout: CatLayout.c,
    icon: 'gaming',
    cue: CueKind.dance,
    posterFocalX: 0.5,
    subs: [
      _s('Consoles', 'gaming_consoles', (-17.5, 10.82, 135, 95.89), meta: 'PS5, Xbox, Switch', labelSize: 17),
      _s('Games', 'gaming_games', (35.43, -4.16, 75.08, 112), meta: 'Discs & cartridges', labelSize: 15, padRight: 98.77),
      _s('Accessories', 'gaming_accessories', (-17.5, 12.64, 135, 93.94), labelSize: 11),
      _s('Gaming PCs', 'gaming_gaming_pcs', (-17.5, 12.64, 135, 93.94), labelSize: 12),
      _s('Retro Consoles', 'gaming_retro_consoles', (-13.58, -13.67, 127.17, 122.22), labelSize: 13),
      _s('Streaming Gear', 'gaming_streaming_gear', (-0.46, 9.43, 100.92, 97), labelSize: 13),
    ],
    banners: const [
      CatBanner('$kCatAssets/banner/b31fdc57c052647b.jpg', 'Gaming Gear on Vingo', 'Level up for less', 'Shop gaming'),
      CatBanner('$kCatAssets/banner/74e0d41115236cba.jpg', 'Retro corner', 'Fresh drops today', 'Explore retro', body: 'Handhelds, cartridges and more.'),
      CatBanner('$kCatAssets/banner/5449feb4ada8fcc0.jpg', 'Bid smarter', 'Set a max. We bid for you.', 'How bidding works', body: 'Win it for less than retail.'),
    ],
    rails: const [
      CatRailSpec('Trending in Gaming', [_ps4SlimPad, _switchWithDock, _psVitaConsole, _nintendoDsLite], trending: {0, 1}),
      CatRailSpec('Fresh drops today', [_zotacRtx3080, _ryzen5600XPc, _avermediaCapture, _redgearKeyboard], trending: {}),
      CatRailSpec('Game night bundles', [_ps4GameDiscs13, _wiiGamesBundle, _ps4DiscsGtaV], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Photography',
    explore: 'Photography',
    title: 'Photography & Drones',
    colors: const CatColors(Color(0xFFEDE58A), Color(0xFFF4EEC4), Color(0xFF2E2A05), Color(0xFFEDE58A), dark: _dYellow),
    search: 'Sony a7 III',
    layout: CatLayout.b,
    icon: 'photography',
    cue: CueKind.flash,
    posterFocalX: 0.75,
    subs: [
      _s('Cameras', 'photography_cameras', (-17.5, 7.97, 135, 98.96), labelSize: 13),
      _s('Photography Accessories', 'photography_photography_accessories', (-17.5, 7.97, 135, 98.96), labelSize: 10),
      _s('Drone', 'photography_drone', (-17.5, 7.97, 135, 98.96), labelSize: 13),
    ],
    banners: _banners('0ff4b70e09e13bdd', 'Photography & Drones on Vingo', 'Gear that earned its shots', 'Shop cameras', 'photography_drone', 'Lenses for less'),
    rails: const [
      CatRailSpec('Trending in Photography', [_canonEos1500D, _nikonD5200Lens, _djiNeo2Combo, _fujifilm35MmF2, _sovietZenitCamera]),
      CatRailSpec('Lenses for less', [_fujifilm35MmF2, _sovietZenitCamera, _djiNeo2Combo, _nikonD5200Lens, _canonEos1500D], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Music',
    explore: 'Music',
    title: 'Musical Instruments',
    colors: const CatColors(Color(0xFFC4AEF5), Color(0xFFE9E4FB), Color(0xFF1C1040), Color(0xFFD3C3FA), dark: _dPurple),
    search: 'Yamaha guitar',
    layout: CatLayout.c,
    icon: 'music',
    cue: CueKind.beat,
    posterFocalX: 0.55,
    subs: [
      _s('Guitar / Bass', 'music_guitar_bass', (-17.5, 10.82, 135, 95.89), meta: 'Acoustic, electric', labelSize: 17),
      _s('Keyboard / Piano', 'music_keyboard_piano', (43.52, 5.15, 66.47, 99.15), meta: '61 & 88 keys', labelSize: 14.5, padRight: 98.77),
      _s('Amp & Effects', 'music_amp_effects', (-17.5, 12.64, 135, 93.94), labelSize: 12),
      _s('Studio / DJ', 'music_studio_dj', (-17.5, 12.64, 135, 93.94), labelSize: 12),
      _s('Drums', 'music_drums', (-13.58, -13.67, 127.17, 122.22), labelSize: 13),
      _s('Indian Classical', 'music_indian_classical', (-13.58, -13.67, 127.17, 122.22), labelSize: 13),
      _s('Wind & Brass', 'music_wind_brass', (-1.37, 6.52, 102.75, 98.75), labelSize: 13),
      _s('Music Accessories', 'music_music_accessories', (41.43, 3.62, 68.53, 102.22), labelSize: 12, padRight: 98.77),
    ],
    banners: _banners('c20c19186a976c3f', 'Musical Instruments on Vingo', 'Instruments with a story', 'Shop instruments', 'music_keyboard_piano', 'Studio picks'),
    rails: const [
      CatRailSpec('Trending in Music', [_yamahaAcoustic, _yamaha61Keyboard, _sennheiserXsMic, _zabelCondenserMic, _yamahaHs5Monitor]),
      CatRailSpec('Studio picks', [_zabelCondenserMic, _yamahaHs5Monitor, _sennheiserXsMic, _yamaha61Keyboard, _yamahaAcoustic], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Baby',
    explore: 'Baby',
    title: 'Baby Essentials',
    colors: const CatColors(Color(0xFFFFC3D7), Color(0xFFFCE2EA), Color(0xFF3D0F22), Color(0xFFFFC3D7), dark: _dPink),
    search: 'baby stroller',
    layout: CatLayout.a,
    icon: 'kids_baby',
    cue: CueKind.tap,
    posterFocalX: 0.75,
    subs: [
      _s('Strollers & Prams', 'baby_strollers_prams', (-0.79, 20.17, 101.57, 84.65), labelSize: 14),
      _s('Toys & Games', 'baby_toys_games', (-9.14, 7.59, 118.28, 98.57), labelSize: 14),
      _s('Ride-ons & Cycles', 'baby_ride_ons_cycles', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Car Seats', 'baby_car_seats', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Baby Gear', 'baby_baby_gear', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Cribs & Furniture', 'baby_cribs_furniture', (-2.36, 17.71, 104.72, 87.26), labelSize: 14),
      _s('Feeding & Nursing', 'baby_feeding_nursing', (-3.98, 14.04, 107.96, 89.96), labelSize: 14),
      _s('Baby Safety', 'baby_baby_safety', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Kids Books', 'baby_kids_books', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Maternity', 'baby_maternity', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Clothing & Footwear', 'baby_clothing_footwear', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('School Supplies', 'baby_school_supplies', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
    ],
    sellTitle: 'Got baby gear to sell?',
    banners: _banners('236794f9a04b5145', 'Baby Essentials on Vingo', 'Gently used. Loved twice.', 'Shop baby gear', 'baby_toys_games', 'Gently used, like new'),
    rails: const [
      CatRailSpec('Trending in Baby', [_luvlapStroller, _highFeedingChairs, _picabooCarSeat, _schnellBicycle, _mokaRCDriftCar]),
      CatRailSpec('Gently used, like new', [_schnellBicycle, _mokaRCDriftCar, _picabooCarSeat, _highFeedingChairs, _luvlapStroller], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Pets',
    explore: 'Pets',
    title: 'Pets & Pet Supplies',
    colors: const CatColors(Color(0xFF9FE0D6), Color(0xFFD9F2EE), Color(0xFF06302B), Color(0xFF9FE0D6), dark: _dCyan),
    search: 'dog crate',
    layout: CatLayout.b,
    icon: 'pets',
    cue: CueKind.step,
    posterFocalX: 0.85,
    subs: [
      _s('Aquariums & Supplies', 'pets_aquariums_supplies', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Beds, Cages & Carriers', 'pets_beds_cages_carriers', (-5.56, 22.5, 111.11, 83.33), labelSize: 13),
      _s('Accessories', 'pets_accessories', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Toys', 'pets_toys', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Grooming & Health', 'pets_grooming_health', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Food & Treats', 'pets_food_treats', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Live Animals', 'pets_live_animals', (-11.61, 13.93, 123.21, 92.41), labelSize: 13),
    ],
    banners: _banners('f2133b70764ce333', 'Pets & Pet Supplies on Vingo', 'Everything for your best friend', 'Shop pet supplies', 'pets_beds_cages_carriers', 'Cosy picks for pets'),
    rails: const [
      CatRailSpec('Trending in Pets', [_curvedAquarium, _adaAquaSoil, _sunsunCanisterFilter, _bluepet150LTank, _glassFishTank]),
      CatRailSpec('Cosy picks for pets', [_bluepet150LTank, _glassFishTank, _sunsunCanisterFilter, _adaAquaSoil, _curvedAquarium], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Sports',
    explore: 'Sports',
    title: 'Sports & Cycling',
    colors: const CatColors(Color(0xFF9EE3B5), Color(0xFFDDF5E5), Color(0xFF06301A), Color(0xFF9EE3B5), dark: _dGreen),
    search: 'Btwin cycle',
    layout: CatLayout.a,
    icon: 'sports',
    cue: CueKind.bounce,
    posterFocalX: 0.95,
    subs: [
      _s('Bicycles', 'sports_bicycles', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Gym Equipment', 'sports_gym_equipment', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Cardio Machines', 'sports_cardio_machines', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('E-bikes', 'sports_e_bikes', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Cricket', 'sports_cricket', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Racquet Sports', 'sports_racquet_sports', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Cycling Gear', 'sports_cycling_gear', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Camping & Trekking', 'sports_camping_trekking', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Yoga', 'sports_yoga', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Football', 'sports_football', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Skating', 'sports_skating', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Boxing', 'sports_boxing', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Swimming', 'sports_swimming', (25.08, -4.16, 87.11, 112), labelSize: 10.5, padRight: 114.9),
    ],
    banners: _banners('6ac00c042f3947fb', 'Sports & Cycling on Vingo', 'Gear up, spend less', 'Shop sports', 'sports_gym_equipment', 'Gym at home'),
    rails: const [
      CatRailSpec('Trending in Sports', [_btwinRockriderSt100, _dumbbellSet20Kg, _powermaxTdm98Treadmill, _sgCricketKit, _yonexAstrox88]),
      CatRailSpec('Gym at home', [_sgCricketKit, _yonexAstrox88, _powermaxTdm98Treadmill, _dumbbellSet20Kg, _btwinRockriderSt100], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Appliances',
    explore: 'Appliances',
    title: 'Home Appliances',
    colors: const CatColors(Color(0xFFB9CCE0), Color(0xFFE3EAF2), Color(0xFF102033), Color(0xFFC4D6EA), dark: _dBlue),
    search: 'LG washing machine',
    layout: CatLayout.a,
    icon: 'appliances',
    cue: CueKind.pop,
    posterFocalX: 0.85,
    subs: [
      _s('Washing Machines', 'appliances_washing_machines', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Refrigerators', 'appliances_refrigerators', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Air Conditioners', 'appliances_air_conditioners', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Microwaves & Ovens', 'appliances_microwaves_ovens', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Fans & Coolers', 'appliances_fans_coolers', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Water Purifiers', 'appliances_water_purifiers', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Geysers', 'appliances_geysers', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Chimneys & Dishwashers', 'appliances_chimneys_dishwashers', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Air Purifiers', 'appliances_air_purifiers', (-17.5, -4.62, 135, 112.5), labelSize: 14),
    ],
    sellTitle: 'Got an appliance to sell?',
    banners: _banners('5cd32fbee7f8f3f8', 'Home Appliances on Vingo', 'Big buys, smaller prices', 'Shop appliances', 'appliances_refrigerators', 'Summer cooling'),
    rails: const [
      CatRailSpec('Trending in Appliances', [_lg7KgFrontLoad, _samsung253LFridge, _daikin15TSplitAc, _ifb25LConvection, _symphonyAirCooler]),
      CatRailSpec('Summer cooling', [_ifb25LConvection, _symphonyAirCooler, _daikin15TSplitAc, _samsung253LFridge, _lg7KgFrontLoad], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Car & Bike',
    explore: 'Car & Bike',
    title: 'Car & Bike Accessories',
    colors: const CatColors(Color(0xFFC7C9D1), Color(0xFFECEDF0), Color(0xFF1A1C22), Color(0xFFD3D5DC), dark: _dGrey),
    search: 'car seat covers',
    layout: CatLayout.b,
    icon: 'car_bike',
    cue: CueKind.step,
    posterFocalX: 0.9,
    subs: [
      _s('Alloys & Tyres', 'carbike_alloys_tyres', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Helmets & Riding Gear', 'carbike_helmets_riding_gear', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Car Audio', 'carbike_car_audio', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Bike Accessories', 'carbike_bike_accessories', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Interior & Exterior', 'carbike_interior_exterior', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Spare Parts', 'carbike_spare_parts', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Care & Cleaning', 'carbike_care_cleaning', (-17.5, 5.84, 135, 101.25), labelSize: 13),
    ],
    banners: _banners('fa58ff720b6371e4', 'Car & Bike Accessories on Vingo', 'Upgrade the ride', 'Shop accessories', 'carbike_helmets_riding_gear', 'Ride-ready picks'),
    rails: const [
      CatRailSpec('Trending in Car & Bike', [_steelbirdFullFace, _alloysSetOf4, _pioneerCarStereo, _reRidingJacket, _cretaSeatCovers]),
      CatRailSpec('Ride-ready picks', [_reRidingJacket, _cretaSeatCovers, _pioneerCarStereo, _alloysSetOf4, _steelbirdFullFace], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Home & Garden',
    explore: 'Home & Garden',
    title: 'Home & Garden',
    colors: const CatColors(Color(0xFFC5E59A), Color(0xFFE7F0D2), Color(0xFF16300A), Color(0xFFC5E59A), dark: _dGreen),
    search: 'air fryer',
    layout: CatLayout.a,
    icon: 'gardening',
    cue: CueKind.sway,
    posterFocalX: 0.5,
    subs: [
      _s('Air Fryers & OTGs', 'homegarden_air_fryers_otgs', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Mixers & Blenders', 'homegarden_mixers_blenders', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Coffee Machines', 'homegarden_coffee_machines', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Vacuum Cleaners', 'homegarden_vacuum_cleaners', (-10.97, 5.12, 121.94, 101.62), labelSize: 14),
      _s('Small Appliances', 'homegarden_small_appliances', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Lighting', 'homegarden_lighting', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Wall Decor', 'homegarden_wall_decor', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Plants', 'homegarden_plants', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Rugs & Bedding', 'homegarden_rugs_bedding', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Cookware', 'homegarden_cookware', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Showpieces', 'homegarden_showpieces', (-17.5, -4.62, 135, 112.5), labelSize: 14),
      _s('Festive & Pooja', 'homegarden_festive_pooja', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Pots & Planters', 'homegarden_pots_planters', (-12.86, 2.57, 125.71, 104.76), labelSize: 14),
      _s('Garden Tools', 'homegarden_garden_tools', (-17.5, -4.62, 135, 112.5), labelSize: 14),
    ],
    banners: _banners('7d38c9e76c304e60', 'Home & Garden on Vingo', 'Make it feel like home', 'Shop home', 'homegarden_mixers_blenders', 'Balcony makeover'),
    rails: const [
      CatRailSpec('Trending in Home & Garden', [_philipsAirFryer, _preethiMixerGrinder, _deLonghiEspresso, _monsteraInCeramicPot, _brassPoojaThali]),
      CatRailSpec('Balcony makeover', [_monsteraInCeramicPot, _brassPoojaThali, _deLonghiEspresso, _preethiMixerGrinder, _philipsAirFryer], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Tools',
    explore: 'Tools & DIY',
    title: 'Tools & DIY',
    colors: const CatColors(Color(0xFFFFCF66), Color(0xFFFFF0CC), Color(0xFF3A2A00), Color(0xFFFFD780), dark: _dYellow),
    search: 'Bosch drill',
    layout: CatLayout.d,
    icon: 'tools',
    cue: CueKind.wobble,
    posterFocalX: 0.9,
    subs: [
      _s('Power Tools', 'tools_power_tools', (-17.5, 5.84, 135, 101.25), meta: 'Drills, grinders', labelSize: 15),
      _s('Hand Tools', 'tools_hand_tools', (-14.91, 9.09, 129.82, 97.37), meta: 'Spanners, hammers', labelSize: 15),
      _s('Generators & Compressors', 'tools_generators_compressors', (-13.69, 10.8, 127.37, 95.53), meta: 'Gensets, air', labelSize: 15),
      _s('Shop & Billing Equipment', 'tools_shop_billing_equipment', (-15.66, 8.41, 131.31, 98.48), meta: 'POS, scales', labelSize: 15),
      _s('Cafe & Bakery Equipment', 'tools_cafe_bakery_equipment', (-13.69, 10.8, 127.37, 95.53), meta: 'Ovens, mixers', labelSize: 15),
      _s('Measuring Tools', 'tools_measuring_tools', (-15.66, 8.41, 131.31, 98.48), meta: 'Tapes, levels', labelSize: 15),
      _s('Workshop Machines', 'tools_workshop_machines', (-13.69, 10.8, 127.37, 95.53), meta: 'Lathes, saws', labelSize: 15),
      _s('Salon Equipment', 'tools_salon_equipment', (-13.69, 10.8, 127.37, 95.53), meta: 'Chairs, dryers', labelSize: 15),
      _s('Toolboxes', 'tools_toolboxes', (-17.5, 5.84, 135, 101.25), meta: 'Kits & chests', labelSize: 15),
    ],
    banners: _banners('934cab7b900fcbdf', 'Tools & DIY on Vingo', 'Pro tools, second-hand prices', 'Shop tools', 'tools_hand_tools', 'For the workshop'),
    rails: const [
      CatRailSpec('Trending in Tools', [_boschGsb500WDrill, _honda2KvaGenerator, _stanley60PcToolbox, _tapariaHandToolSet, _planetaryMixer7L]),
      CatRailSpec('For the workshop', [_tapariaHandToolSet, _planetaryMixer7L, _stanley60PcToolbox, _honda2KvaGenerator, _boschGsb500WDrill], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Books',
    explore: 'Books & Hobbies',
    title: 'Books & Hobbies',
    colors: const CatColors(Color(0xFF9ED9EC), Color(0xFFDFF2F8), Color(0xFF062C38), Color(0xFFA8E0F0), dark: _dBlue),
    search: 'Harry Potter set',
    layout: CatLayout.c,
    icon: 'books',
    cue: CueKind.tilt,
    posterFocalX: 1.0,
    subs: [
      _s('Books', 'books_books', (-17.5, 10.82, 135, 95.89), meta: 'Fiction, exam prep', labelSize: 17),
      _s('Comics & Manga', 'books_comics_manga', (35.43, -4.16, 75.08, 112), meta: 'Marvel, manga', labelSize: 15, padRight: 98.77),
      _s('Board Games', 'books_board_games', (-17.5, 12.64, 135, 93.94), labelSize: 12),
      _s('Model Kits & Puzzles', 'books_model_kits_puzzles', (-17.5, 12.64, 135, 93.94), labelSize: 12),
      _s('Vinyl & CDs', 'books_vinyl_cds', (-13.58, -13.67, 127.17, 122.22), labelSize: 13),
      _s('Telescopes', 'books_telescopes', (-11.68, -10.7, 123.35, 118.56), labelSize: 13),
      _s('RC & 3D Printing', 'books_rc_3d_printing', (-2.02, 7, 104.05, 100), labelSize: 13),
      _s('Stationery', 'books_stationery', (35.43, -4.16, 75.08, 112), labelSize: 13, padRight: 98.77),
    ],
    banners: _banners('24eeabcd7ac67741', 'Books & Hobbies on Vingo', 'Stories and side quests', 'Shop books', 'books_comics_manga', 'Weekend hobbies'),
    rails: const [
      CatRailSpec('Trending in Books', [_harryPotterBoxSet, _catanBoardGame, _celestron70Mm, _abbeyRoadLp, _onePieceVol110]),
      CatRailSpec('Weekend hobbies', [_abbeyRoadLp, _onePieceVol110, _celestron70Mm, _catanBoardGame, _harryPotterBoxSet], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Furniture',
    explore: 'Furniture',
    title: 'Furniture',
    colors: const CatColors(Color(0xFFCFAF8E), Color(0xFFEFE3D6), Color(0xFF2E1E0C), Color(0xFFE2C7A8), dark: _dRed),
    search: 'study table',
    layout: CatLayout.c,
    icon: 'furniture',
    cue: CueKind.sway,
    posterFocalX: 1.0,
    subs: [
      _s('Sofas & Recliners', 'furniture_sofas_recliners', (-17.5, 10.82, 135, 95.89), meta: '3-seaters, recliners', labelSize: 17),
      _s('Office & Gaming Chairs', 'furniture_office_gaming_chairs', (35.43, -4.16, 75.08, 112), meta: 'Ergonomic, gaming', labelSize: 15, padRight: 98.77),
      _s('Study & Work Desks', 'furniture_study_work_desks', (-12.87, 18.62, 125.75, 87.5), labelSize: 12),
      _s('Beds & Mattresses', 'furniture_beds_mattresses', (-17.5, 12.64, 135, 93.94), labelSize: 12),
      _s('Wardrobes & Storage', 'furniture_wardrobes_storage', (-0.46, 9.43, 100.92, 97), labelSize: 13),
      _s('Dining & Coffee Tables', 'furniture_dining_coffee_tables', (-2.02, 7, 104.05, 100), labelSize: 13),
      _s('TV Units & Shelves', 'furniture_tv_units_shelves', (-2.02, 7, 104.05, 100), labelSize: 13),
    ],
    sellTitle: 'Got furniture to sell?',
    banners: _banners('bf8e9d04932462c4', 'Furniture on Vingo', 'Moving out? Moving in.', 'Shop furniture', 'furniture_office_gaming_chairs', 'Room makeovers'),
    rails: const [
      CatRailSpec('Trending in Furniture', [_fabricSofa3Seater, _greenSoulErgoChair, _studyDeskWithDrawer, _queenBedMattress, _woodenTvUnit]),
      CatRailSpec('Room makeovers', [_queenBedMattress, _woodenTvUnit, _studyDeskWithDrawer, _greenSoulErgoChair, _fabricSofa3Seater], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Fashion',
    explore: 'Clothing',
    title: 'Clothing, Shoes & Accessories',
    colors: const CatColors(Color(0xFFE4B5F0), Color(0xFFF6E6FA), Color(0xFF2F0B3A), Color(0xFFEBC4F5), dark: _dPurple),
    search: 'Nike Dunk',
    layout: CatLayout.d,
    icon: 'fashion',
    cue: CueKind.tilt,
    posterFocalX: 0.9,
    subs: [
      _s('Sneakers', 'fashion_sneakers', (-17.5, 5.84, 135, 101.25), meta: 'Nike, Adidas', labelSize: 15),
      _s('Handbags & Wallets', 'fashion_handbags_wallets', (-13.69, 10.8, 127.37, 95.53), meta: 'Totes, wallets', labelSize: 15),
      _s('Backpacks & Luggage', 'fashion_backpacks_luggage', (-13.69, 10.8, 127.37, 95.53), meta: 'Trolleys, bags', labelSize: 15),
      _s('Ethnic Wear', 'fashion_ethnic_wear', (-17.5, 5.84, 135, 101.25), meta: 'Kurtas, sarees', labelSize: 15),
      _s('Streetwear', 'fashion_streetwear', (-17.5, 5.84, 135, 101.25), meta: 'Hoodies, tees', labelSize: 15),
      _s('Sports Shoes', 'fashion_sports_shoes', (-17.5, 5.84, 135, 101.25), meta: 'Running, training', labelSize: 15),
      _s('Sunglasses & Accessories', 'fashion_sunglasses_accessories', (-5.56, 22.5, 111.11, 83.33), meta: 'Shades, belts, caps', labelSize: 15),
      _s('Women\'s Clothing', 'fashion_womens_clothing', (-13.69, 10.8, 127.37, 95.53), meta: 'Dresses, tops', labelSize: 15),
      _s('Men\'s Clothing', 'fashion_mens_clothing', (-17.5, 5.84, 135, 101.25), meta: 'Shirts, jackets', labelSize: 15),
      _s('Footwear', 'fashion_footwear', (-17.5, 5.84, 135, 101.25), meta: 'Sandals, formals', labelSize: 15),
    ],
    banners: _banners('87cbe4c79e47e15d', 'Clothing, Shoes & Accessories on Vingo', 'Pre-loved, still in style', 'Shop fashion', 'fashion_handbags_wallets', 'Sneaker drops'),
    rails: const [
      CatRailSpec('Trending in Fashion', [_nikeDunkLowPanda, _coachToteBag, _atCabinTrolley, _banarasiSilkSaree, _leviSDenimJacket]),
      CatRailSpec('Sneaker drops', [_banarasiSilkSaree, _leviSDenimJacket, _atCabinTrolley, _coachToteBag, _nikeDunkLowPanda], trending: {}),
    ],
  ),
  CategoryDef(
    name: 'Beauty',
    explore: 'Beauty',
    title: 'Beauty & Health',
    colors: const CatColors(Color(0xFFEBA58C), Color(0xFFFDE4D6), Color(0xFF3A1408), Color(0xFFF4BCA6), dark: _dPink),
    search: 'Dyson Airwrap',
    layout: CatLayout.b,
    icon: 'beauty',
    cue: CueKind.flash,
    posterFocalX: 0.85,
    subs: [
      _s('Perfumes', 'beauty_perfumes', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Grooming', 'beauty_grooming', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Hair Tools', 'beauty_hair_tools', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Massagers', 'beauty_massagers', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Health Monitors', 'beauty_health_monitors', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Mobility Aids', 'beauty_mobility_aids', (-17.5, 5.84, 135, 101.25), labelSize: 13),
      _s('Makeup & Skincare', 'beauty_makeup_skincare', (-17.5, 5.84, 135, 101.25), labelSize: 13),
    ],
    banners: _banners('33575b7645990022', 'Beauty & Health on Vingo', 'Feel good, pay less', 'Shop beauty', 'beauty_grooming', 'Self-care picks'),
    rails: const [
      CatRailSpec('Trending in Beauty', [_dysonSupersonic, _philipsOneblade, _omronBpMonitor, _lifelongMassageGun, _diorSauvage100Ml]),
      CatRailSpec('Self-care picks', [_lifelongMassageGun, _diorSauvage100Ml, _omronBpMonitor, _philipsOneblade, _dysonSupersonic], trending: {}),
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

/// More Finds theme (More Finds · spec 2488:212): header #E2E2E8 · tint #F2F2F5 · scrim #1F1F26.
const kMoreFindsColors = CatColors(Color(0xFFE2E2E8), Color(0xFFF2F2F5), Color(0xFF1F1F26), Color(0xFF1F1F26), dark: _dGrey);

/// Category · More Finds · full screen (2486:19628): the eight listings of the mock, newest first.
const kMoreFindsFeatured = [
  CatItem('090f75ee5f673b48', 'Harry Potter box set', 'Rohan', 'Like new', '₹2,400'),
  CatItem('9a023719e45c3049', 'Celestron 70 mm', 'Meera', 'Good', '₹7,500'),
  CatItem('8628ccadba9a9ba7', 'Stanley 60-pc toolbox', 'Sara', 'Like new', '₹3,400'),
  CatItem('1a2a61b8093e5c3c', "Levi's denim jacket", 'Kabir', 'Good', '₹2,200'),
  CatItem('029ca63eaf1ce567', 'Wooden TV unit', 'Ishaan', 'Like new', '₹5,200'),
  CatItem('eb593c327d1bb343', 'Catan board game', 'Diya', 'Like new', '₹2,100'),
  CatItem('935e1a439aac5b0f', 'Lifelong massage gun', 'Zoya', 'Like new', '₹2,200'),
  CatItem('e676594ac18c70a5', 'AT cabin trolley', 'Arjun', 'Like new', '₹3,800'),
];

/// "More Finds" feed: the mock's eight listings, then every other listing across the categories
/// (interleaved so the feed mixes categories). Cards drop the revised price on this page.
List<CatItem> get kMoreFindsListings {
  final seen = {for (final f in kMoreFindsFeatured) f.image};
  final lists = [for (final c in kCategoryDefs) c.listings];
  final out = <CatItem>[...kMoreFindsFeatured];
  for (var i = 0; lists.any((l) => i < l.length); i++) {
    for (final l in lists) {
      if (i < l.length && seen.add(l[i].image)) {
        final x = l[i];
        out.add(CatItem(x.image, x.name, x.seller, x.condition, x.price, likes: x.likes));
      }
    }
  }
  return out;
}

/// Quick-filter chips on the results page. Figma specifies them for Gaming › Consoles only;
/// other sub-categories get the generic condition / trust chips.
List<String> quickChips(CategoryDef c, CatSub s) {
  if (c.name == 'Gaming' && s.label == 'Consoles') return const ['PlayStation', 'Xbox', 'Nintendo', 'Handheld', 'Retro'];
  // Quick chips · 03 Categories (2685:2089): Watches › Analog brand chips.
  if (c.name == 'Watches' && s.label == 'Analog') return const ['Seiko', 'Titan', 'Rado', 'Casio'];
  return const ['Like new', 'Verified sellers', 'Under ₹5,000', 'Near me'];
}

// ── Quick chips: what a listing comes with (Dev handoff · Quick chips 2682:7957) ──

/// A fact the seller states about what comes with the item. Quick chips and the filter sheet
/// filter on these; result cards show them as fact tags.
enum Fact {
  bill('Bill'),
  box('Box'),
  warranty('Warranty'),
  sealed('Sealed'),
  original('Original'),
  certificate('Certificate');

  const Fact(this.label);
  final String label;
  String get icon => 'assets/vingo/chips/$name.svg';
}

/// "Which chips, where" (Read me 2738:54004). Search and More Finds: Bill, Box, Warranty, Sealed,
/// Original. Watches: Original, Certificate, Box, Bill, Warranty. Consoles: Box, Bill, Warranty,
/// Original, Sealed. Other categories use the Search set.
const kSearchFacts = [Fact.bill, Fact.box, Fact.warranty, Fact.sealed, Fact.original];
const kWatchFacts = [Fact.original, Fact.certificate, Fact.box, Fact.bill, Fact.warranty];
const kConsoleFacts = [Fact.box, Fact.bill, Fact.warranty, Fact.original, Fact.sealed];

List<Fact> factChips(CategoryDef? c, [CatSub? s]) {
  if (c?.name == 'Watches') return kWatchFacts;
  if (c?.name == 'Gaming') return kConsoleFacts;
  return kSearchFacts;
}

/// What each listing comes with, in the order the seller listed it (card tag order). Keyed by
/// listing photo id. The mock listings carry the facts shown in the Quick chips frames; every
/// other listing gets a stable demo set (see [factsOf]).
const Map<String, List<Fact>> kListingFacts = {
  // 02 Search · "Sony" and 04 Explore · Consoles
  '590a7f20fa27904e': [Fact.bill, Fact.box, Fact.warranty, Fact.original], // Sony Alpha a6000
  '8ea5e46734c1a469': [Fact.bill, Fact.box, Fact.warranty], // PlayStation 5, disc
  '71476a2208a7cfbe': [Fact.box, Fact.bill, Fact.warranty], // Switch with dock
  '23f80106ed5701bd': [Fact.bill, Fact.box], // PS4 Slim + pad
  '95ed756732daaa94': [Fact.box, Fact.original], // PS Vita Console
  '33354e97a9617d4b': [Fact.original], // PS4 Discs · GTA V
  'f046429ecfa76be2': [Fact.original], // Nintendo DS Lite
  'acf41e5e405c34ac': [], // PlayStation 3
  // 03 Categories · Watches › Analog
  '45d4fdace74dfe60': [Fact.original, Fact.certificate, Fact.box, Fact.warranty], // Hamilton Analog
  'a711fcb2c21874cf': [Fact.original, Fact.box, Fact.bill, Fact.warranty], // Tommy Hilfiger
  'acdd8fd5cedfa477': [Fact.original], // HMT Maurya
  '173d1acc4c4ace1c': [Fact.original, Fact.certificate, Fact.box], // Rado Automatic
  '6c7fbb954cc35335': [Fact.bill], // Vintage Seiko Chrono
  'b4158c6567acb263': [Fact.original, Fact.bill], // Casio Edifice chrono
  // 03 Categories · More Finds
  '090f75ee5f673b48': [Fact.original, Fact.box], // Harry Potter box set
  '9a023719e45c3049': [Fact.box, Fact.bill, Fact.warranty], // Celestron 70 mm
  '8628ccadba9a9ba7': [Fact.box, Fact.bill], // Stanley 60-pc toolbox
  '1a2a61b8093e5c3c': [Fact.original], // Levi's denim jacket
  '029ca63eaf1ce567': [Fact.bill], // Wooden TV unit
  'eb593c327d1bb343': [Fact.box, Fact.original], // Catan board game
  '935e1a439aac5b0f': [Fact.box, Fact.bill, Fact.warranty], // Lifelong massage gun
  'e676594ac18c70a5': [Fact.bill, Fact.warranty], // AT cabin trolley
};

/// The listing's facts: [kListingFacts], else a stable demo set derived from the photo id
/// (0–3 facts; sealed only for brand-new items).
List<Fact> factsOf(CatItem i) {
  final known = kListingFacts[i.image];
  if (known != null) return known;
  var h = 0;
  for (final u in i.image.codeUnits) {
    h = (h * 31 + u) & 0x7fffffff;
  }
  final pool = [Fact.bill, Fact.box, Fact.warranty, Fact.original];
  final out = <Fact>[];
  for (var k = 0; k < pool.length; k++) {
    if ((h >> (k * 3)) % 3 == 0) out.add(pool[(k + h) % pool.length]);
  }
  if ((i.condition == 'New' || i.condition == 'Brand new') && h % 4 == 0) out.add(Fact.sealed);
  return out.toSet().toList();
}

/// Price as a number (`₹32,000` → 32000).
int priceOf(CatItem i) => int.tryParse(i.price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

/// 02 Search · "Sony" results (2684:1039), in the mock's order.
const kSonySearchResults = [
  CatItem('590a7f20fa27904e', 'Sony Alpha a6000', 'Aarav', 'Like new', '₹32,000', was: '₹48,990'),
  CatItem('8ea5e46734c1a469', 'PlayStation 5, disc', 'Diya', 'Like new', '₹38,000', was: '₹54,990'),
  CatItem('23f80106ed5701bd', 'PS4 Slim + pad', 'Dev', 'Like new', '₹24,000', was: '₹32,000'),
  CatItem('95ed756732daaa94', 'PS Vita Console', 'Meera', 'Good', '₹7,500', was: '₹12,000'),
  CatItem('33354e97a9617d4b', 'PS4 Discs · GTA V', 'Kabir', 'Good', '₹3,200', was: '₹5,000'),
  CatItem('acf41e5e405c34ac', 'PlayStation 3', 'Rohan', 'Fair', '₹6,500'),
];

/// 04 Explore · Gaming › Consoles results (2685:3836).
const kConsoleChipResults = [
  CatItem('8ea5e46734c1a469', 'PlayStation 5, disc', 'Diya', 'Like new', '₹38,000', was: '₹54,990'),
  _switchWithDock,
  CatItem('23f80106ed5701bd', 'PS4 Slim + pad', 'Dev', 'Like new', '₹24,000', was: '₹32,000'),
  CatItem('95ed756732daaa94', 'PS Vita Console', 'Meera', 'Good', '₹7,500', was: '₹12,000'),
  _nintendoDsLite,
  CatItem('acf41e5e405c34ac', 'PlayStation 3', 'Rohan', 'Fair', '₹6,500'),
];

/// 03 Categories · Watches › Analog results (2685:2089).
const kWatchesAnalogResults = [
  CatItem('45d4fdace74dfe60', 'Hamilton Analog', 'Aarav', 'Brand new', '₹90,000'),
  CatItem('a711fcb2c21874cf', 'Tommy Hilfiger', 'Diya', 'Brand new', '₹10,000'),
  _hmtMaurya,
  _radoAutomatic,
  _vintageSeikoChrono,
  CatItem('b4158c6567acb263', 'Casio Edifice chrono', 'Meera', 'Fair', '₹4,199', was: '₹8,100'),
];

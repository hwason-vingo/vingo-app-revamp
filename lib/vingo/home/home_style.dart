/// Home-feed component tokens (Figma "Dev handoff · Final homepage" 714:15, groups
/// home/banner, home/card, home/section, recent/*, condition/*, sold/*, collector-box/*,
/// sell-banner/*, sell-cat/*). Values the shared [VC] palette already names are taken from there.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

abstract final class HC {
  // Greys (vg/grey/*) — dark values from the Home semantic tokens (§05 Home, 2633:2013).
  static Color get grey875 => VTheme.pick(const Color(0xFF222222), const Color(0xFFF5F5F7)); // section/title, card/title, card/price, banner/fallback
  static Color get grey550 => VTheme.pick(const Color(0xFF6A6A6A), const Color(0xFFB4B4BD)); // section/subtitle, card/meta, sold/item/name
  static Color get grey450 => VTheme.pick(const Color(0xFF9A9A9A), const Color(0xFF8E8E98)); // card/was
  static Color get grey250 => VTheme.pick(const Color(0xFFB0B0B0), const Color(0xFF5C5C66)); // card/separator
  static Color get grey150 => VTheme.pick(const Color(0xFFD1D1D1), const Color(0xFF3A3A41)); // dots/inactive
  static Color get grey75 => VTheme.pick(const Color(0xFFEBEBEB), const Color(0xFF242428)); // section/action/bg
  static Color get grey950 => VTheme.pick(const Color(0xFF161616), const Color(0xFFF5F5F7)); // sell-banner/button/fg, sell-cat/title, tile label

  static Color get brand => VTheme.pick(const Color(0xFF5A2EF5), const Color(0xFFC0B2EF)); // sell-cat/link, condition/sealed

  // Banner
  // For You palette (Category theme/ tint/ scrim/ eyebrow/for-you): light purple, a step lighter than Music.
  static Color get forYouTheme => VTheme.pick(const Color(0xFFCDBBF7), const Color(0xFF6143A3));
  static Color get forYouTint => VTheme.pick(const Color(0xFFEEE8FC), const Color(0xFF3D2C63));
  static Color get forYouScrim => VTheme.pick(const Color(0xFF1E1046), const Color(0xFF181121));
  static Color get forYouEyebrow => VTheme.pick(const Color(0xFFDACDFB), const Color(0xFFE5D8FB));

  // Product card
  static Color get wishlistBg => VTheme.pick(const Color(0xE0FFFFFF), const Color(0xB80F0F11)); // alpha/white-88 → card/wishlist/bg
  static Color get heartOn => VTheme.pick(const Color(0xFFFF4C36), const Color(0xFFF19B9A)); // card/wishlist/icon-active

  // Sell banner
  static Color get sellStart => forYouScrim; // sell-banner/bg/start → scrim/for-you
  static Color get sellEnd => VTheme.pick(const Color(0xFF3B267A), const Color(0xFF6143A3));
  static const sellSubtitle = Color(0xFFB9B4CC); // unchanged

  // Glass condition chip (Home/Condition chip 981:1959, product card chip): ink 32 % + blur + 28 % white rim
  static const glassFill = Color(0x521A1A1A);
  static const glassRim = Color(0x47FFFFFF);

  // Product card "% off" pill (930:983 Savings row)
  static Color get offPillBg => VTheme.pick(const Color(0xFFE3F5EA), const Color(0xFF0F2E1C)); // card/save/bg

  // "Drop of the day" tag (04b): card/drop/bg, card/drop/fg
  static Color get dropBg => VTheme.pick(const Color(0xFFFFF4BF), const Color(0xFF6143A3));
  static Color get dropFg => VTheme.pick(const Color(0xFF1A1A1A), const Color(0xFFFFDA2A));

  // Semantic colours used by the rail card (04b) and catch-up cards (14) — vg/color/*
  static Color get textTertiary => VTheme.pick(const Color(0xFF8C8C8C), const Color(0xFF8E8E98)); // text/tertiary
  static Color get textTrust => VTheme.pick(const Color(0xFF00681C), const Color(0xFFA6F2C3)); // text/trust (Trending tab, Paid chip)
  static const blue500 = Color(0xFF31A7FE); // brand/blue/500 (Verified tag), surface/block/blue unchanged
  static Color get warningSubtle => VTheme.pick(const Color(0xFFFFF4BF), const Color(0xFF2A240C)); // bg/warning-subtle
  static Color get textWarning => VTheme.pick(const Color(0xFF997400), const Color(0xFFECE3A3)); // text/warning
  static Color get errorSubtle => VTheme.pick(const Color(0xFFFFC9C3), const Color(0xFF371B1A)); // bg/error-subtle
  static Color get textError => VTheme.pick(const Color(0xFF990000), const Color(0xFFFAD1D2)); // text/error
  static Color get trustSubtle => VTheme.pick(const Color(0xFFB5F0D9), const Color(0xFF0F2E1C)); // bg/trust-subtle
  /// Catch-up bar go button + photo ring — #9FD3FE in both modes (dark mock 2695:9327).
  static const navBlue = Color(0xFF9FD3FE);

  // Dark-mode values from "Dev handoff · Homepage dark mode" (2695:4453). Each light branch is the value
  // the light build already used.
  /// Icon tint for the ink line icons (arrows, outline heart): text/primary on dark, `null` = as exported.
  static Color? get icon => VTheme.dark ? const Color(0xFFF5F5F7) : null;

  /// Filled heart: the exported #FF4C36 in light, card/wishlist/icon-active in dark.
  static Color? get heartOnTint => VTheme.dark ? heartOn : null;

  /// banner/fallback (#222 → night/200).
  static Color get bannerFallback => VTheme.pick(const Color(0xFF222222), const Color(0xFF242428));

  /// category/circle/sneakers: night/200 on dark (05 Browse categories), the For You tint in light.
  static Color get sneakersCircle => VTheme.pick(forYouTint, const Color(0xFF242428));

  /// sell-banner/button/fg — #161616 in both modes (the button stays white).
  static const sellButtonFg = Color(0xFF161616);

  /// sold/pill/bg — #E8174A in both modes (the ring and price lighten, the pill does not).
  static const soldPillBg = Color(0xFFE8174A);

  // Collector boxes (11): pills and avatar on night/300.
  static Color get collectorChipBg => VTheme.pick(VC.white, const Color(0xFF2E2E33)); // more/bg, see-all/bg
  static Color get collectorSeeAllBorder => VTheme.pick(VC.line, const Color(0xFF3A3A41));
  static Color get collectorAvatarBg => VTheme.pick(VC.ink, const Color(0xFF2E2E33));
  static Color get collectorAvatarRim => VTheme.pick(VC.white, VC.bg3);
  static Color get collectorAvatarFg => VTheme.pick(VC.onColour, VC.ink);

  // Catch-up card and bar (14): bg/secondary + veil/white-10 border + Dark/Elevation 1 Card.
  static Color get catchUpBg => VTheme.pick(VC.white, VC.bg2);
  static Color get catchUpBorder => VTheme.pick(VC.line, const Color(0x1AFFFFFF)); // veil/white-10
  static List<BoxShadow> get catchUpShadow => VTheme.pick(_catchUpShadow, VShadow.darkElevation1);
  static const _catchUpShadow = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 4), blurRadius: 16),
  ];
}

/// Item condition grades. On photos the chip is glass (white label) with a dot in [dot]
/// (Dec 18 handoff); [color] is the grade's text colour (compact recent rows).
enum Condition {
  likeNew('Like new', Color(0xFF0E7A3A), Color(0xFF0ACE82), Color(0xFFA6F2C3)), // condition/like-new/fg
  good('Good', Color(0xFF1D4ED8), Color(0xFF31A7FE), Color(0xFFD1E4FC)), // condition/good/fg
  fair('Fair', Color(0xFFB45F06), Color(0xFFFFDA2A), Color(0xFFECE3A3)), // condition/fair/fg
  sealed('Sealed', Color(0xFF5A2EF5), Color(0xFFCBACF8), Color(0xFFE5D8FB)); // no dark token yet: soft/purple

  const Condition(this.label, this._color, this.dot, this._darkColor);
  final String label;
  final Color _color, dot, _darkColor;
  Color get color => VTheme.pick(_color, _darkColor);
}

/// Asset paths (assets/vingo/home, exported from Figma).
abstract final class HA {
  static const _d = 'assets/vingo/home';
  static const arrow14 = '$_d/ic_arrow_right_14.svg';
  static const arrow18 = '$_d/ic_arrow_right_18.svg';
  static const heart = '$_d/ic_heart.svg';
  static const heartFilled = '$_d/ic_heart_filled.svg';
  static const verifiedWhite = '$_d/ic_verified_white.svg';

  // Purple-toned banner art (Figma Home/Banner card, same treatment as the category banners).
  static const bannerHow = '$_d/banner_how.jpg';
  static const bannerBid = '$_d/banner_bid.jpg';
  static const bannerSell = '$_d/banner_sell.jpg';

  static const speakers = '$_d/photo_speakers.jpg';
  static const watchS9 = '$_d/photo_aw9.jpg';
  static const galaxyWatch = '$_d/photo_galaxy.jpg';
  static const casio = '$_d/photo_casio.jpg';
  static const nintendoSwitch = '$_d/photo_switch.jpg';
  static const ps5 = '$_d/photo_ps5.jpg';
  static const ps4 = '$_d/photo_ps4.jpg';
  static const guitar = '$_d/photo_guitar.jpg';
  static const lens = '$_d/photo_lens.jpg';
  static const diecast = '$_d/photo_diecast.jpg';
  static const datsun = 'assets/vingo/common/hotwheels_datsun.jpg';

  static const phones3d = '$_d/cat3d_phones.png';
  static const watches3d = '$_d/cat3d_watches.png';
  static const gaming3d = '$_d/cat3d_gaming.png';
  static const audio3d = '$_d/cat3d_audio.png';
  static const cameras3d = '$_d/cat3d_cameras.png';
  static const laptops3d = '$_d/cat3d_laptops.png';
  static const sneakers3d = '$_d/cat3d_sneakers.png';
  static const music3d = '$_d/cat3d_music.png';
}

/// Figma text styles "Home/…" (Plus Jakarta "normal" line height = 1.26, the font's own metrics).
abstract final class HT {
  static TextStyle get sectionTitle => VFont.pjs(20, FontWeight.w700, HC.grey875);
  static TextStyle get sectionSubtitle => VFont.pjs(13, FontWeight.w500, HC.grey550);
  static TextStyle get sectionLink => VFont.pjs(13, FontWeight.w700, HC.grey875);
  static TextStyle get itemName => VFont.pjs(12, FontWeight.w600, HC.grey875);
}

/// Feed rhythm (Figma 936:1181 "Body").
abstract final class HL {
  static const padX = 20.0; // section/padding-x
  static const railX = 16.0; // rail sections (04b, 14) use a 16 px inset
  static const bodyTop = 28.0; // pager → first section
  static const sectionGap = 36.0; // between sections
  static const bodyBottom = 36.0;
}

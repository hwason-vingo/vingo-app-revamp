/// Home-feed component tokens (Figma "Dev handoff · Final homepage" 714:15, groups
/// home/banner, home/card, home/section, recent/*, condition/*, sold/*, collector-box/*,
/// sell-banner/*, sell-cat/*). Values the shared [VC] palette already names are taken from there.
library;

import 'package:flutter/widgets.dart';

import '../theme.dart';

abstract final class HC {
  // Greys (vg/grey/*)
  static const grey875 = Color(0xFF222222); // section/title, card/title, card/price, banner/fallback
  static const grey550 = Color(0xFF6A6A6A); // section/subtitle, card/meta, sold/item/name
  static const grey450 = Color(0xFF9A9A9A); // card/was
  static const grey250 = Color(0xFFB0B0B0); // card/separator
  static const grey150 = Color(0xFFD1D1D1); // dots/inactive
  static const grey75 = Color(0xFFEBEBEB); // section/action/bg
  static const grey950 = Color(0xFF161616); // sell-banner/button/fg, sell-cat/title, tile label

  static const brand = Color(0xFF5A2EF5); // sell-cat/link, condition/sealed

  // Banner
  // For You palette (Category theme/ tint/ scrim/ eyebrow/for-you): light purple, a step lighter than Music.
  static const forYouTheme = Color(0xFFCDBBF7);
  static const forYouTint = Color(0xFFEEE8FC);
  static const forYouScrim = Color(0xFF1E1046);
  static const forYouEyebrow = Color(0xFFDACDFB);

  // Product card
  static const wishlistBg = Color(0xE0FFFFFF); // alpha/white-88
  static const heartOn = Color(0xFFFF4C36);

  // Sell banner
  static const sellStart = forYouScrim; // sell-banner/bg/start → scrim/for-you
  static const sellEnd = Color(0xFF3B267A);
  static const sellSubtitle = Color(0xFFB9B4CC);

  // Glass condition chip (Home/Condition chip 981:1959, product card chip): ink 32 % + blur + 28 % white rim
  static const glassFill = Color(0x521A1A1A);
  static const glassRim = Color(0x47FFFFFF);

  // Product card "% off" pill (930:983 Savings row)
  static const offPillBg = Color(0xFFE3F5EA);

  // Semantic colours used by the rail card (04b) and catch-up cards (14) — vg/color/*
  static const textTertiary = Color(0xFF8C8C8C); // text/tertiary
  static const textTrust = Color(0xFF00681C); // text/trust (Trending tab, Paid chip)
  static const blue500 = Color(0xFF31A7FE); // brand/blue/500 (Verified tag)
  static const warningSubtle = Color(0xFFFFF4BF); // bg/warning-subtle
  static const textWarning = Color(0xFF997400); // text/warning
  static const errorSubtle = Color(0xFFFFC9C3); // bg/error-subtle
  static const textError = Color(0xFF990000); // text/error
  static const trustSubtle = Color(0xFFB5F0D9); // bg/trust-subtle
  static const navBlue = Color(0xFF9FD3FE); // Home/Nav item · Blue selected chip (catch-up bar accents)
}

/// Item condition grades. On photos the chip is glass (white label) with a dot in [dot]
/// (Dec 18 handoff); [color] is the grade's text colour (compact recent rows).
enum Condition {
  likeNew('Like new', Color(0xFF0E7A3A), Color(0xFF0ACE82)),
  good('Good', Color(0xFF1D4ED8), Color(0xFF31A7FE)),
  fair('Fair', Color(0xFFB45F06), Color(0xFFFFDA2A)),
  sealed('Sealed', Color(0xFF5A2EF5), Color(0xFFCBACF8));

  const Condition(this.label, this.color, this.dot);
  final String label;
  final Color color, dot;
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

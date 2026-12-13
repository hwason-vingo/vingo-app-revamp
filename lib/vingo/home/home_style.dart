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
  static const scrimPlum = Color(0xFF1A0833);
  static const scrimForest = Color(0xFF032418);

  // Product card
  static const wishlistBg = Color(0xE0FFFFFF); // alpha/white-88
  static const heartOn = Color(0xFFFF4C36);

  // Sell banner
  static const sellStart = Color(0xFF1B1B1F);
  static const sellEnd = Color(0xFF2A2340);
  static const sellSubtitle = Color(0xFFB9B4CC);
}

/// Item condition grades: solid chip on product cards, tinted chip on recent cards.
enum Condition {
  likeNew('Like new', Color(0xFF0E7A3A), Color(0xFFE3F5EA)),
  good('Good', Color(0xFF1D4ED8), Color(0xFFE6F1FF)),
  fair('Fair', Color(0xFFB45F06), Color(0xFFFFF5D6)),
  sealed('Sealed', Color(0xFF5A2EF5), Color(0xFFEEEAFF));

  const Condition(this.label, this.color, this.tint);
  final String label;
  final Color color, tint;
}

/// Asset paths (assets/vingo/home, exported from Figma).
abstract final class HA {
  static const _d = 'assets/vingo/home';
  static const arrow14 = '$_d/ic_arrow_right_14.svg';
  static const arrow18 = '$_d/ic_arrow_right_18.svg';
  static const heart = '$_d/ic_heart.svg';
  static const heartFilled = '$_d/ic_heart_filled.svg';

  static const bannerPlum = '$_d/banner_plum.jpg';
  static const bannerForest = '$_d/banner_forest.jpg';
  static const bannerImageOnly = '$_d/banner_image_only.jpg';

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
  static const bodyTop = 28.0; // pager → first section
  static const sectionGap = 36.0; // between sections
  static const bodyBottom = 36.0;
}

/// Onboarding flow (Figma page "Onboarding" 2:8; behaviour from "Product rules" 24:54):
///   01 Welcome -> 02 Log in -> 03 What brings you here -> 04 Pick interests -> 05 Your area
///   -> 06 Practice auction -> 07 You won -> Explore (Sell / Both -> new-listing).
///
/// Figma notes (frames Note/1→2, 2→3, 3→4 — prototype only, "SMART ANIMATE · 700ms"):
///   1→2  Grid → strip: the masonry tiles shrink into a 64px strip under the header. Prices fade,
///        and the copy cross-fades into the form.
///   2→3  Strip → grid: the strip expands into the interest grid. Tiles keep their photos and gain
///        labels and selection rings.
///   3→4  Grid → pins: the tiles shrink into round pins on the map. Your picks land inside the
///        radius; the rest stay faint outside it.
/// (These describe the variant-C prototype transitions; the screens themselves are static here.)
library;

import 'dart:ui' show Color;

import '../../assets/images.dart';
import '../../theme/tokens.dart';

// ── tiny cross-screen store (the nav has no params) ───────────────────────────
enum UserIntent { buy, sell, both }

class PracticeResult {
  const PracticeResult(this.max, this.paid);
  final int max, paid;
}

class Flow {
  UserIntent intent = UserIntent.buy;
  PracticeResult practice = const PracticeResult(3000, 2700);
}

final flow = Flow();

// ── 01 Welcome: live listing wall ─────────────────────────────────────────────
class WallTile {
  const WallTile(this.photo, this.price, {this.live = false});
  final Photo photo;
  final String price;
  final bool live;
}

class WallColumn {
  const WallColumn(this.x, this.y0, this.tiles);
  final double x, y0;
  final List<WallTile> tiles;
}

const wallColumns = [
  WallColumn(12, -40, [WallTile(Photo.phone, '₹62,000'), WallTile(Photo.camera, '₹54,000'), WallTile(Photo.guitar, '₹8,900')]),
  WallColumn(142, -96, [
    WallTile(Photo.watch, '₹48,500', live: true),
    WallTile(Photo.console, '₹31,500'),
    WallTile(Photo.sneakers, '₹4,200'),
  ]),
  WallColumn(272, -40, [
    WallTile(Photo.headphones, '₹2,600', live: true),
    WallTile(Photo.laptop, '₹71,000'),
    WallTile(Photo.phone, '₹62,000'),
  ]),
];

// ── 03 What brings you here ───────────────────────────────────────────────────
class IntentOption {
  const IntentOption(this.key, this.title, this.body, this.surface, this.art);
  final UserIntent key;
  final String title, body;
  final Surface surface;
  final (Object3d, Object3d) art;
}

const intentOptions = [
  IntentOption(UserIntent.buy, "I'm here to buy", 'Bid on or buy re-verified pre-owned tech, delivered tomorrow.', Surface.iris,
      (Object3d.phone, Object3d.watch)),
  IntentOption(UserIntent.sell, "I'm here to sell", 'List in 2 minutes. We pick it up, check it and pay you.', Surface.peach,
      (Object3d.camera, Object3d.headphones)),
  IntentOption(UserIntent.both, 'A bit of both', "Start in buying. Switch to selling from Profile when you're ready.",
      Surface.mint, (Object3d.controller, Object3d.laptop)),
];

// ── 04 Pick interests ─────────────────────────────────────────────────────────
class Interest {
  const Interest(this.key, this.label, this.surface, this.art, this.photo);
  final String key, label;
  final Surface surface;
  final Object3d art;
  final Photo photo;
}

const interests = [
  Interest('phones', 'Phones', Surface.iris, Object3d.phone, Photo.phone),
  Interest('laptops', 'Laptops', Surface.sky, Object3d.laptop, Photo.laptop),
  Interest('watches', 'Watches', Surface.stone, Object3d.watch, Photo.watch),
  Interest('gaming', 'Gaming', Surface.mint, Object3d.controller, Photo.console),
  Interest('cameras', 'Cameras', Surface.peach, Object3d.camera, Photo.camera),
  Interest('audio', 'Audio', Surface.sun, Object3d.headphones, Photo.headphones),
  Interest('sneakers', 'Sneakers', Surface.rose, Object3d.sneaker, Photo.sneakers),
  Interest('music', 'Music', Surface.sun, Object3d.guitar, Photo.guitar),
];
const interestsPickedDefault = ['phones', 'watches', 'cameras', 'audio'];
const interestsMin = 3;

// ── 05 Your area ──────────────────────────────────────────────────────────────
const pincodeDefault = '560034 · Koramangala, Bengaluru';

/// Map illustration colour that is not a design token (Figma map fill).
const mapParkGreen = Color(0xFFC7E6CC);

// ── 06 Practice auction ───────────────────────────────────────────────────────
class HistoryRow {
  const HistoryRow(this.who, this.amount, this.age, this.you);
  final String who;
  final int amount, age;
  final bool you;
}

abstract final class Practice {
  static const item = 'Sage over-ear headphones';
  static const condition = 'Like new · practice item';
  static const startSeconds = 24; // "LIVE · 0:24"
  static const rivalBid = 2600; // "Bidder 2 leads"
  static const step = 100; // 2,400 → 2,500 → 2,600 in the bid history
  static const defaultMax = 3000;
  static const maxCeiling = 5000;
  // rows of the history card at the Figma snapshot (age in seconds)
  static const history = [
    HistoryRow('Bidder 2', 2600, 0, false),
    HistoryRow('You · auto-bid', 2500, 8, true),
    HistoryRow('Bidder 2', 2400, 12, false),
  ];
}

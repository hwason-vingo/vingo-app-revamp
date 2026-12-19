/// Demo data for the Events hub (Figma "Dev handoff - Final Events" 1327:16078):
/// the "Drops of this week" coverflow, the "Previous drops" grid, the previous-drop page and the
/// Coming soon teaser. Photos are the Figma exports in assets/vingo/events (plus the shared Datsun).
library;

import '../bid/bid_models.dart';

const _ev = 'assets/vingo/events';

// ── Drops of this week (coverflow) ────────────────────────────────────────

/// One card of the "Drops of this week" carousel (Figma "Card" 1553:30159 / 1558:30212).
/// A drop is either upcoming (`opensIn` > 0: "Opens 8:00 PM" chip, white "Opens in 04:12" CTA +
/// bell) or live ("Live · ends in 1h 27m" chip, yellow "Bid now · ₹816" CTA). An upcoming drop
/// goes live by itself when its countdown reaches zero.
class Drop {
  const Drop({
    required this.id,
    required this.title,
    required this.image,
    required this.seller,
    required this.event,
    required this.opensAt,
    this.opensIn = Duration.zero,
    this.endsIn = const Duration(hours: 1, minutes: 30),
    this.waiting = 0,
    this.bids = 0,
    this.topBid = 1,
    this.product,
  });

  final String id, title, image, seller, event;
  final String opensAt; // chip label while upcoming: "Opens 8:00 PM"
  final Duration opensIn; // countdown at first sight; zero = already live
  final Duration endsIn; // time left once live
  final int waiting, bids, topBid;

  /// The bid-flow product this drop opens (falls back to one built from the card).
  final BidProduct? product;

  BidProduct get bidProduct =>
      product ??
      BidProduct(
        id: id,
        title: title,
        image: image,
        seller: seller,
        categoryPath: 'Collectibles › Hot Wheels & Die-cast',
        eventLabel: event,
        endsIn: 'ends in 1h 30m',
        topBid: topBid,
        bids: bids,
      );
}

/// Centre card first (index [kInitialDrop]): the live Datsun of Figma 01b (1558:30138); its
/// neighbours are upcoming drops in the Figma 01 (1553:30040) state.
const kDrops = <Drop>[
  Drop(
    id: 'drop-controller',
    title: 'Antesports Pro Controller',
    image: '$_ev/prev_controller.jpg',
    seller: 'gearvault',
    event: 'Tech Tuesday',
    opensAt: 'Opens Tue 9:00 PM',
    opensIn: Duration(hours: 26, minutes: 14, seconds: 30),
    waiting: 860,
  ),
  Drop(
    id: 'drop-datsun',
    title: 'Hot Wheels Datsun 240Z',
    image: 'assets/vingo/common/hotwheels_datsun.jpg',
    seller: 'rahul.diecast',
    event: 'Freebie Friday',
    opensAt: 'Opens 8:00 PM',
    endsIn: Duration(hours: 1, minutes: 27),
    bids: 92,
    topBid: 816,
    product: datsun,
  ),
  Drop(
    id: 'drop-neon',
    title: 'Neon Speeders Honda CR-X',
    image: '$_ev/prev_neon.jpg',
    seller: 'rahul.diecast',
    event: 'Freebie Friday',
    opensAt: 'Opens 8:00 PM',
    opensIn: Duration(minutes: 4, seconds: 12),
    waiting: 1240,
  ),
  Drop(
    id: 'drop-cortina',
    title: 'Hot Wheels Lotus Cortina',
    image: '$_ev/prev_cortina.jpg',
    seller: 'rahul.diecast',
    event: 'Freebie Friday',
    opensAt: 'Opens 9:30 PM',
    opensIn: Duration(hours: 1, minutes: 34, seconds: 12),
    waiting: 412,
  ),
];

const kInitialDrop = 1;

// ── Previous drops ────────────────────────────────────────────────────────

class Bidder {
  const Bidder(this.handle, this.amount, this.avatar);
  final String handle;
  final int amount;
  final int avatar; // face index in avatars.jpg (Figma sprite, 4 faces)
}

/// A finished drop: grid tile (Figma 1553:30239) + previous-drop page (1461:29689).
class PreviousDrop {
  const PreviousDrop({
    required this.id,
    required this.title,
    required this.image,
    required this.price,
    required this.bids,
    required this.bidders,
    required this.round,
    required this.ended,
    required this.winner,
    required this.held,
    required this.duration,
    required this.endTime,
    required this.top3,
    this.heroAlign = -0.235,
    this.was = 0,
    this.condition = 'Sealed',
  });

  /// Retail price, struck through on the tile ("Saved ₹X" = was − price).
  final int was;

  /// Condition chip on the tile photo: Like new · Good · Fair · Sealed.
  final String condition;

  final String id, title, image;
  final int price, bids, bidders;
  final String round; // "Freebie Friday · Round 02"
  final String ended; // "Ended · Fri 5 Dec"
  final Bidder winner;
  final String held; // "held the throne for the last 9 seconds"
  final String duration; // "15 min"
  final String endTime; // "8:15 PM"
  final List<Bidder> top3;

  /// Vertical crop of the 420 hero (Figma: Neon photo at top −28.31 % of a 174 % tall image).
  final double heroAlign;
}

const kAvatars = '$_ev/avatars.jpg';

const kPreviousDrops = <PreviousDrop>[
  PreviousDrop(
    id: 'prev-eclipse',
    title: 'Fast & Furious Eclipse',
    image: '$_ev/prev_eclipse.jpg',
    price: 212,
    was: 549,
    condition: 'Sealed',
    bids: 71,
    bidders: 24,
    round: 'Freebie Friday · Round 01',
    ended: 'Ended · Fri 28 Nov',
    winner: Bidder('@kabir.fps', 212, 1),
    held: 'held the throne for the last 14 seconds',
    duration: '15 min',
    endTime: '8:15 PM',
    top3: [Bidder('@kabir.fps', 212, 1), Bidder('@ishaan.lens', 200, 3), Bidder('@meera.clicks', 184, 0)],
    heroAlign: 0,
  ),
  PreviousDrop(
    id: 'prev-neon',
    title: 'Neon Speeders ’85 CR-X',
    image: '$_ev/prev_neon.jpg',
    price: 142,
    was: 349,
    condition: 'Sealed',
    bids: 51,
    bidders: 18,
    round: 'Freebie Friday · Round 02',
    ended: 'Ended · Fri 5 Dec',
    winner: Bidder('@meera.clicks', 142, 0),
    held: 'held the throne for the last 9 seconds',
    duration: '15 min',
    endTime: '8:15 PM',
    // Figma 1461:29733 (avatars as in the frame).
    top3: [Bidder('@meera.clicks', 142, 0), Bidder('@kabir.fps', 132, 0), Bidder('@ishaan.lens', 120, 2)],
  ),
  PreviousDrop(
    id: 'prev-cortina',
    title: 'Hot Wheels Lotus Cortina',
    image: '$_ev/prev_cortina.jpg',
    price: 98,
    was: 179,
    condition: 'Sealed',
    bids: 38,
    bidders: 12,
    round: 'Freebie Friday · Round 02',
    ended: 'Ended · Fri 5 Dec',
    winner: Bidder('@ishaan.lens', 98, 3),
    held: 'held the throne for the last 21 seconds',
    duration: '15 min',
    endTime: '8:15 PM',
    top3: [Bidder('@ishaan.lens', 98, 3), Bidder('@meera.clicks', 92, 0), Bidder('@kabir.fps', 86, 1)],
    heroAlign: -0.1,
  ),
  PreviousDrop(
    id: 'prev-controller',
    title: 'Antesports Controller',
    image: '$_ev/prev_controller.jpg',
    price: 264,
    was: 2499,
    condition: 'Like new',
    bids: 88,
    bidders: 31,
    round: 'Tech Tuesday · Round 01',
    ended: 'Ended · Tue 2 Dec',
    winner: Bidder('@ananya.plays', 264, 2),
    held: 'held the throne for the last 6 seconds',
    duration: '20 min',
    endTime: '9:20 PM',
    top3: [Bidder('@ananya.plays', 264, 2), Bidder('@kabir.fps', 252, 1), Bidder('@ishaan.lens', 240, 3)],
    heroAlign: 0,
  ),
];

/// "How the price moved" polyline (Figma vector 1461:29726, 362 × 80 box, y down).
const kPriceLine = <(double, double)>[
  (0, 79.4),
  (15.1, 79.1),
  (30.2, 78.3),
  (45.3, 80),
  (60.3, 75.7),
  (75.4, 73.9),
  (90.5, 75.1),
  (105.6, 69.7),
  (120.7, 67.2),
  (135.8, 67.6),
  (150.8, 61.5),
  (165.9, 58.3),
  (181, 58.2),
  (196.1, 51.4),
  (211.2, 47.7),
  (226.3, 46.9),
  (241.3, 39.6),
  (256.4, 35.2),
  (271.5, 33.9),
  (286.6, 26),
  (301.7, 21.2),
  (316.8, 19.3),
  (331.8, 10.9),
  (346.9, 5.5),
  (362, 0),
];

// ── Coming soon ───────────────────────────────────────────────────────────

class UpcomingDrop {
  const UpcomingDrop({
    required this.id,
    required this.title,
    required this.image,
    required this.event,
    required this.date,
    required this.time,
    required this.waiting,
  });
  final String id, title, image, event;
  final String date; // "Fri 19 Dec"
  final String time; // "8:00 PM"
  final int waiting;
}

const kComingSoon = <UpcomingDrop>[
  UpcomingDrop(
    id: 'soon-neon',
    title: 'Neon Speeders Night Run',
    image: '$_ev/prev_neon.jpg',
    event: 'Freebie Friday · Round 03',
    date: 'Fri 19 Dec',
    time: '8:00 PM',
    waiting: 2310,
  ),
  UpcomingDrop(
    id: 'soon-eclipse',
    title: 'Fast & Furious Box Set',
    image: '$_ev/prev_eclipse.jpg',
    event: 'Collector Sunday',
    date: 'Sun 21 Dec',
    time: '7:00 PM',
    waiting: 980,
  ),
  UpcomingDrop(
    id: 'soon-controller',
    title: 'Antesports RGB Controller',
    image: '$_ev/prev_controller.jpg',
    event: 'Tech Tuesday',
    date: 'Tue 23 Dec',
    time: '9:00 PM',
    waiting: 645,
  ),
];

// ── Formatting ────────────────────────────────────────────────────────────

String _two(int v) => v.toString().padLeft(2, '0');

/// Countdown on the "Opens in …" CTA: 04:12 (mm:ss) under an hour, then 1h 34m, then 1d 2h.
String opensInLabel(Duration d) {
  final s = d.inSeconds.clamp(0, 1 << 31);
  if (s < 3600) return '${_two(s ~/ 60)}:${_two(s % 60)}';
  if (s < 86400) return '${s ~/ 3600}h ${_two((s % 3600) ~/ 60)}m';
  return '${s ~/ 86400}d ${(s % 86400) ~/ 3600}h';
}

/// "ends in 1h 27m" — whole minutes, rounded up so it reads 1h 27m for that full minute.
String endsInLabel(Duration d) {
  final m = (d.inSeconds.clamp(0, 1 << 31) + 59) ~/ 60;
  if (m >= 60) return 'ends in ${m ~/ 60}h ${m % 60}m';
  return 'ends in ${m}m';
}

/// 1240 → "1,240" (Indian grouping, no ₹).
String count(int v) => inr(v).substring(1);

/// Shared between the Events tab (lib/vingo/events), the PDP / bid flow (lib/vingo/bid) and
/// checkout (lib/vingo/bid/checkout). Demo data mirrors the Figma "Dev handoff - Final Events".
library;

/// The live Freebie Friday lot used throughout the bid flow (Figma 1553:30270 "Bid flow · 03 PDP").
class BidProduct {
  const BidProduct({
    required this.id,
    required this.title,
    required this.image,
    required this.seller,
    required this.categoryPath,
    required this.eventLabel,
    required this.endsIn,
    required this.topBid,
    required this.bids,
  });

  final String id;
  final String title;
  final String image; // asset path
  final String seller;
  final String categoryPath; // "Collectibles › Hot Wheels & Die-cast"
  final String eventLabel; // "Freebie Friday"
  final String endsIn; // "ends in 1h 27m"
  final int topBid; // ₹
  final int bids;

  /// Smallest bid that takes #1 (top bid + ₹20 step).
  int get nextBid => topBid + 20;
}

const datsun = BidProduct(
  id: 'datsun-240z',
  title: 'Hot Wheels Datsun 240Z',
  image: 'assets/vingo/common/hotwheels_datsun.jpg',
  seller: 'rahul.diecast',
  categoryPath: 'Collectibles › Hot Wheels & Die-cast',
  eventLabel: 'Freebie Friday',
  endsIn: 'ends in 1h 27m',
  topBid: 816,
  bids: 92,
);

/// ₹ with Indian digit grouping: 1240 → "1,240", 124000 → "1,24,000".
String inr(int v) {
  final s = v.toString();
  if (s.length <= 3) return '₹$s';
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last3';
}

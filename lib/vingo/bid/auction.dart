import 'package:flutter/widgets.dart';

import 'bid_models.dart';

/// Someone on the leaderboard. Avatar colours are the Figma `linear-gradient(135deg, a 8.33 %, b 91.67 %)`.
class Bidder {
  const Bidder(this.id, this.name, this.initials, this.from, this.to);
  final String id, name, initials;
  final Color from, to;
  bool get isYou => id == 'you';
}

abstract final class Bidders {
  static const malcolm = Bidder('malcolm', 'Malcolm', 'M', Color(0xFFBDD6FF), Color(0xFF8CA8FF));
  static const uday = Bidder('uday', 'Uday', 'U', Color(0xFFBDF0D6), Color(0xFF80D9B8));
  static const kavya = Bidder('kavya', 'Kavya Nair', 'KN', Color(0xFFFFC9DB), Color(0xFFF599C4));
  static const rohan = Bidder('rohan', 'Rohan S', 'RS', Color(0xFFDBC9FF), Color(0xFFB89EFF));
  static const aisha = Bidder('aisha', 'Aisha K', 'AK', Color(0xFFFFD6B2), Color(0xFFFFB078));
  static const dev = Bidder('dev', 'Dev P', 'DP', Color(0xFFC9E6FF), Color(0xFF94CCF5));
  // "You" uses a flat vg/brand/yellow-500 avatar with the user's initial.
  static const you = Bidder('you', 'You', 'A', Color(0xFFFFDA2A), Color(0xFFFFDA2A));
  static const all = [malcolm, uday, kavya, rohan, aisha, dev, you];
}

class BidEntry {
  BidEntry(this.who, this.amount, this.since);
  final Bidder who;
  int amount;
  DateTime since; // when this amount was placed (drives "held 2m" / "just now")
}

/// Where the user stands — drives the status row, clock and "You" tile colours.
enum BidStanding { none, winning, outbid, behind }

/// Demo states reachable from debug routes (Figma 03, 14, 15, 16).
enum BidDemo { idle, winning, outbid, behind }

/// The live auction for one lot (demo data mirrors the Figma frames). Owns the leaderboard and
/// the user's bid; the PDP listens and animates whatever changes.
class Auction extends ChangeNotifier {
  Auction(this.product, {BidDemo demo = BidDemo.idle}) {
    final now = DateTime.now();
    final held = now.subtract(const Duration(minutes: 2));
    final t = product.topBid;
    _entries = [
      BidEntry(Bidders.malcolm, t, held),
      BidEntry(Bidders.uday, t - 10, held),
      BidEntry(Bidders.kavya, t - 26, held),
      BidEntry(Bidders.rohan, t - 56, held),
      BidEntry(Bidders.aisha, t - 71, held),
    ];
    count = product.bids;
    endsAt = now.add(_parseEndsIn(product.endsIn));
    final mine = product.nextBid; // ₹836 in every Figma state
    switch (demo) {
      case BidDemo.idle:
        break;
      case BidDemo.winning: // 14 — "You're leading at ₹836", 93 bids
        _setMine(mine, now);
        count += 1;
      case BidDemo.outbid: // 15 — Malcolm back on top at ₹856, clock 9:59 MIN
        _setMine(mine, now);
        count += 1;
        _entry(Bidders.malcolm).amount = mine + 20;
        endsAt = now.add(const Duration(minutes: 9, seconds: 59, milliseconds: 900));
      case BidDemo.behind: // 16 — six bids above yours, clock 4:59 MIN
        _setMine(mine, now);
        count += 1;
        _applyBehind(mine);
        endsAt = now.add(const Duration(minutes: 4, seconds: 59, milliseconds: 900));
    }
    _sort();
  }

  final BidProduct product;
  late List<BidEntry> _entries;
  late int count; // "92 bids placed"
  late DateTime endsAt;
  int myBidCount = 0;

  /// Bids the user can still place on this drop ("49 bids left").
  int get bidsLeft => 50 - myBidCount;

  List<BidEntry> get ranked => List.unmodifiable(_entries);
  BidEntry get leader => _entries.first;
  int get topBid => leader.amount;

  /// Smallest bid that takes #1 (top bid + ₹20 step).
  int get nextBid => topBid + 20;

  BidEntry? get mine => _entries.where((e) => e.who.isYou).firstOrNull;
  int? get myRank {
    final i = _entries.indexWhere((e) => e.who.isYou);
    return i < 0 ? null : i + 1;
  }

  /// Bar colour: #1 green, #2–#3 yellow, #4 and below red.
  BidStanding get standing => switch (myRank) {
    null => BidStanding.none,
    1 => BidStanding.winning,
    2 || 3 => BidStanding.outbid,
    _ => BidStanding.behind,
  };

  /// The user placed [amount] (after checkout).
  void placeMyBid(int amount) {
    _setMine(amount, DateTime.now());
    count += 1;
    myBidCount += 1;
    _sort();
    notifyListeners();
  }

  /// Someone takes #1 back from the user by one step (Figma 15).
  void outbid() {
    final m = mine;
    if (m == null) return;
    final e = _entry(Bidders.malcolm);
    e
      ..amount = topBid + 20
      ..since = DateTime.now();
    count += 1;
    _sort();
    notifyListeners();
  }

  /// The bidder right below the user jumps to #1 (top bid + ₹20): their row glides up past
  /// everyone and the user slips one place. Demo loop: #1 → #2 → #3 → #4 → #5.
  void rivalOutbids() {
    final r = myRank;
    if (r == null || r >= _entries.length) return;
    _entries[r]
      ..amount = topBid + 20
      ..since = DateTime.now();
    count += 1;
    _sort();
    notifyListeners();
  }

  /// A flurry of bids pushes the user down to #7 (Figma 16).
  void fallBehind() {
    final m = mine;
    if (m == null) return;
    _applyBehind(m.amount);
    count += 5;
    _sort();
    notifyListeners();
  }

  void withdraw() {
    _entries.removeWhere((e) => e.who.isYou);
    count -= 1;
    _sort();
    notifyListeners();
  }

  // ── internals ──
  BidEntry _entry(Bidder b) {
    final found = _entries.where((e) => e.who.id == b.id).firstOrNull;
    if (found != null) return found;
    final e = BidEntry(b, 0, DateTime.now());
    _entries.add(e);
    return e;
  }

  void _setMine(int amount, DateTime at) {
    final e = _entry(Bidders.you);
    e
      ..amount = amount
      ..since = at;
  }

  void _applyBehind(int my) {
    // Figma 16 with your ₹836: Malcolm ₹956, Uday ₹940, Kavya ₹925, Rohan ₹910 (then two more).
    final now = DateTime.now();
    for (final (b, d) in [
      (Bidders.malcolm, 120),
      (Bidders.uday, 104),
      (Bidders.kavya, 89),
      (Bidders.rohan, 74),
      (Bidders.aisha, 44),
      (Bidders.dev, 16),
    ]) {
      final e = _entry(b);
      if (e.amount < my + d) {
        e
          ..amount = my + d
          ..since = b == Bidders.malcolm ? now.subtract(const Duration(minutes: 2)) : now;
      }
    }
  }

  void _sort() => _entries.sort((a, b) {
    final c = b.amount.compareTo(a.amount);
    return c != 0 ? c : a.since.compareTo(b.since);
  });

  static Duration _parseEndsIn(String s) {
    final h = RegExp(r'(\d+)\s*h').firstMatch(s)?.group(1);
    final m = RegExp(r'(\d+)\s*m').firstMatch(s)?.group(1);
    final d = Duration(hours: int.tryParse(h ?? '') ?? 0, minutes: int.tryParse(m ?? '') ?? 0);
    // Show the full minute ("1:27") for its first 60 s.
    return d == Duration.zero ? const Duration(hours: 1, minutes: 27, seconds: 59) : d + const Duration(seconds: 59);
  }
}

/// "held 2m" / "just now".
String heldFor(DateTime since) {
  final m = DateTime.now().difference(since).inMinutes;
  return m < 1 ? 'just now' : 'held ${m}m';
}

import '../../assets/images.dart';

/// Copy, prices and rules for the Bidding flow (Figma page "Bidding", Product rules 24:3).
abstract final class Auction {
  static const title = 'Steel automatic, green dial';
  static const meta = 'Pre-owned watch in Koramangala, Bengaluru';
  static const condition = 'Excellent · box and papers · 2021 · 40 mm';
  static const currentBid = 48500;
  static const bids = 14;
  static const buyNow = 56000;

  /// ms until the auction ends, at first render (2h 14m + 59s so the label reads "2h 14m").
  static const endsInMs = (2 * 60 + 14) * 60000 + 59000;
  static const bidders = [
    ('r***4', 48500, '2 min ago'),
    ('s***a', 48000, '9 min ago'),
    ('k***1', 47500, '21 min ago'),
  ];
  static const about =
      'Bought in 2021 from an authorised dealer. Serviced in March 2025, keeps about +4 s a day. Small desk-diving marks on the clasp, crystal is perfect. Comes with box, papers and two extra links.';
}

/// Increment table: ₹50 under ₹1k · ₹100 under ₹5k · ₹250 under ₹25k · ₹500 under ₹1L · ₹1,000 above.
int increment(int amount) {
  if (amount < 1000) return 50;
  if (amount < 5000) return 100;
  if (amount < 25000) return 250;
  if (amount < 100000) return 500;
  return 1000;
}

/// Smallest valid next bid.
int nextMin(int current) => current + increment(current);

enum BidFilter { live, won, lost, offers }

enum BidState { outbid, leading }

class BidRow {
  const BidRow(this.id, this.state, this.title, this.detail, this.ends, this.image);
  final String id;
  final BidState state;
  final String title, detail, ends;
  final Photo image;
}

const liveBids = [
  BidRow('watch', BidState.outbid, 'Steel automatic, green dial', '₹50,000 top bid · your max ₹49,500', 'Ends in 47m', Photo.watch),
  BidRow('camera', BidState.leading, 'Mirrorless body + 24–70', 'You lead at ₹54,000 · max ₹57,000', 'Ends in 5h 10m', Photo.camera),
  BidRow('console', BidState.leading, 'Console, 2 controllers', 'You lead at ₹31,500 · max ₹33,000', 'Ends tomorrow, 9 PM', Photo.console),
];

enum StepState { done, current, pending }

abstract final class Won {
  static const title = 'Mirrorless body + 24–70';
  static const badge = 'Won at ₹54,000';
  static const eta = 'Arriving tomorrow by 7 PM';
  static const steps = [
    ('You won the auction', 'Today, 4:12 PM', StepState.done),
    ('Picked up from Priya', 'Tomorrow, 10 AM – 12 PM', StepState.current),
    ('Re-verified at Vingo hub', 'Sensor, shutter count, lens glass', StepState.pending),
    ('Out for delivery', "We'll text you the rider's details", StepState.pending),
    ('Delivered', '3-day returns start now', StepState.pending),
  ];
  static const paid = 'Paid ₹54,000';
  static const paidNote = 'UPI · held by Vingo until delivery';
}

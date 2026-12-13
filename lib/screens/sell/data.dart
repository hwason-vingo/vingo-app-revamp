import '../../assets/images.dart';
import '../../components/components.dart';

/// Copy / numbers exactly as shown in the Figma "Sell & Switch" frames.
abstract final class Profile {
  static const name = 'Hemang Wason';
  static const tagline = 'Buyer · Bengaluru';
  static const stats = [SellerStat('12', 'Purchases'), SellerStat('4.9★', 'Buyer rating'), SellerStat('1', 'Year on Vingo')];
  static const promoTitle = 'Sell on Vingo';
  static const promoBody = 'Your old camera could fetch ₹54,000. We pick it up and pay you after delivery.';
  static const rows = [
    ('profile', 'Account settings'),
    ('wallet', 'Payments & payouts'),
    ('bell', 'Notifications'),
    ('globe', 'Help centre'),
  ];
}

abstract final class QuickSwitch {
  static const title = 'Switch mode';
  static const hint = 'Hold Profile from any tab';
  static const buying = ('Buying', 'Explore, bids and your watchlist');
  static const selling = ('Selling', '5 live · 2 offers waiting');
}

class TodayCard {
  const TodayCard(this.photo, this.title, this.body);
  final Photo photo;
  final String title, body;
}

abstract final class Today {
  static const greeting = ['Good evening,', 'Arjun'];
  static const payoutCaption = 'On its way to your bank';
  static const payoutAmount = '₹12,400';
  static const payoutFoot = 'Lands Friday · 2 sales this week';

  /// Bar heights from the Figma sparkline (last bar is highlighted).
  static const bars = <double>[18, 30, 22, 44, 36, 52, 40];
  static const chips = ['Needs you · 3', 'Live · 5', 'Sold'];
  static const offers = TodayCard(Photo.phone, '2 offers on iPhone 15 Pro', 'Best ₹58,000 from Meera · you asked ₹62,000');
  static const pickup = TodayCard(Photo.sneakers, 'Pickup tomorrow, 10 AM – 12 PM', 'White low-tops · keep them boxed, the rider will call');
  static const draft = TodayCard(Photo.guitar, 'Finish your guitar listing', '2 of 4 steps done · add price and pickup');
}

enum OfferStatus { waiting, countered, accepted }

class Offer {
  const Offer(this.id, this.name, this.avatar, this.amount, this.meta, this.quote, this.status);
  final String id, name;
  final Avatar avatar;
  final String amount, meta;
  final String? quote;
  final OfferStatus status;

  Offer withStatus(OfferStatus s) => Offer(id, name, avatar, amount, meta, quote, s);
}

abstract final class OfferItem {
  static const photo = Photo.phone;
  static const title = 'iPhone 15 Pro, 256 GB';
  static const meta = 'You asked ₹62,000 · 3 offers · 41 watching';
}

const offers = [
  Offer('meera', 'Meera', Avatar.meera, '₹58,000', '2h ago · expires in 22h', '“Can pick a slot any day this week.”', OfferStatus.waiting),
  Offer('kabir', 'Kabir', Avatar.kabir, '₹56,500', '5h ago · expires in 19h', null, OfferStatus.waiting),
  Offer('priya', 'Priya', Avatar.priya, '₹55,000', 'yesterday · expires in 6h', null, OfferStatus.waiting),
];
const offersNote = 'You can counter once. The buyer then accepts or declines, so nobody haggles forever.';

abstract final class NewListing {
  static const step = 'Step 1 of 4';
  static const title = 'Add photos';
  static const body =
      'Add at least 4. Daylight, plain background, and show any marks honestly. Listings with 6+ photos sell 2× faster.';
  static const tip = "We spotted a camera. We'll suggest the title, category and a price from recent sales nearby.";
  static const required = 4;
  static const photo = Photo.camera;
}

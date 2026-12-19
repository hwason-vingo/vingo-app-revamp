/// Copy and demo data for the end-of-bid screens and "Similar listings · See all"
/// (Figma 1690:1363 / 1690:1518 / 1690:1628 / 1718:1328).
library;

import '../../bid/bid_models.dart';
import '../../home/home_style.dart' show Condition;

const _ev = 'assets/vingo/events';

/// The lot that just ended (shown on the hero card).
class EobItem {
  const EobItem({
    required this.title,
    required this.image,
    required this.seller,
    required this.event,
    required this.ended,
    required this.bids,
  });
  final String title, image, seller, event, ended;
  final int bids;

  factory EobItem.of(BidProduct p, {required int bids}) =>
      EobItem(title: p.title, image: p.image, seller: p.seller, event: p.eventLabel, ended: '8:15 PM', bids: bids);
}

const kEobItem = EobItem(
  title: 'Hot Wheels Datsun 240Z',
  image: 'assets/vingo/common/hotwheels_datsun.jpg',
  seller: 'rahul.diecast',
  event: 'Freebie Friday',
  ended: '8:15 PM',
  bids: 93,
);

/// A buy-now listing like the one that ended.
class SimilarListing {
  const SimilarListing({
    required this.title,
    required this.image,
    required this.price,
    required this.was,
    required this.condition,
    required this.railMeta,
    this.scale = '1:64',
    this.jdm = true,
    this.newest = 0,
    this.rating = 4.5,
  });
  final String title, image, railMeta, scale;
  final int price, was;
  final Condition condition;
  final bool jdm;
  final int newest; // lower = newer
  final double rating;

  int get save => was - price;
  bool get sealed => condition == Condition.sealed;
}

/// In the Figma grid order (1718:1328).
const kSimilarListings = <SimilarListing>[
  SimilarListing(
    title: 'Supra Turbo ’89',
    image: '$_ev/sim_supra.jpg',
    price: 640,
    was: 800,
    condition: Condition.sealed,
    railMeta: 'Sealed · 1:64',
    newest: 2,
    rating: 4.8,
  ),
  SimilarListing(
    title: 'Laurel 2000SGX',
    image: '$_ev/sim_laurel.jpg',
    price: 720,
    was: 900,
    condition: Condition.likeNew,
    railMeta: 'Loose · 1:64',
    newest: 0,
    rating: 4.6,
  ),
  SimilarListing(
    title: 'Skyline 2000GT ’72',
    image: '$_ev/sim_skyline.jpg',
    price: 950,
    was: 1200,
    condition: Condition.sealed,
    railMeta: 'Sealed · 1:64',
    newest: 1,
    rating: 4.7,
  ),
  SimilarListing(
    title: 'RX-7 FC ’89',
    image: '$_ev/sim_rx7.jpg',
    price: 780,
    was: 950,
    condition: Condition.good,
    railMeta: 'Loose · 1:64',
    newest: 3,
    rating: 4.4,
  ),
  SimilarListing(
    title: '911 S ’69',
    image: '$_ev/sim_911.jpg',
    price: 890,
    was: 1100,
    condition: Condition.likeNew,
    railMeta: 'Loose · 1:64',
    jdm: false,
    newest: 4,
    rating: 4.9,
  ),
  SimilarListing(
    title: 'Bluebird 510 ’70',
    image: '$_ev/sim_bluebird.jpg',
    price: 560,
    was: 700,
    condition: Condition.fair,
    railMeta: 'Loose · 1:64',
    newest: 5,
    rating: 4.2,
  ),
];

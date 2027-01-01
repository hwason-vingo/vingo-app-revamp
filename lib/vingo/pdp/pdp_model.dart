import 'package:flutter/widgets.dart';

import 'pdp_kit.dart';

/// Mock listing for the general PDP (Figma "Dev handoff PDP" 3077:26696): Farhan's DJI Mini 3.
/// A tapped product card swaps in its own name, price and photo; the rest stays the mock.
class PdpListing {
  const PdpListing({
    this.title = 'DJI Mini 3',
    this.price = 32000,
    this.was = 58000,
    this.photo,
    this.condition = 'Like new',
  });

  final String title, condition;
  final int price, was;

  /// First photo (a tapped card's own photo); null = the mock drone.
  final String? photo;

  int get save => was - price;
  int get off => was <= 0 ? 0 : ((save / was) * 100).round();
  String get thumb => photo ?? '$pdpV/hero.jpg';

  List<PdpPhoto> get photos => [
    PdpPhoto(photo ?? '$pdpV/hero.jpg', 'Front, arms open', 'Photo 1 of 4'),
    const PdpPhoto('$pdpV/photo_camera.jpg', 'The camera', 'Photo 2 of 4'),
    const PdpPhoto('$pdpV/photo_box.jpg', 'Everything in the box', 'Photo 3 of 4'),
    const PdpPhoto('$pdpV/scuff.jpg', 'Scuff on one leg', 'Photo 4 of 4, pinch to zoom'),
  ];
}

class PdpPhoto {
  const PdpPhoto(this.asset, this.title, this.line);
  final String asset, title, line;
}

/// A bid on the listing (newest first by amount).
class PdpBid {
  const PdpBid(this.name, this.amount, this.ago, this.a, this.b, {this.you = false});
  final String name, ago;
  final int amount;
  final Color a, b; // avatar gradient
  final bool you;
  String get initial => you ? 'You' : name[0];
}

const pdpBids = [
  PdpBid('Rohan', 30500, '2 min ago', Color(0xFFB5F0D9), Color(0xFF0ACE82)),
  PdpBid('Vivek', 30000, '18 min ago', Color(0xFFE5D6FC), Color(0xFFA875F4)),
  PdpBid('Priya', 29400, '1 hour ago', Color(0xFFFFF4BF), Color(0xFFFFDA2A)),
  PdpBid('Naman', 28800, '3 hours ago', Color(0xFFFFD6E8), Color(0xFFF472B6)),
  PdpBid('Aditi', 28000, 'Yesterday', Color(0xFFFFE1C7), Color(0xFFFF9447)),
  PdpBid('Kabir', 27200, 'Yesterday', Color(0xFF83CAFE), Color(0xFF31A7FE)),
];

const pdpHighest = 30500;

/// Similar items (02, 24) and Farhan's other listings (02, 36).
const pdpSimilar = [
  ('DJI Neo kit', 18500, '41% off', '$pdpV/img9.jpg'),
  ('Sony A6400', 52000, '42% off', '$pdpV/img10.jpg'),
  ('Canon 700D', 18500, '60% off', '$pdpV/img11.jpg'),
  ('35mm f/1.4 lens', 21000, '47% off', '$pdpV/img6.jpg'),
];

const pdpMoreFromFarhan = [
  ('35mm f/1.4 lens', 21000, 'Like new', '$pdpV/img6.jpg'),
  ('Gaming keyboard', 3900, 'Good', '$pdpV/img7.jpg'),
  ('ThinkPad X1', 24000, 'Good', '$pdpV/img8.jpg'),
];

const pdpReviews = [
  ('Dev', 'Bought a gimbal', 'Balanced it for me before it shipped.', '$pdpV/dev.jpg'),
  ('Meera', 'Bought filters', 'All six, no scratches.', '$pdpV/meera.jpg'),
];

/// Seller’s reviews carousel on the page (Figma 02 / 35): name, line, quote, photo or initial + colour.
const pdpSellerReviews = [
  ('Dev', 'bought a gimbal', 'Balanced it for me before it shipped.', '$pdpV/dev.jpg', Color(0x00000000)),
  ('Meera', 'bought filters', 'All six, no scratches.', '$pdpV/meera.jpg', Color(0x00000000)),
  ('Ravi', 'bought a tripod', 'Exactly what the photos showed.', '', Color(0xFF9EE5BF)),
  ('Anita', 'bought a lens', 'Packed well, came on time.', '', Color(0xFFD4C2FA)),
];

/// Bid standing on the page (Figma 01 / 17 / 18 / 23, PDP/Bid card states).
enum PdpStanding { none, leading, outbid, picked, noBids }

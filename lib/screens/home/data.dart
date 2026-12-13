import 'dart:ui' show Color;

import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/tokens.dart';

enum FeedId { home, events, picks, newFinds }

Listing _buy(String title, String meta, String price, String note, Photo image) =>
    Listing(type: ListingType.buyNow, title: title, meta: meta, price: price, priceNote: note, image: image);
Listing _live(String title, String meta, String price, String bids, String countdown, Photo image) => Listing(
      type: ListingType.auction,
      title: title,
      meta: meta,
      price: price,
      priceNote: bids,
      image: image,
      badge: BadgeType.live,
      countdown: countdown,
    );

final _steel = _live('Steel automatic, green dial', 'Excellent · Koramangala', '₹48,500', '14 bids', '2h 14m', Photo.watch);
final _mirrorless = _live('Mirrorless body + 24–70', 'Good · Indiranagar', '₹54,000', '9 bids', '47m', Photo.camera);
final _console = _live('Console, 2 controllers', 'Like new · HSR', '₹31,500', '6 bids', '3h 05m', Photo.console);
final _iphone = _buy('iPhone 15 Pro, 256 GB', 'Like new · Indiranagar', '₹62,000', '★ 4.9', Photo.phone);
final _sneakers = _buy('White leather low-tops', 'Worn twice · Jayanagar', '₹4,200', '★ 4.8', Photo.sneakers);
final _headphones = _buy('Over-ear ANC headphones', 'Good · HSR Layout', '₹8,900', '★ 4.7', Photo.headphones);
final _fieldWatch = _buy('Field watch, 38 mm', 'Like new · HSR Layout', '₹22,500', '★ 4.8', Photo.watch);
final _filmCamera = _buy('Film camera, 50 mm lens', 'Good · Basavanagudi', '₹14,000', '★ 4.7', Photo.camera);
final _guitar = _buy('Acoustic guitar, solid top', 'Good · Malleshwaram', '₹9,500', '★ 4.6', Photo.guitar);
final _macbook = _buy('MacBook Air M2, 13"', 'Excellent · Whitefield', '₹68,000', '★ 4.9', Photo.laptop);
final _handheld = _buy('Handheld console, OLED', 'Like new · Koramangala', '₹24,000', '★ 4.9', Photo.console);

final endingSoon = [_steel, _mirrorless, _console];
final freshNearYou = [_iphone, _sneakers, _headphones];
final liveNow = [_mirrorless, _steel, _console];
final becauseYouWatched = [_fieldWatch, _steel, _filmCamera];
final underBudget = [_headphones, _sneakers, _guitar];
final newFindsGrid = [_iphone, _filmCamera, _macbook, _sneakers, _handheld, _guitar];

const feedTabs = [
  (FeedId.home, 'Home', 'home'),
  (FeedId.events, 'Events', 'today'),
  (FeedId.picks, 'Picks for you', 'sparkle'),
  (FeedId.newFinds, 'New finds', 'bolt'),
];

class FeedHeader {
  const FeedHeader(this.gradient, this.search, this.dark);

  /// null = default brand gradient.
  final (Color, Color)? gradient;
  final String search;
  final bool dark;
}

/// Per-feed header (Figma Header 46:… / 48:267 / 48:5xx / 49:6xx): gradient, search placeholder, theme of the chips.
const feedHeader = {
  FeedId.home: FeedHeader(null, 'iPhone 15 Pro', true),
  FeedId.events: FeedHeader((Color(0xFFF5A524), Color(0xFFFFE3A6)), 'Watch night auction', false),
  FeedId.picks: FeedHeader((Color(0xFFFF9DB6), Color(0xFFFFE9EF)), 'Mechanical watches', false),
  FeedId.newFinds: FeedHeader((Color(0xFF8FD9A8), Color(0xFFE3F5EA)), 'Film cameras', false),
};

const categories = CategoryIconName.values;

const moments = MomentTheme.values;

const upcomingEvents = [
  ('SAT', '30', Surface.sun, 'Sneaker Saturday', '40 verified pairs · bidding opens 11 AM'),
  ('SUN', '01', Surface.sky, 'Camera swap meet', 'Koramangala hub · trade in your old kit'),
  ('WED', '04', Surface.mint, 'Retro gaming drop', 'Consoles & cartridges · live at 7 PM'),
];

const shelves = [
  ('Watching for you', '+6 more'),
  ('Recently viewed', '+12 more'),
  ('Saved searches', '3 alerts on'),
];

const filterChips = ['Just listed', 'Under ₹10k', 'Within 3 km', 'Vingo verified'];

/// Hero event countdown start: 02 h 14 min 36 s.
const heroCountdown = Duration(hours: 2, minutes: 14, seconds: 36);

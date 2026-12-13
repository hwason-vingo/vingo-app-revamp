import '../../assets/images.dart';
import '../../components/components.dart';
import '../../theme/tokens.dart';

/// Copy / data exactly as drawn in the Figma "Buy" page frames.

class RailListing {
  const RailListing(this.key, this.type, this.title, this.meta, this.price, this.priceNote, this.image, [this.countdown]);
  final String key;
  final ListingType type;
  final String title, meta, price, priceNote;
  final Photo image;
  final String? countdown;
}

const endingSoon = [
  RailListing('watch', ListingType.auction, 'Steel automatic, green dial', 'Excellent · Koramangala', '₹48,500', '14 bids', Photo.watch, '2h 14m'),
  RailListing('camera', ListingType.auction, 'Mirrorless body + 24–70', 'Good · Indiranagar', '₹54,000', '9 bids', Photo.camera, '47m'),
  RailListing('console', ListingType.auction, 'Console, 2 controllers', 'Like new · HSR Layout', '₹31,500', '22 bids', Photo.console, '3h'),
];

const fresh = [
  RailListing('phone', ListingType.buyNow, 'iPhone 15 Pro, 256 GB', 'Like new · Indiranagar', '₹62,000', '★ 4.9', Photo.phone),
  RailListing('sneakers', ListingType.buyNow, 'White leather low-tops, UK 9', 'Worn twice · Jayanagar', '₹4,200', '★ 4.8', Photo.sneakers),
  RailListing('guitar', ListingType.buyNow, 'Acoustic dreadnought', 'Good · Whitefield', '₹8,900', '★ 5.0', Photo.guitar),
];

const moments = MomentTheme.values;

class CategoryItem {
  const CategoryItem(this.label, this.object, this.surface);
  final String label;
  final Object3d object;
  final Surface surface;
}

class CategoryGroup {
  const CategoryGroup(this.title, this.items);
  final String title;
  final List<CategoryItem> items;
}

const _phonesAndComputers = [
  CategoryItem('Phones', Object3d.phone, Surface.iris),
  CategoryItem('Laptops', Object3d.laptop, Surface.sky),
  CategoryItem('Gaming', Object3d.controller, Surface.mint),
  CategoryItem('Audio', Object3d.headphones, Surface.sun),
];

const exploreCategoryGroups = [
  CategoryGroup('Phones & computers', _phonesAndComputers),
  CategoryGroup('Watches, cameras & more', [
    CategoryItem('Watches', Object3d.watch, Surface.stone),
    CategoryItem('Cameras', Object3d.camera, Surface.peach),
    CategoryItem('Sneakers', Object3d.sneaker, Surface.rose),
    CategoryItem('Music', Object3d.guitar, Surface.sun),
  ]),
];

const hubCategoryGroups = [
  CategoryGroup('Phones & computers', _phonesAndComputers),
  CategoryGroup('Watches & cameras', [
    CategoryItem('Watches', Object3d.watch, Surface.stone),
    CategoryItem('Cameras', Object3d.camera, Surface.peach),
    CategoryItem('Lenses', Object3d.camera, Surface.sky),
    CategoryItem('Smartwatch', Object3d.watch, Surface.iris),
  ]),
  CategoryGroup('Style & music', [
    CategoryItem('Sneakers', Object3d.sneaker, Surface.rose),
    CategoryItem('Guitars', Object3d.guitar, Surface.sun),
    CategoryItem('Headphones', Object3d.headphones, Surface.mint),
    CategoryItem('Keys', Object3d.guitar, Surface.stone),
  ]),
];

class Shelf {
  const Shelf(this.label, this.more, this.images, this.surface);
  final String label, more;
  final (Photo, Photo) images;
  final Surface surface;
}

const shelves = [
  Shelf('Watching for you', '+6 more', (Photo.camera, Photo.watch), Surface.sky),
  Shelf('Recently viewed', '+12 more', (Photo.phone, Photo.laptop), Surface.iris),
  Shelf('Saved searches', '3 alerts on', (Photo.headphones, Photo.console), Surface.mint),
];

const collections = [
  [
    Shelf('Phones under ₹30k', '+18 more', (Photo.phone, Photo.laptop), Surface.iris),
    Shelf('Creator kit', '+9 more', (Photo.camera, Photo.headphones), Surface.peach),
    Shelf('Home studio', '+7 more', (Photo.guitar, Photo.headphones), Surface.sun),
  ],
  [
    Shelf('Game night', '+11 more', (Photo.console, Photo.headphones), Surface.mint),
    Shelf('Weekend watches', '+14 more', (Photo.watch, Photo.sneakers), Surface.stone),
    Shelf('Work from café', '+20 more', (Photo.laptop, Photo.phone), Surface.sky),
  ],
];

const exploreTabs = <(String, String, Object3d?)>[
  ('all', 'All', null),
  ('phones', 'Phones', Object3d.phone),
  ('watches', 'Watches', Object3d.watch),
  ('gaming', 'Gaming', Object3d.controller),
  ('cameras', 'Cameras', Object3d.camera),
  ('audio', 'Audio', Object3d.headphones),
];

const searchChips = ['Auctions', 'Buy now', 'Under ₹70k', 'Like new', 'Within 5 km'];

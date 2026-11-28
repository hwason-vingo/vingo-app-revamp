import type { CategorySurface } from '../../components';
import type { MomentTheme } from '../../components';
import type { Object3dName, PhotoName } from '../../assets/images';

/** Copy / data exactly as drawn in the Figma "Buy" page frames. */

export interface RailListing {
  key: string;
  type: 'Buy now' | 'Auction';
  title: string;
  meta: string;
  price: string;
  priceNote: string;
  image: PhotoName;
  countdown?: string;
}

export const ENDING_SOON: RailListing[] = [
  { key: 'watch', type: 'Auction', title: 'Steel automatic, green dial', meta: 'Excellent · Koramangala', price: '₹48,500', priceNote: '14 bids', image: 'watch', countdown: '2h 14m' },
  { key: 'camera', type: 'Auction', title: 'Mirrorless body + 24–70', meta: 'Good · Indiranagar', price: '₹54,000', priceNote: '9 bids', image: 'camera', countdown: '47m' },
  { key: 'console', type: 'Auction', title: 'Console, 2 controllers', meta: 'Like new · HSR Layout', price: '₹31,500', priceNote: '22 bids', image: 'console', countdown: '3h' },
];

export const FRESH: RailListing[] = [
  { key: 'phone', type: 'Buy now', title: 'iPhone 15 Pro, 256 GB', meta: 'Like new · Indiranagar', price: '₹62,000', priceNote: '★ 4.9', image: 'phone' },
  { key: 'sneakers', type: 'Buy now', title: 'White leather low-tops, UK 9', meta: 'Worn twice · Jayanagar', price: '₹4,200', priceNote: '★ 4.8', image: 'sneakers' },
  { key: 'guitar', type: 'Buy now', title: 'Acoustic dreadnought', meta: 'Good · Whitefield', price: '₹8,900', priceNote: '★ 5.0', image: 'guitar' },
];

export const MOMENTS: MomentTheme[] = ['Student budget', 'Creator kit', 'Game night', 'Gift it'];

export interface CategoryItem { label: string; object: Object3dName; surface: CategorySurface }
export interface CategoryGroup { title: string; items: CategoryItem[] }

export const EXPLORE_CATEGORY_GROUPS: CategoryGroup[] = [
  { title: 'Phones & computers', items: [
    { label: 'Phones', object: 'phone', surface: 'surfaceIris' },
    { label: 'Laptops', object: 'laptop', surface: 'surfaceSky' },
    { label: 'Gaming', object: 'controller', surface: 'surfaceMint' },
    { label: 'Audio', object: 'headphones', surface: 'surfaceSun' },
  ] },
  { title: 'Watches, cameras & more', items: [
    { label: 'Watches', object: 'watch', surface: 'surfaceStone' },
    { label: 'Cameras', object: 'camera', surface: 'surfacePeach' },
    { label: 'Sneakers', object: 'sneaker', surface: 'surfaceRose' },
    { label: 'Music', object: 'guitar', surface: 'surfaceSun' },
  ] },
];

export const HUB_CATEGORY_GROUPS: CategoryGroup[] = [
  { title: 'Phones & computers', items: EXPLORE_CATEGORY_GROUPS[0].items },
  { title: 'Watches & cameras', items: [
    { label: 'Watches', object: 'watch', surface: 'surfaceStone' },
    { label: 'Cameras', object: 'camera', surface: 'surfacePeach' },
    { label: 'Lenses', object: 'camera', surface: 'surfaceSky' },
    { label: 'Smartwatch', object: 'watch', surface: 'surfaceIris' },
  ] },
  { title: 'Style & music', items: [
    { label: 'Sneakers', object: 'sneaker', surface: 'surfaceRose' },
    { label: 'Guitars', object: 'guitar', surface: 'surfaceSun' },
    { label: 'Headphones', object: 'headphones', surface: 'surfaceMint' },
    { label: 'Keys', object: 'guitar', surface: 'surfaceStone' },
  ] },
];

export interface Shelf { label: string; more: string; images: [PhotoName, PhotoName]; surface: CategorySurface }

export const SHELVES: Shelf[] = [
  { label: 'Watching for you', more: '+6 more', images: ['camera', 'watch'], surface: 'surfaceSky' },
  { label: 'Recently viewed', more: '+12 more', images: ['phone', 'laptop'], surface: 'surfaceIris' },
  { label: 'Saved searches', more: '3 alerts on', images: ['headphones', 'console'], surface: 'surfaceMint' },
];

export const COLLECTIONS: Shelf[][] = [
  [
    { label: 'Phones under ₹30k', more: '+18 more', images: ['phone', 'laptop'], surface: 'surfaceIris' },
    { label: 'Creator kit', more: '+9 more', images: ['camera', 'headphones'], surface: 'surfacePeach' },
    { label: 'Home studio', more: '+7 more', images: ['guitar', 'headphones'], surface: 'surfaceSun' },
  ],
  [
    { label: 'Game night', more: '+11 more', images: ['console', 'headphones'], surface: 'surfaceMint' },
    { label: 'Weekend watches', more: '+14 more', images: ['watch', 'sneakers'], surface: 'surfaceStone' },
    { label: 'Work from café', more: '+20 more', images: ['laptop', 'phone'], surface: 'surfaceSky' },
  ],
];

export const EXPLORE_TABS: { key: string; label: string; icon?: Object3dName }[] = [
  { key: 'all', label: 'All' },
  { key: 'phones', label: 'Phones', icon: 'phone' },
  { key: 'watches', label: 'Watches', icon: 'watch' },
  { key: 'gaming', label: 'Gaming', icon: 'controller' },
  { key: 'cameras', label: 'Cameras', icon: 'camera' },
  { key: 'audio', label: 'Audio', icon: 'headphones' },
];

export const SEARCH_CHIPS = ['Auctions', 'Buy now', 'Under ₹70k', 'Like new', 'Within 5 km'];

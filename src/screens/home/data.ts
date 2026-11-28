import type { ListingCardProps } from '../../components';

export type FeedId = 'home' | 'events' | 'picks' | 'new';

type CardData = Pick<ListingCardProps, 'type' | 'title' | 'meta' | 'price' | 'priceNote' | 'image' | 'badge' | 'countdown'>;

const buy = (title: string, meta: string, price: string, priceNote: string, image: NonNullable<ListingCardProps['image']>): CardData => ({
  type: 'Buy now', title, meta, price, priceNote, image,
});
const live = (title: string, meta: string, price: string, bids: string, countdown: string, image: NonNullable<ListingCardProps['image']>): CardData => ({
  type: 'Auction', title, meta, price, priceNote: bids, image, badge: 'Live', countdown,
});

const steel = live('Steel automatic, green dial', 'Excellent · Koramangala', '₹48,500', '14 bids', '2h 14m', 'watch');
const mirrorless = live('Mirrorless body + 24–70', 'Good · Indiranagar', '₹54,000', '9 bids', '47m', 'camera');
const console_ = live('Console, 2 controllers', 'Like new · HSR', '₹31,500', '6 bids', '3h 05m', 'console');
const iphone = buy('iPhone 15 Pro, 256 GB', 'Like new · Indiranagar', '₹62,000', '★ 4.9', 'phone');
const sneakers = buy('White leather low-tops', 'Worn twice · Jayanagar', '₹4,200', '★ 4.8', 'sneakers');
const headphones = buy('Over-ear ANC headphones', 'Good · HSR Layout', '₹8,900', '★ 4.7', 'headphones');
const fieldWatch = buy('Field watch, 38 mm', 'Like new · HSR Layout', '₹22,500', '★ 4.8', 'watch');
const filmCamera = buy('Film camera, 50 mm lens', 'Good · Basavanagudi', '₹14,000', '★ 4.7', 'camera');
const guitar = buy('Acoustic guitar, solid top', 'Good · Malleshwaram', '₹9,500', '★ 4.6', 'guitar');
const macbook = buy('MacBook Air M2, 13"', 'Excellent · Whitefield', '₹68,000', '★ 4.9', 'laptop');
const handheld = buy('Handheld console, OLED', 'Like new · Koramangala', '₹24,000', '★ 4.9', 'console');

export const endingSoon = [steel, mirrorless, console_];
export const freshNearYou = [iphone, sneakers, headphones];
export const liveNow = [mirrorless, steel, console_];
export const becauseYouWatched = [fieldWatch, steel, filmCamera];
export const underBudget = [headphones, sneakers, guitar];
export const newFindsGrid = [iphone, filmCamera, macbook, sneakers, handheld, guitar];

export const feedTabs: { id: FeedId; label: string; icon: 'home' | 'today' | 'sparkle' | 'bolt' }[] = [
  { id: 'home', label: 'Home', icon: 'home' },
  { id: 'events', label: 'Events', icon: 'today' },
  { id: 'picks', label: 'Picks for you', icon: 'sparkle' },
  { id: 'new', label: 'New finds', icon: 'bolt' },
];

/** Per-feed header (Figma Header 46:… / 48:267 / 48:5xx / 49:6xx): gradient, search placeholder, theme of the chips. */
export const feedHeader: Record<FeedId, { gradient: readonly [string, string] | null; search: string; dark: boolean }> = {
  home: { gradient: null, search: 'iPhone 15 Pro', dark: true },
  events: { gradient: ['#f5a524', '#ffe3a6'], search: 'Watch night auction', dark: false },
  picks: { gradient: ['#ff9db6', '#ffe9ef'], search: 'Mechanical watches', dark: false },
  new: { gradient: ['#8fd9a8', '#e3f5ea'], search: 'Film cameras', dark: false },
};

export const categories = ['All', 'Phones', 'Laptops', 'Watches', 'Cameras', 'Audio', 'Gaming', 'Sneakers', 'Music'] as const;

export const moments = ['Student budget', 'Creator kit', 'Game night', 'Gift it'] as const;

export const upcomingEvents = [
  { dow: 'SAT', day: '30', surface: 'surfaceSun', title: 'Sneaker Saturday', sub: '40 verified pairs · bidding opens 11 AM' },
  { dow: 'SUN', day: '01', surface: 'surfaceSky', title: 'Camera swap meet', sub: 'Koramangala hub · trade in your old kit' },
  { dow: 'WED', day: '04', surface: 'surfaceMint', title: 'Retro gaming drop', sub: 'Consoles & cartridges · live at 7 PM' },
] as const;

export const shelves = [
  { label: 'Watching for you', more: '+6 more' },
  { label: 'Recently viewed', more: '+12 more' },
  { label: 'Saved searches', more: '3 alerts on' },
] as const;

export const filterChips = ['Just listed', 'Under ₹10k', 'Within 3 km', 'Vingo verified'] as const;

/** Hero event countdown start: 02 h 14 min 36 s. */
export const HERO_COUNTDOWN_MS = (2 * 3600 + 14 * 60 + 36) * 1000;

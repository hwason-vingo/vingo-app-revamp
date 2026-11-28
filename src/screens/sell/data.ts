import type { AvatarName, PhotoName } from '../../assets/images';

/** Copy / numbers exactly as shown in the Figma "Sell & Switch" frames. */

export const PROFILE = {
  name: 'Hemang Wason',
  tagline: 'Buyer · Bengaluru',
  stats: [
    { value: '12', label: 'Purchases' },
    { value: '4.9★', label: 'Buyer rating' },
    { value: '1', label: 'Year on Vingo' },
  ],
  promo: {
    title: 'Sell on Vingo',
    body: 'Your old camera could fetch ₹54,000. We pick it up and pay you after delivery.',
  },
  rows: [
    { icon: 'profile', label: 'Account settings' },
    { icon: 'wallet', label: 'Payments & payouts' },
    { icon: 'bell', label: 'Notifications' },
    { icon: 'globe', label: 'Help centre' },
  ] as const,
};

export const QUICK_SWITCH = {
  title: 'Switch mode',
  hint: 'Hold Profile from any tab',
  buying: { label: 'Buying', sub: 'Explore, bids and your watchlist' },
  selling: { label: 'Selling', sub: '5 live · 2 offers waiting' },
};

export interface TodayCard {
  kind: 'OFFERS' | 'PICKUP' | 'DRAFT';
  photo: PhotoName;
  title: string;
  body: string;
}
export const TODAY = {
  greeting: ['Good evening,', 'Arjun'],
  payout: { caption: 'On its way to your bank', amount: '₹12,400', foot: 'Lands Friday · 2 sales this week' },
  /** Bar heights from the Figma sparkline (last bar is highlighted). */
  bars: [18, 30, 22, 44, 36, 52, 40],
  chips: ['Needs you · 3', 'Live · 5', 'Sold'],
  offers: { photo: 'phone', title: '2 offers on iPhone 15 Pro', body: 'Best ₹58,000 from Meera · you asked ₹62,000' } as Omit<TodayCard, 'kind'>,
  pickup: { photo: 'sneakers', title: 'Pickup tomorrow, 10 AM – 12 PM', body: 'White low-tops · keep them boxed, the rider will call' } as Omit<TodayCard, 'kind'>,
  draft: { photo: 'guitar', title: 'Finish your guitar listing', body: '2 of 4 steps done · add price and pickup' } as Omit<TodayCard, 'kind'>,
};

export type OfferStatus = 'waiting' | 'countered' | 'accepted';
export interface Offer {
  id: string;
  name: string;
  avatar: AvatarName;
  amount: string;
  meta: string;
  quote?: string;
  status: OfferStatus;
}
export const OFFER_ITEM = { photo: 'phone' as PhotoName, title: 'iPhone 15 Pro, 256 GB', meta: 'You asked ₹62,000 · 3 offers · 41 watching' };
export const OFFERS: Offer[] = [
  { id: 'meera', name: 'Meera', avatar: 'meera', amount: '₹58,000', meta: '2h ago · expires in 22h', quote: '“Can pick a slot any day this week.”', status: 'waiting' },
  { id: 'kabir', name: 'Kabir', avatar: 'kabir', amount: '₹56,500', meta: '5h ago · expires in 19h', status: 'waiting' },
  { id: 'priya', name: 'Priya', avatar: 'priya', amount: '₹55,000', meta: 'yesterday · expires in 6h', status: 'waiting' },
];
export const OFFERS_NOTE = 'You can counter once. The buyer then accepts or declines, so nobody haggles forever.';

export const NEW_LISTING = {
  step: 'Step 1 of 4',
  title: 'Add photos',
  body: 'Add at least 4. Daylight, plain background, and show any marks honestly. Listings with 6+ photos sell 2× faster.',
  tip: "We spotted a camera. We'll suggest the title, category and a price from recent sales nearby.",
  required: 4,
  photo: 'camera' as PhotoName,
};

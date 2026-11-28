/** Copy, prices and rules for the Bidding flow (Figma page "Bidding", Product rules 24:3). */

export const AUCTION = {
  title: 'Steel automatic, green dial',
  meta: 'Pre-owned watch in Koramangala, Bengaluru',
  condition: 'Excellent · box and papers · 2021 · 40 mm',
  currentBid: 48500,
  bids: 14,
  buyNow: 56000,
  /** ms until the auction ends, at first render (2h 14m + 59s so the label reads "2h 14m"). */
  endsInMs: (2 * 60 + 14) * 60000 + 59000,
  bidders: [
    { name: 'r***4', amount: 48500, when: '2 min ago' },
    { name: 's***a', amount: 48000, when: '9 min ago' },
    { name: 'k***1', amount: 47500, when: '21 min ago' },
  ],
  about:
    'Bought in 2021 from an authorised dealer. Serviced in March 2025, keeps about +4 s a day. Small desk-diving marks on the clasp, crystal is perfect. Comes with box, papers and two extra links.',
} as const;

/** Increment table: ₹50 under ₹1k · ₹100 under ₹5k · ₹250 under ₹25k · ₹500 under ₹1L · ₹1,000 above. */
export function increment(amount: number): number {
  if (amount < 1000) return 50;
  if (amount < 5000) return 100;
  if (amount < 25000) return 250;
  if (amount < 100000) return 500;
  return 1000;
}

/** Smallest valid next bid. */
export const nextMin = (current: number) => current + increment(current);

/** Indian grouping with ₹ (48,500 · 1,00,000). */
export function rupees(n: number): string {
  const s = String(Math.round(n));
  if (s.length <= 3) return `₹${s}`;
  const last3 = s.slice(-3);
  const rest = s.slice(0, -3).replace(/\B(?=(\d{2})+(?!\d))/g, ',');
  return `₹${rest},${last3}`;
}

export type BidFilter = 'Live' | 'Won' | 'Lost' | 'Offers';

export interface BidRow {
  id: string;
  state: 'Outbid' | 'Leading';
  title: string;
  detail: string;
  ends: string;
  image: 'watch' | 'camera' | 'console';
}

export const LIVE_BIDS: BidRow[] = [
  { id: 'watch', state: 'Outbid', title: 'Steel automatic, green dial', detail: '₹50,000 top bid · your max ₹49,500', ends: 'Ends in 47m', image: 'watch' },
  { id: 'camera', state: 'Leading', title: 'Mirrorless body + 24–70', detail: 'You lead at ₹54,000 · max ₹57,000', ends: 'Ends in 5h 10m', image: 'camera' },
  { id: 'console', state: 'Leading', title: 'Console, 2 controllers', detail: 'You lead at ₹31,500 · max ₹33,000', ends: 'Ends tomorrow, 9 PM', image: 'console' },
];

export const WON = {
  title: 'Mirrorless body + 24–70',
  badge: 'Won at ₹54,000',
  eta: 'Arriving tomorrow by 7 PM',
  steps: [
    { title: 'You won the auction', sub: 'Today, 4:12 PM', state: 'done' },
    { title: 'Picked up from Priya', sub: 'Tomorrow, 10 AM – 12 PM', state: 'current' },
    { title: 'Re-verified at Vingo hub', sub: 'Sensor, shutter count, lens glass', state: 'pending' },
    { title: 'Out for delivery', sub: "We'll text you the rider's details", state: 'pending' },
    { title: 'Delivered', sub: '3-day returns start now', state: 'pending' },
  ] as { title: string; sub: string; state: 'done' | 'current' | 'pending' }[],
  paid: 'Paid ₹54,000',
  paidNote: 'UPI · held by Vingo until delivery',
};

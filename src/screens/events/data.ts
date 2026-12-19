import type { AvatarName, PhotoName } from '../../assets/images';

/** One Freebie Friday drop, shown as a collectible card. Copy mirrors Figma "Freebie · Collectible" (229:719). */
export interface Drop {
  id: string;
  photo: PhotoName;
  avatar: AvatarName;
  seller: string;
  sellerMeta: string;
  /** Card face title (line break allowed). */
  title: string;
  /** Full listing title (card back + bids section). */
  fullTitle: string;
  condition: string;
  /** Live drops tick down; upcoming ones show their start time. */
  live: boolean;
  startsAt: string;
  /** Seconds left for the live drop. */
  secondsLeft: number;
  price: number;
  bids: number;
  retail: string;
  watching: string;
}

export const DROPS: Drop[] = [
  {
    id: 'cam', photo: 'camera', avatar: 'kabir', seller: 'Kabir Shah', sellerMeta: 'Seller · ★ 4.9',
    title: 'Mirrorless\nCamera', fullTitle: 'Mirrorless body + 24-70', condition: 'Good · Indiranagar',
    live: true, startsAt: '7:00 PM', secondsLeft: 152, price: 347, bids: 14,
    retail: '₹1,10,000', watching: '4.8k',
  },
  {
    id: 'watch', photo: 'watch', avatar: 'priya', seller: 'Priya Nair', sellerMeta: 'Seller · ★ 4.8',
    title: 'Steel\nAutomatic', fullTitle: 'Steel automatic, green dial', condition: 'Excellent · Koramangala',
    live: false, startsAt: '7:05 PM', secondsLeft: 0, price: 1, bids: 0,
    retail: '₹72,000', watching: '1.9k',
  },
  {
    id: 'phone', photo: 'phone', avatar: 'arjun', seller: 'Arjun Rao', sellerMeta: 'Seller · ★ 4.9',
    title: 'iPhone\n15 Pro', fullTitle: 'iPhone 15 Pro, 256 GB', condition: 'Like new · HSR Layout',
    live: false, startsAt: '7:10 PM', secondsLeft: 0, price: 1, bids: 0,
    retail: '₹1,34,900', watching: '3.1k',
  },
  {
    id: 'audio', photo: 'headphones', avatar: 'meera', seller: 'Meera Iyer', sellerMeta: 'Seller · ★ 4.7',
    title: 'Over-ear\nHeadphones', fullTitle: 'Over-ear ANC headphones', condition: 'Like new · Indiranagar',
    live: false, startsAt: '7:15 PM', secondsLeft: 0, price: 1, bids: 0,
    retail: '₹29,990', watching: '2.3k',
  },
];

export interface Bid { avatar: AvatarName; name: string; time: string; amount: number }

export const INITIAL_BIDS: Bid[] = [
  { avatar: 'kabir', name: 'Kabir', time: '7:02 PM', amount: 347 },
  { avatar: 'priya', name: 'Priya', time: '7:02 PM', amount: 342 },
  { avatar: 'arjun', name: 'Arjun', time: '7:01 PM', amount: 330 },
  { avatar: 'meera', name: 'Meera', time: '7:01 PM', amount: 301 },
];

/** Bidders that "arrive" while the screen is open (live tick). */
export const INCOMING: { avatar: AvatarName; name: string }[] = [
  { avatar: 'meera', name: 'Meera' },
  { avatar: 'arjun', name: 'Arjun' },
  { avatar: 'priya', name: 'Priya' },
  { avatar: 'kabir', name: 'Kabir' },
];

export const formatRupees = (n: number) => '₹' + n.toLocaleString('en-IN');
export const formatClock = (s: number) => {
  const m = Math.floor(Math.max(0, s) / 60);
  const r = Math.max(0, s) % 60;
  return `${String(m).padStart(2, '0')}:${String(r).padStart(2, '0')}`;
};

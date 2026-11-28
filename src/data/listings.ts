import type { Listing } from '../components/ui';

export const LISTINGS: Record<string, Listing> = {
  watch: { id: 'watch', img: 'watch', title: 'Steel automatic, green dial', meta: 'Excellent · Koramangala', price: '₹48,500', note: '14 bids', live: 'LIVE · 2h 14m' },
  camera: { id: 'camera', img: 'camera', title: 'Mirrorless body + 24–70', meta: 'Good · Indiranagar', price: '₹54,000', note: '9 bids', live: 'LIVE · 47m' },
  console: { id: 'console', img: 'console', title: 'Console, 2 controllers', meta: 'Like new · HSR', price: '₹31,500', note: '6 bids', live: 'LIVE · 3h 05m' },
  phone: { id: 'phone', img: 'phone', title: 'iPhone 15 Pro, 256 GB', meta: 'Like new · Indiranagar', price: '₹62,000', note: '★ 4.9', rating: '4.92 (52)' },
  sneakers: { id: 'sneakers', img: 'sneakers', title: 'White leather low-tops', meta: 'Worn twice · Jayanagar', price: '₹4,200', note: '★ 4.8' },
  headphones: { id: 'headphones', img: 'headphones', title: 'Over-ear ANC headphones', meta: 'Good · HSR Layout', price: '₹8,900', note: '★ 4.7' },
  laptop: { id: 'laptop', img: 'laptop', title: 'MacBook Air M2, 13"', meta: 'Excellent · Whitefield', price: '₹68,000', note: '★ 4.9' },
  guitar: { id: 'guitar', img: 'guitar', title: 'Acoustic guitar, solid top', meta: 'Good · Malleshwaram', price: '₹9,500', note: '★ 4.6' },
  watch2: { id: 'watch2', img: 'watch', title: 'Field watch, 38 mm', meta: 'Like new · HSR Layout', price: '₹22,500', note: '★ 4.8' },
  camera2: { id: 'camera2', img: 'camera', title: 'Film camera, 50 mm lens', meta: 'Good · Basavanagudi', price: '₹14,000', note: '★ 4.7' },
  console2: { id: 'console2', img: 'console', title: 'Handheld console, OLED', meta: 'Like new · Koramangala', price: '₹24,000', note: '★ 4.9' },
};
export const L = (...ids: string[]) => ids.map((id) => LISTINGS[id]);

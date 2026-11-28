import type { AvatarName, Object3dName, PhotoName } from '../../assets/images';
import type { ColorTokens } from '../../theme';

/**
 * Onboarding flow (Figma page "Onboarding" 2:8; behaviour from "Product rules" 24:54):
 *   01 Welcome -> 02 Log in -> 03 What brings you here -> 04 Pick interests -> 05 Your area
 *   -> 06 Practice auction -> 07 You won -> Explore (Sell / Both -> new-listing).
 *
 * Figma notes (frames Note/1→2, 2→3, 3→4 — prototype only, "SMART ANIMATE · 700ms"):
 *   1→2  Grid → strip: the masonry tiles shrink into a 64px strip under the header. Prices fade,
 *        and the copy cross-fades into the form.
 *   2→3  Strip → grid: the strip expands into the interest grid. Tiles keep their photos and gain
 *        labels and selection rings.
 *   3→4  Grid → pins: the tiles shrink into round pins on the map. Your picks land inside the
 *        radius; the rest stay faint outside it.
 * (These describe the variant-C prototype transitions; the screens themselves are static here.)
 */

// ── tiny cross-screen store (the nav has no params) ───────────────────────────
export type Intent = 'buy' | 'sell' | 'both';
export const flow: { intent: Intent; practice: { max: number; paid: number } } = {
  intent: 'buy',
  practice: { max: 3000, paid: 2700 },
};

export const inr = (n: number) => '₹' + n.toLocaleString('en-IN');

// ── 01 Welcome: live listing wall ─────────────────────────────────────────────
export interface WallTile { photo: PhotoName; price: string; live?: boolean }
export interface WallColumn { x: number; y0: number; tiles: WallTile[] }
export const WALL_COLUMNS: WallColumn[] = [
  { x: 12, y0: -40, tiles: [
    { photo: 'phone', price: '₹62,000' }, { photo: 'camera', price: '₹54,000' }, { photo: 'guitar', price: '₹8,900' } ] },
  { x: 142, y0: -96, tiles: [
    { photo: 'watch', price: '₹48,500', live: true }, { photo: 'console', price: '₹31,500' }, { photo: 'sneakers', price: '₹4,200' } ] },
  { x: 272, y0: -40, tiles: [
    { photo: 'headphones', price: '₹2,600', live: true }, { photo: 'laptop', price: '₹71,000' }, { photo: 'phone', price: '₹62,000' } ] },
];

// ── 03 What brings you here ───────────────────────────────────────────────────
export interface IntentOption {
  key: Intent; title: string; body: string;
  surface: keyof ColorTokens; art: [Object3dName, Object3dName];
}
export const INTENT_OPTIONS: IntentOption[] = [
  { key: 'buy', title: "I'm here to buy", body: 'Bid on or buy re-verified pre-owned tech, delivered tomorrow.', surface: 'surfaceIris', art: ['phone', 'watch'] },
  { key: 'sell', title: "I'm here to sell", body: 'List in 2 minutes. We pick it up, check it and pay you.', surface: 'surfacePeach', art: ['camera', 'headphones'] },
  { key: 'both', title: 'A bit of both', body: "Start in buying. Switch to selling from Profile when you're ready.", surface: 'surfaceMint', art: ['controller', 'laptop'] },
];

// ── 04 Pick interests ─────────────────────────────────────────────────────────
export interface Interest { key: string; label: string; surface: keyof ColorTokens; art: Object3dName; photo: PhotoName }
export const INTERESTS: Interest[] = [
  { key: 'phones', label: 'Phones', surface: 'surfaceIris', art: 'phone', photo: 'phone' },
  { key: 'laptops', label: 'Laptops', surface: 'surfaceSky', art: 'laptop', photo: 'laptop' },
  { key: 'watches', label: 'Watches', surface: 'surfaceStone', art: 'watch', photo: 'watch' },
  { key: 'gaming', label: 'Gaming', surface: 'surfaceMint', art: 'controller', photo: 'console' },
  { key: 'cameras', label: 'Cameras', surface: 'surfacePeach', art: 'camera', photo: 'camera' },
  { key: 'audio', label: 'Audio', surface: 'surfaceSun', art: 'headphones', photo: 'headphones' },
  { key: 'sneakers', label: 'Sneakers', surface: 'surfaceRose', art: 'sneaker', photo: 'sneakers' },
  { key: 'music', label: 'Music', surface: 'surfaceSun', art: 'guitar', photo: 'guitar' },
];
export const INTERESTS_PICKED_DEFAULT = ['phones', 'watches', 'cameras', 'audio'];
export const INTERESTS_MIN = 3;

// ── 05 Your area ──────────────────────────────────────────────────────────────
export const PINCODE_DEFAULT = '560034 · Koramangala, Bengaluru';
/** Map illustration colours that are not design tokens (Figma map fills). */
export const MAP_PARK_GREEN = '#C7E6CC';

// ── 06 Practice auction ───────────────────────────────────────────────────────
export const PRACTICE = {
  item: 'Sage over-ear headphones',
  condition: 'Like new · practice item',
  startSeconds: 24,         // "LIVE · 0:24"
  rivalBid: 2600,           // "Bidder 2 leads"
  step: 100,                // 2,400 → 2,500 → 2,600 in the bid history
  defaultMax: 3000,
  maxCeiling: 5000,
  // rows of the history card at the Figma snapshot (age in seconds)
  history: [
    { who: 'Bidder 2', amount: 2600, age: 0, you: false },
    { who: 'You · auto-bid', amount: 2500, age: 8, you: true },
    { who: 'Bidder 2', amount: 2400, age: 12, you: false },
  ],
};

export type { AvatarName };

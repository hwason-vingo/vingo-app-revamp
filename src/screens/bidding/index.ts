import type { ScreenDef } from '../../app/types';
import { BidSheetScreen } from './BidSheetScreen';
import { BidsScreen } from './BidsScreen';
import { ProductScreen } from './ProductScreen';
import { WonTrackingScreen } from './WonTrackingScreen';

/** Figma page "Bidding" (2:11): product page → bid sheet → Bids tab → won & tracking. */
export const screens: ScreenDef[] = [
  {
    id: 'product', title: 'Product · auction (full scroll)', group: 'Bidding', kind: 'stack',
    figmaFrame: 'Product · auction (full scroll)', figmaNodeId: '17:2', component: ProductScreen, statusBar: 'Light',
  },
  {
    id: 'bid-sheet', title: 'Bid sheet · set max bid', group: 'Bidding', kind: 'sheet',
    figmaFrame: 'Bid sheet · set max bid', figmaNodeId: '17:237', component: BidSheetScreen, behind: 'product',
  },
  {
    id: 'bids', title: 'Bids · live', group: 'Bidding', kind: 'tab',
    figmaFrame: 'Bids · live', figmaNodeId: '17:314', component: BidsScreen, mode: 'buying', tab: 'bids', statusBar: 'Dark',
  },
  {
    id: 'won-tracking', title: 'Won · on its way', group: 'Bidding', kind: 'stack',
    figmaFrame: 'Won · on its way', figmaNodeId: '17:445', component: WonTrackingScreen, statusBar: 'Dark',
  },
];

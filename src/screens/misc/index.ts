import type { ScreenDef } from '../../app/types';
import { ListingsScreen, MessagesScreen, WatchlistScreen } from './Placeholder';

export const screens: ScreenDef[] = [
  { id: 'watchlist', title: 'Watchlist (no design yet)', group: 'Placeholders', kind: 'tab', mode: 'buying', tab: 'watchlist',
    figmaFrame: '— (Product rules only)', figmaNodeId: '24:41', component: WatchlistScreen },
  { id: 'messages', title: 'Messages (no design yet)', group: 'Placeholders', kind: 'tab', tab: 'messages',
    figmaFrame: '— (Product rules only)', figmaNodeId: '24:41', component: MessagesScreen },
  { id: 'listings', title: 'Listings (no design yet)', group: 'Placeholders', kind: 'tab', mode: 'selling', tab: 'listings',
    figmaFrame: '— (Product rules only)', figmaNodeId: '24:41', component: ListingsScreen },
];

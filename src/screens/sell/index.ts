import type { ScreenDef } from '../../app/types';
import { NewListingScreen } from './NewListingScreen';
import { OffersScreen } from './OffersScreen';
import { ProfileScreen } from './ProfileScreen';
import { QuickSwitchOverlay } from './QuickSwitchOverlay';
import { TodayScreen } from './TodayScreen';

/** Screens for Figma page "Sell & Switch" (2:10). */
export const screens: ScreenDef[] = [
  { id: 'profile', title: 'Profile · buying, with switch', group: 'Sell & Switch', kind: 'tab', tab: 'profile',
    figmaFrame: 'Profile · buying, with switch', figmaNodeId: '18:2', component: ProfileScreen },
  { id: 'quick-switch', title: 'Quick switch · long-press Profile', group: 'Sell & Switch', kind: 'overlay', behind: 'explore',
    figmaFrame: 'Quick switch · long-press Profile', figmaNodeId: '18:182', component: QuickSwitchOverlay },
  { id: 'today', title: 'Selling · Today', group: 'Sell & Switch', kind: 'tab', mode: 'selling', tab: 'today',
    figmaFrame: 'Selling · Today', figmaNodeId: '18:266', component: TodayScreen },
  { id: 'offers', title: 'Selling · Offers', group: 'Sell & Switch', kind: 'tab', mode: 'selling', tab: 'offers',
    figmaFrame: 'Selling · Offers', figmaNodeId: '18:382', component: OffersScreen },
  { id: 'new-listing', title: 'Selling · New listing, photos', group: 'Sell & Switch', kind: 'stack', statusBar: 'Dark',
    figmaFrame: 'Selling · New listing, photos', figmaNodeId: '18:492', component: NewListingScreen },
];

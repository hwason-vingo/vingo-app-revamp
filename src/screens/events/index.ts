import type { ScreenDef } from '../../app/types';
import { FreebieCollectibleScreen } from './FreebieCollectibleScreen';

/** Figma page "Events" (208:15): event experiences (Freebie Friday). Product page = 233:1035. */
export const screens: ScreenDef[] = [
  {
    id: 'freebie-collectible', title: 'Freebie Friday · Collectible', group: 'Events', kind: 'tab',
    mode: 'buying', tab: 'explore', statusBar: 'Dark',
    figmaFrame: 'Freebie · Collectible', figmaNodeId: '229:719', component: FreebieCollectibleScreen,
  },
];

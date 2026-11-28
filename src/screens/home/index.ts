import type { ScreenDef } from '../../app/types';
import { ExploreScreen } from './ExploreScreen';

/** Figma page "Home page" (43:2): the live Explore tab and its four feeds. */
const base = { group: 'Home page', kind: 'tab', mode: 'buying', tab: 'explore', statusBar: 'Light', component: ExploreScreen } as const;

export const screens: ScreenDef[] = [
  { ...base, id: 'explore', title: 'Home · Home', figmaFrame: 'Home · Home', figmaNodeId: '46:607', props: { initialFeed: 'home' } },
  { ...base, id: 'explore-events', title: 'Home · Events', figmaFrame: 'Home · Events', figmaNodeId: '48:265', props: { initialFeed: 'events' }, statusBar: 'Dark' },
  { ...base, id: 'explore-picks', title: 'Home · Picks for you', figmaFrame: 'Home · Picks for you', figmaNodeId: '48:544', props: { initialFeed: 'picks' }, statusBar: 'Dark' },
  { ...base, id: 'explore-new', title: 'Home · New finds', figmaFrame: 'Home · New finds', figmaNodeId: '49:643', props: { initialFeed: 'new' }, statusBar: 'Dark' },
];

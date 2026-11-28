import type { ScreenDef } from '../../app/types';
import { CategoriesScreen } from './CategoriesScreen';
import { ExploreV1Screen } from './ExploreV1Screen';
import { SearchResultsScreen } from './SearchResultsScreen';

/** Screens for Figma page "Buy" (2:9). */
export const screens: ScreenDef[] = [
  { id: 'explore-v1', title: 'Explore (v1 — superseded by Home page)', group: 'Buy', kind: 'tab', mode: 'buying', tab: 'explore',
    figmaFrame: 'Explore · home (full scroll)', figmaNodeId: '15:82', component: ExploreV1Screen, statusBar: 'Dark' },
  { id: 'categories', title: 'Categories · hub', group: 'Buy', kind: 'stack',
    figmaFrame: 'Categories · hub', figmaNodeId: '15:399', component: CategoriesScreen, statusBar: 'Dark' },
  { id: 'search-results', title: 'Search · results', group: 'Buy', kind: 'stack',
    figmaFrame: 'Search · results', figmaNodeId: '15:597', component: SearchResultsScreen, statusBar: 'Dark' },
];

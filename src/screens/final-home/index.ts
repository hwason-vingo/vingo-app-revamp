import type { ScreenDef } from '../../app/types';
import { FinalHomeScreen } from './FinalHomeScreen';

/** Figma page "Dev handoff · Final homepage" (714:15) — mock frames in section "07 · Mock — Homepage". */
const base = { group: 'Dev handoff · Final homepage', kind: 'onboarding', statusBar: 'Dark', component: FinalHomeScreen } as const;

export const screens: ScreenDef[] = [
  { ...base, id: 'home-final', title: 'Final homepage · For You', figmaFrame: 'Homepage · Mock · For You', figmaNodeId: '936:1181' },
  { ...base, id: 'home-final-gaming', title: 'Final homepage · Gaming', figmaFrame: 'Homepage · Mock · Gaming', figmaNodeId: '936:1482', props: { initialCategory: 'Gaming' } },
];

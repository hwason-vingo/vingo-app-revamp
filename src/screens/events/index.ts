import type { ScreenDef } from '../../app/types';
import { FreebieCollectibleScreen } from './FreebieCollectibleScreen';
import { BidResultScreen, type Direction, type Outcome } from './bidResult/BidResultScreen';

const DIRS: [Direction, string][] = [['pop', 'Pop'], ['flip', 'Flip'], ['ribbon', 'Ribbon'], ['holo', 'Holo']];
const OUTS: [Outcome, string][] = [['won', 'won'], ['line', 'line'], ['lost', 'lost']];
/** End of bid (Figma Events page 208:15): 4 motion directions × 3 outcomes. Tap the card to replay the animation. */
const NODES: Record<string, string> = {
  'pop-won': '1631:30730', 'pop-line': '1631:30908', 'pop-lost': '1631:31065',
  'flip-won': '1631:29773', 'flip-line': '1631:29908', 'flip-lost': '1631:30042',
  'ribbon-won': '1631:30179', 'ribbon-line': '1631:30273', 'ribbon-lost': '1631:30366',
  'holo-won': '1631:30462', 'holo-line': '1631:30551', 'holo-lost': '1631:30639',
};
const bidResults: ScreenDef[] = DIRS.flatMap(([d, dn]) => OUTS.map(([o, on]) => ({
  id: `bid-result-${d}-${o}` as ScreenDef['id'], title: `End of bid · ${dn} · ${on}`, group: 'Events', kind: 'stack' as const,
  statusBar: 'Dark' as const, figmaFrame: `End of bid · ${dn} · ${on}`, figmaNodeId: NODES[`${d}-${o}`],
  component: BidResultScreen, props: { direction: d, outcome: o },
})));

/** Figma page "Events" (208:15): event experiences (Freebie Friday). Product page = 233:1035. */
export const screens: ScreenDef[] = [
  {
    id: 'freebie-collectible', title: 'Freebie Friday · Collectible', group: 'Events', kind: 'tab',
    mode: 'buying', tab: 'explore', statusBar: 'Dark',
    figmaFrame: 'Freebie · Collectible', figmaNodeId: '229:719', component: FreebieCollectibleScreen,
  },
  ...bidResults,
];

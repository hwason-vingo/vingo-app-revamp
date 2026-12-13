import type { ScreenDef } from '../../app/types';
import { FreebieCollectibleScreen } from './FreebieCollectibleScreen';
import { BidResultScreen, type Direction, type Outcome } from './bidResult/BidResultScreen';

const DIRS: [Direction, string][] = [['unlock', 'A · Medallion'], ['levelup', 'B · Pedestal'], ['spotlight', 'C · Collector card']];
const OUTS: [Outcome, string][] = [['won', 'You won'], ['line', 'Next in line'], ['lost', 'Better luck next time']];
/** End of bid (Figma Events page 208:15): 3 motion directions × 3 outcomes. Tap the hero to replay the animation. */
const NODES: Record<string, string> = {
  'unlock-won': '1598:29253', 'unlock-line': '1598:29303', 'unlock-lost': '1598:29342',
  'levelup-won': '1598:29375', 'levelup-line': '1598:29429', 'levelup-lost': '1598:29472',
  'spotlight-won': '1598:29509', 'spotlight-line': '1598:29589', 'spotlight-lost': '1598:29638',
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

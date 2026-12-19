import type { ScreenDef } from '../../app/types';
import { FreebieCollectibleScreen } from './FreebieCollectibleScreen';
import { BidResultScreen, type Direction, type Outcome } from './bidResult/BidResultScreen';
import { ShareCardScreen, type ShareStyle } from './shareCard/ShareCardScreen';
import { GlassShareScreen } from './shareCard/GlassShareScreen';
import { SimilarListingsScreen } from './bidResult/SimilarListingsScreen';
import { WonPayOverlay } from './win/WonPayOverlay';
import { BaggedItScreen } from './win/BaggedItScreen';
import { PdpReactionsScreen } from './reactions/PdpReactionsScreen';

const DIRS: [Direction, string][] = [['pop', 'Pop'], ['flip', 'Flip'], ['ribbon', 'Ribbon'], ['holo', 'Holo'], ['pack', 'Pack'], ['spotlight', 'Spotlight'], ['reel', 'Reel'], ['stamp', 'Stamp'],
  ['gilded', 'Gilded'], ['medal', 'Medal'], ['halo', 'Halo'], ['podium', 'Podium'], ['final', 'Final']];
const OUTS: [Outcome, string][] = [['won', 'won'], ['line', 'line'], ['lost', 'lost']];
/** End of bid (Figma Events page 208:15): 8 motion directions × 3 outcomes. Tap the card to replay the animation. */
const NODES: Record<string, string> = {
  'pop-won': '1631:30730', 'pop-line': '1631:30908', 'pop-lost': '1631:31065',
  'flip-won': '1631:29773', 'flip-line': '1631:29908', 'flip-lost': '1631:30042',
  'ribbon-won': '1631:30179', 'ribbon-line': '1631:30273', 'ribbon-lost': '1631:30366',
  'holo-won': '1631:30462', 'holo-line': '1631:30551', 'holo-lost': '1631:30639',
  'pack-won': '1634:29667', 'pack-line': '1634:29840', 'pack-lost': '1634:29998',
  'spotlight-won': '1634:31099', 'spotlight-line': '1634:31188', 'spotlight-lost': '1634:31276',
  'reel-won': '1634:30410', 'reel-line': '1634:30545', 'reel-lost': '1634:30679',
  'stamp-won': '1634:31367', 'stamp-line': '1634:31461', 'stamp-lost': '1634:31554',
  // gold set, on the Dev handoff page beside the final directions
  'gilded-won': '1640:31376', 'gilded-line': '1640:31522', 'gilded-lost': '1640:31649',
  'medal-won': '1640:31756', 'medal-line': '1640:31953', 'medal-lost': '1640:32127',
  'halo-won': '1641:31482', 'halo-line': '1641:31635', 'halo-lost': '1641:31763',
  'podium-won': '1641:31880', 'podium-line': '1641:32030', 'podium-lost': '1641:32155',
  // the one flow for build: Dev handoff, under the kept Halo and Pop references
  'final-won': '1690:1363', 'final-line': '1690:1518', 'final-lost': '1690:1628',
};
const bidResults: ScreenDef[] = DIRS.flatMap(([d, dn]) => OUTS.map(([o, on]) => ({
  id: `bid-result-${d}-${o}` as ScreenDef['id'], title: `End of bid · ${dn} · ${on}`, group: 'Events', kind: 'stack' as const,
  statusBar: 'Dark' as const, figmaFrame: `End of bid · ${dn} · ${on}`, figmaNodeId: NODES[`${d}-${o}`],
  component: BidResultScreen, props: { direction: d, outcome: o },
}))).map((def) => def.id === 'bid-result-final-won'
  // the winner pays first (bid-won-pay), then lands here: "You bagged it!" with the gold-win entrance
  ? { ...def, title: 'End of bid · Final · won · You bagged it', figmaFrame: 'End of bid · Final · won · Bagged it', component: BaggedItScreen, props: undefined }
  : def);

/** Share card after paying (Figma Events page, one line under the end-of-bid rows; a 9:16 story export sits under each). */
const SHARE: [ShareStyle, string, string, string][] = [
  ['ticket', '01 Golden ticket', '1650:29967', 'Dark'], ['polaroid', '02 Polaroid', '1650:30218', 'Dark'], ['poster', '03 Poster', '1650:30317', 'Dark'],
  ['holo', '04 Holo', '1652:30036', 'Light'], ['receipt', '05 Receipt', '1652:30205', 'Dark'], ['magazine', '06 Magazine', '1653:30232', 'Dark'],
  ['boarding', '07 Boarding pass', '1654:30093', 'Dark'], ['certificate', '08 Certificate', '1654:30290', 'Light'], ['orbit', '09 Orbit', '1654:30472', 'Dark'],
  ['stamp', '10 Stamp', '1657:30207', 'Dark'], ['blackcard', '11 Black card', '1657:30639', 'Light'], ['stats', '12 Stats', '1657:30948', 'Dark'],
];
const shareCards: ScreenDef[] = SHARE.map(([v, name, node, bar]) => ({
  id: `share-card-${v}` as ScreenDef['id'], title: `Share card · ${name}`, group: 'Events', kind: 'stack' as const,
  statusBar: bar as 'Dark' | 'Light', figmaFrame: `Share card · ${name}`, figmaNodeId: node, component: ShareCardScreen, props: { variant: v },
}));

/** Refined share card (Figma Dev handoff, right of the final end-of-bid rows): Polaroid and Poster, light and dark. */
const GLASS: [string, 'polaroid' | 'poster', boolean, string][] = [
  ['Polaroid', 'polaroid', false, '1664:30247'], ['Polaroid', 'polaroid', true, '1664:30390'], ['Poster', 'poster', false, '1664:30484'], ['Poster', 'poster', true, '1664:30588'],
];
const glassShare: ScreenDef[] = GLASS.map(([name, kind, dark, node]) => ({
  id: `share-${kind}-${dark ? 'dark' : 'light'}` as ScreenDef['id'], title: `Share card · ${name} · ${dark ? 'dark' : 'light'}`, group: 'Events', kind: 'stack' as const,
  statusBar: dark ? 'Light' as const : 'Dark' as const, figmaFrame: `Share card · ${name} · ${dark ? 'dark' : 'light'}`, figmaNodeId: node, component: GlassShareScreen, props: { kind, dark },
}));

/** Figma page "Events" (208:15): event experiences (Freebie Friday). Product page = 233:1035. */
export const screens: ScreenDef[] = [
  {
    id: 'freebie-collectible', title: 'Freebie Friday · Collectible', group: 'Events', kind: 'tab',
    mode: 'buying', tab: 'explore', statusBar: 'Dark',
    figmaFrame: 'Freebie · Collectible', figmaNodeId: '229:719', component: FreebieCollectibleScreen,
  },
  {
    id: 'bid-won-pay', title: 'End of bid · Final · won · Pay now', group: 'Events', kind: 'overlay', behind: 'freebie-collectible', statusBar: 'Light',
    figmaFrame: 'End of bid · Final · won · Pay now', figmaNodeId: '1777:1923', component: WonPayOverlay,
  },
  {
    // Dev handoff - Final Events: 03 PDP → 05 Reactions → 06 Reaction · float. Tap 🔥, then tap emojis.
    id: 'pdp-reactions', title: 'Freebie Friday · PDP · Reactions', group: 'Events', kind: 'stack', statusBar: 'Dark',
    figmaFrame: 'Bid flow · 06 Reaction · float', figmaNodeId: '1553:31251', component: PdpReactionsScreen,
  },
  ...bidResults,
  {
    id: 'similar-listings', title: 'Similar listings · See all', group: 'Events', kind: 'stack', statusBar: 'Dark',
    figmaFrame: 'Similar listings · See all', figmaNodeId: '1718:1328', component: SimilarListingsScreen,
  },
  ...glassShare,
  ...shareCards,
];

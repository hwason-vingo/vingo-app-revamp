import type React from 'react';
import type { ScreenId } from './ids';
import type { StatusBarStyle, TabId } from '../components';

/**
 * onboarding  full-screen, no tab bar
 * tab         lives inside the Shell (status bar + TabBar are drawn by the Shell, NOT by the screen)
 * stack       full-screen page pushed over the tabs (draws its own chrome via <ScreenFrame>)
 * sheet       bottom sheet over the previous screen (use <BottomSheet>)
 * overlay     scrim + floating menu over the previous screen (use <Scrim>)
 */
export type ScreenKind = 'onboarding' | 'tab' | 'stack' | 'sheet' | 'overlay';

export interface ScreenDef {
  id: ScreenId;
  /** Human title shown in the gallery. */
  title: string;
  /** Gallery group, e.g. "Onboarding", "Buy", "Sell & Switch", "Bidding", "Home page". */
  group: string;
  kind: ScreenKind;
  /** Exact Figma frame name and node id (for the gallery + FIGMA_MAP). */
  figmaFrame: string;
  figmaNodeId: string;
  component: React.ComponentType<any>;
  /** Extra props the gallery passes (e.g. { initialFeed: 'events' }). */
  props?: Record<string, unknown>;
  /** Tab screens: which mode / tab this is. */
  mode?: 'buying' | 'selling';
  tab?: TabId;
  /** Status bar style the Figma frame uses. */
  statusBar?: StatusBarStyle;
  /** Sheets / overlays: id of the screen drawn behind them in Figma. */
  behind?: ScreenId;
  /** Gallery-only variant of another screen (same id may not repeat; set a unique id). */
  note?: string;
}

import type { ScreenDef } from './types';
import type { ScreenId } from './ids';
import { screens as onboarding } from '../screens/onboarding';
import { screens as buy } from '../screens/buy';
import { screens as sell } from '../screens/sell';
import { screens as bidding } from '../screens/bidding';
import { screens as home } from '../screens/home';
import { screens as misc } from '../screens/misc';
import { screens as finalHome } from '../screens/final-home';
import { screens as events } from '../screens/events';

/** Single source of truth: every Figma frame → component. Order = gallery order. */
export const SCREENS: ScreenDef[] = [...finalHome, ...onboarding, ...home, ...events, ...buy, ...bidding, ...sell, ...misc];

const byId = new Map<ScreenId, ScreenDef>(SCREENS.map((s) => [s.id, s]));
export const getScreen = (id: ScreenId) => byId.get(id);

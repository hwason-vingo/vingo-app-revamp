import { createContext, useContext } from 'react';
import type { ScreenId } from '../../app/ids';
import { useNav } from '../../app/nav';

/** Provided by OnboardingFlowC so the four "C" screens can drive the shared tile animation. */
export interface FlowCtx {
  goStep: (id: ScreenId) => void;
  picked: string[];
  toggle: (k: string) => void;
}
export const FlowContext = createContext<FlowCtx | null>(null);
export const useFlow = () => useContext(FlowContext);

/** `go(id)`: inside the flow animates to that step; otherwise falls back to the normal navigator. */
export function useStepNav() {
  const nav = useNav();
  const flow = useFlow();
  return (id: ScreenId) => (flow && FLOW_IDS.includes(id) ? flow.goStep(id) : nav.go(id));
}
export const FLOW_IDS: ScreenId[] = ['welcome-c', 'login-c', 'interests-c', 'area-c'];

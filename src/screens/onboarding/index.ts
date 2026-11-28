import type { ScreenDef } from '../../app/types';
import { AreaScreen } from './AreaScreen';
import { OnboardingFlowC } from './OnboardingFlowC';
import { IntentScreen } from './IntentScreen';
import { InterestsScreen } from './InterestsScreen';
import { LoginScreen } from './LoginScreen';
import { PracticeScreen } from './PracticeScreen';
import { WelcomeScreen } from './WelcomeScreen';
import { WonCreditScreen } from './WonCreditScreen';

/** Figma page "Onboarding" (2:8): the 7-step flow + the alternate "C" design (4 screens). */
const A = { group: 'Onboarding', kind: 'onboarding', statusBar: 'Dark' } as const;
const C = { group: 'Onboarding · variant C', kind: 'onboarding', statusBar: 'Dark' } as const;

export const screens: ScreenDef[] = [
  { ...A, id: 'welcome', title: 'Welcome', figmaFrame: '01 Welcome', figmaNodeId: '13:2', component: WelcomeScreen },
  { ...A, id: 'login', title: 'Log in', figmaFrame: '02 Log in', figmaNodeId: '13:60', component: LoginScreen },
  { ...A, id: 'intent', title: 'What brings you here', figmaFrame: '03 What brings you here', figmaNodeId: '13:107', component: IntentScreen },
  { ...A, id: 'interests', title: 'Pick interests', figmaFrame: '04 Pick interests', figmaNodeId: '13:156', component: InterestsScreen },
  { ...A, id: 'area', title: 'Your area', figmaFrame: '05 Your area', figmaNodeId: '13:231', component: AreaScreen },
  { ...A, id: 'practice', title: 'Practice auction', figmaFrame: '06 Practice auction', figmaNodeId: '13:280', component: PracticeScreen },
  { ...A, id: 'won-credit', title: 'You won', figmaFrame: '07 You won', figmaNodeId: '13:348', component: WonCreditScreen },
  { ...C, id: 'welcome-c', title: 'C · Welcome', figmaFrame: 'C · 01 Welcome', figmaNodeId: '72:1892', component: OnboardingFlowC, props: { initialStep: 0 } },
  { ...C, id: 'login-c', title: 'C · Log in', figmaFrame: 'C · 02 Log in', figmaNodeId: '41:178', component: OnboardingFlowC, props: { initialStep: 1 } },
  { ...C, id: 'interests-c', title: 'C · Pick interests', figmaFrame: 'C · 03 Pick interests', figmaNodeId: '41:180', component: OnboardingFlowC, props: { initialStep: 2 } },
  { ...C, id: 'area-c', title: 'C · Your area', figmaFrame: 'C · 04 Your area', figmaNodeId: '41:182', component: OnboardingFlowC, props: { initialStep: 3 } },
];

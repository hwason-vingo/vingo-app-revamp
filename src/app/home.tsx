// Home — final homepage from Figma "Dev handoff · Final homepage" (page 714:15, mock 936:1181).
// The previous header iteration (R4 · B) stays reachable at /home-r4.
//
// Catch-up nudge iterations (Figma "14 · Catch-up cards"), for review:
//   /home?catchup=section&state=draft|paymentDue|paid   → A · section first in the feed
//   /home?catchup=bar&state=draft|paymentDue|paid       → B · floating bar above the bottom nav
// In production the nudge shows only when the user has a draft, a payment due or a paid order to ship.
import React from 'react';
import { useLocalSearchParams } from 'expo-router';
import { FinalHomeScreen, type CatchUpVariant } from '../screens/final-home/FinalHomeScreen';
import type { CatchUpState } from '../screens/final-home/CatchUp';

const STATES: CatchUpState[] = ['draft', 'paymentDue', 'paid'];

export default function Home() {
  const { catchup, state } = useLocalSearchParams<{ catchup?: string; state?: string }>();
  const variant: CatchUpVariant | undefined = catchup === 'section' || catchup === 'bar' ? catchup : undefined;
  const st: CatchUpState = STATES.includes(state as CatchUpState) ? (state as CatchUpState) : 'paymentDue';
  return <FinalHomeScreen key={`${variant}-${st}`} catchUp={variant ? { variant, state: st } : undefined} />;
}

// "You bagged it!" screen (after payment). Figma: Dev handoff 1327:16078 · "End of bid · Final · won · Bagged it" (1690:1363).
import React, { useState } from 'react';
import { ScreenFrame } from '../../../app/chrome';
import { useNav } from '../../../app/nav';
import { eventAssets } from '../assets';
import { GoldWin } from './GoldWin';
import { DEMO_WIN } from './shared';

export function BaggedItScreen() {
  const nav = useNav();
  const [run, setRun] = useState(0);
  return (
    <ScreenFrame statusBar="Dark" background="bgPrimary">
      <GoldWin key={run} win={{ ...DEMO_WIN, photo: eventAssets.dropPhoto }} price={DEMO_WIN.price}
        onOrder={() => nav.go('won-tracking')} onReplay={() => setRun((r) => r + 1)} />
    </ScreenFrame>
  );
}

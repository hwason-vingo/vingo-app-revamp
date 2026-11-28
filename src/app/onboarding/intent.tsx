// 03 What brings you here — Figma frame 13:107 (Onboarding page).
// (The frame is drawn at 21% opacity in Figma as a transition state; this is its resting state.)
import React, { useState } from 'react';
import { View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Button } from '../../components/ui';
import { HomeIndicator } from '../../components/chrome';
import { ImgKey } from '../../data/images';
import { goBack, Intent, onboarding, OptionCard, StepFooter, StepHeader, StepTitle } from '../../components/onboardingParts';

const OPTIONS: { key: Intent; title: string; sub: string; tint: 'iris' | 'peach' | 'mint'; imgs: [ImgKey, ImgKey] }[] = [
  { key: 'buy', title: "I'm here to buy", sub: 'Bid on or buy re-verified pre-owned tech, delivered tomorrow.', tint: 'iris', imgs: ['3d-phone', '3d-watch'] },
  { key: 'sell', title: "I'm here to sell", sub: 'List in 2 minutes. We pick it up, check it and pay you.', tint: 'peach', imgs: ['3d-camera', '3d-headphones'] },
  { key: 'both', title: 'A bit of both', sub: "Start in buying. Switch to selling from Profile when you're ready.", tint: 'mint', imgs: ['3d-controller', '3d-laptop'] },
];

export default function IntentScreen() {
  const [picked, setPicked] = useState<Intent | null>(onboarding.intent);
  const pick = (k: Intent) => { setPicked(k); onboarding.intent = k; };
  return (
    <Screen
      footer={
        <StepFooter>
          <Button label="Continue" variant="dark" disabled={!picked} onPress={() => router.push('/onboarding/interests')} />
        </StepFooter>
      }
      overlay={<HomeIndicator />}
    >
      <StepHeader step={1} onBack={() => goBack('/onboarding/login')} onSkip={() => router.replace('/home')} />
      <StepTitle title="What brings you to Vingo?" sub="This only decides where you land. Switch any time from Profile." />
      <View accessibilityRole="radiogroup" style={{ paddingHorizontal: 24, paddingTop: 44, gap: 16 }}>
        {OPTIONS.map((o) => (
          <OptionCard key={o.key} title={o.title} sub={o.sub} tint={o.tint} imgs={o.imgs} selected={picked === o.key} onPress={() => pick(o.key)} />
        ))}
      </View>
    </Screen>
  );
}

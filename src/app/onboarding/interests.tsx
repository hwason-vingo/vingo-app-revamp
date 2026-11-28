// 04 Pick interests — Figma frame 13:156 (Onboarding page).
// Also opened from Home ("Picked from your interests … Edit"); then Continue / Skip / back return there.
import React, { useEffect, useState } from 'react';
import { StyleSheet, useWindowDimensions, View } from 'react-native';
import { router, useNavigation, useRoute } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Button, T, TINT } from '../../components/ui';
import { HomeIndicator } from '../../components/chrome';
import { goBack, InterestTile, onboarding, StepHeader, StepTitle, useBottomGap } from '../../components/onboardingParts';
import { C } from '../../theme/tokens';
import { ImgKey } from '../../data/images';

const CATS: { label: string; img: ImgKey; tint: keyof typeof TINT }[] = [
  { label: 'Phones', img: '3d-phone', tint: 'iris' },
  { label: 'Laptops', img: '3d-laptop', tint: 'sky' },
  { label: 'Watches', img: '3d-watch', tint: 'stone' },
  { label: 'Gaming', img: '3d-controller', tint: 'mint' },
  { label: 'Cameras', img: '3d-camera', tint: 'peach' },
  { label: 'Audio', img: '3d-headphones', tint: 'sun' },
  { label: 'Sneakers', img: '3d-sneaker', tint: 'rose' },
  { label: 'Music', img: '3d-guitar', tint: 'sun' },
];
const MIN = 3;

export default function Interests() {
  const nav = useNavigation();
  const route = useRoute();
  // Opened from Home's "Edit" link rather than the onboarding flow? (state is only complete after mount)
  const checkFromApp = () => {
    const st = nav.getState() as { routes: { key: string; name: string }[] } | undefined;
    const i = st ? st.routes.findIndex((r) => r.key === route.key) : -1;
    return i > 0 && !st!.routes[i - 1].name.startsWith('onboarding');
  };
  const [fromApp, setFromApp] = useState(false);
  useEffect(() => { setFromApp(checkFromApp()); }, []);
  const [picked, setPicked] = useState<string[]>(onboarding.interests);
  const { width } = useWindowDimensions();
  const tileW = Math.floor((Math.min(width, 430) - 48 - 24) / 3);
  const toggle = (l: string) => setPicked((p) => (p.includes(l) ? p.filter((x) => x !== l) : [...p, l]));
  const done = () => {
    onboarding.interests = picked;
    if (checkFromApp()) goBack('/home');
    else router.push('/onboarding/area');
  };
  const pb = useBottomGap(8);
  const tiles = [...CATS.map((c) => ({ ...c, key: c.label })), { key: 'More', label: 'More', img: undefined, tint: undefined }];
  return (
    <Screen
      footer={
        <View style={[s.footer, { paddingBottom: pb }]}>
          <T v="bodyMediumStrong" style={{ marginTop: 16 }} accessibilityLiveRegion="polite">
            {picked.length < MIN ? `${picked.length} picked · ${MIN - picked.length} more to go` : `${picked.length} picked`}
          </T>
          <Button label={fromApp ? 'Save' : 'Continue'} variant="dark" disabled={picked.length < MIN} onPress={done} />
        </View>
      }
      overlay={<HomeIndicator />}
    >
      <StepHeader step={2} onBack={() => goBack(fromApp ? '/home' : '/onboarding/intent')} onSkip={() => (fromApp ? goBack('/home') : router.replace('/home'))} />
      <StepTitle title="Pick what you're into" sub="We'll put these first on Explore. Choose 3 or more." />
      <View style={s.grid}>
        {tiles.map((c) => (
          <InterestTile
            key={c.key}
            label={c.label}
            img={c.img}
            tint={c.tint}
            width={tileW}
            selected={!!c.img && picked.includes(c.label)}
            onPress={c.img ? () => toggle(c.label) : () => router.push('/categories')}
          />
        ))}
      </View>
    </Screen>
  );
}

const s = StyleSheet.create({
  grid: { paddingHorizontal: 24, paddingTop: 50, flexDirection: 'row', flexWrap: 'wrap', columnGap: 12, rowGap: 20 },
  footer: { flexDirection: 'row', alignItems: 'flex-start', justifyContent: 'space-between', paddingHorizontal: 24, paddingTop: 14, borderTopWidth: 1, borderTopColor: C.border.subtle, backgroundColor: C.bg.primary },
});

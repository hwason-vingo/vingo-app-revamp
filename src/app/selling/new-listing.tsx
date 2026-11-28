// Selling · New listing, photos — Figma "Sell & switch" › "Selling · New listing, photos" (18:492).
import React, { useState } from 'react';
import { Image, Pressable, StyleSheet, View, ViewStyle } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Icon } from '../../components/Icon';
import { HomeIndicator } from '../../components/chrome';
import { Badge, Button, T } from '../../components/ui';
import { C } from '../../theme/tokens';
import { IMG } from '../../data/images';

// Placeholder "shots" of the same camera: a zoom + focal point per added photo, so each slot looks like a new angle.
type Shot = { zoom: number; fx: number; fy: number };
const SHOTS: Shot[] = [
  { zoom: 1, fx: 0.5, fy: 0.5 },
  { zoom: 1, fx: 0.5, fy: 0.5 },
  { zoom: 1.9, fx: 0.62, fy: 0.52 },
  { zoom: 2.2, fx: 0.25, fy: 0.62 },
  { zoom: 2.4, fx: 0.72, fy: 0.68 },
  { zoom: 1.6, fx: 0.45, fy: 0.42 },
];
const MIN = 4;

const leave = () => (router.canGoBack() ? router.back() : router.replace('/selling/today'));

export default function NewListingPhotos() {
  const [W, setW] = useState(354); // content width (354 on the 402pt frame), measured below
  const small = Math.floor((W - 24) / 3); // 110
  const big = small * 2 + 8; // 228 (right column is 110 + 8 + 110)
  // slots: 0 cover, 1–2 right column, 3–5 bottom row; null = empty
  const [slots, setSlots] = useState<(Shot | null)[]>([SHOTS[0], SHOTS[1], null, null, null, null]);
  const [nudge, setNudge] = useState(false);
  const count = slots.filter(Boolean).length;
  const firstEmpty = slots.findIndex((x) => !x);

  const add = (i: number) => {
    setSlots((s) => s.map((x, j) => (j === i ? SHOTS[i] : x)));
    setNudge(false);
  };
  const remove = (i: number) => i > 0 && setSlots((s) => s.map((x, j) => (j === i ? null : x)));
  const next = () => (count < MIN ? setNudge(true) : router.replace('/selling/listings'));

  const slot = (i: number, size: number) => {
    const shot = slots[i];
    if (shot) {
      return (
        <Pressable key={i} accessibilityLabel={i === 0 ? 'Cover photo' : `Photo ${i + 1}`} onLongPress={() => remove(i)} style={{ width: size, height: size, borderRadius: 16, overflow: 'hidden' }}>
          <Photo shot={shot} size={size} />
          {i === 0 ? <Badge label="Cover" style={{ position: 'absolute', left: 10, top: 10 }} /> : null}
        </Pressable>
      );
    }
    return (
      <Pressable key={i} accessibilityRole="button" accessibilityLabel={`Add photo ${i + 1}`} onPress={() => add(i)} style={({ pressed }) => [s.empty, { width: size, height: size }, pressed && { backgroundColor: C.bg.secondary }]}>
        <Icon name={i === firstEmpty ? 'camera' : 'plus'} size={24} color={C.icon.secondary} />
      </Pressable>
    );
  };

  return (
    <Screen
      footer={
        <View style={s.footer}>
          <T v="bodyMediumStrong" c={nudge ? C.text.error : C.text.primary}>
            {nudge ? `Add ${MIN - count} more to continue` : count < MIN ? `${count} of ${MIN} added` : `${count} photos added`}
          </T>
          <Button label="Next: details" variant="dark" onPress={next} style={{ position: 'absolute', right: 24, top: 14 }} />
          <HomeIndicator />
        </View>
      }
    >
      <View style={{ paddingHorizontal: 24, paddingTop: 12 }}>
        <View style={s.top} onLayout={(e) => setW(Math.round(e.nativeEvent.layout.width))}>
          <Pressable accessibilityLabel="Close" onPress={leave} hitSlop={10}><Icon name="close" size={22} /></Pressable>
          <T v="bodySmallStrong" c={C.text.secondary}>Step 1 of 4</T>
          <Pressable onPress={leave} hitSlop={10}><T v="bodySmallStrong" style={{ textDecorationLine: 'underline' }}>Save & exit</T></Pressable>
        </View>
        <View style={s.track}><View style={[s.track, { width: W / 4, backgroundColor: C.bg.inverse, marginTop: 0 }]} /></View>

        <View style={{ marginTop: 24, gap: 8 }}>
          <T v="titleXL">Add photos</T>
          <T v="bodyMedium" c={C.text.secondary}>Add at least 4. Daylight, plain background, and show any marks honestly. Listings with 6+ photos sell 2× faster.</T>
        </View>

        <View style={{ marginTop: 28, gap: 12 }}>
          <View style={{ flexDirection: 'row', gap: 12 }}>
            {slot(0, big)}
            <View style={{ gap: 8 }}>
              {slot(1, small)}
              {slot(2, small)}
            </View>
          </View>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
            {slot(3, small)}
            {slot(4, small)}
            {slot(5, small)}
          </View>
        </View>

        <View style={s.tip}>
          <Icon name="sparkle" size={18} color={C.icon.brand} />
          <T v="bodySmall" style={{ flex: 1 }}>We spotted a camera. We'll suggest the title, category and a price from recent sales nearby.</T>
        </View>
      </View>
    </Screen>
  );
}

function Photo({ shot, size }: { shot: Shot; size: number }) {
  const d = Math.round(size * shot.zoom);
  const left = Math.min(0, Math.max(size - d, size / 2 - d * shot.fx));
  const top = Math.min(0, Math.max(size - d, size / 2 - d * shot.fy));
  return <Image source={IMG.camera} style={{ position: 'absolute', width: d, height: d, left, top } as ViewStyle as any} resizeMode="cover" />;
}

const s = StyleSheet.create({
  top: { height: 22, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  track: { marginTop: 16, height: 4, borderRadius: 2, backgroundColor: C.bg.tertiary, overflow: 'hidden' },
  empty: { borderRadius: 16, borderWidth: 1.5, borderStyle: 'dashed', borderColor: C.border.default, alignItems: 'center', justifyContent: 'center' },
  tip: { marginTop: 22, flexDirection: 'row', alignItems: 'center', gap: 10, paddingVertical: 12, paddingHorizontal: 16, borderRadius: 16, backgroundColor: C.bg.brandSubtle },
  footer: { height: 112, backgroundColor: C.bg.primary, borderTopWidth: 1, borderTopColor: C.border.subtle, paddingLeft: 24, paddingTop: 30 },
});

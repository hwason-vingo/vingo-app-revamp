// Bidding page — "Won · on its way" (Figma 17:445): won header, delivery timeline, payment, message seller.
import React from 'react';
import { Image, Pressable, View } from 'react-native';
import { router, useLocalSearchParams } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Icon } from '../../components/Icon';
import { HomeIndicator } from '../../components/chrome';
import { Badge, Button, T } from '../../components/ui';
import { C } from '../../theme/tokens';
import { IMG } from '../../data/images';
import { LISTINGS } from '../../data/listings';

type Step = { title: string; sub: string; state: 'done' | 'current' | 'todo' };
const WON: Record<string, { price: string; seller: string; checks: string }> = {
  camera: { price: '₹54,000', seller: 'Priya', checks: 'Sensor, shutter count, lens glass' },
  watch: { price: '₹49,500', seller: 'Arjun', checks: 'Movement, case and papers' },
};

export default function Won() {
  const { id: rawId } = useLocalSearchParams<{ id?: string }>();
  const id = rawId && LISTINGS[rawId] ? rawId : 'camera';
  const item = LISTINGS[id];
  const w = WON[id] ?? { price: item.price, seller: 'Priya', checks: 'Condition, function and accessories' };
  const steps: Step[] = [
    { title: 'You won the auction', sub: 'Today, 4:12 PM', state: 'done' },
    { title: `Picked up from ${w.seller}`, sub: 'Tomorrow, 10 AM – 12 PM', state: 'current' },
    { title: 'Re-verified at Vingo hub', sub: w.checks, state: 'todo' },
    { title: 'Out for delivery', sub: "We'll text you the rider's details", state: 'todo' },
    { title: 'Delivered', sub: '3-day returns start now', state: 'todo' },
  ];
  return (
    <Screen
      overlay={
        <>
          <View style={{ position: 'absolute', left: 24, right: 24, bottom: 50 }}>
            <Button label={`Message ${w.seller}`} variant="secondary" onPress={() => router.push('/messages')} />
          </View>
          <HomeIndicator />
        </>
      }
    >
      <View style={{ paddingTop: 12, paddingHorizontal: 24, gap: 20 }}>
        <Pressable accessibilityLabel="Back" hitSlop={10} onPress={() => (router.canGoBack() ? router.back() : router.replace('/bids'))} style={{ alignSelf: 'flex-start' }}>
          <Icon name="arrow-left" size={22} />
        </Pressable>
        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 16 }}>
          <Image source={IMG[item.img]} style={{ width: 96, height: 96, borderRadius: 16 }} />
          <View style={{ flex: 1, gap: 4 }}>
            <Badge kind="deal" label={`Won at ${w.price}`} />
            <T v="titleSmall">{item.title}</T>
            <T v="bodySmall" c={C.text.secondary}>Arriving tomorrow by 7 PM</T>
          </View>
        </View>
        <View style={{ paddingTop: 8 }}>
          {steps.map((s, i) => <TimelineStep key={s.title} s={s} last={i === steps.length - 1} />)}
        </View>
        <View style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingVertical: 16, paddingHorizontal: 20, borderRadius: 16, borderWidth: 1, borderColor: C.border.default }}>
          <View style={{ gap: 2 }}>
            <T v="bodyMediumStrong">Paid {w.price}</T>
            <T v="caption" c={C.text.secondary}>UPI · held by Vingo until delivery</T>
          </View>
          <Pressable hitSlop={8}>
            <T v="bodySmallStrong" style={{ textDecorationLine: 'underline' }}>Receipt</T>
          </Pressable>
        </View>
      </View>
    </Screen>
  );
}

function TimelineStep({ s, last }: { s: Step; last: boolean }) {
  const active = s.state !== 'todo';
  return (
    <View style={{ flexDirection: 'row', gap: 16, height: last ? 42 : 68 }}>
      <View style={{ width: 24, alignItems: 'center' }}>
        {s.state === 'done' ? (
          <View style={{ width: 24, height: 24, borderRadius: 12, backgroundColor: C.bg.brand, alignItems: 'center', justifyContent: 'center' }}>
            <Icon name="check" size={14} color={C.icon.inverse} />
          </View>
        ) : (
          <View style={{ width: 24, height: 24, borderRadius: 12, backgroundColor: C.bg.primary, borderWidth: 2, borderColor: s.state === 'current' ? C.border.brand : C.border.default, alignItems: 'center', justifyContent: 'center' }}>
            {s.state === 'current' ? <View style={{ width: 10, height: 10, borderRadius: 5, backgroundColor: C.bg.brand }} /> : null}
          </View>
        )}
        {!last ? <View style={{ width: 2, height: 44, backgroundColor: s.state === 'done' ? C.bg.brand : C.bg.tertiary }} /> : null}
      </View>
      <View style={{ paddingTop: 2, gap: 2 }}>
        <T v={active ? 'bodyMediumStrong' : 'bodyMedium'} c={active ? C.text.primary : C.text.secondary}>{s.title}</T>
        <T v="bodySmall" c={C.text.secondary}>{s.sub}</T>
      </View>
    </View>
  );
}

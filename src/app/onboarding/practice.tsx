// 06 Practice auction — Figma frame 13:280 (Onboarding page).
// (Figma draws the frame at 20% opacity as a transition state; this is its resting state.)
// A 30-second try-it auction with proxy bidding: set a max, Vingo bids just enough to lead.
import React, { useEffect, useRef, useState } from 'react';
import { Image, StyleSheet, useWindowDimensions, View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Badge, BidStepper, Button, T } from '../../components/ui';
import { HomeIndicator } from '../../components/chrome';
import { goBack, Ico, StepFooter, StepHeader } from '../../components/onboardingParts';
import { C } from '../../theme/tokens';
import { IMG } from '../../data/images';

const inr = (n: number) => '₹' + n.toLocaleString('en-IN');
const LEAD = 2600; // Bidder 2's current bid
const STEP = 100; // bid increment
const MIN_MAX = 3000;
const ago = (s: number) => (s < 3 ? 'just now' : `${s}s ago`);

type Row = { who: string; you?: boolean; amount: number; at: number };

export default function Practice() {
  const { width } = useWindowDimensions();
  const imgW = Math.min(width, 430) - 48;
  const [now, setNow] = useState(0); // seconds since the screen opened
  const [left, setLeft] = useState(24); // countdown, seconds
  const [max, setMax] = useState(MIN_MAX);
  const [won, setWon] = useState(false);
  const [rows, setRows] = useState<Row[]>([
    { who: 'Bidder 2', amount: LEAD, at: 0 },
    { who: 'You · auto-bid', you: true, amount: 2500, at: -8 },
    { who: 'Bidder 2', amount: 2400, at: -12 },
  ]);
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null);

  useEffect(() => {
    const id = setInterval(() => {
      setNow((n) => n + 1);
      setLeft((l) => (l > 1 ? l - 1 : 30)); // practice round restarts if nobody acts
    }, 1000);
    return () => { clearInterval(id); if (timer.current) clearTimeout(timer.current); };
  }, []);

  const price = rows[0].amount;
  const leading = rows[0].you;
  const placeBid = () => {
    if (won) return;
    const winAt = LEAD + STEP; // proxy bidding: only one step above the leader, never above your max
    setRows((r) => [{ who: 'You · auto-bid', you: true, amount: winAt, at: now }, ...r].slice(0, 3));
    setWon(true);
    timer.current = setTimeout(() => router.replace({ pathname: '/onboarding/won', params: { price: String(winAt), max: String(max) } }), 1400);
  };

  return (
    <Screen
      footer={
        <StepFooter>
          <Button label={won ? `You lead at ${inr(price)}` : `Set max bid ${inr(max)}`} variant="primary" onPress={placeBid} />
        </StepFooter>
      }
      overlay={<HomeIndicator />}
    >
      <StepHeader step={4} height={56} onBack={() => goBack('/onboarding/area')} onSkip={() => router.replace('/home')} />
      <View style={{ paddingHorizontal: 24 }}>
        <Badge label="Practice round · no money moves" kind="deal" />
        <T v="titleXL" style={{ marginTop: 12 }} accessibilityRole="header">Try a 30-second auction</T>
        <View style={[s.photo, { width: imgW }]}>
          <Image source={IMG.headphones} style={{ width: imgW, height: 176 }} resizeMode="cover" />
          <Badge label={won ? 'LIVE · Closing' : `LIVE · 0:${String(left).padStart(2, '0')}`} kind="live" style={{ position: 'absolute', left: 12, top: 12 }} />
        </View>
        <View style={s.info}>
          <View style={{ flexShrink: 1 }}>
            <T v="bodyMediumStrong">Sage over-ear headphones</T>
            <T v="caption" c={C.text.secondary}>Like new · practice item</T>
          </View>
          <View style={{ alignItems: 'flex-end' }}>
            <T v="priceLarge">{inr(price)}</T>
            <T v="captionStrong" c={leading ? C.text.success : C.text.live}>{leading ? 'You lead' : 'Bidder 2 leads'}</T>
          </View>
        </View>
        <View style={s.history} accessibilityLiveRegion="polite">
          {rows.map((r, i) => (
            <View key={i + r.who + r.amount} style={s.row}>
              <T v={r.you ? 'bodySmallStrong' : 'bodySmall'} c={r.you ? C.text.brand : C.text.primary}>{r.who}</T>
              <T v="bodySmall" c={C.text.secondary}>{`${inr(r.amount)} · ${ago(now - r.at)}`}</T>
            </View>
          ))}
        </View>
        <View style={{ marginTop: 28 }}>
          <BidStepper
            value={inr(max)}
            canMinus={!won && max > MIN_MAX}
            onMinus={() => setMax((v) => Math.max(MIN_MAX, v - 500))}
            onPlus={() => !won && setMax((v) => v + 500)}
          />
        </View>
        <View style={s.hint}>
          <Ico name="sparkle" size={20} color={C.icon.brand} />
          <T v="bodySmall" c={C.text.secondary} style={{ flex: 1, maxWidth: 320 }}>Vingo bids for you, only as much as it takes to stay on top, never above your max.</T>
        </View>
      </View>
    </Screen>
  );
}

const s = StyleSheet.create({
  photo: { height: 176, borderRadius: 20, overflow: 'hidden', marginTop: 18 },
  info: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', marginTop: 12 },
  history: { marginTop: 14, borderRadius: 16, backgroundColor: C.bg.secondary, paddingVertical: 14, paddingHorizontal: 16, gap: 10 },
  row: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
  hint: { flexDirection: 'row', alignItems: 'flex-start', gap: 10, marginTop: 16 },
});

// Selling · Today — Figma "Sell & switch" › "Selling · Today" (18:266).
import React, { useState } from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Icon } from '../../components/Icon';
import { Button, Chip, T } from '../../components/ui';
import { Glow, TaskCard, counterFor, counterOffer, inr, useOffers, useSellingMode } from '../../components/sellParts';
import { C } from '../../theme/tokens';

// weekly payout bars (left, height) — the 6th (today) is solid white
const BARS = [18, 30, 22, 44, 36, 52, 40];

export default function SellingToday() {
  useSellingMode();
  const [tab, setTab] = useState(0);
  const offers = useOffers();
  const meera = offers.find((o) => o.id === 'meera')!;
  const waiting = offers.filter((o) => o.status === 'waiting');
  const best = waiting.reduce((a, b) => (b.amount > (a?.amount ?? 0) ? b : a), waiting[0]);
  const needs = 2 + (waiting.length ? 1 : 0);
  // the card counts today's new offers (older ones still live on the Offers tab)
  const shown = waiting.filter((o) => o.fresh).length || waiting.length;

  return (
    <Screen tab="today">
      <View style={{ paddingHorizontal: 24, paddingTop: 12, gap: 20 }}>
        <View style={s.header}>
          <T v="titleXL">{'Good evening,\nArjun'}</T>
          <Pressable accessibilityLabel="New listing" onPress={() => router.push('/selling/new-listing')} style={s.round}>
            <Icon name="plus" size={20} />
          </Pressable>
        </View>

        <View style={s.payout}>
          <Glow size={200} style={{ left: 220, top: -50 }} />
          <T v="caption" c={C.text.tertiary} style={{ position: 'absolute', left: 20, top: 20 }}>On its way to your bank</T>
          <T v="titleXL" c={C.text.inverse} style={{ position: 'absolute', left: 20, top: 38 }}>₹12,400</T>
          <T v="bodySmall" c={C.text.inverse} style={{ position: 'absolute', left: 20, top: 84 }}>Lands Friday · 2 sales this week</T>
          <View style={s.bars}>
            {BARS.map((h, i) => (
              <View key={i} style={{ width: 10, height: h, borderRadius: 3, backgroundColor: i === 5 ? '#ffffff' : 'rgba(255,255,255,0.35)' }} />
            ))}
          </View>
        </View>

        <View style={{ flexDirection: 'row', gap: 8 }}>
          {[`Needs you · ${needs}`, 'Live · 5', 'Sold'].map((l, i) => <Chip key={l} label={l} selected={tab === i} onPress={() => setTab(i)} />)}
        </View>

        {tab === 0 ? (
          <>
            {waiting.length ? (
              <TaskCard img="phone" kicker="OFFERS" title={`${shown} offer${shown > 1 ? 's' : ''} on iPhone 15 Pro`} body={`Best ${inr(best.amount)} from ${best.name} · you asked ₹62,000`}>
                <Button label="Review offers" variant="dark" size="small" onPress={() => router.push('/selling/offers')} />
                {meera.status === 'waiting' ? (
                  <Button label={`Counter ${inr(counterFor(meera.amount))}`} variant="secondary" size="small" onPress={() => counterOffer('meera')} />
                ) : meera.status === 'countered' ? (
                  <Button label={`Countered ${inr(meera.counter!)}`} variant="secondary" size="small" disabled icon={<Icon name="check" size={16} />} />
                ) : null}
              </TaskCard>
            ) : null}
            <TaskCard img="sneakers" kicker="PICKUP" title="Pickup tomorrow, 10 AM – 12 PM" body="White low-tops · keep them boxed, the rider will call" />
            <TaskCard img="guitar" kicker="DRAFT" title="Finish your guitar listing" body="2 of 4 steps done · add price and pickup">
              <Button label="Continue" variant="secondary" size="small" onPress={() => router.push('/selling/new-listing')} />
            </TaskCard>
          </>
        ) : tab === 1 ? (
          <>
            <TaskCard img="phone" kicker="LIVE AUCTION" kickerColor={C.text.live} title="iPhone 15 Pro, 256 GB" body={`${offers.length} offers · 41 watching · ends in 1d 4h`} onPress={() => router.push('/selling/offers')} />
            <TaskCard img="watch" kicker="LIVE AUCTION" kickerColor={C.text.live} title="Steel automatic, green dial" body="Top bid ₹21,500 · 12 bids · ends in 3h 12m" />
            <TaskCard img="camera" kicker="LISTED" title="Mirrorless camera, 24–70mm kit" body="₹54,000 · 28 watching · listed 2 days ago" />
            <TaskCard img="headphones" kicker="LISTED" title="Wireless ANC headphones" body="₹14,500 · 9 watching · listed today" />
            <TaskCard img="console" kicker="LISTED" title="Handheld console, 512 GB" body="₹31,000 · 17 watching · listed 4 days ago" />
          </>
        ) : (
          <>
            <TaskCard img="laptop" kicker="SOLD · PAYING OUT" kickerColor={C.text.success} title="Laptop, 13-inch M2" body="Sold for ₹7,900 · lands Friday" />
            <TaskCard img="sneakers" kicker="SOLD · PICKUP TOMORROW" kickerColor={C.text.success} title="White low-tops, UK 9" body="Sold for ₹4,500 · lands Friday" />
          </>
        )}
      </View>
    </Screen>
  );
}

const s = StyleSheet.create({
  header: { height: 64, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  round: { width: 40, height: 40, borderRadius: 20, borderWidth: 1, borderColor: C.border.default, alignItems: 'center', justifyContent: 'center' },
  payout: { height: 124, borderRadius: 20, backgroundColor: C.bg.inverse, overflow: 'hidden' },
  bars: { position: 'absolute', left: 236, top: 48, height: 52, flexDirection: 'row', alignItems: 'flex-end', gap: 6 },
});

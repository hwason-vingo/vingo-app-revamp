// Selling · Offers — Figma "Sell & switch" › "Selling · Offers" (18:382).
import React, { useState } from 'react';
import { Image, Pressable, StyleSheet, View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Icon } from '../../components/Icon';
import { Button, Chip, T } from '../../components/ui';
import { Offer, acceptOffer, counterFor, counterOffer, declineOffer, inr, offersStore, useOffers, useSellingMode } from '../../components/sellParts';
import { C } from '../../theme/tokens';
import { IMG } from '../../data/images';

const TABS = ['waiting', 'countered', 'accepted'] as const;

export default function SellingOffers() {
  useSellingMode();
  const [tab, setTab] = useState<(typeof TABS)[number]>('waiting');
  const offers = useOffers();
  const list = offers.filter((o) => o.status === tab);
  const n = (k: string) => offers.filter((o) => o.status === k).length;
  const label = (k: (typeof TABS)[number]) => {
    const name = k[0].toUpperCase() + k.slice(1);
    return k === 'waiting' ? `${name} · ${n(k)}` : n(k) ? `${name} · ${n(k)}` : name;
  };

  return (
    <Screen tab="offers">
      <View style={{ paddingHorizontal: 24, paddingTop: 12, gap: 20 }}>
        <View style={{ height: 32, justifyContent: 'center' }}>
          <T v="titleXL">Offers</T>
        </View>

        <View style={{ flexDirection: 'row', gap: 8 }}>
          {TABS.map((k) => <Chip key={k} label={label(k)} selected={tab === k} onPress={() => setTab(k)} />)}
        </View>

        <View style={{ flexDirection: 'row', alignItems: 'center', gap: 14 }}>
          <Image source={IMG.phone} style={{ width: 64, height: 64, borderRadius: 14 }} />
          <View style={{ flex: 1, gap: 2 }}>
            <T v="bodyLargeStrong">iPhone 15 Pro, 256 GB</T>
            <T v="bodySmall" c={C.text.secondary}>You asked ₹62,000 · {offers.filter((o) => o.status !== 'declined').length} offers · 41 watching</T>
          </View>
        </View>

        <View style={{ gap: 20 }}>
          {list.length ? list.map((o) => <OfferRow key={o.id} o={o} />) : <Empty tab={tab} />}
        </View>

        {tab === 'waiting' ? (
          <View style={s.note}>
            <Icon name="sparkle" size={18} color={C.icon.brand} />
            <T v="bodySmall" c={C.text.secondary} style={{ flex: 1 }}>You can counter once. The buyer then accepts or declines, so nobody haggles forever.</T>
          </View>
        ) : null}
      </View>
    </Screen>
  );
}

function OfferRow({ o }: { o: Offer }) {
  const head = o.status === 'accepted' ? `You accepted ${o.name}’s ${inr(o.amount)}`
    : o.status === 'countered' ? `You countered ${o.name} at ${inr(o.counter!)}`
    : `${o.name} offered ${inr(o.amount)}`;
  const meta = o.status === 'accepted' ? 'Buyer is paying · pickup gets scheduled next'
    : o.status === 'countered' ? `Offered ${inr(o.amount)} · ${o.name} has 24h to reply`
    : `${o.ago} · ${o.expires}`;
  return (
    <View style={s.row}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 12 }}>
        <Image source={IMG[o.avatar]} style={{ width: 40, height: 40, borderRadius: 20 }} />
        <View style={{ flex: 1 }}>
          <T v="bodyMediumStrong">{head}</T>
          <T v="caption" c={o.status === 'accepted' ? C.text.success : C.text.secondary}>{meta}</T>
        </View>
      </View>
      {o.note && o.status === 'waiting' ? <T v="bodySmall" c={C.text.secondary}>{o.note}</T> : null}
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
        {o.status === 'waiting' ? (
          <>
            <Button label="Accept" variant="dark" size="small" onPress={() => acceptOffer(o.id)} />
            <Button label="Counter" variant="secondary" size="small" onPress={() => counterOffer(o.id)} />
            <Pressable accessibilityRole="button" onPress={() => declineOffer(o.id)} hitSlop={8} style={{ paddingLeft: 8 }}>
              <T v="bodySmallStrong" c={C.text.secondary} style={{ textDecorationLine: 'underline' }}>Decline</T>
            </Pressable>
          </>
        ) : o.status === 'countered' ? (
          <>
            <Button label="Accept their offer" variant="dark" size="small" onPress={() => acceptOffer(o.id)} />
            <Pressable accessibilityRole="button" onPress={() => offersStore.set(o.id, { status: 'waiting', counter: undefined })} hitSlop={8} style={{ paddingLeft: 8 }}>
              <T v="bodySmallStrong" c={C.text.secondary} style={{ textDecorationLine: 'underline' }}>Withdraw counter</T>
            </Pressable>
          </>
        ) : (
          <>
            <Button label={`Message ${o.name}`} variant="dark" size="small" onPress={() => router.push('/selling/messages')} />
            <Button label="Undo" variant="secondary" size="small" onPress={() => offersStore.set(o.id, { status: 'waiting' })} />
          </>
        )}
      </View>
    </View>
  );
}

function Empty({ tab }: { tab: string }) {
  const copy = tab === 'waiting' ? 'No offers waiting. New ones land here and on Today.'
    : tab === 'countered' ? `Counter an offer and it waits here. We suggest ${inr(counterFor(58000))} for Meera.`
    : 'Accepted offers show up here with pickup details.';
  return (
    <View style={[s.row, { alignItems: 'center', paddingVertical: 32 }]}>
      <Icon name="tag" size={24} color={C.icon.tertiary} />
      <T v="bodySmall" c={C.text.secondary} style={{ textAlign: 'center', maxWidth: 260 }}>{copy}</T>
    </View>
  );
}

const s = StyleSheet.create({
  row: { borderTopWidth: 1, borderTopColor: C.border.subtle, paddingVertical: 16, gap: 12 },
  note: { flexDirection: 'row', alignItems: 'center', gap: 10, paddingVertical: 12, paddingHorizontal: 16, borderRadius: 16, backgroundColor: C.bg.secondary },
});

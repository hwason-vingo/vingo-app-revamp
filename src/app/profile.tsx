// Profile — Figma "Sell & switch" › "Profile · buying, with switch" (18:2).
// The same route serves selling mode: the tab bar follows the mode context and the pill flips.
import React from 'react';
import { Image, Pressable, StyleSheet, View } from 'react-native';
import { router } from 'expo-router';
import { Screen } from '../components/Screen';
import { Icon } from '../components/Icon';
import { ModeSwitch, T } from '../components/ui';
import { ListRow, SellerCard, Stat } from '../components/sellParts';
import { useMode } from '../components/chrome';
import { C, elevation } from '../theme/tokens';
import { IMG, ImgKey } from '../data/images';

const COPY = {
  buying: {
    sub: 'Buyer · Bengaluru',
    stats: [{ value: '12', label: 'Purchases' }, { value: '4.9★', label: 'Buyer rating' }, { value: '1', label: 'Year on Vingo' }] as [Stat, Stat, Stat],
    tiles: [{ label: 'Past purchases', img: '3d-laptop', href: '/bids' }, { label: 'Saved searches', img: '3d-phone', href: '/search' }],
    promo: { title: 'Sell on Vingo', body: 'Your old camera could fetch ₹54,000. We pick it up and pay you after delivery.', href: '/selling/new-listing' },
    pill: 'Switch to selling',
  },
  selling: {
    sub: 'Seller · Bengaluru',
    stats: [{ value: '8', label: 'Sales' }, { value: '4.9★', label: 'Seller rating' }, { value: '1', label: 'Year selling' }] as [Stat, Stat, Stat],
    tiles: [{ label: 'Your listings', img: '3d-laptop', href: '/selling/listings' }, { label: 'Offers', img: '3d-phone', href: '/selling/offers' }],
    promo: { title: 'List another item', body: 'Cameras are selling fast near you. Add photos and we’ll suggest a price.', href: '/selling/new-listing' },
    pill: 'Switch to buying',
  },
} as const;

const ROWS = [
  { icon: 'profile', label: 'Account settings' },
  { icon: 'wallet', label: 'Payments & payouts' },
  { icon: 'bell', label: 'Notifications' },
  { icon: 'globe', label: 'Help centre' },
];

export default function Profile() {
  const { mode, setMode } = useMode();
  const c = COPY[mode];
  const toggle = () => {
    if (mode === 'buying') { setMode('selling'); router.replace('/selling/today'); }
    else { setMode('buying'); router.replace('/home'); }
  };
  return (
    <Screen
      tab="profile"
      contentStyle={{ paddingBottom: 83 + 20 + 48 + 24 }}
      overlay={
        <View pointerEvents="box-none" style={s.pillWrap}>
          <ModeSwitch label={c.pill} onPress={toggle} style={{ alignSelf: 'center' }} />
        </View>
      }
    >
      <View style={{ paddingHorizontal: 24, paddingTop: 12, gap: 20 }}>
        <View style={s.header}>
          <T v="titleXL">Profile</T>
          <Pressable accessibilityLabel="Notifications" style={s.round}><Icon name="bell" size={20} /></Pressable>
        </View>

        <SellerCard img="arjun" name="Hemang Wason" sub={c.sub} stats={c.stats} />

        <View style={{ flexDirection: 'row', gap: 12 }}>
          {c.tiles.map((t) => (
            <Pressable key={t.label} onPress={() => router.push(t.href as any)} style={[s.tile, elevation.card]}>
              <Image source={IMG[t.img as ImgKey]} style={s.tileImg} resizeMode="cover" />
              <T v="bodyMediumStrong" style={s.tileLabel}>{t.label}</T>
            </Pressable>
          ))}
        </View>

        <Pressable onPress={() => router.push(c.promo.href as any)} style={s.promo}>
          <T v="bodyLargeStrong" style={{ position: 'absolute', left: 20, top: 20, width: 220 }}>{c.promo.title}</T>
          <T v="bodySmall" c={C.text.secondary} style={{ position: 'absolute', left: 20, top: 46, width: 220 }}>{c.promo.body}</T>
          <Image source={IMG['3d-camera']} style={s.promoImg} resizeMode="cover" />
        </Pressable>

        <View>
          {ROWS.map((r) => <ListRow key={r.label} icon={r.icon} label={r.label} />)}
        </View>
      </View>
    </Screen>
  );
}

const s = StyleSheet.create({
  header: { height: 40, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  round: { width: 40, height: 40, borderRadius: 20, borderWidth: 1, borderColor: C.border.default, alignItems: 'center', justifyContent: 'center' },
  tile: { flex: 1, height: 140, borderRadius: 20, backgroundColor: C.bg.primary, alignItems: 'center' },
  tileImg: { marginTop: 4, width: 84, height: 95, mixBlendMode: 'multiply' } as any,
  tileLabel: { position: 'absolute', top: 106, left: 0, right: 0, textAlign: 'center' },
  promo: { height: 112, borderRadius: 20, backgroundColor: C.surface.peach, overflow: 'hidden' },
  promoImg: { position: 'absolute', right: 8, top: 4, width: 100, height: 113, mixBlendMode: 'multiply' } as any,
  pillWrap: { position: 'absolute', left: 0, right: 0, bottom: 83 + 20, alignItems: 'center' },
});

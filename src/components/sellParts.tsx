// Sell & switch building blocks — Figma "List Row" (11:105), "Seller Card" (11:40), the selling
// task card, and a tiny shared offers store used by Selling · Today and Selling · Offers.
import React, { useEffect, useSyncExternalStore } from 'react';
import { Image, Platform, Pressable, StyleProp, View, ViewStyle } from 'react-native';
import Svg, { Defs, RadialGradient, Rect, Stop } from 'react-native-svg';
import { C, elevation } from '../theme/tokens';
import { IMG, ImgKey } from '../data/images';
import { Icon } from './Icon';
import { T } from './ui';
import { useMode } from './chrome';

/** Selling routes put the app in selling mode (so deep links get the selling tab bar). */
export function useSellingMode() {
  const { mode, setMode } = useMode();
  useEffect(() => { if (mode !== 'selling') setMode('selling'); }, [mode]);
}

// ---------- List Row (354×64, bottom hairline) ----------
export function ListRow({ icon, label, onPress, last }: { icon: string; label: string; onPress?: () => void; last?: boolean }) {
  return (
    <Pressable
      accessibilityRole="button"
      onPress={onPress}
      style={({ pressed }) => [{ height: 64, flexDirection: 'row', alignItems: 'center', gap: 16, borderBottomWidth: last ? 0 : 1, borderBottomColor: C.border.subtle }, pressed && { opacity: 0.6 }]}
    >
      <Icon name={icon} size={24} color={C.icon.primary} />
      <T v="bodyLarge" style={{ flex: 1 }}>{label}</T>
      <Icon name="chevron-right" size={20} color={C.icon.primary} />
    </Pressable>
  );
}

// ---------- Seller Card (354×224, Elevation/3 Floating) ----------
export type Stat = { value: string; label: string };
export function SellerCard({ img, name, sub, stats, verified = true, style }: { img: ImgKey; name: string; sub: string; stats: [Stat, Stat, Stat]; verified?: boolean; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ height: 224, borderRadius: 28, backgroundColor: C.bg.primary, padding: 24, flexDirection: 'row', alignItems: 'center', gap: 24 }, elevation.floating, style]}>
      <View style={{ flex: 1, alignItems: 'center', gap: 6 }}>
        <View style={{ width: 88, height: 88 }}>
          <Image source={IMG[img]} style={{ width: 88, height: 88, borderRadius: 44 }} />
          {verified ? (
            <View style={{ position: 'absolute', left: 62, top: 60, width: 28, height: 28, borderRadius: 14, backgroundColor: C.bg.brand, alignItems: 'center', justifyContent: 'center' }}>
              <Icon name="verified" size={18} color={C.icon.inverse} />
            </View>
          ) : null}
        </View>
        <T v="titleMedium">{name}</T>
        <T v="captionStrong" c={C.text.secondary}>{sub}</T>
      </View>
      <View style={{ width: 104, gap: 12 }}>
        {stats.map((st, i) => (
          <React.Fragment key={st.label}>
            {i ? <View style={{ height: 1, backgroundColor: C.border.default }} /> : null}
            <View style={{ height: 42, gap: 2, justifyContent: 'center' }}>
              <T v="titleSmall">{st.value}</T>
              <T v="caption" c={C.text.secondary}>{st.label}</T>
            </View>
          </React.Fragment>
        ))}
      </View>
    </View>
  );
}

// ---------- Selling task card (bordered, r20, 16 padding) ----------
export function TaskCard({ img, kicker, kickerColor = C.text.brand, title, body, children, onPress }: { img: ImgKey; kicker: string; kickerColor?: string; title: string; body: string; children?: React.ReactNode; onPress?: () => void }) {
  const Box: any = onPress ? Pressable : View;
  return (
    <Box onPress={onPress} style={{ borderWidth: 1, borderColor: C.border.default, borderRadius: 20, padding: 16, gap: 14 }}>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 14 }}>
        <Image source={IMG[img]} style={{ width: 56, height: 56, borderRadius: 12 }} />
        <View style={{ flex: 1, gap: 2 }}>
          <T v="captionStrong" c={kickerColor}>{kicker}</T>
          <T v="bodyMediumStrong">{title}</T>
          <T v="bodySmall" c={C.text.secondary}>{body}</T>
        </View>
      </View>
      {children ? <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>{children}</View> : null}
    </Box>
  );
}

// ---------- Soft blurred glow (Figma ellipse + Layer blur 60) ----------
export function Glow({ size = 200, color = '#5a2ef5', opacity = 0.6, style }: { size?: number; color?: string; opacity?: number; style?: StyleProp<ViewStyle> }) {
  if (Platform.OS === 'web') {
    return <View pointerEvents="none" style={[{ position: 'absolute', width: size, height: size, borderRadius: size / 2, backgroundColor: color, opacity, filter: 'blur(30px)' } as ViewStyle, style]} />;
  }
  const pad = 60;
  return (
    <View pointerEvents="none" style={[{ position: 'absolute', width: size, height: size }, style]}>
      <Svg width={size + pad * 2} height={size + pad * 2} style={{ position: 'absolute', left: -pad, top: -pad }}>
        <Defs>
          <RadialGradient id="g" cx="50%" cy="50%" r="50%">
            <Stop offset="0" stopColor={color} stopOpacity={opacity} />
            <Stop offset="0.45" stopColor={color} stopOpacity={opacity * 0.85} />
            <Stop offset="1" stopColor={color} stopOpacity={0} />
          </RadialGradient>
        </Defs>
        <Rect x={0} y={0} width={size + pad * 2} height={size + pad * 2} fill="url(#g)" />
      </Svg>
    </View>
  );
}

// ---------- Offers store (shared by Today & Offers) ----------
export type OfferStatus = 'waiting' | 'countered' | 'accepted' | 'declined';
export type Offer = { id: string; name: string; avatar: ImgKey; amount: number; ago: string; expires: string; note?: string; status: OfferStatus; counter?: number; fresh?: boolean };
export const ASK = 62000;
export const inr = (n: number) => '₹' + n.toLocaleString('en-IN');
/** One counter, half-way to the ask, rounded down to ₹500 (₹58,000 → ₹60,000). */
export const counterFor = (amount: number) => Math.floor((amount + (ASK - amount) / 2) / 500) * 500;

let offers: Offer[] = [
  { id: 'meera', name: 'Meera', avatar: 'meera', amount: 58000, ago: '2h ago', expires: 'expires in 22h', note: '“Can pick a slot any day this week.”', status: 'waiting', fresh: true },
  { id: 'kabir', name: 'Kabir', avatar: 'kabir', amount: 56500, ago: '5h ago', expires: 'expires in 19h', status: 'waiting', fresh: true },
  { id: 'priya', name: 'Priya', avatar: 'priya', amount: 55000, ago: 'yesterday', expires: 'expires in 6h', status: 'waiting' },
];
const subs = new Set<() => void>();
const emit = () => subs.forEach((f) => f());
export const offersStore = {
  subscribe: (f: () => void) => { subs.add(f); return () => { subs.delete(f); }; },
  get: () => offers,
  set: (id: string, patch: Partial<Offer>) => { offers = offers.map((o) => (o.id === id ? { ...o, ...patch } : o)); emit(); },
};
export function useOffers() {
  return useSyncExternalStore(offersStore.subscribe, offersStore.get, offersStore.get);
}
export const acceptOffer = (id: string) => offersStore.set(id, { status: 'accepted' });
export const declineOffer = (id: string) => offersStore.set(id, { status: 'declined' });
export const counterOffer = (id: string) => {
  const o = offers.find((x) => x.id === id);
  if (o) offersStore.set(id, { status: 'countered', counter: counterFor(o.amount) });
};

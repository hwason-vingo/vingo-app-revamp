import React, { createContext, useContext, useState } from 'react';
import { Platform, Pressable, StyleSheet, Text, View, ViewStyle } from 'react-native';
import Svg, { Path, Rect } from 'react-native-svg';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { router, usePathname } from 'expo-router';
import { C, type } from '../theme/tokens';
import { Icon } from './Icon';

export const IS_WEB = Platform.OS === 'web';
/** Figma frames are iPhone 16 Pro (402×874): 62pt status bar, 34pt home indicator. */
export const STATUS_H = 62;

export function useTopInset() {
  const insets = useSafeAreaInsets();
  return IS_WEB ? STATUS_H : Math.max(insets.top, 20);
}
export function useBottomInset() {
  const insets = useSafeAreaInsets();
  return IS_WEB ? 0 : insets.bottom;
}

/**
 * Status bar matching the Figma "Status Bar" component. Only drawn on web
 * (phone emulation) — on a real device the OS draws its own.
 */
export function PhoneStatusBar({ style = 'dark', absolute = true }: { style?: 'dark' | 'light'; absolute?: boolean }) {
  if (!IS_WEB) return null;
  const c = style === 'light' ? '#ffffff' : C.text.primary;
  return (
    <View pointerEvents="none" style={[sb.wrap, absolute && sb.abs]}>
      <Text style={[sb.time, { color: c }]}>9:41</Text>
      <Svg width={78} height={14} viewBox="0 0 78 14">
        <Rect x={0} y={9} width={3} height={4} rx={1} fill={c} />
        <Rect x={4.5} y={7} width={3} height={6} rx={1} fill={c} />
        <Rect x={9} y={4.5} width={3} height={8.5} rx={1} fill={c} />
        <Rect x={13.5} y={2} width={3} height={11} rx={1} fill={c} />
        <Path d="M30 4.2a9.6 9.6 0 0 1 13 0l-1.4 1.5a7.6 7.6 0 0 0-10.2 0zM32.6 7a5.8 5.8 0 0 1 7.8 0L39 8.5a3.8 3.8 0 0 0-5 0zM36.5 12.5l-2-2.1a2.9 2.9 0 0 1 4 0z" fill={c} />
        <Rect x={50.5} y={1.5} width={23} height={11} rx={3.5} stroke={c} strokeOpacity={0.4} fill="none" />
        <Rect x={52.5} y={3.5} width={19} height={7} rx={2} fill={c} />
        <Rect x={75} y={5} width={1.6} height={4} rx={0.8} fill={c} fillOpacity={0.45} />
      </Svg>
    </View>
  );
}
const sb = StyleSheet.create({
  wrap: { height: STATUS_H, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingLeft: 50, paddingRight: 32, paddingBottom: 2, zIndex: 50 },
  abs: { position: 'absolute', top: 0, left: 0, right: 0 },
  time: { fontFamily: 'PlusJakartaSans_600SemiBold', fontSize: 17, lineHeight: 22 },
});

export function HomeIndicator({ color = C.bg.inverse, style }: { color?: string; style?: ViewStyle }) {
  if (!IS_WEB) return null;
  return <View pointerEvents="none" style={[{ position: 'absolute', bottom: 8, alignSelf: 'center', width: 144, height: 5, borderRadius: 3, backgroundColor: color }, style]} />;
}

// ---------------- Buying / Selling mode ----------------
type Mode = 'buying' | 'selling';
const ModeCtx = createContext<{ mode: Mode; setMode: (m: Mode) => void; switcherOpen: boolean; setSwitcherOpen: (b: boolean) => void }>({ mode: 'buying', setMode: () => {}, switcherOpen: false, setSwitcherOpen: () => {} });
export function ModeProvider({ children }: { children: React.ReactNode }) {
  const [mode, setMode] = useState<Mode>('buying');
  const [switcherOpen, setSwitcherOpen] = useState(false);
  return <ModeCtx.Provider value={{ mode, setMode, switcherOpen, setSwitcherOpen }}>{children}</ModeCtx.Provider>;
}
export const useMode = () => useContext(ModeCtx);

// ---------------- Tab bar (Figma "Tab Bar" Mode=Buying / Selling) ----------------
const BUY_TABS = [
  { key: 'explore', label: 'Explore', icon: 'search', href: '/home' },
  { key: 'watchlist', label: 'Watchlist', icon: 'heart', href: '/watchlist' },
  { key: 'bids', label: 'Bids', icon: 'gavel', href: '/bids', dot: true },
  { key: 'messages', label: 'Messages', icon: 'message', href: '/messages' },
  { key: 'profile', label: 'Profile', icon: 'profile', href: '/profile' },
] as const;
const SELL_TABS = [
  { key: 'today', label: 'Today', icon: 'today', href: '/selling/today' },
  { key: 'listings', label: 'Listings', icon: 'listings', href: '/selling/listings' },
  { key: 'offers', label: 'Offers', icon: 'tag', href: '/selling/offers', dot: true },
  { key: 'messages', label: 'Messages', icon: 'message', href: '/selling/messages' },
  { key: 'profile', label: 'Profile', icon: 'profile', href: '/profile' },
] as const;

export function TabBar({ active, mode: modeProp }: { active: string; mode?: Mode }) {
  const { mode: ctxMode, setSwitcherOpen } = useMode();
  const mode = modeProp ?? ctxMode;
  const tabs = mode === 'selling' ? SELL_TABS : BUY_TABS;
  const bottom = useBottomInset();
  const path = usePathname();
  return (
    <View style={[tb.bar, { height: 83 + (IS_WEB ? 0 : Math.max(0, bottom - 25)) }]}>
      <View style={tb.row}>
        {tabs.map((t) => {
          const on = t.key === active;
          const isProfileSelling = mode === 'selling' && t.key === 'profile';
          return (
            <Pressable
              key={t.key}
              accessibilityRole="tab"
              accessibilityLabel={t.label}
              accessibilityState={{ selected: on }}
              style={tb.item}
              onPress={() => { if (path !== t.href) router.replace(t.href as any); }}
              onLongPress={t.key === 'profile' ? () => setSwitcherOpen(true) : undefined}
              delayLongPress={350}
            >
              <View>
                {isProfileSelling ? <View style={tb.ring} /> : null}
                <Icon name={t.icon} size={24} color={on ? C.icon.brand : C.text.secondary} />
                {'dot' in t && t.dot ? <View style={tb.dot} /> : null}
              </View>
              <Text style={[on ? type.labelTabActive : type.labelTab, { color: on ? C.text.brand : C.text.secondary }]}>{t.label}</Text>
            </Pressable>
          );
        })}
      </View>
      <HomeIndicator />
    </View>
  );
}
const tb = StyleSheet.create({
  bar: { position: 'absolute', left: 0, right: 0, bottom: 0, backgroundColor: C.bg.primary, borderTopWidth: 1, borderTopColor: C.border.subtle, paddingTop: 6 },
  row: { height: 52, flexDirection: 'row', justifyContent: 'space-between', paddingHorizontal: 12 },
  item: { width: 72, height: 52, alignItems: 'center', justifyContent: 'center', gap: 4 },
  dot: { position: 'absolute', top: -2, right: -13, width: 8, height: 8, borderRadius: 4, backgroundColor: C.bg.live },
  ring: { position: 'absolute', top: -4, left: -4, width: 32, height: 32, borderRadius: 16, borderWidth: 2, borderColor: C.border.brand },
});

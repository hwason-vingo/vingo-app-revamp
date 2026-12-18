// Catch-up nudges — Figma "14 · Catch-up cards" (Dev handoff · Final homepage).
// Two iterations of the same nudge, shown only when the user has something to finish:
//   A · CatchUpSection — a small section first in the feed (Home/Section · Catch-up + Home/Catch-up card)
//   B · CatchUpBar     — a floating bar docked 8px above the bottom nav (Home/Catch-up bar)
import React from 'react';
import { Animated, Easing, Image, Platform, Pressable, StyleSheet, Text, View, type ImageSourcePropType } from 'react-native';
import { SvgXml } from 'react-native-svg';
import { homeImages } from './assets';
import { SectionHeader } from './primitives';
import { F, H, t } from './tokens';

const NATIVE = Platform.OS !== 'web';

export type CatchUpState = 'draft' | 'paymentDue' | 'paid';

const C = {
  ink: '#1A1A1A', sec: '#5E5E5E', white: '#FFFFFF', subtle: '#E8E8E8', bg2: '#F2F2F2', green: '#0ACE82',
  navBlue: '#9FD3FE', // nav blue palette chip (Home/Nav item · Blue)
  chip: {
    draft: { bg: '#FFF4BF', fg: '#997400' },
    paymentDue: { bg: '#FFE0DB', fg: '#C2321F' },
    paid: { bg: '#B5F0D9', fg: '#00681C' },
  },
};

type Copy = {
  chip: string; item: string; message: string; cta: string; image: ImageSourcePropType;
  progress?: number; amount?: string; amountNote?: string; barTitle: string; barSubtitle: string;
};
// Messages for Payment due / Paid are the product copy from the catch-up spec.
export const CATCH_UP: Record<CatchUpState, Copy> = {
  draft: {
    chip: 'Draft', item: 'Apple Watch Series 9', message: 'Add 2 more photos to finish your listing.', cta: 'Finish listing',
    image: homeImages.photo.appleWatch, progress: 0.65,
    barTitle: 'Finish your listing', barSubtitle: 'Apple Watch Series 9 · 65% done',
  },
  paymentDue: {
    chip: 'Payment due', item: 'Avant 906i speakers', message: 'Pay the full amount to confirm your order and get Quality Check.', cta: 'Pay now',
    image: homeImages.photo.speakers, amount: '₹22,000', amountNote: ' due',
    barTitle: 'Payment due · ₹22,000', barSubtitle: 'Pay to confirm and get Quality Check',
  },
  paid: {
    chip: 'Paid', item: 'PS5 Slim', message: 'Your buyer has paid. Get the item ready for Quality Check.', cta: 'Get it ready',
    image: homeImages.photo.ps5, amount: '₹14,500', amountNote: ' received',
    barTitle: 'Your buyer has paid', barSubtitle: 'Get PS5 Slim ready for Quality Check',
  },
};

const arrow = (color: string, size: number) =>
  `<svg width="${size}" height="${size}" viewBox="0 0 18 18" fill="none"><path d="M3 9H14.625M10.125 4.5L14.625 9L10.125 13.5" stroke="${color}" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/></svg>`;

function usePress() {
  const s = React.useRef(new Animated.Value(1)).current;
  const to = (v: number) => Animated.spring(s, { toValue: v, useNativeDriver: NATIVE, speed: 40, bounciness: v === 1 ? 8 : 0 }).start();
  return { scale: s, onPressIn: () => to(0.97), onPressOut: () => to(1) };
}

/** A · Home/Catch-up card. */
export function CatchUpCard({ state }: { state: CatchUpState }) {
  const c = CATCH_UP[state];
  const p = usePress();
  return (
    <Animated.View style={[s.card, { transform: [{ scale: p.scale }] }]}>
      <View style={s.top}>
        <Image source={c.image} style={s.thumb} resizeMode="cover" />
        <View style={{ flex: 1, gap: 6 }}>
          <View style={[s.chip, { backgroundColor: C.chip[state].bg }]}>
            <Text style={[s.chipText, { color: C.chip[state].fg }]}>{c.chip}</Text>
          </View>
          <Text style={s.item} numberOfLines={1}>{c.item}</Text>
          <Text style={s.message}>{c.message}</Text>
        </View>
      </View>
      <View style={s.divider} />
      <View style={s.footer}>
        {c.progress != null ? (
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 10 }}>
            <View style={s.track}><View style={[s.fill, { width: 110 * c.progress }]} /></View>
            <Text style={s.meta}>{Math.round(c.progress * 100)}% done</Text>
          </View>
        ) : (
          <Text style={s.meta}><Text style={s.amount}>{c.amount}</Text>{c.amountNote}</Text>
        )}
        <Pressable accessibilityRole="button" onPressIn={p.onPressIn} onPressOut={p.onPressOut} style={s.cta}>
          <Text style={s.ctaText}>{c.cta}</Text>
          <SvgXml xml={arrow('#FFFFFF', 14)} width={14} height={14} />
        </Pressable>
      </View>
    </Animated.View>
  );
}

/** A · Home/Section · Catch-up — header + card, first in the feed. */
export function CatchUpSection({ state }: { state: CatchUpState }) {
  return (
    <View style={{ gap: 12 }}>
      <SectionHeader title="Pick up where you left off" />
      <View style={{ paddingHorizontal: 16 }}><CatchUpCard state={state} /></View>
    </View>
  );
}

/** B · Home/Catch-up bar — floats 8px above the bottom nav and rises in on mount. */
export function CatchUpBar({ state, bottom }: { state: CatchUpState; bottom: number }) {
  const c = CATCH_UP[state];
  const p = usePress();
  const enter = React.useRef(new Animated.Value(0)).current;
  const nudge = React.useRef(new Animated.Value(0)).current;
  React.useEffect(() => {
    Animated.timing(enter, { toValue: 1, duration: 520, delay: 450, easing: Easing.bezier(0.22, 1, 0.36, 1), useNativeDriver: NATIVE }).start(() => {
      // one gentle nudge of the arrow so the eye lands on it
      Animated.sequence([
        Animated.timing(nudge, { toValue: 1, duration: 260, easing: Easing.out(Easing.quad), useNativeDriver: NATIVE }),
        Animated.timing(nudge, { toValue: 0, duration: 420, easing: Easing.bezier(0.34, 1.56, 0.64, 1), useNativeDriver: NATIVE }),
      ]).start();
    });
  }, [state]);
  return (
    <Animated.View
      style={[s.barWrap, { bottom, opacity: enter, transform: [{ translateY: enter.interpolate({ inputRange: [0, 1], outputRange: [24, 0] }) }, { scale: p.scale }] }]}
    >
      <Pressable accessibilityRole="button" accessibilityLabel={c.barTitle} onPressIn={p.onPressIn} onPressOut={p.onPressOut} style={s.bar}>
        <View style={s.barThumbRing}><Image source={c.image} style={s.barThumb} resizeMode="cover" /></View>
        <View style={{ flex: 1, gap: 1 }}>
          <Text style={s.barTitle} numberOfLines={1}>{c.barTitle}</Text>
          <Text style={s.barSub} numberOfLines={1}>{c.barSubtitle}</Text>
        </View>
        <View style={s.go}>
          <Animated.View style={{ transform: [{ translateX: nudge.interpolate({ inputRange: [0, 1], outputRange: [0, 4] }) }] }}>
            <SvgXml xml={arrow(C.ink, 18)} width={18} height={18} />
          </Animated.View>
        </View>
      </Pressable>
    </Animated.View>
  );
}

/** Extra scroll space the feed needs when the floating bar is shown (bar 68 + 8 gap). */
export const CATCH_UP_BAR_CLEARANCE = 76;

const s = StyleSheet.create({
  card: {
    backgroundColor: C.white, borderRadius: 24, borderWidth: 1, borderColor: C.subtle, padding: 16, gap: 16,
    boxShadow: '0px 1px 3px rgba(26,26,26,0.06), 0px 6px 16px rgba(26,26,26,0.06)',
  },
  top: { flexDirection: 'row', alignItems: 'center', gap: 14 },
  thumb: { width: 60, height: 60, borderRadius: 16, backgroundColor: C.bg2 },
  chip: { alignSelf: 'flex-start', borderRadius: 999, paddingHorizontal: 8, paddingVertical: 3 },
  chipText: t(F.onest.semibold, 11, C.ink),
  item: t(F.pjs.semibold, 15, C.ink, { lineHeight: 20 }),
  message: t(F.manrope.medium, 13, C.sec, { lineHeight: 18 }),
  divider: { height: 1, backgroundColor: C.subtle },
  footer: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', gap: 16 },
  track: { width: 110, height: 6, borderRadius: 3, backgroundColor: C.bg2, overflow: 'hidden' },
  fill: { height: 6, borderRadius: 3, backgroundColor: C.green },
  meta: t(F.pjs.medium, 12, C.sec),
  amount: t(F.pjs.bold, 15, C.ink),
  cta: { height: 38, borderRadius: 999, backgroundColor: C.ink, paddingLeft: 16, paddingRight: 14, flexDirection: 'row', alignItems: 'center', gap: 6 },
  ctaText: t(F.pjs.bold, 13, C.white),

  barWrap: { position: 'absolute', left: H.nav.margin, right: H.nav.margin },
  bar: {
    height: 68, borderRadius: 999, backgroundColor: C.white, paddingHorizontal: 10, flexDirection: 'row', alignItems: 'center', gap: 14,
    boxShadow: '0px 2px 6px rgba(26,26,26,0.06), 0px 10px 28px rgba(26,26,26,0.12)',
  },
  barThumbRing: { width: 51, height: 51, borderRadius: 999, borderWidth: 2.5, borderColor: C.navBlue, alignItems: 'center', justifyContent: 'center' },
  barThumb: { width: 46, height: 46, borderRadius: 999, backgroundColor: C.bg2 },
  barTitle: t(F.pjs.bold, 15, C.ink),
  barSub: t(F.pjs.medium, 12, C.sec),
  go: { width: 48, height: 48, borderRadius: 999, backgroundColor: C.navBlue, alignItems: 'center', justifyContent: 'center' },
});

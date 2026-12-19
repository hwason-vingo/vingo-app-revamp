// Pieces shared by the two winner moments: the "You won the bid!" pay-now sheet and "You bagged it!".
// Values come from the Events tokens on the Figma Dev handoff page (1327:16078), section 06.
import React, { useEffect, useState } from 'react';
import { Pressable, StyleSheet, View, type ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { G, Path } from 'react-native-svg';
import { Text } from '../../../components';
import { Icon, type IconName } from '../../../icons/Icon';
import { fontFamily } from '../../../theme';

/** Events tokens used here (events/eob/*, events/overlay/*, events/cta/*). */
export const WIN = {
  ink: '#1A1A1A', // grey/900
  body: '#5E5E5E', // grey/600
  ctaBg: '#FFDA2A', // events/cta/primary/bg → brand/yellow/500
  // events/eob/won bg-top → bg-mid @55 → bg-bottom (gold/100 → gold/50 → gold/25)
  wash: ['#FFE280', '#FFF4CC', '#FFFDF5'] as const,
  washAt: [0, 0.55, 1] as const,
  // events/eob/won-pill stop-1 … 5
  pill: ['#FFF4C8', '#F8D467', '#C58A12', '#FCE08C', '#A06A08'] as const,
  pillAt: [0, 0.2, 0.46, 0.68, 1] as const,
  pillRim: 'rgba(160,106,8,0.6)', // events/eob/eyebrow/won-stroke 60%
  pillText: '#5E4100', // events/eob/eyebrow/won-text → gold/800
  goldIcon: '#A06A08', // events/eob/info-chip/icon-paid → gold/700
  gold400: '#E7B238',
  gold700: '#A06A08',
  gold800: '#5E4100',
} as const;

/** Effect "Home/Nav bar", used by every CTA and bar. */
export const BAR_SHADOW = '0px 2px 6px rgba(26,26,26,0.06), 0px 10px 28px rgba(26,26,26,0.12)';

export const rupees = (n: number) => `₹${n.toLocaleString('en-IN')}`;

/** The demo win every winner screen shows. */
export const DEMO_WIN = { name: 'Hot Wheels Datsun 240Z', seller: 'rahul.diecast', bids: 93, outbid: 92, ended: '8:15 PM', price: 836 };

/** Pay-by deadline: 24 h from the end of the drop. The demo opens 19 s in, so it reads 23:59:41. */
export const PAY_BY = Date.now() + (24 * 3600 - 19) * 1000;

/** hh:mm:ss to a deadline, ticking every second. */
export function useCountdown(deadline: number) {
  const [now, setNow] = useState(() => Date.now());
  useEffect(() => {
    const id = setInterval(() => setNow(Date.now()), 1000);
    return () => clearInterval(id);
  }, []);
  const left = Math.max(0, Math.ceil((deadline - now) / 1000));
  return [Math.floor(left / 3600), Math.floor((left % 3600) / 60), left % 60].map((n) => String(n).padStart(2, '0')).join(':');
}

/** Gold laurel beside the YOU WON pill (Figma "Laurel", 15 × 22). */
export function Laurel({ flip }: { flip?: boolean }) {
  return (
    <Svg width={17} height={23} viewBox="0 0 17 23" style={flip ? { transform: [{ scaleX: -1 }] } : undefined}>
      <Path d="M4.5 1.5C0.5 8 2.5 17.5 14.5 21" fill="none" stroke={WIN.pill[2]} strokeWidth={1} strokeLinecap="round" />
      {[[3.4, 4, -70], [2.4, 8, -82], [2.8, 12, -105], [4.6, 15.6, -125], [7.6, 18.6, -145], [11.2, 20.4, -160]].map(([x, y, r], i) => (
        <G key={i} transform={`translate(${x} ${y}) rotate(${r})`}>
          <Path d="M0 0C1.5 -2.4 4 -2.4 5 0C4 1.2 1.5 1.4 0 0Z" fill={WIN.pill[1]} />
          <Path d="M0 0C1.2 2.2 3.4 2.6 4.6 1.4" fill={WIN.pill[2]} />
        </G>
      ))}
    </Svg>
  );
}

/** Events/Eyebrow · Won: metal-gold pill between two laurels. */
export function GoldPill({ label = 'YOU WON' }: { label?: string }) {
  return (
    <View style={s.pillRow}>
      <Laurel />
      <View style={s.pill}>
        <LinearGradient colors={WIN.pill} locations={WIN.pillAt} start={{ x: 0, y: 0 }} end={{ x: 1, y: 0 }} style={StyleSheet.absoluteFill} />
        <Text style={s.pillText}>{label}</Text>
      </View>
      <Laurel flip />
    </View>
  );
}

/** Events/CTA · Primary gloss (optionally with a leading 18 icon: "Primary gloss · icon"). */
export function GlossButton({ label, icon, onPress, accessibilityLabel }: { label: string; icon?: IconName; onPress?: () => void; accessibilityLabel?: string }) {
  return (
    <Pressable accessibilityRole="button" accessibilityLabel={accessibilityLabel ?? label} onPress={onPress}
      style={({ pressed }) => [s.btn, pressed && { transform: [{ scale: 0.98 }] }]}>
      <LinearGradient colors={['rgba(255,255,255,0.32)', 'rgba(255,255,255,0)']} locations={[0, 0.6]} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />
      {icon && <Icon name={icon} size={18} color={WIN.ink} />}
      <Text variant="labelButton" style={{ color: WIN.ink }}>{label}</Text>
    </Pressable>
  );
}

const s = StyleSheet.create({
  pillRow: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  pill: { height: 25, paddingHorizontal: 13, borderRadius: 999, overflow: 'hidden', justifyContent: 'center', borderWidth: 1, borderColor: WIN.pillRim,
    boxShadow: '0px 2px 6px rgba(160,106,8,0.25), inset 0px 1px 1px rgba(255,255,255,0.7)' } as ViewStyle,
  pillText: { fontFamily: fontFamily.SemiBold, fontSize: 11, lineHeight: 14, letterSpacing: 1.1, color: WIN.pillText },
  btn: { height: 56, borderRadius: 999, backgroundColor: WIN.ctaBg, flexDirection: 'row', gap: 8, alignItems: 'center', justifyContent: 'center', overflow: 'hidden',
    boxShadow: BAR_SHADOW } as ViewStyle,
});

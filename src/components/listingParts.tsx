// Listing-page components mirrored from the Figma "Components" page that have no
// equivalent in ui.tsx yet: Seller Row, Seller Card, Highlight Row, Rating Trio, List Row.
import React from 'react';
import { Image, Pressable, StyleProp, View, ViewStyle } from 'react-native';
import Svg, { Path } from 'react-native-svg';
import { C, elevation } from '../theme/tokens';
import { IMG, ImgKey } from '../data/images';
import { Icon } from './Icon';
import { T } from './ui';

// ---------- Highlight Row (icon 28 + title / body) ----------
export function HighlightRow({ icon, title, body }: { icon: string; title: string; body: string }) {
  return (
    <View style={{ flexDirection: 'row', gap: 20, alignSelf: 'stretch' }}>
      <Icon name={icon} size={28} />
      <View style={{ flex: 1, gap: 2 }}>
        <T v="bodyMediumStrong">{title}</T>
        <T v="bodySmall" c={C.text.secondary}>{body}</T>
      </View>
    </View>
  );
}

// ---------- Seller Row (44 avatar with verified tick, name + meta) ----------
export function SellerRow({ img, title, sub, onPress }: { img: ImgKey; title: string; sub: string; onPress?: () => void }) {
  return (
    <Pressable onPress={onPress} style={{ flexDirection: 'row', alignItems: 'center', gap: 14, alignSelf: 'stretch' }}>
      <View style={{ width: 44, height: 44 }}>
        <Image source={IMG[img]} style={{ width: 44, height: 44, borderRadius: 22 }} />
        <View style={{ position: 'absolute', left: 28, top: 28, width: 20, height: 20, borderRadius: 10, backgroundColor: C.bg.primary, alignItems: 'center', justifyContent: 'center' }}>
          <Icon name="verified" size={16} color={C.icon.brand} />
        </View>
      </View>
      <View style={{ flex: 1, gap: 2 }}>
        <T v="bodyMediumStrong">{title}</T>
        <T v="bodySmall" c={C.text.secondary}>{sub}</T>
      </View>
    </Pressable>
  );
}

// ---------- Seller Card (avatar + name | three stats) ----------
export function SellerCard({ img, name, role, stats, style }: { img: ImgKey; name: string; role: string; stats: { value: string; label: string }[]; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ alignSelf: 'stretch', flexDirection: 'row', alignItems: 'center', gap: 24, padding: 24, borderRadius: 28, backgroundColor: C.bg.primary }, elevation.floating, style]}>
      <View style={{ flex: 1, alignItems: 'center', gap: 6 }}>
        <View style={{ width: 88, height: 88 }}>
          <Image source={IMG[img]} style={{ width: 88, height: 88, borderRadius: 44 }} />
          <View style={{ position: 'absolute', left: 62, top: 60, width: 28, height: 28, borderRadius: 14, backgroundColor: C.bg.brand, alignItems: 'center', justifyContent: 'center' }}>
            <Icon name="verified" size={18} color={C.icon.inverse} />
          </View>
        </View>
        <T v="titleMedium">{name}</T>
        <T v="captionStrong" c={C.text.secondary}>{role}</T>
      </View>
      <View style={{ width: 104, gap: 12 }}>
        {stats.map((st, i) => (
          <React.Fragment key={st.label}>
            {i > 0 ? <View style={{ height: 1, backgroundColor: C.border.default }} /> : null}
            <View style={{ gap: 2 }}>
              <T v="titleSmall">{st.value}</T>
              <T v="caption" c={C.text.secondary}>{st.label}</T>
            </View>
          </React.Fragment>
        ))}
      </View>
    </View>
  );
}

// ---------- Rating Trio (rating · laurel "Vingo verified" · count) ----------
const LAUREL = [
  'M12.07 35.1C10.4833 31.7933 8.22665 31.2467 5.29999 33.46C6.89332 36.76 9.14999 37.3067 12.07 35.1Z',
  'M9.28 30.03C8.29333 26.6634 6.24667 25.8 3.14 27.44C4.12667 30.8067 6.17333 31.67 9.28 30.03Z',
  'M7.45 24.77C7.08999 21.4367 5.31333 20.28 2.12 21.3C2.48 24.6333 4.25666 25.79 7.45 24.77Z',
  'M6.6 19.3C6.82 16.1067 5.34667 14.7234 2.18 15.15C1.95333 18.3367 3.42667 19.72 6.6 19.3Z',
  'M6.71 13.63C7.43 10.6767 6.27 9.14336 3.23 9.03003C2.51 11.9834 3.67 13.5167 6.71 13.63Z',
  'M10.46 32.42C13.0333 31.1467 13.3867 29.4233 11.52 27.25C8.94667 28.5167 8.59333 30.24 10.46 32.42Z',
  'M8.06999 26.9C10.6967 26.1533 11.3233 24.6 9.94999 22.24C7.31666 22.98 6.68999 24.5333 8.06999 26.9Z',
  'M6.77 21.14C9.35666 20.92 10.22 19.5867 9.36 17.14C6.77333 17.36 5.91 18.6933 6.77 21.14Z',
  'M6.58 15.16C9.02667 15.4067 10.0633 14.3133 9.69 11.88C7.23667 11.6333 6.2 12.7267 6.58 15.16Z',
  'M7.68 8.15002C10.3667 6.76335 10.8533 4.82335 9.14 2.33002C6.45334 3.71668 5.96667 5.65668 7.68 8.15002Z',
];
export function Laurel({ flip, color = C.icon.primary }: { flip?: boolean; color?: string }) {
  return (
    <View style={flip ? { transform: [{ scaleX: -1 }] } : undefined}>
      <Svg width={22} height={40} viewBox="0 0 22 40" fill="none">
        <Path d="M15 39C6 28.3333 3.70667 17.5167 8.12 6.54999" stroke={color} strokeWidth={1.3} strokeLinecap="round" />
        {LAUREL.map((d, i) => <Path key={i} d={d} fill={color} />)}
      </Svg>
    </View>
  );
}
export function RatingTrio({ rating = '4.9', count, countLabel = 'Bids' }: { rating?: string; count: string; countLabel?: string }) {
  return (
    <View style={{ alignSelf: 'stretch', paddingVertical: 12, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
      <View style={{ width: 80, alignItems: 'center', gap: 2 }}>
        <T v="titleMedium">{rating}</T>
        <View style={{ flexDirection: 'row', gap: 1 }}>
          {[0, 1, 2, 3, 4].map((i) => <Icon key={i} name="star" size={10} />)}
        </View>
      </View>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: 6 }}>
        <Laurel />
        <T v="bodyLargeStrong" style={{ lineHeight: 20, textAlign: 'center' }}>{'Vingo\nverified'}</T>
        <Laurel flip />
      </View>
      <View style={{ width: 80, alignItems: 'center' }}>
        <T v="titleMedium">{count}</T>
        <T v="captionStrong">{countLabel}</T>
      </View>
    </View>
  );
}

// ---------- List Row (icon · label · chevron) ----------
export function ListRow({ icon, label, onPress }: { icon: string; label: string; onPress?: () => void }) {
  return (
    <Pressable onPress={onPress} style={{ height: 64, flexDirection: 'row', alignItems: 'center', gap: 16, alignSelf: 'stretch' }}>
      <Icon name={icon} size={24} />
      <T v="bodyLarge" style={{ flex: 1 }}>{label}</T>
      <Icon name="chevron-right" size={20} />
    </Pressable>
  );
}

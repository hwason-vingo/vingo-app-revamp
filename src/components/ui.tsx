// Vingo design-system components, mirrored from the Figma "Components" page.
import React from 'react';
import { Image, ImageSourcePropType, Pressable, StyleSheet, Text, TextProps, TextStyle, useWindowDimensions, View, ViewStyle, StyleProp } from 'react-native';
import { C, elevation, prim, type } from '../theme/tokens';
import { Icon } from './Icon';
import { IMG, ImgKey } from '../data/images';

// ---------- Text ----------
type TType = keyof typeof type;
export function T({ v = 'bodyMedium', c = C.text.primary, style, ...rest }: TextProps & { v?: TType; c?: string }) {
  return <Text {...rest} style={[type[v], { color: c }, style]} />;
}

// ---------- Button ----------
type BtnVariant = 'primary' | 'dark' | 'secondary' | 'tertiary' | 'link';
type BtnSize = 'large' | 'medium' | 'small';
const BTN_H = { large: 56, medium: 48, small: 36 };
const BTN_PX = { large: 24, medium: 20, small: 16 };
export function Button({ label, variant = 'primary', size = 'large', onPress, full, icon, style, disabled }: { label: string; variant?: BtnVariant; size?: BtnSize; onPress?: () => void; full?: boolean; icon?: React.ReactNode; style?: StyleProp<ViewStyle>; disabled?: boolean }) {
  const bg = { primary: C.bg.brand, dark: C.bg.inverse, secondary: C.bg.primary, tertiary: C.bg.tertiary, link: 'transparent' }[variant];
  const fg = { primary: C.text.onBrand, dark: C.text.inverse, secondary: C.text.primary, tertiary: C.text.primary, link: C.text.primary }[variant];
  const r = variant === 'primary' || variant === 'dark' ? 999 : variant === 'link' ? 0 : 12;
  return (
    <Pressable
      accessibilityRole="button"
      disabled={disabled}
      onPress={onPress}
      style={({ pressed }) => [
        { height: BTN_H[size], paddingHorizontal: variant === 'link' ? 0 : BTN_PX[size], borderRadius: r, backgroundColor: bg, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 8 },
        variant === 'secondary' && { borderWidth: 1, borderColor: C.border.strong },
        full && { alignSelf: 'stretch' },
        pressed && { opacity: 0.85 },
        disabled && { opacity: 0.4 },
        style,
      ]}
    >
      {icon}
      <Text style={[size === 'small' ? type.labelButtonSmall : type.labelButton, { color: fg }, variant === 'link' && { textDecorationLine: 'underline' }]}>{label}</Text>
    </Pressable>
  );
}

// ---------- Chip ----------
export function Chip({ label, selected, onPress, left }: { label: string; selected?: boolean; onPress?: () => void; left?: React.ReactNode }) {
  return (
    <Pressable onPress={onPress} style={[s.chip, selected ? { backgroundColor: C.bg.inverse, borderColor: C.bg.inverse } : null]}>
      {left}
      <Text style={[type.labelChip, { color: selected ? C.text.inverse : C.text.primary }]}>{label}</Text>
    </Pressable>
  );
}

// ---------- Category Tab (3D icon chip used on Explore) ----------
export function CategoryTab({ label, img, selected, onPress }: { label: string; img?: ImgKey; selected?: boolean; onPress?: () => void }) {
  return (
    <Pressable onPress={onPress} style={[s.catTab, selected ? { backgroundColor: C.bg.tertiary, borderWidth: 1, borderColor: C.border.default } : [{ backgroundColor: C.bg.primary }, elevation.card]]}>
      {img ? <Image source={IMG[img]} style={{ width: 32, height: 32 }} resizeMode="contain" /> : null}
      <Text style={[type.labelChip, { color: selected ? C.text.primary : C.text.secondary }]}>{label}</Text>
    </Pressable>
  );
}

// ---------- Badge ----------
export type BadgeType = 'verified' | 'live' | 'ending' | 'deal' | 'sold';
export function Badge({ label, kind = 'verified', style }: { label: string; kind?: BadgeType; style?: StyleProp<ViewStyle> }) {
  const bg = { verified: C.bg.primary, live: C.bg.live, ending: C.bg.primary, deal: C.bg.brandSubtle, sold: C.bg.inverse }[kind];
  const fg = { verified: C.text.primary, live: C.text.onBrand, ending: C.text.live, deal: C.text.brand, sold: C.text.inverse }[kind];
  const shadow = kind === 'verified' || kind === 'ending' ? elevation.card : null;
  return (
    <View style={[s.badge, { backgroundColor: bg }, shadow, style]}>
      {kind === 'live' ? <Icon name="live-dot" size={12} color="#fff" /> : null}
      {kind === 'ending' ? <Icon name="clock" size={14} color={C.icon.live} /> : null}
      <Text style={[type.captionStrong, { color: fg }]}>{label}</Text>
    </View>
  );
}

// ---------- Search Bar (Home / Results) ----------
export function SearchBar({ kind = 'home', label = 'Start your search', title, subtitle, onPress, onFilter }: { kind?: 'home' | 'results'; label?: string; title?: string; subtitle?: string; onPress?: () => void; onFilter?: () => void }) {
  if (kind === 'results') {
    return (
      <Pressable onPress={onPress} style={[s.search, { justifyContent: 'flex-start', paddingLeft: 20, paddingRight: 8, gap: 12 }, elevation.search]}>
        <Icon name="search" size={20} />
        <View style={{ flex: 1 }}>
          <T v="bodyMediumStrong">{title}</T>
          <T v="caption" c={C.text.secondary}>{subtitle}</T>
        </View>
        <Pressable onPress={onFilter} style={s.filter}><Icon name="sliders" size={18} /></Pressable>
      </Pressable>
    );
  }
  return (
    <Pressable onPress={onPress} style={[s.search, elevation.search]}>
      <Icon name="search" size={20} />
      <T v="bodyMediumStrong">{label}</T>
    </Pressable>
  );
}

// ---------- Section Header ----------
export function SectionHeader({ title, subtitle, arrow = true, onPress }: { title: string; subtitle?: string; arrow?: boolean; onPress?: () => void }) {
  return (
    <Pressable onPress={onPress} style={s.sectionHeader}>
      <View style={{ flex: 1, gap: 2 }}>
        <T v="headingSection">{title}</T>
        {subtitle ? <T v="bodySmall" c={C.text.secondary}>{subtitle}</T> : null}
      </View>
      {arrow ? <View style={s.arrow}><Icon name="arrow-right" size={16} /></View> : null}
    </Pressable>
  );
}

// ---------- Toast ----------
export function Toast({ label, icon = 'verified', style }: { label: string; icon?: string; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[s.toast, elevation.floating, style]}>
      <Icon name={icon} size={20} color={C.icon.brand} />
      <T v="bodyMediumStrong">{label}</T>
    </View>
  );
}

// ---------- Listing Card ----------
export type Listing = { id: string; img: ImgKey; title: string; meta: string; price: string; note: string; live?: string; rating?: string };
export function ListingCard({ item, size = 'rail', onPress, width }: { item: Listing; size?: 'rail' | 'full'; onPress?: () => void; width?: number }) {
  const full = size === 'full';
  const win = useWindowDimensions();
  // NB: react-native-web needs numeric image sizes (percentages get replaced by the intrinsic size)
  const w = width ?? (full ? Math.min(win.width, 430) - 48 : 164);
  const h = full ? Math.round((w * 336) / 354) : w;
  return (
    <Pressable onPress={onPress} style={{ width: w, gap: full ? 12 : 10 }}>
      <View style={{ width: w, height: h, borderRadius: full ? 20 : 16, overflow: 'hidden' }}>
        <Image source={IMG[item.img]} style={{ width: w, height: h }} resizeMode="cover" />
        <Badge label={item.live ?? 'Vingo verified'} kind={item.live ? 'live' : 'verified'} style={{ position: 'absolute', left: full ? 14 : 10, top: full ? 14 : 10 }} />
        <View style={{ position: 'absolute', right: full ? 14 : 10, top: full ? 14 : 10, filter: 'drop-shadow(0 1px 2px rgba(0,0,0,0.3))' } as ViewStyle}>
          <Icon name="heart" size={full ? 26 : 22} color={C.icon.inverse} />
        </View>
        {full ? (
          <View style={{ position: 'absolute', bottom: 13, alignSelf: 'center', flexDirection: 'row', gap: 6, alignItems: 'center' }}>
            {[0, 1, 2, 3, 4].map((i) => <View key={i} style={{ width: i ? 6 : 7, height: i ? 6 : 7, borderRadius: 4, backgroundColor: i ? 'rgba(255,255,255,0.6)' : '#fff' }} />)}
          </View>
        ) : null}
      </View>
      {full ? (
        <View style={{ gap: 2 }}>
          <View style={{ flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', gap: 8 }}>
            <T v="bodyLargeStrong" numberOfLines={1} style={{ flexShrink: 1 }}>{item.title}</T>
            <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4 }}>
              <Icon name="star" size={12} />
              <T v="bodyMedium">{item.rating ?? '4.92 (52)'}</T>
            </View>
          </View>
          <T v="bodyMedium" c={C.text.secondary}>{item.meta}</T>
          <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: 4, paddingTop: 4 }}>
            <T v="bodyLargeStrong">{item.price}</T>
            <T v="bodyMedium" c={C.text.secondary}>{item.note}</T>
          </View>
        </View>
      ) : (
        <View style={{ gap: 2 }}>
          <T v="bodySmallStrong" numberOfLines={1}>{item.title}</T>
          <T v="caption" c={C.text.secondary} numberOfLines={1}>{item.meta}</T>
          <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: 4, paddingTop: 2 }}>
            <T v="bodySmallStrong">{item.price}</T>
            <T v="caption" c={C.text.secondary}>{item.note}</T>
          </View>
        </View>
      )}
    </Pressable>
  );
}

// ---------- Category Tile ----------
export const TINT = { iris: C.surface.iris, sky: C.surface.sky, peach: C.surface.peach, mint: C.surface.mint, rose: C.surface.rose, sun: C.surface.sun, stone: C.surface.stone };
export function CategoryTile({ label, img, tint = 'iris', size = 'small', onPress }: { label: string; img: ImgKey; tint?: keyof typeof TINT; size?: 'small' | 'large'; onPress?: () => void }) {
  const big = size === 'large';
  const d = big ? 112 : 78;
  return (
    <Pressable onPress={onPress} style={{ width: d, alignItems: 'center', gap: 8 }}>
      <View style={{ width: d, height: d, borderRadius: big ? 20 : 16, backgroundColor: TINT[tint], overflow: 'hidden' }}>
        <Image source={IMG[img]} style={big ? { position: 'absolute', left: 8, top: 4, width: 96, height: 108 } : { position: 'absolute', left: 7, top: 5, width: 64, height: 72 }} resizeMode="contain" />
      </View>
      <T v="captionStrong" style={{ textAlign: 'center', alignSelf: 'stretch' }}>{label}</T>
    </Pressable>
  );
}

// ---------- Collection Tile ----------
export function CollectionTile({ label, more, imgs, tint = 'sky', onPress, width = 111 }: { label: string; more: string; imgs: [ImgKey, ImgKey]; tint?: keyof typeof TINT; onPress?: () => void; width?: number }) {
  return (
    <Pressable onPress={onPress} style={{ width, borderRadius: 16, backgroundColor: TINT[tint], paddingTop: 8, paddingHorizontal: 8, paddingBottom: 12, alignItems: 'center', gap: 8 }}>
      <View style={{ flexDirection: 'row', gap: 4 }}>
        {imgs.map((k, i) => <Image key={i} source={IMG[k]} style={{ width: 45, height: 45, borderRadius: 10 }} />)}
      </View>
      <T v="caption" c={C.text.secondary}>{more}</T>
      <T v="captionStrong" style={{ textAlign: 'center' }}>{label}</T>
    </Pressable>
  );
}

// ---------- Moment Card ----------
const MOMENTS = {
  'Student budget': { tint: 'sun', sub: 'Laptops & phones under ₹25k', back: '3d-laptop', front: '3d-phone' },
  'Creator kit': { tint: 'peach', sub: 'Cameras, mics, lights', back: '3d-camera', front: '3d-headphones' },
  'Game night': { tint: 'mint', sub: 'Consoles from ₹18k', back: '3d-controller', front: '3d-headphones' },
  'Gift it': { tint: 'rose', sub: 'Under ₹5,000, delivered tomorrow', back: '3d-watch', front: '3d-sneaker' },
} as const;
export type MomentName = keyof typeof MOMENTS;
export function MomentCard({ theme, width = 156, onPress }: { theme: MomentName; width?: number; onPress?: () => void }) {
  const m = MOMENTS[theme];
  return (
    <Pressable onPress={onPress} style={{ width, height: 196, borderRadius: 20, backgroundColor: TINT[m.tint], overflow: 'hidden' }}>
      <View style={{ position: 'absolute', left: 14, top: 14, width: Math.min(128, width - 28), gap: 2 }}>
        <T v="titleSmall">{theme}</T>
        <T v="caption" c={C.text.secondary}>{m.sub}</T>
      </View>
      <Image source={IMG[m.back]} style={{ position: 'absolute', left: 64, top: 92, width: 104, height: 117 }} resizeMode="contain" />
      <Image source={IMG[m.front]} style={{ position: 'absolute', left: 8, top: 112, width: 76, height: 85 }} resizeMode="contain" />
    </Pressable>
  );
}

// ---------- Top Bar ----------
export function TopBar({ kind = 'solid', onBack, onShare, onSave, style }: { kind?: 'overlay' | 'solid'; onBack?: () => void; onShare?: () => void; onSave?: () => void; style?: StyleProp<ViewStyle> }) {
  if (kind === 'overlay') {
    return (
      <View style={[{ height: 56, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 16 }, style]}>
        <Pressable onPress={onBack} style={[s.round36, elevation.card]}><Icon name="arrow-left" size={18} /></Pressable>
        <View style={{ flexDirection: 'row', gap: 12 }}>
          <Pressable onPress={onShare} style={[s.round36, elevation.card]}><Icon name="share" size={18} /></Pressable>
          <Pressable onPress={onSave} style={[s.round36, elevation.card]}><Icon name="heart" size={18} /></Pressable>
        </View>
      </View>
    );
  }
  return (
    <View style={[{ height: 56, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 24, backgroundColor: C.bg.primary, borderBottomWidth: 1, borderBottomColor: C.border.subtle }, style]}>
      <Pressable onPress={onBack} hitSlop={10}><Icon name="arrow-left" size={20} /></Pressable>
      <View style={{ flexDirection: 'row', gap: 24 }}>
        <Pressable onPress={onShare} hitSlop={10}><Icon name="share" size={20} /></Pressable>
        <Pressable onPress={onSave} hitSlop={10}><Icon name="heart" size={20} /></Pressable>
      </View>
    </View>
  );
}

// ---------- Action Footer ----------
export function ActionFooter({ price, line1, line2, live, cta, ctaVariant = 'primary', onPress }: { price: string; line1: string; line2?: string; live?: boolean; cta: string; ctaVariant?: BtnVariant; onPress?: () => void }) {
  return (
    <View style={s.footer}>
      <View style={{ gap: 2 }}>
        <T v="priceLarge">{price}</T>
        <T v="bodySmall">{line1}</T>
        {line2 ? <T v="captionStrong" c={live ? C.text.live : C.text.secondary}>{line2}</T> : null}
      </View>
      <Button label={cta} variant={ctaVariant} onPress={onPress} />
    </View>
  );
}

// ---------- Mode Switch pill ----------
export function ModeSwitch({ label = 'Switch to selling', onPress, style }: { label?: string; onPress?: () => void; style?: StyleProp<ViewStyle> }) {
  return (
    <Pressable onPress={onPress} style={[s.modeSwitch, elevation.floating, style]}>
      <Icon name="swap" size={20} color={C.icon.inverse} />
      <T v="labelButtonSmall" c={C.text.inverse}>{label}</T>
    </Pressable>
  );
}

// ---------- Sheet Header ----------
export function SheetHeader({ title, onClose }: { title: string; onClose?: () => void }) {
  return (
    <View style={{ height: 72, paddingTop: 8, gap: 10, alignItems: 'center', backgroundColor: C.bg.primary, borderTopLeftRadius: 32, borderTopRightRadius: 32 }}>
      <View style={{ width: 36, height: 5, borderRadius: 3, backgroundColor: C.bg.tertiary }} />
      <View style={{ alignSelf: 'stretch', height: 24, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 24 }}>
        <Pressable onPress={onClose} hitSlop={10}><Icon name="close" size={20} /></Pressable>
        <T v="bodyLargeStrong">{title}</T>
        <View style={{ width: 20 }} />
      </View>
    </View>
  );
}

// ---------- Bid Stepper ----------
export function BidStepper({ value, onMinus, onPlus, label = 'Your max bid', canMinus = true }: { value: string; onMinus?: () => void; onPlus?: () => void; label?: string; canMinus?: boolean }) {
  return (
    <View style={{ height: 96, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' }}>
      <Pressable onPress={onMinus} disabled={!canMinus} style={[s.step, { borderColor: C.border.subtle }]}><Icon name="minus" size={20} color={canMinus ? C.icon.primary : C.icon.tertiary} /></Pressable>
      <View style={{ alignItems: 'center', gap: 2 }}>
        <T v="priceBid">{value}</T>
        <T v="caption" c={C.text.secondary}>{label}</T>
      </View>
      <Pressable onPress={onPlus} style={[s.step, { borderColor: C.border.default }]}><Icon name="plus" size={20} /></Pressable>
    </View>
  );
}

// ---------- Outbid Strip ----------
export function OutbidStrip({ img = 'watch', title, sub, cta = 'Raise', onPress, style }: { img?: ImgKey; title: string; sub: string; cta?: string; onPress?: () => void; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ height: 60, borderRadius: 16, backgroundColor: C.bg.inverse, flexDirection: 'row', alignItems: 'center', paddingHorizontal: 10, gap: 12 }, elevation.floating, style]}>
      <Image source={IMG[img]} style={{ width: 40, height: 40, borderRadius: 10 }} />
      <View style={{ flex: 1 }}>
        <T v="bodySmallStrong" c={C.text.inverse}>{title}</T>
        <T v="caption" c={C.text.tertiary} numberOfLines={1}>{sub}</T>
      </View>
      <Pressable onPress={onPress} style={{ height: 36, paddingHorizontal: 14, borderRadius: 999, backgroundColor: C.bg.primary, alignItems: 'center', justifyContent: 'center' }}>
        <T v="labelButtonSmall">{cta}</T>
      </Pressable>
    </View>
  );
}

// ---------- misc ----------
export function Avatar({ img, size = 40, verified, style }: { img: ImgKey; size?: number; verified?: boolean; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ width: size, height: size }, style]}>
      <Image source={IMG[img]} style={{ width: size, height: size, borderRadius: size / 2 }} />
      {verified ? (
        <View style={{ position: 'absolute', right: -2, bottom: -2, width: size * 0.32, height: size * 0.32, borderRadius: size, backgroundColor: C.bg.brand, borderWidth: 2, borderColor: '#fff', alignItems: 'center', justifyContent: 'center' }}>
          <Icon name="check" size={size * 0.18} color="#fff" strokeWidth={1.4} />
        </View>
      ) : null}
    </View>
  );
}
export function Divider({ style }: { style?: StyleProp<ViewStyle> }) {
  return <View style={[{ height: 1, backgroundColor: C.border.subtle }, style]} />;
}
export function Img({ k, style, mode = 'cover' }: { k: ImgKey; style?: StyleProp<any>; mode?: 'cover' | 'contain' }) {
  return <Image source={IMG[k] as ImageSourcePropType} style={style} resizeMode={mode} />;
}
export const textStyle = (v: TType, c: string = C.text.primary): TextStyle => ({ ...type[v], color: c });

const s = StyleSheet.create({
  chip: { height: 36, paddingHorizontal: 16, borderRadius: 999, borderWidth: 1, borderColor: C.border.default, backgroundColor: C.bg.primary, flexDirection: 'row', alignItems: 'center', gap: 6 },
  catTab: { height: 44, paddingLeft: 6, paddingRight: 16, borderRadius: 999, flexDirection: 'row', alignItems: 'center', gap: 6 },
  badge: { height: 28, paddingHorizontal: 12, borderRadius: 999, flexDirection: 'row', alignItems: 'center', gap: 4, alignSelf: 'flex-start' },
  search: { height: 60, borderRadius: 999, backgroundColor: C.bg.primary, flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 8 },
  filter: { width: 44, height: 44, borderRadius: 22, borderWidth: 1, borderColor: C.border.default, alignItems: 'center', justifyContent: 'center' },
  sectionHeader: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', height: 40, overflow: 'visible' },
  arrow: { width: 32, height: 32, borderRadius: 16, backgroundColor: C.bg.tertiary, alignItems: 'center', justifyContent: 'center' },
  toast: { height: 48, borderRadius: 999, backgroundColor: C.bg.primary, flexDirection: 'row', alignItems: 'center', gap: 8, paddingLeft: 16, paddingRight: 20, alignSelf: 'center' },
  round36: { width: 36, height: 36, borderRadius: 18, backgroundColor: C.bg.primary, alignItems: 'center', justifyContent: 'center' },
  footer: { height: 112, backgroundColor: C.bg.primary, borderTopWidth: 1, borderTopColor: C.border.subtle, paddingTop: 14, paddingBottom: 34, paddingHorizontal: 24, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  modeSwitch: { height: 48, borderRadius: 999, backgroundColor: C.bg.inverse, flexDirection: 'row', alignItems: 'center', gap: 8, paddingLeft: 18, paddingRight: 22, alignSelf: 'flex-start' },
  step: { width: 48, height: 48, borderRadius: 24, borderWidth: 1, alignItems: 'center', justifyContent: 'center' },
});
export { prim };

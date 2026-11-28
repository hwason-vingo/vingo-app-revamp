// Onboarding-only building blocks (Figma page "Onboarding"): step header with progress bar,
// option card, interest tile, phone input (Figma "Input / Phone"), text link, sticky footer.
import React from 'react';
import { Image, Platform, Pressable, StyleProp, StyleSheet, TextInput, View, ViewStyle } from 'react-native';
import { router } from 'expo-router';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { C, F, type } from '../theme/tokens';
import { Icon } from './Icon';
import { T, TINT } from './ui';
import { IMG, ImgKey } from '../data/images';
import { IS_WEB } from './chrome';

/** Steps 1–4 of the onboarding flow (intent, interests, area, practice). */
export const ONB_STEPS = 4;

/** Icon with Figma's absolute 1.75pt stroke (the shared Icon scales its stroke with size). */
export function Ico({ name, size = 24, color }: { name: string; size?: number; color?: string }) {
  return <Icon name={name} size={size} color={color} />;
}

/** Go back if there is history, otherwise land on `fallback`. */
export function goBack(fallback: string) {
  if (router.canGoBack()) router.back();
  else router.replace(fallback as any);
}

/** Bottom padding for content that sits above the 34pt home-indicator area. */
export function useBottomGap(extra = 16) {
  const insets = useSafeAreaInsets();
  return extra + (IS_WEB ? 34 : Math.max(insets.bottom, 0));
}

// ---------- Text link (Body/Medium Strong, underlined) ----------
export function TextLink({ label, onPress, color = C.text.primary, style }: { label: string; onPress?: () => void; color?: string; style?: StyleProp<ViewStyle> }) {
  return (
    <Pressable accessibilityRole="link" onPress={onPress} hitSlop={10} style={({ pressed }) => [{ alignSelf: 'center' }, pressed && { opacity: 0.6 }, style]}>
      <T v="bodyMediumStrong" c={color} style={{ textDecorationLine: 'underline' }}>{label}</T>
    </Pressable>
  );
}

// ---------- Step header: back arrow · 4-segment progress · Skip ----------
export function StepHeader({ step, onBack, onSkip, height = 58 }: { step: number; onBack?: () => void; onSkip?: () => void; height?: number }) {
  return (
    <View style={{ height }}>
      <Pressable accessibilityRole="button" accessibilityLabel="Back" onPress={onBack} hitSlop={12} style={sh.back}>
        <Ico name="arrow-left" size={22} />
      </Pressable>
      <View style={sh.progress} accessibilityRole="progressbar" accessibilityValue={{ min: 0, max: ONB_STEPS, now: step }}>
        {Array.from({ length: ONB_STEPS }, (_, i) => (
          <View key={i} style={[sh.seg, { backgroundColor: i < step ? C.bg.inverse : C.bg.tertiary }]} />
        ))}
      </View>
      <Pressable accessibilityRole="button" onPress={onSkip} hitSlop={10} style={sh.skip}>
        <T v="bodyMediumStrong" c={C.text.secondary} style={{ textDecorationLine: 'underline' }}>Skip</T>
      </Pressable>
    </View>
  );
}
const sh = StyleSheet.create({
  back: { position: 'absolute', left: 24, top: 12 },
  progress: { position: 'absolute', left: 72, top: 22, flexDirection: 'row', gap: 6 },
  seg: { width: 60, height: 4, borderRadius: 2 },
  skip: { position: 'absolute', right: 24, top: 12 },
});

/** Title/XL + Body/Medium secondary block under the step header. */
export function StepTitle({ title, sub, style }: { title: string; sub?: string; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ paddingHorizontal: 24, gap: 8 }, style]}>
      <T v="titleXL" accessibilityRole="header">{title}</T>
      {sub ? <T v="bodyMedium" c={C.text.secondary}>{sub}</T> : null}
    </View>
  );
}

/** Sticky bottom CTA area: button top sits 106pt above the bottom edge (y=768 on a 874 frame). */
export function StepFooter({ children }: { children: React.ReactNode }) {
  const pb = useBottomGap(16);
  return <View style={{ paddingHorizontal: 24, paddingTop: 12, paddingBottom: pb }}>{children}</View>;
}

/** Inside-stroke border overlay (Figma strokes don't move content). */
export function StrokeOverlay({ width, color, radius }: { width: number; color: string; radius: number }) {
  return <View pointerEvents="none" style={[StyleSheet.absoluteFill, { borderWidth: width, borderColor: color, borderRadius: radius }]} />;
}

/** Black check badge used on selected options / tiles. */
export function CheckBadge({ size = 22, icon = 12, style }: { size?: number; icon?: number; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ width: size, height: size, borderRadius: size / 2, backgroundColor: C.bg.inverse, alignItems: 'center', justifyContent: 'center' }, style]}>
      <Ico name="check" size={icon} color={C.icon.inverse} />
    </View>
  );
}

/** 3D render (transparent PNG) multiplied onto its tinted tile, as in Figma. */
export function Render({ k, style }: { k: ImgKey; style: { left: number; top: number; width: number; height: number } }) {
  return <Image source={IMG[k]} resizeMode="contain" style={[{ position: 'absolute' }, style, IS_WEB ? ({ mixBlendMode: 'multiply' } as any) : null]} />;
}

// ---------- Option card (03 What brings you here) ----------
export function OptionCard({ title, sub, tint, imgs, selected, onPress }: { title: string; sub: string; tint: keyof typeof TINT; imgs: [ImgKey, ImgKey]; selected: boolean; onPress: () => void }) {
  return (
    <Pressable accessibilityRole="radio" accessibilityState={{ checked: selected }} accessibilityLabel={title} onPress={onPress} style={({ pressed }) => [oc.card, pressed && { opacity: 0.9 }]}>
      <View style={oc.text}>
        <T v="titleSmall">{title}</T>
        <T v="bodySmall" c={C.text.secondary}>{sub}</T>
      </View>
      <View style={[oc.art, { backgroundColor: TINT[tint] }]}>
        <Render k={imgs[0]} style={{ left: 4, top: 20, width: 76, height: 86 }} />
        <Render k={imgs[1]} style={{ left: 48, top: 40, width: 64, height: 72 }} />
      </View>
      {selected ? <CheckBadge size={24} icon={14} style={{ position: 'absolute', right: 16, top: 16 }} /> : null}
      <StrokeOverlay width={selected ? 2 : 1} color={selected ? C.border.strong : C.border.default} radius={20} />
    </Pressable>
  );
}
const oc = StyleSheet.create({
  card: { height: 128, borderRadius: 20, backgroundColor: C.bg.primary, flexDirection: 'row' },
  text: { flex: 1, paddingLeft: 20, paddingTop: 22, paddingRight: 24, gap: 6 },
  art: { width: 112, height: 112, borderRadius: 16, marginTop: 8, marginRight: 8, overflow: 'hidden' },
});

// ---------- Interest tile (04 Pick interests) ----------
export function InterestTile({ label, img, tint, selected, width = 110, onPress }: { label: string; img?: ImgKey; tint?: keyof typeof TINT; selected?: boolean; width?: number; onPress?: () => void }) {
  const h = Math.round((width * 104) / 110);
  return (
    <Pressable accessibilityRole="checkbox" accessibilityState={{ checked: !!selected }} accessibilityLabel={label} onPress={onPress} style={({ pressed }) => [{ width, gap: 8 }, pressed && { opacity: 0.85 }]}>
      <View style={{ width, height: h, borderRadius: 16, backgroundColor: img && tint ? TINT[tint] : C.bg.primary, alignItems: 'center', justifyContent: 'center' }}>
        {img ? <Render k={img} style={{ left: (width - 80) / 2, top: 6, width: 80, height: 90 }} /> : <Ico name="grid" size={28} color={C.icon.secondary} />}
        {selected ? <CheckBadge style={{ position: 'absolute', right: 6, top: 6 }} /> : null}
        <StrokeOverlay width={selected ? 2 : img ? 0 : 1} color={selected ? C.border.strong : C.border.default} radius={16} />
      </View>
      <T v="bodySmallStrong" style={{ textAlign: 'center' }}>{label}</T>
    </Pressable>
  );
}

// ---------- Phone input (Figma "Input / Phone": Default / Focused / Error) ----------
export const formatPhone = (d: string) => (d.length > 5 ? `${d.slice(0, 5)} ${d.slice(5)}` : d);
export function PhoneInput({ digits, onChange, error, onSubmit, autoFocus }: { digits: string; onChange: (d: string) => void; error?: string | null; onSubmit?: () => void; autoFocus?: boolean }) {
  const [focused, setFocused] = React.useState(false);
  const ref = React.useRef<React.ComponentRef<typeof TextInput>>(null);
  return (
    <View style={{ gap: 8 }}>
      <View style={[pi.field, { borderColor: error ? C.border.error : C.border.default }]}>
        <Pressable accessibilityRole="button" accessibilityLabel="Country / region, India (+91)" style={pi.country}>
          <View>
            <T v="caption" c={C.text.secondary}>Country / region</T>
            <T v="bodyLarge">India (+91)</T>
          </View>
          <Ico name="chevron-down" size={20} />
        </Pressable>
        <View style={{ height: 1, backgroundColor: C.border.default }} />
        <Pressable onPress={() => ref.current?.focus()} style={[pi.phone, focused && !error && pi.phoneFocused]}>
          <T v="caption" c={C.text.secondary}>Phone number</T>
          <TextInput
            ref={ref}
            value={formatPhone(digits)}
            onChangeText={(t) => onChange(t.replace(/\D/g, '').slice(0, 10))}
            onFocus={() => setFocused(true)}
            onBlur={() => setFocused(false)}
            onSubmitEditing={onSubmit}
            autoFocus={autoFocus}
            keyboardType="number-pad"
            inputMode="numeric"
            textContentType="telephoneNumber"
            autoComplete="tel-national"
            returnKeyType="done"
            maxLength={11}
            accessibilityLabel="Phone number"
            selectionColor={C.text.brand}
            style={[type.bodyLarge, pi.input, IS_WEB && ({ outlineStyle: 'none' } as any)]}
          />
        </Pressable>
      </View>
      <T v="caption" c={error ? C.text.error : C.text.secondary}>{error ?? "We'll text you a code to confirm it's you."}</T>
    </View>
  );
}
const pi = StyleSheet.create({
  field: { borderWidth: 1, borderRadius: 12, backgroundColor: C.bg.primary },
  country: { height: 60, paddingHorizontal: 16, paddingVertical: 10, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  phone: { paddingHorizontal: 16, paddingVertical: 10 },
  // Focused: 2pt strong stroke, included in layout (frame grows 60 → 64 and content shifts 2pt)
  phoneFocused: { borderWidth: 2, borderColor: C.border.strong },
  input: { color: C.text.primary, height: 24, padding: 0, margin: 0, fontFamily: F.regular },
});

// ---------- Plain bordered text field (Pincode) ----------
export function BoxField({ label, focused, children, style }: { label: string; focused?: boolean; children: React.ReactNode; style?: StyleProp<ViewStyle> }) {
  return (
    <View style={[{ borderRadius: 12, paddingHorizontal: 17, paddingVertical: 13, gap: 2, backgroundColor: C.bg.primary }, style]}>
      <T v="caption" c={C.text.secondary}>{label}</T>
      {children}
      <StrokeOverlay width={focused ? 2 : 1} color={focused ? C.border.strong : C.border.default} radius={12} />
    </View>
  );
}

export const webNoOutline = Platform.OS === 'web' ? ({ outlineStyle: 'none' } as any) : null;

// ---------- Tiny in-memory onboarding answers (persist across visits within the session) ----------
export type Intent = 'buy' | 'sell' | 'both';
export const onboarding = {
  intent: null as Intent | null,
  interests: ['Phones', 'Watches', 'Cameras', 'Audio'] as string[],
  pincode: '560034',
};

// Shared pieces for the onboarding flow (ported from the HTML prototype
// ios-prototype/VingoPrototype/Prototype/onboarding/flow).
import React, { useEffect, useRef } from 'react';
import { Animated, Easing, Platform, Pressable, StyleProp, StyleSheet, Text, TextStyle, ViewStyle } from 'react-native';
import { F } from '../../theme/tokens';

export const WEB = Platform.OS === 'web';
export const NATIVE = !WEB;

export const OB = {
  bg: '#FFFFFF',
  bgSecondary: '#F2F2F2',
  yellow: '#FFDA2A',
  text: '#1A1A1A',
  text2: '#5E5E5E',
  text3: '#8C8C8C',
  border: '#D1D1D1',
  borderSubtle: '#E8E8E8',
};

// prototype easing: --ease cubic-bezier(.22,1,.36,1), --spring cubic-bezier(.34,1.56,.64,1)
export const EASE = Easing.bezier(0.22, 1, 0.36, 1);
export const SPRING = Easing.bezier(0.34, 1.56, 0.64, 1);

export const T = StyleSheet.create({
  xl: { fontFamily: F.semibold, fontSize: 28, lineHeight: 34, letterSpacing: -0.5, color: OB.text },
  bm: { fontFamily: F.regular, fontSize: 14, lineHeight: 20, color: OB.text },
  bms: { fontFamily: F.semibold, fontSize: 14, lineHeight: 20, color: OB.text },
  bss: { fontFamily: F.semibold, fontSize: 13, lineHeight: 18, color: OB.text },
  cap: { fontFamily: F.regular, fontSize: 12, lineHeight: 16, color: OB.text },
  sec: { color: OB.text2 },
  u: { textDecorationLine: 'underline' },
});

/** Content fades up in sequence on enter: opacity 0 → 1, translateY 16 → 0, delay d*50+140ms. */
export function FadeUp({ d = 0, style, children, from = 16 }: { d?: number; style?: StyleProp<ViewStyle>; children: React.ReactNode; from?: number }) {
  const v = useRef(new Animated.Value(0)).current;
  useEffect(() => {
    const delay = d * 50 + 140;
    Animated.parallel([
      Animated.timing(v, { toValue: 1, duration: 650, delay, easing: EASE, useNativeDriver: NATIVE }),
    ]).start();
  }, []);
  const opacity = v.interpolate({ inputRange: [0, 0.77, 1], outputRange: [0, 1, 1] });
  const translateY = v.interpolate({ inputRange: [0, 1], outputRange: [from, 0] });
  return <Animated.View style={[style, { opacity, transform: [{ translateY }] }]}>{children}</Animated.View>;
}

/** Pill button — press dips to 0.96 like the prototype's press(). */
export function PillButton({ label, onPress, kind = 'yellow', icon, style }: { label: string; onPress?: () => void; kind?: 'yellow' | 'outline'; icon?: React.ReactNode; style?: StyleProp<ViewStyle> }) {
  const s = useRef(new Animated.Value(1)).current;
  const tap = () => {
    Animated.sequence([
      Animated.timing(s, { toValue: 0.96, duration: 90, easing: Easing.out(Easing.quad), useNativeDriver: NATIVE }),
      Animated.timing(s, { toValue: 1, duration: 130, easing: Easing.out(Easing.quad), useNativeDriver: NATIVE }),
    ]).start();
    if (onPress) setTimeout(onPress, 120);
  };
  return (
    <Animated.View style={[{ transform: [{ scale: s }] }, style]}>
      <Pressable onPress={tap} style={[b.btn, kind === 'yellow' ? b.yellow : b.outline]}>
        {icon ? <Animated.View style={b.icon}>{icon}</Animated.View> : null}
        <Text style={b.label as TextStyle}>{label}</Text>
      </Pressable>
    </Animated.View>
  );
}
const b = StyleSheet.create({
  btn: { height: 56, borderRadius: 999, alignItems: 'center', justifyContent: 'center', paddingHorizontal: 28 },
  yellow: { backgroundColor: OB.yellow },
  outline: { backgroundColor: '#fff', borderWidth: 1, borderColor: OB.text },
  icon: { position: 'absolute', left: 22, top: 15 },
  label: { fontFamily: F.semibold, fontSize: 16, lineHeight: 20, color: OB.text },
});

export const ICON = {
  close: `<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1a1a1a" stroke-width="2" stroke-linecap="round"><path d="M6 6l12 12M18 6L6 18"/></svg>`,
  back: `<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#1a1a1a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M19 12H5M11 6l-6 6 6 6"/></svg>`,
  more: `<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#1a1a1a" stroke-width="1.8"><rect x="4" y="4" width="6.5" height="6.5" rx="1.5"/><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.5"/><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.5"/><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.5"/></svg>`,
  check: `<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>`,
  chevron: `<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="#1a1a1a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9l6 6 6-6"/></svg>`,
  apple: `<svg width="24" height="24" viewBox="0 0 24 24"><path fill="#1A1A1A" d="M16.37 12.62c-.02-2.23 1.82-3.3 1.9-3.35-1.04-1.52-2.65-1.72-3.22-1.75-1.37-.14-2.68.81-3.37.81-.7 0-1.77-.79-2.91-.77-1.5.02-2.88.87-3.65 2.21-1.56 2.7-.4 6.7 1.12 8.89.74 1.07 1.62 2.27 2.78 2.23 1.12-.04 1.54-.72 2.89-.72 1.35 0 1.73.72 2.91.7 1.2-.02 1.96-1.09 2.7-2.16.85-1.24 1.2-2.44 1.22-2.5-.03-.01-2.34-.9-2.37-3.59zM14.15 6.07c.62-.75 1.03-1.78.92-2.82-.89.04-1.96.59-2.6 1.34-.57.66-1.07 1.71-.94 2.73.99.08 2-.5 2.62-1.25z"/></svg>`,
  google: `<svg width="24" height="24" viewBox="0 0 48 48"><path fill="#FFC107" d="M43.6 20.5H42V20H24v8h11.3C33.7 32.7 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 13 4 4 13 4 24s9 20 20 20 20-9 20-20c0-1.3-.1-2.4-.4-3.5z"/><path fill="#FF3D00" d="M6.3 14.7l6.6 4.8C14.7 15.1 19 12 24 12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 16.3 4 9.7 8.3 6.3 14.7z"/><path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2C29.2 35.1 26.7 36 24 36c-5.2 0-9.6-3.3-11.3-8l-6.5 5C9.5 39.6 16.2 44 24 44z"/><path fill="#1976D2" d="M43.6 20.5H42V20H24v8h11.3c-.8 2.2-2.2 4.2-4.1 5.6l6.2 5.2C37 39.2 44 34 44 24c0-1.3-.1-2.4-.4-3.5z"/></svg>`,
  email: `<svg width="24" height="24" viewBox="0 0 48 48"><path fill="#4CAF50" d="M45 16.2l-5 2.75-5 4.75V40h7c1.657 0 3-1.343 3-3V16.2z"/><path fill="#1E88E5" d="M3 16.2l3.614 1.71L13 23.7V40H6c-1.657 0-3-1.343-3-3V16.2z"/><path fill="#E53935" d="M35 11.2L24 19.45 13 11.2 12 17l1 6.7 11 8.25 11-8.25 1-6.7z"/><path fill="#C62828" d="M3 12.298V16.2l10 7.5V11.2L9.876 8.859C9.132 8.301 8.228 8 7.298 8 4.924 8 3 9.924 3 12.298z"/><path fill="#FBC02D" d="M45 12.298V16.2l-10 7.5V11.2l3.124-2.341C38.868 8.301 39.772 8 40.702 8 43.076 8 45 9.924 45 12.298z"/></svg>`,
};

export const PHOTO = {
  art: require('../../../assets/onboarding/photos/art.jpg'),
  camera: require('../../../assets/onboarding/photos/camera.jpg'),
  collectibles: require('../../../assets/onboarding/photos/collectibles.jpg'),
  console: require('../../../assets/onboarding/photos/console.jpg'),
  guitar: require('../../../assets/onboarding/photos/guitar.jpg'),
  headphones: require('../../../assets/onboarding/photos/headphones.jpg'),
  kids: require('../../../assets/onboarding/photos/kids.jpg'),
  laptop: require('../../../assets/onboarding/photos/laptop.jpg'),
  morefinds: require('../../../assets/onboarding/photos/morefinds.jpg'),
  pets: require('../../../assets/onboarding/photos/pets.jpg'),
  phone: require('../../../assets/onboarding/photos/phone.jpg'),
  sneakers: require('../../../assets/onboarding/photos/sneakers.jpg'),
  tablets: require('../../../assets/onboarding/photos/tablets.jpg'),
  watch: require('../../../assets/onboarding/photos/watch.jpg'),
} as const;
export type PhotoKey = keyof typeof PHOTO;

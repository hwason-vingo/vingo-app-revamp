// Freebie Friday · share card, refined: Polaroid and Poster on a blurred-photo backdrop with frosted glass.
// No price, no stickers, no handwriting: the card, clean type and the share sheet.
// Figma: Dev handoff, "Share card · Polaroid · light / dark", "Share card · Poster · light / dark" (+ "· story" under each).
import React, { useState } from 'react';
import { Image, Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { BlurView } from 'expo-blur';
import { LinearGradient } from 'expo-linear-gradient';
import { Text } from '../../../components';
import { Icon } from '../../../icons/Icon';
import { ScreenFrame } from '../../../app/chrome';
import { avatars } from '../../../assets/images';
import { fontFamily } from '../../../theme';
import { eventAssets } from '../assets';
import { Rise, Y } from '../bidResult/fx';
import { CardIn, Glyph, Sweep, TARGETS, type GlyphKey } from './ShareCardScreen';

export type GlassKind = 'polaroid' | 'poster';
const PHOTO = eventAssets.dropPhoto;

export function GlassShareScreen({ kind = 'polaroid', dark = false }: { kind?: GlassKind; dark?: boolean }) {
  const [run, setRun] = useState(0);
  const ink = dark ? '#FFFFFF' : Y.ink;
  return (
    <ScreenFrame statusBar={dark ? 'Light' : 'Dark'} background="bgPrimary">
      {/* ambient: the product photo, heavily blurred, under a wash */}
      <Image source={PHOTO} blurRadius={60} resizeMode="cover" style={s.ambient} />
      <LinearGradient colors={dark ? ['rgba(11,11,16,0.55)', 'rgba(11,11,16,0.72)', 'rgba(11,11,16,0.9)'] : ['rgba(255,255,255,0.5)', 'rgba(255,255,255,0.66)', 'rgba(255,255,255,0.86)']}
        locations={[0, 0.55, 1]} style={StyleSheet.absoluteFill} />
      <Pressable key={run} onPress={() => setRun((r) => r + 1)} style={[s.abs, kind === 'polaroid' ? s.polBox : s.posBox]}>
        {kind === 'polaroid' ? <CardIn w={330} h={430} rot={0}><Polaroid dark={dark} /></CardIn> : <CardIn w={340} h={464} rot={0}><Poster dark={dark} /></CardIn>}
      </Pressable>
      <View style={[s.abs, s.topBar]}>
        <Glass dark={dark} style={s.round}><Icon name="close" size={20} color={ink} /></Glass>
        <Text variant="titleSmall" style={{ color: ink }}>Share your win</Text>
        <Glass dark={dark} style={s.round}><Glyph k="dl" c={ink} size={20} /></Glass>
      </View>
      <Rise key={'sheet' + run} delay={650} dy={40} style={[s.abs, s.sheetPos]}>
        <Glass dark={dark} a={dark ? 0.08 : 0.55} style={s.sheet} intensity={50}>
          <View style={s.row}>
            {TARGETS.map(([k, label]) => (
              <View key={k} style={{ width: 64, alignItems: 'center' }}>
                <Target k={k} dark={dark} />
                <Text variant="captionRegular" style={{ color: dark ? 'rgba(255,255,255,0.72)' : Y.ink2, marginTop: 6 }}>{label}</Text>
              </View>
            ))}
          </View>
          <Pressable style={({ pressed }) => [s.btn, pressed && { transform: [{ scale: 0.98 }] }]}>
            <LinearGradient colors={['rgba(255,255,255,0.32)', 'rgba(255,255,255,0)']} locations={[0, 0.6]} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />
            <Text variant="labelButton" style={{ color: Y.ink }}>Share to Story</Text>
          </Pressable>
        </Glass>
      </Rise>
    </ScreenFrame>
  );
}

/** Frosted glass: backdrop blur + white film + hairline. */
function Glass({ dark, a, style, children, intensity = 40 }: { dark: boolean; a?: number; style?: StyleProp<ViewStyle>; children?: React.ReactNode; intensity?: number }) {
  return (
    <View style={[{ overflow: 'hidden', zIndex: 0, borderWidth: 1, borderColor: dark ? 'rgba(255,255,255,0.18)' : 'rgba(255,255,255,0.75)' }, style]}>
      <BlurView intensity={intensity} tint={dark ? 'dark' : 'light'} style={s.under} />
      <View style={[s.under, { backgroundColor: `rgba(255,255,255,${a ?? (dark ? 0.1 : 0.5)})` }]} />
      {children}
    </View>
  );
}
/** Glass on a photo: always light film. */
function PhotoGlass({ style, children, a = 0.2 }: { style?: StyleProp<ViewStyle>; children?: React.ReactNode; a?: number }) {
  return (
    <View style={[{ overflow: 'hidden', zIndex: 0, borderWidth: 1, borderColor: 'rgba(255,255,255,0.4)' }, style]}>
      <BlurView intensity={30} tint="light" style={s.under} />
      <View style={[s.under, { backgroundColor: `rgba(255,255,255,${a})` }]} />
      {children}
    </View>
  );
}

function Target({ k, dark }: { k: GlyphKey; dark: boolean }) {
  const brand = k === 'ig' || k === 'wa';
  const glyph = <View style={{ zIndex: 1 }}><Glyph k={k} c={brand || dark ? '#FFFFFF' : Y.ink} /></View>;
  if (!brand) return <Glass dark={dark} a={dark ? 0.1 : 0.7} style={s.target}>{glyph}</Glass>;
  return (
    <View style={[s.target, k === 'wa' && { backgroundColor: '#25D366' }]}>
      {k === 'ig' && <LinearGradient colors={['#FEDA75', '#FA7E1E', '#D62976', '#7A3FD1']} locations={[0, 0.3, 0.62, 1]} start={{ x: 0.1, y: 1 }} end={{ x: 0.9, y: 0 }} style={StyleSheet.absoluteFill} />}
      {glyph}
    </View>
  );
}

function Logo({ h, c, op }: { h: number; c: string; op?: number }) {
  return <Image source={eventAssets.wordmark} resizeMode="contain" style={{ height: h * 1.35, width: (h * 1.35 * 360) / 107, tintColor: c, opacity: op }} />;
}

/** Glass polaroid over a second, tilted glass print. */
function Polaroid({ dark }: { dark: boolean }) {
  const ink = dark ? '#FFFFFF' : Y.ink;
  return (
    <View style={{ width: 330, height: 430 }}>
      <View style={[s.abs, { left: 196 - 133, top: 196 - 168, transform: [{ rotate: '7deg' }] }]}>
        <Glass dark={dark} a={dark ? 0.08 : 0.32} style={[s.print, { width: 266, height: 336 }, s.printShadow]}>
          <Image source={PHOTO} resizeMode="cover" style={{ position: 'absolute', left: 12, top: 12, width: 242, height: 242, borderRadius: 14, opacity: 0.7 }} />
        </Glass>
      </View>
      <View style={[s.abs, { left: 150 - 140, top: 214 - 176, transform: [{ rotate: '-3deg' }], boxShadow: `0px 24px 50px rgba(0,0,0,${dark ? 0.45 : 0.14})`, borderRadius: 24 } as ViewStyle]}>
        <Glass dark={dark} a={dark ? 0.12 : 0.58} style={[s.print, { width: 280, height: 352 }, !dark && { borderColor: 'rgba(255,255,255,0.95)' }]} intensity={50}>
          <View style={s.polPhoto}>
            <Image source={PHOTO} resizeMode="cover" style={{ width: 256, height: 256 }} />
            <Sweep w={256} h={256} strength={0.3} />
            <PhotoGlass style={[s.chip, { left: 12, top: 12 }]}><Text style={s.chipTx}>Freebie Friday</Text></PhotoGlass>
          </View>
          <Text style={[s.name, { color: ink, left: 18, top: 282 }]}>Hot Wheels Datsun 240Z</Text>
          <Text style={[s.meta, { color: ink, left: 18, top: 307 }]}>Won on Freebie Friday · 11 Dec 2026</Text>
          <View style={{ position: 'absolute', right: 18, top: 290 }}><Logo h={9} c={ink} op={0.85} /></View>
        </Glass>
      </View>
    </View>
  );
}

/** Full-bleed poster on a stack of glass slabs, glass caption inside. */
function Poster({ dark }: { dark: boolean }) {
  return (
    <View style={{ width: 340, height: 464 }}>
      <Glass dark={dark} a={dark ? 0.06 : 0.28} style={[s.abs, { left: 84, top: 32, width: 252, height: 400, borderRadius: 28 }]} />
      <Glass dark={dark} a={dark ? 0.1 : 0.45} style={[s.abs, { left: 46, top: 16, width: 272, height: 432, borderRadius: 30 }]} />
      <View style={[s.poster, { boxShadow: `0px 28px 56px rgba(0,0,0,${dark ? 0.55 : 0.26})` } as ViewStyle]}>
        <Image source={PHOTO} resizeMode="cover" style={{ width: 296, height: 464 }} />
        <LinearGradient colors={['rgba(0,0,0,0.42)', 'rgba(0,0,0,0)']} style={[s.abs, { left: 0, top: 0, width: 296, height: 130 }]} />
        <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.6)']} style={[s.abs, { left: 0, top: 224, width: 296, height: 240 }]} />
        <Sweep w={296} h={464} strength={0.28} />
        <PhotoGlass style={[s.chip, { left: 16, top: 16, paddingLeft: 12 }]}><Logo h={12} c="#FFFFFF" /></PhotoGlass>
        <PhotoGlass style={[s.chip, { right: 16, top: 16 }]}><Text style={s.chipTx}>Freebie Friday</Text></PhotoGlass>
        <PhotoGlass a={0.14} style={s.caption}>
          <Text style={s.eyebrow}>WON ON FREEBIE FRIDAY</Text>
          <Text style={s.capTitle}>Hot Wheels Datsun 240Z</Text>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8, marginTop: 10 }}>
            <Image source={avatars.arjun} style={s.av} />
            <Text style={s.capMeta}>@arjun.r · 11 Dec 2026</Text>
          </View>
        </PhotoGlass>
        <View pointerEvents="none" style={[StyleSheet.absoluteFill, { borderRadius: 32, borderWidth: 1, borderColor: 'rgba(255,255,255,0.18)' }]} />
      </View>
    </View>
  );
}

const RAISED = 'inset 0px 2px 2px rgba(255,255,255,0.6), inset 0px -4px 8px rgba(0,0,0,0.16)';
const s = StyleSheet.create({
  abs: { position: 'absolute' },
  under: { position: 'absolute', left: 0, top: 0, right: 0, bottom: 0, zIndex: -1 },
  ambient: { position: 'absolute', left: -140, top: -52, width: 683, height: 1005 },
  topBar: { left: 20, right: 20, top: 60, height: 40, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  round: { width: 40, height: 40, borderRadius: 20, alignItems: 'center', justifyContent: 'center' },
  polBox: { left: 201 - 165, top: 372 - 215, width: 330, height: 430 },
  posBox: { left: 215 - 170, top: 372 - 232, width: 340, height: 464 },
  sheetPos: { left: 12, right: 12, top: 650 },
  sheet: { height: 188, borderRadius: 32, paddingHorizontal: 16, paddingTop: 18, boxShadow: '0px 12px 40px rgba(0,0,0,0.08)' } as ViewStyle,
  row: { flexDirection: 'row', justifyContent: 'space-between', paddingHorizontal: 0 },
  target: { width: 56, height: 56, borderRadius: 28, alignItems: 'center', justifyContent: 'center', overflow: 'hidden' },
  btn: { marginTop: 20, height: 56, borderRadius: 999, backgroundColor: Y.y500, alignItems: 'center', justifyContent: 'center', overflow: 'hidden', boxShadow: RAISED } as ViewStyle,
  print: { borderRadius: 24 },
  printShadow: { boxShadow: '0px 16px 36px rgba(0,0,0,0.08)' } as ViewStyle,
  polPhoto: { position: 'absolute', left: 12, top: 12, width: 256, height: 256, borderRadius: 16, overflow: 'hidden', borderWidth: 1, borderColor: 'rgba(255,255,255,0.28)' },
  chip: { position: 'absolute', height: 28, paddingHorizontal: 10, borderRadius: 999, alignItems: 'center', justifyContent: 'center' },
  chipTx: { fontFamily: fontFamily.SemiBold, fontSize: 10.5, letterSpacing: 0.2, color: '#FFFFFF', zIndex: 1 },
  name: { position: 'absolute', fontFamily: fontFamily.Bold, fontSize: 16, letterSpacing: -0.16 },
  meta: { position: 'absolute', fontFamily: fontFamily.Medium, fontSize: 11.5, opacity: 0.6 },
  poster: { position: 'absolute', left: 0, top: 0, width: 296, height: 464, borderRadius: 32, overflow: 'hidden', backgroundColor: '#111111' },
  caption: { position: 'absolute', left: 12, right: 12, bottom: 12, height: 106, borderRadius: 22, paddingHorizontal: 16, paddingTop: 14, borderColor: 'rgba(255,255,255,0.28)' },
  eyebrow: { fontFamily: fontFamily.Bold, fontSize: 9.5, letterSpacing: 1.1, color: 'rgba(255,255,255,0.72)' },
  capTitle: { fontFamily: fontFamily.Bold, fontSize: 19, letterSpacing: -0.2, color: '#FFFFFF', marginTop: 4 },
  capMeta: { fontFamily: fontFamily.Medium, fontSize: 11.5, color: 'rgba(255,255,255,0.82)' },
  av: { width: 22, height: 22, borderRadius: 11, borderWidth: 1.5, borderColor: 'rgba(255,255,255,0.9)' },
});

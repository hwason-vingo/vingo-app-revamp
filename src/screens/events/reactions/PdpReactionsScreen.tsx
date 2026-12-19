// Figma Dev handoff - Final Events: Bid flow · 03 PDP (1553:30270) · 05 Reactions (1553:30914) · 06 Reaction · float (1553:31251).
// Tap the 🔥 button → emoji picker. Tap an emoji → one small emoji floats up from the button. Tap as fast as you like.
import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, Platform, Pressable, StyleSheet, View } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import * as Haptics from 'expo-haptics';
import { Text } from '../../../components';
import { Icon } from '../../../icons/Icon';
import { ScreenFrame } from '../../../app/chrome';
import { shadow } from '../../../theme';
import { eventAssets } from '../assets';
import { ReactionLayer, type ReactionLayerHandle } from './ReactionLayer';
import { REACTION, REACTIONS, reactionImage, type ReactionKind } from './motion';

const ND = Platform.OS !== 'web';
const PHOTO_H = 400;
const BTN = 48;
const BTN_X = 338;
const BTN_Y = 376;
const PICKER_W = 240;
const YELLOW = '#FFDA2A';
const INK = '#1A1A1A';
const MUTED = '#5E5E5E';
const LINE = '#D1D1D1';

export function PdpReactionsScreen() {
  const layer = useRef<ReactionLayerHandle>(null);
  const [open, setOpen] = useState(false);
  const pick = useRef(new Animated.Value(0)).current;
  const press = useRef(new Animated.Value(1)).current;
  const idle = useRef<ReturnType<typeof setTimeout>>(undefined);

  const show = useCallback((v: boolean) => {
    setOpen(v);
    Animated.timing(pick, { toValue: v ? 1 : 0, duration: v ? 180 : 140, easing: v ? Easing.out(Easing.cubic) : Easing.in(Easing.quad), useNativeDriver: ND }).start();
  }, [pick]);
  const armIdle = useCallback(() => {
    clearTimeout(idle.current);
    idle.current = setTimeout(() => show(false), REACTION.pickerIdle);
  }, [show]);
  useEffect(() => () => clearTimeout(idle.current), []);

  const bump = () => {
    press.setValue(0.9);
    Animated.spring(press, { toValue: 1, friction: 4, tension: 260, useNativeDriver: ND }).start();
  };
  const toggle = () => {
    bump();
    if (open) { clearTimeout(idle.current); show(false); } else { show(true); armIdle(); }
  };
  const react = (k: ReactionKind) => {
    if (ND) Haptics.selectionAsync().catch(() => {});
    layer.current?.spawn(k);
    armIdle();
  };

  const wash = pick.interpolate({ inputRange: [0, 1], outputRange: [0, 0.62] });

  return (
    <ScreenFrame statusBar="Dark">
      {/* ---------- page (03 PDP) ---------- */}
      <Image source={eventAssets.dropPhoto} resizeMode="cover" style={s.photo} />
      <View style={[s.abs, { left: 16, top: 54 }]}><Round icon="arrow-left" /></View>
      <View style={[s.abs, { left: 302, top: 54 }]}><Round icon="share" /></View>
      <View style={[s.abs, { left: 350, top: 54 }]}><Round icon="heart" /></View>

      <View style={[s.abs, s.content]}>
        <View style={s.row6}>
          {['New', 'Sealed'].map((c) => <View key={c} style={s.chip}><Text variant="captionStrong" style={{ color: INK }}>{c}</Text></View>)}
        </View>
        <Text variant="captionRegular" style={{ color: MUTED, marginTop: 16 }}>Collectibles  ›  Hot Wheels & Die-cast</Text>
        <Text variant="titleLarge" style={{ color: INK, marginTop: 4 }}>Hot Wheels Datsun 240Z</Text>

        <View style={[s.between, { marginTop: 16 }]}>
          <View>
            <Text variant="titleMedium" style={{ color: INK }}>92 bids placed</Text>
            <Text variant="captionRegular" style={{ color: MUTED, marginTop: 2 }}>Malcolm is leading at ₹816</Text>
          </View>
          <View style={[s.live, { backgroundColor: '#FFC9C3' }]}>
            <View style={s.liveDot} />
            <Text variant="captionStrong" style={{ color: INK }}>Live</Text>
          </View>
        </View>

        <View style={[s.between, { marginTop: 14 }]}>
          <View style={s.row12}>
            <View>
              <LinearGradient colors={['#BDD6FF', '#8CA8FF']} style={s.avatar}><Text variant="bodySmallStrong" style={{ color: INK }}>M</Text></LinearGradient>
              <View style={s.crown}><Icon name="trophy" size={11} color={INK} /></View>
            </View>
            <View>
              <Text variant="bodyMediumStrong" style={{ color: INK }}>Malcolm</Text>
              <Text variant="captionRegular" style={{ color: MUTED, marginTop: 2 }}>On the throne · held 2m</Text>
            </View>
          </View>
          <View style={{ alignItems: 'flex-end' }}>
            <Text variant="titleLarge" style={{ color: INK }}>₹816</Text>
            <Text variant="captionRegular" style={{ color: MUTED }}>started at ₹1</Text>
          </View>
        </View>
        <View style={s.divider} />
        {[['2', 'U', 'Uday', '₹806', ['#BDF0D6', '#80D9B8']], ['3', 'KN', 'Kavya Nair', '₹790', ['#FFC9DB', '#F599C4']]].map(([n, ini, name, amt, g]) => (
          <View key={name as string} style={[s.between, { height: 38, marginBottom: 12 }]}>
            <View style={s.row12}>
              <Text variant="bodySmallStrong" style={{ color: '#8C8C8C', width: 18 }}>{n as string}</Text>
              <LinearGradient colors={g as [string, string]} style={s.avatarSm}><Text variant="captionStrong" style={{ color: INK }}>{ini as string}</Text></LinearGradient>
              <Text variant="bodySmallStrong" style={{ color: INK }}>{name as string}</Text>
            </View>
            <Text variant="bodySmallStrong" style={{ color: MUTED }}>{amt as string}</Text>
          </View>
        ))}
      </View>

      <LinearGradient
        pointerEvents="none"
        colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.35)', 'rgba(255,255,255,0.7)', 'rgba(255,255,255,0.92)', '#FFFFFF', '#FFFFFF']}
        locations={[0, 0.15, 0.3, 0.42, 0.55, 1]}
        style={[s.abs, { left: 0, right: 0, top: 649, height: 225 }]}
      />

      <View style={[s.abs, s.clock, shadow('floating')]}>
        <View style={s.clockFace}>
          <Text variant="bodySmallStrong" style={{ color: INK, fontSize: 14 }}>1:27</Text>
          <Text variant="labelTab" style={{ color: INK, opacity: 0.7, fontSize: 9 }}>HRS</Text>
        </View>
      </View>

      <View style={[s.abs, s.status, shadow('card')]}>
        <Image source={eventAssets.gavel} style={{ width: 28, height: 28 }} />
        <Text variant="bodySmallStrong" style={{ color: INK }}>Bid ₹836 to take #1</Text>
      </View>
      <View style={[s.abs, s.bar]}>
        <View style={[s.custom, shadow('floating')]}>
          <Icon name="sliders" size={20} color={INK} />
          <Text variant="labelButton" style={{ color: INK }}>Custom</Text>
        </View>
        <View style={[s.slide, shadow('floating')]}>
          <LinearGradient colors={['rgba(255,255,255,0.32)', 'rgba(255,255,255,0)']} locations={[0, 0.6]} style={StyleSheet.absoluteFill} />
          <View style={s.knob}><Icon name="arrow-right" size={20} color={INK} /></View>
          <Text variant="labelButton" style={{ color: INK, marginLeft: 16 }}>Slide to bid ₹836</Text>
        </View>
      </View>

      {/* ---------- reactions (05 picker + 06 float) ---------- */}
      <Animated.View pointerEvents={open ? 'auto' : 'none'} style={[StyleSheet.absoluteFill, { backgroundColor: '#FFFFFF', opacity: wash }]}>
        <Pressable style={StyleSheet.absoluteFill} onPress={() => { clearTimeout(idle.current); show(false); }} />
      </Animated.View>

      <Animated.View
        pointerEvents={open ? 'auto' : 'none'}
        style={[s.abs, s.picker, shadow('floating'), {
          opacity: pick,
          transform: [{ translateX: PICKER_W / 2 }, { scale: pick.interpolate({ inputRange: [0, 1], outputRange: [0.88, 1] }) }, { translateX: -PICKER_W / 2 }],
        }]}
      >
        {REACTIONS.map((r) => <PickerEmoji key={r.kind} kind={r.kind} label={r.label} onPress={react} />)}
      </Animated.View>

      <Animated.View style={[s.abs, { left: BTN_X, top: BTN_Y, transform: [{ scale: press }] }]}>
        <Pressable testID="reaction-button" accessibilityLabel={open ? 'Close reactions' : 'React'} onPress={toggle} style={[s.reactBtn, shadow('floating')]}>
          <Animated.Image source={reactionImage('fire')} style={[s.btnEmoji, { opacity: pick.interpolate({ inputRange: [0, 1], outputRange: [1, 0] }) }]} />
          <Animated.View style={[StyleSheet.absoluteFill, s.center, { opacity: pick }]}><Icon name="close" size={20} color={INK} /></Animated.View>
        </Pressable>
      </Animated.View>

      <ReactionLayer ref={layer} origin={{ x: BTN_X + BTN / 2, y: BTN_Y }} ambient />
    </ScreenFrame>
  );

}

function Round({ icon }: { icon: 'arrow-left' | 'share' | 'heart' }) {
  return <View style={s.round}><Icon name={icon} size={18} color={INK} /></View>;
}

function PickerEmoji({ kind, label, onPress }: { kind: ReactionKind; label: string; onPress: (k: ReactionKind) => void }) {
  const sc = useRef(new Animated.Value(1)).current;
  return (
    <Pressable
      testID={`react-${kind}`} accessibilityLabel={label} hitSlop={4}
      onPress={() => {
        sc.setValue(1.25);
        Animated.spring(sc, { toValue: 1, friction: 5, tension: 220, useNativeDriver: ND }).start();
        onPress(kind);
      }}
      style={s.pickCell}
    >
      <Animated.Image source={reactionImage(kind)} style={{ width: 26, height: 26, transform: [{ scale: sc }] }} />
    </Pressable>
  );
}

const s = StyleSheet.create({
  abs: { position: 'absolute' },
  center: { alignItems: 'center', justifyContent: 'center' },
  photo: { position: 'absolute', left: 0, top: 0, width: 402, height: PHOTO_H },
  round: { width: 40, height: 40, borderRadius: 20, backgroundColor: '#F2F2F2', alignItems: 'center', justifyContent: 'center' },
  content: { left: 20, right: 20, top: PHOTO_H + 30 },
  row6: { flexDirection: 'row', gap: 6 },
  row12: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  between: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  chip: { height: 27, paddingHorizontal: 11, borderRadius: 999, borderWidth: 1, borderColor: LINE, justifyContent: 'center' },
  live: { height: 27, paddingHorizontal: 10, borderRadius: 999, flexDirection: 'row', alignItems: 'center', gap: 6 },
  liveDot: { width: 7, height: 7, borderRadius: 4, backgroundColor: '#FF4C36' },
  avatar: { width: 56, height: 56, borderRadius: 28, alignItems: 'center', justifyContent: 'center' },
  avatarSm: { width: 34, height: 34, borderRadius: 17, alignItems: 'center', justifyContent: 'center' },
  crown: { position: 'absolute', left: 38, top: 38, width: 22, height: 22, borderRadius: 11, backgroundColor: YELLOW, borderWidth: 2, borderColor: '#FFFFFF', alignItems: 'center', justifyContent: 'center' },
  divider: { height: 1, backgroundColor: LINE, marginTop: 14, marginBottom: 14 },
  clock: { left: 326, top: 679, width: 60, height: 60, borderRadius: 30, backgroundColor: '#0ACE82', alignItems: 'center', justifyContent: 'center' },
  clockFace: { width: 50, height: 50, borderRadius: 25, backgroundColor: 'rgba(255,255,255,0.95)', alignItems: 'center', justifyContent: 'center' },
  status: { left: 16, top: 749, width: 370, height: 36, borderRadius: 999, backgroundColor: '#FFFFFF', flexDirection: 'row', alignItems: 'center', gap: 8, paddingLeft: 4 },
  bar: { left: 16, top: 795, width: 370, height: 60, flexDirection: 'row', gap: 10 },
  custom: { width: 117, height: 60, borderRadius: 30, backgroundColor: '#FFFFFF', flexDirection: 'row', alignItems: 'center', gap: 8, paddingLeft: 14 },
  slide: { flex: 1, height: 60, borderRadius: 999, backgroundColor: YELLOW, flexDirection: 'row', alignItems: 'center', overflow: 'hidden' },
  knob: { marginLeft: 4, width: 52, height: 52, borderRadius: 26, backgroundColor: '#FFFFFF', alignItems: 'center', justifyContent: 'center' },
  picker: { left: BTN_X - 8 - PICKER_W, top: BTN_Y, width: PICKER_W, height: BTN, borderRadius: 24, backgroundColor: '#FFFFFF', flexDirection: 'row', alignItems: 'center', justifyContent: 'space-evenly', paddingHorizontal: 4 },
  pickCell: { width: 40, height: 40, alignItems: 'center', justifyContent: 'center' },
  reactBtn: { width: BTN, height: BTN, borderRadius: BTN / 2, backgroundColor: '#FFFFFF', borderWidth: 1, borderColor: LINE, alignItems: 'center', justifyContent: 'center' },
  btnEmoji: { width: 24, height: 24 },
});

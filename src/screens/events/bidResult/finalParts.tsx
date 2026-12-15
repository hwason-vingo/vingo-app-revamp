// Final end-of-bid flow pieces: slide-to-pay (won) and the "Still want one?" rail of similar listings (lost).
// Figma: Dev handoff, "End of bid · Final · won / lost".
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, PanResponder, Pressable, ScrollView, StyleSheet, View, type ImageSourcePropType, type ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import Svg, { Path } from 'react-native-svg';
import { Text } from '../../../components';
import { Icon } from '../../../icons/Icon';
import { fontFamily } from '../../../theme';
import { eventAssets } from '../assets';
import { useNav } from '../../../app/nav';
import { ND, Y, useLoop } from './fx';

const TRACK = 362;
const KNOB = 48;
const PAD = 4;
const TRAVEL = TRACK - PAD * 2 - KNOB;

/** Yellow raised track with a white knob: drag right to pay. Springs back if released early. */
export function SlideToPay({ label }: { label: string }) {
  const x = useRef(new Animated.Value(0)).current;
  const nudge = useRef(new Animated.Value(0)).current;
  const [done, setDone] = useState(false);
  const touched = useRef(false);

  // idle hint: the knob leans right every few seconds until the first touch
  useEffect(() => {
    const loop = Animated.loop(Animated.sequence([
      Animated.delay(1400),
      Animated.timing(nudge, { toValue: 14, duration: 260, easing: Easing.out(Easing.cubic), useNativeDriver: ND }),
      Animated.spring(nudge, { toValue: 0, friction: 4, tension: 140, useNativeDriver: ND }),
    ]));
    const t = setTimeout(() => !touched.current && loop.start(), 1200);
    return () => { clearTimeout(t); loop.stop(); };
  }, [nudge]);

  const pan = useRef(PanResponder.create({
    onStartShouldSetPanResponder: () => true,
    onMoveShouldSetPanResponder: () => true,
    onPanResponderGrant: () => { touched.current = true; nudge.stopAnimation(); nudge.setValue(0); },
    onPanResponderMove: (_, g) => x.setValue(Math.max(0, Math.min(TRAVEL, g.dx))),
    onPanResponderRelease: (_, g) => {
      if (g.dx > TRAVEL * 0.78) {
        Animated.timing(x, { toValue: TRAVEL, duration: 160, useNativeDriver: ND }).start(() => {
          setDone(true);
          setTimeout(() => { setDone(false); Animated.spring(x, { toValue: 0, friction: 7, useNativeDriver: ND }).start(); }, 1800);
        });
      } else {
        Animated.spring(x, { toValue: 0, friction: 6, tension: 90, useNativeDriver: ND }).start();
      }
    },
  })).current;

  const tx = Animated.add(x, nudge);
  const fade = x.interpolate({ inputRange: [0, TRAVEL * 0.6], outputRange: [1, 0], extrapolate: 'clamp' });
  const fill = x.interpolate({ inputRange: [0, TRAVEL], outputRange: [0, 1], extrapolate: 'clamp' });
  const wave = useLoop(1600, 900);
  return (
    <View style={s.track}>
      <LinearGradient colors={['rgba(255,255,255,0.32)', 'rgba(255,255,255,0)']} locations={[0, 0.6]} style={[StyleSheet.absoluteFill, { borderRadius: 999 }]} />
      {/* the travelled part darkens slightly so the progress reads */}
      <Animated.View pointerEvents="none" style={[s.trail, { opacity: fill }]} />
      <Animated.View pointerEvents="none" style={[s.labelWrap, { opacity: done ? 0 : fade }]}>
        <Text variant="labelButton" style={{ color: Y.ink }}>{label}</Text>
      </Animated.View>
      {done && (
        <View pointerEvents="none" style={[s.labelWrap, { paddingLeft: 0, paddingRight: KNOB }]}>
          <Text variant="labelButton" style={{ color: Y.ink }}>Opening payment…</Text>
        </View>
      )}
      <Animated.View pointerEvents="none" style={[s.chevrons, { opacity: fade }]}>
        {[0, 1, 2].map((i) => (
          <Animated.View key={i} style={{ opacity: wave.interpolate({ inputRange: [0, (i + 1) / 4, (i + 2) / 4, 1], outputRange: [0.2 + i * 0.2, 1, 0.2 + i * 0.2, 0.2 + i * 0.2], extrapolate: 'clamp' }) }}>
            <Svg width={10} height={14} viewBox="0 0 10 14"><Path d="M2.5 2L7.5 7L2.5 12" stroke={Y.ink} strokeWidth={2} strokeLinecap="round" strokeLinejoin="round" fill="none" /></Svg>
          </Animated.View>
        ))}
      </Animated.View>
      <Animated.View {...pan.panHandlers} style={[s.knob, { transform: [{ translateX: tx }] }]}>
        <Icon name={done ? 'check' : 'arrow-right'} size={20} color={Y.ink} />
      </Animated.View>
    </View>
  );
}

type Similar = { img: ImageSourcePropType; name: string; meta: string; price: string };
const SIMILAR: Similar[] = [
  { img: eventAssets.similarSupra, name: 'Supra Turbo ’89', meta: 'Sealed · 1:64', price: '₹640' },
  { img: eventAssets.similarLaurel, name: 'Laurel 2000SGX', meta: 'Loose · 1:64', price: '₹720' },
  { img: eventAssets.similar911, name: '911 S ’69', meta: 'Loose · 1:64', price: '₹890' },
];

/** Listings that are available to buy now, for people who still want the car. */
export function SimilarRail() {
  const nav = useNav();
  return (
    <View>
      <View style={s.railHead}>
        <Text style={s.railTitle}>Still want one?</Text>
        <Pressable hitSlop={8} onPress={() => nav.go('similar-listings')}><Text style={s.seeAll}>See all</Text></Pressable>
      </View>
      <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ paddingHorizontal: 20, gap: 10, paddingBottom: 14 }} style={{ marginTop: 10, marginBottom: -14 }}>
        {SIMILAR.map((it) => (
          <Pressable key={it.name} onPress={() => nav.go('product')} style={({ pressed }) => [s.item, pressed && { transform: [{ scale: 0.98 }] }]}>
            <Image source={it.img} resizeMode="cover" style={s.itemImg} />
            <View style={{ flex: 1 }}>
              <Text numberOfLines={1} style={s.itemName}>{it.name}</Text>
              <Text style={s.itemMeta}>{it.meta}</Text>
              <Text style={s.itemPrice}>{it.price}</Text>
            </View>
          </Pressable>
        ))}
      </ScrollView>
    </View>
  );
}

const s = StyleSheet.create({
  track: { width: TRACK, height: 56, borderRadius: 999, backgroundColor: Y.y500, overflow: 'hidden', justifyContent: 'center',
    boxShadow: 'inset 0px 2px 2px rgba(255,255,255,0.6), inset 0px -4px 8px rgba(0,0,0,0.16), inset 0px 2px 6px rgba(140,102,0,0.22)' } as ViewStyle,
  trail: { position: 'absolute', left: 0, top: 0, bottom: 0, width: TRACK, backgroundColor: 'rgba(153,116,0,0.12)' },
  labelWrap: { ...StyleSheet.absoluteFill, alignItems: 'center', justifyContent: 'center', paddingLeft: KNOB, paddingRight: 12 },
  chevrons: { position: 'absolute', right: 18, top: 21, flexDirection: 'row', gap: 2 },
  knob: { position: 'absolute', left: PAD, top: PAD, width: KNOB, height: KNOB, borderRadius: KNOB / 2, backgroundColor: '#FFFFFF', alignItems: 'center', justifyContent: 'center',
    boxShadow: '0px 3px 10px rgba(115,77,0,0.28), inset 0px 1px 1px #FFFFFF, inset 0px -2px 3px rgba(0,0,0,0.08)' } as ViewStyle,
  railHead: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingHorizontal: 20 },
  railTitle: { fontFamily: fontFamily.Bold, fontSize: 16, lineHeight: 20, color: Y.ink },
  seeAll: { fontFamily: fontFamily.Bold, fontSize: 13, lineHeight: 18, color: 'rgba(26,26,26,0.6)' },
  item: { width: 200, height: 80, borderRadius: 18, padding: 10, flexDirection: 'row', alignItems: 'center', gap: 10, backgroundColor: 'rgba(255,255,255,0.78)',
    borderWidth: 1, borderColor: 'rgba(255,255,255,0.95)', boxShadow: '0px 6px 20px rgba(140,38,26,0.08)' } as ViewStyle,
  itemImg: { width: 60, height: 60, borderRadius: 12, backgroundColor: '#F1EEEA' },
  itemName: { fontFamily: fontFamily.SemiBold, fontSize: 13, lineHeight: 17, color: Y.ink },
  itemMeta: { fontFamily: fontFamily.Medium, fontSize: 11, lineHeight: 15, color: Y.ink2, marginTop: 1 },
  itemPrice: { fontFamily: fontFamily.Bold, fontSize: 14, lineHeight: 18, color: Y.ink, marginTop: 2 },
});

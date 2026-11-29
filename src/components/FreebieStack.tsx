// Freebie Fridays page — Figma: Events → "Freebie · Stack". A deck of live ₹1-start auctions;
// swipe (or tap the arrow area) to send the front card to the back.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, PanResponder, Platform, Pressable, StyleSheet, Text, View, ViewStyle } from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { router } from 'expo-router';
import { Icon } from './Icon';
import { IMG } from '../data/images';
import { F } from '../theme/tokens';

const WEB = Platform.OS === 'web';
const NATIVE = !WEB;

type Drop = { key: string; img: any; title: string; meta: string; tag: string; secs: number; bidders: string; bid: string; next: string };
const DROPS: Drop[] = [
  { key: 'phone', img: require('../../assets/img/ev-phone.jpg'), title: 'iPhone 15 Pro, 256 GB', meta: 'Like new · Indiranagar · new ₹1,34,900', tag: 'Phones', secs: 161, bidders: '214 bidding', bid: '₹347', next: '₹352' },
  { key: 'watch', img: require('../../assets/img/ev-watch.jpg'), title: 'Steel automatic, green dial', meta: 'Excellent · Koramangala · new ₹72,000', tag: 'Watches', secs: 300, bidders: 'Be the first', bid: '₹1', next: '₹1' },
  { key: 'camera', img: require('../../assets/img/ev-camera.jpg'), title: 'Mirrorless body + 24-70', meta: 'Good · Indiranagar · new ₹1,10,000', tag: 'Cameras', secs: 300, bidders: 'Be the first', bid: '₹1', next: '₹1' },
  { key: 'console', img: require('../../assets/img/ev-console.jpg'), title: 'Console, 2 controllers', meta: 'Like new · HSR Layout · new ₹54,990', tag: 'Gaming', secs: 300, bidders: 'Be the first', bid: '₹1', next: '₹1' },
];
// depth slots from Figma (front → back): x inset, y offset, width, opacity
const SLOTS = [
  { x: 30, y: 30, w: 342, o: 1 },
  { x: 42, y: 20, w: 318, o: 0.9 },
  { x: 54, y: 10, w: 294, o: 0.75 },
  { x: 66, y: 0, w: 270, o: 0.55 },
];
const H = 446;

function useClock(start: number) {
  const [s, setS] = useState(start);
  useEffect(() => { const id = setInterval(() => setS((x) => (x > 0 ? x - 1 : 0)), 1000); return () => clearInterval(id); }, []);
  return `${Math.floor(s / 60)}m ${String(s % 60).padStart(2, '0')}s`;
}

export function FreebieStack() {
  const [order, setOrder] = useState([0, 1, 2, 3]);
  const drag = useRef(new Animated.Value(0)).current;
  const shift = useRef(new Animated.Value(0)).current; // 0→1 while the deck moves up one slot
  const busy = useRef(false);

  const advance = (dir: 1 | -1) => {
    if (busy.current) return; busy.current = true;
    Animated.parallel([
      Animated.timing(drag, { toValue: dir * -460, duration: 320, easing: Easing.in(Easing.cubic), useNativeDriver: NATIVE }),
      Animated.timing(shift, { toValue: 1, duration: 380, easing: Easing.bezier(0.2, 0.8, 0.2, 1), useNativeDriver: false }),
    ]).start(() => {
      setOrder((o) => [...o.slice(1), o[0]]);
      drag.setValue(0); shift.setValue(0); busy.current = false;
    });
  };
  const pan = useRef(PanResponder.create({
    onMoveShouldSetPanResponder: (_, g) => Math.abs(g.dx) > 8 && Math.abs(g.dx) > Math.abs(g.dy),
    onPanResponderMove: (_, g) => drag.setValue(g.dx),
    onPanResponderRelease: (_, g) => {
      if (Math.abs(g.dx) > 90) advance(g.dx < 0 ? 1 : -1);
      else Animated.spring(drag, { toValue: 0, useNativeDriver: NATIVE, bounciness: 8 }).start();
    },
  })).current;

  return (
    <View style={{ height: 30 + H + 24, marginTop: -44 }}>
      {/* soft coloured glow from the front photo */}
      <Image source={DROPS[order[0]].img} blurRadius={40} style={[s.glow, WEB && ({ filter: 'blur(40px)' } as any)]} />
      {[...order].reverse().map((idx, rev) => {
        const slot = order.length - 1 - rev; // 0 = front
        const from = SLOTS[slot], to = SLOTS[Math.max(0, slot - 1)];
        const lerp = (a: number, b: number) => shift.interpolate({ inputRange: [0, 1], outputRange: [a, b] });
        const front = slot === 0;
        return (
          <Animated.View
            key={DROPS[idx].key}
            {...(front ? pan.panHandlers : {})}
            style={[
              s.card,
              front ? s.cardShadow : null,
              { left: front ? from.x : lerp(from.x, to.x), top: front ? from.y : lerp(from.y, to.y), width: front ? from.w : lerp(from.w, to.w), opacity: front ? 1 : lerp(from.o, to.o) },
              front ? { transform: [{ translateX: drag }, { rotate: drag.interpolate({ inputRange: [-400, 0, 400], outputRange: ['-12deg', '0deg', '12deg'] }) }] } : null,
            ]}
          >
            <DropCard d={DROPS[idx]} live={front} onBid={() => advance(1)} />
          </Animated.View>
        );
      })}
    </View>
  );
}

function DropCard({ d, live, onBid }: { d: Drop; live: boolean; onBid: () => void }) {
  const clock = useClock(d.secs);
  return (
    <View style={{ flex: 1 }}>
      <View style={[StyleSheet.absoluteFill, { alignItems: 'center' }]}>
        {/* fixed size: react-native-web replaces % sizes with the intrinsic size */}
        <Image source={d.img} style={{ width: 342, height: H }} resizeMode="cover" />
      </View>
      <LinearGradient colors={['rgba(0,0,0,0)', 'rgba(0,0,0,0.35)', 'rgba(0,0,0,0.82)']} locations={[0, 0.35, 1]} style={[StyleSheet.absoluteFill, { top: 146 }]} />
      <View style={s.tags}>
        <View style={s.tag}><Icon name="live-dot" size={10} color="#ff4c36" /><Text style={s.tagText}>{live ? clock : d.secs >= 300 ? '5m 00s' : clock}</Text></View>
        <View style={s.tag}><Text style={s.tagText}>{d.tag}</Text></View>
      </View>
      <View style={s.save}><Icon name="heart" size={18} color="#1a1a1a" /></View>
      <View style={s.info}>
        <View style={{ gap: 2 }}>
          <Text style={s.title} numberOfLines={1}>{d.title}</Text>
          <Text style={s.meta} numberOfLines={1}>{d.meta}</Text>
        </View>
        <View style={s.divider} />
        <View style={s.bidRow}>
          <View style={{ flexDirection: 'row', alignItems: 'center', gap: 8 }}>
            <View style={{ flexDirection: 'row' }}>
              {(['priya', 'kabir', 'meera'] as const).map((a, i) => <Image key={a} source={IMG[a]} style={[s.avatar, { marginLeft: i ? -8 : 0 }]} />)}
            </View>
            <Text style={s.bidders}>{d.bidders}</Text>
          </View>
          <View style={{ alignItems: 'flex-end' }}>
            <Text style={s.cur}>Current bid</Text>
            <Text style={s.bid}>{d.bid}</Text>
          </View>
        </View>
        <Pressable onPress={onBid} style={({ pressed }) => [s.bidBtn, pressed && { transform: [{ scale: 0.98 }] }]}>
          <Text style={s.bidBtnText}>Bid {d.next}</Text>
        </Pressable>
      </View>
    </View>
  );
}

const s = StyleSheet.create({
  glow: { position: 'absolute', left: 60, top: 120, width: 282, height: 330, opacity: 0.55, borderRadius: 60 },
  card: { position: 'absolute', height: H, borderRadius: 28, overflow: 'hidden', backgroundColor: '#f2f2f2' },
  cardShadow: WEB ? ({ boxShadow: '0 4px 12px rgba(0,0,0,0.10), 0 12px 40px rgba(0,0,0,0.16)' } as ViewStyle) : { shadowColor: '#000', shadowOpacity: 0.2, shadowRadius: 20, shadowOffset: { width: 0, height: 12 }, elevation: 10 },
  tags: { position: 'absolute', left: 16, top: 16, gap: 6, alignItems: 'flex-start' },
  tag: { flexDirection: 'row', alignItems: 'center', gap: 6, backgroundColor: '#1a1a1a', borderRadius: 999, paddingVertical: 5, paddingHorizontal: 10 },
  tagText: { fontFamily: F.bold, fontSize: 12, lineHeight: 17, color: '#fff' },
  save: { position: 'absolute', right: 16, top: 16, width: 34, height: 34, borderRadius: 17, backgroundColor: 'rgba(255,255,255,0.72)', alignItems: 'center', justifyContent: 'center' },
  info: { position: 'absolute', left: 18, right: 18, top: 257, gap: 14 },
  title: { fontFamily: F.semibold, fontSize: 18, lineHeight: 22, color: '#fff' },
  meta: { fontFamily: F.medium, fontSize: 12, lineHeight: 17, color: 'rgba(255,255,255,0.8)' },
  divider: { height: 1, backgroundColor: 'rgba(255,255,255,0.5)' },
  bidRow: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center', height: 39 },
  avatar: { width: 24, height: 24, borderRadius: 12, borderWidth: 1.5, borderColor: '#fff' },
  bidders: { fontFamily: F.bold, fontSize: 12, lineHeight: 17, color: '#fff' },
  cur: { fontFamily: F.medium, fontSize: 12, lineHeight: 17, color: 'rgba(255,255,255,0.75)' },
  bid: { fontFamily: F.bold, fontSize: 18, lineHeight: 22, color: '#fff' },
  bidBtn: { height: 48, borderRadius: 999, backgroundColor: '#fff', alignItems: 'center', justifyContent: 'center' },
  bidBtnText: { fontFamily: F.semibold, fontSize: 16, lineHeight: 20, color: '#1a1a1a' },
});

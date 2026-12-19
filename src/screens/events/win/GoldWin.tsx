// "You bagged it!" — shown after the winner has paid. A face-down gold card charges up on white, flips over in a
// burst that floods the screen gold, then the result lands and the page settles into Figma frame 1690:1363
// (Dev handoff, "End of bid · Final · won · Bagged it"). One clock (`t`, in ms) drives the entrance; timings are in
// section 06 · "You bagged it · motion spec". Ported from the vingo-gold-win prototype: the countdown chip is now the
// paid chip (the shield does the jump the clock did) and the slider is now "Share your victory".
import React, { useEffect, useMemo, useRef, useState } from 'react';
import { AccessibilityInfo, Animated, Easing, Image, Platform, Pressable, Share, StyleSheet, Text as RNText, View, type ImageSourcePropType, type ViewStyle } from 'react-native';
import Svg, { Circle, Defs, LinearGradient as SvgGradient, Path, Stop } from 'react-native-svg';
import { LinearGradient } from 'expo-linear-gradient';
import * as Haptics from 'expo-haptics';
import { Icon } from '../../../icons/Icon';
import { fontFamily } from '../../../theme';
import { Chips, during, END, kf, Rays, READY_AT, turn, type Key } from './motion';
import { GlossButton, GoldPill, rupees, WIN } from './shared';
import { VingoLogo } from './VingoLogo';

export type Win = {
  name: string; // full item name, up to two lines on the card
  photo: ImageSourcePropType; // portrait, about 5:7; the bottom 40% sits under the text
  seller: string;
  bids: number; // every bid placed
  outbid: number; // how many other bidders lost
  ended: string; // e.g. '8:15 PM'
};

const NATIVE = Platform.OS !== 'web';
const INK = WIN.ink;
const GOLD = '#D0A040';
const FOIL = ['#FDF3C6', '#F2D778', GOLD, '#F5DF92', '#BE9138'] as const;
const FOIL_AT = [0, 0.22, 0.5, 0.75, 1] as const;

const DROP = 96; // everything sits this much lower until it slides up with the headline
const CARD_W = 195, CARD_H = 275, CARD_Y = 257; // card centre

// ---------------- sparkles: [x from centre, y from card centre, size] as placed in the design ----------------
const STARS = [[-9, -188, 9], [-71, -157, 9], [134, -166, 11], [180, -154, 8], [57, -164, 6], [117, -120, 5], [163, -49, 7], [116, -68, 8], [-116, -68, 8], [-138, -62, 6], [-186, 70, 9], [172, 125, 8], [178, 160, 8], [21, 161, 7]];
const GOLD_DOTS = [[-158, -186, 3], [-59, -184, 4], [-94, -166, 2.5], [-13, -168, 5], [170, -162, 4.5], [-131, -122, 4], [-171, -99, 2.5], [-181, -36, 4.5], [-112, -32, 4], [-183, 0, 5], [187, -44, 3.5], [189, 20, 3.5], [-150, 89, 3], [-121, 88, 2.5], [-120, 129, 4.5], [-102, 156, 2.5], [158, 7, 3]];
const WHITE_DOTS = [[27, -199, 4.5], [-98, -184, 4.5], [18, -182, 3.5], [-161, -152, 3.5], [144, -144, 3.5], [168, -95, 4], [-163, -14, 4.5], [-160, 27, 4], [112, 39, 4], [154, 35, 3.5], [147, 51, 3.5], [-190, 72, 4], [133, 72, 2.5], [92, 162, 4.5], [134, -51, 3]];

function Sparkles({ t, twinkle, u }: { t: Animated.Value; twinkle: Animated.Value; u: number }) {
  const out = Easing.out(Easing.cubic);
  const fly = ([x, y, size]: number[], i: number) => {
    const land = 1750 + (i % 5) * 80;
    return {
      position: 'absolute' as const, left: -(size * u) / 2, top: -(size * u) / 2, width: size * u, height: size * u,
      transform: [
        { translateX: kf(t, [[1135, x * 0.25 * u], [land, x * u]], out) },
        { translateY: kf(t, [[1135, y * 0.25 * u], [land, y * u]], out) },
        // bigger in flight, then their resting size
        { scale: kf(t, [[1135, 0.4], [1300, 2.1], [land + 250, 1]]) },
      ],
      opacity: kf(t, [[1134, 0], [1135, 1]], Easing.linear),
    };
  };
  return (
    <>
      {GOLD_DOTS.map((p, i) => <Animated.View key={`g${i}`} style={[fly(p, i), { borderRadius: 99, backgroundColor: '#E2BC5C' }]} />)}
      {WHITE_DOTS.map((p, i) => <Animated.View key={`w${i}`} style={[fly(p, i + 2), { borderRadius: 99, backgroundColor: '#FFFFFF' }]} />)}
      {STARS.map((p, i) => (
        <Animated.View key={`s${i}`} style={fly(p, i + 1)}>
          <Animated.View style={{ opacity: twinkle.interpolate({ inputRange: [0, 1], outputRange: i % 2 ? [1, 0.35] : [0.35, 1] }) }}>
            <Svg width={p[2] * u} height={p[2] * u} viewBox="0 0 24 24"><Path d="M12 0C13 8 16 11 24 12C16 13 13 16 12 24C11 16 8 13 0 12C8 11 11 8 12 0Z" fill="#C2933A" /></Svg>
          </Animated.View>
        </Animated.View>
      ))}
    </>
  );
}

/** Halo rings: events/eob/won ring gradient (gold/400 → gold/700 → gold/400 25% → 0). */
function Rings({ t, u }: { t: Animated.Value; u: number }) {
  const size = 372 * u;
  const ring = (at: number, children: React.ReactNode) => (
    <Animated.View style={{ position: 'absolute', left: -size / 2, top: -size / 2, opacity: kf(t, [[at, 0], [at + 160, 1]], Easing.linear),
      transform: [{ scale: kf(t, [[at, 0.35], [at + 420, 1.06], [at + 620, 1]], Easing.out(Easing.quad)) }] }}>
      <Svg width={size} height={size} viewBox="-186 -186 372 372">
        <Defs>
          <SvgGradient id="ring" x1="0" y1="0" x2="0" y2="1">
            <Stop offset="0" stopColor={WIN.gold400} /><Stop offset="0.5" stopColor={WIN.gold700} stopOpacity={0.9} /><Stop offset="0.82" stopColor={WIN.gold400} stopOpacity={0.25} /><Stop offset="1" stopColor={WIN.gold400} stopOpacity={0} />
          </SvgGradient>
        </Defs>
        {children}
      </Svg>
    </Animated.View>
  );
  return (
    <>
      {ring(1160, <Circle r={134} fill="none" stroke="url(#ring)" strokeWidth={2.4} />)}
      {ring(1230, <Circle r={156} fill="none" stroke="url(#ring)" strokeOpacity={0.7} strokeWidth={1} />)}
      {ring(1300, <Circle r={180} fill="none" stroke="url(#ring)" strokeOpacity={0.7} strokeWidth={1.8} strokeDasharray="0.1 7.44" strokeLinecap="round" />)}
    </>
  );
}

// ---------------- the card ----------------
function Card({ t, sheen, win, price, u, onShare }: { t: Animated.Value; sheen: Animated.Value; win: Win; price: number; u: number; onShare: () => void }) {
  const w = CARD_W * u, h = CARD_H * u;
  const pillH = 33 * u;
  const tx = (family: string, size: number, color: string, line = size * 1.25) => ({ fontFamily: family, fontSize: size * u, lineHeight: line * u, color });
  const sweep = (v: Animated.Value, keys?: Key[]) => (
    <Animated.View pointerEvents="none" style={{ position: 'absolute', top: -h * 0.3, left: -w * 0.3, width: w * 0.32, height: h * 1.6,
      transform: [{ translateX: keys ? kf(v, keys) : v.interpolate({ inputRange: [0, 1], outputRange: [-w * 0.6, w * 1.6] }) }, { rotate: '24deg' }] }}>
      <LinearGradient start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} colors={['rgba(255,255,255,0)', 'rgba(255,255,255,0.34)', 'rgba(255,255,255,0)']} style={{ flex: 1 }} />
    </Animated.View>
  );
  return (
    <View style={{ width: w, height: h }}>
      {/* face down until the burst */}
      <Animated.View style={[StyleSheet.absoluteFill, { opacity: during(t, 0, 1231) }]}>
        <LinearGradient start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} colors={FOIL} locations={FOIL_AT} style={[s.back, { borderRadius: 26 * u }]}>
          <View style={[s.backInset, { margin: 10 * u, borderRadius: 18 * u }]}><VingoLogo width={96 * u} color="#7A5518" /></View>
        </LinearGradient>
      </Animated.View>

      <Animated.View style={[StyleSheet.absoluteFill, { opacity: during(t, 1231) }]}>
        <LinearGradient start={{ x: 0, y: 0.1 }} end={{ x: 1, y: 0.9 }} colors={['#FFF6CF', '#DDB654', '#8F5F1C']} style={[s.frame, { padding: 3 * u, borderRadius: 26 * u }]}>
          <View style={{ flex: 1, borderRadius: 23 * u, overflow: 'hidden', backgroundColor: '#262220' }}>
            <Image source={win.photo} style={{ position: 'absolute', top: 0, left: 0, width: w - 6 * u, height: h - 6 * u }} resizeMode="cover" />
            <LinearGradient colors={['rgba(0,0,0,0.35)', 'rgba(0,0,0,0)', 'rgba(0,0,0,0)', 'rgba(36,32,30,0.85)', '#262220']} locations={[0, 0.2, 0.46, 0.68, 0.85]} style={StyleSheet.absoluteFill} />
            {sweep(t, [[1400, -w * 0.6], [2000, w * 1.6]])}
            {sweep(sheen)}

            <View style={[s.chip, { position: 'absolute', left: 9 * u, top: 10 * u, height: 21 * u, paddingHorizontal: 7 * u, gap: 4 * u }]}>
              <Icon name="clock" size={9 * u} color="#FFFFFF" />
              <RNText style={tx(fontFamily.SemiBold, 8, '#FFFFFF')}>Ended {win.ended}</RNText>
            </View>
            <Pressable accessibilityRole="button" accessibilityLabel="Share your win" hitSlop={13} onPress={onShare}
              style={[s.chip, { position: 'absolute', right: 9 * u, top: 9 * u, width: 24 * u, height: 24 * u, justifyContent: 'center' }]}>
              <Icon name="share" size={11 * u} color="#FFFFFF" />
            </Pressable>

            <View style={{ position: 'absolute', left: 13 * u, right: 13 * u, bottom: 16 * u }}>
              <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4 * u }}>
                <Icon name="sparkle" size={8 * u} color="#FFFFFF" />
                <RNText style={tx(fontFamily.Medium, 8, 'rgba(255,255,255,0.9)')}>Freebie Friday</RNText>
              </View>
              <RNText numberOfLines={2} style={[tx(fontFamily.SemiBold, 15.5, '#FFFFFF', 18.4), { marginTop: 4 * u, letterSpacing: -0.3 * u }]}>{win.name}</RNText>
              <View style={{ flexDirection: 'row', alignItems: 'center', marginTop: 5 * u, marginBottom: 9 * u }}>
                <RNText numberOfLines={1} style={[tx(fontFamily.Medium, 10, 'rgba(255,255,255,0.75)'), { flexShrink: 1 }]}>by <RNText style={{ fontFamily: fontFamily.Bold, color: '#FFFFFF' }}>{win.seller}</RNText></RNText>
                <View style={{ marginHorizontal: 3 * u }}><Icon name="verified" size={10 * u} color="#FFFFFF" /></View>
                <RNText style={tx(fontFamily.Medium, 10, 'rgba(255,255,255,0.75)')}>· {win.bids} bids</RNText>
              </View>
              {/* the result rolls in over the closing bid */}
              <LinearGradient start={{ x: 0, y: 0.5 }} end={{ x: 1, y: 0.5 }} colors={FOIL} locations={FOIL_AT} style={{ height: pillH, borderRadius: pillH / 2, borderWidth: 1, borderColor: '#FBEDB4', overflow: 'hidden' }}>
                <Animated.View style={[s.roll, { opacity: kf(t, [[2430, 1], [2560, 0]], Easing.linear), transform: [{ translateY: kf(t, [[2430, 0], [2560, pillH]], Easing.in(Easing.quad)) }] }]}>
                  <RNText style={tx(fontFamily.SemiBold, 10.5, '#3A2A08')}>Highest bid {rupees(price)}</RNText>
                </Animated.View>
                <Animated.View style={[s.roll, { gap: 4 * u, transform: [{ translateY: kf(t, [[2500, -pillH], [2650, 3 * u], [2760, 0]], Easing.out(Easing.quad)) }] }]}>
                  <Icon name="trophy" size={11 * u} color="#3A2A08" />
                  <RNText style={tx(fontFamily.SemiBold, 10.5, '#3A2A08')}>Won at {rupees(price)}</RNText>
                </Animated.View>
              </LinearGradient>
            </View>
          </View>
        </LinearGradient>
      </Animated.View>
    </View>
  );
}

// ---------------- screen body ----------------
/** `price` in rupees. Give it a new `key` to replay. */
export function GoldWin({ win, price, onOrder, onReplay }: { win: Win; price: number; onOrder: () => void; onReplay?: () => void }) {
  const [size, setSize] = useState<{ w: number; h: number } | null>(null);
  const [ready, setReady] = useState(false);
  const v = useRef({ t: new Animated.Value(0), twinkle: new Animated.Value(0), sheen: new Animated.Value(0) }).current;
  const { t } = v;
  const finish = useRef<() => void>(() => {});
  const go = size !== null;

  useEffect(() => {
    if (!go) return;
    let alive = true;
    const timers: ReturnType<typeof setTimeout>[] = [];
    const move = (x: Animated.Value, toValue: number, duration: number, easing = Easing.inOut(Easing.sin)) => Animated.timing(x, { toValue, duration, easing, useNativeDriver: NATIVE });
    const ambient = [
      Animated.loop(Animated.sequence([move(v.twinkle, 1, 1300), move(v.twinkle, 0, 1300)])),
      Animated.loop(Animated.sequence([Animated.delay(3200), move(v.sheen, 1, 1100, Easing.inOut(Easing.quad)), Animated.timing(v.sheen, { toValue: 0, duration: 0, useNativeDriver: NATIVE })])),
    ];
    const settle = () => { timers.forEach(clearTimeout); t.stopAnimation(); t.setValue(END); setReady(true); };
    finish.current = () => { settle(); ambient.forEach((a) => a.start()); };

    AccessibilityInfo.isReduceMotionEnabled().catch(() => false).then((reduced) => {
      if (!alive) return;
      if (reduced) { v.twinkle.setValue(0.5); settle(); return; }
      move(t, END, END, Easing.linear).start();
      // the flip lands: a light success tap
      if (NATIVE) timers.push(setTimeout(() => { Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {}); }, 1231));
      timers.push(setTimeout(() => setReady(true), READY_AT));
      timers.push(setTimeout(() => ambient.forEach((a) => a.start()), READY_AT + 400));
    });
    return () => { alive = false; timers.forEach(clearTimeout); ambient.forEach((a) => a.stop()); t.stopAnimation(); };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [go]);

  const share = () => { Share.share({ message: `I won the ${win.name} for ${rupees(price)} on Vingo’s Freebie Friday!` }).catch(() => {}); };

  const shake = useMemo(() => Array.from({ length: 13 }, (_, i): Key => [560 + i * 40, i === 0 || i === 12 ? 0 : i % 2 ? 4 : -4]), []);
  const onLayout = (e: { nativeEvent: { layout: { width: number; height: number } } }) => setSize({ w: e.nativeEvent.layout.width, h: e.nativeEvent.layout.height });
  if (!size) return <View style={{ flex: 1, backgroundColor: '#FFFFFF' }} onLayout={onLayout} />;

  const { w, h } = size;
  // short screens shrink the artwork a little more, because the text below keeps its size
  const u = Math.min(h / 874, w / 390) * (h < 720 ? 0.92 : 1);
  const cy = CARD_Y * u;
  const drop = DROP * u;
  const slideUp = kf(t, [[3400, drop], [4070, 0]]);

  return (
    <View style={{ flex: 1, backgroundColor: '#FFFFFF' }} onLayout={onLayout}>
      {/* white floods to the Won wash (events/eob/won bg) */}
      <Animated.View style={[StyleSheet.absoluteFill, { opacity: kf(t, [[1030, 0], [1130, 1]], Easing.linear) }]}>
        <LinearGradient colors={WIN.wash} locations={WIN.washAt} start={{ x: 0.1, y: 0 }} end={{ x: 0.8, y: 1 }} style={{ flex: 1 }} />
      </Animated.View>

      <View pointerEvents="none" style={StyleSheet.absoluteFill}><Rays t={t} cx={w / 2} cy={cy + drop} u={u} color="#E9C25A" /></View>

      {/* card, rings and sparkles move as one */}
      <Animated.View pointerEvents="box-none" style={{ position: 'absolute', left: w / 2, top: cy, width: 0, height: 0, transform: [{ translateY: slideUp }] }}>
        <View pointerEvents="none"><Rings t={t} u={u} /></View>
        <View pointerEvents="none"><Sparkles t={t} twinkle={v.twinkle} u={u} /></View>
        <Animated.View
          pointerEvents={ready ? 'box-none' : 'none'}
          style={{
            position: 'absolute', left: (-CARD_W * u) / 2, top: (-CARD_H * u) / 2,
            transform: [
              { perspective: 900 },
              { translateY: kf(t, [[0, -70 * u], [530, 0], [1130, 0], [1260, -26 * u], [1900, -32 * u], [2110, -8 * u], [2200, 10 * u], [2300, -3 * u], [2400, 0]]) },
              { translateX: kf(t, shake, Easing.linear) },
              { rotate: turn(t, [[0, 12], [180, -10], [360, 5], [530, 0], [1130, 0], [1260, -5], [1900, -2], [2110, 0]]) },
              // turns edge-on, swaps faces, and swings open
              { rotateY: turn(t, [[1130, 0], [1230, 90], [1231, -90], [1360, 14], [1480, 0]]) },
              { scaleX: kf(t, [[0, 0.66], [530, 0.56], [1000, 0.52], [1130, 0.66], [1300, 1.24], [1420, 1.16], [2110, 1.1], [2200, 1.22], [2300, 1.11], [2400, 1.14], [3400, 1.14], [4070, 1]]) },
              { scaleY: kf(t, [[0, 0.7], [530, 0.56], [1000, 0.5], [1130, 0.68], [1300, 1.18], [1420, 1.16], [2110, 1.2], [2200, 1.03], [2300, 1.17], [2400, 1.14], [3400, 1.14], [4070, 1]]) },
            ],
          }}
        >
          <Pressable accessibilityLabel="Replay" onPress={ready ? onReplay : undefined}>
            <Card t={t} sheen={v.sheen} win={win} price={price} u={u} onShare={share} />
          </Pressable>
        </Animated.View>
      </Animated.View>

      <View pointerEvents="none" style={{ position: 'absolute', left: 24, right: 24, top: 449 * u, alignItems: 'center' }}>
        <Animated.View style={{ alignItems: 'center', opacity: kf(t, [[3200, 0], [3540, 1]]), transform: [{ translateY: slideUp }] }}>
          <GoldPill />
          <RNText accessibilityRole="header" style={s.headline}>You bagged it!</RNText>
        </Animated.View>
        <Animated.View style={{ alignItems: 'center', opacity: kf(t, [[4200, 0], [4470, 1]]) }}>
          <RNText style={s.sub}>You outbid <RNText style={{ fontFamily: fontFamily.Bold, color: INK }}>{win.outbid} collectors</RNText> for the {win.name}.</RNText>
          {/* Events/Info chip · Won · paid */}
          <View accessible accessibilityLabel={`${rupees(price)} paid, arriving tomorrow`} style={[s.paid, { marginTop: h < 720 ? 12 : 20 }]}>
            <View style={{ width: 16, height: 16 }}>
              <View style={{ position: 'absolute', left: 8, top: 8 }}><Chips t={t} at={5090} life={520} cx={0} cy={0} reach={30} size={9} count={7} colors={['#FFFFFF', '#E2BC5C']} /></View>
              <Animated.View style={{ transform: [{ perspective: 300 }, { translateY: kf(t, [[4500, 0], [4760, -22], [4900, -20], [5080, 0], [5230, -4], [5560, 0]]) },
                { scale: kf(t, [[4500, 1], [4700, 1.6], [4900, 1.5], [5080, 1], [5120, 0.85], [5230, 1]]) }, { rotateX: turn(t, [[4500, 0], [5060, 720]]) }] }}>
                <Icon name="shield" size={16} color={WIN.goldIcon} />
              </Animated.View>
            </View>
            <RNText style={s.paidText}>{rupees(price)} paid · arriving tomorrow</RNText>
          </View>
        </Animated.View>
      </View>

      {!ready ? <Pressable accessibilityRole="button" accessibilityLabel="Skip animation" style={StyleSheet.absoluteFill} onPress={() => finish.current()} /> : null}

      <Animated.View pointerEvents={ready ? 'box-none' : 'none'} style={{ position: 'absolute', left: 20, right: 20, bottom: h < 720 ? 18 : 27, opacity: kf(t, [[READY_AT, 0], [5570, 1]]) }}>
        <GlossButton label="Share your victory" icon="share" onPress={share} />
        <Pressable accessibilityRole="button" onPress={onOrder} style={({ pressed }) => [s.order, pressed && { opacity: 0.6 }]}>
          <RNText style={s.orderText}>View order</RNText>
        </Pressable>
      </Animated.View>
    </View>
  );
}

const s = StyleSheet.create({
  back: { flex: 1, boxShadow: '0px 12px 28px rgba(150,105,20,0.28)' } as ViewStyle,
  backInset: { flex: 1, borderWidth: 1.5, borderColor: 'rgba(122,85,24,0.45)', alignItems: 'center', justifyContent: 'center' },
  // Effect · Events/Hero won
  frame: { flex: 1, boxShadow: '0px 18px 40px rgba(160,106,8,0.35)' } as ViewStyle,
  chip: { flexDirection: 'row', alignItems: 'center', borderRadius: 99, borderWidth: 0.75, borderColor: 'rgba(255,255,255,0.85)', backgroundColor: INK },
  roll: { ...StyleSheet.absoluteFill, flexDirection: 'row', alignItems: 'center', justifyContent: 'center' },
  // Text · Display/Large
  headline: { fontFamily: fontFamily.Bold, fontSize: 34, lineHeight: 41, letterSpacing: -0.7, color: INK, marginTop: 9, textAlign: 'center' },
  // Text · Events/EOB body
  sub: { fontFamily: fontFamily.Medium, fontSize: 16, lineHeight: 24, color: WIN.body, textAlign: 'center', maxWidth: 320, marginTop: 5 },
  // Events/Info chip · Won · paid (bg white 75%, rim white, Effect · Events/Info chip)
  paid: { height: 38, paddingLeft: 14, paddingRight: 16, borderRadius: 99, flexDirection: 'row', alignItems: 'center', gap: 8, backgroundColor: 'rgba(255,255,255,0.75)',
    borderWidth: 1, borderColor: '#FFFFFF', boxShadow: '0px 2px 8px rgba(0,0,0,0.05)' } as ViewStyle,
  paidText: { fontFamily: fontFamily.Bold, fontSize: 13, lineHeight: 18, color: INK, fontVariant: ['tabular-nums'] },
  order: { height: 48, alignItems: 'center', justifyContent: 'center', marginTop: 2 },
  orderText: { fontFamily: fontFamily.SemiBold, fontSize: 16, lineHeight: 20, color: INK },
});

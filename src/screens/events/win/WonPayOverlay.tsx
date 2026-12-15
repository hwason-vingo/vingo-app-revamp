// "You won the bid!" — the moment the drop ends and you hold #1. The PDP dims and blurs, and one light,
// gold-tinted sheet rises with the news and a single action. Figma: Dev handoff 1327:16078 ·
// "End of bid · Final · won · Pay now" (1777:1923), components Events/Won overlay + Events/Won sheet (1787:1903).
import React, { useEffect, useRef } from 'react';
import { Animated, Easing, PanResponder, Platform, StyleSheet, View, type ViewStyle } from 'react-native';
import { BlurView } from 'expo-blur';
import { LinearGradient } from 'expo-linear-gradient';
import * as Haptics from 'expo-haptics';
import Svg, { Circle, Defs, LinearGradient as SvgGradient, RadialGradient, Stop } from 'react-native-svg';
import { StatusBar, Text } from '../../../components';
import { FAKE_CHROME, useChrome } from '../../../app/chrome';
import { useNav } from '../../../app/nav';
import { fontFamily } from '../../../theme';
import { DEMO_WIN, GlossButton, GoldPill, PAY_BY, rupees, useCountdown, WIN } from './shared';

const ND = Platform.OS !== 'web';
const SHEET_W = 378;
const AMOUNT_CY = 109; // centre of the amount inside the sheet: 10 + 4 grabber + 28 + 26 pill + 10 + 31
// 5 concentric rings on the amount: diameter, top opacity (events/overlay/ring, fading to 0 by 60% down)
const RINGS: [number, number, number][] = [[150, 0.55, 1.5], [220, 0.4, 1], [290, 0.28, 1], [360, 0.18, 1], [430, 0.11, 1]];

export function WonPayOverlay() {
  const nav = useNav();
  const chrome = useChrome();
  const clock = useCountdown(PAY_BY);
  const scrim = useRef(new Animated.Value(0)).current;
  const y = useRef(new Animated.Value(520)).current;
  const rings = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.parallel([
      Animated.timing(scrim, { toValue: 1, duration: 240, easing: Easing.out(Easing.cubic), useNativeDriver: ND }),
      Animated.spring(y, { toValue: 0, damping: 20, stiffness: 220, mass: 1, useNativeDriver: ND }),
      Animated.timing(rings, { toValue: 1, duration: 400, delay: 120, easing: Easing.out(Easing.cubic), useNativeDriver: ND }),
    ]).start();
    const t = setTimeout(() => { if (ND) Haptics.notificationAsync(Haptics.NotificationFeedbackType.Success).catch(() => {}); }, 320);
    return () => clearTimeout(t);
  }, [scrim, y, rings]);

  const dismiss = () => {
    Animated.parallel([
      Animated.timing(scrim, { toValue: 0, duration: 200, useNativeDriver: ND }),
      Animated.timing(y, { toValue: 520, duration: 220, easing: Easing.in(Easing.cubic), useNativeDriver: ND }),
    ]).start(() => nav.closeLayer());
  };
  const dismissRef = useRef(dismiss);
  dismissRef.current = dismiss;

  // swipe the sheet down to dismiss; anything short springs back
  const pan = useRef(PanResponder.create({
    onMoveShouldSetPanResponder: (_, g) => g.dy > 6 && Math.abs(g.dy) > Math.abs(g.dx),
    onPanResponderMove: (_, g) => y.setValue(Math.max(0, g.dy)),
    onPanResponderRelease: (_, g) => {
      if (g.dy > 110 || g.vy > 1) dismissRef.current();
      else Animated.spring(y, { toValue: 0, damping: 20, stiffness: 260, useNativeDriver: ND }).start();
    },
  })).current;

  return (
    <View style={StyleSheet.absoluteFill}>
      {/* events/overlay/scrim (#161616 80%) over a 16 blur; not tappable */}
      <Animated.View style={[StyleSheet.absoluteFill, { opacity: scrim }]}>
        <BlurView intensity={30} tint="dark" style={StyleSheet.absoluteFill} />
        <View style={[StyleSheet.absoluteFill, { backgroundColor: 'rgba(22,22,22,0.8)' }]} />
      </Animated.View>

      <Animated.View {...pan.panHandlers} style={[s.sheetShadow, { bottom: chrome.bottom + 6, transform: [{ translateY: y }] }]}>
        <View style={s.sheet}>
          <LinearGradient colors={WIN.wash} locations={WIN.washAt} style={StyleSheet.absoluteFill} />
          <Animated.View pointerEvents="none" style={[StyleSheet.absoluteFill, { opacity: rings, transform: [{ scale: rings.interpolate({ inputRange: [0, 1], outputRange: [0.9, 1] }) }] }]}>
            <Svg width={SHEET_W} height={460} style={{ position: 'absolute', left: 0, top: 0 }}>
              <Defs>
                <RadialGradient id="hl" cx="0.5" cy="0.5" r="0.5">
                  <Stop offset="0" stopColor="#FFFFFF" stopOpacity={0.85} /><Stop offset="0.45" stopColor="#FFFFFF" stopOpacity={0.35} /><Stop offset="1" stopColor="#FFFFFF" stopOpacity={0} />
                </RadialGradient>
                {RINGS.map(([, o], i) => (
                  <SvgGradient key={i} id={`r${i}`} x1="0" y1="0" x2="0" y2="1">
                    <Stop offset="0" stopColor={WIN.gold400} stopOpacity={o} /><Stop offset="0.3" stopColor={WIN.gold700} stopOpacity={o * 0.8} /><Stop offset="0.6" stopColor={WIN.gold700} stopOpacity={0} />
                  </SvgGradient>
                ))}
              </Defs>
              <Circle cx={SHEET_W / 2} cy={AMOUNT_CY} r={150} fill="url(#hl)" />
              {RINGS.map(([d, , w], i) => <Circle key={i} cx={SHEET_W / 2} cy={AMOUNT_CY} r={d / 2} fill="none" stroke={`url(#r${i})`} strokeWidth={w} />)}
            </Svg>
          </Animated.View>

          <View style={s.grabber} />
          <View style={{ height: 28 }} />
          <GoldPill />
          <View style={{ height: 10 }} />
          <Amount value={rupees(DEMO_WIN.price)} />
          <Text style={s.title}>You won the bid!</Text>
          <Text style={s.body}>
            Pay within <Text style={s.bodyStrong}>{clock}</Text> to make it yours. After that, it goes to the next in line.
          </Text>
          <View style={{ alignSelf: 'stretch', marginTop: 28 }}>
            <GlossButton label={`Pay ${rupees(DEMO_WIN.price)} now`} onPress={() => nav.go('bid-result-final-won')} />
          </View>
        </View>
      </Animated.View>

      {FAKE_CHROME && (
        <>
          <View pointerEvents="none" style={s.statusBar}><StatusBar style="Light" /></View>
          <View pointerEvents="none" style={s.homeBar} />
        </>
      )}
    </View>
  );
}

/** The amount in gold/700 with a 1px white highlight underneath, as in Figma. */
function Amount({ value }: { value: string }) {
  return (
    <Text accessibilityRole="header" style={s.amount}>{value}</Text>
  );
}

const s = StyleSheet.create({
  amount: { fontFamily: fontFamily.Bold, fontSize: 56, lineHeight: 62, letterSpacing: -1.2, color: WIN.gold700,
    textAlign: 'center', fontVariant: ['tabular-nums'],
    textShadowColor: 'rgba(255,255,255,0.9)', textShadowOffset: { width: 0, height: 1 }, textShadowRadius: 0 },
  // Effect · Events/Won sheet (outer shadows; the inner highlight is the white rim)
  sheetShadow: { position: 'absolute', left: 12, width: SHEET_W, borderRadius: 32,
    boxShadow: '0px 24px 60px rgba(94,65,0,0.30), 0px 2px 8px rgba(0,0,0,0.10)' } as ViewStyle,
  sheet: { borderRadius: 32, overflow: 'hidden', alignItems: 'center', paddingTop: 10, paddingHorizontal: 24, paddingBottom: 24,
    borderWidth: 1.5, borderColor: '#FFFFFF', boxShadow: 'inset 0px 1px 0px rgba(255,255,255,0.9)' } as ViewStyle,
  grabber: { width: 36, height: 4, borderRadius: 2, backgroundColor: 'rgba(0,0,0,0.16)' },
  // Text · Title/Large
  title: { marginTop: 14, fontFamily: fontFamily.SemiBold, fontSize: 24, lineHeight: 29, letterSpacing: -0.4, color: WIN.ink, textAlign: 'center' },
  // Text · Body/Medium (+ Strong)
  body: { marginTop: 8, width: 290, fontFamily: fontFamily.Medium, fontSize: 14, lineHeight: 20, color: WIN.body, textAlign: 'center' },
  bodyStrong: { fontFamily: fontFamily.Bold, color: WIN.ink, fontVariant: ['tabular-nums'] },
  statusBar: { position: 'absolute', top: 0, left: 0, right: 0 },
  homeBar: { position: 'absolute', bottom: 8, alignSelf: 'center', width: 144, height: 5, borderRadius: 3, backgroundColor: '#FFFFFF' },
});

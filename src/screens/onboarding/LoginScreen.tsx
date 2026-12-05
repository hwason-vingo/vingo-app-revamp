// 02 · Log in or sign up — phone number types itself in, then Continue → Pick interests.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Pressable, StyleSheet, Text, View } from 'react-native';
import { router } from 'expo-router';
import { SvgXml } from 'react-native-svg';
import { HomeIndicator, PhoneStatusBar } from '../../components/chrome';
import { FadeUp, ICON, NATIVE, OB, PillButton, T } from './parts';

const PHONE = '98450 12345';

function useTyped(text: string, startMs = 420, perChar = 45) {
  const [n, setN] = useState(0);
  useEffect(() => {
    let i = 0, id: ReturnType<typeof setTimeout>;
    const step = () => { setN(++i); if (i < text.length) id = setTimeout(step, perChar); };
    id = setTimeout(step, startMs);
    return () => clearTimeout(id);
  }, []);
  return text.slice(0, n);
}

function Caret() {
  const o = useRef(new Animated.Value(1)).current;
  useEffect(() => {
    const loop = Animated.loop(Animated.sequence([
      Animated.timing(o, { toValue: 1, duration: 0, delay: 500, useNativeDriver: NATIVE }),
      Animated.timing(o, { toValue: 0, duration: 0, delay: 500, useNativeDriver: NATIVE }),
    ]));
    loop.start();
    return () => loop.stop();
  }, []);
  return <Animated.View style={[s.caret, { opacity: o }]} />;
}

export function LoginScreen() {
  const typed = useTyped(PHONE);
  const close = () => (router.canGoBack() ? router.back() : router.replace('/onboarding/welcome'));
  return (
    <View style={s.root}>
      <PhoneStatusBar />
      <View style={s.top}>
        <Pressable onPress={close} style={s.close} hitSlop={10} accessibilityLabel="Close"><SvgXml xml={ICON.close} width={20} height={20} /></Pressable>
        <Text style={[T.bms, s.topTitle]}>Log in or sign up</Text>
      </View>

      <FadeUp d={0} style={[s.abs, { top: 144 }]}><Text style={T.xl}>Welcome to Vingo</Text></FadeUp>

      <FadeUp d={1} style={[s.abs, s.field, { top: 192 }]}>
        <View style={s.row}>
          <Text style={s.lbl}>Country / region</Text>
          <Text style={s.val}>India (+91)</Text>
          <View style={s.chev}><SvgXml xml={ICON.chevron} width={20} height={20} /></View>
        </View>
        <View style={[s.row, s.focus]}>
          <Text style={s.lbl}>Phone number</Text>
          <View style={{ flexDirection: 'row', alignItems: 'center' }}>
            <Text style={s.val}>{typed}</Text>
            <Caret />
          </View>
        </View>
      </FadeUp>
      <FadeUp d={1} style={[s.abs, { top: 322 }]}><Text style={[T.cap, T.sec]}>We'll text you a code to confirm it's you.</Text></FadeUp>

      <FadeUp d={2} style={[s.abs, { top: 359 }]}><PillButton label="Continue" onPress={() => router.push('/onboarding/interests')} /></FadeUp>

      <FadeUp d={3} style={[s.abs, s.divider, { top: 431 }]}>
        <View style={s.rule} /><Text style={[T.cap, { color: OB.text3 }]}>or</Text><View style={s.rule} />
      </FadeUp>

      <FadeUp d={4} style={[s.abs, { top: 463 }]}><PillButton kind="outline" label="Continue with Apple" icon={<SvgXml xml={ICON.apple} width={24} height={24} />} /></FadeUp>
      <FadeUp d={5} style={[s.abs, { top: 527 }]}><PillButton kind="outline" label="Continue with Google" icon={<SvgXml xml={ICON.google} width={24} height={24} />} /></FadeUp>
      <FadeUp d={6} style={[s.abs, { top: 591 }]}><PillButton kind="outline" label="Continue with email" icon={<SvgXml xml={ICON.email} width={24} height={24} />} /></FadeUp>

      <FadeUp d={7} style={[s.abs, { top: 671 }]}>
        <Text style={[T.cap, T.sec]}>By continuing, you agree to Vingo's Terms of Service and Buyer & Seller Policy, and acknowledge the Privacy Policy.</Text>
      </FadeUp>
      <HomeIndicator color={OB.text} />
    </View>
  );
}

const s = StyleSheet.create({
  root: { flex: 1, backgroundColor: OB.bg },
  abs: { position: 'absolute', left: 24, right: 24 },
  top: { position: 'absolute', left: 0, right: 0, top: 62, height: 56, borderBottomWidth: 1, borderBottomColor: OB.borderSubtle },
  close: { position: 'absolute', left: 20, top: 14, width: 28, height: 28, alignItems: 'center', justifyContent: 'center', zIndex: 2 },
  topTitle: { position: 'absolute', left: 0, right: 0, top: 16, textAlign: 'center', fontSize: 16, lineHeight: 24 },
  field: { borderRadius: 12, borderWidth: 1, borderColor: OB.border },
  row: { height: 56, paddingVertical: 8, paddingHorizontal: 15, justifyContent: 'center' },
  focus: { borderWidth: 2, borderColor: OB.text, borderBottomLeftRadius: 12, borderBottomRightRadius: 12, margin: -1, marginTop: 0, paddingHorizontal: 15 },
  lbl: { fontFamily: T.cap.fontFamily, fontSize: 12, lineHeight: 16, color: OB.text2 },
  val: { fontFamily: T.bm.fontFamily, fontSize: 16, lineHeight: 22, color: OB.text },
  chev: { position: 'absolute', right: 16, top: 18 },
  caret: { width: 1.5, height: 18, backgroundColor: OB.text, marginLeft: 1 },
  divider: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  rule: { flex: 1, height: 1, backgroundColor: OB.borderSubtle },
});

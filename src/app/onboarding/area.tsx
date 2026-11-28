// 05 Your area — Figma frame 13:231 (Onboarding page).
import React, { useState } from 'react';
import { KeyboardAvoidingView, Platform, Pressable, StyleSheet, TextInput, View } from 'react-native';
import Svg, { Ellipse, Rect } from 'react-native-svg';
import { router } from 'expo-router';
import { Screen } from '../../components/Screen';
import { Button, T } from '../../components/ui';
import { HomeIndicator } from '../../components/chrome';
import { BoxField, goBack, Ico, onboarding, StepFooter, StepHeader, StepTitle, webNoOutline } from '../../components/onboardingParts';
import { C, elevation, type } from '../../theme/tokens';

const AREAS: Record<string, string> = {
  '560001': 'MG Road', '560008': 'Ulsoor', '560011': 'Jayanagar', '560034': 'Koramangala', '560038': 'Indiranagar',
  '560041': 'Jayanagar 4th Block', '560066': 'Whitefield', '560076': 'BTM Layout', '560095': 'Koramangala 6th Block', '560102': 'HSR Layout',
};
const placeFor = (pin: string) => (pin.length === 6 ? (pin.startsWith('560') ? `${AREAS[pin] ?? 'Bengaluru'}, Bengaluru` : null) : null);

/** Light map illustration: white roads, a park, dashed 5 km delivery radius and a home pin. */
function AreaMap() {
  // Figma rotation is counter-clockwise around the node's top-left; SVG rotate() is clockwise.
  const roads: [number, number, number, number, number][] = [
    [-20, 90, 420, 10, -8], [-20, 190, 420, 8, 6], [120, -20, 10, 320, 12], [250, -20, 8, 320, -10], [-20, 40, 420, 5, 20],
  ];
  return (
    <View style={m.map}>
      <View style={m.canvas}>
        <Svg width={354} height={260}>
          {roads.map(([x, y, w, h, r], i) => <Rect key={i} x={0} y={0} width={w} height={h} fill="#ffffff" transform={`translate(${x} ${y}) rotate(${-r})`} />)}
          <Ellipse cx={75} cy={185} rx={55} ry={35} fill="#c7e5cc" />
          <Ellipse cx={177} cy={130} rx={84.25} ry={84.25} fill="rgba(90,46,245,0.12)" stroke={C.border.brand} strokeWidth={1.5} strokeDasharray="6 6" />
        </Svg>
        <View style={[m.pin, elevation.floating]}><Ico name="home" size={22} color={C.icon.inverse} /></View>
      </View>
      <View style={[m.tag, elevation.card]}>
        <T v="captionStrong">Delivery in 5 km · by tomorrow</T>
      </View>
    </View>
  );
}

export default function Area() {
  const [pin, setPin] = useState(onboarding.pincode);
  const [focused, setFocused] = useState(false);
  const [locating, setLocating] = useState(false);
  const place = placeFor(pin);
  const valid = !!place;
  const display = !focused && place ? `${pin} · ${place}` : pin;
  const useLocation = () => {
    setLocating(true);
    setTimeout(() => { setPin('560034'); setLocating(false); }, 600);
  };
  return (
    <KeyboardAvoidingView style={{ flex: 1 }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
      <Screen
        footer={
          <StepFooter>
            <Button label="Continue" variant="dark" disabled={!valid} onPress={() => { onboarding.pincode = pin; router.push('/onboarding/practice'); }} />
          </StepFooter>
        }
        overlay={<HomeIndicator />}
      >
        <StepHeader step={3} onBack={() => goBack('/onboarding/interests')} onSkip={() => router.replace('/home')} />
        <StepTitle title="Where should we deliver?" sub="We show what's near you first and promise delivery by tomorrow where we can." />
        <View style={{ paddingHorizontal: 24, paddingTop: 50 }}>
          <AreaMap />
          <BoxField label="Pincode" focused={focused} style={{ marginTop: 20 }}>
            <TextInput
              value={display}
              onChangeText={(t) => setPin(t.replace(/\D/g, '').slice(0, 6))}
              onFocus={() => setFocused(true)}
              onBlur={() => setFocused(false)}
              keyboardType="number-pad"
              inputMode="numeric"
              autoComplete="postal-code"
              textContentType="postalCode"
              returnKeyType="done"
              maxLength={focused ? 6 : 60}
              placeholder="6-digit pincode"
              placeholderTextColor={C.text.tertiary}
              accessibilityLabel="Pincode"
              selectionColor={C.text.brand}
              style={[type.bodyLarge, s.input, webNoOutline]}
            />
          </BoxField>
          {pin.length === 6 && !place ? <T v="caption" c={C.text.error} style={{ marginTop: 8 }}>We don't deliver there yet. Try a Bengaluru pincode.</T> : null}
          <Pressable accessibilityRole="button" onPress={useLocation} hitSlop={8} style={({ pressed }) => [s.loc, pressed && { opacity: 0.6 }]}>
            <Ico name="pin" size={20} />
            <T v="bodyMediumStrong" style={{ textDecorationLine: 'underline' }}>{locating ? 'Finding you…' : 'Use my current location'}</T>
          </Pressable>
        </View>
      </Screen>
    </KeyboardAvoidingView>
  );
}

const m = StyleSheet.create({
  map: { height: 260, borderRadius: 20, backgroundColor: C.surface.mint, overflow: 'hidden', alignItems: 'center' },
  canvas: { width: 354, height: 260 },
  pin: { position: 'absolute', left: 153, top: 106, width: 48, height: 48, borderRadius: 24, backgroundColor: C.bg.inverse, alignItems: 'center', justifyContent: 'center' },
  tag: { position: 'absolute', top: 212, height: 28, paddingHorizontal: 12, borderRadius: 999, backgroundColor: C.bg.primary, justifyContent: 'center', alignSelf: 'center' },
});
const s = StyleSheet.create({
  input: { color: C.text.primary, height: 24, padding: 0, margin: 0 },
  loc: { flexDirection: 'row', alignItems: 'center', gap: 8, marginTop: 18, alignSelf: 'flex-start' },
});

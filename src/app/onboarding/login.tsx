// 02 Log in — Figma frame 13:60 (Onboarding page).
import React, { useState } from 'react';
import { KeyboardAvoidingView, Platform, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { router } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import { Button, T } from '../../components/ui';
import { HomeIndicator, PhoneStatusBar, useTopInset } from '../../components/chrome';
import { goBack, Ico, PhoneInput, useBottomGap } from '../../components/onboardingParts';
import { C } from '../../theme/tokens';

export default function Login() {
  const top = useTopInset();
  const pb = useBottomGap(28); // terms text bottom sits 62pt above the frame bottom
  const [digits, setDigits] = useState('');
  const [error, setError] = useState<string | null>(null);
  const valid = digits.length === 10;
  const next = () => router.push('/onboarding/intent');
  const submit = () => {
    if (!valid) { setError('That number looks short. Check and try again.'); return; }
    setError(null);
    next();
  };
  return (
    <View style={{ flex: 1, backgroundColor: C.bg.primary }}>
      <StatusBar style="dark" />
      <KeyboardAvoidingView style={{ flex: 1, paddingTop: top }} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        <View style={st.bar}>
          <Pressable accessibilityRole="button" accessibilityLabel="Close" onPress={() => goBack('/onboarding/welcome')} hitSlop={12} style={st.close}>
            <Ico name="close" size={20} />
          </Pressable>
          <T v="bodyLargeStrong">Log in or sign up</T>
        </View>
        <ScrollView style={{ flex: 1 }} contentContainerStyle={{ flexGrow: 1, paddingHorizontal: 24, paddingTop: 24, paddingBottom: pb }} keyboardShouldPersistTaps="handled" showsVerticalScrollIndicator={false}>
          <View style={{ gap: 20 }}>
            <T v="titleLarge" accessibilityRole="header">Welcome to Vingo</T>
            <PhoneInput digits={digits} onChange={(d) => { setDigits(d); if (error && d.length === 10) setError(null); }} error={error} onSubmit={submit} autoFocus />
            {/* Visually dimmed until 10 digits; tapping early explains what's wrong. */}
            <Button label="Continue" variant="primary" onPress={submit} style={!valid && { opacity: 0.4 }} />
            <View style={st.or}>
              <View style={st.rule} />
              <T v="caption" c={C.text.secondary}>or</T>
              <View style={st.rule} />
            </View>
            <Button label="Continue with Apple" variant="secondary" onPress={next} />
            <Button label="Continue with Google" variant="secondary" onPress={next} />
            <Button label="Continue with email" variant="secondary" onPress={next} />
          </View>
          <View style={{ flex: 1, minHeight: 24 }} />
          <T v="caption" c={C.text.secondary}>
            By continuing, you agree to Vingo's Terms of Service and Buyer & Seller Policy, and acknowledge the Privacy Policy.
          </T>
        </ScrollView>
      </KeyboardAvoidingView>
      <PhoneStatusBar style="dark" />
      <HomeIndicator />
    </View>
  );
}

const st = StyleSheet.create({
  bar: { height: 56, alignItems: 'center', justifyContent: 'center', borderBottomWidth: 1, borderBottomColor: C.border.subtle },
  close: { position: 'absolute', left: 24, top: 18 },
  or: { flexDirection: 'row', alignItems: 'center', gap: 16, height: 16 },
  rule: { flex: 1, height: 1, backgroundColor: C.border.default },
});

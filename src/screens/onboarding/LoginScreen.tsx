// Figma "02 Log in" 13:60 and "C · 02 Log in" 41:178 (variant C: 28/32 headline, subtle rules, tertiary "or").
// No OTP frame exists in Figma, so every "Continue" goes straight to the next step.
import React, { useState } from 'react';
import { Pressable, View } from 'react-native';
import { useNav } from '../../app/nav';
import { ScreenFrame } from '../../app/chrome';
import { Button, PhoneInput, Text } from '../../components';
import { Icon } from '../../icons/Icon';
import { useTheme } from '../../theme';
import { usePos } from './parts';
import { useStepNav } from './flowContext';

export function LoginScreen({ variant = 'A' }: { variant?: 'A' | 'C' }) {
  const nav = useNav();
  const step = useStepNav();
  const { colors } = useTheme();
  const { y, b } = usePos();
  const c = variant === 'C';
  const [phone, setPhone] = useState('98450 12345');
  const next = () => (c ? step('interests-c') : nav.go('intent'));
  const close = () => (c ? step('welcome-c') : nav.go('welcome'));
  return (
    <ScreenFrame statusBar="Dark">
      {/* header: close + "Log in or sign up" */}
      <View style={{ position: 'absolute', left: 0, right: 0, top: y(62), height: 56, borderBottomWidth: 1, borderBottomColor: colors.borderSubtle }}>
        <Pressable accessibilityRole="button" accessibilityLabel="Close" onPress={close} hitSlop={12} style={{ position: 'absolute', left: 24, top: 18 }}>
          <Icon name="close" size={20} color={colors.iconPrimary} />
        </Pressable>
        <View style={{ position: 'absolute', left: 0, right: 0, top: 16, alignItems: 'center' }}>
          <Text variant="bodyLargeStrong">Log in or sign up</Text>
        </View>
      </View>

      {c ? (
        <Text variant="titleXL" style={{ position: 'absolute', left: 24, top: y(144) }}>Welcome to Vingo</Text>
      ) : (
        <Text variant="titleLarge" style={{ position: 'absolute', left: 24, top: y(142) }}>Welcome to Vingo</Text>
      )}

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(c ? 192 : 190) }}>
        <PhoneInput state="Focused" value={phone} onChangeText={setPhone} style={{ width: '100%' }} />
      </View>

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(c ? 359 : 361) }}>
        <Button label="Continue" variant="Primary" fullWidth onPress={next} />
      </View>

      {/* "or" divider */}
      <View style={{ position: 'absolute', left: 24, right: 24, top: y(c ? 431 : 437), flexDirection: 'row', alignItems: 'center', gap: c ? 12 : 16 }}>
        <View style={{ flex: 1, height: 1, backgroundColor: c ? colors.borderSubtle : colors.borderDefault }} />
        <Text variant="captionRegular" color={c ? 'textTertiary' : 'textSecondary'}>or</Text>
        <View style={{ flex: 1, height: 1, backgroundColor: c ? colors.borderSubtle : colors.borderDefault }} />
      </View>

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(c ? 463 : 473), gap: c ? 8 : 20 }}>
        <Button label="Continue with Apple" variant="Secondary" fullWidth onPress={next} />
        <Button label="Continue with Google" variant="Secondary" fullWidth onPress={next} />
        <Button label="Continue with email" variant="Secondary" fullWidth onPress={next} />
      </View>

      <View style={{ position: 'absolute', left: 24, right: 24, ...(c ? { top: y(671) } : { bottom: b(812) }) }}>
        <Text variant="captionRegular" color="textSecondary">
          {"By continuing, you agree to Vingo's Terms of Service and Buyer & Seller Policy, and acknowledge the Privacy Policy."}
        </Text>
      </View>
    </ScreenFrame>
  );
}

export const LoginScreenC = () => <LoginScreen variant="C" />;

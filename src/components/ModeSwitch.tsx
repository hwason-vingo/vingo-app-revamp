// Figma: Mode Switch (12:191) — floating dark pill, h48.
import React from 'react';
import { Pressable, StyleSheet, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, shadow, useTheme } from '../theme';
import { Text } from './Text';

export interface ModeSwitchProps {
  label?: string;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function ModeSwitch({ label = 'Switch to selling', onPress, style }: ModeSwitchProps) {
  const { colors } = useTheme();
  return (
    <Pressable
      accessibilityRole="button"
      onPress={onPress}
      style={({ pressed }) => [
        styles.base, { backgroundColor: colors.bgInverse }, shadow('floating'), pressed && { opacity: 0.9 }, style,
      ]}
    >
      <Icon name={'swap' as any} size={20} color={colors.iconInverse} />
      <Text variant="labelButtonSmall" color="textInverse">{label}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: {
    height: 48, paddingLeft: 18, paddingRight: 22, gap: 8, borderRadius: radius.full,
    flexDirection: 'row', alignItems: 'center', alignSelf: 'center',
  },
});

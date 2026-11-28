// Figma: Chip (6:62) — Default 6:58 / Selected 6:60. Figma shows no glass variant.
import React from 'react';
import { Pressable, StyleSheet, type StyleProp, type ViewStyle } from 'react-native';
import { radius, spacing, useTheme } from '../theme';
import { Text } from './Text';

export type ChipState = 'Default' | 'Selected';

export interface ChipProps {
  label: string;
  state?: ChipState;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function Chip({ label, state = 'Default', onPress, style }: ChipProps) {
  const { colors } = useTheme();
  const selected = state === 'Selected';
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityState={{ selected }}
      onPress={onPress}
      style={({ pressed }) => [
        styles.base,
        selected
          ? { backgroundColor: colors.bgInverse }
          : { backgroundColor: colors.bgPrimary, borderWidth: 1, borderColor: colors.borderDefault },
        pressed && { opacity: 0.85 },
        style,
      ]}
    >
      <Text variant="labelChip" color={selected ? 'textInverse' : 'textPrimary'}>{label}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: {
    height: 36, paddingHorizontal: spacing[16], borderRadius: radius.full,
    flexDirection: 'row', alignItems: 'center', alignSelf: 'flex-start',
  },
});

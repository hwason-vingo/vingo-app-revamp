// Figma: Toast (6:112) — floating reassurance pill, h48.
import React from 'react';
import { StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, shadow, spacing, useTheme } from '../theme';
import { Text } from './Text';

export interface ToastProps {
  message: string;
  /** Leading icon (default `verified`, tinted iconBrand). */
  icon?: string;
  style?: StyleProp<ViewStyle>;
}

export function Toast({ message, icon = 'verified', style }: ToastProps) {
  const { colors } = useTheme();
  return (
    <View
      accessibilityRole="alert"
      style={[styles.base, { backgroundColor: colors.bgPrimary }, shadow('floating'), style]}
    >
      <Icon name={icon as any} size={20} color={colors.iconBrand} />
      <Text variant="bodyMediumStrong">{message}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  base: {
    height: 48, paddingLeft: 16, paddingRight: 20, gap: spacing[8], borderRadius: radius.full,
    flexDirection: 'row', alignItems: 'center', alignSelf: 'center',
  },
});

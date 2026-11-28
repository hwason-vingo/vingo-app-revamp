/**
 * Figma: List Row (11:105) — 354x64, 24px leading icon, Body/Large label, chevron-right 20, subtle bottom border.
 */
import React from 'react';
import { Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { useTheme } from '../theme';
import { Text } from './Text';

export interface ListRowProps {
  label?: string;
  /** Icon name from src/icons (default `profile`). Ignored when `icon` is given. */
  iconName?: React.ComponentProps<typeof Icon>['name'];
  /** Custom leading node replacing the icon (Figma `icon` slot). */
  icon?: React.ReactNode;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function ListRow({ label = 'Personal information', iconName = 'profile', icon, onPress, style }: ListRowProps) {
  const { colors } = useTheme();
  return (
    <Pressable
      onPress={onPress}
      style={[styles.root, { borderBottomColor: colors.borderSubtle }, style]}
    >
      {icon ?? <Icon name={iconName} size={24} color={colors.iconPrimary} />}
      <Text variant="bodyLarge" style={styles.label}>
        {label}
      </Text>
      <View>
        <Icon name="chevron-right" size={20} color={colors.iconPrimary} />
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  root: {
    width: 354,
    height: 64,
    flexDirection: 'row',
    alignItems: 'center',
    gap: 16,
    borderBottomWidth: 1,
  },
  label: { flex: 1, minWidth: 1 },
});

// Figma: Category Tab (6:69) — Default 6:63 / Selected 6:66.
import React from 'react';
import { Image, Pressable, StyleSheet, type ImageSourcePropType, type StyleProp, type ViewStyle } from 'react-native';
import { radius, spacing, useTheme } from '../theme';
import { shadow } from '../theme';
import { Text } from './Text';

export type CategoryTabState = 'Default' | 'Selected';

export interface CategoryTabProps {
  label: string;
  /** 3D icon from `objects3d` in src/assets/images.ts. */
  icon?: ImageSourcePropType;
  state?: CategoryTabState;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function CategoryTab({ label, icon, state = 'Default', onPress, style }: CategoryTabProps) {
  const { colors } = useTheme();
  const selected = state === 'Selected';
  return (
    <Pressable
      accessibilityRole="tab"
      accessibilityState={{ selected }}
      onPress={onPress}
      style={[
        styles.base,
        selected
          ? { backgroundColor: colors.bgTertiary, borderWidth: 1, borderColor: colors.borderDefault }
          : [{ backgroundColor: colors.bgPrimary }, shadow('card')],
        style,
      ]}
    >
      {icon ? <Image source={icon} style={styles.icon} resizeMode="contain" /> : null}
      <Text variant="labelChip" color={selected ? 'textPrimary' : 'textSecondary'}>{label}</Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: {
    height: 44, paddingLeft: 6, paddingRight: spacing[16], gap: spacing[6],
    borderRadius: radius.full, flexDirection: 'row', alignItems: 'center', alignSelf: 'flex-start',
  },
  icon: { width: 32, height: 32 },
});

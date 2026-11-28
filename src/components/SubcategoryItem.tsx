/**
 * Figma: Subcategory Item (43:62) — Default 43:48 / Selected 43:55. 72x60.
 * Selected = raised white card; always Light-mode per Figma note (sits on a dark header).
 */
import React from 'react';
import { Pressable, View, type StyleProp, type ViewStyle } from 'react-native';
import { lightColors, radius, shadow, useTheme } from '../theme';
import { CategoryIconAll } from './CategoryIcons';
import { Text } from './Text';

export type SubcategoryItemState = 'Default' | 'Selected';

export interface SubcategoryItemProps {
  label?: string;
  state?: SubcategoryItemState;
  /** 24px icon node (default: Category icon/All). */
  icon?: React.ReactNode;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function SubcategoryItem({ label = 'All', state = 'Default', icon, onPress, style }: SubcategoryItemProps) {
  const { colors } = useTheme();
  const selected = state === 'Selected';
  return (
    <Pressable
      onPress={onPress}
      style={[
        {
          width: 72,
          height: 60,
          paddingHorizontal: 4,
          paddingVertical: 10,
          gap: 6,
          alignItems: 'center',
          borderRadius: radius.lg,
        },
        selected && { backgroundColor: lightColors.bgPrimary, ...shadow('card') },
        style,
      ]}
    >
      <View style={{ width: 24, height: 24 }}>
        {icon ?? <CategoryIconAll color={selected ? lightColors.iconPrimary : colors.iconPrimary} />}
      </View>
      <Text
        variant={selected ? 'captionStrong' : 'captionRegular'}
        numberOfLines={1}
        style={selected ? { color: lightColors.textPrimary } : undefined}
      >
        {label}
      </Text>
    </Pressable>
  );
}

/**
 * Figma: Category · X instance on Home (46:644, from Subcategory Item 43:62) — 72x60.
 * Selected = white raised card with bold label (Figma "Category · All"); unselected = bare icon + regular label.
 */
import React from 'react';
import { Pressable, View, type StyleProp, type ViewStyle } from 'react-native';
import { lightColors, radius, shadow, useTheme } from '../theme';
import { CategoryIcon, type CategoryIconName } from './CategoryIcons';
import { Text } from './Text';

export interface HomeCategoryProps {
  category?: CategoryIconName;
  /** Defaults to the category name. */
  label?: string;
  selected?: boolean;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function HomeCategory({ category = 'All', label, selected = false, onPress, style }: HomeCategoryProps) {
  const { colors } = useTheme();
  return (
    <Pressable
      onPress={onPress}
      style={[
        {
          width: 72,
          height: 60,
          paddingHorizontal: 4,
          paddingTop: 10,
          paddingBottom: 4,
          gap: 6,
          alignItems: 'center',
          borderRadius: radius.lg,
        },
        selected && { backgroundColor: lightColors.bgPrimary, ...shadow('card') },
        style,
      ]}
    >
      <View style={{ width: 24, height: 24 }}>
        <CategoryIcon name={category} color={selected ? lightColors.iconPrimary : colors.iconPrimary} />
      </View>
      <Text
        variant={selected ? 'captionStrong' : 'captionRegular'}
        numberOfLines={1}
        style={selected ? { color: lightColors.textPrimary } : undefined}
      >
        {label ?? category}
      </Text>
    </Pressable>
  );
}

/**
 * Figma: Home Search (43:74) — 370x52 white pill, search icon 22, placeholder Body/Large secondary.
 * Always Light mode (stays white on coloured headers).
 */
import React from 'react';
import { Pressable, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { lightColors, radius, shadow } from '../theme';
import { Text } from './Text';

export interface HomeSearchProps {
  placeholder?: string;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function HomeSearch({ placeholder = 'Search for "iPhone 15 Pro"', onPress, style }: HomeSearchProps) {
  return (
    <Pressable
      onPress={onPress}
      style={[
        {
          width: 370,
          height: 52,
          flexDirection: 'row',
          alignItems: 'center',
          gap: 12,
          paddingHorizontal: 18,
          borderRadius: radius.full,
          backgroundColor: lightColors.bgPrimary,
        },
        shadow('search'),
        style,
      ]}
    >
      <Icon name="search" size={22} color={lightColors.iconPrimary} />
      <Text variant="bodyLarge" numberOfLines={1} style={{ flex: 1, minWidth: 1, color: lightColors.textSecondary }}>
        {placeholder}
      </Text>
    </Pressable>
  );
}

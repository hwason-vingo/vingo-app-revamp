/**
 * Figma: Home Tab (43:73) — Default 43:63 (glass pill) / Selected 43:68 (inverse pill).
 * 30px white icon circle (16px icon), label Body/Medium Strong; pl4 pr14 py6 gap6.
 */
import React from 'react';
import { Pressable, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { lightColors, neutral, radius, useTheme } from '../theme';
import { Text } from './Text';

export type HomeTabState = 'Default' | 'Selected';

export interface HomeTabProps {
  label?: string;
  state?: HomeTabState;
  /** 16px icon node shown in the white circle (default: Icon/home). */
  icon?: React.ReactNode;
  onPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function HomeTab({ label = 'Home', state = 'Default', icon, onPress, style }: HomeTabProps) {
  const { colors } = useTheme();
  const selected = state === 'Selected';
  return (
    <Pressable
      onPress={onPress}
      style={[
        {
          flexDirection: 'row',
          alignItems: 'center',
          gap: 6,
          paddingLeft: 4,
          paddingRight: 14,
          paddingVertical: 6,
          borderRadius: radius.full,
          backgroundColor: selected ? colors.bgInverse : colors.bgGlass,
        },
        style,
      ]}
    >
      <View
        style={{
          width: 30,
          height: 30,
          borderRadius: 999,
          backgroundColor: neutral[0],
          alignItems: 'center',
          justifyContent: 'center',
          overflow: 'hidden',
        }}
      >
        {icon ?? <Icon name="home" size={16} color={lightColors.iconPrimary} />}
      </View>
      <Text variant="bodyMediumStrong" color={selected ? 'textInverse' : 'textPrimary'}>
        {label}
      </Text>
    </Pressable>
  );
}

// Figma: Button (6:57) — variants 6:27..6:55 (Variant × Size).
import React from 'react';
import { Pressable, StyleSheet, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, spacing, useTheme, type ColorTokens } from '../theme';
import { Text } from './Text';

export type ButtonVariant = 'Primary' | 'Dark' | 'Secondary' | 'Tertiary' | 'Link';
export type ButtonSize = 'Large' | 'Medium' | 'Small';

export interface ButtonProps {
  label: string;
  variant?: ButtonVariant;
  size?: ButtonSize;
  onPress?: () => void;
  disabled?: boolean;
  fullWidth?: boolean;
  /** Icon names from the Figma Icons page. */
  leadingIcon?: string;
  trailingIcon?: string;
  style?: StyleProp<ViewStyle>;
  accessibilityLabel?: string;
}

const HEIGHT = { Large: 56, Medium: 48, Small: 36 } as const;
const PAD_X = { Large: spacing[24], Medium: spacing[20], Small: spacing[16] } as const;

export function Button({
  label, variant = 'Primary', size = 'Large', onPress, disabled, fullWidth,
  leadingIcon, trailingIcon, style, accessibilityLabel,
}: ButtonProps) {
  const { colors } = useTheme();
  const small = size === 'Small';
  const link = variant === 'Link';

  const bg = (pressed: boolean): string => {
    switch (variant) {
      case 'Primary': return pressed ? colors.bgBrandPressed : colors.bgBrand;
      case 'Dark': return colors.bgInverse;
      case 'Secondary': return pressed ? colors.bgSecondary : colors.bgPrimary;
      case 'Tertiary': return pressed ? colors.borderDefault : colors.bgTertiary;
      default: return 'transparent';
    }
  };
  const fg: keyof ColorTokens =
    variant === 'Primary' ? 'textOnBrand' : variant === 'Dark' ? 'textInverse' : 'textPrimary';
  const iconColor = colors[variant === 'Primary' ? 'iconInverse' : variant === 'Dark' ? 'iconInverse' : 'iconPrimary'];
  const iconSize = small ? 16 : 20;

  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={accessibilityLabel ?? label}
      accessibilityState={{ disabled: !!disabled }}
      disabled={disabled}
      onPress={onPress}
      style={({ pressed }) => [
        styles.base,
        {
          height: HEIGHT[size],
          paddingHorizontal: link ? 0 : PAD_X[size],
          backgroundColor: bg(pressed),
          borderRadius: variant === 'Secondary' || variant === 'Tertiary' ? radius.md : radius.full,
          opacity: disabled ? 0.4 : variant === 'Dark' && pressed ? 0.85 : link && pressed ? 0.6 : 1,
        },
        variant === 'Secondary' && { borderWidth: 1, borderColor: colors.borderStrong },
        fullWidth && styles.full,
        style,
      ]}
    >
      {leadingIcon ? <Icon name={leadingIcon as any} size={iconSize} color={iconColor} /> : null}
      <Text
        variant={small ? 'labelButtonSmall' : 'labelButton'}
        color={fg}
        style={link ? styles.underline : undefined}
        numberOfLines={1}
      >
        {label}
      </Text>
      {trailingIcon ? <Icon name={trailingIcon as any} size={iconSize} color={iconColor} /> : null}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: { flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: spacing[8], alignSelf: 'flex-start' },
  full: { alignSelf: 'stretch' },
  underline: { textDecorationLine: 'underline' },
});

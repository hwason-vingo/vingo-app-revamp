import React from 'react';
import { Text as RNText, type TextProps as RNTextProps, type TextStyle } from 'react-native';
import { fontFamily, typography, useTheme, type ColorTokens, type TypographyName } from '../theme';

export interface TextProps extends RNTextProps {
  /** Figma text style name, camelCased, e.g. `bodyMediumStrong` = Body/Medium Strong. */
  variant?: TypographyName;
  /** Semantic colour token key from `ColorTokens`, e.g. `textSecondary`. */
  color?: keyof ColorTokens;
}

export function Text({ variant = 'bodyMedium', color = 'textPrimary', style, ...rest }: TextProps) {
  const { colors } = useTheme();
  const s = typography[variant];
  const base: TextStyle = {
    fontFamily: fontFamily[s.weight],
    fontSize: s.fontSize,
    lineHeight: s.lineHeight,
    letterSpacing: s.letterSpacing,
    color: colors[color],
  };
  return <RNText {...rest} style={[base, style]} />;
}

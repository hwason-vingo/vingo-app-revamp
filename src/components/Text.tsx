import React from 'react';
import { StyleSheet, Text as RNText, type TextProps as RNTextProps, type TextStyle } from 'react-native';
import { fontFamily, textSafety, typography, useTheme, type ColorTokens, type TypographyName } from '../theme';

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

  // Truncated text clips to its line box, so a line height shorter than the
  // glyphs cuts descenders ("g", "y"). Raise it to the safe minimum.
  let safe: TextStyle | null = null;
  if (rest.numberOfLines != null) {
    const { fontSize, lineHeight } = StyleSheet.flatten([base, style]) as TextStyle;
    if (fontSize && lineHeight) {
      const min = Math.ceil(fontSize * textSafety.minClippedLineHeightRatio);
      if (lineHeight < min) safe = { lineHeight: min };
    }
  }

  return <RNText {...rest} style={[base, style, safe]} />;
}

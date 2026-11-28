import React from 'react';
import { Pressable, StyleSheet, View, type ViewStyle } from 'react-native';
import { useChrome } from '../../app/chrome';
import { Icon } from '../../icons/Icon';
import { Text } from '../../components';
import { layout, useTheme } from '../../theme';

/** `y(figmaY)`: top-anchored Figma position (frame top) → real position under the status bar. */
export function usePos() {
  const c = useChrome();
  return {
    chrome: c,
    /** Figma y measured from frame top (content below the 62px status bar). */
    y: (figmaY: number) => c.top + figmaY - layout.statusBarHeight,
    /** Distance from the bottom edge for an element whose Figma bottom edge is `figmaBottom`. */
    b: (figmaBottom: number) => c.bottom + (layout.frameHeight - layout.homeIndicatorHeight - figmaBottom),
  };
}

/** Add an alpha-0 channel to a #RRGGBB token (for gradient fades). */
export const transparent = (hex: string) => (hex.length === 7 ? `${hex}00` : hex);

/** Header of Figma 03–06: back arrow, 4-segment progress, Skip. */
export function StepHeader({ step, onBack, onSkip }: { step: 1 | 2 | 3 | 4; onBack: () => void; onSkip: () => void }) {
  const { colors } = useTheme();
  const { y } = usePos();
  return (
    <>
      <Pressable accessibilityRole="button" accessibilityLabel="Back" onPress={onBack} hitSlop={12}
        style={{ position: 'absolute', left: 24, top: y(74), width: 22, height: 22 }}>
        <Icon name="arrow-left" size={22} color={colors.iconPrimary} />
      </Pressable>
      <View style={{ position: 'absolute', left: 72, top: y(84), flexDirection: 'row', gap: 6 }}>
        {[1, 2, 3, 4].map((i) => (
          <View key={i} style={{ width: 60, height: 4, borderRadius: 2, backgroundColor: i <= step ? colors.bgInverse : colors.bgTertiary }} />
        ))}
      </View>
      <Pressable accessibilityRole="button" onPress={onSkip} hitSlop={12} style={{ position: 'absolute', right: 24, top: y(74) }}>
        <Text variant="bodyMediumStrong" color="textSecondary" style={styles.underline}>Skip</Text>
      </Pressable>
    </>
  );
}

/** Title (28/32) + subtitle (14/20) block at Figma y 120, 354 wide. */
export function Heading({ title, subtitle, gap = 8, style }: { title: string; subtitle: string; gap?: number; style?: ViewStyle }) {
  const { y } = usePos();
  return (
    <View style={[{ position: 'absolute', left: 24, right: 24, top: y(120), gap }, style]}>
      <Text variant="titleXL">{title}</Text>
      <Text variant="bodyMedium" color="textSecondary">{subtitle}</Text>
    </View>
  );
}

/** Wrapper that bottom-anchors a full-width (24px margins) block. `bottomEdge` = Figma bottom edge. */
export function BottomBlock({ bottomEdge, children, style }: { bottomEdge: number; children: React.ReactNode; style?: ViewStyle }) {
  const { b } = usePos();
  return <View style={[{ position: 'absolute', left: 24, right: 24, bottom: b(bottomEdge) }, style]}>{children}</View>;
}

/** Underlined 14 semibold text link. */
export function TextLink({ label, onPress, variant = 'bodyMediumStrong' }: { label: string; onPress: () => void; variant?: 'bodyMediumStrong' | 'bodySmallStrong' }) {
  return (
    <Pressable accessibilityRole="link" onPress={onPress} hitSlop={10}>
      <Text variant={variant} style={styles.underline}>{label}</Text>
    </Pressable>
  );
}

export const styles = StyleSheet.create({
  underline: { textDecorationLine: 'underline' },
});

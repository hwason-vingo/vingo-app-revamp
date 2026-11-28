// Figma: Bid Stepper (12:205) — 354x96: minus / amount + caption / plus.
import React from 'react';
import { Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, useTheme } from '../theme';
import { Text } from './Text';

export interface BidStepperProps {
  amount: string;
  caption?: string;
  onMinus?: () => void;
  onPlus?: () => void;
  /** Minus is disabled at the minimum next bid. */
  minusDisabled?: boolean;
  plusDisabled?: boolean;
  style?: StyleProp<ViewStyle>;
}

export function BidStepper({
  amount, caption = 'Your max bid', onMinus, onPlus, minusDisabled, plusDisabled, style,
}: BidStepperProps) {
  const { colors } = useTheme();
  return (
    <View style={[styles.root, style]}>
      <Pressable
        accessibilityRole="button" accessibilityLabel="Decrease bid"
        disabled={minusDisabled} onPress={onMinus}
        style={[styles.btn, { borderColor: colors.borderSubtle }, minusDisabled && styles.disabled]}
      >
        <Icon name={'minus' as any} size={20} color={minusDisabled ? colors.iconTertiary : colors.iconPrimary} />
      </Pressable>
      <View style={styles.center}>
        <Text variant="priceBid">{amount}</Text>
        <Text variant="captionRegular" color="textSecondary">{caption}</Text>
      </View>
      <Pressable
        accessibilityRole="button" accessibilityLabel="Increase bid"
        disabled={plusDisabled} onPress={onPlus}
        style={[styles.btn, { borderColor: colors.borderDefault }, plusDisabled && styles.disabled]}
      >
        <Icon name={'plus' as any} size={20} color={plusDisabled ? colors.iconTertiary : colors.iconPrimary} />
      </Pressable>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { height: 96, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  center: { alignItems: 'center', gap: 2 },
  btn: { width: 48, height: 48, borderRadius: radius.full, borderWidth: 1, alignItems: 'center', justifyContent: 'center' },
  disabled: { opacity: 0.6 },
});

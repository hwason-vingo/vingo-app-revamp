/**
 * Figma: Highlight Row (11:62) — 354 wide, 28px icon (trophy), gap 20, title + description.
 */
import React from 'react';
import { StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { useTheme } from '../theme';
import { Text } from './Text';

export interface HighlightRowProps {
  title?: string;
  description?: string;
  /** Icon name (default `trophy`). Ignored when `icon` is given. */
  iconName?: React.ComponentProps<typeof Icon>['name'];
  /** Custom leading node (Figma `icon` slot, 28x28). */
  icon?: React.ReactNode;
  style?: StyleProp<ViewStyle>;
}

export function HighlightRow({
  title = 'Top 5% of listings',
  description = 'Clear photos, honest condition notes and a seller who replies fast.',
  iconName = 'trophy',
  icon,
  style,
}: HighlightRowProps) {
  const { colors } = useTheme();
  return (
    <View style={[styles.root, style]}>
      {icon ?? <Icon name={iconName} size={28} color={colors.iconPrimary} />}
      <View style={styles.texts}>
        <Text variant="bodyMediumStrong">{title}</Text>
        <Text variant="bodySmall" color="textSecondary">
          {description}
        </Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { width: 354, flexDirection: 'row', alignItems: 'flex-start', gap: 20 },
  texts: { flex: 1, minWidth: 1, gap: 2 },
});

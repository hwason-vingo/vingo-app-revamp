// Figma: Section Header (6:104) — 354x40, title + optional subtitle + round arrow.
import React from 'react';
import { Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, useTheme } from '../theme';
import { Text } from './Text';

export interface SectionHeaderProps {
  title: string;
  subtitle?: string;
  showSubtitle?: boolean;
  showArrow?: boolean;
  onArrowPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function SectionHeader({
  title, subtitle, showSubtitle = true, showArrow = true, onArrowPress, style,
}: SectionHeaderProps) {
  const { colors } = useTheme();
  return (
    <View style={[styles.row, style]}>
      <View style={styles.texts}>
        <Text variant="headingSection" numberOfLines={1}>{title}</Text>
        {showSubtitle && subtitle ? (
          <Text variant="bodySmall" color="textSecondary" numberOfLines={1}>{subtitle}</Text>
        ) : null}
      </View>
      {showArrow ? (
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={`See all ${title}`}
          onPress={onArrowPress}
          style={[styles.arrow, { backgroundColor: colors.bgTertiary }]}
        >
          <Icon name={'arrow-right' as any} size={16} color={colors.iconPrimary} />
        </Pressable>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { height: 40, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  texts: { flex: 1, minWidth: 1, gap: 2 },
  arrow: { width: 32, height: 32, borderRadius: radius.full, alignItems: 'center', justifyContent: 'center' },
});

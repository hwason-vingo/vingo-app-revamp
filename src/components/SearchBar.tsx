// Figma: Search Bar (6:103) — Type=Home 6:86 / Results 6:91. Default width 354 (fills when `width` omitted in a stretch parent).
import React from 'react';
import { Pressable, StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, shadow, spacing, useTheme } from '../theme';
import { Text } from './Text';

export type SearchBarType = 'Home' | 'Results';

export interface SearchBarProps {
  type?: SearchBarType;
  /** Home: placeholder text. */
  placeholder?: string;
  /** Results: query line. */
  query?: string;
  /** Results: applied filters line. */
  filters?: string;
  width?: number | `${number}%`;
  onPress?: () => void;
  onFilterPress?: () => void;
  style?: StyleProp<ViewStyle>;
}

export function SearchBar({
  type = 'Home', placeholder = 'Start your search', query = 'iPhone 15 Pro',
  filters = 'Under ₹70k · Like new · 5 km', width = 354, onPress, onFilterPress, style,
}: SearchBarProps) {
  const { colors } = useTheme();
  const results = type === 'Results';
  return (
    <Pressable
      accessibilityRole="search"
      onPress={onPress}
      style={[
        styles.base,
        { width, backgroundColor: colors.bgPrimary },
        shadow('search'),
        results ? styles.results : styles.home,
        style,
      ]}
    >
      <Icon name={'search' as any} size={20} color={colors.iconPrimary} />
      {results ? (
        <>
          <View style={styles.texts}>
            <Text variant="bodyMediumStrong" numberOfLines={1}>{query}</Text>
            <Text variant="captionRegular" color="textSecondary" numberOfLines={1}>{filters}</Text>
          </View>
          <Pressable
            accessibilityRole="button"
            accessibilityLabel="Filters"
            onPress={onFilterPress}
            style={[styles.filter, { borderColor: colors.borderDefault }]}
          >
            <Icon name={'sliders' as any} size={18} color={colors.iconPrimary} />
          </Pressable>
        </>
      ) : (
        <Text variant="bodyMediumStrong">{placeholder}</Text>
      )}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  base: { height: 60, borderRadius: radius.full, flexDirection: 'row', alignItems: 'center' },
  home: { gap: spacing[8], justifyContent: 'center' },
  results: { gap: spacing[12], paddingLeft: 20, paddingRight: 8 },
  texts: { flex: 1, minWidth: 1 },
  filter: {
    width: 44, height: 44, borderRadius: radius.full, borderWidth: 1,
    alignItems: 'center', justifyContent: 'center',
  },
});

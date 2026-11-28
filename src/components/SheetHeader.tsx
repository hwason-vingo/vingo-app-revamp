// Figma: Sheet Header (12:198) — 402x72, grabber + close + centred title, top radius 32.
import React from 'react';
import { Pressable, StyleSheet, View } from 'react-native';
import { Icon } from '../icons/Icon';
import { layout, radius, useTheme } from '../theme';
import { Text } from './Text';

export interface SheetHeaderProps {
  title: string;
  onClose?: () => void;
  width?: number;
}

export function SheetHeader({ title, onClose, width = layout.frameWidth }: SheetHeaderProps) {
  const { colors } = useTheme();
  return (
    <View style={[styles.root, { width, backgroundColor: colors.bgPrimary }]}>
      <View style={[styles.grabber, { backgroundColor: colors.bgTertiary }]} />
      <View style={styles.row}>
        <Pressable accessibilityRole="button" accessibilityLabel="Close" onPress={onClose} hitSlop={12}>
          <Icon name={'close' as any} size={20} color={colors.iconPrimary} />
        </Pressable>
        <Text variant="bodyLargeStrong">{title}</Text>
        <View style={styles.spacer} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    height: 72, paddingTop: 8, alignItems: 'center', gap: 10,
    borderTopLeftRadius: radius.sheet, borderTopRightRadius: radius.sheet,
  },
  grabber: { width: 36, height: 5, borderRadius: 3 },
  row: { width: '100%', paddingHorizontal: 24, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
  spacer: { width: 20, height: 20 },
});

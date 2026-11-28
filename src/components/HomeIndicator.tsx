// Figma: Home Indicator (6:25) — 402x34, 144x5 bar at top 21. Visual only.
import React from 'react';
import { StyleSheet, View } from 'react-native';
import { layout, useTheme } from '../theme';

export function HomeIndicator({ width = layout.frameWidth }: { width?: number }) {
  const { colors } = useTheme();
  return (
    <View style={[styles.root, { width }]} pointerEvents="none">
      <View style={[styles.bar, { backgroundColor: colors.bgInverse }]} />
    </View>
  );
}

const styles = StyleSheet.create({
  root: { height: layout.homeIndicatorHeight, alignItems: 'center' },
  bar: { position: 'absolute', top: 21, width: 144, height: 5, borderRadius: 3 },
});

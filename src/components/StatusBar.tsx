// Figma: Status Bar (6:2 Dark / 6:13 Light) — 402x62 fake iOS status bar, visual only.
import React from 'react';
import { StyleSheet, Text as RNText, View } from 'react-native';
import Svg, { Path, Rect } from 'react-native-svg';
import { fontFamily, layout, neutral, useTheme } from '../theme';

export type StatusBarStyle = 'Dark' | 'Light';

export interface StatusBarProps {
  style?: StatusBarStyle;
  /** Clock text; Figma shows 9:41. */
  time?: string;
  width?: number;
}

export function StatusBar({ style = 'Dark', time = '9:41', width = layout.frameWidth }: StatusBarProps) {
  const { colors } = useTheme();
  const ink = style === 'Light' ? neutral[0] : colors.textPrimary;
  return (
    <View style={[styles.root, { width }]} pointerEvents="none">
      <RNText style={[styles.time, { color: ink }]}>{time}</RNText>
      {/* Indicators 78x14 at right (Figma: left 296, top 24 in a 402 frame → 28px from right) */}
      <View style={styles.indicators}>
        <Svg width={78} height={14} viewBox="0 0 78 14">
          {/* signal */}
          <Rect x={0} y={9} width={3} height={4} rx={1} fill={ink} />
          <Rect x={5} y={6} width={3} height={7} rx={1} fill={ink} />
          <Rect x={10} y={3} width={3} height={10} rx={1} fill={ink} />
          <Rect x={15} y={0} width={3} height={13} rx={1} fill={ink} />
          {/* wifi */}
          <Path d="M33.5 12.2a1.4 1.4 0 1 0 0-2.8 1.4 1.4 0 0 0 0 2.8Z" fill={ink} />
          <Path d="M29.6 7.6a5.5 5.5 0 0 1 7.8 0l-1.2 1.3a3.8 3.8 0 0 0-5.4 0l-1.2-1.3Z" fill={ink} />
          <Path d="M26.6 4.7a9.7 9.7 0 0 1 13.8 0l-1.2 1.3a8 8 0 0 0-11.4 0l-1.2-1.3Z" fill={ink} />
          {/* battery */}
          <Rect x={50.5} y={0.5} width={24} height={13} rx={4} stroke={ink} strokeOpacity={0.4} fill="none" />
          <Rect x={52} y={2} width={21} height={10} rx={2.7} fill={ink} />
          <Path d="M76 4.8v4.4c.9-.4 1.6-1.3 1.6-2.2S76.9 5.2 76 4.8Z" fill={ink} fillOpacity={0.45} />
        </Svg>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { height: layout.statusBarHeight },
  time: { position: 'absolute', left: 52, top: 20, fontFamily: fontFamily.SemiBold, fontSize: 17 },
  indicators: { position: 'absolute', right: 28, top: 24, width: 78, height: 14 },
});

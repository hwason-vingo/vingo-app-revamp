/**
 * Figma: Rating Trio (11:70) — 354 wide, py12: rating + 5 stars | laurel "Vingo verified" | count + label.
 */
import React from 'react';
import { StyleSheet, View, type StyleProp, type ViewStyle } from 'react-native';
import Svg, { G, Path } from 'react-native-svg';
import { Icon } from '../icons/Icon';
import { useTheme } from '../theme';
import { Text } from './Text';

export interface RatingTrioProps {
  rating?: string;
  count?: string;
  countLabel?: string;
  /** Centre text; use "\n" for the line break. */
  laurelText?: string;
  style?: StyleProp<ViewStyle>;
}

const LEAVES_L = [
  'M12.07 35.1C10.4833 31.7933 8.22667 31.2467 5.3 33.46C6.89333 36.76 9.15 37.3067 12.07 35.1Z',
  'M9.28 30.03C8.29333 26.6633 6.24667 25.8 3.14 27.44C4.12667 30.8067 6.17333 31.67 9.28 30.03Z',
  'M7.45 24.77C7.09 21.4367 5.31333 20.28 2.12 21.3C2.48 24.6333 4.25667 25.79 7.45 24.77Z',
  'M6.6 19.3C6.82 16.1067 5.34667 14.7233 2.18 15.15C1.95333 18.3367 3.42667 19.72 6.6 19.3Z',
  'M6.71 13.63C7.43 10.6767 6.27 9.14333 3.23 9.03C2.51 11.9833 3.67 13.5167 6.71 13.63Z',
  'M10.46 32.42C13.0333 31.1467 13.3867 29.4233 11.52 27.25C8.94667 28.5167 8.59333 30.24 10.46 32.42Z',
  'M8.07 26.9C10.6967 26.1533 11.3233 24.6 9.95 22.24C7.31667 22.98 6.69 24.5333 8.07 26.9Z',
  'M6.77 21.14C9.35667 20.92 10.22 19.5867 9.36 17.14C6.77333 17.36 5.91 18.6933 6.77 21.14Z',
  'M6.58 15.16C9.02667 15.4067 10.0633 14.3133 9.69 11.88C7.23667 11.6333 6.2 12.7267 6.58 15.16Z',
  'M7.68 8.15C10.3667 6.76333 10.8533 4.82333 9.14 2.33C6.45333 3.71667 5.96667 5.65667 7.68 8.15Z',
];
const LEAVES_R = [
  'M9.93 35.1C11.5167 31.7933 13.7733 31.2467 16.7 33.46C15.1067 36.76 12.85 37.3067 9.93 35.1Z',
  'M12.72 30.03C13.7067 26.6633 15.7533 25.8 18.86 27.44C17.8733 30.8067 15.8267 31.67 12.72 30.03Z',
  'M14.55 24.77C14.91 21.4367 16.6867 20.28 19.88 21.3C19.52 24.6333 17.7433 25.79 14.55 24.77Z',
  'M15.4 19.3C15.18 16.1067 16.6533 14.7233 19.82 15.15C20.0467 18.3367 18.5733 19.72 15.4 19.3Z',
  'M15.29 13.63C14.57 10.6767 15.73 9.14333 18.77 9.03C19.49 11.9833 18.33 13.5167 15.29 13.63Z',
  'M11.54 32.42C8.96667 31.1467 8.61333 29.4233 10.48 27.25C13.0533 28.5167 13.4067 30.24 11.54 32.42Z',
  'M13.93 26.9C11.3033 26.1533 10.6767 24.6 12.05 22.24C14.6833 22.98 15.31 24.5333 13.93 26.9Z',
  'M15.23 21.14C12.6433 20.92 11.78 19.5867 12.64 17.14C15.2267 17.36 16.09 18.6933 15.23 21.14Z',
  'M15.42 15.16C12.9733 15.4067 11.9367 14.3133 12.31 11.88C14.7633 11.6333 15.8 12.7267 15.42 15.16Z',
  'M14.32 8.15C11.6333 6.76333 11.1467 4.82333 12.86 2.33C15.5467 3.71667 16.0333 5.65667 14.32 8.15Z',
];

function Laurel({ side, color }: { side: 'L' | 'R'; color: string }) {
  const stem = side === 'L' ? 'M15 39C6 28.3333 3.70667 17.5167 8.12 6.55' : 'M7 39C16 28.3333 18.2933 17.5167 13.88 6.55';
  return (
    <Svg width={22} height={40} viewBox="0 0 22 40">
      <G>
        <Path d={stem} stroke={color} strokeWidth={1.3} strokeLinecap="round" fill="none" />
        {(side === 'L' ? LEAVES_L : LEAVES_R).map((d) => (
          <Path key={d} d={d} fill={color} />
        ))}
      </G>
    </Svg>
  );
}

export function RatingTrio({
  rating = '4.92',
  count = '18',
  countLabel = 'Bids',
  laurelText = 'Vingo\nverified',
  style,
}: RatingTrioProps) {
  const { colors } = useTheme();
  return (
    <View style={[styles.root, style]}>
      <View style={styles.side}>
        <Text variant="titleMedium">{rating}</Text>
        <View style={styles.stars}>
          {[0, 1, 2, 3, 4].map((i) => (
            <Icon key={i} name="star" size={10} color={colors.iconPrimary} />
          ))}
        </View>
      </View>
      <View style={styles.center}>
        <Laurel side="L" color={colors.iconPrimary} />
        <Text variant="bodyLargeStrong" style={styles.laurelText}>
          {laurelText}
        </Text>
        <Laurel side="R" color={colors.iconPrimary} />
      </View>
      <View style={[styles.side, { gap: 0 }]}>
        <Text variant="titleMedium">{count}</Text>
        <Text variant="captionStrong">{countLabel}</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { width: 354, flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between', paddingVertical: 12 },
  side: { width: 80, alignItems: 'center', gap: 2 },
  stars: { flexDirection: 'row', gap: 1 },
  center: { flexDirection: 'row', alignItems: 'center', gap: 6 },
  laurelText: { textAlign: 'center', lineHeight: 20 },
});

import React, { useEffect, useRef } from 'react';
import { Animated, Easing, Pressable, StyleSheet, View } from 'react-native';
import { radius, shadow, useTheme } from '../theme';

/** Dimmed backdrop (token bg/scrim). Tap to dismiss. */
export function Scrim({ onPress, children }: { onPress?: () => void; children?: React.ReactNode }) {
  const { colors } = useTheme();
  return (
    <View style={StyleSheet.absoluteFill}>
      <Pressable style={[StyleSheet.absoluteFill, { backgroundColor: colors.bgScrim }]} onPress={onPress} />
      {children}
    </View>
  );
}

/** Bottom sheet (Figma "Sheet", radius/sheet 32 on top corners, Elevation/4). Slides up on mount. */
export function BottomSheet({ height, onDismiss, children }: { height: number; onDismiss?: () => void; children: React.ReactNode }) {
  const { colors } = useTheme();
  const y = useRef(new Animated.Value(height)).current;
  useEffect(() => {
    Animated.timing(y, { toValue: 0, duration: 280, easing: Easing.out(Easing.cubic), useNativeDriver: true }).start();
  }, [y]);
  return (
    <Scrim onPress={onDismiss}>
      <Animated.View
        style={[
          styles.sheet,
          shadow('sheet'),
          { height, backgroundColor: colors.bgPrimary, transform: [{ translateY: y }] },
        ]}
      >
        {children}
      </Animated.View>
    </Scrim>
  );
}

const styles = StyleSheet.create({
  sheet: {
    position: 'absolute', left: 0, right: 0, bottom: 0,
    borderTopLeftRadius: radius.sheet, borderTopRightRadius: radius.sheet, overflow: 'hidden',
  },
});

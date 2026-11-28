// Figma: Slide to confirm (17:305) — 354x60 brand pill, 52px thumb. Real drag gesture (PanResponder).
import React, { useCallback, useMemo, useRef, useState } from 'react';
import { Animated, PanResponder, StyleSheet, View, type LayoutChangeEvent, type StyleProp, type ViewStyle } from 'react-native';
import { Icon } from '../icons/Icon';
import { radius, useTheme } from '../theme';
import { Text } from './Text';

export interface SlideToConfirmProps {
  label?: string;
  onConfirm: () => void;
  /** Fraction of the track that must be covered to confirm. Default 0.85. */
  threshold?: number;
  disabled?: boolean;
  /** Spring the thumb back to the start after confirming. Default false (stays at the end). */
  resetAfterConfirm?: boolean;
  style?: StyleProp<ViewStyle>;
}

const HEIGHT = 60;
const PAD = 4;
const THUMB = 52;

export function SlideToConfirm({
  label = 'Slide to place bid', onConfirm, threshold = 0.85, disabled, resetAfterConfirm = false, style,
}: SlideToConfirmProps) {
  const { colors } = useTheme();
  const x = useRef(new Animated.Value(0)).current;
  const [trackW, setTrackW] = useState(354);
  const max = Math.max(1, trackW - THUMB - PAD * 2);
  const done = useRef(false);

  const onLayout = useCallback((e: LayoutChangeEvent) => setTrackW(e.nativeEvent.layout.width), []);

  const pan = useMemo(
    () =>
      PanResponder.create({
        onStartShouldSetPanResponder: () => !disabled && !done.current,
        onMoveShouldSetPanResponder: () => !disabled && !done.current,
        onPanResponderTerminationRequest: () => false,
        onPanResponderMove: (_, g) => x.setValue(Math.min(max, Math.max(0, g.dx))),
        onPanResponderRelease: (_, g) => {
          if (g.dx / max >= threshold) {
            done.current = true;
            Animated.timing(x, { toValue: max, duration: 120, useNativeDriver: true }).start(() => {
              onConfirm();
              if (resetAfterConfirm) {
                done.current = false;
                Animated.spring(x, { toValue: 0, useNativeDriver: true }).start();
              }
            });
          } else {
            Animated.spring(x, { toValue: 0, useNativeDriver: true, bounciness: 6 }).start();
          }
        },
        onPanResponderTerminate: () => Animated.spring(x, { toValue: 0, useNativeDriver: true }).start(),
      }),
    [disabled, max, threshold, onConfirm, resetAfterConfirm, x],
  );

  const labelOpacity = x.interpolate({ inputRange: [0, max * 0.6], outputRange: [1, 0], extrapolate: 'clamp' });

  return (
    <View
      onLayout={onLayout}
      accessibilityRole="adjustable"
      accessibilityLabel={label}
      accessibilityActions={[{ name: 'activate', label }]}
      onAccessibilityAction={() => !disabled && onConfirm()}
      style={[styles.root, { backgroundColor: colors.bgBrand, opacity: disabled ? 0.4 : 1 }, style]}
    >
      <Animated.View style={[styles.labelWrap, { opacity: labelOpacity }]} pointerEvents="none">
        <Text variant="labelButton" color="textOnBrand">{label}</Text>
      </Animated.View>
      <Animated.View
        {...pan.panHandlers}
        style={[styles.thumb, { backgroundColor: colors.bgPrimary, transform: [{ translateX: x }] }]}
      >
        <Icon name={'arrow-right' as any} size={22} color={colors.iconBrand} />
      </Animated.View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { height: HEIGHT, borderRadius: radius.full, overflow: 'hidden', alignSelf: 'stretch' },
  // Label is centred in the track to the right of the resting thumb.
  labelWrap: {
    ...StyleSheet.absoluteFill, paddingLeft: PAD + THUMB, alignItems: 'center', justifyContent: 'center',
  },
  thumb: {
    position: 'absolute', left: PAD, top: PAD, width: THUMB, height: THUMB, borderRadius: 26,
    alignItems: 'center', justifyContent: 'center',
  },
});

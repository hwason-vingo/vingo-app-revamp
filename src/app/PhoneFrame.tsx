import React from 'react';
import { Platform, View, useWindowDimensions } from 'react-native';
import { layout } from '../theme';

/**
 * Web preview: the app is shown inside a 402 × 874 device frame (the exact size of every
 * Figma frame), scaled down to fit short windows. `?bare=1` removes the bezel (used by
 * scripts/shot.mjs for pixel diffs). `side` is rendered outside the device (top-left of page).
 * iOS / Android: pass-through so the app fills the real screen.
 */
export function PhoneFrame({ children, side }: { children: React.ReactNode; side?: React.ReactNode }) {
  const { width, height } = useWindowDimensions();
  if (Platform.OS !== 'web') return <>{children}</>;

  const bare = typeof window !== 'undefined' && new URLSearchParams(window.location.search).has('bare');
  const scale = Math.min(1, (height - 32) / layout.frameHeight, (width - 32) / layout.frameWidth);
  return (
    <View style={{ flex: 1, alignItems: 'center', justifyContent: 'center', backgroundColor: bare ? '#fff' : '#E9E9EE' }}>
      <View
        style={[
          { width: layout.frameWidth, height: layout.frameHeight, transform: [{ scale }], overflow: 'hidden', backgroundColor: '#fff' },
          bare ? null : { borderRadius: 48, boxShadow: '0 24px 80px rgba(0,0,0,0.18), 0 0 0 10px #111' } as object,
        ]}
      >
        {children}
      </View>
      {!bare && side ? <View style={{ position: 'absolute', top: 12, left: 12 }}>{side}</View> : null}
    </View>
  );
}

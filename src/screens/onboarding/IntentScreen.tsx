// Figma "03 What brings you here" 13:107. NOTE: the Figma frame is at 21% opacity (looks like a
// leftover in the file); built at full opacity. Selection cards: buy / sell / both.
import React, { useState } from 'react';
import { Image, Pressable, View } from 'react-native';
import { useNav } from '../../app/nav';
import { ScreenFrame } from '../../app/chrome';
import { Button, Text } from '../../components';
import { objects3d } from '../../assets/images';
import { Icon } from '../../icons/Icon';
import { radius, useTheme } from '../../theme';
import { INTENT_OPTIONS, flow, type Intent } from './data';
import { BottomBlock, Heading, StepHeader, usePos } from './parts';

export function IntentScreen() {
  const nav = useNav();
  const { colors, isDark } = useTheme();
  const { y } = usePos();
  const [intent, setIntent] = useState<Intent>(flow.intent);
  const choose = (k: Intent) => { flow.intent = k; setIntent(k); };
  return (
    <ScreenFrame statusBar="Dark">
      <StepHeader step={1} onBack={() => nav.go('login')} onSkip={() => nav.go('interests')} />
      <Heading title="What brings you to Vingo?" subtitle="This only decides where you land. Switch any time from Profile." />

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(244), gap: 16 }}>
        {INTENT_OPTIONS.map((o) => {
          const on = o.key === intent;
          return (
            <Pressable key={o.key} accessibilityRole="radio" accessibilityState={{ selected: on }} onPress={() => choose(o.key)}
              style={{ height: 128, borderRadius: radius.xl, backgroundColor: colors.bgPrimary, overflow: 'hidden' }}>
              <View style={{ position: 'absolute', left: 20, top: 22 }}>
                <Text variant="titleSmall">{o.title}</Text>
              </View>
              <Text variant="bodySmall" color="textSecondary" style={{ position: 'absolute', left: 20, top: 52, width: 190 }}>{o.body}</Text>
              <View style={{ position: 'absolute', left: 234, top: 8, width: 112, height: 112, borderRadius: radius.lg, overflow: 'hidden', backgroundColor: colors[o.surface] }}>
                <Image source={objects3d[o.art[0]]} resizeMode="contain" style={{ position: 'absolute', left: 4, top: 20, width: 76, height: 85.5, mixBlendMode: isDark ? 'normal' : 'multiply' }} />
                <Image source={objects3d[o.art[1]]} resizeMode="contain" style={{ position: 'absolute', left: 48, top: 40, width: 64, height: 72, mixBlendMode: isDark ? 'normal' : 'multiply' }} />
              </View>
              {on && (
                <View style={{ position: 'absolute', left: 314, top: 16, width: 24, height: 24, borderRadius: 12, backgroundColor: colors.bgInverse, alignItems: 'center', justifyContent: 'center' }}>
                  <Icon name="check" size={14} color={colors.iconInverse} />
                </View>
              )}
              {/* border drawn on top (2px strong when selected, 1px default otherwise) */}
              <View pointerEvents="none" style={{ position: 'absolute', inset: 0, borderRadius: radius.xl, borderWidth: on ? 2 : 1, borderColor: on ? colors.borderStrong : colors.borderDefault }} />
            </Pressable>
          );
        })}
      </View>

      <BottomBlock bottomEdge={824}>
        <Button label="Continue" variant="Dark" fullWidth onPress={() => nav.go('interests')} />
      </BottomBlock>
    </ScreenFrame>
  );
}

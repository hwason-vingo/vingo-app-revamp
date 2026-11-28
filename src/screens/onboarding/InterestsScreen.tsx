// Figma "04 Pick interests" 13:156 (3D-object tiles, multi-select) and
// "C · 03 Pick interests" 41:180 (variant C: photo tiles, brand selection ring, 2-segment progress).
import React, { useState } from 'react';
import { Image, Pressable, View } from 'react-native';
import { useNav } from '../../app/nav';
import { ScreenFrame, useChrome, useEmbedded } from '../../app/chrome';
import { useFlow, useStepNav } from './flowContext';
import { Button, Text } from '../../components';
import { objects3d, photos } from '../../assets/images';
import { Icon } from '../../icons/Icon';
import { radius, useTheme } from '../../theme';
import { INTERESTS, INTERESTS_MIN, INTERESTS_PICKED_DEFAULT } from './data';
import { BottomBlock, Heading, StepHeader, usePos } from './parts';

function useSelection() {
  const flow = useFlow();
  const [picked, setPicked] = useState<string[]>(INTERESTS_PICKED_DEFAULT);
  const toggle = (k: string) => setPicked((p) => (p.includes(k) ? p.filter((x) => x !== k) : [...p, k]));
  return flow ? { picked: flow.picked, toggle: flow.toggle } : { picked, toggle };
}

function Check({ size, icon, left, top }: { size: number; icon: number; left: number; top: number }) {
  const { colors } = useTheme();
  return (
    <View style={{ position: 'absolute', left, top, width: size, height: size, borderRadius: size / 2, backgroundColor: colors.bgInverse, alignItems: 'center', justifyContent: 'center' }}>
      <Icon name="check" size={icon} color={colors.iconInverse} />
    </View>
  );
}

/** Footer: "N picked" + Continue (Figma 13:225: 112 tall, top hairline). */
function PickFooter({ count, onContinue, height, textTop, btnTop }: { count: number; onContinue: () => void; height: number; textTop: number; btnTop: number }) {
  const { colors } = useTheme();
  const { bottom } = useChrome();
  return (
    <View style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: height - 34 + bottom, borderTopWidth: 1, borderTopColor: colors.borderSubtle, backgroundColor: colors.bgPrimary }}>
      <Text variant="bodyMediumStrong" style={{ position: 'absolute', left: 24, top: textTop }}>{`${count} picked`}</Text>
      <Button label="Continue" variant="Dark" disabled={count < INTERESTS_MIN} onPress={onContinue} style={{ position: 'absolute', right: 24, top: btnTop }} />
    </View>
  );
}

export function InterestsScreen() {
  const nav = useNav();
  const { colors } = useTheme();
  const { y } = usePos();
  const { picked, toggle } = useSelection();
  const go = () => nav.go('area');
  return (
    <ScreenFrame statusBar="Dark">
      <StepHeader step={2} onBack={() => nav.go('intent')} onSkip={go} />
      <Heading title="Pick what you're into" subtitle="We'll put these first on Explore. Choose 3 or more." />
      {INTERESTS.map((it, i) => {
        const on = picked.includes(it.key);
        const col = i % 3; const row = Math.floor(i / 3);
        return (
          <Pressable key={it.key} accessibilityRole="checkbox" accessibilityState={{ checked: on }} onPress={() => toggle(it.key)}
            style={{ position: 'absolute', left: 24 + col * 122, top: y(230 + row * 150), width: 110, alignItems: 'center' }}>
            <View style={{ width: 110, height: 104, borderRadius: radius.lg, overflow: 'hidden', backgroundColor: colors[it.surface] }}>
              <Image source={objects3d[it.art]} resizeMode="contain" style={{ position: 'absolute', left: 15, top: 6, width: 80, height: 90, mixBlendMode: 'multiply' }} />
              {on && <Check size={22} icon={12} left={82} top={6} />}
              {on && <View pointerEvents="none" style={{ position: 'absolute', inset: 0, borderRadius: radius.lg, borderWidth: 2, borderColor: colors.borderStrong }} />}
            </View>
            <Text variant="bodySmallStrong" style={{ marginTop: 8 }}>{it.label}</Text>
          </Pressable>
        );
      })}
      {/* "More" tile */}
      <View style={{ position: 'absolute', left: 24 + 2 * 122, top: y(230 + 2 * 150), width: 110, alignItems: 'center' }}>
        <View style={{ width: 110, height: 104, borderRadius: radius.lg, borderWidth: 1, borderColor: colors.borderDefault, alignItems: 'center', justifyContent: 'center' }}>
          <Icon name="grid" size={28} color={colors.iconSecondary} />
        </View>
        <Text variant="bodySmallStrong" style={{ marginTop: 8 }}>More</Text>
      </View>
      <PickFooter count={picked.length} onContinue={go} height={112} textTop={29} btnTop={13} />
    </ScreenFrame>
  );
}

/** Variant C: photo tiles. Figma only draws 8 tiles + "More", same as A. */
export function InterestsScreenC() {
  const nav = useNav();
  const step = useStepNav();
  const embedded = useEmbedded();
  const { colors } = useTheme();
  const { y } = usePos();
  const { picked, toggle } = useSelection();
  const go = () => step('area-c');
  return (
    <ScreenFrame statusBar="Dark">
      <Pressable accessibilityRole="button" accessibilityLabel="Back" onPress={() => step('login-c')} hitSlop={12} style={{ position: 'absolute', left: 24, top: y(74) }}>
        <Icon name="arrow-left" size={24} color={colors.iconPrimary} />
      </Pressable>
      <View style={{ position: 'absolute', left: 72, top: y(84), width: 258, flexDirection: 'row', gap: 4 }}>
        <View style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: colors.textPrimary }} />
        <View style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: colors.borderDefault }} />
      </View>
      <Pressable accessibilityRole="button" onPress={go} hitSlop={12} style={{ position: 'absolute', right: 24, top: y(73) }}>
        <Text variant="bodySmallStrong" style={{ textDecorationLine: 'underline' }}>Skip</Text>
      </Pressable>
      <Heading title="Pick what you're into" subtitle="We'll put these first on Explore. Choose 3 or more." gap={8} style={{ top: y(120) }} />
      {INTERESTS.map((it, i) => {
        const on = picked.includes(it.key);
        const col = i % 3; const row = Math.floor(i / 3);
        return (
          <Pressable key={it.key} accessibilityRole="checkbox" accessibilityState={{ checked: on }} onPress={() => toggle(it.key)}
            style={{ position: 'absolute', left: 24 + col * 122, top: y(208 + row * 146), width: 110, alignItems: 'center' }}>
            <View style={{ width: 110, height: 110, borderRadius: 20, overflow: 'hidden' }}>
              {!embedded && <Image source={photos[it.photo]} resizeMode="cover" style={{ width: 110, height: 110 }} />}
              {!embedded && on && <View pointerEvents="none" style={{ position: 'absolute', inset: 0, borderRadius: 20, borderWidth: 2.5, borderColor: colors.borderBrand }} />}
              {!embedded && on && <Check size={22} icon={12} left={82} top={6} />}
            </View>
            <Text variant="bodySmallStrong" style={{ marginTop: 8 }}>{it.label}</Text>
          </Pressable>
        );
      })}
      <View style={{ position: 'absolute', left: 24 + 2 * 122, top: y(208 + 2 * 146), width: 110, alignItems: 'center' }}>
        <View style={{ width: 110, height: 110, borderRadius: 20, backgroundColor: colors.bgSecondary, alignItems: 'center', justifyContent: 'center' }}>
          <Icon name="grid" size={24} color={colors.iconSecondary} />
        </View>
        <Text variant="bodySmallStrong" style={{ marginTop: 8 }}>More</Text>
      </View>
      <PickFooter count={picked.length} onContinue={go} height={136} textTop={37} btnTop={23} />
    </ScreenFrame>
  );
}

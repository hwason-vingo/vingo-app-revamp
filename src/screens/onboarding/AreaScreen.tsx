// Figma "05 Your area" 13:231 and "C · 04 Your area" 41:182 (variant C: taller map with photo pins).
import React, { useState } from 'react';
import { Image, Pressable, TextInput, View, Platform, type ViewStyle } from 'react-native';
import Svg, { Ellipse, G, Rect } from 'react-native-svg';
import { useNav } from '../../app/nav';
import { ScreenFrame, useEmbedded } from '../../app/chrome';
import { useStepNav } from './flowContext';
import { Button, Text } from '../../components';
import { photos, type PhotoName } from '../../assets/images';
import { Icon } from '../../icons/Icon';
import { fontFamily, radius, shadow, typography, useTheme } from '../../theme';
import { onboardingAssets } from './assets';
import { MAP_PARK_GREEN, PINCODE_DEFAULT } from './data';
import { BottomBlock, Heading, StepHeader, TextLink, usePos } from './parts';

/** Pincode field (Figma 13:270): real text input, label above. */
function PincodeField({ value, onChange, top }: { value: string; onChange: (v: string) => void; top: number }) {
  const { colors } = useTheme();
  const t = typography.bodyLarge;
  return (
    <View style={{ position: 'absolute', left: 24, right: 24, top, borderWidth: 1, borderColor: colors.borderDefault, borderRadius: radius.md, paddingHorizontal: 16, paddingVertical: 12, gap: 2 }}>
      <Text variant="captionRegular" color="textSecondary">Pincode</Text>
      <TextInput
        value={value} onChangeText={onChange} keyboardType="default" selectionColor={colors.borderBrand}
        accessibilityLabel="Pincode"
        style={[{ padding: 0, margin: 0, height: 24, color: colors.textPrimary, fontFamily: fontFamily[t.weight], fontSize: t.fontSize, lineHeight: t.lineHeight }, Platform.OS === 'web' ? ({ outlineStyle: 'none' } as any) : null]}
      />
    </View>
  );
}

function DeliveryChip({ left, top }: { left: number; top: number }) {
  const { colors } = useTheme();
  return (
    <View style={[{ position: 'absolute', left, top, height: 28, paddingHorizontal: 12, borderRadius: radius.full, backgroundColor: colors.bgPrimary, justifyContent: 'center' }, shadow('card')]}>
      <Text variant="captionStrong">Delivery in 5 km · by tomorrow</Text>
    </View>
  );
}

function HomePin({ left, top }: { left: number; top: number }) {
  const { colors } = useTheme();
  return (
    <View style={[{ position: 'absolute', left, top, width: 48, height: 48, borderRadius: 24, backgroundColor: colors.bgInverse, alignItems: 'center', justifyContent: 'center' }, shadow('floating')]}>
      <Icon name="home" size={22} color={colors.iconInverse} />
    </View>
  );
}

function UseLocation({ top, onPress }: { top: number; onPress: () => void }) {
  const { colors } = useTheme();
  return (
    <View style={{ position: 'absolute', left: 24, top, flexDirection: 'row', alignItems: 'center', gap: 8 }}>
      <Icon name="pin" size={20} color={colors.iconPrimary} />
      <TextLink label="Use my current location" onPress={onPress} />
    </View>
  );
}

// ── 05 ────────────────────────────────────────────────────────────────────────
export function AreaScreen() {
  const nav = useNav();
  const { colors } = useTheme();
  const { y } = usePos();
  const [pin, setPin] = useState(PINCODE_DEFAULT);
  const next = () => nav.go('practice');
  const road = colors.bgPrimary;
  return (
    <ScreenFrame statusBar="Dark">
      <StepHeader step={3} onBack={() => nav.go('interests')} onSkip={next} />
      <Heading title="Where should we deliver?" subtitle="We show what's near you first and promise delivery by tomorrow where we can." />

      <View style={{ position: 'absolute', left: 24, top: y(250), width: 354, height: 260, borderRadius: radius.xl, overflow: 'hidden', backgroundColor: colors.surfaceMint }}>
        <Svg width={354} height={260} style={{ position: 'absolute', left: 0, top: 0 }}>
          <G>
            {/* roads (rotated white bars), centres computed from the Figma bounding boxes */}
            <Rect x={187.26 - 210} y={124.18 - 5} width={420} height={10} fill={road} transform="rotate(8 187.26 124.18)" />
            <Rect x={189.27 - 210} y={172.03 - 4} width={420} height={8} fill={road} transform="rotate(-6 189.27 172.03)" />
            <Rect x={158.16 - 5} y={135.46 - 160} width={10} height={320} fill={road} transform="rotate(-12 158.16 135.46)" />
            <Rect x={226.15 - 4} y={138.26 - 160} width={8} height={320} fill={road} transform="rotate(10 226.15 138.26)" />
            <Rect x={178.19 - 210} y={-29.48 - 2.5} width={420} height={5} fill={road} transform="rotate(-20 178.19 -29.48)" />
            <Ellipse cx={75} cy={185} rx={55} ry={35} fill={MAP_PARK_GREEN} />
          </G>
        </Svg>
        <Image source={onboardingAssets.areaRadius} style={{ position: 'absolute', left: 92, top: 45, width: 170, height: 170 }} />
        <HomePin left={153} top={106} />
        <DeliveryChip left={79} top={212} />
      </View>

      <PincodeField value={pin} onChange={setPin} top={y(530)} />
      <UseLocation top={y(616)} onPress={() => setPin(PINCODE_DEFAULT)} />

      <BottomBlock bottomEdge={824}>
        <Button label="Continue" variant="Dark" fullWidth onPress={next} />
      </BottomBlock>
    </ScreenFrame>
  );
}

// ── C · 04 ────────────────────────────────────────────────────────────────────
interface Pin { photo: PhotoName; x: number; y: number; size: 44 | 32 }
const PINS: Pin[] = [
  { photo: 'phone', x: 238, y: 292, size: 44 }, { photo: 'watch', x: 112, y: 318, size: 44 },
  { photo: 'headphones', x: 268, y: 404, size: 44 }, { photo: 'camera', x: 118, y: 418, size: 44 },
  { photo: 'console', x: 322, y: 262, size: 32 }, { photo: 'laptop', x: 48, y: 250, size: 32 },
  { photo: 'guitar', x: 330, y: 470, size: 32 }, { photo: 'sneakers', x: 52, y: 470, size: 32 },
];

export function AreaScreenC() {
  const nav = useNav();
  const step = useStepNav();
  const embedded = useEmbedded();
  const { colors } = useTheme();
  const { y } = usePos();
  const [pin, setPin] = useState(PINCODE_DEFAULT);
  const next = () => nav.go('explore');
  const abs = (left: number, top: number): ViewStyle => ({ position: 'absolute', left, top: y(top) });
  return (
    <ScreenFrame statusBar="Dark">
      <Pressable accessibilityRole="button" accessibilityLabel="Back" onPress={() => step('interests-c')} hitSlop={12} style={abs(24, 74)}>
        <Icon name="arrow-left" size={24} color={colors.iconPrimary} />
      </Pressable>
      <View style={{ position: 'absolute', left: 72, top: y(84), width: 258, flexDirection: 'row', gap: 4 }}>
        <View style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: colors.textPrimary }} />
        <View style={{ flex: 1, height: 4, borderRadius: 2, backgroundColor: colors.textPrimary }} />
      </View>
      <Pressable accessibilityRole="button" onPress={next} hitSlop={12} style={{ position: 'absolute', right: 24, top: y(73) }}>
        <Text variant="bodySmallStrong" style={{ textDecorationLine: 'underline' }}>Skip</Text>
      </Pressable>
      <Heading title="Where should we deliver?" subtitle="We show what's near you first and promise delivery by tomorrow where we can." />

      {/* map 354 × 300 */}
      <View style={{ position: 'absolute', left: 24, top: y(226), width: 354, height: 300, borderRadius: 20, overflow: 'hidden', backgroundColor: colors.surfaceMint }}>
        <Svg width={354} height={300} style={{ position: 'absolute', left: 0, top: 0 }}>
          <Ellipse cx={35} cy={260} rx={75} ry={50} fill={colors.surfaceSky} />
          <Rect x={236} y={-24} width={150} height={100} rx={24} fill={colors.surfaceSun} />
          <Rect x={-10} y={92} width={374} height={14} fill={colors.bgPrimary} />
          <Rect x={-10} y={220} width={374} height={10} fill={colors.bgPrimary} />
          <Rect x={100} y={-10} width={12} height={320} fill={colors.bgPrimary} />
          <Rect x={254} y={-10} width={16} height={320} fill={colors.bgPrimary} />
        </Svg>
      </View>
      <View pointerEvents="none" style={{ position: 'absolute', left: 91, top: y(266), width: 220, height: 220, borderRadius: 110, backgroundColor: colors.bgBrand, opacity: 0.12 }} />
      <Image source={onboardingAssets.areaRing} style={{ position: 'absolute', left: 91, top: y(266), width: 220, height: 220 }} />
      {!embedded && PINS.map((p) => (
        <View key={p.photo} style={[abs(p.x, p.y), { width: p.size, height: p.size, borderRadius: p.size / 2, borderWidth: 3, borderColor: colors.bgPrimary, overflow: 'hidden', opacity: p.size === 32 ? 0.75 : 1 }, shadow('card')]}>
          <Image source={photos[p.photo]} resizeMode="cover" style={{ width: p.size - 6, height: p.size - 6 }} />
        </View>
      ))}
      <View style={abs(177, 352)}><HomePinInline /></View>
      <DeliveryChip left={103} top={y(488)} />

      <PincodeField value={pin} onChange={setPin} top={y(546)} />
      <UseLocation top={y(630)} onPress={() => setPin(PINCODE_DEFAULT)} />

      <BottomBlock bottomEdge={824}>
        <Button label="Start exploring" variant="Dark" fullWidth onPress={next} />
      </BottomBlock>
    </ScreenFrame>
  );
}

function HomePinInline() {
  return <HomePin left={0} top={0} />;
}

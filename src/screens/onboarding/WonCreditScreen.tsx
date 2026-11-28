// Figma "07 You won" 13:348. NOTE: the Figma frame is at 30% opacity (file leftover); built at full opacity.
// Copy is the Figma sample copy; the two amounts come from the practice round (default ₹2,700 / ₹3,000).
import React from 'react';
import { Image, View } from 'react-native';
import Svg, { Defs, RadialGradient, Rect as SvgRect, Stop } from 'react-native-svg';
import { useNav } from '../../app/nav';
import { ScreenFrame } from '../../app/chrome';
import { Button, Text } from '../../components';
import { objects3d } from '../../assets/images';
import { Icon } from '../../icons/Icon';
import { radius, useTheme } from '../../theme';
import { flow, inr } from './data';
import { BottomBlock, TextLink, usePos } from './parts';

export function WonCreditScreen() {
  const nav = useNav();
  const { colors } = useTheme();
  const { y } = usePos();
  const { max, paid } = flow.practice;
  // Figma 03 says "A bit of both" = "Start in buying", so only Sell lands in new-listing; Buy / Both -> Explore.
  const exit = () => nav.go(flow.intent === 'sell' ? 'new-listing' : 'explore');

  const confetti: { x: number; y: number; w: number; h: number; rot: number; c: string }[] = [
    { x: 60, y: 150, w: 10, h: 18, rot: 0, c: colors.bgBrand },
    { x: 325, y: 128, w: 10, h: 18, rot: -30, c: colors.bgLive },
    { x: 95, y: 296, w: 10, h: 18, rot: -60, c: colors.surfaceSun },
    { x: 301, y: 322, w: 10, h: 18, rot: 20, c: colors.bgBrand },
    { x: 43, y: 230, w: 10, h: 18, rot: -15, c: colors.surfaceMint },
    { x: 355, y: 245, w: 10, h: 18, rot: -45, c: colors.bgLive },
    { x: 203, y: 113, w: 10, h: 18, rot: 35, c: colors.bgInverse },
    { x: 154, y: 351, w: 10, h: 18, rot: -10, c: colors.surfacePeach },
  ];

  return (
    <ScreenFrame statusBar="Dark">
      {confetti.map((c, i) => (
        <View key={i} pointerEvents="none" style={{ position: 'absolute', left: c.x, top: y(c.y), width: c.w, height: c.h, borderRadius: 3, backgroundColor: c.c, transform: [{ rotate: `${c.rot}deg` }] }} />
      ))}
      <View style={{ position: 'absolute', left: 111, top: y(150), width: 180, height: 180, borderRadius: 90, overflow: 'hidden', backgroundColor: colors.surfaceSun }}>
        <Image source={objects3d.headphones} resizeMode="contain" style={{ position: 'absolute', left: 20, top: 12, width: 140, height: 157.5, mixBlendMode: 'multiply' }} />
      </View>

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(356), alignItems: 'center', gap: 10 }}>
        <Text variant="titleXL" style={{ textAlign: 'center' }}>{`You won it for ${inr(paid)}`}</Text>
        <Text variant="bodyMedium" color="textSecondary" style={{ width: 330, textAlign: 'center' }}>
          {`Your max was ${inr(max)}, but Vingo only bid what it took to stay ahead. That's proxy bidding, and it works the same on every real auction.`}
        </Text>
      </View>

      <View style={{ position: 'absolute', left: 24, right: 24, top: y(530), height: 132, borderRadius: radius.xl, overflow: 'hidden', backgroundColor: colors.bgInverse }}>
        <Svg width={354} height={132} style={{ position: 'absolute', left: 0, top: 0 }}>
          <Defs>
            <RadialGradient id="glow" cx={320} cy={50} rx={145} ry={145} gradientUnits="userSpaceOnUse">
              <Stop offset="0.55" stopColor={colors.bgBrand} stopOpacity={1} />
              <Stop offset="1" stopColor={colors.bgBrand} stopOpacity={0} />
            </RadialGradient>
          </Defs>
          <SvgRect x={0} y={0} width={354} height={132} fill="url(#glow)" />
        </Svg>
        <Text variant="displayLarge" color="textInverse" style={{ position: 'absolute', left: 24, top: 24 }}>₹200</Text>
        <Text variant="bodySmallStrong" color="textInverse" style={{ position: 'absolute', left: 24, top: 72 }}>First-bid credit · added to your wallet</Text>
        <Text variant="captionRegular" color="textTertiary" style={{ position: 'absolute', left: 24, top: 94 }}>Use it on any auction in the next 14 days</Text>
        <View style={{ position: 'absolute', left: 302, top: 24 }}>
          <Icon name="verified" size={28} color={colors.iconInverse} />
        </View>
      </View>

      <BottomBlock bottomEdge={810}>
        <Button label="Start exploring" variant="Primary" fullWidth onPress={exit} />
        <View style={{ alignSelf: 'center', marginTop: 22 }}>
          <TextLink label="I'm here to sell instead" onPress={() => nav.go('new-listing')} />
        </View>
      </BottomBlock>
    </ScreenFrame>
  );
}

import React from 'react';
import Svg, { Path } from 'react-native-svg';
import { ICONS, IconName } from './iconPaths';
import { C } from '../theme/tokens';

type Props = { name: IconName | string; size?: number; color?: string; strokeWidth?: number };

/** Vingo icon set (exported from Figma). 24-unit grid, scales to `size`. */
export function Icon({ name, size = 24, color = C.icon.primary, strokeWidth }: Props) {
  const paths = ICONS[name as IconName];
  if (!paths) return null;
  // Figma keeps strokes at an absolute width when icons are resized, so convert px → viewBox units.
  const sw = ((strokeWidth ?? (String(name).startsWith('cat-') ? 1.6 : 1.75)) * 24) / size;
  return (
    <Svg width={size} height={size} viewBox="0 0 24 24" fill="none">
      {paths.map((d, i) =>
        d.startsWith('f:') || d.startsWith('e:') ? (
          <Path key={i} d={d.slice(2)} fill={color} fillRule={d.startsWith('e:') ? 'evenodd' : 'nonzero'} />
        ) : (
          <Path key={i} d={d} stroke={color} strokeWidth={sw} strokeLinecap="round" strokeLinejoin="round" fill="none" />
        ),
      )}
    </Svg>
  );
}

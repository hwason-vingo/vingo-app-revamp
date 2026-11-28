import { Platform, type ViewStyle } from 'react-native';
import { elevation, type ElevationName } from './tokens';

/**
 * Returns a style for an elevation token. Web gets the exact layered
 * box-shadow from Figma; native gets the dominant layer (RN supports one).
 */
export function shadow(name: ElevationName): ViewStyle {
  const layers = elevation[name] as readonly { x: number; y: number; blur: number; spread?: number; color: string }[];
  if (Platform.OS === 'web') {
    const css = layers.map((l) => `${l.x}px ${l.y}px ${l.blur}px ${l.spread ?? 0}px ${l.color}`).join(', ');
    return { boxShadow: css } as ViewStyle;
  }
  const top = layers[layers.length - 1];
  const m = /rgba\(0,0,0,([\d.]+)\)/.exec(top.color);
  return {
    shadowColor: '#000',
    shadowOpacity: m ? Number(m[1]) : 0.1,
    shadowOffset: { width: top.x, height: top.y },
    shadowRadius: top.blur / 2,
    elevation: name === 'hairline' ? 0 : Math.round(top.blur / 6),
    ...(name === 'hairline' ? { borderWidth: 1, borderColor: 'rgba(0,0,0,0.08)' } : {}),
  };
}

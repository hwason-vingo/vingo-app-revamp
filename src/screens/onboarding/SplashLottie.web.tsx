// Web: lottie-web renders the same JSON as SVG (lottie-react-native's web build needs a CDN-hosted wasm renderer).
import React from 'react';
import { View } from 'react-native';
import lottie, { AnimationItem } from 'lottie-web';

const DATA = require('../../../assets/onboarding/welcome-splash.json');

export function SplashLottie({ play, style }: { play: boolean; style?: object }) {
  const host = React.useRef<any>(null);
  const anim = React.useRef<AnimationItem | null>(null);
  React.useEffect(() => {
    const el = host.current as unknown as HTMLElement;
    anim.current = lottie.loadAnimation({ container: el, renderer: 'svg', loop: false, autoplay: false, animationData: DATA, rendererSettings: { preserveAspectRatio: 'xMidYMid slice' } });
    return () => anim.current?.destroy();
  }, []);
  React.useEffect(() => { if (play) anim.current?.goToAndPlay(0, true); }, [play]);
  return <View ref={host} style={style} pointerEvents="none" />;
}

// Native: lottie-react-native plays the welcome splash (assets/onboarding/welcome-splash.json).
import React from 'react';
import LottieView from 'lottie-react-native';

export function SplashLottie({ play, style }: { play: boolean; style?: object }) {
  const ref = React.useRef<LottieView>(null);
  React.useEffect(() => { if (play) ref.current?.play(); }, [play]);
  return <LottieView ref={ref} source={require('../../../assets/onboarding/welcome-splash.json')} autoPlay={false} loop={false} resizeMode="cover" style={style} />;
}

// 04 · Welcome splash — photo pushes in under a scrim while the Lottie wordmark plays, then hands off to Home.
import React, { useEffect, useRef, useState } from 'react';
import { Animated, Easing, Image, StyleSheet, View } from 'react-native';
import { router } from 'expo-router';
import { StatusBar } from 'expo-status-bar';
import { LinearGradient } from 'expo-linear-gradient';
import { HomeIndicator, PhoneStatusBar } from '../../components/chrome';
import { NATIVE } from './parts';
import { SplashLottie } from './SplashLottie';

const BG = require('../../../assets/onboarding/splash-bg.jpg');

export function SplashScreen() {
  const fade = useRef(new Animated.Value(0)).current;
  const push = useRef(new Animated.Value(0)).current;
  const [play, setPlay] = useState(false);

  useEffect(() => {
    Animated.timing(fade, { toValue: 1, duration: 550, easing: Easing.bezier(0.45, 0, 0.25, 1), useNativeDriver: NATIVE }).start();
    Animated.timing(push, { toValue: 1, duration: 3400, easing: Easing.bezier(0.25, 0.6, 0.35, 1), useNativeDriver: NATIVE }).start();
    const a = setTimeout(() => setPlay(true), 250);
    const b = setTimeout(() => router.replace('/home'), 250 + 2800 + 150);
    return () => { clearTimeout(a); clearTimeout(b); };
  }, []);

  return (
    <View style={s.root}>
      <StatusBar style="light" />
      <Animated.View style={[StyleSheet.absoluteFill, { opacity: fade }]}>
        <Animated.View style={[s.bg, { transform: [
          { scale: push.interpolate({ inputRange: [0, 1], outputRange: [1.16, 1.02] }) },
          { translateY: push.interpolate({ inputRange: [0, 1], outputRange: [10, -6] }) },
        ] }]}>
          <Image source={BG} style={StyleSheet.absoluteFill} resizeMode="cover" />
        </Animated.View>
        <LinearGradient colors={['rgba(0,0,0,0.55)', 'rgba(0,0,0,0.30)', 'rgba(0,0,0,0.05)', 'rgba(0,0,0,0.35)']} locations={[0, 0.38, 0.62, 1]} style={StyleSheet.absoluteFill} />
        <SplashLottie play={play} style={StyleSheet.absoluteFill} />
      </Animated.View>
      <PhoneStatusBar style="light" />
      <HomeIndicator color="#fff" />
    </View>
  );
}

const s = StyleSheet.create({
  root: { flex: 1, backgroundColor: '#000', overflow: 'hidden' },
  bg: { position: 'absolute', top: '-2%', left: '-2%', right: '-2%', bottom: '-2%' },
});

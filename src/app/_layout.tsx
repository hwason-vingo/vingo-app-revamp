import React from 'react';
import { View } from 'react-native';
import { Stack } from 'expo-router';
import { SafeAreaProvider } from 'react-native-safe-area-context';
import { useFonts, PlusJakartaSans_400Regular, PlusJakartaSans_500Medium, PlusJakartaSans_600SemiBold, PlusJakartaSans_700Bold } from '@expo-google-fonts/plus-jakarta-sans';
import { ModeProvider } from '../components/chrome';
import { QuickSwitch } from '../components/QuickSwitch';

export default function RootLayout() {
  const [loaded] = useFonts({ PlusJakartaSans_400Regular, PlusJakartaSans_500Medium, PlusJakartaSans_600SemiBold, PlusJakartaSans_700Bold });
  if (!loaded) return <View style={{ flex: 1, backgroundColor: '#fff' }} />;
  return (
    <SafeAreaProvider>
      <ModeProvider>
        <Stack screenOptions={{ headerShown: false, contentStyle: { backgroundColor: '#fff' }, animation: 'slide_from_right' }}>
          <Stack.Screen name="home" options={{ animation: 'none' }} />
          {/* onboarding: each screen fades in and its content rises in sequence (as in the prototype) */}
          <Stack.Screen name="onboarding/welcome" options={{ animation: 'fade' }} />
          <Stack.Screen name="onboarding/login" options={{ animation: 'fade' }} />
          <Stack.Screen name="onboarding/interests" options={{ animation: 'fade' }} />
          <Stack.Screen name="onboarding/splash" options={{ animation: 'fade', gestureEnabled: false }} />
        </Stack>
        <QuickSwitch />
      </ModeProvider>
    </SafeAreaProvider>
  );
}

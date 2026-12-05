# Vingo app

Expo (SDK 58) + Expo Router app built from the Vingo Figma file.

**This repo and the `claude/vingo-app` branch are the single source of truth.** Everything (onboarding, the final homepage, Buy, Bidding, Sell) lives here; other branches in this repo are older explorations and are not used.

## App flow

`/` → **Onboarding** → **Final homepage** (`/home`)

1. `onboarding/welcome` – 3D cylinder carousel of products, "Continue with phone" (or "Browse first" → Home)
2. `onboarding/login` – Log in or sign up (phone number, Apple, Google, email)
3. `onboarding/interests` – Pick what you're into (tiles, "More" expands extra categories)
4. `onboarding/splash` – photo + Lottie "Welcome to Vingo" animation, then hands off to Home
5. `home` – the final homepage from the Figma "Dev handoff · Final homepage" page

Working on this with someone else? Read [COLLABORATING.md](COLLABORATING.md) first.

## Run it on your phone (fastest)

1. Install **Expo Go** from the App Store or Play Store.
2. On your computer:

   ```bash
   npm install
   npx expo start
   ```

3. Scan the QR code in the terminal with your phone's camera (iOS) or the Expo Go app (Android). Phone and computer need to be on the same Wi-Fi; otherwise run `npx expo start --tunnel`.

## Run it in an emulator

- **Android emulator:** start an emulator from Android Studio's Device Manager, then `npx expo start` and press `a`.
- **iOS Simulator (macOS + Xcode):** `npx expo start`, then press `i`.
- **Browser:** `npx expo start --web`, then open it in Chrome DevTools device mode (iPhone 16 Pro, 402×874).

## Project layout

- `src/app/` – routes (file-based): `onboarding/*`, `home`, `search`, `categories`, `listing/[id]`, `bids`, `won/[id]`, `profile`, `selling/*`, `watchlist`, `messages`. `home-r4` is the earlier header exploration, kept for reference only.
- `src/screens/onboarding/` – onboarding screens (Welcome, Login, Interests, Splash). The splash Lottie is `assets/onboarding/welcome-splash.json` (lottie-react-native on device, lottie-web in the browser).
- `src/screens/final-home/` – the final homepage: Header, BannerCarousel, Sections, BottomNav and their tokens
- `src/theme/tokens.ts` – colours, type ramp, radii and shadows copied from the Figma variables and styles
- `src/components/ui.tsx` – coded versions of the Figma components (Button, Chip, Badge, Listing Card, Section Header, Tab Bar …)
- `src/components/iconPaths.ts` – the Figma icon set
- `assets/img/` – photos, 3D renders and avatars exported from the Figma Assets page

Tip: long-press the **Profile** tab to switch between Buying and Selling.

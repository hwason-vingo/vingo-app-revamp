# Vingo app

Expo (SDK 58) + Expo Router app built from the Vingo Figma file: onboarding, the new Home page (Home / Events / Picks for you / New finds with category filters), Buy, Bidding and Sell & switch.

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

- `src/app/` – screens (file-based routes): `onboarding/*`, `home`, `search`, `categories`, `listing/[id]`, `bids`, `won/[id]`, `profile`, `selling/*`, `watchlist`, `messages`
- `src/theme/tokens.ts` – colours, type ramp, radii and shadows copied from the Figma variables and styles
- `src/components/ui.tsx` – coded versions of the Figma components (Button, Chip, Badge, Listing Card, Section Header, Tab Bar …)
- `src/components/iconPaths.ts` – the Figma icon set
- `assets/img/` – photos, 3D renders and avatars exported from the Figma Assets page

Tip: long-press the **Profile** tab to switch between Buying and Selling.

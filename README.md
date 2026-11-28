# Vingo

Pre-owned, re-verified, delivered tomorrow — bid, buy or sell phones, watches, cameras and more.
This repo is the **design-review build** of the Vingo app: an Expo / React Native app built 1:1 from the
[Vingo Figma file](https://www.figma.com/design/5O9okqX3nC2RU5GPTQ0YRO/Vingo), so designers and engineers can
run the real screens in an emulator, on a phone, or in a browser and check them against Figma.

- **Design system** → `src/theme` (tokens) + `src/components` (one component per Figma component) — see [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md)
- **Every screen ↔ Figma frame** → [docs/FIGMA_MAP.md](docs/FIGMA_MAP.md) (frame name + node id + file)
- **Review workflow for designers** → [docs/REVIEWING.md](docs/REVIEWING.md)

## Run it

Requires Node 20+ (22 recommended).

```bash
npm install
npm start            # Expo dev server — press i (iOS simulator), a (Android emulator), w (web)
```

| Where | How |
| --- | --- |
| **iOS Simulator** | `npm run ios` (Xcode installed). The Figma frames are 402 × 874 = iPhone 16 Pro, use that device for a pixel match. |
| **Android Emulator** | `npm run android` (Android Studio AVD running). Pixel 8/9 is closest. |
| **Real phone** | Install **Expo Go**, run `npm start`, scan the QR code (same Wi-Fi). |
| **Browser** | `npm run web` — shows the app in a 402 × 874 device frame. |
| **Share with designers** | Push to `main` → the **Deploy web preview** workflow publishes it to GitHub Pages (Settings → Pages → Source: GitHub Actions). Send them the URL. |

### Preview on your iPhone (Expo Go)

1. Install **Expo Go** from the App Store.
2. On your computer: `git pull && npm install && npx expo start` (add `--tunnel` if the phone is on a different network).
3. Scan the QR code with the iPhone **Camera** app and open it in Expo Go. The app launches straight into the variant-C onboarding
   (Welcome → Log in → Pick interests → Your area → Home) with the Figma Smart Animate transitions; shake the phone for the *Screen gallery*.

On launch you land on the **Screen gallery**: every Figma frame, its node id, a "Figma ↗" link, a dark-mode switch,
and **Run the app from the start**. On device, shake → *Screen gallery* reopens it; on web use the button beside the phone.

### Deep links (web)

```
/?screen=product              open any screen by id (ids in src/app/ids.ts)
/?screen=bids&scheme=dark     dark tokens
/?screen=explore&bare=1       no bezel — exact 402×874 for pixel diffs
```

### Pixel-diff a screen against Figma

```bash
npm run web &                                     # dev server on :8081
node scripts/shot.mjs product out/product.png     # 402×874 @2x screenshot (Playwright/Chromium)
```
Compare `out/product.png` with the Figma frame screenshot (node ids in docs/FIGMA_MAP.md).

## Project layout

```
App.tsx                     fonts, theme, navigation, gallery, web phone frame
src/theme/                  tokens.ts (colour light/dark, type, spacing, radius, elevation), ThemeProvider, shadow()
src/components/             design-system components (Button, Chip, Badge, ListingCard, TabBar, …)
src/icons/Icon.tsx          the 41 Figma icons (24px grid, 1.75px outline) as SVG paths
src/assets/images.ts        3D objects, photos, avatars exported from Figma
src/app/                    navigation, chrome (status bar / home indicator), registry, gallery, shell
src/screens/<area>/         onboarding · home · buy · bidding · sell — one file per Figma frame
assets/                     images (PNG) and icon SVGs exported from Figma
scripts/shot.mjs            headless screenshot tool for pixel review
```

## Contributing a design change

1. Change the design in Figma.
2. Tokens: update `src/theme/tokens.ts`. Component: update the matching file in `src/components`. Screen: update `src/screens/<area>`.
3. Never hard-code colours/sizes — use `useTheme().colors`, `typography`, `radius`, `spacing`, `shadow()`.
4. Run `npx tsc --noEmit`, check the screen in light **and** dark, open a PR.

# Vingo

Pre-owned, re-verified, delivered tomorrow — bid, buy or sell phones, watches, cameras and more.
This repo is the **design-review build** of the Vingo app: a **Flutter** app built 1:1 from the
[Vingo Figma file](https://www.figma.com/design/5O9okqX3nC2RU5GPTQ0YRO/Vingo), so designers and engineers can
run the real screens in an emulator, on a phone, or in a browser and check them against Figma.

- **Design system** → `lib/theme` (tokens) + `lib/components` (one widget per Figma component) — see [docs/DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md)
- **Every screen ↔ Figma frame** → [docs/FIGMA_MAP.md](docs/FIGMA_MAP.md) (frame name + node id + file)
- **Review workflow for designers** → [docs/REVIEWING.md](docs/REVIEWING.md)

## Run it

Requires the Flutter SDK (stable, 3.50+) — https://docs.flutter.dev/get-started/install

```bash
flutter pub get
flutter run                 # runs on the open emulator / connected phone (pick one when asked)
```

| Where | How |
| --- | --- |
| **iOS Simulator** | `open -a Simulator`, then `flutter run`. The Figma frames are 402 × 874 = iPhone 16 Pro, use that device for a pixel match. |
| **Android Emulator** | Start an AVD in Android Studio (Pixel 8/9 is closest), then `flutter run`. |
| **Real phone** | Plug it in (USB debugging on Android / trusted Mac on iOS), then `flutter run`. Release build: `flutter build apk` or `flutter build ipa`. |
| **Browser** | `flutter run -d chrome` — shows the app in a 402 × 874 device frame. |
| **Share with designers** | Push to `main` → the **Deploy web preview** workflow publishes it to GitHub Pages (Settings → Pages → Source: GitHub Actions). Send them the URL. |

On launch you land on the **Screen gallery**: every Figma frame, its node id, a "Figma ↗" link, a dark-mode switch,
and **Run the app from the start**. On a device (debug build), shake → *Screen gallery* reopens it; on web use the button beside the phone.

### Deep links (web)

```
/?screen=product              open any screen by id (ids in lib/app/types.dart, class S)
/?screen=bids&scheme=dark     dark tokens
/?screen=explore&bare=1       no bezel — exact 402×874 for pixel diffs
```

### Pixel-diff a screen against Figma

```bash
flutter build web --no-web-resources-cdn
python3 -m http.server 8090 -d build/web &       # serve the build on :8090
node tool/shot.mjs product out/product.png      # 402×874 @2x screenshot (Playwright/Chromium)
```
Compare `out/product.png` with the Figma frame screenshot (node ids in docs/FIGMA_MAP.md).

## Project layout

```
lib/main.dart               fonts, theme, navigation, gallery, web phone frame
lib/theme/                  tokens.dart (colour light/dark, type, spacing, radius, elevation), theme.dart (ThemeProvider, context.colors)
lib/components/             design-system widgets (VButton, VChip, VBadge, ListingCard, VTabBar, SlideToConfirm, …)
lib/icons/                  the 41 Figma icons (24px grid, 1.75px outline) as SVG paths
lib/ui/                     primitives (VText, Tap, Img, MultiplyImage), motion curves/springs, formatting
lib/assets/images.dart      3D objects, photos, avatars exported from Figma
lib/app/                    navigation, chrome (status bar / home indicator), registry, gallery, shell, overlays
lib/screens/<area>/         onboarding · home · buy · bidding · sell · misc — one file per Figma frame
assets/                     images (PNG), fonts (Plus Jakarta Sans) and icon SVGs exported from Figma
android/ ios/ web/          native projects (app id com.vingo.app, portrait, phone only)
tool/shot.mjs               headless screenshot tool for pixel review
```

## Contributing a design change

1. Change the design in Figma.
2. Tokens: update `lib/theme/tokens.dart`. Component: update the matching file in `lib/components`. Screen: update `lib/screens/<area>`.
3. Never hard-code colours/sizes — use `context.colors`, `T.*` text styles, `Radii`, `Spacing`, `shadow(Elevation.x)`.
4. Run `flutter analyze`, check the screen in light **and** dark, open a PR.

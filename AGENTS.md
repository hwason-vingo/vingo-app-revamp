# Vingo app — rules for every contributor and every Claude session

This repo is **one Flutter app** (iOS + Android, plus a web preview inside an iPhone 16 Pro frame).
Everything is written in Flutter / Dart. Never add React Native, Expo, HTML prototypes, Swift prototypes,
"iterations" or any other UI framework or side app to this repo.

## One branch: `main`

- **All work lands on `main`.** No feature branches, no parallel branches, no forks of the app.
  Pull right before you push (`git pull --rebase origin main`), never force-push, never rewrite pushed history.
- Earlier branches (React Native app, HTML / iOS prototypes, onboarding prototypes) were merged into `main`'s
  history on 19 Dec 2026 and their files removed from the tree. Their content is still in git history
  (`git log --all`), so nothing was lost — but do not bring those files back.
- Small, focused commits named by area ("Events: …", "Home: …", "Categories: …").

## Source of truth: Figma "Dev handoff" pages

Figma file `5O9okqX3nC2RU5GPTQ0YRO` (https://www.figma.com/design/5O9okqX3nC2RU5GPTQ0YRO/Vingo).
Only the **Dev handoff** pages are final; every other page is exploration and must not be built.

| Dev handoff page | Node | Built in |
| --- | --- | --- |
| Dev handoff · Final homepage | 714:15 | `lib/vingo/home`, `lib/vingo/shell` |
| Dev handoff - Final Events | 1327:16078 | `lib/vingo/events`, `lib/vingo/bid` |
| Dev handoff · Categories | 2056:3709 | `lib/vingo/category` |
| Dev handoff PDP (light, mock) | 3077:26696 | `lib/vingo/pdp` |
| Dev handoff · PDP dark mode | 3376:10899 | `lib/vingo/pdp` (PdpC / PdpArt dark values) |
| **MOCK, not final:** Bids (not a Dev handoff page) | 3379:2372 | `lib/vingo/bids` |

The Bids row is an exception the user made to "only Dev handoff pages get built": page "Bids" 3379:2372 (not the
older page also named "Bids", 2349:206), frames List 2, Flow 2, Wait 1–6, Bid 1–6, Away 1–5, Pay 1–4, Order 1–7 only.
It is a scripted mock (no real payments, pushes or bidding), light only, and replaced once a Dev handoff page exists.

**Pixel fidelity is the point.** Every size, colour, radius, font, shadow and motion timing comes from those pages.
When a page gains new frames, build them here, on `main`.

## Code layout (`lib/`)

```
main.dart              entry → VingoFinalApp
vingo/app.dart         app root, tab shell (IndexedStack + bottom nav), web device frame
vingo/theme.dart       tokens: VC (colours), VFont (Plus Jakarta Sans / Manrope / Onest), VShadow, VMotion
vingo/widgets/         shared primitives: Pressable, VSvg, SpringValue, Gloss, SlideToConfirm, Slab (3D flip)
vingo/shell/           header morph (Top Deals ⇄ Events ⇄ Coming soon), bottom nav, home feed scroll
vingo/home/            homepage sections
vingo/events/          Events hub, drops, previous drops, coming soon, end of bid
vingo/bid/             live-drop PDP, bid bar, leaderboard, sheets, checkout flow
vingo/category/        category screens (Dev handoff · Categories)
vingo/bids/            Bids tab + one chat per product (MOCK, not final — Figma "Bids" 3379:2372)
vingo/debug_routes.dart ?page=<id> deep links used for QA screenshots
```

- Use the tokens in `lib/vingo/theme.dart`; never hard-code a value that exists as a token.
- Taps use `Pressable` (no Material ripple). Material / Cupertino come from the `material_ui` / `cupertino_ui`
  packages (Flutter's own `material.dart` / `cupertino.dart` are deprecated in this SDK).
- Assets live in `assets/vingo/<area>/`; fonts are bundled in `assets/fonts/` (no runtime downloads).
- Native projects (`ios/`, `android/`) are checked in: bundle id / application id `com.vingo.app`, portrait, phone only.

## Before you push

```bash
flutter analyze            # must report "No issues found!"
flutter build web --no-web-resources-cdn
```
Check the screen you changed in the web preview (see "Screenshots" below) against the Figma frame.

## "Build me an emulator from main"

When someone asks for the emulator / to run the app, run exactly this from the repo root on their Mac
(Flutter stable 3.50+, Xcode for iOS):

```bash
git checkout main && git pull
flutter pub get
flutter run --release        # connected iPhone (or the open iOS Simulator / Android emulator)
flutter run -d chrome        # browser: the app inside an iPhone 16 Pro frame
```

First run on a physical iPhone: open `ios/Runner.xcworkspace` in Xcode once, pick a Team under
Signing & Capabilities, then run the command again. There is only one app (`com.vingo.app`); if an older
Vingo prototype app is still on the phone, delete it.

## Screenshots (web build, for checking against Figma)

```bash
flutter build web --no-web-resources-cdn
python3 -m http.server 8090 -d build/web &
node tool/vingo_shots.mjs "page=pdp" out.png            # deep links: see docs/VINGO_FINAL.md
```

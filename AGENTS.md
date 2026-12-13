This is a **Flutter** mobile application (iOS, Android, plus a web preview for design review).
All code in this repository is written in Flutter / Dart. Do **not** add React Native, Expo, TypeScript
or any other UI framework — every new screen, component, fix or feature is written in Flutter.

## Flutter moves fast — do not trust your training data

Before writing code that touches a Flutter or package API:

1. Read the Flutter / Dart SDK constraint in `pubspec.yaml` and run `flutter --version`.
2. Check the current API docs (https://api.flutter.dev, https://dart.dev) and the package page on https://pub.dev.
   Deprecated APIs are flagged by `flutter analyze` — fix them, don't silence them.

## Commands

```bash
flutter pub get                               # install dependencies
flutter pub add <package>                     # add a dependency (resolves a compatible version)
flutter run                                   # run on the connected emulator / device
flutter run -d chrome                         # web preview (phone frame + screen gallery)
flutter analyze                               # lint + type check
flutter test                                  # tests (when present)
flutter build web --no-web-resources-cdn      # static web build (build/web)
flutter build apk | flutter build ipa         # release builds
dart run flutter_launcher_icons               # regenerate app icons from assets/icon.png
dart run flutter_native_splash:create         # regenerate the splash screen
```

Run `flutter analyze` (zero errors / warnings) before declaring any task done.

## Project rules

- **Pixel fidelity to Figma** is the point of this repo. Every size, colour, radius, font, shadow and
  animation timing is taken from Figma (or from the original React Native build it replaced) — keep them exact.
- **Tokens only.** Colours via `context.colors` (light / dark `VColors` in `lib/theme/tokens.dart`),
  text via `T.*` + `VText`, spacing `Spacing`, radius `Radii`, shadows `shadow(Elevation.x)`.
  Never hard-code a colour or font that exists as a token.
- **Components** live in `lib/components/` (one per Figma component). Reuse them; don't fork a copy inside a screen.
- **Screens** live in `lib/screens/<area>/`, one file per Figma frame, plus `data.dart` (copy) and
  `index.dart` (the `screens` list with id, Figma frame name and node id). Register new areas in `lib/app/registry.dart`.
- **Navigation** is the small custom navigator in `lib/app/nav.dart` (`Nav.of(context).go / back / goTab / closeLayer`):
  `base` screen + pushed `stack` + one `layer` (sheet / overlay). Route changes are instant (no transitions).
- **Motion** must match the original build: use the curves in `lib/ui/motion.dart`
  (exact ease-out cubic for sheets, RN-equivalent springs for slide-to-confirm). Taps use `Tap` (no Material ripple).
- **Chrome:** on web the status bar / tab bar / home indicator are drawn (`kFakeChrome`); on devices the real
  safe-area insets are used via `Chrome.of(context)`. Use `Chrome.of(context).top / tabBar / bottom` for padding.
- **Native projects** (`android/`, `ios/`) are checked in. Application id / bundle id `com.vingo.app`, portrait only,
  phone only. Edit them directly when native config is needed.
- **Assets:** images in `assets/images/` (referenced through `lib/assets/images.dart`), fonts in `assets/fonts/`
  (Plus Jakarta Sans, bundled — no runtime font download).

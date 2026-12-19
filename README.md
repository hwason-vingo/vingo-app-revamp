# Vingo

Pre-owned, re-verified, delivered tomorrow — bid, buy or sell phones, watches, cameras and more.

This is the Vingo app: **one Flutter app on one branch (`main`)**, built 1:1 from the Figma
"Dev handoff" pages of the [Vingo Figma file](https://www.figma.com/design/5O9okqX3nC2RU5GPTQ0YRO/Vingo).

## Run it

Requires Flutter stable 3.50+ (https://docs.flutter.dev/get-started/install) and Xcode for iOS.

```bash
git clone https://github.com/hwason-vingo/vingo-app-revamp && cd vingo-app-revamp
flutter pub get
flutter run --release        # connected iPhone / open simulator
flutter run -d chrome        # browser, inside an iPhone 16 Pro frame
```

Already cloned? `git checkout main && git pull`, then `flutter run --release`.
First run on a physical iPhone: open `ios/Runner.xcworkspace` in Xcode once and choose a signing Team.

Or ask Claude: **"build me an emulator from main"** — the steps are in [AGENTS.md](AGENTS.md).

## What's in it

See [docs/VINGO_FINAL.md](docs/VINGO_FINAL.md) for the screens, interactions and QA deep links, and
[AGENTS.md](AGENTS.md) for the rules (one branch, Flutter only, Dev handoff pages are the source of truth).

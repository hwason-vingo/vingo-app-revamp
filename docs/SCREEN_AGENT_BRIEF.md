# Building screens in Vingo (internal brief)

Project: Flutter (Dart) app — read AGENTS.md first. **All code is Flutter; never add React Native / Expo.**
Figma: file 5O9okqX3nC2RU5GPTQ0YRO. Load Figma tools: ToolSearch "select:mcp__Figma__get_design_context,mcp__Figma__get_screenshot,mcp__Figma__get_metadata,mcp__Figma__download_assets".
Page-level node ids fail ("nothing selected") — always use frame/child ids. Figma may rate-limit; retry after a pause.

## Goal
Every screen must be *pixel-accurate* to its Figma frame (402×874 design, light mode; dark tokens exist too) and use the design system — designers will review it in an emulator. No invented UI. If Figma shows it, build it; if Figma doesn't, don't add it.

## What already exists (reuse, do not recreate)
- Tokens/theme: `lib/theme` — `context.colors` (semantic `VColors`, light+dark), `T.*` text styles (`VType`), `Radii`, `Spacing`, `shadow(Elevation.card)`, `VLayout`. NEVER hardcode hex/sizes that exist as tokens; map Figma CSS vars (e.g. `--vg-color-bg-brand`) to `VColors` fields (`bgBrand`).
- Components: `lib/components` (barrel `components.dart`) — VText, VButton, VChip, VBadge, VSearchBar, SectionHeader, ListingCard, MomentCard, CategoryTile, CollectionTile, SellerCard, SellerRow, HighlightRow, RatingTrio, ListRow, PhoneInput, VTabBar, ActionFooter, VTopBar, ModeSwitch, SheetHeader, BidStepper, OutbidStrip, SlideToConfirm, VToast, HomeSearch, HomeTab, HomeCategory, SubcategoryItem, CategoryIcon … If a component can't express a Figma frame exactly, extend it (additive, backwards compatible) rather than hardcoding in the screen.
- Primitives (`lib/ui`): `Tap` (press handling, hitSlop, no ripple), `Img`, `MultiplyImage` (3D objects with white backgrounds on tinted surfaces), `CenterOverflow`, `gapped()`; motion curves/springs in `motion.dart`.
- Icons: `VIcon(name, size:, color:)`. Images: `lib/assets/images.dart` (`Object3d`, `Photo`, `Avatar` → `.asset`). New images go in `assets/images/` and are registered there — never leave temporary Figma URLs in code.
- App shell (`lib/app`): `types.dart` (screen ids `S.*`, `ScreenDef`), `nav.dart`, `chrome.dart`, `overlays.dart`, `shell.dart`, `registry.dart`.
  * Navigation: `final nav = Nav.of(context)` → `nav.go(S.product)`, `nav.back()`, `nav.closeLayer()`, `nav.goTab(TabId.bids)`, `nav.switchMode(Mode.selling)`, `nav.state.mode`.
  * `ScreenKind.tab` screens are CONTENT ONLY: the Shell draws the Status Bar and Tab Bar. Use `VScroll(padding: EdgeInsets.only(top: chrome.top, bottom: chrome.tabBar))` with `final chrome = Chrome.of(context)`.
  * `stack` / `onboarding` screens wrap everything in `ScreenFrame(statusBar: StatusBarStyle.dark, homeIndicator: true, child: …)`.
  * `sheet` → `BottomSheet(height:, onDismiss:, child:)` (+ set `behind`); `overlay` → `Scrim`.
  * On devices the OS draws the status bar/home indicator; `Chrome.of(context)` gives real insets. Figma y positions: `chrome.y(figmaY)` / `chrome.b(figmaBottom)`.
  * Full-scroll Figma frames (taller than 874) = a vertical `VScroll`; the first 874px must match the Figma fold line.
- Register every screen in `lib/screens/<area>/index.dart` as a `ScreenDef` (id, title, group, kind, figmaFrame = exact Figma frame name, figmaNodeId, builder, mode?, tab?, statusBar?, behind?) and keep docs/FIGMA_MAP.md in sync.
- State: interactive where Figma implies it (tabs, chips, steppers, sliders, toggles, text inputs, countdowns). Copy lives in `lib/screens/<area>/data.dart`, exactly as in Figma. Prices use `rupees()` (₹ + Indian grouping).

## Workflow per frame (MANDATORY — accuracy is the point)
1. `get_design_context` on the frame id — keep the screenshot as the visual target. Treat returned code as a spec: exact paddings/gaps/radii/font styles/colours/shadows.
2. Implement with component widgets, not copy-paste.
3. Verify visually: `flutter build web --no-web-resources-cdn`, serve `build/web` on :8090, `node tool/shot.mjs <screenId> <out.png> [light|dark] [--scroll <px>]`. Download the Figma screenshot and LOOK at both images, fix every visible difference, iterate. Spot-check dark mode.
4. `flutter analyze` must be clean.

## Rules
- Only edit your own area `lib/screens/<area>/**`, plus additive fixes in `lib/components/**` / `lib/icons/**`. Don't edit `lib/app/**`, `lib/main.dart`, `pubspec.yaml`, docs or other areas without being asked.
- Don't commit/push unless asked.
- Final report: screens delivered (id → Figma node), interactions wired, component changes, anything not matching Figma and why, and the visual-compare result per frame.

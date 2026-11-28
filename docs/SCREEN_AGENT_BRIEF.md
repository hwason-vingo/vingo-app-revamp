# Building screens in Vingo (internal brief)

Project: /home/user/vingo — Expo SDK 58 / React Native 0.88 / TypeScript. Read AGENTS.md first.
Figma: file 5O9okqX3nC2RU5GPTQ0YRO. Figma MCP session id c8de017b-6cb3-48f7-a116-8ee9372dcb88 (pass as `sessionId`).
Load Figma tools: ToolSearch "select:mcp__Figma__get_design_context,mcp__Figma__get_screenshot,mcp__Figma__get_metadata,mcp__Figma__download_assets".
Page-level node ids fail ("nothing selected") — always use frame/child ids. Figma may rate-limit; retry after a pause.

## Goal
Every screen must be *pixel-accurate* to its Figma frame (402×874 design, light mode; dark tokens exist too) and use the design system — designers will review it in an emulator. No invented UI. If Figma shows it, build it; if Figma doesn't, don't add it.

## What already exists (reuse, do not recreate)
- Tokens/theme: `src/theme` — `useTheme().colors` (semantic, light+dark), `typography`, `radius`, `spacing`, `shadow('card')`, `layout`. NEVER hardcode hex/sizes that exist as tokens; map Figma CSS vars (e.g. `--vg-color-bg-brand`) to ColorTokens keys (`bgBrand`).
- Components: `src/components` (barrel `from '../../components'`) — Text(variant,color), Button, Chip, Badge, SearchBar, SectionHeader, ListingCard, MomentCard, CategoryTile, CollectionTile, SellerCard, SellerRow, HighlightRow, RatingTrio, ListRow, PhoneInput, TabBar, ActionFooter, TopBar, ModeSwitch, SheetHeader, BidStepper, OutbidStrip, SlideToConfirm, Toast, HomeSearch, HomeTab, HomeCategory, SubcategoryItem, CategoryIcon … Read the file headers for props. If a component can't express a Figma frame exactly, extend that component (additive, backwards compatible) rather than hardcoding in the screen. Fix component inaccuracies you find (note them in your report).
- Icons: `<Icon name size color/>` (`src/icons/Icon.tsx`). Images: `src/assets/images.ts` (`objects3d`, `photos`, `avatars`). If a screen needs an image/illustration not in the repo, fetch it with Figma `download_assets`/`get_design_context` asset URLs + `curl -L` into `assets/images/<kebab>.png` and register it in YOUR OWN area file (e.g. `src/screens/<area>/assets.ts`) — never leave temporary Figma URLs in code.
- App shell (`src/app`): read `types.ts`, `ids.ts`, `nav.tsx`, `chrome.tsx`, `overlays.tsx`, `Shell.tsx`, `registry.ts`.
  * Navigation: `const nav = useNav()` → `nav.go('product')`, `nav.back()`, `nav.closeLayer()`, `nav.goTab('bids')`, `nav.switchMode('selling')`, `nav.state.mode`. Only use ids from `ids.ts`.
  * `kind: 'tab'` screens are CONTENT ONLY: the Shell draws the Status Bar and Tab Bar. Make a ScrollView with `contentContainerStyle={{ paddingTop: top, paddingBottom: tabBar }}` from `useChrome()` (Figma content under the 62px status bar; tab bar 83px overlays the bottom). Do not render StatusBar/TabBar/HomeIndicator in tab screens.
  * `kind: 'stack' | 'onboarding'` screens wrap everything in `<ScreenFrame statusBar="Dark|Light" homeIndicator>` which draws the status bar/home indicator (web) and background.
  * `kind: 'sheet'` → `<BottomSheet height onDismiss>` (+ set `behind` = the screen drawn behind it in Figma); `kind: 'overlay'` → `<Scrim>`.
  * On native the OS draws the status bar/home indicator; `useChrome()` gives real insets. Content positions measured from the Figma frame top must therefore be expressed as `chrome.top + (figmaY - 62)` so they match Figma on web and adapt on devices.
  * Full-scroll Figma frames (taller than 874) = a vertical ScrollView; the first 874px must match the Figma fold line.
- Register every screen in `src/screens/<area>/index.ts` as `ScreenDef` (id, title, group, kind, figmaFrame = exact Figma frame name, figmaNodeId, component, props?, mode?, tab?, statusBar?, behind?). Leave `mode` unset for shared tabs (profile/messages).
- State: interactive where Figma implies it (tabs, chips selected state, steppers, sliders, toggles, text inputs, countdowns). Keep data in `src/screens/<area>/data.ts` using exactly the copy/prices/names visible in Figma. Prices use `₹` + Indian grouping (48,500; 1,00,000 style only if Figma shows it).

## Workflow per frame (MANDATORY — accuracy is the point)
1. `get_design_context` on the frame id (skillNames "resource:figma-design-to-code") — keep the screenshot as the visual target; if the response is sparse, call it on child frames. Treat returned Tailwind/React as a spec: translate absolute positions into flex layout, exact paddings/gaps/radii/font styles/colours/shadows.
2. Implement. Component props, not copy-paste.
3. Verify visually: dev server is already running on http://localhost:8081 (if not: `cd /home/user/vingo && npx expo start --web --port 8081 &`). Take a screenshot at Figma size: `node scripts/shot.mjs <screenId> <out.png> [light|dark] [--scroll <px>]` (output into your scratchpad dir). Download the Figma screenshot (`get_screenshot` returns a URL → `curl -sf -L -o fig.png "<url>"`, maxDimension 804 for 2x) and LOOK at both images with the Read tool, then fix every visible difference (spacing, sizes, colours, text wrap, shadows, image crops). Iterate until they match. Also spot-check dark mode doesn't break (`dark` arg).
4. `cd /home/user/vingo && npx tsc --noEmit` must be clean for your files.

## Rules
- Only create/edit files in your own area `src/screens/<area>/**`, plus additive fixes to files in `src/components/**` and `src/icons/**` when a component is inaccurate (keep API compatible; other agents are using them concurrently). Do NOT edit `src/app/**`, `App.tsx`, `package.json`, docs, or other areas. Don't run npm install; no Tailwind.
- Other agents are editing other areas concurrently and the web bundle includes all of them; if the bundle errors because of someone else's file, wait ~30s and retry. Write each file in full in one go (don't leave half-written files).
- Don't commit/push. 
- Final report (concise): screens delivered (id → Figma node), interactions wired, component changes you made, anything not matching Figma exactly and why, and the visual-compare result per frame.

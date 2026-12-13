# Vingo design system → code

Source of truth: Figma file `5O9okqX3nC2RU5GPTQ0YRO`, pages **Tokens**, **Icons**, **Components**, **Assets**,
**Illustration style**, **Product rules**. All values in `lib/theme/tokens.dart` were transcribed from the file.

## Principles (Product rules → Design principles)
- **Photos carry the colour** — white canvas, ink type, one iris accent for the single main action per screen.
- **Red means time** — `bgLive` / `textLive` only for live auctions and "ends in". Never errors or brand.
- **Three lines max** on listing cards: title, one meta line, price + one note.
- **Trust is said once** — one highlight block per listing, one toast per session.

## Colour
Primitives → semantic tokens with Light / Dark values (`context.colors.<token>`).

| Group | Tokens |
| --- | --- |
| Background | `bgPrimary #FFF/#121212` · `bgSecondary #F7F7F7/#1E1E1E` · `bgTertiary #EBEBEB/#2A2A2A` · `bgInverse #222/#FFF` · `bgBrand #5A2EF5/#6E47FF` · `bgBrandPressed` · `bgBrandSubtle` · `bgLive #E8174A` · `bgLiveSubtle` · `bgSuccessSubtle` · `bgErrorSubtle` · `bgWarningSubtle` · `bgScrim 40%/60%` · `bgGlass 72%/16%` |
| Category surfaces | `surfaceIris · Sky · Peach · Mint · Rose · Sun · Stone` |
| Text | `textPrimary · Secondary · Tertiary · Inverse · OnBrand · Brand · Live · Success · Error · Warning` |
| Border | `borderDefault · Subtle · Strong · Brand · Error` |
| Icon | `iconPrimary · Secondary · Tertiary · Inverse · Brand · Live · Success` |

Primitive ramps `iris` 50–900 and `neutral` 0–1000 are exported for reference only; screens use semantic tokens.

## Typography — Plus Jakarta Sans (Airbnb Cereal stand-in)
`VText('…', variant: T.bodyMediumStrong, color: c.textSecondary)`. Variants map 1:1 to Figma text styles:
displayLarge 34/40 · displayNumber 56/60 · titleXL 28/32 · titleLarge 24/28 · titleMedium 20/24 · titleSmall 18/24 ·
headingSection 20/24 · headingCard 15/20 · bodyLarge(+Strong) 16/24 · bodyMedium(+Strong) 14/20 · bodySmall(+Strong) 13/18 ·
captionRegular/Strong 12/16 · captionBadge 11/14 · labelTab 10/12 · labelButton 16/20 · labelButtonSmall 14/18 ·
labelChip 14/18 · priceLarge 18/22 · priceMedium 15/20 · priceBid 40/44. Letter-spacing per style is in `tokens.dart` (`VType`).

## Spacing · radius · elevation
- Spacing scale 2 4 6 8 12 16 20 24 32 40 48 64 — **page margin 24, section gap 40**.
- Radius `Radii.xs 4 · sm 8 · md 12 · lg 16 · xl 20 · x2l 28 · sheet 32 · full 999`.
- Elevation `hairline · card · search · floating · sheet · glassChip` via `shadow(Elevation.card)` — the exact layered Figma shadows on every platform.

## Icons
41 icons on a 24 px grid, 1.75 px outline (`VIcon('gavel', size: 24, color: c.iconPrimary)`). 3D object, photo and avatar assets in `assets/images`.

## Components
Each widget in `lib/components` has a `// Figma: <component> (<node id>)` comment. Variants are enums named after the Figma variants
(`VButton(label: 'Bid', variant: ButtonVariant.primary, size: ButtonSize.large)`, `ListingCard(size: ListingCardSize.rail, type: ListingType.auction)`, `VTabBar(mode: TabBarMode.selling, …)`).
Taps use `Tap` (instant pressed state, no Material ripple); motion curves and RN-equivalent springs are in `lib/ui/motion.dart`.

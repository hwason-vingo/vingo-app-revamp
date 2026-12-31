# Final Home + Events (lib/vingo)

The app now launches into the final homepage and Events tab, built 1:1 from two Figma pages in
file `5O9okqX3nC2RU5GPTQ0YRO`:

| Figma page | Node | What it holds |
|---|---|---|
| Dev handoff · Final homepage | `714:15` | Header (11 category themes), promo pills, banner, sections, bottom nav, tokens, mock `936:1181` |
| Dev handoff - Final Events | `1327:16078` | Events hub (header "Events selected" `1293:13157`), drop carousel, previous drops, previous-drop page, bid flow 01–16 |
| Dev handoff · Categories | `2056:3709` | 12 category tabs + themes, §06 category screens (recommended layout each), §05 sub-category results page |

The earlier design-review build (gallery of all older screens) is still in `lib/app`, `lib/screens`; open it on web with `?legacy=1`.

## Layout

```
lib/vingo/
  app.dart              MaterialApp (material_ui), iOS-style page transitions, VingoRoot (tabs + floating nav)
  theme.dart            VC colours · VFont (Plus Jakarta Sans / Manrope / Onest) · VShadow · VMotion · VFrame
  widgets/primitives.dart   VSvg, Pressable (spring press + haptic), SpringValue, pushPage/fadePage, Entrance
  widgets/cue.dart      icon micro-cues (hop, wobble, pop, …) played when an item becomes selected
  widgets/device_frame.dart  web only: iPhone 16 Pro frame (62 pt status bar, 34 pt home indicator)
  shell/header.dart     Home/Header ⇄ Header · Events selected — one widget, one morph controller
  shell/home_feed.dart  For You tab: header + feed; switches HomeBody / EventsBody / ComingSoonBody
  shell/bottom_nav.dart Home/Bottom nav (yellow selected pill glides between tabs)
  home/                 home sections (banner, picked for you, browse categories, …)
  events/               Events hub body, previous drops, previous-drop page
  bid/                  PDP + live bid states, reactions, custom bid + how-bidding-works sheets
  bid/checkout/         select address, map pin, address details, review, bid is live
  category/             category screens: data, filter cards + sections (A/B/C/D), sell tile (Dashed),
                        banner, rails, results page (sub-tile row, chips, grid), More Finds
  debug_routes.dart     ?page=<id> deep links for QA
assets/vingo/{header,nav,common,home,events,bid,category}/   exported from Figma (SVG icons, PNG/JPG photos)
```

## Rules

- **Figma is the source of truth.** Sizes, colours, radii, type, shadows come from `get_design_context` on the
  handoff nodes. Use `VC`, `VFont`, `VShadow`, `VMotion`; add a token to `theme.dart` rather than hard-coding a
  value that the handoff names.
- **Safe areas, not Figma's status bar.** Home/Events frames assume a 47 pt status bar, bid-flow frames 62 pt.
  In code, the status bar is `MediaQuery.paddingOf(context).top` (62 on iPhone 16 Pro and in the web frame);
  offset Figma y-coordinates accordingly. Bottom bars sit above `MediaQuery.paddingOf(context).bottom`.
- **Motion vocabulary.** Presses: `Pressable` (spring to 0.96, bouncy release, selection haptic). Selections glide
  on springs (`SpringValue`). Entrances: fade + 12 px rise with `VMotion.out`. Pushes: Cupertino slide with
  edge-swipe back (`pushPage`). Sheets slide up on a spring with a dimmed scrim.
- **Every visible asset is the Figma export**, downloaded into `assets/vingo/<area>/`. Never ship a Figma MCP URL.
- `flutter analyze` must be clean (no errors or warnings) before committing.

## What's interactive

- **Home (For You tab):** rolling search, category tabs (canvas colour glides, tile stretches, icon cue), banner
  carousel (snaps, auto-advances every 5 s), wishlist hearts, all sections from the For You mock.
- **Categories:** every tab after For You shows its category screen under the same header (canvas =
  `theme/<category>`, search placeholder per category): banner carousel, filter section in the §06 recommended
  layout ending on the Dashed sell tile, rails. A filter card opens the sub-category results page (sibling
  sub-tiles switch in place, quick-filter chips toggle the Filters count). More Finds (2486:19628) goes straight to listings: pearl-grey header, "Search in More Finds", Newest + quick-filter chips, "1,248 listings · newest first" + Filters, 2-col grid with the Wide sell tile after 4 listings.
- **Top Deals ⇄ Events ⇄ Make a wish:** the promo pills morph into the Events header (one 560 ms morph); the body
  fades through to the Events hub.
- **Make a wish · Orb flow (Figma Wish page 1918:2665, Orb row "Wish · Orb · 01 Idle" 2972:8782 … "13 Sheet ·
  Match 3" 2978:9322, motion "Wish · Orb · Animation" 2977:8668; `lib/vingo/wish/`):** third hub tab. The header
  keeps its search bar; its canvas clears over the page gradient (#CDBBF7 → #F1EEF8 → #F4F3F8) and a soft four-colour
  aura. "What do you wish for?" + a glass wish dialog ("I wish for…", 3D sparkle, send). Send → the hero and dialog
  fade, the aura gathers into the wish ball (0.2–0.9 s, ball springs in from 0.42) → three thinking steps, ~2 s each
  (sparkle pulses/turns, magnifier circles, tag swings; a check pops in when done) → the ball opens back into the
  gradient (7.65 s) and the results sheet rises over everything (7.9 s): skeleton, then "Your wish, granted", the
  typed wish, a 5-card carousel (tint, dots and description follow the swipe) and a glass View deal.
  Exits: X, swipe down, tap above the sheet or system back close the sheet and bring the prompt back with the wish
  still typed. Leaving the hub or the For You tab (or system back) mid-search cancels it, wish kept. Empty send
  shakes the dialog and opens the keyboard; the dialog rides 12 px above the keyboard; tap elsewhere hides it.
  Dark: no Figma frame; derived from the dark tokens (see `wish_style.dart`).
- **Events:** "Drops of this week" coverflow (drag, snap, haptic), live countdowns (an "Opens in" drop goes live at
  0), bell reminders, Previous drops → previous-drop page (hero, price chart, top bidders).
- **Bid flow:** Bid now → PDP (stretchy hero, reactions + 🔥 burst, leaderboard) → Slide to bid or Custom (ruler
  sheet) → address sheet → map pin → address details → Review (slide to place bid) → Your bid is live →
  back to the PDP as #1. With simulation on, you're outbid (#2) after ~8 s and fall to #7 ~14 s later.

## QA deep links (web)

`?hub=events|wish` (`coming` = alias of `wish`) · `?category=N` · `?signedin=1` (header shows bell + wishlist instead of Sign in) · `?slow=8` (all motion 8× slower) · `?tab=user` (User tab with the Dark mode switch) · `&dark=1` (start in dark mode, see below) · `?page=` one of
`previous-drop`, `pdp`, `pdp-winning`, `pdp-outbid`, `pdp-behind`, `custom-bid`, `how-bidding`, `reactions`,
`reaction-burst`, `checkout`, `map-pin`, `address-details`, `review-bid`, `bid-live`,
`home-catchup-a`, `home-catchup-b` (catch-up iterations A / B; add `&state=draft|paymentDue|paid`).
`home-drop-tag` ("Drop of the day" tag on a rail card, Home handoff 04b; `RailItem.drop`).

Make a wish (Orb row 01–13, all take `&dark=1`): `wish-idle`, `wish-typing`, `wish-typed`, `wish-gather`,
`wish-understanding`, `wish-scanning`, `wish-matching`, `wish-done`, `wish-opening`, `wish-sheet-loading`,
`wish-sheet`, `wish-sheet-2`, `wish-sheet-3`, `wish-play` (sends the demo wish and plays the whole flow),
`wish-long` (a 130-character wish). Real flow: `?hub=wish`. `tool/vingo_shots.mjs` takes `--type "text"`,
`--key Enter` and `--shot file.png` (intermediate screenshot) to click through it.

Live pets (Figma "Pets" page 2470:216): `search` (empty search screen), `search-puppy` / `search-kitten` /
`search-parrot` / `search-dog` / `search-cat`, `pets-search` (Search · "puppy" · Live pets card 2471:225),
`pets-consent` (consent sheet open, 2471:315), `live-pets` (listing shown after "Yes, I agree").
Pets category with the card: `?category=8`. Flow: home search bar → type a pet term → Live pets card →
"View live pets" → consent sheet → "Yes, I agree" → Pets › Live Animals; Cancel / scrim / drag down dismisses.

Home catch-up: the handoff has two open iterations (14 · Catch-up cards). The feed shows A (section under the
banner); B (floating bar above the nav) is only on `?page=home-catchup-b` until one is chosen.
`reaction-burst`, `checkout`, `map-pin`, `address-details`, `review-bid`, `bid-live`, `pdp-live`.

General PDP (Figma "Dev handoff PDP" 3077:26696, `lib/vingo/pdp/general_pdp.dart`, assets `assets/vingo/pdp/`):
`pdp-general` (the Figma mock as drawn), `pdp-general-product` (a tapped product's title, price and photo swapped in).
It is a mock opened by every product card outside Explore and the Events / Drops live drops — Home rails,
Recently viewed, category rails, results, search, More Finds (`RailCard` / `ProductCard` default tap, `openGeneralPdp`).
Explore keeps its own product page; live drops keep the bid PDP (`?page=pdp`). Light only: the handoff has no
dark frame, so the page, its sheets, the photo viewer and the seller profile are pinned light (const light colours
in `pdp_kit.dart`, light 3D icons) in dark mode too. Checkout (Lane A 19–23) reuses the Events screens, which follow
the app theme.

Files: `general_pdp.dart` (page, bid bar, states), `pdp_sheets.dart` (06–14b, 17, 18), `pdp_pages.dart`
(03/04 photo viewer, 15/16 seller profile), `pdp_kit.dart` (light tokens, sheet route: 32 corners, 40 × 5 handle,
45 % ink scrim, closes by X / swipe down / tap outside; tall sheets stop 88 below the top and scroll inside).

| Deep link `?page=` | Figma frame |
| --- | --- |
| `pdp-general` | 01 PDP 3100:388 (full scroll 3077:26697) |
| `pdp-photo-2` | 02 Photo 2 3100:603 |
| `pdp-viewer`, `pdp-viewer-flaw` | 03 Photo viewer 3098:741, 04 · flaw 3098:769 |
| `pdp-scrolled` | 05 Scrolled 3100:831 (white bar behind the header buttons) |
| `pdp-bids` | 06 All bids 3100:1100 |
| `pdp-details` | 07 Details 3100:1316 |
| `pdp-condition` | 08 Condition 3100:1532 |
| `pdp-delivery` | 09 Delivery and returns 3100:1748 |
| `pdp-price` | 10 Price breakdown 3100:1964 |
| `pdp-reviews` | 11 Reviews 3100:2180 |
| `pdp-how-bidding` | 12 How bidding works 3100:2429 |
| `pdp-returns` | 13 Returns 3100:2645 |
| `pdp-report`, `pdp-report-sent` | 14 Report listing 3100:2861, 14b Report sent 3100:3077 |
| `pdp-seller`, `pdp-seller-reviews` | 15 Seller profile 3098:797, 16 · Reviews 3098:918 |
| `pdp-verified` | 17 Verified seller 3100:3293 |
| `pdp-place-bid` | 18 Place a bid 3100:3581 |
| (flow) / `pdp-review-bid` / `pdp-bid-is-live` | 19–21 address (Events screens), 22 Review your bid 3100:4196, 23 Bid is live 3100:4255 |
| `pdp-leading`, `pdp-outbid` | 24 You're leading 3100:4277, 25 Outbid 3100:4510 |

Taps (tap map 3098:1113): photo → viewer; back / share (system share sheet) / heart (count +1); "12 bids" → 06;
By Friday → 09; Verified → 17; Full refund → 13; Details / Read more → 07; condition photo → 08; seller row → 15;
the four rows → 09 / 10 / 11 / 12; Returns & Payments card → 13; Chat on WhatsApp → WhatsApp (wa.me with the listing
link); similar item → its PDP; Report listing → 14 → Send report → 14b. Custom → 18 → Continue; Slide to bid,
06 "Bid ₹…" → address (19) if none is saved, else 22 → slide → 23 → Browse similar items → 24 (green pill, next
bid +₹250). With simulation on, someone outbids you ~8 s later → 25 (yellow pill). 09 Change → 19; 09 Return row → 13;
11 See seller's profile → 16; 15 / 16 tabs switch; 15 item → its PDP.

End of bid / upcoming drops (section 06): `bagged-it` (won · paid), `won-pay` (won · Pay now over the PDP),
`eob-line` (#2 · next in line), `eob-lost` (#7 · not this time), `similar-listings` (See all),
`pdp-opens-soon` (02b), `pdp-bid-live` (13b overlay, stays until tapped), `pdp-ending` (drop ends in 20 s).
In the app: long-press the PDP clock to end the drop now (#1 → Pay now → Bagged it, #2 → line, else lost);
a second bid on the PDP plays the 13b overlay; an upcoming drop card (Events carousel, Coming soon featured)
opens the Opens-soon PDP; Events "Previous drops · See all" and end-of-bid "See all / Shop similar" open
Similar listings.
`category-results` (Gaming › Consoles), `category-results-N` / `category-results-N-S` (category N = 1 Electronics … 17
Beauty, sub-category S, 0-based). `?category=` 1–17 = categories (1 Electronics, 2 Collectibles, 3 Watches,
4 Gaming, 5 Photography, 6 Music, 7 Baby, 8 Pets, 9 Sports, 10 Appliances, 11 Car & Bike, 12 Home & Garden,
13 Tools, 14 Books, 15 Furniture, 16 Fashion, 17 Beauty), 18 = More Finds.

Explore (Figma "Dev handoff · Explore", 2308:206, built in `lib/vingo/explore`): `?tab=explore` opens the Explore
tab on the session default (Collectibles); `&cat=N` selects a category (0 Electronics … 16 Beauty,
i.e. `?category=` minus one) — these match the 17 Explore mock frames. Swipe the poster track or tap a tab: the canvas colour lerps with the
track, the selected tab scrolls into view and the "Jump into" row deals in the new sub-tiles.

Quick chips (Figma "Quick chips" 2682:7957, dark 2738:53163; `lib/vingo/category/quick_chips.dart`,
`quick_chips_search.dart`, facts per listing in `category_data.dart` → `kListingFacts` / `factsOf`):
`search-sony` (no filters), `search-sony-hint` (first-visit hint), `search-sony-bill`, `search-sony-bill-warranty`,
`search-sony-scrolled` (chips pinned), `search-sony-empty` (Warranty + max ₹2,000 → nothing matches),
`search-sony-sheet` (filter sheet from Search), `results-watches-analog`, `results-watches-analog-original`,
`results-watches-analog-scrolled` (header + chips pinned), `results-watches-sheet` (filter sheet from Watches),
`results-consoles` (Gaming › Consoles from Explore, Explore active in the nav), `results-consoles-box`.
More Finds "Comes with" row: `?category=18`. All take `&dark=1`. Where chips appear: Search results for any
non-pet query (pet terms still show the Live pets card), every category / Explore sub-category results page
("Comes with" row under the sort + brand chips) and More Finds. One tap filters (no Apply), chips combine with
AND, counts = results with that chip on, 0 → dimmed but kept, Clear / Clear filters reset chips, price and
condition; Filters opens the sheet (Comes with · Price · Condition, "Show N results" applies). The first-visit
hint shows once per app session (no persistence package in the app yet).

Note: `vingo_shots.mjs --scroll` sends wheel deltas; the web build scrolls roughly ¼ px per unit.

## Dark mode

Figma "Dark mode" design system page (`2618:212`, variable mode **Dark mode**; the older "Dark" mode is not used).
Light is the default and is unchanged; the **only** trigger for dark is the *Dark mode* switch on the User tab
(the app does not follow the phone's setting). Dark changes colours only — layout, motion and timing are the same.

- `VTheme.mode` (`ValueNotifier<bool>`, false = light) in `theme.dart`; `VTheme.dark`; `VTheme.pick(light, dark)`;
  `VTheme.setDark(bool)` is what the switch calls.
- Every colour token (`VC`, `HC`, `BidC`, `EvC`, `CoC`, `CatColors` / `kCategoryDefs` / `kMoreFindsColors`,
  `VShadow`, `BidShadow.floating`, `coFloating`, `Condition.color`) is a getter that returns the light value or
  its Dark-mode counterpart, so build methods pick the current palette. Light values are the same bytes as before.
  Tokens the handoff keeps the same in both modes stay `const`. `VC.onColour` / `VC.onLightColour` are fixed
  white / ink for text and icons on photos, brand yellow and other fills that do not change in dark.
  `VEdge` holds dark-only hairlines (transparent in light). Don't cache a token in a `static final` /
  top-level `final`: read it in `build`.
- Switching: `_ThemeSwitcher` (app.dart) snapshots the current frame, remounts the whole app under
  `ValueKey(dark)` (so `const` widgets, `initState` tweens and painters pick up the new palette), restores the
  selected tab and fades the snapshot out over `VMotion.theme` (250 ms ease-out). Status-bar text turns light
  in dark (`VTheme.systemUi`); the web device frame follows.

- 3D icons ("Vingo 3D", Figma 3057:4797) are the soft glow set: one `<name>.png` for light and dark. They are transparent: no disc, ring or circular clip around them.
  In-flow art only: the header hub icons (Top Deals, Drops, Make a wish) and Explore keep their original art.

Deep links: `?tab=user` opens the User tab (the switch); add `&dark=1` to any link to start in dark mode,
e.g. `?hub=events&dark=1`, `?page=pdp&dark=1`, `?category=8&dark=1`.

## Run

```bash
flutter pub get
flutter run                       # iOS Simulator / connected iPhone (open ios/Runner.xcworkspace once to set signing)
flutter run -d chrome             # web, inside the iPhone frame
```

Screenshots for review (web build):

```bash
flutter build web --no-web-resources-cdn
python3 -m http.server 8090 -d build/web &
node tool/vingo_shots.mjs "hub=events" out/events.png
node tool/vingo_shots.mjs "page=pdp" out/pdp.png --scroll 600
```

## Failure & loading states (Figma "Dev handoff · Failure states", light + Dark mode)

Built in `lib/vingo/states/` and **not wired into the app flow yet**: each frame is a demo page reachable
only with `?page=state-<id>` (add `&dark=1` for the Dark-mode page). Reusable pieces:

- `states_tokens.dart`: `StC` colours (light / dark), `StSize`, `StMotion` (600 ms minimum loading, 900 ms
  spinner, 1400 + 200 ms shimmer sweep, 200 / 400 / 180 ms skeleton rules, 10 s "too long", 60 s payment lock),
  `StShadow`, `StAsset` (3D art, one set for both modes, + icons in `assets/vingo/states/`).
- Category, results and Explore failures use the category-gradient art (Figma 3317:1340):
  `CategoryDef.failedArt` / `noResultsArt`, PNGs in `assets/vingo/states/category/`.
- `states_widgets.dart`: `StMessage` (page / section), `StCta` (dark / yellow, Loading), `StPageActions`,
  `StNotice` + `StNoticeSlot`, `StBidBarLocked`, `StInlineRetry`, `StLoadMore`, `StPhotoFallback`,
  `StPageBackground` (purple / yellow wash), `StFailureSheet` + `StSheetHost` (spring sheet, scrim, lock).
- `skeletons.dart`: `StShimmer` (one band shared by every `StBone` below it), the section skeletons
  (`SkelSectionRail`, `SkelBannerCarousel`, `SkelFilterGrid`, `SkelResultsGrid`, `SkelDrops`, `SkelExplore`,
  `SkelPdp`, …) and `StSkeletonSwitch` (skeleton → content cross-fade).

| Section | Deep links (`?page=…`) |
| --- | --- |
| 01 · Global | `state-offline`, `state-offline-saved`, `state-back-online`, `state-error`, `state-trying`, `state-down`, `state-slow` |
| 02 · Loading | `state-loading-launch`, `state-loading-home`, `state-loading-category`, `state-loading-results`, `state-loading-drops`, `state-loading-live-drop`, `state-loading-explore`, `state-loading-more` |
| 03 · Browse | `state-home-section`, `state-home-feed`, `state-category`, `state-results`, `state-results-empty`, `state-search-empty`, `state-explore`, `state-results-photos` |
| 04 · Drops, bids & checkout | `state-drops`, `state-live-drop`, `state-listing-gone`, `state-connection-lost`, `state-checking-bid`, `state-bid-failed`, `state-map`, `state-order-failed`, `state-payment-failed`, `state-checking-payment`, `state-bids` |
| 05 / 06 · Components, skeletons | `state-components`, `state-skeletons` |

Demo behaviour: "Try again" shows Loading for at least 600 ms and the state stays (the request fails again);
Inline retry and photo fallbacks load on retry; Load more turns into "Couldn’t load more" after 10 s; Back
online hides after 2 s and comes back; Checking payment cannot be dismissed for 60 s.

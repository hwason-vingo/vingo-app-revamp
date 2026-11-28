# Screen ↔ Figma map

Figma file: `5O9okqX3nC2RU5GPTQ0YRO`. Open a node: `https://www.figma.com/design/5O9okqX3nC2RU5GPTQ0YRO/Vingo?node-id=<node id with - instead of :>`.
Open any screen on web with `/?screen=<id>`; the in-app gallery lists the same table. Regenerate with `node scripts/gen-figma-map.cjs`.

| Group | Screen id | Figma frame | Node | Kind | Code |
|---|---|---|---|---|---|
| Onboarding | `welcome` | 01 Welcome | `13:2` | onboarding | `src/screens/onboarding` · WelcomeScreen |
| Onboarding | `login` | 02 Log in | `13:60` | onboarding | `src/screens/onboarding` · LoginScreen |
| Onboarding | `intent` | 03 What brings you here | `13:107` | onboarding | `src/screens/onboarding` · IntentScreen |
| Onboarding | `interests` | 04 Pick interests | `13:156` | onboarding | `src/screens/onboarding` · InterestsScreen |
| Onboarding | `area` | 05 Your area | `13:231` | onboarding | `src/screens/onboarding` · AreaScreen |
| Onboarding | `practice` | 06 Practice auction | `13:280` | onboarding | `src/screens/onboarding` · PracticeScreen |
| Onboarding | `won-credit` | 07 You won | `13:348` | onboarding | `src/screens/onboarding` · WonCreditScreen |
| Onboarding · variant C | `welcome-c` | C · 01 Welcome | `72:1892` | onboarding | `src/screens/onboarding` · WelcomeScreenC |
| Onboarding · variant C | `login-c` | C · 02 Log in | `41:178` | onboarding | `src/screens/onboarding` · LoginScreenC |
| Onboarding · variant C | `interests-c` | C · 03 Pick interests | `41:180` | onboarding | `src/screens/onboarding` · InterestsScreenC |
| Onboarding · variant C | `area-c` | C · 04 Your area | `41:182` | onboarding | `src/screens/onboarding` · AreaScreenC |
| Home page | `explore` | Home · Home | `46:607` | tab | `src/screens/home` · ExploreScreen |
| Home page | `explore-events` | Home · Events | `48:265` | tab | `src/screens/home` · ExploreScreen |
| Home page | `explore-picks` | Home · Picks for you | `48:544` | tab | `src/screens/home` · ExploreScreen |
| Home page | `explore-new` | Home · New finds | `49:643` | tab | `src/screens/home` · ExploreScreen |
| Buy | `explore-v1` | Explore · home (full scroll) | `15:82` | tab | `src/screens/buy` · ExploreV1Screen |
| Buy | `categories` | Categories · hub | `15:399` | stack | `src/screens/buy` · CategoriesScreen |
| Buy | `search-results` | Search · results | `15:597` | stack | `src/screens/buy` · SearchResultsScreen |
| Bidding | `product` | Product · auction (full scroll) | `17:2` | stack | `src/screens/bidding` · ProductScreen |
| Bidding | `bid-sheet` | Bid sheet · set max bid | `17:237` | sheet | `src/screens/bidding` · BidSheetScreen |
| Bidding | `bids` | Bids · live | `17:314` | tab | `src/screens/bidding` · BidsScreen |
| Bidding | `won-tracking` | Won · on its way | `17:445` | stack | `src/screens/bidding` · WonTrackingScreen |
| Sell & Switch | `profile` | Profile · buying, with switch | `18:2` | tab | `src/screens/sell` · ProfileScreen |
| Sell & Switch | `quick-switch` | Quick switch · long-press Profile | `18:182` | overlay | `src/screens/sell` · QuickSwitchOverlay |
| Sell & Switch | `today` | Selling · Today | `18:266` | tab | `src/screens/sell` · TodayScreen |
| Sell & Switch | `offers` | Selling · Offers | `18:382` | tab | `src/screens/sell` · OffersScreen |
| Sell & Switch | `new-listing` | Selling · New listing, photos | `18:492` | stack | `src/screens/sell` · NewListingScreen |
| Placeholders | `watchlist` | — (Product rules only) | `24:41` | tab | `src/screens/misc` · WatchlistScreen |
| Placeholders | `messages` | — (Product rules only) | `24:41` | tab | `src/screens/misc` · MessagesScreen |
| Placeholders | `listings` | — (Product rules only) | `24:41` | tab | `src/screens/misc` · ListingsScreen |

## Design-system sources
| Figma page | Node | Code |
|---|---|---|
| Tokens | 2:3 | `src/theme/tokens.ts` |
| Icons | 2:4 | `src/icons/Icon.tsx`, `assets/icons` |
| Assets | 4:2 | `src/assets/images.ts`, `assets/images` |
| Components | 2:6 | `src/components/*` (header comment holds the node id) |
| Home page components | 43:3 | `CategoryIcons`, `SubcategoryItem`, `HomeTab`, `HomeSearch`, `HomeCategory` |
| Product rules | 2:13 | behaviour: bidding, offers, mode switch, onboarding, categories |

## Not built (intentionally)
- Onboarding frames `41:176` (older C welcome) and `71:352`, `71:393`, `71:410` (older 393×852 set): superseded.
- Watchlist / Messages / Listings tabs: no Figma frame (placeholders).
- Illustration style page (60:4…60:13): reference only, not used by any frame yet.

## Latest additions
- Onboarding C is one continuous flow (`OnboardingFlowC`): the 4 frames share one tile layer and animate 700ms between steps (notes 47:705 / 47:711 / 47:717).
- Home header = "Home header · round 2" `145:766`, option 2 (Airbnb raised pills) with the tint following the selected promo/category (`149:899`, `149:968`, `149:1041`, `149:1114`, `149:1192`, `149:1269`) — `src/screens/home/HomeHeader.tsx`.

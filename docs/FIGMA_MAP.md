# Screen ↔ Figma map

Figma file: `5O9okqX3nC2RU5GPTQ0YRO`. Open a node: `https://www.figma.com/design/5O9okqX3nC2RU5GPTQ0YRO/Vingo?node-id=<node id with - instead of :>`.
Open any screen on web with `/?screen=<id>`; the in-app gallery lists the same table. Each area's `lib/screens/<area>/index.dart` is the source of truth; keep this table in sync when adding a screen.

| Group | Screen id | Figma frame | Node | Kind | Code |
|---|---|---|---|---|---|
| Onboarding | `welcome` | 01 Welcome | `13:2` | onboarding | `lib/screens/onboarding` · WelcomeScreen |
| Onboarding | `login` | 02 Log in | `13:60` | onboarding | `lib/screens/onboarding` · LoginScreen |
| Onboarding | `intent` | 03 What brings you here | `13:107` | onboarding | `lib/screens/onboarding` · IntentScreen |
| Onboarding | `interests` | 04 Pick interests | `13:156` | onboarding | `lib/screens/onboarding` · InterestsScreen |
| Onboarding | `area` | 05 Your area | `13:231` | onboarding | `lib/screens/onboarding` · AreaScreen |
| Onboarding | `practice` | 06 Practice auction | `13:280` | onboarding | `lib/screens/onboarding` · PracticeScreen |
| Onboarding | `won-credit` | 07 You won | `13:348` | onboarding | `lib/screens/onboarding` · WonCreditScreen |
| Onboarding · variant C | `welcome-c` | C · 01 Welcome | `72:1892` | onboarding | `lib/screens/onboarding` · WelcomeScreenC |
| Onboarding · variant C | `login-c` | C · 02 Log in | `41:178` | onboarding | `lib/screens/onboarding` · LoginScreen(variantC: true) |
| Onboarding · variant C | `interests-c` | C · 03 Pick interests | `41:180` | onboarding | `lib/screens/onboarding` · InterestsScreenC |
| Onboarding · variant C | `area-c` | C · 04 Your area | `41:182` | onboarding | `lib/screens/onboarding` · AreaScreenC |
| Home page | `explore` | Home · Home | `46:607` | tab | `lib/screens/home` · ExploreScreen |
| Home page | `explore-events` | Home · Events | `48:265` | tab | `lib/screens/home` · ExploreScreen |
| Home page | `explore-picks` | Home · Picks for you | `48:544` | tab | `lib/screens/home` · ExploreScreen |
| Home page | `explore-new` | Home · New finds | `49:643` | tab | `lib/screens/home` · ExploreScreen |
| Buy | `explore-v1` | Explore · home (full scroll) | `15:82` | tab | `lib/screens/buy` · ExploreV1Screen |
| Buy | `categories` | Categories · hub | `15:399` | stack | `lib/screens/buy` · CategoriesScreen |
| Buy | `search-results` | Search · results | `15:597` | stack | `lib/screens/buy` · SearchResultsScreen |
| Bidding | `product` | Product · auction (full scroll) | `17:2` | stack | `lib/screens/bidding` · ProductScreen |
| Bidding | `bid-sheet` | Bid sheet · set max bid | `17:237` | sheet | `lib/screens/bidding` · BidSheetScreen |
| Bidding | `bids` | Bids · live | `17:314` | tab | `lib/screens/bidding` · BidsScreen |
| Bidding | `won-tracking` | Won · on its way | `17:445` | stack | `lib/screens/bidding` · WonTrackingScreen |
| Sell & Switch | `profile` | Profile · buying, with switch | `18:2` | tab | `lib/screens/sell` · ProfileScreen |
| Sell & Switch | `quick-switch` | Quick switch · long-press Profile | `18:182` | overlay | `lib/screens/sell` · QuickSwitchOverlay |
| Sell & Switch | `today` | Selling · Today | `18:266` | tab | `lib/screens/sell` · TodayScreen |
| Sell & Switch | `offers` | Selling · Offers | `18:382` | tab | `lib/screens/sell` · OffersScreen |
| Sell & Switch | `new-listing` | Selling · New listing, photos | `18:492` | stack | `lib/screens/sell` · NewListingScreen |
| Placeholders | `watchlist` | — (Product rules only) | `24:41` | tab | `lib/screens/misc` · Placeholder |
| Placeholders | `messages` | — (Product rules only) | `24:41` | tab | `lib/screens/misc` · Placeholder |
| Placeholders | `listings` | — (Product rules only) | `24:41` | tab | `lib/screens/misc` · Placeholder |

## Design-system sources
| Figma page | Node | Code |
|---|---|---|
| Tokens | 2:3 | `lib/theme/tokens.dart` |
| Icons | 2:4 | `lib/icons/icon.dart` + `icon_paths.dart`, `assets/icons` |
| Assets | 4:2 | `lib/assets/images.dart`, `assets/images` |
| Components | 2:6 | `lib/components/*.dart` (comment above each widget holds the node id) |
| Home page components | 43:3 | `lib/components/home_parts.dart` (`CategoryIcon`, `SubcategoryItem`, `HomeTab`, `HomeSearch`, `HomeCategory`) |
| Product rules | 2:13 | behaviour: bidding, offers, mode switch, onboarding, categories |

## Not built (intentionally)
- Onboarding frames `41:176` (older C welcome) and `71:352`, `71:393`, `71:410` (older 393×852 set): superseded.
- Watchlist / Messages / Listings tabs: no Figma frame (placeholders).
- Illustration style page (60:4…60:13): reference only, not used by any frame yet.

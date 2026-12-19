/** Every screen in the app. One id per Figma frame (see docs/FIGMA_MAP.md). */
export const SCREEN_IDS = [
  // Final homepage (Figma page "Dev handoff · Final homepage")
  'home-final', 'home-final-gaming',
  // Onboarding (Figma page "Onboarding")
  'welcome', 'login', 'intent', 'interests', 'area', 'practice', 'won-credit',
  'welcome-c', 'login-c', 'interests-c', 'area-c',
  // Buying tabs
  'explore', 'explore-events', 'explore-picks', 'explore-new', 'watchlist', 'bids', 'messages', 'profile',
  // Selling tabs
  'today', 'listings', 'offers',
  // Pushed screens
  'categories', 'search-results', 'product', 'won-tracking', 'new-listing', 'explore-v1',
  // Events
  'freebie-collectible', 'pdp-reactions',
  'bid-result-pop-won', 'bid-result-pop-line', 'bid-result-pop-lost',
  'bid-result-flip-won', 'bid-result-flip-line', 'bid-result-flip-lost',
  'bid-result-ribbon-won', 'bid-result-ribbon-line', 'bid-result-ribbon-lost',
  'bid-result-holo-won', 'bid-result-holo-line', 'bid-result-holo-lost',
  'bid-result-pack-won', 'bid-result-pack-line', 'bid-result-pack-lost',
  'bid-result-spotlight-won', 'bid-result-spotlight-line', 'bid-result-spotlight-lost',
  'bid-result-reel-won', 'bid-result-reel-line', 'bid-result-reel-lost',
  'bid-result-stamp-won', 'bid-result-stamp-line', 'bid-result-stamp-lost',
  'bid-result-gilded-won', 'bid-result-gilded-line', 'bid-result-gilded-lost',
  'bid-result-medal-won', 'bid-result-medal-line', 'bid-result-medal-lost',
  'bid-result-halo-won', 'bid-result-halo-line', 'bid-result-halo-lost',
  'bid-result-podium-won', 'bid-result-podium-line', 'bid-result-podium-lost',
  'bid-result-final-won', 'bid-result-final-line', 'bid-result-final-lost',
  'bid-won-pay', 'similar-listings',
  // Share card (after paying for a Freebie Friday win)
  'share-card-ticket', 'share-card-polaroid', 'share-card-poster', 'share-card-holo', 'share-card-receipt', 'share-card-magazine', 'share-card-boarding', 'share-card-certificate', 'share-card-orbit', 'share-card-stamp', 'share-card-blackcard', 'share-card-stats',
  'share-polaroid-light', 'share-polaroid-dark', 'share-poster-light', 'share-poster-dark',
  // Sheets / overlays
  'bid-sheet', 'quick-switch',
] as const;
export type ScreenId = (typeof SCREEN_IDS)[number];

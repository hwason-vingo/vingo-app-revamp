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
  // Sheets / overlays
  'bid-sheet', 'quick-switch',
] as const;
export type ScreenId = (typeof SCREEN_IDS)[number];

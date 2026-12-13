# Reviewing the build (for designers)

1. Open the app (browser link from the maintainer, or `flutter run` on a simulator / phone).
2. The **Screen gallery** lists every frame from Figma with its node id. Tap a row to open that screen, or **Figma ↗** to open the frame.
3. Flip **Dark mode** in the gallery to check dark tokens.
4. Run through the flows with *Run the app from the start*:
   - Onboarding → Explore (Home / Events / Picks / New finds feeds) → Search → Categories
   - Product → Bid sheet → slide to confirm → Bids → Won & tracking
   - Profile → *Switch to selling* (or long-press Profile) → Today → Offers → New listing
5. File mismatches as GitHub issues: screen id, what Figma shows, what the app shows, screenshot.

## Known gaps (be aware when reviewing)
- **Watchlist, Messages, Listings** tabs are in the Product rules but have no Figma frame yet — shown as "Not designed yet".
- Figma has older/alternate frames (Onboarding "C" variants, the older Explore v1). They are built and labelled in the gallery.
- Fake status bar / home indicator are drawn on web only; iOS/Android use the real ones.

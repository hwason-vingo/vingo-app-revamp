# Won sheet + Bid live (Top bidder card) — motion

The two gold moments on the product page, as built in this app:

| Moment | When | Code |
|---|---|---|
| **Won sheet** | The drop ends while you hold #1 | `lib/vingo/events/end_of_bid/won_sheet.dart` (`WonPayOverlay`) |
| **Bid live · Top bidder card** | Every accepted slide-to-bid / Custom bid after your first | `lib/vingo/bid/bid_live_overlay.dart` (`BidLiveOverlay`, `TopBidderCard`) |

Shared pieces (frost, fade-up, 4-point glint, oval glow, gloss sweep) live in
`lib/vingo/events/end_of_bid/gold_fx.dart`. Every number below is in the code and in
`won-bid-live-motion.json`.

Figma: *Dev handoff - Final Events* → Events/Won overlay (1777:1776), Events/Won sheet (1787:1903,
spec 1788:1944), Events/Bid live overlay (2122:3178), Events/Top bidder card (2564:3587),
Events 3D/trophy (2564:3540, shipped as `assets/vingo/events/won_trophy.png`).

## Won sheet

The PDP frosts over and a full-width light sheet rises with a big 3D trophy and one clear action.

| ms | What moves |
|---|---|
| 0 → 240 | Frost (white 88 % + black 5 %, blur σ 12) fades in; the sheet springs up from 560 pt (stiffness 220, damping 20) |
| 120 → 620 | Light rays fade in and keep turning (one turn every 24 s); gold glow grows 0.8 → 1, then breathes ±4 % every 2.4 s |
| 140 | **Trophy pops**: spring (280 / 15) 0.6 → 1, −8° → 0, 28 pt → 0 — a small overshoot, then a slow ±3 pt float (3 s) |
| 220 → 720 | Two halo rings scale in (0.85 → 1); one ripple runs out from 150 to 350 and fades |
| 260 + i × 14 | **Burst**: 4 coins, 7 confetti and 5 glints fly out of the trophy to their places (700 ms ease-out, spinning in from ±240°), then bob ±3 pt; glints twinkle |
| 300 / 360 / 420 | Title, body, buttons fade up 10 pt |
| 420 | Success haptic (medium) |
| 450 + i × 20 | 26 gold dust dots fade in and shimmer |
| 900 → 1650 | One gloss sweep crosses **Pay ₹836 now** |

Pay is the hero (246 wide); **Later** is a quiet 100-wide outline. Later, a tap on the frost or a
swipe down closes it (sheet out 220 ms ease-in, frost out 200 ms). The countdown ticks every second.

## Bid live · Top bidder card

The PDP frosts over, the headline says what happened, and a gold card lands with a crown coin.

| ms | What moves |
|---|---|
| 0 → 200 | Frost fades in |
| 60 / 120 | "Your bid of ₹836 is leading the drop" and the sub-line fade up 12 pt |
| 80 | **Card lands**: spring (260 / 20) 0.86 → 1, 40 pt → 0, tipped back 12° → flat; gold glow grows under it |
| 140 | Octagon spins in −20° → 0 (spring 200 / 16) |
| 260 → 820 | **Coin flips** over on Y (180° → 0, ease-out-back) and lands — success haptic at 780 |
| 480 / 760 | Coin halo fades in, then swells once |
| 520 / 580 / 680 | Eyebrow, "top bidder" (0.9 → 1, ease-out-back), chip |
| 560 → 1080 | The amount counts up from your previous bid |
| 640 | Crown drops 8 pt into the coin |
| 700 → 1600 | Foil sheen slides across the card |
| 820+ | Glints twinkle; from 1.4 s the card floats ±2 pt |
| 2400 | Auto-dismiss (or tap anywhere): fade + 0.96 scale, 220 ms |

At #2 or lower the coin shows the rank, the card reads "YOUR BID IS LIVE AT / ₹836" with
"#3 of 93 · raise to lead", and the headline becomes "Your bid of ₹836 is live".

## Videos (this app's web build, 30 fps, 2×)

- `won_sheet.mp4` — end the drop at #1 (long-press the clock), sheet in, idle, Later
- `bid_live_top_bidder.mp4` — slide to bid from #7, Top bidder card in, auto-dismiss

## QA links

`?page=won-pay&bare=1` · `?page=pdp-bid-live&bare=1` · `?page=pdp-bid-live-behind&bare=1` (rank #2+).
On the QA links the Bid live overlay stays until tapped.

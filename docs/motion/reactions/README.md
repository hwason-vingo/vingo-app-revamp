# Reactions (product page) — motion export

Revised, more prominent reaction floats as built in `lib/vingo/bid/reactions.dart`.
Every value here matches the code; `reactions-motion.json` lists them all.

## What changed

| | Before | Now |
|---|---|---|
| Float size | 24 dp | **46 dp** |
| Opacity | 85 % | **100 %**, soft shadow (`#00000040`, blur 8, y 3) |
| Rise / duration | 260 dp / 1.4 s | **360 dp / 1.8 s** |
| Shape over time | pop in, constant size | pop in (0.6 → 1, 160 ms, ease-out-back), then **shrinks to half** as it rises |
| Other people's reactions | 20 dp, 75 % | 24 dp, 70 % |
| Max on screen | 14 | 24 |
| Layer | behind the picker wash | **in front of the wash** |

## Files

| File | Canvas | Markers | Use |
|---|---|---|---|
| `ff_reaction_fire.json` | 150 × 420 | `a` `b` `c` (yours, 46 dp) · `ambient_a` `ambient_b` `ambient_c` (others, 24 dp / 70 %) — 1.8 s each | One per tap |
| `ff_reaction_heart_eyes.json` | ″ | ″ | ″ |
| `ff_reaction_wow.json` | ″ | ″ | ″ |
| `ff_reaction_clap.json` | ″ | ″ | ″ |
| `ff_reaction_money.json` | ″ | ″ | ″ |
| `ff_reaction_picker.json` | 402 × 874 (full screen) | `open` (0–1 s, spring 320/24 + staggered cells) · `close` (180 ms) | Picker, wash and 🔥 → × button |
| `reactions-motion.json` | — | — | All values and formulas |

**Placing a float.** Put canvas point **(76, 418)** on the reaction button's top-centre
(Figma 338,376 → (362, 376) on a 402 wide screen). Pick marker `a`, `b` or `c` at random per tap so
taps don't stack identically; add one widget per tap and remove it when it finishes.

```dart
Positioned(
  left: buttonTopCentre.dx - 76, top: buttonTopCentre.dy - 418, width: 150, height: 420,
  child: Lottie.asset('…/ff_reaction_clap.json', controller: c, onLoaded: (comp) {
    final m = comp.getMarker(['a', 'b', 'c'][rng.nextInt(3)])!;
    c.duration = comp.duration;
    c.animateTo(m.end, from: m.start).whenComplete(onDone);
  }),
)
```

The app itself draws floats natively (`ReactionLayer`, one ticker for all floats), which is the
reference; the Lottie files are for platforms or prototypes that can't run that code.

## Videos (recorded from this app's web build, `?page=pdp&bare=1`)

- `reactions_main_app_demo.mp4` — open picker, a run of mixed taps, others' reactions, close
- `reaction_fire.mp4`, `reaction_heart_eyes.mp4`, `reaction_wow.mp4`, `reaction_clap.mp4`, `reaction_money.mp4` — six taps each
- `reaction_picker.mp4` — picker open and close

## Credits

Emoji images embedded in the Lottie files are Noto Emoji (Google), Apache License 2.0.

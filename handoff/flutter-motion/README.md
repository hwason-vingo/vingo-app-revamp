# Freebie Friday: motion handoff for Flutter

Every animation in the Freebie Friday bidding flow, exported from the React Native prototype in this repo: the "You won" pay-now overlay, the "You bagged it!" reveal, both end-of-bid screens, the emoji reactions on the product page, and the micro-interactions.

Nothing was eyeballed. Durations, keyframes, curves and spring physics were read from the app's source and recomputed with the same formulas React Native uses. Every Lottie file was then rendered frame by frame with the Flutter `lottie` package and compared with frames captured from the running app (see `previews/`).

## What's in here

```
flutter-motion/
├── README.md                  ← this guide
├── motion-spec.json           ← every animation: timing, keyframes, curves, springs, source line, Flutter symbol, Lottie file
├── lottie/
│   ├── screens/               ← whole screens, pixel-matched to the app (demo data baked in)
│   │   ├── ff_pay_now_overlay.json     402×874   enter · dismiss · haptic_success
│   │   ├── ff_bagged_it.json           402×874   entrance · idle · reduced_motion · haptic_success · interactive
│   │   ├── ff_eob_next_in_line.json    402×874   entrance · idle
│   │   └── ff_eob_lost.json            402×874   entrance · idle
│   ├── elements/              ← decorative layers only, to sit under / over your own live widgets
│   └── reactions/             ← one float per emoji, played on each tap (markers a · b · c)
│       ├── ff_reaction_fire.json        96×300   🔥
│       ├── ff_reaction_heart_eyes.json  96×300   😍
│       ├── ff_reaction_wow.json         96×300   😮
│       ├── ff_reaction_clap.json        96×300   👏
│       └── ff_reaction_money.json       96×300   💸
├── dart/
│   ├── vingo_motion.dart      ← exact curves, springs and keyframe tracks (no dependencies)
│   ├── ff_lottie.dart         ← Lottie player: entrance → idle loop, skip, reduced motion, haptics, photo swap
│   └── reaction_float.dart    ← reactions: native float layer (recommended) and a Lottie float widget
├── previews/                  ← app vs Flutter render, side by side
└── tools/                     ← the Python generators (only needed to change or rebuild a file)
```

All times are **milliseconds from the moment that screen or overlay mounts**. All sizes are **logical px on the 402 × 874 design frame** (iPhone 16 Pro, the Figma frame size).

## The flow, and what animates where

| # | Moment | Screen (Figma node) | Lottie | Dart |
|---|---|---|---|---|
| 1 | User taps **Place bid** | Bid sheet slides up (17:237) | none (one tween) | `MicroMotion.bottomSheetIn` |
| 2 | User drags **Slide to place bid** | Slide-to-confirm in the sheet | none (gesture driven) | `MicroMotion.slide*`, `RnSpring.slideSnapBack` |
| 3 | Auction ends, user won | **You won the bid!** pay-now overlay (1777:1923) | `ff_pay_now_overlay` | `PayNowMotion` |
| 4 | Payment succeeds | **You bagged it!** (1690:1363) | `ff_bagged_it` | `BaggedItMotion` |
| 5 | Auction ends, user is #2 | **So close!**, next in line (1690:1518) | `ff_eob_next_in_line` | `EndOfBidMotion` |
| 6 | Auction ends, user lost | **Not this time** (1690:1628) | `ff_eob_lost` | `EndOfBidMotion` |
| – | Any button, card or rail item pressed | everywhere | none | `MicroMotion.pressScale` (0.98) |

Moving between screens is a plain cut in the prototype. Use your normal page route; the overlays animate themselves.

## Setup

```yaml
# pubspec.yaml
dependencies:
  lottie: ^3.8.2          # tested with 3.8.2 on Flutter 3.50

flutter:
  assets:
    - assets/motion/      # copy lottie/screens/*.json and lottie/elements/*.json here
    - assets/motion/reactions/   # lottie/reactions/*.json (only if you use ReactionLottieFloat)
```

Copy `dart/vingo_motion.dart`, `dart/ff_lottie.dart` and `dart/reaction_float.dart` into `lib/`.

**Two settings matter for every file:**

1. **`LottieOptions(enableApplyingOpacityToLayers: true)`.** The files fade whole groups (a pill with its label, a card with its photo). Without this option, overlapping children fade separately and look wrong mid-fade. `FfLottie` already sets it.
2. **Load with `Lottie.asset` or `Lottie.memory`, not a bare `LottieComposition.fromBytes`.** The screen files embed photos, and only the widget constructors load embedded images.

## Two ways to use the files

**A. Whole-screen Lottie (fastest; exact to the app).** Each `screens/` file is the full screen: background, card, copy, buttons. The text and photo are the prototype's demo data (₹836, "Hot Wheels Datsun 240Z", and so on), drawn as vector outlines. Use this to ship a demo, to check your build frame by frame, or for any screen whose content never changes.

**B. Live widgets + element Lotties + `vingo_motion.dart` (recommended for production).** Price, item name, seller, countdown and photo change per auction, so build them as Flutter widgets and animate them with the exact tracks in `vingo_motion.dart`. Then layer the decorative parts (rays, rings, sparkles, sheen, halo) from `elements/` above or below them. All of these run on the same clock, so they stay in sync.

You can mix the two: for example, use the `ff_bagged_it` Lottie for the background and card, with live text widgets on top driven by `FfLottieController.ms`.

## Playing a screen Lottie

`FfLottie` plays one marker once, then loops another marker forever. It also handles "reduce motion", haptic markers and photo replacement:

```dart
final motion = FfLottieController();

FfLottie(
  'assets/motion/ff_bagged_it.json',
  play: 'entrance',                    // 0 → 5670 ms
  thenLoop: 'idle',                    // seamless loop of the twinkle + card sheen
  reducedMotionMarker: 'reduced_motion',
  controller: motion,
  images: {'item_photo': NetworkImage(order.photoUrl)},   // swap the demo photo
  onPlayed: () => setState(() => ready = true),
)

// "Tap anywhere to skip" (the app allows it until 5270 ms):
GestureDetector(onTap: motion.skip, behavior: HitTestBehavior.opaque, child: const SizedBox.expand())
```

Embedded image ids are `item_photo` (all four screens use the card photo slot) and `similar_1` / `similar_2` (the "Still want one?" rail on the lost screen). Your image replaces the demo photo and is drawn at the same size (cover-fit), clipped to the same rounded rect.

The markers on each file:

| File | Marker | ms | Use |
|---|---|---|---|
| `ff_pay_now_overlay` | `enter` | 0 → 1000 | play on mount (the spring is within 0.03 px of rest by 1000) |
| | `dismiss` | 1000 → 1220 | `await motion.playMarker('dismiss')`, then pop the route |
| | `haptic_success` | 320 | fired by `FfLottie` |
| `ff_bagged_it` | `entrance` | 0 → 5670 | play on mount |
| | `interactive` | 5270 | enable the buttons from here (they fade in 5270 → 5570) |
| | `haptic_success` | 1231 | the flip lands; fired by `FfLottie` |
| | `idle` | 5670 → 117470 | loop forever (the 2.6 s twinkle and 4.3 s sheen line up exactly every 111.8 s) |
| | `reduced_motion` | 117470 | still end frame, twinkle held at 0.5 (exactly what the app shows) |
| `ff_eob_next_in_line`, `ff_eob_lost` | `entrance` | 0 → 2400 | play on mount |
| | `idle` | 2400 → 236400 | loop forever (the 26 s spin and 3.6 s float line up every 234 s) |

**Haptics.** The app plays the system *notification success* pattern (`expo-haptics`). Flutter's `HapticFeedback` has no success pattern, so `FfLottie` uses `HapticFeedback.mediumImpact()`. For the exact iOS feel, replace that one line in `ff_lottie.dart` with a package that exposes `UINotificationFeedbackGenerator`.

**Reduce motion.** `FfLottie` reads `MediaQuery.disableAnimationsOf(context)`. When it is on, it shows the `reducedMotionMarker` frame (or the end of the entrance), plays nothing and fires no haptics. This matches the app's bagged-it screen. Hide your skip gesture in that case.

**Screen sizes.** The screen files are 402 × 874. On other sizes:

- **Pay overlay:** use `fit: BoxFit.fitWidth, alignment: Alignment.bottomCenter`. The sheet sits on the bottom edge.
- **Other screens:** use `BoxFit.contain` on a background of the matching colour, or use approach B. The app scales the artwork by `u = min(h / 874, w / 390) × (h < 720 ? 0.92 : 1)` and keeps text at its own size. `vingo_motion.dart` accepts `u` where it matters (`cardTransform(ms, u: u)`).

## Building it with widgets (approach B)

Drive everything from one clock per screen. `MotionClock` wraps an `AnimationController` and gives the playhead in ms:

```dart
late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 7900));
late final clock = MotionClock(_c, 7900);

@override
void initState() {
  super.initState();
  _c.forward();   // linear, 0 → 7900, exactly like the app's clock
}

AnimatedBuilder(
  animation: clock,
  builder: (context, _) {
    final ms = clock.value;
    return Stack(children: [
      Opacity(opacity: BaggedItMotion.washOpacity.at(ms), child: const GoldWash()),
      // the card: a real widget, transformed exactly like the app (900 px perspective)
      Positioned(
        left: 201 - 97.5, top: 257 - 137.5, width: 195, height: 275,
        child: Transform(
          alignment: Alignment.center,
          transform: BaggedItMotion.cardTransform(ms),
          child: BaggedItMotion.showBack(ms) ? const CardBack() : CardFront(order: order),
        ),
      ),
      Opacity(opacity: BaggedItMotion.buttonsOpacity.at(ms), child: const ShareButtons()),
    ]);
  },
)
```

Every track in `motion-spec.json` has a `flutter` field naming its symbol in `vingo_motion.dart`. A few patterns repeat:

- **`Track(keys).at(ms)`** is a keyframe track: per-segment easing, clamped at both ends. This is the app's `kf()`. The default easing is `easeInOutQuad`, not linear.
- **`timeline(ms, delay, duration, curve)`** is a one-shot 0 → 1 tween. The default curve is `easeOutCubic` (the app's `useTimeline`).
- **`loop(ms, period, delay, curve)`** is a repeating 0 → 1 tween (the app's `useLoop`).
- **`springAt(spring, ms, from, to)`** gives the exact React Native spring position at `ms`. For gesture-driven springs, use `controller.animateWith(SpringSimulation(RnSpring.payBack, from, to, velocity, tolerance: const Tolerance(distance: 0.001, velocity: 0.001)))`.

### Why not `Curves.easeOutCubic`?

Flutter's named curves are cubic-bezier approximations. React Native's `Easing.out(Easing.cubic)` is the exact polynomial `1 − (1 − t)³`, and Flutter's version differs from it by up to about 2 % of the travel. Over a 500 px move that is about 11 px mid-flight, which is visible side by side. `RnEasing` and `RnCurve` in `vingo_motion.dart` are the exact functions. Use `RnCurve(RnEasing.easeOutCubic)` anywhere Flutter wants a `Curve`.

The same applies to springs. React Native's `friction` / `tension` and `bounciness` configs are converted to `stiffness` / `damping` with React Native's own formulas. The values are in `motion-spec.json` and `RnSpring`:

| Spring | RN config | stiffness | damping | ζ | settles |
|---|---|---|---|---|---|
| `payIn`: pay sheet rises | stiffness 220, damping 20 | 220 | 20 | 0.674 | 1433 ms |
| `payBack`: swipe released short | stiffness 260, damping 20 | 260 | 20 | 0.620 | 1250 ms from 110 px |
| `eyebrowPop`: end-of-bid eyebrow | friction 6, tension 140 | 592.2 | 19 | 0.390 | 967 ms |
| `titleWord`: each title word | friction 7, tension 120 | 519.8 | 22 | 0.482 | 783 ms |
| `slideSnapBack`: slide-to-bid | bounciness 6 | 342.1 | 27.51 | 0.744 | 1017 ms from 200 px |
| `defaultSpring`: slide gesture cancelled | `{}` | 230.2 | 22 | 0.725 | 1200 ms from 200 px |

Settle times for the gesture springs depend on how far the user dragged. All springs are mass 1 and come to rest within 0.001.

## Screen by screen

### 3 · You won the bid! (pay-now overlay)

| ms | What happens | Spec id |
|---|---|---|
| 0 → 240 | Scrim fades in (easeOutCubic) | `pay.scrim.in` |
| 0 → 1433 | Sheet springs up from +520 px (overshoots to −29 px at ≈ 300 ms) | `pay.sheet.in` |
| 120 → 520 | Rings + white highlight bloom: opacity 0 → 1, scale 0.9 → 1 (easeOutCubic) | `pay.rings.in` |
| 320 | Success haptic | `pay.haptic` |
| every 1 s | Countdown text ticks (no tween) | `pay.countdown` |
| dismiss | Sheet → +520 px in 220 ms (easeInCubic); scrim → 0 in 200 ms (RN default easing) | `pay.dismiss` |
| swipe | Sheet follows the finger downwards. Release with dy > 110 px or vy > 1 px/ms dismisses; otherwise it springs back (`payBack`) | `pay.swipe` |

The scrim is a **blur plus a tint**. Lottie can't blur what's behind it, so put a `BackdropFilter(filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6))` under the Lottie (or under `ff_pay_scrim`) and fade it with the same `PayNowMotion.scrim(ms)`. The Lottie carries the dark tint (#161616 at 80 % over a light smoke layer). For widgets, use `ff_pay_scrim` + `ff_pay_rings` (put the rings inside the sheet so they ride with it), and use `PayNowMotion.sheetY` for the sheet.

### 4 · You bagged it!

A single linear clock runs from 0 to 7900 ms. Buttons become tappable at 5270, and the idle loops start at 5670.

| ms | What happens | Spec id |
|---|---|---|
| 0 → 530 | Card drops in face down (−70 px, wobble 12° → −10° → 5° → 0°) | `won.card` |
| 380 → 1138 | 10 gold rays are pulled into the card, one every 62 ms | `won.rays` |
| 530 → 1130 | Card squeezes as it charges; it shakes ±4 px between 560 and 1040 | `won.card` |
| 1030 → 1130 | White floods to the gold wash | `won.wash` |
| 1130 → 1480 | Card flips: edge-on at 1230, faces swap at 1231, swings past 14° and settles. It also grows to 1.24 × 1.18 | `won.card` |
| 1135 → 2320 | 46 sparkles burst out (17 gold dots, 15 white dots, 14 stars) | `won.sparkles` |
| 1160 → 1920 | Three rings ripple out (starting 1160 / 1230 / 1300) | `won.rings` |
| 1231 | Success haptic | `won.haptic` |
| 1400 → 2000 | Light sweeps across the photo | `won.card.sweep` |
| 1900 → 2400 | Card bounces and settles at 1.14× | `won.card` |
| 2430 → 2760 | Pill text rolls: "Highest bid ₹836" drops out and "Won at ₹836" drops in | `won.pill.roll` |
| 3200 → 3540 | "YOU WON" pill + "You bagged it!" fade in | `won.copy.headline` |
| 3400 → 4070 | Card, rings, sparkles and headline slide up 96 px; card shrinks 1.14 → 1 | `won.slide_up` |
| 4200 → 4470 | Sub copy + paid chip fade in | `won.copy.details` |
| 4500 → 5560 | Paid shield jumps, double-flips (720° rotateX), lands | `won.shield.jump` |
| 5090 → 5610 | 7 chips burst from the shield | `won.chips` |
| 5270 → 5570 | "Share your victory" + "View order" fade in (tappable from 5270) | `won.buttons` |
| 5670 → ∞ | Stars twinkle (2.6 s) and a sheen crosses the card every 4.3 s | `won.idle.*` |

**Skip.** Before 5270, a tap anywhere jumps the clock to 7900 and starts the loops (`FfLottieController.skip()`). **Replay.** After 5270, a tap on the card restarts the reveal. **Reduce motion.** No entrance, end state, twinkle at 0.5.

**Card perspective.** React Native flips the card with a 900 px perspective. Lottie for Flutter has no 3D, so in the Lottie files the flip is drawn as a flat horizontal squash (`scaleX × cos θ`). It is identical edge-on and face-on, and only differs in the ~250 ms between, where the app shows the near edge slightly taller. If that matters to you, build the card as a widget with `BaggedItMotion.cardTransform(ms)`, which is the true 3D transform. It was checked against the app frame at 1300 ms: the right edge is nearer, 347 px tall vs 302 px on the left. Put `ff_bagged_card_light` inside the card for the sweep and sheen. The paid shield's `rotateX` (perspective 300) is likewise flattened in Lottie; `shieldRotXDeg` gives the real angle.

### 5 · So close! (next in line) and 6 · Not this time (lost)

The two screens animate identically. They differ in metal (silver / rose), copy and the block under the subtitle: an info chip on "next in line", the "Still want one?" rail on "lost".

| ms | What happens | Spec id |
|---|---|---|
| 60 → 960 | Glow fades in (easeOutCubic); from 900 it breathes 1 → 1.06 → 1 every 3.2 s | `eob.glow` |
| 200 / 320 / 440 → +800 | Three rings bloom with overshoot: easeOutBack(1.3), scale 0.55 → 1 | `eob.rings` |
| 0 → ∞ | The dashed outer ring turns once every 26 s | `eob.ring3.spin` |
| 380 → 1280 | Card rises 140 px into the glow: easeOutBack(1.25), scale 0.8 → 0.98 | `eob.card.rise` |
| 1100 → 2000 | Sheen crosses the card once (easeInOutCubic) | `eob.card.sheen` |
| 1150 | Eyebrow pill pops (spring `eyebrowPop`), "#2 IN LINE" / "#7 OF 93" | `eob.eyebrow.pop` |
| 1270, 1360, (1450) | Title words pop in one by one (spring `titleWord`), rising 26 px | `eob.title.words` |
| 1300 → ∞ | Card floats 0 → −6 → 0 px every 3.6 s | `eob.card.float` |
| 1530 → 2090 | Subtitle rises 16 px + fades in | `eob.sub.rise` |
| 1670 / 1710 → +560 | Info chip (next in line) or rail (lost) rises 16 px | `eob.chip.rise`, `eob.rail.rise` |
| 1830 → 2390 | CTA + link rise 30 px | `eob.cta.rise` |

For widgets, use `ff_eob_halo_next_in_line` / `ff_eob_halo_lost` (glow + rings, with their own entrance → idle markers) behind your card, `ff_eob_card_sheen` inside the card's clip, and `EndOfBidMotion` for the card, eyebrow, words and rises.

### Micro-interactions

| Interaction | Behaviour | Dart |
|---|---|---|
| Press (CTAs, result buttons, product cards, rail items) | Scale 0.98 while pressed, instant (no tween) | `MicroMotion.pressScale` |
| "View order" link | Opacity 0.6 while pressed | `MicroMotion.linkPressedOpacity` |
| Bid sheet | Slides up from its height (729) in 280 ms, easeOutCubic; scrim appears instantly | `MicroMotion.bottomSheetIn`, `bottomSheetCurve` |
| Slide to place bid | Thumb follows the finger. Label fades out over the first 60 % of the track. Release ≥ 85 % → 120 ms to the end (RN default easing), then confirm. Release short → spring back (`slideSnapBack`); a cancelled gesture uses `defaultSpring` | `MicroMotion.slide*` |

### Reactions (product page)

Figma: Dev handoff - Final Events, Bid flow · 03 PDP → 05 Reactions → 06 Reaction · float. **Reference implementation:** `lib/vingo/bid/reactions.dart` on `main` (the Flutter app); exports and recordings are in `docs/motion/reactions/` there.

Revised to be clearly visible: each tap sends up a big, opaque emoji that shrinks as it rises, in a narrow column beside the button.

- **Tap the 🔥 button** (48 dp white circle on the photo's bottom-right edge) → the picker springs open beside it (🔥 😍 😮 👏 💸), its cells pop in one after another from the button outwards, and the button's 🔥 turns into ×. The picker stays open for rapid taps and closes after 4 s without a tap, on ×, or on a tap outside.
- **Tap an emoji** → one **46 dp** emoji rises **360 dp** from just above the button in **1.8 s**, in front of the picker's white wash. It pops in (0.6 → 1, 160 ms, ease-out-back), then shrinks steadily to half size, sways a little, drifts 8–26 dp left, and fades out over the last 40 %. Full opacity with a soft shadow (`#00000040`, blur 8, y 3). Fire a selection haptic on every tap.
- **Other people's reactions** use the same float at 24 dp and 70 % opacity, coming from your live feed.
- **At most 24 floats** are on screen at once; the oldest goes first.

| Piece | Behaviour | Dart (`reaction_float.dart`) |
|---|---|---|
| Float | Path, scale, opacity and tilt as above; random path per float | `ReactionLayer`, `ReactionLayerController.spawn(Reaction.fire)` |
| Someone else's reaction | Same float, 24 dp, 0.7 × opacity | `ReactionLayerController.spawnAmbient(r)` |
| Picker | Progress v: spring (stiffness 320, damping 24) 0 → 1; close 180 ms cubic(0.32, 0, 0.67, 0). Pill opacity v, scale 0.4 + 0.6v from its right edge. White wash 0.62 · v | `ReactionMotion.pickerOpenSpring`, `pickerOut`, `pickerOutCurve`, `pickerScaleFrom`, `washOpacity` |
| Picker cells | Each pops in 0.3 → 1 after 30·(4 − i) + 40 ms, spring (420, 16) | `ReactionMotion.cellInSpring` |
| Button press | Scale 0.9 (spring 900/60), release spring 420/18 | `ReactionMotion.pressScale`, `pressSpring`, `releaseSpring` |
| Emoji press in the picker | Scale 1.25, same springs | `ReactionMotion.cellPop` |

**Native layer (recommended).** One ticker drives every float. Put it in a `Stack` **above** the picker so floats sit in front of the wash; it ignores touches. The layer remounts when the picker is inserted below it, so only clear the controller in `dispose` if it still points at this layer (done in `reaction_float.dart`).

```dart
final reactions = ReactionLayerController();

Stack(children: [
  page,
  if (pickerOpen) picker,
  ReactionLayer(
    controller: reactions,
    origin: const Offset(362, 376),            // the reaction button's top-centre, in this Stack
    imageFor: (r) => AssetImage('assets/emoji/${r.file}.png'), // optional: same art on every phone
  ),
]);

// picker emoji tapped:
reactions.spawn(Reaction.heartEyes);
// a reaction arrived from the live feed:
reactions.spawnAmbient(Reaction.fire);
```

Without `imageFor`, the layer draws the system emoji font. The Noto images are in `tools/emoji/` (216 px).

**Lottie files.** `lottie/reactions/ff_reaction_<emoji>.json` is the float for that emoji: one file per emoji, played once per tap. Markers `a`, `b`, `c` are three fixed paths at 46 dp (1.8 s each; pick one at random per tap); `ambient_a`, `ambient_b`, `ambient_c` are the same paths at 24 dp / 70 % for other people's reactions. The canvas is 150 × 420 dp. Place it so canvas point **(76, 418)** sits on the reaction button's top-centre. Add one widget per tap; they overlap freely. The shadow is baked into the emoji art.

```dart
Positioned(
  left: buttonCentreX - 76, top: buttonTop - 418, width: 150, height: 420,
  child: ReactionLottieFloat(reaction: Reaction.clap, onDone: () => removeThisFloat()),
)
```

`lottie/reactions/ff_reaction_picker.json` is the picker, full screen (402 × 874): marker `open` (0–1 s) and `close` (180 ms), with the wash, pill, staggered cells and the 🔥 → × button.

Previews: `previews/reactions__app_demo.mp4` (recorded from the Flutter app on `main`: picker, a run of taps, other people's reactions) and `previews/reactions_contact_sheet.jpg` (all 30 Lottie paths: markers a/b/c and ambient_a/b/c for each emoji).

## Accuracy: what is exact, and what isn't

**Exact (≤ 1e-6 against the app's maths, checked by a Dart test):** every duration, delay, keyframe, curve and spring in `vingo_motion.dart` and `motion-spec.json`.

**Lottie files, rendered in Flutter and compared with the app frame by frame** (`previews/`, top row app, bottom row Flutter): mean pixel difference is 2–6 out of 255, which is mostly antialiasing and font hinting. Known, deliberate differences:

1. **Flips are flat in Lottie** (no perspective; see above). Use `cardTransform` for the real 3D.
2. **Blur is not in the Lottie** (pay scrim). Add a `BackdropFilter`, σ 6.
3. **Soft shadows are approximated** with stacked semi-transparent rounded rects (Lottie for Flutter has no blur effect). They match to within a few levels.
4. **Idle loop lengths are chosen so the loops line up.** The bagged-it idle is exact. In the two end-of-bid **screen** files, the glow breathe runs at 3205.5 ms instead of 3200 ms (0.17 % slower), so that the 26 s spin, 3.6 s float and breathe all line up in a single 234 s loop. The **halo element** files are exact (3200 ms).
5. **Keyframes are sampled.** Curves and springs are baked as linear keyframes at 60 fps, simplified to within 0.05 px / 0.1 % / 0.1 % opacity of the true curve.
6. **Native rendering is the reference.** Where React Native web and native differ (border widths, gradient angles), the files follow native.

## Not in the files

- **Spec-only items** from the Figma motion spec that the prototype doesn't build: live position rows (fade + slide 200 ms) and a light haptic on slide-to-bid confirm. They're listed under `spec_only` in `motion-spec.json`.
- **The older Events-tab prototype** (Figma 229:719: carousel, grid toggle, expand, price pop). It isn't part of the final flow, but its values are under `legacy_events_tab_prototype` in case you need them.
- **The 12 exploration directions** from the end-of-bid study. Only the final design is exported.

## Changing or rebuilding a file

The generators in `tools/` rebuild every file from the same numbers. Run them from `tools/`:

```bash
pip install fonttools uharfbuzz svgelements Pillow
```

```bash
python3 scene_pay.py ../lottie/screens/ff_pay_now_overlay.json
```

```bash
python3 scene_won.py ../lottie/screens/ff_bagged_it.json
```

```bash
python3 scene_eob.py line ../lottie/screens/ff_eob_next_in_line.json && python3 scene_eob.py lost ../lottie/screens/ff_eob_lost.json
```

```bash
python3 elements.py && python3 reactions.py && python3 spec.py
```

- `rn.py` holds React Native's easing and spring maths. `lottie.py` is the writer. `draw.py`, `icons.py` and `elements.py` hold the shapes.
- Text is set with Plus Jakarta Sans (the app font), shaped with HarfBuzz and stored as outlines. The font files are read from the app's `node_modules/@expo-google-fonts/plus-jakarta-sans`, so run `npm install` at the repo root first.
- The photos are the prototype's demo images (`tools/*.jpg`).

Element crop rects (x, y, w, h on the 402 × 874 frame) are listed in `tools/elements.py` and below:

| Element | Rect | Markers |
|---|---|---|
| `ff_pay_scrim` | full screen | enter · dismiss |
| `ff_pay_rings` | sheet-local, 1 px inside the sheet's border (376 × 338) | enter |
| `ff_bagged_wash` | full screen | flood (1030 → 1130) |
| `ff_bagged_rays` | (21, 173, 360, 360) | rays (380 → 1138) |
| `ff_bagged_rings` | (1, 57, 400, 496), includes the slide-up | ripple · slide_up |
| `ff_bagged_sparkles` | (0, 50, 402, 470), includes the slide-up | entrance · twinkle_loop |
| `ff_bagged_card_light` | card-local: the photo window, 3 px inside the card (189 × 269, r 23) | entrance · sheen_loop |
| `ff_bagged_paid_icon` | (63, 566, 80, 90), shield centre at (40, 50) in the element | jump (4500 → 5610) |
| `ff_eob_halo_*` | (−29, 32, 460, 460), centred on the card (201, 262) | entrance · idle |
| `ff_eob_card_sheen` | card-local: inside the rim (188 × 268, r 19) | sheen (1100 → 2000) |

Element files run on their screen's clock, except the card- and sheet-local ones, which share the clock but sit in the card's or sheet's own coordinates.

---

The Vingo name and wordmark belong to Vingo, and the Hot Wheels branding in the demo photos belongs to its owner. Check with the design team before reusing either outside this flow.

The reaction emoji images are from Noto Color Emoji by Google, licensed under Apache 2.0. Keep that notice if you ship them.

# Onboarding flow prototype

Motion prototype for the onboarding flow (Figma: Onboarding page → **Onboarding** section) and the Home tab-switch header (Home page → R4 · B1/B2).

**Flow:** Welcome (concave-cylinder carousel) → Log in → Pick interests (+ More, expands in place) → Welcome to Vingo splash (Lottie) → Home (header tint + pressed tile follow the selected tab).

- `video/vingo-onboarding-flow.mp4` — the full flow, screen only, 402×874 @2x, 60fps
- `splash/welcome-splash.json` — the splash Lottie (402×874, 60fps, 2.8s, transparent; logo and type are vector shapes). Plays over `splash/bg.jpg` (placeholder for the app video).
- `flow/index.html` — the runnable prototype

## Run

```bash
cd prototypes/onboarding
python3 -m http.server 8790
# open http://localhost:8790/flow/          (?screen=login|interests|splash|home to jump in)
```

## Re-record the MP4

Frame-perfect capture (the page runs on a manual clock, one 60fps frame per screenshot):

```bash
python3 -m http.server 8790 &
node scripts/record_flow.js /tmp/frames     # needs Playwright + Chromium
ffmpeg -framerate 60 -i /tmp/frames/f%05d.jpg -pix_fmt yuv420p -c:v libx264 -crf 18 video/vingo-onboarding-flow.mp4
```

## Rebuild the splash Lottie

```bash
npm i @fontsource/plus-jakarta-sans   # or set FONTS_DIR to a folder with the .woff files
pip install fonttools pillow
python3 scripts/build_splash_lottie.py
```

Notes: category photos (`carousel/photos/set`) are a consistent AI-generated set (one camera angle and grade) used as stand-ins until product photography exists; the splash background is a placeholder for the app video.

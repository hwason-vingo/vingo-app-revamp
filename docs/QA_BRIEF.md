# QA pass: make each screen match Figma exactly

Read docs/SCREEN_AGENT_BRIEF.md (tools, shell, rules) and docs/FIGMA_MAP.md (screen id → Figma node). YOU are the independent reviewer: assume mismatches exist and find them.

For EACH screen assigned to you:
1. `get_screenshot` the Figma frame (maxDimension 804 → 402×874@2x; for full-scroll frames also capture lower regions) into your scratchpad dir. Take the app screenshot: `node tool/shot.mjs <id> <out.png> [light|dark] [--scroll N]` (web build served on :8090: `flutter build web --no-web-resources-cdn && python3 -m http.server 8090 -d build/web &`).
2. Read BOTH images and compare region by region: text content/wrapping, font weight/size, colours, spacing, corner radii, shadows, icon shapes, image crops, badge/chip styles, pinned bars, state styling. Be strict: ≥2px or any colour/copy difference counts.
3. Fix each difference (screen file, or the shared component if the component is inaccurate — additive, keep API; run `flutter analyze`). Re-shoot and re-compare until none remain. Check dark mode renders sanely.
4. Don't edit lib/app/**, lib/main.dart, pubspec.yaml, docs. Don't commit/push unless asked.
Report: per screen → differences found/fixed, anything left (with reason). Be honest about anything you could not verify.

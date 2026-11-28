# QA pass: make each screen match Figma exactly

Read /home/user/vingo/docs/SCREEN_AGENT_BRIEF.md (tools, shell, rules) and docs/FIGMA_MAP.md (screen id → Figma node). Builders already did a first pass and some only checked a few frames. YOU are the independent reviewer: assume mismatches exist and find them.

For EACH screen assigned to you:
1. `get_screenshot` the Figma frame (maxDimension 804 → 402×874@2x; for full-scroll frames also capture lower regions via child frame ids or get_design_context) and `curl -sf -L -o` it into your scratchpad dir. Take the app screenshot: `node scripts/shot.mjs <id> <out.png> [light|dark] [--scroll N]` (dev server on :8081; start with `npx expo start --web --port 8081 &` if down).
2. Read BOTH images and compare region by region: text content/wrapping, font weight/size, colours, spacing, corner radii, shadows, icon shapes, image crops, badge/chip styles, pinned bars, state styling. Write a short list of every difference (be strict: ≥2px or any colour/copy difference counts).
3. Fix each difference in the code (screen file, or the shared component if the component is what's inaccurate — additive, keep API; run `npx tsc --noEmit`). Re-shoot and re-compare until none remain. Check dark mode renders sanely (no invisible text, hard-coded light colours) and fix token misuse.
4. Don't edit src/app/**, App.tsx, package.json, docs. Don't commit/push. Other reviewers work concurrently on other screens (shared components: make minimal changes; re-read a component file right before editing it).
Report: per screen → differences found/fixed, anything left (with reason). Be honest about anything you could not verify.

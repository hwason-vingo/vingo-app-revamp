// Regenerates docs/FIGMA_MAP.md from the screen registries (src/screens/*/index.ts).  node scripts/gen-figma-map.cjs
const ts = require('typescript'); const fs = require('fs'); const path = require('path');
const areas = ['onboarding', 'home', 'buy', 'bidding', 'sell', 'misc'];
const stub = new Proxy(function () {}, { get: (_, k) => (k === '__esModule' ? false : stub), apply: () => stub });
const rows = [];
for (const a of areas) {
  const src = fs.readFileSync(path.join('src/screens', a, 'index.ts'), 'utf8');
  const js = ts.transpileModule(src, { compilerOptions: { module: 'commonjs', target: 'es2020' } }).outputText;
  const mod = { exports: {} };
  new Function('require', 'module', 'exports', js)(() => new Proxy({}, { get: (_, k) => (k === '__esModule' ? true : { displayName: String(k), name: String(k) }) }), mod, mod.exports);
  for (const s of mod.exports.screens) rows.push({ ...s, area: a, comp: s.component?.name ?? '' });
}
const out = [
  '# Screen ↔ Figma map', '',
  'Figma file: `5O9okqX3nC2RU5GPTQ0YRO`. Open a node: `https://www.figma.com/design/5O9okqX3nC2RU5GPTQ0YRO/Vingo?node-id=<node id with - instead of :>`.',
  'Open any screen on web with `/?screen=<id>`; the in-app gallery lists the same table. Regenerate with `node scripts/gen-figma-map.cjs`.', '',
  '| Group | Screen id | Figma frame | Node | Kind | Code |', '|---|---|---|---|---|---|',
  ...rows.map((r) => `| ${r.group} | \`${r.id}\` | ${r.figmaFrame} | \`${r.figmaNodeId}\` | ${r.kind} | \`src/screens/${r.area}\` · ${r.comp} |`),
  '', '## Design-system sources', '| Figma page | Node | Code |', '|---|---|---|',
  '| Tokens | 2:3 | `src/theme/tokens.ts` |', '| Icons | 2:4 | `src/icons/Icon.tsx`, `assets/icons` |', '| Assets | 4:2 | `src/assets/images.ts`, `assets/images` |',
  '| Components | 2:6 | `src/components/*` (header comment holds the node id) |',
  '| Home page components | 43:3 | `CategoryIcons`, `SubcategoryItem`, `HomeTab`, `HomeSearch`, `HomeCategory` |',
  '| Product rules | 2:13 | behaviour: bidding, offers, mode switch, onboarding, categories |', '',
  '## Not built (intentionally)',
  '- Onboarding frames `41:176` (older C welcome) and `71:352`, `71:393`, `71:410` (older 393×852 set): superseded.',
  '- Watchlist / Messages / Listings tabs: no Figma frame (placeholders).',
  '- Illustration style page (60:4…60:13): reference only, not used by any frame yet.', '',
];
fs.writeFileSync('docs/FIGMA_MAP.md', out.join('\n'));
console.log(rows.length, 'screens');

#!/usr/bin/env node
/**
 * Screenshot any screen of the Flutter web build at exactly Figma size (402×874 @2x).
 *   flutter build web --no-web-resources-cdn && python3 -m http.server 8090 -d build/web   # in another terminal
 *   node tool/shot.mjs <screenId> out.png [light|dark] [--base http://localhost:8090] [--scroll 600]
 * (or `flutter run -d web-server --web-port 8090` for a dev build).
 * Needs Playwright with Chromium (`npm i -g playwright && npx playwright install chromium`).
 * Use it to diff against the Figma frame (docs/FIGMA_MAP.md lists node ids).
 */
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const args = process.argv.slice(2);
const flag = (n, d) => { const i = args.indexOf(n); if (i < 0) return d; const [, v] = args.splice(i, 2); return v ?? d; };
const base = flag('--base', 'http://localhost:8090');
const scroll = Number(flag('--scroll', '0'));
const [screen, out = `${screen}.png`, scheme = 'light'] = args;
if (!screen) { console.error('usage: shot.mjs <screenId> [out.png] [light|dark]'); process.exit(1); }

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 434, height: 906 }, deviceScaleFactor: 2 });
page.on('pageerror', (e) => console.error('pageerror:', e.message));
await page.goto(`${base}/?screen=${screen}&scheme=${scheme}&bare=1`, { waitUntil: 'networkidle', timeout: 120000 });
await page.waitForTimeout(2000); // Flutter engine boot + first frame
if (scroll) {
  // Flutter draws to a canvas: scroll with the mouse wheel over the phone.
  await page.mouse.move(217, 453);
  await page.mouse.wheel(0, scroll);
  await page.waitForTimeout(600);
}
await page.screenshot({ path: out, clip: { x: 16, y: 16, width: 402, height: 874 } });
await browser.close();
console.log('saved', out);

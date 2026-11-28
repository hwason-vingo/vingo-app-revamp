#!/usr/bin/env node
/**
 * Screenshot any screen of the running web preview at exactly Figma size (402×874 @2x).
 *   npx expo start --web --port 8081      # in another terminal
 *   node scripts/shot.mjs <screenId> out.png [light|dark] [--base http://localhost:8081] [--scroll 600]
 * Use it to diff against the Figma frame (docs/FIGMA_MAP.md lists node ids).
 */
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const args = process.argv.slice(2);
const flag = (n, d) => { const i = args.indexOf(n); if (i < 0) return d; const [, v] = args.splice(i, 2); return v ?? d; };
const base = flag('--base', 'http://localhost:8081');
const scroll = Number(flag('--scroll', '0'));
const [screen, out = `${screen}.png`, scheme = 'light'] = args;
if (!screen) { console.error('usage: shot.mjs <screenId> [out.png] [light|dark]'); process.exit(1); }

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 434, height: 906 }, deviceScaleFactor: 2 });
page.on('pageerror', (e) => console.error('pageerror:', e.message));
await page.goto(`${base}/?screen=${screen}&scheme=${scheme}&bare=1`, { waitUntil: 'networkidle', timeout: 120000 });
await page.evaluate(() => document.fonts.ready);
await page.waitForTimeout(800);
if (scroll) {
  await page.evaluate((y) => { for (const el of document.querySelectorAll('div')) { if (el.scrollHeight > el.clientHeight + 50 && getComputedStyle(el).overflowY !== 'visible') el.scrollTop = y; } }, scroll);
  await page.waitForTimeout(300);
}
await page.screenshot({ path: out, clip: { x: 16, y: 16, width: 402, height: 874 } });
await browser.close();
console.log('saved', out);

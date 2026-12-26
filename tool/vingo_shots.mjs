#!/usr/bin/env node
/**
 * Screenshot the final Home + Events build (lib/vingo) at iPhone 16 Pro size (402 × 874 @2x).
 *
 *   flutter build web --no-web-resources-cdn && python3 -m http.server 8090 -d build/web   # other terminal
 *   node tool/vingo_shots.mjs "<query>" out.png [--scroll 600] [--tap 200,220] [--wait 1500] [--base http://localhost:8090]
 *
 * <query> is the deep link without "?", e.g. "hub=events", "category=2", "page=pdp".
 * --type "text" types into the focused field; --key Enter presses a key.
 * --tap and --scroll may repeat and run in the order given (coordinates are in the 402 × 874 frame).
 * --frames N --every MS  also saves out-1.png … out-N.png to inspect an animation.
 */
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const argv = process.argv.slice(2);
const opts = { base: 'http://localhost:8090', wait: 1200, frames: 0, every: 80 };
const steps = [];
const pos = [];
for (let i = 0; i < argv.length; i++) {
  const a = argv[i];
  if (a === '--base') opts.base = argv[++i];
  else if (a === '--wait') opts.wait = Number(argv[++i]);
  else if (a === '--frames') opts.frames = Number(argv[++i]);
  else if (a === '--every') opts.every = Number(argv[++i]);
  else if (a === '--scroll') steps.push({ scroll: Number(argv[++i]) });
  else if (a === '--tap') steps.push({ tap: argv[++i].split(',').map(Number) });
  else if (a === '--drag') steps.push({ drag: argv[++i].split(',').map(Number) }); // x1,y1,x2,y2
  else if (a === '--pause') steps.push({ pause: Number(argv[++i]) });
  else if (a === '--type') steps.push({ type: argv[++i] });
  else if (a === '--key') steps.push({ key: argv[++i] });
  else if (a === '--shot') steps.push({ shot: argv[++i] }); // save an intermediate screenshot
  else pos.push(a);
}
const [query = '', out = 'shot.png'] = pos;

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 402, height: 874 }, deviceScaleFactor: 2 });
page.on('pageerror', (e) => console.error('pageerror:', e.message));
page.on('console', (m) => { if (m.type() === 'error') console.error('console:', m.text()); });
await page.goto(`${opts.base}/?${query}&bare=1`, { waitUntil: 'networkidle', timeout: 120000 });
await page.waitForTimeout(2500); // engine boot + first frame + images
for (const s of steps) {
  if (s.scroll) {
    await page.mouse.move(201, 500);
    await page.mouse.wheel(0, s.scroll);
    await page.waitForTimeout(700);
  } else if (s.tap) {
    await page.mouse.click(s.tap[0], s.tap[1]);
    await page.waitForTimeout(200);
  } else if (s.drag) {
    const [x1, y1, x2, y2] = s.drag;
    await page.mouse.move(x1, y1);
    await page.mouse.down();
    for (let k = 1; k <= 12; k++) await page.mouse.move(x1 + ((x2 - x1) * k) / 12, y1 + ((y2 - y1) * k) / 12);
    await page.mouse.up();
    await page.waitForTimeout(200);
  } else if (s.pause) {
    await page.waitForTimeout(s.pause);
  } else if (s.type !== undefined) {
    await page.keyboard.type(s.type, { delay: 40 });
    await page.waitForTimeout(200);
  } else if (s.key) {
    await page.keyboard.press(s.key);
    await page.waitForTimeout(200);
  } else if (s.shot) {
    await page.screenshot({ path: s.shot, clip: { x: 0, y: 0, width: 402, height: 874 } });
  }
}
if (opts.frames) {
  for (let k = 1; k <= opts.frames; k++) {
    await page.screenshot({ path: out.replace(/\.png$/, `-${k}.png`), clip: { x: 0, y: 0, width: 402, height: 874 } });
    await page.waitForTimeout(opts.every);
  }
}
await page.waitForTimeout(opts.wait);
await page.screenshot({ path: out, clip: { x: 0, y: 0, width: 402, height: 874 } });
await browser.close();
console.log('saved', out);

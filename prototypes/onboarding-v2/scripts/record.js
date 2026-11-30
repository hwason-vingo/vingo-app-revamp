// Records all five hero animations back to back: 393x852 @2x, 60fps, frame-exact.
// Each scene: 3s intro + 1.5s of its idle loop.
const { chromium } = require(process.env.PW || 'playwright'); const fs = require('fs');
const out = process.argv[2]; const FPS = 60, SECS = 4.5;
(async () => {
  const b = await chromium.launch(); const p = await (await b.newContext({ viewport: { width: 786, height: 1704 } })).newPage();
  let n = 0;
  for (let a = 1; a <= 5; a++) {
    await p.goto(`http://localhost:8801/anim/?anim=${a}&capture=1&scale=2`);
    for (let i = 0; i < 200 && !(await p.evaluate(() => window.__ready)); i++) await p.waitForTimeout(50);
    for (let f = 0; f < SECS * FPS; f++) {
      await p.evaluate(t => window.__render(t), f / FPS);
      await p.screenshot({ path: `${out}/f${String(n++).padStart(5, '0')}.jpg`, type: 'jpeg', quality: 92 });
    }
  }
  console.log('frames', n); await b.close();
})();

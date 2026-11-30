// Renders a few key frames of each scene for review.
const path = require('path');
const { chromium } = require(process.env.PW || 'playwright');
(async () => {
  const out = process.argv[2]; const times = [0.4, 0.9, 1.3, 1.8, 2.4, 3.0, 4.2];
  const b = await chromium.launch(); const p = await (await b.newContext({viewport:{width:393,height:852}})).newPage();
  const errs = []; p.on('pageerror', e => errs.push(e.message)); p.on('console', m => { if (m.type()==='error') errs.push(m.text()); });
  for (let a = 1; a <= 5; a++) {
    await p.goto(`http://localhost:8801/anim/?anim=${a}&capture=1`);
    for (let i = 0; i < 100 && !(await p.evaluate(() => window.__ready)); i++) await p.waitForTimeout(50);
    for (const t of times) { await p.evaluate(t => window.__render(t), t); await p.screenshot({ path: `${out}/a${a}_${t}.png`, clip:{x:0,y:0,width:393,height:470} }); }
  }
  console.log('errors', JSON.stringify(errs)); await b.close();
})();

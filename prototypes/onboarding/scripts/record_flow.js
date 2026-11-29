// Frame-perfect recording of the full onboarding flow (screen only, no device frame), 402x874 @2x, 60fps.
const { chromium } = require('playwright'); const fs = require('fs');
const outDir = process.argv[2]; const FPS = 60, DT = 1000 / FPS;
(async () => {
  const b = await chromium.launch();
  const p = await (await b.newContext({viewport:{width:804,height:1748}, deviceScaleFactor:1})).newPage();
  const errs=[]; p.on('pageerror', e=>errs.push(e.message));
  await p.goto('http://localhost:8790/flow/?capture=1&scale=2');
  for (let i = 0; i < 600 && !(await p.evaluate(() => window.__ready === true)); i++) await p.evaluate(() => window.__advance ? window.__advance(0) : 0);  // timers only tick when the clock advances  // every image, the splash photo and the Lottie decoded up front
  await p.waitForTimeout(1500);
  let n = 0;
  const frame = async () => { await p.evaluate(dt => window.__advance(dt), DT); await p.screenshot({path:`${outDir}/f${String(n++).padStart(5,'0')}.jpg`, type:'jpeg', quality:92}); };
  const hold = async s => { for (let i = 0; i < Math.round(s*FPS); i++) await frame(); };
  const tap = sel => p.evaluate(s => document.querySelector(s).click(), sel);
  await hold(5.2);                                             // Welcome: cylinder carousel turns
  await tap('[data-view=welcome] [data-go]');   await hold(2.2);  // → Log in (number types in)
  await tap('[data-view=login] [data-go]');     await hold(1.3);  // → Pick interests
  await tap('.tile[data-k=laptop]');            await hold(0.6);
  await tap('[data-more]');                     await hold(1.5);  // More expands in place + scrolls
  await tap('.tile[data-k=collectibles]');      await hold(0.5);
  await tap('.tile[data-k=pets]');              await hold(0.7);
  await tap('[data-view=interests] [data-go]'); await hold(3.3);  // → Welcome splash → Home
  await hold(1.4);                                             // Home settles in
  await tap('.htab[data-tab=watches]');         await hold(1.2);  // header tint + tile slide
  await tap('.htab[data-tab=gaming]');          await hold(1.1);
  await tap('.htab[data-tab=electronics]');     await hold(1.1);
  await tap('.htab[data-tab=foryou]');          await hold(1.4);
  console.log('frames', n, 'errors', JSON.stringify(errs)); await b.close();
})();

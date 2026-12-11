// Render the Three.js scene frame by frame: node render.mjs <outDir> [fps]
import { chromium } from 'playwright-core';
import { mkdirSync, writeFileSync } from 'node:fs';
const out = process.argv[2], fps = Number(process.argv[3] ?? 30), port = process.env.PORT ?? 8765;
mkdirSync(out, { recursive: true });
const browser = await chromium.launch({ executablePath: process.env.CHROME ?? '/opt/pw-browsers/chromium-1243/chrome-linux64/chrome', args: ['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'] })
  .catch(() => chromium.launch({ args: ['--use-angle=swiftshader','--enable-unsafe-swiftshader'] }));
const page = await browser.newPage({ viewport: { width: 1080, height: 1920 } });
page.on('console', m => console.log('page:', m.text())); page.on('pageerror', e => console.log('ERR', e.message));
await page.goto(`http://127.0.0.1:${port}/compositions/rooftop-chase-3d/index.html`);
await page.waitForFunction('window.ready === true', null, { timeout: 60000 });
const dur = await page.evaluate('window.DUR'), n = Math.round(dur * fps);
const only = process.env.ONLY ? process.env.ONLY.split(',').map(Number) : null;
for (let i = 0; i < n; i++) {
  if (only && !only.includes(i)) continue;
  const url = await page.evaluate(t => { window.seek(t); return document.querySelector('canvas').toDataURL('image/png'); }, i / fps);
  writeFileSync(`${out}/f${String(i).padStart(4,'0')}.png`, Buffer.from(url.split(',')[1], 'base64'));
  if (i % 30 === 0) console.log('frame', i, '/', n);
}
await browser.close();

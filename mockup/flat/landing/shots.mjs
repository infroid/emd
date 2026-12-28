// Takes the pictures of the app that the landing page shows, from the running flat look, light and dark, and prints
// where the finger taps on each, in percent, for the data-taps in index.html.
//   node landing/shots.mjs [--local <node_modules>]      needs Playwright and Python with Pillow
import fs from 'fs'; import path from 'path'; import { execFileSync } from 'child_process'; import { openApp } from '../serve.mjs';
const i = process.argv.indexOf('--local'), out = path.join(path.dirname(new URL(import.meta.url).pathname), 'assets/screens');
const { base, ctx, close } = await openApp({ local: i > 0 ? process.argv[i + 1] : '', width: 900, height: 884, dpr: 1.5 });
const L = (p, s) => p.locator('.screen.live ' + s);
const hold = async (p) => { const d = await L(p, '.dome').boundingBox(); await p.mouse.move(d.x + d.width / 2, d.y + d.height / 2); await p.mouse.down(); await p.waitForTimeout(1900); };
const SHOTS = [   // name, screen, what to do first, what the finger taps next
  ['home', 'home'], ['sos', 'sos', null, '.dome'], ['soshold', 'sos', hold], ['sospending', 'sosPending'],
  ['body', 'anatomy', null, 'svg [aria-label*="Heart"], .body-heart'], ['heart', 'organ'],
  ['vault', 'ehr', null, '.big-head .key'], ['review', 'upload', async (p) => { await L(p, '.keys button').first().click(); await L(p, '.kv, .row .v').first().waitFor(); await p.waitForTimeout(400); }, '.foot .btn'], ['lab', 'labDetail'],
  ['doctors', 'doctors', null, '.slab .row'], ['booking', 'booking', null, '.foot .btn'], ['booked', 'bookingDone'],
  ['meds', 'rx', null, '.slab .btn'], ['refill', 'refillCart', null, '.foot .btn'], ['order', 'orderTrack'],
  ['share', 'share', null, '.foot .btn'], ['log', 'accessLog'], ['medical', 'medical'],
];
await Promise.all(['light', 'dark'].map(async (theme) => {
  const p = await ctx.newPage();
  for (const [name, key, first, tap] of SHOTS) {
    await p.goto(`${base}?s=${key}&t=${theme}${name === 'soshold' || name === 'review' ? '' : '&still'}`); await p.waitForSelector('.screen.live'); await p.evaluate(() => document.fonts.ready); await p.waitForTimeout(450);
    if (first) await first(p);
    const phone = p.locator('.phone-screen'), b = await phone.boundingBox(), file = path.join(out, `${name}-${theme}`);
    await p.addStyleTag({ content: '.phone-screen{border-radius:0!important}' }); await phone.screenshot({ path: file + '.png' }); if (name === 'soshold') await p.mouse.up();
    execFileSync('python3', ['-c', 'import sys;from PIL import Image;Image.open(sys.argv[1]).convert("RGB").save(sys.argv[2],quality=82,method=6)', file + '.png', file + '.webp']); fs.unlinkSync(file + '.png');
    if (tap && theme === 'light') { const t = await L(p, tap).first().boundingBox().catch(() => null); console.log(name.padEnd(8), t ? `${Math.round((t.x + t.width / 2 - b.x) / b.width * 100)},${Math.round((t.y + t.height / 2 - b.y) / b.height * 100)}` : 'nothing to tap'); }
  }
}));
await close();

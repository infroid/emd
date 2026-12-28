// Takes the pictures of the app that the landing page shows, from the running app, light and dark, and prints where the
// finger taps on each, in percent, for the data-taps in the page's index.html.
//   node mockup/shots.mjs            the soft look, into site/assets/screens
//   node mockup/shots.mjs --flat     the flat look, into mockup/flat/landing/assets/screens
//   --local <node_modules>  no internet, see checks.mjs      --only sos,meds  just these
// Needs Playwright and Python with Pillow.
import fs from 'fs'; import path from 'path'; import { execFileSync } from 'child_process'; import { openApp } from './checks.mjs';
const arg = (n) => { const i = process.argv.indexOf('--' + n); return i > 0 ? process.argv[i + 1] : ''; }, flat = process.argv.includes('--flat'), only = arg('only').split(',').filter(Boolean);
const out = path.resolve(path.dirname(new URL(import.meta.url).pathname), flat ? 'flat/landing/assets/screens' : '../site/assets/screens');
const { base, ctx, close } = await openApp({ page: flat ? '/flat/' : '/neu/', local: arg('local'), width: 900, height: flat ? 884 : 900, dpr: 1.5 });
await ctx.grantPermissions(['geolocation']); await ctx.setGeolocation({ latitude: 12.97, longitude: 77.59 });   // the page tells about an SOS that says where you are
const L = (p, s) => p.locator('.screen.live ' + s);
const hold = async (p) => { const d = await L(p, '.dome').boundingBox(); await p.mouse.move(d.x + d.width / 2, d.y + d.height / 2); await p.mouse.down(); await p.waitForTimeout(1900); if (!flat) await p.addStyleTag({ content: '.dome-dish path{opacity:0!important}' }); };   // the page draws the ring itself, so that it fills
// Book the doctor the finger tapped, so the three pictures tell one story
const tapOn = async (p, s, then) => { await L(p, s).first().click(); await L(p, then).first().waitFor(); await p.waitForTimeout(450); };
const book = async (p) => { await tapOn(p, '.rings button', '.keys button:has-text("Video")'); await tapOn(p, '.keys button:has-text("Video")', '.times'); };
const pay = async (p) => { await book(p); await tapOn(p, '.foot .btn', '.btn:has-text("Pay")'); };
const paid = async (p) => { await pay(p); await tapOn(p, '.foot .btn', 'h2:has-text("You are booked")'); };
// Photograph a report and confirm what the app was not sure about
const read = async (p) => { await tapOn(p, '.keys button', '[aria-label*="Please check"]'); while (!flat && await L(p, '[aria-label*="Please check"]').count()) { await tapOn(p, '[aria-label*="Please check"]', '.sheet .foot .btn, .sheet .btn'); await L(p, '.sheet .btn').first().click(); await p.waitForTimeout(700); } await p.waitForTimeout(4000); };
const HEART = 'svg [aria-label*="Heart"], .body-heart', list = (yes, ...shots) => (yes ? shots : []);   // the page in site/ shows a few steps more than the parked flat one
const SHOTS = [   // name, screen, what to do first, what the finger taps next
  ['home', 'home'], ['sos', 'sos', null, '.dome'], ['soshold', 'sos', hold], ['sospending', 'sosPending', null, '.foot .btn'],
  ['body', 'anatomy', null, HEART], ...list(!flat, ['bodyheart', 'anatomy', (p) => tapOn(p, HEART, '.slab .row:has-text("Heart")'), '.slab .row']), ['heart', 'organ'],
  ['vault', 'ehr', null, '.big-head .key'], ['review', 'upload', read, '.foot .btn'], ['lab', 'labDetail'],
  ['doctors', 'doctors', null, '.rings button'], ['booking', 'doctors', book, '.foot .btn'], ...list(!flat, ['payment', 'doctors', pay, '.foot .btn']), ['booked', 'doctors', paid],
  ['meds', 'rx', null, '.foot .btn'], ['refill', 'refillCart', null, '.foot .btn'], ...list(!flat, ['shops', 'refillCart', (p) => tapOn(p, '.foot .btn', '.head:has-text("Which pharmacy")')]),
  ['share', 'share', null, '.foot .btn'], ['log', 'accessLog'], ...list(flat, ['order', 'orderTrack'], ['medical', 'medical']),
];
await Promise.all(['light', 'dark'].map(async (theme) => {
  const p = await ctx.newPage();
  for (const [name, key, first, tap] of SHOTS.filter(x => !only.length || only.includes(x[0]))) {
    await p.goto(`${base}?s=${key}&t=${theme}${name === 'soshold' || name === 'review' ? '' : '&still'}`); await p.waitForSelector('.screen.live'); await p.evaluate(() => document.fonts.ready); await p.waitForFunction(() => !document.querySelector('.screen.live [aria-busy=true]')); await p.waitForTimeout(450);
    if (first) await first(p);
    const phone = p.locator('.phone-screen'), b = await phone.boundingBox(), file = path.join(out, `${name}-${theme}`);
    await p.addStyleTag({ content: '.phone-screen{border-radius:0!important} .home-indicator{display:none}' }); await phone.screenshot({ path: file + '.png' }); if (name === 'soshold') await p.mouse.up();
    execFileSync('python3', ['-c', 'import sys;from PIL import Image;Image.open(sys.argv[1]).convert("RGB").save(sys.argv[2],quality=82,method=6)', file + '.png', file + '.webp']); fs.unlinkSync(file + '.png');
    if (tap && theme === 'light') { const t = await L(p, tap).first().boundingBox().catch(() => null); console.log(name.padEnd(8), t ? `${Math.round((t.x + t.width / 2 - b.x) / b.width * 100)},${Math.round((t.y + t.height / 2 - b.y) / b.height * 100)}` : 'nothing to tap'); }
  }
}));
await close();

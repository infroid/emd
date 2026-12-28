// Takes the app pictures in app/ from the prototype in mockup/neu. Light theme, sample data only.
//   node docs/plan/img/app-shots.mjs <node_modules> [names]
// The prototype and mockup/checks.mjs come with PR 10 (branch claude/project-thread-215x0b). Until it is merged, check that
// branch out in another folder and point MOCKUP at its mockup folder.
// <node_modules> needs react, react-dom, @babel/standalone, bootstrap-icons, @fontsource-variable/plus-jakarta-sans and sharp.
// Playwright is not read from there: checks.mjs loads it from its own checkout, so in that folder (or one above it) run
// `npm install --no-save playwright && npx playwright install chromium` first. Run this script from the repo root after a design change,
// then read the captions again: a changed screen can make a caption untrue.
import fs from 'fs'; import path from 'path'; import { createRequire } from 'module'; import { fileURLToPath } from 'url';
const here = path.dirname(fileURLToPath(import.meta.url)), [nm, only] = process.argv.slice(2);
const root = path.resolve(process.env.MOCKUP || path.join(here, '../../../mockup')), out = path.resolve(process.env.OUT || path.join(here, 'app'));
if (!nm) { console.error('Give the node_modules folder'); process.exit(1); }
for (const need of ['checks.mjs', 'neu']) if (!fs.existsSync(path.join(root, need))) { console.error(`${path.join(root, need)} is missing. It comes with PR 10: set MOCKUP to the mockup folder of that branch`); process.exit(1); }
const { openApp } = await import(path.join(root, 'checks.mjs')), sharp = createRequire(import.meta.url)(path.resolve(nm, 'sharp'));
const { base, ctx, close } = await openApp({ page: '/neu/', local: nm, width: 390, height: 844, dpr: 2 });
await ctx.grantPermissions(['geolocation']); await ctx.setGeolocation({ latitude: 12.97, longitude: 77.59 });
await ctx.addInitScript(() => { Math.random = () => .42; });   // same order numbers each time, so only real changes show
const b = (p, name) => p.locator('.phone-screen').getByRole('button', { name }).last().click();
// Screens after a tap: file name, screen, what to press
const TAPPED = {
  sosActive: ['sosActive', async p => { const s = p.locator('.phone-screen'); const d = s.getByText('Details', { exact: true }).last(); await d.click(); const g = s.getByRole('radiogroup', { name: /simulated answer/ }); if (!(await g.count())) await s.getByText(/Prototype controls/).last().click(); await g.getByText(/answers|answered/i).first().click(); await p.waitForTimeout(4000); await d.click(); await p.evaluate(() => document.querySelectorAll('.screen.live .scroll').forEach(x => x.scrollTo(0, 0))); }],
  'booking-clash': ['booking', async p => { await b(p, /Tue.*16/); await b(p, /^3:00 PM/); }],
  'dxToday-patient': ['dxToday', async p => p.locator(".phone-screen").getByRole("button",{name:/^Walk-in/}).click()],
  'dxConsult-notes': ['dxConsult', async p => b(p, /^Notes/)],
  'dxRx-check': ['dxRx', async p => b(p, /^Check Metformin/)],
  'payment-fees': ['payment', async p => b(p, /Fees and refunds/)],
  'privacyNotice-items': ['privacyNotice', async p => b(p, /What we collect/)],
  'confirm-collect': ['confirm', async p => { await p.locator('.phone-screen input[type=tel], .phone-screen input[inputmode]').first().fill('98765 43210'); await b(p, /Use this number/); }],
  'accessLog-one': ['accessLog', async p => b(p, /Rina Desai/)],
  'pxConsent-one': ['pxConsent', async p => b(p, /Nair Family Clinic/)],
};
const p0 = await ctx.newPage(); await p0.goto(base + '?still'); await p0.waitForSelector('.screen.live');
const all = [...new Set([...await p0.evaluate(() => Object.keys(window.SCREENS)), ...Object.keys(TAPPED)])].filter(n => n !== 'confirm'); await p0.close();   // confirm is shown after a tap only
const queue = only ? only.split(',') : all, bad = [];
fs.mkdirSync(out, { recursive: true });
await Promise.all(Array.from({ length: 5 }, async () => {
  const p = await ctx.newPage(); p.setDefaultTimeout(9000); p.on('pageerror', e => bad.push(e.message));
  for (let n; (n = queue.shift());) {
    const [screen, press] = TAPPED[n] || [n];
    try {
      await p.goto(`${base}?s=${screen}&t=light&still`); await p.waitForSelector('.screen.live'); await p.evaluate(() => document.fonts.ready);
      await p.waitForFunction(() => !document.querySelector('.screen.live [aria-busy=true]')); await p.waitForTimeout(700);
      if (press) { await press(p); await p.mouse.move(0, 0); await p.waitForTimeout(900); }
      await sharp(await p.locator('.phone-screen').screenshot()).resize({ width: 520 }).webp({ quality: 80 }).toFile(`${out}/${n}.webp`);
    } catch (e) { bad.push(`${n}: ${e.message.split('\n')[0]}`); }
  }
}));
await close();
console.log(bad.length ? `Not good:\n${bad.join('\n')}` : 'All pictures taken'); process.exit(bad.length ? 1 : 0);

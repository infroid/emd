// The check of the soft look. Every screen has a small budget (see DESIGN.md); this opens each one on a phone-sized page,
// counts what a person would see before scrolling, and names whatever goes over. Then it measures what everyone needs to
// read and press it: contrast against the real pixels, target size, spoken names, words cut off or running into each other.
//   node check.mjs [--dark] [--size 320x640] [--focus] [--wait 2000] [--click 'selector||selector'] [--all] [screen ...]
// --focus also walks every screen with the Tab key. --click opens a sheet or a step first and checks that.
// --wait looks again later, for screens that change by themselves. --all prints every screen. --dir checks a built folder.
// --local <node_modules> works without the internet, see ../checks.mjs. Needs Playwright.
import fs from 'fs'; import path from 'path'; import { openApp, access, tabWalk, contrast } from '../checks.mjs';

const MAX = { raised: 6, pressed: 6, filled: 1, words: 45, coloured: 4 }, SENTENCE = 14;
// where someone gives consent, reads the law or signs, a few more words are part of the job. So they are in a sheet
const MORE = { words: 60, on: 'abhaConsentReq abhaConsentDetail consentArtefact abhaEmergency emergencyAuth pxConsent pxVisit dxRx dxPatientTrack dxInbox privacyNotice dataRights grievance confirm dietSheet'.split(' ') };
const SIZES = [48, 28, 20, 17, 16, 14, 11.5];

const args = process.argv.slice(2);
const flag = (k) => { const i = args.indexOf(k); if (i < 0) return false; args.splice(i, 1); return true; };
const opt = (k, d) => { const i = args.indexOf(k); return i < 0 ? d : args.splice(i, 2)[1]; };
const dir = opt('--dir', ''), click = opt('--click', ''), json = opt('--json', ''), wait = +opt('--wait', 0), local = opt('--local', ''), [W, H] = opt('--size', '390x844').split('x').map(Number);
const all = flag('--all'), dark = flag('--dark'), focus = flag('--focus');

/* runs in the page */
function measure({ SIZES, SENTENCE }) {
  const live = document.querySelector('.screen.live'), root = [...live.querySelectorAll('.sheet, .m-menu, .m-dialog')].pop() || live, P = live.getBoundingClientRect();
  const shut = (e) => { const d = e.closest('details:not([open])'); return !!d && !e.closest('summary'); };   // folded away, nobody sees it
  const own = (e, k) => parseFloat(getComputedStyle(e).getPropertyValue(k)) || 0;
  const seen = (e) => { const r = e.getBoundingClientRect(), s = getComputedStyle(e); return r.width > 1 && r.height > 1 && r.top < P.bottom - 12 && r.bottom > P.top && s.visibility !== 'hidden' && s.opacity !== '0' && !e.closest('.sr, [hidden]') && !shut(e); };
  const raised = new Set(), pressed = new Set(), notes = new Set(), sizes = {}, coloured = new Set();
  const known = new Set(); for (const sheet of document.styleSheets) { try { for (const m of [...sheet.cssRules].map(r => r.cssText).join(' ').matchAll(/\.([a-zA-Z][\w-]*)/g)) known.add(m[1]); } catch (e) { /* a font sheet from elsewhere */ } }
  for (const e of root.querySelectorAll('*')) {
    if (!seen(e)) continue;
    // a cluster counts once; the moving piece of a groove belongs to its groove; the two header keys are free
    const part = e.closest('.keys, .rings, .signs, .path, .day4, .way, .pills, .week, .talk, .otp, .beads') || e;
    if (!e.closest('.head, .big-head')) {
      if (own(e, '--up') > .5 && !e.closest('.seg, .range, .switch, .stepper, .days, .track, .slider')) raised.add(part);
      if (own(e, '--dent') > .5 && !e.closest('.av, .leaf, .tick, .skel') && !e.parentElement.closest('.seg, .switch, .stepper, .days, .dial')) pressed.add(e.closest('.fields, .two') || part);
    }
    if (e.matches('.slab') && e.parentElement.closest('.slab')) notes.add('a slab inside a slab');
    for (const c of e.classList) if (!known.has(c) && !/^(bi|bi-.*|screen|live|on|active)$/.test(c)) notes.add(`unknown class .${c}`);
    const css = (e.getAttribute('style') || '').split(';').map(x => x.split(':')[0].trim()).filter(k => k && !/^(--.*|width|height|left|right|top|animation.*|transform.*|stroke.*)$/.test(k));
    if (css.length && !(e.matches('.ic') && css.every(k => /^(font-size|color)$/.test(k)))) notes.add(`own style on .${e.className || e.tagName}: ${css.join(' ')}`);
  }
  let words = 0;
  const walk = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  for (let n; (n = walk.nextNode());) {
    const t = n.data.trim(), e = n.parentElement; if (!t || !seen(e) || e.closest('option, script, style, .proto, .bubble')) continue;
    const r = document.createRange(); r.selectNodeContents(n); const b = r.getBoundingClientRect(); if (b.top > P.bottom - 12 || b.bottom < P.top) continue;
    if (!e.closest('.beads')) words += t.split(/\s+/).length;   // the letters of the week are not words
    const s = getComputedStyle(e), px = parseFloat(s.fontSize); sizes[px] = (sizes[px] || t.slice(0, 24));
    if (s.textTransform === 'uppercase') notes.add(`capitals: ${t.slice(0, 24)}`);
    const [R, G, B] = (s.color.match(/[\d.]+/g) || []).map(Number); if (Math.max(R, G, B) - Math.min(R, G, B) > 70 && !(B > R)) coloured.add(e);   // amber or red words
  }
  for (const e of root.querySelectorAll('p, h1, h2, h3, li, small, button, .s, .t, .note > div')) {
    if (!seen(e) || e.closest('.proto, .bubble, .more > div') || [...e.children].some(c => !/^(inline|none)/.test(getComputedStyle(c).display))) continue;
    for (const line of e.innerText.split(/[.?!।]\s|\n/)) { const n = line.trim().split(/\s+/).length; if (n > SENTENCE) notes.add(`${n} words in one sentence: ${line.slice(0, 40)}`); }
  }
  if (![...root.querySelectorAll('.obj, .dial, .dish, .leaf, .trend, .bars, .range, .track, .beads, .plate, .finder, .talk, .steps')].some(seen) && root === live) notes.add('nothing to look at');
  for (const [px, t] of Object.entries(sizes)) if (!SIZES.includes(+px)) notes.add(`text size ${px}px: ${t}`);
  const filled = [...root.querySelectorAll('.btn.primary, .btn.danger, .key.solid')].filter(e => seen(e) && !e.closest('.head')).length;
  const names = (set) => [...set].map(e => e.className.toString().split(' ').slice(0, 2).join('.')).join(' ');
  return { raised: raised.size, pressed: pressed.size, filled, words, coloured: coloured.size, sizes: Object.keys(sizes).length, notes: [...notes], raisedNames: names(raised), pressedNames: names(pressed) };
}

const { base, ctx, close } = await openApp({ ...(dir ? { root: path.resolve(dir), page: '/' } : {}), local, width: W, height: H });
const first = await ctx.newPage(); await first.goto(base + '?still'); await first.waitForSelector('.screen.live');
const screens = await first.evaluate(() => Object.keys(window.SCREENS)), names = args.length ? args : screens; await first.close();
const unknown = names.filter(n => !screens.includes(n.split('?p=')[0])); if (unknown.length) { console.error(`No such screen: ${unknown.join(', ')}`); await close(); process.exit(1); }   // the app would open its first page instead
const queue = [...names], out = {};
await Promise.all(Array.from({ length: 4 }, async () => {
  const p = await ctx.newPage(); let cur; const note = (t) => (out[cur] ||= { notes: [] }).notes.push(t); p.on('pageerror', e => cur && note('script error: ' + e.message.slice(0, 140)));
  for (; (cur = queue.shift());) {
    const [key, params] = cur.split('?p=');
    await p.setViewportSize({ width: W, height: H }); await p.goto(`${base}?still&s=${key}&t=${dark ? 'dark' : 'light'}${params ? '&p=' + encodeURIComponent(params) : ''}`); await p.waitForSelector('.screen.live', { timeout: 6000 }).catch(() => {});
    await p.waitForFunction(() => !document.querySelector('.screen.live [aria-busy=true]'), null, { timeout: 4000 }).catch(() => note('still loading after 4 seconds')); await p.waitForTimeout(150);
    for (const c of click ? click.split('||') : []) { await p.locator('.screen.live >> ' + c).first().click({ timeout: 2500 }).catch(() => note(`nothing to click at ${c}`)); await p.waitForTimeout(400); }
    if (wait) await p.waitForTimeout(wait);
    const r = await p.evaluate(measure, { SIZES, SENTENCE }).catch(e => ({ notes: ['did not open: ' + e.message.slice(0, 120)] }));
    if (!r.notes[0]?.startsWith('did not open')) {
      r.notes.push(...await p.evaluate(access, 44), ...(focus ? await tabWalk(p) : []));
      const tall = await p.evaluate(() => { const e = document.querySelector('.screen.live .scroll'); return e ? e.scrollHeight + innerHeight - e.clientHeight : 0; });
      await p.setViewportSize({ width: W, height: Math.max(2400, tall + 80) }); await p.waitForTimeout(120); r.notes.push(...await contrast(p));   // tall, so the whole page is in the picture
    }
    r.notes = [...((out[cur] || {}).notes || []), ...r.notes]; out[cur] = r;
  }
}));
await close();

let failed = 0;
for (const n of names) {
  const r = out[n], cap = click || MORE.on.includes(n.split('?p=')[0]) ? { ...MAX, words: MORE.words } : MAX, over = Object.keys(cap).filter(k => r[k] > cap[k]).map(k => `${k} ${r[k]}, at most ${cap[k]}${r[k + 'Names'] ? ` (${r[k + 'Names']})` : ''}`), bad = [...over, ...r.notes];
  if (bad.length) failed++;
  if (bad.length || all) console.log(`${bad.length ? '✗' : '✓'} ${n.padEnd(18)} raised ${r.raised}  pressed ${r.pressed}  words ${r.words}  sizes ${r.sizes}${bad.map(b => '\n    ' + b).join('')}`);
}
console.log(`${names.length - failed} of ${names.length} screens pass, ${dark ? 'dark' : 'light'}, ${W} x ${H}`);
if (json) fs.writeFileSync(json, JSON.stringify(out));
process.exitCode = failed ? 1 : 0;

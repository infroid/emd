// The check of the flat look. Opens every screen on a phone-sized page and fails what breaks the countable rules in
// DESIGN.md: how much is on it, sizes, contrast, targets, names, glass, focus, overflow, raw colours in the files.
//   node check.mjs [--dark] [--size 320x640] [--focus] [--click 'selector||selector'] [--all] [screen ...]
// --focus also walks every screen with the Tab key. --click opens a sheet or a step first and checks that.
// --local <node_modules> answers the CDN addresses from npm packages on this computer, for work without the internet.
// Needs Playwright.
import http from 'http'; import fs from 'fs'; import path from 'path'; import { createRequire } from 'module';
const need = createRequire(import.meta.url), { chromium } = need('playwright');

const MAX = { cards: 6, filled: 1, words: 115, coloured: 4 };
const RULES = { SIZES: [52, 28, 20, 17, 16, 14, 12], GLASS: '.head, .big-head, .tabbar, .foot, .talk-bar, .sheet, .m-menu, .m-dialog, .m-toast', SOLID: .85, TARGET: 44, TEXT: 4.5, LARGE: 3 };

const args = process.argv.slice(2);
const flag = (k) => { const i = args.indexOf(k); if (i < 0) return false; args.splice(i, 1); return true; };
const opt = (k, d) => { const i = args.indexOf(k); return i < 0 ? d : args.splice(i, 2)[1]; };
const dark = flag('--dark'), focus = flag('--focus'), all = flag('--all'), click = opt('--click', ''), local = opt('--local', ''), [W, H] = opt('--size', '390x844').split('x').map(Number);
const here = path.dirname(new URL(import.meta.url).pathname), root = path.dirname(here);   // the screens are in ../neu

/* the files: every colour is a token */
const raw = [];
for (const f of fs.readdirSync(path.join(here, 'app')).filter(f => f !== 'tokens.css')) {
  fs.readFileSync(path.join(here, 'app', f), 'utf8').split('\n').forEach((l, i) => {
    const m = l.replace(/url\("data:[^"]*"\)/g, '').match(/#[0-9a-f]{3,8}\b(?![-\w])|\b(?:rgb|hsl)a?\((?!var\()[^)]*\)/gi); if (m) raw.push(`app/${f}:${i + 1} ${m.join(' ')}`);
  });
}

const TYPES = { html: 'text/html', js: 'text/javascript', jsx: 'text/javascript', css: 'text/css', webp: 'image/webp', png: 'image/png', woff2: 'font/woff2' };
const Babel = local && need(path.resolve(local, '@babel/standalone/babel.min.js')), made = new Map();
const compile = (f, b) => made.get(f) || made.set(f, Babel.transform(b.toString(), { presets: ['react', ['env', { modules: false }]], sourceType: 'script' }).code).get(f);
const server = http.createServer((q, r) => {
  let f = '';
  try { f = path.resolve(root, '.' + decodeURIComponent(q.url.split('?')[0]).replace(/\/$/, '/index.html')); } catch (e) { /* not a readable address */ }
  if (!f.startsWith(root + path.sep)) { r.writeHead(403); r.end(); return; }   // nothing outside the folder
  fs.readFile(f, (e, b) => {
    if (!e && local && f.endsWith('.jsx')) b = compile(f, b);
    if (!e && local && f.endsWith('.html')) b = b.toString().replace(/<script[^>]*babel\.min\.js[^>]*><\/script>/, '').replace(/type="text\/babel" /g, '');
    r.writeHead(e ? 404 : 200, { 'content-type': TYPES[f.split('.').pop()] || 'application/octet-stream' }); r.end(e ? '' : b);
  });
});

/* runs in the page */
function measure({ SIZES, GLASS, SOLID, TARGET, TEXT, LARGE }) {
  const live = document.querySelector('.screen.live'), layer = [...live.querySelectorAll('.sheet, .m-menu, .m-dialog')].pop(), root = layer || live, P = live.getBoundingClientRect();
  const roots = layer ? [layer] : [live, ...(live.classList.contains('has-tabs') ? [document.querySelector('.tabbar')] : [])];
  const each = (sel) => roots.flatMap(r => [...r.querySelectorAll(sel)]);
  const shut = (e) => { const d = e.closest('details:not([open])'); return !!d && !e.closest('summary'); };   // folded away, nobody sees it
  const there = (e) => { const r = e.getBoundingClientRect(), s = getComputedStyle(e); return r.width > 1 && r.height > 1 && s.visibility !== 'hidden' && s.opacity !== '0' && !e.closest('.sr, [hidden], [inert]') && !shut(e); };
  const first = (e) => { const r = e.getBoundingClientRect(); return r.top < P.bottom - 12 && r.bottom > P.top; };   // before scrolling
  const say = (e) => `${e.className.toString().split(' ').slice(0, 2).join('.') || e.tagName.toLowerCase()} "${(e.getAttribute('aria-label') || e.textContent || '').trim().slice(0, 24)}"`;
  const notes = new Set(), sizes = {}, coloured = new Set(), cards = new Set();
  const known = new Set(); for (const sheet of document.styleSheets) { try { for (const m of [...sheet.cssRules].map(r => r.cssText).join(' ').matchAll(/\.([a-zA-Z][\w-]*)/g)) known.add(m[1]); } catch (e) { /* a font sheet from elsewhere */ } }

  /* colour as the eye gets it: paint the layers from the back, with the darkest and the lightest thing possible behind glass */
  const px = document.createElement('canvas').getContext('2d', { willReadFrequently: true }); px.canvas.width = px.canvas.height = 1;
  const rgba = (c) => { const m = c.match(/^rgba?\(([^)]+)\)$/); if (m) { const v = m[1].split(/[\s,/]+/).filter(Boolean).map(Number); return [v[0], v[1], v[2], v[3] ?? 1]; } px.clearRect(0, 0, 1, 1); px.fillStyle = c; px.fillRect(0, 0, 1, 1); const d = px.getImageData(0, 0, 1, 1).data; return [d[0], d[1], d[2], d[3] / 255]; };
  const over = (t, u) => [0, 1, 2].map(i => t[i] * t[3] + u[i] * (1 - t[3]));
  const lum = (c) => { const f = c.map(v => { v /= 255; return v <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4; }); return .2126 * f[0] + .7152 * f[1] + .0722 * f[2]; };
  const ratio = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((m, n) => n - m); return (x + .05) / (y + .05); };
  const page = rgba(getComputedStyle(live).backgroundColor), ink = rgba(getComputedStyle(live).color);
  const behind = (e) => {   // every colour the background of e can have
    const stack = []; let glass = false;
    for (let n = e; n && n !== live.parentElement; n = n.parentElement) { const s = getComputedStyle(n), c = rgba(s.backgroundColor); if (c[3] > 0) stack.push(c); if (n.matches(GLASS)) { glass = true; if (c[3] < 1) break; } if (c[3] === 1) break; if (n.matches('.dome-dish, .disc') && c[3] > 0) break; }
    return (glass ? [page, ink] : [page]).map(b => stack.reduceRight((u, t) => over(t, u), b.slice(0, 3)));
  };

  for (const e of each('*')) {
    if (!there(e)) continue;
    const s = getComputedStyle(e);
    if (first(e) && s.boxShadow !== 'none' && !e.closest('.head, .big-head, .tabbar, .foot, .talk-bar, .seg, .range, .switch, .track, .slider') && !e.matches(GLASS) && !/^inset/.test(s.boxShadow.replace(/^rgba?\([^)]*\)\s*/, '')) && !/ inset/.test(s.boxShadow)) cards.add(e.closest('.keys, .pills, .week, .talk, .otp, .beads') || e);
    if (e.matches('.slab') && e.parentElement.closest('.slab')) notes.add('a card inside a card');
    if (s.backdropFilter && s.backdropFilter !== 'none' && !e.matches(GLASS)) notes.add(`glass on ${say(e)}: only what floats may have it`);
    for (const c of e.classList) if (!known.has(c) && !/^(bi|bi-.*|screen|live|on|active)$/.test(c)) notes.add(`unknown class .${c}`);
    const css = (e.getAttribute('style') || '').split(';').map(x => x.split(':')[0].trim()).filter(k => k && !/^(--.*|width|height|left|right|top|animation.*|transform.*|translate|stroke.*)$/.test(k));
    if (css.length && !(e.matches('.ic') && css.every(k => /^(font-size|color)$/.test(k)))) notes.add(`own style on ${say(e)}: ${css.join(' ')}`);
    const r = e.getBoundingClientRect(); if ((r.right > P.right + 1 || r.left < P.left - 1) && !e.closest('.pills.slide, .night .dish, svg, .roll-well') && r.width < P.width * 3) notes.add(`sticks out at the side: ${say(e)}`);
    if (/hidden|clip/.test(s.overflowX) && e.scrollWidth > e.clientWidth + 1 && e.children.length === 0 && e.textContent.trim()) notes.add(`text cut off: ${say(e)}`);
  }
  for (const e of each(GLASS).concat(roots)) if (e.matches(GLASS) && there(e) && !(e.closest('.sheet') && !e.matches('.sheet'))) { const a = rgba(getComputedStyle(e).backgroundColor)[3]; if (a < SOLID - .001) notes.add(`glass too thin on ${say(e)}: ${a.toFixed(2)}, at least ${SOLID}`); }

  let words = 0;
  for (const top of roots) { const walk = document.createTreeWalker(top, NodeFilter.SHOW_TEXT);
    for (let n; (n = walk.nextNode());) {
      const t = n.data.trim(), e = n.parentElement; if (!t || !there(e) || e.closest('option, script, style, .proto')) continue;
      const s = getComputedStyle(e), size = parseFloat(s.fontSize), bold = +s.fontWeight >= 700, colour = rgba(s.color), r = document.createRange(); r.selectNodeContents(n); const b = r.getBoundingClientRect();
      const off = e.closest(':disabled, [aria-disabled=true], [aria-hidden=true]');
      if (!off || /[a-z]{3}/i.test(t)) { const c = Math.min(...behind(e).map(g => ratio(over(colour, g), g))), want = size >= 24 || (size >= 18.66 && bold) ? LARGE : TEXT; if (c < want - .02 && !(off && c >= 3)) notes.add(`contrast ${c.toFixed(1)}, at least ${want}: "${t.slice(0, 24)}"`); }
      sizes[size] ||= t.slice(0, 24); if (s.textTransform === 'uppercase') notes.add(`capitals: ${t.slice(0, 24)}`);
      if (b.top > P.bottom - 12 || b.bottom < P.top) continue;
      words += t.split(/\s+/).length; const [R, G, B] = colour; if (Math.max(R, G, B) - Math.min(R, G, B) > 70 && !(B > R)) coloured.add(e);   // amber or red words
    } }
  for (const [size, t] of Object.entries(sizes)) if (!SIZES.includes(+size)) notes.add(`text size ${size}px: ${t}`);

  /* what you press: big enough, with a name */
  for (const e of each('button, a[href], input, select, textarea, summary, [role=button]')) {
    if (!there(e) || e.closest('.proto') || e.type === 'hidden') continue;
    let r = e.getBoundingClientRect(), w = r.width, h = r.height; const p = getComputedStyle(e, '::before');
    if (p.content !== 'none' && p.position === 'absolute') { w = Math.max(w, parseFloat(p.width) || 0); h = Math.max(h, parseFloat(p.height) || 0); }
    const label = e.labels && e.labels[0]; if (label) { const l = label.getBoundingClientRect(); w = Math.max(w, l.width); h = Math.max(h, l.height); } if (e.closest('.search')) h = Math.max(h, e.closest('.search').offsetHeight);
    const inText = e.matches('p .link, .note .link, p a'), day = e.closest('.days');   // WCAG 2.2: links in a sentence are exempt, 24 is the floor for the rest
    if (!inText && (h < TARGET - .5 || w < (day ? 36 : TARGET - .5))) notes.add(`target ${Math.round(w)} x ${Math.round(h)}: ${say(e)}`);
    if (!(e.getAttribute('aria-label') || e.getAttribute('aria-labelledby') || (label && label.textContent.trim()) || e.textContent.trim() || e.title || e.placeholder)) notes.add(`no name: ${say(e)}`);
  }
  const filled = each('.btn.primary, .btn.danger, .key.solid').filter(e => there(e) && first(e) && !e.closest('.head')).length;
  return { cards: cards.size, filled, words, coloured: coloured.size, notes: [...notes], cardsNames: [...cards].map(e => e.className.toString().split(' ')[0] || e.tagName).join(' ') };
}

const PKG = { 'https://unpkg.com/': '', 'https://cdn.jsdelivr.net/npm/': '' };
await new Promise(r => server.listen(0, '127.0.0.1', r));   // this machine only
const base = `http://127.0.0.1:${server.address().port}/flat/`, browser = await chromium.launch(), ctx = await browser.newContext({ viewport: { width: W, height: H } });
if (local) await ctx.route(/^https:/, r => {
  const u = r.request().url(), k = Object.keys(PKG).find(k => u.startsWith(k)), f = k && path.resolve(local, u.slice(k.length).replace(/@\d[^/]*/, '').split('?')[0]);
  if (f && fs.existsSync(f)) return r.fulfill({ body: fs.readFileSync(f), contentType: TYPES[f.split('.').pop()], headers: { 'access-control-allow-origin': '*' } });
  return u.includes('fonts.googleapis') ? r.fulfill({ body: '', contentType: 'text/css' }) : r.abort();
});
const first = await ctx.newPage(); await first.goto(base + '?still'); await first.waitForSelector('.screen.live');
const names = args.length ? args : await first.evaluate(() => Object.keys(window.SCREENS)); await first.close();
const queue = [...names], out = {};
await Promise.all(Array.from({ length: 4 }, async () => {
  const p = await ctx.newPage(); let cur; const note = (t) => (out[cur] ||= { notes: [] }).notes.push(t); p.on('pageerror', e => cur && note('script error: ' + e.message.slice(0, 140)));
  for (; (cur = queue.shift());) {
    const [key, params] = cur.split('?p=');
    await p.goto(`${base}?still&s=${key}&t=${dark ? 'dark' : 'light'}${params ? '&p=' + encodeURIComponent(params) : ''}`); await p.waitForSelector('.screen.live', { timeout: 6000 }).catch(() => {});
    await p.waitForFunction(() => !document.querySelector('.screen.live [aria-busy=true]'), null, { timeout: 4000 }).catch(() => {}); await p.waitForTimeout(150);
    for (const c of click ? click.split('||') : []) { await p.locator('.screen.live >> ' + c).first().click({ timeout: 2500 }).catch(() => note(`nothing to click at ${c}`)); await p.waitForTimeout(300); }
    const r = await p.evaluate(measure, RULES).catch(e => ({ notes: ['did not open: ' + e.message.slice(0, 160)] }));
    if (focus) {   // Tab through the page: what has the focus is never under a bar, and always shows it
      const seen = new Set();
      for (let i = 0; i < 80; i++) {
        await p.keyboard.press('Tab');
        const f = await p.evaluate(() => {
          const e = document.activeElement; if (!e || e === document.body) return null;
          const r = e.getBoundingClientRect(), id = (e.dataset.fid ||= String(Math.random())), x = r.left + r.width / 2, name = `${e.className.toString().split(' ')[0] || e.tagName} "${(e.getAttribute('aria-label') || e.textContent || e.placeholder || '').trim().slice(0, 24)}"`;
          const bar = [...document.querySelectorAll('.screen.live > :is(.head, .big-head, .foot, .talk-bar), .tabbar:not(.sunk)')].filter(b => !b.contains(e) && !e.closest('.sheet, .m-menu, .m-dialog')).find(b => { const q = b.getBoundingClientRect(); return r.top < q.bottom - 1 && r.bottom > q.top + 1 && x > q.left && x < q.right; });
          const s = getComputedStyle(e), ring = (s.outlineStyle !== 'none' && parseFloat(s.outlineWidth) >= 2) || s.boxShadow !== 'none' || !!e.closest('.search:focus-within'), inView = r.bottom > 0 && r.top < innerHeight;
          return { id, name, under: bar && bar.className.split(' ')[0], ring, inView };
        });
        if (!f || seen.has(f.id)) break; seen.add(f.id);
        if (f.under && !f.name.startsWith('scroll')) r.notes.push(`focus under the ${f.under}: ${f.name}`); if (!f.ring) r.notes.push(`focus does not show: ${f.name}`); if (!f.inView) r.notes.push(`focus off the page: ${f.name}`);
      }
    }
    r.notes = [...((out[cur] || {}).notes || []), ...r.notes]; out[cur] = r;
  }
}));
await browser.close(); server.close();

let failed = 0;
if (raw.length) console.log(`✗ raw colours outside tokens.css\n    ${raw.join('\n    ')}`);
for (const n of names) {
  const r = out[n], bad = [...Object.keys(MAX).filter(k => r[k] > MAX[k]).map(k => `${k} ${r[k]}, at most ${MAX[k]}${r[k + 'Names'] ? ` (${r[k + 'Names']})` : ''}`), ...r.notes];
  if (bad.length) failed++;
  if (bad.length || all) console.log(`${bad.length ? '✗' : '✓'} ${n.padEnd(18)} cards ${r.cards}  words ${r.words}${bad.map(b => '\n    ' + b).join('')}`);
}
console.log(`${names.length - failed} of ${names.length} screens pass, ${dark ? 'dark' : 'light'}, ${W} x ${H}`);
process.exitCode = failed || raw.length ? 1 : 0;

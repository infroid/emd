// What the checks share, whatever the look: the app in a browser, and the measurements that hold for every look.
// neu/check.mjs, flat/check.mjs and shots.mjs use it. Needs Playwright.
import http from 'http'; import fs from 'fs'; import path from 'path'; import { createRequire } from 'module';
const need = createRequire(import.meta.url), { chromium } = need('playwright'), here = path.dirname(new URL(import.meta.url).pathname);
const TYPES = { html: 'text/html', js: 'text/javascript', jsx: 'text/javascript', css: 'text/css', webp: 'image/webp', png: 'image/png', svg: 'image/svg+xml', woff2: 'font/woff2' };
const FONTS = [['latin', 'U+0000-00FF,U+2000-206F,U+2212'], ['latin-ext', 'U+0100-02BA,U+20A0-20C0']].map(([s, r]) => `@font-face{font-family:'Plus Jakarta Sans';font-weight:200 800;unicode-range:${r};src:url(https://cdn.jsdelivr.net/npm/@fontsource-variable/plus-jakarta-sans/files/plus-jakarta-sans-${s}-wght-normal.woff2)}`).join('');

// Serves the folder `root` on this machine only and opens a browser. `page` is the address of the app in it.
// `local` names a node_modules folder: then the CDN addresses are answered from it and the JSX is compiled here, once,
// which is faster and needs no internet. It wants react, react-dom, @babel/standalone, bootstrap-icons and
// @fontsource-variable/plus-jakarta-sans.
export async function openApp({ root = here, page = '/neu/', local = '', width = 390, height = 844, dpr = 1 } = {}) {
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
  await new Promise(r => server.listen(0, '127.0.0.1', r));
  const browser = await chromium.launch(), ctx = await browser.newContext({ viewport: { width, height }, deviceScaleFactor: dpr });
  if (local) await ctx.route(/^https:/, r => {
    const u = r.request().url(), m = u.match(/^https:\/\/(?:unpkg\.com|cdn\.jsdelivr\.net\/npm)\/(.*)/), f = m && path.resolve(local, m[1].replace(/@\d[^/]*/, '').split('?')[0]);
    if (f && fs.existsSync(f)) return r.fulfill({ body: fs.readFileSync(f), contentType: TYPES[f.split('.').pop()], headers: { 'access-control-allow-origin': '*' } });
    return u.includes('fonts.googleapis') ? r.fulfill({ body: FONTS, contentType: 'text/css' }) : r.abort();
  });
  return { base: `http://127.0.0.1:${server.address().port}${page}`, ctx, close: async () => { await browser.close(); server.close(); } };
}

/* in the page: every press has the size of a finger and a name, no word is cut off, nothing sticks out at the side */
export function access(TARGET = 44) {
  const live = document.querySelector('.screen.live'), layer = [...live.querySelectorAll('.sheet, .m-menu, .m-dialog')].pop(), P = live.getBoundingClientRect(), notes = new Set();
  const roots = layer ? [layer] : [live, ...(live.classList.contains('has-tabs') ? [document.querySelector('.tabbar')] : [])], each = (sel) => roots.flatMap(r => [...r.querySelectorAll(sel)]);
  const there = (e) => { const r = e.getBoundingClientRect(), s = getComputedStyle(e), d = e.closest('details:not([open])'); return r.width > 1 && r.height > 1 && s.visibility !== 'hidden' && s.opacity !== '0' && !e.closest('.sr, [hidden], [inert]') && !(d && !e.closest('summary')); };
  const say = (e) => `${e.className.toString().split(' ').slice(0, 2).join('.') || e.tagName.toLowerCase()} "${(e.getAttribute('aria-label') || e.textContent || '').trim().slice(0, 24)}"`;
  for (const e of each('*')) {
    if (!there(e)) continue;
    const r = e.getBoundingClientRect(); if ((r.right > P.right + 1 || r.left < P.left - 1) && !e.closest('.pills.slide, .night .dish, svg, .roll-well') && r.width < P.width * 3) notes.add(`sticks out at the side: ${say(e)}`);
    if (/hidden|clip/.test(getComputedStyle(e).overflowX) && e.scrollWidth > e.clientWidth + 1 && e.children.length === 0 && e.textContent.trim()) notes.add(`text cut off: ${say(e)}`);
    if (e.matches('input') && e.placeholder && !e.value) { const c = document.createElement('canvas').getContext('2d'), s = getComputedStyle(e); c.font = s.font; if (c.measureText(e.placeholder).width > e.clientWidth - parseFloat(s.paddingLeft) - parseFloat(s.paddingRight) + 1) notes.add(`hint cut off: "${e.placeholder}"`); }
    if (e.matches('.v, .key, .switch') && e.previousElementSibling && e.parentElement.matches('.row')) for (const w of e.previousElementSibling.querySelectorAll('.t, .s')) { const t = document.createRange(); t.selectNodeContents(w); for (const q of t.getClientRects()) if (q.right > r.left - 2 && q.bottom > r.top && q.top < r.bottom) notes.add(`runs into its name: ${say(e)}`); }
  }
  for (const e of each('button, a[href], input, select, textarea, summary, [role=button]')) {
    if (!there(e) || e.closest('.proto') || e.type === 'hidden') continue;
    let r = e.getBoundingClientRect(), w = r.width, h = r.height; const p = getComputedStyle(e, '::before');
    if (p.content !== 'none' && p.position === 'absolute') { w = Math.max(w, parseFloat(p.width) || 0); h = Math.max(h, parseFloat(p.height) || 0); }
    const label = e.labels && e.labels[0]; if (label) { const l = label.getBoundingClientRect(); w = Math.max(w, l.width); h = Math.max(h, l.height); } if (e.closest('.search')) h = Math.max(h, e.closest('.search').offsetHeight);
    const inText = e.matches('p .link, .note .link, p a'), day = e.closest('.days');   // WCAG 2.2: links in a sentence are exempt, 24 is the floor for the rest
    if (!inText && (h < TARGET - .5 || w < (day ? 36 : TARGET - .5))) notes.add(`target ${Math.round(w)} x ${Math.round(h)}: ${say(e)}`);
    if (!(e.getAttribute('aria-label') || e.getAttribute('aria-labelledby') || (label && label.textContent.trim()) || e.textContent.trim() || e.title || e.placeholder)) notes.add(`no name: ${say(e)}`);
  }
  return [...notes];
}

/* Tab through the page: what has the focus is never under a bar, and always shows it. `shadow`: this look shows it with a shadow on fields */
export async function tabWalk(p, shadow = false) {
  const seen = new Map(), notes = []; let last = '';
  await p.evaluate(() => { const live = document.querySelector('.screen.live'), top = [...live.querySelectorAll('.sheet, .m-menu, .m-dialog')].pop() || live, had = top.getAttribute('tabindex'); top.tabIndex = -1; top.focus(); if (had === null) top.removeAttribute('tabindex'); });   // from the top, not from a field that took the focus by itself
  for (let i = 0; i < 120; i++) {
    await p.keyboard.press('Tab');
    const f = await p.evaluate((shadow) => {
      window.lookOf = (e) => [e, e.closest('.search') || e].map(x => { const s = getComputedStyle(x); return s.outline + s.boxShadow; }).join();
      const e = document.activeElement; if (!e || e === document.body) return null;
      const r = e.getBoundingClientRect(), id = (e.dataset.fid ||= String(Math.random())), x = r.left + r.width / 2, name = `${e.className.toString().split(' ')[0] || e.tagName} "${(e.getAttribute('aria-label') || e.textContent || e.placeholder || '').trim().slice(0, 24)}"`;
      const bar = [...document.querySelectorAll('.screen.live > :is(.head, .big-head, .foot, .talk-bar), .tabbar:not(.sunk)')].filter(b => !b.contains(e) && !e.closest('.sheet, .m-menu, .m-dialog')).find(b => { const q = b.getBoundingClientRect(); return r.top < q.bottom - 1 && r.bottom > q.top + 1 && x > q.left && x < q.right; });
      const s = getComputedStyle(e), ring = (s.outlineStyle !== 'none' && parseFloat(s.outlineWidth) >= 2) || (shadow && s.boxShadow !== 'none') || !!e.closest('.search:focus-within'), inView = r.bottom > 0 && r.top < innerHeight;
      return { id, name, under: bar && bar.className.split(' ')[0], ring, inView, look: lookOf(e) };
    }, shadow);
    if (f && f.id === last) continue;   // a time or a date has more than one stop
    if (!f || seen.has(f.id)) break; seen.set(last = f.id, f);
    if (f.under && !f.name.startsWith('scroll')) notes.push(`focus under the ${f.under}: ${f.name}`); if (!f.ring) notes.push(`focus does not show: ${f.name}`); if (!f.inView) notes.push(`focus off the page: ${f.name}`);
  }
  const same = await p.evaluate((all) => { document.activeElement.blur(); return all.filter(([id, look]) => { const e = document.querySelector(`[data-fid="${id}"]`); return e && lookOf(e) === look; }).map(([id]) => id); }, [...seen].map(([id, f]) => [id, f.look]));
  for (const id of same) notes.push(`looks the same with and without the focus: ${seen.get(id).name}`);
  return notes;
}

/* Contrast of every word, field hint and sign edge against the pixels really behind it. For looks where shadows and slopes of
   colour make the ground, so it cannot be read from the styles: take the words away, take a picture, look at what is left. */
export async function contrast(p, { TEXT = 4.5, LARGE = 3, EDGE = 3 } = {}) {
  const items = await p.evaluate(() => {
    const live = document.querySelector('.screen.live'), layer = [...live.querySelectorAll('.sheet, .m-menu, .m-dialog')].pop(), out = [];
    const roots = layer ? [layer] : [live, ...(live.classList.contains('has-tabs') ? [document.querySelector('.tabbar')] : [])];
    const gone = (e) => { const d = e.closest('details:not([open])'); return getComputedStyle(e).visibility === 'hidden' || e.closest('.sr, [hidden], option, script, style, .proto') || (d && !e.closest('summary')); };
    const inside = (e, q) => { const b = e.closest('.scroll, .body.long'), c = b ? b.getBoundingClientRect() : { top: 0, bottom: innerHeight }; return q.top >= c.top + 14 * !!b && q.bottom <= c.bottom - 14 * !!b; };   // not what has scrolled out of a long page or sheet, or is fading out
    const add = (e, t, s, rects) => { const size = parseFloat(s.fontSize), r = rects.filter(q => inside(e, q) && q.width > 2 && q.height > 2).map(q => [q.left, q.top, q.width, q.height]); let fade = 1; for (let x = e; x; x = x.parentElement) fade *= getComputedStyle(x).opacity; if (r.length) out.push({ t: t.slice(0, 24), colour: s.color, fade, large: size >= 24 || (size >= 18.66 && +s.fontWeight >= 700), off: !!e.closest(':disabled, [aria-hidden=true]'), r }); };
    for (const root of roots) {
      const walk = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
      for (let n; (n = walk.nextNode());) { const t = n.data.trim(), e = n.parentElement; if (!t || gone(e)) continue; const r = document.createRange(); r.selectNodeContents(n); add(e, t, getComputedStyle(e), [...r.getClientRects()]); }
      for (const e of root.querySelectorAll('input[placeholder], textarea[placeholder]')) if (!gone(e) && !e.value) { const q = e.getBoundingClientRect(), s = getComputedStyle(e); add(e, e.placeholder, getComputedStyle(e, '::placeholder'), [new DOMRect(q.left + parseFloat(s.paddingLeft), q.top + q.height / 2 - 8, 60, 16)]); }
      for (const e of root.querySelectorAll('.field :is(input, textarea, select), .search, .otp input, .switch:not(.on), .tick:not(.on)')) if (!gone(e) && !e.closest('.error, :disabled')) { const q = e.getBoundingClientRect(), s = getComputedStyle(e); if (q.width && inside(e, q) && e !== document.activeElement && !e.contains(document.activeElement)) out.push({ t: e.className || e.tagName.toLowerCase(), edge: true, colour: s.outlineStyle !== 'none' && parseFloat(s.outlineWidth) ? s.outlineColor : parseFloat(s.borderTopWidth) ? s.borderTopColor : 'transparent', r: [[q.left + q.width / 2 - 4, q.top - 3, 8, 2]] }); }
    }
    const css = document.createElement('style'); css.id = 'no-words'; css.textContent = '*, *::before, *::after, *::placeholder { color: transparent !important; caret-color: transparent !important; transition: none !important; }'; document.head.append(css);
    return new Promise(ok => requestAnimationFrame(() => requestAnimationFrame(() => ok(out))));   // the picture is taken once the words are gone
  });
  const png = (await p.screenshot()).toString('base64');
  return p.evaluate(async ({ png, items, TEXT, LARGE, EDGE }) => {
    document.getElementById('no-words').remove();
    const img = new Image(); img.src = 'data:image/png;base64,' + png; await img.decode();
    const c = document.createElement('canvas').getContext('2d', { willReadFrequently: true }); c.canvas.width = img.width; c.canvas.height = img.height; c.drawImage(img, 0, 0); const D = c.getImageData(0, 0, img.width, img.height).data, k = img.width / innerWidth;
    const one = document.createElement('canvas').getContext('2d', { willReadFrequently: true }); one.canvas.width = one.canvas.height = 1; const rgba = (v) => { one.clearRect(0, 0, 1, 1); one.fillStyle = v; one.fillRect(0, 0, 1, 1); const d = one.getImageData(0, 0, 1, 1).data; return [d[0], d[1], d[2], d[3] / 255]; };
    const f = (v) => { v /= 255; return v <= .04045 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4; }, lum = (r, g, b) => .2126 * f(r) + .7152 * f(g) + .0722 * f(b), notes = new Set();
    for (const it of items) {
      const [R, G, B, a] = rgba(it.colour), A = a * (it.fade ?? 1), got = [];
      for (const [x, y, w, h] of it.r) for (let i = x * k; i < (x + w) * k; i += 3) for (let j = y * k; j < (y + h) * k; j += 3) {
        const o = (Math.round(j) * img.width + Math.round(i)) * 4; if (D[o + 3] === undefined) continue; const [r, g, b] = [D[o], D[o + 1], D[o + 2]], m = lum(r, g, b), t = lum(R * A + r * (1 - A), G * A + g * (1 - A), B * A + b * (1 - A)); got.push((Math.max(m, t) + .05) / (Math.min(m, t) + .05));
      }
      if (!got.length) continue; got.sort((a, b) => a - b); const c = got[Math.floor(got.length * .1)], want = it.edge ? EDGE : it.off ? 3 : it.large ? LARGE : TEXT;   // a tenth of the ground may be a stray edge
      if (c < want - .05) notes.add(`contrast ${c.toFixed(1)}, at least ${want}: ${it.edge ? `edge of ${it.t}` : `"${it.t}"`}`);
    }
    return [...notes];
  }, { png, items, TEXT, LARGE, EDGE });
}

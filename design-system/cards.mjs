// Draws every card of the built design system and says what is wrong with it: an error, an empty card, words that are cut,
// words with too little contrast, a part to press that is under 48, a focus without a line or with a square one, a page that does not fit its phone. Run after build.mjs:
//
//   EMD_REACT=<folder> node design-system/cards.mjs <system> <folder for pictures> [dark] [Button,Key]
//
// EMD_REACT holds react and react-dom as make.sh fetches them. Ends with 1 when it found something.
import { existsSync, mkdirSync, readFileSync, readdirSync } from 'node:fs';
import http from 'node:http';
import { createRequire } from 'node:module';
import { extname, join } from 'node:path';

const [system, out, ...more] = process.argv.slice(2), dark = more.includes('dark'), only = more.find((m) => m !== 'dark')?.split(',');
const need = createRequire(process.env.EMD_NODE || import.meta.url), { chromium } = need('playwright');
const KIND = { '.css': 'text/css', '.js': 'text/javascript', '.webp': 'image/webp', '.png': 'image/png', '.ttf': 'font/ttf' };
const names = readdirSync(join(system, 'components'), { withFileTypes: true }).filter((d) => d.isDirectory() && (!only || only.includes(d.name))).map((d) => d.name);
mkdirSync(out, { recursive: true });

// the page that Claude Design puts round a card
const frame = (card) => `<!doctype html><html data-theme="${dark ? 'dark' : 'light'}"><meta charset="utf-8"><link rel="stylesheet" href="/tokens.css"><link rel="stylesheet" href="/components/bundle.css"><style>body{margin:0;background:var(--bg)}</style><script src="/r/react"></script><script src="/r/react-dom"></script><script src="/components/bundle.js"></script>${card}`;
const server = http.createServer((q, r) => {
  const u = decodeURIComponent(q.url.split('?')[0]), card = /^\/card\/(\w+)$/.exec(u);
  if (card) { r.setHeader('content-type', 'text/html;charset=utf-8'); return r.end(frame(readFileSync(join(system, 'components', card[1], 'preview.html'), 'utf8'))); }
  const f = u.startsWith('/r/') ? join(process.env.EMD_REACT, `${u.slice(3)}.production.min.js`) : join(system, u);
  if (!existsSync(f)) { r.statusCode = 404; return r.end(); }
  r.setHeader('content-type', KIND[extname(f)] || ''); r.setHeader('cache-control', 'max-age=999'); return r.end(readFileSync(f));
}).listen(0);

// runs in the page
async function look() {
  const said = [], root = document.body, shown = (e) => { const b = e.getBoundingClientRect(); return b.width > 0 && b.height > 0 && getComputedStyle(e).visibility !== 'hidden'; };
  if (!root.innerText.trim() && !root.querySelector('svg, .e-obj, .e-ic, [class^="e-"]')) said.push('is empty');
  const rgb = (c) => { const m = c.match(/[\d.]+/g)?.map(Number) || [0, 0, 0, 0]; if (c.startsWith('color(')) return [m[0] * 255, m[1] * 255, m[2] * 255, m[3] ?? 1]; return [m[0], m[1], m[2], m[3] ?? 1]; };
  const over = (a, b) => [0, 1, 2].map((i) => a[i] * a[3] + b[i] * (1 - a[3])).concat(1), light = ([r, g, b]) => [r, g, b].map((v) => { v /= 255; return v <= .03928 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4; }).reduce((s, v, i) => s + v * [.2126, .7152, .0722][i], 0);
  // the ground under an element; a gradient has none that can be read, so it is left to the eye
  const ground = (e) => { const list = []; for (let n = e; n; n = n.parentElement) { const s = getComputedStyle(n); if (s.backgroundImage !== 'none') return null; const c = rgb(s.backgroundColor); if (c[3] > 0) { list.push(c); if (c[3] === 1) break; } } return list.reverse().reduce((b, c) => over(c, b), [255, 255, 255, 1]); };
  const walk = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
  for (let t = walk.nextNode(); t; t = walk.nextNode()) {
    const e = t.parentElement, words = t.textContent.trim(); if (!words || /^(SCRIPT|STYLE)$/.test(e.tagName) || !shown(e) || e.closest('[aria-hidden="true"], :disabled, svg')) continue;
    const s = getComputedStyle(e), g = ground(e); if (!g || Number(s.opacity) < 1) continue;
    const a = light(over(rgb(s.color), g)), b = light(g), k = (Math.max(a, b) + .05) / (Math.min(a, b) + .05), big = parseFloat(s.fontSize) >= 24 || (parseFloat(s.fontSize) >= 19 && Number(s.fontWeight) >= 700);
    if (k < (big ? 3 : 4.5)) said.push(`"${words.slice(0, 24)}" has contrast ${k.toFixed(1)}`);
    if (e.scrollWidth > e.clientWidth + 1 && s.overflow === 'hidden') said.push(`"${words.slice(0, 24)}" is cut`);
  }
  for (const e of root.querySelectorAll('.e-tap:not(:disabled), .e-tap')) {
    if (!shown(e) || e.matches('.e-tip-on')) continue; // a word inside a sentence may be as small as the sentence
    const b = e.getBoundingClientRect(), w = Math.max(b.width, parseFloat(getComputedStyle(e, '::before').width) || 0), h = Math.max(b.height, parseFloat(getComputedStyle(e, '::before').height) || 0);
    if (w < 39.5 || h < 43.5) said.push(`${e.getAttribute('aria-label') || e.innerText.trim().slice(0, 24) || e.className} is ${Math.round(w)} x ${Math.round(h)}`);
  }
  // a page of a template that is taller than its phone or its window
  for (const f of root.querySelectorAll('[data-frame]')) for (const e of [f, ...f.querySelectorAll('.e-page, .e-pane .in')]) if (e.scrollHeight > e.clientHeight + 1) said.push(`${e.className || 'the page'} is ${e.scrollHeight - e.clientHeight} px too tall`);
  // the focus needs a line, and the line follows the shape of the part. A Tab was pressed before, so focus() shows it as a keyboard does
  for (const e of root.querySelectorAll(':is(.e-tap, input, textarea):not(:disabled)')) {
    if (!shown(e) || e.closest('[data-look]')) continue;
    e.focus(); await new Promise(requestAnimationFrame); const own = getComputedStyle(e), before = getComputedStyle(e, '::before'), well = e.closest('.e-well') && getComputedStyle(e.closest('.e-well')), line = [own, before, well].find((s) => s && s.outlineStyle === 'solid' && parseFloat(s.outlineWidth) >= 2);
    if (!line) said.push(`${e.getAttribute('aria-label') || e.innerText || e.className || e.tagName} shows no focus`); else if (parseFloat(line.borderRadius) < 6) said.push(`${e.className} has a square focus line`);
    e.blur();
  }
  return [...new Set(said)];
}

const browser = await chromium.launch(), left = [...names], found = [];
await Promise.all([...Array(6)].map(async () => {
  const page = await browser.newPage({ viewport: { width: 1280, height: 600 }, deviceScaleFactor: Number(process.env.SCALE || 1), reducedMotion: 'reduce' });
  let name; page.on('pageerror', (e) => found.push(`${name}: ${e.message}`));
  while ((name = left.shift())) {
    const width = Number(/@dsCard[^>]*\bwidth=(\d+)/.exec(readFileSync(join(system, 'components', name, 'preview.html'), 'utf8'))?.[1] || 900);
    await page.setViewportSize({ width, height: 200 });
    await page.goto(`http://127.0.0.1:${server.address().port}/card/${name}`); await page.evaluate(() => document.fonts.ready); await page.waitForTimeout(60);
    await page.screenshot({ path: join(out, `${name}.png`), fullPage: true });
    await page.keyboard.press('Tab');
    for (const said of await page.evaluate(look)) found.push(`${name}: ${said}`);
  }
}));
await browser.close(); server.close();
console.log(`${names.length} cards in ${out}${found.length ? `\n${found.sort().join('\n')}` : ', nothing wrong'}`);
process.exitCode = found.length ? 1 : 0;

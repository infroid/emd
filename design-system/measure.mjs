// How high each screen is when all of it shows: drawn once with React, the way a canvas does it. Sets b.h.
// With EMD_LOOK=<folder> it also keeps a picture of each board there, to look at before anything is sent.
import { existsSync, mkdirSync, readFileSync } from 'node:fs';
import http from 'node:http';
import { createRequire } from 'node:module';
import { extname, join } from 'node:path';

const need = createRequire(process.env.EMD_NODE || import.meta.url);
const LOOK = process.env.EMD_LOOK, KIND = { '.css': 'text/css', '.js': 'text/javascript', '.webp': 'image/webp', '.ttf': 'font/ttf' };
const plain = (t) => (typeof t === 'string' ? t : { n: t[0], p: t[1] || {}, k: t.slice(2).map(plain) });

export async function heights(boards, system, least) {
  if (LOOK) mkdirSync(LOOK, { recursive: true });
  const { chromium } = need('playwright'), { parts } = JSON.parse(readFileSync(`${system.replace(/\/$/, '')}-names.json`, 'utf8'));
  const umd = (n) => join(process.env.EMD_REACT, `${n}.production.min.js`);
  const page = '<!doctype html><link rel=stylesheet href="/tokens.css"><link rel=stylesheet href="/components/bundle.css"><style>body{margin:0}</style><div id=root></div><script src="/r/react"></script><script src="/r/react-dom"></script><script src="/components/bundle.js"></script>';
  const server = http.createServer((q, r) => {
    const u = decodeURIComponent(q.url.split('?')[0]);
    if (u === '/') { r.setHeader('content-type', 'text/html;charset=utf-8'); return r.end(page); }
    const f = u.startsWith('/r/') ? umd(u.slice(3)) : join(system, u);
    if (!existsSync(f)) { r.statusCode = 404; return r.end(); }
    r.setHeader('content-type', KIND[extname(f)] || ''); r.setHeader('cache-control', 'max-age=999'); return r.end(readFileSync(f));
  }).listen(0);
  const browser = await chromium.launch(), left = [...boards];
  const draw = async (width) => {
    const tab = await browser.newPage({ viewport: { width, height: least[width] } });
    tab.on('pageerror', (e) => { throw e; });
    await tab.goto(`http://127.0.0.1:${server.address().port}/`);
    const mine = () => { const i = left.findIndex((b) => b.w === width); return i < 0 ? null : left.splice(i, 1)[0]; };
    for (let b = mine(); b; b = mine()) {
      const tree = b.under ? [['Screen', { bar: false }, ...b.tree]] : [['Screen', width > 900 ? { bar: false } : {}, ...b.tree]];
      const high = await tab.evaluate(async ([kids, names, sheet, keep]) => {
        const has = new Set(names), h = window.React.createElement;
        const make = (t, i) => (typeof t === 'string' ? t : has.has(t.n) ? h('div', { className: 'sc-host-x', style: { display: 'contents' }, key: i }, h(window.EMD[t.n], t.p, ...t.k.map(make))) : h(t.n, { ...t.p, key: i }, ...t.k.map(make)));
        const at = document.getElementById('root'); at.replaceChildren(); const box = at.appendChild(document.createElement('div'));
        const root = window.ReactDOM.createRoot(box); root.render(h(window.React.Fragment, null, ...kids.map(make)));
        await new Promise((r) => { setTimeout(r, 30); }); await document.fonts.ready; await new Promise((r) => { requestAnimationFrame(() => setTimeout(r, 0)); });
        const found = sheet ? (box.querySelector('.e-sheet, .e-menu, .e-toast')?.scrollHeight ?? 0) + 40 : document.documentElement.scrollHeight;
        if (!keep) root.unmount();
        return found;
      }, [tree.map(plain), parts, !!b.under, !!LOOK]);
      b.h = Math.max(least[width], Math.ceil(high));
      if (LOOK) {
        // as high as its board, so that the menu lies at the bottom
        await tab.setViewportSize({ width, height: b.h });
        await tab.screenshot({ path: join(LOOK, `${b.file}.png`) });
        await tab.setViewportSize({ width, height: least[width] });
      }
    }
    await tab.close();
  };
  try { await Promise.all([...Array(3)].map(() => draw(390)).concat([...Array(2)].map(() => draw(1280)))); } finally { await browser.close(); server.close(); }
}

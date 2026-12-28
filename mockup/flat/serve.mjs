// Opens the flat look in a browser, for check.mjs and landing/shots.mjs. It serves the mockup folder on this machine only.
// `local` names a node_modules folder: then the CDN addresses are answered from it and the JSX is compiled here, once,
// which is faster and needs no internet. It wants react, react-dom, @babel/standalone, bootstrap-icons and
// @fontsource-variable/plus-jakarta-sans.
import http from 'http'; import fs from 'fs'; import path from 'path'; import { createRequire } from 'module';
const need = createRequire(import.meta.url), { chromium } = need('playwright'), root = path.dirname(path.dirname(new URL(import.meta.url).pathname));
const TYPES = { html: 'text/html', js: 'text/javascript', jsx: 'text/javascript', css: 'text/css', webp: 'image/webp', png: 'image/png', svg: 'image/svg+xml', woff2: 'font/woff2' };
const FONTS = [['latin', 'U+0000-00FF,U+2000-206F,U+2212'], ['latin-ext', 'U+0100-02BA,U+20A0-20C0']].map(([s, r]) => `@font-face{font-family:'Plus Jakarta Sans';font-weight:200 800;unicode-range:${r};src:url(https://cdn.jsdelivr.net/npm/@fontsource-variable/plus-jakarta-sans/files/plus-jakarta-sans-${s}-wght-normal.woff2)}`).join('');

export async function openApp({ local = '', width = 390, height = 844, dpr = 1 } = {}) {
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
  return { base: `http://127.0.0.1:${server.address().port}/flat/`, ctx, close: async () => { await browser.close(); server.close(); } };
}

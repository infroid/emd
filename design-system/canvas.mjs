// Makes the canvas of one app for Claude Design: node design-system/canvas.mjs <app> <folder of read screens> <built design system> <out>
// The screens are read out of the app by app/packages/emd_test/lib/src/to_design.dart; tree.mjs turns them into parts of the design system.
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { alone, apps, leftOut, named, onlySample, ways } from './apps.mjs';
import { markup, trees } from './tree.mjs';
import { heights } from './measure.mjs';

const HERE = dirname(fileURLToPath(import.meta.url)), [, , APP, READS, SYSTEM, OUT] = process.argv, app = apps[APP];
const { parts } = JSON.parse(readFileSync(`${SYSTEM.replace(/\/$/, '')}-names.json`, 'utf8')), PARTS = new Set(parts);
const PHONE = 390, LOW = 844, WIDE = 1280, WIDE_LOW = 900, GAP = 80, ROW = 120, TITLE = 223;
const slug = (s) => s.replace(/[^A-Za-z0-9]+/g, '-').replace(/^-|-$/g, '');

// ---------------------------------------------------------------- the screens, in the order of the app
const patient = APP === 'patient', FEATURES = join(HERE, '../app/apps/patient/lib/features');
const inFeature = (f) => [...readFileSync(join(FEATURES, f, 'routes.dart'), 'utf8').matchAll(/(?:EmdScreen|_screen)\(\s*'(\w+)'/g)].map((m) => m[1]);
const load = (path) => (existsSync(path) ? JSON.parse(readFileSync(path, 'utf8')) : null);
const listOf = (from) => (patient
  ? inFeature(from).flatMap((id) => [id, ...(ways[id]?.others || []).map((way) => `${id}-${way}`)]).map((id) => ({ id, key: id, phone: load(join(READS, 'patient/390', `${id}.json`)) }))
  : JSON.parse(readFileSync(join(READS, APP, from, 'order.json'), 'utf8')).map((id) => ({ id, key: `${from}/${id}`, phone: load(join(READS, APP, from, '390', `${id}.json`)), wide: load(join(READS, APP, from, '1280', `${id}.json`)) }))
).filter((s) => s.phone && !leftOut(APP, s.id));
const pages = app.pages.map((p) => ({ ...p, screens: p.from.flatMap((from) => listOf(from).filter((s) => !p.only || p.only.test(s.id)).map((s) => ({ ...s, from }))) }));
const added = existsSync(join(HERE, 'new', `${APP}.mjs`)) ? (await import(`./new/${APP}.mjs`)).screens : [];

// ---------------------------------------------------------------- the file of each board
const file = {}, wideFile = {}, everywhere = {};
for (const { screens } of pages) for (const s of screens) { file[s.key] = s.key === app.first ? 'Main' : slug(s.key.replace('/', '-')); if (s.wide) wideFile[s.key] = `wide-${slug(s.key.replace('/', '-'))}`; (everywhere[s.id] ??= []).push(s.key); }
for (const s of added) file[s.key] = `new-${slug(s.key.replace('/', '-'))}`;
const find = (from, id) => (patient ? (file[id] && id) : [`${from}/${id}`, ...(everywhere[id] || [])].find((k) => file[k]));
const board = (name) => (name ? `${name}.dc.html` : undefined);

const title = (s) => {
  const seen = (nodes, c) => { for (const n of nodes || []) { if (n.c === c) return n; const f = seen(n.k, c); if (f) return f; } return null; };
  const on = (n) => (seen(n, 'TabBar')?.k || []).find((t) => t.p.on)?.p.label;
  const head = seen(s.phone.nodes, 'Head') || seen(s.phone.nodes, 'BigHead'), moment = seen(s.phone.nodes, 'Moment');
  return (s.phone.tab != null && on(s.phone.nodes)) || head?.p.title || moment?.p.title || named[s.id] || s.id;
};
// sheets of one shape that come more than three times (24 beds, 7 prices) are drawn once; the others lead to that one
const OFTEN = 3;
const shape = (nodes) => (nodes || []).map((n) => (typeof n === 'string' ? 't' : `${n.c}(${shape(n.k)})`)).join();
const oneOfEach = (over = {}) => {
  const same = Object.groupBy(Object.keys(over), (id) => shape(over[id].nodes)), to = {};
  for (const ids of Object.values(same)) for (const id of ids) to[id] = ids.length > OFTEN ? ids[0] : id;
  return { to, kept: Object.keys(over).filter((id) => to[id] === id) };
};
const without = (kids, drop) => kids.filter((k) => !drop(k)).map((k) => (typeof k === 'string' ? k : [k[0], k[1], ...without(k.slice(2), drop)]));
// without the words of the version with made-up data
const say = (t) => (typeof t === 'string' ? onlySample.reduce((x, [what, instead]) => x.replace(what, instead), t) : t);
const real = (kids) => kids.flatMap((k) => {
  if (typeof k === 'string') return say(k) ? [say(k)] : [];
  const [part, props, ...inside] = k, said = Object.fromEntries(Object.entries(props).map(([n, v]) => [n, say(v)]).filter(([n, v]) => v !== '' || props[n] === '')), left = real(inside);
  const gone = ['words', 'title'].some((n) => props[n] && !said[n]) || (inside.length && !left.length && inside.every((x) => typeof x === 'string'));
  return gone ? [] : [[part, said, ...left]];
});
// a screen without a menu, such as sign-in, stands in a middle column on a computer
const onComputer = (s, tree) => (tree[0][0] !== 'Wide' ? [['Wide', {}, ['WideMain', {}, ['div', { className: 'e-column' }, ...tree]]]] : alone.test(s.id) ? without(tree, (k) => k[0] === 'Rail') : tree);
// the keys that show the same screen in another way lead to the board of that way
const wayOf = (s) => { const [id, way] = s.id.split('-'); return ways[id] && { id, way: way || ways[id].own }; };
const toWays = (kids, { id, way }) => kids.map((k) => {
  if (typeof k === 'string') return k;
  const [part, p, ...inside] = k, to = (w) => board(file[w === ways[id].own ? id : `${id}-${w}`]);
  if (part === 'View' && way !== 'woman') return [part, { ...p, href: to(p.picture.split('-')[1]) }];
  if (part === 'Key' && p.icon === 'people') return [part, { ...p, href: to(way === 'woman' ? ways[id].own : 'woman') }];
  if (part === 'BodyMap') return [part, { ...p, ...(p.further ? { furtherHref: to(ways[id].own) } : way === ways[id].own ? { closerHref: to('near') } : {}) }];
  if (part === 'Figure') return [part, { ...p, href: to(p.picture.startsWith('f-') ? 'woman' : ways[id].own) }];
  const out = !p.href && file[ways[id].out[p.title || p.label]];
  return [part, out ? { ...p, href: board(out) } : p, ...toWays(inside, { id, way })];
});
// a piece of a part, such as a chamber of the heart: its pill lights it, and pressed once more shows the whole part again
const toPieces = (kids, s) => kids.map((k) => {
  if (typeof k === 'string') return k;
  const [part, p, ...inside] = k, [lit, whole] = part === 'Pill' ? pieces[p.words] || [] : [];
  return [part, lit && [lit, whole].includes(s.id) ? { ...p, href: board(file[s.id === lit ? whole : lit]) } : p, ...toPieces(inside, s)];
});
const pieces = Object.fromEntries(Object.entries(ways).flatMap(([id, w]) => Object.entries(w.pieces || {}).map(([words, { of, way }]) => [words, [`${id}-${way}`, of]])));
const wholeOf = Object.fromEntries(Object.values(pieces));
const boards = [];
for (const [at, p] of pages.entries()) {
  for (const s of p.screens) {
    const { to: sheetOf, kept } = oneOfEach(s.phone.over), seen = s.id.split('-')[1], name = title(s) + (seen ? `, ${seen}` : ''), lead = (leads, base, wide) => (tap) => {
      const to = leads[tap];
      if (to?.page) { const k = find(s.from, to.page); return board(wide ? wideFile[k] || undefined : file[k]); }
      return to?.over && !wide ? board(`${home}--${slug(sheetOf[to.over] ?? to.over)}`) : undefined;
    };
    // a sheet over a screen that is seen in several ways is drawn once
    const base = file[s.key], ways = wayOf(s), home = ways ? file[wholeOf[s.id] || ways.id] : base, read = trees(s.phone.nodes, lead(s.phone.leads, base)), own = toPieces(ways ? toWays(read, ways) : read, s);
    boards.push({ page: at, group: s.key, key: s.key, file: base, title: name, w: PHONE, tree: own, night: read.night });
    for (const id of home === base ? kept : []) {
      const o = s.phone.over[id];
      const inside = trees(o.nodes, lead(o.leads || {}, base));
      boards.push({ page: at, group: s.key, file: `${base}--${slug(id)}`, title: o.title || name, w: PHONE, under: base, tree: closing(inside, board(base)), night: read.night });
    }
    if (s.wide) boards.push({ page: at, group: s.key, file: wideFile[s.key], title: name, w: WIDE, tree: onComputer(s, trees(s.wide.nodes, lead(s.wide.leads, base, true))) });
  }
}
for (const b of boards) b.tree = real(b.tree);
// screens that are drawn here first, and not in the app yet
if (added.length) pages.push({ name: 'New, to review', screens: [] });
for (const s of added) boards.push({ page: pages.length - 1, group: s.group || 'new', key: s.key, file: file[s.key], title: s.title, w: s.wide ? WIDE : PHONE, tree: s.tree((k) => { if (!file[k]) throw new Error(`${s.key} leads to ${k}, which is not there`); return board(file[k]); }) });
// a button of a sheet that leads nowhere closes it
function closing(kids, home) { return kids.map((k) => { if (typeof k === 'string') return k; const [t, p, ...rest] = k; if (t === 'SheetFoot') return [t, p, ...rest.map((b) => (b[0] === 'Button' && !b[1].href ? [b[0], { ...b[1], href: home }] : b))]; return [t, p, ...closing(rest, home)]; }); }

// ---------------------------------------------------------------- how high each is, then where it stands
await heights(boards, SYSTEM, { [PHONE]: LOW, [WIDE]: WIDE_LOW });
// a page holds one size: a page with more than about forty live screens is slow
const place = {}, notes = {}, order = [], sheets = [];
const put = (b, x, y, page) => { const f = b === boards[0] ? board('Main') : board(b.file); place[f] = { x, y, w: b.w, h: b.h, title: b.title, page: `p${page}`, ...(b.w === PHONE ? { radius: 44 } : { radius: 20, expand: 'fill' }), is_interactive: true }; order.push(f); };
const heading = (id, words, y, page) => { notes[id] = { x: 0, y: y - TITLE, text: words, kind: 'title1', maxW: 1840, page: `p${page}` }; };
function rows(groups, y, page) {
  // rows as wide as makes the page a screen's shape, so that it opens as large as it can
  const all = groups.flat(), ACROSS = Math.max(4 * (PHONE + GAP), Math.sqrt(all.reduce((s, b) => s + (b.w + GAP) * (b.h + ROW), 0) * 2.5));
  let x = 0, high = 0;
  const line = () => { if (x) y += high + ROW; x = 0; high = 0; };
  for (const g of groups) {
    const across = g.reduce((s, b) => s + b.w + GAP, 0);
    if (x && x + across > ACROSS) line();
    for (const b of g) { if (x && x + b.w > ACROSS * 1.15) line(); put(b, x, y, page); x += b.w + GAP; high = Math.max(high, b.h); }
  }
  line();
  return y;
}
const grouped = (list) => Object.values(Object.groupBy(list, (b) => b.group));
for (const [at, p] of pages.entries()) {
  const mine = boards.filter((b) => b.page === at), phone = mine.filter((b) => b.w === PHONE), wide = mine.filter((b) => b.w === WIDE);
  sheets.push(p.name); heading(`t${at}`, p.name, 0, sheets.length - 1); rows(grouped(phone), 0, sheets.length - 1);
  if (wide.length) { sheets.push(`${p.name}, computer`); heading(`w${at}`, `${p.name}, on a computer`, 0, sheets.length - 1); rows(grouped(wide), 0, sheets.length - 1); }
}
const dark = sheets.push('Dark') - 1;
heading('dark', 'The same screens in the dark', 0, dark);
const night = app.dark.map((k) => { const b = boards.find((x) => x.key === k); if (!b) throw new Error(`dark: no screen ${k}`); return { ...b, file: `dark-${b.file}`, copyOf: b.file, group: k, isDark: true }; });
rows(night.map((b) => [b]), 0, dark);

// ---------------------------------------------------------------- writing
rmSync(OUT, { recursive: true, force: true });
const write = (p, s) => { const to = join(OUT, p); mkdirSync(dirname(to), { recursive: true }); writeFileSync(to, s); };
const props = (b) => JSON.stringify({ dark: { editor: 'boolean', default: !!(b.isDark || b.night) }, $preview: { width: b.w, height: b.h } });
function source(b) {
  const inner = b.copyOf ? [['dc-import', { name: b.copyOf, dark: '{{ dark }}', 'hint-size': `${b.w}px,${b.h}px` }]]
    : b.under ? [['Screen', { bar: false, dark: '{{ dark }}' }, ['div', { style: { height: b.h, overflow: 'hidden' } }, ['dc-import', { name: b.under, dark: '{{ dark }}', 'hint-size': `${b.w}px,${b.h}px` }]], ...b.tree]]
    : [['Screen', { ...(b.w === WIDE ? { bar: false } : {}), dark: '{{ dark }}' }, ...b.tree]];
  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>${b.title.replace(/&/g, '&amp;').replace(/</g, '&lt;')}</title>
<script src="./support.js"></script>
<link rel="stylesheet" href="ds/emd/tokens.css">
<link rel="stylesheet" href="ds/emd/components/bundle.css">
<script src="ds/emd/components/bundle.js"></script>
</head>
<body>
<x-dc>
<helmet><style>body { margin: 0; }</style></helmet>
${inner.map((t) => markup(t, PARTS)).join('\n')}
</x-dc>
<script type="text/x-dc" data-dc-script data-props='${props(b)}'>
class Component extends DCLogic {
  renderVals() { return { dark: this.props.dark ?? ${!!(b.isDark || b.night)} }; }
}
</script>
</body>
</html>
`;
}
const all = [...boards, ...night];
for (const b of all) write(`project/${b === boards[0] ? 'Main' : b.file}.dc.html`, source(b));

// the system: its rules, letters and pictures
const copy = (p) => { mkdirSync(dirname(join(OUT, 'project/ds/emd', p)), { recursive: true }); cpSync(join(SYSTEM, p), join(OUT, 'project/ds/emd', p)); };
// of the large pictures of the body only those that stand on a board
const shown = [...new Set(all.flatMap((b) => [...markup(['div', {}, ...b.tree], PARTS).matchAll(/EMD\.(?:BodyMap|Figure)"[^>]* picture="([\w-]+)"/g)].map((m) => m[1])))].sort();
const bodies = shown.length ? ['components/views.webp', ...shown.map((n) => `components/body-${n}.webp`)] : [];
for (const p of ['tokens.json', 'tokens.css', 'components/bundle.css', 'components/bundle.js', 'components/objects.webp', 'components/faces.webp', ...readdirSync(join(SYSTEM, 'fonts')).map((f) => `fonts/${f}`), ...bodies]) copy(p);

const now = `${new Date().toISOString().slice(0, 19)}Z`, { EMD_SYSTEM, EMD_SYSTEM_VERSION, EMD_MADE } = process.env;
write('project/canvas.json', `${JSON.stringify({
  v: 3, createdOnFiles: { v: 1, at: EMD_MADE || now }, title: app.title, launch: { view: 'canvas', page: 'p0' },
  pages: sheets.map((name, i) => ({ id: `p${i}`, name })),
  boards: place, order, notes,
  designSystems: [{ title: 'EaseMyDisease soft look', namespace: 'emd', artifact: EMD_SYSTEM || null, version: EMD_SYSTEM_VERSION || null, copiedAt: now }],
}, null, 1)}\n`);

// a link to a board that is not there would stop the prototype
const have = new Set(Object.keys(place)); let links = 0;
for (const f of have) for (const [, to] of readFileSync(join(OUT, 'project', f), 'utf8').matchAll(/href="([^"]+\.dc\.html)"/g)) { links += 1; if (!have.has(to)) throw new Error(`${f} leads to ${to}, which is not there`); }
console.log(`${APP}: ${have.size} boards on ${sheets.length} pages, ${links} links`);

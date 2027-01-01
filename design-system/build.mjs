// Makes the design system for Claude Design out of src/. Run: node design-system/build.mjs [out]
// Needs bun (bundler). Pictures, letters and icon names come from app/packages/emd_ui: nothing is kept twice.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { cpSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync, existsSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import * as tokens from './tokens.mjs';
import { guides, inside, soon, soonAll } from './guide.mjs';
import { contrast, pages, pairs, tone } from './pages.mjs';
import { previews, notes, groupOf } from './previews.mjs';
import { markup } from './tree.mjs';

const HERE = dirname(fileURLToPath(import.meta.url)), UI = join(HERE, '../app/packages/emd_ui'), BODY = join(HERE, '../app/packages/emd_body3d/assets'), OUT = process.argv[2] || join(HERE, 'build'), NS = 'EMD', PARTS = new Set(Object.keys(groupOf)), TITLE = 'EaseMyDisease soft look';
const write = (p, s) => { mkdirSync(dirname(join(OUT, p)), { recursive: true }); writeFileSync(join(OUT, p), s); };
const src = (p) => join(HERE, 'src', p);
rmSync(OUT, { recursive: true, force: true });

// 1. tokens
write('tokens.json', tokens.json({ title: TITLE, source: 'github', repo: 'infroid/emd', package: 'design-system' }));
write('tokens.css', tokens.css(TITLE));

// 2. the names of the line icons
const icons = JSON.parse(readFileSync(join(UI, 'tool/icons.json'), 'utf8'));
writeFileSync(src('glyphs.js'), `// Written by build.mjs from app/packages/emd_ui/tool/icons.json. Do not edit.\nexport const glyphs = ${JSON.stringify(icons)};\n`);

// 3. the parts
execFileSync('bun', ['build', src('index.jsx'), '--outfile', join(OUT, 'tmp.js'), '--format=esm', '--jsx-runtime=classic', '--jsx-factory=h', '--jsx-fragment=Fragment', '--minify-whitespace', '--minify-syntax', '--target=browser'], { stdio: ['ignore', 'ignore', 'inherit'] });
let js = readFileSync(join(OUT, 'tmp.js'), 'utf8'); rmSync(join(OUT, 'tmp.js'));
const names = [];
js = js.replace(/export\s*\{([^}]*)\};?\s*$/, (_, list) => { const pairs = list.split(',').map((x) => x.trim().split(/\s+as\s+/)); names.push(...pairs.map((p) => p[1] || p[0])); return `window.${NS}={${pairs.map(([a, b]) => `${b || a}:${a}`).join(',')}};`; });
if (/<\/script|<!--/.test(js)) throw new Error('the bundle may not hold </script or <!--');
const order = Object.keys(groupOf).filter((n) => names.includes(n)), missing = names.filter((n) => !groupOf[n]);
if (missing.length) throw new Error(`no group in previews.mjs for: ${missing.join(', ')}`);
write('components/bundle.js', `/* @ds-bundle: ${JSON.stringify({ format: 4, namespace: NS, components: order.map((name) => ({ name })) })} */\n(function(){${js}})();\n`);

// 4. styles, with one class for each object
const drawn = readdirSync(join(UI, 'assets/obj')).filter((f) => f.endsWith('.webp')).map((f) => f.slice(0, -5)).sort();
const faces = drawn.filter((n) => n.startsWith('face-')), objects = drawn.filter((n) => !n.startsWith('face-'));
for (const n of drawn) { const to = join(OUT, 'assets', n.startsWith('face-') ? 'Faces' : 'Objects'); mkdirSync(to, { recursive: true }); cpSync(join(UI, `assets/obj/${n}.webp`), join(to, `${n}.webp`)); }
mkdirSync(join(OUT, 'assets/Logos'), { recursive: true }); cpSync(join(UI, 'assets/logos/logo-128.png'), join(OUT, 'assets/Logos/logo-128.png'));
for (const [app, file] of [['patient', 'patient/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher'], ...['owner', 'reception', 'doctor', 'nurse'].map((a) => [a, `provider/android/app/src/main/res/mipmap-xxxhdpi/ic_${a}`])]) { mkdirSync(join(OUT, 'assets/App icons'), { recursive: true }); cpSync(join(HERE, `../app/apps/${file}.png`), join(OUT, `assets/App icons/${app}.png`)); }
cpSync(join(UI, 'assets/fonts'), join(OUT, 'fonts'), { recursive: true });
const css = looks(readdirSync(src('css')).sort().map((f) => readFileSync(src(`css/${f}`), 'utf8')).join('\n'));
// the large pictures take most of a minute, so they are kept until an object or a view changes
const stamp = createHash('sha256').update(readFileSync(join(HERE, 'pictures.py'))); for (const n of drawn) stamp.update(n).update(readFileSync(join(UI, `assets/obj/${n}.webp`)));
for (const f of readdirSync(join(BODY, 'views')).sort()) stamp.update(f).update(readFileSync(join(BODY, 'views', f)));
const kept = join(tmpdir(), `emd-pictures-${stamp.digest('hex').slice(0, 16)}`);
if (!existsSync(join(kept, 'pictures.json'))) execFileSync('uv', ['run', '--quiet', join(HERE, 'pictures.py'), kept], { stdio: ['ignore', 'ignore', 'inherit'] });
cpSync(kept, join(OUT, 'components'), { recursive: true });
const lies = JSON.parse(readFileSync(join(OUT, 'components/pictures.json'), 'utf8')); rmSync(join(OUT, 'components/pictures.json'));
// the body: the still pictures of the app, and one of a part that is out, which the app draws alive
const bodies = Object.fromEntries([[join(BODY, 'stills')], [join(HERE, 'body')]].flatMap(([dir]) => readdirSync(dir).filter((f) => f.endsWith('.webp')).sort().map((f) => [f.slice(0, -5).replace('_', '-'), join(dir, f)])));
for (const [n, from] of Object.entries(bodies)) cpSync(from, join(OUT, `components/body-${n}.webp`));
const sheet = (kind, sel, as = 'o') => { const { '': size, ...at } = lies[kind]; return `${sel}{background-image:url("${kind}.webp");background-size:${size}}\n${Object.entries(at).map(([n, xy]) => `.${as}-${n}{background-position:${xy}}`).join('\n')}`; };
write('components/bundle.css', `${css}\n/* our own objects: all in one picture, see pictures.py */\n${sheet('objects', '.e-obj')}\n${sheet('faces', '.e-obj.face')}\n${sheet('views', '.e-view b', 'v')}\n${Object.keys(bodies).map((n) => `:is(.e-body,.e-figure) > .b-${n}{background-image:url("body-${n}.webp")}`).join('')}\n`);

// A board can show a look that otherwise needs a hand: whatever stands in <div data-look="over"> looks as if the mouse were on it, "focus" and "down" likewise
function looks(s) {
  const as = (name, look) => [new RegExp(`:${name}(?![\\w-])`, 'g'), `:is(:${name}, [data-look="${look}"] *)`];
  for (const [from, to] of [as('active', 'down'), as('focus-visible', 'focus'), as('focus-within', 'focus'), as('focus', 'focus')]) s = s.replace(from, to);
  const at = s.indexOf('@media (hover: hover)'), end = s.indexOf('\n}', at), inside = s.slice(s.indexOf('{', at) + 1, end);
  return `${s.slice(0, end + 2)}\n${inside.replace(/:hover/g, ':is([data-look="over"] *)')}${s.slice(end + 2)}`;
}

// a name that has no drawing would show a question mark
const walk = (t, f) => { if (Array.isArray(t)) { f(t[1] || {}); t.slice(2).forEach((k) => walk(k, f)); } };
for (const [n, p] of Object.entries({ ...previews, ...pages })) walk(p.tree, (a) => { for (const k of ['icon', 'actionIcon', 'iconAfter']) if (a[k] && !icons[a[k]]) throw new Error(`${n}: no line icon ${a[k]}`); for (const k of ['obj', 'pic', 'ride', 'startPic', 'endPic']) if (a[k] && !drawn.includes(a[k])) throw new Error(`${n}: no object ${a[k]}`); });

// 5. types, a page and a live card for each part
write('components/index.d.ts', types());
for (const n of order) { write(`components/${n}/README.md`, guide(n)); write(`components/${n}/preview.html`, card(n)); }
for (const [n, p] of Object.entries(pages)) { write(`components/${n}/README.md`, pageGuide(n, p)); write(`components/${n}/preview.html`, card(n, p)); }
write('components/Cover/preview.html', readFileSync(join(HERE, 'cover.html'), 'utf8'));
write('README.md', readFileSync(join(HERE, 'BOOK.md'), 'utf8').replace('{{INDEX}}', index()));
// the other sections of the book, in the order of their numbers
const text = (f) => readFileSync(join(HERE, f), 'utf8');
[['which-part', whichPart()], ['look', text('book/look.md').replace('{{PAIRS}}', pairTable())], ['states', text('book/states.md')], ['templates', templates()], ['forms', text('book/forms.md')], ['computer', text('book/computer.md')], ['not-in-the-apps-yet', notYet()],
  ['neumorphism-ui', text('../docs/findings/neumorphism-ui.md')]].forEach(([name, words], i) => write(`book/${i + 1}-${name}.md`, words));
// the index goes to Claude Design last; its time is the time of this build
const at = new Date().toISOString().slice(0, 19) + 'Z', group = (name, tile) => ({ name, tile, order: [], files: {} });
write('design-system.json', JSON.stringify({ v: 3, layout: 'files', createdOnFiles: { v: 1, at: process.env.EMD_MADE || at }, title: TITLE, namespace: NS, libraries: [{ name: 'react', version: '18' }, { name: 'react-dom', version: '18' }], sections: {}, groups: ['Objects', 'Faces', 'App icons', 'Logos'], assetGroups: { Objects: group('Objects', 'm'), Faces: group('Faces', 'm'), 'App icons': group('App icons', 'l'), Logos: group('Logos', 'l') }, blobs: {}, docs: { readme: 'project/README.md', sections: [] }, lastChange: { by: 'Aman', at, via: 'Claude Code', note: process.env.EMD_NOTE || 'Built from design-system/ in the repo' } }, null, 1));
writeFileSync(`${OUT.replace(/\/$/, '')}-names.json`, JSON.stringify({ parts: order, objects, faces }));
console.log(`${order.length} parts, ${objects.length} objects, ${faces.length} faces in ${OUT}`);

function sources() { return ['frame', 'actions', 'lists', 'numbers', 'moments', 'choose', 'care', 'desk', 'core'].map((f) => readFileSync(src(`${f}.jsx`), 'utf8')).join('\n'); }
// what a part takes, read from its own first line, and what it is for, from the line above it
export function api() {
  const text = sources(), out = {}, re = /\/\*\*\s([\s\S]*?)\s\*\/\nexport (?:function|const) (\w+)|export function (\w+)/g;
  for (const m of text.matchAll(re)) {
    const own = m[2] || m[3], n = { Ic: 'Icon' }[own] || own; if (!groupOf[n]) continue;
    const sig = new RegExp(`function ${own}\\(\\{([\\s\\S]*?)\\}\\)`).exec(text);
    out[n] = { doc: m[1] || '', props: sig ? sig[1].replace(/\s+/g, ' ').split(/,(?![^()[\]]*[)\]])/).map((x) => x.trim()).filter((x) => x && !x.startsWith('...')).map((x) => x.split(/\s*=\s*/)).map(([name, or]) => ({ name: name.split(':')[0].trim(), or })) : [] };
  }
  return out;
}
function typeOf(n) {
  if (n === 'children' || ['lead', 'leading', 'over', 'under', 'hero'].includes(n)) return 'React.ReactNode';
  if (/^(small|big|wide|red|off|press|pad|choice|acts|opens|danger|picked|many|news|dark|end|center|first|sunk|dome|on|total|strong|plain|raised|flat|low|bad|middle|quiet|open|slide|tight|readOnly|secret|nameHidden|wrong|looking|onSlab|large|head|close|bar|square|inline|mine|clear)$/.test(n)) return 'boolean';
  if (/^(size|value|min|max|lo|hi|share|at|of|columns|flex|width|height|goal|step|steps|rows|lines|length|top|from|days)$/.test(n)) return 'number | string';
  if (n === 'onClick') return '() => void';
  return { kind: "'primary' | 'secondary' | 'quiet' | 'danger' | 'raised' | 'flat' | 'solid' | 'end' | 'done' | 'news' | 'failed'", tone: "'warn' | 'bad' | 'act' | 'muted' | 'done' | 'late' | 'watch' | 'todo' | 'violet' | 'red'", state: "'done' | 'now' | 'todo' | 'taken' | 'free' | 'cleaning' | 'held' | 'leaving' | 'bad' | 'going' | 'failed'", sort: "'can' | 'up' | 'down'" }[n] || 'string';
}
function types() { const a = api(); return `import * as React from 'react';\n${order.map((n) => `/** ${a[n]?.doc || ''} */\nexport interface ${n}Props {\n${(a[n]?.props || []).map((p) => `  ${p.name}?: ${typeOf(p.name)};`).join('\n')}\n}\nexport declare const ${n}: React.FC<${n}Props>;`).join('\n')}\n`; }
function index() { const a = api(), by = {}; for (const n of order) (by[groupOf[n]] ??= []).push(n); return Object.entries(by).map(([g, list]) => `### ${g}\n\n${list.map((n) => `- \`EMD.${n}\`: ${a[n]?.doc || `Stands inside ${inside[n]}.`}`).join('\n')}`).join('\n\n'); }
// a tree of previews.mjs as markup for a canvas, and as JSX, both without the place that the card gives it
function inner(t) { return t[0] === 'div' ? t.slice(2).flatMap(inner) : [t]; }
function bare(t) { if (typeof t === 'string') return t; const { style, className, ...p } = t[1] || {}; return [t[0], p, ...t.slice(2).map(bare)]; }
function jsx(t, pad = '') {
  if (typeof t === 'string') return pad + t;
  const [n, p, ...kids] = t, name = groupOf[n] ? `${NS}.${n}` : n;
  const attrs = Object.entries(p || {}).filter(([k]) => k !== 'style' && k !== 'className').map(([k, v]) => (v === true ? ` ${k}` : typeof v === 'string' ? ` ${k}="${v}"` : ` ${k}={${JSON.stringify(v)}}`)).join('');
  return kids.length ? `${pad}<${name}${attrs}>\n${kids.map((k) => jsx(k, `${pad}  `)).join('\n')}\n${pad}</${name}>` : `${pad}<${name}${attrs} />`;
}
// when to take a part and when not, from guide.mjs
function when(n) {
  const g = guides[n], yet = soon[n] && `**Not in the apps yet:** ${soon[n]}.`;
  if (!g) return [`Stands only in ${/ /.test(inside[n]) ? inside[n] : `\`${inside[n]}\``}: see there when to use it.`, yet].filter(Boolean).join('\n\n');
  const other = Object.entries(g.not);
  return [`**To ${g.need[0].toLowerCase()}${g.need.slice(1)}.** ${g.use}`, other.length ? `| Not for | Then |\n|---|---|\n${other.map(([a, b]) => `| ${a} | ${b} |`).join('\n')}` : '', g.reach && `**Keyboard and screen reader.** ${g.reach}`, yet].filter(Boolean).join('\n\n');
}
function whichPart() {
  const by = {}; for (const n of order) if (guides[n]) (by[groupOf[n]] ??= []).push(n);
  return ['# Which part', 'Look for what somebody wants to do. The page of each part says what to take instead when it does not fit.', ...Object.entries(by).map(([g, list]) => `## ${g}\n\n| To | Take | When |\n|---|---|---|\n${list.map((n) => `| ${guides[n].need} | \`${n}\`${soon[n] ? ' *' : ''} | ${guides[n].use} |`).join('\n')}`), '\\* Something of it is not in the apps yet, see "Not in the apps yet".'].join('\n\n') + '\n';
}
function templates() {
  const one = (name) => Object.entries(pages).filter(([, p]) => p.group === name).map(([n, p]) => `### ${n}\n\n${p.note}\n\nIn the apps: ${p.apps}.\n\n${p.marks.map(([, a, b], i) => `${i + 1}. **${a}.** ${b}`).join('\n')}`).join('\n\n');
  return `# Page templates\n\nThe pages of the five apps follow these. The cards of the same names show them with their numbers, and their pages hold them as markup, ready for a canvas. If a page fits none of them, think again before drawing a new kind.\n\n## Phone\n\n${one('Templates, phone')}\n\n## Computer\n\n${one('Templates, computer')}\n`;
}
function notYet() { return `# Not in the apps yet\n\nDesigned here, to be looked at first. Everything else in this system is in the apps.\n\n| Part | What is new |\n|---|---|\n${Object.entries(soon).map(([n, words]) => `| \`${n}\` | ${words} |`).join('\n')}\n\n${soonAll.map((w) => `- ${w}`).join('\n')}\n`; }
function pairTable() { return `| Pair | Light | Dark | Least |\n|---|---|---|---|\n${pairs.map(([a, b, least, words]) => `| ${words}: \`${a}\` on \`${b}\` | ${contrast(tone(a, 'light'), tone(b, 'light')).toFixed(1)} | ${contrast(tone(a, 'dark'), tone(b, 'dark')).toFixed(1)} | ${least} |`).join('\n')}`; }
function guide(n) {
  const a = api()[n], parts = inner(previews[n].tree);
  const rows = (a?.props || []).filter((p) => p.name !== 'children').map((p) => `| \`${p.name}\` | ${typeOf(p.name).replace(/\|/g, 'or')} | ${p.or || ''} |`);
  return [a?.doc || n, notes[n], when(n), '## On a canvas', '```html\n' + parts.map((t) => markup(bare(t), PARTS)).join('\n') + '\n```', '## In React', '```jsx\n' + parts.map((t) => jsx(t)).join('\n') + '\n```', rows.length ? `## Props\n\n| Name | Takes | If left out |\n|---|---|---|\n${rows.join('\n')}` : ''].filter(Boolean).join('\n\n') + '\n';
}
// a card draws its tree with the parts of the bundle; one with marks gets a number at each thing it points at
function card(n, { group = groupOf[n], height, width, tree, marks } = previews[n]) {
  const js = (v) => JSON.stringify(v).replace(/</g, '\\u003c');
  return `<!-- @dsCard group="${group}" height=${height}${width ? ` width=${width}` : ''}${pages[n] ? ' page' : ''} -->
<div id="root"></div>
<script>
(function(){var E=${NS},h=React.createElement;function make(t,i){if(!Array.isArray(t))return t;return h.apply(null,[E[t[0]]||t[0],Object.assign({key:i},t[1])].concat(t.slice(2).map(make)))}
ReactDOM.createRoot(document.getElementById('root')).render(h('div',{style:{padding:${marks ? "'24px 24px 24px'" : 20},background:'var(--bg)',color:'var(--fg)',font:"500 16px/1.4 var(--font-sans)"}},make(${js(tree)})));${marks ? `\n(${mark})(${js(marks)});` : ''}})();
</script>
`;
}
// Runs in the card: a numbered dot on each thing, and beside a phone or under a computer what goes there
function mark(marks) {
  const root = document.getElementById('root'), draw = () => {
    const box = root.firstElementChild, shown = box && box.firstElementChild; if (!shown || !box.querySelector(marks[0][0])) return requestAnimationFrame(draw);
    box.querySelectorAll('[data-mark]').forEach((e) => e.remove());
    const at = shown.getBoundingClientRect(), own = box.getBoundingClientRect(), beside = at.width < 500, dot = 'display:grid;place-items:center;flex:none;width:26px;height:26px;border-radius:50%;background:var(--fg);color:var(--bg);font:700 14px/1 var(--font-sans)';
    box.style.position = 'relative'; if (beside) shown.style.marginLeft = '40px';
    const put = (css, html) => { const e = document.createElement('div'); e.dataset.mark = ''; e.style.cssText = css; e.innerHTML = html; box.append(e); return e; };
    const under = beside ? null : put('display:grid;grid-template-columns:repeat(' + (at.width > 1500 ? 4 : 3) + ',1fr);gap:16px 24px;padding-top:24px', '');
    let low = 0;
    marks.forEach(([find, name, words, corner], i) => {
      const e = box.querySelector(find), r = e.getBoundingClientRect(), mid = Math.min(Math.max(r.top, at.top) + Math.min(r.height, at.bottom - Math.max(r.top, at.top)) / 2, at.bottom - 24) - own.top, text = '<b style="display:block;font-weight:700">' + name + '</b><span style="font-size:14px;color:var(--muted)">' + words + '</span>';
      if (beside) {
        put('position:absolute;left:24px;top:' + (mid - 13) + 'px;' + dot, i + 1);
        const t = put('position:absolute;left:488px;width:360px;display:flex;gap:12px;', '<span style="' + dot + '">' + (i + 1) + '</span><span>' + text + '</span>'), top = Math.max(low, mid - 13);
        t.style.top = top + 'px'; low = top + t.offsetHeight + 16;
      } else {
        put('position:absolute;z-index:99;left:' + Math.max(2, r.left - own.left - (corner ? 14 : 30)) + 'px;top:' + (r.top - own.top + (corner ? -14 : Math.min(r.height, 56) / 2 - 13)) + 'px;' + dot, i + 1);
        under.insertAdjacentHTML('beforeend', '<div style="display:flex;gap:12px"><span style="' + dot + '">' + (i + 1) + '</span><span>' + text + '</span></div>');
      }
    });
  };
  draw(); document.fonts && document.fonts.ready.then(draw);
}
// what a page of the system says in words: when, what goes where, and the same as markup for a canvas
function pageGuide(n, { note, apps, marks, tree }) {
  const has = (t) => Array.isArray(t) && (['Screen', 'Wide'].includes(t[0]) ? [t] : t.slice(2).flatMap(has)), found = marks ? has(tree) : [];
  return [note, ...(apps ? [`Stands in the apps as: ${apps}.`] : []), ...(marks ? ['## What goes where', marks.map(([, name, words], i) => `${i + 1}. **${name}.** ${words}`).join('\n'), '## On a canvas', '```html\n' + found.map((t) => markup(t, PARTS)).join('\n') + '\n```'] : [])].join('\n\n') + '\n';
}

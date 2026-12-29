// Makes the design system for Claude Design out of src/. Run: node design-system/build.mjs [out]
// Needs bun (bundler). Pictures, letters and icon names come from app/packages/emd_ui: nothing is kept twice.
import { execFileSync } from 'node:child_process';
import { cpSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync, existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import * as tokens from './tokens.mjs';
import { previews, notes, groupOf } from './previews.mjs';
import { markup } from './tree.mjs';

const HERE = dirname(fileURLToPath(import.meta.url)), UI = join(HERE, '../app/packages/emd_ui'), OUT = process.argv[2] || join(HERE, 'build'), NS = 'EMD', PARTS = new Set(Object.keys(groupOf)), TITLE = 'EaseMyDisease soft look';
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
const css = readdirSync(src('css')).sort().map((f) => readFileSync(src(`css/${f}`), 'utf8')).join('\n');
execFileSync('uv', ['run', '--quiet', join(HERE, 'pictures.py'), join(OUT, 'components')], { stdio: ['ignore', 'ignore', 'inherit'] });
const lies = JSON.parse(readFileSync(join(OUT, 'components/pictures.json'), 'utf8')); rmSync(join(OUT, 'components/pictures.json'));
const sheet = (kind, sel) => { const { '': size, ...at } = lies[kind]; return `${sel}{background-image:url("${kind}.webp");background-size:${size}}\n${Object.entries(at).map(([n, xy]) => `.o-${n}{background-position:${xy}}`).join('\n')}`; };
write('components/bundle.css', `${css}\n/* our own objects: all in one picture, see pictures.py */\n${sheet('objects', '.e-obj')}\n${sheet('faces', '.e-obj.face')}\n`);

// a name that has no drawing would show a question mark
const walk = (t, f) => { if (Array.isArray(t)) { f(t[1] || {}); t.slice(2).forEach((k) => walk(k, f)); } };
for (const [n, p] of Object.entries(previews)) walk(p.tree, (a) => { for (const k of ['icon', 'actionIcon', 'iconAfter']) if (a[k] && !icons[a[k]]) throw new Error(`${n}: no line icon ${a[k]}`); for (const k of ['obj', 'pic', 'ride', 'startPic', 'endPic']) if (a[k] && !drawn.includes(a[k])) throw new Error(`${n}: no object ${a[k]}`); });

// 5. types, a page and a live card for each part
write('components/index.d.ts', types());
for (const n of order) { write(`components/${n}/README.md`, guide(n)); write(`components/${n}/preview.html`, card(n)); }
write('components/Cover/preview.html', readFileSync(join(HERE, 'cover.html'), 'utf8'));
write('README.md', readFileSync(join(HERE, 'BOOK.md'), 'utf8').replace('{{INDEX}}', index()));
// the index goes to Claude Design last; its time is the time of this build
const at = new Date().toISOString().slice(0, 19) + 'Z', group = (name, tile) => ({ name, tile, order: [], files: {} });
write('design-system.json', JSON.stringify({ v: 3, layout: 'files', createdOnFiles: { v: 1, at: process.env.EMD_MADE || at }, title: TITLE, namespace: NS, libraries: [{ name: 'react', version: '18' }, { name: 'react-dom', version: '18' }], sections: {}, groups: ['Objects', 'Faces', 'App icons', 'Logos'], assetGroups: { Objects: group('Objects', 'm'), Faces: group('Faces', 'm'), 'App icons': group('App icons', 'l'), Logos: group('Logos', 'l') }, blobs: {}, docs: { readme: 'project/README.md', sections: [] }, lastChange: { by: 'Aman', at, via: 'Claude Code', note: process.env.EMD_NOTE || 'Built from design-system/ in the repo' } }, null, 1));
writeFileSync(`${OUT.replace(/\/$/, '')}-names.json`, JSON.stringify({ parts: order, objects, faces }));
console.log(`${order.length} parts, ${objects.length} objects, ${faces.length} faces in ${OUT}`);

function sources() { return ['frame', 'actions', 'lists', 'numbers', 'moments', 'choose', 'care', 'core'].map((f) => readFileSync(src(`${f}.jsx`), 'utf8')).join('\n'); }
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
  if (/^(small|big|wide|red|off|press|pad|choice|acts|opens|danger|picked|many|news|dark|end|center|first|sunk|dome|on|total|strong|plain|raised|flat|low|bad|middle|quiet|open|slide|tight|readOnly|secret|nameHidden|wrong|looking|onSlab|large|head|close|bar|square|inline|mine)$/.test(n)) return 'boolean';
  if (/^(size|value|min|max|lo|hi|share|at|of|columns|flex|width|height|goal|step|steps|rows|lines|length|top)$/.test(n)) return 'number | string';
  if (n === 'onClick') return '() => void';
  return { kind: "'primary' | 'secondary' | 'quiet' | 'danger' | 'raised' | 'flat' | 'solid' | 'end' | 'done' | 'news' | 'failed'", tone: "'warn' | 'bad' | 'act' | 'muted' | 'done' | 'late' | 'watch' | 'todo' | 'violet' | 'red'", state: "'done' | 'now' | 'todo' | 'taken' | 'free' | 'cleaning' | 'held' | 'leaving' | 'bad'" }[n] || 'string';
}
function types() { const a = api(); return `import * as React from 'react';\n${order.map((n) => `/** ${a[n]?.doc || ''} */\nexport interface ${n}Props {\n${(a[n]?.props || []).map((p) => `  ${p.name}?: ${typeOf(p.name)};`).join('\n')}\n}\nexport declare const ${n}: React.FC<${n}Props>;`).join('\n')}\n`; }
function index() { const a = api(), by = {}; for (const n of order) (by[groupOf[n]] ??= []).push(n); return Object.entries(by).map(([g, list]) => `### ${g}\n\n${list.map((n) => `- \`EMD.${n}\`: ${a[n]?.doc || ''}`).join('\n')}`).join('\n\n'); }
// a tree of previews.mjs as markup for a canvas, and as JSX, both without the place that the card gives it
function inner(t) { return t[0] === 'div' ? t.slice(2).flatMap(inner) : [t]; }
function bare(t) { if (typeof t === 'string') return t; const { style, className, ...p } = t[1] || {}; return [t[0], p, ...t.slice(2).map(bare)]; }
function jsx(t, pad = '') {
  if (typeof t === 'string') return pad + t;
  const [n, p, ...kids] = t, name = groupOf[n] ? `${NS}.${n}` : n;
  const attrs = Object.entries(p || {}).filter(([k]) => k !== 'style' && k !== 'className').map(([k, v]) => (v === true ? ` ${k}` : typeof v === 'string' ? ` ${k}="${v}"` : ` ${k}={${JSON.stringify(v)}}`)).join('');
  return kids.length ? `${pad}<${name}${attrs}>\n${kids.map((k) => jsx(k, `${pad}  `)).join('\n')}\n${pad}</${name}>` : `${pad}<${name}${attrs} />`;
}
function guide(n) {
  const a = api()[n], parts = inner(previews[n].tree);
  const rows = (a?.props || []).filter((p) => p.name !== 'children').map((p) => `| \`${p.name}\` | ${typeOf(p.name).replace(/\|/g, 'or')} | ${p.or || ''} |`);
  return [a?.doc || n, notes[n], '## On a canvas', '```html\n' + parts.map((t) => markup(bare(t), PARTS)).join('\n') + '\n```', '## In React', '```jsx\n' + parts.map((t) => jsx(t)).join('\n') + '\n```', rows.length ? `## Props\n\n| Name | Takes | If left out |\n|---|---|---|\n${rows.join('\n')}` : ''].filter(Boolean).join('\n\n') + '\n';
}
function card(n) {
  const { height, width, tree } = previews[n];
  return `<!-- @dsCard group="${groupOf[n]}" height=${height}${width ? ` width=${width}` : ''} -->
<div id="root"></div>
<script>
(function(){var E=${NS},h=React.createElement;function make(t,i){if(!Array.isArray(t))return t;return h.apply(null,[E[t[0]]||t[0],Object.assign({key:i},t[1])].concat(t.slice(2).map(make)))}
ReactDOM.createRoot(document.getElementById('root')).render(h('div',{style:{padding:20,background:'var(--bg)',color:'var(--fg)',font:"500 16px/1.4 var(--font-sans)"}},make(${JSON.stringify(tree).replace(/</g, '\\u003c')})));})();
</script>
`;
}

// Are the colours of Claude Design still those of the app, can they be read, and does every part say when to use it? node design-system/check.mjs
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { guides, inside, soon } from './guide.mjs';
import { contrast, pairs, tone } from './pages.mjs';
import { groupOf } from './previews.mjs';
import { color } from './tokens.mjs';

const TOKENS = join(dirname(fileURLToPath(import.meta.url)), '../app/packages/emd_ui/lib/src/tokens');
const dart = readFileSync(join(TOKENS, 'colors.dart'), 'utf8');
const camel = (name) => name.replace(/-(\w)/g, (_, c) => c.toUpperCase());

/** '#rrggbb' or 'rgba(r, g, b, a)' as [r, g, b, a], a from 0 to 255. */
const ofCss = (v) => (v[0] === '#' ? [1, 3, 5].map((i) => parseInt(v.slice(i, i + 2), 16)).concat(255) : v.match(/[\d.]+/g).map((n, i) => (i < 3 ? +n : Math.round(+n * 255))));
/** 'AARRGGBB' in the same shape. */
const ofDart = (v) => [2, 4, 6, 0].map((i) => parseInt(v.slice(i, i + 2), 16));

/** Every look of the app is a block of `name: Color(0x...)` lines: the first is light, the second dark. */
const looks = [];
for (const [, name, value] of dart.matchAll(/^\s+(\w+): Color\(0x(\w{8})\),/gm)) {
  if (name === 'bg') looks.push({});
  looks.at(-1)[name] = ofDart(value);
}

const wrong = [];
for (const [i, look] of ['light', 'dark'].entries()) {
  for (const t of color.tokens) {
    const here = ofCss(typeof t.value === 'string' ? t.value : t.value[look]), there = looks[i]?.[camel(t.name)];
    // the clear part of a colour is a percentage here and one of 256 steps in the app
    if (there && here.some((n, k) => Math.abs(n - there[k]) > (k === 3 ? 1 : 0))) wrong.push(`${t.name}, ${look}: ${here} here, ${there} in the app`);
  }
  for (const name of Object.keys(looks[i] ?? {})) if (!color.tokens.some((t) => camel(t.name) === name)) wrong.push(`${name}, ${look}: not in tokens.mjs`);
}
if (looks.length < 2) wrong.push('colors.dart is written in another way now: this check has to learn it');
for (const [a, b, least, words] of pairs) for (const look of ['light', 'dark']) { const k = contrast(tone(a, look), tone(b, look)); if (k < least) wrong.push(`${words}, ${look}: ${a} on ${b} has ${k.toFixed(2)}, needs ${least}`); }
const parts = Object.keys(groupOf), told = [...Object.keys(guides), ...Object.keys(inside)];
for (const n of parts) if (!told.includes(n)) wrong.push(`${n}: guide.mjs does not say when to use it`);
for (const n of [...told, ...Object.keys(soon)]) if (!parts.includes(n)) wrong.push(`${n}: in guide.mjs, but there is no such part`);
console.log(wrong.length ? wrong.join('\n') : `fine: ${color.tokens.length} colours, light and dark, are those of the app, ${pairs.length} pairs can be read, ${parts.length} parts say when to use them`);
process.exit(wrong.length ? 1 : 0);

// Turns what the app says about a screen (app/packages/emd_test/lib/src/to_design.dart) into a small tree: [part or tag, props, ...inside].
const GAP = { 8: 'gap-s', 16: 'gap', 24: 'gap-slab', 32: 'gap-group' };
const TAG = { hero: 'p', page: 'h1', title: 'h2', head: 'h3' };
// parts that look different when they can be pressed: without a place to go they still have to look so
const PRESS = new Set(['Row', 'Dial', 'Ring', 'Line']);
const LEADS = new Set(['Section', 'Link', 'Under', 'Button', 'Key', 'KeyItem', 'SosDome', 'Slab', 'Row', 'Note', 'StateLine', 'Dial', 'Ring', 'Tab', 'Head', 'WideHead', 'Line', 'Place', 'Pill', 'Picker', 'Search', 'MenuItem', 'Empty', 'Failed', 'NoPermission']);
const PROSE = { head: 'h2', part: 'h3', words: 'p', quote: 'blockquote' };
const WORDS = new Set(['p', 'h1', 'h2', 'h3']);
const middle = (cls) => (cls.split(' ').includes('center') ? cls : `${cls} center`);
const stack = (s) => s?.display === 'flex' && s.flexDirection === 'column';
const plain = (s) => stack(s) && s.alignItems === 'stretch' && !s.justifyContent && !s.gap;

/** where(tap) says which board a press leads to, or nothing. */
export function trees(nodes, where = () => undefined) {
  let night = false;
  const all = (list, ctx) => (list || []).flatMap((n) => one(n, ctx));
  const keep = (t, n) => { if (n.r) Object.defineProperty(t, 'place', { value: n.r, enumerable: false }); return t; };
  // ctx.flat: what is in here stands one under the other as wide as its place, so a plain column in it is not needed
  function one(n, ctx = {}) {
    const flat = { flat: true };
    switch (n.c) {
      case 'none': return [];
      case 'all': return all(n.k, flat);
      case 'night': night = true; return all(n.k, ctx);
      case 'gap': return [['div', { className: GAP[n.p.size] || 'gap' }]];
      case 'p': return [keep(words(n), n)];
      case 'prose': return n.p.points?.length ? [['ul', {}, ...n.p.points.map((t) => ['li', {}, t])]] : [[PROSE[n.p.kind], {}, n.p.words]];
      case 'body': return body(all(n.k, {}));
      case 'PaneFoot': return [['div', { style: { display: 'grid', gap: 12, marginTop: 'auto', paddingTop: 24 } }, ...all(n.k)]];
      case 'div': return box(n, ctx);
    }
    const { tap, ...p } = n.p || {}, props = {};
    for (const [k, v] of Object.entries(p)) props[k] = v === 'false' ? false : Array.isArray(v) ? all(v, {}) : typeof v === 'string' ? v.replace(/\u200b/g, '') : v;
    if (props.subTone && !props.sub && !props.fact) delete props.subTone;
    if (tap != null && LEADS.has(n.c)) { const to = where(tap); if (to) props.href = to; else if (PRESS.has(n.c)) props.press = true; }
    if (n.c === 'Search' && props.href) delete props.opens;
    const inside = all(n.k, ['Page', 'Slab', 'Sheet', 'Pane', 'More', 'Foot', 'Who', 'Moment'].includes(n.c) ? flat : {});
    if (n.c === 'TabBar' && props.sunk) return [];
    if (n.c === 'Row') return [keep(row(props, inside), n)];
    if (n.c === 'Moment' && props.hero) return [keep(moment(props, inside), n)];
    return [keep([n.c, props, ...inside], n)];
  }
  // A row with something of its own in front or under its words is written out: it has no part for that
  function row({ lead, under, ...p }, end) {
    if (lead?.length === 1 && lead[0][0] === 'Avatar') { const { pic, initials, icon, size } = lead[0][1]; Object.assign(p, pic ? { pic } : icon ? { avatar: icon } : { initials }, size ? { picSize: size } : {}); lead = null; }
    if (!lead?.length && !under?.length) return ['Row', p, ...end];
    const press = p.href || p.press, front = lead?.length ? lead : p.day ? [['Leaf', { day: p.day, month: p.month }]] : p.pic || p.initials ? [['Avatar', { ...(p.pic ? { pic: p.pic } : { initials: p.initials }), ...(p.picSize ? { size: p.picSize } : {}) }]] : p.avatar ? [['Avatar', { icon: p.avatar }]] : p.obj ? [['Obj', { name: p.obj }]] : p.icon ? [['span', { className: 'icon' }, ['Icon', { name: p.icon }]]] : [];
    const span = (cls, ...k) => ['span', { className: cls }, ...k], cls = (...c) => c.filter(Boolean).join(' ');
    const right = [
      ...(p.value != null ? [span(cls('v', p.valueTone), p.value, ...(p.unit ? [['small', {}, ` ${p.unit}`]] : []), ...(p.valueSub ? [['br', {}], ['small', {}, p.valueSub]] : []))] : []),
      ...(p.when ? [span('w', p.when)] : []), ...end,
      ...((p.opens ?? (press && !end.length && p.picked == null && !p.acts)) ? [['Icon', { name: 'chevron-right', size: 14 }]] : []),
    ];
    return [press ? 'a' : 'div', { className: cls(press && 'e-tap', 'e-row', press && 'press', p.danger && 'danger', p.news != null && (p.news ? 'news' : 'seen')), ...(p.href ? { href: p.href } : {}) },
      ...front, span('m', span('t', p.title), ...(p.fact ? [span(cls('f', p.subTone), p.fact)] : []), ...(p.sub ? [span(cls('s', !p.fact && p.subTone), p.sub)] : []), ...(under || [])), ...(right.length ? [span('r', ...right)] : [])];
  }
  function moment({ hero, title, words, small }, more) {
    return ['div', { className: small ? 'e-moment sm' : 'e-moment' }, ...hero, ['h2', {}, title], ...(words ? [['p', {}, words]] : []), ...(more.length ? [['div', { className: 'more' }, ...more]] : [])];
  }
  function words(n) {
    const { type, tone, strong, center, num, lang } = n.p, cls = [type, tone, strong && 'strong', center && 'center', num && 'num'].filter(Boolean).join(' ');
    const kids = n.parts ? n.parts.map((q) => (q.strong || q.tone ? [q.strong ? 'b' : 'span', q.tone ? { className: q.tone } : {}, q.x] : q.x)) : [n.x];
    return [TAG[type] || 'p', { className: cls, ...(lang ? { lang } : {}) }, ...kids];
  }
  function box(n, ctx) {
    const s = { ...n.s };
    if (s.maxWidth && !s.width) s.width = '100%';
    if (plain(s)) { const kids = all(n.k, { flat: true }); return ctx.flat || kids.length === 1 ? kids : [keep(['div', {}, ...kids], n)]; }
    let kids = all(n.k, {});
    if (!kids.length && !s.width && !s.height) return [];
    // a centred column: words are centred by themselves, and a part as wide as the column needs no centring
    if (stack(s) && s.alignItems === 'center' && n.r) {
      kids = kids.map((k) => (WORDS.has(k[0]) && k[1].className ? keep([k[0], { ...k[1], className: middle(k[1].className) }, ...k.slice(2)], { r: k.place }) : k));
      if (kids.every((k) => WORDS.has(k[0]) || !k.place || Math.abs(k.place[2] - n.r[2]) < 1)) { s.alignItems = 'stretch'; if (plain(s)) return ctx.flat || kids.length === 1 ? kids : [keep(['div', {}, ...kids], n)]; }
    }
    // a button that fills its share of a line
    if (s.flex && kids.length === 1 && kids[0][0] === 'Button' && n.r && Math.abs(kids[0].place?.[2] - n.r[2]) < 1) s.display = 'grid';
    // one flexible place that holds one box is that box
    if (s.flex && kids.length === 1 && !Object.keys(kids[0][1]).some((k) => k !== 'style') && kids[0][0] === 'div') { const [t, p, ...rest] = kids[0]; return [keep([t, { ...p, style: { ...p.style, ...s } }, ...rest], n)]; }
    if (s.display === 'flex' && !s.flexDirection && kids.length === 1 && ctx.flat && s.justifyContent === 'center' && ['Dial', 'Rings', 'Keys', 'Moment', 'Way', 'Who', 'Dish'].includes(kids[0][0])) return kids;
    return [keep(['div', { style: s }, ...kids], n)];
  }
  // the columns of a computer page fill it by themselves
  function body(kids) {
    const only = kids.length === 1 && kids[0][0] === 'div' && kids[0].length === 3 ? kids[0][2] : kids[0];
    return kids.length === 1 && only[0] === 'Panes' ? [only] : [['div', { style: { flex: '1 0 auto', display: 'flex', flexDirection: 'column' } }, ...grow(kids)]];
  }
  // the one thing on a page that is not a column fills it
  function grow(kids) { return kids.map((k, i) => (k[0] === 'div' && k[1].style && i === 0 ? [k[0], { ...k[1], style: { ...k[1].style, flex: '1 0 auto' } }, ...k.slice(2)] : k)); }
  // The staff apps put every screen in a middle column of at most 640. What that column holds, if this box holds nothing else
  function middleOf(t) {
    if (t[0] !== 'div' || Object.keys(t[1]).some((k) => k !== 'style')) return undefined;
    if (t[1].style?.maxWidth === '640px') return t.slice(2);
    return t.length === 3 && typeof t[2] !== 'string' ? middleOf(t[2]) : undefined;
  }
  // on a computer: the bar at the side, and the rest. On a phone the column is the screen itself
  function frame(kids) {
    const [only] = kids, [rail, main] = only?.[0] === 'div' ? only.slice(2) : [];
    if (kids.length !== 1 || !rail) return kids;
    if (rail[0] === 'Rail' && main?.[0] === 'div') { const mid = middleOf(main); return [['Wide', {}, rail, ['WideMain', {}, ...(mid ? [['div', { className: 'e-column' }, ...mid]] : main.slice(2))]]]; }
    const below = only.length === 3 && rail[0] === 'div' ? rail.slice(2) : [];
    return middleOf(only) || (below.some((k) => k[0] === 'TabBar') ? below.flatMap((k) => middleOf(k) || [k]) : kids);
  }
  const out = frame(all(nodes, {}));
  // a screen that is always dark, such as a camera
  Object.defineProperty(out, 'night', { value: night, enumerable: false });
  return out;
}

const kebab = (k) => k.replace(/[A-Z]/g, (x) => `-${x.toLowerCase()}`);
const safe = (v) => String(v).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/\{\{/g, '{ {');
// a value that the board itself gives, such as {{ dark }}, stays as it is
const attr = (v) => (/^\{\{ \w+ \}\}$/.test(v) ? v : safe(v).replace(/"/g, '&quot;'));
const css = (s) => Object.entries(s).map(([k, v]) => `${kebab(k)}: ${typeof v === 'number' && k !== 'flex' ? `${v}px` : v}`).join('; ');
/** A tree as markup for a canvas. parts: the names that are parts of the system. */
export function markup(t, parts, pad = '') {
  if (typeof t === 'string') return pad + safe(t);
  const [n, p, ...kids] = t, part = parts.has(n), tag = part ? 'x-import' : n;
  const given = Object.entries(p || {}).filter(([, v]) => v != null).map(([k, v]) => (k === 'style' ? ` style="${attr(css(v))}"` : k === 'className' ? ` class="${v}"` : typeof v === 'boolean' ? ` ${kebab(k)}="{{ ${v} }}"` : ` ${kebab(k)}="${attr(v)}"`)).join('');
  const open = `${pad}<${tag}${part ? ` component-from-global-scope="EMD.${n}"` : ''}${given}>`;
  if (!kids.length) return `${open}</${tag}>`;
  // words stay on one line: a break between two pieces would be a space
  if (kids.some((k) => typeof k === 'string')) return `${open}${kids.map((k) => markup(k, parts)).join('')}</${tag}>`;
  return `${open}\n${kids.map((k) => markup(k, parts, `${pad}  `)).join('\n')}\n${pad}</${tag}>`;
}

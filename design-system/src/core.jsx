// What every part uses. React comes from the page.
import { glyphs } from './glyphs.js';
const R = window.React;
export const h = R.createElement, Fragment = R.Fragment;
export const { useState, useEffect, useLayoutEffect, useRef, useContext, createContext, useId } = R;

export const cx = (...names) => names.filter(Boolean).join(' ');
export const px = (v) => (v == null || v === '' ? undefined : typeof v === 'number' || /^[\d.]+$/.test(v) ? `${v}px` : v);
// a yes that comes from markup: true, "true", "" (the bare word)
export const yes = (v) => v === true || v === 'true' || v === '';
// lists may be written as words in markup: parts="done done todo", series="164 160 158"
export const list = (v) => (v == null || v === '' ? [] : Array.isArray(v) ? v : String(v).trim().split(/[\s,]+/));
export const nums = (v) => list(v).map((x) => (x === '-' || x === 'null' || x == null ? null : Number(x)));
export const num = (v, or) => (v == null || v === '' ? or : Number(v));

// follows the prop, and answers a press in between
export function useLive(prop) {
  const [v, set] = useState(prop);
  useEffect(() => set(prop), [prop]);
  return [v, set];
}
// one of several: the group remembers which child is chosen
const Choice = createContext(null);
export function OneOf({ children }) {
  const [at, pick] = useState(null);
  return <Choice.Provider value={{ at, pick }}>{children}</Choice.Provider>;
}
export function useChosen(on, many) {
  const id = useId(), group = useContext(Choice), [own, setOwn] = useLive(yes(on));
  if (!group || many) return [own, () => setOwn(!own)];
  return [group.at == null ? yes(on) : group.at === id, () => group.pick(id)];
}

// Whatever is pressed. With href it is a link: on a canvas it goes to that screen in Play.
export function Tap({ href, onClick, className, children, say, off, style, ...rest }) {
  const all = { className: cx(className, 'e-tap'), onClick, 'aria-label': say, style, ...rest };
  return href && !yes(off) ? <a {...all} href={href}>{children}</a> : <button type="button" disabled={yes(off)} {...all}>{children}</button>;
}

// Escape puts a tip away until the mouse or the focus has left
const back = (e) => e.currentTarget.removeAttribute('data-hush');
export const hush = { onPointerLeave: back, onBlur: back };
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') document.querySelectorAll(':is(.e-key, .e-tip-on):is(:hover, :focus)').forEach((x) => x.setAttribute('data-hush', '')); });

/** A line icon, by name. */
export function Ic({ name, size, on, tone, style }) {
  const g = glyphs[name] || glyphs['question-circle'];
  return <i aria-hidden="true" className={cx('e-ic', on && 'on', tone)} data-l={String.fromCodePoint(g[0])} data-f={g[1] ? String.fromCodePoint(g[1]) : ''} style={size ? { fontSize: px(size), ...style } : style} />;
}
/** One of our own 3D objects, by name. */
export function Obj({ name, size, say, style }) {
  const s = px(size);
  return <span role={say ? 'img' : undefined} aria-label={say} aria-hidden={say ? undefined : true} data-obj={name} className={cx('e-obj', `o-${name}`, isFace(name) && 'face')} style={s ? { width: s, height: s, ...style } : style} />;
}
export const isFace = (name) => String(name || '').startsWith('face-');
export const Pic = ({ obj, icon, size }) => (obj ? <Obj name={obj} size={size} /> : icon ? <Ic name={icon} /> : null);

// What stands on a disc gets smaller rather than being cut
export function Fit({ children, className = '' }) {
  const ref = useRef(null);
  useLayoutEffect(() => {
    const el = ref.current;
    if (!el) return;
    const fit = () => {
      const box = el.parentElement; if (!box) return;
      el.style.transform = '';
      const k = Math.min(1, box.clientWidth / Math.max(1, el.scrollWidth), box.clientHeight / Math.max(1, el.scrollHeight));
      if (k < 1) el.style.transform = `scale(${k.toFixed(3)})`;
    };
    fit();
    document.fonts && document.fonts.ready.then(fit);
  });
  return <span ref={ref} className={cx(className, 'fit')}>{children}</span>;
}

/** Words that never break inside a word: when the longest is wider than its place, the letters get smaller. */
export function Whole({ className, children }) {
  const ref = useRef(null);
  useLayoutEffect(() => {
    const el = ref.current;
    if (!el) return;
    const fit = () => {
      el.style.fontSize = '';
      const room = el.parentElement ? el.parentElement.clientWidth : 0, k = room / Math.max(1, el.scrollWidth);
      if (room > 0 && k < 1) el.style.fontSize = `${Math.floor(parseFloat(getComputedStyle(el).fontSize) * k * 10) / 10}px`;
    };
    fit();
    document.fonts && document.fonts.ready.then(fit);
  });
  return <span ref={ref} className={className}>{children}</span>;
}

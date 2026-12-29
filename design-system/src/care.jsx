import { h, Fragment, cx, yes, num, Tap, Ic, Obj, Pic, isFace, useLive } from './core.jsx';
import { qr } from './qr.js';

/** The red dome in a dish. It is held, not tapped: Play shows how it goes in. */
export function SosDome({ words = 'SOS', sub = 'Hold 3 seconds', small, href, say }) { return <div className={cx('e-dome-dish e-relief', yes(small) && 'sm')} style={yes(small) ? { '--size': '180px' } : undefined}><Tap className="e-dome e-relief" href={href} say={say}><b>{words}</b><span>{sub}</span></Tap></div>; }
/** A QR code on a light plaque, the same in light and dark so that every scanner reads it. */
export function Qr({ data, size = 190, onSlab, label }) {
  const m = qr(String(data || 'https://easemydisease.com')), n = m.length, s = num(size);
  const d = m.map((row, y) => row.map((on, x) => (on ? `M${x} ${y}h1v1h-1z` : '')).join('')).join('');
  return <div className={cx('e-plaque e-relief', yes(onSlab) && 'slab')} role="img" aria-label={label || 'QR code'}><svg width={s} height={s} viewBox={`0 0 ${n} ${n}`} shapeRendering="crispEdges"><path d={d} fill="var(--ink)" /></svg></div>;
}

/** A page as it leaves the printer: dark on white, also at night. lines: what stands under the name. Put the text inside. */
export function Paper({ name, lines, to, date, warn, code, signed, children }) {
  return (
    <article className="e-paper e-relief">
      <header><b>{name}</b>{lines && <span>{lines}</span>}</header>
      <div className="to"><span>{to}</span><span>{date}</span></div>
      {warn && <p className="warn">{warn}</p>}
      {children}
      {(code || signed) && <footer>{code && <Qr data={code} size={64} onSlab label="Code to check this page" />}<span>{signed}</span></footer>}
    </article>
  );
}
/** A board of places read at one look: a ward with its beds. wide: with names, for a computer. Put Place inside. */
export function Places({ wide, children }) { return <div className={cx('e-places', yes(wide) && 'wide')}>{children}</div>; }
const SIGN = { cleaning: 'droplet', held: 'lock', leaving: 'box-arrow-right', bad: 'exclamation-triangle' };
/** One place. state: taken, free, cleaning, held, leaving, bad. */
export function Place({ name, sub, state = 'taken', on, href, say }) { const icon = SIGN[state]; return <Tap className={cx('e-place', state, yes(on) && 'on')} href={href} say={say}><span>{name}{icon && <Ic name={icon} />}</span>{sub && <small>{sub}</small>}</Tap>; }

/** One message. Theirs is raised on the left, mine is pressed in on the right. */
export function Bubble({ words, mine, icon, note, children }) { return <div className={cx('e-bubble e-relief', yes(mine) && 'mine')}>{icon && <Fragment><Ic name={icon} /> </Fragment>}{words}{children}{note && <small>{note}</small>}</div>; }
/** A day or a remark between messages. */
export function When({ words }) { return <div className="e-when">{words}</div>; }
/** The line at the foot of a chat: keys before and after the field. */
export function TalkBar({ children }) { return <div className="e-talk-bar">{children}</div>; }

/** The other person in a call: a raised disc in a dish. */
export function Face({ initials, pic, size }) { return <div className="e-face e-relief" aria-hidden="true" style={size ? { '--size': `${num(size)}px` } : undefined}><span className="e-relief">{pic ? <Obj name={pic} /> : initials}</span></div>; }
/** The small picture of yourself in the corner of a call. */
export function Self({ initials, icon, label, children }) { return <div className="e-self e-relief" role="img" aria-label={label}>{children || (icon ? <Ic name={icon} size={24} /> : initials)}</div>; }
/** The view of the scanner, with a line that goes up and down while it looks. */
export function Finder({ looking = true, wide, label, children }) { return <div className={cx('e-finder e-relief', yes(wide) && 'wide')} role="img" aria-label={label}>{children}{yes(looking) && !yes(wide) && <i />}</div>; }

const OUTLINE = 'M171 15.3C161.3 15.3 152.3 19.8 145.8 26.8C132.3 41.4 134.3 56.4 139.1 73.2C140.3 77.2 141.3 81.8 143.2 85.5C145.9 90.8 149.8 94.1 151.4 99.7C152.7 104.5 152.8 118 150.8 122.5C147.2 131 126.1 139.6 117.4 141.8C111.3 143.3 105.5 142.3 100.1 144.2C96.3 145.5 93 148 90.6 151.3C88.5 154.2 87.1 157.8 86.1 161.2C83.6 169.7 81.7 180.3 79.9 189C69 241.6 61.7 293.8 53.9 346.8C51.8 360.8 47.3 387.3 47.1 400.3L85.7 400C92.1 358.7 97.3 317.4 104 275.9C104.9 270.7 108.7 244.8 112.1 242.6C117 239.4 118.4 255.7 118.6 258.2C120.4 281 116.7 302.4 110.8 324.4C109.4 329.9 107.1 336.8 106.4 342.3C105.3 351.4 106 388.9 106 400.8H171.5V15.3Z';
const FORMS = {
  brain: ['M168.5 31c-5-4-12-3-15 2-7 0-10 7-8 12-3 5-1 12 6 13 4 5 12 6 17 1z', 2],
  throat: ['M163 104C168.3 106 173.7 106 179 104L176 115V131C172.7 133 169.3 133 166 131V115Z'],
  lungs: ['M161 147c-6-4-15 0-21 9-12 16-18 33-18 49 0 9 8 11 16 8l17-6c5-2 8-5 8-11v-42c0-4 0-6-2-7z', 2],
  heart: ['M185 217.6C162.9 196.5 169.5 175.4 182.2 178.1 188.1 179.4 191.1 184.1 191.1 189.2 193.1 184.5 197.8 181.5 203.7 182.7 216.4 185.4 213.8 207.3 185 217.6Z'],
  liver: ['M122 229c14-9 40-11 58-4 5 2 5 6 0 9-13 6-23 18-38 23-14 5-23 2-24-8-1-8 0-16 4-20z'],
  stomach: ['M198 229c12-5 24 2 25 16 1 15-11 24-25 22-8-1-12-6-9-10 3-3 8-2 10-8 3-7-7-16-1-20z'],
  kidneys: ['M139 269c-10 0-16 9-16 18s6 18 15 18c6 0 8-5 5-10-2-4-2-8 1-12 4-6 1-14-5-14z', 2],
  gut: ['M152 316h36a8.5 8.5 0 0 1 0 17h-34a8.5 8.5 0 0 0 0 17h36', 0, 10],
  upperArm: ['M98 176c9 4 10 20 5 34-4 13-13 22-19 20-7-3-7-18-3-31 4-14 11-26 17-23z'],
  elbow: ['M257 243a11 11 0 0 1 0 22a11 11 0 0 1 0-22z'],
};
const FLIP = 'translate(342 0) scale(-1 1)';
/** The upper body from the front, raised out of the sheet. parts: which to show. watch: those to keep an eye on. on: the chosen one. */
export function BodyMap({ parts = 'brain throat lungs heart liver stomach kidneys gut', watch = '', on, label }) {
  const words = (s) => String(s || '').split(/[\s,]+/).filter(Boolean), [at, pick] = useLive(on), w = words(watch);
  return (
    <svg className="e-body" viewBox="0 10 342 376" width="342" height="376" role="group" aria-label={label}>
      <defs>
        <linearGradient id="e-fade" x1="0" y1="303" x2="0" y2="384" gradientUnits="userSpaceOnUse"><stop offset="0" stopColor="#fff" /><stop offset="1" stopColor="#fff" stopOpacity="0" /></linearGradient>
        <mask id="e-bust" maskUnits="userSpaceOnUse" x="-20" y="-20" width="382" height="420"><rect x="-20" y="-20" width="382" height="420" fill="url(#e-fade)" /></mask>
        <filter id="e-skin" filterUnits="userSpaceOnUse" x="-20" y="-20" width="382" height="450" colorInterpolationFilters="sRGB"><feOffset in="SourceAlpha" dx="-9" dy="-9" /><feGaussianBlur stdDeviation="8" result="lit" /><feFlood floodColor="var(--shade)" /><feComposite in2="lit" operator="out" /><feComposite in2="SourceAlpha" operator="in" result="dark" /><feDropShadow in="SourceGraphic" dx="8" dy="8" stdDeviation="9" floodColor="var(--shade)" result="low" /><feDropShadow in="SourceGraphic" dx="-7" dy="-7" stdDeviation="8" floodColor="var(--light)" result="high" /><feMerge><feMergeNode in="high" /><feMergeNode in="low" /><feMergeNode in="dark" /></feMerge></filter>
        <filter id="e-inlay" x="-20%" y="-20%" width="140%" height="140%" colorInterpolationFilters="sRGB"><feOffset in="SourceAlpha" dx="2.5" dy="2.5" /><feGaussianBlur stdDeviation="2.5" result="floor" /><feFlood floodColor="var(--shade)" /><feComposite in2="floor" operator="out" /><feComposite in2="SourceAlpha" operator="in" result="wall" /><feMerge><feMergeNode in="SourceGraphic" /><feMergeNode in="wall" /></feMerge></filter>
      </defs>
      <g mask="url(#e-bust)"><g filter="url(#e-skin)" fill="var(--bg)"><path d={OUTLINE} /><path d={OUTLINE} transform={FLIP} /></g></g>
      {words(parts).filter((p) => FORMS[p]).map((p) => {
        const [d, pair, line] = FORMS[p], both = (cls, sw) => <Fragment><path className={cls} d={d} strokeWidth={sw} />{pair ? <path className={cls} d={d} transform={FLIP} strokeWidth={sw} /> : null}</Fragment>;
        return <g key={p} role="button" aria-label={p} aria-pressed={at === p} className={cx('e-spot', w.includes(p) && 'watch', at === p && 'on', line && 'line')} onClick={() => pick(p)}>{p === 'heart' && <path d={d} fill="none" stroke="var(--bg)" strokeWidth="6" />}{both('rim', (line || 0) + 7)}{both('rim inner', (line || 0) + 3)}<g filter="url(#e-inlay)">{both('form', line || 0)}</g></g>;
      })}
    </svg>
  );
}

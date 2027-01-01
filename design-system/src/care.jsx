import { h, Fragment, cx, yes, num, px, Tap, Ic, Obj, OneOf, useChosen, useLayoutEffect, useRef } from './core.jsx';
import { qr } from './qr.js';
import { Key } from './actions.jsx';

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

/** The body in one of its seven views, or one part of it alone, out to the edges of the phone. In the app it is alive, in 3D: one turns it, goes near with two fingers and touches a part. Here it is a picture of that. picture: m-organs, f-bones, m-organs-near, heart, heart-chamber. dots: where there is something to ask a doctor about, in hundredths from the left and from the top, as "50 40, 43 47". closer, further: what the two keys say for who cannot pinch, and where they lead. further only stands there from near. */
export function BodyMap({ picture = 'm-organs', height = 388, dots, label, closer, closerHref, further, furtherHref }) {
  const at = String(dots || '').split(',').map((d) => d.trim().split(/\s+/)).filter((d) => d.length === 2);
  return <div className={cx('e-body', further && 'near')} style={{ height: px(height) }}>
    <span className={`b-${picture}`} role="img" aria-label={label} />
    {at.map(([x, y]) => <i key={`${x} ${y}`} style={{ left: `${x}%`, top: `${y}%` }} />)}
    {closer && <div>{further && <Key icon="dash" size={48} say={further} href={furtherHref} />}<Key icon="plus" size={48} say={closer} href={closerHref} /></div>}
  </div>;
}
/** Whose body to show, asked once. Put two Figure inside. */
export function Figures({ height = 340, label, children }) { return <div className="e-figures" role="group" aria-label={label} style={{ height: px(height) }}>{children}</div>; }
/** One of the two people. picture: f-skin or m-skin. */
export function Figure({ picture = 'f-skin', label, href }) { return <Tap className="e-figure e-relief" href={href} say={label}><span className={`b-${picture}`} /><b>{label}</b></Tap>; }
/** The same thing seen in several ways, a picture for each, on one line that scrolls sideways. Put View inside. */
export function Views({ label, children }) {
  const line = useRef(null);
  // the chosen one stands in the middle, where there is room for that
  useLayoutEffect(() => { const box = line.current, on = box.querySelector('.e-view.on'); if (on) box.scrollLeft = on.offsetLeft + on.offsetWidth / 2 - box.clientWidth / 2; }, []);
  return <div ref={line} className="e-views" role="group" aria-label={label}><div><OneOf>{children}</OneOf></div></div>;
}
/** One way to see it. picture: a view of the body, as m-organs. watch: something in it needs a look. */
export function View({ label, picture = 'm-organs', on, watch, href, say }) { const [own, turn] = useChosen(on); return <Tap className={cx('e-view', own && 'on')} href={href} say={say} aria-pressed={own} onClick={href ? undefined : turn}><span className="e-relief"><b className={`v-${picture}`} />{yes(watch) && <i />}</span><small>{label}</small></Tap>; }

import { h, Fragment, cx, yes, num, list, Tap, Ic, Obj, Pic, Whole } from './core.jsx';
import { Avatar, Note } from './lists.jsx';
import { Button, Buttons } from './actions.jsx';

/** A round well that holds one object or an icon. */
export function Dish({ obj, icon, size, children }) { return <div className="e-dish e-relief" style={size ? { '--size': `${num(size)}px` } : undefined}>{children || <Pic obj={obj} icon={icon} size={obj && size ? num(size) * .7 : undefined} />}</div>; }
/** Something finished, or nothing is here yet: one object in a dish, one title, one sentence, then buttons as children. */
export function Moment({ title, words, obj, icon, small, hero, children }) {
  return <div className={cx('e-moment', yes(small) && 'sm')}>{hero || <div className="e-dish e-relief"><Pic obj={obj} icon={obj ? null : icon || 'inbox'} /></div>}<h2>{title}</h2>{words && <p>{words}</p>}{children && <div className="more">{children}</div>}</div>;
}
/** Nothing here yet: what is missing, and the one next step. */
export function Empty({ title, words, obj, icon, action, actionIcon, href }) { return <Moment small title={title} words={words} obj={obj} icon={icon}>{action && <Button kind="secondary" words={action} icon={actionIcon} href={href} />}</Moment>; }
/** It did not work: what happened, what is safe, and one way on. */
export function Failed({ title, words, icon = 'exclamation-triangle', retry = 'Try again', back, href, backHref }) { return <div className="e-error"><Note tone="bad" icon={icon} title={title} words={words} /><Buttons>{back && <Button kind="quiet" words={back} href={backHref} />}<Button kind="secondary" words={retry} href={href} /></Buttons></div>; }
/** The phone said no: why it is needed, how to allow it, and a way without it. */
export function NoPermission({ title, why, icon = 'shield-lock', settings, manual, href }) { return <Moment small title={title} words={why} icon={icon}>{settings && <Button kind="secondary" words={settings} />}{manual && <Button kind="quiet" words={manual} href={href} />}</Moment>; }
/** Where a longer task stands: the first step is 1. */
export function Steps({ at, of, label }) { return <div className="e-steps" role="img" aria-label={label || `Step ${at} of ${of}`}>{Array.from({ length: num(of, 0) }, (_, i) => <i key={i} className={cx('e-relief', i < num(at, 0) && 'on')} />)}</div>; }

const End = ({ word, pic, icon, initials, sub, tone }) => <div className="e-end"><Avatar pic={pic} icon={icon} initials={initials} size={92} /><Whole>{word}</Whole>{sub && <small className={tone}>{sub}</small>}</div>;
/** Something on its way from one side to the other. ride: the object on the line. at: 0 not gone yet, 1 there. */
export function Way({ start, startPic, startIcon, startInitials, startSub, startTone, end, endPic, endIcon, endInitials, endSub, endTone, ride, at = .5, tone, label }) {
  return <div className={cx('e-way', tone)} role="img" aria-label={label} style={{ '--at': num(at) }}><End word={start} pic={startPic} icon={startIcon} initials={startInitials} sub={startSub} tone={startTone} /><div className="e-road e-relief"><i />{ride && <Obj name={ride} />}</div><End word={end} pic={endPic} icon={endIcon} initials={endInitials} sub={endSub} tone={endTone} /></div>;
}
/** Two to four signs side by side, for what holds, not for what you press. Put Sign inside. */
export function Signs({ children }) { return <div className="e-signs">{children}</div>; }
export function Sign({ words, icon, obj, tone }) { return <div className={cx('e-sign', tone)}>{obj ? <Obj name={obj} /> : <i><Ic name={icon} /></i>}<span>{words}</span></div>; }
/** Where an order or a claim stands, as stations on a line. Put Station inside. */
export function Path({ label, children }) { return <div className="e-path" role="group" aria-label={label}>{children}</div>; }
export function Station({ say, icon, state = 'done', time }) { return <div className={cx('e-station', state)} aria-label={[say, time].filter(Boolean).join(', ')} aria-current={state === 'now' ? 'step' : undefined}><span className="e-relief"><Ic name={icon} /></span>{time}</div>; }

/** A small well with a violet ball going round. */
export function Spin({ size }) { return <span className="e-spin e-relief" aria-hidden="true" style={size ? { '--size': `${num(size)}px` } : undefined} />; }
/** A line of words that waits: "Saving…". */
export function Wait({ words, center }) { return <div className={cx('e-wait', yes(center) && 'center')} role="status"><Spin /><span>{words}</span></div>; }
/** While a page loads: what it waits for and the shape of what is coming. */
export function Loading({ words = 'Loading…', rows = 3 }) { return <div className="e-loading"><Wait words={words} /><div className="e-slab e-relief" aria-hidden="true">{Array.from({ length: num(rows) }, (_, i) => <div key={i} className="line"><i className="e-relief" style={{ width: `${64 - (i % 3) * 9}%` }} /><i className="e-relief" style={{ width: `${40 + (i % 3) * 8}%` }} /></div>)}</div></div>; }

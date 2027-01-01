import { h, Fragment, cx, yes, num, list, Tap, Ic, Obj, OneOf, useChosen, useId, useLive, useState } from './core.jsx';
import { Tick } from './lists.jsx';
import { Key } from './actions.jsx';

const Group = ({ many, children }) => (yes(many) ? children : <OneOf>{children}</OneOf>);
/** A set of choices. many: any number of them. slide: on one line that scrolls sideways. lead: words at the start of that line, where a heading over it would take too much room. Put Pill inside. */
export function Pills({ label, many, slide, lead, children }) { return <div className={cx('e-pills', yes(slide) && 'slide')} role="group" aria-label={label || lead}>{lead && <small aria-hidden="true">{lead}</small>}<Group many={many}>{children}</Group></div>; }
/** One choice, pressed in and ticked when it is chosen. Without on it only does something. */
export function Pill({ words, on, icon, iconAfter, tight, off, href, say, children }) {
  const chooses = on != null && on !== '', [own, turn] = useChosen(on), chosen = chooses && own, sign = chosen && !yes(tight) ? 'check-lg' : icon;
  return <Tap className={cx('e-pill e-relief', chosen && 'on', yes(tight) && 'tight')} href={href} say={say} off={off} aria-pressed={chooses ? chosen : undefined} onClick={chooses && !href ? turn : undefined}>{sign && <Ic name={sign} />}<span>{words || children}</span>{iconAfter && <Ic name={iconAfter} />}</Tap>;
}
/** On or off, at once. label: what it switches, for a screen reader. */
export function Switch({ on, label, off }) { const [own, turn] = useChosen(on, true); return <button type="button" role="switch" aria-checked={own} aria-label={label} disabled={yes(off)} className={cx('e-switch e-relief e-tap', own && 'on')} style={{ width: 56 }} onClick={turn} />; }
/** Two to four views of the same thing, in one groove. Put SegItem inside. */
export function Seg({ label, children }) { return <div className="e-seg e-relief" role="group" aria-label={label}><OneOf>{children}</OneOf></div>; }
export function SegItem({ words, on, href, lang }) { const [own, turn] = useChosen(on); return <Tap className={cx('e-seg-item e-relief', own && 'on')} href={href} lang={lang} aria-pressed={own} onClick={href ? undefined : turn}>{words}</Tap>; }
/** A sentence the person agrees to. Never ticked before they do it. */
export function Check({ words, note, on, off, wrong }) { const [own, turn] = useChosen(on, true); return <Tap className={cx('e-check', yes(wrong) && 'wrong')} role="checkbox" aria-checked={own} off={off} onClick={turn}><Tick on={own} square wrong={wrong} /><span>{words}{note && <small>{note}</small>}</span></Tap>; }
/** Days in one groove, the chosen one lifted out. Put Day inside. */
export function Days({ label, children }) { return <div className="e-days e-relief" role="group" aria-label={label}><OneOf>{children}</OneOf></div>; }
export function Day({ weekday, date, on, off, say }) { const [own, turn] = useChosen(on); return <Tap className={cx('e-day e-relief', own && 'on')} off={off} say={say} aria-pressed={own} onClick={turn}>{weekday}<b>{date}</b></Tap>; }
/** Free times to choose from, in the row of their part of the day (part: sunrise, sun, sunset, moon). Put Time inside, in a Slab with choice. */
export function Times({ part, children }) { const grid = <div className="e-times">{children}</div>; return part ? <div className="e-part"><Obj name={part} />{grid}</div> : grid; }
export function Time({ words, on, off }) { const [own, turn] = useChosen(on); return <Tap className={cx('e-time e-relief', own && 'on')} off={off} aria-pressed={own} onClick={turn}>{words}</Tap>; }
/** Less and more, one at a time. words: what stands between the keys instead of the number. */
export function Stepper({ value, min = 0, max = 99, step = 1, words, less = 'Less', more = 'More' }) {
  const [v, set] = useLive(num(value, 0)), start = num(value, 0), to = (n) => set(Math.max(num(min), Math.min(num(max), v + n)));
  return <span className="e-stepper e-relief" role="group"><Key icon="dash" say={less} off={v <= num(min)} onClick={() => to(-num(step))} /><b aria-live="polite">{words && v === start ? words : words ? String(words).replace(/[\d.]+/, v) : v}</b><Key icon="plus" say={more} off={v >= num(max)} onClick={() => to(num(step))} /></span>;
}
/** A value you slide to, such as how bad a pain is. */
export function Slider({ value, min = 0, max = 10, steps = 10, off, label }) { const [v, set] = useLive(num(value, 0)); return <input type="range" className="e-slider" disabled={yes(off)} aria-label={label} min={min} max={max} step={(num(max) - num(min)) / num(steps)} value={v} onChange={(e) => set(Number(e.target.value))} />; }
/** Wheels side by side to pick a time or a day. Put Wheel inside. */
export function Wheels({ children }) { return <div className="e-wheels">{children}</div>; }
export function Wheel({ items, at = 0, label }) { const w = Array.isArray(items) ? items : String(items || '').split(',').map((x) => x.trim()), i = num(at, 0); return <div className="e-wheel" role="group" aria-label={label}>{[-2, -1, 0, 1, 2].map((d) => <span key={d} className={d ? '' : 'on'}>{w[i + d] ?? '\u00a0'}</span>)}</div>; }

// The line under a field. Only one stands there: what is wrong, else what was found, else a help
const Below = ({ id, error, done, help }) => (error ? <small id={id} className="bad">{error}</small> : done ? <small id={id} className="done"><Ic name="check-lg" />{done}</small> : help ? <small id={id}>{help}</small> : null);
/** A field with its name above it. The name stays while you type; hint is only an example. before and after: what is fixed in it, such as +91 or mg/dL. done: what was found or accepted. */
export function Field({ name, value, hint, help, error, done, before, after, lines = 1, readOnly, off, secret, nameHidden }) {
  const [v, set] = useLive(value || ''), id = useId(), Box = num(lines) > 1 ? 'textarea' : 'input', fixed = before || after;
  const box = <Box className={fixed ? undefined : cx('e-well e-relief', yes(nameHidden) && 'round')} aria-label={[name, after].filter(Boolean).join(', ')} aria-invalid={error ? true : undefined} aria-describedby={error || done || help ? id : undefined} disabled={yes(off)} rows={num(lines) > 1 ? num(lines) : undefined} type={Box === 'input' ? (yes(secret) ? 'password' : 'text') : undefined} placeholder={hint} value={v} readOnly={yes(readOnly)} onChange={(e) => set(e.target.value)} />;
  return <label className={cx('e-field', error && 'error', yes(off) && 'off')}>{!yes(nameHidden) && <span className="name">{name}</span>}{fixed ? <span className="e-well e-relief with">{before && <span className="fixed" aria-hidden="true">{before}</span>}{box}{after && <span className="fixed" aria-hidden="true">{after}</span>}</span> : box}<Below id={id} error={error} done={done} help={help} /></label>;
}
/** A field that opens a list instead of a keyboard. */
export function Picker({ name, value, hint, help, error, done, off, icon = 'chevron-down', href }) { return <div className={cx('e-field', error && 'error', yes(off) && 'off')}><span className="name">{name}</span><Tap className={cx('e-well e-relief', !value && 'hint')} href={href} off={off} say={[name, value || hint, error].filter(Boolean).join(', ')}><span>{value || hint}</span><Ic name={icon} /></Tap><Below error={error} done={done} help={help} /></div>; }
/** Search. With opens it only looks like a field: a page of its own does the searching. */
export function Search({ hint = 'Search', value, opens, href }) {
  const [v, set] = useLive(value || '');
  return yes(opens) || href ? <Tap className="e-well e-relief e-search" href={href}><Ic name="search" /><span>{hint}</span></Tap> : <label className="e-well e-relief e-search"><Ic name="search" /><input type="search" placeholder={hint} aria-label={hint} value={v} onChange={(e) => set(e.target.value)} /></label>;
}
/** A code from a message, one well for each digit. */
export function Otp({ value = '', length = 6, wrong, label }) { const d = String(value); return <div className={cx('e-otp', yes(wrong) && 'wrong')} role="img" aria-label={label}>{Array.from({ length: num(length) }, (_, i) => <i key={i} className={cx('e-relief', i === d.length && 'next')}>{d[i]}</i>)}</div>; }

/** A month to pick one day from, or several in a row (on and to: the first and the last). first: the weekday of the 1st (0 Monday). full: days with nothing free. off: days that are closed. */
export function Month({ name, first = 0, days = 30, today, on, to, full, off }) {
  const dates = (v) => list(v || '').map(Number), closed = dates(off), taken = dates(full), now = num(today, 0), [day, pick] = useState(num(on, 0)), several = to != null && to !== '', [last, end] = useState(num(to, 0));
  // the first press starts anew, the second one, if it is later, ends the days
  const press = (d) => { if (several && last === day && d > day) end(d); else { pick(d); end(d); } }, chosen = (d) => (several ? d >= day && d <= last : d === day);
  return (
    <div className="e-month" role="group" aria-label={name}>
      <div className="top"><Key icon="chevron-left" say="The month before" kind="flat" /><b>{name}</b><Key icon="chevron-right" say="The month after" kind="flat" /></div>
      <div className="days">
        {['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((d, i) => <i key={i} aria-hidden="true">{d}</i>)}
        {Array.from({ length: num(first) }, (_, i) => <span key={`e${i}`} />)}
        {Array.from({ length: num(days) }, (_, i) => i + 1).map((d) => { const out = d < now || closed.includes(d) || taken.includes(d); return <Tap key={d} className={cx('e-date e-relief', chosen(d) && (several && last > day && d !== day && d !== last ? 'between' : 'on'), several && last > day && (d === day ? 'from' : d === last && 'to'), d === now && 'now', taken.includes(d) && 'full')} off={out} aria-pressed={chosen(d)} say={`${d} ${name}${taken.includes(d) ? ', full' : closed.includes(d) ? ', closed' : ''}`} onClick={() => press(d)}>{d}</Tap>; })}
      </div>
    </div>
  );
}

import { h, Fragment, cx, px, yes, num, nums, list, Tap, Ic, Obj, Pic, Fit, Whole, useRef, useLayoutEffect } from './core.jsx';

const pt = (r, a) => { const t = (a * Math.PI) / 180; return `${(130 + r * Math.sin(t)).toFixed(2)} ${(130 - r * Math.cos(t)).toFixed(2)}`; };
const arc = (r, a, b) => `M${pt(r, a)}A${r} ${r} 0 ${b - a > 180 ? 1 : 0} 1 ${pt(r, Math.min(b, a + 359.9))}`;
const clamp = (v, lo = 0, hi = 1) => Math.max(lo, Math.min(hi, v));

// What lies in the groove: a tube as long as what is done, a piece for each part, or, for a reading, the target with a bead where it lies
function Groove({ parts, share, value, min, max, lo, hi, tone = 'done', width = 13 }) {
  const p = list(parts), w = p.length ? 360 / p.length : 0, gap = p.length > 1 ? 9 : 0;
  const gauge = value != null && (lo != null || hi != null);
  const at = (v) => -135 + 270 * clamp((v - min) / (max - min || 1));
  return (
    <svg viewBox="0 0 260 260" aria-hidden="true" strokeWidth={width}>
      <defs><linearGradient id="e-violet" gradientUnits="userSpaceOnUse" x1="40" y1="20" x2="220" y2="240"><stop offset="0" stopColor="var(--action-hi)" /><stop offset="1" stopColor="var(--action-lo)" /></linearGradient></defs>
      {p.map((t, i) => <path key={i} className={cx('e-arc', t)} stroke={t === 'done' ? 'url(#e-violet)' : undefined} d={arc(114, i * w + gap / 2, (i + 1) * w - gap / 2)} />)}
      {!p.length && !gauge && share > 0 && <path className={cx('e-arc', tone)} stroke={tone === 'done' ? 'url(#e-violet)' : undefined} d={arc(114, 0, 360 * clamp(share))} />}
      {gauge && <Fragment><path className="e-arc range" d={arc(114, at(lo ?? min), at(hi ?? max))} /><circle className="e-bead-rim" r={width / 2 + 11} cx={pt(114, at(value)).split(' ')[0]} cy={pt(114, at(value)).split(' ')[1]} /><circle className={cx('e-bead', tone)} r={width / 2 + 5} cx={pt(114, at(value)).split(' ')[0]} cy={pt(114, at(value)).split(' ')[1]} /></Fragment>}
    </svg>
  );
}
const read = ({ share, value, min, max, lo, hi }) => ({ share: num(share), value: num(value), min: num(min, 0), max: num(max, 1), lo: num(lo), hi: num(hi) });

/** The hero of a screen: a disc with one message, and round it a groove. The ring means how much is done (parts, share) or how a reading stands (value, min, max, lo, hi). plain: no ring. On the disc: DiscNumber, DiscTitle, DiscSmall, DiscAction. With href or press the disc is raised. */
export function Dial({ parts, plain, size, tone, label, href, press, said, children, ...f }) {
  const s = num(size, yes(plain) ? 184 : 260), low = s < 150, pressed = href || yes(press), Box = pressed ? Tap : 'div';
  return (
    <div className={cx('e-dial e-relief', yes(plain) && 'plain', low && 'low')} style={{ '--size': `${s}px`, '--dial': `${s}px`, '--rim': yes(plain) ? '0px' : low ? '28px' : '64px' }}>
      {!yes(plain) && <Groove parts={parts} tone={tone} {...read(f)} />}
      <Box className={cx('e-disc e-relief', pressed && 'press')} {...(pressed ? { href, say: label } : { role: 'img', 'aria-label': label })}><Fit>{children}</Fit></Box>
    </div>
  );
}
/** The one number on a disc. It never breaks into two lines: a long one, such as 124/79, gets smaller. */
export function DiscNumber({ words, children }) {
  const ref = useRef(null);
  useLayoutEffect(() => {
    const el = ref.current;
    if (!el) return;
    const fit = () => {
      el.style.fontSize = '';
      const disc = el.closest('.e-disc'), room = disc ? disc.clientWidth - (disc.closest('.plain') ? 40 : disc.closest('.low') ? 12 : 24) : 0, k = room / Math.max(1, el.scrollWidth);
      if (room > 0 && k < 1) el.style.fontSize = `${Math.floor(48 * k * 10) / 10}px`;
    };
    fit();
    document.fonts && document.fonts.ready.then(fit);
  });
  return <span ref={ref} className="n">{words || children}</span>;
}
export function DiscTitle({ words, children }) { return <span className="t">{words || children}</span>; }
export function DiscSmall({ words, tone, children }) { return <span className={cx('s', tone)}>{words || children}</span>; }
/** What a press on the disc does: "Mark taken". */
export function DiscAction({ words, children }) { return <span className="go">{words || children}</span>; }

/** The dial, small: alone in a row, or in Rings. Without parts, share or value there is no ring. alert lights up a key without a ring: warn, or bad for what cannot wait. */
export function MiniDial({ parts, tone, number, unit, obj, icon, size, raised, flat, alert, label, ...f }) {
  const r = read(f), ring = list(parts).length > 0 || r.share != null || (r.value != null && (r.lo != null || r.hi != null)), s = num(size, 88);
  return (
    <span className={cx('e-mini e-relief e-sinks', ring && 'ring', yes(raised) && 'raised', yes(flat) && 'flat', s <= 60 && 'tiny', alert && !ring && `lit ${alert}`)} role={label ? 'img' : undefined} aria-label={label} aria-hidden={label ? undefined : true} style={{ '--size': `${s}px` }}>
      {ring && <Groove parts={parts} tone={tone} width={22} {...r} />}
      <span className="in e-relief">{number != null ? <Fit><b>{number}</b>{unit && <i className="u">{unit}</i>}</Fit> : <Pic obj={obj} icon={icon} />}</span>
    </span>
  );
}
/** Small dials side by side, for things you know by sight: medicines, readings, people. Put Ring inside. */
export function Rings({ columns = 3, children }) { return <div className="e-grid" style={{ '--cols': columns }}>{children}</div>; }
/** One small dial with its name. subTone, alert or the tone of the ring colours the last line. */
export function Ring({ label, under, sub, subTone, href, press, say, tone, size, alert, ...dial }) {
  const pressed = href || yes(press), Box = pressed ? Tap : 'div', t = subTone || alert || { late: 'bad', watch: 'warn' }[tone];
  return <Box className="e-ring" {...(pressed ? { href, say } : { 'aria-label': say })}><MiniDial {...dial} alert={alert} tone={tone} size={size} raised={!!pressed} /><Whole className="t">{label}</Whole>{under && <span className="s">{under}</span>}{sub && <span className={cx('s', t)}>{sub}</span>}</Box>;
}

/** The one number of a screen, with its unit and a short line above it. */
export function Big({ value, unit, over, tone, center }) { return <div className={cx('e-big', yes(center) && 'center')}>{over && <div className={cx('over', tone)}>{over}</div>}<b>{value}</b>{unit && <small>{unit}</small>}</div>; }
/** Two to four numbers side by side. Put Number inside. */
export function Numbers({ children }) { return <div className="e-facts">{children}</div>; }
export function Num({ value, word }) { return <div><b>{value}</b><span>{word}</span></div>; }
/** How much of something is there, from 0 to 1. low: amber. */
export function Track({ value, low, label }) { return <div className={cx('e-groove e-relief e-track', yes(low) && 'low')} role="img" aria-label={label}><i style={{ width: `${clamp(num(value, 0)) * 100}%` }} /></div>; }
/** A whole day, a ward or a store on one line. parts: done, bad, now, waiting, later, open. */
export function DayBar({ parts, label }) { const p = list(parts); return <div className={cx('e-groove e-relief e-day-bar', p.length > 40 && 'many')} role="img" aria-label={label}>{p.map((t, i) => <i key={i} className={t} />)}</div>; }
/** Where one result lies: the usual range as a band, the result as a mark. */
export function Range({ value, lo, hi, tone, label }) { const at = clamp((num(value) - num(lo)) / (num(hi) - num(lo) || 1), -.92, 1.92); return <div className={cx('e-groove e-relief e-range', tone)} role="img" aria-label={label} style={{ '--at': `${((1 + at) / 3) * 100}%` }}><i /></div>; }
/** How far one thing is on a fixed way, as small dots. at: how many stages are behind it. */
export function Stages({ at, of, bad, label }) { return <span className="e-stages" role="img" aria-label={label}>{Array.from({ length: num(of, 0) }, (_, i) => <i key={i} className={i < num(at, 0) ? 'done' : i === num(at, 0) ? (yes(bad) ? 'bad' : 'now') : 'todo'} />)}</span>; }
/** A line over time, with the target as a faint band. series: numbers. */
export function Trend({ series, lo, hi, height = 110, label }) {
  const s = nums(series), H = num(height), a = num(lo), b = num(hi);
  if (!s.length) return null;
  const mn = Math.min(...s, b ?? Infinity), mx = Math.max(...s, a ?? -Infinity), pad = (mx - mn || 1) * .4;
  const y = (v) => 4 + (1 - clamp((v - mn + pad) / (mx - mn + 2 * pad))) * (H - 8);
  return (
    <div className="e-trend" role="img" aria-label={label}>
      <svg height={H} viewBox={`0 0 100 ${H}`} preserveAspectRatio="none" aria-hidden="true">
        {(a != null || b != null) && <rect width="100" y={y(b ?? mx + pad)} height={y(a ?? mn - pad) - y(b ?? mx + pad)} rx="2" />}
        {[a, b].map((v, i) => v != null && v > mn - pad && v < mx + pad && <line key={i} x2="100" y1={y(v)} y2={y(v)} />)}
        <polyline points={s.map((v, i) => `${s.length < 2 ? 100 : (i / (s.length - 1)) * 100},${y(v).toFixed(1)}`).join(' ')} />
      </svg>
      <i style={{ top: y(s[s.length - 1]) }} />
    </div>
  );
}
/** A line over time, small enough for the end of a row. */
export function Spark({ series, lo, hi }) { return <span className="e-spark" aria-hidden="true"><Trend series={series} lo={lo} hi={hi} height={34} /></span>; }
/** Amounts side by side. Those that reach the goal are strong. */
export function Bars({ series, goal, height = 110, label }) { const s = nums(series), g = num(goal), mx = Math.max(g || 0, ...s) || 1; return <div className="e-bars" style={{ height: num(height) }} role="img" aria-label={label}>{s.map((v, i) => <i key={i} className={g == null || v >= g ? 'hit' : ''} style={{ height: `${Math.max(8, (v / mx) * 100)}%` }} />)}</div>; }
/** A week in seven marks: 0 missed, between 0 and 1 partly, 1 all of it, - not yet. */
export function Beads({ values, words, label }) { const w = words ? list(words) : []; return <div className="e-beads" role="img" aria-label={label}>{nums(values).map((v, i) => <span key={i} className={v == null ? 'none' : v >= 1 ? 'full' : v > 0 ? 'part' : ''} style={{ '--p': `${(v || 0) * 100}%` }}><i />{w[i]}</span>)}</div>; }
const PARTS = [['sunrise', 'Morning'], ['sun', 'Midday'], ['sunset', 'Evening'], ['moon', 'Night']];
/** When a medicine is due: morning, midday, evening, night, with the amount under each (0: none). */
export function DoseDay({ morning, midday, evening, night, names, label }) {
  const w = names ? (Array.isArray(names) ? names : String(names).split(',').map((x) => x.trim())) : [];
  return <div className="e-dose-day" role="img" aria-label={label}>{[morning, midday, evening, night].map((a, i) => { const on = a != null && a !== '' && String(a) !== '0'; return <span key={i} className={on ? 'on' : ''}><Obj name={PARTS[i][0]} /><b>{on ? a : 0}</b>{w[i] || PARTS[i][1]}</span>; })}</div>;
}

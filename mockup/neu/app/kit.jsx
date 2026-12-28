// kit.jsx: things that show a number or a moment. Each has a spoken label; the drawing itself is hidden from screen readers.

const kitPt = (r, a) => { const t = (a * Math.PI) / 180; return `${(130 + r * Math.sin(t)).toFixed(2)} ${(130 - r * Math.cos(t)).toFixed(2)}`; };
const kitArc = (r, a, b) => `M${kitPt(r, a)} A${r} ${r} 0 ${b - a > 180 ? 1 : 0} 1 ${kitPt(r, Math.min(b, a + 359.9))}`;
const kitClamp = (v) => Math.max(0, Math.min(1, v));

// ── Dial ──────────────────────────────────────────────────────
// The hero of a screen: a groove with a tube of colour in it and a raised disc in the middle.
//   parts  ['done', 'late', 'todo' …]   one piece of the ring for each. When one gets done, the disc says so for a moment
//   value, max                          one line running round
//   value, min, max, lo, hi             a gauge: three quarters of a ring with the target range marked
// With onClick the disc is a button. Children go on the disc: .n number, .t title, .s support, .go action
function useTaken(parts, onClick) {
  const done = parts ? parts.filter(p => p === 'done').length : 0, was = React.useRef(done), [taken, setTaken] = React.useState(false);
  React.useEffect(() => {
    const more = done > was.current; was.current = done; if (!more || !onClick) { setTaken(false); return; }   // only the dose dial can be pressed. An SOS ring that moves on is not a dose
    setTaken(true); Relief.buzz(); const t = setTimeout(() => setTaken(false), 1800); return () => clearTimeout(t);
  }, [done]);
  return taken;
}
function Dial({ parts, value, min = 0, max = 100, lo, hi, tone = 'done', size = 260, onClick, label, children }) {
  const gauge = lo != null || hi != null, A = gauge ? -135 : 0, Z = gauge ? 135 : 360, R = 114;
  const at = (v) => A + (Z - A) * kitClamp((v - min) / (max - min));
  const Tag = onClick ? 'button' : 'div', w = parts ? 360 / parts.length : 0, g = parts && parts.length > 1 ? 9 : 0, taken = useTaken(parts, onClick);
  return (
    <div className="dial" style={{ '--s': `${size}px` }}>
      <svg viewBox="0 0 260 260" aria-hidden="true" strokeWidth="13">
        <defs><linearGradient id="emd-violet" gradientUnits="userSpaceOnUse" x1="40" y1="20" x2="220" y2="240"><stop offset="0" stopColor="var(--action-hi)" /><stop offset="1" stopColor="var(--action-lo)" /></linearGradient></defs>
        {parts && parts.map((p, i) => <path key={i} className={`t-${p}`} d={kitArc(R, i * w + g / 2, (i + 1) * w - g / 2)} />)}
        {gauge && <path className="t-range" d={kitArc(R, at(lo ?? min), at(hi ?? max))} />}
        {!parts && value != null && value > min && <path className={`t-${tone}`} d={kitArc(R, A, Z)} pathLength="100" strokeDasharray="100 200" strokeDashoffset={100 - 100 * kitClamp((value - min) / (max - min))} />}
      </svg>
      <Tag type={onClick ? 'button' : undefined} className="disc" onClick={onClick} aria-label={label} role={!onClick && label ? 'img' : undefined}>{taken ? <><Done size={72} /><span className="t gap-t">Taken</span></> : children}</Tag>
      {onClick && <span className="sr" role="status">{taken ? 'Dose saved' : ''}</span>}
    </div>
  );
}

// ── The one number ────────────────────────────────────────────
function Big({ label, tone, value, unit }) {
  return <div className="big">{label && <span className={`l ${tone || 'muted'}`}>{label}</span>}<b>{value}</b>{unit && <small>{unit}</small>}</div>;
}
// Where a value lies against its range: a marker on a groove, the target in violet
function Range({ value, min, max, lo, hi, small, label }) {
  const pos = (v) => kitClamp((v - min) / (max - min)) * 100, l = pos(lo ?? min), r = pos(hi ?? max);
  return <div className={`range ${small ? 'sm' : ''}`} role="img" aria-label={label}><span className="band" style={{ left: `${Math.max(l, 2)}%`, right: `${Math.max(100 - r, 2)}%` }} /><span className="knob" style={{ left: `${Math.max(5, Math.min(95, pos(value)))}%` }} /></div>;
}
function Track({ value, max = 100, tone, label }) { return <div className={`track ${tone || ''}`} role="img" aria-label={label}><i style={{ width: `${kitClamp(value / max) * 100}%` }} /></div>; }
// A line over time, with the target range as a faint band
function Trend({ series, band, h = 110, label }) {
  const mn = Math.min(...series), mx = Math.max(...series), pad = (mx - mn || 1) * .4;   // scaled to the line, so a small change shows
  const y = (v) => 4 + (1 - kitClamp((v - mn + pad) / (mx - mn + 2 * pad))) * (h - 8);
  return (
    <div className="trend" role="img" aria-label={label}>
      <svg height={h} viewBox={`0 0 100 ${h}`} preserveAspectRatio="none" aria-hidden="true">
        {band && <rect width="100" y={y(band[1] ?? mx + pad)} height={y(band[0] ?? mn - pad) - y(band[1] ?? mx + pad)} rx="2" />}
        <polyline points={series.map((v, i) => `${(i / (series.length - 1)) * 100},${y(v).toFixed(1)}`).join(' ')} />
      </svg>
      <i style={{ top: y(series[series.length - 1]) }} />
    </div>
  );
}
function Bars({ series, goal, h = 110, label }) {
  const mx = Math.max(goal || 0, ...series);
  return <div className="bars" style={{ height: h }} role="img" aria-label={label}>{series.map((v, i) => <i key={i} className={goal == null || v >= goal ? 'hit' : ''} style={{ height: `${Math.max(8, (v / mx) * 100)}%` }} />)}</div>;
}
// A week: 0 missed, between 0 and 1 partly, 1 all
function Beads({ values, labels, label }) {
  return <div className="beads" role="img" aria-label={label}>{values.map((v, i) => <span key={i} className={v >= 1 ? 'full' : v > 0 ? 'part' : ''} style={{ '--p': `${v * 100}%` }}><i />{labels && labels[i]}</span>)}</div>;
}
// two to four numbers side by side: [[value, label]]
function Facts({ items }) { return <div className="facts">{items.map(([v, k]) => <div key={k}><b>{v}</b><span>{k}</span></div>)}</div>; }

// ── Moments ───────────────────────────────────────────────────
// Something finished, or nothing is here yet. One object in a dish, one title, one sentence
function Moment({ obj, icon, title, children, small }) {
  return <div className={`moment ${small ? 's' : ''}`}><div className="dish">{obj ? <Obj name={obj} size={small ? 76 : 140} /> : <I name={icon || 'inbox'} style={{ fontSize: 38, color: 'var(--muted)' }} />}</div><h2>{title}</h2>{children}</div>;
}
// where a longer task stands: 0-based step of n
function Steps({ n, at }) { return <div className="steps" role="img" aria-label={`Step ${at + 1} of ${n}`}>{Array.from({ length: n }).map((_, i) => <i key={i} className={i <= at ? 'on' : ''} />)}</div>; }
// events in order: [{ t, s, state: done | on | todo }]
function Line({ items }) { return <ol className="line">{items.map((it, i) => <li key={i} className={it.state || 'done'} aria-current={it.state === 'on' ? 'step' : undefined}><div><span className="t">{it.t}</span>{it.s && <span className="s">{it.s}</span>}</div></li>)}</ol>; }

Object.assign(window, { useTaken, Dial, Big, Range, Track, Trend, Bars, Beads, Facts, Moment, Steps, Line });

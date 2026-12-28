// kit.jsx: things that show a number or a moment. Each has a spoken label; the drawing itself is hidden from screen readers.

const kitPt = (r, a) => { const t = (a * Math.PI) / 180; return `${(130 + r * Math.sin(t)).toFixed(2)} ${(130 - r * Math.cos(t)).toFixed(2)}`; };
const kitArc = (r, a, b) => `M${kitPt(r, a)} A${r} ${r} 0 ${b - a > 180 ? 1 : 0} 1 ${kitPt(r, Math.min(b, a + 359.9))}`;
const kitClamp = (v) => Math.max(0, Math.min(1, v));

// ── Dial ──────────────────────────────────────────────────────
// "Taken" on the disc for a moment. It starts with the act: a count that changed for another reason is not a dose you just took
function useTaken() {
  const [n, setN] = React.useState(0);
  React.useEffect(() => { if (!n) return; Relief.buzz(); const t = setTimeout(() => setN(0), 1800); return () => clearTimeout(t); }, [n]);
  return [n > 0, () => setN(x => x + 1)];
}
// The hero of a screen: a groove with a tube of colour in it and a raised disc in the middle.
//   parts  ['done', 'late', 'todo' …]   one piece of the ring for each
//   value, max                          one line running round
//   value, min, max, lo, hi             a gauge: three quarters of a ring with the target range marked
// mini: the same dial small, for a number, an object or an icon in a group or at the end of a row
// With onClick the disc is a button. taken: it says "Taken" (see useTaken). Children go on the disc: .n number, .t title, .s support, .go action
function Dial({ parts, value, min = 0, max = 100, lo, hi, tone = 'done', size = 260, mini, onClick, label, taken, children }) {
  const gauge = lo != null || hi != null, A = gauge ? -135 : 0, Z = gauge ? 135 : 360, R = 114;
  const at = (v) => A + (Z - A) * kitClamp((v - min) / (max - min));
  const out = gauge && value != null && (tone !== 'done' || (hi != null && value > hi) || (lo != null && value < lo));   // the line covers the target, so the target is drawn again on top of it
  const Tag = onClick ? 'button' : 'div', w = parts ? 360 / parts.length : 0, g = parts && parts.length > 1 ? 9 : 0;
  return (
    <div className={`dial ${mini ? 'mini' : ''}`} style={{ '--s': `${size}px` }}>
      <svg viewBox="0 0 260 260" aria-hidden="true" strokeWidth={mini ? 22 : 13}>
        <defs><linearGradient id="emd-violet" gradientUnits="userSpaceOnUse" x1="40" y1="20" x2="220" y2="240"><stop offset="0" stopColor="var(--action-hi)" /><stop offset="1" stopColor="var(--action-lo)" /></linearGradient></defs>
        {parts && parts.map((p, i) => <path key={i} className={`t-${p}`} d={kitArc(R, i * w + g / 2, (i + 1) * w - g / 2)} />)}
        {gauge && <path className="t-range" d={kitArc(R, at(lo ?? min), at(hi ?? max))} />}
        {!parts && value != null && value > min && <path className={`t-${tone}`} d={kitArc(R, A, Z)} pathLength="100" strokeDasharray="100 200" strokeDashoffset={100 - 100 * kitClamp((value - min) / (max - min))} />}
        {out && <path className="t-over" strokeWidth={mini ? 5 : 3} d={kitArc(R, at(lo ?? min), at(hi ?? max))} />}
      </svg>
      <Tag type={onClick ? 'button' : undefined} className="disc" onClick={onClick} aria-label={label} role={!onClick && label ? 'img' : undefined}>{taken ? <><Done size={72} /><span className="t gap-t">Taken</span></> : children}</Tag>
      {onClick && <span className="sr" role="status">{taken ? 'Dose saved' : ''}</span>}
    </div>
  );
}

// The class of the number on a large disc: seven signs, such as 164/102, are set smaller so they stay on it
const heroClass = (text) => (String(text).length > 6 ? 'n long' : 'n');

// Small dials side by side: [{ n + u (number, unit) | obj | icon | name (a face), value, min, max, lo, hi, tone, label, s, onClick, aria }]
// The ring says how much, the disc says of what, one or two words under it say the name. Without value the ring stays empty.
// Name every prop here: `...rest` in more than one file breaks the page without a build step, where all files share one scope
function Rings({ items, cols = 3, size = 88 }) {
  return (
    <div className="rings" style={{ '--cols': cols }}>
      {items.filter(Boolean).map(({ n, u, obj, icon, name, label, s, tone, onClick, aria, value, min, max, lo, hi, parts }) => {
        const Tag = onClick ? 'button' : 'div';
        return (
          <Tag key={label} type={onClick ? 'button' : undefined} role={onClick ? undefined : 'group'} aria-label={aria} onClick={onClick}>
            <Dial mini size={size} tone={tone} value={value} min={min} max={max} lo={lo} hi={hi} parts={parts}>{n != null ? <><b className="n">{n}</b>{u && <span className="u">{u}</span>}</> : name ? <Avatar name={name} /> : obj ? <Obj name={obj} /> : <I name={icon} />}</Dial>
            <span className="t">{label}</span>{s && <span className={`s ${tone === 'late' ? 'bad' : tone === 'watch' ? 'warn' : ''}`}>{s}</span>}
          </Tag>
        );
      })}
    </div>
  );
}

// ── Pictures that stand for a sentence ────────────────────────
// Something on its way from one side to the other: records to a doctor, medicines to your door, a request to a service.
// from, to: { name (a face or place) | pic | icon, t (a word) }. ride: the object on the line. at: 0 not gone yet, 1 there. tone: watch, late
function Way({ from, to, ride, at = .5, tone = '', label }) {
  const end = (e) => <span className="end"><Avatar large name={e.name} pic={e.pic}>{e.icon && <I name={e.icon} />}</Avatar><b>{e.t}</b>{e.s && <small className={e.tone}>{e.s}</small>}</span>;
  return <div className={`way ${tone}`} role="img" aria-label={label} style={{ '--at': at }}>{end(from)}<span className="road"><i />{ride && <Obj name={ride} />}</span>{end(to)}</div>;
}
// Two to four signs side by side, each a picture and at most three words: [{ icon | obj, t, tone }]. For what holds, not for what you press (that is Keys)
function Signs({ items }) { return <ul className="signs">{items.filter(Boolean).map(it => <li key={it.t} className={it.tone}><span>{it.obj ? <Obj name={it.obj} /> : <I name={it.icon} />}</span>{it.t}</li>)}</ul>; }
// Where a thing stands, as stations on a line: [{ icon, t (spoken), s (a time), state: done | on | todo }]
function Path({ items, label }) {
  return <ol className="path" aria-label={label}>{items.map(it => <li key={it.t} className={it.state || 'done'} aria-current={it.state === 'on' ? 'step' : undefined}><span><I name={it.icon} /></span><small className="sr">{it.t}</small>{it.s && <small>{it.s}</small>}</li>)}</ol>;
}
// When a medicine is due: morning, midday, evening, night with the amount under each, as doctors write it (1-0-0-1). at: four amounts, '?' if none was recorded. names: the four words in another language
const dayWords = (at) => window.DB.DAY_PARTS.filter((_, i) => at[i]).map(([, w], i) => (i ? w.toLowerCase() : w)).join(' and ');
function DoseDay({ at, label, names }) {
  return <span className="day4" role="img" aria-label={label || dayWords(at)}>{window.DB.DAY_PARTS.map(([obj, w], i) => <span key={w} className={at[i] ? 'on' : ''}><Obj name={obj} /><b>{at[i] || '0'}</b>{names ? names[i] : w}</span>)}</span>;
}
// a leaf of a calendar, in front of a row: day and month
function Leaf({ d, m }) { return <span className="leaf" aria-hidden="true"><b>{d}</b>{m}</span>; }
// a few faces that overlap, for "3 saved" or "shared with 2"
function Faces({ names }) { return <span className="faces" aria-hidden="true">{names.map(n => <Avatar key={n} name={n}>{n[0]}</Avatar>)}</span>; }
// a line over time, small enough for a row
function Spark({ series, band }) { return <span className="spark" aria-hidden="true"><Trend series={series} band={band} h={34} /></span>; }

// ── The one number ────────────────────────────────────────────
function Big({ label, tone, value, unit }) {
  return <div className="big">{label && <span className={`l ${tone || 'muted'}`}>{label}</span>}<b>{value}</b>{unit && <small>{unit}</small>}</div>;
}
// Where a value lies against its range: a marker on a groove, the target in violet. marks: writes the ends of the target under it
function Range({ value, min, max, lo, hi, small, marks, label }) {
  const pos = (v) => kitClamp((v - min) / (max - min)) * 100, l = pos(lo ?? min), r = pos(hi ?? max);
  return <div className={`range ${small ? 'sm' : ''} ${marks ? 'marked' : ''}`} role="img" aria-label={label}><span className="band" style={{ left: `${Math.max(l, 2)}%`, right: `${Math.max(100 - r, 2)}%` }} /><span className="knob" style={{ left: `${Math.max(5, Math.min(95, pos(value)))}%` }} />{marks && [lo, hi].map((v, i) => v != null && <small key={i} style={{ left: `${Math.max(4, Math.min(96, pos(v)))}%` }}>{v}</small>)}</div>;
}
function Track({ value, max = 100, tone, label }) { return <div className={`track ${tone || ''}`} role="img" aria-label={label}><i style={{ width: `${kitClamp(value / max) * 100}%` }} /></div>; }
// A line over time, with the target range as a faint band
function Trend({ series, band, h = 110, label }) {
  const [lo, hi] = band || [], mn = Math.min(...series, hi ?? Infinity), mx = Math.max(...series, lo ?? -Infinity), pad = (mx - mn || 1) * .4;   // scaled to the line, so a small change shows, and the near edge of the target when every reading is outside it
  const y = (v) => 4 + (1 - kitClamp((v - mn + pad) / (mx - mn + 2 * pad))) * (h - 8);
  return (
    <div className="trend" role="img" aria-label={label}>
      <svg height={h} viewBox={`0 0 100 ${h}`} preserveAspectRatio="none" aria-hidden="true">
        {band && <rect width="100" y={y(band[1] ?? mx + pad)} height={y(band[0] ?? mn - pad) - y(band[1] ?? mx + pad)} rx="2" />}
        {band && band.map((v, i) => v != null && v > mn - pad && v < mx + pad && <line key={i} x2="100" y1={y(v)} y2={y(v)} />)}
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
function Steps({ n, at }) { const hi = React.useContext(Tongue) === 'hi'; return <div className="steps" role="img" aria-label={hi ? `${n} में से चरण ${at + 1}` : `Step ${at + 1} of ${n}`}>{Array.from({ length: n }).map((_, i) => <i key={i} className={i <= at ? 'on' : ''} />)}</div>; }
// events in order: [{ t, s, state: done | on | todo }]
function Line({ items }) { return <ol className="line">{items.map((it, i) => <li key={i} className={it.state || 'done'} aria-current={it.state === 'on' ? 'step' : undefined}><div><span className="t">{it.t}</span>{it.s && <span className="s">{it.s}</span>}</div></li>)}</ol>; }

Object.assign(window, { useTaken, Dial, heroClass, Rings, Way, Signs, Path, DoseDay, dayWords, Leaf, Faces, Spark, Big, Range, Track, Trend, Bars, Beads, Facts, Moment, Steps, Line });

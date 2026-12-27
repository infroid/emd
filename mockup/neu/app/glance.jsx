// glance.jsx — dense, visual data components ("glance" kit).
// Watch-style complications: every element carries a number AND a shape, so a
// screen reads at a glance with very little text.
//   GRings     concentric progress rings (score · doses · move)
//   GArc       240° gauge with a normal band and a value marker
//   GSpark     sparkline with an optional reference band, fluid width
//   GRange     value-vs-reference bar for lab results
//   GDayTrack  today's doses on a 6 AM–11 PM track with a "now" marker
//   GBars      mini bar chart with a goal line
//   GDots      day strip (adherence), GDotGrid (dose matrix)
//   GSeg       proportional segment bar (record mix)
// Every graphic is aria-hidden with a spoken summary on its container.
// Loaded after ui.jsx, before the screens.

const { useMemo: useGlMemo } = React;

const glClamp = (v) => Math.max(0, Math.min(1, v));
const glK = (n) => (n >= 10000 ? Math.round(n / 1000) + 'k' : n >= 1000 ? (n / 1000).toFixed(1).replace(/\.0$/, '') + 'k' : String(n));

// angle in degrees, 0 = 12 o'clock, clockwise
const glPt = (cx, cy, r, a) => { const t = (a * Math.PI) / 180; return [cx + r * Math.sin(t), cy - r * Math.cos(t)]; };
function glArc(cx, cy, r, a0, a1) {
  if (a1 - a0 >= 359.99) a1 = a0 + 359.99;
  const [x0, y0] = glPt(cx, cy, r, a0), [x1, y1] = glPt(cx, cy, r, a1);
  return `M${x0.toFixed(2)} ${y0.toFixed(2)} A${r} ${r} 0 ${a1 - a0 > 180 ? 1 : 0} 1 ${x1.toFixed(2)} ${y1.toFixed(2)}`;
}

// ── Concentric rings ──────────────────────────────────────────────────
function GRings({ rings, size = 120, stroke = 11, gap = 3, children, label }) {
  const c = size / 2;
  return (
    <div className="gl-rings" style={{ width: size, height: size }} role="img" aria-label={label}>
      <svg className="groove-svg" width={size} height={size} viewBox={`0 0 ${size} ${size}`} aria-hidden="true">
        {rings.map((g, i) => {
          const r = c - stroke / 2 - i * (stroke + gap);
          const p = glClamp(g.value / (g.max || 100));
          return (
            <g key={i}>
              <circle className="cut" cx={c} cy={c} r={r} fill="none" strokeWidth={stroke} />
              {p > 0 && <path className="tube" d={glArc(c, c, r, 0, 360 * p)} fill="none" stroke={g.color} strokeWidth={stroke - 2} strokeLinecap="round" />}
            </g>
          );
        })}
      </svg>
      {children && <div className="gl-rings-c" aria-hidden="true">{children}</div>}
    </div>
  );
}

// ── Single progress ring (compact complication) ───────────────────────
function GRing({ value, max = 100, color, size = 40, stroke = 5, children, label, tick }) {
  const c = size / 2, r = c - stroke / 2;
  const p = glClamp(value / max);
  const tk = tick != null ? glPt(c, c, r, 360 * glClamp(tick / max)) : null;
  return (
    <div className="gl-ring" style={{ width: size, height: size }} role={label ? 'img' : undefined} aria-label={label} aria-hidden={label ? undefined : 'true'}>
      <svg className="groove-svg" width={size} height={size} viewBox={`0 0 ${size} ${size}`} aria-hidden="true">
        <circle className="cut" cx={c} cy={c} r={r} fill="none" strokeWidth={stroke} />
        {p > 0 && <path className="tube" d={glArc(c, c, r, 0, 360 * p)} fill="none" stroke={color} strokeWidth={Math.max(2, stroke - 1.5)} strokeLinecap="round" />}
        {tk && <circle cx={tk[0]} cy={tk[1]} r={stroke / 2 - .5} fill="var(--bg-1)" stroke={color} strokeWidth="1.5" />}
      </svg>
      {children != null && <div className="gl-ring-c" aria-hidden="true">{children}</div>}
    </div>
  );
}

// ── 240° gauge ────────────────────────────────────────────────────────
function GArc({ value, min, max, lo, hi, color, size = 116, stroke = 10, children, label }) {
  const c = size / 2, r = c - stroke / 2 - 3, A0 = -120, A1 = 120;
  const at = (v) => A0 + (A1 - A0) * glClamp((v - min) / (max - min));
  const [mx, my] = glPt(c, c, r, at(value));
  return (
    <div className="gl-arc" style={{ width: size, height: size }} role="img" aria-label={label}>
      <svg className="groove-svg" width={size} height={size} viewBox={`0 0 ${size} ${size}`} aria-hidden="true">
        <path className="cut" d={glArc(c, c, r, A0, A1)} fill="none" strokeWidth={stroke} strokeLinecap="round" />
        {lo != null && hi != null && <path d={glArc(c, c, r, at(lo), at(hi))} fill="none" stroke="var(--gl-ok)" strokeOpacity=".3" strokeWidth={stroke} />}
        <path className="tube" d={glArc(c, c, r, A0, Math.max(A0 + .5, at(value)))} fill="none" stroke={color} strokeWidth={stroke - 2} strokeLinecap="round" />
        <circle className="bead" cx={mx} cy={my} r={stroke / 2 + 2.5} stroke={color} strokeWidth="2.5" />
      </svg>
      {children && <div className="gl-arc-c" aria-hidden="true">{children}</div>}
    </div>
  );
}

// ── Sparkline (fluid width; dot drawn in HTML so it never distorts) ───
function GSpark({ series, color, band, h = 28, label, goal }) {
  const W = 100;
  const g = useGlMemo(() => {
    const ext = [...series, ...(band || []), ...(goal != null ? [goal] : [])];
    let mn = Math.min(...ext), mx = Math.max(...ext);
    const pad = (mx - mn || 1) * .12; mn -= pad; mx += pad;
    const px = (i) => (i / (series.length - 1)) * W;
    const py = (v) => 2 + (1 - (v - mn) / (mx - mn)) * (h - 4);
    const pts = series.map((v, i) => `${px(i).toFixed(2)},${py(v).toFixed(2)}`).join(' ');
    return { pts, py, last: { x: 100, y: py(series[series.length - 1]) } };
  }, [series, band, goal, h]);
  return (
    <div className="gl-spark" style={{ height: h }} role={label ? 'img' : undefined} aria-label={label} aria-hidden={label ? undefined : 'true'}>
      <svg width="100%" height={h} viewBox={`0 0 ${W} ${h}`} preserveAspectRatio="none" aria-hidden="true">
        {band && <rect x="0" width={W} y={g.py(band[1])} height={Math.max(1, g.py(band[0]) - g.py(band[1]))} fill="var(--gl-ok)" fillOpacity=".13" />}
        {goal != null && <line x1="0" x2={W} y1={g.py(goal)} y2={g.py(goal)} stroke="var(--fg-muted)" strokeDasharray="2 2" strokeWidth="1" vectorEffect="non-scaling-stroke" />}
        <polyline className="wire" points={g.pts} fill="none" stroke={color} strokeWidth="1.8" strokeLinejoin="round" strokeLinecap="round" vectorEffect="non-scaling-stroke" />
      </svg>
      <span className="gl-spark-dot" style={{ top: g.last.y, background: color }} />
    </div>
  );
}

// ── Value vs reference range ──────────────────────────────────────────
function GRange({ value, min, max, lo, hi, tone = 'ok', label }) {
  const pos = (v) => glClamp((v - min) / (max - min)) * 100;
  const l = pos(lo != null ? lo : min), r = pos(hi != null ? hi : max);
  return (
    <div className={`gl-range ${tone}`} role="img" aria-label={label}>
      <span className="band" style={{ left: `${l}%`, width: `${r - l}%` }} />
      <span className="mk" style={{ left: `${pos(value)}%` }} />
    </div>
  );
}

// ── Today's doses on a day track ──────────────────────────────────────
const glHr = (h) => (h === 12 ? '12p' : h < 12 ? `${h}a` : `${h - 12}p`);
function GDayTrack({ items, now, start = 6 * 60, end = 23 * 60, label }) {
  const pos = (m) => glClamp((m - start) / (end - start)) * 100;
  return (
    <div className="gl-day" role="img" aria-label={label}>
      <div className="gl-day-rail"><i style={{ width: `${pos(now)}%` }} /></div>
      {[6, 9, 12, 15, 18, 21].map((h) => <span key={h} className="gl-day-tick" style={{ left: `${pos(h * 60)}%` }}><em>{glHr(h)}</em></span>)}
      <span className="gl-day-now" style={{ left: `${pos(now)}%` }}><em>now</em></span>
      {items.map((it) => (
        <span key={it.id} className={`gl-day-dot ${it.state}`} style={{ left: `${pos(it.at)}%` }}>
          {it.state === 'taken' ? <i className="bi bi-check-lg" /> : it.state === 'overdue' ? <b>!</b> : null}
        </span>
      ))}
    </div>
  );
}

// ── Mini bars with a goal line ────────────────────────────────────────
function GBars({ series, goal, color, h = 30, label }) {
  const mx = Math.max(goal || 0, ...series) * 1.08;
  return (
    <div className="gl-bars" style={{ height: h }} role={label ? 'img' : undefined} aria-label={label} aria-hidden={label ? undefined : 'true'}>
      {goal != null && <span className="goal" style={{ bottom: `${(goal / mx) * 100}%` }} />}
      {series.map((v, i) => <i key={i} className={goal != null && v < goal ? 'low' : ''} style={{ height: `${Math.max(6, (v / mx) * 100)}%`, '--c': color }} />)}
    </div>
  );
}

// ── Day strip: 0 = missed, 0..1 = partial, 1 = all taken ─────────────
function GDots({ values, labels, color = 'var(--gl-meds)', label }) {
  return (
    <div className="gl-dots" role="img" aria-label={label}>
      {values.map((v, i) => (
        <span key={i} className="gl-dot-col">
          <span className={`gl-dot ${v >= 1 ? 'full' : v > 0 ? 'part' : 'none'}`} style={{ '--c': color, '--p': `${Math.round(v * 100)}%` }} />
          {labels && <em>{labels[i]}</em>}
        </span>
      ))}
    </div>
  );
}

// ── Dose matrix: rows = dose times, cols = days ───────────────────────
function GDotGrid({ grid, color = 'var(--gl-meds)', label }) {
  return (
    <div className="gl-grid" role="img" aria-label={label} style={{ gridTemplateColumns: `repeat(${grid[0].length}, 1fr)` }}>
      {grid.flatMap((row, r) => row.map((v, c) => <i key={`${r}-${c}`} className={v ? 'on' : 'off'} style={{ '--c': color }} />))}
    </div>
  );
}

// ── Proportional segment bar ──────────────────────────────────────────
function GSeg({ parts, label, h = 8 }) {
  return (
    <div className="gl-seg" style={{ height: h }} role="img" aria-label={label}>
      {parts.filter((p) => p.v > 0).map((p, i) => <i key={i} style={{ flexGrow: p.v, '--c': p.color }} />)}
    </div>
  );
}

// ── Horizontal stepper (orders, claims) ──────────────────────────────
function GSteps({ steps, at, done }) {
  return (
    <ol className="gl-steps" aria-label={`Step ${Math.min(at + 1, steps.length)} of ${steps.length}`}>
      {steps.map(([what, when], i) => {
        const st = i < at || done ? 'done' : i === at ? 'now' : 'todo';
        return (
          <li key={i} className={st} aria-current={st === 'now' ? 'step' : undefined}>
            <span className="nd" aria-hidden="true">{st === 'done' ? <i className="bi bi-check-lg" /> : null}</span>
            <span className="wh">{what}</span>
            <span className="tm">{when}</span>
          </li>
        );
      })}
    </ol>
  );
}

// ── Launcher grid: icon + short label (+ badge) ──────────────────────
function GLaunch({ items, cols = 4 }) {
  return (
    <div className="gl-launch" style={{ gridTemplateColumns: `repeat(${cols}, minmax(0, 1fr))` }}>
      {items.filter(Boolean).map((it) => (
        <button key={it.label} type="button" className={`gl-la ${it.danger ? 'danger' : ''}`} onClick={it.onClick} aria-label={it.aria || `${it.label}${it.badge != null ? ', ' + it.badge : ''}`}>
          <span className={`ic ico tone-${it.tone || 'gray'}`} aria-hidden="true">
            {it.img ? <img src={it.img} alt="" /> : <I name={it.icon} />}
            {it.badge != null && <b className={it.alert ? 'al' : ''}>{it.badge}</b>}
          </span>
          <span className="lb">{it.label}</span>
        </button>
      ))}
    </div>
  );
}

// ── Facts strip: n equal cells, number over caps label ───────────────
function GFacts({ items }) {
  return (
    <div className="gl-facts" style={{ gridTemplateColumns: `repeat(${items.length}, minmax(0, 1fr))` }}>
      {items.map(([v, k, icon]) => <div key={k}><span className="gl-num">{icon && <I name={icon} aria-hidden="true" />}{v}</span><span className="gl-cap">{k}</span></div>)}
    </div>
  );
}

// ── Card header: caps label + optional action ─────────────────────────
function GHead({ icon, children, action, onAction, color }) {
  return (
    <div className="gl-h">
      <span className="gl-h-k">{icon && <I name={icon} style={{ color }} aria-hidden="true" />}{children}</span>
      {action && <button type="button" className="gl-h-a" onClick={onAction}>{action}<I name="chevron-right" aria-hidden="true" /></button>}
    </div>
  );
}

Object.assign(window, { GRings, GRing, GArc, GSpark, GRange, GDayTrack, GBars, GDots, GDotGrid, GSeg, GHead, GSteps, GLaunch, GFacts, glK, glHr });

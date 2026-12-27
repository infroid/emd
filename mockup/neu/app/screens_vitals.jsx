// screens_vitals.jsx — per-metric trend screen with a 14-day sparkline,
// reading history, and a "log a reading" sheet. Linked from Home rings,
// the Wellness vault category, and the body map.

const { useState, useMemo, useRef, useEffect } = React;

// SVG sparkline with soft area fill and a highlighted last point.
function Sparkline({ series, color = 'var(--accent-text)', width = 300, height = 96 }) {
  const { pts, area, last } = useMemo(() => {
    const min = Math.min(...series), max = Math.max(...series);
    const span = max - min || 1;
    const px = (i) => 6 + (i / (series.length - 1)) * (width - 12);
    const py = (v) => 8 + (1 - (v - min) / span) * (height - 20);
    const pts = series.map((v, i) => `${px(i).toFixed(1)},${py(v).toFixed(1)}`).join(' ');
    const area = `${px(0).toFixed(1)},${height - 4} ${pts} ${px(series.length - 1).toFixed(1)},${height - 4}`;
    return { pts, area, last: { x: px(series.length - 1), y: py(series[series.length - 1]) } };
  }, [series, width, height]);
  const gid = useMemo(() => 'sg' + Math.random().toString(36).slice(2, 8), []);
  return (
    <svg width="100%" viewBox={`0 0 ${width} ${height}`} style={{ display: 'block' }}>
      <defs>
        <linearGradient id={gid} x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stopColor={color} stopOpacity="0.22" />
          <stop offset="100%" stopColor={color} stopOpacity="0" />
        </linearGradient>
      </defs>
      <polygon points={area} fill={`url(#${gid})`} />
      <polyline points={pts} fill="none" stroke={color} strokeWidth="2.5" strokeLinejoin="round" strokeLinecap="round" />
      <circle cx={last.x} cy={last.y} r="5" fill={color} stroke="var(--bg-1)" strokeWidth="2.5" />
    </svg>
  );
}

const VITAL_ORGAN = { hr: 'heart', bp: 'arteries', glucose: 'stomach', weight: 'cellular', steps: 'muscle', temp: 'lymph' };

function ScreenVitalDetail({ nav, params }) {
  const { VITALS } = window.DB;
  const key = (params && params.metric) || 'hr';
  const base = VITALS[key] || VITALS.hr;
  const [series, setSeries] = useState(base.series);
  const [current, setCurrent] = useState(base.current);
  const [logOpen, setLogOpen] = useState(false);
  const [draft, setDraft] = useState('');
  const logInput = useRef(null);
  useEffect(() => { if (logOpen && logInput.current) logInput.current.focus(); }, [logOpen]);
  const nums = series;
  const avg = (nums.reduce((a, b) => a + b, 0) / nums.length);
  const fmt = (n) => key === 'weight' || key === 'temp' ? n.toFixed(1) : Math.round(n).toLocaleString();
  const organKey = VITAL_ORGAN[key];
  const organ = organKey && window.DB.ORGANS[organKey];

  const reading = parseFloat(String(draft).replace(/[^\d.]/g, ''));
  const canSave = reading > 0;
  const saveLog = () => {
    if (!canSave) return;
    setSeries(s => [...s.slice(1), reading]);
    setCurrent(key === 'steps' ? Math.round(reading).toLocaleString() : String(reading));
    setLogOpen(false);
    nav.toast(`${base.label} logged`, 'check-circle-fill');
  };

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={base.label} trailing={<MIconBtn icon="plus-lg" onClick={() => { setDraft(''); setLogOpen(true); }} ariaLabel="Log reading" />} />
      <div className="scroll">
        {(() => {
          const v = parseFloat(String(current).replace(/,/g, ''));
          const [mn, mx] = base.scale || [Math.min(...nums) * .8, Math.max(...nums) * 1.2];
          const cs = window.DB.clinicalState(base.status);
          const col = `var(--gl-${{ hr: 'heart', bp: 'bp', glucose: 'glucose', weight: 'weight', steps: 'move', temp: 'temp' }[key] || 'meds'})`;
          const lo = base.band ? base.band[0] : base.goal != null && key === 'steps' ? base.goal : null;
          const hi = base.band ? base.band[1] : base.goal != null && key === 'steps' ? mx : null;
          return (
            <section className="gl-card" aria-label={`${base.label} now`} style={{ marginBottom: 12 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
                <GArc value={v} min={mn} max={mx} lo={lo} hi={hi} color={col} size={124} label={`${base.label} ${current} ${base.unit}. ${base.ref}`}>
                  <span className="gl-num" style={String(current).length > 4 ? { fontSize: 21 } : undefined}>{current}</span><span className="u">{base.unit}</span>
                </GArc>
                <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <span>{cs ? <ResultChip state={cs}>{base.status}</ResultChip> : <MStatus tone={base.tone} dot={false}>{base.status}</MStatus>}</span>
                  <span style={{ fontSize: 13, fontWeight: 600, color: 'var(--fg-1)', lineHeight: 1.35 }}>{base.ref}</span>
                  <span style={{ fontSize: 12, color: 'var(--fg-muted)' }}>{base.source}</span>
                </div>
              </div>
              <div className="gl-trend">
                <div style={{ display: 'flex', flexWrap: 'wrap', justifyContent: 'space-between', alignItems: 'baseline', gap: '4px 12px', marginBottom: 8 }}>
                  <span className="gl-cap">14 days</span>
                  <span className="gl-trend-k">
                    <span><em>Low</em>{fmt(Math.min(...nums))}</span><span><em>Avg</em>{fmt(avg)}</span><span><em>High</em>{fmt(Math.max(...nums))}</span>
                  </span>
                </div>
                {key === 'steps'
                  ? <GBars series={series} goal={base.goal} color={col} h={64} label={`Daily steps over 14 days against an ${base.goal} goal`} />
                  : <GSpark series={series} color={col} band={base.band} goal={base.goal} h={72} label={`${base.label} over 14 days, low ${fmt(Math.min(...nums))}, high ${fmt(Math.max(...nums))}`} />}
              </div>
            </section>
          );
        })()}

        <MBanner tone={base.tone === 'amber' ? 'warn' : 'info'} title="What this means">{base.insight}</MBanner>

        <div className="spacer-16" />
        <SectionLabel action="Log" onAction={() => { setDraft(''); setLogOpen(true); }}>Recent readings</SectionLabel>
        <section className="gl-card gl-rows" style={{ marginBottom: 14 }} aria-label="Recent readings">
          {base.readings.map(([v, when], i) => (
            <div key={i} className="gl-r"><span className="w">{when}</span><span className="gl-num">{v}</span></div>
          ))}
        </section>

        {organ && (
          <button className="method-card" onClick={() => nav.push('organ', { key: organKey })} style={{ marginBottom: 12 }}>
            <Obj src={organ.obj} size={40} />
            <div style={{ flex: 1 }}><p className="mc-t">See {organ.label.toLowerCase()} in body map</p><p className="mc-s">Score {organ.score} · {organ.status}</p></div>
            <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
          </button>
        )}

        <MButton variant="primary" block icon="plus-lg" onClick={() => { setDraft(''); setLogOpen(true); }}>Log a reading</MButton>
      </div>

      {logOpen && (
        <BottomSheet title={`Log ${base.label.toLowerCase()}`} sub={key === 'bp' ? 'Enter your systolic reading (top number).' : `What does your ${base.source.split('·')[0].trim().toLowerCase()} say right now?`} modal onClose={() => setLogOpen(false)}>
          <div className="m-field">
            <label htmlFor="vital-add">{base.label} ({base.unit})</label>
            <input id="vital-add" ref={logInput} type="number" inputMode="decimal" placeholder={String(nums[nums.length - 1])} value={draft} onChange={e => setDraft(e.target.value)} onKeyDown={e => { if (e.key === 'Enter') { e.preventDefault(); saveLog(); } }} />
            <span className="help">Added to today — your trend updates instantly.</span>
          </div>
          <div className="spacer-12" />
          <MButton variant="primary" block iconRight="check-lg" onClick={saveLog} disabled={!canSave}>Save reading</MButton>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

// ── Vitals hub — every tracked metric as one complication ────────────
const VITAL_META = { hr: ['heart-fill', 'heart'], bp: ['activity', 'bp'], glucose: ['droplet-fill', 'glucose'], weight: ['speedometer2', 'weight'], steps: ['person-walking', 'move'], temp: ['thermometer-half', 'temp'] };
function ScreenVitals({ nav }) {
  const { VITALS } = window.DB;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Vitals" trailing={<MIconBtn icon="plus-lg" ariaLabel="Log a reading" onClick={() => nav.push('vitalDetail', { metric: 'bp' })} />} />
      <div className="scroll">
        <div className="gl-tiles">
          {Object.keys(VITALS).map((k) => {
            const b = VITALS[k]; const [icon, c] = VITAL_META[k] || ['activity', 'meds']; const col = `var(--gl-${c})`;
            const st = window.DB.clinicalState(b.status); const off = st && st !== 'normal';
            return (
              <button key={k} type="button" className="gl-tile gl-vtile" onClick={() => nav.push('vitalDetail', { metric: k })} aria-label={`${b.label}: ${b.current} ${b.unit}, ${b.status}. ${b.ref}`}>
                <span className="gl-cap"><I name={icon} style={{ color: col, marginRight: 5 }} aria-hidden="true" />{({ bp: 'BP', glucose: 'Glucose', temp: 'Temp', hr: 'Heart rate' })[k] || b.label}<span className={`flag ${off ? '' : 'ok'}`} aria-hidden="true"><I name={off ? 'caret-up-fill' : 'check-lg'} /></span></span>
                <span className="gl-num" style={off ? { color: 'var(--warn-fg)' } : undefined}>{b.current}<small>{b.unit}</small></span>
                {k === 'steps' ? <GBars series={b.series} goal={b.goal} color={col} h={30} /> : <GSpark series={b.series} color={col} band={b.band} goal={b.goal} h={30} />}
                <span className="sub">{b.ref.split('·').pop().trim()}</span>
              </button>
            );
          })}
        </div>
        <p className="legal-foot">14-day trends · shaded band is your target range</p>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenVitalDetail, ScreenVitals, Sparkline });

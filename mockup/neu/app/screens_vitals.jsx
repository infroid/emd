// screens_vitals.jsx: all vitals (the one outside its target first), one vital in detail, and logging a reading.

const { useState, useRef, useEffect } = React;

// Only stops a slip of the finger, such as 1120 for 112. For a clinician to confirm
const CAN_BE = { bp: [50, 300], hr: [20, 300], glucose: [10, 1000], weight: [1, 500], temp: [25, 45], steps: [0, 100000] };

// Log a reading. Without a metric it first asks which one
function LogSheet({ metric, onClose, nav }) {
  const { VITALS, vitalNow, logVital } = window.DB;
  const [key, setKey] = useState(metric), [top, setTop] = useState(''), [low, setLow] = useState(''), [tried, setTried] = useState(false);
  const first = useRef(null);
  useEffect(() => { if (key && first.current) first.current.focus(); }, [key]);
  if (!key) {
    return (
      <BottomSheet title="What did you measure?" onClose={onClose}>
        {Object.keys(VITALS).map(k => { const v = vitalNow(k); return <MRow key={k} icon={v.icon} title={v.name} value={v.current} unit={v.unit} onClick={() => setKey(k)} />; })}
      </BottomSheet>
    );
  }
  const v = vitalNow(key), bp = key === 'bp', [least, most] = CAN_BE[key], fits = (s, a, b) => (s.trim() === '' || isNaN(s) ? 'Enter a number' : +s < a || +s > b ? 'Check this number' : undefined);
  const wrong = { top: fits(top, least, most), low: bp ? fits(low, 20, 200) || (+low >= +top ? 'Must be the lower one' : undefined) : undefined };
  const save = () => {
    if (wrong.top || wrong.low) { setTried(true); return; }
    logVital(key, parseFloat(top), bp ? parseFloat(low) : undefined);
    onClose(); nav.toast(`${v.name} saved`);
  };
  const input = (label, value, set, bad, ref) => <MField label={label} innerRef={ref} type="number" inputMode="decimal" value={value} error={tried ? bad : undefined} onChange={e => set(e.target.value)} onKeyDown={e => { if (e.key === 'Enter') { e.preventDefault(); save(); } }} />;
  return (
    <BottomSheet title={v.name} sub={`Last was ${v.current} ${v.unit}`} onClose={onClose} foot={<MButton block onClick={save}>Save</MButton>}>
      {bp ? <div className="two">{input('Top number', top, setTop, wrong.top, first)}{input('Bottom number', low, setLow, wrong.low)}</div> : input(`${{ glucose: 'Fasting reading', hr: 'Reading at rest' }[key] || 'Reading'} in ${v.unit}`, top, setTop, wrong.top, first)}
    </BottomSheet>
  );
}

const VITAL_ORGAN = { hr: 'heart', bp: 'arteries', glucose: 'stomach', weight: 'cellular', steps: 'muscle', temp: 'lymph' };

function ScreenVitalDetail({ nav, params }) {
  const key = window.DB.VITALS[params && params.metric] ? params.metric : 'hr';
  const v = window.DB.vitalNow(key), [log, setLog] = useState(false);
  const meals = key === 'glucose' || key === 'weight', organ = window.DB.ORGANS[VITAL_ORGAN[key]] && VITAL_ORGAN[key];
  const [mn, mx] = v.scale, steps = key === 'steps', span = steps ? '14 days' : '14 readings', low = Math.min(...v.series), high = Math.max(...v.series), f = (n) => n.toLocaleString();
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={v.name} />
      <div className="scroll">
        <Dial size={240} value={v.n} min={mn} max={steps ? v.goal : mx} lo={steps ? undefined : v.lo ?? undefined} hi={steps ? undefined : v.hi ?? undefined} tone={v.off ? 'watch' : 'done'} label={`${v.name} ${v.current} ${v.unit}. ${v.band ? `${v.words || 'Within your target'}, ${v.target}` : `Your goal is ${v.target}`}`}>
          <span className="n">{v.current}</span><span className="s">{v.unit}</span>
        </Dial>
        <p className="center gap-t">{v.words && <span className="warn strong">{v.words}<br /></span>}<span className="muted">{v.band ? 'Your target is' : 'Your goal is'} {v.target}</span></p>

        <SectionLabel>Last {span}</SectionLabel>
        {steps ? <Bars series={v.series} goal={v.goal} label={`Steps each day for 14 days, from ${f(low)} to ${f(high)}`} />
          : <Trend series={v.series} band={v.band} label={`${span}, from ${f(low)} to ${f(high)} ${v.unit}`} />}
        <p className="small muted gap-t">{window.DB.vitalSpan(v)}</p>

        {(v.due || meals) && <><div className="gap-m" /><Slab>
          {v.due && <MRow icon="calendar-check" title="A1c recheck" sub={v.due} onClick={() => nav.push('specialtyDocs', { spec: 'Endocrinology' })} />}
          <MRow icon="egg-fried" title="Meal plan" sub="1,820 kcal a day, for diabetes" onClick={() => nav.push('dietSheet')} />
        </Slab></>}

        <SectionLabel action={organ && 'Body map'} onAction={() => nav.push('organ', { key: organ })}>Readings</SectionLabel>
        <Slab><KV rows={v.readings.slice(0, 4).map(([value, when]) => [when.replace(' · ', ', '), value])} /></Slab>
        <p className="small muted gap-t">From your {v.source.split(' · ')[0].toLowerCase().replace(' + ', ' and ')}</p>
      </div>
      <Foot><MButton block onClick={() => setLog(true)}>Log a reading</MButton></Foot>
      {log && <LogSheet nav={nav} metric={key} onClose={() => setLog(false)} />}
    </>
  );
}

// One vital as a small dial: how far round shows where it lies, violet is the target
const vitalRing = (v, open) => ({
  n: v.current, u: v.unit, label: v.name, s: v.words, tone: v.off ? 'watch' : 'done', onClick: open,
  aria: `${v.name} ${v.current} ${v.unit}. ${v.words || (v.band ? 'In your target' : 'Goal')}, ${v.target}`,
  value: v.n, min: v.key === 'steps' ? 0 : v.scale[0], max: v.key === 'steps' ? v.goal : v.scale[1], ...(v.band ? { lo: v.lo ?? undefined, hi: v.hi ?? undefined } : {}),
});

function ScreenVitals({ nav }) {
  const { VITALS, vitalNow } = window.DB, [log, setLog] = useState(false);
  const all = Object.keys(VITALS).map(vitalNow), hero = all.find(v => v.off), open = (v) => () => nav.push('vitalDetail', { metric: v.key });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Vitals" trailing={<MIconBtn icon="plus-lg" ariaLabel="Log a reading" onClick={() => setLog(true)} />} />
      <div className="scroll">
        {hero && <>
          <Dial size={230} value={hero.n} min={hero.scale[0]} max={hero.scale[1]} lo={hero.lo ?? undefined} hi={hero.hi ?? undefined} tone="watch" onClick={open(hero)} label={vitalRing(hero).aria}>
            <span className="s">{hero.name}</span><span className="n">{hero.current}</span><span className="s">{hero.unit}</span>
          </Dial>
          <p className="center gap-t"><span className="warn strong">{hero.words}</span><br /><span className="muted">{hero.target}</span></p>
          <div className="gap-l" />
        </>}
        <Rings items={all.filter(v => v !== hero).map(v => vitalRing(v, open(v)))} />
      </div>
      {log && <LogSheet nav={nav} onClose={() => setLog(false)} />}
    </>
  );
}

Object.assign(window, { ScreenVitalDetail, ScreenVitals, LogSheet, vitalRing });

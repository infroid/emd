// screens_vitals.jsx: all vitals (the one outside its target first), one vital in detail, and logging a reading.

const { useState, useRef, useEffect } = React;

// Only stops a slip of the finger, such as 1120 for 112. For a clinician to confirm
const CAN_BE = { bp: [50, 300], hr: [20, 300], glucose: [10, 1000], weight: [1, 500], temp: [25, 45], steps: [0, 100000] };

// What each one is measured with or seen as, and the device a reading came from
const VITAL_FROM = { hr: 'watch', steps: 'watch' };

// Log a reading. Without a metric it first asks which one
function LogSheet({ metric, onClose, nav }) {
  const { VITALS, vitalNow, logVital } = window.DB;
  const [key, setKey] = useState(metric), [top, setTop] = useState(''), [low, setLow] = useState(''), [tried, setTried] = useState(false);
  const first = useRef(null);
  useEffect(() => { if (key && first.current) first.current.focus(); }, [key]);
  if (!key) {
    return (
      <BottomSheet title="What did you measure?" onClose={onClose}>
        <div className="gap-s" /><Keys big items={Object.keys(VITALS).map(k => { const v = vitalNow(k); return { obj: v.obj, label: v.name, s: v.current, aria: `${v.name}, last ${v.current} ${v.unit}`, onClick: () => setKey(k) }; })} />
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
    <BottomSheet title={v.name} onClose={onClose} foot={<MButton block onClick={save}>Save</MButton>}>
      <Rings cols={1} size={116} items={[{ ...vitalRing(v), n: null, obj: v.obj, label: `Last ${v.current} ${v.unit}`, s: '', aria: `Last ${v.current} ${v.unit}` }]} />
      <div className="gap-m" />
      {bp ? <div className="two">{input('Top number', top, setTop, wrong.top, first)}{input('Bottom number', low, setLow, wrong.low)}</div> : input(`${{ glucose: 'Fasting reading', hr: 'Reading at rest' }[key] || 'Reading'} in ${v.unit}`, top, setTop, wrong.top, first)}
    </BottomSheet>
  );
}

const VITAL_ORGAN = { hr: 'heart', bp: 'arteries', glucose: 'stomach', weight: 'cellular', steps: 'muscle', temp: 'lymph' };

function ScreenVitalDetail({ nav, params }) {
  const key = window.DB.VITALS[params && params.metric] ? params.metric : 'hr';
  const v = window.DB.vitalNow(key), [log, setLog] = useState(false);
  const meals = key === 'glucose' || key === 'weight', part = window.DB.ORGANS[VITAL_ORGAN[key]];
  const steps = key === 'steps', span = steps ? '14 days' : '14 readings', dec = key === 'weight' || key === 'temp' ? 1 : 0, f = (n) => n.toLocaleString('en-US', { minimumFractionDigits: dec, maximumFractionDigits: dec });
  const mean = (list) => f(list.reduce((a, b) => a + b, 0) / list.length), low = f(Math.min(...v.series)), high = f(Math.max(...v.series)), hits = v.series.filter(x => x >= v.goal).length;
  const facts = key === 'bp' ? [[`${mean(v.series)}/${mean(v.series2)}`, 'Average'], [`${low} to ${high}`, 'Top number']]
    : [[mean(v.series), 'Average'], [low, 'Lowest'], [high, 'Highest'], steps ? [`${hits} of 14`, 'Goal met'] : key === 'weight' && [window.DB.bmiNow(), 'BMI']].filter(Boolean);
  const from = v.source.split(' \u00b7 ')[0].replace(' + ', ' and '), days = (v.due || '').match(/\d+/);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={v.name} />
      <div className="scroll">
        <Dial size={240} {...vitalDial(v)}>
          <span className={heroClass(v.current)}>{v.current}</span><span className="s">{v.unit}</span>
        </Dial>
        <p className="center gap-t">{v.words && <span className="warn strong">{v.words}<br /></span>}<span className="muted">{v.band ? 'Target ' : 'Goal '}{v.target}</span></p>

        <SectionLabel>Last {span}</SectionLabel>
        {steps ? <Bars series={v.series} goal={v.goal} label={`Steps each day for 14 days. ${window.DB.vitalSpan(v)}`} />
          : <Trend series={v.series} band={v.band} label={`Last ${span}. ${window.DB.vitalSpan(v)}`} />}
        <div className="gap-m" />
        <Facts items={facts} />

        {(v.due || meals) && <><div className="gap-l" /><Slab>
          {v.due && <MRow pic="lab" title="HbA1c recheck" end={days && <Leaf d={days[0]} m="days" />} ariaLabel={`HbA1c recheck, ${v.due.toLowerCase()}`} chev={false} onClick={() => nav.push('specialtyDocs', { spec: 'Endocrinology' })} />}
          <MRow pic="calorie" title="Meal plan" value="1,820" unit="kcal" ariaLabel="Meal plan, 1,820 kcal a day, for diabetes" onClick={() => nav.push('dietSheet')} />
        </Slab></>}

        <SectionLabel>Readings</SectionLabel>
        <Slab>
          <MRow pic={VITAL_FROM[key] || v.obj} title={from} />
          <KV rows={v.readings.slice(0, 4).map(([value, when]) => [when.replace(' · ', ', '), value.replace(` ${v.unit}`, '')])} />
        </Slab>
        {part && <Slab><MRow pic={part.obj} title={part.label} sub="Body map" onClick={() => nav.push('organ', { key: VITAL_ORGAN[key] })} /></Slab>}
        {v.insight && <MDisclosure label="In words">{v.insight}</MDisclosure>}
      </div>
      <Foot><MButton block onClick={() => setLog(true)}>Log a reading</MButton></Foot>
      {log && <LogSheet nav={nav} metric={key} onClose={() => setLog(false)} />}
    </>
  );
}

// One vital as a small dial: how far round shows where it lies, violet is the target
const vitalRing = (v, open) => ({
  n: v.current, u: v.unit, label: v.name, s: v.words || (v.goal && `Goal ${v.goal.toLocaleString()}`), tone: v.off ? 'watch' : 'done', onClick: open,
  aria: `${v.name} ${v.current} ${v.unit}. ${v.words || (v.band ? 'In your target' : 'Not there yet')}, ${v.band ? 'target' : 'goal'} ${v.target}`,
  value: v.n, min: v.key === 'steps' ? 0 : v.scale[0], max: v.key === 'steps' ? v.goal : v.scale[1], ...(v.band ? { lo: v.lo ?? undefined, hi: v.hi ?? undefined } : v.key === 'weight' ? { hi: v.goal } : {}),   // a weight above its goal must not look like a goal half reached
});
// the same reading on a large dial
const vitalDial = (v) => { const { value, min, max, lo, hi, tone, aria } = vitalRing(v); return { value, min, max, lo, hi, tone, label: aria }; };

function ScreenVitals({ nav }) {
  const { VITALS, vitalNow } = window.DB, [log, setLog] = useState(false);
  const all = Object.keys(VITALS).map(vitalNow), hero = all.find(v => v.off), open = (v) => () => nav.push('vitalDetail', { metric: v.key });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Vitals" trailing={<MIconBtn icon="plus-lg" ariaLabel="Log a reading" onClick={() => setLog(true)} />} />
      <div className="scroll">
        {hero && <>
          <Dial size={230} {...vitalDial(hero)} onClick={open(hero)}>
            <span className="s">{hero.name}</span><span className={heroClass(hero.current)}>{hero.current}</span><span className="s">{hero.unit}</span>
          </Dial>
          <p className="center gap-t"><span className="warn strong">{hero.words}</span><br /><span className="muted">Target {hero.target}</span></p>
          <div className="gap-l" />
        </>}
        <Rings items={all.filter(v => v !== hero).map(v => vitalRing(v, open(v)))} />
      </div>
      {log && <LogSheet nav={nav} onClose={() => setLog(false)} />}
    </>
  );
}

Object.assign(window, { ScreenVitalDetail, ScreenVitals, LogSheet, vitalRing, vitalDial });

// screens_track.jsx: tracking everything, the morning brief, research, and what runs where. New in the PRD of 28 Dec 2026.
// Made only of parts from ui.jsx and kit.jsx. All readings, targets and studies are samples: a clinician has to check targets and wording.

const { useState: useT } = React;
const TBack = ({ nav }) => <MBack onClick={() => (nav.stackKeys().length > 1 ? nav.pop() : nav.reset('home'))} />;
const nights = [6.1, 7.2, 6.8, 5.9, 7.4, 7.9, 6.5, 6.2, 7.1, 6.9, 7.3, 6.4, 7.0, 6.7];

// One entry per topic. A topic with an open alert never looks fine: its ring takes the state of its worst measure.
// top: the measure on top, either a vital of the app or its own number. more: the others, each with its object, its age and whose target.
// ring: 1 on target, 0 no target set. never: asked for and never measured, and it says so. Cycle is off until somebody switches it on
const TOPICS = [
  { key: 'glucose', obj: 'glucose', name: 'Glucose', s: 'Above target', tone: 'watch', top: 'glucose', more: [{ n: '6.4', u: '%', label: 'HbA1c', s: 'March', ring: 1, to: 'labs' }], never: [['lab', 'After meals']] },
  { key: 'checks', obj: 'calendar', name: 'Check-ups', s: 'Eye check late', tone: 'watch', more: [{ obj: 'eye', label: 'Eyes', s: '2 months late', tone: 'watch', ring: 1, to: 'todo' }, { obj: 'shoe', label: 'Feet', s: 'February', ring: 1 }, { obj: 'jaw', label: 'Teeth', s: 'April', ring: 1 }, { obj: 'vial', label: 'Flu vaccine', s: 'October', ring: 1 }], never: [['kidney', 'Kidney test']] },
  { key: 'heart', obj: 'heart', name: 'Heart', top: 'bp', more: [{ n: '68', u: 'bpm', label: 'At rest', s: 'Today', ring: 1, to: 'hr' }, { n: '92', u: 'mg/dL', label: 'LDL', s: '10 June', ring: 1, to: 'lipid' }], never: [['heartmonitor', 'ECG']] },
  { key: 'sleep', obj: 'moon', name: 'Sleep' },
  { key: 'move', obj: 'shoe', name: 'Moving', top: 'steps', more: [{ n: '95', u: 'min', label: 'Exercise', s: 'This week', ring: .65 }] },
  { key: 'body', obj: 'scale', name: 'Body', top: 'weight', more: [{ n: '92', u: 'cm', label: 'Waist', s: 'No target', ring: 0 }, { n: '36.8', u: '°C', label: 'Temperature', s: 'Today', ring: 1, to: 'temp' }] },
  { key: 'food', obj: 'calorie', name: 'Food', top: { v: '1.4', u: 'L of water', n: 1.4, min: 0, max: 2.5, t: 'Your goal is 2.5 L' }, more: [{ n: '1,240', u: 'kcal', label: 'Food', s: 'Today', ring: .7 }] },
  { key: 'mind', obj: 'brain', name: 'Mind', top: { v: 'Good', u: 'mood this week', n: 4, min: 0, max: 5, t: 'From your morning answers' }, more: [{ obj: 'smile', label: 'Energy', s: 'Good', ring: 1 }, { obj: 'neutral', label: 'Stress', s: 'A little', ring: 1 }] },
  { key: 'breath', obj: 'lungs', name: 'Breathing', top: { v: '97', u: '% oxygen', n: 97, min: 85, max: 100, lo: 95, hi: 100, t: "Dr. Desai's target, 95 or more" }, more: [{ obj: 'inhaler', label: 'Inhaler', s: '2 this week', ring: 1, to: 'rx' }] },
  { key: 'meds', obj: 'pillbottle', name: 'Medicines' }, { key: 'labs', obj: 'lab', name: 'Tests' },
  { key: 'signs', obj: 'thermometer', name: 'Symptoms', plain: true, more: [{ obj: 'dizzy', label: 'Headache', s: 'Tuesday, mild', ring: 0 }] },
  { key: 'records', obj: 'records', name: 'Records', plain: true },
];
const T_OPEN = { hr: ['vitalDetail', { metric: 'hr' }], temp: ['vitalDetail', { metric: 'temp' }], lipid: ['labDetail', { id: 'lipid' }], labs: ['catDetail', { id: 'labs' }], rx: ['rx'], todo: ['todo'] };
const T_PAGE = { sleep: ['measure'], meds: ['rx'], labs: ['catDetail', { id: 'labs' }], records: ['ehr'] };
const openTopic = (nav, key) => nav.push(...(T_PAGE[key] || ['trackTopic', { topic: key }]));

// ── Morning brief: last night, then at most five lines: alert, due before noon, message, late check-up, research ────────────────────
function ScreenBrief({ nav }) {
  const [done, setDone] = useT(false), open = (k, p) => () => nav.push(k, p);
  return (
    <>
      <MLargeHead greeting="Friday, 12 June" title="Good morning" trailing={<MIconBtn icon="x-lg" ariaLabel="Close the brief" onClick={() => nav.reset('home')} />} />
      <div className="scroll">
        <Dial size={220} value={6.7} max={7.5} onClick={open('measure')} label="You slept 6 hours 42 minutes, your goal is 7 hours 30"><Obj name="moon" size={58} /><span className="t">6 h 42</span><span className="s">slept</span></Dial>
        <SectionLabel>Today</SectionLabel>
        <Slab>
          <MRow pic="glucose" title="Fasting sugar" sub="Above target" tone="warn" onClick={open('vitalDetail', { metric: 'glucose' })} />
          <MRow pic="pillbottle" title="2 medicines" value="8:00 AM" onClick={open('rx')} />
          <MRow pic="eye" title="Eye check" sub="2 months late" tone="warn" onClick={open('todo')} />
          <MRow pic="report" title="1 new study" onClick={open('research')} />
        </Slab>
      </div>
      <Foot><MButton block onClick={() => { setDone(true); nav.push('briefAsk'); }}>{done ? 'Change my answers' : '3 quick questions'}</MButton></Foot>
    </>
  );
}

// One question at a time, each can be skipped. A skipped answer stays empty, it never counts as fine
const ASK = [['How did you sleep?', [['smile', 'Well'], ['neutral', 'So so'], ['sad', 'Badly']]], ['How is your energy?', [['smile', 'Good'], ['neutral', 'Low'], ['sad', 'Very low']]], ['Any pain or new symptom?', [['smile', 'No'], ['neutral', 'A little'], ['queasy', 'Yes']]]];
function ScreenBriefAsk({ nav }) {
  const [at, setAt] = useT(0), [ans, setAns] = useT({}), last = at === ASK.length - 1, [q, opts] = ASK[at];
  const go = () => { if (!last) { setAt(at + 1); return; } nav.toast('Answers saved on this phone'); nav.stackKeys().length > 1 ? nav.pop() : nav.reset('brief'); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => (at ? setAt(at - 1) : nav.stackKeys().length > 1 ? nav.pop() : nav.reset('brief'))} />} title="Quick questions" />
      <div className="scroll">
        <Steps n={ASK.length} at={at} />
        <h2 className="say">{q}</h2>
        <div className="gap-l" />
        <Keys big items={opts.map(([obj, o]) => ({ obj, label: o, on: ans[at] === o, onClick: () => setAns({ ...ans, [at]: o }) }))} />
      </div>
      <Foot><div className="stack s"><MButton block disabled={!ans[at]} onClick={go}>{last ? 'Save' : 'Next'}</MButton><MButton variant="quiet" block onClick={go}>Skip</MButton></div></Foot>
    </>
  );
}

// ── Everything I track ────────────────────────────────────────────────
function ScreenTrack({ nav }) {
  const watch = TOPICS.filter(t => t.tone), list = [...watch, ...TOPICS.filter(t => !t.tone)];
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Your health" trailing={<MIconBtn icon="plus-lg" ariaLabel="Log a reading" onClick={() => nav.push('vitals')} />} />
      <div className="scroll">
        <Dial size={200} parts={list.map(t => (t.tone ? 'watch' : t.plain ? 'todo' : 'done'))} label={`${watch.length} of ${list.length} topics need a look`}><span className="n">{watch.length}</span><span className="s">to look at</span></Dial>
        <div className="gap-l" />
        <Rings size={80} items={list.map(t => ({ obj: t.obj, label: t.name, s: t.s, tone: t.tone, value: t.plain ? 0 : 1, max: 1, aria: `${t.name}. ${t.s || (t.plain ? 'No target set' : 'On target')}`, onClick: () => openTopic(nav, t.key) }))} />
      </div>
      <Foot><div className="btns"><MButton variant="secondary" onClick={() => nav.push('trackPlan')}>What to track</MButton><MIconBtn icon="file-earmark-person" ariaLabel="One page for your doctor" onClick={() => nav.push('doctorView')} /></div></Foot>
    </>
  );
}

// One topic: the measure on top, the others with their age, and what was never measured
function ScreenTrackTopic({ nav, params }) {
  const { vitalNow } = window.DB, t = TOPICS.find(x => x.key === (params && params.topic) && x.more) || TOPICS.find(x => x.key === 'heart');
  const v = typeof t.top === 'string' ? vitalNow(t.top) : null, own = !v && t.top;
  const steps = v && v.key === 'steps';   // only steps fill up towards the goal. A weight above its goal must not look done
  const ring = v ? { value: v.n, min: steps ? 0 : v.scale[0], max: steps ? v.goal : v.scale[1], lo: v.band ? v.lo ?? undefined : undefined, hi: v.band ? v.hi ?? undefined : undefined, tone: v.off ? 'watch' : 'done' } : own && { value: own.n, min: own.min, max: own.max, lo: own.lo, hi: own.hi };
  const to = (k) => (T_OPEN[k] ? () => nav.push(...T_OPEN[k]) : undefined);
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title={t.name} trailing={<MIconBtn icon="plus-lg" ariaLabel="Log a reading" onClick={() => nav.push('vitals')} />} />
      <div className="scroll">
        {ring && <>
          <Dial size={220} {...ring} onClick={v ? () => nav.push('vitalDetail', { metric: v.key }) : undefined} label={v ? `${v.name} ${v.current} ${v.unit}, ${v.words || 'on target'}` : `${own.v} ${own.u}`}><span className="n">{v ? v.current : own.v}</span><span className="s">{v ? v.unit : own.u}</span></Dial>
          <p className="center gap-t">{v && v.words && <span className="warn strong">{v.words}<br /></span>}<span className="muted">{v ? (v.goal ? `Your goal is ${v.target}` : `Dr. Desai's target, ${v.target}`) : own.t}</span></p>
          <div className="gap-l" />
        </>}
        <Rings items={[...t.more.map(m => ({ ...m, value: m.ring, max: 1, aria: `${m.label}${m.n ? ` ${m.n} ${m.u}` : ''}. ${m.s}`, onClick: to(m.to) })), ...(t.never || []).map(([obj, label]) => ({ obj, label, s: 'Never done', aria: `${label}, never done` }))]} />
      </div>
    </>
  );
}

// One measure. The shape in the catalogue picks the drawing, here "hours a night against a goal"
function ScreenMeasure({ nav }) {
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Sleep" trailing={<MIconBtn icon="bell" ariaLabel="Reminders" onClick={() => nav.push('reminders')} />} />
      <div className="scroll">
        <Dial size={240} value={6.7} max={7.5} label="6 hours 42 minutes, your goal is 7 hours 30"><Obj name="moon" size={52} /><span className="t">6 h 42</span><span className="s">last night</span></Dial>
        <p className="center gap-t muted">Your goal is 7 h 30 min</p>
        <SectionLabel>Last 14 nights</SectionLabel>
        <Bars series={nights} goal={7.5} label="Hours of sleep for 14 nights, from 5.9 to 7.9, goal 7 and a half" />
        <p className="small muted gap-t">6 h 49 min on average</p>
        <div className="gap-m" />
        <Facts items={[['11:48 PM', 'Asleep'], ['6:51 AM', 'Awake'], ['1 h 10', 'Deep sleep']]} />
        <div className="gap-l" />
        <Slab><MRow pic="watch" title="From your watch" value="7:02 AM" onClick={() => nav.push('sources')} /></Slab>
      </div>
    </>
  );
}

// ── What to track, reminders, sources ─────────────────────────────────
function ScreenTrackPlan({ nav }) {
  const [on, setOn] = useT({ sugar: true, bp: true, weight: true, mood: true, temp: false }), sw = (k, l) => <MSwitch label={l} on={on[k]} onChange={v => setOn({ ...on, [k]: v })} />;
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="What to track" />
      <div className="scroll">
        <MSearch placeholder="Find any measure" ariaLabel="Find any measure" />
        <SectionLabel>Dr. Desai asked for</SectionLabel>
        <Slab><MRow pic="glucose" title="Fasting sugar" sub="Every day" end={sw('sugar', 'Fasting sugar')} /><MRow pic="cuff" title="Blood pressure" sub="3 days a week" end={sw('bp', 'Blood pressure')} /></Slab>
        <SectionLabel>You chose</SectionLabel>
        <Slab><MRow pic="scale" title="Weight" sub="Fridays" end={sw('weight', 'Weight')} /><MRow pic="smile" title="Mood" sub="Every morning" end={sw('mood', 'Mood')} /><MRow pic="thermometer" title="Temperature" end={sw('temp', 'Temperature')} /></Slab>
        <SectionLabel>By itself</SectionLabel>
        <Slab><MRow pic="watch" title="Sleep, steps, heart rate" onClick={() => nav.push('sources')} /></Slab>
      </div>
    </>
  );
}

// Every reminder in one place. The reminder sheet of one medicine edits the same list, it keeps none of its own
function ScreenReminders({ nav }) {
  const [on, setOn] = useT([true, true, true, true, true]), sw = (i, l) => <MSwitch label={l} on={on[i]} onChange={v => setOn(on.map((x, j) => (j === i ? v : x)))} />;
  const row = (i, pic, title, at) => <MRow pic={pic} title={title} sub={at} end={sw(i, title)} />;
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Reminders" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add a reminder" onClick={() => nav.push('trackPlan')} />} />
      <div className="scroll">
        <SectionLabel>Every day</SectionLabel>
        <Slab>{row(0, 'sunrise', 'Morning brief', '7:00 AM')}{row(1, 'glucose', 'Fasting sugar', '7:30 AM')}{row(2, 'pillbottle', '2 medicines', '8:00 AM')}{row(3, 'pillbottle', '3 medicines', '9:30 PM')}</Slab>
        <SectionLabel>Sundays</SectionLabel>
        <Slab><div className="pair"><MRow pic="calendar" title="Your week" sub="7:00 PM" onClick={() => nav.push('weekly')} />{sw(4, 'Your week, reminder')}</div></Slab>
        <div className="gap-m" />
        <Slab><MRow pic="moon" title="Quiet hours" sub="10 PM to 7 AM" onClick={() => nav.push('notifPrefs')} /></Slab>
      </div>
      <Foot note="Works without internet"><MButton variant="secondary" block icon="bell" onClick={() => nav.toast('A test rings in 10 seconds', 'bell')}>Test on this phone</MButton></Foot>
    </>
  );
}

function ScreenSources({ nav }) {
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Where data comes from" />
      <div className="scroll">
        <Slab>
          <MRow pic="watch" title="Watch" sub="6 min ago" onClick={() => nav.toast('Sleep, steps, heart rate, oxygen', 'watch')} />
          <MRow pic="mobile" title="This phone" sub="6 min ago" onClick={() => nav.toast('Counts steps only when the watch is off', 'phone')} />
          <MRow pic="glucose" title="Sugar meter" sub="7:40 AM" onClick={() => nav.push('vitalDetail', { metric: 'glucose' })} />
          <MRow pic="scale" title="Weighing scale" sub="Not seen for 9 days" tone="warn" onClick={() => nav.toast('Step on the scale with the app open', 'info-circle')} />
          <MRow pic="report" title="Lab reports" sub="4 added" onClick={() => nav.push('catDetail', { id: 'labs' })} />
        </Slab>
        <SectionLabel>If two count the same</SectionLabel>
        <Slab><MRow pic="shoe" title="Steps" sub="Watch first, then phone" onClick={() => nav.toast('Drag to change the order', 'info-circle')} /></Slab>
      </div>
      <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => nav.push('upload')}>Add a device or a file</MButton></Foot>
    </>
  );
}

// ── To do, the week, the doctor's page ────────────────────────────────
// Each alert adds one step here. Its words come from the doctor, or from a list a clinician signed
const TODO = [['Morning sugar, 7 days', 'Dr. Desai', , , , 'glucose'], ['HbA1c blood test', 'By 21 June', 'Book the blood test', ['specialtyDocs', { spec: 'Endocrinology' }], , 'lab'], ['Eye check', '2 months late', 'Book the eye check', ['doctors'], 'warn', 'eye']];
function ScreenTodo({ nav }) {
  const [d, setD] = useT([true, false, false]), flip = (i) => setD(d.map((x, j) => (j === i ? !x : x))), left = d.filter(x => !x).length;
  const next = TODO.map((x, i) => i).filter(i => !d[i]).sort((a, b) => (TODO[b][4] ? 1 : 0) - (TODO[a][4] ? 1 : 0))[0], to = next != null && TODO[next];
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="To do" />
      <div className="scroll">
        <Dial size={200} parts={d.map(x => (x ? 'done' : 'todo'))} label={`${left} of ${TODO.length} left`}>{left ? <><span className="n">{left}</span><span className="s">left</span></> : <><I name="check-lg" style={{ fontSize: 40, color: 'var(--action-text)' }} /><span className="t">All done</span></>}</Dial>
        <div className="gap-l" />
        <Slab>{TODO.map(([title, sub, , , tone, pic], i) => <MRow key={title} pic={pic} title={title} sub={d[i] ? 'Done' : sub} tone={d[i] ? '' : tone} picked={d[i]} square onClick={() => flip(i)} />)}</Slab>
      </div>
      {to && to[2] && <Foot><MButton block onClick={() => nav.push(...to[3])}>{to[2]}</MButton></Foot>}
    </>
  );
}

function ScreenWeekly({ nav }) {
  const [pick, setPick] = useT(null);
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Your week" sub="1 to 7 June" />
      <div className="scroll">
        <Beads values={[1, 1, .7, 1, .5, 1, 1]} labels={['M', 'T', 'W', 'T', 'F', 'S', 'S']} label="Medicines taken each day, 2 days with a missed dose" />
        <div className="gap-m" />
        <Slab><MRow pic="moon" title="Sleep" value="+20" unit="min" /><MRow pic="shoe" title="Steps" value="-1,100" unit="a day" /></Slab>
        <SectionLabel>One change for next week</SectionLabel>
        <Keys big items={[['shoe', 'Walk after dinner'], ['moon', 'In bed by 11'], ['clock', 'Busy week']].map(([obj, x]) => ({ obj, label: x, on: pick === x, onClick: () => setPick(x) }))} />
      </div>
      <Foot><MButton block disabled={!pick} onClick={() => { nav.toast('Set for next week'); nav.reset('home'); }}>Set it</MButton></Foot>
    </>
  );
}

// What a doctor needs in one minute. Same page for the patient (share) and for the clinic (dxPatientTrack), each with its own data
const DOC_PAGE = {
  aarav: { since: '18 April', rings: [{ n: '112', label: 'Fasting sugar', value: 112, min: 60, max: 180, lo: 80, hi: 110, tone: 'watch' }, { n: '124/79', label: 'Pressure', value: 124, min: 80, max: 180, hi: 130 }, { n: '94%', label: 'Doses', value: 94 }], series: [121, 118, 124, 115, 117, 112, 119, 114, 116, 111, 113, 116, 110, 112], band: [80, 110], tell: [['glucose', 'Sugar above target', '13 of 14 mornings', 'warn'], ['eye', 'Eye check', '2 months late', 'warn']] },
  sunita: { since: '12 September', rings: [{ n: '148', label: 'Fasting sugar', value: 148, min: 60, max: 180, lo: 80, hi: 130, tone: 'watch' }, { n: '138/86', label: 'Pressure', value: 138, min: 80, max: 180, hi: 130, tone: 'watch' }, { n: '81%', label: 'Doses', value: 81 }], series: [168, 171, 160, 158, 162, 151, 156, 153, 146, 150, 147, 152, 145, 148], band: [80, 130], tell: [['shoe', 'Tingling in the feet', '3 times this month', 'warn'], ['eye', 'Eye check', 'Never done']] },
};
function DoctorPage({ who }) {
  const p = DOC_PAGE[who];
  return (
    <>
      <SectionLabel>Since {p.since}</SectionLabel>
      <Rings size={96} items={p.rings.map(r => ({ ...r, aria: `${r.label} ${r.n}${r.tone ? ', above target' : ''}` }))} />
      <div className="gap-m" />
      <Trend series={p.series} band={p.band} label={`Fasting sugar over 14 readings, from ${Math.min(...p.series)} to ${Math.max(...p.series)}. Target ${p.band[0]} to ${p.band[1]}`} />
      <p className="small muted gap-t">Fasting sugar, target {p.band[0]} to {p.band[1]}</p>
      <SectionLabel>Talk about</SectionLabel>
      <Slab>{p.tell.map(([pic, title, sub, tone]) => <MRow key={title} pic={pic} title={title} sub={sub} tone={tone} />)}</Slab>
    </>
  );
}
function ScreenDoctorView({ nav }) {
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="For your doctor" />
      <div className="scroll"><DoctorPage who="aarav" /></div>
      <Foot note="This page only, until 12 July"><MButton block onClick={() => nav.push('share', { what: 'One-page summary' })}>Share</MButton></Foot>
    </>
  );
}
function ScreenDxPatientTrack({ nav }) {
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Sunita Deshmukh" sub="52, female" />
      <div className="scroll"><MBanner tone="error" title="Allergic to penicillin" /><DoctorPage who="sunita" /></div>
      <Foot note="Shared until 7 January"><MButton block onClick={() => nav.push('dxConsult')}>Start the visit</MButton></Foot>
    </>
  );
}

// ── New research, matched on the phone ────────────────────────────────
function ScreenResearch({ nav }) {
  const open = (id) => () => nav.push('researchDetail', { id });
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="New research" trailing={<MIconBtn icon="sliders" ariaLabel="Choose topics" onClick={() => nav.push('notifPrefs')} />} />
      <div className="scroll">
        <h2 className="say">2 new for you</h2>
        <div className="gap-l" />
        <Slab>{Object.entries(STUDIES).map(([id, s]) => <MRow key={id} pic={s.obj} title={s.title} sub={s.sure} onClick={open(id)} />)}</Slab>
        <SectionLabel>Safety notices</SectionLabel>
        <Slab><MRow pic="pillbottle" title="None for your medicines" sub="Checked today" /></Slab>
      </div>
      <Foot note="Matched on this phone. We do not see what you read" />
    </>
  );
}
// Samples only: no real study is quoted until a clinician has checked it. level: how sure the evidence is, 3 high, 2 moderate, 1 low, in the
// source's own grade. Very low is never shown
const STUDIES = {
  walk: { obj: 'shoe', title: 'Sample: a walk after meals', sure: 'Strong evidence', level: 3, facts: [['9', 'Studies'], ['1,200', 'People'], ['1 of 9', 'From India']], open: 'How long it lasts', by: 'Dr. Amita Rao, 8 June' },
  sleep: { obj: 'moon', title: 'Sample: short nights and sugar', sure: 'Early signs', level: 1, facts: [['2', 'Studies'], ['640', 'People'], ['None', 'From India']], open: 'What comes first', by: 'Dr. Amita Rao, 1 June' },
};
function ScreenResearchDetail({ nav, params }) {
  const s = STUDIES[params && params.id] || STUDIES.walk;
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Study" trailing={<MIconBtn icon="box-arrow-up-right" ariaLabel="Open the study" onClick={() => nav.toast('Opens the study', 'box-arrow-up-right')} />} />
      <div className="scroll">
        <Dial size={200} parts={[0, 1, 2].map(i => (i < s.level ? 'done' : 'todo'))} label={`How sure is this? ${s.sure}, ${s.level} of 3`}><Obj name={s.obj} size={64} /><span className="t">{s.sure}</span></Dial>
        <div className="gap-m" />
        <h2 className="say center">{s.title}</h2>
        <p className="center muted">What it found, in two plain sentences.</p>
        <div className="gap-m" />
        <Facts items={s.facts} />
        <div className="gap-m" />
        <Slab><KV rows={[['Not known', s.open], ['Checked by', s.by]]} /></Slab>
      </div>
      <Foot note="Never change a medicine alone"><MButton block onClick={() => nav.push('chat', { id: 'desai' })}>Ask Dr. Desai</MButton></Foot>
    </>
  );
}

// ── AI assistants, and what runs on this phone ────────────────────────
function ScreenAiAccess({ nav }) {
  const [open, setOpen] = useT(false), [on, setOn] = useT(true);
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="AI assistants" />
      <div className="scroll">
        <Way from={{ pic: 'lab', t: 'Medicines, tests' }} to={{ icon: 'stars', t: on ? 'Your assistant' : 'Nobody' }} ride={on ? 'key' : undefined} at={on ? .5 : 0} label={on ? 'Your assistant can read medicines and tests' : 'No assistant can read your record'} />
        <h2 className="say center">{on ? '6 days left' : 'Nobody can read'}</h2>
        <div className="gap-l" />
        <Signs items={[{ icon: 'eye', t: 'Only reads' }, { icon: 'clock', t: 'Ends 18 June' }, { icon: 'journal-text', t: 'Every read listed' }]} />
        <div className="gap-l" />
        {on && <Slab><MRow icon="stars" title="Your AI assistant" sub="Read today, 9:12 AM" onClick={() => setOpen(true)} /></Slab>}
        <p className="center small muted gap-t">What it has read cannot be taken back</p>
      </div>
      <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => nav.toast('Opens the assistant to sign in', 'box-arrow-up-right')}>Connect an assistant</MButton></Foot>
      {open && <BottomSheet title="Your AI assistant" onClose={() => setOpen(false)} foot={<MButton variant="danger" block onClick={() => { setOn(false); setOpen(false); nav.toast('Stopped. It can no longer read', 'slash-circle'); }}>Stop access</MButton>}>
        <KV rows={[['Can read', 'Medicines, lab results'], ['Cannot', 'Sign, pay, share or delete'], ['Last read', 'Today, 9:12 AM'], ['Ends', 'Thu 18 June']]} />
      </BottomSheet>}
    </>
  );
}

function ScreenOnPhone({ nav }) {
  const [got, setGot] = useT(false);
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="This phone" />
      <div className="scroll">
        <Moment small obj="mobile" title="Only on this phone"><p>If you lose it, your readings are gone.</p></Moment>
        <div className="gap-m" />
        <Slab>
          <MRow pic="heartmonitor" title="Trends and alerts" value="On" />
          <MRow pic="report" title="Read lab reports" value="On" />
          <MRow pic="mic" title="Hindi and English speech" value={got ? 'On' : 'Get'} valueTone={got ? '' : 'act-text'} onClick={() => { setGot(true); nav.toast('Downloads on Wi-Fi only', 'download'); }} />
        </Slab>
        <SectionLabel>Only if you say yes</SectionLabel>
        <Slab><MRow pic="lock" title="Locked backup" value="Off" onClick={() => nav.push('privacy')} /></Slab>
      </div>
    </>
  );
}

Object.assign(window, { ScreenBrief, ScreenBriefAsk, ScreenTrack, ScreenTrackTopic, ScreenMeasure, ScreenTrackPlan, ScreenReminders, ScreenSources, ScreenTodo, ScreenWeekly, ScreenDoctorView, ScreenDxPatientTrack, ScreenResearch, ScreenResearchDetail, ScreenAiAccess, ScreenOnPhone });

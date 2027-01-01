// screens_track.jsx: tracking everything, the morning brief, research, and what runs where. New in the PRD of 28 Dec 2026.
// Made only of parts from ui.jsx and kit.jsx. All readings, targets and studies are samples: a clinician has to check targets and wording.

const { useState: useT } = React;
const TBack = ({ nav }) => <MBack onClick={() => (nav.stackKeys().length > 1 ? nav.pop() : nav.reset('home'))} />;
const nights = [6.1, 7.2, 6.8, 5.9, 7.4, 7.9, 6.5, 6.2, 7.1, 6.9, 7.3, 6.4, 7.0, 6.7];

// What somebody switched, ticked or answered stays in window.DB, so every page that shows it shows the same, also after going back
function useKept(key, start) {
  const [, again] = useT(0);
  if (!(key in window.DB)) window.DB[key] = start;
  return [window.DB[key], (v) => { window.DB[key] = v; again(n => n + 1); }];
}
const GOAL_SLEEP = 7.5, LAST_NIGHT = 6.7, DESAI = 'Dr. Desai’s target';
const eyeDone = () => !!(window.DB.TODO_DONE || {})[2];
const lateDoses = () => { const { DAY_DOSES, DOSES, RX, now } = window.DB, at = now().getHours() * 60 + now().getMinutes(); return DAY_DOSES.filter(d => d.at < at && RX.some(r => r.id === d.med && r.active) && !DOSES.some(x => x.slot === d.id)).length; };

// One entry per topic, worked out from the same readings and records as every other page. A topic never looks fine while one of its measures does not.
// s + tone: what needs a look. state: what the ring says otherwise, share: how full it is, 1 is on target.
// top: the measure on top, a vital of the app or its own number. more: the others, each with its object and its age. A number without a target has an
// empty ring and says so. never: nowhere in the records, and it says so. A cycle topic is off until somebody switches it on
function topicsNow() {
  const { vitalNow, LABS, labSummary, VITALS } = window.DB, brief = window.DB.BRIEF || {};
  const small = (key, label) => { const v = vitalNow(key); return { ...vitalRing(v), label, s: v.words || 'Today', to: key }; };
  const watch = (...keys) => { const v = keys.map(vitalNow).find(x => x.off); return v ? { tone: 'watch', s: v.words } : {}; };
  const steps = vitalNow('steps'), weight = vitalNow('weight'), start = VITALS.weight.series[0], late = lateDoses(), look = LABS.filter(l => labSummary(l).state !== 'normal').length;
  const ldl = LABS.find(l => l.id === 'lipid').values[0], face = (i, faces, was) => ({ obj: faces[brief[i]] || 'smile', s: brief[i] || was });
  return [
    { key: 'glucose', obj: 'glucose', name: 'Glucose', ...watch('glucose'), state: 'On target', top: 'glucose', more: [{ n: '6.4', u: '%', label: 'HbA1c', s: 'February, no target', to: 'labs' }], never: [['lab', 'After meals']] },
    { key: 'checks', obj: 'calendar', name: 'Check-ups', ...(eyeDone() ? {} : { s: 'Eye check late', tone: 'watch' }), state: 'All done', more: [{ obj: 'eye', label: 'Eyes', s: eyeDone() ? 'Done' : '2 months late', tone: eyeDone() ? 'done' : 'watch', ring: 1, to: 'todo' }, { obj: 'neuron', label: 'Feet', s: 'February', ring: 1 }, { obj: 'jaw', label: 'Teeth', s: 'March', ring: 1 }, { obj: 'kidney', label: 'Kidney test', s: 'April', ring: 1 }, { obj: 'vial', label: 'Flu vaccine', s: 'October', ring: 1 }] },
    { key: 'heart', obj: 'heart', name: 'Heart', ...watch('bp', 'hr'), state: 'On target', top: 'bp', more: [small('hr', 'At rest'), { ...labGauge(ldl.val, ldl.scale), n: ldl.val, u: ldl.unit, label: 'LDL', s: '10 June', to: 'lipid' }, { obj: 'heartmonitor', label: 'ECG', s: 'January', ring: 1 }] },
    { key: 'sleep', obj: 'moon', name: 'Sleep', state: '6 hours 42 minutes, your goal is 7 hours 30', share: LAST_NIGHT / GOAL_SLEEP },
    { key: 'move', obj: 'shoe', name: 'Moving', state: `${steps.current} of ${steps.goal.toLocaleString()} steps`, share: steps.n / steps.goal, top: 'steps', more: [{ n: '95', u: 'min', label: 'Exercise', s: 'Goal 150 a week', value: 95, max: 150 }] },
    { key: 'body', obj: 'scale', name: 'Body', ...watch('temp'), state: `Weight ${weight.current} kg, your goal is ${weight.goal} kg`, share: Math.max(0, (start - weight.n) / (start - weight.goal)), top: 'weight', more: [{ n: '92', u: 'cm', label: 'Waist', s: 'No target' }, small('temp', 'Temperature')] },
    { key: 'food', obj: 'calorie', name: 'Food', state: '1.4 of 2.5 litres of water', share: 1.4 / 2.5, top: { v: '1.4', u: 'L of water', n: 1.4, min: 0, max: 2.5, t: 'Your goal is 2.5 L' }, more: [{ n: '1,240', u: 'kcal', label: 'Food', s: 'Of 1,820', value: 1240, max: 1820 }], act: ['Meal plan', ['dietSheet']] },
    { key: 'mind', obj: 'brain', name: 'Mind', state: 'Good mood this week', share: .8, top: { v: 'Good', u: 'mood this week', n: 4, min: 0, max: 5, t: 'From your morning answers' }, more: [{ ...face(1, { Good: 'smile', Low: 'neutral', 'Very low': 'sad' }, 'Good'), label: 'Energy', ring: 0 }, { obj: 'neutral', label: 'Stress', s: 'A little', ring: 0 }], act: ['3 quick questions', ['briefAsk']] },
    { key: 'breath', obj: 'lungs', name: 'Breathing', state: 'On target', top: { v: '98', u: '% oxygen', n: 98, min: 85, max: 100, lo: 95, t: `${DESAI}, 95 or more` }, more: [{ obj: 'inhaler', label: 'Inhaler', s: '2 this week', ring: 0, to: 'inhaler' }], act: ['Open your inhaler', ['rxDetail', { id: 5 }]] },
    { key: 'meds', obj: 'pillbottle', name: 'Medicines', ...(late ? { s: late > 1 ? `${late} doses late` : '1 dose late', tone: 'watch' } : {}), state: 'No dose is late' },
    { key: 'labs', obj: 'lab', name: 'Tests', ...(look ? { s: `${look} to look at`, tone: 'watch' } : {}), state: 'All in range' },
    { key: 'signs', obj: 'thermometer', name: 'Symptoms', plain: true, state: 'Headache on Tuesday, mild', more: [/^(A little|Yes)$/.test(brief[2]) && { obj: 'queasy', label: 'Pain or new', s: `Today, ${brief[2].toLowerCase()}`, ring: 0 }, { obj: 'brain', label: 'Headache', s: 'Tuesday, mild', ring: 0 }].filter(Boolean), act: ['Say how you are today', ['briefAsk']] },
    { key: 'records', obj: 'records', name: 'Records', plain: true, state: 'Open your records' },
  ];
}
const T_OPEN = { hr: ['vitalDetail', { metric: 'hr' }], temp: ['vitalDetail', { metric: 'temp' }], lipid: ['labDetail', { id: 'lipid' }], labs: ['catDetail', { id: 'labs' }], inhaler: ['rxDetail', { id: 5 }], todo: ['todo'] };
const T_PAGE = { sleep: ['measure'], meds: ['rx'], labs: ['catDetail', { id: 'labs' }] };
const openTopic = (nav, key) => (key === 'records' ? nav.tab('records') : nav.push(...(T_PAGE[key] || ['trackTopic', { topic: key }])));

// ── Morning brief: last night, then at most five lines: alert, due before noon, message, late check-up, research ────────────────────
function ScreenBrief({ nav }) {
  const { vitalNow, DAY_DOSES, dayPart } = window.DB, open = (k, p) => () => nav.push(k, p), sugar = vitalNow('glucose'), n = DAY_DOSES.filter(d => !dayPart(d.at)).length, news = Object.keys(STUDIES).length;
  const answered = Object.values(window.DB.BRIEF || {}).some(Boolean), week = WEEK_PICKS.find(([, t, line]) => line && t === window.DB.WEEK_PICK);
  return (
    <>
      <MLargeHead greeting="Friday, 12 June" title="Good morning" trailing={<MIconBtn icon="x-lg" ariaLabel="Close the brief" onClick={() => nav.reset('home')} />} />
      <div className="scroll">
        <Dial size={220} value={LAST_NIGHT} max={GOAL_SLEEP} onClick={open('measure')} label="You slept 6 hours 42 minutes, your goal is 7 hours 30"><Obj name="moon" size={58} /><span className="t">6 h 42</span><span className="s">slept</span></Dial>
        <SectionLabel>Today</SectionLabel>
        <Slab>
          {sugar.off && <MRow pic="glucose" title={`Fasting sugar ${sugar.current}`} sub={`${DESAI} is ${sugar.lo} to ${sugar.hi}`} tone="warn" onClick={open('vitalDetail', { metric: 'glucose' })} />}
          <MRow pic="pillbottle" title={`${n}\u00a0medicines`} value="8:00 AM" onClick={open('rx')} />
          {week && <MRow pic={week[0]} title={week[1]} onClick={open('weekly')} />}
          {!eyeDone() && <MRow pic="eye" title="Eye check" sub="2 months late" tone="warn" onClick={open('todo')} />}
          <MRow pic="report" title={`${news} new studies`} onClick={open('research')} />
        </Slab>
      </div>
      <Foot><MButton block onClick={() => nav.push('briefAsk')}>{answered ? 'Change my answers' : '3 quick questions'}</MButton></Foot>
    </>
  );
}

// One question at a time, each can be skipped. A skipped answer stays empty, it never counts as fine
const ASK = [['How did you sleep?', [['smile', 'Well'], ['neutral', 'So so'], ['sad', 'Badly']]], ['How is your energy?', [['smile', 'Good'], ['neutral', 'Low'], ['sad', 'Very low']]], ['Any pain or new symptom?', [['smile', 'No'], ['neutral', 'A little'], ['queasy', 'Yes']]]];
function ScreenBriefAsk({ nav }) {
  const [at, setAt] = useT(0), [ans, setAns] = useKept('BRIEF', {}), last = at === ASK.length - 1, [q, opts] = ASK[at];
  const back = () => (nav.stackKeys().length > 1 ? nav.pop() : nav.reset('brief'));
  const go = (now) => { setAns(now); if (!last) { setAt(at + 1); return; } if (Object.values(now).some(Boolean)) nav.toast('Answers saved on this phone'); back(); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => (at ? setAt(at - 1) : back())} />} title="Quick questions" />
      <div className="scroll">
        <Steps n={ASK.length} at={at} />
        <h2 className="say center">{q}</h2>
        <div className="gap-l" />
        <Keys big items={opts.map(([obj, o]) => ({ obj, label: o, on: ans[at] === o, onClick: () => setAns({ ...ans, [at]: o }) }))} />
      </div>
      <Foot><div className="stack s"><MButton block disabled={!ans[at]} onClick={() => go(ans)}>{last ? 'Save' : 'Next'}</MButton><MButton variant="quiet" block onClick={() => go({ ...ans, [at]: undefined })}>Skip</MButton></div></Foot>
    </>
  );
}

// ── Everything I track ────────────────────────────────────────────────
function ScreenTrack({ nav }) {
  const all = topicsNow(), watch = all.filter(t => t.tone), list = [...watch, ...all.filter(t => !t.tone)], [log, setLog] = useT(false), full = (t) => (t.plain ? 0 : t.tone ? 1 : t.share ?? 1);
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Your health" trailing={<MIconBtn icon="plus-lg" ariaLabel="Log a reading" onClick={() => setLog(true)} />} />
      <div className="scroll">
        <Dial size={200} parts={list.map(t => t.tone || (full(t) >= 1 ? 'done' : 'todo'))} label={watch.length ? `${watch.length} of ${list.length} topics need a look` : 'Nothing needs a look'}><span className="n">{watch.length}</span><span className="s">to look at</span></Dial>
        <div className="gap-l" />
        <Rings size={80} items={list.map(t => ({ obj: t.obj, label: t.name, s: t.s, tone: t.tone, value: full(t), max: 1, aria: `${t.name}. ${t.s || t.state}`, onClick: () => openTopic(nav, t.key) }))} />
      </div>
      <Foot><div className="btns"><MButton variant="secondary" onClick={() => nav.push('trackPlan')}>What to track</MButton><MIconBtn icon="heart-pulse" ariaLabel="Vitals, all your readings" onClick={() => nav.push('vitals')} /><MIconBtn icon="file-earmark-person" ariaLabel="One page for your doctor" onClick={() => nav.push('doctorView')} /></div></Foot>
      {log && <LogSheet nav={nav} onClose={() => setLog(false)} />}
    </>
  );
}

// One topic: the measure on top, the others with their age, what was never measured, and the one thing to do here
function ScreenTrackTopic({ nav, params }) {
  const all = topicsNow(), t = all.find(x => x.key === (params && params.topic) && x.more) || all.find(x => x.key === 'heart'), [log, setLog] = useT(false);
  const v = typeof t.top === 'string' ? window.DB.vitalNow(t.top) : null, own = !v && t.top, ring = v ? vitalDial(v) : own && { value: own.n, min: own.min, max: own.max, lo: own.lo, label: `${own.v} ${own.u}. ${own.t}` };
  const to = (k) => (T_OPEN[k] ? () => nav.push(...T_OPEN[k]) : undefined), act = t.key === 'checks' ? (eyeDone() ? ['To do', ['todo']] : ['Book the eye check', EYE_DOCS]) : t.act;
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title={t.name} />
      <div className="scroll">
        {ring && <>
          <Dial size={240} {...ring} onClick={v ? () => nav.push('vitalDetail', { metric: v.key }) : undefined}><span className={heroClass(v ? v.current : own.v)}>{v ? v.current : own.v}</span><span className="s">{v ? v.unit : own.u}</span></Dial>
          <p className="center gap-t">{v && v.words && <span className="warn strong">{v.words}<br /></span>}<span className="muted">{v ? (v.goal ? `Your goal is ${v.target}` : `${DESAI}, ${v.target}`) : own.t}</span></p>
          <div className="gap-l" />
        </>}
        <Rings items={[...t.more.map(m => ({ value: m.ring, max: 1, ...m, aria: `${m.label}${m.n ? ` ${m.n} ${m.u}` : ''}. ${m.s}`, onClick: to(m.to) })), ...(t.never || []).map(([obj, label]) => ({ obj, label, s: 'Never done', aria: `${label}, never done` }))]} />
      </div>
      <Foot>{act ? <MButton variant="secondary" block onClick={() => nav.push(...act[1])}>{act[0]}</MButton> : <MButton variant="secondary" block icon="plus-lg" onClick={() => setLog(true)}>Log a reading</MButton>}</Foot>
      {log && <LogSheet nav={nav} metric={v.key} onClose={() => setLog(false)} />}
    </>
  );
}

// One measure. The shape in the catalogue picks the drawing, here "hours a night against a goal"
function ScreenMeasure({ nav }) {
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Sleep" trailing={<MIconBtn icon="bell" ariaLabel="Reminders" onClick={() => nav.push('reminders')} />} />
      <div className="scroll">
        <Dial size={240} value={LAST_NIGHT} max={GOAL_SLEEP} label="6 hours 42 minutes, your goal is 7 hours 30"><Obj name="moon" size={52} /><span className="t">6 h 42</span><span className="s">last night</span></Dial>
        <p className="center gap-t muted">Your goal is 7 h 30 min</p>
        <SectionLabel>Last 14 nights</SectionLabel>
        <Bars series={nights} goal={GOAL_SLEEP} label="Hours of sleep for 14 nights, from 5.9 to 7.9, goal 7 and a half" />
        <p className="small muted gap-t">6 h 49 min on average, 1 of 14 nights on goal</p>
        <div className="gap-m" />
        <Facts items={[['11:48 PM', 'Asleep'], ['6:51 AM', 'Awake'], ['1 h 10', 'Deep sleep']]} />
        <div className="gap-l" />
        <Slab><MRow pic="watch" title="From your watch" value="7:02 AM" onClick={() => nav.push('sources')} /></Slab>
      </div>
    </>
  );
}

// ── What to track, reminders, sources ─────────────────────────────────
// Everything that can be tracked: key, object, name, how often, group. The first ones are on from the start
const PLAN = [['sugar', 'glucose', 'Fasting sugar', 'Every day', 0], ['bp', 'cuff', 'Blood pressure', '3 days a week', 0], ['weight', 'scale', 'Weight', 'Fridays', 1], ['mood', 'smile', 'Mood', 'Every morning', 1], ['temp', 'thermometer', 'Temperature', '', 1],
  ['waist', 'mannequin', 'Waist'], ['food', 'calorie', 'Food and water'], ['pain', 'brain', 'Headache'], ['breath', 'inhaler', 'Inhaler use'], ['oxygen', 'lungs', 'Oxygen'], ['cycle', 'calendar', 'Cycle']];
const PLAN_ON = { sugar: true, bp: true, weight: true, mood: true };
function ScreenTrackPlan({ nav }) {
  const [on, setOn] = useKept('PLAN_ON', PLAN_ON), [q, setQ] = useT(''), find = q.trim().toLowerCase(), hits = PLAN.filter(p => p[2].toLowerCase().includes(find));
  const row = ([k, pic, title, sub]) => <MRow key={k} pic={pic} title={title} sub={sub} end={<MSwitch label={title} on={!!on[k]} onChange={v => setOn({ ...on, [k]: v })} />} />;
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="What to track" />
      <div className="scroll">
        <MSearch placeholder="Find any measure" value={q} onChange={e => setQ(e.target.value)} />
        {find ? <><div className="gap-l" />{hits.length ? <Slab label="Found">{hits.map(row)}</Slab> : <p className="muted center" role="status">Nothing for “{q.trim()}”</p>}</> : <>
          <SectionLabel>Dr. Desai asked for</SectionLabel>
          <Slab>{PLAN.filter(p => p[4] === 0).map(row)}</Slab>
          <SectionLabel>You chose</SectionLabel>
          <Slab>{PLAN.filter(p => p[4] === 1 || (p[4] == null && on[p[0]])).map(row)}</Slab>
          <SectionLabel>From your watch</SectionLabel>
          <Slab><MRow pic="watch" title="Sleep, steps, heart rate" onClick={() => nav.push('sources')} /></Slab>
        </>}
      </div>
    </>
  );
}

// Every reminder in one place. The medicine rows are the reminders of the medicines themselves (remindersOf), put together by time
function medTimes() {
  const at = {};
  window.DB.RX.filter(r => r.active).forEach(r => remindersOf(r).forEach(x => { if (x.on || x.kept) { x.kept = true; (at[x.time] = at[x.time] || []).push({ r, x }); } }));   // switched off here, it stays in the list
  return Object.entries(at).sort(([a], [b]) => a.localeCompare(b));
}
function ScreenReminders({ nav }) {
  const [plan, setPlan] = useKept('PLAN_ON', PLAN_ON), [own, setOwn] = useKept('REMIND', { brief: true, week: true }), [quiet, setQuiet] = useKept('QUIET', { on: true, from: '22:00', to: '07:00' }), [sheet, setSheet] = useT(null), [, again] = useT(0);   // sheet: meds | quiet
  const times = medTimes(), onTimes = times.filter(([, all]) => all.some(({ x }) => remindOn(x))).length;
  const sw = (label, on, set) => <MSwitch label={label} on={!!on} onChange={set} />, hours = `${fmtTime(quiet.from)} to ${fmtTime(quiet.to)}`.replace(/:00/g, '');
  const med = ([time, all]) => {
    const one = all.length === 1, title = one ? all[0].r.name : `${all.length} medicines`, on = all.some(({ x }) => remindOn(x)), days = one && !all[0].x.days.every(Boolean) ? `, ${daysSummary(all[0].x.days)}` : '';
    const turn = (v) => { all.forEach(({ x }) => { x.on = v; if (v && !x.days.some(Boolean)) x.days = EVERY_DAY; }); again(n => n + 1); };
    return <div className="pair" key={time}><MRow pic={one ? medPic(all[0].r) : 'pillbottle'} title={title} sub={`${fmtTime(time)}${days}`} ariaLabel={`${all.map(({ r }) => r.name).join(', ')}, ${fmtTime(time)}${days}`} onClick={() => nav.push(...(one ? ['rxDetail', { id: all[0].r.id }] : ['rx']))} />{sw(`${title}, ${fmtTime(time)}, reminder`, on, turn)}</div>;
  };
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Reminders" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add a reminder" onClick={() => nav.push('trackPlan')} />} />
      <div className="scroll">
        <SectionLabel>Every day</SectionLabel>
        <Slab>
          <MRow pic="sunrise" title="Morning brief" sub="7:00 AM" end={sw('Morning brief', own.brief, v => setOwn({ ...own, brief: v }))} />
          <MRow pic="glucose" title="Fasting sugar" sub="7:30 AM" end={sw('Fasting sugar', plan.sugar, v => setPlan({ ...plan, sugar: v }))} />
          <MRow pic="pillbottle" title="Medicines" sub={onTimes ? `${onTimes} ${onTimes === 1 ? 'time' : 'times'} a day` : 'Off'} onClick={() => setSheet('meds')} />
        </Slab>
        <SectionLabel>Sundays</SectionLabel>
        <Slab><div className="pair"><MRow pic="calendar" title="Your week" sub="7:00 PM" onClick={() => nav.push('weekly')} />{sw('Your week, reminder', own.week, v => setOwn({ ...own, week: v }))}</div></Slab>
        <div className="gap-m" />
        <Slab><MRow pic="moon" title="Quiet hours" sub={quiet.on ? hours : 'Off'} onClick={() => setSheet('quiet')} /></Slab>
      </div>
      <Foot note="Works without internet"><MButton variant="secondary" block icon="bell" onClick={() => nav.toast('A test rings in 10 seconds', 'bell')}>Test on this phone</MButton></Foot>
      {sheet === 'meds' && <BottomSheet title="Medicines" sub="Tap a name to change its times" onClose={() => setSheet(null)} foot={<MButton block onClick={() => setSheet(null)}>Done</MButton>}>{times.length ? times.map(med) : <p className="muted center">No medicine has a reminder.</p>}</BottomSheet>}
      {sheet === 'quiet' && (
        <BottomSheet title="Quiet hours" sub="SOS and medicines still ring" onClose={() => setSheet(null)} foot={<MButton block onClick={() => setSheet(null)}>Done</MButton>}>
          <MRow pic="moon" title="Stay quiet" end={sw('Quiet hours', quiet.on, v => setQuiet({ ...quiet, on: v }))} />
          {quiet.on && <div className="two"><MField label="From" type="time" value={quiet.from} onChange={e => e.target.value && setQuiet({ ...quiet, from: e.target.value })} /><MField label="To" type="time" value={quiet.to} onChange={e => e.target.value && setQuiet({ ...quiet, to: e.target.value })} /></div>}
        </BottomSheet>
      )}
    </>
  );
}

const DEVICES = [['watch', 'Watch'], ['glucose', 'Sugar meter'], ['cuff', 'Pressure cuff'], ['scale', 'Scale'], ['thermometer', 'Thermometer'], ['inhaler', 'Smart inhaler']];
function ScreenSources({ nav }) {
  const [first, setFirst] = useKept('STEPS_FIRST', 'watch'), [sheet, setSheet] = useT(null), close = () => setSheet(null);
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Where data comes from" />
      <div className="scroll">
        <Slab>
          <MRow pic="watch" title="Watch" sub="6 min ago" onClick={() => nav.toast('Sleep, steps, heart rate, oxygen', 'watch')} />
          <MRow pic="mobile" title="This phone" sub="6 min ago" onClick={() => nav.toast('Counts steps', 'phone')} />
          <MRow pic="glucose" title="Sugar meter" sub="7:40 AM" onClick={() => nav.push('vitalDetail', { metric: 'glucose' })} />
          <MRow pic="scale" title="Weighing scale" sub="7:00 AM" onClick={() => nav.push('vitalDetail', { metric: 'weight' })} />
          <MRow pic="inhaler" title="Smart inhaler" sub="Not seen for 9 days" tone="warn" onClick={() => nav.toast('Hold it near the phone with the app open', 'info-circle')} />
          <MRow pic="report" title="Lab reports" sub={`${window.DB.CAT_RECORDS.labs.length} added`} onClick={() => nav.push('catDetail', { id: 'labs' })} />
        </Slab>
        <SectionLabel>If two devices count steps</SectionLabel>
        <Slab><MRow pic="shoe" title="Steps" sub={first === 'watch' ? 'Watch first, then phone' : 'Phone first, then watch'} onClick={() => setSheet('steps')} /></Slab>
      </div>
      <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => setSheet('add')}>Add a device</MButton></Foot>
      {sheet === 'steps' && <BottomSheet title="Which counts first?" onClose={close} foot={<MButton block onClick={close}>Done</MButton>}><Keys big cols={2} items={[['watch', 'Watch'], ['mobile', 'Phone']].map(([obj, label]) => ({ obj, label, on: first === obj, onClick: () => setFirst(obj) }))} /></BottomSheet>}
      {sheet === 'add' && <BottomSheet title="Add a device" onClose={close} foot={<MButton variant="quiet" block onClick={() => { close(); nav.push('upload'); }}>Add a file instead</MButton>}><Keys big items={DEVICES.map(([obj, label]) => ({ obj, label, onClick: () => { close(); nav.toast(`Demo only. This would look for your ${label.toLowerCase()}`, 'info-circle'); } }))} /></BottomSheet>}
    </>
  );
}

// ── To do, the week, the doctor's page ────────────────────────────────
// Each alert adds one step here. Its words come from the doctor, or from a list a clinician signed
const EYE_DOCS = ['specialtyDocs', { spec: 'Ophthalmology' }];
const TODO = [['Morning sugar, 7 days', 'Dr. Desai', , , , 'glucose'], ['HbA1c blood test', 'By 21 June', 'Book the blood test', ['specialtyDocs', { spec: 'Endocrinology' }], , 'lab'], ['Eye check', '2 months late', 'Book the eye check', EYE_DOCS, 'warn', 'eye']];
function ScreenTodo({ nav }) {
  const [ticks, setTicks] = useKept('TODO_DONE', { 0: true }), d = TODO.map((_, i) => !!ticks[i]), flip = (i) => setTicks({ ...ticks, [i]: !ticks[i] }), n = d.filter(Boolean).length, all = n === TODO.length;
  const next = TODO.map((x, i) => i).filter(i => !d[i]).sort((a, b) => (TODO[b][4] ? 1 : 0) - (TODO[a][4] ? 1 : 0))[0], to = next != null && TODO[next];
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="To do" />
      <div className="scroll">
        <Dial size={200} parts={d.map(x => (x ? 'done' : 'todo'))} label={`${n} of ${TODO.length} done`}>{all ? <><I name="check-lg" style={{ fontSize: 40, color: 'var(--action-text)' }} /><span className="t">All done</span></> : <><span className="n">{n}</span><span className="s">of {TODO.length} done</span></>}</Dial>
        <div className="gap-l" />
        <Slab>{TODO.map(([title, sub, , , tone, pic], i) => <MRow key={title} pic={pic} title={title} sub={d[i] ? 'Done' : sub} tone={d[i] ? '' : tone} picked={d[i]} square onClick={() => flip(i)} />)}</Slab>
      </div>
      {to && to[2] && <Foot><MButton block onClick={() => nav.push(...to[3])}>{to[2]}</MButton></Foot>}
    </>
  );
}

const WEEK_PICKS = [['shoe', 'Walk after dinner', true], ['moon', 'In bed by 11', true], ['clock', 'Change nothing']];   // true: the brief shows it every morning
function ScreenWeekly({ nav }) {
  const [pick, setPick] = useT(window.DB.WEEK_PICK), days = dosesTaken().slice(3, 10), short = days.filter(d => d < 1).length;   // 1 to 7 June of the 14 days that begin on 29 May
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Your week" sub="1 to 7 June" />
      <div className="scroll">
        <SectionLabel>Medicines taken</SectionLabel>
        <Beads values={days} labels={['M', 'T', 'W', 'T', 'F', 'S', 'S']} label={`Medicines taken each day, ${short} ${short === 1 ? 'day' : 'days'} with a missed dose`} />
        <SectionLabel>Against the week before</SectionLabel>
        <Slab><MRow pic="moon" title="Sleep" value="+20" unit="min" /><MRow pic="shoe" title="Steps" value="-1,100" unit="a day" /></Slab>
        <SectionLabel>One change for next week</SectionLabel>
        <Keys big items={WEEK_PICKS.map(([obj, x]) => ({ obj, label: x, on: pick === x, onClick: () => setPick(x) }))} />
      </div>
      <Foot><MButton block disabled={!pick} onClick={() => { window.DB.WEEK_PICK = pick; nav.toast(WEEK_PICKS.find(([, x]) => x === pick)[2] ? 'Set. It is in your morning brief' : 'Set. Nothing changes'); nav.reset('home'); }}>Set it</MButton></Foot>
    </>
  );
}

// What a doctor needs in one minute. Same page for the patient (share) and for the clinic (dxPatientTrack), each with its own data
// The patient's page is worked out from the readings of the app. The clinic's is a sample of a second person
const docRing = (label, v) => ({ ...v, label, s: v.tone === 'watch' && v.words, aria: `${label} ${v.n}${v.words ? `, ${v.words.toLowerCase()}` : ''}` });
function docPage(who) {
  const { vitalNow } = window.DB;
  if (who === 'sunita') return {
    since: '12 September', whose: 'Dr. Nair’s target', series: [168, 171, 160, 158, 162, 151, 156, 153, 146, 150, 147, 152, 145, 148], band: [80, 130],
    rings: [docRing('Fasting sugar', { n: '148', value: 148, min: 60, max: 180, lo: 80, hi: 130, tone: 'watch', words: 'Above 130' }), docRing('Pressure', { n: '138/86', value: 138, min: 80, max: 180, hi: 130, tone: 'watch', words: 'Above 130/85' }), docRing('Doses taken', { n: '81%', value: 81 })],
    tell: [['neuron', 'Tingling in the feet', '3 times this month', 'warn'], ['eye', 'Eye check', 'Never done']],
  };
  const g = vitalNow('glucose'), bp = vitalNow('bp'), high = g.series.filter(x => x > g.hi).length, mine = (v) => { const { value, min, max, lo, hi, tone } = vitalRing(v); return { n: v.current, value, min, max, lo, hi, tone, words: v.off ? `${v.words.split(' ')[0]} ${v.key === 'bp' ? '130/85' : v.where === 'above' ? v.hi : v.lo}` : 'On target' }; };
  return {
    since: '18 April', whose: DESAI, series: g.series, band: g.band, rings: [docRing('Fasting sugar', mine(g)), docRing('Pressure', mine(bp)), docRing('Doses taken', { n: '94%', value: 94 })],
    tell: [g.off && ['glucose', `Sugar ${g.words.toLowerCase()}`, `${high} of ${g.series.length} mornings`, 'warn'], bp.off && ['cuff', `Pressure ${bp.words.toLowerCase()}`, bp.current, 'warn'], eyeDone() ? ['eye', 'Eye check', 'Done'] : ['eye', 'Eye check', '2 months late', 'warn']].filter(Boolean),
  };
}
function DoctorPage({ who }) {
  const p = docPage(who), target = `${p.band[0]} to ${p.band[1]}`;
  return (
    <>
      <SectionLabel>Since {p.since}</SectionLabel>
      <Rings size={96} items={p.rings} />
      <div className="gap-m" />
      <Trend series={p.series} band={p.band} label={`Fasting sugar over 14 readings, from ${Math.min(...p.series)} to ${Math.max(...p.series)}. ${p.whose} ${target}`} />
      <p className="small muted gap-t">{p.whose}, {target}</p>
      <SectionLabel>Talk about</SectionLabel>
      <Slab>{p.tell.map(([pic, title, sub, tone]) => <MRow key={title} pic={pic} title={title} sub={sub} tone={tone} />)}</Slab>
    </>
  );
}
// This page alone goes to the doctor, not the test reports behind it
const DOC_SHARE = { what: 'One-page summary', says: 'This page only: sugar, pressure, doses and what to talk about', pick: 'desai', expiry: '30 days', span: { hiTypes: ['One-page summary'], from: '18 Apr 2026', to: '12 Jun 2026' } };
function ScreenDoctorView({ nav }) {
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="For your doctor" />
      <div className="scroll"><DoctorPage who="aarav" /></div>
      <Foot note="This page only, until 12 July"><MButton block onClick={() => nav.push('share', DOC_SHARE)}>Share</MButton></Foot>
    </>
  );
}
function ScreenDxPatientTrack({ nav }) {
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Sunita Deshmukh" sub="52, female" />
      <div className="scroll"><MBanner tone="error" title="Allergic to penicillin" /><DoctorPage who="sunita" /></div>
      <Foot note="Shared until she withdraws"><MButton block onClick={() => nav.push('dxConsult')}>Start the visit</MButton></Foot>
    </>
  );
}

// ── New research, matched on the phone ────────────────────────────────
const STUDY_TOPICS = [['glucose', 'Diabetes'], ['lungs', 'Asthma'], ['heart', 'Heart'], ['moon', 'Sleep']];
function ScreenResearch({ nav }) {
  const open = (id) => () => nav.push('researchDetail', { id }), [topics, setTopics] = useKept('STUDY_TOPICS', { Diabetes: true, Asthma: true, Heart: true, Sleep: true }), [sheet, setSheet] = useT(false);
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="New research" trailing={<MIconBtn icon="sliders" ariaLabel="Choose topics" onClick={() => setSheet(true)} />} />
      <div className="scroll">
        <h2 className="say">{Object.keys(STUDIES).length} new for you</h2>
        <div className="gap-l" />
        <Slab>{Object.entries(STUDIES).map(([id, s]) => <MRow key={id} pic={s.obj} title={s.title} sub={s.sure} onClick={open(id)} />)}</Slab>
        <SectionLabel>Safety notices</SectionLabel>
        <Slab><MRow pic="pillbottle" title="None for your medicines" sub="Sample, not a real check" /></Slab>
      </div>
      <Foot note="Matched on this phone. We do not see what you read" />
      {sheet && <BottomSheet title="Topics" sub="For the next studies" onClose={() => setSheet(false)} foot={<MButton block onClick={() => setSheet(false)}>Done</MButton>}>{STUDY_TOPICS.map(([pic, t]) => <MRow key={t} pic={pic} title={t} end={<MSwitch label={t} on={!!topics[t]} onChange={v => setTopics({ ...topics, [t]: v })} />} />)}</BottomSheet>}
    </>
  );
}
// Samples only: no real study is quoted, and no clinician has checked these. level: how sure the evidence is, 3 high, 2 moderate, 1 low, in the
// source's own grade. Very low is never shown
const STUDIES = {
  walk: { obj: 'shoe', title: 'Sample: a walk after meals', found: 'Sugar rose less after a 15 minute walk.', sure: 'Strong evidence', level: 3, facts: [['9', 'Studies'], ['1,200', 'People'], ['1 of 9', 'From India']], open: 'How long it lasts' },
  sleep: { obj: 'moon', title: 'Sample: short nights and sugar', found: 'Morning sugar was a little higher after short nights.', sure: 'Early signs', level: 1, facts: [['2', 'Studies'], ['640', 'People'], ['None', 'From India']], open: 'What comes first' },
};
function ScreenResearchDetail({ nav, params }) {
  const s = STUDIES[params && params.id] || STUDIES.walk;
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="Study" trailing={<MIconBtn icon="box-arrow-up-right" ariaLabel="Open the study" onClick={() => nav.toast('A sample has no study to open', 'box-arrow-up-right')} />} />
      <div className="scroll">
        <Dial size={200} parts={[0, 1, 2].map(i => (i < s.level ? 'done' : 'todo'))} label={`How sure is this? ${s.sure}, ${s.level} of 3`}><Obj name={s.obj} size={64} /><span className="t">{s.sure}</span></Dial>
        <div className="gap-m" />
        <h2 className="say center">{s.title}</h2>
        <p className="center muted">{s.found}</p>
        <div className="gap-m" />
        <Facts items={s.facts} />
        <div className="gap-m" />
        <Slab><KV rows={[['Not known', s.open], ['Checked by', 'Nobody yet', 'warn']]} /></Slab>
      </div>
      <Foot note="Never change a medicine alone"><MButton block onClick={() => nav.push('chat', { id: 'desai' })}>Ask Dr. Desai</MButton></Foot>
    </>
  );
}

// ── AI assistants, and what runs on this phone ────────────────────────
// Whether an assistant may read is one fact, kept with the consents (useAbha). What it read stands in the same list as every other view
function ScreenAiAccess({ nav }) {
  const { ai: on, stopAi } = useAbha(), [open, setOpen] = useT(false), last = window.DB.ACCESS_LOG.find(e => e.who === AI_NAME), at = last.when.split(' · ')[1];
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="AI assistants" />
      <div className="scroll">
        <Way from={{ pic: 'lab', t: 'Medicines, tests' }} to={{ icon: 'stars', t: on ? 'Your assistant' : 'Nobody' }} ride={on ? 'key' : undefined} at={on ? .5 : 0} label={on ? 'Your assistant can read medicines and tests' : 'No assistant can read your record'} />
        <h2 className="say center">{on ? '6 days left' : 'Nobody can read'}</h2>
        <div className="gap-l" />
        {on && <><Signs items={[{ icon: 'eye', t: 'Only reads' }, { icon: 'clock', t: 'Ends 18 June' }]} /><div className="gap-l" /></>}
        <Slab>{on && <MRow icon="stars" title={AI_NAME} sub={`Read today, ${at}`} onClick={() => setOpen(true)} />}<MRow icon="journal-text" title="Every read" onClick={() => nav.push('accessLog')} /></Slab>
        <p className="center small muted gap-t">What it has read cannot be taken back</p>
      </div>
      <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => nav.toast('Demo only. This opens the assistant to sign in', 'box-arrow-up-right')}>Connect an assistant</MButton></Foot>
      {open && <BottomSheet title={AI_NAME} onClose={() => setOpen(false)} foot={<MButton variant="danger" block onClick={() => { stopAi(); setOpen(false); nav.toast('Stopped. It can no longer read', 'slash-circle'); }}>Stop access</MButton>}>
        <KV rows={[['Can read', 'Medicines, lab results'], ['Cannot', 'Sign, pay, share or delete'], ['Last read', `Today, ${at}`], ['Ends', 'Thu 18 June']]} />
      </BottomSheet>}
    </>
  );
}

function ScreenOnPhone({ nav }) {
  const [got, setGot] = useKept('SPEECH', false), [backup, setBackup] = useKept('BACKUP', false), [sheet, setSheet] = useT(false), close = () => setSheet(false);
  return (
    <>
      <MHeader leading={<TBack nav={nav} />} title="This phone" />
      <div className="scroll">
        <Moment small obj="mobile" title={backup ? 'On this phone, and backed up' : 'Only on this phone'}><p>{backup ? 'The copy is locked. Only you can open it.' : 'If you lose it, your readings are gone.'}</p></Moment>
        <div className="gap-m" />
        <Slab>
          <MRow pic="heartmonitor" title="Trends and alerts" value="On" />
          <MRow pic="report" title="Read lab reports" value="On" />
          <MRow pic="mic" title="Hindi and English speech" value={got ? 'On' : 'Get'} valueTone={got ? '' : 'act-text'} onClick={got ? undefined : () => { setGot(true); nav.toast('Downloads on Wi-Fi only', 'download'); }} />
        </Slab>
        <SectionLabel>Only if you say yes</SectionLabel>
        <Slab><MRow pic="lock" title="Locked backup" value={backup ? 'On' : 'Off'} onClick={() => setSheet(true)} /></Slab>
      </div>
      {sheet && (
        <BottomSheet title={backup ? 'Stop the backup?' : 'Keep a locked backup?'} sub="Readings and records you added" onClose={close}
          foot={<div className="stack s"><MButton block variant={backup ? 'danger' : 'primary'} onClick={() => { setBackup(!backup); close(); nav.toast(backup ? 'Backup is off' : 'Backup is on'); }}>{backup ? 'Stop and delete the copy' : 'Turn on backup'}</MButton><MButton variant="quiet" block onClick={close}>Not now</MButton></div>}>
          <Signs items={[{ obj: 'lock', t: 'Locked before it leaves' }, { obj: 'user', t: 'Only you can open it' }, { obj: 'bin', t: 'Deleted when you stop' }]} />
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ScreenBrief, ScreenBriefAsk, ScreenTrack, ScreenTrackTopic, ScreenMeasure, ScreenTrackPlan, ScreenReminders, ScreenSources, ScreenTodo, ScreenWeekly, ScreenDoctorView, ScreenDxPatientTrack, ScreenResearch, ScreenResearchDetail, ScreenAiAccess, ScreenOnPhone });

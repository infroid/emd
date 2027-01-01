// screens_clinic.jsx: the solo clinic. The doctor's app (dx*) and the patient's side of a visit (px*): booking page, chat, visit, check-in, consent.
// All data is made up. The checks before signing, the red flags and every clinical word need a clinician's review.

const { useState, useEffect, useRef } = React;

const CLINIC_TABS = [
  { key: 'today', icon: 'calendar4', label: 'Today' },
  { key: 'inbox', icon: 'chat-heart', label: 'Follow-ups', badge: 2 },
];
const TAB_ROOTS = { today: 'dxToday', inbox: 'dxInbox' };

const DX_TESTS = ['HbA1c', 'Lipid profile'];   // offered for a tap, never ordered by the app

// ── One day at the clinic, shared by all its screens ──────────────────
// Sunita has a file with a finished sample visit. For everyone else the pages start empty and say so
const DX_FILE = {
  allergy: 'penicillin', agreed: true, secs: 134,
  facts: [{ n: '7.4', u: '%', label: 'HbA1c' }, { n: '138/86', u: 'mmHg', label: 'Blood pressure' }, { n: '12', u: 'Sep', label: 'Last visit' }],
  history: [['Has', 'Type 2 diabetes, hypertension'], ['Takes', 'Metformin 500 mg a day, telmisartan 40 mg a day']],
  talk: [
    ['Sunita', <>Sugar subah <b>fasting 148</b> aa raha hai, aur pairon mein <b>jhunjhuni</b> hoti hai.</>],
    ['You', <>HbA1c 7.4 hai, <b>sugar control mein nahi hai</b>. <b>Metformin 500 ko 1000{'\u00a0'}mg per day</b> karte hain, <b>glimepiride 1{'\u00a0'}mg subah</b> shuru karo. Sugar log karna, <b>2 hafte mein revisit</b>. <b>HbA1c aur lipid 3 mahine baad</b> repeat karenge.</>],
  ],
  meds: [
    { id: 1, name: 'Metformin 500 mg', when: '1 tablet, morning and night, after food', days: '30 days', said: 'Metformin 500 ko 1000 mg per day', change: 'Was 500, now 1,000 mg daily' },
    { id: 2, name: 'Glimepiride 1 mg', when: '1 tablet, morning, before breakfast', days: '30 days', said: 'glimepiride 1 mg subah shuru karo', isNew: true },
    { id: 3, name: 'Telmisartan 40 mg', when: '1 tablet, morning', days: 'continue' },
  ],
  maybe: ['Type 2 diabetes, uncontrolled', 'Hypertension', 'Peripheral neuropathy, suspected'], dx: ['Type 2 diabetes, uncontrolled'], tests: DX_TESTS, advice: 'Log fasting sugar daily', back: 14,
};
const DX = {
  seen: 6, past: [], finished: [], routine: { onTrack: 9, refills: [{ id: 1, name: 'Rohit Joshi', med: 'Telmisartan 40 mg', last: '3 Oct' }, { id: 2, name: 'Sunita Deshmukh', med: 'Atorvastatin 10 mg', last: '12 Sep' }] },
  queue: [
    { id: 'sd', at: '10:30', name: 'Sunita Deshmukh', age: '52, female', why: 'Diabetes', from: 'The website', here: true, file: DX_FILE },
    { id: 'am', at: '10:45', name: 'Arjun Mehta', age: '34, male', why: 'Fever', from: 'The app', here: true },
    { id: 'kr', at: '11:00', name: 'Kavya Rao', age: '8, female', why: 'Cough', from: 'The app', fee: 'Paid ₹400', here: true },
    { id: 'w1', at: '11:15', name: 'Walk-in', why: 'New patient', fee: 'Due', here: true },
    { id: 'rj', at: '11:30', name: 'Rohit Joshi', age: '61, male', why: 'Blood pressure', from: 'The app' },
  ],
  replies: [
    { id: 'am', name: 'Arjun Mehta', who: '34, day 3, 12 min ago', red: true, en: 'Fever still 102°F, vomited twice', said: 'Bukhar abhi bhi 102 hai, do baar ulti hui.', short: 'Fever, vomiting', obj: 'thermometer', n: '102', u: '°F', also: 'Vomited twice',
      why: 'Fever not settling. Given paracetamol and ORS.' },
    { id: 'sd', name: 'Sunita Deshmukh', who: '52, day 3, 1 hour ago', en: 'Felt dizzy this morning, had skipped breakfast', said: 'Chakkar aaya subah, nashta nahi kiya tha.', short: 'dizziness', obj: 'dizzy', word: 'Dizzy', also: 'Skipped breakfast',
      why: 'Started a new medicine 3 days ago, glimepiride.' },
  ],
};
// What the desk has to know about someone in the queue: why they came, an open fee, whether they are here
const dxNote = (p) => { const open = [p.fee === 'Due' && 'fee due', !p.here && 'not here yet'].filter(Boolean).join(', '); return <>{p.why}{open && <>, <span className="warn">{open}</span></>}</>; };
const DxFace = ({ name, large }) => <Avatar large={large} name={name}>{name === 'Walk-in' ? <I name="person" style={{ fontSize: large ? 48 : 22 }} /> : name.split(' ').map(w => w[0]).slice(0, 2).join('')}</Avatar>;
const dxFirst = (p) => (p.name === 'Walk-in' ? 'The patient' : p.name.split(' ')[0]);
const dxFind = (params) => [...DX.queue, ...DX.past].find(p => p.id === (params && params.id)) || [...DX.queue, ...DX.past].find(p => p.file);
const dxCall = (nav, who) => nav.toast(`Demo only. This would call ${who}`, 'telephone');
const dxOffline = (nav, what) => { const off = window.NetSim.offline; if (off) nav.toast(/^आप/.test(what) ? what : `You are offline. ${what}`, 'cloud-slash'); return off; };

// ── Today: who is next? ───────────────────────────────────────────────
function DxWalkIn({ onAdd, onClose }) {
  const [name, setName] = useState(''), [why, setWhy] = useState(''), [err, setErr] = useState('');
  const taken = DX.queue.map(p => { const [h, m] = p.at.split(':').map(Number); return h * 60 + m; }), free = Math.max(...(taken.length ? taken : [690])) + 15, at = `${Math.floor(free / 60)}:${String(free % 60).padStart(2, '0')}`;   // after the latest time in the queue, whoever is seen first
  const add = () => { if (!name.trim()) { setErr('Enter a name'); return; } onAdd({ id: `w${Date.now()}`, at, name: name.trim(), why: why.trim() || 'New patient', fee: 'Due', here: true }); };
  return (
    <BottomSheet title="Add a walk-in" onClose={onClose} foot={<MButton block onClick={add}>Add to the queue</MButton>}>
      <div className="fields">
        <Big label="Next free time" value={at} />
        <MField label="Name" value={name} error={err} onChange={e => { setName(e.target.value); setErr(''); }} />
        <MField label="Reason, if they say" placeholder="Such as cough" value={why} onChange={e => setWhy(e.target.value)} />
      </div>
    </BottomSheet>
  );
}

function ScreenDxToday({ nav }) {
  const [sheet, setSheet] = useState(null);   // 'walkin' or someone in the queue
  const [now, ...rest] = DX.queue, waiting = rest.filter(p => p.here).length, open = DX.replies.filter(r => !r.done), close = () => setSheet(null);
  const add = (p) => { DX.queue.push(p); close(); nav.toast(`${p.name} is in the queue for ${p.at}`); };
  const first = (p) => { DX.queue = [p, ...DX.queue.filter(x => x !== p)]; close(); nav.toast(`${dxFirst(p)} is next`); };
  return (
    <>
      <MLargeHead greeting={`Tue 24 Dec, ${DX.seen} seen, ${waiting} waiting`} title="Dr. Nair" trailing={<MIconBtn icon="person-plus" ariaLabel="Add a walk-in" onClick={() => setSheet('walkin')} />} />
      <div className="scroll">
        {now ? <>
          <Dial size={212} parts={[...Array(DX.seen).fill('done'), ...DX.queue.map(() => 'todo')]} label={`${DX.seen} seen today, ${DX.queue.length} to come${now.file ? `. Open the readings of ${now.name}` : ''}`} onClick={now.file ? () => nav.push('dxPatientTrack') : undefined}><DxFace large name={now.name} /></Dial>
          <div className="gap" />
          <h2 className="say center">{now.name}</h2>
          <p className="muted center">{now.at}, {dxNote(now)}</p>
          <div className="gap" />
          <MButton block onClick={() => nav.push('dxConsult', { id: now.id })}>Start the visit</MButton>
        </> : <StateEmpty obj="calendar" title="No one is waiting" actionLabel="Add a walk-in" onAction={() => setSheet('walkin')} />}
        <div className="gap-l" />
        {open.length > 0 && <Slab><MRow lead={<Faces names={open.map(r => r.name)} />} title={open.length > 1 ? `${open.length} replies need you` : '1 reply needs you'} sub={open.map(r => r.short).join(', ')} tone="warn" onClick={() => nav.tab('inbox')} /></Slab>}
        {rest.length > 0 && <>
          <SectionLabel>After that</SectionLabel>
          <Slab>{rest.map(p => <MRow key={p.id} lead={<DxFace name={p.name} />} title={p.name} sub={dxNote(p)} value={p.at} onClick={() => setSheet(p)} />)}</Slab>
        </>}
      </div>
      {sheet === 'walkin' && <DxWalkIn onAdd={add} onClose={close} />}
      {sheet && sheet.id && (
        <BottomSheet title={sheet.name} sub={`${sheet.why}, ${sheet.age || 'age not recorded'}`} onClose={close} foot={sheet.here ? <MButton variant="secondary" block onClick={() => first(sheet)}>Take next</MButton> : <MButton variant="quiet" block onClick={close}>Close</MButton>}>
          <Signs items={[
            { obj: 'clock', t: sheet.at }, { obj: 'pin', t: sheet.here ? 'Here, waiting' : 'Not here yet', tone: sheet.here ? '' : 'warn' },
            { obj: sheet.from ? 'mobile' : 'hospital', t: sheet.from ? `Booked ${sheet.from === 'The app' ? 'in the app' : 'on the website'}` : 'Walked in' },
            sheet.fee && { obj: 'cash', t: sheet.fee === 'Due' ? 'Fee due' : sheet.fee, tone: sheet.fee === 'Due' ? 'warn' : '' },
          ]} />
        </BottomSheet>
      )}
    </>
  );
}

// ── Consultation: the app listens, the doctor writes ──────────────────
// The open draft lives on the patient, so no page change can lose it
const dxDraft = (p) => { const f = p.file || {}; return p.rx || (p.rx = { meds: f.meds || [], dx: f.dx || [], tests: f.tests || [], advice: f.advice || '', back: f.back || 0, nudge: true }); };

function ScreenDxConsult({ nav, params }) {
  const [p] = useState(() => dxFind(params)), f = p.file || {}, who = dxFirst(p), tests = dxDraft(p).tests, [, redraw] = useState(0);
  const [agreed, setAgreed] = useState(!!f.agreed), [on, setOn] = useState(!!f.agreed), [secs, setSecs] = useState(f.secs || 0);
  const [note, setNote] = useState(p.note || ''), [sheet, setSheet] = useState(null), close = () => setSheet(null), allergy = p.allergy || f.allergy;   // sheet: notes | vitals | tests
  useEffect(() => { if (!on) return; const t = setInterval(() => setSecs(s => s + 1), 1000); return () => clearInterval(t); }, [on]);
  const flip = (t) => { p.rx = { ...p.rx, tests: tests.includes(t) ? tests.filter(y => y !== t) : [...tests, t] }; redraw(n => n + 1); };
  const allow = (yes) => { setAgreed(yes); if (!yes) setOn(false); };   // without a yes nothing is recorded
  const draft = () => { setOn(false); nav.push('dxRx', { id: p.id, heard: secs > 0 }); };
  const clock = `${Math.floor(secs / 60)}:${String(secs % 60).padStart(2, '0')}`, state = on ? 'Listening' : secs ? 'Paused' : 'Not recording';
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={p.name} sub={p.age || p.why} />
      <div className="scroll">
        <Slab><MRow pic="allergy" title={dxAllergy(allergy)} danger={!!allergy && allergy !== 'none'} sub={!allergy && 'Ask before you prescribe'} tone="warn" /></Slab>
        <div className="gap" />
        <Dial size={230} value={secs % 60} max={60} onClick={agreed ? () => setOn(!on) : undefined} label={agreed ? `${state}, ${clock}. ${on ? 'Pause' : 'Start'}` : 'Not recording'}>
          <span className="n num">{clock}</span><span className="s">{state}</span>{agreed && <span className="go">{on ? 'Pause' : 'Start'}</span>}
        </Dial>
        <div className="gap" />
        {f.agreed ? <p className="center small muted"><I name="mic" /> {who} agreed to recording at check-in.<br />Audio is deleted once you sign.</p>
          : <MCheck on={agreed} onChange={allow} label={`${who} agrees to recording`} note="Ask first. Audio is deleted once you sign." />}
        <div className="gap-l" />
        <Keys big items={[
          { obj: 'report', label: 'Notes', onClick: () => setSheet('notes') },
          { obj: 'heartmonitor', label: 'Vitals', aria: 'Vitals and history', onClick: () => setSheet('vitals') },
          { obj: 'lab', label: tests.length ? `Tests, ${tests.length}` : 'Tests', onClick: () => setSheet('tests') },
        ]} />
      </div>
      <Foot><MButton block onClick={draft}>{on ? 'Stop and draft prescription' : 'Draft prescription'}</MButton></Foot>
      {sheet === 'notes' && <BottomSheet title="Notes" onClose={close} foot={<MButton variant="secondary" block onClick={close}>Done</MButton>}>
        <div className="stack">
          {f.talk ? <div className="talk">{f.talk.map(([w, t]) => <div key={w} className={`bubble ${w === 'You' ? 'me' : ''}`}><span className="sr">{w}: </span>{t}</div>)}</div> : <p className="muted">Nothing heard yet.</p>}
          <MField label="Your own note" placeholder="Only the clinic sees this" multiline rows={2} value={note} onChange={e => { p.note = e.target.value; setNote(p.note); }} />
        </div>
      </BottomSheet>}
      {sheet === 'vitals' && <BottomSheet title="Vitals and history" onClose={close} foot={<MButton variant="secondary" block onClick={close}>Done</MButton>}>
        {f.facts ? <><Rings items={f.facts} /><div className="gap" /><KV rows={f.history} /></> : <p className="muted">Nothing recorded yet.</p>}
      </BottomSheet>}
      {sheet === 'tests' && <BottomSheet title="Tests to order" onClose={close} foot={<MButton variant="secondary" block onClick={close}>Done</MButton>}>
        {DX_TESTS.map(t => <MRow key={t} pic="lab" square picked={tests.includes(t)} title={t} onClick={() => flip(t)} />)}
      </BottomSheet>}
    </>
  );
}

// ── Prescription: is every line right? Then the doctor signs ──────────
// The times a doctor named, as pictures. A picture may not add to a prescription: "three times a day" or "after dinner" stays in words,
// and an amount is only drawn when there is just one number, so "1 in the morning, 2 at night" is never shown as 1 and 1
const dxTimes = (when) => { const at = [/morning/i, /midday|\bnoon/i, /evening/i, /night/i].map(re => (re.test(when) ? 1 : 0)); return at.some(Boolean) && !/afternoon|bed|lunch|dinner|hour|times|twice|needed|alternate|every (other|\d|second)|week/i.test(when) ? at : null; };
// in a row only the times that count. The whole day, with its amounts, is in the sheet
const DxAt = ({ at }) => <span className="pair" aria-hidden="true">{window.DB.DAY_PARTS.map(([obj], i) => at[i] ? <Obj key={obj} name={obj} size={28} /> : null)}</span>;   // the words stand next to it
const dxAmount = (when) => { const n = when.match(/\d+(\.\d+)?|½/g); return n && n.length === 1 && !/half|quarter/i.test(when) && n[0]; };
const dxRest = (when) => { const t = when.split(', ').filter(w => !/^(morning|midday|noon|evening|night|and| )+$/i.test(w.trim())).join(', '); return t && t[0].toUpperCase() + t.slice(1); };
const dxPic = (m) => (/syrup|\bml\b/i.test(m.name + m.when) ? 'syrup' : /capsule/i.test(m.name + m.when) ? 'capsule' : /tablet/i.test(m.name + m.when) ? 'tablet' : 'pillbottle');   // the form, if the words name one
// Only names can be compared here, so the page says what is not checked
const DX_ALLERGY = window.DB.ALLERGY_GROUPS;
const dxHits = (allergy, name) => !!allergy && allergy !== 'none' && (DX_ALLERGY[allergy.toLowerCase()] || { test: (n) => n.toLowerCase().includes(allergy.toLowerCase()) }).test(name);
const dxAllergy = (a) => (!a ? 'Allergies not recorded' : a === 'none' ? 'No known allergies' : `${a[0].toUpperCase()}${a.slice(1)} allergy`);
function DxAllergySheet({ who, onSave, onClose }) {
  const [t, setT] = useState('');
  return (
    <BottomSheet title={`Is ${who === 'The patient' ? 'the patient' : who} allergic to a medicine?`} onClose={onClose} foot={<div className="stack s"><MButton block disabled={!t.trim()} onClick={() => onSave(t.trim().toLowerCase())}>Save</MButton><MButton variant="secondary" block onClick={() => onSave('none')}>None known</MButton></div>}>
      <MField label="Medicine" placeholder="Such as penicillin" value={t} onChange={e => setT(e.target.value)} />
    </BottomSheet>
  );
}

function DxMedSheet({ med, allergy, who, onSave, onRemove, onClose }) {
  const [f, setF] = useState(med || { name: '', when: '', days: '' }), [err, setErr] = useState({}), [edit, setEdit] = useState(!med), due = med && med.change && !med.ok, clash = med && !edit && dxHits(allergy, med.name);
  const field = (k, label, placeholder) => <MField label={label} placeholder={placeholder} value={f[k]} error={err[k]} onChange={e => { setF({ ...f, [k]: e.target.value }); setErr({}); }} />;
  const save = () => {
    const e = {};
    if (!/\d/.test(f.name)) e.name = 'Enter the name and the strength';
    if (dxHits(allergy, f.name)) e.name = `This is a ${allergy}. ${who} is allergic to it`;
    if (!f.when.trim()) e.when = 'Enter how much and when';
    if (!f.days.trim()) e.days = 'Enter for how long';
    setErr(e); if (Object.keys(e).length) { setEdit(true); return; }
    const key = med && !med.typed && ['name', 'when'].find(k => f[k].trim() !== med[k]);   // not what the draft said: it needs its own yes
    onSave({ ...f, ...(key ? { change: `Was ${med[key]}, now ${f[key].trim()}`, ok: false } : { ok: true }) });
  };
  return (
    <BottomSheet title={med ? med.name : 'Add a medicine'} sub={!med ? undefined : med.said ? `You said “${med.said}”` : med.typed ? 'You typed this' : 'From the last prescription'} onClose={onClose}
      foot={<div className="stack"><MButton block onClick={clash ? () => setEdit(true) : edit || due ? save : onClose}>{clash ? 'Change it' : !med ? 'Add medicine' : due ? 'Confirm this dose' : edit ? 'Save' : 'Done'}</MButton>
        {med && <div className="btns">{!edit && !clash && <MButton variant="secondary" onClick={() => setEdit(true)}>Change</MButton>}<MButton variant="secondary" red onClick={onRemove}>Remove</MButton></div>}</div>}>
      <div className="fields">
        {clash && <MBanner tone="error" title={`This is a ${allergy}`}>{who} is allergic to it.</MBanner>}
        {dxTimes(f.when) && dxAmount(f.when) && <DoseDay at={dxTimes(f.when).map(x => x && dxAmount(f.when))} label={f.when} />}
        {!edit && <p className="center strong">{`${f.when}, ${f.days.replace(' ', '\u00a0')}`}</p>}
        {med && med.change && <MBanner tone="warn" title={med.change}>{med.isNew ? 'Not what the draft said.' : 'Not the same as last time.'}</MBanner>}
        {edit && field('name', 'Medicine and strength', 'Such as Metformin 500 mg')}
        {edit && field('when', 'How much and when', 'Such as 1 tablet at night')}
        {edit && field('days', 'For how long', 'Such as 30 days')}
      </div>
    </BottomSheet>
  );
}

// Everything else on the prescription: diagnosis, tests, advice, the next visit
const DX_PART = { dx: ['Diagnosis', 'Another diagnosis'], tests: ['Tests', 'Another test'], advice: ['Advice', 'What should they do?'], back: ['Next visit'] };
const dxDay = (n) => { const d = new Date(2024, 11, 24 + n); return { d: d.getDate(), m: d.toLocaleString('en-GB', { month: 'short' }) }; };   // today is Tue 24 Dec
function DxPartSheet({ part, rx, set, offer, onClose }) {
  const [text, setText] = useState(part === 'advice' ? rx.advice : ''), [title, label] = DX_PART[part], list = Array.isArray(rx[part]);
  const flip = (v) => set({ [part]: rx[part].includes(v) ? rx[part].filter(x => x !== v) : [...rx[part], v] });
  const done = () => { const t = text.trim(); if (part === 'advice') set({ advice: t }); else if (list && t && !rx[part].includes(t)) set({ [part]: [...rx[part], t] }); onClose(); };
  return (
    <BottomSheet title={title} onClose={onClose} foot={<MButton block onClick={done}>Done</MButton>}>
      <div className="stack">
        {list && [...new Set([...offer, ...rx[part]])].map(v => <MRow key={v} pic={part === 'dx' ? 'stethoscope' : 'lab'} square picked={rx[part].includes(v)} title={v} onClick={() => flip(v)} />)}
        {part !== 'back' && <MField label={label} value={text} multiline={!list} onChange={e => setText(e.target.value)} />}
        {part === 'back' && <>
          <MSeg label="Next visit" options={[{ value: 0, label: 'None' }, { value: 7, label: '7 days' }, { value: 14, label: '14 days' }, { value: 30, label: '30 days' }]} value={rx.back} onChange={(back) => set({ back })} />
          {rx.back > 0 && <MRow lead={<Leaf {...dxDay(rx.back)} />} title="Remind the patient" end={<MSwitch label="Remind the patient" on={rx.nudge} onChange={(nudge) => set({ nudge })} />} />}
        </>}
      </div>
    </BottomSheet>
  );
}

const dxNew = (m) => m.typed || m.isNew;   // not on the last prescription
function ScreenDxRx({ nav, params }) {
  const [p] = useState(() => dxFind(params)), f = p.file || {}, who = dxFirst(p), given = params || {};
  const [rx, setRx] = useState(() => dxDraft(p));
  const [sheet, setSheet] = useState(null), [signed, setSigned] = useState(!!p.signed), sent = useRef(!!p.signed);
  const set = (patch) => { p.rx = { ...p.rx, ...patch }; setRx(p.rx); }, close = () => setSheet(null);
  const allergy = p.allergy || f.allergy, clash = rx.meds.find(m => dxHits(allergy, m.name)), due = rx.meds.filter(m => m.change && !m.ok), check = due[0] || clash, empty = !rx.meds.length && !rx.tests.length && !rx.advice;
  const save = (m) => { set({ meds: m.id ? rx.meds.map(x => (x.id === m.id ? m : x)) : [...rx.meds, { ...m, id: Date.now(), typed: true }] }); close(); };
  const remove = (m) => { set({ meds: rx.meds.filter(x => x !== m) }); close(); nav.toast(`${m.name} removed`); };
  const sign = () => {   // once only, and never while offline
    if (check || empty || sent.current || dxOffline(nav, 'Nothing was signed or sent')) return;
    sent.current = p.signed = true;
    if (DX.queue.includes(p)) { DX.queue = DX.queue.filter(x => x !== p); DX.past.push(p); DX.seen += 1; }
    setSheet(null); setSigned(true);
  };
  // Her sample page is only true while the signed prescription is the sample one
  const same = ({ meds, dx, tests, advice, back }) => JSON.stringify([meds.map(m => [m.name, m.when, m.days]), dx, tests, advice, back]);
  if (signed) {
    return (
      <>
        <div className="scroll"><Moment obj="report" title="Signed and sent"><p>{who} can open the prescription now.{(given.heard ?? f.agreed) && ' The recording is deleted.'}</p></Moment></div>
        <Foot>
          <MButton block onClick={() => nav.tab('today')}>{DX.queue.length ? 'Next patient' : 'Back to today'}</MButton>
          {p.file && same(rx) === same(f) && <MButton variant="quiet" block onClick={() => nav.push('pxVisit')}>See it as {who}</MButton>}
        </Foot>
      </>
    );
  }
  const many = (n, w) => `${n} ${w}${n === 1 ? '' : 's'}`;
  const part = (key, pic, sub, title, none) => <MRow pic={pic} title={title || none} sub={title ? sub : undefined} onClick={() => setSheet(key)} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Prescription" />
      <div className="scroll">
        <MRow lead={<DxFace name={p.name} />} title={p.name} sub={dxAllergy(allergy)} tone={!allergy ? 'warn' : allergy === 'none' ? '' : 'bad'} />
        <div className="gap-s" />
        <h2 className="say center">{due.length ? `${many(due.length, 'dose')} changed` : clash ? 'One medicine cannot stay' : empty ? 'Nothing is written yet' : !allergy && rx.meds.length ? 'One question first' : 'Ready for you to sign'}</h2>
        <p className="muted center">{f.meds ? 'AI draft. Check each line.' : 'Add what you prescribe. AI adds nothing.'}</p>
        <SectionLabel action="Add" onAction={() => setSheet('add')}>Medicines</SectionLabel>
        {rx.meds.length > 0 && <Slab>
          {rx.meds.map(m => <MRow key={m.id} pic={dxPic(m)} title={m.name} sub={<>{dxTimes(m.when) ? <><span className="pair"><DxAt at={dxTimes(m.when)} />{dayWords(dxTimes(m.when)).replace(' and ', ', ')}</span>{[dxRest(m.when), m.days.replace(' ', '\u00a0')].filter(Boolean).join(', ')}</> : `${m.when}, ${m.days}`}{dxNew(m) && <span className="s warn">New</span>}{m.change && !m.ok && <span className="s warn">{m.change}</span>}</>} onClick={() => setSheet(m)} />)}
        </Slab>}
        <div className="gap-l" />
        {clash ? <MBanner tone="error" title={`${clash.name} is a ${allergy}`}>{who} is allergic to it. Change or remove it.</MBanner>
          : allergy && allergy !== 'none' ? <Signs items={[{ icon: 'search', t: `Name search: no ${allergy}` }, { icon: 'exclamation-triangle', t: 'Brands, clashes not checked', tone: 'warn' }]} />
          : <MBanner tone="warn">Clashes between medicines are not checked.</MBanner>}
        <div className="gap-l" /><div className="gap" />
        <Slab label="Also on it">
          {part('dx', 'stethoscope', 'Diagnosis', rx.dx.join(', '), 'Add a diagnosis')}
          {part('tests', 'lab', p.file ? 'Tests, in 3 months' : 'Tests', rx.tests.join(', '), 'Add a test')}
          {part('advice', 'chat', 'Advice', rx.advice, 'Add advice')}
          {part('back', 'calendar', rx.nudge ? 'Reminder on' : 'Reminder off', rx.back && `Next visit, ${rx.back} days`, 'Add the next visit')}
        </Slab>
      </div>
      <Foot>
        {check ? <MButton block onClick={() => setSheet(check)}>Check {check.name.split(' ')[0]}</MButton> : !allergy && rx.meds.length > 0 ? <MButton block onClick={() => setSheet('allergy')}>Ask about allergies</MButton> : <MButton block disabled={empty} onClick={() => setSheet('sign')}>Sign</MButton>}
      </Foot>
      {sheet === 'sign' && (
        <BottomSheet title={`Sign for ${p.name}?`} onClose={close}
          foot={<div className="stack s"><MButton block onClick={sign}>Sign and send to {who === 'The patient' ? 'the patient' : who}</MButton><MButton variant="quiet" block onClick={close}>Not yet</MButton></div>}>
          {rx.meds.map(m => <MRow key={m.id} pic={dxPic(m)} title={m.name} sub={<>{`${m.when}, ${m.days.replace(' ', '\u00a0')}`}{dxNew(m) && <span className="s warn">New</span>}</>} />)}
          <KV rows={[rx.dx.length > 0 && ['Diagnosis', rx.dx.join(', ')], rx.tests.length > 0 && ['Tests', rx.tests.join(', ')], rx.advice && ['Advice', rx.advice], ['Next visit', rx.back ? `In ${rx.back} days` : 'None']]} />
          <p className="small muted gap-t">Dr. Meera Nair, MMC-2011/XXXX (sample)</p>
        </BottomSheet>
      )}
      {sheet === 'allergy' && <DxAllergySheet who={who} onSave={(a) => { p.allergy = a; close(); }} onClose={close} />}
      {sheet && (sheet === 'add' || sheet.id) && <DxMedSheet med={sheet.id ? sheet : null} allergy={allergy} who={who} onSave={save} onRemove={() => remove(sheet)} onClose={close} />}
      {DX_PART[sheet] && <DxPartSheet part={sheet} rx={rx} set={set} offer={sheet === 'tests' ? DX_TESTS : (sheet === 'dx' && f.maybe) || []} onClose={close} />}
    </>
  );
}

// ── Follow-ups: which reply needs the doctor first? ───────────────────
// A reply stays in the list until the doctor marks it done. Offering a visit or calling is not the end of it
function DxReply({ r, nav, act, sheet }) {
  const who = r.name.split(' ')[0], chat = () => nav.push('pxChat', { id: r.id });
  const call = () => { dxCall(nav, r.name); act(r, { did: 'You called just now', called: true }); }, done = () => { if (Date.now() - r.last > 900) act(r, { done: true }); };   // a double tap on the button before must not close it
  const offer = () => { if (dxOffline(nav, 'Nothing was sent')) return; act(r, { did: 'Visit offered for today, no answer yet', offered: true }); nav.toast('Visit offered for today, 12:30 PM', 'calendar4'); };
  const answered = r.called || (r.wrote && !r.red);   // the filled button is the next step: a red flag needs a call before it can be done
  const [age, day, ago] = r.who.split(', ');
  return (
    <div className="stack">
      {!sheet && <MRow lead={<DxFace name={r.name} />} title={`${r.name}, ${age}`} sub={`${r.red ? 'Possible red flag' : 'Please review'}, ${day}`} tone={r.red ? 'bad' : 'warn'} />}
      <div className="moment">
        <Dial size={178} parts={[r.red ? 'late' : 'watch']} label={r.en}>
          <Obj name={r.obj} size={r.n ? 34 : 64} />{r.n && <span className="n">{r.n}</span>}<span className={r.n ? 's' : 't'}>{r.u || r.word}</span>
        </Dial>
        <b>{r.also}</b>
      </div>
      <div className="btns">
        {answered ? <MButton onClick={done}>Mark as done</MButton> : <MButton icon="telephone" onClick={call}>Call {who}</MButton>}
        <MIconBtn icon="chat-text" ariaLabel={`Write to ${who}`} onClick={chat} />
        {r.red && !r.offered ? <MIconBtn icon="calendar-plus" ariaLabel="Offer a visit today" onClick={offer} /> : answered && <MIconBtn icon="telephone" ariaLabel={`Call ${who}${r.called ? ' again' : ''}`} onClick={call} />}
      </div>
      {r.did && <p className="center strong">{r.did}</p>}
      <div className="talk"><div className="bubble">{r.said}<small>{ago}</small></div></div>
      <p className="small muted">{r.why}</p>
    </div>
  );
}

function ScreenDxInbox({ nav }) {
  const [view, setView] = useState('needs'), [sheet, setSheet] = useState(null), [, redraw] = useState(0), [pick, setPick] = useState([]);
  const open = DX.replies.filter(r => !r.done), [top, ...rest] = open, R = DX.routine, close = () => setSheet(null);
  const finish = (title, sub, r) => { DX.finished.unshift({ title, sub, r }); close(); }, count = () => { CLINIC_TABS.find(t => t.key === 'inbox').badge = DX.replies.filter(x => !x.done).length; };
  const reopen = (d) => { d.r.done = false; DX.finished = DX.finished.filter(x => x !== d); count(); setView('needs'); nav.toast(`${d.title} needs you again`); };
  const act = (r, patch) => {
    Object.assign(r, patch, { last: Date.now() }); redraw(n => n + 1);
    if (!r.done) return;
    count(); finish(r.name, r.did, r); nav.toast(`${r.name} is done`);
  };
  const read = () => { finish(`${R.onTrack} patients on track`, 'Marked as read'); nav.toast(`${R.onTrack} marked as read`); R.onTrack = 0; };
  const approve = () => {
    if (dxOffline(nav, 'Nothing was approved')) return;
    R.refills = R.refills.filter(m => !pick.includes(m)); pick.forEach(m => finish(m.name, `${m.med}, refill approved`)); nav.toast(pick.length > 1 ? `${pick.length} refills approved` : 'Refill approved');
  };
  const rows = R.onTrack + R.refills.length;
  return (
    <>
      <MLargeHead title="Follow-ups" />
      <div className="scroll">
        <MSeg label="Show" value={view} onChange={setView} options={[{ value: 'needs', label: `Needs you ${open.length || ''}` }, { value: 'routine', label: `Routine ${rows || ''}` }, { value: 'done', label: 'Done' }]} />
        <div className="gap" />
        {view === 'needs' && (top ? <>
          <DxReply r={top} nav={nav} act={act} />
          {rest.length > 0 && <><SectionLabel>Then</SectionLabel><Slab>{rest.map(r => <MRow key={r.id} lead={<DxFace name={r.name} />} title={r.name} sub={`${r.word || 'Fever'}, ${r.also.toLowerCase()}`} tone="warn" onClick={() => setSheet(r)} />)}</Slab></>}
          <p className="small muted gap-t">AI only sorts and translates. It never sends advice by itself.</p>
        </> : <StateEmpty obj="chat" title="No reply needs you" actionLabel="See routine replies" onAction={() => setView('routine')}>AI sorts these and can miss one.</StateEmpty>)}
        {view === 'routine' && (rows ? <Slab>
          {R.onTrack > 0 && <MRow pic="smile" title="On track" value={R.onTrack} sub="Took medicines as planned" onClick={() => setSheet('track')} />}
          {R.refills.length > 0 && <MRow pic="pillbottle" title="Refill requests" value={R.refills.length} sub={R.refills.map(m => m.med.split(' ')[0]).join(', ')} onClick={() => { setPick([]); setSheet('refills'); }} />}
        </Slab> : <StateEmpty obj="chat" title="No routine replies" />)}
        {view === 'done' && (DX.finished.length ? <Slab>{DX.finished.map((d, i) => <MRow key={i} lead={<Avatar name={d.title}><I name="check2-all" /></Avatar>} title={d.title} sub={d.sub} end={d.r && <MIconBtn variant="flat" icon="arrow-counterclockwise" ariaLabel={`Put ${d.title} back`} onClick={() => reopen(d)} />} />)}</Slab> : <StateEmpty obj="tick" title="Nothing is done yet" />)}
      </div>
      {sheet && sheet.id && <BottomSheet title={sheet.name} sub={sheet.who.split(', ').slice(0, 2).join(', ')} onClose={close}><DxReply sheet r={sheet} nav={nav} act={act} /></BottomSheet>}
      {sheet === 'track' && <BottomSheet title={`${R.onTrack} patients on track`} sub="Took medicines as planned. AI sorted these and can be wrong." onClose={close} foot={<div className="stack s"><MButton block onClick={read}>Mark all as read</MButton><MButton variant="quiet" block onClick={close}>Not yet</MButton></div>} />}
      {sheet === 'refills' && (
        <BottomSheet title="Refill requests" sub="Check the dose and the last visit first." onClose={close} foot={<MButton block disabled={!pick.length} onClick={approve}>{pick.length > 1 ? `Approve ${pick.length} refills` : 'Approve refill'}</MButton>}>
          {R.refills.map(m => <MRow key={m.id} lead={<DxFace name={m.name} />} square picked={pick.includes(m)} title={m.med} sub={`${m.name}, seen ${m.last}`} onClick={() => setPick(pick.includes(m) ? pick.filter(x => x !== m) : [...pick, m])} />)}
        </BottomSheet>
      )}
    </>
  );
}

// ── The chat between the clinic and a patient, in our app ─────────────
// log: { from: patient | clinic | doctor, t, at, ask: [button …] }. `mine` says whose phone this is
function PxTalk({ title, sub, day, log, mine, onAnswer, onSend, onCall, nav }) {
  const [draft, setDraft] = useState(''), page = useRef(null), box = useRef(null);
  useEffect(() => { if (page.current) page.current.scrollTop = page.current.scrollHeight; }, [log.length]);
  const send = () => { const t = draft.trim(); if (!t || dxOffline(nav, 'Nothing was sent')) return; setDraft(''); onSend(t); box.current.focus(); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={title} sub={sub} trailing={<MIconBtn icon="telephone" ariaLabel={`Call ${title}`} onClick={onCall} />} />
      <div className="scroll" ref={page}>
        <div className="talk" role="log" aria-label={`Chat with ${title}`}>
          <p className="when">{day}</p>
          {log.map((m, i) => (
            <React.Fragment key={i}>
              <div className={`bubble ${mine.includes(m.from) ? 'me' : ''}`}>{m.from === 'doctor' && <b>Dr. Nair: </b>}{m.t}<small>{m.at}</small></div>
              {m.ask && <Slab label="Answers">{m.ask.map(a => <MRow key={a} title={<span className="act-text">{a}</span>} chev={false} onClick={() => onAnswer(a, i)} />)}</Slab>}
            </React.Fragment>
          ))}
        </div>
      </div>
      <div className="talk-bar">
        <MField ariaLabel="Message" placeholder="Message" innerRef={box} value={draft} onChange={e => setDraft(e.target.value)} onKeyDown={e => e.key === 'Enter' && send()} />
        <MIconBtn icon="send" variant="solid" ariaLabel="Send" disabled={!draft.trim()} onClick={send} />
      </div>
    </>
  );
}
// The chat so far. `say` adds lines now, `later` adds them after a moment and forgets them if the page closes
function useTalkLog(start) {
  const [log, setLog] = useState(start), timers = useRef([]);
  useEffect(() => () => timers.current.forEach(clearTimeout), []);
  const say = (...lines) => setLog(l => [...l, ...lines]);
  const later = (ms, ...lines) => timers.current.push(setTimeout(() => say(...lines), ms));
  const used = (i) => setLog(l => l.map((m, j) => (j === i ? { ...m, ask: undefined } : m)));   // a button works once
  return { log, say, later, used };
}

const PX_SENT = <>Aapka jawab Dr. Nair ko bhej diya hai.<br /><br /><I name="exclamation-triangle" /> Agar saans lene mein takleef, behoshi ya bahut kamzori ho to <b>112</b> par call karein.</>;
const PX_OFFER = 'Arjun, kya aap aaj 12:30 par aa sakte hain?';

// The clinic's own booking page. Its link or the code at the desk opens it in the browser: a name and a phone number, no
// account, nothing to install. Records are asked about only after the visit is booked
const PX_SLOTS = [['24', 'Dec', 'Tuesday, 10:30 AM'], ['24', 'Dec', 'Tuesday, 5:30 PM'], ['26', 'Dec', 'Thursday, 11:00 AM']];
function ScreenPxBook({ nav }) {
  const { tr, toggle } = usePxWords(), [pick, setPick] = useState(null), [share, setShare] = useState(false), [step, setStep] = useState('times');   // times | who | booked
  const [name, setName] = useState(''), [phone, setPhone] = useState(''), [tried, setTried] = useState(false), digits = phone.replace(/\D/g, '').replace(/^91(?=\d{10}$)/, '');
  const day = (s) => tr(s, s.replace('Tuesday', 'मंगलवार').replace('Thursday', 'गुरुवार').replace(/(\d+:\d+) AM/, 'सुबह $1').replace(/(\d+:\d+) PM/, 'शाम $1')), month = tr('Dec', 'दिस.');
  const book = () => { if (dxOffline(nav, tr('Nothing was booked', 'आप ऑफ़लाइन हैं। कुछ बुक नहीं हुआ'))) return; setStep('booked'); };
  const badName = !name.trim() && tr('Write your name', 'अपना नाम लिखें'), badPhone = !/^[6-9]\d{9}$/.test(digits) && tr('Write 10 digits', '10 अंक लिखें');
  if (step === 'booked') {
    const [d, , at] = PX_SLOTS[pick];
    return (
      <>
        <div className="scroll">
          <Moment obj="tick" title={tr('Booked', 'बुक हो गया')}><p>{tr(`${at.split(',')[0]} ${d} December,${at.split(',')[1]}`, `${day(at)}, ${d} दिसंबर`)}</p></Moment>
          <div className="gap" />
          <Signs items={[{ obj: 'cash', t: tr('₹400, pay at the clinic', '₹400, क्लिनिक में दें') }, { obj: 'phone', t: tr(`Confirmation to +91 ${digits}`, `पुष्टि +91 ${digits} पर`) }]} />
          <div className="gap-l" />
        <Slab><MRow pic="key" title={tr('Share my records', 'मेरे रिकॉर्ड साझा करें')} sub={tr('With this clinic, for this visit. Withdraw any time.', 'इस क्लिनिक से, इस विज़िट के लिए। कभी भी वापस लें।')} end={<MSwitch label={tr('Share my records with this clinic, for this visit', 'इस विज़िट के लिए इस क्लिनिक से मेरे रिकॉर्ड साझा करें')} on={share} onChange={(v) => { setShare(v); if (v) nav.toast(tr('Demo only. You would sign in first', 'सिर्फ़ डेमो। पहले साइन इन करना होगा'), 'person'); }} />} /></Slab>
        </div>
        <Foot><div className="stack s"><MButton block onClick={() => nav.toast('Demo only. This would open your UPI app', 'upi')}>{tr('Pay ₹400 now', 'अभी ₹400 दें')}</MButton><MButton variant="quiet" block onClick={() => { setStep('times'); setPick(null); setShare(false); nav.toast(tr('Cancelled. Nothing is booked', 'रद्द हुआ। कुछ बुक नहीं है'), 'x-circle'); }}>{tr('Cancel the visit', 'विज़िट रद्द करें')}</MButton></div></Foot>
      </>
    );
  }
  return (
    <>
      <MHeader leading={nav.stackKeys().length > 1 && <MBack onClick={() => nav.pop()} />} title={tr('Book a visit', 'विज़िट बुक करें')} trailing={toggle} />
      <div className="scroll">
        <div className="who"><Avatar large name="Dr. Meera Nair">MN</Avatar><h2>{tr('Dr. Meera Nair', 'डॉ. मीरा नायर')}</h2><p>{tr('Nair Family Clinic', 'नायर फ़ैमिली क्लिनिक')}</p></div>
        <SectionLabel>{tr('Free times', 'खाली समय')}</SectionLabel>
        <Slab choice={tr('Free times', 'खाली समय')}>{PX_SLOTS.map(([d, , at], i) => <MRow key={at} lead={<Leaf d={d} m={month} />} title={day(at)} picked={pick === i} onClick={() => setPick(i)} />)}</Slab>
      </div>
      <Foot note={tr('Emergency? Call 112.', 'आपातकाल? 112 पर कॉल करें।')}><MButton block disabled={pick == null} onClick={() => setStep('who')}>{pick == null ? tr('Pick a time', 'समय चुनें') : tr('Next', 'आगे')}</MButton></Foot>
      {step === 'who' && (
        <BottomSheet title={tr('Who is it for?', 'विज़िट किसके लिए है?')} sub={day(PX_SLOTS[pick][2])} onClose={() => setStep('times')}
          foot={<MButton block onClick={() => (badName || badPhone ? setTried(true) : book())}>{tr('Book, ₹400', 'बुक करें, ₹400')}</MButton>}>
          <div className="fields">
            <MField label={tr('Name', 'नाम')} autoComplete="name" value={name} onChange={e => setName(e.target.value)} error={tried && badName} />
            <MField label={tr('Phone', 'फ़ोन')} type="tel" inputMode="tel" autoComplete="tel" value={phone} onChange={e => setPhone(e.target.value)} help={tr('Only for this visit', 'सिर्फ़ इस विज़िट के लिए')} error={tried && badPhone} />
          </div>
        </BottomSheet>
      )}
    </>
  );
}

// From the inbox (params.id) the doctor reads the same chat from the other side and can write back
function ScreenPxChat({ nav, params }) {
  const [r] = useState(() => DX.replies.find(x => x.id === (params && params.id)));
  const ask = { from: 'clinic', t: 'Namaste Arjun, Dr. Nair ne poocha hai: bukhar ab kaisa hai?', at: '9:00 AM' }, worse = ['Zyada hai', 'Bukhar abhi bhi 102 hai, do baar ulti hui.'].map(t => ({ from: 'patient', t, at: '9:12 AM' }));
  const sent = { from: 'clinic', t: PX_SENT, at: '9:12 AM' }, offer = { from: 'doctor', t: PX_OFFER, at: '9:20 AM' };
  const { log, say, later, used } = useTalkLog(() => (!r ? [{ ...ask, ask: ['Behtar hai', 'Waisa hi hai', 'Zyada hai / aur takleef'] }]
    : r.red ? [ask, ...worse, sent, ...(r.offered ? [offer] : []), ...(r.wrote || [])] : [{ from: 'patient', t: r.said, at: r.who.split(', ')[2] }, ...(r.wrote || [])]));
  const answer = (a, i) => {
    if (dxOffline(nav, 'Nothing was sent')) return;
    used(i);
    if (/^Zyada/.test(a)) { say(...worse); later(700, sent); later(2200, { ...offer, ask: ['Haan, 12:30 theek hai', 'Doosra time'] }); return; }
    say({ from: 'patient', t: a, at: i ? '9:21 AM' : '9:12 AM' });
    later(700, !i ? sent : { from: 'clinic', t: /^Haan/.test(a) ? <><b>Booked</b><br />Dr. Meera Nair, aaj 12:30 PM</> : 'Kaunsa time theek rahega? Yahan likhein.', at: '9:21 AM' });
  };
  const write = (t) => {
    if (!r) { say({ from: 'patient', t, at: '9:21 AM' }); later(700, { ...sent, at: '9:21 AM' }); return; }
    const line = { from: 'doctor', t, at: '1:05 PM' }; r.wrote = [...(r.wrote || []), line]; Object.assign(r, { did: 'You wrote just now', last: Date.now() }); say(line);
  };
  return <PxTalk nav={nav} title={r ? r.name : 'Nair Family Clinic'} sub={r ? 'In the app' : 'Dr. Meera Nair'} day="Day 3 after visit" log={log} mine={r ? ['clinic', 'doctor'] : ['patient']} onAnswer={answer} onSend={write} onCall={() => dxCall(nav, r ? r.name : 'the clinic')} />;
}

// ── After the visit: what do I take, and when do I go back? ───────────
// [name, amount in the morning, midday, evening, night, how, how in Hindi, for how long]
const PX_MEDS = [
  ['Glimepiride 1 mg', [1, 0, 0, 0], 'Before breakfast', 'नाश्ते से पहले', 'For 30 days', '30 दिन तक'],
  ['Metformin 500 mg', [1, 0, 0, 1], 'After food', 'खाने के बाद', 'For 30 days', '30 दिन तक'],
  ['Telmisartan 40 mg', [1, 0, 0, 0], 'As before', 'पहले की तरह', 'Continue', 'जारी रखें'],
];
const PX_DAY = [0, 1, 2, 3].map(i => PX_MEDS.reduce((n, m) => n + m[1][i], 0));   // tablets at each time of the day
const PX_TIMES = [['sunrise', 'Morning', 'सुबह'], ['moon', 'Night', 'रात']];
const PX_DOSES = [[0, 0], [1, 0], [2, 0], [1, 1]];   // each dose of the day: which medicine, morning or night

const PX_PARTS = (tr) => tr(undefined, ['सुबह', 'दोपहर', 'शाम', 'रात']);   // in English the picture brings its own words
function ScreenPxVisit({ nav }) {
  const { lang, setTweak, tr } = useAbha(), [sheet, setSheet] = useState(null), [remind, setRemind] = useState(() => PX_DOSES.map(() => true));   // sheet: remind | visit | tests | a medicine
  const on = remind.filter(Boolean).length, close = () => setSheet(null);
  const when = (at) => [at[0] && tr('Morning', 'सुबह'), at[3] && (at[0] ? tr('night', 'रात') : tr('Night', 'रात'))].filter(Boolean).join(tr(' and ', ' और '));
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Your visit', 'आपकी विज़िट')} sub={tr('Dr. Meera Nair, 24 Dec', 'डॉ. मीरा नायर, 24 दिसंबर')} trailing={<LangToggle lang={lang} onChange={v => setTweak('lang', v)} />} />
      <div className="scroll">
        <SectionLabel>{tr('Daily tablets', 'रोज़ की गोलियाँ')}</SectionLabel>
        <DoseDay at={PX_DAY} names={PX_PARTS(tr)} label={tr(`Tablets a day: ${PX_DAY[0]} in the morning, ${PX_DAY[3]} at night`, `रोज़ की गोलियाँ: सुबह ${PX_DAY[0]}, रात ${PX_DAY[3]}`)} />
        <div className="gap" />
        <Slab>
          {PX_MEDS.map(m => <MRow key={m[0]} pic="tablet" title={m[0]} sub={<><span className="pair"><DxAt at={m[1]} />{when(m[1])}</span>{tr(m[2], m[3])}</>} onClick={() => setSheet(m)} />)}
          <MRow pic="bell" title={tr('Reminders', 'याद दिलाना')} value={on === 4 ? tr('On', 'चालू') : on ? tr(`${on} of 4`, `4 में से ${on}`) : tr('Off', 'बंद')} onClick={() => setSheet('remind')} />
        </Slab>
        <SectionLabel>{tr('Next', 'आगे')}</SectionLabel>
        <Slab><MRow lead={<Leaf d="7" m={tr('Jan', 'जन.')} />} title={tr('Tuesday, 10:30 AM', 'मंगलवार, सुबह 10:30')} sub={<><span className="sr">{tr('7 January, ', '7 जनवरी, ')}</span>{tr('Booked', 'बुक है')}</>} onClick={() => setSheet('visit')} /></Slab>
        <div className="gap" />
        <Keys items={[
          { obj: 'smile', label: tr('Check-in', 'हाल-चाल'), s: tr('Day 3', 'दिन 3'), onClick: () => nav.push('pxCheckin') },
          { obj: 'glucose', label: tr('Log sugar', 'शुगर लिखें'), s: tr('Fasting, daily', 'रोज़, खाली पेट'), onClick: () => nav.push('vitalDetail', { metric: 'glucose' }) },
          { obj: 'lab', label: tr('Tests', 'जाँच'), s: tr('In 3 months', '3 महीने में'), onClick: () => setSheet('tests') },
          { obj: 'key', label: tr('Your record', 'आपका रिकॉर्ड'), s: tr('Who sees it', 'कौन देखता है'), onClick: () => nav.push('pxConsent') },
        ]} />
        <p className="small muted center gap-t">{tr('Dr. Nair sees your check-in and sugar log.', 'हाल-चाल और शुगर डॉ. नायर देखते हैं।')}</p>
        <div className="gap" />
        <MRow lead={<Avatar name="Dr. Meera Nair">MN</Avatar>} title={tr('Signed by Dr. Meera Nair', 'डॉ. मीरा नायर के हस्ताक्षर')} sub={tr('24 Dec', '24 दिसंबर')} />
      </div>
      <Foot><MButton variant="secondary" block icon="download" onClick={() => nav.toast(tr('Prescription saved as a PDF', 'पर्ची PDF में सहेजी गई'), 'download')}>{tr('Download prescription', 'पर्ची डाउनलोड करें')}</MButton></Foot>
      {Array.isArray(sheet) && (
        <BottomSheet title={sheet[0]} sub={`${tr(sheet[2], sheet[3])}, ${tr(sheet[4], sheet[5]).toLowerCase()}`} onClose={close} foot={<MButton variant="quiet" block onClick={close}>{tr('Close', 'बंद करें')}</MButton>}>
          <DoseDay at={sheet[1]} names={PX_PARTS(tr)} label={`${when(sheet[1])}, ${tr('1 tablet', '1 गोली')}`} />
          <p className="center small muted gap-t">{tr('Number of tablets', 'गोलियों की संख्या')}</p>
        </BottomSheet>
      )}
      {sheet === 'remind' && (
        <BottomSheet title={tr('Remind me', 'मुझे याद दिलाएँ')} onClose={close} foot={<MButton block onClick={close}>{tr('Done', 'हो गया')}</MButton>}>
          {PX_DOSES.map(([m, t], i) => { const [name, , how, howHi] = PX_MEDS[m], [pic, en, hi] = PX_TIMES[t], sub = `${tr(en, hi)}, ${tr(how, howHi).toLowerCase()}`; return <MRow key={i} pic={pic} title={name} sub={sub} end={<MSwitch label={`${name}, ${sub}`} on={remind[i]} onChange={v => setRemind(x => x.map((y, j) => (j === i ? v : y)))} />} />; })}
        </BottomSheet>
      )}
      {sheet === 'tests' && <BottomSheet title={tr('Tests in 3 months', '3 महीने में जाँच')} sub={tr('At a lab you choose', 'आपकी पसंद की लैब में')} onClose={close} foot={<MButton variant="quiet" block onClick={close}>{tr('Close', 'बंद करें')}</MButton>}>
        <MRow pic="lab" title="HbA1c" /><MRow pic="lab" title={tr('Lipid test', 'लिपिड जाँच')} />
      </BottomSheet>}
      {sheet === 'visit' && (
        <BottomSheet title={tr('Tue 7 January, 10:30 AM', 'मंगल 7 जनवरी, सुबह 10:30')} onClose={close}
          foot={<div className="stack s"><MButton block onClick={() => { close(); nav.toast(tr('Added to your calendar', 'आपके कैलेंडर में जोड़ा गया'), 'calendar4'); }}>{tr('Add to my calendar', 'मेरे कैलेंडर में जोड़ें')}</MButton><MButton variant="quiet" block onClick={() => { close(); dxCall(nav, 'the clinic'); }}>{tr('Call to change it', 'बदलने के लिए कॉल करें')}</MButton></div>}>
          <MRow lead={<Avatar name="Dr. Meera Nair">MN</Avatar>} title={tr('Dr. Meera Nair', 'डॉ. मीरा नायर')} sub={tr('Nair Family Clinic', 'नायर फ़ैमिली क्लिनिक')} />
        </BottomSheet>
      )}
    </>
  );
}

// ── Day 3 check-in: one question at a time ────────────────────────────
// Nothing is chosen beforehand, and the way to real help is on every step. For a Hindi reader to check, the 112 line first
const PX_HI = {
  Better: 'बेहतर', Same: 'वैसा ही', Worse: 'ज़्यादा ख़राब', Dizzy: 'चक्कर', 'Shaky or sweaty': 'कँपकँपी या पसीना', Nausea: 'जी मिचलाना', 'Skipped a dose': 'दवा छूट गई', Fever: 'बुखार', 'None of these': 'इनमें से कोई नहीं',
  'Nair Family Clinic': 'नायर फ़ैमिली क्लिनिक', 'Dr. Meera Nair': 'डॉ. मीरा नायर', 'City Diagnostics Lab': 'सिटी डायग्नोस्टिक्स लैब', 'Sample partner lab': 'पार्टनर लैब (नमूना)',
  'Until you withdraw': 'जब तक आप वापस न लें', 'When you withdraw': 'जब आप वापस लें', '6 days left': '6 दिन बाकी', 'In 6 days': '6 दिन में', 'Today, 10:41 AM': 'आज, सुबह 10:41',
  'Your treatment at this clinic': 'इस क्लिनिक में आपका इलाज', 'To run the HbA1c test your doctor ordered': 'डॉक्टर की लिखी HbA1c जाँच के लिए',
  Visits: 'विज़िट', Prescriptions: 'पर्चियाँ', 'Lab reports': 'लैब रिपोर्ट', 'Sugar log': 'शुगर रिकॉर्ड', 'Test orders only': 'सिर्फ़ लिखी गई जाँच',
};
const PX_NONE = 'None of these', PX_FEEL = ['Better', 'Same', 'Worse'], PX_SIGNS = ['Dizzy', 'Shaky or sweaty', 'Nausea', 'Skipped a dose', 'Fever', PX_NONE];
const PX_PIC = { Better: 'smile', Same: 'neutral', Worse: 'sad', Dizzy: 'dizzy', 'Shaky or sweaty': 'sweat', Nausea: 'queasy', 'Skipped a dose': 'pillbottle', Fever: 'thermometer', [PX_NONE]: 'tick' };
function usePxWords() { const { lang, setTweak, tr } = useAbha(); return { tr, t: (en) => tr(en, PX_HI[en]), toggle: <LangToggle lang={lang} onChange={v => setTweak('lang', v)} /> }; }

function ScreenPxCheckin({ nav }) {
  const { tr, t, toggle } = usePxWords();
  const [step, setStep] = useState(0), [feel, setFeel] = useState(null), [signs, setSigns] = useState([]), [more, setMore] = useState('');
  const flip = (s) => setSigns(x => (x.includes(s) ? x.filter(y => y !== s) : s === PX_NONE ? [s] : [...x.filter(y => y !== PX_NONE), s]));
  const leave = () => (nav.stackKeys().length > 1 ? nav.pop() : nav.reset('pxVisit'));
  const next = () => { if (step === 2 && dxOffline(nav, tr('Nothing was sent', 'आप ऑफ़लाइन हैं। कुछ नहीं भेजा गया'))) return; setStep(step + 1); };
  const pick = (list, on, press) => <Keys big items={list.map(l => ({ obj: PX_PIC[l], label: t(l), on: on(l), onClick: () => press(l) }))} />;
  const answers = <><div role="group" aria-label={tr('Your answers', 'आपके जवाब')}><Rings size={72} items={[feel, ...signs].filter(Boolean).map(l => ({ obj: PX_PIC[l], label: t(l) }))} /></div>{more.trim() && <><div className="gap" /><div className="talk"><div className="bubble me">{more.trim()}</div></div></>}</>;
  const urgent = <MRow icon="exclamation-octagon" danger title={tr('Faint or very unwell?', 'बेहोशी या बहुत ख़राब हाल?')} sub={step > 1 ? tr('Call 112 or go to the nearest hospital. Don’t wait for a reply.', '112 पर कॉल करें या पास के अस्पताल जाएँ। जवाब का इंतज़ार न करें।') : tr('Call 112 or go to the nearest hospital now.', 'अभी 112 पर कॉल करें या पास के अस्पताल जाएँ।')}
    end={<MIconBtn icon="telephone" ariaLabel={tr('Call 112', '112 पर कॉल करें')} onClick={() => dxCall(nav, '112')} />} />;
  if (step === 3) {
    return (
      <>
        <div className="scroll"><Moment small obj="chat" title={tr('Sent to Dr. Nair', 'डॉ. नायर को भेजा गया')} /><div className="gap-l" />{answers}</div>
        <Foot>{urgent}<MButton block onClick={leave}>{tr('Done', 'हो गया')}</MButton></Foot>
      </>
    );
  }
  return (
    <>
      <MHeader leading={<MBack onClick={() => (step ? setStep(step - 1) : nav.pop())} />} title={tr('Day 3 check-in', 'दिन 3 का हाल-चाल')} trailing={toggle} />
      <div className="scroll">
        <Steps n={3} at={step} />
        <h2 className="say center">{[tr('How are you feeling?', 'अब तबियत कैसी है?'), tr('Any of these?', 'इनमें से कुछ हुआ?'), tr('Anything else for Dr. Nair?', 'डॉ. नायर से और कुछ कहना है?')][step]}</h2>
        <p className="muted center">{[tr('3 days on glimepiride', 'ग्लिमेपिराइड का तीसरा दिन'), tr('Pick all that fit', 'जो भी हुआ हो, चुनें'), tr('You can leave it empty', 'खाली छोड़ सकते हैं')][step]}</p>
        <div className="gap" />
        {step === 0 && pick(PX_FEEL, l => feel === l, setFeel)}
        {step === 1 && pick(PX_SIGNS, l => signs.includes(l), flip)}
        {step === 2 && <><MField ariaLabel={tr('Anything else', 'और कुछ')} multiline value={more} placeholder={tr('Such as Chakkar aaya subah', 'जैसे, सुबह चक्कर आया')} onChange={e => setMore(e.target.value)} /><div className="gap-l" />{!more.trim() && answers}</>}
      </div>
      <Foot>{urgent}<MButton block disabled={step === 0 ? !feel : step === 1 && !signs.length} onClick={next}>{step < 2 ? tr('Next', 'आगे') : tr('Send to Dr. Nair', 'डॉ. नायर को भेजें')}</MButton></Foot>
    </>
  );
}

// ── Who can see your record? ──────────────────────────────────────────
const PX = {
  uses: { care: true, improve: false },
  grants: [
    { id: 'clinic', name: 'Nair Family Clinic', by: 'Dr. Meera Nair', line: 'Until you withdraw', until: 'When you withdraw', used: 'Today, 10:41 AM', why: 'Your treatment at this clinic', all: ['Visits', 'Prescriptions', 'Lab reports', 'Sugar log'], sees: ['Visits', 'Prescriptions', 'Lab reports', 'Sugar log'] },
    { id: 'lab', name: 'City Diagnostics Lab', days: 6, by: 'Sample partner lab', line: '6 days left', until: 'In 6 days', why: 'To run the HbA1c test your doctor ordered', sees: ['Test orders only'] },
  ],
};

const PX_KIND = { Visits: 'stethoscope', Prescriptions: 'pdf', 'Lab reports': 'lab', 'Sugar log': 'glucose', 'Test orders only': 'lab' };

// Each step is a sheet of its own (key), so Escape and focus follow the step
function PxGrantSheet({ g, nav, onClose }) {
  const { tr, t } = usePxWords(), name = t(g.name), off = () => dxOffline(nav, tr('Nothing was changed', 'आप ऑफ़लाइन हैं। कुछ नहीं बदला'));
  const [step, setStep] = useState('view'), [sees, setSees] = useState(g.sees), back = () => setStep('view');
  const save = () => { if (off()) return; g.sees = sees; onClose(); nav.toast(tr(`${name} can see ${sees.length} of ${g.all.length} kinds`, `${name} को अब ${g.all.length} में से ${sees.length} तरह के रिकॉर्ड दिखेंगे`)); };
  const stop = () => { if (off()) return; PX.grants = PX.grants.filter(x => x !== g); onClose(); nav.toast(tr(`${name} can no longer see your record`, `${name} को अब आपका रिकॉर्ड नहीं दिखेगा`), 'shield-check'); };
  if (step === 'change') {
    return (
      <BottomSheet key="change" title={tr('What can they see?', 'वे क्या देख सकते हैं?')} sub={name} onClose={back} foot={<MButton block disabled={!sees.length} onClick={save}>{tr('Save', 'सहेजें')}</MButton>}>
        {g.all.map(k => <MRow key={k} pic={PX_KIND[k]} square picked={sees.includes(k)} title={t(k)} onClick={() => setSees(g.all.filter(x => (x === k ? !sees.includes(k) : sees.includes(x))))} />)}
        {!sees.length && <MBanner tone="warn">{tr('To share nothing, go back and withdraw.', 'कुछ साझा न करना हो तो पीछे जाकर वापस लें।')}</MBanner>}
      </BottomSheet>
    );
  }
  if (step === 'stop') {
    return <BottomSheet key="stop" title={tr(`Stop ${name}?`, `${name} को रोकें?`)} sub={tr('This stops future access. It cannot recall what they already saw or saved.', 'आगे वे कुछ नहीं देख पाएँगे। जो देखा या सहेजा जा चुका है, वह वापस नहीं आता।')} onClose={back}
      foot={<div className="stack s"><MButton variant="danger" block onClick={stop}>{tr('Withdraw access', 'पहुँच वापस लें')}</MButton><MButton variant="quiet" block onClick={back}>{tr('Keep sharing', 'साझा रखें')}</MButton></div>} />;
  }
  return (
    <BottomSheet key="view" title={name} sub={t(g.by)} onClose={onClose} foot={<div className="btns">{g.all && <MButton variant="secondary" onClick={() => setStep('change')}>{tr('Change', 'बदलें')}</MButton>}<MButton variant="secondary" red onClick={() => setStep('stop')}>{tr('Withdraw', 'वापस लें')}</MButton></div>}>
      <div role="group" aria-label={tr('Can see', 'देख सकते हैं')}><Rings cols={2} size={72} items={g.sees.map(k => ({ obj: PX_KIND[k], label: t(k) }))} /></div>
      <div className="gap" />
      <KV rows={[[tr('Why', 'उद्देश्य'), t(g.why)], [tr('Ends', 'ख़त्म होगी'), t(g.until)], g.used && [tr('Last used', 'आख़िरी बार देखा'), t(g.used)]]} />
    </BottomSheet>
  );
}

function ScreenPxConsent({ nav }) {
  const { tr, t, toggle } = usePxWords(), [open, setOpen] = useState(null), [uses, setUses] = useState(PX.uses), n = PX.grants.length;
  const use = (key, pic, title, sub) => <MRow pic={pic} title={title} sub={sub} end={<MSwitch label={`${title}, ${sub}`} on={uses[key]} onChange={v => { PX.uses = { ...PX.uses, [key]: v }; setUses(PX.uses); }} />} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Who can see your record', 'आपका रिकॉर्ड कौन देख सकता है')} trailing={toggle} />
      <div className="scroll">
        {n ? <>
          <Rings cols={2} size={132} items={PX.grants.map(g => ({ obj: window.DB.faceOf(g.name), label: t(g.name), s: t(g.line), value: g.days || 30, max: 30, onClick: () => setOpen(g) }))} />
          <div className="gap" />
        </> : <StateEmpty obj="lock" title={tr('No one can see it now', 'अब कोई नहीं देख सकता')}>{tr('What was already seen or saved stays with them.', 'जो देखा या सहेजा जा चुका है, वह उनके पास रहेगा।')}</StateEmpty>}
        <div className="gap" />
        <Slab><MRow pic="seen" title={tr('Who saw your records', 'आपके रिकॉर्ड किसने देखे')} sub={tr('3 views this week', 'इस हफ़्ते 3 बार')} onClick={() => nav.push('accessLog')} /></Slab>
        <SectionLabel>{tr('Only if you agree', 'केवल आपकी सहमति से')}</SectionLabel>
        <Slab>
          {use('care', 'bell', tr('Reminders', 'याद दिलाना'), tr('Check-ins and follow-up', 'हाल-चाल और अगली विज़िट'))}
          {use('improve', 'report', tr('Improve EMD', 'EMD को बेहतर बनाना'), tr('With your anonymised data', 'ऐसे डेटा से, जिससे आपकी पहचान न हो'))}
        </Slab>
      </div>
      {open && <PxGrantSheet g={open} nav={nav} onClose={() => setOpen(null)} />}
    </>
  );
}

Object.assign(window, {
  CLINIC_TABS, TAB_ROOTS, ScreenDxToday, ScreenDxConsult, ScreenDxRx, ScreenDxInbox,
  ScreenPxBook, ScreenPxChat, ScreenPxVisit, ScreenPxCheckin, ScreenPxConsent,
});

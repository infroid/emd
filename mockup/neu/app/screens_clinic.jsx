// screens_clinic.jsx: the solo clinic. The doctor's app (dx*), WhatsApp chats (wa*) and the patient's side of a visit (px*).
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
  facts: [['Last visit', '12 Sep'], ['HbA1c', '7.4%'], ['Blood pressure', '138/86'], ['Has', 'Type 2 diabetes, hypertension'], ['Takes', 'Metformin 500 mg a day, telmisartan 40 mg a day']],
  talk: [
    ['Sunita', <>Sugar subah <b>fasting 148</b> aa raha hai, aur pairon mein <b>jhunjhuni</b> hoti hai.</>],
    ['You', <>HbA1c 7.4 hai, <b>sugar control mein nahi hai</b>. <b>Metformin 500 ko 1000{'\u00a0'}mg per day</b> karte hain, <b>glimepiride 1{'\u00a0'}mg subah</b> shuru karo. Sugar log karna, <b>2 hafte mein revisit</b>. <b>HbA1c aur lipid 3 mahine baad</b> repeat karenge.</>],
  ],
  meds: [
    { id: 1, name: 'Metformin 500 mg', when: 'Morning and night, after food', days: '30 days', said: 'Metformin 500 ko 1000 mg per day', change: 'Was 500 mg a day, now 1,000 mg' },
    { id: 2, name: 'Glimepiride 1 mg', when: '1 tablet, morning, before breakfast', days: '30 days', said: 'glimepiride 1 mg subah shuru karo', isNew: true },
    { id: 3, name: 'Telmisartan 40 mg', when: '1 tablet, morning', days: 'continue' },
  ],
  maybe: ['Type 2 diabetes, uncontrolled', 'Hypertension', 'Peripheral neuropathy, suspected'], dx: ['Type 2 diabetes, uncontrolled'], tests: DX_TESTS, advice: 'Log fasting sugar daily', back: 14,
};
const DX = {
  seen: 6, past: [], finished: [], routine: { onTrack: 9, refills: [{ id: 1, name: 'Rohit Joshi', med: 'Telmisartan 40 mg', last: '3 Oct' }, { id: 2, name: 'Sunita Deshmukh', med: 'Atorvastatin 10 mg', last: '12 Sep' }] },
  queue: [
    { id: 'sd', at: '10:30', name: 'Sunita Deshmukh', age: '52, female', why: 'Diabetes', from: 'WhatsApp', here: true, file: DX_FILE },
    { id: 'am', at: '10:45', name: 'Arjun Mehta', age: '34, male', why: 'Fever', from: 'WhatsApp', here: true },
    { id: 'kr', at: '11:00', name: 'Kavya Rao', age: '8, female', why: 'Cough', from: 'The app', fee: 'Paid ₹400', here: true },
    { id: 'w1', at: '11:15', name: 'Walk-in', why: 'New patient', fee: 'Due', here: true },
    { id: 'rj', at: '11:30', name: 'Rohit Joshi', age: '61, male', why: 'Blood pressure', from: 'WhatsApp' },
  ],
  replies: [
    { id: 'am', name: 'Arjun Mehta', who: '34, day 3, 12 min ago', red: true, en: 'Fever still 102°F, vomited twice', said: 'Bukhar abhi bhi 102 hai, do baar ulti hui.', short: 'Fever with vomiting',
      why: 'Fever not settling, and vomiting after 3 days. Prescribed paracetamol and ORS.' },
    { id: 'sd', name: 'Sunita Deshmukh', who: '52, day 3, 1 hour ago', en: 'Felt dizzy this morning, had skipped breakfast', said: 'Chakkar aaya subah, nashta nahi kiya tha.', short: 'dizziness',
      why: 'New medicine started 3 days ago, glimepiride. Now reports dizziness.' },
  ],
};
// What the desk has to know about someone in the queue: why they came, an open fee, whether they are here
const dxNote = (p, at) => [p.why, at && p.at, p.fee === 'Due' && 'fee due', !p.here && 'not here yet'].filter(Boolean).join(', ');
const dxInitials = (name) => (name === 'Walk-in' ? '+' : name.split(' ').map(w => w[0]).slice(0, 2).join(''));
const dxFirst = (p) => (p.name === 'Walk-in' ? 'The patient' : p.name.split(' ')[0]);
const dxFind = (params) => [...DX.queue, ...DX.past].find(p => p.id === (params && params.id)) || [...DX.queue, ...DX.past].find(p => p.file);
const dxCall = (nav, who) => nav.toast(`Demo only. This would call ${who}`, 'telephone');
const dxOffline = (nav, what) => { const off = window.NetSim.offline; if (off) nav.toast(`You are offline. ${what}`, 'cloud-slash'); return off; };

// ── Today: who is next? ───────────────────────────────────────────────
function DxWalkIn({ onAdd, onClose }) {
  const [name, setName] = useState(''), [why, setWhy] = useState(''), [err, setErr] = useState('');
  const taken = DX.queue.map(p => { const [h, m] = p.at.split(':').map(Number); return h * 60 + m; }), free = Math.max(...(taken.length ? taken : [690])) + 15, at = `${Math.floor(free / 60)}:${String(free % 60).padStart(2, '0')}`;   // after the latest time in the queue, whoever is seen first
  const add = () => { if (!name.trim()) { setErr('Enter a name'); return; } onAdd({ id: `w${Date.now()}`, at, name: name.trim(), why: why.trim() || 'New patient', fee: 'Due', here: true }); };
  return (
    <BottomSheet title="Add a walk-in" sub={`Next free time is ${at}`} onClose={onClose} foot={<MButton block onClick={add}>Add to the queue</MButton>}>
      <div className="fields">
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
          <Who initials={dxInitials(now.name)} name={now.name} sub={dxNote(now, true)} />
          <div className="gap" />
          <MButton block onClick={() => nav.push('dxConsult', { id: now.id })}>Start the visit</MButton>
        </> : <StateEmpty icon="calendar4" title="No one is waiting" actionLabel="Add a walk-in" onAction={() => setSheet('walkin')} />}
        <div className="gap-l" />
        {open.length > 0 && <Slab><MRow icon="chat-heart" title={open.length > 1 ? `${open.length} replies need you` : '1 reply needs you'} sub={open.map(r => r.short).join(', ')} tone="warn" onClick={() => nav.tab('inbox')} /></Slab>}
        {rest.length > 0 && <>
          <SectionLabel>After that</SectionLabel>
          <Slab>{rest.map(p => <MRow key={p.id} lead={<span className="num muted">{p.at}</span>} title={p.name} sub={dxNote(p)} onClick={() => setSheet(p)} />)}</Slab>
        </>}
      </div>
      {sheet === 'walkin' && <DxWalkIn onAdd={add} onClose={close} />}
      {sheet && sheet.id && (
        <BottomSheet title={sheet.name} sub={sheet.why} onClose={close} foot={sheet.here ? <MButton variant="secondary" block onClick={() => first(sheet)}>Take next</MButton> : <MButton variant="quiet" block onClick={close}>Close</MButton>}>
          <KV rows={[['Time', sheet.at], ['Age', sheet.age || 'Not recorded'], ['Booked on', sheet.from || 'Walked in'], ['Here', sheet.here ? 'Yes, waiting' : 'Not yet'], sheet.fee && ['Fee', sheet.fee]]} />
        </BottomSheet>
      )}
    </>
  );
}

// ── Consultation: the app listens, the doctor writes ──────────────────
// Folded groups, one open at a time: [[label, body]]
function DxFolds({ items }) {
  const [open, setOpen] = useState(-1);
  return <Slab>{items.map(([label, body], i) => <details key={label} className="more" open={open === i}><summary onClick={e => { e.preventDefault(); setOpen(open === i ? -1 : i); }}>{label}<I name="chevron-down" className="chev" /></summary>{open === i && <div>{body}</div>}</details>)}</Slab>;
}

// The open draft lives on the patient, so no page change can lose it
const dxDraft = (p) => { const f = p.file || {}; return p.rx || (p.rx = { meds: f.meds || [], dx: f.dx || [], tests: f.tests || [], advice: f.advice || '', back: f.back || 0, nudge: true }); };

function ScreenDxConsult({ nav, params }) {
  const [p] = useState(() => dxFind(params)), f = p.file || {}, who = dxFirst(p), tests = dxDraft(p).tests, [, redraw] = useState(0);
  const [agreed, setAgreed] = useState(!!f.agreed), [on, setOn] = useState(!!f.agreed), [secs, setSecs] = useState(f.secs || 0);
  const [note, setNote] = useState(p.note || '');
  useEffect(() => { if (!on) return; const t = setInterval(() => setSecs(s => s + 1), 1000); return () => clearInterval(t); }, [on]);
  const flip = (t) => { p.rx = { ...p.rx, tests: tests.includes(t) ? tests.filter(y => y !== t) : [...tests, t] }; redraw(n => n + 1); };
  const allow = (yes) => { setAgreed(yes); if (!yes) setOn(false); };   // without a yes nothing is recorded
  const draft = () => { setOn(false); nav.push('dxRx', { id: p.id, heard: secs > 0 }); };
  const clock = `${Math.floor(secs / 60)}:${String(secs % 60).padStart(2, '0')}`, state = on ? 'Listening' : secs ? 'Paused' : 'Not recording';
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={p.name} sub={p.age || p.why} />
      <div className="scroll">
        {f.allergy ? <MBanner tone="error" title={`Allergic to ${f.allergy}`} /> : <MBanner tone="warn" title="Allergies not recorded">Ask before you prescribe.</MBanner>}
        <div className="gap" />
        <Dial size={216} value={secs % 60} max={60} onClick={agreed ? () => setOn(!on) : undefined} label={agreed ? `${state}, ${clock}. ${on ? 'Pause' : 'Start'}` : 'Not recording'}>
          <span className="n num">{clock}</span><span className="s">{state}</span>{agreed && <span className="go">{on ? 'Pause' : 'Start'}</span>}
        </Dial>
        <div className="gap" />
        {f.agreed ? <p className="center small muted">{who} agreed to recording at check-in.<br />Audio is deleted once you sign.</p>
          : <MCheck on={agreed} onChange={allow} label={`${who} agrees to recording`} note="Ask first. Audio is deleted once you sign." />}
        <div className="gap" />
        <DxFolds items={[
          ['Notes', <div className="stack">
            {f.talk ? f.talk.map(([w, t]) => <p key={w}><span className="strong">{w}:</span> {t}</p>) : <p>Nothing heard yet.</p>}
            <MField label="Your own note" placeholder="Only the clinic sees this" multiline rows={2} value={note} onChange={e => { p.note = e.target.value; setNote(p.note); }} />
          </div>],
          ['Vitals and history', f.facts ? <KV rows={f.facts} /> : <p>Nothing recorded yet.</p>],
          [tests.length ? `Orders, ${tests.length}` : 'Orders', DX_TESTS.map(t => <MRow key={t} square picked={tests.includes(t)} title={t} onClick={() => flip(t)} />)],
        ]} />
      </div>
      <Foot><MButton block onClick={draft}>{on ? 'Stop and draft prescription' : 'Draft prescription'}</MButton></Foot>
    </>
  );
}

// ── Prescription: is every line right? Then the doctor signs ──────────
// Only names can be compared here, so the page says what is not checked
const DX_ALLERGY = window.DB.ALLERGY_GROUPS;
const dxHits = (allergy, name) => !!allergy && allergy !== 'none' && (DX_ALLERGY[allergy.toLowerCase()] || { test: (n) => n.toLowerCase().includes(allergy.toLowerCase()) }).test(name);
function DxAllergySheet({ who, onSave, onClose }) {
  const [t, setT] = useState('');
  return (
    <BottomSheet title={`Is ${who === 'The patient' ? 'the patient' : who} allergic to a medicine?`} onClose={onClose} foot={<div className="stack s"><MButton block disabled={!t.trim()} onClick={() => onSave(t.trim().toLowerCase())}>Save</MButton><MButton variant="secondary" block onClick={() => onSave('none')}>None known</MButton></div>}>
      <MField label="Medicine" placeholder="Such as penicillin" value={t} onChange={e => setT(e.target.value)} />
    </BottomSheet>
  );
}

function DxMedSheet({ med, allergy, who, onSave, onRemove, onClose }) {
  const [f, setF] = useState(med || { name: '', when: '', days: '' }), [err, setErr] = useState({});
  const field = (k, label, placeholder) => <MField label={label} placeholder={placeholder} value={f[k]} error={err[k]} onChange={e => { setF({ ...f, [k]: e.target.value }); setErr({}); }} />;
  const save = () => {
    const e = {};
    if (!/\d/.test(f.name)) e.name = 'Enter the name and the strength';
    if (dxHits(allergy, f.name)) e.name = `This is a ${allergy}. ${who} is allergic to it`;
    if (!f.when.trim()) e.when = 'Enter how much and when';
    if (!f.days.trim()) e.days = 'Enter for how long';
    setErr(e); if (Object.keys(e).length) return;
    const key = med && !med.typed && ['name', 'when'].find(k => f[k].trim() !== med[k]);   // not what the draft said: it needs its own yes
    onSave({ ...f, ...(key ? { change: `Was ${med[key]}, now ${f[key].trim()}`, ok: false } : { ok: true }) });
  };
  return (
    <BottomSheet title={med ? med.name : 'Add a medicine'} sub={!med ? undefined : med.said ? `You said “${med.said}”` : med.typed ? 'You typed this' : 'From the last prescription'} onClose={onClose}
      foot={<div className="stack s"><MButton block onClick={save}>{!med ? 'Add medicine' : med.change && !med.ok ? 'Confirm this dose' : 'Save'}</MButton>{med && <MButton variant="quiet" red block onClick={onRemove}>Remove</MButton>}</div>}>
      <div className="fields">
        {med && med.change && <MBanner tone="warn" title={med.change}>{med.isNew ? 'You changed what the draft said.' : 'The dose is not the same as last time.'}</MBanner>}
        {field('name', 'Medicine and strength', 'Such as Metformin 500 mg')}
        {field('when', 'How much and when', 'Such as 1 tablet at night')}
        {field('days', 'For how long', 'Such as 30 days')}
      </div>
    </BottomSheet>
  );
}

// Everything else on the prescription: diagnosis, tests, advice, the next visit
const DX_PART = { dx: ['Diagnosis', 'Another diagnosis'], tests: ['Tests', 'Another test'], advice: ['Advice', 'What should they do?'], back: ['Next visit'] };
function DxPartSheet({ part, rx, set, offer, onClose }) {
  const [text, setText] = useState(part === 'advice' ? rx.advice : ''), [title, label] = DX_PART[part], list = Array.isArray(rx[part]);
  const flip = (v) => set({ [part]: rx[part].includes(v) ? rx[part].filter(x => x !== v) : [...rx[part], v] });
  const done = () => { const t = text.trim(); if (part === 'advice') set({ advice: t }); else if (list && t && !rx[part].includes(t)) set({ [part]: [...rx[part], t] }); onClose(); };
  return (
    <BottomSheet title={title} onClose={onClose} foot={<MButton block onClick={done}>Done</MButton>}>
      <div className="stack">
        {list && [...new Set([...offer, ...rx[part]])].map(v => <MRow key={v} square picked={rx[part].includes(v)} title={v} onClick={() => flip(v)} />)}
        {part !== 'back' && <MField label={label} value={text} multiline={!list} onChange={e => setText(e.target.value)} />}
        {part === 'back' && <>
          <MSeg label="Next visit" options={[{ value: 0, label: 'None' }, { value: 7, label: '7 days' }, { value: 14, label: '14 days' }, { value: 30, label: '30 days' }]} value={rx.back} onChange={(back) => set({ back })} />
          {rx.back > 0 && <MRow title="Remind the patient" end={<MSwitch label="Remind the patient" on={rx.nudge} onChange={(nudge) => set({ nudge })} />} />}
        </>}
      </div>
    </BottomSheet>
  );
}

const dxNew = (m) => (m.typed || m.isNew ? 'New, ' : '');   // not on the last prescription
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
  const many = (n, w) => `${n} ${w}${n === 1 ? '' : 's'}`, fresh = rx.meds.filter(dxNew).length;
  const part = (key, title, sub, none) => <MRow title={title || none} sub={title ? sub : undefined} onClick={() => setSheet(key)} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Prescription" sub={p.name} />
      <div className="scroll">
        <h2 className="say">{due.length ? `${many(due.length, 'dose')} changed${fresh ? `, ${many(fresh, 'medicine')} new` : ''}` : clash ? 'One medicine cannot stay' : empty ? 'Nothing is written yet' : 'Ready for you to sign'}</h2>
        <p className="muted">{f.meds ? 'Drafted by AI only from your words and the last prescription. Check each line.' : 'Add what you prescribe. AI adds nothing.'}</p>
        <SectionLabel action="Add" onAction={() => setSheet('add')}>Medicines</SectionLabel>
        {rx.meds.length > 0 && <Slab>
          {rx.meds.map(m => <MRow key={m.id} title={m.name} sub={<>{m.when}, {m.days.replace(' ', '\u00a0')}{dxNew(m) && <span className="s warn">New medicine</span>}{m === check && <span className="s warn">{m.change}</span>}</>} onClick={() => setSheet(m)} />)}
        </Slab>}
        <div className="gap" />
        {clash ? <MBanner tone="error" title={`${clash.name} is a ${allergy}`}>{who} is allergic to it. Change or remove it.</MBanner>
          : allergy === 'none' ? <MBanner icon="shield-check" title="No known allergies">Clashes between medicines are not checked.</MBanner>
          : allergy ? <MBanner icon="shield-check" title={`No ${allergy} by name`}>{who} is allergic to it. Brand names and clashes between medicines are not checked.</MBanner>
          : <MBanner tone="warn" title="Allergies not recorded">Ask before you sign. Clashes between medicines are not checked.</MBanner>}
        <SectionLabel>Also on it</SectionLabel>
        <Slab>
          {part('dx', rx.dx.join(', '), 'Diagnosis', 'Add a diagnosis')}
          {part('tests', rx.tests.join(', '), p.file ? 'Tests, in 3 months' : 'Tests', 'Add a test')}
          {part('advice', rx.advice, 'Advice', 'Add advice')}
          {part('back', rx.back && `Next visit in ${rx.back} days`, rx.nudge ? 'Reminders on' : 'Reminders off', 'Add the next visit')}
        </Slab>
      </div>
      <Foot>
        {check ? <MButton block onClick={() => setSheet(check)}>Check {check.name.split(' ')[0]}</MButton> : !allergy && rx.meds.length > 0 ? <MButton block onClick={() => setSheet('allergy')}>Ask about allergies</MButton> : <MButton block disabled={empty} onClick={() => setSheet('sign')}>Sign</MButton>}
      </Foot>
      {sheet === 'sign' && (
        <BottomSheet title={`Sign for ${p.name}?`} sub={`${many(rx.meds.length, 'medicine')}, ${many(rx.tests.length, 'test')}. It goes to ${who === 'The patient' ? 'the patient' : who} as soon as you sign.`} onClose={close}
          foot={<div className="stack s"><MButton block onClick={sign}>Sign and send</MButton><MButton variant="quiet" block onClick={close}>Not yet</MButton></div>}>
          {rx.meds.map(m => <MRow key={m.id} title={m.name} sub={`${dxNew(m)}${m.when}, ${m.days.replace(' ', '\u00a0')}`} />)}
          <KV rows={[rx.dx.length > 0 && ['Diagnosis', rx.dx.join(', ')], rx.tests.length > 0 && ['Tests', rx.tests.join(', ')], rx.advice && ['Advice', rx.advice], ['Next visit', rx.back ? `In ${rx.back} days` : 'None']]} />
          <p className="small muted gap-t">Dr. Meera Nair, reg. no. MMC-2011/XXXX (sample)</p>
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
function DxReply({ r, nav, act }) {
  const who = r.name.split(' ')[0], chat = () => nav.push('waFollow', { id: r.id });
  const call = () => { dxCall(nav, r.name); act(r, { did: 'You called just now', called: true }); }, done = () => { if (Date.now() - r.last > 900) act(r, { done: true }); };   // a double tap on the button before must not close it
  const offer = () => { if (dxOffline(nav, 'Nothing was sent')) return; act(r, { did: 'Visit offered for today, no answer yet', offered: true }); nav.toast('Visit offered for today, 12:30 PM', 'calendar4'); };
  const more = r.red ? !r.offered && ['Offer a visit today', offer] : !r.wrote && ['Send my advice', chat];
  // the filled button is the next step: call first, and only after a call mark it as done
  const [second, go] = r.did && !r.called && !r.red ? ['Mark as done', done] : more || (r.called ? ['Call again', call] : []);
  return (
    <div className="stack">
      <p>“{r.said}”</p>
      <p className="small muted">{r.why}</p>
      {r.did && <MStatus tone="">{r.did}</MStatus>}
      <div className="btns">
        {r.called ? <MButton onClick={done}>Mark as done</MButton> : <MButton icon="telephone" onClick={call}>Call {who}</MButton>}
        <MIconBtn icon="chat-text" ariaLabel={`Write to ${who}`} onClick={chat} />
      </div>
      {second && <MButton variant="secondary" block onClick={go}>{second}</MButton>}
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
        <div className="gap-l" />
        {view === 'needs' && (top ? <>
          <MStatus tone={top.red ? 'red' : 'amber'}>{top.red ? 'Possible red flag' : 'Please review'}</MStatus>
          <h2 className="say">{top.en}</h2>
          <p className="muted">{top.name}, {top.who}</p>
          <div className="gap" />
          <DxReply r={top} nav={nav} act={act} />
          {rest.length > 0 && <><SectionLabel>Then</SectionLabel><Slab>{rest.map(r => <MRow key={r.id} lead={<Avatar>{dxInitials(r.name)}</Avatar>} title={r.name} sub={r.en} tone="warn" onClick={() => setSheet(r)} />)}</Slab></>}
          <p className="small muted gap-t">AI only sorts and translates. It never sends medical advice by itself.</p>
        </> : <StateEmpty icon="chat-heart" title="No reply needs you" actionLabel="See routine replies" onAction={() => setView('routine')}>AI sorts these and can miss one.</StateEmpty>)}
        {view === 'routine' && (rows ? <Slab>
          {R.onTrack > 0 && <MRow icon="check2-all" title={`${R.onTrack} on track`} sub="Took medicines as planned" onClick={() => setSheet('track')} />}
          {R.refills.length > 0 && <MRow icon="arrow-repeat" title={R.refills.length > 1 ? `${R.refills.length} refill requests` : '1 refill request'} sub={R.refills.map(m => m.med).join(', ')} onClick={() => { setPick([]); setSheet('refills'); }} />}
        </Slab> : <StateEmpty icon="inbox" title="No routine replies" />)}
        {view === 'done' && (DX.finished.length ? <Slab>{DX.finished.map((d, i) => <MRow key={i} title={d.title} sub={d.r ? `${d.sub}. Tap to put it back` : d.sub} onClick={d.r && (() => reopen(d))} />)}</Slab> : <StateEmpty icon="check2-circle" title="Nothing is done yet">A reply moves here once you mark it as done.</StateEmpty>)}
      </div>
      {sheet && sheet.id && <BottomSheet title={sheet.en} sub={`${sheet.name}, ${sheet.who}`} onClose={close}><DxReply r={sheet} nav={nav} act={act} /></BottomSheet>}
      {sheet === 'track' && <BottomSheet title={`${R.onTrack} patients on track`} sub="They took their medicines as planned. AI sorted these, so it can be wrong." onClose={close} foot={<div className="stack s"><MButton block onClick={read}>Mark all as read</MButton><MButton variant="quiet" block onClick={close}>Not yet</MButton></div>} />}
      {sheet === 'refills' && (
        <BottomSheet title="Refill requests" sub="Check the dose and the last visit first." onClose={close} foot={<MButton block disabled={!pick.length} onClick={approve}>{pick.length > 1 ? `Approve ${pick.length} refills` : 'Approve refill'}</MButton>}>
          {R.refills.map(m => <MRow key={m.id} square picked={pick.includes(m)} title={m.med} sub={`${m.name}, last visit ${m.last}`} onClick={() => setPick(pick.includes(m) ? pick.filter(x => x !== m) : [...pick, m])} />)}
        </BottomSheet>
      )}
    </>
  );
}

// ── WhatsApp, drawn with our own parts ────────────────────────────────
// log: { from: patient | clinic | doctor, t, at, ask: [button …] }. `mine` says whose phone this is
function WaChat({ title, sub, day, log, mine, onAnswer, onSend, onCall, nav }) {
  const [draft, setDraft] = useState(''), page = useRef(null), box = useRef(null);
  useEffect(() => { if (page.current) page.current.scrollTop = page.current.scrollHeight; }, [log.length]);
  const send = () => { const t = draft.trim(); if (!t || dxOffline(nav, 'Nothing was sent')) return; setDraft(''); onSend(t); box.current.focus(); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={title} sub={sub} trailing={<MIconBtn icon="telephone" ariaLabel={`Call ${title}`} onClick={onCall} />} />
      <div className="scroll" ref={page}>
        <div className="talk" role="log" aria-label={`WhatsApp chat with ${title}`}>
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
function useWaLog(start) {
  const [log, setLog] = useState(start), timers = useRef([]);
  useEffect(() => () => timers.current.forEach(clearTimeout), []);
  const say = (...lines) => setLog(l => [...l, ...lines]);
  const later = (ms, ...lines) => timers.current.push(setTimeout(() => say(...lines), ms));
  const used = (i) => setLog(l => l.map((m, j) => (j === i ? { ...m, ask: undefined } : m)));   // a button works once
  return { log, say, later, used };
}

const WA_SENT = <>Aapka jawab Dr. Nair ko bhej diya hai.<br /><br /><I name="exclamation-triangle" /> Agar saans lene mein takleef, behoshi ya bahut kamzori ho to <b>112</b> par call karein.</>;
const WA_OFFER = 'Arjun, kya aap aaj 12:30 par aa sakte hain?';

function ScreenWaBook({ nav }) {
  const PAY = 'Pay ₹400 with UPI', at = '5:03 PM';
  const { log, say, later, used } = useWaLog([
    { from: 'patient', t: 'Hi, doctor se milna hai. Sugar check-up.', at: '5:02 PM' },
    { from: 'clinic', t: 'Namaste Sunita. Dr. Nair ke saath visit book karein? Open slots:', at: '5:02 PM', ask: ['Tue 24, 10:30 AM', 'Tue 24, 5:30 PM'] },
  ]);
  const answer = (a, i) => {
    if (a === PAY) { nav.toast('Demo only. This would open your UPI app', 'upi'); return; }
    if (dxOffline(nav, 'Nothing was sent')) return;
    used(i); say({ from: 'patient', t: a, at });
    if (a === 'Yes, share') later(700, { from: 'clinic', t: 'Shared with the clinic for this visit. You can withdraw anytime.', at });
    else if (a === 'Not now') later(700, { from: 'clinic', t: 'Nothing was shared.', at });
    else later(700,
      { from: 'clinic', t: <><b>Booked</b><br />Dr. Meera Nair<br />{a.replace('24', '24 Dec')}<br />Fee ₹400</>, at, ask: [PAY] },
      { from: 'clinic', t: 'Share your records with the clinic for this visit? You can withdraw anytime.', at, ask: ['Yes, share', 'Not now'] });
  };
  return <WaChat nav={nav} title="Nair Family Clinic" sub="Business account" day="Today" log={log} mine={['patient']} onAnswer={answer} onSend={t => say({ from: 'patient', t, at })} onCall={() => dxCall(nav, 'the clinic')} />;
}

// From the inbox (params.id) the doctor reads the same chat from the other side and can write back
function ScreenWaFollow({ nav, params }) {
  const [r] = useState(() => DX.replies.find(x => x.id === (params && params.id)));
  const ask = { from: 'clinic', t: 'Namaste Arjun, Dr. Nair ne poocha hai: bukhar ab kaisa hai?', at: '9:00 AM' }, worse = ['Zyada hai', 'Bukhar abhi bhi 102 hai, do baar ulti hui.'].map(t => ({ from: 'patient', t, at: '9:12 AM' }));
  const sent = { from: 'clinic', t: WA_SENT, at: '9:12 AM' }, offer = { from: 'doctor', t: WA_OFFER, at: '9:20 AM' };
  const { log, say, later, used } = useWaLog(() => (!r ? [{ ...ask, ask: ['Behtar hai', 'Waisa hi hai', 'Zyada hai / aur takleef'] }]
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
  return <WaChat nav={nav} title={r ? r.name : 'Nair Family Clinic'} sub={r ? 'On WhatsApp' : 'Business account'} day="Day 3 after visit" log={log} mine={r ? ['clinic', 'doctor'] : ['patient']} onAnswer={answer} onSend={write} onCall={() => dxCall(nav, r ? r.name : 'the clinic')} />;
}

// ── After the visit: what do I take, and when do I go back? ───────────
const PX_DOSES = [
  ['Glimepiride 1 mg', 'Morning, before breakfast', 'सुबह, नाश्ते से पहले'],
  ['Metformin 500 mg', 'Morning, after food', 'सुबह, खाने के बाद'],
  ['Telmisartan 40 mg', 'Morning', 'सुबह'],
  ['Metformin 500 mg', 'Night, after food', 'रात, खाने के बाद'],
];

function ScreenPxVisit({ nav }) {
  const { lang, setTweak, tr } = useAbha(), [sheet, setSheet] = useState(null), [remind, setRemind] = useState(() => PX_DOSES.map(() => true));
  const on = remind.filter(Boolean).length, close = () => setSheet(null);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Your visit', 'आपकी विज़िट')} sub={tr('Dr. Meera Nair, 24 Dec', 'डॉ. मीरा नायर, 24 दिसंबर')} trailing={<LangToggle lang={lang} onChange={v => setTweak('lang', v)} />} />
      <div className="scroll">
        <h2 className="say">{tr('3 medicines every day, next visit on 7\u00a0January', 'रोज़ 3 दवाएँ, अगली विज़िट 7 जनवरी को')}</h2>
        <div className="gap-l" />
        <Slab>
          <MRow title="Glimepiride 1 mg" sub={tr('Morning, before breakfast', 'सुबह, नाश्ते से पहले')} />
          <MRow title="Metformin 500 mg" sub={tr('Morning and night, after food', 'सुबह और रात, खाने के बाद')} />
          <MRow title="Telmisartan 40 mg" sub={tr('Morning, as before', 'सुबह, पहले की तरह')} />
          <MRow title={tr('Reminders', 'याद दिलाना')} sub={on === 4 ? tr('On for every dose', 'हर खुराक के लिए चालू') : on ? tr(`On for ${on} of 4 doses`, `4 में से ${on} खुराक के लिए चालू`) : tr('Off', 'बंद')} onClick={() => setSheet('remind')} />
        </Slab>
        <SectionLabel>{tr('Next', 'आगे')}</SectionLabel>
        <Slab>
          <MRow icon="chat-heart" title={tr('Check-in on day 3', 'तीसरे दिन हाल-चाल')} sub={tr('Your answers go to Dr. Nair', 'आपके जवाब डॉ. नायर को जाते हैं')} onClick={() => nav.push('pxCheckin')} />
          <MRow icon="droplet" title={tr('Log fasting sugar daily', 'रोज़ खाली पेट शुगर लिखें')} sub={tr('Your doctor will see it', 'आपके डॉक्टर इसे देखेंगे')} onClick={() => nav.push('vitalDetail', { metric: 'glucose' })} />
          <MRow icon="calendar4" title={tr('Tue 7 Jan, 10:30 AM', 'मंगल 7 जन., सुबह 10:30')} sub={tr('Visit booked for you', 'आपके लिए विज़िट बुक है')} onClick={() => setSheet('visit')} />
          <MRow icon="clipboard2-pulse" title={tr('HbA1c and lipid test', 'HbA1c और लिपिड जाँच')} sub={tr('In 3 months, at a lab you choose', '3 महीने में, आपकी पसंद की लैब में')} />
          <MRow icon="shield-check" title={tr('Who can see my record', 'मेरा रिकॉर्ड कौन देख सकता है')} onClick={() => nav.push('pxConsent')} />
        </Slab>
      </div>
      <Foot note={tr('Signed by Dr. Meera Nair', 'डॉ. मीरा नायर के हस्ताक्षर सहित')}><MButton variant="secondary" block icon="download" onClick={() => nav.toast(tr('Prescription saved as a PDF', 'पर्ची PDF में सहेजी गई'), 'download')}>{tr('Download prescription', 'पर्ची डाउनलोड करें')}</MButton></Foot>
      {sheet === 'remind' && (
        <BottomSheet title={tr('Remind me', 'मुझे याद दिलाएँ')} onClose={close} foot={<MButton block onClick={close}>{tr('Done', 'हो गया')}</MButton>}>
          {PX_DOSES.map(([name, en, hi], i) => <MRow key={en} title={name} sub={tr(en, hi)} end={<MSwitch label={`${name}, ${tr(en, hi)}`} on={remind[i]} onChange={v => setRemind(x => x.map((y, j) => (j === i ? v : y)))} />} />)}
        </BottomSheet>
      )}
      {sheet === 'visit' && (
        <BottomSheet title={tr('Tue 7 January, 10:30 AM', 'मंगल 7 जनवरी, सुबह 10:30')} sub={tr('Dr. Meera Nair, Nair Family Clinic', 'डॉ. मीरा नायर, नायर फ़ैमिली क्लिनिक')} onClose={close}
          foot={<div className="stack s"><MButton block onClick={() => { close(); nav.toast(tr('Added to your calendar', 'आपके कैलेंडर में जोड़ा गया'), 'calendar4'); }}>{tr('Add to my calendar', 'मेरे कैलेंडर में जोड़ें')}</MButton><MButton variant="quiet" block onClick={() => { close(); dxCall(nav, 'the clinic'); }}>{tr('Call to change it', 'बदलने के लिए कॉल करें')}</MButton></div>} />
      )}
    </>
  );
}

// ── Day 3 check-in: one question at a time ────────────────────────────
// Nothing is chosen beforehand, and the way to real help is on every step
const PX_FEEL = [['Better', 'emoji-smile'], ['Same', 'emoji-neutral'], ['Worse', 'emoji-frown']], PX_NONE = 'None of these';
const PX_SIGNS = ['Dizzy', 'Shaky or sweaty', 'Nausea', 'Skipped a dose', 'Fever', PX_NONE];

function ScreenPxCheckin({ nav }) {
  const [step, setStep] = useState(0), [feel, setFeel] = useState(null), [signs, setSigns] = useState([]), [more, setMore] = useState('');
  const flip = (s) => setSigns(x => (x.includes(s) ? x.filter(y => y !== s) : s === PX_NONE ? [s] : [...x.filter(y => y !== PX_NONE), s]));
  const leave = () => (nav.stackKeys().length > 1 ? nav.pop() : nav.reset('pxVisit'));
  const next = () => { if (step === 2 && dxOffline(nav, 'Nothing was sent')) return; setStep(step + 1); };
  const answers = <KV rows={[['You feel', feel === 'Same' ? 'The same' : feel], ['You have', signs.join(', ')], more.trim() && ['You added', more.trim()]]} />;
  const urgent = (
    <div className="stack">
      <MBanner tone="error" title="Feeling faint or very unwell?">Call 112 now or go to the nearest hospital. Do not wait for a reply.</MBanner>
      <MButton variant="secondary" small red icon="telephone" onClick={() => dxCall(nav, '112')}>Call 112</MButton>
    </div>
  );
  if (step === 3) {
    return (
      <>
        <div className="scroll"><Moment obj="chat" title="Sent to Dr. Nair" /><div className="gap" />{answers}<div className="gap-l" />{urgent}</div>
        <Foot><MButton block onClick={leave}>Done</MButton></Foot>
      </>
    );
  }
  return (
    <>
      <MHeader leading={<MBack onClick={() => (step ? setStep(step - 1) : nav.pop())} />} title="Day 3 check-in" />
      <div className="scroll">
        <Steps n={3} at={step} />
        <h2 className="say">{['How are you feeling?', 'Do you have any of these?', 'Anything else for Dr. Nair?'][step]}</h2>
        <p className="muted">{['You started glimepiride 3 days ago.', 'Pick all that fit.', 'Speak or type. You can leave it empty.'][step]}</p>
        <div className="gap-l" />
        {step === 0 && <Slab choice="How are you feeling?">{PX_FEEL.map(([l, icon]) => <MRow key={l} icon={icon} title={l} picked={feel === l} onClick={() => setFeel(l)} />)}</Slab>}
        {step === 1 && <Pills label="How you feel" options={PX_SIGNS} value={signs} onChange={flip} />}
        {step === 2 && <><MField ariaLabel="Anything else" multiline value={more} placeholder="Such as Chakkar aaya subah" onChange={e => setMore(e.target.value)} /><div className="gap" />{!more.trim() && answers}</>}
        <div className="gap-l" />
        {urgent}
      </div>
      <Foot><MButton block disabled={step === 0 ? !feel : step === 1 && !signs.length} onClick={next}>{step < 2 ? 'Next' : 'Send to Dr. Nair'}</MButton></Foot>
    </>
  );
}

// ── Who can see my record? ────────────────────────────────────────────
const PX = {
  uses: { care: true, improve: false },
  grants: [
    { id: 'clinic', name: 'Nair Family Clinic', initials: 'NC', by: 'Dr. Meera Nair', line: 'Until you withdraw', until: 'You withdraw', used: 'Today, 10:41 AM', why: 'Your treatment at this clinic', all: ['Visits', 'Prescriptions', 'Lab reports', 'Sugar log'], sees: ['Visits', 'Prescriptions', 'Lab reports', 'Sugar log'] },
    { id: 'lab', name: 'City Diagnostics Lab', initials: 'CD', by: 'Sample partner lab', line: 'Ends in 6 days', until: 'In 6 days', why: 'To run the HbA1c test your doctor ordered', sees: ['Test orders only'] },
  ],
};

// Each step is a sheet of its own (key), so Escape and focus follow the step
function PxGrantSheet({ g, nav, onClose }) {
  const [step, setStep] = useState('view'), [sees, setSees] = useState(g.sees), back = () => setStep('view');
  const save = () => { if (dxOffline(nav, 'Nothing was changed')) return; g.sees = sees; onClose(); nav.toast(`${g.name} can see ${sees.length} of ${g.all.length} kinds`); };
  const stop = () => { if (dxOffline(nav, 'Nothing was changed')) return; PX.grants = PX.grants.filter(x => x !== g); onClose(); nav.toast(`${g.name} can no longer see your record`, 'shield-check'); };
  if (step === 'change') {
    return (
      <BottomSheet key="change" title="What can they see?" sub={g.name} onClose={back} foot={<MButton block disabled={!sees.length} onClick={save}>Save</MButton>}>
        {g.all.map(k => <MRow key={k} square picked={sees.includes(k)} title={k} onClick={() => setSees(g.all.filter(x => (x === k ? !sees.includes(k) : sees.includes(x))))} />)}
        {!sees.length && <MBanner tone="warn">To share nothing, go back and withdraw.</MBanner>}
      </BottomSheet>
    );
  }
  if (step === 'stop') {
    return <BottomSheet key="stop" title={`Stop ${g.name}?`} sub="This stops future access. It cannot recall what they already saw or saved." onClose={back}
      foot={<div className="stack s"><MButton variant="danger" block onClick={stop}>Withdraw access</MButton><MButton variant="quiet" block onClick={back}>Keep sharing</MButton></div>} />;
  }
  return (
    <BottomSheet key="view" title={g.name} sub={g.by} onClose={onClose} foot={<div className="btns">{g.all && <MButton variant="secondary" onClick={() => setStep('change')}>Change</MButton>}<MButton variant="secondary" red onClick={() => setStep('stop')}>Withdraw</MButton></div>}>
      <KV rows={[['Can see', g.sees[0] + g.sees.slice(1).map(x => `, ${x.toLowerCase()}`).join('')], ['Purpose', g.why], ['Valid until', g.until], g.used && ['Last used', g.used]]} />
    </BottomSheet>
  );
}

function ScreenPxConsent({ nav }) {
  const [open, setOpen] = useState(null), [uses, setUses] = useState(PX.uses), n = PX.grants.length;
  const use = (key, label) => <MSwitch label={label} on={uses[key]} onChange={v => { PX.uses = { ...PX.uses, [key]: v }; setUses(PX.uses); }} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Who can see my record" />
      <div className="scroll">
        <h2 className="say">{n ? `${n} ${n > 1 ? 'places' : 'place'} can see it now` : 'No one can see it now'}</h2>
        <p className="muted">{n ? 'Tap one to change or withdraw it.' : 'What was already seen or saved stays with them.'}</p>
        <div className="gap-l" />
        <Slab>
          {PX.grants.map(g => <MRow key={g.id} lead={<Avatar>{g.initials}</Avatar>} title={g.name} sub={g.line} onClick={() => setOpen(g)} />)}
        </Slab>
        <div className="gap-m" />
        <Slab><MRow lead={<Avatar><I name="clock-history" /></Avatar>} title="Who saw my records" sub="3 views this week" onClick={() => nav.push('accessLog')} /></Slab>
        <SectionLabel>Other uses, only if you agree</SectionLabel>
        <Slab>
          <MRow title="Reminders and check-ins" sub="Needed for follow-up. Turn off to stop." end={use('care', 'Reminders and check-ins')} />
          <MRow title="Improve EMD" sub="Uses my anonymised data. Off by default." end={use('improve', 'Improve EMD with my anonymised data')} />
        </Slab>
      </div>
      {open && <PxGrantSheet g={open} nav={nav} onClose={() => setOpen(null)} />}
    </>
  );
}

Object.assign(window, {
  CLINIC_TABS, TAB_ROOTS, ScreenDxToday, ScreenDxConsult, ScreenDxRx, ScreenDxInbox,
  ScreenWaBook, ScreenWaFollow, ScreenPxVisit, ScreenPxCheckin, ScreenPxConsent,
});

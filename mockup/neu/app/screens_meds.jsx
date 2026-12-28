// screens_meds.jsx: the medicine list, one medicine, adding a medicine, handing diet details to the partner app.

const { useState, useEffect, useRef } = React;

const supplyLow = (r) => r.left <= (r.refillAt ?? 1);
const medPic = (r) => window.DB.medTypeImg(r.type).replace(/^.*\/|\.webp$/g, '');   // the object that shows its form
const supplyWords = (r) => (r.left === 0 ? 'None left' : `${r.left} ${r.left === 1 ? window.DB.supplyUnit(r.type).replace(/s$/, '') : window.DB.supplyUnit(r.type)} left`);

function ScreenRx({ nav }) {
  const { RX, CAT_RECORDS } = window.DB, papers = CAT_RECORDS.rx.length, [past, setPast] = useState(false);
  const active = RX.filter(r => r.active), done = RX.filter(r => !r.active);
  const low = active.filter(supplyLow).sort((a, b) => a.left - b.left), shelf = [...low, ...active.filter(r => !supplyLow(r))];
  const weeks = active.map(twoWeeks).filter(Boolean), all = weeks.reduce((n, w) => n + w.perDay, 0);
  const week = Array.from({ length: 7 }, (_, i) => weeks.reduce((n, w) => n + w.days[7 + i] * w.perDay, 0) / all), share = (v) => `${Math.round(v * 100)}%`;
  const open = (r) => () => nav.push('rxDetail', { id: r.id }), row = (r) => <MRow key={r.id} pic={medPic(r)} title={`${r.name} ${r.dose}`} sub={r.by} onClick={open(r)} />;
  const ring = (r) => ({ obj: medPic(r), label: r.name, s: supplyLow(r) ? supplyWords(r) : r.dose, value: r.left, max: r.qty, tone: supplyLow(r) ? 'watch' : 'done', onClick: open(r), aria: `${r.name} ${r.dose}, ${r.freq.toLowerCase()}, ${supplyWords(r)}` });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Medicines" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add a medicine" onClick={() => nav.push('rxNew')} />} />
      <div className="scroll">
        <SectionLabel action="Past" onAction={() => setPast(true)}>Taking now</SectionLabel>
        <Rings items={shelf.map(ring)} />
        {all > 0 && <>
          <SectionLabel>{share(week.reduce((a, b) => a + b, 0) / 7)} taken this week</SectionLabel>
          <Beads values={week} labels={WEEK_OF} label={`Doses taken each day: ${week.map((v, i) => `${doseDay(7 + i)} ${share(v)}`).join(', ')}`} />
        </>}
      </div>
      <Foot>{low.length ? <div className="btns"><MButton onClick={() => nav.push('refillCart')}>{`Order ${low.length} ${low.length === 1 ? 'refill' : 'refills'}`}</MButton><MIconBtn icon="shop" ariaLabel="Pharmacy" onClick={() => nav.push('pharmacy')} /></div> : <MButton variant="secondary" block icon="shop" onClick={() => nav.push('pharmacy')}>Pharmacy</MButton>}</Foot>
      {past && <BottomSheet title="Past medicines" onClose={() => setPast(false)} foot={<MButton variant="quiet" block onClick={() => setPast(false)}>Close</MButton>}>{done.map(row)}<SectionLabel>Papers</SectionLabel><MRow icon="folder2" title="Prescription history" sub={papers ? `${countOf(papers, 'paper')} saved` : 'Papers you add are kept here'} onClick={() => nav.push('catDetail', { id: 'rx' })} /></BottomSheet>}
    </>
  );
}

const DOW = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
const DOW_FULL = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
const fmtTime = (hhmm) => {
  const [h, m] = hhmm.split(':').map(Number);
  const ap = h < 12 ? 'AM' : 'PM';
  const h12 = h % 12 === 0 ? 12 : h % 12;
  return `${h12}:${String(m).padStart(2, '0')} ${ap}`;
};
const daysSummary = (days) => {
  const on = days.map((d, i) => d ? i : -1).filter(i => i >= 0);
  if (on.length === 7) return 'Every day';
  if (on.length === 0) return 'No days selected';
  if (on.length === 5 && !days[0] && !days[6]) return 'Weekdays';
  if (on.length === 2 && days[0] && days[6]) return 'Weekends';
  const names = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  return on.map(i => names[i]).join(', ');
};

const EVERY_DAY = [true, true, true, true, true, true, true];
const REMINDERS = [['Morning', '08:00'], ['Midday', '13:00'], ['Evening', '18:00'], ['Night', '21:00']];

// The reminders of one medicine: switch one on, tap it to change its time and days
function ReminderSheet({ list, setList, onClose }) {
  const [edit, setEdit] = useState(null), r = list.find(x => x.id === edit);
  const upd = (id, patch) => setList(rs => rs.map(x => (x.id === id ? { ...x, ...patch } : x)));
  const turn = (x, on) => upd(x.id, { on, days: on && !x.days.some(Boolean) ? EVERY_DAY : x.days });   // a reminder that is on always has a day
  const leave = (on) => { upd(r.id, { on: on && r.days.some(Boolean) }); setEdit(null); };
  const add = () => { const id = `c${Date.now()}`; setList(rs => [...rs, { id, label: 'Reminder', time: '12:00', on: true, custom: true, days: EVERY_DAY }]); setEdit(id); };
  if (r) {
    return (
      <BottomSheet title={r.label} onClose={() => leave(r.on)} foot={<div className="stack s"><MButton block onClick={() => leave(true)}>Done</MButton>{r.custom && <MButton variant="quiet" red block onClick={() => { setList(rs => rs.filter(x => x.id !== r.id)); setEdit(null); }}>Remove</MButton>}</div>}>
        <div className="fields">
          {r.custom && <MField label="Name" value={r.label} onChange={e => upd(r.id, { label: e.target.value })} />}
          <MField label="Time" type="time" value={r.time} onChange={e => e.target.value && upd(r.id, { time: e.target.value })} />
          <div className="week" role="group" aria-label="Repeat on">{DOW.map((d, i) => <button key={i} type="button" className="pill" aria-pressed={r.days[i]} aria-label={DOW_FULL[i]} onClick={() => upd(r.id, { days: r.days.map((x, j) => (j === i ? !x : x)) })}>{d}</button>)}</div>
        </div>
      </BottomSheet>
    );
  }
  return (
    <BottomSheet title="Reminders" onClose={onClose} foot={<MButton block onClick={onClose}>Done</MButton>}>
      {list.map(x => (
        <div className="pair" key={x.id}>
          <MRow title={x.label} sub={`${fmtTime(x.time)}${x.on ? `, ${daysSummary(x.days).toLowerCase()}` : ''}`} onClick={() => setEdit(x.id)} />
          <MSwitch label={`${x.label} reminder`} on={x.on} onChange={(on) => turn(x, on)} />
        </div>
      ))}
      <MButton variant="quiet" icon="plus-lg" onClick={add}>Add a time</MButton>
    </BottomSheet>
  );
}

// The last 14 full days of a medicine with fixed times: how much of each day was taken, oldest first.
// The sample data only has a share, so the missed doses are spread over the days the same way every time, on other days for each medicine
const MISSED_ON = [9, 4, 12, 1, 7, 10, 2], WEEK_OF = ['F', 'S', 'S', 'M', 'T', 'W', 'T'];
const doseDay = (i) => new Date(2026, 4, 29 + i).toLocaleDateString('en-GB', { weekday: 'short', day: 'numeric', month: 'long' }).replace(',', '');   // 29 May is the first of the 14 days
function twoWeeks(r) {
  const perDay = r.active && ({ 'Twice daily': 2, 'Three times daily': 3 }[r.freq] || (/^(once|daily)/i.test(r.freq) && 1));
  if (!perDay || !r.adherence) return null;
  const total = 14 * perDay, taken = Math.round(total * r.adherence / 100), days = Array(14).fill(1);
  for (let i = 0; i < total - taken; i++) days[MISSED_ON[(i + r.id) % MISSED_ON.length]] -= 1 / perDay;
  return { total, taken, missed: total - taken, days, perDay };
}

function ScreenRxDetail({ nav, params }) {
  const { RX, GENERICS, MED_PRICES, supplyUnit } = window.DB, [r] = useState(() => RX.find(x => x.id === params.id) || RX[0]);
  const unit = supplyUnit(r.type), total = r.qty || Math.max(r.left, 30), gen = r.active && (GENERICS || {})[r.id];
  const [supply, setSupply] = useState(r.left), [refillAt, setRefillAt] = useState(r.refillAt ?? Math.max(1, Math.round(total * .2)));
  const [rem, setRem] = useState(() => r.reminders || REMINDERS.map(([label, time]) => ({ id: label, label, time, on: false, days: EVERY_DAY })));
  r.reminders = rem.map(x => ({ ...x, on: x.on && x.days.some(Boolean) }));   // without a day it is off, also when the phone's Back closes the page
  const [menu, setMenu] = useState(false), [sheet, setSheet] = useState(null), [draft, setDraft] = useState(supply);
  const low = supply <= refillAt, on = rem.filter(x => x.on);
  const setLeft = (n) => { r.left = n; setSupply(n); };
  const logDose = ({ actual }) => { const n = window.DB.logDose(r, { at: actual }); setSupply(n); nav.toast(n ? `Dose saved, ${n} ${unit} left` : supply ? 'Dose saved. That was the last one' : 'Dose saved. Now correct your count'); };
  const edit = (which, value) => { setDraft(value); setSheet(which); };
  const order = () => (window.NetSim.offline ? nav.toast('You are offline. Nothing was ordered', 'cloud-slash') : nav.push('refillCart', { add: r.id }));
  const leave = (msg, icon) => { nav.pop(); nav.toast(msg, icon); };
  const menuItems = [
    { icon: 'box-seam', label: 'Correct the count', onClick: () => edit('supply', supply) },
    r.active ? { icon: 'check2-circle', label: 'Mark as finished', onClick: () => { r.active = false; leave(`${r.name} moved to past medicines`); } }
      : { icon: 'arrow-counterclockwise', label: 'Take it again', onClick: () => { r.active = true; leave(`${r.name} is back in your list`); } },
    { icon: 'trash3', label: 'Delete', tone: 'danger', onClick: () => setSheet('delete') },
  ];
  const close = () => setSheet(null), two = twoWeeks(r);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={r.name} sub={r.dose} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />
      {menu && <MMenu items={menuItems} onClose={() => setMenu(false)} />}
      <div className="scroll">
        <Dial size={220} value={supply} max={total} tone={supply === 0 ? 'late' : low ? 'watch' : 'done'} label={`${supply} of ${total} ${unit} left${low && supply ? ', running low' : ''}`}>
          <span className="n">{supply}</span><span className="s">of {total} {unit} left</span>{low && supply > 0 && <span className="s warn">Running low</span>}
        </Dial>
        <div className="gap-l" />
        <Slab>
          <MRow icon="clock" title={r.freq} sub={r.active && !r.refills ? `No refills left, ask ${r.by}` : `${r.by}, ${countOf(r.refills, 'refill')} left`} tone={r.active && !r.refills ? 'warn' : ''} />
          {r.active && <MRow icon="alarm" title="Reminders" sub={on.length ? on.map(x => fmtTime(x.time)).join(', ') : 'None set'} onClick={() => setSheet('reminders')} />}
          {r.active && <MRow icon="bell" title="Refill alert" sub={`When ${refillAt} ${unit} are left`} onClick={() => edit('threshold', refillAt)} />}
          {gen && <MRow icon="tag" title={`Save ${Math.round((1 - gen.price / (MED_PRICES[r.id] || 120)) * 100)}% with a generic`} sub={gen.name} onClick={() => setSheet('substitution')} />}
          {two ? <MRow icon="graph-up" title="Taken" sub="Last 14 days" value={`${two.taken} of ${two.total}`} onClick={() => setSheet('taken')} /> : !r.active && <MRow icon="graph-up" title="Taken" value={`${r.adherence}%`} />}
        </Slab>
      </div>
      {r.active && <Foot><div className="btns"><MButton variant={low ? 'secondary' : 'primary'} onClick={() => setSheet('dose')}>Log a dose</MButton><MButton variant={low ? 'primary' : 'secondary'} onClick={order}>Order refill</MButton></div></Foot>}

      {sheet === 'delete' && <ConfirmSheet title={`Delete ${r.name}?`} sub="Its count and reminders go too. To stop taking it, mark it as finished." confirmLabel="Delete" onClose={close} onConfirm={() => { RX.splice(RX.indexOf(r), 1); leave(`${r.name} deleted`, 'trash3'); }} />}
      {sheet === 'dose' && <MedConfirmSheet nav={nav} rx={r} kind="dose" scheduledAt={r.freq} onConfirm={logDose} onClose={close} />}
      {sheet === 'substitution' && <MedConfirmSheet nav={nav} rx={r} kind="substitution" onConfirm={() => nav.push('refillCart', { add: r.id, generic: true })} onClose={close} />}
      {sheet === 'taken' && (
        <BottomSheet title="Taken, last 14 days" sub={two.missed ? `${two.taken} of ${two.total} doses, ${two.missed} missed` : `All ${two.total} doses`} onClose={close} foot={<MButton variant="quiet" block onClick={close}>Close</MButton>}>
          {[['5 to 11 June', 7], ['29 May to 4 June', 0]].map(([week, from]) => { const days = two.days.slice(from, from + 7), gone = days.map((d, i) => d < 1 && `${d > 0 ? `${Math.round((1 - d) * two.perDay)} of ${two.perDay} ` : ''}on ${doseDay(from + i)}`).filter(Boolean), said = gone.length ? `Missed ${gone.join(', ')}` : 'All taken'; return (
            <React.Fragment key={week}>
              <SectionLabel>{week}</SectionLabel>
              <Beads values={days} labels={WEEK_OF} label={`${week}. ${said}`} />
              <p className="small muted gap-t" aria-hidden="true">{said}</p>
            </React.Fragment>
          ); })}
        </BottomSheet>
      )}
      {sheet === 'reminders' && <ReminderSheet list={rem} setList={setRem} onClose={close} />}
      {sheet === 'supply' && (
        <BottomSheet title="How many are left?" onClose={close} foot={<MButton block onClick={() => { setLeft(draft); close(); nav.toast(`Count set to ${draft}`); }}>Save</MButton>}>
          <div className="center"><Stepper label={unit} value={draft} max={Math.max(total, 500)} onChange={setDraft} /></div>
        </BottomSheet>
      )}
      {sheet === 'threshold' && (
        <BottomSheet title="Tell me when this many are left" onClose={close} foot={<MButton block onClick={() => { r.refillAt = draft; setRefillAt(draft); close(); nav.toast(`Alert set at ${draft} ${unit}`, 'bell'); }}>Save</MButton>}>
          <div className="center"><Stepper label={unit} value={draft} max={total} onChange={setDraft} /></div>
        </BottomSheet>
      )}
    </>
  );
}

// ── Add a medicine: which, how strong, when, how much ─────────────────
const FORM_COMMON = ['tablet', 'capsule', 'syrup', 'drops', 'inhaler', 'injection'];
const STRENGTH_EG = { tablet: '500 mg', capsule: '20 mg', syrup: '5 mg/5 mL', suspension: '250 mg/5 mL', drops: '0.005%', inhaler: '90 mcg/puff', nebulizer: '2.5 mg/3 mL', injection: '20 units', iv: '100 mg', cream: '1%', ointment: '2%', gel: '1%', patch: '5%', sublingual: '0.4 mg', nasal: '50 mcg/spray', lozenge: '2 mg', suppository: '10 mg' };
const TIMES_OF_DAY = [['morning', 'Morning', 'sunrise'], ['midday', 'Midday', 'sun'], ['evening', 'Evening', 'sunset'], ['night', 'Night', 'moon']];
const FOOD = [{ value: 'any', label: 'Any time' }, { value: 'before', label: 'Before' }, { value: 'with', label: 'With' }, { value: 'after', label: 'After' }];
const FOOD_WORDS = { any: 'With or without food', before: 'Before food', with: 'With food', after: 'After food' };
const dayWords = (iso) => (iso ? new Date(`${iso}T00:00`).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' }) : 'no date yet');
const formKey = (t, type, pick) => ({ obj: t.img.replace(/^.*\/|\.webp$/g, ''), label: t.label, on: type === t.id, onClick: () => pick(t.id) });

// Every form, by how the medicine is taken
function FormSheet({ type, onPick, onClose }) {
  const [query, setQuery] = useState(''), { DOSAGE_FORMS, MED_TYPES } = window.DB, q = query.trim().toLowerCase();
  const hits = MED_TYPES.filter(t => t.label.toLowerCase().includes(q) || t.id.includes(q));
  return (
    <BottomSheet title="All forms" onClose={onClose} foot={<MButton variant="quiet" block onClick={onClose}>Close</MButton>}>
      <MSearch placeholder="Patch, spray, drip" ariaLabel="Search all forms" value={query} onChange={e => setQuery(e.target.value)} />
      {!q ? DOSAGE_FORMS.map(g => <React.Fragment key={g.group}><SectionLabel>{g.sub}</SectionLabel><Keys cols={3} items={g.items.map(t => formKey(t, type, onPick))} /></React.Fragment>)
        : hits.length ? <><div className="gap-l" /><Keys cols={3} items={hits.map(t => formKey(t, type, onPick))} /></>
        : <p className="muted gap-t" role="status">Nothing matches {query.trim()}. Try tablet, spray or patch.</p>}
    </BottomSheet>
  );
}

function CourseSheet({ f, set, onClose }) {
  return (
    <BottomSheet title="Food, length and notes" onClose={onClose} foot={<MButton block onClick={onClose}>Done</MButton>}>
      <div className="fields">
        <div className="field"><label>With food</label><MSeg label="With food" options={FOOD} value={f.food} onChange={(food) => set({ food })} /></div>
        <div className="field"><label>How long</label><MSeg label="How long" options={['7 days', '14 days', '30 days', 'Ongoing']} value={f.duration} onChange={(duration) => set({ duration })} /></div>
        <MField label="First day" type="date" value={f.start} onChange={e => set({ start: e.target.value })} />
        <MField label="Notes, if any" placeholder="Such as with a full glass of water" value={f.notes} onChange={e => set({ notes: e.target.value })} />
      </div>
    </BottomSheet>
  );
}

function ScreenRxNew({ nav }) {
  const { MED_TYPES, supplyUnit, USER, ALLERGY_GROUPS } = window.DB, page = useRef(null);
  const [step, setStep] = useState(0), [err, setErr] = useState({}), [sheet, setSheet] = useState(null);
  // One record for all steps, so going back and forth keeps every answer. The form is an explicit pick, never a silent default
  const [f, setF] = useState({ name: '', type: null, strength: '', salt: '', by: '', schedule: 'slots', slots: [], every: 6, unit: 'hours', food: 'any', duration: 'Ongoing', start: '2026-06-12', notes: '', qty: 30, refillAt: 7 });
  const set = (patch) => { setF(x => ({ ...x, ...patch })); setErr(x => ({ ...x, ...Object.fromEntries(Object.keys(patch).map(k => [k, null])) })); };
  const field = (key) => ({ value: f[key], error: err[key], onChange: e => set({ [key]: e.target.value }) });
  const name = f.name.trim(), form = MED_TYPES.find(t => t.id === f.type), unit = supplyUnit(f.type || 'tablet'), eg = STRENGTH_EG[f.type] || '500 mg';
  const forms = MED_TYPES.filter(t => FORM_COMMON.includes(t.id)).sort((a, b) => FORM_COMMON.indexOf(a.id) - FORM_COMMON.indexOf(b.id));
  if (form && !forms.includes(form)) forms.push(form);
  const times = TIMES_OF_DAY.filter(([id]) => f.slots.includes(id)).map(([, label]) => label), maxEvery = f.unit === 'hours' ? 24 : 120;
  const freq = f.schedule === 'prn' ? 'As needed' : f.schedule === 'interval' ? `Every ${f.every} ${f.unit}` : times.map((t, i) => (i ? t.toLowerCase() : t)).join(', ') || 'Not set';
  // Only names can be compared here, as on the clinic side
  const typed = `${f.name} ${f.salt}`.toLowerCase(), clash = USER.allergies.find(a => typed.includes(a.toLowerCase()) || (ALLERGY_GROUPS[a.toLowerCase()] || /$^/).test(typed));
  const pickForm = (type) => { set({ type }); setSheet(null); };

  useEffect(() => { if (page.current) page.current.scrollTop = 0; }, [step]);
  // Only marks what is missing. It never clears an answer
  const validate = () => {
    const e = {};
    if (step === 0 && !name) e.name = 'Enter the medicine name';
    if (step === 0 && !f.type) e.type = 'Pick a form';
    if (step === 1 && !/\d.*[^\d\s.,/]/.test(f.strength)) e.strength = `Enter number and unit, such as ${eg}`;
    if (step === 2 && f.schedule === 'slots' && !times.length) e.slots = 'Pick at least one time of day';
    setErr(e);
    return !Object.keys(e).length;
  };
  const next = () => {
    if (!validate()) { setTimeout(() => scrollToPart(page.current && page.current.querySelector('[role="alert"]')), 0); return; }
    if (step < 3) setStep(step + 1); else { nav.pop(); nav.toast(`Demo only, ${name} is not saved`, 'info-circle'); }
  };
  const back = () => (step > 0 ? setStep(step - 1) : nav.pop());

  return (
    <>
      <MHeader leading={<MBack onClick={back} />} title={step ? name : 'Add a medicine'} sub={step ? form.label : undefined} trailing={step > 0 && <MIconBtn icon="x-lg" ariaLabel="Cancel" onClick={() => nav.pop()} />} />
      <div className="scroll" ref={page}>
        <Steps n={4} at={step} />
        {clash && step !== 2 && <><MBanner tone="warn" role="alert" title={`You are allergic to ${clash.toLowerCase()}`}>Ask your doctor or pharmacist before you take this.</MBanner><div className="gap-l" /></>}

        {step === 0 && <>
          <MField label="Name on the pack" placeholder="Such as Paracetamol" {...field('name')} />
          <SectionLabel>What form is it?</SectionLabel>
          <Keys items={[...forms.map(t => formKey(t, f.type, pickForm)), { icon: 'three-dots', label: 'More', aria: `All ${MED_TYPES.length} forms`, onClick: () => setSheet('forms') }]} />
          {err.type && <p className="small bad strong gap-t" role="alert">{err.type}</p>}
        </>}

        {step === 1 && <div className="fields">
          <MField label="Strength" placeholder={`Such as ${eg}`} help="The number and the unit, exactly as on the pack" {...field('strength')} />
          <MField label="Active ingredient, if you know it" placeholder="Such as Acetaminophen" help="We check it against your allergies" {...field('salt')} />
          <MField label="Prescribed by, if anyone" placeholder="Doctor’s name" {...field('by')} />
        </div>}

        {step === 2 && <>
          <MSeg label="How often" options={[{ value: 'slots', label: 'Times of day' }, { value: 'interval', label: 'By the clock' }, { value: 'prn', label: 'As needed' }]} value={f.schedule} onChange={(schedule) => set({ schedule })} />
          <div className="gap-l" />
          {f.schedule === 'slots' && <>
            <Keys items={TIMES_OF_DAY.map(([id, label, icon]) => ({ icon, label, on: f.slots.includes(id), onClick: () => set({ slots: f.slots.includes(id) ? f.slots.filter(x => x !== id) : [...f.slots, id] }) }))} />
            {err.slots && <p className="small bad strong gap-t" role="alert">{err.slots}</p>}
          </>}
          {f.schedule === 'interval' && <div className="stack">
            <div className="spread"><span className="strong">Every</span><Stepper label={f.unit} value={f.every} min={1} max={maxEvery} onChange={(every) => set({ every })} /></div>
            <MSeg label="Unit" options={[{ value: 'hours', label: 'Hours' }, { value: 'minutes', label: 'Minutes' }]} value={f.unit} onChange={(u) => set({ unit: u, every: Math.min(f.every, u === 'hours' ? 24 : 120) })} />
            <p className="small muted">Day and night, every {f.every} {f.unit}.</p>
          </div>}
          {f.schedule === 'prn' && <p className="muted">No fixed times. Log each dose when you take it. We still count what is left.</p>}
          <div className="gap-l" />
          <Slab><MRow title={FOOD_WORDS[f.food]} sub={`${f.duration}, from ${dayWords(f.start)}`} onClick={() => setSheet('course')} /></Slab>
        </>}

        {step === 3 && <>
          <Slab>
            <MRow title="You have" sub={unit} end={<Stepper label={unit} value={f.qty} max={999} onChange={(qty) => set({ qty, refillAt: Math.min(f.refillAt, qty) })} />} />
            <MRow title="Remind me at" sub={`${unit} left`} end={<Stepper label={`${unit} left`} value={f.refillAt} max={f.qty} onChange={(refillAt) => set({ refillAt })} />} />
          </Slab>
          <SectionLabel action="Edit" onAction={() => setStep(0)}>Is this right?</SectionLabel>
          <KV rows={[
            ['Medicine', name], ['Strength', `${f.strength.trim()}, ${form.label.toLowerCase()}`],
            f.salt.trim() && ['Ingredient', f.salt.trim()], f.by.trim() && ['Prescribed by', f.by.trim()],
            ['When', freq], f.schedule === 'slots' && ['Reminders', REMINDERS.filter(([label]) => times.includes(label)).map(([, at]) => fmtTime(at)).join(', ')], ['Food', FOOD_WORDS[f.food]], ['Length', `${f.duration}, from ${dayWords(f.start)}`], f.notes.trim() && ['Notes', f.notes.trim()],
          ]} />
        </>}
      </div>
      <Foot><MButton block onClick={next}>{step < 3 ? 'Next' : 'Add medicine'}</MButton></Foot>
      {sheet === 'forms' && <FormSheet type={f.type} onPick={pickForm} onClose={() => setSheet(null)} />}
      {sheet === 'course' && <CourseSheet f={f} set={set} onClose={() => setSheet(null)} />}
    </>
  );
}

// ── Meal plans live in our partner app. Opening it hands over health details, so it asks every time ──
function ScreenDietSheet({ nav }) {
  const { USER, RX } = window.DB, [ok, setOk] = useState(false), meds = RX.filter(r => r.active).map(r => r.name);
  const open = () => {
    if (!ok) return;
    if (window.NetSim.offline) { nav.toast('You are offline. Nothing was shared', 'cloud-slash'); return; }
    nav.pop(); nav.toast('Opening MyFoodCraving', 'box-arrow-up-right');
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Meal plan" />
      <div className="scroll">
        <h2 className="say">Share your health details with MyFoodCraving?</h2>
        <p className="muted">Our partner app, free, already linked.</p>
        <SectionLabel>It will receive</SectionLabel>
        <Slab>
          <MRow icon="heart-pulse" title={countOf(USER.conditions.length, 'condition')} sub={USER.conditions.join(', ')} />
          <MRow icon="pill" title={countOf(meds.length, 'medicine')} sub={meds.join(', ')} />
        </Slab>
        <div className="gap-m" />
        {USER.allergies.length > 0 && <MBanner tone="warn">Your allergies are not on this list. Tell MyFoodCraving about them yourself.</MBanner>}
        <div className="gap-m" />
        <MCheck on={ok} onChange={setOk} label="Share these with MyFoodCraving" note="So its meal plans match" />
      </div>
      <Foot>
        <MButton block disabled={!ok} onClick={open}>Share and open</MButton>
        <MButton variant="quiet" block onClick={() => nav.pop()}>Not now</MButton>
      </Foot>
    </>
  );
}

Object.assign(window, { ScreenRx, ScreenRxNew, ScreenRxDetail, ScreenDietSheet, supplyLow, supplyWords });

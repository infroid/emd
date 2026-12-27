// screens_meds.jsx — prescriptions list, medication detail, diet hand-off sheet.

const { useState, useEffect, useRef } = React;

const supplyLow = (r) => r.left <= (r.refillAt || 1);
const supplyWords = (r) => (r.left === 0 ? 'None left' : `${r.left} ${r.left === 1 ? window.DB.supplyUnit(r.type).replace(/s$/, '') : window.DB.supplyUnit(r.type)} left`);

function ScreenRx({ nav }) {
  const { RX, medTypeImg } = window.DB, [past, setPast] = useState(false);
  const active = RX.filter(r => r.active), done = RX.filter(r => !r.active);
  const low = active.filter(supplyLow).sort((a, b) => a.left - b.left), steady = active.filter(r => !supplyLow(r));
  const row = (r, sub, tone) => <MRow key={r.id} pic={medTypeImg(r.type).replace(/^.*\/|\.webp$/g, '')} title={`${r.name} ${r.dose}`} sub={sub} tone={tone} onClick={() => nav.push('rxDetail', { id: r.id })} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Medicines" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add a medicine" onClick={() => nav.push('rxNew')} />} />
      <div className="scroll">
        {low.length > 0 && <>
          <SectionLabel action="Pharmacy" onAction={() => nav.push('pharmacy')}>Running low</SectionLabel>
          <Slab>{low.map(r => row(r, supplyWords(r), 'warn'))}<MButton block onClick={() => nav.push('refillCart')}>Order refills</MButton></Slab>
        </>}
        <SectionLabel action="Past" onAction={() => setPast(true)}>Taking now</SectionLabel>
        <Slab>{steady.map(r => row(r, r.freq))}</Slab>
        <SectionLabel>94% taken this week</SectionLabel>
        <Beads values={[1, 1, .5, 1, 1, 1, 2 / 7]} labels={['F', 'S', 'S', 'M', 'T', 'W', 'T']} label="Doses taken each day: five full days, one part, today in progress" />
      </div>
      {past && <BottomSheet title="Past medicines" onClose={() => setPast(false)} foot={<MButton variant="quiet" block onClick={() => setPast(false)}>Close</MButton>}>{done.map(r => row(r, r.by))}</BottomSheet>}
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
const REMINDERS = [['Morning', '08:00'], ['Midday', '13:00'], ['Evening', '16:00'], ['Night', '21:00']];

// The reminders of one medicine: switch one on, tap it to change its time and days
function ReminderSheet({ list, setList, onClose }) {
  const [edit, setEdit] = useState(null), r = list.find(x => x.id === edit);
  const upd = (id, patch) => setList(rs => rs.map(x => (x.id === id ? { ...x, ...patch } : x)));
  const add = () => { const id = `c${Date.now()}`; setList(rs => [...rs, { id, label: 'Reminder', time: '12:00', on: true, custom: true, days: EVERY_DAY }]); setEdit(id); };
  if (r) {
    return (
      <BottomSheet title={r.label} onClose={() => setEdit(null)} foot={<div className="stack s"><MButton block onClick={() => { upd(r.id, { on: r.days.some(Boolean) }); setEdit(null); }}>Done</MButton>{r.custom && <MButton variant="quiet" red block onClick={() => { setList(rs => rs.filter(x => x.id !== r.id)); setEdit(null); }}>Remove</MButton>}</div>}>
        <div className="fields">
          {r.custom && <MField label="Name" value={r.label} onChange={e => upd(r.id, { label: e.target.value })} />}
          <MField label="Time" type="time" value={r.time} onChange={e => upd(r.id, { time: e.target.value })} />
          <div className="week" role="group" aria-label="Repeat on">{DOW.map((d, i) => <button key={i} type="button" className="pill" aria-pressed={r.days[i]} aria-label={DOW_FULL[i]} onClick={() => upd(r.id, { days: r.days.map((x, j) => (j === i ? !x : x)) })}>{d}</button>)}</div>
        </div>
      </BottomSheet>
    );
  }
  return (
    <BottomSheet title="Reminders" onClose={onClose} foot={<MButton block onClick={onClose}>Done</MButton>}>
      {list.map(x => (
        <div className="pair" key={x.id}>
          <MRow title={x.label} sub={`${fmtTime(x.time)}${x.on ? `, ${daysSummary(x.days).toLowerCase()}` : ''}`} chev={false} onClick={() => setEdit(x.id)} />
          <MSwitch label={`${x.label} reminder`} on={x.on} onChange={(on) => upd(x.id, { on })} />
        </div>
      ))}
      <MButton variant="quiet" icon="plus-lg" onClick={add}>Add a time</MButton>
    </BottomSheet>
  );
}

function ScreenRxDetail({ nav, params }) {
  const { RX, GENERICS, MED_PRICES, supplyUnit } = window.DB, r = RX.find(x => x.id === params.id) || RX[0];
  const unit = supplyUnit(r.type), total = r.qty || Math.max(r.left, 30), gen = r.active && (GENERICS || {})[r.id];
  const [supply, setSupply] = useState(r.left), [refillAt, setRefillAt] = useState(r.refillAt || Math.max(1, Math.round(total * .2)));
  const [rem, setRem] = useState(() => REMINDERS.map(([label, time]) => ({ id: label, label, time, on: false, days: EVERY_DAY })));
  const [menu, setMenu] = useState(false), [sheet, setSheet] = useState(null), [draft, setDraft] = useState(supply);
  const low = supply <= refillAt, on = rem.filter(x => x.on);
  const setLeft = (n) => { r.left = n; setSupply(n); };
  const logDose = () => { const n = Math.max(0, supply - 1); setLeft(n); nav.toast(n ? `Dose saved, ${n} ${unit} left` : 'Dose saved. That was the last one'); };
  const edit = (which, value) => { setDraft(value); setSheet(which); };
  const order = () => (window.NetSim.offline ? nav.toast('You are offline. Nothing was ordered', 'cloud-slash') : nav.push('refillCart', { add: r.id }));
  const leave = (msg, icon) => { nav.pop(); nav.toast(msg, icon); };
  const menuItems = [
    { icon: 'box-seam', label: 'Correct the count', onClick: () => edit('supply', supply) },
    { icon: 'check2-circle', label: 'Mark as finished', onClick: () => { r.active = false; leave(`${r.name} moved to past medicines`); } },
    { icon: 'trash3', label: 'Delete', tone: 'danger', onClick: () => { RX.splice(RX.indexOf(r), 1); leave(`${r.name} deleted`, 'trash3'); } },
  ];
  const close = () => setSheet(null);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={r.name} sub={r.dose} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />
      {menu && <MMenu items={menuItems} onClose={() => setMenu(false)} />}
      <div className="scroll">
        <Dial size={220} value={supply} max={total} tone={supply === 0 ? 'late' : low ? 'watch' : 'done'} label={`${supply} of ${total} ${unit} left`}>
          <span className="n">{supply}</span><span className="s">of {total} {unit} left</span>
        </Dial>
        <div className="gap-l" />
        <Slab>
          <MRow icon="clock" title={r.freq} sub={`${r.by}, ${r.refills} refills left`} />
          {r.active && <MRow icon="alarm" title="Reminders" sub={on.length ? on.map(x => fmtTime(x.time)).join(', ') : 'None set'} onClick={() => setSheet('reminders')} />}
          {r.active && <MRow icon="bell" title="Refill alert" sub={`When ${refillAt} ${unit} are left`} onClick={() => edit('threshold', refillAt)} />}
          {gen && <MRow icon="tag" title={`Save ${Math.round((1 - gen.price / (MED_PRICES[r.id] || 120)) * 100)}% with a generic`} sub={gen.name} onClick={() => setSheet('substitution')} />}
          <MRow icon="graph-up" title="Taken, last 14 days" value={`${r.adherence}%`} />
        </Slab>
      </div>
      {r.active && <Foot><div className="btns"><MButton variant={low ? 'secondary' : 'primary'} onClick={() => setSheet('dose')} disabled={!supply}>Log a dose</MButton><MButton variant={low ? 'primary' : 'secondary'} onClick={order}>Order refill</MButton></div></Foot>}

      {sheet === 'dose' && <MedConfirmSheet nav={nav} rx={r} kind="dose" scheduledAt={r.freq} onConfirm={logDose} onClose={close} />}
      {sheet === 'substitution' && <MedConfirmSheet nav={nav} rx={r} kind="substitution" onConfirm={() => nav.push('refillCart', { add: r.id, generic: true })} onClose={close} />}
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


function ScreenRxNew({ nav }) {
  const { DOSAGE_FORMS, MED_TYPES, supplyUnit, medTypeImg } = window.DB;
  const [step, setStep] = useState(0);
  // One state per field — values survive back/forward navigation between steps,
  // and validation only marks what's missing (it never clears anything).
  const [name, setName] = useState('');
  const [type, setType] = useState(null); // an explicit pick, never a silent default
  const [salt, setSalt] = useState('');
  const [strength, setStrength] = useState('');
  const [by, setBy] = useState('');
  const [schedule, setSchedule] = useState('slots');
  const [slots, setSlots] = useState({ morning: false, midday: false, evening: false, night: false });
  const [everyN, setEveryN] = useState(6);
  const [everyUnit, setEveryUnit] = useState('hours');
  const [food, setFood] = useState('any');
  const [duration, setDuration] = useState('Ongoing');
  const [startDate, setStartDate] = useState('2026-06-28');
  const [notes, setNotes] = useState('');
  const [qty, setQty] = useState(30);
  const [refillAt, setRefillAt] = useState(7);
  const [err, setErr] = useState({});
  const [browse, setBrowse] = useState(false);
  const [query, setQuery] = useState('');
  const clearErr = (k) => setErr(x => (x[k] ? { ...x, [k]: null } : x));
  const unit = supplyUnit(type || 'tablet');
  const toggleSlot = (k) => { clearErr('slots'); setSlots(s => ({ ...s, [k]: !s[k] })); };
  const SLOTS = [
    { id: 'morning', label: 'Morning', img: 'assets/obj/sunrise.webp' },
    { id: 'midday',  label: 'Midday',  img: 'assets/obj/sun.webp' },
    { id: 'evening', label: 'Evening', img: 'assets/obj/sunset.webp' },
    { id: 'night',   label: 'Night',   img: 'assets/obj/moon.webp' },
  ];
  const maxN = everyUnit === 'hours' ? 24 : 120;
  const STEPS = ['Medicine', 'Details', 'Schedule', 'Supply & review'];
  // A small set of common forms up front; every other form is reachable
  // through the searchable browse sheet (all DOSAGE_FORMS groups).
  const COMMON_IDS = ['tablet', 'capsule', 'syrup', 'drops', 'inhaler', 'injection'];
  const commonForms = COMMON_IDS.map(id => MED_TYPES.find(t => t.id === id)).filter(Boolean);
  const pickedUncommon = type && COMMON_IDS.indexOf(type) < 0 ? MED_TYPES.find(t => t.id === type) : null;
  const STRENGTH_EG = { tablet: '500 mg', capsule: '20 mg', syrup: '5 mg/5 mL', suspension: '250 mg/5 mL', drops: '0.005%', inhaler: '90 mcg/puff', nebulizer: '2.5 mg/3 mL', injection: '20 units', iv: '100 mg', cream: '1%', ointment: '2%', gel: '1%', patch: '5%', sublingual: '0.4 mg', nasal: '50 mcg/spray', lozenge: '2 mg', suppository: '10 mg' };
  const strengthEg = STRENGTH_EG[type] || '500 mg';
  const formLabel = (MED_TYPES.find(t => t.id === type) || {}).label || 'Not picked';
  const freqLabel = schedule === 'prn' ? 'As needed' : schedule === 'interval' ? `Every ${everyN} ${everyUnit}` : (Object.values(slots).some(Boolean) ? SLOTS.filter(s => slots[s.id]).map(s => s.label).join(', ') : 'Not set');
  const validate = () => {
    const e = {};
    if (step === 0) {
      if (!name.trim()) e.name = 'Enter the medicine name';
      if (!type) e.type = 'Pick a form — or search all forms below';
    }
    if (step === 1 && !strength.trim()) e.strength = `Enter the strength with a unit — e.g. ${strengthEg}`;
    if (step === 2 && schedule === 'slots' && !Object.values(slots).some(Boolean)) e.slots = 'Pick at least one time of day';
    setErr(e);
    return !Object.keys(e).some(k => e[k]);
  };
  const page = useRef(null);
  useEffect(() => { if (page.current) page.current.scrollTop = 0; }, [step]);
  const showErr = () => setTimeout(() => scrollToPart(page.current && page.current.querySelector('[role="alert"]')), 0);
  const next = () => { if (!validate()) { showErr(); return; } if (step < 3) { setStep(step + 1); } else { nav.pop(); nav.toast(`${name.trim()} added`, 'check-circle'); } };
  const back = () => { if (step > 0) setStep(step - 1); else nav.pop(); };
  const pickForm = (id) => { setType(id); clearErr('type'); setBrowse(false); };
  const formTile = (t) => (
    <button key={t.id} className={`dform ${type === t.id ? 'on' : ''}`} onClick={() => pickForm(t.id)} aria-pressed={type === t.id}>
      <img src={t.img} alt="" />
      <span>{t.label}</span>
    </button>
  );
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={back} />} title="Add medication" trailing={<button onClick={() => nav.pop()} style={{ border: 0, background: 'transparent', color: 'var(--action-text)', fontWeight: 700, fontSize: 13, cursor: 'pointer', fontFamily: 'var(--font-body)', minHeight: 44, padding: '0 2px' }}>Cancel</button>} />
      <div className="scroll" ref={page}>
        <div style={{ marginBottom: 14 }}>
          <div style={{ display: 'flex', justifyContent: 'center' }}><StepDots n={4} i={step} /></div>
          <p className="eyebrow" style={{ margin: '10px 0 0', textAlign: 'center' }}>{STEPS[step]} · {step + 1} of 4</p>
        </div>

        {step === 0 && (<React.Fragment>
        <MField label="Medicine name" placeholder="e.g. Paracetamol" value={name} error={err.name} onChange={e => { setName(e.target.value); clearErr('name'); }} />

        <div className="spacer-16" />
        <SectionLabel>Form</SectionLabel>
        <div className="dform-row">
          {commonForms.map(formTile)}
          {pickedUncommon && formTile(pickedUncommon)}
        </div>
        {err.type && <p role="alert" style={{ fontSize: 12, color: 'var(--accent-text)', fontWeight: 600, margin: '8px 2px 0' }}><I name="exclamation-circle" style={{ marginRight: 5 }} />{err.type}</p>}
        <div className="spacer-12" />
        <button className="disclose-btn" onClick={() => { setQuery(''); setBrowse(true); }}>
          <I name="search" /> Search all forms
          <span className="end">{MED_TYPES.length} forms <I name="chevron-right" /></span>
        </button>
        </React.Fragment>)}

        {step === 1 && (<React.Fragment>
        <div className="viewing" style={{ margin: '0 0 14px' }}>
          <img src={medTypeImg(type || 'tablet')} alt="" style={{ width: 32, height: 32, objectFit: 'contain', flexShrink: 0 }} />
          <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, margin: 0, color: 'var(--fg-1)', minWidth: 0, lineHeight: 1.3, overflowWrap: 'anywhere' }}>{name.trim()} <span style={{ whiteSpace: 'nowrap', color: 'var(--fg-muted)', fontWeight: 500, fontSize: 12.5 }}>· {formLabel}</span></p>
        </div>
        <SectionLabel>Strength</SectionLabel>
        <MField label={`Strength per ${unit.replace(/ches$/, 'ch').replace(/s$/, '')}`} placeholder={`e.g. ${strengthEg}`} help="Number + unit, exactly as printed on the pack" error={err.strength} value={strength} onChange={e => { setStrength(e.target.value); clearErr('strength'); }} />

        <div className="spacer-16" />
        <SectionLabel>About this medicine</SectionLabel>
        <div className="stack-12">
          <MField label="Generic / salt name (optional)" placeholder="e.g. Acetaminophen" help="The active ingredient — helps catch interactions" value={salt} onChange={e => setSalt(e.target.value)} />
          <MField label="Prescribed by (optional)" placeholder="Dr. Rina Desai" value={by} onChange={e => setBy(e.target.value)} />
        </div>
        </React.Fragment>)}

        {step === 2 && (<React.Fragment>
        <SectionLabel>Frequency</SectionLabel>
        <MSeg options={[{ value: 'slots', label: 'Times of day' }, { value: 'interval', label: 'Every X' }, { value: 'prn', label: 'As needed' }]} value={schedule} onChange={setSchedule} />
        <div className="spacer-12" />
        {schedule === 'slots' && (
          <React.Fragment>
            <div className="timeslot-grid">
              {SLOTS.map(s => (
                <button key={s.id} className={`timeslot ${slots[s.id] ? 'on' : ''}`} onClick={() => toggleSlot(s.id)} aria-pressed={slots[s.id]}>
                  <span className="tick"><I name="check-lg" /></span>
                  <img src={s.img} alt="" />
                  <span className="tlabel">{s.label}</span>
                </button>
              ))}
            </div>
            <p className="muted" role={err.slots ? 'alert' : undefined} style={{ fontSize: 12, margin: '10px 2px 0', lineHeight: 1.5, color: err.slots ? 'var(--accent-text)' : undefined, fontWeight: err.slots ? 600 : undefined }}>
              {Object.values(slots).some(Boolean)
                ? `Reminders at ${SLOTS.filter(s => slots[s.id]).map(s => s.label.toLowerCase()).join(', ')}.`
                : err.slots || 'Tap the times you take this dose.'}
            </p>
          </React.Fragment>
        )}
        {schedule === 'interval' && (
          <div className="m-field">
            <label>Repeat every</label>
            <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
              <div className="num-step">
                <button type="button" onClick={() => setEveryN(n => Math.max(1, n - 1))} disabled={everyN <= 1} aria-label="Fewer">−</button>
                <span className="val">{everyN}</span>
                <button type="button" onClick={() => setEveryN(n => Math.min(maxN, n + 1))} disabled={everyN >= maxN} aria-label="More">+</button>
              </div>
              <div style={{ flex: 1 }}>
                <MSeg options={[{ value: 'hours', label: 'Hours' }, { value: 'minutes', label: 'Minutes' }]} value={everyUnit} onChange={(v) => { setEveryUnit(v); setEveryN(n => Math.min(n, v === 'hours' ? 24 : 120)); }} />
              </div>
            </div>
            <span className="help">Round-the-clock dosing — e.g. every {everyN} {everyUnit}.</span>
          </div>
        )}
        {schedule === 'prn' && (
          <MBanner tone="info" title="As needed (PRN)">No fixed schedule — log each dose when you take it. We'll still track your supply and refills.</MBanner>
        )}

        <div className="spacer-16" />
        <SectionLabel>Timing details</SectionLabel>
        <div className="stack-12">
          <div className="m-field">
            <label>Food &amp; timing</label>
            <MSeg options={[{ value: 'any', label: 'Anytime' }, { value: 'before', label: 'Before' }, { value: 'with', label: 'With' }, { value: 'after', label: 'After' }]} value={food} onChange={setFood} />
          </div>
          <div className="m-field">
            <label>Course length</label>
            <MSeg options={['7 days', '14 days', '30 days', 'Ongoing']} value={duration} onChange={setDuration} />
          </div>
          <MField label="Start date" type="date" value={startDate} onChange={e => setStartDate(e.target.value)} />
        </div>
        </React.Fragment>)}

        {step === 3 && (<React.Fragment>
        <SectionLabel>Supply &amp; refills</SectionLabel>
        <div className="stack-12">
          <div className="m-field">
            <label>Quantity in hand</label>
            <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
              <div className="num-step">
                <button type="button" onClick={() => setQty(n => Math.max(0, n - 1))} disabled={qty <= 0} aria-label="Fewer">−</button>
                <span className="val">{qty}</span>
                <button type="button" onClick={() => setQty(n => Math.min(999, n + 1))} disabled={qty >= 999} aria-label="More">+</button>
              </div>
              <span className="muted" style={{ fontSize: 13, fontWeight: 600 }}>{unit}</span>
            </div>
            <span className="help">How much you have right now — we count down each dose so you know when to refill.</span>
          </div>
          <div className="m-field">
            <label>Remind me to refill at</label>
            <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
              <div className="num-step">
                <button type="button" onClick={() => setRefillAt(n => Math.max(0, n - 1))} disabled={refillAt <= 0} aria-label="Fewer">−</button>
                <span className="val">{refillAt}</span>
                <button type="button" onClick={() => setRefillAt(n => Math.min(qty, n + 1))} disabled={refillAt >= qty} aria-label="More">+</button>
              </div>
              <span className="muted" style={{ fontSize: 13, fontWeight: 600 }}>{unit} left</span>
            </div>
            <span className="help">A nudge lands when your supply drops this low.</span>
          </div>
        </div>

        <div className="spacer-16" />
        <SectionLabel>Notes</SectionLabel>
        <MField label="Notes (optional)" placeholder="e.g. take with a full glass of water" value={notes} onChange={e => setNotes(e.target.value)} />

        <div className="spacer-16" />
        <SectionLabel action="Edit" onAction={() => setStep(0)}>Review</SectionLabel>
        <div className="card-soft">
          <div className="kv"><span className="k">Medicine</span><span className="v">{name.trim()}</span></div>
          <div className="kv"><span className="k">Form &amp; strength</span><span className="v">{formLabel} · {strength.trim()}</span></div>
          {salt.trim() && <div className="kv"><span className="k">Salt</span><span className="v">{salt.trim()}</span></div>}
          {by.trim() && <div className="kv"><span className="k">Prescribed by</span><span className="v">{by.trim()}</span></div>}
          <div className="kv"><span className="k">Frequency</span><span className="v">{freqLabel}</span></div>
          <div className="kv"><span className="k">Course</span><span className="v">{duration} · from {startDate}</span></div>
          <div className="kv"><span className="k">Supply</span><span className="v">{qty} {unit} · remind at {refillAt}</span></div>
        </div>
        </React.Fragment>)}

        <div className="spacer-16" />
        <MButton variant="primary" block iconRight={step < 3 ? 'arrow-right' : 'check-lg'} onClick={next}>{step < 3 ? 'Continue' : 'Add medication'}</MButton>
      </div>

      {browse && (() => {
        const q = query.trim().toLowerCase();
        const hits = q ? MED_TYPES.filter(t => t.label.toLowerCase().indexOf(q) >= 0 || t.id.indexOf(q) >= 0) : [];
        return (
          <BottomSheet title="All medicine forms" sub="Search, or browse by how the medicine is taken." onClose={() => setBrowse(false)}>
            <div className="m-field" style={{ marginBottom: 12 }}>
              <input placeholder="Search forms — e.g. patch, spray, drip" value={query} onChange={e => setQuery(e.target.value)} aria-label="Search all forms" />
            </div>
            <div style={{ maxHeight: 360, overflowY: 'auto', margin: '0 -20px', padding: '6px 20px 14px' }}>
              {q ? (
                hits.length ? <div className="dform-row">{hits.map(formTile)}</div>
                : <p className="muted" style={{ fontSize: 13, textAlign: 'center', padding: '18px 0' }}>Nothing matches “{query.trim()}” — try tablet, spray or patch.</p>
              ) : (
                <div className="dform-groups">
                  {DOSAGE_FORMS.map(g => (
                    <div className="dform-group" key={g.group}>
                      <p className="dform-glabel">{g.group}<span>{g.sub}</span></p>
                      <div className="dform-row">{g.items.map(formTile)}</div>
                    </div>
                  ))}
                </div>
              )}
            </div>
          </BottomSheet>
        );
      })()}
    </React.Fragment>
  );
}

function ScreenDietSheet({ nav }) {
  return (
    <React.Fragment>
      <MLargeHead greeting="Diet" title="Nutrition" />
      <div className="scroll" style={{ opacity: 0.45, filter: 'blur(2px)', pointerEvents: 'none' }}>
        <MList>
          <MRow icon="apple" iconTone="green" title="Today's meal plan" sub="1,820 kcal · Mediterranean" />
          <MRow icon="cup-hot" iconTone="amber" title="Recipes" sub="Quick · for diabetes" />
          <MRow icon="basket" iconTone="blue" title="Grocery list" sub="9 items" />
        </MList>
      </div>
      <BottomSheet title="Hand off to MyFoodCraving?" sub="Diet lives in our partner app. We pass your conditions and meds so meal plans match." onClose={() => nav.pop()}>
        <div className="viewing" style={{ margin: '0 0 14px', padding: '11px 14px' }}>
          <img src="assets/mfc-logo.png" alt="MyFoodCraving" style={{ width: 40, height: 40, borderRadius: '50%', objectFit: 'cover', flexShrink: 0 }} />
          <div style={{ flex: 1 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, margin: 0, color: 'var(--fg-1)' }}>MyFoodCraving</p>
            <p style={{ fontSize: 11.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>Free · Will open in app</p>
          </div>
          <MStatus tone="green">Linked</MStatus>
        </div>
        <MButton variant="primary" block iconRight="box-arrow-up-right" onClick={() => { nav.pop(); nav.toast('Opening MyFoodCraving…', 'box-arrow-up-right'); }}>Open MyFoodCraving</MButton>
        <div style={{ height: 8 }} />
        <MButton variant="ghost" block onClick={() => nav.pop()}>Not now</MButton>
      </BottomSheet>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenRx, ScreenRxNew, ScreenRxDetail, ScreenDietSheet });

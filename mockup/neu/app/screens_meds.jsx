// screens_meds.jsx: the medicine list, one medicine, adding a medicine, handing diet details to the partner app.

const { useState, useEffect, useRef } = React;

const supplyLow = (r) => r.left <= (r.refillAt ?? 1);
const medPic = (r) => window.DB.medObj(r.type);   // the object that shows its form
const amountOf = (r, n) => { const u = window.DB.supplyUnit(r.type); return `${n} ${n === 1 ? u.replace(/(ch)es$|s$/, '$1') : u}`; };   // 1 patch, 18 tablets
const supplyWords = (r) => (r.left === 0 ? 'None left' : `${amountOf(r, r.left)} left`);
const amountShort = (r, n) => (/tablet|capsule|patch/.test(r.type) ? `${n}` : amountOf(r, n));   // next to the picture, 18 can only be tablets. A dose, mL, g or drop is named
const leftShort = (r) => (r.left === 0 ? 'None left' : `${amountShort(r, r.left)} left`);

function ScreenRx({ nav }) {
  const { RX, CAT_RECORDS } = window.DB, papers = CAT_RECORDS.rx.length, [past, setPast] = useState(false);
  const { onWay } = window, active = RX.filter(r => r.active), done = RX.filter(r => !r.active);
  const low = active.filter(r => supplyLow(r) && !onWay(r.id)).sort((a, b) => a.left - b.left), shelf = [...low, ...active.filter(r => !low.includes(r))];
  const week = dosesTaken().slice(7), share = (v) => `${Math.round(v * 100)}%`;
  const open = (r) => () => nav.push('rxDetail', { id: r.id });
  const ring = (r) => ({ obj: medPic(r), label: r.name, s: <><span className="muted">{r.dose.replace(/ (gel|patch)$/, '')}</span>{supplyLow(r) && <><br />{onWay(r.id) ? 'On its way' : leftShort(r)}</>}</>, value: r.left, max: r.qty, tone: low.includes(r) ? 'watch' : 'done', onClick: open(r), aria: `${r.name} ${r.dose}, ${r.freq.toLowerCase()}, ${supplyLow(r) ? `running low, ${leftShort(r)}${onWay(r.id) ? ', more on its way' : ''}` : supplyWords(r)}` });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Medicines" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add a medicine" onClick={() => nav.push('rxNew')} />} />
      <div className="scroll">
        <SectionLabel action="Past" onAction={() => setPast(true)}>Now</SectionLabel>
        <Rings items={shelf.map(ring)} />
        {week.length > 0 && <>
          <SectionLabel>7 days, {share(week.reduce((a, b) => a + b, 0) / 7)} taken</SectionLabel>
          <Beads values={week} labels={WEEK_OF} label={`Doses taken each day: ${week.map((v, i) => `${doseDay(7 + i)} ${share(v)}`).join(', ')}`} />
        </>}
      </div>
      <Foot>{low.length ? <div className="btns"><MButton onClick={() => nav.push('refillCart')}>{`Order ${low.length} ${low.length === 1 ? 'refill' : 'refills'}`}</MButton><MIconBtn icon="shop" ariaLabel="Pharmacy" onClick={() => nav.push('pharmacy')} /></div> : <MButton variant="secondary" block icon="shop" onClick={() => nav.push('pharmacy')}>Pharmacy</MButton>}</Foot>
      {past && <BottomSheet title="Past medicines" onClose={() => setPast(false)} foot={<MButton variant="quiet" block onClick={() => setPast(false)}>Close</MButton>}>
        <Keys big items={[...done.map(r => ({ obj: medPic(r), label: r.name, s: r.dose, aria: `${r.name} ${r.dose}, ${r.by}`, onClick: open(r) })),
          { obj: 'report', label: 'Papers', s: papers ? `${papers} saved` : 'None yet', aria: `Papers, ${papers ? `${papers} saved` : 'None yet'}. Prescription history`, onClick: () => nav.push('catDetail', { id: 'rx' }) }]} />
      </BottomSheet>}
    </>
  );
}

// The reminders of a medicine. They start at its own doses of the day, switched on. Every page reads and changes this one list
const remindOn = (x) => x.on && x.days.some(Boolean);   // without a day it is off
function remindersOf(r) {
  if (r.reminders) return r.reminders;
  const { DAY_DOSES, dayPart } = window.DB, two = (n) => String(n).padStart(2, '0'), doses = r.active ? DAY_DOSES.filter(d => d.med === r.id) : [];
  return (r.reminders = REMINDERS.map(([label, time], i) => { const d = doses.find(x => dayPart(x.at) === i); return { id: label, label, time: d ? `${two(Math.floor(d.at / 60))}:${two(d.at % 60)}` : time, on: !!d, days: EVERY_DAY }; }));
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
  if (on.length === 0) return 'No days selected';
  if (on.length === 5 && !days[0] && !days[6]) return 'Weekdays';
  if (on.length === 2 && days[0] && days[6]) return 'Weekends';
  const names = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  return on.map(i => names[i]).join(', ');
};

const EVERY_DAY = [true, true, true, true, true, true, true];
const partPic = (hhmm) => { const h = parseInt(hhmm, 10); return h < 4 ? 'moon' : h < 11 ? 'sunrise' : h < 16 ? 'sun' : h < 19 ? 'sunset' : 'moon'; };
const REMINDERS = [['Morning', '08:00'], ['Midday', '13:00'], ['Evening', '18:00'], ['Night', '21:00']];

// The reminders of one medicine: switch one on, tap it to change its time and days
function ReminderSheet({ list, setList, onClose, onAll }) {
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
    <BottomSheet title="Reminders" onClose={onClose} foot={<div className="stack s"><MButton block onClick={onClose}>Done</MButton><MButton variant="quiet" block onClick={onAll}>All reminders</MButton></div>}>
      {list.map(x => (
        <div className="pair" key={x.id}>
          <MRow pic={partPic(x.time)} title={x.label} sub={`${fmtTime(x.time)}${x.on && !x.days.every(Boolean) ? `, ${daysSummary(x.days).replace('Week', 'week')}` : ''}`} onClick={() => setEdit(x.id)} />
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
// The same 14 days for all medicines together: how much of each day was taken
function dosesTaken() {
  const weeks = window.DB.RX.filter(r => r.active).map(twoWeeks).filter(Boolean), all = weeks.reduce((n, w) => n + w.perDay, 0);
  return all ? Array.from({ length: 14 }, (_, i) => weeks.reduce((n, w) => n + w.days[i] * w.perDay, 0) / all) : [];
}
const doseDay = (i) => new Date(2026, 4, 29 + i).toLocaleDateString('en-GB', { weekday: 'short', day: 'numeric', month: 'long' }).replace(',', '');   // 29 May is the first of the 14 days
function twoWeeks(r) {
  const perDay = r.active && ({ 'Twice daily': 2, 'Three times daily': 3 }[r.freq] || (/^(once|daily)/i.test(r.freq) && 1));
  if (!perDay || !r.adherence) return null;
  const total = 14 * perDay, taken = Math.round(total * r.adherence / 100), days = Array(14).fill(1);
  for (let i = 0; i < total - taken; i++) days[MISSED_ON[(i + r.id) % MISSED_ON.length]] -= 1 / perDay;
  return { total, taken, missed: total - taken, days, perDay };
}

function ScreenRxDetail({ nav, params }) {
  const { RX, GENERICS, MED_PRICES, supplyUnit, dayParts, rxAdmin } = window.DB, [r] = useState(() => RX.find(x => x.id === params.id) || RX[0]);
  const unit = supplyUnit(r.type), pic = medPic(r), total = r.qty || Math.max(r.left, 30), gen = r.active && (GENERICS || {})[r.id];
  const [supply, setSupply] = useState(r.left), [refillAt, setRefillAt] = useState(r.refillAt ?? Math.max(1, Math.round(total * .2)));
  const [, again] = useState(0), rem = remindersOf(r), setRem = (f) => { r.reminders = f(remindersOf(r)); again(n => n + 1); };
  const [menu, setMenu] = useState(false), [sheet, setSheet] = useState(null), [draft, setDraft] = useState(supply);
  const low = supply <= refillAt, on = rem.filter(remindOn);
  const setLeft = (n) => { r.left = n; setSupply(n); };
  const logDose = ({ actual }) => { const n = window.DB.logDose(r, { at: actual }); setSupply(n); nav.toast(n ? `Dose saved, ${amountOf(r, n)} left` : supply ? 'Dose saved. That was the last one' : 'Dose saved. Now correct your count'); };
  const edit = (which, value) => { setDraft(value); setSheet(which); };
  const order = () => (window.NetSim.offline ? nav.toast('You are offline. Nothing was ordered', 'cloud-slash') : nav.push('refillCart', { add: r.id }));
  const leave = (msg, icon) => { nav.pop(); nav.toast(msg, icon); };
  const menuItems = [
    { icon: 'box-seam', label: 'Correct the count', onClick: () => edit('supply', supply) },
    r.active ? { icon: 'check2-circle', label: 'Mark as finished', onClick: () => { r.active = false; leave(`${r.name} moved to past medicines`); } }
      : { icon: 'arrow-counterclockwise', label: 'Take it again', onClick: () => { r.active = true; leave(`${r.name} is back in your list`); } },
    { icon: 'trash3', label: 'Delete', tone: 'danger', onClick: () => setSheet('delete') },
  ];
  const close = () => setSheet(null), two = twoWeeks(r), parts = r.active && dayParts(r), { amount, amountUnit, route } = rxAdmin(r.id), eyes = /both eyes/.test(route), known = amount != null && amountUnit;
  const dose = known ? `${amount} ${amountUnit}${eyes ? ' in each eye' : ''}` : 'Amount not recorded', times = on.map(x => fmtTime(x.time).replace(':00', ''));
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={r.name} sub={r.dose} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />
      {menu && <MMenu items={menuItems} onClose={() => setMenu(false)} />}
      <div className="scroll">
        {r.active ? <Dial size={204} value={supply} max={total} tone={supply === 0 ? 'late' : low ? 'watch' : 'done'} label={`${supply} of ${total} ${unit} left${low && supply ? ', running low' : ''}`}>
          <span className="spread"><Obj name={pic} size={44} /><span className="n">{supply}</span></span><span className="s">of {amountShort(r, total)} left</span>
        </Dial> : <Dial size={204} value={r.adherence} label={`Finished, ${r.adherence}% taken`}>
          <Obj name={pic} size={56} /><span className="t">{r.adherence}%</span><span className="s">taken</span>
        </Dial>}
        {r.active ? low && <p className={`center strong gap-t ${supply ? 'warn' : 'bad'}`}>{supply ? 'Running low' : 'None left'}</p> : <p className="center strong gap-t">Finished</p>}
        {parts ? <>
          {known ? <SectionLabel>{eyes ? 'Both eyes, 1 drop each' : `${amountUnit.replace(/^./, c => c.toUpperCase()).replace(/s?$/, 's')} a day`}</SectionLabel> : <div className="gap-l" />}
          <DoseDay at={known ? parts : parts.map(n => (n ? '?' : 0))} label={`${r.freq}, ${dayWords(parts).toLowerCase()}. ${known ? `${dose} each time` : dose}`} />
          {!known && <p className="small warn center gap-t">{dose}</p>}
        </> : r.active && <><div className="gap-l" /><h2 className="say center">{dose}, {r.freq.charAt(0).toLowerCase() + r.freq.slice(1)}</h2></>}
        {r.active && <><div className="gap-l" /><Rings items={[
          { obj: 'bell', label: 'Reminders', s: times.length > 2 ? `${times.length} on` : times.join(', ') || 'Off', value: on.length ? 1 : 0, max: 1, aria: `Reminders, ${times.length > 2 ? `${times.length} on: ` : ''}${times.join(', ') || 'Off'}`, onClick: () => setSheet('reminders') },
          { obj: 'bag', label: 'Refill alert', s: `At ${amountShort(r, refillAt)}`, value: refillAt && 1, max: 1, aria: `Refill alert, At ${amountOf(r, refillAt)}`, onClick: () => edit('threshold', refillAt) },
          two && { obj: 'calendar', label: 'Taken', s: `${two.taken} of ${two.total}`, value: two.taken, max: two.total, aria: `Taken, ${two.taken} of ${two.total} doses in the last 14 days`, onClick: () => setSheet('taken') },
        ]} /></>}
        <div className={r.active ? 'gap' : 'gap-l'} />
        <Slab>
          <MRow lead={<Avatar name={r.by}>{r.by.replace('Dr. ', '').split(' ').map(w => w[0]).join('')}</Avatar>} title={r.by} sub={r.active ? (r.refills ? `${countOf(r.refills, 'refill')} left` : 'No refills left, ask for more') : 'Prescribed it'} tone={r.active && !r.refills ? 'warn' : ''} />
          {gen && <MRow lead={<Avatar pic="cash" />} title={`Generic, save ${Math.round((1 - gen.price / (MED_PRICES[r.id] || 120)) * 100)}%`} onClick={() => setSheet('substitution')} />}
        </Slab>
      </div>
      {r.active && <Foot><div className="btns"><MButton variant={low ? 'secondary' : 'primary'} onClick={() => setSheet('dose')}>Log a dose</MButton><MButton variant={low ? 'primary' : 'secondary'} onClick={order}>Order refill</MButton></div></Foot>}

      {sheet === 'delete' && <ConfirmSheet title={`Delete ${r.name}?`} sub="Only stopping? Mark it as finished instead." confirmLabel="Delete" onClose={close} onConfirm={() => { RX.splice(RX.indexOf(r), 1); leave(`${r.name} deleted`, 'trash3'); }}>
        <Signs items={[{ obj: pic, t: 'The count is deleted' }, { obj: 'bell', t: 'Reminders stop' }]} /><div className="gap" />
      </ConfirmSheet>}
      {sheet === 'dose' && <MedConfirmSheet nav={nav} rx={r} kind="dose" scheduledAt={r.freq} onConfirm={logDose} onClose={close} />}
      {sheet === 'substitution' && <MedConfirmSheet nav={nav} rx={r} kind="substitution" onConfirm={() => nav.push('refillCart', { add: r.id, generic: true })} onClose={close} />}
      {sheet === 'taken' && (
        <BottomSheet title={`${two.taken} of ${two.total} doses taken`} sub={two.missed ? `Last 14 days, ${two.missed} missed` : 'Last 14 days'} onClose={close} foot={<MButton variant="quiet" block onClick={close}>Close</MButton>}>
          {[['5 to 11 June', 7], ['29 May to 4 June', 0]].map(([week, from]) => { const days = two.days.slice(from, from + 7), gone = days.map((d, i) => d < 1 && `${d > 0 ? `${Math.round((1 - d) * two.perDay)} of ${two.perDay} ` : ''}on ${doseDay(from + i)}`).filter(Boolean), said = gone.length ? `Missed ${gone.join(', ')}` : 'All taken'; return (
            <React.Fragment key={week}>
              <SectionLabel>{week}</SectionLabel>
              <Beads values={days} labels={WEEK_OF} label={`${week}. ${said}`} />
              <p className="small muted gap-t" aria-hidden="true">{said}</p>
            </React.Fragment>
          ); })}
        </BottomSheet>
      )}
      {sheet === 'reminders' && <ReminderSheet list={rem} setList={setRem} onClose={close} onAll={() => { close(); nav.push('reminders'); }} />}
      {sheet === 'supply' && (
        <BottomSheet title="How many are left?" onClose={close} foot={<MButton block onClick={() => { setLeft(draft); close(); nav.toast(`Count set to ${draft}`); }}>Save</MButton>}>
          <CountDial pic={pic} unit={unit} value={draft} total={total} max={Math.max(total, 500)} onChange={setDraft} />
        </BottomSheet>
      )}
      {sheet === 'threshold' && (
        <BottomSheet title="Tell me when this many are left" onClose={close} foot={<MButton block onClick={() => { r.refillAt = draft; setRefillAt(draft); close(); nav.toast(`Alert set at ${amountOf(r, draft)}`, 'bell'); }}>Save</MButton>}>
          <CountDial pic="bell" unit={unit} value={draft} total={total} max={total} onChange={setDraft} />
        </BottomSheet>
      )}
    </>
  );
}
// a count you change, and how much of the pack that is
function CountDial({ pic, unit, value, total, max, onChange }) {
  return <><Dial size={180} value={value} max={total}><Obj name={pic} size={56} /><span className="s">{unit}</span></Dial><div className="gap-l" /><div className="center"><Stepper label={unit} value={value} max={max} onChange={onChange} /></div></>;
}

// ── Add a medicine: which, how strong, when, how much ─────────────────
const FORM_COMMON = ['tablet', 'capsule', 'syrup', 'drops', 'inhaler', 'injection', 'cream', 'patch'];   // with More that is three rows of three
const STRENGTH_EG = { tablet: '500 mg', capsule: '20 mg', syrup: '5 mg/5 mL', suspension: '250 mg/5 mL', drops: '0.005%', inhaler: '90 mcg/puff', nebulizer: '2.5 mg/3 mL', injection: '20 units', iv: '100 mg', cream: '1%', ointment: '2%', gel: '1%', patch: '5%', sublingual: '0.4 mg', nasal: '50 mcg/spray', lozenge: '2 mg', suppository: '10 mg' };
const TIMES_OF_DAY = [['morning', 'Morning', 'sunrise'], ['midday', 'Midday', 'sun'], ['evening', 'Evening', 'sunset'], ['night', 'Night', 'moon']];   // the last one is the object
const FOOD_WORDS = { any: 'With or without food', before: 'Before food', with: 'With food', after: 'After food' };
const shortDay = (iso) => (iso ? new Date(`${iso}T00:00`).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', ...(iso.startsWith('2026') ? {} : { year: 'numeric' }) }) : 'no date yet');
const formKey = (t, type, pick) => ({ obj: t.obj, label: t.label, on: type === t.id, onClick: () => pick(t.id) });
const FORM_HEADS = { Oral: 'Swallowed', Mucosal: 'Nose, eyes, ears and more', 'Topical & transdermal': 'On the skin', 'Respiratory & inhaled': 'Breathed in', 'Injectable & infusion': 'By needle' };

// Every form, by how the medicine is taken
function FormSheet({ type, onPick, onClose }) {
  const [query, setQuery] = useState(''), { DOSAGE_FORMS, MED_TYPES } = window.DB, q = query.trim().toLowerCase();
  const hits = MED_TYPES.filter(t => t.label.toLowerCase().includes(q) || t.id.includes(q));
  return (
    <BottomSheet title="All forms" onClose={onClose} foot={<MButton variant="quiet" block onClick={onClose}>Close</MButton>}>
      <MSearch placeholder="Patch, spray, drip" ariaLabel="Search all forms" value={query} onChange={e => setQuery(e.target.value)} />
      {!q ? DOSAGE_FORMS.map(g => <React.Fragment key={g.group}><SectionLabel>{FORM_HEADS[g.group]}</SectionLabel><Keys big items={g.items.map(t => formKey(t, type, onPick))} /></React.Fragment>)
        : hits.length ? <><div className="gap-l" /><Keys big items={hits.map(t => formKey(t, type, onPick))} /></>
        : <p className="muted gap-t" role="status">Nothing matches {query.trim()}. Try tablet, spray or patch.</p>}
    </BottomSheet>
  );
}

function CourseSheet({ f, set, onClose }) {
  return (
    <BottomSheet title="How long?" onClose={onClose} foot={<MButton block onClick={onClose}>Done</MButton>}>
      <div className="fields">
        <MSeg label="How long" options={['7 days', '14 days', '30 days', 'Ongoing']} value={f.duration} onChange={(duration) => set({ duration })} />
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
  if (form && !forms.includes(form)) forms[forms.length - 1] = form;
  const times = TIMES_OF_DAY.filter(([id]) => f.slots.includes(id)).map(([, label]) => label), pic = form && form.obj, maxEvery = f.unit === 'hours' ? 24 : 120;
  const everyWords = `Every ${f.every} ${f.unit}`, perDay = f.unit === 'hours' && 24 % f.every === 0 ? 24 / f.every : 1;   // the ring in as many pieces as there are doses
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
      <MHeader leading={<MBack onClick={back} />} title={['Add a medicine', 'How strong is it?', 'When do you take it?', 'Is this right?'][step]} sub={step === 2 ? name : undefined} trailing={step > 0 && <MIconBtn icon="x-lg" ariaLabel="Cancel" onClick={() => nav.pop()} />} />
      <div className="scroll" ref={page}>
        <Steps n={4} at={step} />
        {clash && step !== 2 && <><MBanner tone="warn" role="alert" title={`You are allergic to ${clash.toLowerCase()}`}>Ask your doctor or pharmacist first.</MBanner><div className="gap-l" /></>}

        {step === 0 && <>
          <MField label="Name on the pack" placeholder="Such as Paracetamol" {...field('name')} />
          <SectionLabel>What form is it?</SectionLabel>
          <Keys big items={[...forms.map(t => formKey(t, f.type, pickForm)), { icon: 'three-dots', label: 'More', aria: `More, all ${MED_TYPES.length} forms`, onClick: () => setSheet('forms') }]} />
          {err.type && <p className="small bad strong gap-t" role="alert">{err.type}</p>}
        </>}

        {step === 1 && <>
          <Who name={name} pic={pic} sub={form.label} />
          <div className="gap" />
          <div className="fields">
            <MField label="Strength on the pack" placeholder={`Such as ${eg}`} {...field('strength')} />
            <MField label="Active ingredient, if you know it" placeholder="Such as Acetaminophen" help="Checked against your allergies" {...field('salt')} />
            <MField label="Prescribed by, if anyone" placeholder="Doctor’s name" {...field('by')} />
          </div>
        </>}

        {step === 2 && <>
          <MSeg label="How often" options={[{ value: 'slots', label: 'Times of day' }, { value: 'interval', label: 'By the clock' }, { value: 'prn', label: 'As needed' }]} value={f.schedule} onChange={(schedule) => set({ schedule })} />
          <div className="gap-l" />
          {f.schedule === 'slots' && <>
            <Keys big cols={2} items={TIMES_OF_DAY.map(([id, label, obj]) => ({ obj, label, on: f.slots.includes(id), onClick: () => set({ slots: f.slots.includes(id) ? f.slots.filter(x => x !== id) : [...f.slots, id] }) }))} />
            {err.slots && <p className="small bad strong center gap-t" role="alert">{err.slots}</p>}
          </>}
          {f.schedule === 'interval' && <>
            <Dial size={240} parts={Array(perDay).fill('done')} label={`${everyWords}, day and night`}><Obj name="clock" size={64} /><span className="t">{everyWords}</span><span className="s">day and night</span></Dial>
            <div className="gap-l" />
            <div className="spread"><Stepper label={f.unit} value={f.every} min={1} max={maxEvery} onChange={(every) => set({ every })} />
              <MSeg small label="Unit" options={[{ value: 'hours', label: 'Hours' }, { value: 'minutes', label: 'Min' }]} value={f.unit} onChange={(u) => set({ unit: u, every: Math.min(f.every, u === 'hours' ? 24 : 120) })} /></div>
          </>}
          {f.schedule === 'prn' && <Moment small obj={pic} title="No fixed times"><p>Log each dose. We count what is left.</p></Moment>}
          <div className="gap-l" />
          <Slab>
            <MRow pic="calorie" title={FOOD_WORDS[f.food]} onClick={() => setSheet('food')} />
            <MRow pic="calendar" title={f.duration} sub={`From ${shortDay(f.start)}`} onClick={() => setSheet('course')} />
          </Slab>
        </>}

        {step === 3 && <>
          <Who name={name} pic={pic} sub={`${f.strength.trim()}, ${form.label.toLowerCase()}`} />
          <div className="gap" />
          <Signs items={f.schedule === 'slots' ? TIMES_OF_DAY.filter(([, label]) => times.includes(label)).map(([, label, obj]) => ({ obj, t: fmtTime(REMINDERS.find(([l]) => l === label)[1]).replace(':00', '') }))
            : [{ obj: 'clock', t: f.schedule === 'prn' ? 'As needed' : everyWords }]} />
          <SectionLabel>{unit.replace(/^[a-z](?=[a-z])/, c => c.toUpperCase())}</SectionLabel>
          <Slab>
            <MRow title="You have" end={<Stepper label={unit} value={f.qty} max={999} onChange={(qty) => set({ qty, refillAt: Math.min(f.refillAt, qty) })} />} />
            <MRow title="Alert at" end={<Stepper label={`${unit} left`} value={f.refillAt} max={f.qty} onChange={(refillAt) => set({ refillAt })} />} />
          </Slab>
          <SectionLabel action="Edit" onAction={() => setStep(0)}>Details</SectionLabel>
          <KV rows={[
            f.schedule === 'slots' && ['Reminders', REMINDERS.filter(([label]) => times.includes(label)).map(([, at]) => fmtTime(at)).join(', ')], ['Food', FOOD_WORDS[f.food]], ['Length', `${f.duration}, from ${shortDay(f.start)}`],
            f.salt.trim() && ['Ingredient', f.salt.trim()], f.by.trim() && ['Prescribed by', f.by.trim()], f.notes.trim() && ['Notes', f.notes.trim()],
          ]} />
        </>}
      </div>
      <Foot><MButton block onClick={next}>{step < 3 ? 'Next' : 'Add medicine'}</MButton></Foot>
      {sheet === 'forms' && <FormSheet type={f.type} onPick={pickForm} onClose={() => setSheet(null)} />}
      {sheet === 'food' && <BottomSheet title="With food?" onClose={() => setSheet(null)}><div role="radiogroup" aria-label="With food?">{Object.entries(FOOD_WORDS).map(([id, words]) => <MRow key={id} title={words} picked={f.food === id} onClick={() => { set({ food: id }); setSheet(null); }} />)}</div></BottomSheet>}
      {sheet === 'course' && <CourseSheet f={f} set={set} onClose={() => setSheet(null)} />}
    </>
  );
}

// ── Meal plans live in our partner app. Opening it hands over health details, so it asks every time ──
function ScreenDietSheet({ nav }) {
  const { USER, RX } = window.DB, [ok, setOk] = useState(false), [tried, setTried] = useState(false), [list, setList] = useState(null), meds = RX.filter(r => r.active);
  const open = () => {
    if (!ok) { setTried(true); scrollToPart(document.getElementById('diet-ok')); return; }
    if (window.NetSim.offline) { nav.toast('You are offline. Nothing was shared', 'cloud-slash'); return; }
    nav.pop(); nav.toast('Opening MyFoodCraving', 'box-arrow-up-right');
  };
  const goes = { conditions: [countOf(USER.conditions.length, 'condition'), USER.conditions], medicines: [countOf(meds.length, 'medicine'), meds.map(r => r.name)] };
  const key = (id, obj) => ({ obj, label: goes[id][0], aria: `${goes[id][0]}: ${goes[id][1].join(', ')}`, onClick: () => setList(id) });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Share with MyFoodCraving?" />
      <div className="scroll">
        <Way at={0} ride="records" from={{ name: 'You', t: 'You' }} to={{ pic: 'calorie', t: 'MyFood\u200bCraving', s: 'Free partner app, linked' }} label="Your health details would go to MyFoodCraving, our free partner app, already linked. Nothing is shared yet" />
        <div className="gap" />
        <Keys cols={2} items={[key('conditions', 'mannequin'), key('medicines', 'pillbottle')]} />
        <div className="gap" />
        {USER.allergies.length > 0 && <MBanner tone="warn">Allergies are not sent. Tell MyFoodCraving.</MBanner>}
        <div className="gap" />
        <MCheck id="diet-ok" on={ok} onChange={setOk} invalid={tried && !ok} label="Share these, for meal plans that match" note={tried && !ok ? 'Tick this box first' : 'We ask every time'} />
      </div>
      <Foot>
        <MButton block onClick={open}>Share and open</MButton>
        <MButton variant="quiet" block onClick={() => nav.pop()}>Not now</MButton>
      </Foot>
      {list && <BottomSheet title={goes[list][0]} sub="MyFoodCraving would see these names." onClose={() => setList(null)} foot={<MButton variant="secondary" block onClick={() => setList(null)}>Close</MButton>}>
        {list === 'medicines' ? meds.map(r => <MRow key={r.id} pic={medPic(r)} title={r.name} />) : USER.conditions.map(c => <MRow key={c} icon="heart-pulse" title={c} />)}
      </BottomSheet>}
    </>
  );
}

Object.assign(window, { ScreenRx, ScreenRxNew, ScreenRxDetail, ScreenDietSheet, supplyLow, supplyWords, leftShort, medPic, remindersOf, remindOn, dosesTaken, fmtTime, daysSummary, EVERY_DAY });

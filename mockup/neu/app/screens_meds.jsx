// screens_meds.jsx — prescriptions list, medication detail, diet hand-off sheet.

const { useState, useEffect, useRef } = React;

function ScreenRx({ nav }) {
  const { RX, medTypeImg } = window.DB;
  const [histOpen, setHistOpen] = useState(false);
  const active = RX.filter(r => r.active);
  const done = RX.filter(r => !r.active);
  // Care first: due/refill-soon meds lead, steady actives follow, history collapses.
  const due = active.filter(r => r.left <= (r.refillAt || 1)).sort((a, b) => a.left - b.left);
  const steady = active.filter(r => r.left > (r.refillAt || 1));
  const refillSoon = due.length;
  const medCard = (r) => {
    const lowR = r.left <= (r.refillAt || 1);
    const tot = r.qty || Math.max(r.left, 30);
    const col = r.left === 0 ? 'var(--gl-bad)' : lowR ? 'var(--gl-warn)' : 'var(--gl-meds)';
    return (
      <button key={r.id} type="button" className="gl-med" onClick={() => nav.push('rxDetail', { id: r.id })}
        aria-label={`${r.name} ${r.dose}, ${r.freq}. ${r.left} of ${tot} left${lowR ? ', refill soon' : ''}`}>
        <img src={medTypeImg(r.type)} alt="" />
        <span className="m">
          <span className="t">{r.name}<em>{r.dose}</em></span>
          <span className={`s ${lowR ? 'warn' : ''}`}>{lowR && <I name="exclamation-triangle-fill" aria-hidden="true" />}{lowR ? (r.left === 0 ? 'Out of stock' : 'Refill soon') + ' · ' : ''}{r.freq}</span>
        </span>
        <GRing value={r.left} max={tot} tick={r.refillAt} color={col} size={42} stroke={5}>{r.left}</GRing>
      </button>
    );
  };
  // last 7 days, deterministic from overall adherence
  const week = [1, 1, .5, 1, 1, 1, active.length ? 2 / 7 : 0];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Medications" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add medication" onClick={() => nav.push('rxNew')} />} />
      <div className="scroll">
        <section className="gl-card" aria-label="Adherence">
          <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
            <GRing value={94} max={100} color="var(--gl-meds)" size={74} stroke={9} label="7-day adherence 94 percent">
              <span style={{ fontSize: 18 }}>94<small style={{ fontSize: 11, color: 'var(--fg-muted)' }}>%</small></span>
            </GRing>
            <div style={{ flex: 1, minWidth: 0 }}>
              <span className="gl-cap">Last 7 days</span>
              <div style={{ marginTop: 8 }}>
                <GDots values={week} labels={['F', 'S', 'S', 'M', 'T', 'W', 'T']} label="Doses taken each day this week: 6 full days, 1 partial, today in progress" />
              </div>
            </div>
          </div>
          <div className="gl-stats">
            <div><span className="gl-num">{active.length}</span><span className="gl-cap">Active</span></div>
            <div><span className="gl-num" style={refillSoon ? { color: 'var(--warn-fg)' } : undefined}>{refillSoon}</span><span className="gl-cap">Refill</span></div>
            <div><span className="gl-num">{done.length}</span><span className="gl-cap">Done</span></div>
          </div>
        </section>

        {refillSoon > 0 && (
          <React.Fragment>
            <div className="spacer-16" />
            <SectionLabel action="Order all" onAction={() => nav.push('refillCart')}>Refill soon</SectionLabel>
            <div className="gl-medlist">{due.map(medCard)}</div>
          </React.Fragment>
        )}

        <div className="spacer-16" />
        <SectionLabel>Active</SectionLabel>
        <div className="gl-medlist">{steady.map(medCard)}</div>

        <div className="spacer-16" />
        <SectionLabel>Order &amp; pharmacy</SectionLabel>
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
          <button className="abha-qa-tile" onClick={() => nav.push('refillCart')}>
            <span className="ico tone-amber qa-ico"><I name="bag-fill" /></span>
            <div style={{ minWidth: 0 }}><p className="qa-t">Order refills</p><p className="qa-s">{refillSoon} running low</p></div>
          </button>
          <button className="abha-qa-tile" onClick={() => nav.push('pharmacy')}>
            <span className="ico tone-green qa-ico"><I name="shop" /></span>
            <div style={{ minWidth: 0 }}><p className="qa-t">Pharmacy</p><p className="qa-s">1 on the way</p></div>
          </button>
        </div>

        <div className="spacer-16" />
        <button className="disclose-btn" aria-expanded={histOpen} onClick={() => setHistOpen(o => !o)}>
          <I name="clock-history" /> History
          <span className="end">{done.length} completed <I name={histOpen ? 'chevron-up' : 'chevron-down'} /></span>
        </button>
        {histOpen && (
          <MList style={{ marginTop: 10 }}>
            {done.map(r => <MRow key={r.id} leading={<Obj src={medTypeImg(r.type)} size={38} />} title={`${r.name} · ${r.dose}`} sub={`${r.freq} · ${r.by}`} chev={false} onClick={() => nav.push('rxDetail', { id: r.id })} />)}
          </MList>
        )}
      </div>
    </React.Fragment>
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

function RxReminders() {
  const [rem, setRem] = useState(() => [
    { id: 'morning', icon: 'sunrise-fill', label: 'Morning', time: '08:00' },
    { id: 'midday',  icon: 'sun-fill',     label: 'Midday',  time: '13:00' },
    { id: 'evening', icon: 'sunset-fill',  label: 'Evening', time: '16:00' },
    { id: 'night',   icon: 'moon-stars-fill', label: 'Night', time: '21:00' },
  ].map(r => ({ ...r, on: false, open: false, custom: false, days: [true, true, true, true, true, true, true] })));

  const upd = (id, patch) => setRem(rs => rs.map(r => r.id === id ? { ...r, ...patch } : r));
  const toggleDay = (id, i) => setRem(rs => rs.map(r => r.id === id ? { ...r, days: r.days.map((d, j) => j === i ? !d : d) } : r));
  const addRem = () => setRem(rs => [...rs, { id: 'c' + Date.now(), icon: 'alarm-fill', label: 'New reminder', time: '12:00', on: true, open: true, custom: true, days: [true, true, true, true, true, true, true] }]);
  const removeRem = (id) => setRem(rs => rs.filter(r => r.id !== id));

  return (
    <div className="rem-list">
      {rem.map(r => (
        <div className={`rem ${r.on ? 'on' : ''} ${r.open ? 'open' : ''}`} key={r.id}>
          <div className="rem-head">
            <button type="button" aria-expanded={r.open} onClick={() => upd(r.id, { open: !r.open })}
              style={{ flex: 1, minWidth: 0, minHeight: 44, display: 'flex', alignItems: 'center', gap: 12, padding: 0, border: 0, borderRadius: 12, background: 'none', color: 'inherit', font: 'inherit', textAlign: 'left', cursor: 'pointer' }}>
              <span className={`ico tone-${r.on ? 'amber' : 'gray'}`}><I name={r.icon} /></span>
              <span className="rem-meta">
                <p className="t">{r.label}</p>
                <p className="s">{r.on ? daysSummary(r.days) : 'Off · tap to set'}</p>
              </span>
              <span className="rem-time" style={{ whiteSpace: 'nowrap' }}>{fmtTime(r.time)}</span>
              <I name={r.open ? 'chevron-up' : 'chevron-down'} aria-hidden="true" style={{ color: 'var(--fg-muted)', fontSize: 13 }} />
            </button>
            <MSwitch label={`${r.label} reminder`} on={r.on} onChange={() => upd(r.id, { on: !r.on, open: true })} />
          </div>
          {r.open && (
            <div className="rem-body">
              {r.custom && (
                <div className="rem-line">
                  <span className="rem-lbl">Name</span>
                  <input className="rem-text" style={{ minHeight: 44 }} aria-label="Reminder name" value={r.label} onChange={e => upd(r.id, { label: e.target.value })} placeholder="Reminder name" />
                </div>
              )}
              <div className="rem-line">
                <span className="rem-lbl">Time</span>
                <input type="time" className="rem-timeinput" style={{ minHeight: 44 }} aria-label="Reminder time" value={r.time} onChange={e => upd(r.id, { time: e.target.value })} />
              </div>
              <div role="group" aria-label="Repeat on">
                <span className="rem-lbl">Repeat</span>
                <div className="dow" style={{ display: 'grid', gridTemplateColumns: 'repeat(7, minmax(0, 1fr))', justifyItems: 'center', gap: 0, margin: '4px -5px 0' }}>
                  {DOW.map((d, i) => (
                    <button key={i} type="button" className={`dow-chip ${r.days[i] ? 'on' : ''}`} onClick={() => toggleDay(r.id, i)} aria-label={DOW_FULL[i]} aria-pressed={r.days[i]}>{d}</button>
                  ))}
                </div>
              </div>
              {r.custom && (
                <button className="rem-remove" onClick={() => removeRem(r.id)}><I name="trash3" /> Remove reminder</button>
              )}
            </div>
          )}
        </div>
      ))}
      <button className="rem-add" onClick={addRem}><I name="plus-lg" /> New reminder</button>
    </div>
  );
}

function ScreenRxDetail({ nav, params }) {
  const r = window.DB.RX.find(x => x.id === params.id) || window.DB.RX[0];
  const { medTypeImg, supplyUnit } = window.DB;
  const unit = supplyUnit(r.type);
  const total = r.qty || Math.max(r.left, 30);
  const [supply, setSupply] = useState(r.left);
  const [refillAt, setRefillAt] = useState(r.refillAt || Math.max(1, Math.round(total * 0.2)));
  const [menu, setMenu] = useState(false);
  const [sheet, setSheet] = useState(null); // 'supply' | 'threshold' | 'dose' | 'substitution'
  const [draft, setDraft] = useState(supply);

  const pct = Math.max(0, Math.min(100, Math.round((supply / total) * 100)));
  const low = supply <= refillAt;
  const barColor = supply === 0 ? 'var(--accent)' : low ? 'var(--emd-warning)' : 'var(--emd-success)';

  const logDose = () => {
    setSupply(s => {
      const n = Math.max(0, s - 1);
      nav.toast(n === 0 ? 'Last dose logged — supply empty' : `Dose logged · ${n} ${unit} left`, 'check-circle-fill');
      return n;
    });
  };
  const openSupplySheet = () => { setDraft(supply); setSheet('supply'); };
  const openThresholdSheet = () => { setDraft(refillAt); setSheet('threshold'); };

  const menuItems = [
    { icon: 'box-seam', label: 'Update supply count', onClick: openSupplySheet },
    { icon: 'bell', label: 'Refill reminder at…', onClick: openThresholdSheet },
    { divider: true },
    { icon: 'pause-circle', label: 'Mark as completed', onClick: () => { nav.pop(); nav.toast(`${r.name} marked completed`, 'check-circle-fill'); } },
    { icon: 'trash3', label: 'Delete medication', tone: 'danger', onClick: () => { nav.pop(); nav.toast(`${r.name} deleted`, 'trash3-fill'); } },
  ];

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={r.name} trailing={<MIconBtn icon="three-dots" ariaLabel="More options" onClick={() => setMenu(true)} />} />
      {menu && <MMenu items={menuItems} onClose={() => setMenu(false)} />}
      <div className="scroll">
        <div className="card-soft" style={{ marginBottom: 14, padding: 16 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 14, marginBottom: 14 }}>
            <img src={medTypeImg(r.type)} alt="" style={{ width: 54, height: 54, objectFit: 'contain', flexShrink: 0 }} />
            <div style={{ flex: 1, minWidth: 0 }}>
              <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 19, letterSpacing: '-0.02em', margin: 0 }}>{r.name} {r.dose}</h2>
              <p className="muted" style={{ fontSize: 12.5, margin: '3px 0 0' }}>{r.freq} · {r.by}</p>
            </div>
          </div>
          {(() => {
            const perDay = /twice/i.test(r.freq) ? 2 : /three|thrice/i.test(r.freq) ? 3 : 1;
            const cells = perDay * 14, miss = Math.round(cells * (1 - r.adherence / 100));
            const missAt = new Set(Array.from({ length: miss }, (_, i) => Math.floor((i + 1) * cells / (miss + 1))));
            const grid = Array.from({ length: perDay }, (_, row) => Array.from({ length: 14 }, (_, c) => !missAt.has(c * perDay + row)));
            return (
              <div className="gl-rxhero">
                <GRing value={r.adherence} max={100} color="var(--gl-meds)" size={62} stroke={7} label={`Adherence ${r.adherence} percent`}>
                  <span style={{ fontSize: 15 }}>{r.adherence}<small style={{ fontSize: 11, color: 'var(--fg-muted)' }}>%</small></span>
                </GRing>
                <div style={{ flex: 1, minWidth: 0 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', gap: 6, marginBottom: 6 }}><span className="gl-cap" style={{ letterSpacing: '.01em' }}>Last 14 days</span><span className="gl-cap" style={{ letterSpacing: '.01em', textAlign: 'right' }}>{miss} missed</span></div>
                  <GDotGrid grid={grid} label={`${cells - miss} of ${cells} doses taken in the last 14 days`} />
                </div>
                <div className="gl-mini">
                  <span className="gl-num" style={{ fontSize: 20 }}>{r.refills}</span><span className="gl-cap">Refills</span>
                </div>
              </div>
            );
          })()}
        </div>

        <SectionLabel>Supply</SectionLabel>
        <div className="supply-card" style={{ marginBottom: 14 }}>
          <div className="supply-top">
            <div>
              <span className="supply-count">{supply}<small>{unit}</small></span>
              <span className="supply-of"> of {total}</span>
            </div>
            <ResultChip state={supply === 0 ? 'abnormal' : low ? 'borderline' : 'normal'}>
              {supply === 0 ? 'Out of stock' : low ? 'Refill soon' : 'In stock'}
            </ResultChip>
          </div>
          <div className="supply-bar">{pct > 0 && <i style={{ width: `${pct}%`, '--c': barColor }} />}</div>
          <div className="supply-foot">
            <span className="thresh"><I name="bell-fill" />Reminds you at {refillAt} {unit}</span>
            <button className="link-inline" onClick={openThresholdSheet} style={{ fontWeight: 700, fontSize: 13, textDecoration: 'none', minHeight: 44, padding: '0 4px', marginRight: -4 }}>Change</button>
          </div>
          {r.active && (
            <div className="supply-actions">
              <MButton variant="secondary" icon="dash-circle" onClick={() => setSheet('dose')}>Log dose</MButton>
              <MButton variant="secondary" icon="box-seam" onClick={openSupplySheet}>Update count</MButton>
            </div>
          )}
        </div>

        {r.active && window.DB.GENERICS && window.DB.GENERICS[r.id] && (
          <button className="method-card" style={{ marginBottom: 14 }} onClick={() => setSheet('substitution')}>
            <span className="ico tone-green mc-ico"><I name="tags-fill" /></span>
            <div style={{ flex: 1 }}>
              <p className="mc-t">Generic available — save {Math.round((1 - window.DB.GENERICS[r.id].price / (window.DB.MED_PRICES[r.id] || 120)) * 100)}%</p>
              <p className="mc-s">{window.DB.GENERICS[r.id].name} · {window.DB.GENERICS[r.id].maker}</p>
            </div>
            <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
          </button>
        )}

        <SectionLabel>Reminders</SectionLabel>
        <div style={{ marginBottom: 14 }}>
          <RxReminders />
        </div>

        {r.active && (
          <React.Fragment>
            {low && <MBanner tone="warn" title={supply === 0 ? 'Out of stock' : 'Running low'}>{supply === 0 ? 'No doses left.' : `Only ${supply} ${unit} left`} — request a refill so you don't miss a day.</MBanner>}
            <div className="spacer-12" />
            <div style={{ display: 'flex', gap: 8 }}>
              <MButton variant={low ? 'primary' : 'secondary'} block icon="bag-plus-fill" onClick={() => window.NetSim.offline ? nav.toast('Ordering needs a connection — nothing was ordered. Your list is saved on this device.', 'cloud-slash') : nav.push('refillCart', { add: r.id })}>Order refill</MButton>
              <MButton variant="secondary" icon="bell" ariaLabel="Turn on reminders" onClick={() => nav.toast('Reminders on', 'bell-fill')} />
            </div>
          </React.Fragment>
        )}
      </div>

      {sheet === 'dose' && (
        <MedConfirmSheet nav={nav} rx={r} kind="dose" scheduledAt={r.freq}
          onConfirm={logDose} onClose={() => setSheet(null)} />
      )}
      {sheet === 'substitution' && (
        <MedConfirmSheet nav={nav} rx={r} kind="substitution"
          onConfirm={() => nav.push('refillCart', { add: r.id, generic: true })} onClose={() => setSheet(null)} />
      )}
      {sheet === 'supply' && (
        <BottomSheet title="Update supply count" sub={`How many ${unit} do you have on hand right now?`} onClose={() => setSheet(null)}>
          <SupplyStepper value={draft} unit={unit} max={Math.max(total, draft, 500)} onChange={setDraft} />
          <div style={{ height: 16 }} />
          <MButton variant="primary" block iconRight="check-lg" onClick={() => { setSupply(draft); setSheet(null); nav.toast(`Supply set to ${draft} ${unit}`, 'check-circle-fill'); }}>Save count</MButton>
        </BottomSheet>
      )}
      {sheet === 'threshold' && (
        <BottomSheet title="Refill reminder" sub={`We'll remind you to refill when supply drops to this level.`} onClose={() => setSheet(null)}>
          <SupplyStepper value={draft} unit={unit} max={total} onChange={setDraft} />
          <div style={{ height: 16 }} />
          <MButton variant="primary" block iconRight="check-lg" onClick={() => { setRefillAt(draft); setSheet(null); nav.toast(`Reminder set at ${draft} ${unit}`, 'bell-fill'); }}>Save reminder</MButton>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

function SupplyStepper({ value, unit, max = 500, onChange }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 18 }}>
      <button type="button" className="m-iconbtn solid" style={{ width: 48, height: 48, fontSize: 22 }} aria-label="Fewer"
        onClick={() => onChange(Math.max(0, value - 1))} disabled={value <= 0}>−</button>
      <div style={{ textAlign: 'center', minWidth: 100 }}>
        <div style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 40, letterSpacing: '-0.02em', lineHeight: 1, color: 'var(--fg-1)' }}>{value}</div>
        <div className="muted" style={{ fontSize: 12, marginTop: 4 }}>{unit}</div>
      </div>
      <button type="button" className="m-iconbtn solid" style={{ width: 48, height: 48, fontSize: 22 }} aria-label="More"
        onClick={() => onChange(Math.min(max, value + 1))} disabled={value >= max}>+</button>
    </div>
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
  const next = () => { if (!validate()) { showErr(); return; } if (step < 3) { setStep(step + 1); } else { nav.pop(); nav.toast(`${name.trim()} added`, 'check-circle-fill'); } };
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
        {err.type && <p role="alert" style={{ fontSize: 12, color: 'var(--accent-text)', fontWeight: 600, margin: '8px 2px 0' }}><I name="exclamation-circle-fill" style={{ marginRight: 5 }} />{err.type}</p>}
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
          <MRow icon="cup-hot-fill" iconTone="amber" title="Recipes" sub="Quick · for diabetes" />
          <MRow icon="basket-fill" iconTone="blue" title="Grocery list" sub="9 items" />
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

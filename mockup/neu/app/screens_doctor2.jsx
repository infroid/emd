// screens_doctor2.jsx — all specialities, doctors-by-speciality, checkout
// (payment) step for booking, and the appointment detail screen.

const { useState, useEffect } = React;

// ── All specialities ──────────────────────────────────────────────────
function ScreenSpecialties({ nav }) {
  const { SPECIALTIES } = window.DB;
  const [q, setQ] = useState('');
  const query = q.trim().toLowerCase();
  const list = query ? SPECIALTIES.filter(s => s.label.toLowerCase().includes(query)) : SPECIALTIES;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Specialities" />
      <div className="scroll">
        <MSearch placeholder="Search specialities" value={q} onChange={e => setQ(e.target.value)} />
        <div className="spacer-12" />
        <p className="muted" style={{ fontSize: 12.5, margin: '0 0 10px' }}>{list.length} of {SPECIALTIES.length} · ordered by consult volume</p>
        <div className="spec-grid">
          {list.map(s => (
            <button key={s.label} className="spec-cell tap" aria-label={s.label} onClick={() => s.label === 'Pharmacy' ? nav.push('pharmacy') : s.label === 'Emergency' ? nav.tab('sos') : nav.push('specialtyDocs', { spec: s.label })}>
              <span className="spec-ico"><img src={s.img} alt="" /></span>
              <span className="spec-lbl">{({ Gastroenterology: 'Gastro', Ophthalmology: 'Eye', Endocrinology: 'Endocrine', Physiotherapy: 'Physio', Anaesthesiology: 'Anaesthesia', Rheumatology: 'Arthritis' })[s.label] || s.label}</span>
            </button>
          ))}
        </div>
        {list.length === 0 && <p className="muted center" style={{ padding: 24 }}>No speciality matches “{q.trim()}”.</p>}
      </div>
    </React.Fragment>
  );
}

// ── Doctors within one speciality ─────────────────────────────────────
function ScreenSpecialtyDocs({ nav, params }) {
  const { SPECIALTIES, docsForSpec } = window.DB;
  const spec = (params && params.spec) || 'General medicine';
  const meta = SPECIALTIES.find(s => s.label === spec);
  const [filter, setFilter] = useState('all');
  const all = docsForSpec(spec);
  const list = filter === 'now' ? all.filter(d => d.online) : filter === 'top' ? [...all].sort((a, b) => b.rating - a.rating) : all;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={spec} trailing={<MIconBtn icon="search" ariaLabel="Search doctors" onClick={() => nav.push('search', { scope: 'doctor' })} />} />
      <div className="scroll">
        <div className="card-soft" style={{ display: 'flex', gap: 13, alignItems: 'center', marginBottom: 12 }}>
          {meta && <span style={{ width: 44, height: 44, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><img src={meta.img} alt="" style={{ width: 42, height: 42, objectFit: 'contain' }} /></span>}
          <div style={{ flex: 1 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, margin: 0, color: 'var(--fg-1)' }}>{all.length} {spec.toLowerCase()} doctors near you</p>
            <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{all.filter(d => d.online).length} available for video right now</p>
          </div>
        </div>

        <div className="chip-scroll">
          {[['all', 'All'], ['now', 'Available now'], ['top', 'Top rated']].map(([k, l]) => (
            <MChip key={k} active={filter === k} icon={k === 'now' ? 'lightning-charge-fill' : undefined} onClick={() => setFilter(k)}>{l}</MChip>
          ))}
        </div>

        <div className="row-gap" style={{ marginTop: 12 }}>
          {list.map(d => (
            <DocCard key={d.id} initials={d.initials} avatarTone={d.tone} name={d.name} role={`${d.spec} · ${d.exp} exp`}
              rating={`${d.rating} (${d.reviews})`} distance={d.distance} price={d.price} online={d.online}
              onClick={() => nav.push('docProfile', { id: d.id, gen: d.id.startsWith('gen-') ? d : undefined })} />
          ))}
          {list.length === 0 && <p className="muted center" style={{ padding: 24 }}>No doctors match this filter.</p>}
        </div>
      </div>
    </React.Fragment>
  );
}

// ── Checkout / payment ────────────────────────────────────────────────
const PAY_METHODS = [
  { id: 'upi',    icon: 'phone-fill',                tone: 'green',  t: 'UPI', s: 'GPay, PhonePe, BHIM' },
  { id: 'card',   icon: 'credit-card-2-front-fill',  tone: 'blue',   t: 'Card', s: 'Visa, Mastercard, RuPay' },
  { id: 'net',    icon: 'bank2',                     tone: 'purple', t: 'Netbanking', s: 'All major banks' },
  { id: 'clinic', icon: 'hospital-fill',             tone: 'amber',  t: 'Pay at clinic', s: 'In-person visits only' },
];

function ScreenPayment({ nav, params }) {
  const d = (params && params.doc) || window.DB.DOCTORS.find(x => x.id === params.id) || window.DB.DOCTORS[0];
  const mode = params.mode || 'Video', slot = params.slot || '3:00 PM', day = params.day || 16, dayName = params.dayName || 'Tue';
  const fee = params.fee || parseInt(String(d.price).replace(/[^\d]/g, ''), 10) + (mode === 'In person' ? 25 : 0);
  const platform = 49, discount = 100;
  const total = fee + platform - discount;
  const [method, setMethod] = useState('upi');
  const online = useOnline();
  const [pay, setPay] = useState('idle'); // idle | paying | failed
  const [slow, setSlow] = useState(false);
  // One order reference for this checkout: retries reuse it, so the booking
  // can never be charged twice; success fires at most once.
  const orderRef = React.useRef('EMD-' + (100000 + Math.floor(Math.random() * 899999)));
  const doneRef = React.useRef(false);
  // The whole page changes between form, waiting and failed: keep the keyboard and screen reader on it.
  const pageRef = React.useRef(null), firstRef = React.useRef(true);
  useEffect(() => {
    if (firstRef.current) { firstRef.current = false; return; }
    if (pageRef.current) pageRef.current.focus({ preventScroll: true });
  }, [pay]);
  useEffect(() => {
    if (pay !== 'paying') return;
    setSlow(false);
    const s = setTimeout(() => setSlow(true), 2200);
    const t = setTimeout(() => {
      if (window.NetSim.offline) { setPay('failed'); return; }
      if (doneRef.current) return;
      doneRef.current = true;
      nav.replace('bookingDone', { ...params, paid: total, method });
    }, window.NetSim.offline ? 900 : 3400);
    return () => { clearTimeout(t); clearTimeout(s); };
  }, [pay]);

  if (pay === 'paying') {
    return (
      <div className="scroll" ref={pageRef} tabIndex={-1} style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', minHeight: '100%', outline: 'none' }}>
        <div style={{ textAlign: 'center', width: '100%', maxWidth: 320 }} role="status" aria-busy="true">
          <div style={{ display: 'flex', justifyContent: 'center' }}><Ring value={72} size={110} stroke={9} color="var(--action)" track="var(--bg-3)"><I name="shield-lock-fill" style={{ fontSize: 30, color: 'var(--action-text)' }} /></Ring></div>
          <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 19, margin: '20px 0 6px' }}>Confirming payment…</h3>
          <p className="muted" style={{ fontSize: 13 }}>₹{total.toLocaleString('en-IN')} · {PAY_METHODS.find(m => m.id === method).t} · ref {orderRef.current}</p>
          {slow && <p style={{ fontSize: 12.5, color: 'var(--warn-fg)', fontWeight: 600, margin: '12px 0 0', lineHeight: 1.45 }}><I name="hourglass-split" /> Taking longer than usual — waiting for the bank. If it stays pending, we confirm by SMS within 30 min; any debit without a booking auto-refunds in 3–5 days.</p>}
          <div style={{ height: 18 }} />
          <MButton variant="ghost" block onClick={() => setPay('idle')}>Cancel this attempt — nothing is charged</MButton>
        </div>
      </div>
    );
  }

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Review & pay" />
      <div className="scroll" ref={pageRef} tabIndex={-1} style={{ outline: 'none' }}>
        {pay === 'failed' && (
          <React.Fragment>
            <StateError icon="cloud-slash-fill" title="Payment didn't go through"
              onRetry={() => setPay('paying')} retryLabel="Retry payment" onBack={() => setPay('idle')} backLabel="Dismiss">
              The connection dropped before the bank confirmed. No money left your account. Retrying reuses order ref {orderRef.current}, so this booking can never be charged twice — your slot and payment method are kept below.
            </StateError>
            <div style={{ display: 'flex', gap: 8, marginTop: 10 }}>
              <button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => nav.toast('Support chat opened · quote ref ' + orderRef.current, 'headset')}>Contact support</button>
              <button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => nav.toast('Checked with the bank — no charge on ref ' + orderRef.current, 'arrow-repeat')}>Check if I was charged</button>
            </div>
            <div className="spacer-12" />
          </React.Fragment>
        )}
        {!online && pay !== 'failed' && (
          <React.Fragment>
            <OfflineBar>Paying needs a connection — your slot and payment method are kept.</OfflineBar>
            <div className="spacer-12" />
          </React.Fragment>
        )}
        {/* what you're booking */}
        <div className="card-soft" style={{ display: 'flex', gap: 12, alignItems: 'center', marginBottom: 12 }}>
          <Avatar tone={d.tone} size={46} radius={15}>{d.initials}</Avatar>
          <div style={{ flex: 1, minWidth: 0 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, margin: 0, color: 'var(--fg-1)' }}>{d.name}</p>
            <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{mode} · {params.dur || '20 min'} · {dayName} {day} Jun · {slot} IST · for Aarav Patel</p>
          </div>
          <MStatus tone={mode === 'Video' ? 'blue' : 'purple'} dot={false}><I name={mode === 'Video' ? 'camera-video-fill' : 'hospital-fill'} />{mode}</MStatus>
        </div>

        <SectionLabel>Fee summary</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Consultation fee</span><span className="v">₹{fee.toLocaleString('en-IN')}</span></div>
          <div className="kv"><span className="k">Platform fee · incl. 18% GST</span><span className="v">₹{platform}</span></div>
          <div className="kv benefit"><span className="k">Sample Health OPD benefit</span><span className="v">− ₹{discount}</span></div>
          <div className="kv">
            <span className="k" style={{ color: 'var(--fg-1)', fontWeight: 700 }}>Total</span>
            <span className="v" style={{ fontSize: 17, fontFamily: 'var(--font-display)', fontWeight: 800 }}>₹{total.toLocaleString('en-IN')}</span>
          </div>
        </div>

        <SectionLabel>Pay with</SectionLabel>
        <div className="gl-pay" role="group" aria-label="Payment method" style={{ marginBottom: 14, ...(mode === 'In person' ? { gridTemplateColumns: '1fr 1fr' } : null) }}>
          {PAY_METHODS.filter(m => m.id !== 'clinic' || mode === 'In person').map(m => (
            <button key={m.id} className="method-card pick" aria-pressed={method === m.id} onClick={() => setMethod(m.id)}>
              <span className={`ico tone-${m.tone} mc-ico`}><I name={m.icon} /></span>
              <div style={{ flex: 1 }}><p className="mc-t">{m.t}</p><p className="mc-s">{m.s}</p></div>
              <Tick on={method === m.id} />
            </button>
          ))}
        </div>

        <MButton variant="primary" block icon="shield-lock-fill" disabled={!online} onClick={() => setPay('paying')}>
          {!online ? 'Pay — waiting for connection' : method === 'clinic' ? 'Confirm — pay at clinic' : `Pay ₹${total.toLocaleString('en-IN')} securely`}
        </MButton>
        <div className="m-card plain-card" style={{ marginTop: 14 }}>
          <p className="plain-title"><I name="chat-left-text-fill" />Before you pay</p>
          {mode !== 'In person' && <PlainRow icon="person-badge-fill">Paying is your consent to a teleconsult with <b>{d.name}</b>{(window.DB.docCred(d.name) || {}).reg ? <React.Fragment> (reg. <b>{window.DB.docCred(d.name).reg}</b>)</React.Fragment> : null}. It can’t replace a physical exam.</PlainRow>}
          <PlainRow icon="exclamation-octagon-fill"><b>Not for emergencies</b> — call 112.</PlainRow>
          <PlainRow icon="arrow-counterclockwise">Free cancellation until <b>2 hours before</b> · refund in 3–5 days.</PlainRow>
          <PlainRow icon="clock-history">Doctor no-show or failed call: automatic full refund.</PlainRow>
          <PlainRow icon="receipt">Invoice goes to your vault and email. Ref {orderRef.current} — never charged twice.</PlainRow>
        </div>
      </div>
    </React.Fragment>
  );
}

// ── Appointment detail ────────────────────────────────────────────────
function ScreenApptDetail({ nav, params }) {
  const { APPTS } = window.DB;
  const a = APPTS.find(x => x.id === params.id) || APPTS[0];
  const upcoming = a.status === 'upcoming';
  const [cancelOpen, setCancelOpen] = useState(false);
  const [preJoin, setPreJoin] = useState(false);
  const [devTest, setDevTest] = useState(false);
  const joinRef = React.useRef(null);
  const closePreJoin = () => { setPreJoin(false); setTimeout(() => joinRef.current && joinRef.current.focus(), 0); };
  const doctor = window.DB.DOCTORS.find(x => x.initials === a.initials) || window.DB.DOCTORS[0];
  const prep = a.mode === 'Video'
    ? [['wifi', 'Find a quiet spot with good internet'], ['clipboard2-pulse-fill', 'Recent reports are already shared'], ['capsule', 'Keep your current meds nearby']]
    : [['geo-alt-fill', 'Arrive 10 minutes early for OPD desk'], ['qr-code-scan', 'Scan & Share your ABHA to skip forms'], ['credit-card-2-front-fill', 'Carry your insurance card']];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Appointment" trailing={<MIconBtn icon="chat-dots-fill" ariaLabel="Message doctor" onClick={() => nav.push('chat', { id: doctor.id })} />} />
      <div className="scroll">
        <section className="gl-card" style={{ marginBottom: 12 }}>
          <div className="gl-appt" style={{ cursor: 'default' }}>
            <span className="gl-date" style={{ width: 52, height: 58 }}>{/^[A-Z]/.test(a.when) && <b>{a.when.slice(0, 3).toUpperCase()}</b>}<span>{(a.when.match(/\d+/) || [''])[0]}</span><em>{(a.when.match(/[A-Z][a-z]{2}$/) || [''])[0]}</em></span>
            <span style={{ flex: 1, minWidth: 0 }}>
              <span className="gl-num" style={{ fontSize: 20, display: 'block' }}>{a.time}<small>IST</small></span>
              <span style={{ display: 'block', fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, color: 'var(--fg-1)', marginTop: 4 }}>{a.doc}</span>
              <span style={{ display: 'block', fontSize: 12.5, color: 'var(--fg-muted)', marginTop: 1 }}>{a.spec}</span>
            </span>
            <span style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-end', gap: 8, flexShrink: 0 }}>
              <MStatus tone={a.mode === 'Video' ? 'blue' : 'purple'} dot={false}><I name={a.mode === 'Video' ? 'camera-video-fill' : 'hospital-fill'} />{a.mode === 'Video' ? 'Video' : 'Clinic'}</MStatus>
              <span style={{ fontSize: 12, color: upcoming ? 'var(--success-fg)' : 'var(--fg-muted)', fontWeight: 700 }}><I name={upcoming ? 'check-circle-fill' : 'check2-all'} style={{ marginRight: 4 }} />{upcoming ? 'Confirmed' : 'Completed'}</span>
            </span>
          </div>
          {upcoming && (
            <div style={{ display: 'flex', gap: 8, marginTop: 12 }}>
              {a.mode === 'Video'
                ? <MButton variant="primary" block icon="camera-video-fill" innerRef={joinRef} onClick={() => setPreJoin(true)}>Join call</MButton>
                : <MButton variant="primary" block icon="geo-alt-fill" onClick={() => nav.toast('Opening directions to ' + a.doc, 'geo-alt-fill')}>Directions</MButton>}
              <MButton variant="secondary" icon="calendar-plus" ariaLabel="Add to calendar" onClick={() => nav.toast('Added to your calendar', 'calendar-check-fill')} />
            </div>
          )}
          {upcoming && a.mode === 'Video' && <p className="muted" style={{ fontSize: 12, margin: '8px 0 0', textAlign: 'center' }}>Join unlocks 15 min before · slot held 10 min</p>}
        </section>

        {upcoming && (
          <React.Fragment>
            <SectionLabel>Get ready</SectionLabel>
            <div className="gl-checks" style={{ marginBottom: 14 }}>
              {a.mode === 'Video' && <button type="button" className="gl-check tap" onClick={() => setDevTest(true)}><I name="camera-video" /><span>Test camera &amp; mic</span><I name="chevron-right" className="bi cv" /></button>}
              <button type="button" className="gl-check tap" onClick={() => nav.push('share', { what: 'Lipid Panel' })}><I name="share-fill" /><span>Share records</span><I name="chevron-right" className="bi cv" /></button>
              {prep.map(([icon, t], i) => <div key={i} className="gl-check"><I name={icon === 'capsule' ? 'capsule-pill' : icon} /><span>{{ 'Find a quiet spot with good internet': 'Quiet spot, good internet', 'Recent reports are already shared': 'Reports shared', 'Keep your current meds nearby': 'Meds nearby', 'Arrive 10 minutes early for OPD desk': 'Arrive 10 min early', 'Scan & Share your ABHA to skip forms': 'Scan & Share at desk', 'Carry your insurance card': 'Insurance card' }[t] || t}</span></div>)}
            </div>
          </React.Fragment>
        )}

        {!upcoming && (
          <React.Fragment>
            <SectionLabel>After the visit</SectionLabel>
            <MList style={{ marginBottom: 14 }}>
              <MRow icon="file-earmark-text" iconTone="blue" title="Visit summary" sub="Notes synced to your vault" onClick={() => nav.push('recordDetail', { cat: 'notes', i: 1 })} />
              <MRow icon="capsule" iconTone="purple" title="Prescription" sub="Metformin dose adjusted" onClick={() => nav.push('rxDetail', { id: 1 })} />
            </MList>
          </React.Fragment>
        )}

        <SectionLabel>Manage</SectionLabel>
        <GLaunch items={[
          upcoming ? { icon: 'arrow-repeat', tone: 'amber', label: 'Move', aria: 'Reschedule', onClick: () => nav.push('booking', { id: doctor.id }) } : { icon: 'arrow-repeat', tone: 'green', label: 'Follow-up', onClick: () => nav.push('booking', { id: doctor.id }) },
          upcoming ? { icon: 'x-circle', tone: 'red', label: 'Cancel', onClick: () => setCancelOpen(true) } : null,
          { icon: 'receipt', tone: 'gray', label: 'Invoice', onClick: () => nav.toast('Invoice saved to your vault', 'receipt') },
          { icon: 'chat-dots-fill', tone: 'blue', label: 'Message', onClick: () => nav.push('chat', { id: doctor.id }) },
          { icon: 'headset', tone: 'purple', label: 'Help', onClick: () => nav.toast('Support chat opened — appointment #' + a.id, 'headset') },
        ]} cols={upcoming ? 5 : 4} />
        {upcoming && <p className="legal-foot">Free reschedule or cancel until 2 hours before · full refund</p>}
      </div>

      {preJoin && (
        <PreJoinSheet doctor={doctor} appt={a} onCancel={closePreJoin}
          onJoin={(m) => { setPreJoin(false); nav.push('video', { id: doctor.id, media: m, appt: a }); }} />
      )}

      {devTest && (
        <PreJoinSheet doctor={doctor} appt={a} onCancel={() => setDevTest(false)}
          onJoin={() => { PjMedia.stopAll(); setDevTest(false); nav.toast('Device check passed — camera & mic are ready for ' + a.time, 'check-circle-fill'); }} />
      )}

      {cancelOpen && (
        <BottomSheet title="Cancel this appointment?" sub={`${a.doc} · ${a.when}, ${a.time}. You'll get a full refund in 3–5 days.`} onClose={() => setCancelOpen(false)}>
          <MButton variant="danger" block icon="x-circle" onClick={() => { setCancelOpen(false); nav.pop(); nav.toast('Appointment cancelled · refund initiated', 'check-circle-fill'); }}>Yes, cancel it</MButton>
          <div className="spacer-8" />
          <MButton variant="ghost" block onClick={() => setCancelOpen(false)}>Keep appointment</MButton>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenSpecialties, ScreenSpecialtyDocs, ScreenPayment, ScreenApptDetail });

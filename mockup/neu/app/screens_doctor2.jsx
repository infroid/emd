// screens_doctor2.jsx: all specialities, the doctors of one speciality, paying for a visit, one appointment.

const { useState, useEffect, useRef } = React;

// ── Specialities ──────────────────────────────────────────────────────
// Everyday words first, the name on the door second
const SPEC_WORDS = {
  'General medicine': 'General health', Dentistry: 'Teeth and gums', Dermatology: 'Skin, hair and nails', Pediatrics: 'Children', Cardiology: 'Heart', Orthopedics: 'Bones and joints',
  ENT: 'Ear, nose and throat', Ophthalmology: 'Eyes', Psychiatry: 'Mind and mood', Gastroenterology: 'Stomach and gut', Pulmonology: 'Lungs', Neurology: 'Brain and nerves',
  Endocrinology: 'Diabetes and hormones', Nutrition: 'Food and diet', Physiotherapy: 'Movement and muscles', 'General surgery': 'Operations', Nephrology: 'Kidneys', Allergy: 'Allergy',
  Rheumatology: 'Arthritis', Hepatology: 'Liver', Oncology: 'Cancer', Hematology: 'Blood', Immunology: 'Immune system', Radiology: 'Scans and X-rays', Pathology: 'Lab tests',
  Anaesthesiology: 'Anaesthesia', Vascular: 'Blood vessels', Neurosurgery: 'Brain and spine surgery', 'Speech therapy': 'Speech and voice', Geriatrics: 'Older people',
};

// More words people search with, for a clinician to confirm. Signs of an emergency are left out on purpose: they belong to SOS
const SPEC_ALSO = {
  'General medicine': 'fever cold cough flu', Dentistry: 'tooth dental', Dermatology: 'acne rash eczema', Pediatrics: 'child baby', Cardiology: 'bp blood pressure hypertension cholesterol',
  Orthopedics: 'knee pain back pain shoulder pain joint pain fracture', ENT: 'sinus hearing tonsils', Ophthalmology: 'eye vision glasses glaucoma cataract', Psychiatry: 'anxiety depression stress sleep',
  Gastroenterology: 'acidity gas constipation', Pulmonology: 'asthma breathing', Neurology: 'migraine headache', Endocrinology: 'sugar thyroid pcos', Nutrition: 'weight', Physiotherapy: 'back pain',
  Nephrology: 'kidney stone', Allergy: 'dust pollen', Rheumatology: 'joint pain', Hepatology: 'jaundice fatty liver', Hematology: 'anaemia', Geriatrics: 'elderly',
};

function ScreenSpecialties({ nav }) {
  const { SPECIALTIES } = window.DB, [q, setQ] = useState(''), query = q.trim().toLowerCase();
  const word = (s) => SPEC_WORDS[s.label] || s.label, specs = SPECIALTIES.filter((s) => SPEC_WORDS[s.label]);   // the list comes with the most booked first
  const row = (s) => <MRow key={s.label} title={word(s)} sub={word(s) === s.label ? undefined : s.label} onClick={() => nav.push('specialtyDocs', { spec: s.label })} />;
  const byWord = (a, b) => word(a).localeCompare(word(b)), hits = specs.filter((s) => `${s.label} ${word(s)} ${SPEC_ALSO[s.label] || ''}`.toLowerCase().includes(query));
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Specialities" />
      <div className="scroll">
        <MSearch placeholder={`Search ${specs.length} specialities`} value={q} onChange={(e) => setQ(e.target.value)} />
        {query ? <><div className="gap-l" />{hits.length ? <Slab>{hits.map(row)}</Slab>
          : <StateEmpty icon="search" title="No speciality matches" actionLabel="Search all doctors" onAction={() => nav.push('search', { scope: 'doctor' })}>Try a part of the body, such as skin.</StateEmpty>}</> : <>
          <SectionLabel>Most booked</SectionLabel>
          <Slab>{specs.slice(0, 6).map(row)}</Slab>
          <SectionLabel>All others</SectionLabel>
          <Slab>{specs.slice(6).sort(byWord).map(row)}</Slab>
          <SectionLabel>Not a doctor</SectionLabel>
          <Slab>
            <MRow title="Emergency" sub="Opens SOS" danger onClick={() => nav.tab('sos')} />
            <MRow title="Pharmacy" sub="Order medicines" onClick={() => nav.push('pharmacy')} />
          </Slab>
        </>}
      </div>
    </>
  );
}

// ── Doctors of one speciality ─────────────────────────────────────────
function ScreenSpecialtyDocs({ nav, params }) {
  const spec = (params && params.spec) || 'General medicine', [show, setShow] = useState('all'), [filter, setFilter] = useState(false);
  const all = window.DB.docsForSpec(spec).map(enrichDoc), free = all.filter((d) => d.online && d.verified && d.reg);   // free today means you can book them today
  const list = show === 'now' ? free : show === 'top' ? [...all].sort((a, b) => b.ratingNum - a.ratingNum) : all;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={SPEC_WORDS[spec] || spec} sub={`${SPEC_WORDS[spec] && SPEC_WORDS[spec] !== spec ? `${spec}, ` : ''}${free.length} free today`} trailing={<MIconBtn icon="sliders2" ariaLabel="Filters" onClick={() => setFilter(true)} />} />
      <div className="scroll">
        <MSeg label="Show" options={[{ value: 'all', label: 'All' }, { value: 'now', label: 'Free today' }, { value: 'top', label: 'Top rated' }]} value={show} onChange={setShow} />
        <div className="gap-l" />
        {list.length ? <Slab>{list.map((d) => <DocRow key={d.id} d={d} nav={nav} sort={show} />)}</Slab>
          : <StateEmpty icon="clock" title="No one is free today" actionLabel={`Show all ${all.length}`} onAction={() => setShow('all')}>You can still book a time later.</StateEmpty>}
      </div>
      {filter && <DocFilterSheet applied={emptyFilters({ spec, online: show === 'now', ...(show === 'top' && { sort: 'top' }) })} onApply={(filters) => { setFilter(false); nav.push('docResults', { filters }); }} onClose={() => setFilter(false)} />}
    </>
  );
}

// ── Payment ───────────────────────────────────────────────────────────
const PAY_WAYS = [
  { id: 'upi', icon: 'upi', t: 'UPI', s: 'GPay, PhonePe, BHIM' },
  { id: 'card', icon: 'credit-card', t: 'Card', s: 'Visa, Mastercard, RuPay' },
  { id: 'net', icon: 'bank', t: 'Netbanking', s: 'All major banks' },
  { id: 'clinic', icon: 'hospital', t: 'Pay at the clinic', s: 'On the day of your visit' },
];

function ScreenPayment({ nav, params }) {
  const d = params.doc || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0], reg = (window.DB.docCred(d.name) || {}).reg || d.reg;
  const mode = params.mode || 'Video', slot = params.slot || '3:00 PM', day = params.day || 16, dayName = params.dayName || 'Tue', inPerson = mode === 'In person';
  const fee = params.fee || parseInt(String(d.price).replace(/[^\d]/g, ''), 10) + (inPerson ? 25 : 0), platform = 49, discount = 100;
  const total = fee + platform - discount, rs = (n) => `₹${n.toLocaleString('en-IN')}`;
  const [method, setMethod] = useState('upi'), [pay, setPay] = useState('idle'), [slow, setSlow] = useState(false), [info, setInfo] = useState(false), online = useOnline();   // pay: idle | paying | failed
  // One order for this checkout: another try uses it again, so a booking is never charged twice, and success fires once.
  const [order] = useState(() => 'EMD-' + (100000 + Math.floor(Math.random() * 899999))), done = useRef(false);
  // The whole page changes between form, waiting and failed: keep the keyboard and screen reader on it.
  const page = useRef(null), first = useRef(true);
  useEffect(() => {
    if (first.current) { first.current = false; return; }
    if (page.current) page.current.focus({ preventScroll: true });
  }, [pay]);
  useEffect(() => {
    if (pay !== 'paying') return;
    setSlow(false);
    const s = setTimeout(() => setSlow(true), 2200);
    const t = setTimeout(() => {
      if (window.NetSim.offline) { setPay('failed'); return; }
      if (done.current) return;
      done.current = true;
      nav.replace('bookingDone', { ...params, paid: total, method });
    }, window.NetSim.offline ? 900 : 3400);
    return () => { clearTimeout(t); clearTimeout(s); };
  }, [pay]);

  if (pay === 'paying') {
    return (
      <>
        <div className="scroll" ref={page} tabIndex={-1}>
          <div className="moment" role="status" aria-busy="true">
            <span className="spin" aria-hidden="true" style={{ '--s': '116px' }} />
            <h2>{method === 'clinic' ? 'Booking your visit' : `Paying ${rs(total)}`}</h2>
            <p>{slow ? 'The bank is taking longer than usual' : `${PAY_WAYS.find((m) => m.id === method).t}, order ${order}`}</p>
            {slow && <p className="small">If it stays open, we send you an SMS within 30 minutes. Money taken without a booking comes back in 3 to 5 days.</p>}
          </div>
        </div>
        <Foot><MButton variant="quiet" block onClick={() => setPay('idle')}>Cancel this payment</MButton></Foot>
      </>
    );
  }
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Payment" />
      <div className="scroll" ref={page} tabIndex={-1}>
        {pay === 'failed' && <>
          <StateError icon="cloud-slash" title="Payment did not go through">The connection dropped before the bank confirmed, so nothing is booked yet. Your time is kept. Trying again uses the same order, so you are never charged twice.</StateError>
          <div className="btns gap-t">
            <MButton variant="secondary" small onClick={() => nav.toast('The bank shows no charge for this order', 'arrow-repeat')}>Was I charged?</MButton>
            <MButton variant="secondary" small onClick={() => nav.push('supportChat', { topic: `Payment ${order}` })}>Get help</MButton>
          </div>
          <div className="gap-l" />
        </>}
        {!online && pay !== 'failed' && <><OfflineBar>Your time and choice are kept</OfflineBar><div className="gap" /></>}
        <Big label={`${inPerson ? 'Visit to' : `${mode} with`} ${d.name}`} value={rs(total)} />
        <p className="muted gap-t">{mode === 'Chat' ? 'No fixed time, the doctor answers in writing' : `${dayName} ${day} June, ${slot} India time`}</p>
        <div className="gap-l" />
        <Slab choice="Pay with">{PAY_WAYS.filter((m) => m.id !== 'clinic' || inPerson).map((m) => <MRow key={m.id} icon={m.icon} title={m.t} sub={m.s} picked={method === m.id} onClick={() => setMethod(m.id)} />)}</Slab>
        <p className="small muted gap-t">{!inPerson && <>By paying you consent to a {mode === 'Chat' ? 'consultation by chat' : `${mode.toLowerCase()} visit`} with {d.name}{reg ? `, registration ${reg}` : ''}. It cannot replace an exam in person.<br /></>}<b>Not for emergencies, call 112.</b></p>
        <MRow title="Fees and refunds" sub={`${rs(fee)} fee, ${rs(platform)} platform and GST, less ${rs(discount)} insurance`} onClick={() => setInfo(true)} />
      </div>
      <Foot><MButton block disabled={!online} onClick={() => setPay('paying')}>
        {!online ? 'Waiting for connection' : pay === 'failed' ? `Try again, ${rs(total)}` : method === 'clinic' ? 'Book, pay at the clinic' : `Pay ${rs(total)}`}
      </MButton></Foot>
      {info && (
        <BottomSheet title="Fees and refunds" onClose={() => setInfo(false)} foot={<MButton variant="secondary" block onClick={() => setInfo(false)}>Close</MButton>}>
          <KV total rows={[['Doctor’s fee', rs(fee)], ['Platform and GST', rs(platform)], ['Insurance pays', `−${rs(discount)}`], ['Total', rs(total)]]} />
          <div className="gap" />
          <Points items={[
            ['arrow-counterclockwise', 'Cancel free until 2 hours before. The refund takes 3 to 5 days.'],
            ['person-x', 'Automatic full refund if the doctor misses it or the call fails.'],
            ['receipt', 'The invoice, with 18% GST on the platform fee, goes to your records and email.'],
          ]} />
          <p className="small muted gap-t">Order {order} for {window.DB.USER.name}{params.dur === 'async' ? '' : `, ${params.dur || '20 min'}`}</p>
        </BottomSheet>
      )}
    </>
  );
}

// ── One appointment ───────────────────────────────────────────────────
function ScreenApptDetail({ nav, params }) {
  const { APPTS } = window.DB, a = APPTS.find((x) => x.id === params.id) || APPTS[0], doc = apptDoc(a);
  const coming = a.status === 'upcoming', off = a.status === 'cancelled', video = a.mode === 'Video', chat = a.mode === 'Chat', seen = window.DB.ACCESS_LOG.some((x) => x.who === a.doc);
  const [sheet, setSheet] = useState(null), close = () => setSheet(null);   // menu | change | join | test
  const again = () => nav.push('booking', { id: doc.id, doc });
  const cancel = () => { a.status = 'cancelled'; nav.pop(); nav.toast('Visit cancelled'); };
  const ready = a.mode === 'In person' ? 'Come 10 min early with your insurance card.' : 'Find a quiet spot with good internet, and keep your medicines nearby.';
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={<span className="sr">Appointment</span>} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setSheet('menu')} />} />
      {sheet === 'menu' && <MMenu onClose={close} items={[
        coming && !chat ? { icon: 'calendar-plus', label: 'Add to calendar', onClick: () => nav.toast('Added to your calendar', 'calendar-check') } : { divider: true },
        { icon: 'receipt', label: 'Save invoice', onClick: () => nav.toast('Invoice saved to your records', 'receipt') },
        { icon: 'question-circle', label: 'Get help', onClick: () => nav.push('supportChat', { topic: `Visit on ${a.when}` }) },
      ]} />}
      <div className="scroll">
        <Who initials={doc.initials} name={a.doc} sub={`${a.spec}, ${{ Video: 'by video', Voice: 'by voice', Chat: 'by chat' }[a.mode] || `at ${doc.hospital}`}`} />
        <div className="gap" />
        {chat ? <p className="center muted">No fixed time. Write whenever you like, the answer comes later.</p> : <Facts items={[[a.when.split(', ').pop(), apptDay(a).split(' ')[0]], [a.time, 'India time']]} />}
        <div className="gap-l" />
        {coming ? <>
          <Slab>
            {video ? <MRow icon="camera-video" title="Test camera and mic" onClick={() => setSheet('test')} /> : a.mode === 'In person' && <MRow icon="qr-code-scan" title="Check in with ABHA" sub="Skips the forms at the desk" onClick={() => nav.push('abhaScan')} />}
            <MRow icon="share" title="Share records" sub={seen ? 'Recent reports are shared' : undefined} onClick={() => nav.push('share', { what: 'Lipid Panel' })} />
            <MRow icon="calendar4" title={chat ? 'Cancel' : 'Move or cancel'} sub={chat ? 'Free until the doctor answers' : 'Free until 2 hours before'} onClick={() => setSheet('change')} />
          </Slab>
          {!chat && <p className="small muted gap-t">{ready}</p>}
        </> : off ? <p className="center muted"><b>You cancelled this visit</b><br />{a.method === 'clinic' ? 'Nothing was charged' : 'What you paid comes back in 3 to 5 days'}</p> : (
          <Slab>
            <MRow icon="file-earmark-text" title="Visit summary" sub="In your records" onClick={() => nav.push(...recordTo('notes', window.DB.CAT_RECORDS.notes.find(r => r[1].includes(a.doc.split(' ').pop()))))} />
            <MRow icon="pill" title="Prescription" sub="Metformin dose adjusted" onClick={() => nav.push('rxDetail', { id: 1 })} />
          </Slab>
        )}
      </div>
      {coming ? <ApptFoot a={a} nav={nav} onJoin={() => setSheet('join')} /> : (
        <Foot><div className="btns">
          <MButton onClick={again}>{off ? 'Book again' : 'Book a follow-up'}</MButton>
          <MIconBtn icon="chat-dots" ariaLabel={`Message ${a.doc}`} onClick={() => nav.push('chat', { id: doc.id, doc })} />
        </div></Foot>
      )}

      {sheet === 'join' && <PreJoinSheet doctor={doc} appt={a} onCancel={close} onJoin={() => { close(); nav.push('video', { id: doc.id, doc, appt: a }); }} />}
      {sheet === 'test' && <PreJoinSheet test doctor={doc} appt={a} onCancel={close} onJoin={() => { PjMedia.stopAll(); close(); nav.toast('Check done'); }} />}
      {sheet === 'change' && (
        <BottomSheet title={chat ? 'Cancel this chat?' : 'Move or cancel?'} sub={`${chat ? 'Free until the doctor answers.' : `${apptDay(a)}, ${a.time}. Both are free until 2 hours before.`}${a.method === 'clinic' ? '' : ' If you cancel, all you paid comes back in 3 to 5 days.'}`} onClose={close}
          foot={<div className="stack">{!chat && <MButton block onClick={() => { close(); nav.push('booking', { id: doc.id, doc, move: a.id }); }}>Pick another time</MButton>}<MButton variant="secondary" red block onClick={cancel}>{chat ? 'Cancel the chat' : 'Cancel this visit'}</MButton><MButton variant="quiet" block onClick={close}>Keep it</MButton></div>} />
      )}
    </>
  );
}

Object.assign(window, { SPEC_WORDS, SPEC_ALSO, ScreenSpecialties, ScreenSpecialtyDocs, ScreenPayment, ScreenApptDetail });

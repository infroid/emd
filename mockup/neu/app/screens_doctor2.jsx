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
  const word = (s) => SHORT_SPEC[s.label] || s.label, said = (s) => { const full = SPEC_WORDS[s.label]; return [...new Set([word(s).match(/\w+/g).every((w) => full.toLowerCase().includes(w.toLowerCase())) ? full : `${word(s)}, ${full}`, s.label])].join(', '); };   // the full words, and the short one only if they do not hold it
  const specs = SPECIALTIES.filter((s) => SPEC_WORDS[s.label]);   // the list comes with the most booked first
  const shelf = (list) => <Keys big items={list.map((s) => ({ obj: specPic(s.label), label: word(s), s: query && word(s) !== s.label ? s.label : undefined, aria: said(s), onClick: () => nav.push('specialtyDocs', { spec: s.label }) }))} />;
  const byWord = (a, b) => word(a).localeCompare(word(b)), hits = specs.filter((s) => `${s.label} ${word(s)} ${SPEC_WORDS[s.label]} ${SPEC_ALSO[s.label] || ''}`.toLowerCase().includes(query));
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Specialities" />
      <div className="scroll">
        <MSearch placeholder={`Search ${specs.length} specialities`} value={q} onChange={(e) => setQ(e.target.value)} />
        {query ? <><div className="gap-l" />{hits.length ? shelf(hits) : <StateEmpty icon="search" title="No speciality matches" actionLabel="Search all doctors" onAction={() => nav.push('search', { scope: 'doctor' })}>Try a part of the body, such as skin.</StateEmpty>}</> : <>
          <SectionLabel>Most booked</SectionLabel>
          {shelf(specs.slice(0, 6))}
          <SectionLabel>All others</SectionLabel>
          {shelf(specs.slice(6).sort(byWord))}
          <SectionLabel>Not a doctor</SectionLabel>
          <Slab>
            <MRow pic="ambulance" title="Emergency, SOS" danger onClick={() => nav.tab('sos')} />
            <MRow pic="shop" title="Pharmacy" onClick={() => nav.push('pharmacy')} />
          </Slab>
        </>}
      </div>
    </>
  );
}

// ── Doctors of one speciality ─────────────────────────────────────────
function ScreenSpecialtyDocs({ nav, params }) {
  const spec = (params && params.spec) || 'General medicine', [show, setShow] = useState('all'), [filter, setFilter] = useState(false);
  const all = window.DB.docsForSpec(spec).map(enrichDoc), open = all.filter((d) => d.online && d.verified && d.reg);   // available today means you can book them today
  const list = show === 'now' ? open : show === 'top' ? [...all].sort((a, b) => b.ratingNum - a.ratingNum) : all;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={<span className="sr">{SPEC_WORDS[spec] || spec}</span>} trailing={<MIconBtn icon="sliders2" ariaLabel="Filters" onClick={() => setFilter(true)} />} />
      <div className="scroll">
        <Who pic={specPic(spec)} name={SHORT_SPEC[spec] || spec} sub={`${SHORT_SPEC[spec] ? `${spec}, ` : ''}${open.length} available today`} />
        <div className="gap" />
        <MSeg label="Show" options={[{ value: 'all', label: 'All' }, { value: 'now', label: 'Today' }, { value: 'top', label: 'Top rated' }]} value={show} onChange={setShow} />
        <div className="gap-l" />
        {list.length ? <Slab>{list.map((d) => <DocRow key={d.id} d={d} nav={nav} sort={show} />)}</Slab>
          : <StateEmpty icon="clock" title="No one is available today" actionLabel={`Show all ${all.length}`} onAction={() => setShow('all')}>You can still book a time later.</StateEmpty>}
      </div>
      {filter && <DocFilterSheet applied={emptyFilters({ spec, online: show === 'now', ...(show === 'top' && { sort: 'top' }) })} onApply={(filters) => { setFilter(false); nav.push('docResults', { filters }); }} onClose={() => setFilter(false)} />}
    </>
  );
}

// ── Payment ───────────────────────────────────────────────────────────
const PAY_WAYS = [
  { id: 'upi', obj: 'mobile', t: 'UPI', s: 'with GPay, PhonePe or BHIM' },
  { id: 'card', obj: 'card', t: 'Card', s: 'Visa, Mastercard or RuPay' },
  { id: 'net', obj: 'bank', t: 'Netbanking', s: 'with all major banks' },
  { id: 'clinic', obj: 'hospital', t: 'At the clinic', s: 'on the day of your visit' },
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
    const s = setTimeout(() => setSlow(method !== 'clinic'), 2200);   // no bank is asked when you pay at the clinic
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
        <div className="scroll" ref={page} tabIndex={-1} role="status" aria-busy="true">
          <div className="gap-l" />
          <Way from={{ name: 'You', t: 'You' }} to={{ name: d.name, t: d.name }} ride={method === 'clinic' ? 'calendar' : 'cash'} at={slow ? .7 : .4} label={`${method === 'clinic' ? 'Your booking' : 'Your payment'} is on its way to ${d.name}`} />
          <div className="moment">
            <h2>{method === 'clinic' ? 'Booking your visit' : `Paying ${rs(total)}`}</h2>
            <p className="wait"><span className="spin" aria-hidden="true" />{slow ? 'The bank is slow, please wait' : `${PAY_WAYS.find((m) => m.id === method).t}, order ${order}`}</p>
          </div>
          {slow && <><div className="gap-l" /><Signs items={[{ obj: 'mobile', t: 'SMS within 30 minutes' }, { obj: 'cash', t: 'Not booked? Money back in 3 to 5 days' }]} /></>}
        </div>
        <Foot><MButton variant="quiet" block onClick={() => setPay('idle')}>{method === 'clinic' ? 'Cancel this booking' : 'Cancel this payment'}</MButton></Foot>
      </>
    );
  }
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Payment" />
      <div className="scroll" ref={page} tabIndex={-1}>
        {pay === 'failed' && <>
          <StateError icon="cloud-slash" title="Payment did not go through">Nothing is booked yet. Your time is kept, and you are never charged twice.</StateError>
          <div className="btns gap-t">
            <MButton variant="secondary" small onClick={() => nav.toast('The bank shows no charge for this order', 'arrow-repeat')}>Was I charged?</MButton>
            <MButton variant="secondary" small onClick={() => nav.push('supportChat', { topic: `Payment ${order}` })}>Get help</MButton>
          </div>
          <div className="gap-l" />
        </>}
        {!online && pay !== 'failed' && <><OfflineBar>Your time and choice are kept</OfflineBar><div className="gap" /></>}
        <div className="who">
          <Avatar name={d.name} size={88}>{d.initials}</Avatar>
          <h2>{d.name}</h2>
          <p>{mode === 'Chat' ? 'Chat, no fixed time' : <>{inPerson && <>{d.hospital}<br /></>}{`${dayName} ${day} June, ${slot}`}</>}</p>
          <div className="gap-s" /><Big value={rs(total)} />
        </div>
        <div className="gap" />
        <Keys cols={inPerson ? 4 : 3} items={PAY_WAYS.filter((m) => m.id !== 'clinic' || inPerson).map((m) => ({ obj: m.obj, label: m.t, on: method === m.id, aria: `${m.t}, ${m.s}`, onClick: () => setMethod(m.id) }))} />
        <div className="gap-l" />
        <Slab><MRow pic="receipt" title="Fees and refunds" sub={`${rs(fee)} +${rs(platform)} platform −${rs(discount)} insurance`} onClick={() => setInfo(true)} /></Slab>
      </div>
      <Foot>
        <p className="small">{!inPerson && <>You agree to a {mode === 'Chat' ? 'chat consultation' : `${mode.toLowerCase()} visit`} with {reg ? `registered doctor ${reg.replace(' ', '\u00a0')}` : 'this doctor'}. It cannot replace an exam in person.<br /></>}<b>Emergency? Call 112.</b></p>
        <MButton block disabled={!online} onClick={() => setPay('paying')}>{!online ? 'Waiting for connection' : pay === 'failed' ? `Try again, ${rs(total)}` : method === 'clinic' ? 'Book, pay at the clinic' : `Pay ${rs(total)}`}</MButton>
      </Foot>
      {info && (
        <BottomSheet title="Fees and refunds" onClose={() => setInfo(false)} foot={<MButton variant="secondary" block onClick={() => setInfo(false)}>Close</MButton>}>
          <KV total rows={[['Doctor', rs(fee)], ['Platform with 18% GST', rs(platform)], ['Insurance pays', `−${rs(discount)}`], ['Total', rs(total)]]} />
          <div className="gap" />
          <Signs items={[{ obj: 'clock', t: 'Cancel free until 2 hours before' }, { obj: 'cash', t: 'Refund in 3 to 5 days' }, { obj: 'shield', t: 'Full refund if doctor absent or call fails' }]} />
          <div className="gap" />
          <p className="small muted center">Invoice in records and email<br />{`Order ${order}${params.dur === 'async' ? '' : `, ${params.dur || '20 min'}`}`}</p>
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
  const ready = a.mode === 'In person' ? [{ obj: 'clock', t: 'Come 10 min early' }, { obj: 'insurance', t: 'Bring your insurance card' }] : [{ icon: 'volume-mute', t: 'Quiet place' }, video && { icon: 'wifi', t: 'Good internet' }, { icon: 'capsule', t: 'Medicines at hand' }];
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={<span className="sr">Appointment</span>} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setSheet('menu')} />} />
      {sheet === 'menu' && <MMenu onClose={close} items={[
        coming && !chat ? { icon: 'calendar-plus', label: 'Add to calendar', onClick: () => nav.toast('Added to your calendar', 'calendar-check') } : { divider: true },
        { icon: 'receipt', label: 'Save invoice', onClick: () => nav.toast('Invoice saved to your records', 'receipt') },
        { icon: 'question-circle', label: 'Get help', onClick: () => nav.push('supportChat', { topic: `Visit on ${a.when}` }) },
      ]} />}
      <div className="scroll">
        <Who initials={doc.initials} name={a.doc} sub={`${a.spec}, ${a.mode === 'In person' ? `at ${doc.hospital}` : apptHow(a)}`} />
        <div className="gap" />
        {chat ? <p className="center muted">No fixed time. Write whenever you like.</p> : <Facts items={[[a.when.split(', ').pop(), apptDay(a).split(' ')[0]], [a.time, 'India time']]} />}
        <div className="gap-l" />
        {coming ? <>
          <Keys big cols={video || a.mode === 'In person' ? 3 : 2} items={[
            video ? { obj: 'video', label: 'Test the call', aria: 'Test the call, camera and microphone', onClick: () => setSheet('test') } : a.mode === 'In person' && { obj: 'scan', label: 'Check in', aria: 'Check in with ABHA. Skips the forms at the desk', onClick: () => nav.push('abhaScan') },
            { obj: 'records', label: 'Share records', s: seen && 'Shared', aria: seen ? 'Share records. Shared, recent reports' : undefined, onClick: () => nav.push('share', { what: 'Lipid Panel' }) },
            { obj: 'calendar', label: chat ? 'Cancel' : 'Move or cancel', aria: chat ? 'Cancel, free until the doctor answers' : 'Move or cancel, free until 2 hours before', onClick: () => setSheet('change') },
          ]} />
          {!chat && <><div className="gap-l" /><Signs items={ready} /></>}
        </> : off ? <Moment small obj={a.method === 'clinic' ? 'calendar' : 'cash'} title="You cancelled this visit"><p>{a.method === 'clinic' ? 'Nothing was charged' : 'What you paid comes back in 3 to 5 days'}</p></Moment> : (
          <Keys big cols={2} items={[
            { obj: 'stethoscope', label: 'Visit summary', aria: 'Visit summary, in your records', onClick: () => nav.push(...recordTo('notes', window.DB.CAT_RECORDS.notes.find(r => r[1].includes(a.doc.split(' ').pop())))) },
            { obj: 'pillbottle', label: 'Prescription', s: 'Metformin changed', aria: 'Prescription. Metformin changed, dose adjusted', onClick: () => nav.push('rxDetail', { id: 1 }) },
          ]} />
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
        <BottomSheet title={chat ? 'Cancel this chat?' : 'Move or cancel?'} sub={chat ? undefined : `${apptDay(a)}, ${a.time}`} onClose={close}
          foot={<div className="stack">{!chat && <MButton block onClick={() => { close(); nav.push('booking', { id: doc.id, doc, move: a.id }); }}>Pick another time</MButton>}<MButton variant="secondary" red block onClick={cancel}>{chat ? 'Cancel the chat' : 'Cancel this visit'}</MButton><MButton variant="quiet" block onClick={close}>Keep it</MButton></div>}>
          <Signs items={[{ obj: 'clock', t: chat ? 'Free until the doctor answers' : 'Both free until 2 hours before' }, a.method !== 'clinic' && { obj: 'cash', t: 'If you cancel, full refund in 3 to 5 days' }]} />
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { SPEC_WORDS, SPEC_ALSO, ScreenSpecialties, ScreenSpecialtyDocs, ScreenPayment, ScreenApptDetail });

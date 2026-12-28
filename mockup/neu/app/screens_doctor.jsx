// screens_doctor.jsx: a doctor's page, booking a visit, the video visit, chat, appointments.

const { useState, useEffect, useRef } = React;

function ScreenDocProfile({ nav, params }) {
  const d = enrichDoc(params && params.gen || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0]);
  const { SAVED } = window.DB, [saved, setSaved] = useState(SAVED.has(d.id)), ok = d.verified && d.reg, want = params && params.mode;   // the visit type the list was narrowed to
  const book = (mode) => () => nav.push('booking', { id: d.id, doc: d, mode });
  const ways = [['Video', 'video', 'Video', slotWords(d), d.feeVideo], want === 'Voice' && [want, 'phone', 'Voice', '15 minutes', visitFee(d, want)], ['In person', 'hospital', 'In clinic', d.distance && `${d.distance} away`, d.feeClinic]].filter(Boolean);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={<span className="sr">Doctor</span>} trailing={<MIconBtn icon={saved ? 'heart-fill' : 'heart'} ariaLabel={saved ? 'Saved. Tap to remove' : 'Save this doctor'} onClick={() => { SAVED[saved ? 'delete' : 'add'](d.id); setSaved(!saved); nav.toast(saved ? 'Removed from saved' : 'Saved', 'heart'); }} />} />
      <div className="scroll">
        <Who initials={d.initials} name={d.name} sub={`${d.spec}, ${d.hospital}`} />
        <div className="gap" />
        <Facts items={[[d.rating, 'Rating'], [d.reviews, 'Patients'], [d.exp.replace(' yr', ''), 'Years']]} />
        <div className="gap-l" />
        {ok ? <Keys big cols={ways.length} items={ways.map(([mode, obj, label, note, price]) => ({ obj, label, s: <>{note && <>{note}<br /></>}{`₹${price}`}</>, onClick: book(mode) }))} />
          : <Signs items={ways.map(([, obj, label, , price]) => ({ obj, t: `${label}, ₹${price}` }))} />}
        <div className="gap-l" />
        {ok ? <MRow pic="shield" title={`Registered, ${d.reg}`} sub={`Checked ${d.regVerifiedOn}`} />
          : <MBanner tone="warn" title="Not verified yet">Booking opens once their council confirms them.</MBanner>}
        <MDisclosure label="About and training">
          <p>{d.about}</p>
          <KV rows={[['Degree', d.qual], ['College', `${d.college}, ${d.gradYear}`], ['Council', ok ? d.regCouncil : 'Not verified'], d.hprId && ['HPR ID', d.hprId], (d.subspec || []).length > 0 && ['Focus', d.subspec.join(', ')], ['Speaks', d.langs]]} />
        </MDisclosure>
      </div>
      <Foot><div className="btns">
        <MButton disabled={!ok} onClick={book(want)}>{ok ? 'Book a visit' : 'Not open for booking'}</MButton>
        {ok && <MIconBtn icon="chat-dots" ariaLabel={`Message ${d.name}`} onClick={() => nav.push('chat', { id: d.id, doc: d })} />}
      </div></Foot>
    </>
  );
}

const BOOK_DAYS = [['Fri', 12, true], ['Sat', 13, true], ['Mon', 15, false], ['Tue', 16, true], ['Wed', 17, true], ['Thu', 18, false], ['Fri', 19, true]];
// Every slot carries AM or PM and the list only goes up: an unclear time here is a safety problem.
const BOOK_SLOTS = ['9:00 AM', '10:30 AM', '11:15 AM', '1:45 PM', '3:00 PM', '4:30 PM', '5:15 PM', '6:00 PM', '7:45 PM'];

function ScreenBooking({ nav, params }) {
  const d = enrichDoc(params && params.doc || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0]);
  const old = window.DB.APPTS.find((x) => x.id === (params && params.move));   // moving a visit you already have
  const [soonDay, soonAt] = d.nextSlot.split(', '), first = soonDay === 'Today' ? 12 : 13;
  const [mode, setMode] = useState(old ? old.mode : (params && params.mode) || 'Video'), [day, setDay] = useState(first), [slot, setSlot] = useState(soonAt);
  const slotsOn = (n) => (n === first ? [soonAt, ...BOOK_SLOTS.filter((t) => slotMin(t) > slotMin(soonAt))] : BOOK_SLOTS);
  const pickDay = (n) => { setDay(n); if (!slotsOn(n).includes(slot)) setSlot(slotsOn(n)[0]); };
  const chat = mode === 'Chat', dayName = BOOK_DAYS.find((x) => x[1] === day)[0];
  const sel = [{ Video: '20 min', Voice: '15 min', 'In person': '30 min', Chat: 'async' }[mode], visitFee(d, mode)];
  // A time that is already taken by another visit of yours is never bookable.
  const clash = !chat && window.DB.APPTS.find((x) => x !== old && x.mode !== 'Chat' && x.status === 'upcoming' && x.time === slot && x.when.includes(`${day} Jun`));
  const when = `${dayName}, ${day} Jun`, same = old && old.when === when && old.time === slot;
  const moveIt = () => { Object.assign(old, { when, time: slot }); nav.pop(); nav.toast(`Moved to ${dayName} ${day} June, ${slot}`); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={old ? 'Move your visit' : 'Book a visit'} />
      <div className="scroll">
        <MRow lead={<Avatar name={d.name} size={56}>{d.initials}</Avatar>} title={d.name} sub={d.spec} />
        <div className="gap-s" />
        {!old && <MSeg label="Visit type" options={['Video', 'Voice', 'In person', 'Chat']} value={mode} onChange={setMode} />}
        {chat ? <><div className="gap-l" /><Signs items={[{ obj: 'chat', t: 'Written reply' }, { obj: 'clock', t: 'Within 24 hours' }, { obj: 'calendar', t: 'Monday to Saturday' }]} />
          <div className="gap-l" /><MBanner tone="warn">Not for urgent problems. In an emergency call&nbsp;112.</MBanner></> : <>
          <SectionLabel>June</SectionLabel>
          <Days days={BOOK_DAYS.map(([dow, date, free]) => ({ key: date, dow, date, off: !free || date < first, aria: `${dow} ${date} June${free && date >= first ? '' : ', full'}` }))} value={day} onChange={pickDay} />
          <div className="gap" />
          <Times slots={slotsOn(day)} value={slot} onChange={setSlot} /></>}
      </div>
      <Foot note={clash ? <><span className="warn strong">You see {clash.doc} then.</span> <button type="button" className="link" onClick={() => nav.push('apptDetail', { id: clash.id })}>Open that visit</button></> : { Video: '20 minutes, India time', Voice: '15 minutes by phone, India time', 'In person': `30 minutes at ${d.hospital}` }[mode]}>
        {old ? <MButton block disabled={!!clash || same} onClick={moveIt}>{same ? 'This is your time now' : `Move to ${slot}`}</MButton> : <MButton block disabled={!!clash} ariaLabel={`Continue, ₹${sel[1]}${chat ? '' : `, ${dayName} ${day} June, ${slot} India time`}`} onClick={() => nav.push('payment', { id: d.id, doc: d, mode, day, dayName, slot, tz: 'IST', fee: sel[1], dur: sel[0] })}>Continue, ₹{sel[1]}</MButton>}
      </Foot>
    </>
  );
}

function ScreenBookingDone({ nav, params }) {
  const p = params || {}, { DOCTORS, APPTS } = window.DB, d = p.doc || DOCTORS.find((x) => x.id === p.id) || DOCTORS[0];
  const mode = p.mode || 'Video', chat = mode === 'Chat', when = `${p.dayName || 'Tue'}, ${p.day || 16} Jun`, slot = p.slot || '3:00 PM';
  // the visit joins the list, so every screen can show it
  const [id] = useState(() => {
    const same = APPTS.find((x) => x.status === 'upcoming' && x.doc === d.name && x.mode === mode && x.when === when && x.time === slot);
    if (same) return same.id;
    const next = Math.max(...APPTS.map((x) => x.id)) + 1;
    APPTS.push({ id: next, doc: d.name, spec: d.spec, when, time: slot, mode, tone: d.tone, initials: d.initials, status: 'upcoming', method: p.method });
    return next;
  });
  return (
    <>
      <div className="scroll">
        <h1 className="sr">Booking</h1>
        <Moment obj={chat ? 'chat' : 'calendar'} title={chat ? 'Your chat is open' : 'You are booked'}>
          {chat && <p>Write whenever you like</p>}
        </Moment>
        <div className="gap" />
        {!chat && <Facts items={[[`${p.day || 16} Jun`, apptDay({ when, time: slot }).split(' ')[0]], [slot, 'India time']]} />}
        <div className="gap-l" />
        <Slab><MRow lead={<Avatar name={d.name} size={64}>{d.initials}</Avatar>} title={d.name} sub={`${{ Video: 'Video', Voice: 'By phone', Chat: 'Chat' }[mode] || 'In clinic'}, ${p.method === 'clinic' ? `pay ₹${(p.paid || 0).toLocaleString('en-IN')} there` : `paid ${p.paid ? `₹${p.paid.toLocaleString('en-IN')}` : d.price}`}`} /></Slab>
      </div>
      <Foot>
        <MButton block onClick={() => { nav.reset('doctors'); nav.push('appointments'); nav.push('apptDetail', { id }); }}>View appointment</MButton>
        <MButton variant="quiet" block onClick={() => nav.reset('home')}>Go home</MButton>
      </Foot>
    </>
  );
}

// ── Video visit ───────────────────────────────────────────────────────
// Fail-closed: camera and microphone only ever come from a finished check (PreJoinSheet).
// Any other way in, such as a link, opens that check first and captures nothing until it is done.
function ScreenVideoCall({ nav, params }) {
  const { appt, doc, id } = params || {}, [media] = useState(() => PjMedia.checked), d = doc || window.DB.DOCTORS.find((x) => x.id === id) || window.DB.DOCTORS[0];
  const [phase, setPhase] = useState(media ? 'connecting' : 'gated');   // gated | connecting | connected | reconnecting | failed
  const [secs, setSecs] = useState(0), [note, setNote] = useState(''), [more, setMore] = useState(false), [cc, setCc] = useState(false), [both, setBoth] = useState(false);   // both: captions in Hindi and English
  const [mic, setMic] = useState(!!(media && media.mic)), [cam, setCam] = useState(!!(media && media.cam));
  const [agreed, setAgreed] = useState(!!(media && media.recording)), [rec, setRec] = useState(false);
  const [lowbw, setLowbw] = useState('idle');   // idle | offer | on | dismissed
  const connected = phase === 'connected', onHold = phase === 'reconnecting' || phase === 'failed';
  useEffect(() => { PjMedia.checked = null; }, []);   // used up: the next call needs its own check
  useEffect(() => {
    if (phase !== 'connecting') return;
    const t = setTimeout(() => {
      if (pjOffline()) { PjMedia.stopAll(); setCam(false); setMic(false); setRec(false); setPhase('failed'); }
      else { setSecs(0); setPhase('connected'); }
    }, 1500);
    return () => clearTimeout(t);
  }, [phase]);
  useEffect(() => {
    if (!connected) return;
    const t = setInterval(() => setSecs((s) => s + 1), 1000);
    return () => clearInterval(t);
  }, [connected]);
  useEffect(() => { if (!connected && rec) setRec(false); }, [connected]);
  // The network goes: hold the call and capture nothing. It comes back: carry on.
  useEffect(() => {
    if (phase !== 'connected' && phase !== 'reconnecting') return;
    const t = setInterval(() => {
      const off = pjOffline();
      if (off && phase === 'connected') { PjMedia.stopAll(); setRec(false); setMore(false); setPhase('reconnecting'); }
      else if (!off && phase === 'reconnecting') {
        if (cam && !PjMedia.acquire('camera')) setCam(false);   // what was on comes back on, if it still can
        if (mic && !PjMedia.acquire('mic')) setMic(false);
        setPhase('connected'); setNote(lowbw === 'on' ? 'Back again, sound only' : 'Back again'); }
    }, 1000);
    return () => clearInterval(t);
  }, [phase, lowbw, cam, mic]);
  // The demo's weak connection comes a little after the start.
  useEffect(() => { if (connected && secs === 14 && lowbw === 'idle') setLowbw('offer'); }, [secs]);
  useEffect(() => { if (!note) return; const t = setTimeout(() => setNote(''), 5000); return () => clearTimeout(t); }, [note]);
  useEffect(() => () => { PjMedia.stopAll(); }, []);   // leaving the page stops every track
  const leave = (msg, icon) => { PjMedia.stopAll(); setRec(false); nav.pop(); if (msg) nav.toast(msg, icon); };
  const applyJoin = (m) => { PjMedia.checked = null; setCam(!!m.cam); setMic(!!m.mic); setAgreed(!!m.recording); setRec(false); setSecs(0); setPhase('connecting'); };
  const soundOnly = (on) => { if (on) { PjMedia.release('camera'); setCam(false); } setLowbw(on ? 'on' : 'dismissed'); };
  const toggleTrack = (kind) => {
    const isCam = kind === 'camera', set = isCam ? setCam : setMic;
    setNote('');
    if (isCam ? cam : mic) { PjMedia.release(kind); set(false); return; }
    if (!PjMedia.acquire(kind)) { setNote(isCam ? 'Camera is blocked in your browser settings' : 'No microphone found'); return; }
    set(true); if (isCam && lowbw === 'on') setLowbw('dismissed');
  };
  // Something lies over the call: take the call itself out of the tab order.
  const away = onHold ? { inert: '', 'aria-hidden': true } : {}, offer = lowbw === 'offer' && connected;
  const clock = `${Math.floor(secs / 60)}:${String(secs % 60).padStart(2, '0')}`;
  const state = { connecting: 'Connecting…', reconnecting: 'Reconnecting…', connected: lowbw === 'on' ? 'Connected, sound only' : 'Connected' }[phase] || 'Not connected';
  return (
    <>
      <div className="cam" {...away}>
        <h1 className="sr">Video visit</h1>
        <div className="self" role="img" aria-label={`Your camera is ${cam ? 'on' : 'off'}`}>{cam ? <Avatar name={window.DB.USER.name} size={64} /> : <I name="camera-video-off" />}</div>
        <div className="dish" style={{ '--s': cc || offer ? '128px' : '200px' }}><Avatar large name={d.name}>{d.initials}</Avatar></div>
        <div className="stack s">
          <h2>{d.name}</h2>
          <p className="muted num">{note || (connected ? `${clock}${lowbw === 'on' ? ', sound only' : ''}` : state)}</p>
          <div><MStatus tone={rec ? 'amber' : ''}>{rec ? 'Recording' : 'Not recording'}
            {agreed && connected && <button type="button" className="link" aria-label={rec ? 'Stop recording' : 'Start recording'} onClick={() => setRec(!rec)}>{rec ? 'Stop' : 'Start'}</button>}
          </MStatus></div>
          <p className="sr" role="status">{note || state}, {rec ? 'recording' : 'not recording'}</p>
          {lowbw === 'on' && connected && <div><button type="button" className="link" onClick={() => toggleTrack('camera')}>Try video again</button></div>}
        </div>
        {cc && <div className="stack s" aria-live="polite">
          <p>{connected ? 'Triglycerides are only slightly above range, so diet first, no medication yet.' : 'Captions start once you are connected.'}</p>
          {both && connected && <p lang="hi">ट्राइग्लिसराइड थोड़ा ही ज़्यादा है, इसलिए पहले खानपान, अभी कोई दवा नहीं।</p>}
          <p className="small muted">Automatic {both ? 'translation' : 'captions'}, may contain errors</p>
        </div>}
        {offer && <Slab className="pad"><div className="stack" role="alert">
          <MBanner tone="warn" title="Weak connection">Video may freeze. Sound only uses less data. The visit goes on either way.</MBanner>
          <div className="btns"><MButton variant="secondary" small onClick={() => setLowbw('dismissed')}>Keep video</MButton><MButton small onClick={() => soundOnly(true)}>Sound only</MButton></div>
        </div></Slab>}
      </div>
      <div className="cam-keys" {...away}>
        <MIconBtn icon={mic ? 'mic' : 'mic-mute'} on={mic} ariaLabel="Microphone" onClick={() => toggleTrack('mic')} />
        <MIconBtn icon={cam ? 'camera-video' : 'camera-video-off'} on={cam} ariaLabel="Camera" onClick={() => toggleTrack('camera')} />
        <MIconBtn icon="three-dots" ariaLabel="More, captions and chat" onClick={() => setMore(true)} />
        <MIconBtn icon="telephone-x" variant="end" ariaLabel="End the call" onClick={() => leave(connected ? 'Call ended. Notes come once your doctor writes them' : 'You left before connecting')} />
      </div>

      {more && (
        <BottomSheet title={d.name} sub={appt ? `${appt.spec}, ${appt.when}, ${appt.time}` : d.spec} onClose={() => setMore(false)} foot={<MButton variant="quiet" block onClick={() => setMore(false)}>Close</MButton>}>
          <MRow icon="badge-cc" title="Captions" sub={both ? 'English and Hindi' : 'English'} end={<MSwitch label="Captions" on={cc} onChange={(v) => { setCc(v); if (!v) setBoth(false); setMore(false); }} />} />
          <MRow icon="translate" title="Translate" sub="Hindi and English" end={<MSwitch label="Translate" on={both} onChange={(v) => { setBoth(v); if (v) setCc(true); setMore(false); }} />} />
          <MRow icon="chat-dots" title="Chat" onClick={() => { setMore(false); nav.push('chat', { id: d.id, doc: d }); }} />
        </BottomSheet>
      )}
      {phase === 'reconnecting' && (
        <CallHold title="Reconnecting…" text={`Paused at ${clock}. Recording has stopped, nothing is captured. We hold your slot for 10 minutes.`}>
          <MRow icon="volume-up" title="Sound only" sub="Once the call is back" end={<MSwitch label="Sound only once the call is back" on={lowbw === 'on'} onChange={soundOnly} />} />
          <MButton variant="secondary" block onClick={() => leave('You can rejoin within 10 minutes', 'clock-history')}>Leave the call</MButton>
        </CallHold>
      )}
      {phase === 'failed' && (
        <CallHold title="Could not connect" text="Camera, microphone and recording are off. Nothing was captured.">
          <div className="btns"><MButton variant="secondary" onClick={() => leave()}>Leave</MButton><MButton onClick={() => setPhase('gated')}>Try again</MButton></div>
        </CallHold>
      )}
      {phase === 'gated' && <PreJoinSheet doctor={d} appt={appt} onCancel={() => leave()} onJoin={applyJoin} />}
    </>
  );
}

// The call is on hold: a slab lifts over the dimmed call and takes the focus.
function CallHold({ title, text, children }) {
  const box = useRef(null), from = useRef(document.activeElement);
  useEffect(() => {
    const b = box.current && box.current.querySelector('button'), el = from.current;
    if (b) b.focus({ preventScroll: true });
    const behind = [...box.current.parentElement.querySelectorAll('.cam, .cam-keys')];   // after a closing sheet has let go of them
    behind.forEach(x => { x.setAttribute('inert', ''); x.setAttribute('aria-hidden', 'true'); });
    return () => { behind.forEach(x => { x.removeAttribute('inert'); x.removeAttribute('aria-hidden'); }); if (el && el.isConnected) requestAnimationFrame(() => el.focus({ preventScroll: true })); };
  }, []);
  return (
    <>
      <div className="sheet-scrim" />
      <div className="m-dialog" role="alertdialog" aria-modal="true" aria-labelledby="hold-title" aria-describedby="hold-text" ref={box}>
        <div className="stack"><div><h2 className="say" id="hold-title">{title}</h2><p className="muted" id="hold-text">{text}</p></div>{children}</div>
      </div>
    </>
  );
}

// ── Chat ──────────────────────────────────────────────────────────────
const CHAT_SENT = { sending: 'sending…', sent: 'sent', read: 'read' };   // how far a message got, always in words
const CHAT_START = [
  { t: 'Hello, I reviewed your lipid panel. Overall it looks good.', time: '10:02 AM' },
  { me: true, t: 'Thanks doctor! I was worried about the triglycerides.', time: '10:03 AM', status: 'read' },
  { t: 'They are only slightly above range, nothing alarming. Let us adjust your diet before considering medication.', time: '10:04 AM' },
  { me: true, t: 'Sounds good. Should I book a follow-up?', time: '10:05 AM', status: 'read' },
];

function ScreenChat({ nav, params }) {
  const d = params && params.doc || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0];
  const [msgs, setMsgs] = useState(CHAT_START), [draft, setDraft] = useState(''), [attach, setAttach] = useState(false);
  const scRef = useRef(null), box = useRef(null), inCall = nav.stackKeys().includes('video');
  useEffect(() => {
    const end = () => { if (scRef.current) scRef.current.scrollTop = scRef.current.scrollHeight; };
    end();
    if (document.fonts && document.fonts.status !== 'loaded') document.fonts.ready.then(end);   // lines grow when the type arrives
  }, [msgs]);
  const mark = (id, status) => setMsgs((m) => m.map((x) => (x.id === id ? { ...x, status } : x)));
  const deliver = (id, reply) => {
    setTimeout(() => mark(id, 'sent'), 600);
    setTimeout(() => { mark(id, 'read'); if (reply) setMsgs((m) => [...m, { t: reply, time: '1:05 PM' }]); }, 1600);
  };
  const post = (msg, reply) => {
    const id = Date.now() + Math.random(), fail = window.NetSim.offline;
    setMsgs((m) => [...m, { ...msg, id, time: '1:05 PM', me: true, status: fail ? 'failed' : 'sending' }]);
    if (!fail) deliver(id, reply);
  };
  const send = () => {
    if (!draft.trim()) return;
    post({ t: draft.trim() }, 'Yes, book a video follow-up next week and we will check progress.');
    setDraft(''); box.current.focus();
  };
  const retry = (id) => {
    if (window.NetSim.offline) { nav.toast('Still offline. Your message is kept here', 'cloud-slash'); return; }
    mark(id, 'sending'); deliver(id);
  };
  const add = (obj, label, s, aria, t, meta) => ({ obj, label, s, aria, onClick: () => { setAttach(false); post({ t, meta }); } });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={<span className="pair"><Avatar name={d.name} size={34}>{d.initials}</Avatar>{d.name}</span>} sub="Replies by tomorrow, 10 AM"
        trailing={<MIconBtn icon="camera-video" ariaLabel={inCall ? 'Back to the call' : 'Book a video visit'} onClick={() => (inCall ? nav.popTo('video') : nav.push('booking', { id: d.id, doc: d }))} />} />
      <div className="scroll" ref={scRef}>
        <div className="talk" role="log" aria-label={`Chat with ${d.name}`}>
          <p className="when center">Replies Mon to Sat, 9 AM to 6 PM.<br /><button type="button" className="link" onClick={() => nav.push('booking', { id: d.id, doc: d })}>Book an urgent video</button></p>
          <p className="when">Today</p>
          {msgs.map((m, i) => (
            <React.Fragment key={m.id || i}>
              <div className={`bubble ${m.me ? 'me' : ''}`}>{m.meta && <I name="paperclip" />} {m.t}<small>{[m.meta, m.time, CHAT_SENT[m.status]].filter(Boolean).join(', ')}</small></div>
              {m.status === 'failed' && <StateLine icon="cloud-slash" tone="warn" act="Try again" onAct={() => retry(m.id)}>Not sent</StateLine>}
            </React.Fragment>
          ))}
          <StateLine icon="exclamation-triangle" tone="warn" act="Open SOS" onAct={() => nav.tab('sos')}>Chest pain, breathless, heavy bleeding? Do not wait.</StateLine>
        </div>
      </div>
      <div className="talk-bar">
        <MIconBtn icon="plus-lg" ariaLabel="Add a photo, record or PDF" onClick={() => setAttach(true)} />
        <MField ariaLabel="Your message" placeholder="Your message" innerRef={box} value={draft} onChange={(e) => setDraft(e.target.value)} onKeyDown={(e) => e.key === 'Enter' && send()} />
        <MIconBtn icon="send" variant="solid" ariaLabel="Send" disabled={!draft.trim()} onClick={send} />
      </div>
      {attach && (
        <BottomSheet title="Send a file" sub={`It goes to ${d.name} at once. Nothing else is shared.`} onClose={() => setAttach(false)}>
          <Keys big items={[
            add('photo', 'Photo', '10 MB', 'Photo, JPG or PNG, up to 10 MB', 'rash_left_arm.jpg', 'Photo, 2.4 MB'),
            add('lab', 'Lipid Panel', 'View only', 'Lipid Panel from your records, View only', 'Lipid Panel, 10 Jun', 'Record, view only'),
            add('pdf', 'PDF', '25 MB', 'PDF, up to 20 pages and 25 MB', 'Outside_lab_report.pdf', 'PDF, 1.1 MB'),
          ]} />
        </BottomSheet>
      )}
    </>
  );
}

// ── Appointments ──────────────────────────────────────────────────────
const apptAt = (a) => new Date(`${a.when.split(', ').pop()} 2026 ${a.time}`);
const apptDay = (a) => apptAt(a).toLocaleDateString('en-GB', { weekday: 'long', day: 'numeric', month: 'long' }).replace(',', '');
const apptClock = (a, plus) => new Date(+apptAt(a) + plus * 60000).toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' }).replace(/\s/, '\u00a0');
const apptHow = (a) => ({ Video: 'video', Voice: 'by phone', Chat: 'chat' }[a.mode] || 'in clinic');
// a call opens 15 minutes before its time and is held for 10: '' while it is open, else early or late
const apptGate = (a) => { const min = (window.DB.now() - apptAt(a)) / 60000; return min < -15 ? 'early' : min > 10 ? 'late' : ''; };
// the doctor behind a visit, also one who only exists in a speciality list
function apptDoc(a) {
  const { DOCTORS, SPECIALTIES, docsForSpec } = window.DB;
  return DOCTORS.find((d) => d.name === a.doc) || SPECIALTIES.flatMap((s) => docsForSpec(s.label)).find((d) => d.name === a.doc && d.spec === a.spec) || DOCTORS[0];
}
// What you can do about a coming visit: get into it, or write to the doctor
function ApptFoot({ a, nav, onJoin }) {
  const doc = apptDoc(a), video = a.mode === 'Video', place = a.mode === 'In person', shut = !!apptGate(a);
  return (
    <Foot note={video ? `Open from ${apptClock(a, -15)} to ${apptClock(a, 10)}` : undefined}><div className="btns">
      {video && <MButton variant={shut ? 'secondary' : 'primary'} onClick={onJoin}>Join the call</MButton>}
      {place && <MButton onClick={() => nav.toast('Opening directions', 'geo-alt')}>Directions</MButton>}
      {video || place ? <MIconBtn icon="chat-dots" ariaLabel={`Message ${a.doc}`} onClick={() => nav.push('chat', { id: doc.id, doc })} /> : <MButton onClick={() => nav.push('chat', { id: doc.id, doc })}>Message the doctor</MButton>}
    </div></Foot>
  );
}

function ScreenAppointments({ nav }) {
  const { APPTS } = window.DB, [tab, setTab] = useState('upcoming'), [check, setCheck] = useState(false);
  const all = [...APPTS].sort((a, b) => apptAt(a) - apptAt(b)), timed = (a) => a.mode !== 'Chat', coming = all.filter((a) => a.status === 'upcoming').sort((a, b) => timed(b) - timed(a));   // a chat has no time, so it comes last
  const now = tab === 'upcoming', next = now && coming[0], list = now ? coming.slice(1) : all.filter((a) => a.status !== 'upcoming').reverse();
  const open = (a) => nav.push('apptDetail', { id: a.id });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Appointments" />
      <div className="scroll">
        <MSeg label="Show" options={[{ value: 'upcoming', label: 'Upcoming' }, { value: 'past', label: 'Past' }]} value={tab} onChange={setTab} />
        {next && <>
          <div className="gap" />
          <div className="who">
            <Avatar name={next.doc} size={88}>{next.initials}</Avatar>
            <div className="gap-s" />
            {timed(next) ? <Big label={apptDay(next)} value={next.time} /> : <h2>No fixed time</h2>}
            <button type="button" className="under" aria-label={`${next.doc}, ${apptHow(next)}, details`} onClick={() => open(next)}>{next.doc}, {apptHow(next)}<I name="chevron-right" /></button>
          </div>
          <div className="gap-s" />{list.length > 0 && <h2 className="sr">After that</h2>}
        </>}
        {!now && <div className="gap-l" />}
        {list.length > 0 && <Slab>{list.map((a) => <MRow key={a.id} lead={<Avatar name={a.doc} size={60}>{a.initials}</Avatar>} title={a.doc} sub={a.status === 'cancelled' ? 'Cancelled' : !now ? a.spec : timed(a) ? `${a.time}, ${apptHow(a)}` : 'Chat, no fixed time'} end={timed(a) && <Leaf {...window.DB.leafOf(a.when)} />} chev={!timed(a)} ariaLabel={`${a.doc}, ${a.when.replace(',', '')}, ${a.time}, ${a.status === 'cancelled' ? 'Cancelled' : now ? apptHow(a) : a.spec}`} onClick={() => open(a)} />)}</Slab>}
        {!next && !list.length && <StateEmpty icon="calendar4" title={now ? 'No visits coming up' : 'No past visits'} actionLabel={now ? 'Find a doctor' : undefined} onAction={() => nav.tab('doctors')}>{now ? 'A visit you book shows up here.' : 'A visit moves here once it is over.'}</StateEmpty>}
      </div>
      {next && <ApptFoot a={next} nav={nav} onJoin={() => setCheck(true)} />}
      {check && next && <PreJoinSheet doctor={apptDoc(next)} appt={next} onCancel={() => setCheck(false)} onJoin={() => { setCheck(false); nav.push('video', { id: apptDoc(next).id, doc: apptDoc(next), appt: next }); }} />}
    </>
  );
}

// ── Main doctor ───────────────────────────────────────────────────────
function ScreenPcpPicker({ nav }) {
  const { DOCTORS } = window.DB, [q, setQ] = useState(''), [pick, setPick] = useState(window.DB.USER.mainDoc || null), query = q.trim().toLowerCase();
  const list = DOCTORS.filter((d) => `${d.name} ${d.spec} ${d.hospital}`.toLowerCase().includes(query)), doc = DOCTORS.find((d) => d.id === pick);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Main doctor" />
      <div className="scroll">
        <p className="lead">For referrals and shared records.</p>
        <div className="gap" />
        <MSearch placeholder="Name or speciality" value={q} onChange={(e) => setQ(e.target.value)} />
        <div className="gap-l" />
        {list.length ? <Slab choice="Main doctor">{list.map((d) => <MRow key={d.id} lead={<Avatar name={d.name} size={60}>{d.initials}</Avatar>} title={d.name} sub={d.spec} picked={pick === d.id} onClick={() => setPick(d.id)} />)}</Slab>
          : <StateEmpty icon="search" title="No one matches" actionLabel="Clear search" onAction={() => setQ('')}>Try a shorter name.</StateEmpty>}
      </div>
      <Foot><MButton block disabled={!doc} onClick={() => { window.DB.USER.mainDoc = pick; nav.pop(); nav.toast(`${doc.name} is your main doctor`); }}>{doc ? `Choose ${doc.name}` : 'Pick a doctor first'}</MButton></Foot>
    </>
  );
}

Object.assign(window, { ScreenDocProfile, ScreenBooking, ScreenBookingDone, ScreenVideoCall, ScreenChat, ScreenAppointments, ScreenPcpPicker, apptAt, apptDay, apptHow, apptClock, apptGate, apptDoc, ApptFoot });

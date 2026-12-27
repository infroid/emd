// screens_doctor.jsx: a doctor's page, booking a visit, the video visit, chat, appointments.

const { useState, useEffect, useRef } = React;

function ScreenDocProfile({ nav, params }) {
  const d = enrichDoc(params && params.gen || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0]);
  const [saved, setSaved] = useState(false), ok = d.verified && d.reg;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} trailing={<MIconBtn icon={saved ? 'heart-fill' : 'heart'} ariaLabel={saved ? 'Saved. Tap to remove' : 'Save this doctor'} onClick={() => { setSaved(!saved); nav.toast(saved ? 'Removed from saved' : 'Saved', 'heart'); }} />} />
      <div className="scroll">
        <Who initials={d.initials} name={d.name} sub={`${d.spec}, ${d.hospital}`} />
        <div className="gap" />
        <Facts items={[[d.rating, 'Rating'], [d.reviews, 'Patients'], [d.exp.replace(' yr', ''), 'Years']]} />
        <div className="gap-l" />
        <Slab>
          <MRow icon="camera-video" title="Video" sub={d.nextSlot.replace(',', '')} value={`₹${d.feeVideo}`} />
          <MRow icon="hospital" title="In clinic" sub={d.distance ? `${d.distance} away` : undefined} value={`₹${d.feeClinic}`} />
          {ok ? <MRow icon="patch-check" title={`Registered, ${d.reg}`} sub={`Checked on ${d.regVerifiedOn}`} />
            : <MRow icon="hourglass-split" title="Not verified yet" sub="Booking opens once their council confirms them" tone="warn" />}
        </Slab>
        <p className="muted gap-t">{d.about}</p>
        <MDisclosure label="Training and languages">
          <KV rows={[['Degree', d.qual], ['College', `${d.college}, ${d.gradYear}`], ['Council', ok ? d.regCouncil : 'Not verified'], d.hprId && ['HPR ID', d.hprId], (d.subspec || []).length > 0 && ['Focus', d.subspec.join(', ')], ['Speaks', d.langs]]} />
        </MDisclosure>
      </div>
      <Foot><div className="btns">
        <MButton disabled={!ok} onClick={() => nav.push('booking', { id: d.id, doc: d })}>{ok ? 'Book a visit' : 'Not open for booking'}</MButton>
        {ok && <MIconBtn icon="chat-dots" ariaLabel={`Message ${d.name}`} onClick={() => nav.push('chat', { id: d.id, doc: d })} />}
      </div></Foot>
    </>
  );
}

const BOOK_DAYS = [['Mon', 15, false], ['Tue', 16, true], ['Wed', 17, true], ['Thu', 18, false], ['Fri', 19, true]];
// Every slot carries AM or PM and the list only goes up: an unclear time here is a safety problem.
const BOOK_SLOTS = ['9:00 AM', '10:30 AM', '11:15 AM', '1:45 PM', '3:00 PM', '4:30 PM', '5:15 PM', '6:00 PM', '7:45 PM'];

function ScreenBooking({ nav, params }) {
  const d = params && params.doc || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0];
  const [mode, setMode] = useState('Video'), [day, setDay] = useState(16), [slot, setSlot] = useState('4:30 PM');
  const base = parseInt(String(d.price || '450').replace(/[^\d]/g, ''), 10) || 450, dayName = BOOK_DAYS.find((x) => x[1] === day)[0];
  const sel = { Video: ['20 min', base], Voice: ['15 min', Math.max(199, base - 100)], 'In person': ['30 min', base + 150], Chat: ['async', 199] }[mode];
  // A time that is already taken by another visit of yours is never bookable.
  const clash = window.DB.APPTS.find((x) => x.status === 'upcoming' && x.time === slot && x.when.includes(`${day} Jun`));
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={d.name} sub={d.spec} />
      <div className="scroll">
        <MSeg label="Visit type" options={['Video', 'Voice', 'In person', 'Chat']} value={mode} onChange={setMode} />
        <SectionLabel>June</SectionLabel>
        <Days days={BOOK_DAYS.map(([dow, date, free]) => ({ key: date, dow, date, off: !free, aria: `${dow} ${date} June${free ? '' : ', full'}` }))} value={day} onChange={setDay} />
        <SectionLabel>{dayName} {day}</SectionLabel>
        <Times slots={BOOK_SLOTS} value={slot} onChange={setSlot} />
        {clash && <><div className="gap-l" /><MBanner tone="warn" title={`You see ${clash.doc} then`}>Pick another time, or <button type="button" className="link" onClick={() => nav.push('apptDetail', { id: clash.id })}>open that visit</button>.</MBanner></>}
      </div>
      <Foot note={`${dayName} ${day} June, ${slot} India time`}>
        <MButton block disabled={!!clash} onClick={() => nav.push('payment', { id: d.id, doc: d, mode, day, dayName, slot, tz: 'IST', fee: sel[1], dur: sel[0] })}>Continue, ₹{sel[1]}</MButton>
      </Foot>
    </>
  );
}

function ScreenBookingDone({ nav, params }) {
  const p = params || {}, { DOCTORS, APPTS } = window.DB, d = p.doc || DOCTORS.find((x) => x.id === p.id) || DOCTORS[0];
  const mode = p.mode || 'Video', when = `${p.dayName || 'Tue'}, ${p.day || 16} Jun`, slot = p.slot || '3:00 PM';
  // the visit joins the list, so every screen can show it
  const [id] = useState(() => {
    const same = APPTS.find((x) => x.doc === d.name && x.when === when && x.time === slot);
    if (same) return same.id;
    const next = Math.max(...APPTS.map((x) => x.id)) + 1;
    APPTS.push({ id: next, doc: d.name, spec: d.spec, when, time: slot, mode, tone: d.tone, initials: d.initials, status: 'upcoming' });
    return next;
  });
  return (
    <>
      <div className="scroll">
        <Moment obj="calendar" title="You are booked">
          <p>{mode === 'In person' ? 'A visit to' : `${mode} with`} {d.name}<br />{when}, {slot} India time</p>
          <p className="small">{p.method === 'clinic' ? `Pay ₹${(p.paid || 0).toLocaleString('en-IN')} at the clinic` : `Paid ${p.paid ? `₹${p.paid.toLocaleString('en-IN')}` : d.price}`}</p>
        </Moment>
      </div>
      <Foot>
        <MButton block onClick={() => { nav.reset('doctors'); nav.push('appointments'); nav.push('apptDetail', { id }); }}>View appointment</MButton>
        <MButton variant="quiet" block onClick={() => nav.reset('home')}>Go home</MButton>
      </Foot>
    </>
  );
}

function ScreenVideoCall({ nav, params }) {
  const d = params && params.doc || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0];
  // Fail-closed route: media only ever comes from a completed Pre-join check.
  // Direct entry (deep link, chat header, browser Back) gates on the check and
  // captures nothing until it is completed.
  const entered = !!(params && params.media);
  const appt = params && params.appt;
  const [phase, setPhase] = useState(entered ? 'connecting' : 'gated'); // gated|connecting|connected|failed
  const [secs, setSecs] = useState(0);
  const [mic, setMic] = useState(!!(entered && params.media.mic));
  const [cam, setCam] = useState(!!(entered && params.media.cam));
  const [consent, setConsent] = useState(!!(entered && params.media.recording));
  const [rec, setRec] = useState(false);
  const [note, setNote] = useState('');
  const [cc, setCc] = useState(false);
  const [lowbw, setLowbw] = useState('idle'); // idle | offer | on | dismissed
  const connected = phase === 'connected';
  useEffect(() => {
    if (phase !== 'connecting') return;
    const t = setTimeout(() => {
      if (pjOffline()) {
        PjMedia.stopAll(); setCam(false); setMic(false); setRec(false);
        setPhase('failed'); setNote('Couldn’t reach the consultation service. Nothing was captured or recorded.');
      } else { setSecs(0); setPhase('connected'); setNote('Connected.'); }
    }, 1500);
    return () => clearTimeout(t);
  }, [phase]);
  useEffect(() => {
    if (!connected) return;
    const t = setInterval(() => setSecs((s) => s + 1), 1000);
    return () => clearInterval(t);
  }, [connected]);
  useEffect(() => { if (!connected && rec) setRec(false); }, [connected]);
  // Mid-call network watch: offline → reconnecting (nothing captured), back → resume.
  useEffect(() => {
    if (phase !== 'connected' && phase !== 'reconnecting') return;
    const t = setInterval(() => {
      const off = pjOffline();
      if (off && phase === 'connected') { setRec(false); setPhase('reconnecting'); setNote('Connection lost — reconnecting. Recording stopped; nothing is captured while disconnected.'); }
      else if (!off && phase === 'reconnecting') { setPhase('connected'); setNote(lowbw === 'on' ? 'Reconnected — audio-only.' : 'Reconnected — audio and video resumed.'); }
    }, 1000);
    return () => clearInterval(t);
  }, [phase, lowbw]);
  // Deterministic low-bandwidth demo moment shortly after connecting.
  useEffect(() => { if (connected && secs === 14 && lowbw === 'idle') setLowbw('offer'); }, [secs]);
  useEffect(() => () => { PjMedia.stopAll(); }, []);   // leaving the route stops every track
  const leave = (msg, icon) => { PjMedia.stopAll(); setRec(false); nav.pop(); if (msg) nav.toast(msg, icon || 'check-circle'); };
  const applyJoin = (m) => { setCam(!!m.cam); setMic(!!m.mic); setConsent(!!m.recording); setRec(false); setSecs(0); setNote('Connecting…'); setPhase('connecting'); };
  const toggleTrack = (kind) => {
    const isCam = kind === 'camera', on = isCam ? cam : mic, set = isCam ? setCam : setMic;
    if (on) { PjMedia.release(kind); set(false); setNote(isCam ? 'Camera off.' : 'Microphone off.'); return; }
    if (!PjMedia.acquire(kind)) { setNote(isCam ? 'Camera is blocked in browser settings — it stays off.' : 'No microphone available — it stays off.'); return; }
    set(true); setNote(isCam ? 'Camera on.' : 'Microphone on.');
  };
  const mm = Math.floor(secs / 60),ss = String(secs % 60).padStart(2, '0');
  // Something lies over the call: take the call itself out of the tab order.
  const away = phase === 'reconnecting' || phase === 'failed' ? { inert: '', 'aria-hidden': true } : {};
  const tight = cc || (lowbw === 'offer' && connected);   // captions or an offer need the room, so the dish shrinks
  const k = consent ? 46 : 50;                            // six buttons only fit a small phone at 46
  const recState = rec ? 'Recording' : consent ? 'Consent given · not recording' : 'Not recording';
  return (
    <div className="call night">
      <div style={{ flex: 1, minHeight: 0, position: 'relative', display: 'flex', flexDirection: 'column' }} {...away}>
        <div style={{ padding: '60px 16px 0', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <div role="status" aria-live="polite" className="call-pill">
            <span style={{ width: 8, height: 8, borderRadius: 99, background: connected ? 'var(--emd-success)' : phase === 'connecting' || phase === 'reconnecting' ? 'var(--emd-warning)' : 'var(--fg-faint)' }} />
            {connected ? `${mm}:${ss}${lowbw === 'on' ? ' · Audio-only' : ''}` : phase === 'connecting' ? 'Connecting…' : phase === 'reconnecting' ? 'Reconnecting…' : 'Not connected'}
          </div>
          <div className="call-pill"><I name="translate" /> EN ↔ HI</div>
        </div>

        <div className={`cam-well ${cam ? 'on' : ''}`} style={{ position: 'absolute', top: 104, right: 16, width: 70, height: 94, fontSize: 13, fontWeight: 700, fontFamily: 'var(--font-display)' }}>
          {cam ? 'AP' : <I name="camera-video-off" style={{ fontSize: 18, opacity: .7 }} />}
        </div>

        <div aria-hidden="true" style={{ flex: 1, minHeight: 0, display: 'grid', placeItems: 'center', paddingTop: tight ? 0 : 40 }}>
          <div className="call-dish" style={{ position: 'relative', top: 0, left: 0, margin: 0, display: 'grid', placeItems: 'center', width: tight ? 132 : 204, height: tight ? 132 : 204 }}>
            <Avatar tone={d.tone} size={tight ? 90 : 138} radius={99}>{d.initials}</Avatar>
          </div>
        </div>

        <div style={{ padding: '0 16px 18px', textAlign: 'center' }}>
          <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 20, margin: 0 }}>{d.name}</h2>
          <p style={{ fontSize: 12, color: 'var(--fg-2)', margin: '4px 0 0' }}>{d.spec} consult{appt ? ` · ${appt.when}, ${appt.time}` : ''} · TPG 2020</p>
          <span role="status" aria-live="polite" className={`call-pill ${rec ? 'rec' : ''}`} style={{ marginTop: 10 }}>
            <I name={rec ? 'record-circle' : 'record-circle'} style={{ fontSize: 11 }} />{recState}
          </span>
          {lowbw === 'on' && connected && <div style={{ marginTop: 10 }}><button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => { setLowbw('dismissed'); toggleTrack('camera'); }}>Try video again</button></div>}
          <p aria-live="polite" role="status" style={{ fontSize: 11.5, color: 'var(--fg-2)', margin: '8px 0 0', minHeight: 14 }}>{note}</p>
        </div>
      </div>

      {cc && <div aria-live="polite" className="reply-bubble" style={{ margin: '0 16px 14px', textAlign: 'center' }}>
        <p style={{ margin: 0, fontSize: 13, lineHeight: 1.4, textWrap: 'balance' }}><b>{d.name}:</b> {connected ? '…triglycerides are only slightly above range — we adjust diet first, no medication yet.' : 'Captions appear once the call connects.'}</p>
        <small style={{ fontSize: 11, textWrap: 'balance' }}>Live captions · English · auto-generated, may contain errors</small>
      </div>}
      {lowbw === 'offer' && connected &&
      <div role="alert" className="card-soft unsure" style={{ margin: '0 16px 16px' }}>
          <p style={{ margin: 0, fontSize: 12.5, fontWeight: 700, display: 'flex', gap: 6, alignItems: 'center' }}><I name="reception-2" style={{ color: 'var(--warn-fg)' }} />Poor connection detected</p>
          <p style={{ margin: '4px 0 10px', fontSize: 12, color: 'var(--fg-2)', lineHeight: 1.45 }}>Video may freeze. Audio-only uses far less data — the consultation continues either way.</p>
          <div style={{ display: 'flex', gap: 10 }}>
            <MButton variant="primary" block onClick={() => { PjMedia.release('camera'); setCam(false); setLowbw('on'); setNote('Audio-only — your video is off, the call continues.'); }}>Go audio-only</MButton>
            <MButton variant="secondary" block onClick={() => { setLowbw('dismissed'); setNote('Keeping video — quality may vary.'); }}>Keep video</MButton>
          </div>
        </div>
      }
      <div className="call-deck" style={{ gap: 9 }} {...away}>
        <CallBtn size={k} icon={mic ? 'mic' : 'mic-mute'} on={mic} label={`Microphone ${mic ? 'on' : 'off'}`} checked={mic} onClick={() => toggleTrack('mic')} />
        <CallBtn size={k} icon={cam ? 'camera-video' : 'camera-video-off'} on={cam} label={`Camera ${cam ? 'on' : 'off'}`} checked={cam} onClick={() => toggleTrack('camera')} />
        {consent && <CallBtn size={k} icon={rec ? 'record-circle' : 'record-circle'} on={rec} label={rec ? 'Recording on' : 'Recording off'} checked={rec}
          onClick={() => { if (!connected) { setNote('Recording can only start once the call is connected.'); return; } const n = !rec; setRec(n); setNote(n ? 'Recording started.' : 'Recording stopped.'); }} />}
        <CallBtn size={k} icon={cc ? 'badge-cc' : 'badge-cc'} on={cc} label={`Live captions ${cc ? 'on' : 'off'}`} checked={cc} onClick={() => { const n = !cc; setCc(n); setNote(n ? 'Live captions on — English (beta).' : 'Live captions off.'); }} />
        <CallBtn size={k} icon="chat-square-text" label="Open chat" onClick={() => nav.push('chat', { id: d.id })} />
        <button aria-label="End call" onClick={() => leave(connected ? 'Call ended · notes saved to vault' : 'Left before connecting')} className="call-btn end" style={{ width: k + 10, height: k + 10, flexShrink: 0 }}>
          <I name="telephone-x" />
        </button>
      </div>

      {phase === 'reconnecting' &&
      <CallHold label="Reconnecting" icon="arrow-repeat" title="Reconnecting…" actions={
        <div style={{ display: 'flex', flexDirection: 'column', gap: 10, marginTop: 14 }}>
          <button type="button" className="m-btn secondary block pick" aria-pressed={lowbw === 'on'} onClick={() => { PjMedia.release('camera'); setCam(false); setLowbw('on'); }}>Resume audio-only when back</button>
          <MButton variant="danger" block icon="telephone-x" onClick={() => leave('Left while reconnecting — rejoin within 10 min from Appointments', 'clock-history')}>Leave call</MButton>
        </div>}>
        <p style={{ fontSize: 13, color: 'var(--fg-2)', margin: 0, lineHeight: 1.5 }}>The call paused at {mm}:{ss}. Your slot is held for 10 minutes and {d.name} can see you dropped. Recording stopped — nothing is captured while disconnected.</p>
        <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '8px 0 0', lineHeight: 1.45 }}>Prototype: flip the offline toggle on the stage toolbar to restore — the call resumes by itself.</p>
      </CallHold>
      }

      {phase === 'failed' &&
      <CallHold label="Connection failed" icon="wifi-off" title="Couldn’t connect" actions={
        <div style={{ display: 'flex', gap: 10, marginTop: 14 }}>
          <MButton variant="secondary" block onClick={() => leave()}>Leave</MButton>
          <MButton variant="primary" block icon="arrow-repeat" onClick={() => { setNote(''); setPhase('gated'); }}>Try again</MButton>
        </div>}>
        <p style={{ fontSize: 13, color: 'var(--fg-2)', margin: 0, lineHeight: 1.5 }}>Camera, mic and recording are all off and nothing was captured. Check your connection and try the pre-join check again.</p>
      </CallHold>
      }

      {phase === 'gated' &&
      <PreJoinSheet doctor={d} appt={appt} onCancel={() => leave()} onJoin={applyJoin} />
      }
    </div>);

}
function CallBtn({ icon, on = true, onClick, label, checked, size = 50 }) {
  const sw = checked !== undefined;
  return <button onClick={onClick} aria-label={label} role={sw ? 'switch' : undefined} aria-checked={sw ? !!checked : undefined} title={label} className={`call-btn ${on ? 'on' : ''}`} style={{ width: size, height: size, flexShrink: 0 }}><I name={icon} /></button>;
}

// The call is on hold: a slab lifts over the dimmed call and takes the focus. Everything behind it is inert.
function CallHold({ label, icon, title, children, actions }) {
  const box = useRef(null), from = useRef(document.activeElement);
  useEffect(() => {
    const b = box.current && box.current.querySelector('button'), el = from.current;
    if (b) b.focus({ preventScroll: true });
    return () => { if (el && el.isConnected) requestAnimationFrame(() => el.focus({ preventScroll: true })); };
  }, []);
  return (
    <React.Fragment>
      <div className="sheet-scrim" />
      <div className="m-dialog" role="alertdialog" aria-modal="true" aria-label={label} ref={box} style={{ textAlign: 'center' }}>
        <I name={icon} style={{ fontSize: 28, color: 'var(--fg-2)' }} />
        <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 18, margin: '8px 0' }}>{title}</h3>
        {children}
        {actions}
      </div>
    </React.Fragment>);
}

function ScreenChat({ nav, params }) {
  const d = params && params.doc || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0];
  const dr = d.name;
  const [msgs, setMsgs] = useState([
  { me: false, t: `Hi Aarav, I reviewed your lipid panel. Overall it looks good.`, time: '10:02' },
  { me: true, t: 'Thanks doctor! I was worried about the triglycerides.', time: '10:03', status: 'read' },
  { me: false, t: `They're only slightly above range — nothing alarming. Let's adjust your diet before considering medication.`, time: '10:04' },
  { me: true, t: 'Sounds good. Should I book a follow-up?', time: '10:05', status: 'read' }]
  );
  const [draft, setDraft] = useState('');
  const [attach, setAttach] = useState(false);
  const scRef = useRef(null);
  useEffect(() => {
    const end = () => { if (scRef.current) scRef.current.scrollTop = scRef.current.scrollHeight; };
    end();
    if (document.fonts && document.fonts.status !== 'loaded') document.fonts.ready.then(end);   // lines grow when the type arrives
  }, [msgs]);
  // Delivery lifecycle: sending → sent → read, each stated in words — never colour alone.
  const deliver = (id, reply) => {
    setTimeout(() => setMsgs((m) => m.map((x) => x.id === id ? { ...x, status: 'sent' } : x)), 600);
    setTimeout(() => setMsgs((m) => {
      const upd = m.map((x) => x.id === id ? { ...x, status: 'read' } : x);
      return reply ? [...upd, { me: false, t: reply, time: '10:06' }] : upd;
    }), 1600);
  };
  const post = (msg, reply) => {
    const id = Date.now() + Math.random();
    const fail = window.NetSim.offline;
    setMsgs((m) => [...m, { ...msg, id, time: '10:06', me: true, status: fail ? 'failed' : 'sending' }]);
    if (!fail) deliver(id, reply);
  };
  const send = () => {
    if (!draft.trim()) return;
    post({ t: draft.trim() }, 'Yes — book a video follow-up next week and we\u2019ll check progress.');
    setDraft('');
  };
  const retry = (id) => {
    if (window.NetSim.offline) { nav.toast('Still offline — the message stays here unsent', 'cloud-slash'); return; }
    setMsgs((m) => m.map((x) => x.id === id ? { ...x, status: 'sending' } : x));
    deliver(id);
  };
  const sendAttach = (name, meta) => { setAttach(false); post({ att: { name, meta } }); };
  const stText = { sending: 'Sending…', sent: 'Sent ✓', read: 'Read ✓✓' };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />}
      title={<span style={{ display: 'inline-flex', alignItems: 'center', gap: 8 }}><Avatar tone={d.tone} size={28} radius={9} style={{ fontSize: 11 }}>{d.initials}</Avatar><span style={{ display: 'inline-flex', flexDirection: 'column', alignItems: 'flex-start', lineHeight: 1.15 }}>{dr}<small style={{ fontSize: 12, fontWeight: 600, color: 'var(--fg-muted)' }}>Replies within 24 h · Mon–Sat</small></span></span>}
      trailing={<MIconBtn icon="camera-video" ariaLabel="Start video consult" onClick={() => nav.push('video', { id: d.id })} />} />
      <div className="scroll chat-scroll" ref={scRef} style={{ background: 'var(--bg-2)' }}>
        <MBanner tone="warn" title="Not for emergencies">Chest pain, breathlessness or heavy bleeding? Don’t wait for a reply.
          <span style={{ display: 'flex', gap: 8, marginTop: 8 }}>
            <button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => nav.tab('sos')}>Open SOS</button>
            <button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => nav.push('booking', { id: d.id, doc: d })}>Book urgent video</button>
          </span>
        </MBanner>
        <p className="muted center" style={{ fontSize: 11.5, margin: '10px 8px 0', lineHeight: 1.5 }}>Mon–Sat, 9 AM–6 PM IST · reply by <b>tomorrow 10 AM</b></p>
        <div className="chat-day">Today</div>
        {msgs.map((m, i) => (
          <React.Fragment key={m.id || i}>
            <div className={`bubble ${m.me ? 'me' : 'them'}`} style={{ overflowWrap: 'anywhere' }}>
              {m.att ? <span style={{ display: 'inline-flex', gap: 8, alignItems: 'center' }}><I name="paperclip" style={{ fontSize: 15 }} /><span><b style={{ display: 'block', fontSize: 12.5 }}>{m.att.name}</b><span style={{ fontSize: 12 }}>{m.att.meta}</span></span></span> : m.t}
              <span className="time">{m.time}{m.me && m.status && m.status !== 'failed' ? ` · ${stText[m.status]}` : ''}</span>
            </div>
            {m.me && m.status === 'failed' && (
              <div style={{ textAlign: 'right', margin: '-10px 0 -6px' }}>
                <button onClick={() => retry(m.id)} style={{ border: 0, background: 'transparent', color: 'var(--warn-fg)', fontSize: 11.5, fontWeight: 700, display: 'inline-flex', gap: 5, alignItems: 'center', cursor: 'pointer', minHeight: 44, padding: '0 6px', borderRadius: 12, fontFamily: 'var(--font-body)' }}>
                  <I name="exclamation-triangle" />Not sent — tap to retry
                </button>
              </div>
            )}
          </React.Fragment>
        ))}
      </div>
      <div className="chat-bar">
        <MIconBtn icon="plus" ariaLabel="Attach" onClick={() => setAttach(true)} />
        <input placeholder="Message…" aria-label="Message" value={draft} onChange={(e) => setDraft(e.target.value)} onKeyDown={(e) => e.key === 'Enter' && send()} />
        <MIconBtn icon="send" variant="solid" ariaLabel="Send" onClick={send} />
      </div>
      {attach && (
        <BottomSheet title="Attach to this chat" sub={`${dr} sees it with your next message — nothing shares from your vault unless you pick it`} onClose={() => setAttach(false)}>
          <MList>
            <MRow icon="image" iconTone="blue" title="Photo" sub="Symptom photo · JPG/PNG up to 10 MB" onClick={() => sendAttach('rash_left_arm.jpg', 'Photo · JPG · 2.4 MB')} />
            <MRow icon="file-earmark-medical" iconTone="teal" title="Record from your vault" sub="e.g. Lipid Panel · shared view-only" onClick={() => sendAttach('Lipid Panel — 10 Jun', 'Vault record · view-only')} />
            <MRow icon="file-earmark-pdf" iconTone="red" title="PDF document" sub="Up to 20 pages · 25 MB" onClick={() => sendAttach('Outside_lab_report.pdf', 'PDF · 1.1 MB')} />
          </MList>
        </BottomSheet>
      )}
    </React.Fragment>);

}

function ScreenAppointments({ nav }) {
  const { APPTS } = window.DB;
  const [tab, setTab] = useState('upcoming');
  const [preJoin, setPreJoin] = useState(null);
  const joinRefs = useRef({});
  const closePreJoin = () => { const id = preJoin && preJoin.id; setPreJoin(null); setTimeout(() => { const el = joinRefs.current[id]; el && el.focus(); }, 0); };
  const list = APPTS.filter((a) => a.status === tab);
  const docOf = (a) => window.DB.DOCTORS.find((x) => x.initials === a.initials) || window.DB.DOCTORS[0];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Appointments" />
      <div className="scroll">
        <MSeg options={[{ value: 'upcoming', label: 'Upcoming' }, { value: 'past', label: 'Past' }]} value={tab} onChange={setTab} />
        <div className="spacer-16" />
        <div className="stack-12">
          {list.map((a) =>
          <div key={a.id} className="card-soft">
              <button onClick={() => nav.push('apptDetail', { id: a.id })} className="gl-appt" aria-label={`${a.doc}, ${a.spec}, ${a.when} at ${a.time} IST, ${a.mode}`}>
                <span className="gl-date" style={{ width: 52, height: 58 }}>{/^[A-Z]/.test(a.when) && <b>{a.when.slice(0, 3).toUpperCase()}</b>}<span>{(a.when.match(/\d+/) || [''])[0]}</span><em>{(a.when.match(/[A-Z][a-z]{2}$/) || [''])[0]}</em></span>
                <span style={{ flex: 1, minWidth: 0 }}>
                  <span className="gl-num" style={{ fontSize: 18, display: 'block' }}>{a.time}</span>
                  <span style={{ display: 'block', fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, color: 'var(--fg-1)', marginTop: 4, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{a.doc}</span>
                  <span style={{ display: 'block', fontSize: 12.5, color: 'var(--fg-muted)', marginTop: 1 }}>{a.spec}</span>
                </span>
                <span style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-end', gap: 8, flexShrink: 0 }}>
                  <MStatus tone={a.mode === 'Video' ? 'blue' : 'purple'} dot={false}><I name={a.mode === 'Video' ? 'camera-video' : 'hospital'} />{a.mode === 'Video' ? 'Video' : 'Clinic'}</MStatus>
                  {tab === 'upcoming' && a.mode === 'Video' && <span style={{ fontSize: 12, color: 'var(--fg-muted)', fontWeight: 600 }}>Join −15 min</span>}
                </span>
              </button>
              {tab === 'upcoming' &&
            <div style={{ display: 'flex', gap: 8, marginTop: 10 }}>
                  {a.mode === 'Video' ?
              <MButton variant="primary" block icon="camera-video" innerRef={(el) => joinRefs.current[a.id] = el} onClick={() => setPreJoin(a)}>Join call</MButton> :
              <MButton variant="primary" block icon="geo-alt" onClick={() => nav.toast('Directions to ' + a.doc, 'geo-alt')}>Directions</MButton>}
                  <MButton variant="secondary" icon="chat-dots" ariaLabel="Message doctor" onClick={() => nav.push('chat', { id: docOf(a).id })} />
                </div>
            }
              {tab === 'past' &&
            <div style={{ display: 'flex', gap: 8, marginTop: 10 }}>
                  <MButton variant="secondary" block icon="file-earmark-text" onClick={() => nav.push('recordDetail', { cat: 'notes', i: 2 })}>Visit summary</MButton>
                  <MButton variant="secondary" block icon="arrow-repeat" onClick={() => nav.push('booking', { id: docOf(a).id })}>Rebook</MButton>
                </div>
            }
            </div>
          )}
          {list.length === 0 && <p className="muted center" style={{ padding: 30 }}>No {tab} appointments.</p>}
        </div>
      </div>
      {preJoin &&
      <PreJoinSheet doctor={docOf(preJoin)} appt={preJoin}
      onCancel={closePreJoin}
      onJoin={(m) => { setPreJoin(null); nav.push('video', { id: docOf(preJoin).id, media: m, appt: preJoin }); }} />
      }
    </React.Fragment>);

}

function ScreenPcpPicker({ nav }) {
  const { DOCTORS } = window.DB;
  const [q, setQ] = useState('');
  const query = q.trim().toLowerCase();
  const list = query ?
  DOCTORS.filter((d) => d.name.toLowerCase().includes(query) || d.spec.toLowerCase().includes(query)) :
  DOCTORS;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Select your doctor" />
      <div className="scroll">
        <p style={{ fontSize: 13.5, color: 'var(--fg-muted)', lineHeight: 1.5, margin: '0 0 12px' }}>
          Pick your primary care provider for referrals and shared records.
        </p>
        <MSearch placeholder="Search doctor by name" value={q} onChange={(e) => setQ(e.target.value)} />

        <div className="spacer-16" />
        <SectionLabel>{query ? `${list.length} result${list.length === 1 ? '' : 's'}` : 'Your doctors'}</SectionLabel>
        <MList style={{ marginTop: 8 }}>
          {list.map((d) =>
          <MRow key={d.id}
          leading={<Avatar tone={d.tone} size={40} radius={13}>{d.initials}</Avatar>}
          title={d.name} sub={`${d.spec} · ${d.hospital}`}
          onClick={() => {nav.toast(`${d.name} set as your doctor`, 'check-circle');nav.pop();}} />
          )}
        </MList>
        {list.length === 0 &&
        <p className="muted center" style={{ padding: 30 }}>No doctors match “{q}”.</p>
        }
      </div>
    </React.Fragment>);

}

Object.assign(window, { ScreenDocProfile, ScreenBooking, ScreenBookingDone, ScreenVideoCall, ScreenChat, ScreenAppointments, ScreenPcpPicker });
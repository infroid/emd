// screens_doctor.jsx — find a doctor, profile, booking + confirm, video call, chat, appointments.

const { useState, useEffect, useRef } = React;

// ScreenDoctors moved to screens_doctor_search.jsx (comprehensive filterable search).

function ScreenDocProfile({ nav, params }) {
  const d = enrichDoc(params && params.gen || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0]);
  const stats = [['star-fill', d.rating, 'Rating'], ['people-fill', d.reviews, 'Patients'], ['briefcase-fill', d.exp, 'Experience'], ['translate', d.langs, 'Speaks']];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Doctor" trailing={<MIconBtn icon="heart" ariaLabel="Save doctor to favourites" onClick={() => nav.toast('Saved to favourites', 'heart-fill')} />} />
      <div className="scroll">
        <section className="gl-card" style={{ marginBottom: 12 }}>
          <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
            <Avatar tone={d.tone} size={58} radius={18}>{d.initials}</Avatar>
            <div style={{ flex: 1, minWidth: 0 }}>
              <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 18, margin: 0, color: 'var(--fg-1)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', textTransform: 'none', letterSpacing: '-.01em' }}>{d.name}</h2>
              <p style={{ fontSize: 13, color: 'var(--fg-muted)', margin: '1px 0 5px' }}>{d.spec} · {d.hospital}</p>
              {d.verified && d.reg
                ? <MStatus tone="green" dot={false} style={{ textTransform: 'none', letterSpacing: 0 }}><I name="patch-check-fill" />{d.reg}</MStatus>
                : <MStatus tone="gray" dot={false} style={{ textTransform: 'none', letterSpacing: 0 }}><I name="hourglass-split" />Not verified</MStatus>}
              {d.online && <MStatus tone="blue" style={{ marginLeft: 6, textTransform: 'none', letterSpacing: 0 }}>Online</MStatus>}
            </div>
          </div>
          <div style={{ borderTop: '1px solid var(--border-1)', marginTop: 12, paddingTop: 12 }}>
            <GFacts items={[[d.rating, 'Rating', 'star-fill'], [d.reviews, 'Patients'], [d.exp.replace(' yr', 'y'), 'Exp.'], [d.langs.replace(/ /g, ''), 'Speaks']]} />
          </div>
        </section>

        <SectionLabel>Credentials</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 8 }}>
          <div className="kv"><span className="k">Degree</span><span className="v">{d.qual}</span></div>
          <div className="kv"><span className="k">College</span><span className="v">{d.college} · {d.gradYear}</span></div>
          <div className="kv"><span className="k">Registration</span><span className="v">{d.verified && d.reg ? `${d.reg} · ${d.regCouncil}` : 'Not verified'}</span></div>
          {d.hprId && <div className="kv"><span className="k">ABDM HPR ID</span><span className="v tnum">{d.hprId}</span></div>}
        </div>
        {d.verified && d.reg && <div className="verify-line" style={{ margin: '0 2px 14px' }}><I name="patch-check-fill" /><span>{window.DB.NMC_LINE} · last checked {d.regVerifiedOn}</span></div>}

        {d.subspec && d.subspec.length > 0 && (
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6, marginBottom: 12 }}>
            {d.subspec.map((s) => <span key={s} className="hi-chip">{s}</span>)}
          </div>
        )}
        <p style={{ fontSize: 13.5, color: 'var(--fg-2)', lineHeight: 1.5, margin: '0 0 14px' }}>{d.about}</p>

        <div className="gl-tiles" style={{ marginBottom: 14 }}>
          <div className="gl-tile sm" style={{ cursor: 'default' }}><span className="gl-cap"><I name="camera-video-fill" style={{ color: 'var(--gl-meds)', marginRight: 5 }} />Video · 20 min</span><span className="gl-num">₹{d.feeVideo}</span></div>
          <div className="gl-tile sm" style={{ cursor: 'default' }}><span className="gl-cap"><I name="hospital-fill" style={{ color: 'var(--gl-bp)', marginRight: 5 }} />In clinic</span><span className="gl-num">₹{d.feeClinic}</span></div>
        </div>

        {d.verified && d.reg ? (
          <div style={{ display: 'flex', gap: 8 }}>
            <MButton variant="primary" block icon="calendar-plus" onClick={() => nav.push('booking', { id: d.id, doc: d })}>Book appointment</MButton>
            <MButton variant="secondary" icon="chat-dots-fill" ariaLabel="Message doctor" onClick={() => nav.push('chat', { id: d.id, doc: d })} />
          </div>
        ) : (
          <React.Fragment>
            <MBanner tone="warn" title="Not open for booking yet">Opens once their registration is confirmed with the State Medical Council.</MBanner>
            <div className="spacer-12" />
            <MButton variant="primary" block icon="lock-fill" disabled style={{ opacity: .5 }}>Booking opens once verified</MButton>
          </React.Fragment>
        )}
      </div>
    </React.Fragment>);

}

// Booking-only single-select chip group: a labelled radiogroup with
// aria-checked chips and a roving tabindex (arrow keys move the selection),
// so AT announces the group and the chosen option — selection is marked by a
// check glyph as well as colour.
function BkRadios({ labelledBy, value, onChange, options, style }) {
  const refs = useRef({});
  const usable = options.filter((o) => !o.disabled);
  const onKey = (e, o) => {
    const dir = e.key === 'ArrowRight' || e.key === 'ArrowDown' ? 1 : e.key === 'ArrowLeft' || e.key === 'ArrowUp' ? -1 : 0;
    if (!dir) return;
    e.preventDefault();
    const next = usable[(usable.indexOf(o) + dir + usable.length) % usable.length];
    onChange(next.value);
    if (refs.current[next.value]) refs.current[next.value].focus();
  };
  return (
    <div role="radiogroup" aria-labelledby={labelledBy} style={style}>
      {options.map((o) => {
        const on = value === o.value;
        return (
          <button type="button" key={o.value} role="radio" aria-checked={on} aria-label={o.aria} disabled={o.disabled}
          ref={(el) => { refs.current[o.value] = el; }} tabIndex={on ? 0 : -1}
          className={`m-chip ${on ? 'active' : ''}`} style={o.style}
          onClick={() => onChange(o.value)} onKeyDown={(e) => onKey(e, o)}>
            {o.content(on)}
          </button>);
      })}
    </div>);
}

function ScreenBooking({ nav, params }) {
  const d = params && params.doc || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0];
  const [mode, setMode] = useState('Video');
  const [day, setDay] = useState(16);
  const [slot, setSlot] = useState('3:00 PM');
  const days = [{ d: 'Mon', n: 15, free: false }, { d: 'Tue', n: 16, free: true }, { d: 'Wed', n: 17, free: true }, { d: 'Thu', n: 18, free: false }, { d: 'Fri', n: 19, free: true }];
  // Every slot carries its meridiem and the list sorts strictly ascending —
  // an ambiguous or out-of-order time here is a patient-safety bug.
  const slots = ['9:00 AM', '10:30 AM', '11:15 AM', '1:45 PM', '3:00 PM', '4:30 PM', '5:15 PM', '6:00 PM', '7:45 PM'];
  const dayName = (days.find((x) => x.n === day) || { d: 'Tue' }).d;
  const chk = <I name="check-lg" style={{ fontSize: 13 }} aria-hidden="true" />;
  const P = usePatient();
  const pName = (P && P.active && P.active.name) || 'You';
  const base = parseInt(String(d.price || '450').replace(/[^\d]/g, ''), 10) || 450;
  const MODES = { Video: { dur: '20 min', fee: base }, Voice: { dur: '15 min', fee: Math.max(199, base - 100) }, 'In person': { dur: '30 min', fee: base + 150 }, Chat: { dur: 'async', fee: 199 } };
  const sel = MODES[mode] || MODES.Video;
  // Conflict check against existing upcoming appointments — same date + time.
  const clashAt = (dd, s) => window.DB.APPTS.find((x) => x.status === 'upcoming' && x.time === s && x.when.includes(`${dd} Jun`));
  const clash = clashAt(day, slot);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={<h1>Book appointment</h1>} />
      <div className="scroll">
        <DocCard initials={d.initials} avatarTone={d.tone} name={d.name} role={`${d.spec} · ${d.hospital}`} rating={`${d.rating} (${d.reviews})`} distance={d.distance} price={d.price} online={d.online} />

        <h2 className="eyebrow" id="bk-h-mode" style={{ margin: '16px 0 10px' }}>Consultation mode</h2>
        <BkRadios labelledBy="bk-h-mode" value={mode} onChange={setMode} style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginBottom: 16 }}
        options={['Video', 'Voice', 'In person', 'Chat'].map((m) => ({ value: m, content: (on) => <React.Fragment>{on && chk}{m}</React.Fragment> }))} />
        <p className="muted" style={{ fontSize: 12, margin: '-6px 0 16px', lineHeight: 1.5 }}><I name={mode === 'Chat' ? 'chat-left-text' : 'clock'} aria-hidden="true" /> {mode === 'Chat' ? `Async chat · ₹${sel.fee} · replies within 24 h — never for urgent problems` : `${sel.dur} slot · ₹${sel.fee}${mode === 'In person' ? ` · at ${d.hospital}` : ' · notes sync to vault'}`}</p>

        <h2 className="eyebrow" id="bk-h-date" style={{ margin: '6px 0 10px' }}>Date · June, next week</h2>
        <BkRadios labelledBy="bk-h-date" value={day} onChange={setDay} style={{ display: 'grid', gridTemplateColumns: 'repeat(5, 1fr)', gap: 8 }}
        options={days.map((dd) => ({ value: dd.n, disabled: !dd.free, aria: `${dd.d} ${dd.n} June${dd.free ? '' : ' — no slots'}`,
          style: { flexDirection: 'column', gap: 2, padding: '10px 0', opacity: dd.free ? 1 : 0.4, justifyContent: 'center' },
          content: (on) => <React.Fragment><span style={{ fontSize: 12, fontWeight: 600 }}>{dd.d}</span><span style={{ display: 'inline-flex', alignItems: 'center', gap: 3, fontFamily: 'var(--font-display)', fontSize: 16, fontWeight: 800 }}>{on && chk}{dd.n}</span></React.Fragment> }))} />

        <h2 className="eyebrow" id="bk-h-slot" style={{ margin: '20px 0 2px' }}>Available slots · {dayName} {day} Jun</h2>
        <p className="bk-tz"><I name="globe2" aria-hidden="true" /> All times in IST (UTC+5:30)</p>
        <BkRadios labelledBy="bk-h-slot" value={slot} onChange={setSlot} style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 8 }}
        options={slots.map((s) => { const c = clashAt(day, s); return { value: s, aria: c ? `${s} — clashes with your ${c.doc} appointment` : s, style: { justifyContent: 'center', padding: '11px 0', fontSize: 13, ...(c ? { borderColor: 'var(--emd-warning)' } : null) }, content: (on) => <React.Fragment>{on && chk}{c && <I name="exclamation-triangle-fill" style={{ fontSize: 10, color: 'var(--warn-fg)' }} aria-hidden="true" />}{s}</React.Fragment> }; })} />

        <div className="spacer-16" />
        {clash && <React.Fragment>
          <MBanner tone="warn" title="This time clashes with another booking">You already see <b>{clash.doc}</b> ({clash.spec}) on {clash.when} at {clash.time}. Pick a different slot, or manage that appointment first.
            <span style={{ display: 'flex', gap: 8, marginTop: 8 }}><button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => nav.push('apptDetail', { id: clash.id })}>View existing appointment</button></span>
          </MBanner>
          <div className="spacer-12" />
        </React.Fragment>}
        <div className="card-soft" style={{ marginBottom: 12 }}>
          <div className="kv"><span className="k">For</span><span className="v">{pName} (you) · {(window.DB.USER || {}).age} yrs · {(window.DB.USER || {}).sex}</span></div>
          <div className="kv"><span className="k">Mode</span><span className="v">{mode} · {sel.dur}</span></div>
          <div className="kv"><span className="k">When</span><span className="v">{dayName} {day} Jun · {slot} IST (UTC+5:30)</span></div>
          <div className="kv"><span className="k">Fee</span><span className="v">₹{sel.fee} · pay on the next step</span></div>
        </div>
        <MButton variant="primary" block iconRight={clash ? undefined : 'arrow-right'} disabled={!!clash} onClick={() => !clash && nav.push('payment', { id: d.id, doc: d, mode, day, dayName, slot, tz: 'IST', fee: sel.fee, dur: sel.dur })}>{clash ? 'Pick a slot without a clash' : `Continue · ${mode} · ${slot}`}</MButton>
      </div>
    </React.Fragment>);

}

function ScreenBookingDone({ nav, params }) {
  const d = params && params.doc || window.DB.DOCTORS.find((x) => x.id === params.id) || window.DB.DOCTORS[0];
  return (
    <div className="scroll" style={{ padding: '40px 22px', display: 'flex', flexDirection: 'column', minHeight: '100%' }}>
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', textAlign: 'center' }}>
        <div style={{ width: 100, height: 100, borderRadius: '50%', background: 'rgba(124,58,237,.12)', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', animation: 'enterFade .4s ease' }}>
          <I name="calendar-check-fill" style={{ fontSize: 46, color: 'var(--emd-doctor)' }} />
        </div>
        <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 23, margin: '20px 0 8px' }}>You're booked!</h2>
        <p className="muted" style={{ fontSize: 14, maxWidth: 260, lineHeight: 1.5 }}>
          {params.mode || 'Video'} consult with <strong style={{ color: 'var(--fg-1)' }}>{d.name}</strong> on {params.dayName || 'Tue'} {params.day || 16} Jun at {params.slot || '3:00 PM'} IST.
        </p>
        <div className="card-soft" style={{ width: '100%', marginTop: 20, textAlign: 'left' }}>
          <div className="kv"><span className="k">Doctor</span><span className="v">{d.name}</span></div>
          <div className="kv"><span className="k">Mode</span><span className="v">{params.mode || 'Video'}</span></div>
          <div className="kv"><span className="k">When</span><span className="v">{params.dayName || 'Tue'} {params.day || 16} Jun · {params.slot || '3:00 PM'} IST</span></div>
          <div className="kv"><span className="k">Paid</span><span className="v">{params.paid ? `₹${params.paid.toLocaleString('en-IN')}` : d.price}{params.method === 'clinic' ? ' · at clinic' : ''}</span></div>
        </div>
      </div>
      <div className="stack-10">
        <MButton variant="primary" block icon="calendar-check-fill" onClick={() => {nav.reset('doctors');nav.push('appointments');nav.push('apptDetail', { id: 1 });}}>View appointment</MButton>
        <MButton variant="ghost" block onClick={() => nav.reset('home')}>Back to home</MButton>
      </div>
    </div>);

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
  const leave = (msg, icon) => { PjMedia.stopAll(); setRec(false); nav.pop(); if (msg) nav.toast(msg, icon || 'check-circle-fill'); };
  const applyJoin = (m) => { setCam(!!m.cam); setMic(!!m.mic); setConsent(!!m.recording); setRec(false); setSecs(0); setNote('Connecting…'); setPhase('connecting'); };
  const toggleTrack = (kind) => {
    const isCam = kind === 'camera', on = isCam ? cam : mic, set = isCam ? setCam : setMic;
    if (on) { PjMedia.release(kind); set(false); setNote(isCam ? 'Camera off.' : 'Microphone off.'); return; }
    if (!PjMedia.acquire(kind)) { setNote(isCam ? 'Camera is blocked in browser settings — it stays off.' : 'No microphone available — it stays off.'); return; }
    set(true); setNote(isCam ? 'Camera on.' : 'Microphone on.');
  };
  const mm = Math.floor(secs / 60),ss = String(secs % 60).padStart(2, '0');
  const recState = rec ? 'Recording' : consent ? 'Consent given · not recording' : 'Not recording';
  return (
    <div style={{ position: 'relative', flex: 1, background: '#0e0d12', color: '#fff', display: 'flex', flexDirection: 'column' }}>
      <div style={{ flex: 1, background: `radial-gradient(circle at 50% 35%, ${d.tone === 'blue' ? 'rgba(59,130,246,.4)' : 'rgba(168,85,247,.35)'}, transparent 55%), linear-gradient(180deg, #2c1a4d, #0e0d12)`, position: 'relative' }}>
        <Avatar tone={d.tone} size={140} radius={70} style={{ position: 'absolute', top: '32%', left: '50%', transform: 'translate(-50%,-50%)', fontSize: 50, boxShadow: '0 12px 40px rgba(0,0,0,.5)' }}>{d.initials}</Avatar>

        <div style={{ position: 'absolute', top: 60, left: 16, right: 16, display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <div role="status" aria-live="polite" style={{ padding: '6px 11px', borderRadius: 99, background: 'rgba(255,255,255,.14)', backdropFilter: 'blur(10px)', fontSize: 11, fontWeight: 700, letterSpacing: '.06em', display: 'inline-flex', alignItems: 'center', gap: 6 }}>
            <span style={{ width: 8, height: 8, borderRadius: 99, background: connected ? '#22c55e' : phase === 'connecting' || phase === 'reconnecting' ? '#f59e0b' : '#94a3b8' }} />
            {connected ? `${mm}:${ss}${lowbw === 'on' ? ' · Audio-only' : ''}` : phase === 'connecting' ? 'Connecting…' : phase === 'reconnecting' ? 'Reconnecting…' : 'Not connected'}
          </div>
          <div style={{ padding: '6px 11px', borderRadius: 99, background: 'rgba(255,255,255,.14)', backdropFilter: 'blur(10px)', fontSize: 11, fontWeight: 600 }}><I name="translate" /> EN ↔ HI</div>
        </div>

        <div style={{ position: 'absolute', top: 112, right: 16, width: 80, height: 110, borderRadius: 14, background: cam ? 'linear-gradient(135deg, #475569, #1e293b)' : '#15131a', border: '2px solid rgba(255,255,255,.18)', display: 'flex', alignItems: 'center', justifyContent: 'center', color: '#fff', fontSize: 13, fontWeight: 700, fontFamily: 'var(--font-display)' }}>
          {cam ? 'JP' : <I name="camera-video-off-fill" style={{ fontSize: 18, opacity: .7 }} />}
        </div>

        <div style={{ position: 'absolute', bottom: 130, left: 16, right: 16, textAlign: 'center' }}>
          <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 20, margin: 0 }}>{d.name}</h2>
          <p style={{ fontSize: 12, opacity: .7, margin: '4px 0 0' }}>{d.spec} consult{appt ? ` · ${appt.when}, ${appt.time}` : ''} · TPG 2020</p>
          <span role="status" aria-live="polite" style={{ display: 'inline-flex', alignItems: 'center', gap: 6, marginTop: 10, padding: '5px 11px', borderRadius: 99, background: rec ? 'rgba(220,38,38,.9)' : 'rgba(255,255,255,.14)', fontSize: 11, fontWeight: 700 }}>
            <I name={rec ? 'record-circle-fill' : 'record-circle'} style={{ fontSize: 11 }} />{recState}
          </span>
          {lowbw === 'on' && connected && <div style={{ marginTop: 8 }}><button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => { setLowbw('dismissed'); toggleTrack('camera'); }}>Try video again</button></div>}
          <p aria-live="polite" role="status" style={{ fontSize: 11.5, opacity: .75, margin: '8px 0 0', minHeight: 14 }}>{note}</p>
        </div>
      </div>

      {cc && <div aria-live="polite" style={{ background: 'rgba(0,0,0,.6)', padding: '9px 16px', textAlign: 'center' }}>
        <p style={{ margin: 0, fontSize: 13, lineHeight: 1.4 }}><b style={{ opacity: .7 }}>{d.name}:</b> {connected ? '…triglycerides are only slightly above range — we adjust diet first, no medication yet.' : 'Captions appear once the call connects.'}</p>
        <p style={{ margin: '3px 0 0', fontSize: 11, opacity: .7, letterSpacing: '.07em', textTransform: 'uppercase' }}>Live captions · English · auto-generated, may contain errors</p>
      </div>}
      <div style={{ background: 'rgba(255,255,255,.08)', backdropFilter: 'blur(20px)', padding: '18px 14px 38px', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center' }}>
        <CallBtn icon={mic ? 'mic-fill' : 'mic-mute-fill'} on={mic} label={`Microphone ${mic ? 'on' : 'off'}`} checked={mic} onClick={() => toggleTrack('mic')} />
        <CallBtn icon={cam ? 'camera-video-fill' : 'camera-video-off-fill'} on={cam} label={`Camera ${cam ? 'on' : 'off'}`} checked={cam} onClick={() => toggleTrack('camera')} />
        {consent && <CallBtn icon={rec ? 'record-circle-fill' : 'record-circle'} on={rec} label={rec ? 'Recording on' : 'Recording off'} checked={rec}
          onClick={() => { if (!connected) { setNote('Recording can only start once the call is connected.'); return; } const n = !rec; setRec(n); setNote(n ? 'Recording started.' : 'Recording stopped.'); }} />}
        <CallBtn icon={cc ? 'badge-cc-fill' : 'badge-cc'} on={cc} label={`Live captions ${cc ? 'on' : 'off'}`} checked={cc} onClick={() => { const n = !cc; setCc(n); setNote(n ? 'Live captions on — English (beta).' : 'Live captions off.'); }} />
        <CallBtn icon="chat-square-text-fill" label="Open chat" onClick={() => nav.push('chat', { id: d.id })} />
        <button aria-label="End call" onClick={() => leave(connected ? 'Call ended · notes saved to vault' : 'Left before connecting')} style={{ width: 60, height: 60, borderRadius: '50%', border: 0, color: '#fff', background: '#dc2626', cursor: 'pointer', fontSize: 22, boxShadow: '0 8px 24px rgba(220,38,38,.45)' }}>
          <I name="telephone-x-fill" />
        </button>
      </div>

      {lowbw === 'offer' && connected &&
      <div role="alert" style={{ position: 'absolute', left: 16, right: 16, bottom: cc ? 200 : 148, background: 'rgba(20,18,28,.94)', border: '1px solid rgba(245,158,11,.55)', borderRadius: 16, padding: '12px 14px', zIndex: 60 }}>
          <p style={{ margin: 0, fontSize: 12.5, fontWeight: 700, display: 'flex', gap: 6, alignItems: 'center' }}><I name="reception-2" style={{ color: '#fcd34d' }} />Poor connection detected</p>
          <p style={{ margin: '4px 0 10px', fontSize: 12, opacity: .82, lineHeight: 1.45 }}>Video may freeze. Audio-only uses far less data — the consultation continues either way.</p>
          <div style={{ display: 'flex', gap: 8 }}>
            <MButton variant="primary" onClick={() => { PjMedia.release('camera'); setCam(false); setLowbw('on'); setNote('Audio-only — your video is off, the call continues.'); }}>Go audio-only</MButton>
            <MButton variant="secondary" onClick={() => { setLowbw('dismissed'); setNote('Keeping video — quality may vary.'); }}>Keep video</MButton>
          </div>
        </div>
      }

      {phase === 'reconnecting' &&
      <div role="alertdialog" aria-label="Reconnecting" style={{ position: 'absolute', inset: 0, background: 'rgba(8,7,12,.88)', backdropFilter: 'blur(6px)', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 10, padding: 28, textAlign: 'center', zIndex: 70 }}>
          <I name="arrow-repeat" style={{ fontSize: 28, opacity: .85 }} />
          <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 18, margin: 0 }}>Reconnecting…</h3>
          <p style={{ fontSize: 12.5, opacity: .8, margin: 0, lineHeight: 1.5, maxWidth: 260 }}>The call paused at {mm}:{ss}. Your slot is held for 10 minutes and {d.name} can see you dropped. Recording stopped — nothing is captured while disconnected.</p>
          <p style={{ fontSize: 11.5, opacity: .6, margin: 0 }}>Prototype: flip the offline toggle on the stage toolbar to restore — the call resumes by itself.</p>
          <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
            <MButton variant="secondary" onClick={() => { PjMedia.release('camera'); setCam(false); setLowbw('on'); }}>Resume audio-only when back</MButton>
            <MButton variant="primary" icon="telephone-x-fill" onClick={() => leave('Left while reconnecting — rejoin within 10 min from Appointments', 'clock-history')}>Leave call</MButton>
          </div>
        </div>
      }

      {phase === 'failed' &&
      <div role="alertdialog" aria-label="Connection failed" style={{ position: 'absolute', inset: 0, background: 'rgba(8,7,12,.88)', backdropFilter: 'blur(6px)', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 10, padding: 28, textAlign: 'center', zIndex: 70 }}>
          <I name="wifi-off" style={{ fontSize: 28, opacity: .8 }} />
          <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 18, margin: 0 }}>Couldn’t connect</h3>
          <p style={{ fontSize: 12.5, opacity: .8, margin: 0, lineHeight: 1.5, maxWidth: 250 }}>Camera, mic and recording are all off and nothing was captured. Check your connection and try the pre-join check again.</p>
          <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
            <MButton variant="secondary" onClick={() => leave()}>Leave</MButton>
            <MButton variant="primary" icon="arrow-repeat" onClick={() => { setNote(''); setPhase('gated'); }}>Try again</MButton>
          </div>
        </div>
      }

      {phase === 'gated' &&
      <div style={{ position: 'absolute', inset: 0, background: 'rgba(8,7,12,.82)', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 8, padding: 28, textAlign: 'center' }}>
          <I name="shield-lock-fill" style={{ fontSize: 26, opacity: .8 }} />
          <p style={{ fontSize: 12.5, opacity: .8, margin: 0, lineHeight: 1.5, maxWidth: 240 }}>Complete the pre-join check to start this consultation.</p>
        </div>
      }
      {phase === 'gated' &&
      <PreJoinSheet doctor={d} appt={appt} onCancel={() => leave()} onJoin={applyJoin} />
      }
    </div>);

}
function CallBtn({ icon, on = true, onClick, label, checked }) {
  const sw = checked !== undefined;
  return <button onClick={onClick} aria-label={label} role={sw ? 'switch' : undefined} aria-checked={sw ? !!checked : undefined} title={label}
    style={{ width: 48, height: 48, borderRadius: '50%', border: 0, color: on ? '#fff' : '#0e0d12', background: on ? 'rgba(255,255,255,.14)' : '#fff', cursor: 'pointer', fontSize: 18 }}><I name={icon} /></button>;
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
  useEffect(() => {if (scRef.current) scRef.current.scrollTop = scRef.current.scrollHeight;}, [msgs]);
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
      trailing={<MIconBtn icon="camera-video-fill" ariaLabel="Start video consult" onClick={() => nav.push('video', { id: d.id })} />} />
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
            <div className={`bubble ${m.me ? 'me' : 'them'}`}>
              {m.att ? <span style={{ display: 'inline-flex', gap: 8, alignItems: 'center' }}><I name="paperclip" style={{ fontSize: 15 }} /><span><b style={{ display: 'block', fontSize: 12.5 }}>{m.att.name}</b><span style={{ fontSize: 11, opacity: .8 }}>{m.att.meta}</span></span></span> : m.t}
              <span className="time">{m.time}{m.me && m.status && m.status !== 'failed' ? ` · ${stText[m.status]}` : ''}</span>
            </div>
            {m.me && m.status === 'failed' && (
              <div style={{ textAlign: 'right', margin: '-2px 4px 6px' }}>
                <button onClick={() => retry(m.id)} style={{ border: 0, background: 'transparent', color: 'var(--warn-fg)', fontSize: 11.5, fontWeight: 700, display: 'inline-flex', gap: 5, alignItems: 'center', cursor: 'pointer', padding: 0 }}>
                  <I name="exclamation-triangle-fill" />Not sent — tap to retry
                </button>
              </div>
            )}
          </React.Fragment>
        ))}
      </div>
      <div className="chat-bar">
        <MIconBtn icon="plus" ariaLabel="Attach" onClick={() => setAttach(true)} />
        <input placeholder="Message…" aria-label="Message" value={draft} onChange={(e) => setDraft(e.target.value)} onKeyDown={(e) => e.key === 'Enter' && send()} />
        <MIconBtn icon="send-fill" variant="solid" onClick={send} />
      </div>
      {attach && (
        <BottomSheet title="Attach to this chat" sub={`${dr} sees it with your next message — nothing shares from your vault unless you pick it`} onClose={() => setAttach(false)}>
          <MList>
            <MRow icon="image-fill" iconTone="blue" title="Photo" sub="Symptom photo · JPG/PNG up to 10 MB" onClick={() => sendAttach('rash_left_arm.jpg', 'Photo · JPG · 2.4 MB')} />
            <MRow icon="file-earmark-medical-fill" iconTone="teal" title="Record from your vault" sub="e.g. Lipid Panel · shared view-only" onClick={() => sendAttach('Lipid Panel — 10 Jun', 'Vault record · view-only')} />
            <MRow icon="file-earmark-pdf-fill" iconTone="red" title="PDF document" sub="Up to 20 pages · 25 MB" onClick={() => sendAttach('Outside_lab_report.pdf', 'PDF · 1.1 MB')} />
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
                <span className="gl-date" style={{ width: 52, height: 58 }}><b>{a.when.split(',')[0].split(' ')[0].toUpperCase().slice(0, 3)}</b><span>{(a.when.match(/\d+/) || [''])[0]}</span><em>{(a.when.match(/[A-Z][a-z]{2}$/) || [''])[0]}</em></span>
                <span style={{ flex: 1, minWidth: 0 }}>
                  <span className="gl-num" style={{ fontSize: 18, display: 'block' }}>{a.time}</span>
                  <span style={{ display: 'block', fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, color: 'var(--fg-1)', marginTop: 4, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{a.doc}</span>
                  <span style={{ display: 'block', fontSize: 12.5, color: 'var(--fg-muted)', marginTop: 1 }}>{a.spec}</span>
                </span>
                <span style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-end', gap: 8, flexShrink: 0 }}>
                  <MStatus tone={a.mode === 'Video' ? 'blue' : 'purple'} dot={false}><I name={a.mode === 'Video' ? 'camera-video-fill' : 'hospital-fill'} />{a.mode === 'Video' ? 'Video' : 'Clinic'}</MStatus>
                  {tab === 'upcoming' && a.mode === 'Video' && <span style={{ fontSize: 12, color: 'var(--fg-muted)', fontWeight: 600 }}>Join −15 min</span>}
                </span>
              </button>
              {tab === 'upcoming' &&
            <div style={{ display: 'flex', gap: 8, marginTop: 10 }}>
                  {a.mode === 'Video' ?
              <MButton variant="primary" block icon="camera-video-fill" innerRef={(el) => joinRefs.current[a.id] = el} onClick={() => setPreJoin(a)}>Join call</MButton> :
              <MButton variant="primary" block icon="geo-alt-fill" onClick={() => nav.toast('Directions to ' + a.doc, 'geo-alt-fill')}>Directions</MButton>}
                  <MButton variant="secondary" icon="chat-dots-fill" ariaLabel="Message doctor" onClick={() => nav.push('chat', { id: 'rao' })} />
                </div>
            }
              {tab === 'past' &&
            <div style={{ display: 'flex', gap: 8, marginTop: 10 }}>
                  <MButton variant="secondary" block icon="file-earmark-text" onClick={() => nav.push('recordDetail', { cat: 'notes', i: 2 })}>Visit summary</MButton>
                  <MButton variant="secondary" block icon="arrow-repeat" onClick={() => nav.push('booking', { id: 'rao' })}>Rebook</MButton>
                </div>
            }
            </div>
          )}
          {list.length === 0 && <p className="muted center" style={{ padding: 30 }}>No {tab} appointments.</p>}
        </div>
      </div>
      {preJoin &&
      <PreJoinSheet doctor={window.DB.DOCTORS.find((x) => x.initials === preJoin.initials) || window.DB.DOCTORS[0]} appt={preJoin}
      onCancel={closePreJoin}
      onJoin={(m) => { setPreJoin(null); nav.push('video', { id: 'rao', media: m, appt: preJoin }); }} />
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
          onClick={() => {nav.toast(`${d.name} set as your doctor`, 'check-circle-fill');nav.pop();}} />
          )}
        </MList>
        {list.length === 0 &&
        <p className="muted center" style={{ padding: 30 }}>No doctors match “{q}”.</p>
        }
      </div>
    </React.Fragment>);

}

Object.assign(window, { ScreenDocProfile, ScreenBooking, ScreenBookingDone, ScreenVideoCall, ScreenChat, ScreenAppointments, ScreenPcpPicker });
// screens_sos.jsx — SOS landing (hold to request), request/acknowledgement states,
// contacts, medical profile. Nothing in the request flow claims dispatch, an ETA or a
// responder unless a simulated authoritative acknowledgement carries verified values.

const { useState, useEffect, useRef } = React;

// Location truth: we only read the *permission* state (no prompt, no position fix,
// nothing sent). Accuracy is only ever shown when a real fix exists — never here.
function useLocationStatus() {
  const [perm, setPerm] = useState('unknown');
  useEffect(() => {
    let live = true;
    if (!navigator.geolocation) { setPerm('unsupported'); return; }
    if (!navigator.permissions || !navigator.permissions.query) return;
    navigator.permissions.query({ name: 'geolocation' })
      .then(s => { if (!live) return; setPerm(s.state); s.onchange = () => { if (live) setPerm(s.state); }; })
      .catch(() => {});
    return () => { live = false; };
  }, []);
  const granted = perm === 'granted';
  return {
    perm, granted,
    title: granted ? 'Current location' : 'Location unavailable',
    detail: granted
      ? 'Permission granted · accuracy not yet measured — no position fix is requested in this prototype'
      : perm === 'denied' ? 'Permission denied — no position could be attached to a request'
      : perm === 'unsupported' ? 'This device reports no location service'
      : 'Permission not granted — location not verified',
  };
}

// Placeholder for a real dial-out. A prototype must never open a call.
function callNote(nav, num) {
  nav.toast(`Prototype only — on a real device this dials ${num}. No call was placed.`, 'telephone-fill');
}
const fmtClock = (d) => d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
const PROTO = { fontSize: 11, fontWeight: 800, letterSpacing: '.08em', textTransform: 'uppercase', color: 'var(--fg-muted)' };

// Off-screen description text (no sr-only utility exists in this design system).
const SR_ONLY = { position: 'absolute', width: 1, height: 1, padding: 0, margin: -1, overflow: 'hidden', clip: 'rect(0 0 0 0)', whiteSpace: 'nowrap', border: 0 };

function ScreenSos({ nav }) {
  const [progress, setProgress] = useState(0);
  const [holding, setHolding] = useState(false);
  const [confirmSend, setConfirmSend] = useState(false);
  const stage = useRef(null);
  const timer = useRef(null);
  const start = useRef(0);
  const HOLD = 3000;
  const focusSos = () => { const b = stage.current && stage.current.querySelector('.sos-big'); if (b) b.focus(); };
  // Keyboard / switch control can't hold: Enter or Space opens a confirmation
  // instead, and never sends on the keystroke itself.
  const onKeyDown = (e) => {
    if (e.key !== 'Enter' && e.key !== ' ' && e.key !== 'Spacebar') return;
    e.preventDefault(); e.stopPropagation();
    stop(false); setConfirmSend(true);
  };

  const tick = () => {
    const p = Math.min(1, (Date.now() - start.current) / HOLD);
    setProgress(p);
    if (p >= 1) { stop(true); nav.replace('sosPending'); }
  };
  const begin = (e) => { e.preventDefault(); setHolding(true); start.current = Date.now(); clearInterval(timer.current); timer.current = setInterval(tick, 40); };
  const stop = (done) => { clearInterval(timer.current); setHolding(false); if (!done) setProgress(0); };
  useEffect(() => () => clearInterval(timer.current), []);

  const { CONTACTS } = window.DB;
  const P = usePatient();
  const p = P.active;
  const loc = useLocationStatus();
  const online = useOnline();
  return (
    <React.Fragment>
      <MHeader leading={<MIconBtn icon="clock-history" onClick={() => nav.push('incidents')} ariaLabel="Incident history" />} title="SOS Emergency" />
      <div className="scroll">
        <PatientChip nav={nav} style={{ marginBottom: 6 }} />
        <div className="sos-stage sos-compact" ref={stage}>
          <MStatus tone="green"><I name="check2" />No request sent yet</MStatus>
          <SosBig progress={progress} holding={holding}
            sub={holding ? 'Keep holding…' : 'Hold 3 seconds'}
            aria-label="SOS — send an emergency request" aria-describedby="sos-how" aria-haspopup="dialog"
            onKeyDown={onKeyDown}
            onPointerDown={begin} onPointerUp={() => stop(false)} onPointerLeave={() => stop(false)} />
          <span id="sos-how" style={SR_ONLY}>Touch: press and hold for three seconds to send the request. Keyboard or switch control: press Enter or Space to open a confirmation, then choose Send emergency request. A request is not help until a service acknowledges it.</span>
          <p className={`sos-instruct ${holding ? 'sos-cancel-hint' : ''}`}>
            {holding ? <React.Fragment><I name="x-circle" /> <strong>Release to cancel</strong> — nothing is sent yet</React.Fragment>
              : <React.Fragment><strong>Hold 3 seconds</strong> to send · release to cancel. It isn’t help until a service acknowledges.</React.Fragment>}
          </p>
          <MButton variant="danger" block icon="telephone-fill" onClick={() => callNote(nav, '112')} style={{ marginTop: 10 }}>Call 112 — emergency</MButton>
          <div className={`sos-loc-line ${loc.granted ? '' : loc.perm === 'denied' ? 'denied' : 'unk'}`} role="status">
            <I name={loc.granted ? 'geo-alt-fill' : 'geo-alt'} />
            <span><strong>{loc.granted ? 'Location: permission granted' : loc.perm === 'denied' ? 'Location: permission denied' : 'Location: not verified'}</strong> — {loc.granted ? 'not used in this prototype' : 'tell responders where you are'}</span>
          </div>
          {loc.perm === 'denied' && (
            <button className="st-perm-manual" style={{ marginTop: 2 }} onClick={() => nav.toast('Prototype — on a device this opens Settings → Location for EaseMyDisease', 'gear')}>
              <I name="gear" /> Allow location in Settings
            </button>
          )}
          {!online && (
            <div className="sos-loc-line denied" role="status">
              <I name="wifi-off" />
              <span><strong>Offline</strong> — requests can’t be sent. Calling 112 still works.</span>
            </div>
          )}
          <p className="sos-fallback">112 always works. This prototype sends nothing.</p>
        </div>

        {!P.isSelf ? (
          <PatientUnavailable title={`Emergency details for ${p.first} aren't in this demo`} icon="shield-exclamation">
            An emergency request is always raised for this device and its account holder — it is never filed against a managed vault. {p.first}'s SOS alerts stay on; their sharing details and incident history aren't part of this prototype.
          </PatientUnavailable>
        ) : <React.Fragment>
        <SectionLabel>Sent with a request</SectionLabel>
        <div className="gl-tiles">
          <button type="button" className="gl-tile sm" onClick={() => nav.push('medical')} aria-label="Medical ID: blood O positive, 2 allergies, 2 conditions">
            <span className="gl-cap"><I name="person-vcard-fill" style={{ color: 'var(--gl-heart)', marginRight: 5 }} />Medical ID</span>
            <span className="gl-row"><span className="gl-num">{(window.DB.USER || {}).blood}</span><span className="sub">2 allergies</span></span>
          </button>
          <button type="button" className="gl-tile sm" onClick={() => nav.push('contacts')} aria-label="Emergency contacts: 3 saved">
            <span className="gl-cap"><I name="people-fill" style={{ color: 'var(--gl-meds)', marginRight: 5 }} />Contacts</span>
            <span className="gl-row"><span className="gl-num">3</span><span className="sub">saved</span></span>
          </button>
          <button type="button" className="gl-tile sm" onClick={() => nav.toast('Prototype only — no location was shared', 'geo-alt-fill')} aria-label={`Location: ${loc.granted ? 'on' : 'not verified'}. Share location`}>
            <span className="gl-cap"><I name="geo-alt-fill" style={{ color: 'var(--gl-move)', marginRight: 5 }} />Location</span>
            <span className="gl-row"><span className="gl-num" style={{ fontSize: 17 }}>{loc.granted ? 'On' : 'Off'}</span><span className="sub">Share now</span></span>
          </button>
          <button type="button" className="gl-tile sm" onClick={() => nav.push('incidents')} aria-label="History: 1 test alert, resolved">
            <span className="gl-cap"><I name="clock-history" style={{ color: 'var(--fg-muted)', marginRight: 5 }} />History</span>
            <span className="gl-row"><span className="gl-num">1</span><span className="sub">resolved</span></span>
          </button>
        </div>
        <p className="legal-foot" style={{ textAlign: 'left' }}>Other numbers: <strong>108</strong> ambulance · <strong>102</strong> patient transport</p>
        </React.Fragment>}
      </div>
        {confirmSend && (
          <BottomSheet modal title="Send emergency request?" onClose={() => { setConfirmSend(false); focusSos(); }}>
            <p style={{ fontSize: 13.5, lineHeight: 1.5, color: 'var(--fg-1)', margin: '0 0 12px' }}>The app will attempt a request, but help is not confirmed until a service acknowledges it. Call 112 for immediate help.</p>
            <MButton variant="danger" block icon="exclamation-triangle-fill" onClick={() => { setConfirmSend(false); nav.replace('sosPending'); }}>Send emergency request</MButton>
            <div style={{ height: 8 }} />
            <MButton variant="secondary" block onClick={() => { setConfirmSend(false); focusSos(); }}>Cancel</MButton>
          </BottomSheet>
        )}
    </React.Fragment>
  );
}

// ── Emergency request states ──────────────────────────────────────────
// One screen owns every post-hold state: sending → not acknowledged →
// (acknowledged | not sent | offline) → cancelled. Nothing here claims dispatch,
// an ETA, a responder or contact delivery unless an acknowledgement carries
// verified live values — and the only acknowledgement source is the clearly
// labelled prototype simulator at the bottom of the screen.
const SIM_OPTIONS = [
  { v: 'none', label: 'No acknowledgement', hint: 'Request stays unacknowledged (default)' },
  { v: 'ack', label: 'Acknowledged', hint: 'A simulated service accepts the request' },
  { v: 'failed', label: 'Request failed', hint: 'Delivery could not be confirmed' },
  { v: 'offline', label: 'Offline', hint: 'No connection — nothing left the device' },
];

// Fixture payload for the simulated acknowledgement. `responder` is null unless the
// tester explicitly asks for verified live values, so responder/ETA fields stay absent.
function makeAck(withResponder) {
  const now = new Date();
  return {
    at: now,
    provider: 'Simulated EMS control room (prototype fixture)',
    caseId: 'SIM-' + now.getFullYear() + '-' + String(Math.floor(Math.random() * 9000) + 1000),
    accepted: ['Live location (last known)', 'Medical ID: allergies, conditions, medications', 'Emergency contact list'],
    responder: withResponder
      ? { unit: 'Unit 12 · basic life support', vehicle: 'KA-01-AB-1234', etaMin: 9, verifiedAt: now }
      : null,
  };
}

function ScreenSosRequest({ nav }) {
  const loc = useLocationStatus();
  const [sim, setSim] = useState('none');
  const [ackVerified, setAckVerified] = useState(false);
  const [phase, setPhase] = useState('sending');   // sending | unack | ack | failed | offline
  const [sentAt, setSentAt] = useState(new Date());
  const [attempt, setAttempt] = useState(1);
  const [ack, setAck] = useState(null);
  const [elapsed, setElapsed] = useState(0);
  const [confirmCancel, setConfirmCancel] = useState(false);
  const [online, setOnline] = useState(navigator.onLine !== false);

  useEffect(() => {
    const on = () => setOnline(true), off = () => setOnline(false);
    window.addEventListener('online', on); window.addEventListener('offline', off);
    return () => { window.removeEventListener('online', on); window.removeEventListener('offline', off); };
  }, []);

  // Every (re)send: clear any earlier acknowledgement first — a stale ack or ETA is
  // never carried into a new attempt.
  const send = (nextSim) => {
    const s = nextSim || sim;
    setAck(null); setElapsed(0); setSentAt(new Date());
    setPhase(s === 'offline' || !online ? 'offline' : 'sending');
  };
  useEffect(() => {
    if (phase !== 'sending') return;
    const t = setTimeout(() => {
      if (!online || sim === 'offline') { setPhase('offline'); return; }
      if (sim === 'failed') { setPhase('failed'); return; }
      if (sim === 'ack') { setAck(makeAck(ackVerified)); setPhase('ack'); return; }
      setPhase('unack');
    }, 1600);
    return () => clearTimeout(t);
  }, [phase, sim, ackVerified, online]);
  useEffect(() => {
    if (phase !== 'unack') return;
    const t = setInterval(() => setElapsed(s => s + 1), 1000);
    return () => clearInterval(t);
  }, [phase]);
  // Simulator is the only thing that can move state; switching it re-runs the attempt.
  const pickSim = (v) => { setSim(v); setAttempt(n => n + 1); send(v); };
  useEffect(() => { if (phase === 'ack' && ack) setAck(makeAck(ackVerified)); }, [ackVerified]);

  const record = (status, outcome, extra) => {
    const now = new Date();
    const when = now.toLocaleDateString([], { weekday: 'short' }) + ' · ' + fmtClock(now);
    window.DB.INCIDENTS.unshift({
      id: 'inc-' + now.getTime(), kind: 'SOS request', icon: 'exclamation-triangle-fill', tone: 'amber',
      when, status, responder: ack ? ack.provider : 'No service acknowledged this request',
      outcome,
      timeline: [
        [fmtClock(sentAt), 'Hold completed — request attempt #' + attempt + ' started'],
        [fmtClock(sentAt), phase !== 'offline' && online ? 'Connection available when the attempt was made' : 'Device offline — request was not sent'],
        ...(ack ? [[fmtClock(ack.at), 'Acknowledged by ' + ack.provider + ' · case ' + ack.caseId]] : []),
        [fmtClock(now), extra],
      ],
      shared: ack ? ack.accepted : [],
    });
  };

  const doCancel = () => {
    if (ack) record('Cancelled after acknowledgement', 'You cancelled in the app after a simulated acknowledgement. An accepted provider response is not cancelled by this action.', 'Cancelled in app — provider not confirmed as stood down');
    else if (phase === 'offline' || phase === 'failed') record('Not sent', 'The request could not be delivered and was then cancelled. No service was contacted.', 'Cancelled by you — request never confirmed as delivered');
    else record('Cancelled — never acknowledged', 'You cancelled before any service acknowledged the request. No dispatch took place.', 'Cancelled by you while unacknowledged');
    setConfirmCancel(false);
    nav.reset('sos');
    nav.toast('Recorded as cancelled — no dispatch was confirmed', 'x-circle-fill');
  };

  const failed = phase === 'failed' || phase === 'offline';
  // Connection belongs to *this* attempt: an offline attempt stays offline in the
  // record even if the device comes back online later.
  const connOnline = phase === 'offline' ? false : online;
  const acked = phase === 'ack' && !!ack;
  const heads = {
    sending: ['Sending', 'Sending emergency request…', 'Nothing is confirmed yet.'],
    unack: ['Not acknowledged', 'Request not yet acknowledged', `No service has accepted this request · ${elapsed}s`],
    ack: ['Acknowledged', 'Request acknowledged', ack ? ack.provider : ''],
    failed: ['Not sent', 'Request not sent', 'Delivery could not be confirmed.'],
    offline: ['Not sent', 'Request not sent', 'No connection — nothing left this device.'],
  }[phase];

  return (
    <React.Fragment>
      <div className="band-red band-glow" style={{ padding: '40px 20px 24px', position: 'relative', overflow: 'hidden' }}>
        <MHeader variant="transparent" leading={<MBack light onClick={() => setConfirmCancel(true)} ariaLabel="Cancel request" />} title="Emergency request" />
        <div style={{ position: 'relative', textAlign: 'center', marginTop: 12 }} aria-live="polite">
          <span style={{ display: 'inline-flex', gap: 6, alignItems: 'center', padding: '4px 12px', borderRadius: 99, background: 'rgba(255,255,255,.18)', backdropFilter: 'blur(8px)', fontSize: 11, fontWeight: 700, letterSpacing: '0.08em', textTransform: 'uppercase' }}>
            <span style={{ width: 6, height: 6, borderRadius: 99, background: '#fff', animation: failed ? 'none' : 'sosPulseBig 1.4s infinite' }} /> {heads[0]}
          </span>
          <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 26, margin: '12px 0 6px', letterSpacing: '-0.02em', lineHeight: 1.15 }}>{heads[1]}</h2>
          <p style={{ fontSize: 13.5, color: 'rgba(255,255,255,.9)', margin: 0 }}>{heads[2]}</p>
        </div>
      </div>

      <div className="scroll" style={{ flex: 1 }}>
        <MButton variant="danger" block icon="telephone-fill" onClick={() => callNote(nav, '112')}>Call 112 now</MButton>
        <p className="center" style={{ fontSize: 12.5, fontWeight: 600, color: 'var(--fg-1)', margin: '9px 4px 14px', lineHeight: 1.45 }}>Do not wait for this app if you need immediate help.</p>

        {acked ? (
          <MBanner tone="success" title="Request acknowledged">
            {ack.provider} accepted this request at {fmtClock(ack.at)}. Acknowledgement means the request was received — it is not confirmation that anyone has left for you.
          </MBanner>
        ) : failed ? (
          <MBanner className="sos-warn" tone="error" title={phase === 'offline' ? 'Request not sent' : 'Unable to confirm delivery'}>
            No service received this request. Nothing has been dispatched, no responder or arrival time exists. Call 112 to reach emergency services directly.
          </MBanner>
        ) : (
          <MBanner className="sos-warn" tone="warn" title={phase === 'sending' ? 'Sending — not acknowledged' : 'Request not yet acknowledged'}>
            No dispatch, responder or arrival time until a service acknowledges.
          </MBanner>
        )}
        <div style={{ height: 12 }} />

        {failed && (
          <React.Fragment>
            <div style={{ display: 'flex', gap: 8 }}>
              <MButton variant="secondary" block icon="arrow-clockwise" onClick={() => send()}>Retry request</MButton>
              <MButton variant="secondary" block icon="chat-dots-fill" onClick={() => nav.toast('Prototype only — no SMS was sent', 'chat-dots-fill')}>Emergency SMS</MButton>
            </div>
            <div style={{ height: 8 }} />
            <MButton variant="secondary" block icon="share-fill" onClick={() => nav.toast('Prototype only — no location was shared', 'geo-alt-fill')}>Share location</MButton>
            <div style={{ height: 14 }} />
          </React.Fragment>
        )}

        <SectionLabel>Attempted request · for your records</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Attempt</span><span className="v">#{attempt} · {fmtClock(sentAt)}</span></div>
          <div className="kv"><span className="k">Delivery</span><span className="v">{phase === 'sending' ? 'Sending…' : acked ? 'Received by provider' : phase === 'offline' ? 'Not sent — offline' : phase === 'failed' ? 'Not confirmed' : 'Sent · unacknowledged'}</span></div>
          <div className="kv"><span className="k">Connection</span><span className="v">{connOnline ? 'Online' : 'Offline'}</span></div>
          <div className="kv"><span className="k">Location</span><span className="v" style={{ textAlign: 'right', maxWidth: '62%' }}>{loc.granted ? 'Permission granted · accuracy not measured' : loc.title + ' · not verified'}</span></div>
          <div className="kv"><span className="k">Data attempted</span><span className="v" style={{ textAlign: 'right', maxWidth: '62%' }}>Last known location, Medical ID, emergency contact list</span></div>
        </div>

        {acked && (
          <React.Fragment>
            <SectionLabel>Acknowledgement</SectionLabel>
            <div className="card-soft" style={{ marginBottom: 14 }}>
              <p style={PROTO}>Prototype only · simulated acknowledgement</p>
              <div style={{ height: 6 }} />
              <div className="kv"><span className="k">Service</span><span className="v" style={{ textAlign: 'right', maxWidth: '62%' }}>{ack.provider}</span></div>
              <div className="kv"><span className="k">Case ID</span><span className="v" style={{ fontFamily: 'var(--font-mono)' }}>{ack.caseId}</span></div>
              <div className="kv"><span className="k">Acknowledged</span><span className="v">{fmtClock(ack.at)}</span></div>
            </div>
            <SectionLabel>Data the service accepted</SectionLabel>
            <MList style={{ marginBottom: 14 }}>
              {ack.accepted.map(s => <MRow key={s} icon="check2" iconTone="green" title={s} chev={false} />)}
            </MList>
            <SectionLabel>Responder</SectionLabel>
            {ack.responder ? (
              <MList style={{ marginBottom: 14 }}>
                <MRow icon="truck-front-fill" iconTone="red" title={ack.responder.unit} sub={`Vehicle ${ack.responder.vehicle} · values verified at ${fmtClock(ack.responder.verifiedAt)}`} chev={false} />
                <MRow icon="clock-fill" iconTone="amber" title={`Provider-stated arrival: ${ack.responder.etaMin} min`} sub="Stated by the acknowledging service — not live tracking" chev={false} />
              </MList>
            ) : (
              <MBanner tone="info" title="Responder details not yet available">The acknowledgement contained no verified responder, vehicle or arrival time. None will be shown until it does.</MBanner>
            )}
            <div style={{ height: 14 }} />
          </React.Fragment>
        )}

        <MButton variant="secondary" block icon="x-circle" onClick={() => setConfirmCancel(true)}>Cancel request</MButton>

        <div style={{ height: 18 }} />
        <ProtoBox>
          <p className="muted" style={{ fontSize: 12, margin: '4px 0 10px', lineHeight: 1.5 }}>No emergency service is connected. Pick the response to simulate.</p>
          <div role="radiogroup" aria-label="Prototype only — simulated response state" style={{ display: 'grid', gap: 6 }}>
            {SIM_OPTIONS.map(o => (
              <button key={o.v} role="radio" aria-checked={sim === o.v} onClick={() => pickSim(o.v)}
                style={{ display: 'flex', alignItems: 'center', gap: 10, textAlign: 'left', padding: '10px 12px', borderRadius: 12, cursor: 'pointer', font: 'inherit',
                  border: '1.5px solid ' + (sim === o.v ? 'var(--accent)' : 'var(--border-1)'), background: sim === o.v ? 'var(--accent-soft, rgba(220,38,38,.07))' : 'var(--bg-1)', color: 'var(--fg-1)' }}>
                <span aria-hidden="true" style={{ width: 16, height: 16, flexShrink: 0, borderRadius: '50%', border: '1.5px solid ' + (sim === o.v ? 'var(--accent)' : 'var(--border-1)'), display: 'inline-flex', alignItems: 'center', justifyContent: 'center' }}>
                  {sim === o.v && <span style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--accent)' }} />}
                </span>
                <span style={{ minWidth: 0 }}>
                  <span style={{ display: 'block', fontSize: 13.5, fontWeight: 700 }}>{o.label}</span>
                  <span style={{ display: 'block', fontSize: 11.5, color: 'var(--fg-muted)' }}>{o.hint}</span>
                </span>
              </button>
            ))}
          </div>
          <div className="kv" style={{ marginTop: 6, opacity: sim === 'ack' ? 1 : .45, pointerEvents: sim === 'ack' ? 'auto' : 'none' }}>
            <span className="k" style={{ color: 'var(--fg-1)', fontSize: 13 }}>Acknowledgement carries verified responder values</span>
            <MSwitch label="Acknowledgement carries verified responder values" on={ackVerified && sim === 'ack'} onChange={setAckVerified} />
          </div>
        </ProtoBox>
        <div style={{ height: 8 }} />
      </div>

      {confirmCancel && (
        <BottomSheet modal title="Cancel this emergency request?" sub={acked ? 'A service has acknowledged this request.' : 'This request has not been acknowledged.'} onClose={() => setConfirmCancel(false)}>
          <MBanner className="sos-warn" tone="warn" title="Cancelling in the app is not a stand-down">
            It does not end a phone call to 112, and it cannot guarantee that a provider who already accepted the request will stop. If you no longer need help, tell the service directly.
          </MBanner>
          <div style={{ height: 12 }} />
          <MButton variant="danger" block icon="telephone-fill" onClick={() => callNote(nav, '112')}>Call 112 now</MButton>
          <div style={{ height: 8 }} />
          <MButton variant="secondary" block icon="x-circle" onClick={doCancel}>Yes, cancel and record the outcome</MButton>
          <div style={{ height: 8 }} />
          <MButton variant="secondary" block onClick={() => setConfirmCancel(false)}>Keep the request open</MButton>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

function ScreenContacts({ nav }) {
  const { CONTACTS } = window.DB;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Emergency contacts" trailing={<MIconBtn icon="plus-lg" onClick={() => nav.push('addContact')} />} />
      <div className="scroll">
        <MBanner tone="info" title="Included in an SOS request">Attached to every emergency request. This prototype sends no messages.</MBanner>
        <div style={{ height: 16 }} />
        <div className="stack-10">
          {CONTACTS.map(c => (
            <div key={c.name} className="card-soft" style={{ display: 'flex', gap: 13, alignItems: 'center' }}>
              <Avatar tone={c.tone} size={44} radius={14}>{c.initials}</Avatar>
              <div className="t-col">
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
                  <p className="t-title" style={{ flex: '0 1 auto' }}>{c.name}</p>
                  {c.primary && <MStatus tone="red" dot={false}>Primary</MStatus>}
                </div>
                <p className="t-sub">{c.rel} · <span className="tnum" style={{ whiteSpace: 'nowrap' }}>{c.phone}</span></p>
              </div>
              <MIconBtn icon="telephone-fill" variant="solid" onClick={() => nav.toast(`Calling ${c.name.split(' ')[0]}…`, 'telephone-fill')} />
            </div>
          ))}
        </div>
        <div style={{ height: 16 }} />
        <MButton variant="secondary" block icon="person-plus-fill" onClick={() => nav.push('addContact')}>Add emergency contact</MButton>
      </div>
    </React.Fragment>
  );
}

function ScreenMedical({ nav }) {
  const { USER } = window.DB;
  const A = useAbha();
  const [share, setShare] = useState({ allergies: true, conditions: true, meds: true, contacts: true });
  const facts = [
    { k: 'Blood type', v: USER.blood }, { k: 'Date of birth', v: USER.dob },
    { k: 'Height', v: USER.height }, { k: 'Weight', v: USER.weight },
  ];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Medical ID" trailing={<MIconBtn icon="pencil" onClick={() => nav.push('editMedical')} />} />
      <div className="scroll">
        <div className="band-red band-glow" style={{ borderRadius: 18, padding: 14, position: 'relative', overflow: 'hidden', marginBottom: 10 }}>
          <div style={{ position: 'relative', display: 'flex', alignItems: 'center', gap: 13 }}>
            <Avatar tone="red" size={52} radius={16} style={{ background: 'rgba(255,255,255,.2)' }}>{USER.initials}</Avatar>
            <div style={{ minWidth: 0 }}>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 19, margin: 0 }}>{USER.name}</p>
              <p style={{ fontSize: 12.5, opacity: .9, margin: '2px 0 0' }}>{USER.age} · {USER.sex} · {USER.blood}</p>
              {A.linked && <p style={{ fontFamily: 'var(--font-mono)', fontSize: 11.5, opacity: .92, margin: '3px 0 0', letterSpacing: '.03em' }}>{A.identity.number}</p>}
            </div>
            <div style={{ marginLeft: 'auto', textAlign: 'center', flexShrink: 0 }}>
              <div style={{ background: '#fff', borderRadius: 9, padding: 4, lineHeight: 0 }}><QrMock size={44} seed={A.identity.number} fg="#0f172a" logo={false} /></div>
              <p style={{ fontSize: 11, margin: '4px 0 0', fontWeight: 800, letterSpacing: '.08em' }}>ABHA</p>
            </div>
          </div>
        </div>

        <section className="gl-card" style={{ padding: '12px 6px', marginBottom: 12 }}>
          <GFacts items={[[USER.blood, 'Blood'], [USER.age, 'Age'], [USER.height.replace(' cm', ''), 'cm'], [USER.weight.replace(' kg', ''), 'kg']]} />
        </section>

        <SectionLabel>Shown to responders</SectionLabel>
        <section className="gl-card gl-share" style={{ marginBottom: 12 }}>
          {[
            ['allergies', 'Allergies', USER.allergies, 'red', 'exclamation-triangle-fill'],
            ['conditions', 'Conditions', USER.conditions, 'amber', null],
            ['meds', 'Medications', USER.meds, 'purple', null],
            ['contacts', 'Contacts', ['3 saved'], 'blue', null],
          ].map(([key, label, vals, tone, icon]) => (
            <div className="gl-share-row" key={key}>
              <div style={{ flex: 1, minWidth: 0 }}>
                <span className="gl-cap">{label}</span>
                <div className="chips">{vals.map(v => <span key={v} className={`m-status ${tone}`} style={{ textTransform: 'none', letterSpacing: 0, fontSize: 12.5 }}>{icon && <I name={icon} />}{v}</span>)}</div>
              </div>
              <MSwitch label={`Show ${label.toLowerCase()} during SOS`} on={share[key]} onChange={(v) => setShare({ ...share, [key]: v })} />
            </div>
          ))}
        </section>

        <MList>
          <MRow leading={<AbhaMark size={32} />} title={A.linked ? 'ABHA card' : 'Link ABHA'} sub={A.linked ? 'Your health ID and QR' : 'Use ABHA as your medical ID'} onClick={() => nav.push(A.linked ? 'abhaCard' : 'abhaHub')} />
          <MRow icon="unlock-fill" iconTone="red" title="Break the Glass" sub="Emergency access to these four items" onClick={() => nav.push('abhaEmergency')} />
        </MList>
      </div>
    </React.Fragment>
  );
}

// The old "active dispatch" screen is gone: acknowledgement now lives inside
// ScreenSosRequest, so the legacy route can never show dispatch on its own.
Object.assign(window, { ScreenSos, ScreenSosRequest, ScreenSosActive: ScreenSosRequest, ScreenContacts, ScreenMedical });

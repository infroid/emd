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
  nav.toast(`Prototype only — on a real device this dials ${num}. No call was placed.`, 'telephone');
}
const fmtClock = (d) => d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
function ScreenSos({ nav }) {
  const [progress, setProgress] = useState(0);
  const [holding, setHolding] = useState(false);
  const [confirmSend, setConfirmSend] = useState(false);
  const stage = useRef(null);
  const timer = useRef(null);
  const start = useRef(0);
  const HOLD = 3000;
  const focusSos = () => { const b = stage.current && stage.current.querySelector('.dome'); if (b) b.focus(); };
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

  const { CONTACTS, USER } = window.DB, loc = useLocationStatus(), online = useOnline(), send = () => { setConfirmSend(false); nav.replace('sosPending'); };
  const back = () => { setConfirmSend(false); focusSos(); };
  return (
    <>
      <MLargeHead title="Emergency" trailing={<MIconBtn icon="clock-history" onClick={() => nav.push('incidents')} ariaLabel="Past requests" />} />
      <div className="scroll">
        <div ref={stage}>
          <SosBig progress={progress} holding={holding} sub={holding ? 'Let go to cancel' : 'Hold 3 seconds'}
            aria-label="SOS. Ask for emergency help" aria-describedby="sos-how" aria-haspopup="dialog" onKeyDown={onKeyDown}
            onPointerDown={begin} onPointerUp={() => stop(false)} onPointerLeave={() => stop(false)} />
        </div>
        <span id="sos-how" className="sr">Press and hold for three seconds. With a keyboard, press Enter to open a confirmation first.</span>
        <p className="center small muted gap-t">{!online ? 'You are offline. Calling 112 still works.' : 'It is only help once a service answers.'}</p>
        <div className="gap" />
        <MButton variant="secondary" red block onClick={() => callNote(nav, '112')}>Call 112</MButton>
        <div className="gap-l" />
        <Slab>
          <MRow icon="person-vcard" title="Medical ID" sub={`${USER.blood}, ${USER.allergies.length} allergies`} onClick={() => nav.push('medical')} />
          <MRow icon="people" title="Contacts" sub={`${CONTACTS.length} saved`} onClick={() => nav.push('contacts')} />
          <MRow icon="geo-alt" title="Location" sub={loc.granted ? 'On' : loc.perm === 'denied' ? 'Blocked in settings' : 'Not shared yet'} tone={loc.granted ? '' : 'warn'} onClick={() => nav.toast('This demo never reads or sends your location', 'geo-alt')} />
        </Slab>
        <p className="center small muted gap-t">Ambulance 108, patient transport 102. This demo sends nothing.</p>
      </div>
      {confirmSend && (
        <BottomSheet title="Ask for emergency help?" sub="Help is only confirmed once a service answers. Call 112 if you need it now." onClose={back}>
          <div className="stack s"><MButton variant="danger" block onClick={send}>Send request</MButton><MButton variant="quiet" block onClick={back}>Cancel</MButton></div>
        </BottomSheet>
      )}
    </>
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
  const online = useOnline();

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
      id: 'inc-' + now.getTime(), kind: 'SOS request', icon: 'exclamation-triangle', tone: 'amber',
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
    nav.toast('Recorded as cancelled — no dispatch was confirmed', 'x-circle');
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
      <div className="band-red" style={{ padding: '40px 20px 24px' }}>
        <MHeader variant="transparent" leading={<MBack light onClick={() => setConfirmCancel(true)} ariaLabel="Cancel request" />} title="Emergency request" />
        <div style={{ position: 'relative', textAlign: 'center', marginTop: 12 }} aria-live="polite">
          <span className="band-pill">
            <span className={`live-dot ${failed ? 'off' : ''}`} /> {heads[0]}
          </span>
          <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 26, margin: '12px 0 6px', letterSpacing: '-0.02em', lineHeight: 1.15 }}>{heads[1]}</h2>
          <p style={{ fontSize: 13.5, color: 'color-mix(in srgb, var(--on) 90%, transparent)', margin: 0 }}>{heads[2]}</p>
        </div>
      </div>

      <div className="scroll" style={{ flex: 1 }}>
        <MButton variant="danger" block icon="telephone" onClick={() => callNote(nav, '112')}>Call 112 now</MButton>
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
            <div className="btn-pair">
              <MButton variant="secondary" block icon="arrow-clockwise" onClick={() => send()}>Retry request</MButton>
              <MButton variant="secondary" block icon="chat-dots" onClick={() => nav.toast('Prototype only — no SMS was sent', 'chat-dots')}>Emergency SMS</MButton>
            </div>
            <div style={{ height: 8 }} />
            <MButton variant="secondary" block icon="share" onClick={() => nav.toast('Prototype only — no location was shared', 'geo-alt')}>Share location</MButton>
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
                <MRow icon="truck-front" iconTone="red" title={ack.responder.unit} sub={`Vehicle ${ack.responder.vehicle} · values verified at ${fmtClock(ack.responder.verifiedAt)}`} chev={false} />
                <MRow icon="clock" iconTone="amber" title={`Provider-stated arrival: ${ack.responder.etaMin} min`} sub="Stated by the acknowledging service — not live tracking" chev={false} />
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
          <div role="radiogroup" aria-label="Prototype only — simulated response state" style={{ display: 'grid', gap: 10 }}>
            {SIM_OPTIONS.map(o => (
              <button key={o.v} type="button" role="radio" aria-checked={sim === o.v} className="method-card pick" onClick={() => pickSim(o.v)}
                style={{ gap: 11, padding: '10px 12px', color: 'var(--fg-1)', fontFamily: 'inherit' }}>
                <Tick on={sim === o.v} />
                <span style={{ minWidth: 0 }}>
                  <span style={{ display: 'block', fontSize: 13.5, fontWeight: 700 }}>{o.label}</span>
                  <span style={{ display: 'block', fontSize: 11.5, color: 'var(--fg-muted)' }}>{o.hint}</span>
                </span>
              </button>
            ))}
          </div>
          <div className="kv" style={{ marginTop: 10, alignItems: 'center' }}>
            <span className="k" style={{ color: 'var(--fg-1)', fontSize: 13, lineHeight: 1.4, flex: 1, maxWidth: 'none' }}>Acknowledgement carries verified responder values</span>
            <MSwitch label="Acknowledgement carries verified responder values" on={ackVerified && sim === 'ack'} onChange={setAckVerified} disabled={sim !== 'ack'} />
          </div>
        </ProtoBox>
        <div style={{ height: 8 }} />
      </div>

      {confirmCancel && (
        <BottomSheet title="Cancel this emergency request?" sub={acked ? 'A service has acknowledged this request.' : 'This request has not been acknowledged.'} onClose={() => setConfirmCancel(false)}>
          <MBanner className="sos-warn" tone="warn" title="Cancelling in the app is not a stand-down">
            It does not end a phone call to 112, and it cannot guarantee that a provider who already accepted the request will stop. If you no longer need help, tell the service directly.
          </MBanner>
          <div style={{ height: 12 }} />
          <MButton variant="danger" block icon="telephone" onClick={() => callNote(nav, '112')}>Call 112 now</MButton>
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
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Emergency contacts" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add emergency contact" onClick={() => nav.push('addContact')} />} />
      <div className="scroll">
        <MBanner tone="info" title="Included in an SOS request">Attached to every emergency request. This prototype sends no messages.</MBanner>
        <div style={{ height: 16 }} />
        <div className="stack-10">
          {CONTACTS.map(c => (
            <div key={c.name} className="card-soft" style={{ display: 'flex', gap: 13, alignItems: 'center' }}>
              <Avatar tone={c.tone} size={44} radius={14}>{c.initials}</Avatar>
              <div className="t-col">
                <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: '2px 8px', minWidth: 0 }}>
                  <p className="t-title" style={{ flex: '0 1 auto', whiteSpace: 'normal' }}>{c.name}</p>
                  {c.primary && <MStatus tone="red" dot={false}>Primary</MStatus>}
                </div>
                <p className="t-sub">{c.rel} · <span className="tnum" style={{ whiteSpace: 'nowrap' }}>{c.phone}</span></p>
              </div>
              <MIconBtn icon="telephone" variant="solid" ariaLabel={`Call ${c.name}`} onClick={() => nav.toast(`Calling ${c.name.split(' ')[0]}…`, 'telephone')} />
            </div>
          ))}
        </div>
        <div style={{ height: 16 }} />
        <MButton variant="secondary" block icon="person-plus" onClick={() => nav.push('addContact')}>Add emergency contact</MButton>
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
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Medical ID" trailing={<MIconBtn icon="pencil" ariaLabel="Edit Medical ID" onClick={() => nav.push('editMedical')} />} />
      <div className="scroll">
        <div className="slab red" style={{ borderRadius: 22, padding: 14, marginBottom: 10 }}>
          <div style={{ position: 'relative', display: 'flex', alignItems: 'center', gap: 13 }}>
            <Avatar tone="red" size={52} radius={16} style={{ background: 'color-mix(in srgb, var(--on) 20%, transparent)' }}>{USER.initials}</Avatar>
            <div style={{ minWidth: 0 }}>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 19, margin: 0 }}>{USER.name}</p>
              <p style={{ fontSize: 12.5, margin: '2px 0 0' }}>{USER.age} · {USER.sex} · {USER.blood}</p>
              {A.linked && <p style={{ fontFamily: 'var(--font-mono)', fontSize: 11.5, margin: '3px 0 0', letterSpacing: '.03em' }}>{A.identity.number}</p>}
            </div>
            <div style={{ marginLeft: 'auto', textAlign: 'center', flexShrink: 0 }}>
              <div style={{ background: 'var(--plaque)', borderRadius: 9, padding: 4, lineHeight: 0 }}><QrMock size={44} seed={A.identity.number} fg="var(--ink)" logo={false} /></div>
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
            ['allergies', 'Allergies', USER.allergies, 'red', 'exclamation-triangle'],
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
          <MRow icon="unlock" iconTone="red" title="Break the Glass" sub="Emergency access to these four items" onClick={() => nav.push('abhaEmergency')} />
        </MList>
      </div>
    </React.Fragment>
  );
}

// The old "active dispatch" screen is gone: acknowledgement now lives inside
// ScreenSosRequest, so the legacy route can never show dispatch on its own.
Object.assign(window, { ScreenSos, ScreenSosRequest, ScreenSosActive: ScreenSosRequest, ScreenContacts, ScreenMedical });

// screens_sos.jsx: asking for help (hold SOS), what happens after it, emergency contacts, Medical ID.
// Nothing after the hold claims help, an arrival time or a crew unless a service answered and named them.
// The only service that can answer here is the simulator at the bottom of the request screen.

const { useState, useEffect, useRef } = React;

// We only read whether location is allowed: no prompt, no position, nothing sent.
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
  const off = (window.DB.PRIVACY || {}).location === false;   // the person's own switch comes first
  const words = off ? 'Off in Privacy, not sent' : { granted: 'Allowed, accuracy not measured', prompt: 'Off, not sent', denied: 'Blocked, not sent', unsupported: 'Not available on this phone' }[perm];
  return { perm, off, granted: perm === 'granted' && !off, words: words || 'Not verified' };
}

// A prototype must never open a call. `who` is a number or a name
function callNote(nav, who) { nav.toast(`Demo only. This would call ${who}`, 'telephone'); }
const shareLocation = (nav, loc) => (loc.off ? nav.push('privacy') : nav.toast(loc.perm === 'denied' ? 'Demo only. This would open Settings, Location' : 'Demo only. This would share your location', 'geo-alt'));
const fmtClock = (d) => d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit', second: '2-digit' });
function ScreenSos({ nav }) {
  const [progress, setProgress] = useState(0);
  const [holding, setHolding] = useState(false);
  const [confirmSend, setConfirmSend] = useState(false);
  const stage = useRef(null);
  const timer = useRef(null);
  const start = useRef(0), finger = useRef(null);
  const HOLD = 3000;
  const focusSos = () => { const b = stage.current && stage.current.querySelector('.dome'); if (b) b.focus(); };
  // Keyboard / switch control can't hold: Enter or Space opens a confirmation
  // instead, and never sends on the keystroke itself.
  const onKeyDown = (e) => {
    if (e.key !== 'Enter' && e.key !== ' ' && e.key !== 'Spacebar') return;
    e.preventDefault(); e.stopPropagation();
    stop(false); setConfirmSend(true);
  };

  // Screen readers and voice control send a click without a press, or a very short one. A longer press let go is a cancel
  const onClick = (e) => { const held = Date.now() - start.current; if (e.detail !== 0 && finger.current !== null) return; if (e.detail === 0 || held < 400) { stop(false); setConfirmSend(true); } };

  const tick = () => {
    const p = Math.min(1, (Date.now() - start.current) / HOLD);
    setProgress(p);
    if (p >= 1) { stop(true); nav.replace('sosPending'); }
  };
  const begin = (e) => { e.preventDefault(); if (finger.current !== null) return; finger.current = e.pointerId; setHolding(true); start.current = Date.now(); clearInterval(timer.current); timer.current = setInterval(tick, 40); };
  const letGo = (e) => { if (e.pointerId === finger.current) stop(false); };   // a second finger does not end the hold of the first
  const stop = (done) => { finger.current = null; clearInterval(timer.current); setHolding(false); if (!done) setProgress(0); };
  useEffect(() => () => clearInterval(timer.current), []);

  const { CONTACTS, USER } = window.DB, loc = useLocationStatus(), online = useOnline(), send = () => { setConfirmSend(false); nav.replace('sosPending'); };
  const back = () => { setConfirmSend(false); focusSos(); };
  return (
    <>
      <MLargeHead title="Emergency" trailing={<MIconBtn icon="clock-history" onClick={() => nav.push('incidents')} ariaLabel="Past requests" />} />
      <div className="scroll">
        <div ref={stage}>
          <SosBig progress={progress} holding={holding} sub={holding ? 'Let go to cancel' : 'Hold 3 seconds'}
            aria-label="SOS. Ask for emergency help" aria-describedby="sos-how" aria-haspopup="dialog" onKeyDown={onKeyDown} onClick={onClick}
            onPointerDown={begin} onPointerUp={letGo} onPointerLeave={letGo} onPointerCancel={letGo} />
        </div>
        <span id="sos-how" className="sr">Press and hold for three seconds. With a keyboard, press Enter to open a confirmation first.</span>
        <p className={`center small gap-t ${online ? 'muted' : 'warn'}`}>{online ? <>It is only help once a service answers.{!loc.granted && <><br />It goes without your location, so call&nbsp;112 and say where&nbsp;you&nbsp;are.</>}</> : 'You are offline, an SOS cannot be sent. Call\u00a0112 and say where you are.'}</p>
        <div className="gap" />
        <MButton variant="secondary" red block onClick={() => callNote(nav, '112')}>Call 112</MButton>
        <div className="gap-l" />
        <Slab>
          <MRow icon="person-vcard" title="Medical ID" sub={`${USER.blood}, ${USER.allergies.length} allergies`} onClick={() => nav.push('medical')} />
          <MRow icon="people" title="Contacts" sub={`${CONTACTS.length} saved`} onClick={() => nav.push('contacts')} />
          <MRow icon="geo-alt" title="Location" sub={loc.off ? 'Off in Privacy, tap to change' : loc.perm === 'denied' ? 'Blocked, allow in Settings' : loc.perm === 'unsupported' ? loc.words : `${loc.granted ? 'On' : 'Off'}, tap to share now`} tone={loc.granted ? '' : 'warn'} chev={false}
            onClick={() => shareLocation(nav, loc)} />
        </Slab>
        <p className="center small muted gap-t">Ambulance 108, patient transport 102.<br />This demo sends nothing.</p>
      </div>
      {confirmSend && (
        <BottomSheet title="Ask for emergency help?" sub="Help is only confirmed once a service answers. Call 112 if you need it now." onClose={back}>
          <div className="stack s"><MButton variant="danger" block onClick={send}>Send request</MButton><MButton variant="quiet" block onClick={back}>Cancel</MButton></div>
        </BottomSheet>
      )}
    </>
  );
}

// ── After the hold ────────────────────────────────────────────────────
// sending, then no answer yet, answered, not sent or offline, then cancelled.
// The ring says it without words: right half sent, left half answered.
const SOS_PHASE = {
  sending: { ring: ['todo', 'todo'], icon: 'broadcast', title: 'Sending your request', text: 'Nothing is confirmed yet. Do\u00a0not\u00a0wait for this app, call\u00a0112.', service: 'Sending, not confirmed' },
  unack: { ring: ['done', 'todo'], title: 'No answer yet', text: 'No help is confirmed. Do\u00a0not\u00a0wait for this app, call\u00a0112.', service: 'Sent, not confirmed' },
  ack: { ring: ['done', 'done'], icon: 'check-lg', title: 'A service answered', text: 'It has your request. That does not confirm that anyone has left for you.' },
  failed: { ring: ['late', 'todo'], icon: 'x-lg', title: 'Request not sent', text: 'No service has it and nobody is on the way. Call\u00a0112.' },
  offline: { ring: ['late', 'todo'], icon: 'wifi-off', title: 'Request not sent', text: 'You are offline. No service has it and nobody is on the way. Call\u00a0112.' },
};
const SOS_SIM = [
  ['none', 'No answer', 'The usual case here'],
  ['ack', 'A service answers', 'A simulated control room accepts'],
  ['failed', 'Sending fails', 'Delivery is not confirmed'],
  ['offline', 'No connection', 'Nothing leaves the phone'],
];
const SOS_DATA = ['Last known location', 'Medical ID', 'Contact list'];

// What a simulated answer carries. `responder` stays empty unless the tester asks for confirmed values.
function makeAck(withResponder, located) {
  const at = window.DB.now();
  return {
    at, provider: 'Simulated control room',
    caseId: `SIM-${at.getFullYear()}-${Math.floor(Math.random() * 9000) + 1000}`,
    accepted: SOS_DATA.slice(located ? 0 : 1),
    responder: withResponder ? { unit: 'Unit 12', level: 'basic life support', vehicle: 'KA-01-AB-1234', etaMin: 9, verifiedAt: at } : null,
  };
}

// The day and time as the other past requests show them: 12 Jun, 1:05 PM
const incNow = () => { const { now, dayText } = window.DB, at = now(); return `${dayText(at).replace(/ \d{4}$/, '')} · ${at.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' })}`; };
// The outcome goes into Past requests, word for word what is known and no more
function saveSosRequest({ phase, began, ack, sentAt, attempt }) {
  const now = window.DB.now(), sent = phase !== 'offline' && phase !== 'failed';
  const [status, outcome, last] = ack ? ['Cancelled after an answer', 'You cancelled here after a simulated answer. That does not call off a service that accepted.', 'Cancelled here, the service is not confirmed as stood down']
    : sent ? ['Cancelled, never answered', 'You cancelled before any service answered. Nobody was sent.', 'Cancelled by you before any answer']
      : ['Not sent', 'The request could not be delivered, then you cancelled it. No service was contacted.', 'Cancelled by you, never confirmed as delivered'];
  window.DB.INCIDENTS.unshift({
    id: `inc-${now.getTime()}`, kind: 'SOS request', icon: 'exclamation-triangle', tone: 'amber', status, outcome,
    when: incNow(), responder: ack ? ack.provider : 'No service answered',
    timeline: [
      [fmtClock(sentAt), `Request started, attempt ${attempt}`],
      [fmtClock(sentAt), phase !== 'offline' ? 'The phone was online' : began ? 'The phone was online, then the connection dropped. Nothing was sent' : 'The phone was offline, nothing was sent'],
      ...(ack ? [[fmtClock(ack.at), `${ack.provider} answered, case ${ack.caseId}`]] : []),
      [fmtClock(now), last],
    ],
    shared: ack ? ack.accepted : [],
  });
}

function ScreenSosRequest({ nav }) {
  const loc = useLocationStatus(), online = useOnline(), { CONTACTS } = window.DB;
  const [sim, setSim] = useState('none'), [named, setNamed] = useState(false);   // the simulator: which answer, and does it name a crew
  const [phase, setPhase] = useState(window.NetSim.offline ? 'offline' : 'sending'), [ack, setAck] = useState(null);
  const [sentAt, setSentAt] = useState(window.DB.now), [attempt, setAttempt] = useState(1), [waited, setWaited] = useState(0);
  const [began, setBegan] = useState(!window.NetSim.offline);   // was there a connection when this attempt started
  const [leaving, setLeaving] = useState(false);

  // Every new attempt first clears the last answer: an old answer or arrival time is never carried over.
  const send = (s = sim) => { setAck(null); setWaited(0); setSentAt(window.DB.now()); setAttempt(n => n + 1); const up = s !== 'offline' && online; setBegan(up); setPhase(up ? 'sending' : 'offline'); };
  const pickSim = (v) => { setSim(v); send(v); };
  useEffect(() => {
    if (phase !== 'sending') return;
    const t = setTimeout(() => {
      if (!online || sim === 'offline') return setPhase('offline');
      if (sim === 'failed') return setPhase('failed');
      if (sim === 'ack') { setAck(makeAck(named, loc.granted)); return setPhase('ack'); }
      setPhase('unack');
    }, 1600);
    return () => clearTimeout(t);
  }, [phase, sim, named, online]);
  useEffect(() => {
    if (phase !== 'unack') return;
    const t = setInterval(() => setWaited(s => s + 1), 1000);
    return () => clearInterval(t);
  }, [phase]);
  useEffect(() => { if (phase === 'ack' && ack) setAck({ ...ack, responder: makeAck(named).responder }); }, [named]);   // same answer, same case: only the crew changes

  // The connection belongs to the attempt: one that got past sending went out online, whatever the phone does later
  const cut = phase === 'offline' || (phase === 'sending' && !online);
  const cancel = () => {
    saveSosRequest({ phase: cut ? 'offline' : phase, began, ack, sentAt, attempt });
    setLeaving(false); nav.reset('sos');
    nav.toast(ack ? 'Cancelled here. Tell the service yourself' : 'Cancelled. No help was confirmed', 'x-circle');
  };

  const now = SOS_PHASE[phase], failed = phase === 'failed' || phase === 'offline', crew = ack && ack.responder;
  const located = ack ? ack.accepted.includes(SOS_DATA[0]) : loc.granted;
  const where = (s) => (located ? s : ack ? `${s} They do not have your location, so call\u00a0112 and say where you are.` : s.replace(/(call.112)\.$/i, '$1 and say where you are.'));   // nothing else tells them
  const text = where(crew ? 'Their estimate, not live tracking. Nobody is confirmed to have left.' : phase === 'offline' && online && sim !== 'offline' ? 'No service has it. You are back online, try again now or call\u00a0112.' : now.text);
  return (
    <>
      <MHeader leading={<MBack icon="x-lg" onClick={() => setLeaving(true)} ariaLabel="Cancel request" />} title="Your SOS" />
      <div className="scroll">
        <div className="moment">
          <Dial size={176} parts={now.ring} label={phase === 'unack' ? 'Sent, waiting for an answer' : crew ? `They say ${crew.etaMin} minutes` : now.title}>
            {phase === 'unack' ? <><span className="t num">{Math.floor(waited / 60)}:{String(waited % 60).padStart(2, '0')}</span><span className="s">waiting</span></>
              : crew ? <><span className="n num">{crew.etaMin}</span><span className="s">min, they say</span></> : <span className="n"><I name={now.icon} /></span>}
          </Dial>
          <h2 aria-live="polite">{now.title}</h2>
          <p aria-live="polite">{text}</p>
        </div>
        <div className="gap" />
        {failed ? <Keys items={[
          { icon: 'arrow-clockwise', label: 'Try again', onClick: () => send() },
          { icon: 'chat-dots', label: 'Send SMS', onClick: () => nav.toast('This demo sends no SMS', 'chat-dots') },
          { icon: 'geo-alt', label: 'Location', aria: 'Share location', onClick: () => shareLocation(nav, loc) },
          { icon: 'people', label: 'Contacts', aria: 'Call your contacts', onClick: () => nav.push('contacts') },
        ]} /> : <Slab label="Who was told">
          {ack ? <MRow icon="headset" title={ack.provider} sub={crew ? `${crew.unit}, ${crew.vehicle}` : 'No crew or arrival time yet'} tone={crew ? '' : 'warn'} />
            : <MRow icon="headset" title="Emergency service" sub={now.service} tone="warn" />}
          <MRow icon="people" title={`Your ${CONTACTS.length} contacts`} sub="No message confirmed" tone="warn" onClick={() => nav.push('contacts')} />
        </Slab>}
        <MDisclosure label="Details">
          <KV rows={[
            ['Attempt', `${attempt}, ${fmtClock(sentAt)}`],
            ack && ['Answered', fmtClock(ack.at)], ack && ['Case', ack.caseId],
            crew && ['Crew', `${crew.unit}, ${crew.level}, confirmed ${fmtClock(crew.verifiedAt)}`],
            ['Connection', cut ? (began ? 'Dropped while sending' : 'Offline') : online ? 'Online' : 'Offline now, sent while online'],
            ['Location', loc.words],
            [ack ? 'They accepted' : 'Tried to send', ack ? ack.accepted.join(', ') : SOS_DATA.slice(loc.granted ? 0 : 1).join(', ')],
          ]} />
        </MDisclosure>
        <ProtoBox>
          <p>No emergency service is connected. Pick the answer to simulate.</p>
          <div role="radiogroup" aria-label="Demo only, simulated answer"><Slab>{SOS_SIM.map(([v, title, sub]) => <MRow key={v} title={title} sub={sub} picked={sim === v} onClick={() => pickSim(v)} />)}</Slab></div>
          <MRow title="The answer names a crew" end={<MSwitch label="The answer names a crew" on={named && sim === 'ack'} onChange={setNamed} disabled={sim !== 'ack'} />} />
        </ProtoBox>
      </div>
      <Foot>
        <MButton variant="danger" block icon="telephone" onClick={() => callNote(nav, '112')}>Call 112</MButton>
        <MButton variant="quiet" block onClick={() => setLeaving(true)}>Cancel request</MButton>
      </Foot>
      {leaving && (
        <BottomSheet title="Cancel this request?" sub={ack ? 'A service has answered it.' : 'No service has answered it.'} onClose={() => setLeaving(false)}>
          <div className="stack">
            <MBanner tone="warn" title="This does not call anyone off">A 112 call goes on, and a service that accepted may still come. If you no longer need help, tell them yourself.</MBanner>
            <MButton variant="danger" block icon="telephone" onClick={() => callNote(nav, '112')}>Call 112</MButton>
            <MButton variant="secondary" block onClick={cancel}>Cancel and keep a record</MButton>
            <MButton variant="quiet" block onClick={() => setLeaving(false)}>Keep the request open</MButton>
          </div>
        </BottomSheet>
      )}
    </>
  );
}

// ── Emergency contacts: who is called first ───────────────────────────
function ScreenContacts({ nav }) {
  const { CONTACTS } = window.DB, first = CONTACTS.filter(c => c.primary), rest = CONTACTS.filter(c => !c.primary);
  const list = (all) => <Slab>{all.map(c => (
    <div className="pair" key={c.name + c.phone}>
      <MRow lead={<Avatar>{c.initials}</Avatar>} title={c.name} sub={<>{c.rel}<br />{c.phone}</>} chev={false} onClick={() => nav.push('addContact', { edit: c })} />
      <MIconBtn icon="telephone" ariaLabel={`Call ${c.name}`} onClick={() => callNote(nav, c.name.split(' ')[0])} />
    </div>
  ))}</Slab>;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Emergency contacts" />
      <div className="scroll">
        {first.length > 0 && <><SectionLabel>Called first</SectionLabel>{list(first)}<SectionLabel>Then</SectionLabel></>}
        {list(rest)}
        <p className="small muted gap-t">This list goes with every SOS. This demo sends no messages.</p>
      </div>
      <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => nav.push('addContact')}>Add a contact</MButton></Foot>
    </>
  );
}

// ── Medical ID: what a stranger has to read in an emergency ───────────
const MEDID_SHOWN = [['allergies', 'Allergies'], ['conditions', 'Conditions'], ['meds', 'Medicines'], ['contacts', 'Contacts']];

function ScreenMedical({ nav }) {
  const { USER, CONTACTS } = window.DB, A = useAbha(), [sheet, setSheet] = useState(false);
  const [share, setShare] = useState(USER.shown || { allergies: true, conditions: true, meds: true, contacts: true });
  USER.shown = share;
  const hidden = MEDID_SHOWN.filter(([k]) => !share[k]).map(([, label]) => label), call = CONTACTS.find(c => c.primary) || CONTACTS[0];
  const words = (all) => (all.length ? all.join(', ') : 'None recorded');
  const has = { allergies: words(USER.allergies), conditions: words(USER.conditions), meds: words(window.DB.RX.filter(r => r.active).map(r => `${r.name} ${r.dose}`)), contacts: `${CONTACTS.length} saved` };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={USER.name} sub="Medical ID" trailing={<MIconBtn icon="pencil" ariaLabel="Edit Medical ID" onClick={() => nav.push('editMedical')} />} />
      <div className="scroll">
        <Dial size={200} label={`Blood group ${USER.blood}`}><span className="n">{USER.blood}</span><span className="s">Blood group</span></Dial>
        <div className="gap" />
        <h2 className={`say center ${USER.allergies.length ? 'bad' : ''}`}>{USER.allergies.length ? `Allergic to ${words(USER.allergies)}` : 'No allergies recorded'}</h2>
        <div className="gap-l" />
        <Slab><KV rows={[['Conditions', has.conditions], ['Medicines', has.meds], ['Age', words([USER.age, USER.sex.toLowerCase()].filter(x => x || x === 0))], ['Body', words([USER.height, USER.weight].filter(Boolean))]]} /></Slab>
        <SectionLabel action={`All ${CONTACTS.length}`} onAction={() => nav.push('contacts')}>Call</SectionLabel>
        <Slab><MRow lead={<Avatar>{call.initials}</Avatar>} title={call.name} sub={call.rel} end={<MIconBtn icon="telephone" ariaLabel={`Call ${call.name}`} onClick={() => callNote(nav, call.name.split(' ')[0])} />} /></Slab>
        <SectionLabel>More</SectionLabel>
        <Slab>
          <MRow icon="eye" title="Shown in an SOS" sub={hidden.length ? `${hidden.join(', ')} hidden` : 'Nothing is hidden'} tone={hidden.length ? 'warn' : ''} onClick={() => setSheet(true)} />
          <MRow icon="link-45deg" title={A.linked ? 'ABHA card' : 'Link ABHA'} sub={A.linked ? A.identity.number : 'Use it as your medical ID'} onClick={() => nav.push(A.linked ? 'abhaCard' : 'abhaHub')} />
          <MRow icon="unlock" title="Emergency access" sub="For doctors when you cannot answer" onClick={() => nav.push('abhaEmergency')} />
        </Slab>
      </div>
      {sheet && (
        <BottomSheet title="Shown in an SOS" sub="What responders can read about you" onClose={() => setSheet(false)} foot={<MButton block onClick={() => setSheet(false)}>Done</MButton>}>
          {MEDID_SHOWN.map(([k, label]) => <MRow key={k} title={label} sub={has[k]} end={<MSwitch label={`Show ${label.toLowerCase()} in an SOS`} on={share[k]} onChange={(v) => setShare({ ...share, [k]: v })} />} />)}
        </BottomSheet>
      )}
    </>
  );
}

// One screen owns every state after the hold, so the older route sosActive can never show help on its own.
Object.assign(window, { incNow, ScreenSos, ScreenSosRequest, ScreenSosActive: ScreenSosRequest, ScreenContacts, ScreenMedical });

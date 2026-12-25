// prejoin.jsx — Pre-join check for video consultations.
//   Fail-closed by design: camera, microphone and recording are OFF on every
//   fresh pre-join. Nothing is captured until the patient joins, and every
//   exit path (Cancel / Escape / backdrop / denial / failure / unmount) stops
//   whatever was acquired. Recording consent is collected separately from
//   joining and can be declined without blocking the consultation.
const { useState: usePjState, useEffect: usePjEffect, useRef: usePjRef } = React;

// Single owner of "live" capture for the prototype. Real tracks would come from
// getUserMedia; these stand in for them so acquire/release/stop is modelled
// honestly (and simulated permission/device states stay consistent in-call).
const PjMedia = {
  tracks: {},
  env: { camBlocked: false, micMissing: false, offline: false },
  acquire(kind) {
    if (kind === 'camera' && this.env.camBlocked) return false;
    if (kind === 'mic' && this.env.micMissing) return false;
    this.tracks[kind] = { kind, live: true, stop() { this.live = false; } };
    return true;
  },
  release(kind) { const t = this.tracks[kind]; if (t) { t.stop(); delete this.tracks[kind]; } },
  stopAll() { Object.keys(this.tracks).forEach(k => this.release(k)); },
  liveKinds() { return Object.keys(this.tracks); },
};
const pjOffline = () => PjMedia.env.offline || (window.NetSim && window.NetSim.forced) || navigator.onLine === false;

// Row: persistent label + truthful On/Off word (never colour alone) + switch.
function PjControl({ icon, tone, title, state, note, noteTone, on, onChange, label, id, innerRef, busy }) {
  return (
    <div className="m-list-row" style={{ alignItems: 'flex-start', height: 'auto' }}>
      <span className={`ico tone-${tone}`} style={{ marginTop: 2 }}><I name={icon} /></span>
      <div className="meta" style={{ minWidth: 0, overflow: 'visible' }}>
        <p className="t">{title}</p>
        <p className="s" id={id} style={{ display: 'block', whiteSpace: 'normal', overflow: 'visible', textOverflow: 'clip', WebkitLineClamp: 'unset', lineHeight: 1.45, textWrap: 'pretty', ...(noteTone === 'warn' ? { color: 'var(--warn-fg)', fontWeight: 600 } : null) }}>
          <strong style={{ color: 'var(--fg-1)' }}>{state}</strong>{note ? ' · ' + note : ''}
        </p>
      </div>
      <MSwitch on={on} onChange={onChange} label={label} describedBy={id} innerRef={innerRef} busy={busy} />
    </div>
  );
}

function PreJoinSheet({ doctor, appt, patient = 'Aarav Patel', onCancel, onJoin }) {
  const box = usePjRef(null);
  const [entering, setEntering] = usePjState(true);
  const [cam, setCam] = usePjState(false);
  const [mic, setMic] = usePjState(false);
  const [rec, setRec] = usePjState(false);
  const [busy, setBusy] = usePjState('');
  const [tried, setTried] = usePjState({ camera: false, mic: false });
  const [offline, setOffline] = usePjState(pjOffline());
  const [checking, setChecking] = usePjState(false);
  const [env, setEnv] = usePjState({ ...PjMedia.env });

  // Fresh pre-join: nothing is acquired, whatever a previous session held is released.
  usePjEffect(() => { PjMedia.stopAll(); return () => {}; }, []);
  usePjEffect(() => { const t = setTimeout(() => setEntering(false), 480); return () => clearTimeout(t); }, []);
  usePjEffect(() => {
    const el = box.current;
    if (el) { const f = el.querySelector('button,[href],input,select,textarea,[tabindex]:not([tabindex="-1"])'); (f || el).focus(); }
    const onKey = (e) => {
      if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); onCancel(); return; }
      if (e.key !== 'Tab' || !box.current) return;
      const items = Array.from(box.current.querySelectorAll('button,[href],input,select,textarea,[tabindex]:not([tabindex="-1"])')).filter(n => !n.disabled && n.offsetParent !== null);
      if (!items.length) return;
      const first = items[0], last = items[items.length - 1];
      if (e.shiftKey && (document.activeElement === first || !box.current.contains(document.activeElement))) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    };
    document.addEventListener('keydown', onKey, true);
    const net = () => setOffline(pjOffline());
    window.addEventListener('online', net); window.addEventListener('offline', net);
    return () => { document.removeEventListener('keydown', onKey, true); window.removeEventListener('online', net); window.removeEventListener('offline', net); };
  }, []);

  const setSim = (patch) => {
    PjMedia.env = { ...PjMedia.env, ...patch };
    setEnv({ ...PjMedia.env });
    setOffline(pjOffline());
    if (patch.offline === false) setChecking(false);
    // A simulated block/removal must not leave anything running or claimed on.
    if (patch.camBlocked && cam) { PjMedia.release('camera'); setCam(false); }
    if (patch.micMissing && mic) { PjMedia.release('mic'); setMic(false); }
  };

  const ask = (kind, next) => {
    const isCam = kind === 'camera';
    const set = isCam ? setCam : setMic;
    if (!next) { PjMedia.release(kind); set(false); return; }
    setBusy(kind); setTried(t => ({ ...t, [kind]: true }));
    setTimeout(() => {
      setBusy('');
      if (!PjMedia.acquire(kind)) { set(false); return; }   // stays off; guidance is derived below
      set(true);
    }, 520);
  };

  const retry = () => {
    setChecking(true);
    setTimeout(() => { setChecking(false); setOffline(pjOffline()); }, 700);
  };

  // Every message below is derived from current state only — nothing can go stale.
  const camState = env.camBlocked ? 'blocked' : busy === 'camera' ? 'asking' : cam ? 'on' : 'off';
  const micState = env.micMissing ? 'missing' : busy === 'mic' ? 'asking' : mic ? 'on' : 'off';
  const camNote = camState === 'blocked' ? (tried.camera ? 'Permission denied. Allow camera for this app in your browser settings, then turn it on again.' : 'Blocked for this app in your browser settings. Allow camera access to turn it on.')
    : camState === 'asking' ? 'Requesting permission…' : camState === 'on' ? 'Sharing video with your clinician' : 'Off by default';
  const micNote = micState === 'missing' ? 'No microphone detected. Connect or enable one, then turn the mic on again.'
    : micState === 'asking' ? 'Requesting permission…' : micState === 'on' ? 'Your clinician can hear you' : 'Off by default';
  const statusMsg = checking ? 'Rechecking your connection…'
    : offline ? 'Offline — Join is unavailable until your connection returns.'
    : busy ? `Requesting ${busy === 'camera' ? 'camera' : 'microphone'} permission…`
    : (camState === 'blocked' || micState === 'missing')
      ? `${camState === 'blocked' ? 'Camera blocked in browser settings. ' : ''}${micState === 'missing' ? 'No microphone detected. ' : ''}That control stays off — you can still join.`
    : `Ready to join ${cam && mic ? 'with camera and mic on' : cam ? 'with camera on, mic off' : mic ? 'with mic on, camera off' : 'with camera and mic off'}. ${rec ? 'Recording consent given — nothing records until the call connects.' : 'Not recording.'}`;

  const cta = offline ? 'Join unavailable — offline'
    : (!cam && !mic) ? 'Join without camera or mic'
    : !cam ? 'Join without camera'
    : !mic ? 'Join muted' : 'Join with camera and mic';

  const join = () => { if (!offline) onJoin({ cam, mic, recording: rec }); };

  const a = entering ? ' sheet-anim' : '';
  const when = appt ? `${appt.when}, ${appt.time}` : 'Now';
  const chip = (on, label, key) => (
    <button key={key} type="button" role="switch" aria-checked={on} className={`m-chip btg-switch ${on ? 'active' : ''}`}
      style={{ fontSize: 11.5 }} onClick={() => setSim({ [key]: !on })}>{label}</button>
  );
  const ready = (ok, text, warnText) => (
    <span style={{ display: 'inline-flex', alignItems: 'center', gap: 6, fontSize: 12.5, color: ok ? 'var(--fg-2)' : 'var(--warn-fg)', fontWeight: ok ? 500 : 600 }}>
      <I name={ok ? 'check-circle-fill' : 'exclamation-triangle-fill'} style={{ fontSize: 12 }} />{ok ? text : warnText}
    </span>
  );

  return (
    <React.Fragment>
      <div className={`sheet-scrim${a}`} onClick={onCancel} />
      <div className={`sheet${a}`} ref={box} role="dialog" aria-modal="true" aria-labelledby="pj-title" aria-describedby="pj-sub" tabIndex={-1}>
        <div className="handle" />
        <h3 id="pj-title">Pre-join check</h3>
        <p id="pj-sub">Camera, mic and recording start off. Nothing is captured until you join.</p>

        <div style={{ maxHeight: 500, overflowY: 'auto', margin: '0 -4px', padding: '0 4px 2px' }}>
          <div className="card-soft" style={{ marginBottom: 12 }}>
            <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
              <Avatar tone={doctor.tone} size={44} radius={14}>{doctor.initials}</Avatar>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{doctor.name}</p>
                <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{doctor.spec} · Video consultation</p>
              </div>
              <MStatus tone="blue" dot={false}><I name="camera-video-fill" />Video</MStatus>
            </div>
            <div style={{ display: 'grid', gap: 4, marginTop: 12, paddingTop: 10, borderTop: '1px solid var(--border-1)' }}>
              <p style={{ fontSize: 12.5, color: 'var(--fg-2)', margin: 0 }}>Patient · <strong style={{ color: 'var(--fg-1)' }}>{patient}</strong></p>
              <p style={{ fontSize: 12.5, color: 'var(--fg-2)', margin: 0 }}>When · <strong style={{ color: 'var(--fg-1)' }}>{when}</strong></p>
            </div>
          </div>

          <div className="card-soft" style={{ display: 'flex', flexWrap: 'wrap', gap: '4px 14px', marginBottom: 12, alignItems: 'center' }}>
            {ready(!offline, 'Service reachable', 'Offline — service unreachable')}
            {ready(!env.camBlocked, 'Camera available', 'Camera blocked')}
            {ready(!env.micMissing, 'Mic available', 'No microphone')}
            {offline && (
              <div style={{ flexBasis: '100%', marginTop: 4 }}>
                <MButton variant="secondary" icon="arrow-repeat" onClick={retry}>{checking ? 'Checking…' : 'Retry connection'}</MButton>
              </div>
            )}
          </div>

          <div style={{ height: 92, borderRadius: 16, marginBottom: 8, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 4, ...(cam
            ? { background: 'linear-gradient(135deg, #475569, #1e293b)', color: '#fff', border: '1px solid var(--border-1)' }
            : { background: 'var(--bg-2)', border: '1.5px dashed var(--border-2)', color: 'var(--fg-muted)' }) }}>
            <I name={cam ? 'person-fill' : 'camera-video-off-fill'} style={{ fontSize: 20, opacity: .85 }} />
            <p style={{ margin: 0, fontSize: 12.5, fontWeight: 600 }}>{cam ? 'Camera on · local preview' : 'Camera off — no video is being captured'}</p>
          </div>
          <MList style={{ marginBottom: 12 }}>
            <PjControl icon="camera-video-fill" tone="blue" title="Camera" id="pj-cam-note"
              state={cam ? 'On' : 'Off'} note={camNote}
              noteTone={camState === 'blocked' ? 'warn' : undefined} busy={busy === 'camera'}
              on={cam} onChange={(v) => ask('camera', v)} label="Camera" />
            <PjControl icon="mic-fill" tone="purple" title="Microphone" id="pj-mic-note"
              state={mic ? 'On' : 'Off'} note={micNote}
              noteTone={micState === 'missing' ? 'warn' : undefined} busy={busy === 'mic'}
              on={mic} onChange={(v) => ask('mic', v)} label="Microphone" />
          </MList>

          <SectionLabel>Recording (optional)</SectionLabel>
          <MList style={{ marginBottom: 8 }}>
            <PjControl icon="record-circle" tone="red" title="Record this consultation" id="pj-rec-note"
              state={rec ? 'Consent given' : 'Off'}
              note={rec ? 'Recording can start once connected' : 'Separate from joining — you can decline'}
              on={rec} onChange={setRec}
              label="Consent to record this consultation" />
          </MList>
          <p className="muted" style={{ fontSize: 12, margin: '0 2px 14px', lineHeight: 1.5 }}>Optional. Decline or withdraw any time — the consult still goes ahead.</p>

          <ProtoBox>
            <p className="muted" style={{ fontSize: 12, margin: '4px 0 10px', lineHeight: 1.5 }}>No real device or network is used. Simulate a state:</p>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
              {chip(env.camBlocked, 'Camera blocked', 'camBlocked')}
              {chip(env.micMissing, 'No microphone', 'micMissing')}
              {chip(env.offline, 'Offline', 'offline')}
            </div>
          </ProtoBox>
        </div>

        <p aria-live="polite" role="status" style={{ minHeight: 16, fontSize: 12, margin: '10px 2px 0', color: 'var(--fg-muted)', lineHeight: 1.4 }}>{statusMsg}</p>

        <MButton variant="primary" block icon={cam ? 'camera-video-fill' : 'camera-video-off-fill'} onClick={join}
          disabled={offline} style={offline ? { opacity: .55 } : undefined}>{cta}</MButton>
        <div className="spacer-8" />
        <MButton variant="ghost" block onClick={onCancel}>Cancel</MButton>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { PjMedia, pjOffline, PreJoinSheet, PjControl });

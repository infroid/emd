// prejoin.jsx: the check before a video visit.
//   Safe by default: camera, microphone and recording are OFF on every
//   fresh pre-join. Nothing is captured until the patient joins, and every
//   exit path (Cancel / Escape / backdrop / denial / failure / unmount) stops
//   whatever was acquired. Recording consent is collected separately from
//   joining and can be declined without blocking the consultation.
const { useState: usePjState, useEffect: usePjEffect, useRef: usePjRef } = React;

// Single owner of "live" capture for the prototype. Real tracks would come from
// getUserMedia; these stand in for them so acquire/release/stop is modelled
// honestly (and simulated permission/device states stay consistent in-call).
const PjMedia = {
  tracks: {}, checked: null,   // checked: what a finished check allows. The call takes it once, a link cannot bring it
  env: { camBlocked: false, micMissing: false, offline: false, onTime: null },   // onTime: the visit whose time the demo says has come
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

function PreJoinSheet({ doctor, appt, test: only, onCancel, onJoin }) {
  const box = usePjRef(null), scrim = usePjRef(null), opener = usePjRef(document.activeElement);
  useSheetMotion(box, scrim);
  const [cam, setCam] = usePjState(false);
  const [mic, setMic] = usePjState(false);
  const [rec, setRec] = usePjState(false);
  const [busy, setBusy] = usePjState({}), asking = usePjRef({}), joined = usePjRef(false);   // one open question per device
  const [offline, setOffline] = usePjState(pjOffline());
  const [checking, setChecking] = usePjState(false), [, tick] = usePjState(0);
  usePjEffect(() => { const t = setInterval(() => tick(n => n + 1), 10000); return () => clearInterval(t); }, []);   // the time goes on while the sheet is open
  const [env, setEnv] = usePjState({ ...PjMedia.env });
  // Outside the time of the visit there is no call to join yet, only the test.
  const onTime = !!appt && env.onTime === appt.id, shut = !only && !!appt && !onTime && apptGate(appt), test = only || shut;

  // Fresh pre-join: nothing is acquired, whatever a previous session held is released.
  // On the way out a question still open is dropped, and only a call you joined keeps what is on.
  usePjEffect(() => { PjMedia.stopAll(); return () => { Object.values(asking.current).forEach(clearTimeout); if (!joined.current) PjMedia.stopAll(); }; }, []);
  // On the way out the focus goes back to the button that opened the check.
  usePjEffect(() => () => { const el = opener.current; if (el && el.isConnected) requestAnimationFrame(() => el.focus({ preventScroll: true })); }, []);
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
    if (asking.current[kind]) return;
    if (!next) { PjMedia.release(kind); set(false); return; }
    setBusy(b => ({ ...b, [kind]: true }));
    asking.current[kind] = setTimeout(() => {
      delete asking.current[kind]; setBusy(b => ({ ...b, [kind]: false }));
      if (!PjMedia.acquire(kind)) { set(false); return; }   // stays off; guidance is derived below
      set(true);
    }, 520);
  };

  const retry = () => {
    setChecking(true);
    setTimeout(() => { setChecking(false); setOffline(pjOffline()); }, 700);
  };

  // Every message is derived from the current state only, so nothing can go stale.
  const camNote = env.camBlocked ? 'Blocked. Allow the camera in your browser settings' : busy.camera ? 'Asking permission…' : '';
  const micNote = env.micMissing ? 'No microphone found. Connect one' : busy.mic ? 'Asking permission…' : '';
  const cta = test ? 'Done' : offline ? 'Waiting for connection' : cam && mic ? 'Join with camera and mic' : cam ? 'Join muted' : mic ? 'Join without camera' : 'Join without camera or mic';
  const join = () => {
    if (shut) return onCancel();
    if (!test && appt && !onTime && apptGate(appt)) return tick(n => n + 1);   // the time passed while this sheet was open: say so here
    if (!test && offline) return;
    if (!test) { joined.current = true; PjMedia.checked = { cam, mic, recording: rec }; }
    onJoin({ cam, mic, recording: rec });
  };
  const row = (icon, title, note, tone, on, set, kind, say = title) => (
    <MRow icon={icon} title={title} sub={note} tone={tone} end={<MSwitch on={on} onChange={set} label={say} busy={busy[kind]} />} />
  );
  const sims = [...(shut || onTime ? [['onTime', 'It is time']] : []), ['camBlocked', 'Camera blocked'], ['micMissing', 'No microphone'], ['offline', 'Offline']];

  return (
    <>
      <div className="sheet-scrim" ref={scrim} onClick={onCancel} />
      <div className="sheet" ref={box} role="dialog" aria-modal="true" aria-labelledby="pj-title" aria-describedby="pj-sub" tabIndex={-1}>
        <div className="handle" />
        <h3 id="pj-title">{only ? 'Test camera and microphone' : shut === 'late' ? 'This visit is over' : shut ? 'Not time yet' : 'Ready to join?'}</h3>
        <p id="pj-sub">{only ? 'Turn each one on. Nothing is sent.' : shut === 'late' ? `It was held until ${apptClock(appt, 10)}. Write to ${doctor.name} to find a new time.` : shut ? 'Try your camera and microphone now. Nothing is sent.' : cam ? `Only you see this until you join ${doctor.name}.` : 'All is off until you turn it on.'}</p>
        <div className="body long">
          {offline && <StateLine icon="cloud-slash" tone="warn" act={checking ? 'Checking…' : 'Try again'} onAct={retry} busy={checking}>You are offline</StateLine>}
          {shut === 'early' && <Facts items={[[apptAt(appt).toLocaleDateString('en-GB', { day: 'numeric', month: 'short' }), apptDay(appt).split(' ')[0]], [apptClock(appt, -15), 'Call opens']]} />}
          {test && <div className="gap" />}
          {/* your own picture takes the place of the two of you, so the switch stays under the finger */}
          {!test && !cam && <Way from={{ name: 'You', t: 'You' }} to={{ name: doctor.name, t: doctor.name, s: appt && appt.time }} ride="video" label={`You and ${doctor.name}, ${appt ? `${appt.when}, ${appt.time}` : 'now'}`} />}
          {cam && <div className="finder" style={{ width: '100%', height: 150 }} role="img" aria-label="Your camera picture. Only you see it"><Avatar large name={window.DB.USER.name} /></div>}
          {row('camera-video', 'Camera', camNote, env.camBlocked && 'warn', cam, (v) => ask('camera', v), 'camera')}
          {row('mic', 'Microphone', micNote, env.micMissing && 'warn', mic, (v) => ask('mic', v), 'mic')}
          {!test && row('record-circle', 'I agree to a recording', rec ? 'You start and stop it' : 'Optional', '', rec, setRec, '', 'I agree to a recording. Optional, the visit goes ahead either way')}
          <ProtoBox>
            <Pills label="Simulate" options={sims.map(([value, label]) => ({ value, label }))} value={sims.map(([k]) => k).filter(k => (k === 'onTime' ? onTime : env[k]))} onChange={(k) => setSim({ [k]: k === 'onTime' ? !onTime && appt.id : !env[k] })} />
          </ProtoBox>
        </div>
        <MButton block onClick={join} disabled={offline && !test}>{cta}</MButton>
        {!test && <MButton variant="quiet" block onClick={onCancel}>Not now</MButton>}
      </div>
    </>
  );
}

Object.assign(window, { PjMedia, pjOffline, PreJoinSheet });

// shell.jsx: navigation, the phone, and the ridge that carries one screen to the next.
// Reads window.SCREENS (a registry) and window.INITIAL_SCREEN, both set by main.jsx.

const { useState, useEffect, useLayoutEffect, useRef, useMemo, useCallback } = React;


// One mounted screen. `state` is live, under (kept for a quick way back), or going (being replaced).
function ScreenFrame({ entry, cfg, nav, state }) {
  const Comp = cfg.comp || (() => <div style={{ padding: 40 }}>Missing screen: {entry.key}</div>);
  const off = state !== 'live', A = useAbha(), lang = cfg.hi && A.lang === 'hi' ? 'hi' : 'en';
  return (
    <div className={`screen ${state} ${cfg.tabs ? 'has-tabs' : ''} ${cfg.dark ? 'night' : ''}`} lang={lang}
      data-screen-label={entry.key} data-eid={entry.id} tabIndex={-1} aria-hidden={off || undefined} inert={off ? '' : undefined}>
      <Tongue.Provider value={lang}><Comp nav={nav} params={entry.params} /></Tongue.Provider>
    </div>
  );
}

// The clinic app has its own bottom bar; everything else uses the patient one.
const TAB_ROOT = { home: 'home', records: 'ehr', sos: 'sos', doctors: 'doctors', profile: 'profile' };

function App() {
  const [stack, setStack] = useState(() => [{ key: window.INITIAL_SCREEN || 'splash', params: window.INITIAL_PARAMS || {}, id: 0 }]);
  const [ghost, setGhost] = useState(null);       // { entry, over }: the screen on its way out
  const [theme, setTheme] = useState((new URLSearchParams(location.search).get('t') || document.documentElement.dataset.theme) === 'dark' ? 'dark' : 'light');
  const [toast, setToast] = useState(null);
  const [scale, setScale] = useState(1);
  const [bare, setBare] = useState(false);        // on a real phone the frame is dropped
  const [simOff, setSimOff] = useState(false);
  const idRef = useRef(1), toastTimer = useRef(null), view = useRef(null), move = useRef(null);
  // Live view of the stack for callers that need to know which flow is open
  // (e.g. patient switching is locked mid-booking/payment/consent/SOS).
  const stackRef = useRef(stack);
  stackRef.current = stack;

  useLayoutEffect(() => { document.documentElement.setAttribute('data-bs-theme', theme); }, [theme]);

  useEffect(() => {
    const fit = () => {
      const phone = window.innerWidth <= 480 || (matchMedia('(pointer: coarse)').matches && Math.min(window.innerWidth, window.innerHeight) <= 480);
      setBare(phone);
      setScale(phone ? 1 : Math.min((window.innerHeight - 40) / 844, (window.innerWidth - 40) / 390, 1.08));
    };
    fit();
    window.addEventListener('resize', fit);
    return () => window.removeEventListener('resize', fit);
  }, []);

  // action: { label, go: [screen, params] } renders a tappable receipt/history link
  const showToast = useCallback((msg, icon, action) => {
    setToast({ msg, icon, action, id: idRef.current++ });
    clearTimeout(toastTimer.current);
    toastTimer.current = setTimeout(() => setToast(null), action ? 5200 : 2600);
  }, []);

  const nav = useMemo(() => {
    const touch = () => (view.current ? Relief.origin(view.current) : null);
    // go to a new stack; `over` keeps the leaving screen on top so it can fold back to where it came from
    const go = (next, { over = false, from } = {}) => {
      const s = stackRef.current, top = s[s.length - 1], ns = next(s);
      if (!ns || ns === s) return;
      move.current = { from: from || touch(), back: over };
      stackRef.current = ns; if (ns.length > s.length) top.focus = document.activeElement;
      setGhost(ns[ns.length - 1].id === top.id ? null : { entry: top, over });
      setStack(ns);
    };
    const make = (key, params, extra) => ({ key, params, id: idRef.current++, from: touch(), ...extra });
    return {
      backTo: (d) => { const s = stackRef.current; if (d < s.length) go(x => x.slice(0, d), { over: true, from: s[d].from }); },
      push: (key, params = {}) => go(s => [...s, make(key, params, { pushed: true })]),
      pop: () => go(s => (s.length > 1 ? s.slice(0, -1) : [make(/^dx/.test(s[0].key) ? 'dxToday' : 'home', {})]), { over: true, from: stackRef.current[stackRef.current.length - 1].from }),
      popTo: (key) => {
        const s = stackRef.current, i = s.map(e => e.key).lastIndexOf(key);
        if (i >= 0 && i < s.length - 1) go(x => x.slice(0, i + 1), { over: true, from: s[i + 1].from });
      },
      reset: (key, params = {}) => go(() => [make(key, params)]),
      replace: (key, params = {}) => go(s => [...s.slice(0, -1), make(key, params)]),
      tab: (tabKey) => {
        const root = (window.TAB_ROOTS || TAB_ROOT)[tabKey] || TAB_ROOT[tabKey] || 'home';
        const s = stackRef.current;
        if (s.length === 1 && s[0].key === root) return;
        go(() => [make(root, {})]);
      },
      stackKeys: () => stackRef.current.map(e => e.key),
      toast: showToast,
      theme, setTheme,
    };
  }, [showToast, theme]);

  // the Back button of the phone: one history entry for each page above the first
  const depth = useRef(1);
  useEffect(() => {
    const n = stack.length - depth.current; depth.current = stack.length;
    if (n < 0) history.go(n);
    for (let i = n; i > 0; i--) history.pushState({ d: stack.length - i + 1 }, '');
  }, [stack.length]);
  useEffect(() => {
    const f = (e) => { depth.current = (e.state && e.state.d) || 1; nav.backTo(depth.current); };
    window.addEventListener('popstate', f);
    return () => window.removeEventListener('popstate', f);
  }, [nav]);

  const SCREENS = window.SCREENS || {};
  const top = stack[stack.length - 1];
  const cfg = SCREENS[top.key] || {};

  // run the ridge once the new screen is in the page
  useLayoutEffect(() => {
    const v = view.current, find = (id) => v.querySelector(`[data-eid="${id}"]`), enter = find(top.id), m = move.current;
    if (!m) { Relief.rise(enter, { stage: v, from: { x: v.offsetWidth / 2, y: v.offsetHeight * .4 } }); return; }
    const leave = ghost && find(ghost.entry.id);
    if (enter && (document.activeElement === document.body || (leave && leave.contains(document.activeElement)))) (m.back && top.focus && top.focus.isConnected && enter.contains(top.focus) ? top.focus : enter).focus({ preventScroll: true });
    Relief.wave({ stage: v, enter, leave, from: m.from, back: m.back, done: () => setGhost(g => (g === ghost ? null : g)) });
  }, [top.id]);

  // keep the screens below mounted, so going back finds each as it was left
  const layers = [];
  stack.slice(0, -1).forEach(e => { if (!(ghost && ghost.entry.id === e.id)) layers.push([e, 'under']); });
  if (ghost && !ghost.over) layers.push([ghost.entry, 'going']);
  layers.push([top, 'live']);
  if (ghost && ghost.over) layers.push([ghost.entry, 'going over']);

  const tabs = cfg.tabSet === 'clinic' ? window.CLINIC_TABS : undefined;
  return (
    <>
      {!bare && (
        <div className="stage-controls">
          <button className="stage-btn" aria-pressed={!/^(dx|px)/.test(top.key)} onClick={() => nav.reset('home')}><I name="person-heart" /> Patient</button>
          <button className="stage-btn" aria-pressed={/^(dx|px(?!Book))/.test(top.key)} onClick={() => nav.reset('dxToday')}><i className="bi bi-clipboard2-pulse" /> Clinic</button>
          <button className="stage-btn" aria-pressed={top.key === 'pxBook'} onClick={() => nav.reset('pxBook')}><i className="bi bi-globe2" /> Booking page</button>
          <span className="stage-gap" />
          <button className="stage-btn" aria-pressed={simOff} onClick={() => { const n = !simOff; setSimOff(n); window.NetSim && window.NetSim.set(n); }}>
            <i className={`bi bi-${simOff ? 'wifi-off' : 'wifi'}`} /> {simOff ? 'Offline (on)' : 'Simulate offline'}
          </button>
          <button className="stage-btn" onClick={() => setTheme(theme === 'light' ? 'dark' : 'light')}>
            <i className={`bi bi-${theme === 'light' ? 'moon-stars' : 'sun'}`} /> {theme === 'light' ? 'Dark' : 'Light'}
          </button>
          <button className="stage-btn" onClick={() => location.assign(location.pathname)}><i className="bi bi-arrow-counterclockwise" /> Restart</button>
        </div>
      )}

      <main className={`stage ${bare ? 'bare' : ''}`}>
        <div className="device-scaler" style={{ transform: scale === 1 ? undefined : `scale(${scale})` }}>
          <div className="phone">
            <div className="phone-screen">
              {!bare && (
                <div className={`statusbar ${cfg.dark ? 'on-colour' : ''}`} aria-hidden="true">
                  <span>1:05</span>
                  <span className="icons"><i className="bi bi-reception-4" /><i className={`bi bi-${simOff ? 'wifi-off' : 'wifi'}`} /><i className="bi bi-battery-full" /></span>
                </div>
              )}
              <div className="viewport" ref={view}>
                {layers.map(([entry, state]) => <ScreenFrame key={entry.id} entry={entry} cfg={SCREENS[entry.key] || {}} nav={nav} state={state} />)}
              </div>

              <TabBar key={cfg.tabSet || 'patient'} active={cfg.tab} sunk={!cfg.tabs} tabs={tabs} onTab={(t) => nav.tab(t)} />

              <div className="toast-slot">{toast && (
                  <MToast key={toast.id} icon={toast.icon}>{toast.msg}{toast.action && <button className="act" onClick={() => { const a = toast.action; setToast(null); nav.push(...a.go); }}>{toast.action.label}</button>}</MToast>
              )}</div>
              <div className="home-indicator" />
            </div>
          </div>
        </div>
      </main>
    </>
  );
}

Object.assign(window, { App });

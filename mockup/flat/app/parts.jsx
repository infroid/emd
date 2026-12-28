// parts.jsx: the few shared parts that need other markup in the flat look. Same names and same props as in
// ../../neu/app/ui.jsx, kit.jsx and screens_anatomy.jsx. Loaded after the screens, so these are the ones they use.

// a tick that draws itself: something was done
function Done({ size = 28 }) { return <svg className="done" style={{ '--s': `${size}px` }} viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="12" /><path pathLength="1" d="m7 12.500 3.500 3.500L17 9" /></svg>; }

// ── Buttons that stay in reach, on glass. The page has to know how much of it they cover ──
function Foot({ children, note }) {
  const ref = React.useRef(null);
  React.useLayoutEffect(() => {
    const el = ref.current, page = el.closest('.sheet') ? null : el.closest('.screen'); if (!page) return;
    const tell = () => page.style.setProperty('--foot', `${el.offsetHeight}px`), ro = new ResizeObserver(tell);
    tell(); ro.observe(el); return () => ro.disconnect();
  }, []);
  return <div className="foot" ref={ref}>{children}{note && <p className="small">{note}</p>}</div>;
}

// ── Tab bar: the chosen icon is filled in, and a mark slides under it ──
const FILLED = { house: 'house-fill', folder2: 'folder-fill', person: 'person-fill', calendar4: 'calendar-fill', 'chat-heart': 'chat-heart-fill' };
function TabBar({ active = 'home', onTab = () => {}, sunk, tabs = TABS }) {
  const at = tabs.findIndex(t => t.key === active);
  return (
    <nav className={`tabbar ${sunk ? 'sunk' : ''}`} aria-label="Main" aria-hidden={sunk || undefined} inert={sunk ? '' : undefined}>
      <RollWell index={at} count={tabs.length} hidden={at >= 0 && tabs[at].sos} />
      {tabs.map(t => (
        <button key={t.key} type="button" aria-current={active === t.key ? 'page' : undefined} aria-label={t.badge ? `${t.label}, ${t.badge} new` : undefined}
          className={`tab ${active === t.key ? 'active' : ''}`} onClick={() => onTab(t.key)}>
          {t.sos ? <span className="tab-dome">SOS</span> : <><I name={active === t.key ? FILLED[t.icon] || t.icon : t.icon} />{t.label}{t.badge ? <b /> : null}</>}
        </button>
      ))}
    </nav>
  );
}

// ── Messages: a drawn tick and a short buzz when something worked ──
function MToast({ children, icon = 'check-circle' }) {
  const ref = React.useRef(null), ok = /check|receipt|calendar/.test(icon), bad = /^(cloud-slash|x-|exclamation)|-off$/.test(icon);   // the rest is news: its own icon, one buzz
  React.useLayoutEffect(() => { const el = ref.current; Relief.bump(el); Relief.buzz(bad); return () => Relief.sinkCopy(el, 'bump'); }, []);
  return <div className="m-toast" ref={ref} role="status">{ok ? <Done /> : <I name={icon} />}{children}</div>;
}

// ── Dial: a flat ring that also shows what is still to come. When a part gets done, the middle says so for a moment ──
function Dial({ parts, value, min = 0, max = 100, lo, hi, tone = 'done', size = 260, onClick, label, children }) {
  const gauge = lo != null || hi != null, A0 = gauge ? -135 : 0, Z = gauge ? 135 : 360, R = 120;
  const at = (v) => A0 + (Z - A0) * kitClamp((v - min) / (max - min));
  const Tag = onClick ? 'button' : 'div', w = parts ? 360 / parts.length : 0, g = parts && parts.length > 1 ? 11 : 0;
  const done = parts ? parts.filter(p => p === 'done').length : 0, was = React.useRef(done), [just, setJust] = React.useState(false);
  React.useEffect(() => {
    const more = done > was.current; was.current = done; if (!more || !onClick) { setJust(false); return; }   // only the dose dial can be pressed. An SOS ring that moves on is not a dose
    setJust(true); Relief.buzz(); const t = setTimeout(() => setJust(false), 1800); return () => clearTimeout(t);
  }, [done]);
  return (
    <div className="dial" style={{ '--s': `${size}px` }}>
      <svg viewBox="0 0 260 260" aria-hidden="true" strokeWidth="12">
        {parts ? parts.map((p, i) => <path key={i} className={p === 'todo' ? 't-track' : `t-${p}`} d={kitArc(R, i * w + g / 2, (i + 1) * w - g / 2)} />) : <path className="t-track" d={kitArc(R, A0, Z)} />}
        {gauge && <path className="t-range" d={kitArc(R, at(lo ?? min), at(hi ?? max))} />}
        {!parts && value != null && value > min && <path className={`t-${tone}`} d={kitArc(R, A0, Z)} pathLength="100" strokeDasharray="100 200" strokeDashoffset={100 - 100 * kitClamp((value - min) / (max - min))} />}
      </svg>
      <Tag type={onClick ? 'button' : undefined} className="disc" onClick={onClick} aria-label={label} role={!onClick && label ? 'img' : undefined}>{just ? <><Done size={72} /><span className="t gap-t">Taken</span></> : children}</Tag>
      <span className="sr" role="status">{just ? 'Dose saved' : ''}</span>
    </div>
  );
}

// ── SOS: a flat red disc. The ring round it fills while it is held ──
// No `...rest` in a parameter list in this folder: Babel compiles it to a global that the shared Ic icon also uses.
function SosBig(props) {
  const { progress = 0, holding, small, label = 'SOS', sub = 'Hold 3 seconds' } = props, own = { ...props };
  for (const k of ['progress', 'holding', 'small', 'label', 'sub']) delete own[k];
  const second = Math.floor(progress * 3);
  React.useEffect(() => { if (holding) Relief.buzz(); }, [holding, second]);   // one short buzz for each second held
  return (
    <div className={`dial dome-dish ${small ? 'sm' : ''} ${holding ? 'holding' : ''}`}>
      <svg viewBox="0 0 264 264" aria-hidden="true"><path d="M132 7a125 125 0 1 1-.01 0" pathLength="100" strokeDasharray="100" strokeDashoffset={100 * (1 - progress)} /></svg>
      <button type="button" className="dome" {...own}><b>{label}</b><span>{sub}</span></button>
    </div>
  );
}

// ── Body map: one flat figure, the organs in a second tone, the chosen one in colour ──
function OrDefs() {
  return (
    <defs>
      <linearGradient id="emd-body-on"><stop stopColor="var(--mark)" /></linearGradient>
      <linearGradient id="emd-body-fade" x1="0" y1="0" x2="0" y2="1"><stop offset=".8" stopColor="white" /><stop offset="1" stopColor="white" stopOpacity="0" /></linearGradient>
      <mask id="emd-body-end" maskUnits="userSpaceOnUse" x="-20" y="-20" width="382" height="404"><rect x="-20" y="-20" width="382" height="404" fill="url(#emd-body-fade)" /></mask>
      <filter id="emd-body-skin" filterUnits="userSpaceOnUse" x="-20" y="-20" width="382" height="480" colorInterpolationFilters="sRGB">
        <feGaussianBlur in="SourceAlpha" stdDeviation="5" />
        <feComponentTransfer result="shape"><feFuncA type="linear" slope="16" intercept="-7.5" /></feComponentTransfer>
        <feFlood floodColor="var(--fill)" /><feComposite in2="shape" operator="in" />
      </filter>
      <filter id="emd-body-dent"><feMerge><feMergeNode in="SourceGraphic" /></feMerge></filter>
    </defs>
  );
}

Object.assign(window, { Done, Foot, TabBar, MToast, Dial, SosBig, OrDefs });

// ui.jsx: shared components. Surfaces come from neu.css, movement from motion.js.
// Everything is exported to window for cross-file use.

const { useState, useRef, useEffect, useLayoutEffect, useCallback } = React;
const Relief = window.Relief;

// ── Icon helper ───────────────────────────────────────────────
// Glyphs that are drawn as our own 3D objects instead of font icons.
const OBJ_ICONS = { capsule: 'assets/obj/capsule.webp', 'capsule-pill': 'assets/obj/capsule.webp' };
function I({ name, style, className = '', ...rest }) {
  if (OBJ_ICONS[name]) {
    return <img src={OBJ_ICONS[name]} alt="" className={`obj-i ${className}`} {...rest} style={style} />;
  }
  return <i className={`bi bi-${name} ${className}`} style={style} {...rest} />;
}

// ── 3D object picture (rendered from mockup/neu/art) ──────────
function Obj({ src, size = 40, style }) {
  return <img className="obj" src={src} alt="" width={size} height={size} style={{ objectFit: 'contain', flexShrink: 0, display: 'block', ...style }} />;
}

// ── Header ────────────────────────────────────────────────────
function MHeader({ title, leading, trailing, variant = 'default', sticky, light }) {
  const cls = `m-header ${variant === 'left' ? 'left' : ''} ${variant === 'transparent' ? 'transparent' : ''} ${sticky ? 'sticky' : ''}`;
  const titleStyle = (variant === 'transparent' || light) ? { color: 'var(--on)' } : undefined;
  return (
    <div className={cls}>
      <div className="m-header-side">{leading}</div>
      <div className="m-header-title" style={titleStyle}>{title}</div>
      <div className="m-header-side" style={{ justifyContent: 'flex-end' }}>{trailing}</div>
    </div>
  );
}

function MLargeHead({ greeting, title, trailing, sticky, onBack }) {
  return (
    <div className={`m-largehead ${sticky ? 'sticky' : ''}`}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 12 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10, minWidth: 0 }}>
          {onBack && <MBack onClick={onBack} />}
          <div>
            {greeting && <p className="greeting">{greeting}</p>}
            <h1>{title}</h1>
          </div>
        </div>
        {trailing && <div>{trailing}</div>}
      </div>
    </div>
  );
}

function MIconBtn({ icon, obj, onClick, variant = 'default', ariaLabel, style }) {
  return (
    <button className={`m-iconbtn ${variant}`} onClick={onClick} aria-label={ariaLabel || icon} style={style}>
      {obj ? <Obj src={obj} size={26} /> : <I name={icon} />}
    </button>
  );
}

// Back button shortcut
function MBack({ onClick, light, ariaLabel = 'Back' }) {
  return light
    ? <button className="m-iconbtn ghost" style={{ color: 'var(--on)' }} onClick={onClick} aria-label={ariaLabel}><I name="chevron-left" /></button>
    : <MIconBtn icon="chevron-left" onClick={onClick} ariaLabel={ariaLabel} />;
}

// ── Rolling well ──────────────────────────────────────────────
// The pressed spot under the chosen item. It rolls to a new place in its groove.
function RollWell({ index, count, className = '', hidden }) {
  const ref = useRef(null), last = useRef(index);
  useLayoutEffect(() => {
    const from = last.current; last.current = index;
    if (ref.current && from !== index) Relief.roll(ref.current, (index - from) * ref.current.offsetWidth);
  }, [index]);
  return <span ref={ref} aria-hidden="true" className={`roll-well ${className} ${hidden || index < 0 ? 'gone' : ''}`} style={{ '--n': count, '--i': Math.max(0, index) }} />;
}

// ── Bottom tab bar ────────────────────────────────────────────
const TABS = [
  { key: 'home',    obj: 'home',    label: 'Home' },
  { key: 'records', obj: 'records', label: 'Vault' },
  { key: 'sos',     obj: 'sos',     label: 'SOS', sos: true },
  { key: 'doctors', obj: 'doctor',  label: 'Doctors' },
  { key: 'profile', obj: 'user',    label: 'You' },
];
function TabBar({ active = 'home', onTab = () => {}, sunk, tabs = TABS }) {
  const at = tabs.findIndex(t => t.key === active);
  return (
    <nav className={`tabbar ${sunk ? 'sunk' : ''}`} aria-label="Main" aria-hidden={sunk || undefined} inert={sunk ? '' : undefined}>
      <RollWell index={at} count={tabs.length} className="tab-well" hidden={at >= 0 && tabs[at].sos} />
      {tabs.map(t => (
        <button key={t.key} type="button" aria-current={active === t.key ? 'page' : undefined}
          className={`tab ${t.sos ? 'sos' : ''} ${active === t.key ? 'active' : ''}`} onClick={() => onTab(t.key)}>
          <span className="tab-obj">{t.obj ? <img src={`assets/obj/${t.obj}.webp`} alt="" /> : <I name={t.icon} />}</span>
          <span className="tab-l">{t.label}</span>
          {t.badge ? <b className="tab-badge">{t.badge}</b> : null}
        </button>
      ))}
    </nav>
  );
}

// ── Buttons ───────────────────────────────────────────────────
function MButton({ children, variant = 'primary', icon, iconRight, block, onClick, style, disabled, innerRef, ariaLabel }) {
  return (
    <button ref={innerRef} type="button" className={`m-btn ${variant} ${block ? 'block' : ''}`} onClick={onClick} style={style} disabled={disabled} aria-disabled={disabled || undefined} aria-label={ariaLabel}>
      {icon && <I name={icon} />}
      {children}
      {iconRight && <I name={iconRight} />}
    </button>
  );
}

// ── Chips / status ────────────────────────────────────────────
function MChip({ children, active, tonal, icon, onClick, style }) {
  return (
    <button type="button" className={`m-chip ${active ? 'active' : ''} ${tonal ? 'tonal' : ''}`} aria-pressed={typeof active === 'boolean' ? active : undefined} onClick={onClick} style={style}>
      {active && !icon && <I name="check-lg" style={{ fontSize: 12 }} aria-hidden="true" />}{icon && <I name={icon} />}{children}
    </button>
  );
}

function MStatus({ children, tone = 'gray', dot = true, style }) {
  return (
    <span className={`m-status ${tone}`} style={style}>
      {dot && <span className="dot" />}{children}
    </span>
  );
}

// ── Clinical result chip ────────────────────────────────────────────
// One visual language for result states everywhere a result appears.
// Fixed states; colour is never the only cue — each state has its own icon,
// weight and border treatment, so the set still reads in grayscale.
const RCHIP_ICONS = {
  normal: 'check-circle',
  borderline: 'exclamation-circle-fill',
  abnormal: 'exclamation-triangle-fill',
  pending: 'hourglass-split',
  unavailable: 'question-circle',
  resolved: 'check2-all',
};
function ResultChip({ state, children, a11y, style }) {
  const k = RCHIP_ICONS[state] ? state : 'unavailable';
  return (
    <span className={`rchip ${k}`} aria-label={a11y} style={style}>
      <I name={RCHIP_ICONS[k]} aria-hidden="true" />{children}
    </span>
  );
}

// ── Lists ─────────────────────────────────────────────────────
function MList({ children, style }) { return <div className="m-list" style={style}>{children}</div>; }

function MRow({ icon, iconTone = 'gray', title, sub, trailing, trailingStrong, chev = true, onClick, right, leading, ariaLabel, className }) {
  const Tag = onClick ? 'button' : 'div';
  return (
    <Tag className={`m-list-row${className ? ' ' + className : ''}`} type={onClick ? 'button' : undefined} onClick={onClick} aria-label={ariaLabel}>
      {leading ? leading : (icon && (OBJ_ICONS[icon]
        ? <Obj src={OBJ_ICONS[icon]} size={38} />
        : <span className={`ico tone-${iconTone}`}><I name={icon} /></span>))}
      <div className="meta">
        <p className="t">{title}</p>
        {sub && <p className="s">{sub}</p>}
      </div>
      {right}
      {(trailing || trailingStrong) && (
        <div className="trailing">
          {trailingStrong && <strong>{trailingStrong}</strong>}
          {trailing}
        </div>
      )}
      {chev && <I name="chevron-right" className="bi chev" />}
    </Tag>
  );
}

// ── Search ────────────────────────────────────────────────────
function MSearch({ placeholder = 'Search', value, onChange, onFocus, ariaLabel }) {
  const inputProps = onChange ? { value: value ?? '', onChange } : { defaultValue: value ?? '' };
  return (
    <div className="m-search">
      <I name="search" />
      <input placeholder={placeholder} aria-label={ariaLabel || placeholder} {...inputProps} onFocus={onFocus} />
      <I name="mic-fill" />
    </div>
  );
}

// ── Fields ────────────────────────────────────────────────────
function MField({ label, placeholder, value, type = 'text', help, error, onChange, defaultValue, readOnly, multiline, rows = 3, id, ariaLabel, autoComplete, inputMode }) {
  const autoId = React.useId();
  const fid = id || `f${autoId.replace(/:/g, '')}`;
  const helpId = `${fid}-help`, errId = `${fid}-err`;
  const shared = {
    id: fid, placeholder, value, defaultValue, onChange, readOnly, autoComplete, inputMode,
    'aria-label': label ? undefined : (ariaLabel || placeholder || undefined),
    'aria-invalid': error ? 'true' : undefined,
    'aria-describedby': [help ? helpId : null, error ? errId : null].filter(Boolean).join(' ') || undefined,
  };
  return (
    <div className={`m-field ${error ? 'error' : ''} ${readOnly ? 'readonly' : ''}`}>
      {label && <label htmlFor={fid}>{label}</label>}
      {multiline
        ? <textarea rows={rows} {...shared} />
        : <input type={type} {...shared} />}
      {help && <span className="help" id={helpId}>{help}</span>}
      {error && <span className="help err" role="alert" id={errId}>{error}</span>}
    </div>
  );
}

function MOtp({ value = '', count = 6 }) {
  const digits = value.split('');
  return (
    <div className="m-otp">
      {Array.from({ length: count }).map((_, i) => (
        <input key={i} maxLength={1} defaultValue={digits[i] || ''} className={digits[i] ? 'filled' : ''} aria-label={`Digit ${i + 1}`} />
      ))}
    </div>
  );
}

// ── Banner / toast ────────────────────────────────────────────
function MBanner({ tone = 'info', title, children, icon, className = '' }) {
  const d = { info: 'info-circle-fill', warn: 'exclamation-triangle-fill', error: 'exclamation-octagon-fill', success: 'check-circle-fill' };
  return (
    <div className={`m-banner ${tone} ${className}`.trim()}>
      <I name={icon || d[tone]} />
      <div>{title && <span className="t">{title}</span>}{children}</div>
    </div>
  );
}

function MToast({ children, icon = 'check-circle-fill' }) {
  const ref = useRef(null);
  useLayoutEffect(() => { const el = ref.current; Relief.bump(el); return () => Relief.sinkCopy(el, 'bump'); }, []);
  return <div className="m-toast" ref={ref} role="status"><i className={`bi bi-${icon} x`} />{children}</div>;
}

// ── Stat tile ─────────────────────────────────────────────────
function StatTile({ icon, label, value, unit, trend, trendDir = 'up', onClick }) {
  const Tag = onClick ? 'button' : 'div';
  return (
    <Tag type={onClick ? 'button' : undefined} className="stat-tile tap" onClick={onClick}>
      <div className="meta">{icon && <I name={icon} />}<span>{label}</span></div>
      <div className="num">{value}{unit && <small>{unit}</small>}</div>
      {trend && <div className={`trend ${trendDir}`}><I name={`arrow-${trendDir === 'up' ? 'up-right' : 'down-right'}`} />{trend}</div>}
    </Tag>
  );
}

// ── Doctor card ───────────────────────────────────────────────
function DocCard({ initials, avatarTone = 'purple', name, role, rating, distance, price, online, onClick }) {
  const Tag = onClick ? 'button' : 'div';   // on booking it only names the doctor
  return (
    <Tag type={onClick ? 'button' : undefined} className={`doc-card ${onClick ? 'tap' : ''}`} onClick={onClick}>
      <div className={`doc-avatar ${avatarTone}`}>{initials}</div>
      <div className="doc-info">
        <h4>{name}</h4>
        <p className="role">{role}</p>
        <div className="doc-meta">
          {rating && <span><I name="star-fill" /> {rating}</span>}
          {distance && <span><I name="geo-alt-fill" /> {distance}</span>}
          {online && <MStatus tone="green">Online</MStatus>}
        </div>
      </div>
      {price && <div className="price"><span className="amt">{price}</span><span className="unit">/ visit</span></div>}
    </Tag>
  );
}

// ── Bottom sheet ──────────────────────────────────────────────
// The page behind goes flat (neu.css) and the sheet lifts out of the bottom edge.
function useSheetMotion(box, scrim) {
  useLayoutEffect(() => {
    const el = box.current, sc = scrim.current;
    Relief.sheetIn(el);
    return () => { Relief.sinkCopy(sc, 'scrim'); Relief.sinkCopy(el, 'sheet'); };
  }, []);
}
function BottomSheet({ title, sub, children, onClose, modal = true }) {
  const box = useRef(null), scrim = useRef(null);
  const headRef = useRef(null);
  const uid = React.useId ? React.useId() : 'sheet';
  const titleId = `sheet-title-${uid}`;
  useSheetMotion(box, scrim);
  // Opt-in modal semantics: named dialog, focus moved inside, Tab trapped,
  // Escape = Cancel, and the screen behind taken out of tab/AT order.
  useEffect(() => {
    if (!modal) return;
    const el = box.current, back = document.activeElement;
    (headRef.current || el).focus({ preventScroll: true });   // the sheet is still below the edge, so nothing may scroll to it
    const parent = el && el.parentElement;
    const hidden = [];
    const hide = (c) => {
      if (!c || c === el || c.contains(el) || c.classList.contains('sheet-scrim') || c.getAttribute('aria-hidden') === 'true') return;
      c.setAttribute('aria-hidden', 'true'); c.setAttribute('inert', ''); hidden.push(c);
    };
    // Everything outside the sheet — this screen's own content AND any screen
    // still mounted beneath it — leaves the tab / AT order while open.
    let node = parent;
    while (node && node !== document.body) {
      Array.from(node.children).forEach(hide);
      if (node.classList && node.classList.contains('viewport')) break;
      node = node.parentElement;
    }
    const onKey = (e) => {
      const open = document.querySelectorAll('.screen.live .sheet:not(.leaving-copy)');
      if (open[open.length - 1] !== el) return;   // another screen or sheet lies on top of this one
      if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); onClose && onClose(); return; }
      if (e.key !== 'Tab' || !box.current) return;
      const items = Array.from(box.current.querySelectorAll('button,summary,[href],input,select,textarea,[tabindex]')).filter(n => !n.disabled && n.tabIndex >= 0 && n.offsetParent !== null);
      if (!items.length) { e.preventDefault(); return; }
      const first = items[0], last = items[items.length - 1];
      const at = items.indexOf(document.activeElement);
      if (at === -1) { e.preventDefault(); (e.shiftKey ? last : first).focus(); return; }   // heading / any non-item node
      if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    };
    document.addEventListener('keydown', onKey, true);
    return () => {
      document.removeEventListener('keydown', onKey, true);
      hidden.forEach(c => { c.removeAttribute('aria-hidden'); c.removeAttribute('inert'); });
      // back to the control that opened the sheet, unless a new screen has taken the focus
      // a moment later, so the Enter that closed the sheet does not press the opener
      setTimeout(() => { if (back && back.isConnected && !back.closest('[inert]') && document.activeElement === document.body) back.focus({ preventScroll: true }); }, 0);
    };
  }, [modal]);
  const dlg = modal ? { role: 'dialog', 'aria-modal': 'true', 'aria-labelledby': title ? titleId : undefined, tabIndex: -1 } : {};
  return (
    <React.Fragment>
      <div className="sheet-scrim" ref={scrim} onClick={onClose} />
      <div className="sheet" ref={box} {...dlg}>
        <div className="handle" />
        {title && <h3 id={modal ? titleId : undefined} ref={headRef} tabIndex={modal ? -1 : undefined}>{title}</h3>}
        {sub && <p>{sub}</p>}
        {children}
      </div>
    </React.Fragment>
  );
}

function MFab({ icon = 'plus-lg', onClick, style }) {
  return <button className="m-fab" aria-label="Add" onClick={onClick} style={style}><I name={icon} /></button>;
}

// ── Big SOS button ────────────────────────────────────────────
// A dome in a round dish. Holding it pushes the dome down while the groove around it fills.
function SosBig({ progress = 0, holding, label = 'SOS', sub = 'Hold 3s to dispatch', ...handlers }) {
  const R = 46, C = 2 * Math.PI * R;
  return (
    <span className={`sos-dish ${holding ? 'holding' : ''}`} style={{ '--p': progress }}>
      <svg className="sos-groove" viewBox="0 0 100 100" aria-hidden="true">
        <circle className="prog" cx="50" cy="50" r={R} strokeDasharray={C} strokeDashoffset={C * (1 - progress)} />
      </svg>
      <button type="button" className="sos-big" {...handlers}>
        <img src="assets/obj/ambulance.webp" alt="" />
        <span className="lbl">{label}</span>
        <span className="sub">{sub}</span>
      </button>
    </span>
  );
}

// ── New primitives ────────────────────────────────────────────
function MSwitch({ on, onChange, label, describedBy, innerRef, busy, disabled }) {
  return <button type="button" ref={innerRef} role="switch" aria-checked={on} aria-label={label} aria-describedby={describedBy} aria-busy={busy || undefined} disabled={disabled} className={`m-switch ${on ? 'on' : ''}`} onClick={() => onChange && onChange(!on)} />;
}

function MSeg({ options, value, onChange }) {
  const at = options.findIndex(o => (typeof o === 'string' ? o : o.value) === value);
  return (
    <div className="m-seg" role="group">
      <RollWell index={at} count={options.length} className="seg-thumb" />
      {options.map(o => {
        const v = typeof o === 'string' ? o : o.value;
        const l = typeof o === 'string' ? o : o.label;
        return <button key={v} type="button" aria-pressed={value === v} className={value === v ? 'active' : ''} onClick={() => onChange(v)}>{l}</button>;
      })}
    </div>
  );
}

function Avatar({ children, tone = 'purple', size = 44, radius = 14, style }) {
  return <div className={`avatar ${tone}`} style={{ width: size, height: size, borderRadius: radius, fontSize: size * 0.36, ...style }}>{children}</div>;
}

function SectionLabel({ children, action, onAction, id }) {
  return (
    <div className="section-label">
      <h2 id={id}>{children}</h2>
      {action && <button type="button" className="link" onClick={onAction}>{action}</button>}
    </div>
  );
}

// Progress in a round groove: a cut track with a tube of colour lying in it
function Ring({ value = 0, size = 56, stroke = 6, color = 'var(--emd-success)', track, children }) {
  const r = (size - stroke) / 2, c = 2 * Math.PI * r, off = c * (1 - value / 100), m = size / 2;
  return (
    <div style={{ position: 'relative', width: size, height: size }}>
      <svg width={size} height={size} className="groove-svg" style={{ transform: 'rotate(-90deg)' }} aria-hidden="true">
        <circle className="cut turned" cx={m} cy={m} r={r} fill="none" strokeWidth={stroke} style={track ? { stroke: track } : undefined} />
        <circle className="tube turned" cx={m} cy={m} r={r} fill="none" stroke={color} strokeWidth={stroke - 1.5} strokeLinecap="round" strokeDasharray={c} strokeDashoffset={off} />
      </svg>
      {children && <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>{children}</div>}
    </div>
  );
}

function ScoreBar({ value, color }) {
  const c = color || (value >= 75 ? 'var(--emd-success)' : value >= 50 ? 'var(--emd-warning)' : 'var(--accent)');
  return <div className="score-bar"><i style={{ width: `${value}%`, '--c': c }} /></div>;
}

// Tick for a chosen option: round for one of many, square for any of many
function Tick({ on, square }) {
  return <span aria-hidden="true" className={`tickbox ${square ? 'square' : ''} ${on ? 'on' : ''}`}><I name="check-lg" /></span>;
}

// ── Overflow menu (popover) ───────────────────────────────────
// Anchored dropdown for header ⋮ actions. Pass items: [{icon,label,tone,onClick}].
function MMenu({ items, onClose, align = 'right' }) {
  const ref = useRef(null);
  useLayoutEffect(() => { const el = ref.current; Relief.bump(el); return () => Relief.sinkCopy(el, 'bump'); }, []);
  const shut = useRef(onClose); shut.current = onClose;
  useEffect(() => {
    const back = document.activeElement, rows = () => Array.from(ref.current ? ref.current.querySelectorAll('[role="menuitem"]') : []);
    if (rows()[0]) rows()[0].focus({ preventScroll: true });
    const onKey = (e) => {
      const r = rows(), at = r.indexOf(document.activeElement), to = { ArrowDown: at + 1, ArrowUp: at - 1, Home: 0, End: r.length - 1 }[e.key];
      if (e.key === 'Escape' || e.key === 'Tab') { e.preventDefault(); shut.current(); }
      else if (to != null) { e.preventDefault(); r[(to + r.length) % r.length].focus(); }
    };
    document.addEventListener('keydown', onKey, true);
    return () => {
      document.removeEventListener('keydown', onKey, true);
      // a moment later, so the Enter that closed the sheet does not press the opener
      setTimeout(() => { if (back && back.isConnected && !back.closest('[inert]') && document.activeElement === document.body) back.focus({ preventScroll: true }); }, 0);
    };
  }, []);
  return (
    <React.Fragment>
      <div className="menu-scrim" onClick={onClose} />
      <div className={`m-menu ${align}`} role="menu" ref={ref}>
        {items.map((it, i) => (
          it.divider
            ? <div className="m-menu-sep" key={i} />
            : <button key={i} className={`m-menu-item ${it.tone || ''}`} role="menuitem"
                onClick={() => { onClose(); it.onClick && it.onClick(); }}>
                <I name={it.icon} /><span>{it.label}</span>
              </button>
        ))}
      </div>
    </React.Fragment>
  );
}

// ── Advanced-details disclosure (raw IDs / JSON stay behind intent) ──
function MDisclosure({ label = 'Advanced details', sub, icon = 'braces', children }) {
  const [open, setOpen] = useState(false);
  return (
    <div className={`m-disc ${open ? 'open' : ''}`}>
      <button className="m-disc-head" onClick={() => setOpen(o => !o)} aria-expanded={open}>
        <I name={icon} />
        <span style={{ flex: 1, textAlign: 'left' }}>{label}{sub && <em> · {sub}</em>}</span>
        <I name={open ? 'chevron-up' : 'chevron-down'} style={{ fontSize: 12, color: 'var(--fg-muted)' }} />
      </button>
      {open && <div className="m-disc-body">{children}</div>}
    </div>
  );
}

// Prototype-only simulators stay out of the way until someone opens them.
function ProtoBox({ label = 'Prototype controls', children }) {
  return (
    <details className="proto-box">
      <summary><I name="sliders" aria-hidden="true" /><span>{label}</span><i className="bi bi-chevron-down pb-chev" aria-hidden="true" /></summary>
      <div className="pb-body">{children}</div>
    </details>
  );
}

// Checkbox row — consent and confirmation. Never pre-ticked by the caller.
function MCheck({ on, onChange, label, note, invalid, id }) {
  return (
    <button type="button" id={id} role="checkbox" aria-checked={!!on} aria-invalid={invalid || undefined} className={`m-check ${invalid ? 'invalid' : ''}`} onClick={() => onChange && onChange(!on)}>
      <span className="box" aria-hidden="true">{on && <I name="check-lg" />}</span>
      <span style={{ flex: 1, minWidth: 0 }}>{label}{note && <span className="req">{note}</span>}</span>
    </button>
  );
}

// One timestamp format for every live stamp: 14 Jun 2026, 2:25 PM IST
function fmtStamp(d) {
  if (!d || isNaN(d)) return '';
  const parts = new Intl.DateTimeFormat('en-GB', { timeZone: 'Asia/Kolkata', day: 'numeric', month: 'short', year: 'numeric', hour: 'numeric', minute: '2-digit', hour12: true }).formatToParts(d);
  const g = (t) => (parts.find(x => x.type === t) || {}).value || '';
  return `${g('day')} ${g('month')} ${g('year')}, ${g('hour')}:${g('minute')} ${g('dayPeriod').toUpperCase()} IST`;
}

// One line of a plain-words consent summary
function PlainRow({ icon, children }) {
  return <div className="plain-row"><I name={icon} /><span>{children}</span></div>;
}

Object.assign(window, {
  I, Obj, Tick, RollWell, MHeader, MLargeHead, MIconBtn, MBack, TabBar, MButton, MChip, MStatus, ResultChip,
  MList, MRow, MSearch, MField, MOtp, MBanner, MToast, StatTile, DocCard,
  BottomSheet, useSheetMotion, MMenu, MFab, SosBig, MSwitch, MSeg, Avatar, SectionLabel, Ring, ScoreBar,
  MDisclosure, PlainRow, fmtStamp, MCheck, ProtoBox,
});

// ui.jsx — EMD prototype component library.
// Forks the mobile kit's atoms + chrome (class names live in base.css), and
// adds new primitives (switch, segmented control, rings, score bars).
// Everything is exported to window for cross-file use.

const { useState, useRef, useEffect, useCallback } = React;

// ── Icon helper ───────────────────────────────────────────────
// Glyphs that should render as thiings 3D illustrations instead of font icons.
const THIING_ICONS = {
  capsule: 'assets/thiings-capsule.png',
  'capsule-pill': 'assets/thiings-capsule.png',
  'plus-lg': 'assets/thiings-plus.png',
  'plus': 'assets/thiings-plus.png',
};
function I({ name, style, ...rest }) {
  if (THIING_ICONS[name]) {
    return <img src={THIING_ICONS[name]} alt="" {...rest} style={{ width: '1.45em', height: '1.45em', objectFit: 'contain', verticalAlign: 'middle', display: 'inline-block', ...style }} />;
  }
  return <i className={`bi bi-${name}`} style={style} {...rest} />;
}

// ── Thiings 3D illustration tile ──────────────────────────────
function Thiing({ src, size = 40, style }) {
  return <img className="thiing" src={src} alt="" width={size} height={size} style={{ objectFit: 'contain', flexShrink: 0, display: 'block', ...style }} />;
}

// ── Header ────────────────────────────────────────────────────
function MHeader({ title, leading, trailing, variant = 'default', sticky, light }) {
  const cls = `m-header ${variant === 'left' ? 'left' : ''} ${variant === 'transparent' ? 'transparent' : ''} ${sticky ? 'sticky' : ''}`;
  const titleStyle = (variant === 'transparent' || light) ? { color: '#fff' } : undefined;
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

function MIconBtn({ icon, thiing, onClick, variant = 'default', ariaLabel, style }) {
  return (
    <button className={`m-iconbtn ${variant}`} onClick={onClick} aria-label={ariaLabel || icon} style={style}>
      {thiing ? <img className="iconbtn-thiing" src={thiing} alt="" /> : <I name={icon} />}
    </button>
  );
}

// Back button shortcut
function MBack({ onClick, light, ariaLabel = 'Back' }) {
  return light
    ? <button className="m-iconbtn ghost" style={{ color: '#fff' }} onClick={onClick} aria-label={ariaLabel}><I name="chevron-left" /></button>
    : <MIconBtn icon="chevron-left" onClick={onClick} ariaLabel={ariaLabel} />;
}

// ── Bottom tab bar ────────────────────────────────────────────
function TabBar({ active = 'home', onTab = () => {} }) {
  const tabs = [
    { key: 'home',    icon: 'house-fill',  thiing: 'assets/thiings-home.png', label: 'Home' },
    { key: 'records', icon: 'file-medical-fill',  thiing: 'assets/thiings-records.png', label: 'Vault' },
    { key: 'sos',     icon: 'heart-pulse-fill',   thiing: 'assets/thiings-sos.png', label: 'SOS', sos: true },
    { key: 'doctors', icon: 'chat-dots-fill',     thiing: 'assets/thiings-doctor.png', label: 'Doctors' },
    { key: 'profile', icon: 'person-circle',      thiing: 'assets/thiings-user.png', label: 'You' },
  ];
  return (
    <div className="tabbar">
      {tabs.map(t => (
        <button key={t.key} type="button" aria-current={active === t.key ? 'page' : undefined}
          className={`tab ${t.sos ? 'sos' : ''} ${active === t.key ? 'active' : ''}`}
          onClick={() => onTab(t.key)}>
          {t.sos
            ? <React.Fragment>{t.thiing ? <img className="sos-thiing" src={t.thiing} alt="" /> : <div className="sos-dot"><I name={t.icon} /></div>}<span>{t.label}</span></React.Fragment>
            : <React.Fragment>{t.thiing ? <img className="tab-thiing" src={t.thiing} alt="" /> : <I name={t.icon} />}<span>{t.label}</span></React.Fragment>}
        </button>
      ))}
    </div>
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
      {active && <I name="check-lg" style={{ fontSize: 12 }} aria-hidden="true" />}{icon && <I name={icon} />}{children}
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
      {leading ? leading : (icon && (THIING_ICONS[icon]
        ? <Thiing src={THIING_ICONS[icon]} size={38} />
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
  const d = { info: 'info-circle-fill', warn: 'exclamation-triangle-fill', error: 'x-octagon-fill', success: 'check-circle-fill' };
  return (
    <div className={`m-banner ${tone} ${className}`.trim()}>
      <I name={icon || d[tone]} />
      <div>{title && <span className="t">{title}</span>}{children}</div>
    </div>
  );
}

function MToast({ children, icon = 'check-circle-fill' }) {
  return <div className="m-toast"><i className={`bi bi-${icon} x`} />{children}</div>;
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
  return (
    <button type="button" className="doc-card tap" onClick={onClick}>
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
    </button>
  );
}

// ── Bottom sheet ──────────────────────────────────────────────
// Entrance animation lives on a class that we drop after it plays, so the
// resting DOM is always the settled (visible) state — offscreen iframes pause
// CSS animations and would otherwise freeze the sheet at its hidden start frame
// (this mirrors the ScreenFrame entrance handling in shell.jsx).
function BottomSheet({ title, sub, children, onClose, modal }) {
  const [entering, setEntering] = useState(true);
  const box = useRef(null);
  const headRef = useRef(null);
  const uid = React.useId ? React.useId() : 'sheet';
  const titleId = `sheet-title-${uid}`;
  useEffect(() => {
    const t = setTimeout(() => setEntering(false), 480);
    return () => clearTimeout(t);
  }, []);
  // Opt-in modal semantics: named dialog, focus moved inside, Tab trapped,
  // Escape = Cancel, and the screen behind taken out of tab/AT order.
  useEffect(() => {
    if (!modal) return;
    const el = box.current;
    if (headRef.current) headRef.current.focus();
    else if (el) el.focus();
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
      if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); onClose && onClose(); return; }
      if (e.key !== 'Tab' || !box.current) return;
      const items = Array.from(box.current.querySelectorAll('button,[href],input,select,textarea,[tabindex]:not([tabindex="-1"])')).filter(n => !n.disabled && n.offsetParent !== null);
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
    };
  }, [modal]);
  const a = entering ? ' sheet-anim' : '';
  const dlg = modal ? { role: 'dialog', 'aria-modal': 'true', 'aria-labelledby': title ? titleId : undefined, tabIndex: -1 } : {};
  return (
    <React.Fragment>
      <div className={`sheet-scrim${a}`} onClick={onClose} />
      <div className={`sheet${a}`} ref={box} {...dlg}>
        <div className="handle" />
        {title && <h3 id={modal ? titleId : undefined} ref={headRef} tabIndex={modal ? -1 : undefined}>{title}</h3>}
        {sub && <p>{sub}</p>}
        {children}
      </div>
    </React.Fragment>
  );
}

function MFab({ icon = 'plus-lg', onClick, style }) {
  return <button className="m-fab" onClick={onClick} style={style}><I name={icon} /></button>;
}

// ── Big SOS button (with hold-to-dispatch ring) ───────────────
function SosBig({ progress = 0, holding, label = 'SOS', sub = 'Hold 3s to dispatch', ...handlers }) {
  const R = 116, C = 2 * Math.PI * R;
  return (
    <button className={`sos-big ${holding ? 'holding' : ''}`} {...handlers}>
      {holding && (
        <svg className="sos-hold-ring" viewBox="0 0 252 252">
          <circle className="track" cx="126" cy="126" r={R} />
          <circle className="prog" cx="126" cy="126" r={R} strokeDasharray={C} strokeDashoffset={C * (1 - progress)} />
        </svg>
      )}
      <img className="sos-big-thiing" src="assets/thiings-ambulance.png" alt="" />
      <span className="lbl">{label}</span>
      <span className="sub">{sub}</span>
    </button>
  );
}

// ── New primitives ────────────────────────────────────────────
function MSwitch({ on, onChange, label, describedBy, innerRef, busy, disabled }) {
  return <button type="button" ref={innerRef} role="switch" aria-checked={on} aria-label={label} aria-describedby={describedBy} aria-busy={busy || undefined} disabled={disabled} className={`m-switch ${on ? 'on' : ''}`} onClick={() => onChange && onChange(!on)} />;
}

function MSeg({ options, value, onChange }) {
  return (
    <div className="m-seg" role="group">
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

// circular progress ring (SVG)
function Ring({ value = 0, size = 56, stroke = 6, color = '#22c55e', track = 'rgba(255,255,255,.14)', children }) {
  const r = (size - stroke) / 2, c = 2 * Math.PI * r;
  return (
    <div style={{ position: 'relative', width: size, height: size }}>
      <svg width={size} height={size} style={{ transform: 'rotate(-90deg)' }}>
        <circle cx={size / 2} cy={size / 2} r={r} fill="none" stroke={track} strokeWidth={stroke} />
        <circle cx={size / 2} cy={size / 2} r={r} fill="none" stroke={color} strokeWidth={stroke}
          strokeLinecap="round" strokeDasharray={c} strokeDashoffset={c * (1 - value / 100)}
          style={{ transition: 'stroke-dashoffset .8s cubic-bezier(.32,.72,.32,1)' }} />
      </svg>
      {children && <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>{children}</div>}
    </div>
  );
}

function ScoreBar({ value, color }) {
  const c = color || (value >= 75 ? 'var(--emd-success)' : value >= 50 ? 'var(--emd-warning)' : 'var(--accent)');
  return <div className="score-bar"><i style={{ width: `${value}%`, background: c }} /></div>;
}

// ── Overflow menu (popover) ───────────────────────────────────
// Anchored dropdown for header ⋮ actions. Pass items: [{icon,label,tone,onClick}].
function MMenu({ items, onClose, align = 'right' }) {
  return (
    <React.Fragment>
      <div className="menu-scrim" onClick={onClose} />
      <div className={`m-menu ${align}`} role="menu">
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
  I, MHeader, MLargeHead, MIconBtn, MBack, TabBar, MButton, MChip, MStatus, ResultChip,
  MList, MRow, MSearch, MField, MOtp, MBanner, MToast, StatTile, DocCard,
  BottomSheet, MMenu, MFab, SosBig, MSwitch, MSeg, Avatar, SectionLabel, Ring, ScoreBar,
  MDisclosure, PlainRow, fmtStamp, MCheck, ProtoBox,
});

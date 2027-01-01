// ui.jsx: the shared parts. Looks come from neu.css and kit.css, movement from motion.js.
// Everything is exported to window for cross-file use.

const { useState, useRef, useEffect, useLayoutEffect, useCallback } = React;
const Relief = window.Relief;

// ── Icons ─────────────────────────────────────────────────────
// One thin line family. Bootstrap Icons has no line version of these, so they are drawn here to match.
const LINE = {
  pill: <g transform="rotate(-45 12 12)"><rect x="2.8" y="7.8" width="18.4" height="8.4" rx="4.2" /><path d="M12 7.8v8.4" /></g>,
  stethoscope: <><path d="M4 3.5h2M14 3.5h2M5 3.5V9a5 5 0 0 0 10 0V3.5M10 14v2a5 5 0 0 0 10 0v-1.5" /><circle cx="20" cy="12.3" r="2.1" /></>,
  tooth: <path d="M12 6c-1.5-1.2-3-1.8-4.4-1.8C5 4.2 3.6 6.2 3.8 8.8c.2 3 1.5 4 1.9 6.6.3 2 .5 4.6 1.9 4.6 1.6 0 1.5-5 4.4-5s2.8 5 4.4 5c1.4 0 1.6-2.6 1.9-4.6.4-2.6 1.7-3.6 1.9-6.6.2-2.6-1.2-4.6-3.8-4.6C15 4.2 13.5 4.8 12 6z" />,
  body: <><circle cx="12" cy="4.6" r="2.1" /><path d="M5 9.4c2 .8 4.4 1.2 7 1.2s5-.4 7-1.2M12 10.6V15l-2.6 6M12 15l2.6 6" /></>,
  syringe: <path d="m17.5 3 3.5 3.5M19.2 4.8 16 8M13 5l6 6M14.5 6.5l-9 9V18.5h3l9-9M5.5 18.5 3 21M10.5 10.5l1.8 1.8M8 13l1.8 1.8" />,
  scooter: <><circle cx="6" cy="17.5" r="2.5" /><circle cx="18.5" cy="17.5" r="2.5" /><path d="M13.5 5h2.7l2 9.5M8.5 17.5h6l1.8-6M3 11.5h6v2.5" /></>,
  ambulance: <><path d="M2.5 7h11v10h-1.7M5 17H2.5M13.5 10h4l3.7 3.7V17h-1.7M15.5 17h-1.7M6 7V4.8h3.2V7" /><circle cx="7" cy="17.2" r="1.9" /><circle cx="17.6" cy="17.2" r="1.9" /></>,
  upi: <path d="M9.5 3.5 6 20.5l10.5-8.2zM14 6.5l3.8 5.6-7.5 8" />,
};
LINE.capsule = LINE['capsule-pill'] = LINE.pill;
function I({ name, style, className = '', ...rest }) {
  if (LINE[name]) return <span className={`ic ${className}`} style={style} aria-hidden="true" {...rest}><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round">{LINE[name]}</svg></span>;
  return <i className={`ic bi bi-${name} ${className}`} style={style} aria-hidden="true" {...rest} />;
}
// one of our own 3D objects (rendered from mockup/neu/art). It takes the place of words, it is never there only to decorate
function Obj({ name, size = 40, style }) {
  return <img className="obj" data-is={name} src={`assets/obj/${name}.webp`} alt="" width={size} height={size} style={style} />;
}

// ── Top of a screen ───────────────────────────────────────────
function MHeader({ title, sub, leading, trailing }) {
  return (
    <header className="head">
      <div>{leading}</div>
      <h1>{title}{sub && <small>{sub}</small>}</h1>
      <div>{trailing}</div>
    </header>
  );
}
function MLargeHead({ greeting, title, trailing }) {
  return (
    <header className="big-head">
      <div>{greeting && <p>{greeting}</p>}<h1>{title}</h1></div>
      {trailing}
    </header>
  );
}
// round key. `dot` marks something new behind it, `on` makes it a switch, variant: solid, flat, end
// `dot` on its own is said as "something new"; a word in it says what the dot means instead
function MIconBtn({ icon, onClick, variant = '', ariaLabel, dot, disabled, innerRef, on }) {
  return <button type="button" ref={innerRef} role={typeof on === 'boolean' ? 'switch' : undefined} aria-checked={on} className={`key ${variant}`} onClick={onClick} disabled={disabled} aria-label={`${ariaLabel || icon}${dot === true ? ', something new' : ''}`}><I name={icon} />{dot && <b />}</button>;
}
// The language of this screen, 'en' or 'hi', for the words that belong to a part and not to a screen
const Tongue = React.createContext('en');
function MBack({ onClick, ariaLabel, icon = 'chevron-left' }) { const hi = React.useContext(Tongue) === 'hi'; return <MIconBtn icon={icon} onClick={onClick} ariaLabel={ariaLabel || (hi ? 'वापस' : 'Back')} />; }
function SectionLabel({ children, action, onAction, id }) {
  return <div className="h2"><h2 id={id}>{children}</h2>{action && <button type="button" className="link" onClick={onAction}>{action}</button>}</div>;
}

// ── Rolling well ──────────────────────────────────────────────
// The pressed spot under the chosen item. It rolls to a new place in its groove.
function RollWell({ index, count, className = '' }) {
  const ref = useRef(null), last = useRef(index);
  useLayoutEffect(() => {
    const from = last.current; last.current = index;
    if (ref.current && from !== index) Relief.roll(ref.current, (index - from) * ref.current.offsetWidth);
  }, [index]);
  return <span ref={ref} aria-hidden="true" className={`roll-well ${className} ${index < 0 ? 'gone' : ''}`} style={{ '--n': count, '--i': Math.max(0, index) }} />;
}

// ── Bottom tab bar ────────────────────────────────────────────
const TABS = [
  { key: 'home', icon: 'house', label: 'Home' },
  { key: 'records', icon: 'folder2', label: 'Records' },
  { key: 'sos', label: 'SOS', sos: true },
  { key: 'doctors', icon: 'stethoscope', label: 'Doctors' },
  { key: 'profile', icon: 'person', label: 'You' },
];
function TabBar({ active = 'home', onTab = () => {}, sunk, tabs = TABS }) {
  const at = tabs.findIndex(t => t.key === active);
  return (
    <nav className={`tabbar ${sunk ? 'sunk' : ''}`} aria-label="Main" aria-hidden={sunk || undefined} inert={sunk ? '' : undefined}>
      <RollWell index={at} count={tabs.length} />
      {tabs.map(t => (
        <button key={t.key} type="button" aria-current={active === t.key ? 'page' : undefined} aria-label={t.badge ? `${t.label}, ${t.badge} new` : undefined}
          className={`tab ${active === t.key ? 'active' : ''}`} onClick={() => onTab(t.key)}>
          {t.sos ? <span className="tab-dome">SOS</span> : <><I name={t.icon} />{t.label}{t.badge ? <b /> : null}</>}
        </button>
      ))}
    </nav>
  );
}

// ── Buttons ───────────────────────────────────────────────────
// primary (one per screen), danger, secondary (raised), quiet (words only)
function MButton({ children, variant = 'primary', icon, iconRight, block, small, red, onClick, style, disabled, innerRef, ariaLabel }) {
  return (
    <button ref={innerRef} type="button" className={`btn ${variant === 'secondary' ? '' : variant} ${block ? 'block' : ''} ${small ? 'sm' : ''} ${red ? 'red' : ''}`} onClick={onClick} style={style} disabled={disabled} aria-label={ariaLabel}>
      {icon && <I name={icon} />}{children}{iconRight && <I name={iconRight} />}
    </button>
  );
}
// buttons that stay in reach at the bottom. Put it after .scroll
function Foot({ children, note }) { return <div className="foot">{children}{note && <p className="small">{note}</p>}</div>; }

// round keys with a word under each: [{ icon | obj, label, s, tone, onClick, on, aria }]. big: three to a row, for objects you choose from
function Keys({ items, big, cols = big ? 3 : 4 }) {
  return (
    <div className={`keys ${big ? 'big' : ''}`} style={{ '--cols': cols }}>
      {items.filter(Boolean).map(it => (
        <button key={it.label} type="button" className={it.on ? 'on' : ''} aria-pressed={typeof it.on === 'boolean' ? it.on : undefined} onClick={it.onClick} aria-label={it.aria}>
          <span className="key">{it.obj ? <Obj name={it.obj} /> : <I name={it.icon} />}{it.dot && <b />}</span><span className={it.tone === 'bad' ? 'bad' : undefined}>{it.label}{it.s && <small className={it.tone}>{it.s}</small>}</span>
        </button>
      ))}
    </div>
  );
}

// ── Slab and rows ─────────────────────────────────────────────
// One raised group; the rows in it lie flat. This is how every list is drawn.
// choice: the name of a group of rows where one is picked
function Slab({ children, className = '', onClick, label, choice, style }) {
  return onClick
    ? <button type="button" className={`slab ${className}`} onClick={onClick} aria-label={label} style={style}>{children}</button>
    : <div className={`slab ${className}`} role={choice ? 'radiogroup' : label ? 'group' : undefined} aria-label={choice || label} style={style}>{children}</div>;
}
// icon: line icon · pic: one of our objects · lead: any node (Avatar, Leaf). One kind for all rows of a slab, so the names line up
// tone colours the second line: warn or bad. value + unit: the number on the right. end: switch, stepper, small button.
// picked: true or false turns the row into a choice with a tick. A row that opens something ends in an arrow; one that acts at once passes chev={false}
function MRow({ icon, pic, lead, title, sub, tone, value, unit, valueTone, end, danger, chev, onClick, picked, square, ariaLabel, disabled }) {
  const pick = typeof picked === 'boolean', Tag = onClick ? 'button' : 'div';
  const arrow = chev != null ? chev : onClick && !end && !pick && valueTone !== 'act-text';
  return (
    <Tag className={`row ${picked ? 'picked' : ''}`} type={onClick ? 'button' : undefined} onClick={onClick} disabled={onClick ? disabled : undefined} aria-label={ariaLabel}
      role={pick ? (square ? 'checkbox' : 'radio') : undefined} aria-checked={pick ? picked : undefined}>
      {lead}{pic && <Obj name={pic} size={46} />}{icon && <I name={icon} className={danger ? 'bad' : ''} />}
      <span className="m"><span className={`t ${danger ? 'bad' : ''}`}>{title}</span>{sub && <span className={`s ${tone || ''}`}>{sub}</span>}</span>
      {value != null && <span className={`v ${valueTone || ''}`}>{value}{unit && <small>{unit}</small>}</span>}
      {end}{pick && <Tick on={picked} square={square} />}
      {arrow && <I name="chevron-right" className="chev" />}
    </Tag>
  );
}
// label and value lines: [[label, value, tone]]
function KV({ rows, total }) {
  return <dl>{rows.filter(Boolean).map(([k, v, tone], i) => <div key={i} className={`kv ${total && i === rows.length - 1 ? 'total' : ''}`}><dt>{k}</dt><dd className={tone}>{v}</dd></div>)}</dl>;
}
// a person or a place in a round dish: the picture that belongs to the name (DB.faceOf), or one of our objects (pic), or the children (initials, an icon)
function Avatar({ name, pic, children, size, large }) {
  const src = pic || (name && window.DB.faceOf(name));
  return <span className={`av ${large ? 'lg' : ''} ${src ? (src.startsWith('face-') ? 'face' : 'thing') : ''}`} aria-hidden="true" style={size ? { width: size, height: size } : undefined}>{src ? <Obj name={src} /> : children}</span>;
}
// the person or place a screen is about
function Who({ initials, name, pic, sub, children }) { return <div className="who"><Avatar large name={name} pic={pic}>{initials}</Avatar><h2>{name}</h2>{sub && <p>{sub}</p>}{children}</div>; }

// ── States in words ───────────────────────────────────────────
// Fine needs no colour: green and gray are plain words. Amber and red get a dot.
function MStatus({ children, tone = '' }) { return <span className={`st ${/amber|red/.test(tone) ? `${tone} dot` : tone === 'purple' ? 'violet' : tone}`}>{children}</span>; }
// A sentence with a sign in front, never a box. tone: info (no sign), warn, error, success
const NOTE = { warn: ['warn', 'exclamation-triangle'], error: ['bad', 'exclamation-octagon'], success: ['', 'check-circle'], info: ['', null] };
function MBanner({ tone = 'info', title, children, icon, role }) {
  const [cls, ic] = NOTE[tone] || NOTE.info, sign = icon || ic;
  return <div className={`note ${cls}`} role={role}>{sign && <I name={sign} />}<div>{title && <b>{title}</b>}{children}</div></div>;
}
function Points({ items }) { return <ul className="points">{items.filter(Boolean).map(([icon, text], i) => <li key={i}><I name={icon} /><span>{text}</span></li>)}</ul>; }

// ── Search and fields ─────────────────────────────────────────
// With onOpen it is a button that looks like the field: a page of its own does the searching
function MSearch({ onOpen, placeholder = 'Search', value, onChange, onFocus, onClick, ariaLabel, autoFocus }) {
  if (onOpen) return <button type="button" className="search" onClick={onOpen}><I name="search" /><span>{placeholder}</span></button>;
  const input = onChange ? { value: value ?? '', onChange } : { defaultValue: value ?? '' };
  return <label className="search"><I name="search" /><input type="search" enterKeyHint="search" placeholder={placeholder} aria-label={ariaLabel || placeholder} {...input} onFocus={onFocus} onClick={onClick} autoFocus={autoFocus} /></label>;
}
function MField({ label, placeholder, value, type = 'text', help, error, onChange, defaultValue, readOnly, multiline, rows = 3, id, ariaLabel, autoComplete, inputMode, options, innerRef, ...rest }) {
  const autoId = React.useId(), fid = id || `f${autoId.replace(/:/g, '')}`, helpId = `${fid}-help`, errId = `${fid}-err`;
  const shared = {
    id: fid, placeholder, value, defaultValue, onChange, readOnly, autoComplete, inputMode, ref: innerRef,
    'aria-label': label ? undefined : (ariaLabel || placeholder || undefined), 'aria-invalid': error ? 'true' : undefined,
    'aria-describedby': [help ? helpId : null, error ? errId : null].filter(Boolean).join(' ') || undefined, ...rest,
  };
  return (
    <div className={`field ${error ? 'error' : ''}`}>
      {label && <label htmlFor={fid}>{label}</label>}
      {options ? <select {...shared}>{options.map(o => <option key={o}>{o}</option>)}</select> : multiline ? <textarea rows={rows} {...shared} /> : <input type={type} {...shared} />}
      {error ? <small className="bad" role="alert" id={errId}>{error}</small> : help && <small id={helpId}>{help}</small>}
    </div>
  );
}

// ── Choosing ──────────────────────────────────────────────────
function MChip({ children, active, icon, onClick, ariaLabel }) {
  return <button type="button" className="pill" aria-pressed={typeof active === 'boolean' ? active : undefined} aria-label={ariaLabel} onClick={onClick}>{active ? <I name="check-lg" /> : icon && <I name={icon} />}{children}</button>;
}
// a set of choices: options are strings or { value, label }. `slide` keeps them on one line that scrolls sideways
function Pills({ options, value, onChange, slide, label }) {
  const on = (v) => (Array.isArray(value) ? value.includes(v) : value === v);
  return <div className={`pills ${slide ? 'slide' : ''}`} role="group" aria-label={label}>{options.map(o => { const v = typeof o === 'string' ? o : o.value; return <MChip key={v} active={on(v)} onClick={() => onChange(v)}>{typeof o === 'string' ? o : o.label}</MChip>; })}</div>;
}
function MSwitch({ on, onChange, label, describedBy, innerRef, busy, disabled }) {
  return <button type="button" ref={innerRef} role="switch" aria-checked={on} aria-label={label} aria-describedby={describedBy} aria-busy={busy || undefined} disabled={disabled} className={`switch ${on ? 'on' : ''}`} onClick={() => onChange && onChange(!on)} />;
}
function MSeg({ options, value, onChange, small, label }) {
  const at = options.findIndex(o => (typeof o === 'string' ? o : o.value) === value);
  return (
    <div className={`seg ${small ? 'sm' : ''}`} role="group" aria-label={label}>
      <RollWell index={at} count={options.length} />
      {options.map(o => {
        const v = typeof o === 'string' ? o : o.value, l = typeof o === 'string' ? o : o.label;
        return <button key={v} type="button" lang={o.lang} aria-pressed={value === v} className={value === v ? 'active' : ''} onClick={() => onChange(v)}>{l}</button>;
      })}
    </div>
  );
}
function Tick({ on, square }) { return <span aria-hidden="true" className={`tick ${square ? 'square' : ''} ${on ? 'on' : ''}`}><I name="check-lg" /></span>; }
// Consent and confirmation. Never ticked by the caller beforehand
function MCheck({ on, onChange, label, note, invalid, id }) {
  return <button type="button" id={id} role="checkbox" aria-checked={!!on} aria-invalid={invalid || undefined} className={`check ${invalid ? 'invalid' : ''}`} onClick={() => onChange && onChange(!on)}><Tick on={on} square /><span>{label}{note && <small>{note}</small>}</span></button>;
}
// days: [{ key, dow, date, off, aria }]
function Days({ days, value, onChange }) {
  return <div className="days" role="group" aria-label="Day">{days.map(d => <button key={d.key} type="button" disabled={d.off} aria-pressed={value === d.key} aria-label={d.aria} onClick={() => onChange(d.key)}>{d.dow}<b>{d.date}</b></button>)}</div>;
}
// Free times like '4:30 PM', each in the row of its part of the day
const slotMin = (t) => { const [, h, m, p] = t.match(/(\d+):(\d+) (AM|PM)/); return (h % 12 + (p === 'PM' ? 12 : 0)) * 60 + +m; };
function Times({ slots, value, onChange }) {
  const { DAY_PARTS, dayPart } = window.DB;
  return <Slab label="Time">{DAY_PARTS.map(([obj, name], i) => {
    const at = slots.filter(t => dayPart(slotMin(t)) === i);
    return at.length > 0 && <div key={obj} className="row" role="group" aria-label={name}><span><Obj name={obj} size={30} /></span><div className="m"><div className="times">{at.map(t => <button key={t} type="button" aria-pressed={value === t} onClick={() => onChange(t)}>{t}</button>)}</div></div></div>;
  })}</Slab>;
}
function Stepper({ value, onChange, min = 0, max = 99, label, unit }) {
  return <div className="stepper" role="group" aria-label={label}><MIconBtn icon="dash" ariaLabel={`Fewer ${label || ''}`} disabled={value <= min} onClick={() => onChange(value - 1)} /><b aria-live="polite">{value}{unit}</b><MIconBtn icon="plus" ariaLabel={`More ${label || ''}`} disabled={value >= max} onClick={() => onChange(value + 1)} /></div>;
}

// ── Messages ──────────────────────────────────────────────────
// a tick that draws itself: something was done
function Done({ size = 28 }) { return <svg className="done" style={{ '--s': `${size}px` }} viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="12" /><path pathLength="1" d="m7 12.500 3.500 3.500L17 9" /></svg>; }
// What worked gets the tick and one short buzz, what failed gets two. The rest is news, such as something you called off: its own icon, one buzz
function MToast({ children, icon = 'check-circle' }) {
  const ref = useRef(null), ok = /check|receipt|calendar/.test(icon), bad = /^(cloud-slash|exclamation)|-off$/.test(icon);
  useLayoutEffect(() => { const el = ref.current; Relief.bump(el); Relief.buzz(bad); return () => Relief.sinkCopy(el, 'bump'); }, []);
  return <div className="m-toast" ref={ref} role="status">{ok ? <Done /> : <I name={icon} />}{children}</div>;
}

// ── Bottom sheet ──────────────────────────────────────────────
// The page behind goes flat (neu.css) and the sheet lifts out of the bottom edge.
// `foot` keeps the buttons in place while a long middle scrolls.
function useSheetMotion(box, scrim) {
  useLayoutEffect(() => {
    const el = box.current, sc = scrim.current;
    Relief.sheetIn(el);
    return () => { Relief.sinkCopy(sc, 'scrim'); Relief.sinkCopy(el, 'sheet'); };
  }, []);
}
function BottomSheet({ title, sub, children, foot, onClose, modal = true }) {
  const box = useRef(null), scrim = useRef(null);
  const headRef = useRef(null);
  const uid = React.useId ? React.useId() : 'sheet';
  const titleId = `sheet-title-${uid}`;
  const close = useRef(onClose); close.current = onClose;   // a sheet with steps changes what Escape does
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
      if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); close.current && close.current(); return; }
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
  // the next step of the same sheet: the row that was pressed is gone, so read out the new title
  useEffect(() => { if (modal && headRef.current && !box.current.contains(document.activeElement)) headRef.current.focus({ preventScroll: true }); }, [title]);
  const dlg = modal ? { role: 'dialog', 'aria-modal': 'true', 'aria-labelledby': title ? titleId : undefined, tabIndex: -1 } : {};
  return (
    <React.Fragment>
      <div className="sheet-scrim" ref={scrim} onClick={onClose} />
      <div className="sheet" ref={box} {...dlg}>
        <div className="handle" />
        {title && <h3 id={modal ? titleId : undefined} ref={headRef} tabIndex={modal ? -1 : undefined}>{title}</h3>}
        {sub && <p>{sub}</p>}
        <div className={`body ${foot ? 'long' : ''}`}>{children}</div>
        {foot}
      </div>
    </React.Fragment>
  );
}

// ── SOS ───────────────────────────────────────────────────────
// A dome in a round dish. Holding it pushes the dome down while a red line runs around it.
function SosBig({ progress = 0, holding, small, label = 'SOS', sub = 'Hold 3 seconds', ...handlers }) {
  const second = Math.floor(progress * 3);
  useEffect(() => { if (holding) Relief.buzz(); }, [holding, second]);   // one short buzz for each second held
  return (
    <div className={`dial dome-dish ${small ? 'sm' : ''} ${holding ? 'holding' : ''}`} style={{ '--p': progress }}>
      <svg viewBox="0 0 264 264" aria-hidden="true"><path d="M132 12a120 120 0 1 1-.01 0" pathLength="100" strokeDasharray="100" strokeDashoffset={100 * (1 - progress)} /></svg>
      <button type="button" className="dome" {...handlers}><b>{label}</b><span>{sub}</span></button>
    </div>
  );
}

// ── Overflow menu (popover) ───────────────────────────────────
// Anchored dropdown for header ⋮ actions. Pass items: [{icon,label,tone,onClick}].
function MMenu({ items, onClose, align = 'right' }) {
  const ref = useRef(null);
  useLayoutEffect(() => { const el = ref.current; Relief.bump(el); return () => Relief.sinkCopy(el, 'bump'); }, []);
  const shut = useRef(onClose); shut.current = onClose;
  const opener = useRef(document.activeElement);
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
          !it.divider && <button key={i} className={`m-menu-item ${it.tone || ''}`} role="menuitem"
                onClick={() => { if (opener.current) opener.current.focus({ preventScroll: true }); onClose(); it.onClick && it.onClick(); }}>
                <I name={it.icon} /><span>{it.label}</span>
              </button>
        ))}
      </div>
    </React.Fragment>
  );
}

// ── More on demand ────────────────────────────────────────────
// Raw IDs, small print, long explanations: folded away until someone asks
function MDisclosure({ label = 'Details', icon, open, children }) {
  return <details className="more" open={open}><summary>{icon && <I name={icon} />}{label}<I name="chevron-down" className="chev" /></summary><div>{children}</div></details>;
}
// Prototype-only simulators stay out of the way
function ProtoBox({ label = 'Prototype controls', children }) {
  return <details className="more proto"><summary>{label}<I name="chevron-down" className="chev" /></summary><div className="stack">{children}</div></details>;
}

// One timestamp format for every live stamp: 14 Jun 2026, 2:25 PM India time
function fmtStamp(d) {
  if (!d || isNaN(d)) return '';
  const parts = new Intl.DateTimeFormat('en-GB', { timeZone: 'Asia/Kolkata', day: 'numeric', month: 'short', year: 'numeric', hour: 'numeric', minute: '2-digit', hour12: true }).formatToParts(d);
  const g = (t) => (parts.find(x => x.type === t) || {}).value || '';
  return `${g('day')} ${g('month')} ${g('year')}, ${g('hour')}:${g('minute')} ${g('dayPeriod').toUpperCase()} India time`;
}

Object.assign(window, { Tongue,
  I, Obj, MHeader, MLargeHead, MIconBtn, MBack, SectionLabel, RollWell, TabBar, MButton, Foot, Keys, Slab, MRow, KV, Avatar, Who,
  MStatus, MBanner, Points, MSearch, MField, MChip, Pills, MSwitch, MSeg, Tick, MCheck, Days, Times, slotMin, Stepper,
  Done, MToast, BottomSheet, useSheetMotion, SosBig, MMenu, MDisclosure, ProtoBox, fmtStamp,
});

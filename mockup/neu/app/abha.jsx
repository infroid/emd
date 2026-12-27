// abha.jsx — ABHA (Ayushman Bharat Health Account) foundation.
//   • AbhaProvider / useAbha  — one source of truth for the ABDM identity layer:
//       tweak settings (persisted), link state, and mutable consent artefacts.
//   • i18n: tr(en, hi) — the ABHA surfaces ship a live English ⇄ हिन्दी toggle.
//   • Shared visual atoms: AbhaMark, AbhaWordmark, QrMock, AbhaCard, HiChip, StepDots.
// Loaded after ui.jsx, before the ABHA screens.

const { useState: useAbhaState, useMemo: useAbhaMemo, useCallback: useAbhaCb } = React;

// ── Starting state of the demo account ─────────────────────────────────
const TWEAK_DEFAULTS = {
  "abhaLinked": true,
  "lang": "en",
  "consentLayout": "list",
  "autoLink": true
};

// ── Context ───────────────────────────────────────────────────────────
const AbhaCtx = React.createContext(null);
const useAbha = () => React.useContext(AbhaCtx);

function AbhaProvider({ children }) {
  const [tweaks, setTweaks] = useAbhaState(TWEAK_DEFAULTS);
  const setTweak = useAbhaCb((k, v) => setTweaks(t => ({ ...t, [k]: v })), []);

  // Mutable consent artefacts (seeded from DB; reset on reload — fine for a demo)
  const seed = (window.DB && window.DB.ABHA) || { requests: [], consents: [], history: [], records: [], facilities: [] };
  const [requests, setRequests] = useAbhaState(() => seed.requests.map(r => ({ ...r })));
  const [consents, setConsents] = useAbhaState(() => seed.consents.map(c => ({ ...c })));
  const [history, setHistory]   = useAbhaState(() => seed.history.map(h => ({ ...h })));

  const lang = tweaks.lang || 'en';
  const tr = useAbhaCb((en, hi) => (lang === 'hi' && hi != null ? hi : en), [lang]);

  const linked = !!tweaks.abhaLinked;
  const setLinked = useAbhaCb((v) => setTweak('abhaLinked', !!v), [setTweak]);

  // Approve a pending request → becomes an active consent (optionally narrowed)
  const approve = useAbhaCb((id, artefact = {}) => {
    setRequests(reqs => {
      const r = reqs.find(x => x.id === id);
      if (r) {
        setConsents(cs => [{
          id: 'c' + Date.now(),
          grantedTo: r.requester, org: r.org, kind: r.kind, tone: r.tone, initials: r.initials,
          purpose: r.purpose,
          hiTypes: artefact.hiTypes || r.hiTypes,
          from: r.from, to: r.to,
          grantedOn: 'just now', expires: 'in ' + (artefact.expiry || r.expiry), accesses: 0,
        }, ...cs]);
      }
      return reqs.filter(x => x.id !== id);
    });
  }, []);

  const deny = useAbhaCb((id) => {
    setRequests(reqs => {
      const r = reqs.find(x => x.id === id);
      if (r) setHistory(h => [{ id: 'h' + Date.now(), grantedTo: r.requester, org: r.org, kind: r.kind, tone: r.tone, initials: r.initials, purpose: r.purpose, state: 'Denied', on: 'just now' }, ...h]);
      return reqs.filter(x => x.id !== id);
    });
  }, []);

  const revoke = useAbhaCb((id) => {
    setConsents(cs => {
      const c = cs.find(x => x.id === id);
      if (c) setHistory(h => [{ id: 'h' + Date.now(), grantedTo: c.grantedTo, org: c.org, kind: c.kind, tone: c.tone, initials: c.initials, purpose: c.purpose, state: 'Revoked', on: 'just now' }, ...h]);
      return cs.filter(x => x.id !== id);
    });
  }, []);

  const value = {
    tweaks, setTweak, lang, tr,
    linked, setLinked,
    identity: seed.identity, facilities: seed.facilities, records: seed.records,
    requests, consents, history, approve, deny, revoke,
  };

  return (
    <AbhaCtx.Provider value={value}>
      {children}
    </AbhaCtx.Provider>
  );
}

// ── Brand mark ────────────────────────────────────────────────────────
// Original stylization — a violet health tile (EHR surface accent), NOT the government emblem.
function AbhaMark({ size = 34, radius }) {
  const r = radius != null ? radius : Math.round(size * 0.29);
  return (
    <span className="abha-mark slab violet" style={{ width: size, height: size, borderRadius: r }}>
      <i className="bi bi-heart-pulse-fill" style={{ color: 'var(--on)', fontSize: size * 0.5 }} />
    </span>
  );
}

function AbhaWordmark({ light, size = 34, subtitle = true, tr }) {
  const T = tr || ((a) => a);
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 10, minWidth: 0 }}>
      <AbhaMark size={size} />
      <div style={{ minWidth: 0 }}>
        <div style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: size * 0.5, letterSpacing: '.02em', lineHeight: 1, color: light ? 'var(--on)' : 'var(--fg-1)' }}>ABHA</div>
        {subtitle && <div style={{ fontSize: Math.max(11, size * 0.3), fontWeight: 600, color: light ? 'var(--on)' : 'var(--fg-muted)', marginTop: 3, lineHeight: 1.1 }}>{T('Ayushman Bharat Health Account', 'आयुष्मान भारत हेल्थ अकाउंट')}</div>}
      </div>
    </div>
  );
}

// ── Deterministic pseudo-QR (SVG) ─────────────────────────────────────
function QrMock({ size = 120, seed = 'abha', fg = 'var(--ink)', logo = true }) {
  const N = 25;
  const cells = useAbhaMemo(() => {
    let h = 2166136261;
    for (let i = 0; i < seed.length; i++) { h ^= seed.charCodeAt(i); h = Math.imul(h, 16777619); }
    const rnd = () => { h ^= h << 13; h ^= h >>> 17; h ^= h << 5; return ((h >>> 0) % 1000) / 1000; };
    const grid = Array.from({ length: N }, () => Array(N).fill(false));
    const res = Array.from({ length: N }, () => Array(N).fill(false));
    const finder = (r, c) => {
      for (let i = -1; i <= 7; i++) for (let j = -1; j <= 7; j++) {
        const rr = r + i, cc = c + j; if (rr < 0 || cc < 0 || rr >= N || cc >= N) continue;
        res[rr][cc] = true;
        const inBox = i >= 0 && i <= 6 && j >= 0 && j <= 6;
        grid[rr][cc] = inBox && ((i === 0 || i === 6 || j === 0 || j === 6) || (i >= 2 && i <= 4 && j >= 2 && j <= 4));
      }
    };
    finder(0, 0); finder(0, N - 7); finder(N - 7, 0);
    for (let i = 0; i < N; i++) { if (!res[6][i]) { grid[6][i] = i % 2 === 0; res[6][i] = true; } if (!res[i][6]) { grid[i][6] = i % 2 === 0; res[i][6] = true; } }
    const lo = logo ? Math.floor(N / 2) - 2 : -1, hi = logo ? Math.floor(N / 2) + 2 : -1;
    for (let r = 0; r < N; r++) for (let c = 0; c < N; c++) {
      if (logo && r >= lo && r <= hi && c >= lo && c <= hi) { grid[r][c] = false; continue; }
      if (!res[r][c]) grid[r][c] = rnd() > 0.52;
    }
    return grid;
  }, [seed, logo]);
  const u = size / N;
  const rects = [];
  for (let r = 0; r < N; r++) for (let c = 0; c < N; c++) if (cells[r][c]) rects.push(<rect key={r + '-' + c} x={(c * u).toFixed(2)} y={(r * u).toFixed(2)} width={(u * 1.02).toFixed(2)} height={(u * 1.02).toFixed(2)} rx={(u * 0.22).toFixed(2)} />);
  const lc = size / 2, ls = u * 4.6;
  return (
    <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`} style={{ display: 'block' }} shapeRendering="crispEdges">
      <g fill={fg}>{rects}</g>
      {logo && (
        <g>
          <rect x={lc - ls / 2} y={lc - ls / 2} width={ls} height={ls} rx={ls * 0.28} fill="var(--plaque-mark)" />
          <path transform={`translate(${lc} ${lc}) scale(${ls / 24})`} d="M0 6.5C-6 2-7-1-7-3.2A3.7 3.7 0 0 1 0-4.8 3.7 3.7 0 0 1 7-3.2C7-1 6 2 0 6.5Z" fill="#FFFFFF" shapeRendering="auto" />
        </g>
      )}
    </svg>
  );
}

// ── The ABHA card ─────────────────────────────────────────────────────
function AbhaCard({ identity, flipped = false, onFlip, tr }) {
  const T = tr || ((a) => a);
  const id = identity || (window.DB.ABHA.identity);
  return (
    <div className="abha-card" style={{ textAlign: 'left', cursor: onFlip ? undefined : 'default' }} {...(onFlip ? { onClick: onFlip, role: 'button', tabIndex: 0, onKeyDown: e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); onFlip(); } } } : null)}>

      {!flipped ? (
        <div style={{ position: 'relative' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12 }}>
            <AbhaWordmark light size={28} tr={T} />
            <span className="abha-verify"><i className="bi bi-patch-check-fill" />{T('KYC', 'केवाईसी')}</span>
          </div>

          <div style={{ display: 'flex', alignItems: 'flex-end', gap: 14, marginTop: 18 }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <p className="abha-card-name">{id.name}</p>
              <p className="abha-card-num">{id.number}</p>
              <p className="abha-card-addr">{id.address}</p>
              <div className="abha-card-meta">
                <span>{T('DOB', 'जन्म')} {id.dob}</span><span className="dot">·</span><span>{T(id.gender, id.gender === 'Male' ? 'पुरुष' : 'महिला')}</span>
              </div>
            </div>
            <div className="abha-qr-chip">
              <QrMock size={78} seed={id.number} fg="var(--ink)" />
            </div>
          </div>
        </div>
      ) : (
        <div style={{ position: 'relative', minHeight: 150, display: 'flex', flexDirection: 'column', justifyContent: 'space-between', gap: 16 }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
            <span style={{ fontSize: 11, fontWeight: 700, letterSpacing: '.12em', textTransform: 'uppercase', color: 'var(--on)' }}>{T('ABHA address', 'ABHA पता')}</span>
            <AbhaMark size={26} />
          </div>
          <div>
            <p style={{ fontFamily: 'var(--font-mono)', fontWeight: 600, fontSize: 20, color: 'var(--on)', margin: 0, letterSpacing: '.01em' }}>{id.address}</p>
            <p style={{ fontSize: 12.5, color: 'var(--on)', margin: '6px 0 0' }}>{T('Issued', 'जारी')} {id.createdOn} · {T('via', 'द्वारा')} {id.createdVia}</p>
          </div>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', fontSize: 11, color: 'var(--on)' }}>
            <span>{T('Ayushman Bharat Digital Mission', 'आयुष्मान भारत डिजिटल मिशन')}</span>
            <span>1800-11-4477</span>
          </div>
        </div>
      )}
    </div>
  );
}

// Compact ABHA identity strip (hub / profile entry)
function AbhaMiniCard({ identity, onClick, tr }) {
  const T = tr || ((a) => a);
  const id = identity || window.DB.ABHA.identity;
  return (
    <button className="abha-mini" onClick={onClick}>
      <div style={{ position: 'relative', flex: 1, minWidth: 0, textAlign: 'left' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 7, marginBottom: 7 }}>
          <AbhaMark size={22} />
          <span style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 13, color: 'var(--on)', letterSpacing: '.02em' }}>ABHA</span>
          <span className="abha-verify sm"><i className="bi bi-patch-check-fill" />{T('Verified', 'सत्यापित')}</span>
        </div>
        <p style={{ fontFamily: 'var(--font-mono)', fontWeight: 600, fontSize: 15, color: 'var(--on)', margin: 0, letterSpacing: '.02em' }}>{id.number}</p>
        <p style={{ fontSize: 12, color: 'color-mix(in srgb, var(--on) 82%, transparent)', margin: '3px 0 0', fontFamily: 'var(--font-mono)' }}>{id.address}</p>
      </div>
      <div className="abha-qr-chip sm" style={{ position: 'relative' }}><QrMock size={52} seed={id.number} fg="var(--ink)" logo={false} /></div>
    </button>
  );
}

// ── Small shared bits ─────────────────────────────────────────────────
function HiChip({ type, active, onClick, tr }) {
  const T = tr || ((a) => a);
  const meta = (window.DB.HI_TYPES || {})[type] || { label: type, icon: 'file-earmark', tone: 'gray' };
  if (!onClick) return <span className={`hi-chip tone-${meta.tone}`}><i className={`bi bi-${meta.icon}`} />{T(meta.label, meta.hi)}</span>;
  return (
    <button type="button" className="m-chip pick" aria-pressed={!!active} onClick={onClick} style={active ? { color: 'var(--action-text)' } : undefined}>
      <i className={`bi bi-${meta.icon}`} aria-hidden="true" />{T(meta.label, meta.hi)}
      <i className={`bi bi-${active ? 'check-circle-fill' : 'circle'}`} aria-hidden="true" />
    </button>
  );
}

function StepDots({ n, i }) {
  return (
    <div className="abha-steps" role="img" aria-label={`${i + 1} / ${n}`}>
      {Array.from({ length: n }).map((_, k) => (
        <span key={k} className={`abha-step ${k === i ? 'on' : ''} ${k < i ? 'done' : ''}`} />
      ))}
    </div>
  );
}

// Language toggle used in ABHA headers
function LangToggle({ lang, onChange }) {
  return (
    <div className="abha-lang" role="group" aria-label="Language">
      <button type="button" aria-pressed={lang === 'en'} className={lang === 'en' ? 'on' : ''} onClick={() => onChange('en')}>EN</button>
      <button type="button" lang="hi" aria-pressed={lang === 'hi'} className={lang === 'hi' ? 'on' : ''} onClick={() => onChange('hi')}>हिं</button>
    </div>
  );
}

Object.assign(window, {
  AbhaProvider, useAbha, AbhaMark, AbhaWordmark, QrMock, AbhaCard, AbhaMiniCard,
  HiChip, StepDots, LangToggle, ABHA_TWEAK_DEFAULTS: TWEAK_DEFAULTS,
});

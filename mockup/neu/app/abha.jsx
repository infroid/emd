// abha.jsx — ABHA (Ayushman Bharat Health Account) foundation.
//   • AbhaProvider / useAbha  — one source of truth for the ABDM identity layer:
//       tweak settings (persisted), link state, and mutable consent artefacts.
//   • i18n: tr(en, hi) — the ABHA surfaces ship a live English ⇄ हिन्दी toggle.
//   • Shared parts: QrMock, AbhaCard, HiChip, LangToggle.
// Loaded after ui.jsx, before the ABHA screens.

const { useState: useAbhaState, useMemo: useAbhaMemo, useCallback: useAbhaCb } = React;

// ── Starting state of the demo account ─────────────────────────────────
const TWEAK_DEFAULTS = {
  "abhaLinked": true,
  "lang": "en",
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
          from: artefact.from || r.from, to: artefact.to || r.to,
          grantedOn: 'just now', expires: 'in ' + (artefact.expiry || r.expiry),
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
      if (c) setHistory(h => [{ id: 'h' + c.id, grantedTo: c.grantedTo, org: c.org, kind: c.kind, tone: c.tone, initials: c.initials, purpose: c.purpose, state: 'Stopped', on: 'just now' }, ...h]);
      return cs.filter(x => x.id !== id);
    });
  }, []);

  // A record you send to a doctor yourself is an active consent too, so it can be seen and stopped
  const share = useAbhaCb((d, { from, to, hiTypes, expiry }) => setConsents(cs => [{ id: 's' + Date.now(), grantedTo: d.name, org: d.hospital, kind: 'Doctor', tone: d.tone, initials: d.initials, purpose: 'Self Requested', hiTypes, from, to, grantedOn: 'just now', expires: 'in ' + expiry, accesses: 0 }, ...cs]), []);

  // An AI assistant reads with its own yes. It ends on its own page, or with "Stop all sharing"
  const ai = tweaks.ai !== false, stopAi = useAbhaCb(() => setTweak('ai', false), [setTweak]);

  const value = {
    ai, stopAi, share, tweaks, setTweak, lang, tr,
    linked, setLinked,
    identity: { ...seed.identity, ...tweaks.abhaId }, facilities: seed.facilities.filter(f => !(tweaks.unlinked || []).includes(f.id)), records: seed.records,
    requests, consents, history, approve, deny, revoke,
  };

  return (
    <AbhaCtx.Provider value={value}>
      {children}
    </AbhaCtx.Provider>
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
    <svg width={size} height={size} viewBox={`0 0 ${size} ${size}`} role="img" aria-label={React.useContext(Tongue) === 'hi' ? 'QR कोड' : 'QR code'} shapeRendering="crispEdges">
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
// The one violet slab in the app. Shown when the card is what you came for.
function AbhaCard({ identity, onClick, tr }) {
  const T = tr || ((x) => x), id = identity || window.DB.ABHA.identity;
  return (
    <Slab className="violet id-card" onClick={onClick} label={onClick ? `${id.name}, ABHA ${T('ending', 'के आखिरी अंक')} ${id.number.slice(-4)}, ${T('open your ABHA card', 'अपना ABHA कार्ड खोलें')}` : undefined}>
      <span className="m"><b>{id.name}</b><span className="code">{id.number}</span><span className="code muted">{id.address}</span></span>
      <span className="plate"><QrMock size={76} seed={id.address} logo={false} /></span>
    </Slab>
  );
}

// ── Small shared bits ─────────────────────────────────────────────────
function HiChip({ type, active, onClick, tr }) {
  const T = tr || ((x) => x), meta = (window.DB.HI_TYPES || {})[type] || { label: type };
  return onClick ? <MChip active={!!active} onClick={onClick}>{T(meta.label, meta.hi)}</MChip> : <span>{T(meta.label, meta.hi)}</span>;
}
// the kinds of record in one readable line
function hiWords(types, tr) { const T = tr || ((x) => x); return types.map(t => { const m = (window.DB.HI_TYPES || {})[t]; return m ? T(m.label, m.hi) : t; }).join(', '); }
// One key that shows the other language, in its own script
function LangToggle({ lang, onChange }) {
  const next = lang === 'hi' ? 'en' : 'hi';
  return <button type="button" className="key word" lang={next} aria-label={next === 'hi' ? 'हिन्दी में देखें' : 'Show in English'} onClick={() => onChange(next)}>{next === 'hi' ? 'हि' : 'EN'}</button>;
}

Object.assign(window, { AbhaProvider, useAbha, QrMock, AbhaCard, HiChip, hiWords, LangToggle });

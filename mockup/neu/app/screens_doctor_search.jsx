// screens_doctor_search.jsx — the Doctors tab reimagined as a comprehensive,
// filterable doctor search + a dedicated results page. Doctor detail fields
// (qualifications, alma mater, sub-specialities, fees, availability) mirror what
// a doctor self-fills into their EMD profile.

const { useState: useDsState, useEffect: useDsEffect, useMemo: useDsMemo } = React;

// ── Doctor enrichment ─────────────────────────────────────────────────
// Fills derived fields for any doctor (real curated ones already have them;
// generated ones get deterministic, sensible values) so the search + cards
// can rely on a complete shape.
const DS_COLLEGES = ['State MC, New Delhi', 'State MC, Vellore', 'State MC, Puducherry', 'State MC, Mumbai', "State MC, Bengaluru", 'City MC, New Delhi', 'City MC, Mumbai', 'State MC, Udupi', 'State MC, Hyderabad', 'State MC, Pune'];
function dsHash(s) { let h = 0; for (let i = 0; i < String(s).length; i++) h = (h * 31 + String(s).charCodeAt(i)) >>> 0; return h; }
function enrichDoc(d) {
  const h = dsHash(d.id || d.name);
  const expYr = d.expYr != null ? d.expYr : (parseInt(String(d.exp), 10) || 6);
  const ratingNum = parseFloat(d.rating) || 4.5;
  const distKm = d.distKm != null ? d.distKm : (parseFloat(String(d.distance)) || 3);
  const feeVideo = d.feeVideo != null ? d.feeVideo : (parseInt(String(d.price).replace(/[^\d]/g, ''), 10) || 400);
  const feeClinic = d.feeClinic != null ? d.feeClinic : feeVideo + 150;
  const degrees = d.degrees || (expYr >= 12 ? ['MBBS', 'MD', 'DM'] : expYr >= 7 ? ['MBBS', 'MD'] : ['MBBS']);
  const qual = d.qual || (degrees.includes('DM') ? `MBBS, MD, DM (${d.specKey || d.spec})` : degrees.includes('MD') ? `MBBS, MD (${d.specKey || d.spec})` : 'MBBS');
  const college = d.college || DS_COLLEGES[h % DS_COLLEGES.length];
  const gradYear = d.gradYear || (2026 - expYr - 6);
  const gender = d.gender || (h % 2 ? 'F' : 'M');
  const nextSlot = d.nextSlot || `${d.online ? 'Today' : 'Tomorrow'}, ${['10:00 AM', '2:15 PM', '4:30 PM', '6:00 PM'][h % 4]}`;
  // Credentials: curated doctors carry theirs from DB; generated ones get a
  // deterministic registration in the same '<council> <serial>' format — except
  // a deterministic few left unverified (no reg, no badge), so the absence of
  // Verified is a real, distinguishable state rather than a rendering gap.
  const verified = d.verified != null ? d.verified : h % 5 !== 2;
  const reg = d.reg || (verified ? `KMC 000${10 + (h % 90)}` : null);
  const regCouncil = reg ? (d.regCouncil || 'Karnataka Medical Council') : null;
  const regVerifiedOn = d.regVerifiedOn || (verified ? ['12 May 2026', '28 May 2026', '05 Jun 2026', '09 Jun 2026'][h % 4] : null);
  const city = d.city || 'Bengaluru';
  return { ...d, expYr, ratingNum, distKm, feeVideo, feeClinic, degrees, qual, college, gradYear, gender, nextSlot, reg, regCouncil, regVerifiedOn, city, specKey: d.specKey || d.spec, verified };
}

// A broad pool for the "all specialities" search — the curated five plus a
// deterministic spread across popular specialities.
function allDoctors() {
  const { docsForSpec } = window.DB;
  const specs = ['Cardiology', 'General medicine', 'Pediatrics', 'Endocrinology', 'Dermatology', 'Neurology', 'Orthopedics', 'Gastroenterology', 'ENT', 'Pulmonology', 'Psychiatry', 'Ophthalmology'];
  const seen = new Set(); const out = [];
  specs.forEach(s => docsForSpec(s).forEach(d => { if (!seen.has(d.name)) { seen.add(d.name); out.push(d); } }));
  return out;
}

// ── Filter model ──────────────────────────────────────────────────────
function emptyFilters(over) {
  return { q: '', spec: null, mode: 'any', online: false, sort: 'relevance', minExp: 0, minRating: 0, gender: 'any', langs: [], feeMax: 0, degrees: [], verifiedOnly: false, ...(over || {}) };
}
function baseList(f) {
  return (f.spec ? window.DB.docsForSpec(f.spec) : allDoctors()).map(enrichDoc);
}
function applyFilters(list, f) {
  let out = list;
  const q = (f.q || '').trim().toLowerCase();
  if (q) out = out.filter(d => `${d.name} ${d.spec} ${(d.subspec || []).join(' ')} ${d.college} ${d.hospital}`.toLowerCase().includes(q));
  if (f.mode !== 'any' && f.mode !== 'In person') out = out.filter(d => d.online);
  if (f.online) out = out.filter(d => d.online);
  if (f.minExp) out = out.filter(d => d.expYr >= f.minExp);
  if (f.minRating) out = out.filter(d => d.ratingNum >= f.minRating);
  if (f.gender !== 'any') out = out.filter(d => d.gender === f.gender);
  if (f.langs.length) out = out.filter(d => f.langs.some(l => (d.langs || '').includes(l)));
  if (f.feeMax) out = out.filter(d => d.feeVideo <= f.feeMax);
  if (f.degrees.length) out = out.filter(d => f.degrees.some(g => (d.degrees || []).includes(g)));
  if (f.verifiedOnly) out = out.filter(d => d.verified);
  const s = f.sort;
  if (s === 'top') out = [...out].sort((a, b) => b.ratingNum - a.ratingNum);
  else if (s === 'exp') out = [...out].sort((a, b) => b.expYr - a.expYr);
  else if (s === 'near') out = [...out].sort((a, b) => a.distKm - b.distKm);
  else if (s === 'feeLow') out = [...out].sort((a, b) => a.feeVideo - b.feeVideo);
  return out;
}
function countActive(f) {
  let n = 0;
  if (f.mode !== 'any') n++; if (f.online) n++; if (f.minExp) n++; if (f.minRating) n++;
  if (f.gender !== 'any') n++; if (f.langs.length) n++; if (f.feeMax) n++; if (f.degrees.length) n++; if (f.verifiedOnly) n++;
  return n;
}

// Rotating personalised suggestions — module-level so the landing's interval
// effect never depends on a freshly-built array.
const DS_SUGGESTIONS = [
  { spec: 'Endocrinology', img: 'assets/obj/dopamine.webp', tag: 'From your A1c', docs: 8 },
  { spec: 'Cardiology', img: 'assets/obj/heart.webp', tag: 'From your lipid panel', docs: 12 },
  { spec: 'Pulmonology', img: 'assets/obj/lungs.webp', tag: 'Asthma follow-up due', docs: 6 },
];

// ── Doctor result card ────────────────────────────────────────────────
// Collapsed = the booking decision only (who, how trusted, when + how, how
// much). Credentials live behind an in-card Details disclosure. The card is a
// plain container: only "View profile" and "Details" are clickable.
function DocResultCard({ d, onClick }) {
  const [open, setOpen] = useDsState(false);
  // useId keeps the disclosure id unique even when the landing preview and the
  // results list have the same doctor mounted at once.
  const detId = 'drdet' + React.useId();
  // Same values the card used to show inline — moved, never rewritten. Absent
  // fields are dropped rather than filled with placeholders.
  const rows = [
    ['Qualifications', d.qual],
    ['Experience', d.exp],
    ['Education', d.college],
    ['Facility', d.hospital && (d.distance ? `${d.hospital} · ${d.distance}` : d.hospital)],
  ].filter(r => r[1]);
  // Registration always gets a row: the number + what Verified means and when
  // it was checked, or an explicit not-verified statement — never silent.
  rows.push(['Registration', d.verified && d.reg
    ? <React.Fragment>{d.reg} · {d.regCouncil}<span className="dr-regnote"><I name="patch-check-fill" aria-hidden="true" />{window.DB.NMC_LINE} · last checked {d.regVerifiedOn}</span></React.Fragment>
    : <span className="dr-regnone">Not verified — no registration confirmed against the NMC doctor registry</span>]);
  const ok = d.verified && d.reg;
  return (
    <article className="dr-card dr-dense">
      <button type="button" className="dr-hit" style={{ borderRadius: 'inherit', outlineOffset: -3 }} onClick={onClick}
        aria-label={`${d.name}, ${d.spec}, ${d.qual}. Rating ${d.rating}. ${ok ? 'Registration ' + d.reg + ' verified' : 'Registration not verified'}. Next ${d.nextSlot}, ${d.online ? 'online' : 'in clinic'}. Fee ₹${d.feeVideo}`}>
        <Avatar tone={d.tone} size={46} radius={14}>{d.initials}</Avatar>
        <span className="dr-id">
          <span className="dr-name">{d.name}</span>
          <span className="dr-spec">{d.spec} · {(d.degrees || []).join(', ')}</span>
          <span className="dr-meta">
            <span><I name="star-fill" style={{ color: 'var(--warn-fg)' }} />{d.rating}</span>
            {ok ? <span className="ok"><I name="patch-check-fill" />{d.reg}</span> : <span className="off"><I name="hourglass-split" />Pending</span>}
            <span><I name={d.online ? 'camera-video-fill' : 'hospital-fill'} />{d.nextSlot.replace('Today, ', '').replace('Tomorrow, ', 'Tmrw ')}</span>
          </span>
        </span>
        <span className="dr-fee2"><span className="gl-num">₹{d.feeVideo}</span><em>{d.nextSlot.startsWith('Today') ? 'today' : 'tmrw'}</em></span>
      </button>
    </article>
  );
}

// ── Shared filter controls (used inline on the search tab) ────────────
function FilterBlock({ f, setF, showSpec }) {
  const set = (k, v) => setF({ ...f, [k]: v });
  const toggleIn = (k, v) => { const arr = f[k]; set(k, arr.includes(v) ? arr.filter(x => x !== v) : [...arr, v]); };
  const LANGS = [['EN', 'English'], ['HI', 'हिन्दी'], ['KN', 'ಕನ್ನಡ'], ['TA', 'தமிழ்'], ['TE', 'తెలుగు'], ['GU', 'ગુજરાતી']];
  const specOpts = showSpec ? (() => {
    const list = window.DB.SPECIALTIES.slice(0, 8).map(s => s.label);
    if (f.spec && !list.includes(f.spec)) list.unshift(f.spec);
    return list;
  })() : null;
  return (
    <React.Fragment>
      {specOpts && (
        <React.Fragment>
          <SectionLabel>Speciality</SectionLabel>
          <div className="dsf-wrap">
            <MChip active={!f.spec} onClick={() => set('spec', null)}>All</MChip>
            {specOpts.map(s => <MChip key={s} active={f.spec === s} onClick={() => set('spec', s)}>{s}</MChip>)}
          </div>
          <div style={{ height: 16 }} />
        </React.Fragment>
      )}
      <SectionLabel>Sort by</SectionLabel>
      <div className="chip-scroll">
        {[['relevance', 'Best match'], ['top', 'Top rated'], ['exp', 'Most experienced'], ['near', 'Nearest'], ['feeLow', 'Lowest fee']].map(([k, l]) =>
          <MChip key={k} active={f.sort === k} onClick={() => set('sort', k)}>{l}</MChip>)}
      </div>

      <div style={{ height: 16 }} />
      <SectionLabel>Consultation mode</SectionLabel>
      <MSeg options={[{ value: 'any', label: 'Any' }, { value: 'Video', label: 'Video' }, { value: 'In person', label: 'In person' }, { value: 'Voice', label: 'Voice' }]} value={f.mode} onChange={(v) => set('mode', v)} />

      <div style={{ height: 16 }} />
      <div className="ds-row">
        <div><p className="ds-lbl">Available now</p><p className="ds-hint">Doctors online for an instant consult</p></div>
        <MSwitch label="Available now" on={f.online} onChange={(v) => set('online', v)} />
      </div>
      <div className="ds-row">
        <div><p className="ds-lbl">Verified only</p><p className="ds-hint">Registration checked against the NMC doctor registry</p></div>
        <MSwitch label="Verified only" on={f.verifiedOnly} onChange={(v) => set('verifiedOnly', v)} />
      </div>

      <div style={{ height: 16 }} />
      <div className="ds-slabel"><SectionLabel>Experience</SectionLabel><span className="ds-val">{f.minExp ? `${f.minExp}+ yrs` : 'Any'}</span></div>
      <input className="ds-slider" type="range" aria-label="Minimum experience in years" min="0" max="20" step="1" value={f.minExp} onChange={(e) => set('minExp', +e.target.value)} />

      <div style={{ height: 16 }} />
      <SectionLabel>Minimum rating</SectionLabel>
      <div className="chip-scroll">
        {[[0, 'Any'], [4, '4.0+'], [4.5, '4.5+'], [4.8, '4.8+']].map(([v, l]) =>
          <MChip key={l} active={f.minRating === v} icon={v ? 'star-fill' : undefined} onClick={() => set('minRating', v)}>{l}</MChip>)}
      </div>

      <div style={{ height: 16 }} />
      <div className="ds-slabel"><SectionLabel>Consultation fee</SectionLabel><span className="ds-val">{f.feeMax ? `≤ ₹${f.feeMax}` : 'Any'}</span></div>
      <input className="ds-slider" type="range" aria-label="Maximum consultation fee in rupees" min="0" max="1500" step="50" value={f.feeMax} onChange={(e) => set('feeMax', +e.target.value)} />

      <div style={{ height: 16 }} />
      <SectionLabel>Qualification</SectionLabel>
      <div className="chip-scroll">
        {['MD', 'MS', 'DM', 'DNB', 'MCh'].map(g => <MChip key={g} active={f.degrees.includes(g)} onClick={() => toggleIn('degrees', g)}>{g}</MChip>)}
      </div>

      <div style={{ height: 16 }} />
      <SectionLabel>Gender</SectionLabel>
      <MSeg options={[{ value: 'any', label: 'Any' }, { value: 'F', label: 'Female' }, { value: 'M', label: 'Male' }]} value={f.gender} onChange={(v) => set('gender', v)} />

      <div style={{ height: 16 }} />
      <SectionLabel>Language</SectionLabel>
      <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
        {LANGS.map(([code, label]) => <MChip key={code} active={f.langs.includes(code)} onClick={() => toggleIn('langs', code)}>{label}</MChip>)}
      </div>
    </React.Fragment>
  );
}

// ── Filter + sort sheet (doctors landing) ─────────────────────────────
// Sheet edits a DRAFT copy: Apply commits, everything else discards.
function DocFilterSheet({ applied, onApply, onClose }) {
  // Draft is seeded once, on open (this component only mounts while the sheet is
  // open). Nothing here writes back to the committed filters during render.
  const [draft, setDraft] = useDsState(() => ({ ...applied }));
  const n = useDsMemo(() => applyFilters(baseList(draft), draft).length, [draft]);
  const active = countActive(draft) + (draft.spec ? 1 : 0);
  return (
    <BottomSheet title="Filters & sort" sub={active ? `${active} filter${active === 1 ? '' : 's'} selected` : 'No filters selected'} onClose={onClose}>
      <button className="dsf-close" onClick={onClose} aria-label="Close filters"><I name="x-lg" /></button>
      <div className="dsf-body"><FilterBlock f={draft} setF={setDraft} showSpec /></div>
      <div className="dsf-foot">
        <div className="dsf-foot-row">
          <button className="dsf-ghost" onClick={() => setDraft(emptyFilters({ q: draft.q }))}>Clear all</button>
          <button className="dsf-ghost" onClick={onClose}>Cancel</button>
        </div>
        <MButton variant="primary" block onClick={() => onApply(draft)}>Show {n} doctor{n === 1 ? '' : 's'}</MButton>
      </div>
    </BottomSheet>
  );
}

// ── Search tab — the comprehensive search builder ─────────────────────
function ScreenDoctors({ nav }) {
  const { SPECIALTIES } = window.DB;
  const P = usePatient();
  const [f, setF] = useDsState(() => emptyFilters());
  const [sheet, setSheet] = useDsState(false);
  const filtersBtn = React.useRef(null);
  const shownSpecs = useDsMemo(() => SPECIALTIES.slice(0, 5), [SPECIALTIES]);
  const closeSheet = React.useCallback(() => {
    setSheet(false);
    // Two frames: the first lets React commit the unmount (which can move focus
    // to <body>) and the sheet drop its inert lock; the second returns focus.
    // A short fallback covers the case where focus lands on <body> afterwards.
    const back = () => {
      const el = filtersBtn.current;
      if (el && el.isConnected) el.focus();
    };
    requestAnimationFrame(() => requestAnimationFrame(back));
    setTimeout(() => { if (document.activeElement === document.body) back(); }, 120);
  }, []);

  const suggestions = DS_SUGGESTIONS;
  const [recIdx, setRecIdx] = useDsState(0);
  const [recFade, setRecFade] = useDsState(false);
  useDsEffect(() => {
    let inner = null;
    const t = setInterval(() => {
      setRecFade(true);
      inner = setTimeout(() => { setRecIdx(i => (i + 1) % DS_SUGGESTIONS.length); setRecFade(false); }, 260);
    }, 5000);
    return () => { clearInterval(t); if (inner) clearTimeout(inner); };
  }, []);
  const rec = suggestions[recIdx];

  const results = useDsMemo(() => applyFilters(baseList(f), f), [f]);
  const go = (over) => nav.push('docResults', { filters: emptyFilters({ ...f, ...(over || {}) }) });
  const activeCount = countActive(f) + (f.spec ? 1 : 0);
  const preview = results.slice(0, 3);

  return (
    <React.Fragment>
      <MLargeHead greeting="Consult" title="Find a doctor" trailing={<MIconBtn icon="calendar-check" obj="assets/obj/calendar.webp" ariaLabel="Appointments" onClick={() => nav.push('appointments')} />} />
      <div className="scroll lh">
        <PatientChip nav={nav} style={{ marginBottom: 12 }} />
        {/* Recommended — compact strip, one at a time, auto-rotating */}
        {P.isSelf ? (
        <button className="dsl-rec tap" onClick={() => go({ spec: rec.spec })}>
          <span className="dsl-rec-ico"><img src={rec.img} alt="" /></span>
          <span className="dsl-rec-txt" style={{ opacity: recFade ? 0 : 1, transition: 'opacity .26s ease' }}>
            <span className="dsl-rec-eyebrow">Recommended · {rec.tag}</span>
            <span className="dsl-rec-spec">{rec.spec}</span>
            <span className="dsl-rec-sub">{rec.docs} specialists available now</span>
          </span>
          <span className="dsl-rec-dots">{suggestions.map((_, i) => <span key={i} className={i === recIdx ? 'on' : ''} />)}</span>
          <I name="chevron-right" className="dsl-rec-cv" />
        </button>
        ) : (
          <PatientUnavailable title={`Suggestions for ${P.active.first} aren't in this demo`} icon="lightbulb">
            Personalised specialities are drawn from a patient's own labs, and {P.active.first}'s aren't in this prototype. Search and booking below still work for {P.active.first}.
          </PatientUnavailable>
        )}

        <div style={{ height: 16 }} />
        <div className="m-search" onClick={() => nav.push('search', { scope: 'doctor' })} style={{ cursor: 'text' }}>
          <I name="search" />
          <input placeholder="Doctor, condition or speciality" aria-label="Search doctors, conditions or specialities" value={f.q} onChange={(e) => setF({ ...f, q: e.target.value })} onKeyDown={(e) => e.key === 'Enter' && go()} onClick={(e) => e.stopPropagation()} />
          <I name="mic-fill" />
        </div>

        <div style={{ height: 14 }} />
        <SectionLabel action={`All ${SPECIALTIES.length}`} onAction={() => nav.push('specialties')}>Speciality</SectionLabel>
        <div className="chip-scroll dsl-specs">
          <MChip active={!f.spec} onClick={() => setF({ ...f, spec: null })}>All</MChip>
          {shownSpecs.map(s => <MChip key={s.label} active={f.spec === s.label} onClick={() => setF({ ...f, spec: s.label })}>{s.label}</MChip>)}
        </div>

        <div className="dsl-bar">
          <span className="dsl-count">{results.length} doctor{results.length === 1 ? '' : 's'}</span>
          <button ref={filtersBtn} className="dsl-filters" onClick={() => setSheet(true)} aria-haspopup="dialog" aria-expanded={sheet}>
            <I name="sliders2" />Filters{activeCount ? ` (${activeCount})` : ''}
          </button>
        </div>

        <div className="row-gap">
          {preview.map(d => <DocResultCard key={d.id} d={d} onClick={() => nav.push('docProfile', { id: d.id, gen: d.id && d.id.startsWith('gen-') ? d : null })} />)}
          {results.length === 0 && (
            <div className="ds-empty">
              <img src="assets/obj/doctor.webp" alt="" />
              <p className="t-title">No doctors match</p>
              <p className="t-sub">Nothing fits these filters. Clear them to see doctors again.</p>
              <MButton variant="secondary" icon="arrow-counterclockwise" onClick={() => setF(emptyFilters({ q: f.q }))}>Clear filters</MButton>
            </div>
          )}
        </div>
        {results.length > preview.length && (
          <button className="dsl-more" onClick={() => go()}>See all {results.length} doctors<I name="arrow-right" /></button>
        )}
        <div style={{ height: 24 }} />
      </div>

      {sheet && <DocFilterSheet applied={f} onApply={(d) => { setF(d); closeSheet(); }} onClose={closeSheet} />}
    </React.Fragment>
  );
}

// ── Results page — the separate, dedicated list ───────────────────────
function ScreenDocResults({ nav, params }) {
  const [f, setF] = useDsState(() => emptyFilters(params && params.filters));
  const [sheet, setSheet] = useDsState(false);
  const results = useDsMemo(() => applyFilters(baseList(f), f), [f]);
  // Simulated fetch: filters and query always survive a failure or reconnect.
  const online = useOnline();
  const [phase, setPhase] = useDsState('loading'); // loading | ready | cached | error
  const [tryN, setTryN] = useDsState(0);
  const haveCache = React.useRef(false);
  useDsEffect(() => {
    setPhase('loading');
    const t = setTimeout(() => {
      if (!window.NetSim.offline) { haveCache.current = true; setPhase('ready'); }
      else setPhase(haveCache.current ? 'cached' : 'error');
    }, window.NetSim.offline ? 450 : 650);
    return () => clearTimeout(t);
  }, [f, tryN, online]);

  const chips = [];
  if (f.spec) chips.push(['spec', f.spec]);
  if (f.online) chips.push(['online', 'Available now']);
  if (f.mode !== 'any') chips.push(['mode', f.mode]);
  if (f.minRating) chips.push(['minRating', `${f.minRating}+ rating`]);
  if (f.minExp) chips.push(['minExp', `${f.minExp}+ yrs`]);
  if (f.gender !== 'any') chips.push(['gender', f.gender === 'F' ? 'Female' : 'Male']);
  if (f.feeMax) chips.push(['feeMax', `≤ ₹${f.feeMax}`]);
  f.degrees.forEach(g => chips.push(['deg:' + g, g]));
  f.langs.forEach(l => chips.push(['lang:' + l, l]));
  if (f.verifiedOnly) chips.push(['verifiedOnly', 'Verified']);
  const clearChip = (key) => {
    const n = { ...f };
    if (key === 'spec') n.spec = null; else if (key === 'online') n.online = false;
    else if (key === 'mode') n.mode = 'any'; else if (key === 'minRating') n.minRating = 0;
    else if (key === 'minExp') n.minExp = 0; else if (key === 'gender') n.gender = 'any';
    else if (key === 'feeMax') n.feeMax = 0; else if (key === 'verifiedOnly') n.verifiedOnly = false;
    else if (key.startsWith('deg:')) n.degrees = f.degrees.filter(x => x !== key.slice(4));
    else if (key.startsWith('lang:')) n.langs = f.langs.filter(x => x !== key.slice(5));
    setF(n);
  };
  const sorts = { relevance: 'Best match', top: 'Top rated', exp: 'Most experienced', near: 'Nearest', feeLow: 'Lowest fee' };

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />}
        title={f.spec || 'All doctors'}
        trailing={<MIconBtn icon="sliders2" onClick={() => setSheet(true)} ariaLabel="Filters" />} />
      <div className="scroll">
        <div className="ds-results-bar">
          <span className="ds-count">{phase === 'ready' || phase === 'cached' ? `${results.length} doctor${results.length === 1 ? '' : 's'}` : ''}</span>
          <button className="ds-sortbtn" onClick={() => setSheet(true)}><I name="arrow-down-up" />{sorts[f.sort]}</button>
        </div>

        {chips.length > 0 && (
          <div className="ds-chiprow">
            {chips.map(([key, label]) =>
              <button key={key} className="ds-fchip" aria-label={`Remove filter: ${label}`} onClick={() => clearChip(key)}>{label}<I name="x" /></button>)}
          </div>
        )}

        {phase === 'loading' && <div style={{ marginTop: 12 }}><StateLoading label={`Finding ${f.spec ? f.spec.toLowerCase() + ' ' : ''}doctors…`} rows={3} onCancel={() => nav.pop()} cancelLabel="Back" /></div>}
        {phase === 'error' && <div style={{ marginTop: 12 }}><StateError icon="cloud-slash-fill" title="Couldn't load doctors"
          onRetry={() => setTryN(n => n + 1)} onBack={() => nav.pop()}>
          You're offline, so the list couldn't load. Your filters are kept exactly as you set them — retry once the connection returns.</StateError></div>}
        {phase === 'cached' && <div style={{ marginTop: 12 }}><OfflineBar updated="9:41 AM" onRetry={() => setTryN(n => n + 1)}>These are your last loaded results; booking waits for a connection.</OfflineBar></div>}
        {(phase === 'ready' || phase === 'cached') && (
        <div className="row-gap" style={{ marginTop: 12 }}>
          {results.map(d => <DocResultCard key={d.id} d={d} onClick={() => nav.push('docProfile', { id: d.id, gen: d.id && d.id.startsWith('gen-') ? d : null })} />)}
          {results.length === 0 && (
            <StateEmpty img="assets/obj/doctor.webp" title="No doctors match"
              actionLabel="Reset filters" actionIcon="arrow-counterclockwise" onAction={() => setF(emptyFilters({ spec: f.spec }))}>
              Try widening your filters — lower the rating, fee or experience.
            </StateEmpty>
          )}
        </div>
        )}
      </div>

      {sheet && (
        <BottomSheet title="Refine & sort" sub={`${results.length} matching doctors`} onClose={() => setSheet(false)}>
          <div className="ds-sheet-body">
            <FilterBlock f={f} setF={setF} />
          </div>
          <div style={{ display: 'flex', gap: 8, marginTop: 14 }}>
            <MButton variant="secondary" block icon="arrow-counterclockwise" onClick={() => setF(emptyFilters({ spec: f.spec }))}>Clear</MButton>
            <MButton variant="primary" block onClick={() => setSheet(false)}>Show {results.length}</MButton>
          </div>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenDoctors, ScreenDocResults, DocResultCard, enrichDoc });

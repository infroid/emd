// screens_doctor_search.jsx: the Doctors tab, the results page and its filters.
// The fields of a doctor mirror what they fill into their own EaseMyDisease profile.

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
  const nextSlot = d.nextSlot || `${d.online ? 'Today' : 'Tomorrow'}, ${['2:15 PM', '3:40 PM', '4:30 PM', '6:00 PM'][h % 4]}`;
  // Credentials: curated doctors carry theirs from DB; generated ones get a
  // deterministic registration in the same '<council> <serial>' format — except
  // a deterministic few left unverified (no reg, no badge), so the absence of
  // Verified is a real, distinguishable state rather than a rendering gap.
  const verified = d.verified != null ? d.verified : h % 5 !== 2;
  const reg = d.reg || (verified ? `KMC 000${10 + (h % 90)}` : null);
  const regCouncil = reg ? (d.regCouncil || 'Karnataka Medical Council') : null;
  const regVerifiedOn = d.regVerifiedOn || (verified ? ['12 May 2026', '28 May 2026', '5 Jun 2026', '9 Jun 2026'][h % 4] : null);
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
// What a visit costs, by its type. The list, the filter and the booking all ask here
const visitFee = (d, mode) => ({ Voice: Math.max(199, d.feeVideo - 100), 'In person': d.feeClinic, Chat: 199 }[mode] || d.feeVideo);
function applyFilters(list, f) {
  let out = list;
  const q = (f.q || '').trim().toLowerCase();
  if (q) out = out.filter(d => `${d.name} ${d.spec} ${(d.subspec || []).join(' ')} ${d.college} ${d.hospital}`.toLowerCase().includes(q));
  if (f.mode !== 'any' && f.mode !== 'In person') out = out.filter(d => d.online);
  if (f.online) out = out.filter(d => d.online && isReal(d));
  if (f.minExp) out = out.filter(d => d.expYr >= f.minExp);
  if (f.minRating) out = out.filter(d => d.ratingNum >= f.minRating);
  if (f.gender !== 'any') out = out.filter(d => d.gender === f.gender);
  if (f.langs.length) out = out.filter(d => f.langs.some(l => (d.langs || '').includes(l)));
  if (f.feeMax) out = out.filter(d => visitFee(d, f.mode) <= f.feeMax);
  if (f.degrees.length) out = out.filter(d => f.degrees.some(g => (d.degrees || []).includes(g)));
  if (f.verifiedOnly) out = out.filter(d => d.verified);
  const s = f.sort;
  if (s === 'top') out = [...out].sort((a, b) => b.ratingNum - a.ratingNum);
  else if (s === 'exp') out = [...out].sort((a, b) => b.expYr - a.expYr);
  else if (s === 'near') out = [...out].sort((a, b) => a.distKm - b.distKm);
  else if (s === 'feeLow') out = [...out].sort((a, b) => visitFee(a, f.mode) - visitFee(b, f.mode));
  return out;
}
function countActive(f) {
  let n = 0;
  if (f.mode !== 'any') n++; if (f.online) n++; if (f.minExp) n++; if (f.minRating) n++;
  if (f.gender !== 'any') n++; if (f.langs.length) n++; if (f.feeMax) n++; if (f.degrees.length) n++; if (f.verifiedOnly) n++;
  return n;
}

// Where to look first, taken from the person's own records
const DS_SUGGESTIONS = [
  { spec: 'Endocrinology', icon: 'droplet', tag: 'Your A1c is due' },
  { spec: 'Pulmonology', icon: 'lungs', tag: 'Asthma follow-up is due' },
];
const SHORT_SPEC = { Cardiology: 'Heart', 'General medicine': 'General', Pediatrics: 'Kids', Endocrinology: 'Diabetes', Dermatology: 'Skin', Neurology: 'Brain', Orthopedics: 'Bones', Gastroenterology: 'Stomach', Pulmonology: 'Lungs', Psychiatry: 'Mind', Ophthalmology: 'Eyes', Dentistry: 'Teeth' };
const isReal = (d) => d.verified && d.reg;
// Minutes from midnight today, so 'Tomorrow, 9:00 AM' comes after 'Today, 6:00 PM'
const slotAt = (d) => { const [, h, m, pm] = d.nextSlot.match(/(\d+):(\d+) (AM|PM)/) || [0, 0, 0, '']; return (/^today/i.test(d.nextSlot) ? 0 : 1440) + (h % 12 + (pm === 'PM' ? 12 : 0)) * 60 + +m; };
const openDoc = (nav, d, mode) => nav.push('docProfile', { id: d.id, gen: String(d.id).startsWith('gen-') ? d : null, mode: mode === 'any' ? undefined : mode });

// One doctor in a list: who, when, how much. Everything else is on their page
// A sorted list shows what it is sorted by
function DocRow({ d, nav, spec, mode, sort }) {
  const by = { top: `Rated ${d.rating}`, near: `${d.distKm} km away`, exp: `${d.expYr} years of practice` }[sort], what = spec && (SHORT_SPEC[d.specKey] || d.specKey);
  const when = d.nextSlot.replace(',', '').replace('Tomorrow', 'Sat').replace(/ /g, '\u00a0');   // the demo's today is Friday
  return <MRow lead={<Avatar>{d.initials}</Avatar>} title={d.name} sub={!isReal(d) ? 'Not verified yet' : what && by ? `${what}, ${by.replace('Rated', 'rated')}` : what || by ? `${what || by}, ${when.replace('Today', 'today')}` : when} tone={isReal(d) ? '' : 'warn'} value={`₹${visitFee(d, mode)}`} onClick={() => openDoc(nav, d, mode)} />;
}

const SORTS = [['relevance', 'Best match'], ['near', 'Nearest'], ['feeLow', 'Lowest fee'], ['top', 'Top rated'], ['exp', 'Most experience']];
const opts = (pairs) => pairs.map(([value, label]) => ({ value, label }));

// Filters edit a draft: the button applies it, closing throws it away
function DocFilterSheet({ applied, onApply, onClose }) {
  const [f, setF] = useDsState(() => ({ ...applied }));
  const n = useDsMemo(() => applyFilters(baseList(f), f).length, [f]), folded = (x) => [x.minExp, x.minRating, x.gender !== 'any', x.degrees.length, x.langs.length].filter(Boolean).length, [unfold] = useDsState(folded(applied) > 0);
  const set = (k, v) => setF({ ...f, [k]: v }), flip = (k) => (v) => set(k, f[k].includes(v) ? f[k].filter(x => x !== v) : [...f[k], v]);
  const slide = (label, k, max, step, words) => <label className="slide"><span className="spread"><b>{label}</b><span className="muted">{words}</span></span><input className="slider" type="range" min={k === 'feeMax' ? 200 : 0} max={max} step={step} value={k === 'feeMax' ? f[k] || max : f[k]} onChange={e => set(k, k === 'feeMax' && +e.target.value === max ? 0 : +e.target.value)} /></label>;   // the fee knob rests at the far end, where any fee is fine
  return (
    <BottomSheet title="Filters" onClose={onClose} foot={<div className="btns"><MButton variant="quiet" onClick={() => setF(emptyFilters({ q: f.q, spec: f.spec }))}>Clear</MButton><MButton onClick={() => onApply(f)}>Show {n}</MButton></div>}>
      <div className="stack l">
        <MSeg label="Visit type" options={opts([['any', 'Any'], ['Video', 'Video'], ['In person', 'In person'], ['Voice', 'Voice']])} value={f.mode} onChange={v => set('mode', v)} />
        <div><SectionLabel>Sort by</SectionLabel><Pills label="Sort by" options={opts(SORTS)} value={f.sort} onChange={v => set('sort', v)} /></div>
        {slide('Fee', 'feeMax', 1500, 50, f.feeMax ? `Up to ₹${f.feeMax}` : 'Any')}
        <div>
          <MRow title="Free today" end={<MSwitch label="Free today" on={f.online} onChange={v => set('online', v)} />} />
          <MRow title="Verified only" sub="Registration checked with the NMC" end={<MSwitch label="Verified only" on={f.verifiedOnly} onChange={v => set('verifiedOnly', v)} />} />
        </div>
        <MDisclosure label={folded(f) ? `More filters, ${folded(f)} on` : 'More filters'} open={unfold}>
          <div className="stack l">
            {slide('Experience', 'minExp', 20, 1, f.minExp ? `${f.minExp} years or more` : 'Any')}
            <div><SectionLabel>Rating</SectionLabel><MSeg label="Rating" options={opts([[0, 'Any'], [4, '4+'], [4.5, '4.5+'], [4.8, '4.8+']])} value={f.minRating} onChange={v => set('minRating', v)} /></div>
            <MSeg label="Gender" options={opts([['any', 'Anyone'], ['F', 'Women'], ['M', 'Men']])} value={f.gender} onChange={v => set('gender', v)} />
            <div><SectionLabel>Qualification</SectionLabel><Pills label="Qualification" options={['MD', 'MS', 'DM', 'DNB', 'MCh']} value={f.degrees} onChange={flip('degrees')} /></div>
            <div><SectionLabel>Language</SectionLabel><Pills label="Language" options={opts([['EN', 'English'], ['HI', 'हिन्दी'], ['KN', 'ಕನ್ನಡ'], ['TA', 'தமிழ்'], ['TE', 'తెలుగు'], ['GU', 'ગુજરાતી']])} value={f.langs} onChange={flip('langs')} /></div>
          </div>
        </MDisclosure>
      </div>
    </BottomSheet>
  );
}

// ── Doctors tab ───────────────────────────────────────────────────────
function ScreenDoctors({ nav }) {
  const { SPECIALTIES } = window.DB, all = useDsMemo(() => baseList(emptyFilters()), []);
  const soon = all.filter(isReal).sort((a, b) => slotAt(a) - slotAt(b)).filter((d, i, l) => l.findIndex(x => x.specKey === d.specKey) === i).slice(0, 3);
  const spec = (s) => nav.push('docResults', { filters: emptyFilters({ spec: s }) });
  return (
    <>
      <MLargeHead title="Find a doctor" trailing={<MIconBtn icon="calendar4" ariaLabel="Your appointments" onClick={() => nav.push('appointments')} />} />
      <div className="scroll">
        <MSearch placeholder="Doctor, condition or speciality" onOpen={() => nav.push('search', { scope: 'doctor' })} />
        <div className="gap-l" />
        <Keys items={[
          { icon: 'heart-pulse', label: 'Heart', onClick: () => spec('Cardiology') },
          { icon: 'tooth', label: 'Dental', onClick: () => spec('Dentistry') },
          { icon: 'eye', label: 'Eyes', onClick: () => spec('Ophthalmology') },
          { icon: 'grid', label: 'All', onClick: () => nav.push('specialties') },
        ]} />
        <SectionLabel action={`All ${all.length}`} onAction={() => nav.push('docResults', { filters: emptyFilters() })}>Free soonest</SectionLabel>
        <Slab>{soon.map(d => <DocRow key={d.id} d={d} nav={nav} spec />)}</Slab>
        <SectionLabel>From your records</SectionLabel>
        <Slab>{DS_SUGGESTIONS.map(s => <MRow key={s.spec} icon={s.icon} title={s.tag} sub={s.spec} onClick={() => spec(s.spec)} />)}</Slab>
      </div>
    </>
  );
}

// ── Results ───────────────────────────────────────────────────────────
function ScreenDocResults({ nav, params }) {
  const [f, setF] = useDsState(() => emptyFilters(params && params.filters)), [sheet, setSheet] = useDsState(false);
  const results = useDsMemo(() => applyFilters(baseList(f), f), [f]), online = useOnline();
  // Simulated fetch: filters always survive a failure or a reconnect.
  const [phase, setPhase] = useDsState('loading'), [tryN, setTryN] = useDsState(0), had = React.useRef(false), key = React.useRef(null);   // loading | ready | cached | error
  useDsEffect(() => {
    setPhase('loading');
    const t = setTimeout(() => {
      if (!window.NetSim.offline) { had.current = true; setPhase('ready'); } else setPhase(had.current ? 'cached' : 'error');
    }, window.NetSim.offline ? 450 : 650);
    return () => clearTimeout(t);
  }, [f, tryN, online]);
  const close = () => { setSheet(false); requestAnimationFrame(() => key.current && key.current.focus({ preventScroll: true })); };
  const n = countActive(f), shown = phase === 'ready' || phase === 'cached';
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={SHORT_SPEC[f.spec] || f.spec || 'All doctors'} sub={shown ? `${SHORT_SPEC[f.spec] ? `${f.spec}, ` : ''}${results.length} found${n ? `, ${n} ${n === 1 ? 'filter' : 'filters'}` : ''}` : undefined}
        trailing={<MIconBtn innerRef={key} icon="sliders2" dot={n > 0 && 'filters'} onClick={() => setSheet(true)} ariaLabel={n ? `Filters, ${n} on` : 'Filters'} />} />
      <div className="scroll">
        {phase === 'loading' && <StateLoading label="Finding doctors…" rows={5} onCancel={() => nav.pop()} cancelLabel="Back" />}
        {phase === 'error' && <StateError icon="cloud-slash" title="You are offline" onRetry={() => setTryN(x => x + 1)}>The list could not load. Your filters are kept.</StateError>}
        {phase === 'cached' && <OfflineBar onRetry={() => setTryN(x => x + 1)}>These are your last results</OfflineBar>}
        {shown && (results.length ? <Slab>{results.map(d => <DocRow key={d.id} d={d} nav={nav} spec={!f.spec} mode={f.mode} sort={f.sort} />)}</Slab>
          : <StateEmpty icon="search" title="No one matches" actionLabel="Clear filters" onAction={() => setF(emptyFilters({ spec: f.spec }))}>Try a higher fee or fewer filters.</StateEmpty>)}
      </div>
      {sheet && <DocFilterSheet applied={f} onApply={(d) => { setF(d); close(); }} onClose={close} />}
    </>
  );
}

Object.assign(window, { ScreenDoctors, ScreenDocResults, DocRow, DocFilterSheet, emptyFilters, enrichDoc, allDoctors, visitFee });

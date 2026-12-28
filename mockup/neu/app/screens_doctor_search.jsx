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
  { spec: 'Endocrinology', pic: 'glucose', tag: 'HbA1c is due' },
  { spec: 'Pulmonology', pic: 'lungs', tag: 'Asthma follow-up due' },
];
// The everyday word under a picture. SPEC_WORDS says it in full, for the spoken name and the search
const SHORT_SPEC = {
  'General medicine': 'General', Dentistry: 'Teeth', Dermatology: 'Skin', Pediatrics: 'Children', Cardiology: 'Heart', Orthopedics: 'Bones', ENT: 'Ear, nose, throat', Ophthalmology: 'Eyes', Psychiatry: 'Mind',
  Gastroenterology: 'Stomach', Pulmonology: 'Lungs', Neurology: 'Brain', Endocrinology: 'Diabetes', Nutrition: 'Diet', Physiotherapy: 'Muscles', 'General surgery': 'Operations', Nephrology: 'Kidneys',
  Rheumatology: 'Arthritis', Hepatology: 'Liver', Oncology: 'Cancer', Hematology: 'Blood', Immunology: 'Immunity', Radiology: 'Scans', Pathology: 'Lab tests', Anaesthesiology: 'Anaesthesia', Vascular: 'Blood vessels',
  Neurosurgery: 'Brain surgery', 'Speech therapy': 'Speech', Geriatrics: 'Older people',
};
const specPic = (label) => (window.DB.SPECIALTIES.find(s => s.label === label) || {}).obj || 'doctor';
const isReal = (d) => d.verified && d.reg;
// Minutes from midnight today, so 'Tomorrow, 9:00 AM' comes after 'Today, 6:00 PM'
const slotAt = (d) => { const [, h, m, pm] = d.nextSlot.match(/(\d+):(\d+) (AM|PM)/) || [0, 0, 0, '']; return (/^today/i.test(d.nextSlot) ? 0 : 1440) + (h % 12 + (pm === 'PM' ? 12 : 0)) * 60 + +m; };
const openDoc = (nav, d, mode) => nav.push('docProfile', { id: d.id, gen: String(d.id).startsWith('gen-') ? d : null, mode: mode === 'any' ? undefined : mode });

const slotWords = (d) => d.nextSlot.replace(',', '').replace('Tomorrow', 'Sat').replace(/ (?=[AP]M)/, '\u00a0');   // the demo's today is Friday
// One doctor in a list: the face, when, what for, how much. Everything else is on their page.
// A sorted list shows what it is sorted by in the place of the time
function DocRow({ d, nav, spec, mode, sort }) {
  const by = { top: `Rated ${d.rating}`, near: `${d.distKm} km away`, exp: `${d.expYr} years` }[sort], what = spec && (SHORT_SPEC[d.specKey] || d.specKey), ok = isReal(d);
  return <MRow lead={<Avatar large name={d.name}>{d.initials}</Avatar>} title={d.name} tone={ok ? '' : 'warn'} onClick={() => openDoc(nav, d, mode)}
    sub={ok ? <><b className="strong">{by || slotWords(d)}</b><br />{`${what ? `${what}, ` : ''}₹${visitFee(d, mode)}`}</> : <>Not verified yet{what && <><br /><span className="muted">{what}</span></>}</>} />;
}

const SORTS = [['relevance', 'Best match'], ['near', 'Nearest'], ['feeLow', 'Low fee'], ['top', 'Top rated'], ['exp', 'Experience']];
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
        <Keys items={[['any', 'stethoscope', 'Any'], ['Video', 'video', 'Video'], ['In person', 'hospital', 'In person'], ['Voice', 'phone', 'Voice']].map(([v, obj, label]) => ({ obj, label, on: f.mode === v, aria: `${label} visit`, onClick: () => set('mode', v) }))} />
        <div><SectionLabel>Sort by</SectionLabel><Pills label="Sort by" options={opts(SORTS)} value={f.sort} onChange={v => set('sort', v)} /></div>
        {slide('Fee', 'feeMax', 1500, 50, f.feeMax ? `Up to ₹${f.feeMax}` : 'Any')}
        <div>
          <MRow title="Available today" end={<MSwitch label="Available today" on={f.online} onChange={v => set('online', v)} />} />
          <MRow title="Verified only" end={<MSwitch label="Verified only, registration checked with the NMC" on={f.verifiedOnly} onChange={v => set('verifiedOnly', v)} />} />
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
  const all = useDsMemo(() => baseList(emptyFilters()), []);
  const soon = all.filter(isReal).sort((a, b) => slotAt(a) - slotAt(b)).filter((d, i, l) => l.findIndex(x => x.specKey === d.specKey) === i).slice(0, 3), today = soon.every(d => slotAt(d) < 1440);
  const spec = (s) => nav.push('docResults', { filters: emptyFilters({ spec: s }) });
  return (
    <>
      <MLargeHead title="Find a doctor" trailing={<MIconBtn icon="calendar4" ariaLabel="Your appointments" onClick={() => nav.push('appointments')} />} />
      <div className="scroll">
        <MSearch placeholder="Doctor or condition" onOpen={() => nav.push('search', { scope: 'doctor' })} />
        <div className="gap-l" />
        <Keys items={[
          ...[['Cardiology', 'Heart'], ['Dentistry', 'Teeth'], ['Ophthalmology', 'Eyes']].map(([key, label]) => ({ obj: specPic(key), label, aria: `${label}, ${key}`, onClick: () => spec(key) })),
          { obj: 'stethoscope', label: 'All', aria: 'All specialities', onClick: () => nav.push('specialties') },
        ]} />
        <SectionLabel action={`All ${all.length}`} onAction={() => nav.push('docResults', { filters: emptyFilters() })}>{today ? 'Available today' : 'Available soonest'}</SectionLabel>
        <Rings size={90} items={soon.map(d => ({ name: d.name, label: d.name.replace(/ .* /, ' '), s: <>{SHORT_SPEC[d.specKey]}<br />{`₹${visitFee(d)}`}<br />{today ? slotWords(d).replace('Today ', '') : slotWords(d)}</>, aria: `${d.name.replace(/ .* /, ' ')}, ${SHORT_SPEC[d.specKey]}, ₹${visitFee(d)}, ${slotWords(d)}. Full name ${d.name}`, onClick: () => openDoc(nav, d) }))} />
        <SectionLabel>From your records</SectionLabel>
        <Slab>{DS_SUGGESTIONS.map(s => <MRow key={s.spec} pic={s.pic} title={s.tag} sub={SHORT_SPEC[s.spec]} ariaLabel={`${s.tag}. See doctors for ${SHORT_SPEC[s.spec].toLowerCase()}, ${s.spec}`} onClick={() => spec(s.spec)} />)}</Slab>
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
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={SHORT_SPEC[f.spec] || f.spec || 'All doctors'} sub={shown ? `${results.length} found${n ? `, ${n} ${n === 1 ? 'filter' : 'filters'}` : ''}` : undefined}
        trailing={<MIconBtn innerRef={key} icon="sliders2" dot={n > 0 && 'filters'} onClick={() => setSheet(true)} ariaLabel={n ? `Filters, ${n} on` : 'Filters'} />} />
      <div className="scroll">
        {phase === 'loading' && <StateLoading label="Finding doctors…" rows={5} onCancel={() => nav.pop()} cancelLabel="Back" />}
        {phase === 'error' && <StateError icon="cloud-slash" title="You are offline" onRetry={() => setTryN(x => x + 1)}>The list could not load. Your filters are kept.</StateError>}
        {phase === 'cached' && <OfflineBar onRetry={() => setTryN(x => x + 1)}>These are your last results</OfflineBar>}
        {shown && (results.length ? <><SectionLabel>{SORTS.find(([k]) => k === f.sort)[1]}</SectionLabel><Slab>{results.map(d => <DocRow key={d.id} d={d} nav={nav} spec={!f.spec} mode={f.mode} sort={f.sort} />)}</Slab></>
          : <StateEmpty icon="search" title="No one matches" actionLabel="Clear filters" onAction={() => setF(emptyFilters({ spec: f.spec }))}>Try a higher fee or fewer filters.</StateEmpty>)}
      </div>
      {sheet && <DocFilterSheet applied={f} onApply={(d) => { setF(d); close(); }} onClose={close} />}
    </>
  );
}

Object.assign(window, { SHORT_SPEC, specPic, ScreenDoctors, ScreenDocResults, DocRow, DocFilterSheet, emptyFilters, enrichDoc, allDoctors, visitFee });

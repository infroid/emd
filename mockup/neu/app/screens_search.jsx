// screens_search.jsx: one field that looks through records, doctors, medicines, specialities and the body map.
// Every search field in the app opens this page. `scope` says where the person came from and narrows it to one kind;
// `All 12` next to a group narrows it too, `Search everywhere` widens it again.

const { useState: useSeState, useMemo: useSeMemo, useRef: useSeRef } = React;

const SEARCH_KINDS = [['record', 'Records'], ['doctor', 'Doctors'], ['med', 'Medicines'], ['spec', 'Specialities'], ['organ', 'Body map'], ['page', 'In the app']];
const SEARCH_HINT = { record: 'Search your records', doctor: 'Doctor or speciality', med: 'Name of a medicine' };
const SEARCH_RECENT = [['lab', 'Lipid panel'], ['heart', 'Cardiologist'], ['tablet', 'Metformin'], ['cuff', 'Blood pressure']];
const searchComma = (s) => s.replace(/ · /g, ', ');

// `sub` is shown, `find` is only searched: a doctor is also found by hospital, focus and the everyday name of what they treat
const VITAL_FIND = { hr: 'pulse', bp: 'bp', glucose: 'blood glucose blood sugar', weight: 'bmi body mass index', steps: 'activity walking', temp: 'fever' };
function buildSearchIndex() {
  const { CAT_RECORDS, REC_CATS, RX, SPECIALTIES, ORGANS, medObj } = window.DB, vital = (go) => window.DB.VITAL_OBJ[(go || '').slice(6)];
  const records = Object.entries(CAT_RECORDS).flatMap(([cat, rows]) => {
    const meta = REC_CATS.find(c => c.id === cat) || {};
    return rows.map(r => ({ kind: 'record', label: r[0], sub: searchComma(r[1]), find: `${meta.title} ${VITAL_FIND[(r[4] || '').slice(6)] || ''}`, pic: vital(r[4]) || recObj(cat, r[0]), say: /family|allergies|contacts|vitals/.test(cat), go: r[4], to: recordTo(cat, r) }));
  });
  return [
    ...records,
    ...allDoctors().map(d => ({ kind: 'doctor', label: d.name, sub: d.spec, find: `${d.hospital} ${(d.subspec || []).join(' ')} ${d.specKey} ${SPEC_WORDS[d.specKey] || ''} ${SHORT_SPEC[d.specKey] || ''} ${SPEC_ALSO[d.specKey] || ''}`, pic: null, id: d.id, gen: String(d.id).startsWith('gen-') ? d : null })),
    ...RX.map(r => ({ kind: 'med', label: `${r.name} ${r.dose}`, sub: r.active ? r.freq : 'Not taking now', say: !r.active, find: `${r.by} ${r.freq}`, pic: medObj(r.type), id: r.id })),
    ...SPECIALTIES.map(s => ({ kind: 'spec', label: s.label, sub: SPEC_WORDS[s.label] !== s.label ? SPEC_WORDS[s.label] : undefined, find: `speciality ${SHORT_SPEC[s.label] || ''} ${SPEC_ALSO[s.label] || ''}`, pic: s.obj })),
    ...Object.entries(ORGANS).map(([id, o]) => ({ kind: 'organ', label: o.label, find: 'body map', pic: o.obj, id })),
    { kind: 'page', label: 'Meal plan', sub: 'For your conditions, from MyFoodCraving', find: 'food diet nutrition', pic: 'calorie', to: ['dietSheet'] },
    { kind: 'page', label: 'Vitals', sub: 'Your readings and targets', find: 'log a reading sugar pressure pulse', pic: 'heartmonitor', to: ['vitals'] },
  ];
}

// a doctor search looks through the specialities too
const searchCovers = (it, scope) => scope === 'all' || it.kind === scope || (scope === 'doctor' && it.kind === 'spec');

function openSearchHit(nav, it) {
  const [type, id] = (it.go || '').split(':');
  if (type === 'lab') return nav.push('labDetail', { id });
  if (type === 'vital') return nav.push('vitalDetail', { metric: id });
  if (it.to) return nav.push(...it.to);
  if (it.kind === 'doctor') return nav.push('docProfile', { id: it.id, gen: it.gen });
  if (it.kind === 'med') return nav.push('rxDetail', { id: it.id });
  if (it.kind === 'organ') return nav.push('organ', { key: it.id });
  if (it.label === 'Pharmacy') return nav.push('pharmacy');
  if (it.label === 'Emergency') return nav.tab('sos');
  nav.push('specialtyDocs', { spec: it.label });
}

function ScreenSearch({ nav, params }) {
  const [q, setQ] = useSeState(''), [scope, setScope] = useSeState((params && params.scope) || 'all');
  const input = useSeRef(null), index = useSeMemo(buildSearchIndex, [JSON.stringify(window.DB.CAT_RECORDS)]), query = q.trim().toLowerCase(), narrow = scope !== 'all';
  const search = (text) => { setQ(text); input.current.focus(); };
  // names that start with the words come first, then names that hold them, then everything else that matches
  const text = (it) => ` ${it.label} ${it.sub || ''} ${it.find} `.toLowerCase();   // a whole word counts more than a part: bp is not bpm
  const rank = (it) => { const i = it.label.toLowerCase().indexOf(query); return i >= 0 ? Math.min(i, 1) : text(it).includes(` ${query} `) ? 2 : 3; };
  const hits = query ? index.filter(it => searchCovers(it, scope) && text(it).includes(query)).sort((a, b) => rank(a) - rank(b)) : [];
  // a second line only when it tells two hits apart, says why this one is here, or must not be missed (say): whose illness, how bad an allergy, the last reading, no longer taken
  const line = (it) => (it.kind === 'doctor' || it.say || !it.label.toLowerCase().includes(query) || hits.some(h => h !== it && h.kind === it.kind && h.label === it.label) ? it.sub : undefined);
  const groups = SEARCH_KINDS.map(([kind, label]) => ({ kind, label, all: hits.filter(h => h.kind === kind) })).filter(g => g.all.length);
  const browse = (
    <Keys big items={[
      { obj: 'stethoscope', label: 'Doctors', aria: 'Doctors, find one', onClick: () => nav.push('specialties') },
      { obj: 'pillbottle', label: 'Medicines', aria: 'Medicines you take', onClick: () => nav.push('rx') },
      { obj: 'heartmonitor', label: 'Vitals', onClick: () => nav.push('vitals') },
      { obj: 'mannequin', label: 'Body map', onClick: () => nav.push('anatomy') },
      { obj: 'camera', label: 'Add', aria: 'Add a record', onClick: () => nav.push('upload') },
      { obj: 'scan', label: 'Check in', aria: 'Check in at a counter', onClick: () => nav.push('abhaScan') },
    ]} />
  );
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Search" />
      <div className="scroll">
        <label className="search">
          <I name="search" />
          <input ref={input} autoFocus enterKeyHint="search" placeholder={SEARCH_HINT[scope] || 'Records, doctors, medicines'} aria-label="Search" value={q} onChange={e => setQ(e.target.value)} />
          {q && <MIconBtn variant="flat" icon="x-lg" ariaLabel="Clear" onClick={() => search('')} />}
        </label>

        {!query && <>
          <SectionLabel>Recent</SectionLabel>
          <Slab>{SEARCH_RECENT.map(([obj, r]) => <MRow key={r} pic={obj} title={r} onClick={() => search(r)} />)}</Slab>
          <div className="gap-l" />
          {browse}
        </>}

        {query && !groups.length && <>
          <StateEmpty icon="search" title={`Nothing for “${q.trim()}”`} actionLabel={narrow && 'Search everywhere'} onAction={() => setScope('all')}>Check the spelling, or try another name.</StateEmpty>
          <div className="gap-l" />
          {browse}
        </>}
        {groups.map((g, n) => (
          <React.Fragment key={g.kind}>
            {!narrow ? <SectionLabel action={g.all.length > 3 && `All ${g.all.length}`} onAction={() => setScope(g.kind)}>{g.label}</SectionLabel>
              : <SectionLabel action={n === 0 && 'Search everywhere'} onAction={() => setScope('all')}>{g.label}</SectionLabel>}
            <Slab>{g.all.slice(0, narrow ? undefined : 3).map(it => <MRow key={it.label + it.sub} pic={it.pic} lead={it.kind === 'doctor' && <Avatar name={it.label} />} title={it.label} sub={line(it)} onClick={() => openSearchHit(nav, it)} />)}</Slab>
          </React.Fragment>
        ))}
      </div>
    </>
  );
}

Object.assign(window, { ScreenSearch });

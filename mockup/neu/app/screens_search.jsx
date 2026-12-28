// screens_search.jsx: one field that looks through records, doctors, medicines, specialities and the body map.
// Every search field in the app opens this page. `scope` says where the person came from and narrows it to one kind;
// `All 12` next to a group narrows it too, `Search everywhere` widens it again.

const { useState: useSeState, useMemo: useSeMemo, useRef: useSeRef } = React;

const SEARCH_KINDS = [['record', 'Records'], ['doctor', 'Doctors'], ['med', 'Medicines'], ['spec', 'Specialities'], ['organ', 'Body map'], ['page', 'In the app']];
const SEARCH_HINT = { record: 'Search your records', doctor: 'Doctor or speciality', med: 'Name of a medicine' };
const SEARCH_RECENT = ['Lipid panel', 'Cardiologist', 'Metformin', 'Blood pressure'];
const searchComma = (s) => s.replace(/ · /g, ', ');

// `sub` is shown, `find` is only searched: a doctor is also found by hospital, focus and the everyday name of what they treat
const VITAL_FIND = { hr: 'pulse', bp: 'bp', glucose: 'blood glucose blood sugar', weight: 'bmi body mass index', steps: 'activity walking', temp: 'fever' };
function buildSearchIndex() {
  const { CAT_RECORDS, REC_CATS, RX, SPECIALTIES, ORGANS, medTypeImg } = window.DB;
  const records = Object.entries(CAT_RECORDS).flatMap(([cat, rows]) => {
    const meta = REC_CATS.find(c => c.id === cat) || {};
    return rows.map(r => ({ kind: 'record', label: r[0], sub: searchComma(r[1]), find: `${meta.title} ${VITAL_FIND[(r[4] || '').slice(6)] || ''}`, icon: meta.icon || 'file-earmark-medical', go: r[4], to: recordTo(cat, r) }));
  });
  return [
    ...records,
    ...allDoctors().map(d => ({ kind: 'doctor', label: d.name, sub: d.spec, find: `${d.hospital} ${(d.subspec || []).join(' ')} ${d.specKey} ${SPEC_WORDS[d.specKey] || ''} ${SPEC_ALSO[d.specKey] || ''}`, lead: d.initials, id: d.id, gen: String(d.id).startsWith('gen-') ? d : null })),
    ...RX.map(r => ({ kind: 'med', label: `${r.name} ${r.dose}`, sub: r.freq, find: r.by, pic: medTypeImg(r.type).replace(/^.*\/|\.webp$/g, ''), id: r.id })),
    ...SPECIALTIES.map(s => ({ kind: 'spec', label: s.label, sub: SPEC_WORDS[s.label] !== s.label ? SPEC_WORDS[s.label] : undefined, find: `speciality ${SPEC_ALSO[s.label] || ''}` })),
    ...Object.entries(ORGANS).map(([id, o]) => ({ kind: 'organ', label: o.label, find: 'body map', id })),
    { kind: 'page', label: 'Meal plan', sub: 'For your conditions, from MyFoodCraving', find: 'food diet nutrition', icon: 'egg-fried', to: ['dietSheet'] },
    { kind: 'page', label: 'Vitals', sub: 'Your readings and targets', find: 'log a reading sugar pressure pulse', icon: 'activity', to: ['vitals'] },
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
  const groups = SEARCH_KINDS.map(([kind, label]) => ({ kind, label, all: hits.filter(h => h.kind === kind) })).filter(g => g.all.length);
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
          <div className="gap-l" />
          <Keys items={[
            { icon: 'stethoscope', label: 'Doctors', aria: 'Find a doctor', onClick: () => nav.push('specialties') },
            { icon: 'pill', label: 'Medicines', aria: 'Your medicines', onClick: () => nav.push('rx') },
            { icon: 'plus-lg', label: 'Add', aria: 'Add a record', onClick: () => nav.push('upload') },
            { icon: 'qr-code-scan', label: 'Check in', aria: 'Check in at a counter', onClick: () => nav.push('abhaScan') },
          ]} />
          <SectionLabel>Recent</SectionLabel>
          <Slab>{SEARCH_RECENT.map(r => <MRow key={r} icon="clock-history" title={r} chev={false} onClick={() => search(r)} />)}</Slab>
        </>}

        {query && !groups.length && (
          <StateEmpty icon="search" title={`Nothing for “${q.trim()}”`} actionLabel={narrow && 'Search everywhere'} onAction={() => setScope('all')}>
            Check the spelling, or try a doctor, medicine or record name.
          </StateEmpty>
        )}
        {groups.map((g, n) => (
          <React.Fragment key={g.kind}>
            {!narrow ? <SectionLabel action={g.all.length > 3 && `All ${g.all.length}`} onAction={() => setScope(g.kind)}>{g.label}</SectionLabel>
              : <SectionLabel action={n === 0 && 'Search everywhere'} onAction={() => setScope('all')}>{g.label}</SectionLabel>}
            <Slab>{g.all.slice(0, narrow ? undefined : 3).map(it => <MRow key={it.label + it.sub} icon={it.icon} pic={it.pic} lead={it.lead && <Avatar>{it.lead}</Avatar>} title={it.label} sub={it.sub} onClick={() => openSearchHit(nav, it)} />)}</Slab>
          </React.Fragment>
        ))}
      </div>
    </>
  );
}

Object.assign(window, { ScreenSearch });

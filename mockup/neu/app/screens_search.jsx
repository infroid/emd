// screens_search.jsx — global search across records, doctors, medications,
// specialities and the body map. Reached from any search field in the app.

const { useState, useMemo, useRef, useEffect } = React;

const SCOPES = [
  { k: 'all',     l: 'All' },
  { k: 'record',  l: 'Records' },
  { k: 'doctor',  l: 'Doctors' },
  { k: 'med',     l: 'Medications' },
  { k: 'spec',    l: 'Specialities' },
  { k: 'organ',   l: 'Body map' },
];

const GROUP_META = {
  record: 'Records',
  doctor: 'Doctors',
  med:    'Medications',
  spec:   'Specialities',
  organ:  'Body map',
};

function buildSearchIndex() {
  const { CAT_RECORDS, REC_CATS, DOCTORS, RX, SPECIALTIES, ORGANS, medTypeImg } = window.DB;
  const ix = [];
  Object.entries(CAT_RECORDS).forEach(([cat, rows]) => {
    const meta = REC_CATS.find(c => c.id === cat) || {};
    rows.forEach((r, i) => ix.push({ kind: 'record', label: r[0], sub: `${meta.title || 'Record'} · ${r[1]}`, icon: meta.icon || 'file-earmark-medical', tone: r[3] || 'gray', go: r[4], cat, i }));
  });
  DOCTORS.forEach(d => ix.push({ kind: 'doctor', label: d.name, sub: `${d.spec} · ${d.hospital}`, d }));
  RX.forEach(r => ix.push({ kind: 'med', label: `${r.name} ${r.dose}`, sub: `${r.freq} · ${r.by}`, img: medTypeImg(r.type), id: r.id }));
  SPECIALTIES.forEach(s => ix.push({ kind: 'spec', label: s.label, sub: 'Speciality · consult now', img: s.img }));
  Object.entries(ORGANS).forEach(([k, o]) => ix.push({ kind: 'organ', label: o.label, sub: `Body map · score ${o.score}`, img: o.obj, k }));
  return ix;
}

function ScreenSearch({ nav, params }) {
  const [q, setQ] = useState('');
  const [scope, setScope] = useState((params && params.scope) || 'all');
  const inputRef = useRef(null), chips = useRef(null);
  // keep the chosen scope in view: the row scrolls sideways
  useEffect(() => {
    const row = chips.current, on = row && row.querySelector('.m-chip.active');
    if (on) row.scrollTo({ left: on.offsetLeft - row.offsetLeft - (row.clientWidth - on.offsetWidth) / 2, behavior: Relief.still() ? 'auto' : 'smooth' });
  }, [scope]);
  useEffect(() => { const t = setTimeout(() => inputRef.current && inputRef.current.focus(), 350); return () => clearTimeout(t); }, []);
  const index = useMemo(buildSearchIndex, []);
  const query = q.trim().toLowerCase();

  const open = (it) => {
    if (it.kind === 'record') {
      if (it.go && it.go.startsWith('lab:')) return nav.push('labDetail', { id: it.go.slice(4) });
      if (it.go && it.go.startsWith('vital:')) return nav.push('vitalDetail', { metric: it.go.slice(6) });
      return nav.push('recordDetail', { cat: it.cat, i: it.i });
    }
    if (it.kind === 'doctor') return nav.push('docProfile', { id: it.d.id });
    if (it.kind === 'med') return nav.push('rxDetail', { id: it.id });
    if (it.kind === 'spec') {
      if (it.label === 'Pharmacy') return nav.push('pharmacy');
      if (it.label === 'Emergency') return nav.tab('sos');
      return nav.push('specialtyDocs', { spec: it.label });
    }
    if (it.kind === 'organ') return nav.push('organ', { key: it.k });
  };

  const hits = query
    ? index.filter(it => (scope === 'all' || it.kind === scope) && `${it.label} ${it.sub}`.toLowerCase().includes(query))
    : [];
  const grouped = {};
  hits.forEach(h => { (grouped[h.kind] = grouped[h.kind] || []).push(h); });
  const order = ['record', 'doctor', 'med', 'spec', 'organ'].filter(k => grouped[k]);

  const shortcuts = [
    { img: 'assets/obj/doctor.webp',  t: 'Book a doctor',   go: () => nav.push('specialties') },
    { img: 'assets/obj/upload.webp',  t: 'Add a record',    go: () => nav.push('upload') },
    { img: 'assets/obj/capsule.webp', t: 'My medications',  go: () => nav.push('rx') },
    { img: 'assets/obj/scan.webp',    t: 'Scan & Share',    go: () => nav.push('abhaScan') },
  ];
  const recents = ['lipid panel', 'cardiologist', 'metformin', 'blood pressure'];

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Search" />
      <div className="scroll">
        <div className="m-search">
          <I name="search" />
          <input ref={inputRef} placeholder="Records, doctors, meds, organs…" aria-label="Search records, doctors, meds and organs" value={q} onChange={e => setQ(e.target.value)} />
          {q && <button type="button" className="m-iconbtn ghost" onClick={() => { setQ(''); inputRef.current && inputRef.current.focus(); }} style={{ color: 'var(--fg-muted)', marginRight: -10, outlineOffset: -5 }} aria-label="Clear"><I name="x-circle-fill" /></button>}
        </div>

        <div className="chip-scroll" ref={chips} style={{ margin: '4px -18px -10px', padding: '8px 18px 12px' }}>
          {SCOPES.map(s => <MChip key={s.k} active={scope === s.k} onClick={() => setScope(s.k)}>{s.l}</MChip>)}
        </div>

        {!query && (
          <React.Fragment>
            <div className="spacer-16" />
            <SectionLabel>Quick access</SectionLabel>
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: 8 }}>
              {shortcuts.map(s => (
                <button key={s.t} className="abha-qa-tile" onClick={s.go}>
                  <span style={{ width: 34, height: 34, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><img src={s.img} alt="" style={{ width: 32, height: 32, objectFit: 'contain' }} /></span>
                  <div style={{ minWidth: 0 }}><p className="qa-t">{s.t}</p></div>
                </button>
              ))}
            </div>
            <div className="spacer-16" />
            <SectionLabel>Recent searches</SectionLabel>
            <div style={{ display: 'flex', gap: '12px 8px', flexWrap: 'wrap' }}>
              {recents.map(r => <button key={r} className="hi-chip tap" onClick={() => setQ(r)}><I name="clock-history" />{r}</button>)}
            </div>
          </React.Fragment>
        )}

        {query && order.length === 0 && (
          <div style={{ textAlign: 'center', padding: '38px 16px', color: 'var(--fg-muted)' }}>
            <I name="search" style={{ fontSize: 26, opacity: .5 }} />
            <p style={{ fontSize: 13.5, margin: '10px 0 0' }}>Nothing matches “{q.trim()}”</p>
            <p style={{ fontSize: 12, margin: '4px 0 0' }}>Try a doctor, medication or record name.</p>
          </div>
        )}

        {order.map(k => (
          <React.Fragment key={k}>
            <div className="spacer-16" />
            <SectionLabel>{GROUP_META[k]}</SectionLabel>
            <MList>
              {grouped[k].slice(0, 5).map((it, i) => (
                <MRow key={i}
                  leading={it.img ? <Obj src={it.img} size={38} /> : it.d ? <Avatar tone={it.d.tone} size={38} radius={12}>{it.d.initials}</Avatar> : <span className={`ico tone-${it.tone || 'blue'}`}><I name={it.icon || 'search'} /></span>}
                  title={it.label} sub={it.sub} onClick={() => open(it)} />
              ))}
            </MList>
          </React.Fragment>
        ))}
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenSearch });

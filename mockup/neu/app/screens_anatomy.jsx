// screens_anatomy.jsx: the body map and one body part in detail.
// The map answers one question: which part needs a look? The body is drawn here, in the colours of the sheet.
// The part you chose has a violet line round it, one to keep an eye on is amber. Parts without a place on the figure (blood, nerves) are in the search sheet.

const { useState } = React;

const orWatch = (o) => o.status === 'Watch';
const orState = (o) => (orWatch(o) ? 'Keep an eye on this' : o.status);
const orPlain = (s) => s.replace(/ (—|·) /g, ', ');
const orMirror = 'matrix(-1 0 0 1 342 0)';

// one half drawn twice, for organs that come in pairs
const OrPair = ({ d }) => <><path d={d} /><path d={d} transform={orMirror} /></>;
const OrHeart = (p) => <path d="M0 19C-26 3-24-19-11-19-5-19-1-15 0-10 1-15 5-19 11-19 24-19 26 3 0 19Z" transform="translate(189 199) rotate(12)" {...p} />;
// where each part lies and the area you can tap: [x, y, width, height]
const OR_SPOTS = {
  brain: { hit: [135, 20, 72, 56], art: <OrPair d="M168.5 31c-5-4-12-3-15 2-7 0-10 7-8 12-3 5-1 12 6 13 4 5 12 6 17 1z" /> },
  voice: { hit: [147, 88, 48, 46], art: <path d="M163 104q8 3 16 0l-3 11v16q-5 3-10 0v-16z" /> },
  lungs: { hit: [112, 134, 118, 82], art: <OrPair d="M161 147c-6-4-15 0-21 9-12 16-18 33-18 49 0 9 8 11 16 8l17-6c5-2 8-5 8-11v-42c0-4 0-6-2-7z" /> },
  heart: { hit: [172, 182, 54, 46], art: <OrHeart /> },
  liver: { hit: [112, 222, 68, 46], art: <path d="M122 229c14-9 40-11 58-4 5 2 5 6 0 9-13 6-23 18-38 23-14 5-23 2-24-8-1-8 0-16 4-20z" /> },
  stomach2: { hit: [181, 226, 50, 44], art: <path d="M198 229c12-5 24 2 25 16 1 15-11 24-25 22-8-1-12-6-9-10 3-3 8-2 10-8 3-7-7-16-1-20z" /> },
  kidneys: { hit: [112, 268, 118, 44], art: <OrPair d="M139 269c-10 0-16 9-16 18s6 18 15 18c6 0 8-5 5-10-2-4-2-8 1-12 4-6 1-14-5-14z" /> },
  stomach: { hit: [140, 312, 62, 46], art: <path fill="none" strokeWidth="10" strokeLinecap="round" d="M152 316h36a8.5 8.5 0 0 1 0 17h-34a8.5 8.5 0 0 0 0 17h36" /> },
  muscle: { hit: [66, 172, 44, 66], art: <path d="M98 176c9 4 10 20 5 34-4 13-13 22-19 20-7-3-7-18-3-31 4-14 11-26 17-23z" /> },
  joints: { hit: [234, 232, 46, 46], art: <circle cx="257" cy="254" r="11" /> },
};

// Simple shapes, blurred until they melt into one body, then raised out of the sheet
function OrBody() {
  return (
    <g mask="url(#emd-body-end)">
      <g filter="url(#emd-body-skin)" stroke="var(--bg)" fill="var(--bg)" strokeLinecap="round" strokeWidth="0">
        <ellipse cx="171" cy="54" rx="36" ry="39" /><ellipse cx="171" cy="74" rx="31" ry="28" />
        <path d="M156 120Q148 132 112 144C106 184 112 214 118 248 122 282 116 308 106 342V440H236V342C226 308 220 282 224 248 230 214 236 184 230 144Q194 132 186 120Z" />
        <path strokeWidth="38" d="M171 92V132" />
        <path strokeWidth="39" fill="none" d="M106 162Q90 224 66 400M236 162Q252 224 276 400" />
      </g>
    </g>
  );
}
function OrDefs() {
  return (
    <defs>
      <linearGradient id="emd-body-on" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stopColor="var(--action-hi)" /><stop offset="1" stopColor="var(--action-lo)" /></linearGradient>
      <linearGradient id="emd-body-fade" x1="0" y1="0" x2="0" y2="1"><stop offset=".8" stopColor="#fff" /><stop offset="1" stopColor="#fff" stopOpacity="0" /></linearGradient>
      <mask id="emd-body-end" maskUnits="userSpaceOnUse" x="-20" y="-20" width="382" height="404"><rect x="-20" y="-20" width="382" height="404" fill="url(#emd-body-fade)" /></mask>
      <filter id="emd-body-skin" filterUnits="userSpaceOnUse" x="-20" y="-20" width="382" height="480" colorInterpolationFilters="sRGB">
        <feGaussianBlur in="SourceAlpha" stdDeviation="5" />
        <feComponentTransfer result="shape"><feFuncA type="linear" slope="16" intercept="-7.5" /></feComponentTransfer>
        <feFlood floodColor="var(--bg)" /><feComposite in2="shape" operator="in" result="skin" />
        <feOffset in="shape" dx="-9" dy="-9" /><feGaussianBlur stdDeviation="8" result="lit" />
        <feFlood floodColor="var(--sd)" /><feComposite in2="lit" operator="out" /><feComposite in2="shape" operator="in" result="shade" />
        <feDropShadow in="skin" dx="8" dy="8" stdDeviation="9" floodColor="var(--sd)" result="low" />
        <feDropShadow in="skin" dx="-7" dy="-7" stdDeviation="8" floodColor="var(--sl)" result="high" />
        <feMerge><feMergeNode in="high" /><feMergeNode in="low" /><feMergeNode in="shade" /></feMerge>
      </filter>
      <filter id="emd-body-dent" x="-20%" y="-20%" width="140%" height="140%" colorInterpolationFilters="sRGB">
        <feOffset in="SourceAlpha" dx="2.5" dy="2.5" /><feGaussianBlur stdDeviation="2.5" result="floor" />
        <feFlood floodColor="var(--sd)" /><feComposite in2="floor" operator="out" /><feComposite in2="SourceAlpha" operator="in" result="wall" />
        <feMerge><feMergeNode in="SourceGraphic" /><feMergeNode in="wall" /></feMerge>
      </filter>
      <filter id="emd-body-pick" x="-40%" y="-40%" width="180%" height="180%" colorInterpolationFilters="sRGB">
        <feGaussianBlur in="SourceAlpha" stdDeviation="4" result="soft" />
        <feComponentTransfer in="soft" result="far"><feFuncA type="linear" slope="14" intercept="-1" /></feComponentTransfer><feFlood floodColor="var(--action-text)" /><feComposite in2="far" operator="in" result="line" />
        <feComponentTransfer in="soft" result="near"><feFuncA type="linear" slope="14" intercept="-3.5" /></feComponentTransfer><feFlood floodColor="var(--bg)" /><feComposite in2="near" operator="in" result="gap" />
        <feMerge><feMergeNode in="line" /><feMergeNode in="gap" /><feMergeNode in="SourceGraphic" /></feMerge>
      </filter>
    </defs>
  );
}
function OrFigure({ value, onPick }) {
  const { ORGANS } = window.DB;
  return (
    <svg viewBox="13 10 316 376" width="316" height="376" overflow="visible" role="group" aria-label="Body, front view. Choose a part">
      <OrDefs /><OrBody />
      {Object.keys(OR_SPOTS).map(k => {
        const { hit: [x, y, width, height], art } = OR_SPOTS[k], o = ORGANS[k], on = k === value, ink = orWatch(o) ? 'var(--amber)' : on ? 'url(#emd-body-on)' : 'color-mix(in srgb, var(--faint) 50%, var(--bg))';
        return (
          <g key={k} role="button" tabIndex={0} cursor="pointer" pointerEvents="none" aria-pressed={on} aria-label={`${o.label}, ${o.score} of 100, ${orState(o)}`} onClick={() => onPick(k)} onMouseDown={e => e.preventDefault() /* no focus ring after a tap */}
            onKeyDown={e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); onPick(k); } }}>
            <rect x={x} y={y} width={width} height={height} rx="16" fill="none" pointerEvents="all" />
            {k === 'heart' && <OrHeart fill="var(--bg)" stroke="var(--bg)" strokeWidth="6" />}
            <g fill={ink} stroke={ink} strokeWidth="0" filter={`url(#emd-body-${on ? 'pick' : 'dent'})`}>{art}</g>
          </g>
        );
      })}
    </svg>
  );
}

// One part as a small dial: its object, the score as the ring and as a number
const orRing = (k, open) => {
  const o = window.DB.ORGANS[k];
  return { obj: o.obj, value: o.score, tone: orWatch(o) ? 'watch' : 'done', label: o.label, s: <span className="muted">{o.score} of 100</span>, aria: `${o.label}, ${o.score} of 100, ${orState(o)}`, onClick: () => open(k) };
};
function OrSearch({ watch, onPick, onClose }) {
  const { ORGANS } = window.DB, [q, setQ] = useState(''), query = q.trim().toLowerCase(), all = Object.keys(ORGANS);
  const found = all.filter(k => { const o = ORGANS[k]; return `${o.label} ${orState(o)} ${o.status} ${o.note}`.toLowerCase().includes(query); });
  const rings = (ks) => <Rings items={ks.map(k => orRing(k, onPick))} />;
  return (
    <BottomSheet title="All body parts" onClose={onClose} foot={<MButton variant="secondary" block onClick={onClose}>Close</MButton>}>
      <MSearch placeholder="Heart, sleep, iron" ariaLabel="Search body parts" value={q} onChange={e => setQ(e.target.value)} />
      {query ? <><div className="gap-l" />{rings(found)}</> : <>
        <SectionLabel>Keep an eye on</SectionLabel>{rings(watch)}
        <SectionLabel>The rest</SectionLabel>{rings(all.filter(k => !watch.includes(k)))}
      </>}
      {!found.length && <StateEmpty icon="search" title={`Nothing for "${q.trim()}"`} actionLabel="Clear search" onAction={() => setQ('')} />}
    </BottomSheet>
  );
}

function ScreenAnatomy({ nav }) {
  const { ORGANS } = window.DB, watch = Object.keys(ORGANS).filter(k => orWatch(ORGANS[k])).sort((a, b) => ORGANS[a].score - ORGANS[b].score);
  const [key, setKey] = useState(watch.find(k => OR_SPOTS[k]) || 'heart'), [find, setFind] = useState(false);
  const o = ORGANS[key], open = (k) => nav.push('organ', { key: k });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Body map" trailing={<MIconBtn icon="search" ariaLabel="All body parts" onClick={() => setFind(true)} />} />
      <div className="scroll">
        <OrFigure value={key} onPick={setKey} />
        <div className="gap-m" />
        <div aria-live="polite">
          <Slab>
            <MRow lead={<Dial mini size={64} value={o.score} tone={orWatch(o) ? 'watch' : 'done'}><Obj name={o.obj} /></Dial>} title={o.label} sub={<>{o.score} of 100<br /><span className={orWatch(o) ? 'warn' : ''}>{orState(o)}</span></>} chev ariaLabel={`${o.label}, ${o.score} of 100, ${orState(o)}`} onClick={() => open(key)} />
          </Slab>
        </div>
        <SectionLabel action={`All ${Object.keys(ORGANS).length}`} onAction={() => setFind(true)}>{orWatch(o) ? 'Also keep an eye on' : 'Keep an eye on'}</SectionLabel>
        <Rings items={watch.filter(k => k !== key).map(k => orRing(k, open))} />
        <p className="small muted center gap-t">Scores blend your latest labs, vitals and wearables. They are not a diagnosis. Talk to a doctor before you act on them.</p>
      </div>
      {find && <OrSearch watch={watch} onPick={(k) => { setFind(false); open(k); }} onClose={() => setFind(false)} />}
    </>
  );
}

// A value of a part: a number in its ring, with the target where we know one. A long word goes under the part's own object
const OR_VITALS = { 'Resting HR': 'hr', 'Resting heart rate': 'hr', 'Blood pressure': 'bp', BP: 'bp', 'Fasting glucose': 'glucose' };
function orValue({ k, v }, o) {
  if (/^vit(amin)? d$/i.test(k)) { const d = window.DB.LABS.find(l => l.id === 'vitd').values[0]; return { ...labGauge(d.val, d.scale), n: d.val, u: d.unit, label: 'Vitamin D', s: d.flag, tone: 'watch', aria: `Vitamin D ${d.val} ${d.unit}, ${d.flag.toLowerCase()}` }; }
  const [, n, u] = /^(\S*\d\S*)(?: (.+))?$/.exec(v) || [], base = { label: k, aria: `${k}, ${v}` }, b = OR_VITALS[k] && window.DB.vitalNow(OR_VITALS[k]);
  if (!n && v.length > 6) return { ...base, obj: o.obj, s: v };
  return { ...base, n: n || v, ...(u && u.length > 7 ? { s: u } : { u: b ? b.unit : u }), ...(/%$/.test(v) && { value: parseFloat(v), max: 100 }), ...(b && { value: b.n, min: b.scale[0], max: b.scale[1], lo: b.lo, hi: b.hi, tone: b.off ? 'watch' : 'done' }) };
}

function ScreenOrgan({ nav, params }) {
  const { ORGANS, ORGAN_SPEC } = window.DB, key = ORGANS[params.key] ? params.key : 'heart', o = ORGANS[key], watch = orWatch(o);
  const note = orPlain(o.note).split(/(?<=\.) /), tell = note.find(s => /\b(low|high|elevated|mild|above|due)\b/i.test(s)) || note[0], rest = note.filter(s => s !== tell);   // the sentence that names what to look at stays in sight
  const [menu, setMenu] = useState(false), [track, setTrack] = useState(false);
  // a number we have no range for stands as a plain number: an empty ring would read as zero
  const plainOnes = o.metrics.filter(m => { const x = orValue(m, o); return x.n && x.value == null; }), drawn = o.metrics.filter(m => !plainOnes.includes(m)).map(m => orValue(m, o));
  const openRecord = (r) => {
    if (r.toLowerCase().includes('lipid')) return nav.push('labDetail', { id: 'lipid' });
    const [title, date] = r.split(' · ');
    nav.push('recordDetail', { cat: /plan|dental/i.test(title) ? 'docs' : /visit|exam|review/i.test(title) ? 'op' : 'dx', title, sub: `${o.label} · ${date || 'on file'}`, status: 'Reviewed' });
  };
  const toggleTrack = () => { setTrack(!track); nav.toast(track ? `Stopped tracking ${o.label.toLowerCase()}` : `Tracking ${o.label.toLowerCase()}`, 'bell'); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={o.label} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: 'bell', label: track ? 'Stop tracking' : 'Track this', onClick: toggleTrack },
        { icon: 'share', label: 'Share summary', onClick: () => nav.push('share', { what: `${o.label} summary`, span: shareSpan('', o.records) }) },
      ]} />}
      <div className="scroll">
        <Dial size={248} value={o.score} tone={watch ? 'watch' : 'done'} label={`${o.label}, function and fitness score ${o.score} of 100. ${orState(o)}`}>
          <Obj name={o.obj} size={56} />
          <span className="n">{o.score}</span><span className="s">of 100</span>
        </Dial>
        <p className="center gap-t">{watch && <span className="warn strong">{orState(o)}<br /></span>}<span className="muted">{tell}</span></p>
        <div className="gap-l" />
        {drawn.length > 0 && <Rings items={drawn} />}
        {plainOnes.length > 0 && <>{drawn.length > 0 && <div className="gap" />}<Facts items={plainOnes.map(m => [m.v, m.k])} /></>}
        <SectionLabel action="All tests" onAction={() => nav.push('catDetail', { id: 'labs', title: 'Lab results' })}>Records</SectionLabel>
        <Slab>{o.records.map(r => { const [title, date] = r.split(' · '); return <MRow key={r} lead={<RecLeaf words={date} />} title={title} ariaLabel={`${title}, ${date || 'on file'}`} chev onClick={() => openRecord(r)} />; })}</Slab>
        {rest.length > 0 && <MDisclosure>{rest.join(' ')}</MDisclosure>}
        <p className="small muted center gap-t">The score is not a diagnosis. Ask a doctor before you act on it.</p>
      </div>
      <Foot><MButton block onClick={() => nav.push('specialtyDocs', { spec: ORGAN_SPEC[key] || 'General medicine' })}>Talk to a specialist</MButton></Foot>
    </>
  );
}

Object.assign(window, { ScreenAnatomy, ScreenOrgan });

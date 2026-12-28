// screens_ehr.jsx: the records tab, one category, one lab report, sharing a record.
// Adding a record lives in screens_upload.jsx, group pages in screens_vault2.jsx.

const { useState, useEffect } = React;

function ScreenEhr({ nav }) {
  const { REC_CATS, REC_GROUPS, LABS, labSummary } = window.DB, A = useAbha(), online = useOnline();
  const [booting, setBooting] = useState(true), [syncedAt, setSyncedAt] = useState('today, 9:41 AM'), [busy, setBusy] = useState(false);
  useEffect(() => { const t = setTimeout(() => setBooting(false), 700); return () => clearTimeout(t); }, []);
  const refresh = () => {
    if (window.NetSim.offline) { nav.toast('Still offline. Your saved records are here', 'cloud-slash'); return; }
    setBusy(true); setTimeout(() => { setBusy(false); setSyncedAt('just now'); }, 1100);
  };
  const count = (g) => g.ids.reduce((n, id) => n + ((REC_CATS.find(c => c.id === id) || {}).n || 0), 0);
  const total = REC_GROUPS.reduce((n, g) => n + count(g), 0), app = REC_GROUPS.find(g => g.app), lipid = LABS.find(l => l.id === 'lipid'), sum = labSummary(lipid);
  const seen = A.consents.find(c => c.kind === 'Doctor');   // the doctor who can look now
  return (
    <>
      <MLargeHead title="Records" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add a record" onClick={() => nav.push('upload')} />} />
      <div className="scroll">
        {!online && <><OfflineBar updated={syncedAt} onRetry={refresh} checking={busy} /><div className="gap-s" /></>}
        {booting ? <StateLoading label="Opening your records…" rows={4} /> : <>
          <MSearch placeholder={`Search ${total} records`} onOpen={() => nav.push('search', { scope: 'record' })} />
          <div className="gap-l" />
          <Keys big items={[...REC_GROUPS.filter(g => !g.app).map(g => ({ obj: g.obj, label: g.short, aria: `${g.short}, ${count(g)} records`, onClick: () => nav.push('recGroup', { id: g.id }) })),
            { obj: 'mannequin', label: 'Body', aria: 'Body, records by body part', onClick: () => nav.push('anatomy') },
            A.linked ? { obj: 'abha', label: 'From ABHA', aria: `From ABHA, ${A.records.length} records`, onClick: () => nav.push('abhaRecords') }
              : { obj: 'abha', label: 'Link ABHA', aria: 'Link ABHA. It brings in records from other hospitals', onClick: () => nav.push('abhaHub') }]} />
          <SectionLabel action="All" onAction={() => nav.push('activity')}>New</SectionLabel>
          <Slab>
            <MRow lead={<Avatar pic="lab" />} title={lipid.title} sub={sum.state === 'normal' ? lipid.lab : sum.long} tone={sum.state === 'normal' ? '' : 'warn'} ariaLabel={`${lipid.title}, ${sum.long}, ${lipid.lab}, ${lipid.date}`} onClick={() => nav.push('labDetail', { id: 'lipid' })} />
            {seen && <MRow lead={<Avatar name={seen.grantedTo}>{seen.initials}</Avatar>} title={`Shared with ${seen.grantedTo.replace(/^Dr\. \S+ /, 'Dr. ')}`} sub={`Ends ${seen.expires}`} onClick={() => nav.push('abhaConsent', { tab: 'active' })} />}
          </Slab>
          <SectionLabel>More</SectionLabel>
          <Slab>
            {A.linked && <MRow pic="scan" title="Check in at a counter" onClick={() => nav.push('abhaScan')} />}
            <MRow pic="mobile" title={app.short} value={count(app)} onClick={() => nav.push('recGroup', { id: app.id })} />
          </Slab>
          {online && <StaleBadge source="ABDM" syncedAt={syncedAt} onRefresh={refresh} refreshing={busy} />}
        </>}
      </div>
    </>
  );
}

// What a record is called in a consent, and the days it covers. A record without a date counts as of today
const EH_TODAY = '12 Jun 2026';
const ehType = (cat) => (window.DB.REC_GROUPS.find(g => g.id === cat || g.ids.includes(cat)) || {}).hiType || (cat === 'selftrack' ? 'WellnessRecord' : 'HealthDocument');
function ehDays(words) {
  const { readDay, dayText, now, MONTH_WORDS, monthAt } = window.DB, day = readDay(words), span = (a, b) => [dayText(a), dayText(b)];
  const month = new RegExp(`\\b${MONTH_WORDS}(?: (\\d{4}))?`).exec(words), year = /\b(20\d\d)\b/.exec(words);
  if (day) return span(day, day);
  if (month) { const m = monthAt(month[1]), y = +month[2] || now().getFullYear() - (m > now().getMonth() ? 1 : 0); return span(new Date(y, m, 1), new Date(y, m + 1, 0)); }
  return year ? [`1 Jan ${year[1]}`, `31 Dec ${year[1]}`] : [EH_TODAY, EH_TODAY];
}
// cat: the category or group it comes from, when: the date words of every record that is shared
function shareSpan(cat, when) {
  const none = when.every(w => !/\b20\d\d\b/.test(w) && !window.DB.readDay(w) && !new RegExp(`\\b${window.DB.MONTH_WORDS}`).test(w)), days = when.flatMap(ehDays).sort((a, b) => new Date(a) - new Date(b)), past = (d) => (new Date(d) > new Date(EH_TODAY) ? EH_TODAY : d);
  return { hiTypes: [ehType(cat)], from: past(days[0]), to: past(days[days.length - 1]), none };
}

// The date of a record: day and month, month and year, or the year. Null when its words hold none
function recDate(words) {
  const day = window.DB.leafOf(words), month = new RegExp(`${window.DB.MONTH_WORDS} (20\\d\\d)`).exec(words), year = /\b20\d\d\b/.exec(words);
  return day || (month ? { d: month[1].slice(0, 3), m: month[2] } : year && { m: year[0] });
}
// The same as a leaf in front of its row. Without a date the leaf holds a sign: still to come, going on, or on file
const RecLeaf = ({ words }) => <Leaf {...(recDate(words) || { d: <I name={/pending/i.test(words) ? 'hourglass-split' : /ongoing/i.test(words) ? 'arrow-repeat' : 'file-earmark-text'} /> })} />;
// What stands in front of a record without a date: the thing its name speaks of, else the object of its category
const EH_PICS = [[/watch/i, 'watch'], [/glucose|diabetes/i, 'glucose'], [/hypertension/i, 'cuff'], [/heart/i, 'heart'], [/address/i, 'home'], [/^phone/i, 'phone'], [/details|number/i, 'idcard'], [/co-pay/i, 'cash'], [/cillin/i, 'capsule'], [/journal/i, 'report']];

// ── One category ──────────────────────────────────────────────────────
function ScreenCat({ nav, params }) {
  const { REC_CATS, CAT_RECORDS, LABS, labSummary, clinicalState, vitalNow } = window.DB;
  const cat = REC_CATS.find(c => c.id === params.id) || { title: params.title || 'Records', obj: 'report' };
  const rows = CAT_RECORDS[params.id] || [['Record', 'Today', 'Saved', 'gray']];   // empty until the first paper is saved there
  const [az, setAz] = useState(false), [menu, setMenu] = useState(false), [log, setLog] = useState(false), own = params.id === 'vitals';   // a reading is typed in, not photographed
  const sorted = az ? [...rows].sort((a, b) => a[0].localeCompare(b[0])) : rows;
  const open = (r) => {
    const [kind, id] = (r[4] || '').split(':');
    if (kind === 'lab') return nav.push('labDetail', { id });
    if (kind === 'vital') return nav.push('vitalDetail', { metric: id });
    nav.push(...recordTo(params.id, r));
  };
  // Fine is silent. Only a result that needs a look gets words, and for a full report they come from its own rows
  const flag = (r) => {
    const lab = (r[4] || '').startsWith('lab:') && LABS.find(l => l.id === r[4].slice(4));
    const s = lab ? labSummary(lab) : { state: clinicalState(r[2]), long: r[2] };
    if (/^vital:/.test(r[4]) && s.state === null) return [s.long, 'warn'];   // above or below the person's own target
    if (/^(due |original only)/i.test(r[2])) return [r[2], ''];
    return s.state && !['normal', 'resolved'].includes(s.state) ? [s.long, /abnormal|borderline/.test(s.state) ? 'warn' : ''] : null;
  };
  const dated = rows.filter(r => recDate(r[1])).length > rows.length / 2, plain = (r) => r[1].replace(' · ', ', ');
  const pic = cat.obj, flags = dated ? sorted.map(flag) : [], look = flags.filter(f => f && f[1]).length;
  // The date, the name, and what needs a look. Where it was made is said, and written on the record itself
  const line = (r) => {
    const f = flag(r), go = { key: rows.indexOf(r), title: r[0], onClick: () => open(r) }, v = /^vital:/.test(r[4]) && vitalNow(r[4].slice(6));
    const aria = `${r[0]}, ${plain(r)}${f && !plain(r).toLowerCase().endsWith(f[0].toLowerCase()) ? `, ${f[0]}` : ''}`;
    if (v) return <MRow {...go} pic={v.obj} sub={<>{plain(r)}{f && <span className={f[1]}><br />{f[0]}</span>}</>} chev end={<Spark series={v.series} band={v.band} />} ariaLabel={aria} />;
    if (dated) return <MRow {...go} lead={<RecLeaf words={r[1]} />} sub={f ? f[0] : !recDate(r[1]) && plain(r)} tone={f && f[1]} ariaLabel={aria} />;
    const face = params.id === 'contacts' && window.DB.faceOf(r[0]), thing = face || (EH_PICS.find(([re]) => re.test(r[0])) || [])[1] || pic;
    return <MRow {...go} lead={<Avatar pic={thing} />} sub={plain(r)} ariaLabel={aria} />;
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={cat.title} trailing={rows.length > 0 && <MIconBtn icon="three-dots" onClick={() => setMenu(true)} ariaLabel="More" />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: az ? 'sort-down' : 'sort-alpha-down', label: az ? 'Newest first' : 'Sort A to Z', onClick: () => setAz(!az) },
        { icon: 'share', label: 'Share all', onClick: () => nav.push('share', { what: cat.title, span: shareSpan(params.id, rows.map(r => r[1])) }) },
      ]} />}
      <div className="scroll">
        {look > 0 && <><Dial size={208} parts={flags.map(f => (f ? (f[1] ? 'watch' : 'todo') : 'done'))} label={`${look} of ${rows.length} ${look > 1 ? 'need' : 'needs'} a look`}>
          <Obj name={pic} size={52} /><span className="n">{look}</span><span className="s">{look > 1 ? 'need' : 'needs'} a look</span>
        </Dial><div className="gap-l" /></>}
        {rows.length ? <Slab>
          {sorted.map(line)}
        </Slab> : <StateEmpty obj="records" title="Nothing here yet" actionLabel="Add a record" onAction={() => nav.push('upload')}>Take a photo of a paper and save it here.</StateEmpty>}
      </div>
      {rows.length > 0 && <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => (own ? setLog(true) : nav.push('upload'))}>{own ? 'Log a reading' : 'Add a record'}</MButton></Foot>}
      {log && <LogSheet nav={nav} onClose={() => setLog(false)} />}
    </>
  );
}

// A measured value on a ring, and the lab's target in plain words. scale: [min, max, from, to]
const labGauge = (text, scale) => { const n = parseFloat(text), [min, max, lo, hi] = scale || []; return scale ? { value: isNaN(n) ? undefined : n, min, max, lo: lo > min ? lo : undefined, hi: hi < max ? hi : undefined } : {}; };
const labTarget = (v) => v.ref.replace(v.unit, '').replace('Optimal: ', '').replace('< ', 'below ').replace('> ', 'above ');

function ScreenLabDetail({ nav, params }) {
  const { LABS, labSummary } = window.DB, lab = LABS.find(l => l.id === (params.id || 'lipid')) || LABS[0], sum = labSummary(lab);
  const { top, flagged } = sum, n = flagged.length, all = lab.values.length, rest = [...flagged.filter(v => v !== top), ...lab.values.filter(v => !flagged.includes(v))];
  const word = (v) => flagged.includes(v) && [v.flag, (v.note || '').toLowerCase()].filter(Boolean).join(', ');
  const asks = flagged.filter(v => !/not checked/i.test(v.flag)).length;   // one that nobody compared with the paper yet is not a question for a doctor
  const [menu, setMenu] = useState(false);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={lab.title} sub={`${lab.lab}, ${lab.date}`} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: 'download', label: 'Download PDF', onClick: () => nav.toast('PDF saved', 'download') },
        { icon: 'stethoscope', label: lab.ask ? 'Talk to a doctor' : 'Talk to a heart doctor', onClick: () => nav.push('specialtyDocs', { spec: lab.ask || 'Cardiology' }) },
      ]} />}
      <div className="scroll">
        {top ? <>
          <h2 className="say center">{!asks ? 'Compare it with the paper' : all > 1 ? `${asks} of ${all} ${asks > 1 ? 'results need' : 'results needs'} a look` : 'Ask your doctor what it means'}</h2>
          {asks > 0 && asks < n && <p className="muted center">{n - asks} more to compare with the paper</p>}
          <div className="gap-s" />
          <Dial size={220} tone="watch" {...labGauge(top.val, top.scale)} label={`${top.name}, ${top.val} ${top.unit}`}><span className="s">{top.name}</span><span className="n">{top.val}</span><span className="s">{top.unit}</span></Dial>
          <p className="center gap-t"><span className="warn strong">{word(top)}</span><br /><span className="muted">Target {labTarget(top)}</span></p>
        </> : <Dial size={208} parts={lab.values.map(() => 'done')}><Obj name="lab" size={64} /><span className="t">{sum.long}</span></Dial>}
        {rest.length > 0 && <><div className="gap-l" /><Rings cols={rest.length > 3 ? 2 : 3} items={rest.map(v => ({ ...labGauge(v.val, v.scale), n: v.val, u: v.unit, label: v.name.replace(' / ', '/'), tone: word(v) ? 'watch' : 'done', s: <>{word(v) && <>{word(v)}<br /></>}<span className="muted">{labTarget(v)}</span></>, aria: `${v.name} ${v.val} ${v.unit}. ${word(v) || 'In range'}, target ${labTarget(v)}` }))} /></>}
        {lab.own && <p className="small muted center gap-t">You added this one yourself.</p>}
        {lab.by && <MDisclosure><KV rows={[['Reviewed by', lab.by], ['Lab reference', lab.ref.replace('-', '\u2011')]]} /></MDisclosure>}
        {lab.paper && <><SectionLabel>Also on the paper</SectionLabel><Slab><KV rows={lab.paper} /></Slab></>}
      </div>
      <Foot><MButton block onClick={() => nav.push('share', { what: lab.title, span: shareSpan('labs', [lab.date]) })}>Share with a doctor</MButton></Foot>
    </>
  );
}

function ScreenShare({ nav, params }) {
  const A = useAbha(), { DOCTORS } = window.DB, [pick, setPick] = useState(params.pick || 'rao'), [expiry, setExpiry] = useState(params.expiry || '7 days');
  const doc = DOCTORS.find(d => d.id === pick) || DOCTORS[0], what = params.what || 'Lipid Panel', span = params.span || shareSpan('labs', ['10 Jun 2026']);
  const kind = hiWords(span.hiTypes).replace(/^[A-Z](?=[a-z])/, (x) => x.toLowerCase()), days = span.from === span.to ? span.from : `${span.from} to ${span.to}`;
  const offer = [...DOCTORS.filter(d => d.id === params.pick), ...DOCTORS.filter(d => d.id !== params.pick)].slice(0, 3);   // the doctor it was made for comes first
  const share = () => {
    if (window.NetSim.offline) { nav.toast('You are offline. Nothing was shared', 'cloud-slash'); return; }
    A.share(doc, { ...span, expiry }); nav.pop(); nav.toast(`${doc.name} can see it for ${expiry}`, 'share', { label: 'View', go: ['abhaConsent', { tab: 'active' }] });
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={`Share ${what}`} />
      <div className="scroll">
        <Way at={0} ride="report" from={{ name: 'You', t: 'You' }} to={{ name: doc.name, icon: 'person', t: doc.name, s: doc.hospital }} label={`From you to ${doc.name}, ${doc.spec}, ${doc.hospital}. They can view, not download or change. Nothing is shared yet`} />
        <p className="center gap-t">{params.says || `Every ${kind} dated ${days}`}</p>
        {span.none && <p className="small muted center">A record without a date counts as of today.</p>}
        <div className="gap-m" />
        <div role="group" aria-label="Share with"><Keys big items={offer.map(d => ({ obj: window.DB.faceOf(d.name), label: d.name.replace(/^Dr\. \S+ /, 'Dr. '), aria: `${d.name}, ${d.spec}, ${d.hospital}`, on: pick === d.id, onClick: () => setPick(d.id) }))} /></div>
        <div className="gap-m" />
        <MSeg label="Access ends after" options={['24 hours', '7 days', '30 days']} value={expiry} onChange={setExpiry} />
        <div className="gap-m" />
        <Signs items={[{ icon: 'eye', t: 'View only' }, { icon: 'x-circle', t: 'Stop any time' }]} />
      </div>
      <Foot note="What was seen cannot be taken back"><MButton block onClick={share}>Share for {expiry}</MButton></Foot>
    </>
  );
}

Object.assign(window, { shareSpan, recDate, RecLeaf, labGauge, ScreenEhr, ScreenCat, ScreenLabDetail, ScreenShare });

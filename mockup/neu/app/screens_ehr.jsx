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
  return (
    <>
      <MLargeHead title="Records" trailing={<MIconBtn icon="plus-lg" ariaLabel="Add a record" onClick={() => nav.push('upload')} />} />
      <div className="scroll">
        {!online && <OfflineBar updated={syncedAt} onRetry={refresh} checking={busy} />}
        {booting ? <StateLoading label="Opening your records…" rows={4} /> : <>
          <MSearch placeholder={`Search ${total} records`} onOpen={() => nav.push('search', { scope: 'record' })} />
          <div className="gap-l" />
          <Keys items={[...REC_GROUPS.filter(g => !g.app).map(g => ({ icon: g.icon, label: g.short, aria: `${g.short}, ${count(g)} records`, onClick: () => nav.push('recGroup', { id: g.id }) })),
            { icon: 'body', label: 'Body', aria: 'Records by body part', onClick: () => nav.push('anatomy') }]} />
          <SectionLabel action="All" onAction={() => nav.push('activity')}>New</SectionLabel>
          <Slab>
            <MRow icon="file-earmark-text" title={lipid.title} sub={sum.state === 'normal' ? lipid.lab : `${lipid.date}, ${sum.long}`} tone={sum.state === 'normal' ? '' : 'warn'} onClick={() => nav.push('labDetail', { id: 'lipid' })} />
            <MRow icon="share" title="Shared with Dr. Rao" sub="Ends in 7 days" onClick={() => nav.push('abhaConsent', { tab: 'active' })} />
          </Slab>
          <SectionLabel>More</SectionLabel>
          <Slab>
            {A.linked ? <>
              <MRow icon="link-45deg" title="From ABHA" value={A.records.length} onClick={() => nav.push('abhaRecords')} />
              <MRow icon="qr-code-scan" title="Check in at a counter" onClick={() => nav.push('abhaScan')} />
            </> : <MRow icon="link-45deg" title="Link your ABHA" sub="Brings in records from other hospitals" onClick={() => nav.push('abhaHub')} />}
            <MRow icon={app.icon} title={app.short} value={count(app)} onClick={() => nav.push('recGroup', { id: app.id })} />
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

// ── One category ──────────────────────────────────────────────────────
function ScreenCat({ nav, params }) {
  const { REC_CATS, CAT_RECORDS, LABS, labSummary, clinicalState } = window.DB;
  const cat = REC_CATS.find(c => c.id === params.id) || { title: params.title || 'Records' };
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
    return s.state && !['normal', 'resolved'].includes(s.state) ? [s.long, s.state === 'abnormal' ? 'bad' : s.state === 'borderline' ? 'warn' : ''] : null;
  };
  const sub = (r, f) => { const text = r[1].replace(' · ', ', '), word = f && f[0].toLowerCase(); return word && !text.toLowerCase().endsWith(word) ? <>{text}, <span className={f[1]}>{word}</span></> : text; };   // the date stays, also when something needs a look
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={cat.title} trailing={rows.length > 0 && <MIconBtn icon="three-dots" onClick={() => setMenu(true)} ariaLabel="More" />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: az ? 'sort-down' : 'sort-alpha-down', label: az ? 'Newest first' : 'Sort A to Z', onClick: () => setAz(!az) },
        { icon: 'share', label: 'Share all', onClick: () => nav.push('share', { what: cat.title, span: shareSpan(params.id, rows.map(r => r[1])) }) },
      ]} />}
      <div className="scroll">
        {rows.length ? <Slab>
          {sorted.map((r) => { const f = flag(r); return <MRow key={rows.indexOf(r)} title={r[0]} sub={sub(r, f)} onClick={() => open(r)} />; })}
        </Slab> : <StateEmpty icon="folder2" title="Nothing here yet" actionLabel="Add a record" onAction={() => nav.push('upload')}>Take a photo of a paper and save it here.</StateEmpty>}
      </div>
      {rows.length > 0 && <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => (own ? setLog(true) : nav.push('upload'))}>{own ? 'Log a reading' : 'Add a record'}</MButton></Foot>}
      {log && <LogSheet nav={nav} onClose={() => setLog(false)} />}
    </>
  );
}

function ScreenLabDetail({ nav, params }) {
  const { LABS, labSummary, clinicalState } = window.DB, lab = LABS.find(l => l.id === (params.id || 'lipid')) || LABS[0], sum = labSummary(lab);
  const flagged = (v) => sum.flagged.includes(v), sorted = [...lab.values].sort((a, b) => flagged(b) - flagged(a));
  const [menu, setMenu] = useState(false);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={lab.title} sub={`${lab.lab}, ${lab.date}`} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: 'download', label: 'Download PDF', onClick: () => nav.toast('PDF saved', 'download') },
        { icon: 'stethoscope', label: lab.ask ? 'Talk to a doctor' : 'Talk to a heart doctor', onClick: () => nav.push('specialtyDocs', { spec: lab.ask || 'Cardiology' }) },
      ]} />}
      <div className="scroll">
        <h2 className="say">{sum.flagged.length ? (lab.values.length === 1 ? 'This one needs a look' : `${sum.flagged.length} of ${lab.values.length} ${sum.flagged.length > 1 ? 'need' : 'needs'} a look`) : sum.long}</h2>
        {(sum.top || lab.own) && <p className="muted">{sum.top ? `${sum.top.name}, ${(sum.top.flag || 'not reviewed').toLowerCase()}. Ask your doctor what it means for you.` : 'You added this one yourself.'}</p>}
        <div className="gap-l" />
        <Slab>
          {sorted.map(v => {
            const [mn, mx, lo, hi] = v.scale || [0, parseFloat(v.val) * 2, 0, parseFloat(v.val) * 2], st = clinicalState(v.flag), n = parseFloat(v.val);
            return (
              <div className="lab" key={v.name}>
                <div className="spread"><span className="t">{v.name}</span><span className={`v ${st === 'abnormal' ? 'bad' : flagged(v) ? 'warn' : ''}`}>{v.val}{v.unit && <small>{v.unit}</small>}</span></div>
                {!isNaN(n) && <Range small value={n} min={mn} max={mx} lo={lo} hi={hi} label={`${v.val} ${v.unit}, ${v.flag}. ${v.ref}`} />}
                <span className="small muted">{flagged(v) && !v.note && <span className={st === 'abnormal' ? 'bad' : 'warn'}>{v.flag}. </span>}{v.ref.replace('Optimal: < ', 'Target below ').replace('Optimal: > ', 'Target above ').replace('Optimal: ', 'Target ')}{v.note && `. ${v.note}`}</span>
              </div>
            );
          })}
        </Slab>
        {lab.by && <p className="small muted gap-t">Reviewed by {lab.by}. Lab reference {lab.ref.replace('-', '\u2011')}</p>}
        {lab.paper && <><SectionLabel>Also on the paper</SectionLabel><Slab><KV rows={lab.paper} /></Slab></>}
      </div>
      <Foot><MButton block onClick={() => nav.push('share', { what: lab.title, span: shareSpan('labs', [lab.date]) })}>Share with a doctor</MButton></Foot>
    </>
  );
}

function ScreenShare({ nav, params }) {
  const A = useAbha(), { DOCTORS } = window.DB, [pick, setPick] = useState('rao'), [expiry, setExpiry] = useState('7 days');
  const doc = DOCTORS.find(d => d.id === pick) || DOCTORS[0], what = params.what || 'Lipid Panel', span = params.span || shareSpan('labs', ['10 Jun 2026']);
  const share = () => {
    if (window.NetSim.offline) { nav.toast('You are offline. Nothing was shared', 'cloud-slash'); return; }
    A.share(doc, { ...span, expiry }); nav.pop(); nav.toast(`${doc.name} can see it for ${expiry}`, 'share', { label: 'View', go: ['abhaConsent', { tab: 'active' }] });
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={`Share ${what}`} />
      <div className="scroll">
        <SectionLabel>With</SectionLabel>
        <Slab choice="Share with">{DOCTORS.slice(0, 3).map(d => <MRow key={d.id} lead={<Avatar>{d.initials}</Avatar>} title={d.name} sub={`${d.spec}, ${d.hospital}`} picked={pick === d.id} onClick={() => setPick(d.id)} />)}</Slab>
        <SectionLabel>For</SectionLabel>
        <MSeg label="Access ends after" options={['24 hours', '7 days', '30 days']} value={expiry} onChange={setExpiry} />
        <p className="small muted gap-t">This covers every {hiWords(span.hiTypes).replace(/^[A-Z](?=[a-z])/, (x) => x.toLowerCase())} dated {span.from === span.to ? span.from : `${span.from} to ${span.to}`}.{span.none && ' A record without a date counts as of today.'} {doc.name} can view, not download or change. You can stop sharing any time, but not undo what was already seen.</p>
      </div>
      <Foot><MButton block onClick={share}>Share for {expiry}</MButton></Foot>
    </>
  );
}

Object.assign(window, { shareSpan, ScreenEhr, ScreenCat, ScreenLabDetail, ScreenShare });

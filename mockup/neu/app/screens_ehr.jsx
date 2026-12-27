// screens_ehr.jsx — vault home (light hub), category list, lab detail, share.
// Upload/OCR lives in screens_upload.jsx; group drill-ins in screens_vault2.jsx.

const { useState, useEffect } = React;

function ScreenEhr({ nav }) {
  const { REC_CATS, REC_GROUPS } = window.DB;
  const A = useAbha();
  const P = usePatient();
  const p = P.active;
  const catById = id => REC_CATS.find(c => c.id === id);
  // Vault landing shows four common types first; the rest live behind a
  // collapsed disclosure so this tab scans as lightly as Home and Doctors.
  const [allCats, setAllCats] = useState(false);
  const online = useOnline();
  const [booting, setBooting] = useState(true);
  const [syncedAt, setSyncedAt] = useState('today, 9:41 AM');
  const [refreshing, setRefreshing] = useState(false);
  useEffect(() => { const t = setTimeout(() => setBooting(false), 700); return () => clearTimeout(t); }, []);
  const refresh = () => {
    if (window.NetSim.offline) { nav.toast("Can't sync while offline — showing records saved on this device", 'cloud-slash'); return; }
    setRefreshing(true);
    setTimeout(() => { setRefreshing(false); setSyncedAt('just now'); nav.toast('Vault synced over ABDM', 'check-circle-fill'); }, 1100);
  };
  const COMMON = ['dx', 'meds', 'op', 'hosp'];
  const groupCount = g => g.ids.map(catById).filter(Boolean).reduce((a, c) => a + c.n, 0);
  const groupRow = g => (
    <MRow key={g.id} leading={<Obj src={g.img} size={34} />} title={g.short}
      sub={`${groupCount(g)} records${g.app ? ' · in-app' : ''}`} onClick={() => nav.push('recGroup', { id: g.id })} />
  );
  const byId = id => REC_GROUPS.find(g => g.id === id);
  return (
    <React.Fragment>
      <MLargeHead greeting="Vault · Powered by ABHA" title="Health Records" trailing={<MIconBtn icon="upload" obj="assets/obj/upload.webp" ariaLabel="Add to vault" onClick={() => nav.push('upload')} />} />
      <div className="scroll lh">
        <PatientChip nav={nav} style={{ marginBottom: 14 }} />
        {!online && <React.Fragment><OfflineBar updated={syncedAt} onRetry={refresh} checking={refreshing}>Saved records stay readable. Sync, upload and sharing wait.</OfflineBar><div className="spacer-12" /></React.Fragment>}
        {!P.isSelf ? (
          <PatientUnavailable title={`${p.first}'s records aren't loaded in this demo`} icon="folder2-open"
            action={`Open ${p.first}'s vault summary`} onAction={() => nav.push('familyMember', { n: p.name, r: `${p.rel}${p.age ? ' · ' + p.age : ''}`, tone: p.tone, i: p.initials, score: p.score })}>
            {p.records} records sit in {p.first}'s vault and your guardian access covers them — but this prototype only carries record data for your own vault.
          </PatientUnavailable>
        ) : booting ? <StateLoading label="Opening your vault…" rows={4} /> : <React.Fragment>
        {(() => {
          const COLORS = { dx: 'var(--gl-heart)', meds: 'var(--gl-meds)', op: 'var(--gl-bp)', hosp: 'var(--gl-glucose)', imm: 'var(--gl-move)', well: 'var(--gl-temp)', docs: 'var(--gl-weight)', app: 'var(--fg-muted)' };
          const groups = REC_GROUPS.map(g => ({ ...g, n: groupCount(g), color: COLORS[g.id] || 'var(--fg-muted)' }));
          const total = groups.reduce((a, g) => a + g.n, 0);
          return (
            <React.Fragment>
              <section className="gl-card" aria-label="Records summary">
                <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <span className="gl-cap">Records</span>
                    <div className="gl-num" style={{ fontSize: 32, marginTop: 4 }}>{total}<small>across {groups.filter(g => g.n).length} types</small></div>
                  </div>
                  <AbhaMark size={36} />
                </div>
                <div style={{ margin: '12px 0 10px' }}>
                  <GSeg h={10} parts={groups.map(g => ({ v: g.n, color: g.color }))} label={groups.map(g => `${g.short} ${g.n}`).join(', ')} />
                </div>
                <StaleBadge source="ABDM" syncedAt={syncedAt} stale={!online} onRefresh={refresh} refreshing={refreshing} />
              </section>
              <div className="gl-gap" />
              {/* a button, not a field: a field that opens a page on focus would trap the Tab key here */}
              <button type="button" className="m-search" onClick={() => nav.push('search', { scope: 'record' })} style={{ width: '100%', minHeight: 47, border: 0, cursor: 'pointer', font: '400 14px var(--font-body)' }}>
                <I name="search" /><span style={{ flex: 1, minWidth: 0, textAlign: 'left' }}>Search records, prescriptions</span><I name="mic-fill" />
              </button>

              <div className="spacer-16" />
              <SectionLabel action="All" onAction={() => nav.push('activity')}>Recently added</SectionLabel>
              <MList>
                <MRow leading={<Obj src="assets/obj/upload.webp" size={34} />} title={(() => { const s = window.DB.labSummary((window.DB.LABS || []).find(l => l.id === 'lipid')); return <span className="row-title-chip"><span className="rtc-t">Lipid panel</span><ResultChip state={s.state} a11y={s.a11y}>{s.short}</ResultChip></span>; })()} sub="Uploaded today · Bluebird Labs" chev={false} onClick={() => nav.push('labDetail', { id: 'lipid' })} />
                <MRow leading={<Obj src="assets/obj/share.webp" size={34} />} title="Shared with Dr. Rao" sub="Cardiology · expires 7d" chev={false} onClick={() => nav.push('accessLog')} />
              </MList>

              <div className="spacer-16" />
              <SectionLabel>Browse</SectionLabel>
              <div className="gl-cats">
                {groups.map(g => (
                  <button key={g.id} type="button" className="gl-cat" onClick={() => nav.push('recGroup', { id: g.id })} aria-label={`${g.short}: ${g.n} records`}>
                    <span className="top"><img src={g.img} alt="" /><span className="gl-num" style={{ color: g.color }}>{g.n}</span></span>
                    <span className="lbl">{g.short}</span>
                  </button>
                ))}
                <button type="button" className="gl-cat" onClick={() => nav.push('anatomy')} aria-label="Body map: records by organ">
                  <span className="top"><img src="assets/obj/mannequin.webp" alt="" /><I name="chevron-right" style={{ color: 'var(--fg-muted)' }} /></span>
                  <span className="lbl">Body map</span>
                </button>
              </div>

              <div className="spacer-16" />
              <div className="gl-tiles">
                <button type="button" className="gl-tile" style={{ minHeight: 84, gridColumn: A.linked ? undefined : '1 / -1' }} onClick={() => nav.push(A.linked ? 'abhaRecords' : 'abhaHub')}>
                  <span className="gl-cap"><I name="folder-symlink-fill" style={{ color: 'var(--gl-meds)', marginRight: 5 }} />ABHA-linked</span>
                  <span className="gl-num">{A.linked ? A.records.length : '—'}<small>{A.linked ? 'records' : 'link ABHA'}</small></span>
                </button>
                {A.linked && (
                  <button type="button" className="gl-tile" style={{ minHeight: 84 }} onClick={() => nav.push('abhaScan')}>
                    <span className="gl-cap"><I name="qr-code-scan" style={{ color: 'var(--gl-meds)', marginRight: 5 }} />Scan &amp; Share</span>
                    <span className="sub" style={{ color: 'var(--fg-1)', fontSize: 14 }}>OPD check-in</span>
                  </button>
                )}
              </div>
            </React.Fragment>
          );
        })()}
        </React.Fragment>}
      </div>
    </React.Fragment>
  );
}

// ── One category (record list) ────────────────────────────────────────
function ScreenCat({ nav, params }) {
  const { REC_CATS, CAT_RECORDS } = window.DB;
  const cat = REC_CATS.find(c => c.id === params.id) || { title: params.title || 'Records', n: 6 };
  const rows = CAT_RECORDS[params.id] || [['Record', 'Today', 'Saved', 'gray']];
  const [sort, setSort] = useState('new');
  const [menu, setMenu] = useState(false);
  const sorted = sort === 'az' ? [...rows].sort((a, b) => a[0].localeCompare(b[0])) : rows;

  const open = (r, i) => {
    const go = r[4];
    if (go && go.startsWith('lab:')) return nav.push('labDetail', { id: go.slice(4) });
    if (go && go.startsWith('vital:')) return nav.push('vitalDetail', { metric: go.slice(6) });
    nav.push('recordDetail', { cat: params.id, i: rows.indexOf(r) });
  };

  const tones = { green: 'green', amber: 'amber', red: 'red', blue: 'blue', purple: 'purple', teal: 'teal' };
  // Rows that point at a full lab report show the status derived from that
  // report's own result rows, so list and detail can never disagree.
  const rowStatus = (r) => {
    const go = r[4];
    if (go && go.startsWith('lab:')) {
      const lab = (window.DB.LABS || []).find(l => l.id === go.slice(4));
      if (lab) { const s = window.DB.labSummary(lab); return { label: s.short, state: s.state, a11y: s.a11y, derived: true }; }
    }
    return { label: r[2], state: window.DB.clinicalState(r[2]), tone: tones[r[3]] || 'gray' };
  };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={cat.title} trailing={<MIconBtn icon="filter" onClick={() => setMenu(true)} ariaLabel="Sort" />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: 'sort-down', label: 'Newest first', onClick: () => setSort('new') },
        { icon: 'sort-alpha-down', label: 'A to Z', onClick: () => setSort('az') },
        { divider: true },
        { icon: 'share', label: 'Share whole category', onClick: () => nav.push('share', { what: cat.title }) },
      ]} />}
      <div className="scroll">
        <p className="muted" style={{ fontSize: 13, margin: '0 0 12px' }}>{rows.length} records · {sort === 'az' ? 'A to Z' : 'newest first'}</p>
        <MList>
          {sorted.map((r, i) => {
            const st = rowStatus(r);
            // Derived-status rows put the chip on the title line so the
            // provider · date metadata keeps the full row width on one line.
            return st.derived ? (
              <MRow key={i} icon={cat.icon || 'file-earmark-medical'} iconTone={tones[r[3]] || 'gray'} onClick={() => open(r, i)}
                title={<span className="row-title-chip"><span className="rtc-t">{r[0]}</span><ResultChip state={st.state} a11y={st.a11y}>{st.label}</ResultChip></span>}
                sub={<span style={{ whiteSpace: 'nowrap' }}>{r[1]}</span>} />
            ) : st.state ? (
              <MRow key={i} icon={cat.icon || 'file-earmark-medical'} iconTone={tones[r[3]] || 'gray'} title={r[0]} sub={r[1]}
                trailing={<ResultChip state={st.state}>{st.label}</ResultChip>} onClick={() => open(r, i)} />
            ) : (
              <MRow key={i} icon={cat.icon || 'file-earmark-medical'} iconTone={tones[r[3]] || 'gray'} title={r[0]} sub={r[1]}
                trailingStrong={st.label} onClick={() => open(r, i)} />
            );
          })}
        </MList>
        <div className="spacer-16" />
        <MButton variant="secondary" block icon="upload" onClick={() => nav.push('upload')}>Add to {cat.title.toLowerCase()}</MButton>
      </div>
    </React.Fragment>
  );
}

function ScreenLabDetail({ nav, params }) {
  const lab = window.DB.LABS.find(l => l.id === (params.id || 'lipid')) || window.DB.LABS[0];
  const sum = window.DB.labSummary(lab);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={lab.title} trailing={<MIconBtn icon="share" ariaLabel="Share record" onClick={() => nav.push('share', { what: lab.title })} />} />
      <div className="scroll">
        <div className="m-card" style={{ marginBottom: 12 }}>
          <div style={{ display: 'flex', gap: 12, alignItems: 'center', marginBottom: 8 }}>
            <span className="ico tone-blue" style={{ width: 44, height: 44, borderRadius: 14, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 20 }}><I name="clipboard2-pulse-fill" /></span>
            <div style={{ flex: 1 }}>
              <p style={{ fontSize: 11, color: 'var(--fg-muted)', textTransform: 'uppercase', letterSpacing: '0.08em', fontWeight: 700, margin: 0 }}>Lab result</p>
              <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 18, margin: 0 }}>{lab.lab}</h2>
            </div>
          </div>
          <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: 8, marginBottom: 6 }}>
            <span role="status" aria-label={sum.a11y}><ResultChip state={sum.state} style={{ whiteSpace: 'nowrap' }}>{sum.long}</ResultChip></span>
          </div>
          {sum.top && <p style={{ fontSize: 13, fontWeight: 600, color: 'var(--fg-1)', margin: '0 0 6px' }}>{window.DB.labRowLine(sum.top)}</p>}
          <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: 0 }}>Collected {lab.date} · Reviewed by Dr. A. Rao · Ref #LP-22841</p>
        </div>

        <section className="gl-card gl-labs" aria-label="Values">
          {lab.values.map(v => {
            const cs = window.DB.clinicalState(v.flag);
            const [mn, mx, lo, hi] = v.scale || [0, parseFloat(v.val) * 2, 0, parseFloat(v.val) * 2];
            return (
              <div className="gl-lab" key={v.name}>
                <div className="gl-lab-top"><span className="n">{v.name}</span><span className="gl-num">{v.val}{v.unit && <small>{v.unit}</small>}</span></div>
                <GRange value={parseFloat(v.val)} min={mn} max={mx} lo={lo} hi={hi} tone={cs === 'abnormal' ? 'bad' : cs === 'borderline' ? 'warn' : 'ok'} label={`${v.name} ${v.val} ${v.unit}. ${v.ref}. ${v.flag}`} />
                <div className="gl-lab-foot"><span>{v.ref.replace('Optimal: ', 'Target ')}</span>{cs ? <ResultChip state={cs}>{v.flag}</ResultChip> : <span>{v.flag}</span>}</div>
              </div>
            );
          })}
        </section>
        <div className="spacer-12" />
        {sum.top && <MBanner tone="warn" title={sum.flagged.length > 1 ? 'Values to watch' : 'One value to watch'}>{sum.top.name}: {sum.top.flag || 'unreviewed'}. Review with your clinician.</MBanner>}
        <div className="spacer-12" />
        <button className="method-card" onClick={() => nav.push('specialtyDocs', { spec: 'Cardiology' })} style={{ marginBottom: 12 }}>
          <Obj src="assets/obj/heart.webp" size={40} />
          <div style={{ flex: 1 }}><p className="mc-t">Discuss with a cardiologist</p><p className="mc-s">12 specialists · video from ₹450</p></div>
          <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
        </button>
        <div style={{ display: 'flex', gap: 8 }}>
          <MButton variant="primary" icon="share" block onClick={() => nav.push('share', { what: lab.title })}>Share with a doctor</MButton>
          <MButton variant="secondary" icon="download" ariaLabel="Download PDF" onClick={() => nav.toast('Downloaded PDF', 'download')} />
        </div>
      </div>
    </React.Fragment>
  );
}

// ScreenUpload moved to screens_upload.jsx — review-first OCR flow.

function ScreenShare({ nav, params }) {
  const { DOCTORS } = window.DB;
  const [pick, setPick] = useState('rao');
  const [expiry, setExpiry] = useState('7 days');
  const doc = DOCTORS.find(d => d.id === pick) || DOCTORS[0];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Share securely" />
      <div className="scroll">
        <SectionLabel>Sharing</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow icon="file-earmark-medical-fill" iconTone="blue" title={params.what || 'Lipid Panel'} sub="1 record selected" chev={false} right={<MStatus tone="blue" dot={false}>Selected</MStatus>} />
        </MList>

        <SectionLabel>With</SectionLabel>
        <div className="stack-10" style={{ marginBottom: 16 }}>
          {DOCTORS.slice(0, 3).map(d => (
            <button key={d.id} className="card-soft tap pick" aria-pressed={pick === d.id} style={{ display: 'flex', gap: 12, alignItems: 'center', width: '100%', textAlign: 'left' }} onClick={() => setPick(d.id)}>
              <Avatar tone={d.tone} size={42} radius={13}>{d.initials}</Avatar>
              <div style={{ flex: 1 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, margin: 0, color: 'var(--fg-1)' }}>{d.name}</p>
                <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{d.spec} · {d.hospital}</p>
              </div>
              <Tick on={pick === d.id} />
            </button>
          ))}
        </div>

        <SectionLabel>Access expires after</SectionLabel>
        <div className="spacer-8" />
        <MSeg options={['24 hours', '7 days', '30 days']} value={expiry} onChange={setExpiry} />
        <div className="spacer-16" />
        <div className="m-card plain-card" style={{ marginBottom: 16 }}>
          <p className="plain-title"><I name="chat-left-text-fill" />What this means</p>
          <PlainRow icon="person-badge-fill">You’re sharing <b>{params.what || 'Lipid Panel'}</b> with <b>{doc.name}</b> ({doc.spec} · {doc.hospital}).</PlainRow>
          <PlainRow icon="eye-fill"><b>View only</b> — no download or edit. Ends after <b>{expiry}</b>.</PlainRow>
          <PlainRow icon="shield-slash-fill">Revoke any time. It can’t recall what was already viewed or saved.</PlainRow>
        </div>
        <MButton variant="primary" block icon="shield-lock-fill" onClick={() => { if (window.NetSim.offline) { nav.toast('You’re offline — no link was created. Try again when connected.', 'cloud-slash'); return; } nav.pop(); nav.toast(`Shared with ${doc.name} · expires in ${expiry}`, 'check-circle-fill', { label: 'Receipt', go: ['accessLog', {}] }); }}>Generate secure link</MButton>
        <p className="muted center" style={{ fontSize: 11.5, marginTop: 10, lineHeight: 1.55 }}>Nothing is shared until you generate the link. Views show in your <button type="button" className="link-inline" onClick={() => nav.push('accessLog')}>access log</button>.</p>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenEhr, ScreenCat, ScreenLabDetail, ScreenShare });

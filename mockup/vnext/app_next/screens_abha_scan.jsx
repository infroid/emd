// screens_abha_scan.jsx — Scan & Share (QR OPD registration), ABHA-linked
// records (care contexts), and linked facilities (HIPs).

const { useState: useScanState, useEffect: useScanEffect } = React;

// ── Scan & Share ───────────────────────────────────────────────────────
function ScreenAbhaScan({ nav }) {
  const A = useAbha(); const { tr } = A; const id = A.identity;
  const [stage, setStage] = useScanState('scan'); // scan | confirm | issuing | token
  const fac = { name: 'Manipal Hospital', dept: tr('General Medicine OPD', 'सामान्य चिकित्सा OPD'), city: 'Bengaluru', token: 'A-142', counter: '07', queue: 3, wait: tr('~12 min', '~12 मिनट') };

  useScanEffect(() => { if (stage === 'scan') { const t = setTimeout(() => setStage('confirm'), 2100); return () => clearTimeout(t); } }, [stage]);
  useScanEffect(() => { if (stage === 'issuing') { const t = setTimeout(() => setStage('token'), 1500); return () => clearTimeout(t); } }, [stage]);

  // Token result — a light success screen
  if (stage === 'token') {
    const shareItems = [
      ['person-fill', tr('Name', 'नाम')], ['123', tr('ABHA number', 'ABHA नंबर')],
    ];
    return (
      <React.Fragment>
        <div style={{ background: 'linear-gradient(160deg, #2563eb, #1e40af)', padding: '44px 20px 26px', color: '#fff', position: 'relative', overflow: 'hidden' }}>
          <div className="dotgrid" style={{ position: 'absolute', inset: 0, opacity: .16 }} />
          <MHeader variant="transparent" leading={<MBack light onClick={() => nav.pop()} />} title={tr('Registered', 'पंजीकृत')} />
          <div style={{ position: 'relative', textAlign: 'center', marginTop: 6 }}>
            <span style={{ display: 'inline-flex', alignItems: 'center', gap: 6, padding: '4px 12px', borderRadius: 99, background: 'rgba(255,255,255,.18)', fontSize: 11, fontWeight: 700, letterSpacing: '.06em', textTransform: 'uppercase' }}><I name="check-circle-fill" /> {tr('OPD token issued', 'OPD टोकन जारी')}</span>
            <div className="abha-token-num" style={{ color: '#fff', margin: '14px 0 2px' }}>{fac.token}</div>
            <p style={{ fontSize: 14, color: 'rgba(255,255,255,.92)', margin: 0, fontWeight: 600 }}>{fac.name} · {fac.dept}</p>
          </div>
        </div>
        <div className="scroll">
          <div className="m-card" style={{ border: '1px solid var(--border-1)', marginBottom: 14 }}>
            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 8, textAlign: 'center' }}>
              {[[tr('Counter', 'काउंटर'), fac.counter], [tr('In queue', 'कतार में'), fac.queue + ''], [tr('Est. wait', 'अनुमानित'), fac.wait]].map(([k, v]) => (
                <div key={k}><div style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 20, color: 'var(--fg-1)' }}>{v}</div><div style={{ fontSize: 11, color: 'var(--fg-muted)', marginTop: 2 }}>{k}</div></div>
              ))}
            </div>
          </div>
          <MBanner tone="success" title={tr('No forms, no queue', 'न फॉर्म, न कतार')}>{tr('Your ABHA profile was shared with the registration desk. Walk up to counter 07 when your token shows.', 'आपकी ABHA प्रोफ़ाइल रजिस्ट्रेशन डेस्क को भेज दी गई। टोकन आने पर काउंटर 07 पर जाएँ।')}</MBanner>
          <div className="spacer-12" />
          <MBanner tone="info" title={tr('Records will auto-link', 'रिकॉर्ड स्वतः जुड़ेंगे')}>{tr("Today's prescription and any lab reports will link to your ABHA automatically.", 'आज की पर्ची और लैब रिपोर्ट आपके ABHA से अपने-आप जुड़ जाएँगी।')}</MBanner>
          <div className="spacer-16" />
          <MButton variant="primary" block icon="folder-symlink-fill" onClick={() => nav.replace('abhaRecords')}>{tr('View linked records', 'जुड़े रिकॉर्ड देखें')}</MButton>
          <div className="spacer-8" />
          <MButton variant="ghost" block onClick={() => nav.pop()}>{tr('Done', 'हो गया')}</MButton>
        </div>
      </React.Fragment>
    );
  }

  return (
    <React.Fragment>
      <div className="abha-scan">
        <div style={{ position: 'relative', zIndex: 3, display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '42px 16px 8px' }}>
          <button className="m-iconbtn ghost" style={{ color: '#fff', background: 'rgba(255,255,255,.12)' }} onClick={() => nav.pop()} aria-label="Close"><I name="x-lg" /></button>
          <span style={{ color: '#fff', fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, whiteSpace: 'nowrap' }}>{tr('Scan & Share', 'स्कैन और शेयर')}</span>
          <button className="m-iconbtn ghost" style={{ color: '#fff', background: 'rgba(255,255,255,.12)' }} onClick={() => nav.toast(tr('Flash on', 'फ्लैश चालू'), 'lightning-charge-fill')} aria-label="Flash"><I name="lightning-charge" /></button>
        </div>

        <div className="abha-scan-view">
          {stage === 'issuing' ? (
            <div style={{ textAlign: 'center', color: '#fff' }}>
              <div className="abha-spin" style={{ margin: '0 auto 16px' }} />
              <p style={{ fontSize: 14, fontWeight: 600, margin: 0 }}>{tr('Registering at', 'यहाँ पंजीकरण')} {fac.name}…</p>
            </div>
          ) : (
            <div className="abha-scan-frame">
              <div className="qz"><QrMock size={176} seed="manipal-hospital-opd" fg="#8ea3b0" logo /></div>
              <span className="corner tl" /><span className="corner tr" /><span className="corner bl" /><span className="corner br" />
              <div className="abha-scan-line" />
            </div>
          )}
        </div>

        <div style={{ position: 'relative', zIndex: 3, textAlign: 'center', padding: '18px 24px 30px' }}>
          <p style={{ color: '#fff', fontSize: 14, fontWeight: 600, margin: '0 0 6px' }}>{stage === 'issuing' ? tr('Sharing your ABHA profile…', 'आपकी ABHA प्रोफ़ाइल भेजी जा रही है…') : tr("Point at the facility's ABHA QR code", 'सुविधा के ABHA QR की ओर इंगित करें')}</p>
          <p style={{ color: 'rgba(255,255,255,.6)', fontSize: 12, margin: 0 }}>{tr('Registration counters, pharmacies & labs', 'रजिस्ट्रेशन काउंटर, फार्मेसी व लैब')}</p>
        </div>
      </div>

      {stage === 'confirm' && (
        <BottomSheet title={`${tr('Share with', 'साझा करें')} ${fac.name}`} sub={`${fac.dept} · ${tr('Scan & Share', 'स्कैन और शेयर')}`} onClose={() => nav.pop()}>
          <button className="abha-mini" style={{ background: CARD_VARIANTS[A.tweaks.cardStyle].bg, marginBottom: 14 }} onClick={() => {}}>
            <div className="dotgrid" style={{ position: 'absolute', inset: 0, opacity: .14 }} />
            <div style={{ position: 'relative', flex: 1, textAlign: 'left' }}>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 15, color: '#fff', margin: 0 }}>{id.name}</p>
              <p style={{ fontFamily: 'var(--font-mono)', fontSize: 13, color: 'rgba(255,255,255,.9)', margin: '3px 0 0' }}>{id.number}</p>
            </div>
            <AbhaMark size={30} />
          </button>
          <p style={{ fontSize: 12, fontWeight: 700, color: 'var(--fg-muted)', textTransform: 'uppercase', letterSpacing: '.06em', margin: '0 0 8px' }}>{tr("You'll share", 'आप साझा करेंगे')}</p>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 7, marginBottom: 12 }}>
            {[tr('Name', 'नाम'), tr('ABHA number', 'ABHA नंबर'), tr('Gender', 'लिंग'), tr('Age 34', 'आयु 34'), tr('Mobile', 'मोबाइल')].map(x => (
              <span key={x} className="hi-chip" style={{ background: 'var(--bg-3)' }}><I name="check-lg" style={{ color: 'var(--emd-success)' }} />{x}</span>
            ))}
          </div>
          <MBanner tone="info">{tr('Only your ABHA profile is shared — no medical records or reports.', 'केवल आपकी ABHA प्रोफ़ाइल — कोई मेडिकल रिकॉर्ड नहीं।')}</MBanner>
          <div className="spacer-12" />
          <MButton variant="primary" block icon="send-fill" onClick={() => setStage('issuing')}>{tr('Share & get token', 'साझा करें व टोकन लें')}</MButton>
          <div className="spacer-8" />
          <MButton variant="ghost" block onClick={() => nav.pop()}>{tr('Cancel', 'रद्द करें')}</MButton>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

// ── ABHA-linked records (care contexts) ────────────────────────────────
function ScreenAbhaRecords({ nav }) {
  const A = useAbha(); const { tr } = A;
  const [fetching, setFetching] = useScanState(false);
  const recs = A.records;
  const fresh = recs.filter(r => r.fresh);
  const rest = recs.filter(r => !r.fresh);
  const RecRow = (r) => {
    const meta = (window.DB.HI_TYPES || {})[r.hiType] || { icon: 'file-earmark', tone: 'gray', label: r.hiType };
    return (
      <button key={r.id} className="method-card" onClick={() => r.go ? nav.push(...r.go) : nav.push('recordDetail', { cat: 'labs', title: r.title, sub: `${r.facility} · ${r.date}`, status: tr('Fetched', 'प्राप्त'), tone: 'teal' })}>
        <span className={`ico tone-${meta.tone} mc-ico`}><I name={meta.icon} /></span>
        <div style={{ flex: 1, minWidth: 0 }}>
          <p className="mc-t" style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{r.title}</p>
          <p className="mc-s">{r.facility} · {r.date}</p>
        </div>
        {r.fresh && <span className="m-status green" style={{ flexShrink: 0 }}><span className="dot" />{tr('New', 'नया')}</span>}
        <I name="chevron-right" style={{ color: 'var(--fg-muted)', flexShrink: 0 }} />
      </button>
    );
  };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Linked records', 'जुड़े रिकॉर्ड')}
        trailing={<MIconBtn icon="arrow-repeat" onClick={() => { setFetching(true); nav.toast(tr('Fetching from ABDM…', 'ABDM से ला रहे हैं…'), 'arrow-repeat'); setTimeout(() => setFetching(false), 1400); }} />} />
      <div className="scroll">
        <MBanner tone="info" title={tr('Fetched over ABDM', 'ABDM के माध्यम से')}>{tr('From ABDM hospitals and labs. Originals stay with the provider.', 'ABDM अस्पतालों व लैब से। मूल प्रदाता के पास रहते हैं।')}</MBanner>

        {fresh.length > 0 && (
          <React.Fragment>
            <div className="spacer-16" />
            <SectionLabel>{tr('New this week', 'इस सप्ताह नया')}</SectionLabel>
            <div className="stack-10">{fresh.map(RecRow)}</div>
          </React.Fragment>
        )}

        <div className="spacer-16" />
        <SectionLabel action={fetching ? tr('Syncing…', 'सिंक…') : null}>{tr('All records', 'सभी रिकॉर्ड')}</SectionLabel>
        <div className="stack-10">{rest.map(RecRow)}</div>

        <div className="spacer-16" />
        <MButton variant="secondary" block icon="hospital-fill" onClick={() => nav.push('abhaFacilities')}>{tr('Link another facility', 'एक और सुविधा जोड़ें')}</MButton>
      </div>
    </React.Fragment>
  );
}

// ── Linked facilities (Health Information Providers) ────────────────────
function ScreenAbhaFacilities({ nav }) {
  const A = useAbha(); const { tr } = A;
  const [hidden, setHidden] = useScanState(() => new Set());
  const [sheet, setSheet] = useScanState(null); // facility being viewed | 'link'
  const list = A.facilities.filter(f => !hidden.has(f.id));
  const nearby = [
    { id: 'nrb1', name: 'Cloudnine Hospital', type: tr('Hospital', 'अस्पताल'), city: 'Bengaluru', tone: 'purple', icon: 'hospital-fill' },
    { id: 'nrb2', name: 'Metropolis Labs', type: tr('Diagnostic lab', 'जाँच लैब'), city: 'Bengaluru', tone: 'green', icon: 'clipboard2-pulse-fill' },
    { id: 'nrb3', name: 'Practo Care Clinic', type: tr('Clinic', 'क्लिनिक'), city: 'Bengaluru', tone: 'blue', icon: 'heart-pulse-fill' },
  ];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Linked facilities', 'जुड़ी सुविधाएँ')}
        trailing={<MIconBtn icon="plus-lg" onClick={() => setSheet('link')} />} />
      <div className="scroll">
        <MBanner tone="info">{tr('Where your records are linked. Add more to pull your full history.', 'जहाँ आपके रिकॉर्ड जुड़े हैं। पूरा इतिहास लाने हेतु और जोड़ें।')}</MBanner>
        <div className="spacer-16" />
        <div className="stack-10">
          {list.map(f => (
            <button key={f.id} className="method-card" onClick={() => setSheet(f)}>
              <span className={`ico tone-${f.tone} mc-ico`}><I name={f.icon} /></span>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p className="mc-t" style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{f.name}</p>
                <p className="mc-s">{tr(f.type, f.type)} · {f.city} · {tr('synced', 'सिंक')} {f.sync}</p>
              </div>
              <div style={{ textAlign: 'right', flexShrink: 0 }}>
                <div style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 16, color: 'var(--fg-1)' }}>{f.records}</div>
                <div style={{ fontSize: 12, color: 'var(--fg-muted)' }}>{tr('records', 'रिकॉर्ड')}</div>
              </div>
            </button>
          ))}
        </div>
        <div className="spacer-16" />
        <button className="method-card" style={{ borderStyle: 'dashed', justifyContent: 'center', color: 'var(--action-text)' }} onClick={() => setSheet('link')}>
          <I name="plus-circle" /> <span style={{ fontWeight: 700, fontSize: 13.5 }}>{tr('Link a new facility', 'नई सुविधा जोड़ें')}</span>
        </button>
      </div>

      {sheet && sheet !== 'link' && (
        <BottomSheet title={sheet.name} sub={`${tr(sheet.type, sheet.type)} · ${sheet.city}`} onClose={() => setSheet(null)}>
          <div className="artefact" style={{ marginBottom: 14 }}>
            <div className="kv"><span className="k">{tr('Records linked', 'जुड़े रिकॉर्ड')}</span><span className="v">{sheet.records}</span></div>
            <div className="kv"><span className="k">{tr('Last synced', 'अंतिम सिंक')}</span><span className="v">{sheet.sync}</span></div>
            <div className="kv"><span className="k">{tr('Status', 'स्थिति')}</span><span className="v" style={{ color: 'var(--emd-success)' }}>{tr('Linked', 'जुड़ा')}</span></div>
          </div>
          <MButton variant="primary" block icon="folder-symlink-fill" onClick={() => { setSheet(null); nav.push('abhaRecords'); }}>{tr('View records', 'रिकॉर्ड देखें')}</MButton>
          <div className="spacer-8" />
          <MButton variant="ghost danger" block icon="link-45deg" onClick={() => { setHidden(s => new Set(s).add(sheet.id)); setSheet(null); nav.toast(tr('Facility unlinked', 'सुविधा हटाई गई'), 'link-45deg'); }} style={{ color: 'var(--action-text)' }}>{tr('Unlink facility', 'सुविधा हटाएँ')}</MButton>
        </BottomSheet>
      )}

      {sheet === 'link' && (
        <BottomSheet title={tr('Link a facility', 'सुविधा जोड़ें')} sub={tr('Discover ABDM facilities near you, or scan their QR.', 'पास की ABDM सुविधाएँ खोजें, या QR स्कैन करें।')} onClose={() => setSheet(null)}>
          <MButton variant="primary" block icon="qr-code-scan" onClick={() => { setSheet(null); nav.push('abhaScan'); }}>{tr('Scan facility QR', 'सुविधा QR स्कैन करें')}</MButton>
          <div style={{ display: 'flex', alignItems: 'center', gap: 12, margin: '16px 0' }}>
            <div style={{ flex: 1, height: 1, background: 'var(--border-1)' }} /><span style={{ fontSize: 12, color: 'var(--fg-muted)' }}>{tr('or nearby', 'या पास में')}</span><div style={{ flex: 1, height: 1, background: 'var(--border-1)' }} />
          </div>
          <div className="stack-10">
            {nearby.map(f => (
              <div key={f.id} className="method-card" style={{ cursor: 'default' }}>
                <span className={`ico tone-${f.tone} mc-ico`}><I name={f.icon} /></span>
                <div style={{ flex: 1, minWidth: 0 }}><p className="mc-t">{f.name}</p><p className="mc-s">{f.type} · {f.city}</p></div>
                <button className="hi-chip tap" onClick={() => { setSheet(null); nav.toast(`${tr('Link request sent to', 'अनुरोध भेजा')} ${f.name}`, 'send-check-fill'); }}>{tr('Link', 'जोड़ें')}</button>
              </div>
            ))}
          </div>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenAbhaScan, ScreenAbhaRecords, ScreenAbhaFacilities });

// screens_abha_consent.jsx — HIE-CM consent manager: requests, active grants,
// history, plus the granular request-approval and active-consent detail screens.
// Every decision leads with a plain-words summary; raw IDs and the artefact
// JSON sit behind an "Advanced details" disclosure (MDisclosure, ui.jsx).

const { useState: useCoState } = React;

// Purpose → icon/tone
const PURPOSE_META = {
  'Care Management': { icon: 'heart-pulse-fill', tone: 'blue' },
  'Break the Glass': { icon: 'exclamation-octagon-fill', tone: 'red' },
  'Self Requested': { icon: 'person-fill', tone: 'purple' },
  'Second Opinion': { icon: 'chat-square-text-fill', tone: 'teal' },
  'Healthcare Payment': { icon: 'shield-fill-check', tone: 'amber' },
  'Insurance Claim': { icon: 'shield-fill-check', tone: 'amber' },
  'Public Health': { icon: 'buildings-fill', tone: 'green' },
};
const purposeMeta = (p) => PURPOSE_META[p] || { icon: 'clipboard-check', tone: 'gray' };

// Purpose → human "why" for the plain-words summary
const PURPOSE_WHY = {
  'Care Management': ['to plan and manage your ongoing care', 'आपकी चल रही देखभाल के प्रबंधन हेतु'],
  'Break the Glass': ['for emergency treatment right now', 'तत्काल आपातकालीन इलाज हेतु'],
  'Self Requested': ['because you asked for this share yourself', 'क्योंकि आपने स्वयं यह साझा माँगा'],
  'Second Opinion': ['to give you a second opinion', 'आपको दूसरी राय देने हेतु'],
  'Healthcare Payment': ['to process your insurance claim', 'आपके बीमा क्लेम की प्रक्रिया हेतु'],
  'Insurance Claim': ['to process your insurance claim', 'आपके बीमा क्लेम की प्रक्रिया हेतु'],
  'Public Health': ['for public-health reporting', 'सार्वजनिक स्वास्थ्य रिपोर्टिंग हेतु'],
};
const purposeWhy = (p, tr) => { const w = PURPOSE_WHY[p]; return w ? tr(w[0], w[1]) : tr('for the purpose shown below', 'नीचे दिए उद्देश्य हेतु'); };

// The recall rule, stated the same way everywhere
const RECALL_EN = 'Revoking stops future access. It can’t recall what was already viewed or saved.';
const RECALL_HI = 'रद्द करने से आगे की पहुँच रुकती है। पहले देखा या सहेजा डेटा वापस नहीं आता।';

// Which registry a requester is verified against (mirrors buildArtefact IDs).
// Doctors resolve through DB.docCred — the one registration record per
// clinician — so this screen never authors its own number. Returns null when
// a doctor has no verified registration: callers then show NO Verified badge.
const requesterVerify = (item, tr) => {
  if (item.kind === 'Doctor') {
    const cred = window.DB.docCred(item.requester || item.grantedTo);
    if (!cred) return null;
    return { line: tr(`${window.DB.NMC_LINE} · last checked ${cred.verifiedOn}.`, `${window.DB.NMC_LINE_HI} · अंतिम जाँच ${cred.verifiedOn}।`), idLabel: tr('Medical registration', 'चिकित्सा पंजीकरण'), id: `${cred.reg} · ${cred.council}` };
  }
  return { line: tr('Verified against the ABDM Health Facility Registry (HFR).', 'ABDM स्वास्थ्य सुविधा रजिस्ट्री (HFR) से सत्यापित।'), idLabel: tr('HFR facility ID', 'HFR सुविधा ID'), id: 'HFR-IN2710004521' };
};

function ReportLink({ nav, topic, children }) {
  return <button className="report-link" onClick={() => nav.push('supportChat', { topic })}><I name="flag-fill" />{children}</button>;
}

// One consent entity, rendered as a card (list layout) or timeline node.
function ConsentEntity({ c, sub, right, badge, onClick, tr }) {
  return (
    <button className="method-card" onClick={onClick} style={{ alignItems: 'center' }}>
      <Avatar tone={c.tone} size={42} radius={13}>{c.initials}</Avatar>
      <div style={{ flex: 1, minWidth: 0 }}>
        <p className="mc-t" style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{c.grantedTo || c.requester}</p>
        <p className="mc-s">{sub}</p>
        {badge}
      </div>
      {right}
      {onClick && <I name="chevron-right" style={{ color: 'var(--fg-muted)', flexShrink: 0 }} />}
    </button>
  );
}

function ScreenAbhaConsent({ nav, params }) {
  const A = useAbha(); const { tr } = A;
  const [tab, setTab] = useCoState((params && params.tab) || 'requests');
  const timeline = A.tweaks.consentLayout === 'timeline';

  const rows = tab === 'requests' ? A.requests : tab === 'active' ? A.consents : A.history;

  const renderItem = (item) => {
    if (tab === 'requests') {
      const pm = purposeMeta(item.purpose);
      return <ConsentEntity key={item.id} c={item} tr={tr}
        sub={`${item.kind} · ${item.org}`}
        badge={<div style={{ display: 'flex', alignItems: 'center', gap: 6, marginTop: 5, flexWrap: 'wrap' }}><span className={`hi-chip tone-${pm.tone}`} style={{ padding: '3px 8px', fontSize: 11 }}><I name={pm.icon} />{tr(item.purpose, item.purpose)}</span><span style={{ fontSize: 11, color: 'var(--fg-muted)' }}>{item.hiTypes.length} {tr('record types', 'रिकॉर्ड प्रकार')}</span></div>}
        right={<span className="m-status amber" style={{ flexShrink: 0 }}><span className="dot" />{item.requestedOn}</span>}
        onClick={() => nav.push('abhaConsentReq', { id: item.id })} />;
    }
    if (tab === 'active') {
      return <ConsentEntity key={item.id} c={item} tr={tr}
        sub={`${tr(item.purpose, item.purpose)} · ${item.hiTypes.length} ${tr('types', 'प्रकार')}`}
        badge={<div style={{ display: 'flex', alignItems: 'center', gap: 8, marginTop: 5 }}><span style={{ fontSize: 11, color: 'var(--fg-muted)' }}><I name="clock" style={{ fontSize: 11 }} /> {tr('Expires', 'समाप्ति')} {item.expires}</span><span style={{ fontSize: 11, color: 'var(--fg-muted)' }}><I name="eye" style={{ fontSize: 11 }} /> {item.accesses}×</span></div>}
        right={<span className="m-status green" style={{ flexShrink: 0 }}><span className="dot" />{tr('Active', 'सक्रिय')}</span>}
        onClick={() => nav.push('abhaConsentDetail', { id: item.id })} />;
    }
    // history — read only
    const tone = item.state === 'Revoked' ? 'red' : item.state === 'Denied' ? 'gray' : 'amber';
    return (
      <div key={item.id} className="method-card" style={{ cursor: 'default', opacity: .85 }}>
        <Avatar tone={item.tone} size={40} radius={12}>{item.initials}</Avatar>
        <div style={{ flex: 1, minWidth: 0 }}>
          <p className="mc-t">{item.grantedTo}</p>
          <p className="mc-s">{tr(item.purpose, item.purpose)} · {item.org}</p>
        </div>
        <MStatus tone={tone} dot={false} style={{ flexShrink: 0 }}>{tr(item.state, item.state)}</MStatus>
      </div>
    );
  };

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Consent', 'सहमति')}
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <MSeg
          options={[
            { value: 'requests', label: `${tr('Requests', 'अनुरोध')}${A.requests.length ? ' · ' + A.requests.length : ''}` },
            { value: 'active', label: tr('Active', 'सक्रिय') },
            { value: 'history', label: tr('History', 'इतिहास') },
          ]}
          value={tab} onChange={setTab} />

        <div className="spacer-16" />
        {tab === 'requests' && (
          <div className="m-banner info" style={{ marginBottom: 14 }}>
            <I name="info-circle-fill" />
            <div>{tr('Nothing is shared until you approve. You choose which records, for how long.', 'जब तक आप स्वीकृति नहीं देते, कुछ साझा नहीं होता। आप तय करते हैं कौन-से रिकॉर्ड और कितने समय।')}</div>
          </div>
        )}
        {tab === 'history' && rows.length > 0 && (
          <p className="muted" style={{ fontSize: 12, margin: '0 0 12px' }}>{tr('Your receipts — every approval, denial, revoke and expiry lands here.', 'आपकी रसीदें — हर स्वीकृति, अस्वीकृति, रद्द और समाप्ति यहाँ दर्ज होती है।')}</p>
        )}

        {rows.length === 0 ? (
          <div style={{ textAlign: 'center', padding: '40px 20px', color: 'var(--fg-muted)' }}>
            <I name={tab === 'requests' ? 'inbox' : 'shield-check'} style={{ fontSize: 34, opacity: .5 }} />
            <p style={{ fontSize: 13.5, marginTop: 10 }}>{tab === 'requests' ? tr('No pending requests', 'कोई लंबित अनुरोध नहीं') : tab === 'active' ? tr('No active consents', 'कोई सक्रिय सहमति नहीं') : tr('Nothing here yet', 'यहाँ कुछ नहीं')}</p>
          </div>
        ) : timeline && tab !== 'requests' ? (
          <div className="consent-tl">
            {rows.map(item => (
              <div key={item.id} className={`consent-tl-item ${item.tone}`}>
                <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between', gap: 10 }}>
                  <div style={{ minWidth: 0 }}>
                    <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, color: 'var(--fg-1)', margin: 0 }}>{item.grantedTo}</p>
                    <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{tr(item.purpose, item.purpose)} · {tab === 'active' ? tr('Expires', 'समाप्ति') + ' ' + item.expires : item.on}</p>
                  </div>
                  {tab === 'active'
                    ? <button className="hi-chip tap" onClick={() => nav.push('abhaConsentDetail', { id: item.id })} style={{ flexShrink: 0 }}>{tr('Manage', 'प्रबंधन')}</button>
                    : <MStatus tone={item.state === 'Revoked' ? 'red' : 'gray'} dot={false} style={{ flexShrink: 0 }}>{tr(item.state, item.state)}</MStatus>}
                </div>
              </div>
            ))}
          </div>
        ) : (
          <div className="stack-10">{rows.map(renderItem)}</div>
        )}
      </div>
    </React.Fragment>
  );
}

// ── Approve a consent request (the full ABDM artefact) ─────────────────
function ScreenAbhaConsentReq({ nav, params }) {
  const A = useAbha(); const { tr } = A;
  const req = A.requests.find(r => r.id === params.id);
  const [picked, setPicked] = useCoState(() => new Set(req ? req.hiTypes : []));
  const [expiry, setExpiry] = useCoState(req ? req.expiry : '30 days');
  if (!req) { return <React.Fragment><MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Request', 'अनुरोध')} /><div className="scroll" style={{ padding: 24 }}><p className="muted center">{tr('This request is no longer available.', 'यह अनुरोध अब उपलब्ध नहीं है।')}</p></div></React.Fragment>; }
  const pm = purposeMeta(req.purpose);
  const rv = requesterVerify(req, tr);
  const toggle = (t) => setPicked(s => { const n = new Set(s); n.has(t) ? n.delete(t) : n.add(t); return n; });
  const allTypes = req.hiTypes;
  const offline = () => { if (window.NetSim && window.NetSim.offline) { nav.toast(tr('You’re offline — nothing was changed. Try again when connected.', 'आप ऑफ़लाइन हैं — कुछ नहीं बदला। कनेक्ट होकर पुनः प्रयास करें।'), 'cloud-slash'); return true; } return false; };
  const approve = () => { if (offline()) return; A.approve(req.id, { hiTypes: Array.from(picked), expiry }); nav.pop(); nav.toast(tr('Consent granted', 'सहमति दी गई'), 'shield-fill-check', { label: tr('Receipt', 'रसीद'), go: ['abhaConsent', { tab: 'active' }] }); };
  const deny = () => { if (offline()) return; A.deny(req.id); nav.pop(); nav.toast(tr('Denied — nothing was shared', 'अस्वीकृत — कुछ साझा नहीं हुआ'), 'x-circle-fill', { label: tr('History', 'इतिहास'), go: ['abhaConsent', { tab: 'history' }] }); };

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Consent request', 'सहमति अनुरोध')}
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        {/* Requester + verification */}
        <div className="m-card" style={{ display: 'flex', gap: 13, alignItems: 'center', marginBottom: 10, border: '1px solid var(--border-1)' }}>
          <Avatar tone={req.tone} size={48} radius={15}>{req.initials}</Avatar>
          <div style={{ flex: 1, minWidth: 0 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15.5, margin: 0, color: 'var(--fg-1)' }}>{req.requester}</p>
            <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{req.kind} · {req.org}</p>
          </div>
          {rv ? <MStatus tone="green" dot={false}><I name="patch-check-fill" /> {tr('Verified', 'सत्यापित')}</MStatus> : <MStatus tone="gray" dot={false}>{tr('Not verified', 'असत्यापित')}</MStatus>}
        </div>
        {rv
          ? <div className="verify-line"><I name="patch-check-fill" /><span>{rv.line}</span></div>
          : <div className="verify-line"><I name="exclamation-triangle-fill" style={{ color: 'var(--emd-warning, #b45309)' }} /><span>{tr('No registration confirmed against the NMC doctor registry for this requester.', 'इस अनुरोधकर्ता का NMC डॉक्टर रजिस्ट्री से कोई पंजीकरण पुष्ट नहीं है।')}</span></div>}

        {/* One-line plain-words summary — the controls and the summary card below carry the rest */}
        <p style={{ fontSize: 14, lineHeight: 1.5, color: 'var(--fg-2)', margin: '0 2px 16px' }}><b style={{ color: 'var(--fg-1)' }}>{req.requester}</b> ({req.org}) {tr('wants to see some of your health records', 'आपके कुछ स्वास्थ्य रिकॉर्ड देखना चाहते हैं')} — {purposeWhy(req.purpose, tr)}. <b style={{ color: 'var(--fg-1)' }}>{tr('View only', 'केवल देखना')}</b>.</p>

        <SectionLabel>{tr('Purpose', 'उद्देश्य')}</SectionLabel>
        <div className="method-card" style={{ cursor: 'default', marginBottom: 16 }}>
          <span className={`ico tone-${pm.tone} mc-ico`}><I name={pm.icon} /></span>
          <div style={{ flex: 1 }}><p className="mc-t">{tr(req.purpose, req.purpose)}</p><p className="mc-s">{tr('ABDM standard consent purpose', 'ABDM मानक सहमति उद्देश्य')}</p></div>
          <I name="lock-fill" style={{ color: 'var(--fg-muted)', fontSize: 13 }} />
        </div>

        <SectionLabel>{tr('Records to share', 'साझा किए जाने वाले रिकॉर्ड')}</SectionLabel>
        <p className="muted" style={{ fontSize: 12, margin: '0 0 10px' }}>{tr('Tap to include or exclude each type.', 'हर प्रकार को शामिल/बाहर करने हेतु टैप करें।')}</p>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginBottom: 16 }}>
          {allTypes.map(t => <HiChip key={t} type={t} active={picked.has(t)} onClick={() => toggle(t)} tr={tr} />)}
        </div>

        <SectionLabel>{tr('Date range of records', 'रिकॉर्ड की तिथि सीमा')}</SectionLabel>
        <div style={{ display: 'flex', gap: 10, marginBottom: 16 }}>
          <div style={{ flex: 1 }}><MField label={tr('From', 'से')} defaultValue={req.from} /></div>
          <div style={{ flex: 1 }}><MField label={tr('To', 'तक')} defaultValue={req.to} /></div>
        </div>

        <SectionLabel>{tr('Access expires after', 'पहुँच समाप्ति')}</SectionLabel>
        <div className="spacer-8" />
        <MSeg options={[{ value: '7 days', label: tr('7 days', '7 दिन') }, { value: '30 days', label: tr('30 days', '30 दिन') }, { value: '6 months', label: tr('6 months', '6 माह') }, { value: '1 year', label: tr('1 year', '1 वर्ष') }]} value={expiry} onChange={setExpiry} />

        <div className="spacer-16" />
        {/* Human receipt */}
        <div className="artefact">
          <div className="kv"><span className="k">{tr('Sharing', 'साझा')}</span><span className="v">{picked.size} {tr('of', '/')} {allTypes.length} {tr('record types', 'रिकॉर्ड प्रकार')}</span></div>
          <div className="kv"><span className="k">{tr('Mode', 'मोड')}</span><span className="v">{tr('View only', 'केवल देखें')}</span></div>
          <div className="kv"><span className="k">{tr('Auto-expires', 'स्वतः समाप्त')}</span><span className="v">{tr(expiry, expiry)}</span></div>
        </div>

        {/* Raw IDs + artefact JSON stay behind intent */}
        <div className="spacer-12" />
        <MDisclosure label={tr('Advanced details', 'उन्नत विवरण')} sub={tr('IDs · raw artefact', 'ID · कच्चा आर्टेफ़ैक्ट')}>
          <div className="kv"><span className="k">{tr('Your ABHA address', 'आपका ABHA पता')}</span><span className="v" style={{ fontFamily: 'var(--font-mono)', fontSize: 12 }}>{(A.identity && A.identity.address) || 'aarav.patel@abdm'}</span></div>
          {rv && <div className="kv"><span className="k">{rv.idLabel}</span><span className="v" style={{ fontFamily: 'var(--font-mono)', fontSize: 12 }}>{rv.id}</span></div>}
          <div className="kv"><span className="k">{tr('Requester type', 'अनुरोधकर्ता प्रकार')}</span><span className="v">HIU · {tr('Health Info User', 'स्वास्थ्य सूचना उपयोगकर्ता')}</span></div>
          <div className="kv"><span className="k">{tr('Consent manager', 'सहमति प्रबंधक')}</span><span className="v" style={{ fontFamily: 'var(--font-mono)', fontSize: 12 }}>easemydisease-cm@abdm</span></div>
          <button onClick={() => nav.push('consentArtefact', { id: req.id, kind: 'request' })} style={{ display: 'flex', alignItems: 'center', gap: 6, margin: '10px auto 4px', border: 0, background: 'transparent', cursor: 'pointer', color: 'var(--action-text)', fontWeight: 700, fontSize: 12.5, fontFamily: 'var(--font-body)' }}>
            <I name="filetype-json" /> {tr('Preview artefact JSON', 'आर्टेफ़ैक्ट JSON देखें')}
          </button>
        </MDisclosure>

        <div className="spacer-16" />
        {/* Balanced decision — equal size, explicit labels + icons */}
        <div style={{ display: 'flex', gap: 10 }}>
          <MButton variant="secondary" block icon="x-lg" onClick={deny} style={{ flex: 1 }}>{tr('Deny', 'अस्वीकारें')}</MButton>
          <MButton variant="primary" block icon="shield-lock-fill" onClick={approve} disabled={!picked.size} style={{ flex: 1, opacity: picked.size ? 1 : .5 }}>{tr('Approve', 'स्वीकृति दें')}</MButton>
        </div>
        {!picked.size && <p className="muted center" style={{ fontSize: 11.5, marginTop: 8 }}>{tr('Pick at least one record type to approve.', 'स्वीकृति हेतु कम-से-कम एक रिकॉर्ड प्रकार चुनें।')}</p>}
        <p className="muted center" style={{ fontSize: 12, marginTop: 10, lineHeight: 1.5 }}>{tr('Not ready? Go back — nothing is shared and the request stays pending.', 'तैयार नहीं? वापस जाएँ — कुछ साझा नहीं होगा, अनुरोध लंबित रहेगा।')}</p>
        <p className="muted center" style={{ fontSize: 12, marginTop: 6, lineHeight: 1.5 }}>{tr(RECALL_EN, RECALL_HI)}</p>
        <ReportLink nav={nav} topic={tr('Report a consent request', 'सहमति अनुरोध की शिकायत')}>{tr('Not who you expected? Report this request', 'कुछ गड़बड़ लगे? इस अनुरोध की शिकायत करें')}</ReportLink>
        <div className="spacer-16" />
      </div>
    </React.Fragment>
  );
}

// ── Active consent detail + revoke ─────────────────────────────────────
function ScreenAbhaConsentDetail({ nav, params }) {
  const A = useAbha(); const { tr } = A;
  const c = A.consents.find(x => x.id === params.id);
  const [confirming, setConfirming] = useCoState(false);
  if (!c) { return <React.Fragment><MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Consent', 'सहमति')} /><div className="scroll" style={{ padding: 24 }}><p className="muted center">{tr('This consent is no longer active.', 'यह सहमति अब सक्रिय नहीं है।')}</p></div></React.Fragment>; }
  const pm = purposeMeta(c.purpose);
  const rv = requesterVerify(c, tr);
  const art = window.buildArtefact ? buildArtefact(c, 'consent') : null;
  const doRevoke = () => {
    if (window.NetSim && window.NetSim.offline) { setConfirming(false); nav.toast(tr('You’re offline — access was NOT revoked. Try again when connected.', 'आप ऑफ़लाइन हैं — पहुँच रद्द नहीं हुई। कनेक्ट होकर पुनः प्रयास करें।'), 'cloud-slash'); return; }
    A.revoke(c.id); setConfirming(false); nav.pop();
    nav.toast(tr('Access revoked', 'पहुँच रद्द'), 'shield-slash-fill', { label: tr('Receipt', 'रसीद'), go: ['abhaConsent', { tab: 'history' }] });
  };
  const log = [
    [tr('Viewed lipid panel', 'लिपिड पैनल देखा'), '2 days ago'],
    [tr('Viewed OP consultation', 'OP परामर्श देखा'), '5 days ago'],
    [tr('Consent granted', 'सहमति दी गई'), c.grantedOn],
  ].slice(0, Math.max(1, c.accesses));

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Active consent', 'सक्रिय सहमति')}
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <div className="m-card" style={{ display: 'flex', gap: 13, alignItems: 'center', marginBottom: 10, border: '1px solid var(--border-1)' }}>
          <Avatar tone={c.tone} size={48} radius={15}>{c.initials}</Avatar>
          <div style={{ flex: 1, minWidth: 0 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15.5, margin: 0 }}>{c.grantedTo}</p>
            <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{c.kind} · {c.org}</p>
          </div>
          <span className="m-status green"><span className="dot" />{tr('Active', 'सक्रिय')}</span>
        </div>
        {rv && <div className="verify-line"><I name="patch-check-fill" /><span>{rv.line}</span></div>}

        {/* Plain-words summary */}
        <div className="m-card plain-card" style={{ marginBottom: 16 }}>
          <p className="plain-title"><I name="chat-left-text-fill" />{tr('What this means', 'सरल शब्दों में')}</p>
          <PlainRow icon="eye-fill"><b>{c.grantedTo}</b> {tr('can view — not download —', 'देख सकते हैं — डाउनलोड नहीं —')} <b>{c.hiTypes.length} {tr('record types', 'रिकॉर्ड प्रकार')}</b> {purposeWhy(c.purpose, tr)}.</PlainRow>
          <PlainRow icon="clock-history">{tr('Access ends automatically', 'पहुँच स्वतः समाप्त')} <b>{c.expires}</b> · {tr('opened', 'देखा गया')} {c.accesses}× {tr('so far', 'अब तक')}.</PlainRow>
          <PlainRow icon="shield-slash-fill">{tr(RECALL_EN, RECALL_HI)}</PlainRow>
        </div>

        <SectionLabel>{tr('What they can see', 'वे क्या देख सकते हैं')}</SectionLabel>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginBottom: 16 }}>
          {c.hiTypes.map(t => <HiChip key={t} type={t} tr={tr} />)}
        </div>

        <div className="artefact" style={{ marginBottom: 16 }}>
          <div className="kv"><span className="k">{tr('Purpose', 'उद्देश्य')}</span><span className="v"><I name={pm.icon} style={{ fontSize: 12, marginRight: 5 }} />{tr(c.purpose, c.purpose)}</span></div>
          <div className="kv"><span className="k">{tr('Records dated', 'रिकॉर्ड तिथि')}</span><span className="v">{c.from} → {c.to}</span></div>
          <div className="kv"><span className="k">{tr('Granted on', 'स्वीकृत')}</span><span className="v">{c.grantedOn}</span></div>
          <div className="kv"><span className="k">{tr('Expires', 'समाप्ति')}</span><span className="v">{c.expires}</span></div>
          <div className="kv"><span className="k">{tr('Mode', 'मोड')}</span><span className="v">{tr('View only', 'केवल देखें')}</span></div>
        </div>

        <SectionLabel>{tr('Access log', 'पहुँच लॉग')}</SectionLabel>
        <MList style={{ marginBottom: 12 }}>
          {log.map(([t, w], i) => (
            <MRow key={i} icon={i === log.length - 1 ? 'shield-fill-check' : 'eye-fill'} iconTone={i === log.length - 1 ? 'green' : 'blue'} title={t} trailing={w} chev={false} />
          ))}
        </MList>

        <MDisclosure label={tr('Advanced details', 'उन्नत विवरण')} sub={tr('IDs · raw artefact', 'ID · कच्चा आर्टेफ़ैक्ट')}>
          {art && <div className="kv"><span className="k">{tr('Consent ID', 'सहमति ID')}</span><span className="v" style={{ fontFamily: 'var(--font-mono)', fontSize: 11 }}>{art.consentDetail.consentId.slice(0, 17)}…</span></div>}
          {rv && <div className="kv"><span className="k">{rv.idLabel}</span><span className="v" style={{ fontFamily: 'var(--font-mono)', fontSize: 12 }}>{rv.id}</span></div>}
          <div className="kv"><span className="k">{tr('Signature', 'हस्ताक्षर')}</span><span className="v">{tr('Signed · HIE-CM', 'हस्ताक्षरित · HIE-CM')}</span></div>
          <button onClick={() => nav.push('consentArtefact', { id: c.id, kind: 'consent' })} style={{ display: 'flex', alignItems: 'center', gap: 6, margin: '10px auto 4px', border: 0, background: 'transparent', cursor: 'pointer', color: 'var(--action-text)', fontWeight: 700, fontSize: 12.5, fontFamily: 'var(--font-body)' }}>
            <I name="filetype-json" /> {tr('View consent artefact JSON', 'सहमति आर्टेफ़ैक्ट JSON देखें')}
          </button>
        </MDisclosure>

        <div className="spacer-16" />
        <MButton variant="secondary" block icon="shield-slash-fill" onClick={() => setConfirming(true)} style={{ color: 'var(--accent-text)', boxShadow: 'inset 0 0 0 1.5px var(--accent)' }}>{tr('Revoke access', 'पहुँच रद्द करें')}</MButton>
        <p className="muted center" style={{ fontSize: 11, marginTop: 12, lineHeight: 1.5 }}>{tr(RECALL_EN, RECALL_HI)}</p>
        <ReportLink nav={nav} topic={tr('Report record access misuse', 'रिकॉर्ड पहुँच दुरुपयोग की शिकायत')}>{tr('See something wrong? Report misuse', 'कुछ गलत दिखे? दुरुपयोग की शिकायत करें')}</ReportLink>
        <div className="spacer-16" />
      </div>

      {confirming && (
        <BottomSheet modal title={tr('Revoke access?', 'पहुँच रद्द करें?')} sub={c.grantedTo + ' · ' + c.org} onClose={() => setConfirming(false)}>
          <p style={{ fontSize: 13.5, lineHeight: 1.55, color: 'var(--fg-2)', margin: '0 0 12px' }}>{tr('From now on', 'अब से')} <b style={{ color: 'var(--fg-1)' }}>{c.grantedTo}</b> {tr('can’t open anything under this consent.', 'इस सहमति के तहत कुछ नहीं देख पाएँगे।')}</p>
          <MBanner tone="warn" title={tr('What revoking can’t do', 'जो रद्द करना नहीं कर सकता')}>{tr(RECALL_EN, RECALL_HI)}</MBanner>
          <div style={{ display: 'flex', gap: 10, marginTop: 16 }}>
            <MButton variant="secondary" block onClick={() => setConfirming(false)} style={{ flex: 1 }}>{tr('Keep access', 'पहुँच रखें')}</MButton>
            <MButton variant="primary" block icon="shield-slash-fill" onClick={doRevoke} style={{ flex: 1, background: 'var(--accent)' }}>{tr('Revoke', 'रद्द करें')}</MButton>
          </div>
          <p className="muted center" style={{ fontSize: 11.5, marginTop: 12 }}>{tr('A receipt lands in your consent history either way.', 'दोनों स्थितियों में रसीद सहमति इतिहास में मिलेगी।')}</p>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenAbhaConsent, ScreenAbhaConsentReq, ScreenAbhaConsentDetail });

// screens_abha_artefact.jsx — a consent grant, human-readable first: a plain-
// language summary and key facts lead; the raw HIE-CM JSON (FHIR R4 aligned)
// sits behind an explicit Advanced disclosure for developer handoff.

const { useMemo } = React;

// ── date helpers ('01 Jan 2026' → ISO) ────────────────────────────────
const AB_MONTHS = { Jan: '01', Feb: '02', Mar: '03', Apr: '04', May: '05', Jun: '06', Jul: '07', Aug: '08', Sep: '09', Oct: '10', Nov: '11', Dec: '12' };
function abIso(dmy, t) {
  const m = /^(\d{1,2}) ([A-Za-z]{3}) (\d{4})$/.exec((dmy || '').trim());
  if (!m) return '2026-06-12T' + (t || '09:41:00') + '.000Z';
  return `${m[3]}-${AB_MONTHS[m[2]] || '06'}-${String(m[1]).padStart(2, '0')}T${t || '00:00:00'}.000Z`;
}

const PURPOSE_CODE = { 'Care Management': 'CAREMGT', 'Break the Glass': 'BTG', 'Self Requested': 'PATRQT', 'Public Health': 'PUBHLTH', 'Healthcare Payment': 'HPAYMT' };

function buildArtefact(item, kind) {
  const id = (window.DB.ABHA && window.DB.ABHA.identity) || {};
  const who = item.grantedTo || item.requester;
  // Doctor REGNO comes from the clinician's single credential record (DB.docCred)
  const cred = item.kind === 'Doctor' ? window.DB.docCred(who) : null;
  const slug = (item.org || who || 'hiu').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
  const consentId = `f29b04c1-${String(Math.abs((item.id || 'x').split('').reduce((a, ch) => a * 31 + ch.charCodeAt(0), 7)) % 9000 + 1000)}-42d8-91ee-a1c2b3d4e5f6`;
  return {
    status: kind === 'request' ? 'REQUESTED' : 'GRANTED',
    timestamp: abIso(/\d{4}/.test(item.grantedOn || '') ? item.grantedOn : '12 Jun 2026', '09:41:12'),
    consentDetail: {
      consentId,
      createdAt: abIso(item.from, '08:00:00'),
      purpose: {
        text: item.purpose,
        code: PURPOSE_CODE[item.purpose] || 'CAREMGT',
        refUri: 'https://abdm.gov.in/consent/purpose',
      },
      patient: { id: id.address || 'aarav.patel@abdm' },
      careContexts: [
        { patientReference: 'EMD-PT-2291', careContextReference: 'EP-OPD-9021' },
        { patientReference: 'EMD-PT-2291', careContextReference: 'EP-LAB-8817' },
      ],
      hiu: { id: `${slug}-hiu`, name: item.org || who },
      requester: {
        name: who,
        identifier: item.kind === 'Doctor'
          ? { type: 'REGNO', value: cred ? cred.reg : 'UNVERIFIED', system: 'https://www.nmc.org.in' }
          : { type: 'FACILITY', value: 'HFR-IN2710004521', system: 'https://facility.abdm.gov.in' },
      },
      hiTypes: item.hiTypes,
      permission: {
        accessMode: 'VIEW',
        dateRange: { from: abIso(item.from), to: abIso(item.to, '23:59:59') },
        dataEraseAt: abIso(item.to, '23:59:59').replace('2026', '2027'),
        frequency: { unit: 'HOUR', value: 1, repeats: 0 },
      },
      consentManager: { id: 'easemydisease-cm@abdm' },
    },
    signature: kind === 'request' ? null : 'MEUCIQDkEgz4vXoT7SmR…RZk1uKp4hFYx4S0aWn0=',
  };
}

// ── tiny JSON syntax highlighter ──────────────────────────────────────
function JsonView({ obj }) {
  const nodes = useMemo(() => {
    const src = JSON.stringify(obj, null, 2);
    const re = /"(?:[^"\\]|\\.)*"|-?\b\d+(?:\.\d+)?\b|\b(?:true|false|null)\b/g;
    const out = [];
    let last = 0, m, k = 0;
    while ((m = re.exec(src))) {
      if (m.index > last) out.push(src.slice(last, m.index));
      const tok = m[0];
      let color = 'var(--on)'; // strings — warm brand tint
      if (tok[0] === '"' && /^\s*:/.test(src.slice(m.index + tok.length))) color = 'var(--action-text)'; // keys
      else if (/^(true|false|null)$/.test(tok)) color = 'var(--success-fg)';
      else if (tok[0] !== '"') color = 'var(--on)'; // numbers
      out.push(<span key={k++} style={{ color }}>{tok}</span>);
      last = m.index + tok.length;
    }
    if (last < src.length) out.push(src.slice(last));
    return out;
  }, [obj]);
  return (
    <pre style={{ margin: 0, padding: '14px 16px', fontFamily: 'var(--font-mono)', fontSize: 11.5, lineHeight: 1.65, color: 'color-mix(in srgb, var(--on) 50%, transparent)', whiteSpace: 'pre', overflowX: 'auto' }}>{nodes}</pre>
  );
}

// ── Screen ────────────────────────────────────────────────────────────
function ScreenConsentArtefact({ nav, params }) {
  const A = useAbha(); const { tr } = A;
  const kind = (params && params.kind) || 'consent';
  const item = kind === 'request'
    ? A.requests.find(r => r.id === params.id)
    : A.consents.find(c => c.id === params.id);

  if (!item) {
    return (
      <React.Fragment>
        <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Consent artefact', 'सहमति आर्टेफ़ैक्ट')} />
        <div className="scroll" style={{ padding: 24 }}><p className="muted center">{tr('This consent is no longer available.', 'यह सहमति अब उपलब्ध नहीं है।')}</p></div>
      </React.Fragment>
    );
  }

  const artefact = buildArtefact(item, kind);
  const who = item.grantedTo || item.requester;
  const n = (item.hiTypes || []).length;
  const copy = () => {
    try { navigator.clipboard.writeText(JSON.stringify(artefact, null, 2)); } catch (e) { /* sandboxed */ }
    nav.toast(tr('Artefact JSON copied', 'JSON कॉपी हुआ'), 'clipboard-check-fill');
  };

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Consent artefact', 'सहमति आर्टेफ़ैक्ट')}
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <div className="card-soft" style={{ display: 'flex', gap: 12, alignItems: 'center', marginBottom: 12 }}>
          <Avatar tone={item.tone} size={42} radius={13}>{item.initials}</Avatar>
          <div style={{ flex: 1, minWidth: 0 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, margin: 0, color: 'var(--fg-1)' }}>{who}</p>
            <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{item.purpose} · {item.hiTypes.length} {tr('record types', 'रिकॉर्ड प्रकार')}</p>
          </div>
          <MStatus tone={kind === 'request' ? 'amber' : 'green'} dot={false}>{artefact.status}</MStatus>
        </div>

        <SectionLabel>{tr('What this grant says', 'यह अनुमति क्या कहती है')}</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <p style={{ fontSize: 13.5, color: 'var(--fg-1)', lineHeight: 1.55, margin: '0 0 10px' }}>
            {kind === 'request'
              ? tr(`${who} is asking to view ${n} record type${n === 1 ? '' : 's'} for ${item.purpose}. Nothing is shared until you approve.`, `${who} ${item.purpose} हेतु ${n} रिकॉर्ड प्रकार देखने की अनुमति माँग रहे हैं। स्वीकृति तक कुछ साझा नहीं होता।`)
              : tr(`${who} can view ${n} record type${n === 1 ? '' : 's'} for ${item.purpose}. Every access is logged, and you can revoke at any time.`, `${who} ${item.purpose} हेतु ${n} रिकॉर्ड प्रकार देख सकते हैं। हर पहुँच लॉग होती है, और आप कभी भी रद्द कर सकते हैं।`)}
          </p>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginBottom: 10 }}>
            {(item.hiTypes || []).map(t => <HiChip key={t} type={t} tr={tr} />)}
          </div>
          <div className="kv"><span className="k">{tr('Access', 'पहुँच')}</span><span className="v">{tr('View only — no edits', 'केवल देखना — कोई बदलाव नहीं')}</span></div>
          <div className="kv"><span className="k">{tr('Record period', 'रिकॉर्ड अवधि')}</span><span className="v">{item.from} – {item.to}</span></div>
          <div className="kv"><span className="k">{tr('Expires', 'समाप्ति')}</span><span className="v">{item.expires || item.expiry}</span></div>
          <div className="kv"><span className="k">{tr('Signature', 'हस्ताक्षर')}</span><span className="v">{kind === 'request' ? tr('Unsigned until you approve', 'स्वीकृति तक अहस्ताक्षरित') : tr('Signed · HIE-CM', 'हस्ताक्षरित · HIE-CM')}</span></div>
        </div>

        <MDisclosure label={tr('Advanced', 'उन्नत')} sub={tr('Raw artefact JSON · FHIR R4 · for your developers', 'कच्चा JSON · FHIR R4 · डेवलपर हेतु')}>
        <div className="spacer-8" />
        <MBanner tone="info" title={tr('For your developers', 'डेवलपर हेतु')}>{tr('This is the exact payload the ABDM consent manager (HIE-CM) exchanges for this grant — FHIR R4 aligned, signed, and auditable.', 'यह वही पेलोड है जो ABDM सहमति प्रबंधक (HIE-CM) इस अनुमति हेतु भेजता है — FHIR R4, हस्ताक्षरित व ऑडिट-योग्य।')}</MBanner>
        <div className="spacer-12" />

        {/* code card */}
        <div style={{ borderRadius: 18, overflow: 'hidden', background: 'var(--ink)', border: '1px solid var(--groove-d)', marginBottom: 14 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '10px 14px', borderBottom: '1px solid var(--groove-d)' }}>
            <I name="filetype-json" style={{ color: 'var(--action-text)', fontSize: 14 }} />
            <span style={{ fontFamily: 'var(--font-mono)', fontSize: 11.5, color: 'color-mix(in srgb, var(--on) 75%, transparent)', flex: 1 }}>consent-artefact.json</span>
            <button onClick={copy} aria-label="Copy JSON" style={{ border: 0, background: 'color-mix(in srgb, var(--on) 10%, transparent)', color: 'var(--on)', borderRadius: 8, padding: '5px 10px', fontSize: 11, fontWeight: 700, cursor: 'pointer', display: 'inline-flex', alignItems: 'center', gap: 5, fontFamily: 'var(--font-body)' }}>
              <I name="clipboard" style={{ fontSize: 11 }} /> {tr('Copy', 'कॉपी')}
            </button>
          </div>
          <JsonView obj={artefact} />
        </div>

        <div style={{ display: 'flex', gap: 8 }}>
          <MButton variant="secondary" block icon="download" onClick={() => nav.toast(tr('Saved consent-artefact.json', 'JSON सहेजा गया'), 'download')}>{tr('Download .json', '.json डाउनलोड')}</MButton>
          <MButton variant="secondary" block icon="clipboard" onClick={copy}>{tr('Copy JSON', 'JSON कॉपी')}</MButton>
        </div>
        <p className="muted center" style={{ fontSize: 11, marginTop: 12, lineHeight: 1.5 }}>{kind === 'request' ? tr('Unsigned until you approve — the signature is added by the consent manager on grant.', 'स्वीकृति तक अहस्ताक्षरित — हस्ताक्षर अनुमति पर जुड़ता है।') : tr('Signature verifiable against the HIE-CM public key. Every access under this artefact is logged.', 'हस्ताक्षर HIE-CM सार्वजनिक कुंजी से सत्यापित। हर पहुँच लॉग होती है।')}</p>
        </MDisclosure>
        <div className="spacer-16" />
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenConsentArtefact, JsonView, buildArtefact });

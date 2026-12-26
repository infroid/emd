// screens_compliance.jsx — Security & compliance hub. India-first (ABDM,
// DPDP, TPG, NHCX, CDSCO) plus the global frameworks that apply to a
// consumer health app. Each framework opens a plain-language sheet with
// a deep link to where it lives in the product.

const { useState } = React;

const STATUS_TONE = { Certified: 'green', Compliant: 'green', Connected: 'blue', Ready: 'amber', Audited: 'green', Native: 'blue', Conformant: 'green', 'Not applicable': 'gray' };

function ScreenCompliance({ nav }) {
  const { COMPLIANCE } = window.DB;
  const A = useAbha();
  const [region, setRegion] = useState('india');
  const [open, setOpen] = useState(null);
  const list = COMPLIANCE.filter(c => c.region === region);
  const certified = COMPLIANCE.filter(c => !['Not applicable'].includes(c.status)).length;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Security & compliance" />
      <div className="scroll">
        {/* hero */}
        <div className="card-soft" style={{ display: 'flex', gap: 14, alignItems: 'center', marginBottom: 12 }}>
          <span style={{ width: 48, height: 48, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><img src="assets/thiings-key.png" alt="" style={{ width: 44, height: 44, objectFit: 'contain' }} /></span>
          <div style={{ flex: 1, minWidth: 0 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 16, margin: 0, color: 'var(--fg-1)' }}>Built compliant, India-first</p>
            <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '3px 0 0', lineHeight: 1.45 }}>{certified} frameworks in force</p>
          </div>
        </div>

        <MSeg options={[{ value: 'india', label: 'India' }, { value: 'global', label: 'Global' }]} value={region} onChange={setRegion} />
        <div className="spacer-12" />

        <MList style={{ marginBottom: 14 }}>
          {list.map(c => (
            <MRow key={c.id} icon={c.icon} iconTone={c.tone} title={c.name} sub={c.sub} chev={false}
              right={<MStatus tone={STATUS_TONE[c.status] || 'gray'} dot={false}>{c.status}</MStatus>}
              ariaLabel={`${c.name} — ${c.status}. ${c.sub}`} onClick={() => setOpen(c)} />
          ))}
        </MList>

        <SectionLabel>Where your data lives</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Primary region</span><span className="v">India · MeitY-empaneled cloud</span></div>
          <div className="kv"><span className="k">EU users</span><span className="v">EU region · GDPR rights</span></div>
          <div className="kv"><span className="k">Encryption</span><span className="v">On device + in transit + at rest</span></div>
          <div className="kv"><span className="k">Standard</span><span className="v">HL7 FHIR R4 · same as ABDM</span></div>
        </div>

        <div style={{ display: 'flex', gap: 8 }}>
          <MButton variant="secondary" block icon="clock-history" onClick={() => nav.push('accessLog')}>Access log</MButton>
          <MButton variant="secondary" block icon="person-check-fill" onClick={() => nav.push('dataRights')}>Data rights</MButton>
        </div>
        <div className="spacer-8" />
        <MButton variant="secondary" block icon="person-lines-fill" onClick={() => nav.push('grievance')}>Grievance Officer &amp; escalation</MButton>

      </div>

      {open && (
        <BottomSheet title={open.name} sub={open.full} onClose={() => setOpen(null)}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 12 }}>
            <MStatus tone={STATUS_TONE[open.status] || 'gray'} dot={false}>{open.status}</MStatus>
            <span className="hi-chip" style={{ fontSize: 12, padding: '3px 9px' }}>{open.region === 'india' ? 'India' : 'Global'}</span>
          </div>
          <p style={{ fontSize: 13.5, color: 'var(--fg-2)', lineHeight: 1.55, margin: '0 0 14px' }}>{open.means}</p>
          <div className="card-soft" style={{ marginBottom: 14 }}>
            {open.points.map((p, i) => (
              <div key={i} style={{ display: 'flex', gap: 9, alignItems: 'flex-start', padding: '5px 0' }}>
                <I name="check-circle-fill" style={{ color: 'var(--emd-success)', fontSize: 13, marginTop: 2, flexShrink: 0 }} />
                <span style={{ fontSize: 13, color: 'var(--fg-1)', lineHeight: 1.4 }}>{p}</span>
              </div>
            ))}
          </div>
          {['Certified', 'Audited'].includes(open.status) && (
            <div className="card-soft" style={{ marginBottom: 14 }}>
              <div className="kv"><span className="k">Certificate</span><span className="v"><span className="ph-fill">Reference no. · valid until</span></span></div>
            </div>
          )}
          {open.go && (
            <MButton variant="primary" block iconRight="arrow-right" onClick={() => { const g = open.go; setOpen(null); nav.push(...g); }}>{open.goLabel}</MButton>
          )}
          {open.id === 'abdm' && (
            <React.Fragment>
              {open.go && <div className="spacer-8" />}
              <MButton variant="secondary" block icon="shield-check" onClick={() => {
                const c = (A.consents || [])[0]; setOpen(null);
                if (c) { nav.push('consentArtefact', { id: c.id, kind: 'consent' }); } else { nav.push('abhaConsent'); }
              }}>View a consent artefact</MButton>
            </React.Fragment>
          )}
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenCompliance });

// screens_rights.jsx — India data-protection surfaces (DPDP Act 2023 + Rules 2025):
//   • PrivacyNotice  — the standalone, itemised notice (data → purpose), EN ⇄ हिन्दी
//   • DataRights     — access · correct · erase · withdraw · nominate · grievance,
//                      each request tracked with a reference and a due date
//   • Grievance      — Grievance Officer / DPO contact, timelines, escalation ladder
//   • DeleteAccountSheet / ConfirmSheet — destructive actions always confirm first
// Loaded after screens_compliance.jsx, before main.jsx.

const { useState: useRtState } = React;

// Itemised notice: [icon, category (en, hi), purpose (en, hi), data items (en, hi)].
// The row shows category + purpose; tapping it opens the exact items.
const NOTICE_ROWS = [
  ['person-vcard-fill', 'Identity & contact', 'पहचान व संपर्क', 'Create your account and reach you', 'खाता बनाने व आपसे संपर्क के लिए',
    'Name, date of birth, sex, mobile, email, address', 'नाम, जन्म तिथि, लिंग, मोबाइल, ईमेल, पता'],
  ['file-earmark-medical-fill', 'Health records', 'स्वास्थ्य रिकॉर्ड', 'Store them and show only who you choose', 'सुरक्षित रखने व आपके चुने लोगों को दिखाने के लिए',
    'Reports, prescriptions, vitals, allergies and conditions you add or link', 'रिपोर्ट, पर्चे, वाइटल, एलर्जी व बीमारियाँ — जो आप जोड़ें'],
  ['heart-pulse-fill', 'ABHA details', 'ABHA विवरण', 'Fetch records over ABDM, with consent', 'सहमति से ABDM पर रिकॉर्ड लाने के लिए',
    'ABHA number and address, linked facilities, consent artefacts', 'ABHA नंबर व पता, जुड़ी सुविधाएँ, सहमति आर्टेफ़ैक्ट'],
  ['camera-video-fill', 'Consultations', 'परामर्श', 'Run teleconsults · recording needs separate consent', 'टेली-परामर्श के लिए · रिकॉर्डिंग अलग सहमति से',
    'Bookings, chat, consultation notes, e-prescriptions', 'बुकिंग, चैट, परामर्श नोट, ई-पर्चे'],
  ['bag-check-fill', 'Medicine orders', 'दवा ऑर्डर', 'Shared with the pharmacy you pick', 'आपके चुने फ़ार्मेसी के साथ साझा',
    'Prescriptions, items, delivery address', 'पर्चे, दवाएँ, डिलीवरी पता'],
  ['credit-card-2-front-fill', 'Payments & insurance', 'भुगतान व बीमा', 'Take payment and file claims', 'भुगतान लेने व क्लेम भेजने के लिए',
    'Payment references (never card or UPI PINs), policy details, claims', 'भुगतान संदर्भ (कार्ड या UPI पिन कभी नहीं), पॉलिसी, क्लेम'],
  ['geo-alt-fill', 'Location', 'स्थान', 'Only during SOS or a nearby search', 'केवल SOS या पास की खोज में',
    'Your position while an SOS is active or you search nearby', 'SOS के दौरान या पास की खोज में आपकी स्थिति'],
  ['phone-fill', 'Device & security logs', 'डिवाइस व सुरक्षा लॉग', 'Keep your account secure · kept 1 year', 'खाते की सुरक्षा · 1 वर्ष तक',
    'Device model, app version, IP address, access logs', 'डिवाइस मॉडल, ऐप संस्करण, IP पता, एक्सेस लॉग'],
];

function NoticeTable({ tr, rows }) {
  const T = tr || ((a) => a);
  return (
    <div className="notice-tbl">
      {(rows || NOTICE_ROWS).map(([icon, en, hi, why, whyHi, items, itemsHi]) => (
        <details className="notice-row" key={en}>
          <summary>
            <I name={icon} aria-hidden="true" />
            <span className="nr-main"><span className="nt">{T(en, hi)}</span><span className="ns">{T(why, whyHi)}</span></span>
            <i className="bi bi-chevron-down nr-chev" aria-hidden="true" />
          </summary>
          <p className="nr-items">{T(items, itemsHi)}</p>
        </details>
      ))}
    </div>
  );
}

// ── Privacy notice (standalone, itemised) + Terms summary ─────────────
function ScreenPrivacyNotice({ nav, params }) {
  const A = useAbha(); const { tr } = A;
  const [tab, setTab] = useRtState((params && params.tab) || 'privacy');
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Privacy & terms', 'गोपनीयता व शर्तें')}
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <MSeg options={[{ value: 'privacy', label: tr('Privacy notice', 'गोपनीयता सूचना') }, { value: 'terms', label: tr('Terms of use', 'उपयोग की शर्तें') }]} value={tab} onChange={setTab} />
        <div className="spacer-16" />
        {tab === 'privacy' ? (
          <React.Fragment>
            <p style={{ fontSize: 14, color: 'var(--fg-2)', lineHeight: 1.5, margin: '0 0 14px' }}>{tr('Never sold. No ads. Tap a row to see exactly what’s collected.', 'कभी बेचा नहीं जाता। कोई विज्ञापन नहीं। सटीक जानकारी के लिए पंक्ति पर टैप करें।')}</p>
            <SectionLabel>{tr('What we collect, and why', 'हम क्या लेते हैं, और क्यों')}</SectionLabel>
            <NoticeTable tr={tr} />
            <div className="spacer-16" />
            <SectionLabel>{tr('Who receives it', 'यह किसे मिलता है')}</SectionLabel>
            <div className="card-soft" style={{ marginBottom: 16 }}>
              <div className="kv"><span className="k">{tr('Doctors, pharmacies, insurer', 'डॉक्टर, फ़ार्मेसी, बीमाकर्ता')}</span><span className="v">{tr('Only what the task needs', 'केवल उतना जितना ज़रूरी')}</span></div>
              <div className="kv"><span className="k">{tr('Hospitals & labs', 'अस्पताल व लैब')}</span><span className="v">{tr('Only under your ABDM consent', 'केवल आपकी ABDM सहमति पर')}</span></div>
              <div className="kv"><span className="k">{tr('Emergency contacts', 'आपातकालीन संपर्क')}</span><span className="v">{tr('During an SOS you start', 'आपके शुरू किए SOS में')}</span></div>
              <div className="kv"><span className="k">{tr('Processors', 'प्रोसेसर')}</span><span className="v">{tr('Cloud, SMS, payments · in India', 'क्लाउड, SMS, भुगतान · भारत में')}</span></div>
            </div>
            <SectionLabel>{tr('How long we keep it', 'हम इसे कब तक रखते हैं')}</SectionLabel>
            <div className="card-soft" style={{ marginBottom: 16 }}>
              <div className="kv"><span className="k">{tr('Your vault', 'आपका वॉल्ट')}</span><span className="v">{tr('Until you delete it', 'जब तक आप न हटाएँ')}</span></div>
              <div className="kv"><span className="k">{tr('Consultation records', 'परामर्श रिकॉर्ड')}</span><span className="v">{tr('3 years', '3 वर्ष')}</span></div>
              <div className="kv"><span className="k">{tr('Invoices', 'बिल')}</span><span className="v">{tr('As tax law requires', 'कर कानून अनुसार')}</span></div>
              <div className="kv"><span className="k">{tr('Security logs', 'सुरक्षा लॉग')}</span><span className="v">{tr('1 year', '1 वर्ष')}</span></div>
            </div>
            <SectionLabel>{tr('Your choices', 'आपके विकल्प')}</SectionLabel>
            <MList style={{ marginBottom: 14 }}>
              <MRow icon="person-check-fill" iconTone="purple" title={tr('Your data rights', 'आपके डेटा अधिकार')} sub={tr('See, correct, erase, nominate', 'देखें, सुधारें, मिटाएँ, नामित करें')} onClick={() => nav.push('dataRights')} />
              <MRow icon="toggles" iconTone="blue" title={tr('Withdraw a consent', 'सहमति वापस लें')} sub={tr('One switch each', 'हर एक के लिए एक स्विच')} onClick={() => nav.push('privacy')} />
              <MRow icon="chat-left-dots-fill" iconTone="amber" title={tr('Complain', 'शिकायत करें')} sub={tr('Grievance Officer, then the Data Protection Board', 'शिकायत अधिकारी, फिर डेटा संरक्षण बोर्ड')} onClick={() => nav.push('grievance')} />
            </MList>
            <p className="legal-foot">{tr('Notice v3.0 · DPDP Act, 2023 · we ask again before any new use', 'सूचना v3.0 · DPDP अधिनियम, 2023 · नए उपयोग से पहले दोबारा पूछते हैं')}</p>
          </React.Fragment>
        ) : (
          <React.Fragment>
            <div className="m-card plain-card" style={{ marginBottom: 16 }}>
              <PlainRow icon="exclamation-octagon-fill">{tr(<React.Fragment><b>Not an emergency service.</b> Call 112.</React.Fragment>, <React.Fragment><b>यह आपातकालीन सेवा नहीं है।</b> 112 पर कॉल करें।</React.Fragment>)}</PlainRow>
              <PlainRow icon="person-badge-fill">{tr(<React.Fragment><b>Doctors are independent</b> registered practitioners. A teleconsult can’t replace a physical exam.</React.Fragment>, <React.Fragment><b>डॉक्टर स्वतंत्र</b> पंजीकृत चिकित्सक हैं। टेली-परामर्श शारीरिक जाँच का विकल्प नहीं।</React.Fragment>)}</PlainRow>
              <PlainRow icon="capsule">{tr(<React.Fragment><b>Licensed pharmacies sell the medicines.</b> Rx items need a prescription.</React.Fragment>, <React.Fragment><b>दवाएँ लाइसेंसधारी फ़ार्मेसी बेचती हैं।</b> Rx दवाओं के लिए पर्चा ज़रूरी।</React.Fragment>)}</PlainRow>
              <PlainRow icon="graph-up">{tr(<React.Fragment><b>Scores are wellness insights</b>, not a diagnosis.</React.Fragment>, <React.Fragment><b>स्कोर वेलनेस संकेत हैं</b>, निदान नहीं।</React.Fragment>)}</PlainRow>
              <PlainRow icon="arrow-counterclockwise">{tr(<React.Fragment><b>Fees and refunds</b> are shown before you pay.</React.Fragment>, <React.Fragment><b>शुल्क व रिफ़ंड</b> भुगतान से पहले दिखते हैं।</React.Fragment>)}</PlainRow>
              <PlainRow icon="person-fill-lock">{tr(<React.Fragment><b>18 or older.</b> A parent or guardian manages a child’s account.</React.Fragment>, <React.Fragment><b>18 या अधिक।</b> बच्चे का खाता माता-पिता या अभिभावक संभालते हैं।</React.Fragment>)}</PlainRow>
            </div>
            <MButton variant="secondary" block icon="file-earmark-text" onClick={() => nav.toast(tr('Full terms open as a PDF', 'पूरी शर्तें PDF में खुलती हैं'), 'file-earmark-text')}>{tr('Read the full terms', 'पूरी शर्तें पढ़ें')}</MButton>
            <p className="legal-foot">{tr('Governed by the laws of India.', 'भारत के कानूनों के अधीन।')}</p>
          </React.Fragment>
        )}
      </div>
    </React.Fragment>
  );
}

// ── Reusable confirm sheet for destructive, non-recoverable actions ───
function ConfirmSheet({ title, sub, confirmLabel, icon = 'exclamation-triangle-fill', onConfirm, onClose, children }) {
  return (
    <BottomSheet modal title={title} sub={sub} onClose={onClose}>
      {children}
      <div style={{ display: 'flex', gap: 8, marginTop: 4 }}>
        <MButton variant="secondary" block onClick={onClose}>Cancel</MButton>
        <MButton variant="primary" block icon={icon} onClick={onConfirm} style={{ background: 'var(--danger)', boxShadow: 'none' }}>{confirmLabel}</MButton>
      </div>
    </BottomSheet>
  );
}

// ── Delete account: what goes, what the law makes us keep, then confirm ─
function DeleteAccountSheet({ nav, onClose }) {
  const [ok, setOk] = useRtState(false);
  return (
    <BottomSheet modal title="Delete your account?" sub="Erases your vault, meds, contacts and settings. Can’t be undone." onClose={onClose}>
      <div className="m-card plain-card" style={{ marginBottom: 12 }}>
        <PlainRow icon="hourglass-split">Closes now, erased after <b>14 days</b>. Sign in to cancel.</PlainRow>
        <PlainRow icon="archive-fill">Kept by law, locked and unused: consultations 3 years, invoices, logs 1 year.</PlainRow>
        <PlainRow icon="heart-pulse-fill">Your <b>ABHA stays</b> with NHA — we only unlink it.</PlainRow>
        <PlainRow icon="share-fill">All shares and consents are revoked.</PlainRow>
      </div>
      <MButton variant="secondary" block icon="download" onClick={() => nav.toast('Preparing your export — FHIR R4 + PDF', 'box-arrow-down')}>Download my data first</MButton>
      <div className="spacer-12" />
      <MCheck on={ok} onChange={setOk} label="I understand this can’t be undone" />
      <div className="spacer-12" />
      <div style={{ display: 'flex', gap: 8 }}>
        <MButton variant="secondary" block onClick={onClose}>Keep my account</MButton>
        <MButton variant="primary" block icon="trash3" disabled={!ok} onClick={() => { onClose(); nav.reset('splash'); nav.toast('Account closed · erasure on ' + rtDue(14) + ' · ref ' + rtRef('ER'), 'check-circle-fill'); }}
          style={ok ? { background: 'var(--danger)', boxShadow: 'none' } : { opacity: .5, pointerEvents: 'none' }}>Delete</MButton>
      </div>
    </BottomSheet>
  );
}

// reference + due-date helpers for tracked requests
const RT_MON = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const rtDue = (days) => { const d = new Date(2026, 5, 12 + days); return `${d.getDate()} ${RT_MON[d.getMonth()]} ${d.getFullYear()}`; };
let rtSeq = 4120;
const rtRef = (p) => `${p}-${++rtSeq}`;

// ── Data-principal rights centre ──────────────────────────────────────
function ScreenDataRights({ nav, params }) {
  const { CONTACTS } = window.DB;
  const [sheet, setSheet] = useRtState((params && params.erase) ? 'erase' : null);
  const [nominee, setNominee] = useRtState(null);
  const [pick, setPick] = useRtState(CONTACTS[0].name);
  const [reqs, setReqs] = useRtState([]);
  const log = (kind, days) => {
    const r = { ref: rtRef('DR'), kind, due: rtDue(days) };
    setReqs((x) => [r, ...x]);
    nav.toast(`${kind} · ref ${r.ref} · due by ${r.due}`, 'check-circle-fill');
  };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Your data rights" />
      <div className="scroll">
        <p className="muted" style={{ fontSize: 13, margin: '0 2px 14px' }}>Free to use. Never affects your care.</p>
        <SectionLabel>Know and control</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow icon="eye-fill" iconTone="blue" title="See what we hold" sub="Your data and who received it" onClick={() => setSheet('summary')} />
          <MRow icon="download" iconTone="green" title="Download my data" sub="FHIR R4 + PDF" onClick={() => log('Data export', 2)} />
          <MRow icon="pencil-fill" iconTone="purple" title="Correct or update" sub="Fix what’s wrong or out of date" onClick={() => nav.push('account')} />
          <MRow icon="toggles" iconTone="amber" title="Withdraw a consent" sub="Research, analytics, location, ABHA" onClick={() => nav.push('privacy')} />
          <MRow icon="trash3" iconTone="red" title="Erase my data" sub="Account and vault" onClick={() => setSheet('erase')} />
        </MList>

        <SectionLabel>If you can’t act yourself</SectionLabel>
        <MList>
          <MRow icon="person-heart" iconTone="purple" title="Nominee" sub={nominee ? `${nominee} · acts only if you die or can’t` : 'Acts only if you die or can’t'}
            right={<MStatus tone={nominee ? 'green' : 'gray'} dot={false}>{nominee ? 'Set' : 'Not set'}</MStatus>} onClick={() => setSheet('nominee')} />
        </MList>
        <div className="spacer-16" />

        <SectionLabel>Your requests</SectionLabel>
        {reqs.length === 0
          ? <div className="card-soft" style={{ marginBottom: 16 }}><p className="muted" style={{ fontSize: 13, lineHeight: 1.5, margin: 0 }}>None open. Each request gets a reference and a due date.</p></div>
          : <MList style={{ marginBottom: 16 }}>{reqs.map((r) => (
              <MRow key={r.ref} icon="hourglass-split" iconTone="amber" title={r.kind} sub={`Ref ${r.ref} · due by ${r.due}`} chev={false} right={<MStatus tone="amber" dot={false}>In progress</MStatus>} />
            ))}</MList>}

        <MList>
          <MRow icon="file-earmark-text-fill" iconTone="blue" title="Privacy notice" sub="What we collect and why" onClick={() => nav.push('privacyNotice')} />
          <MRow icon="chat-left-dots-fill" iconTone="amber" title="Grievance Officer" sub="Answered within 15 days" onClick={() => nav.push('grievance')} />
        </MList>
      </div>

      {sheet === 'summary' && (
        <BottomSheet modal title="What we hold about you" sub="The full copy arrives as a download." onClose={() => setSheet(null)}>
          <div className="card-soft" style={{ marginBottom: 12 }}>
            <div className="kv"><span className="k">Profile</span><span className="v">Name, date of birth, sex, mobile, email, address</span></div>
            <div className="kv"><span className="k">Vault</span><span className="v">286 records · 9 medications</span></div>
            <div className="kv"><span className="k">ABHA</span><span className="v">Linked · 5 facilities · 2 active consents</span></div>
            <div className="kv"><span className="k">Shared with</span><span className="v">Dr. Amita Rao · Sample Health · Maple Pharmacy</span></div>
            <div className="kv"><span className="k">Processors</span><span className="v">Cloud, SMS and payment partners in India</span></div>
          </div>
          <MButton variant="primary" block icon="envelope-fill" onClick={() => { setSheet(null); log('Data summary', 7); }}>Send me the full summary</MButton>
          <div className="spacer-8" />
          <MButton variant="ghost" block icon="clock-history" onClick={() => { setSheet(null); nav.push('accessLog'); }}>Open access log</MButton>
        </BottomSheet>
      )}

      {sheet === 'nominee' && (
        <BottomSheet modal title="Choose a nominee" sub="Uses your data rights if you die or can’t act. Change any time." onClose={() => setSheet(null)}>
          <div className="stack-10" role="radiogroup" aria-label="Nominee" style={{ marginBottom: 12 }}>
            {CONTACTS.map((c) => (
              <button key={c.name} type="button" role="radio" aria-checked={pick === c.name} className="method-card" style={{ borderColor: pick === c.name ? 'var(--action)' : undefined }} onClick={() => setPick(c.name)}>
                <Avatar tone={c.tone} size={40} radius={13}>{c.initials}</Avatar>
                <div style={{ flex: 1, minWidth: 0 }}><p className="mc-t">{c.name}</p><p className="mc-s">{c.rel}</p></div>
                <span aria-hidden="true" style={{ width: 22, height: 22, borderRadius: '50%', border: `2px solid ${pick === c.name ? 'var(--action)' : 'var(--border-2)'}`, background: pick === c.name ? 'var(--action)' : 'transparent', color: '#fff', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 11, flexShrink: 0 }}>{pick === c.name && <I name="check-lg" />}</span>
              </button>
            ))}
          </div>
          <MButton variant="primary" block icon="check-lg" onClick={() => { setNominee(pick); setSheet(null); nav.toast(`${pick} is now your nominee`, 'person-heart'); }}>Save nominee</MButton>
          {nominee && <React.Fragment><div className="spacer-8" /><MButton variant="ghost danger" block onClick={() => { setNominee(null); setSheet(null); nav.toast('Nominee removed', 'person-dash'); }}>Remove nominee</MButton></React.Fragment>}
        </BottomSheet>
      )}

      {sheet === 'erase' && <DeleteAccountSheet nav={nav} onClose={() => setSheet(null)} />}
    </React.Fragment>
  );
}

// ── Grievance Officer / DPO + escalation ladder ───────────────────────
function ScreenGrievance({ nav }) {
  const ladder = [
    ['shield-lock-fill', 'blue', 'Data Protection Board of India', 'How your personal data was used'],
    ['heart-pulse-fill', 'teal', 'ABDM grievance portal · 14477', 'ABHA, linked records and consents'],
    ['person-badge-fill', 'purple', 'State Medical Council / NMC', 'A doctor’s conduct or advice'],
    ['capsule', 'red', 'State Drugs Control Department', 'A pharmacy or a medicine'],
    ['receipt', 'amber', 'IRDAI Bima Bharosa', 'An insurance claim'],
    ['telephone-fill', 'green', 'National Consumer Helpline · 1915', 'Orders, payments and refunds'],
  ];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Grievance redressal" />
      <div className="scroll">
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div style={{ display: 'flex', gap: 12, alignItems: 'center', marginBottom: 6 }}>
            <span className="ico tone-amber" style={{ width: 44, height: 44, borderRadius: 14, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 19, flexShrink: 0 }}><I name="person-lines-fill" /></span>
            <div style={{ flex: 1, minWidth: 0 }}>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15.5, margin: 0, color: 'var(--fg-1)' }}>Grievance Officer · India</p>
              <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>Also the data-protection contact</p>
            </div>
          </div>
          <div className="kv"><span className="k">Name</span><span className="v"><span className="ph-fill">Officer’s name</span></span></div>
          <div className="kv"><span className="k">Email</span><span className="v"><span className="ph-fill">Grievance email</span></span></div>
          <div className="kv"><span className="k">Phone</span><span className="v"><span className="ph-fill">Phone · working hours</span></span></div>
          <div className="kv"><span className="k">Address</span><span className="v"><span className="ph-fill">Registered office address</span></span></div>
        </div>

        <SectionLabel>What happens next</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Acknowledged</span><span className="v">Within 24 hours</span></div>
          <div className="kv"><span className="k">Resolved</span><span className="v">Within 15 days</span></div>
          <div className="kv"><span className="k">Data requests</span><span className="v">90 days at most</span></div>
        </div>
        <MButton variant="primary" block icon="chat-left-dots-fill" onClick={() => nav.push('supportChat', { topic: 'Grievance' })}>Raise a grievance</MButton>
        <div className="spacer-8" />
        <MButton variant="secondary" block icon="envelope-fill" onClick={() => nav.toast('Opens your email app with the reference attached', 'envelope-fill')}>Email the Grievance Officer</MButton>

        <div className="spacer-16" />
        <SectionLabel>If we don’t resolve it</SectionLabel>
        <MList>
          {ladder.map(([icon, tone, t, s]) => <MRow key={t} icon={icon} iconTone={tone} title={t} sub={s} chev={false} />)}
        </MList>
        <p className="legal-foot">Write to us first. Complaining never affects your care.</p>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { NOTICE_ROWS, NoticeTable, ScreenPrivacyNotice, ScreenDataRights, ScreenGrievance, DeleteAccountSheet, ConfirmSheet });

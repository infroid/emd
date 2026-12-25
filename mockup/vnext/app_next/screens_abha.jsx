// screens_abha.jsx — ABHA hub, onboarding, create/link flow, card, profile.

const { useState: useAbhaScrState, useEffect: useAbhaScrEffect } = React;

// Tappable consent / checkbox row used across ABHA flows
function CheckRow({ on, onChange, title, sub }) {
  return (
    <button type="button" role="checkbox" aria-checked={on} aria-label={title} className="method-card" style={{ alignItems: 'flex-start', minHeight: 44 }} onClick={() => onChange(!on)}>
      <span aria-hidden="true" style={{ width: 22, height: 22, borderRadius: 7, marginTop: 1, flexShrink: 0, border: `2px solid ${on ? 'var(--action)' : 'var(--border-2)'}`, background: on ? 'var(--action)' : 'transparent', color: '#fff', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 12 }}>{on && <I name="check-lg" />}</span>
      <div style={{ flex: 1 }}>
        <p className="mc-t" style={{ fontSize: 13.5 }}>{title}</p>
        {sub && <p className="mc-s">{sub}</p>}
      </div>
    </button>
  );
}

// ── Onboarding (shown by the hub when ABHA is not yet linked) ──────────
function AbhaOnboard({ nav }) {
  const A = useAbha(); const { tr } = A;
  const benefits = [
    ['folder-symlink-fill', 'blue',   tr('Link records from any ABDM hospital or lab', 'किसी भी ABDM अस्पताल या लैब से रिकॉर्ड जोड़ें')],
    ['qr-code-scan',        'amber',  tr('Skip OPD queues with Scan & Share', 'Scan & Share से OPD कतार छोड़ें')],
    ['shield-lock-fill',    'purple', tr('You control every share with consent', 'हर साझा आपकी सहमति से')],
    ['hospital-fill',       'green',  tr('Works across 2 lakh+ facilities in India', 'भारत की 2 लाख+ सुविधाओं पर मान्य')],
  ];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="ABHA"
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <div className="abha-hero">
          <div className="dotgrid" style={{ position: 'absolute', inset: 0, opacity: .16 }} />
          <div style={{ position: 'relative' }}>
            <span style={{ display: 'inline-flex' }}><AbhaMark size={62} /></span>
            <h2>{tr('One health ID for all your care', 'सभी इलाज के लिए एक हेल्थ आईडी')}</h2>
            <p>{tr('Your Ayushman Bharat Health Account links every prescription, lab report and hospital visit — securely, and only with your consent.', 'आपका आयुष्मान भारत हेल्थ अकाउंट हर पर्ची, रिपोर्ट और अस्पताल विज़िट को सुरक्षित रूप से जोड़ता है — केवल आपकी सहमति से।')}</p>
          </div>
        </div>

        <div className="stack-10" style={{ marginTop: 16 }}>
          {benefits.map(([icon, tone, label]) => (
            <div key={icon} style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <span className={`ico tone-${tone}`} style={{ width: 38, height: 38, borderRadius: 12, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 17, flexShrink: 0 }}><I name={icon} /></span>
              <p style={{ fontSize: 13.5, color: 'var(--fg-1)', fontWeight: 600, margin: 0, lineHeight: 1.35 }}>{label}</p>
            </div>
          ))}
        </div>

        <div className="spacer-16" />
        <MButton variant="primary" block iconRight="arrow-right" onClick={() => nav.push('abhaCreate')}>{tr('Create or link ABHA', 'ABHA बनाएँ या जोड़ें')}</MButton>
        <p className="muted center" style={{ fontSize: 11.5, marginTop: 12, lineHeight: 1.5 }}>{tr('Free · issued by the National Health Authority · takes under 3 minutes', 'निःशुल्क · राष्ट्रीय स्वास्थ्य प्राधिकरण द्वारा · 3 मिनट से कम')}</p>
      </div>
    </React.Fragment>
  );
}

// ── ABHA hub ───────────────────────────────────────────────────────────
function ScreenAbhaHub({ nav }) {
  const A = useAbha(); const { tr } = A;
  if (!A.linked) return <AbhaOnboard nav={nav} />;
  const id = A.identity;
  const pending = A.requests.length;
  const qa = [
    ['qr-code-scan',       'blue',   tr('Scan & Share', 'स्कैन और शेयर'),   tr('OPD in seconds', 'सेकंड में OPD'),    () => nav.push('abhaScan')],
    ['person-vcard-fill',  'purple', tr('ABHA card', 'ABHA कार्ड'),          tr('View & share QR', 'QR देखें/शेयर'),   () => nav.push('abhaCard')],
    ['folder-fill',        'green',  tr('Linked records', 'जुड़े रिकॉर्ड'),   `${A.records.length} ${tr('records', 'रिकॉर्ड')}`, () => nav.push('abhaRecords')],
    ['shield-check',       'amber',  tr('Consent', 'सहमति'),                 pending ? `${pending} ${tr('pending', 'लंबित')}` : tr('Manage', 'प्रबंधित करें'), () => nav.push('abhaConsent')],
    ['hospital-fill',      'blue',   tr('Facilities', 'सुविधाएँ'),           `${A.facilities.length} ${tr('linked', 'जुड़ी')}`, () => nav.push('abhaFacilities')],
    ['gear-fill',          'gray',   tr('ABHA profile', 'ABHA प्रोफ़ाइल'),   tr('Manage identity', 'पहचान प्रबंधन'),   () => nav.push('abhaProfile')],
    ['people-fill',        'red',    tr('Minor dependents', 'अवयस्क आश्रित'), `${(A.identity && (window.DB.ABHA.dependents || []).length) || 0} ${tr('managed', 'प्रबंधित')}`, () => nav.push('abhaDependents')],
  ];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="ABHA"
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <AbhaCard variant={A.tweaks.cardStyle} identity={{ ...id, number: abhaMask(id.number, 0, 4) }} tr={tr} onFlip={() => nav.push('abhaCard')} />

        <div style={{ display: 'flex', gap: 8, marginTop: 14 }}>
          <MButton variant="primary" block icon="qr-code-scan" onClick={() => nav.push('abhaScan')}>{tr('Scan & Share', 'स्कैन और शेयर')}</MButton>
          <MButton variant="secondary" icon="qr-code" ariaLabel="Show my ABHA QR" onClick={() => nav.push('abhaCard')} style={{ flexShrink: 0 }} />
        </div>

        {pending > 0 && (
          <React.Fragment>
            <div className="spacer-16" />
            <button className="method-card" style={{ borderColor: 'var(--emd-warning)', borderStyle: 'solid' }} onClick={() => nav.push('abhaConsent')}>
              <span className="ico tone-amber mc-ico" style={{ width: 44, height: 44, borderRadius: 13 }}><I name="bell-fill" /></span>
              <div style={{ flex: 1 }}>
                <p className="mc-t">{pending} {tr('consent request', 'सहमति अनुरोध')}{pending > 1 ? tr('s', '') : ''}</p>
                <p className="mc-s">{tr('A provider wants to access your records', 'एक प्रदाता आपके रिकॉर्ड देखना चाहता है')}</p>
              </div>
              <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
            </button>
          </React.Fragment>
        )}

        <div className="spacer-16" />
        <GLaunch items={[
          { icon: 'person-vcard-fill', tone: 'purple', label: tr('Card', 'कार्ड'), aria: tr('ABHA card and QR', 'ABHA कार्ड व QR'), onClick: () => nav.push('abhaCard') },
          { icon: 'folder-fill', tone: 'green', label: tr('Records', 'रिकॉर्ड'), badge: A.records.length, onClick: () => nav.push('abhaRecords') },
          { icon: 'shield-check', tone: 'amber', label: tr('Consents', 'सहमति'), badge: pending || null, alert: pending > 0, onClick: () => nav.push('abhaConsent') },
          { icon: 'hospital-fill', tone: 'blue', label: tr('Facilities', 'सुविधाएँ'), badge: A.facilities.length, onClick: () => nav.push('abhaFacilities') },
          { icon: 'people-fill', tone: 'teal', label: tr('Children', 'बच्चे'), aria: tr('Minor dependents', 'अवयस्क आश्रित'), onClick: () => nav.push('abhaDependents') },
          { icon: 'unlock-fill', tone: 'red', label: tr('Emergency', 'आपात'), aria: tr('Emergency access, Break the Glass', 'आपातकालीन पहुँच'), onClick: () => nav.push('abhaEmergency') },
          { icon: 'gear-fill', tone: 'gray', label: tr('Profile', 'प्रोफ़ाइल'), aria: tr('ABHA profile', 'ABHA प्रोफ़ाइल'), onClick: () => nav.push('abhaProfile') },
          { icon: 'telephone-fill', tone: 'green', label: '14477', aria: tr('Call the ABDM helpline 14477', 'ABDM हेल्पलाइन 14477'), onClick: () => nav.toast(tr('Calling the ABDM helpline 14477…', 'ABDM हेल्पलाइन 14477 पर कॉल…'), 'telephone-fill') },
        ]} />
        <p className="legal-foot">{tr('Shared only with your consent. Records stay with providers.', 'केवल आपकी सहमति से साझा। रिकॉर्ड प्रदाता के पास रहते हैं।')}</p>
      </div>
    </React.Fragment>
  );
}

// ── Create / link ABHA ─────────────────────────────────────────────────
// Send OTP stays disabled until the identifier is well-formed AND ABDM consent
// is affirmatively checked. The OTP step opens empty and fails closed.
const ABHA_DEMO_CODE = '123456';
const ABHA_METHOD_STEPS = ['aadhaar', 'mobile', 'dl', 'pan', 'existing'];
const ABHA_OTP_EMPTY = ['', '', '', '', '', ''];
const abhaDigits = (s) => (s || '').replace(/\D/g, '');
const abhaIdValid = {
  aadhaar: (v) => abhaDigits(v).length === 12,
  mobile: (v) => /^\+[1-9]\d{7,14}$/.test((v || '').replace(/[\s\-()]/g, '')),
  dl: (v) => /^[A-Z]{2}\d{13}$/i.test((v || '').replace(/[\s\-]/g, '')),
  pan: (v) => /^[A-Z]{5}\d{4}[A-Z]$/i.test((v || '').trim()),
  existingNumber: (v) => abhaDigits(v).length === 14,
  existingAddress: (v) => /^[a-z0-9.]{3,}@abdm$/i.test((v || '').trim()),
};
// Mask every alphanumeric except the first `head` and last `tail`; separators survive.
const abhaMask = (v, head, tail) => {
  const chars = (v || '').trim().split('');
  const pos = chars.map((c, i) => (/[a-z0-9]/i.test(c) ? i : -1)).filter(i => i >= 0);
  pos.forEach((ci, k) => { if (k >= head && k < pos.length - tail) chars[ci] = '•'; });
  return chars.join('');
};
const abhaMaskAddr = (v) => { const s = (v || '').trim(); const at = s.indexOf('@'); return at < 0 ? abhaMask(s, 2, 0) : abhaMask(s.slice(0, at), 2, 0) + s.slice(at); };

function ScreenAbhaCreate({ nav, params }) {
  const A = useAbha(); const { tr } = A;
  const authFlow = !!(params && params.auth); // entered from the sign-in sheets
  const start = (params && params.start) || 'method';
  const [step, setStep] = useAbhaScrState(start);
  const [method, setMethod] = useAbhaScrState(ABHA_METHOD_STEPS.includes(start) ? start : 'aadhaar');
  const [consent, setConsent] = useAbhaScrState(false);
  const [existMode, setExistMode] = useAbhaScrState('number');
  const [addr, setAddr] = useAbhaScrState('aarav.patel');
  const [doneRevealed, setDoneRevealed] = useAbhaScrState(false); // ABHA number masked by default on the success step
  const [ids, setIds] = useAbhaScrState({ aadhaar: '7412 8890 3369', mobile: '+91 98765 43210', dl: 'KA01 2019 0456712', pan: 'ABCPP4471K', existingNumber: '91-4271-8850-3369', existingAddress: 'aarav.patel@abdm' });
  const setId = (k) => (e) => setIds({ ...ids, [k]: e.target.value });
  const [otpDigits, setOtpDigits] = useAbhaScrState(ABHA_OTP_EMPTY);
  const [otpCool, setOtpCool] = useAbhaScrState(0);
  const [otpLeft, setOtpLeft] = useAbhaScrState(600);
  const [otpAttempts, setOtpAttempts] = useAbhaScrState(0);
  const [otpErr, setOtpErr] = useAbhaScrState('');
  const linking = method === 'existing';

  useAbhaScrEffect(() => { if (step === 'done') A.setLinked(true); }, [step]);
  useAbhaScrEffect(() => { if (step !== 'otp' || otpCool <= 0) return; const t = setTimeout(() => setOtpCool(otpCool - 1), 1000); return () => clearTimeout(t); }, [otpCool, step]);
  useAbhaScrEffect(() => { if (step !== 'otp' || otpLeft <= 0) return; const t = setTimeout(() => setOtpLeft(otpLeft - 1), 1000); return () => clearTimeout(t); }, [otpLeft, step]);

  const stepIdOk = { aadhaar: abhaIdValid.aadhaar(ids.aadhaar), mobile: abhaIdValid.mobile(ids.mobile), dl: abhaIdValid.dl(ids.dl), pan: abhaIdValid.pan(ids.pan), existing: existMode === 'number' ? abhaIdValid.existingNumber(ids.existingNumber) : abhaIdValid.existingAddress(ids.existingAddress) }[step];
  const canSend = !!stepIdOk && consent;
  const sendOtp = () => { if (!canSend) return; setOtpDigits(ABHA_OTP_EMPTY); setOtpAttempts(0); setOtpErr(''); setOtpLeft(600); setOtpCool(30); setStep('otp'); };
  const resendOtp = () => { setOtpDigits(ABHA_OTP_EMPTY); setOtpAttempts(0); setOtpErr(''); setOtpLeft(600); setOtpCool(30); };
  const otpExpired = otpLeft <= 0;
  const otpLocked = otpAttempts >= 3;
  const canVerify = otpDigits.every(Boolean) && !otpExpired && !otpLocked;
  const verifyOtp = () => {
    if (!canVerify) return;
    if (otpDigits.join('') !== ABHA_DEMO_CODE) {
      const n = otpAttempts + 1; setOtpAttempts(n); setOtpDigits(ABHA_OTP_EMPTY);
      setOtpErr(n >= 3 ? tr('Too many incorrect attempts. Request a new code to try again.', 'कई गलत प्रयास। नया कोड मंगाकर पुनः प्रयास करें।') : tr(`That code isn't right. ${3 - n} attempt${3 - n === 1 ? '' : 's'} left.`, `कोड सही नहीं। ${3 - n} प्रयास शेष।`));
      return;
    }
    setStep(linking ? 'done' : 'address');
  };
  const dest = method === 'existing'
    ? (existMode === 'number'
      ? { pre: tr('Sent to the mobile registered with ABHA', 'ABHA से जुड़े मोबाइल पर भेजा गया:'), val: abhaMask(ids.existingNumber, 0, 4) }
      : { pre: tr('Sent to the mobile registered for', 'इस पते से जुड़े मोबाइल पर भेजा गया:'), val: abhaMaskAddr(ids.existingAddress) })
    : method === 'mobile' ? { pre: tr('Sent to', 'भेजा गया:'), val: abhaMask(ids.mobile, 2, 4) }
    : method === 'dl' ? { pre: tr('Sent to the mobile linked with DL', 'DL से जुड़े मोबाइल पर भेजा गया:'), val: abhaMask(ids.dl, 4, 4) }
    : method === 'pan' ? { pre: tr('Sent to the mobile linked with PAN', 'पैन से जुड़े मोबाइल पर भेजा गया:'), val: abhaMask(ids.pan, 2, 3) }
    : { pre: tr('Sent to the mobile linked with Aadhaar', 'आधार से जुड़े मोबाइल पर भेजा गया:'), val: abhaMask(ids.aadhaar, 0, 4) };

  const idx = { method: 0, aadhaar: 1, mobile: 1, dl: 1, pan: 1, existing: 1, otp: 2, address: 3, done: 4 }[step] ?? 0;
  const back = () => {
    if (step === 'method') return nav.pop();
    if (step === 'otp') return setStep(ABHA_METHOD_STEPS.includes(method) ? method : 'aadhaar');
    if (step === 'address') return setStep('otp');
    if (ABHA_METHOD_STEPS.includes(step)) return step === start ? nav.pop() : setStep('method');
    return nav.pop();
  };

  const methods = [
    ['aadhaar', 'fingerprint', 'blue',   tr('Aadhaar number', 'आधार नंबर'),       tr('OTP to your Aadhaar-linked mobile', 'आधार से जुड़े मोबाइल पर OTP')],
    ['mobile',  'phone',    'green',  tr('Mobile number', 'मोबाइल नंबर'),      tr('Self-declared details + OTP', 'स्वघोषित विवरण + OTP')],
    ['dl',      'card-text','amber',  tr('Driving licence', 'ड्राइविंग लाइसेंस'), tr('Assisted verification', 'सहायता-आधारित सत्यापन')],
    ['pan',     'credit-card-2-front-fill', 'teal', tr('PAN card', 'पैन कार्ड'), tr('KYC with your PAN + OTP', 'पैन + OTP से KYC')],
    ['existing','link-45deg','purple',tr('I already have ABHA', 'मेरे पास ABHA है'), tr('Link with number or address', 'नंबर या पते से जोड़ें')],
  ];
  const thiingFor = { aadhaar: 'assets/thiings-idcard.png', mobile: 'assets/thiings-desktop-telephone.png', dl: 'assets/thiings-idcard.png', pan: 'assets/thiings-idcard.png', existing: 'assets/thiings-key.png' };

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={back} />} title={linking ? tr('Link ABHA', 'ABHA जोड़ें') : tr('Create ABHA', 'ABHA बनाएँ')}
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        {step !== 'done' && <div style={{ marginBottom: 18 }}><StepDots n={4} i={idx} /></div>}

        {step === 'method' && (
          <React.Fragment>
            <p className="muted" style={{ fontSize: 13.5, margin: '0 0 14px', lineHeight: 1.5 }}>{tr('Choose how to verify. Your ABHA is free and issued instantly.', 'सत्यापन का तरीका चुनें। आपका ABHA निःशुल्क और तुरंत जारी होता है।')}</p>
            <div className="stack-10">
              {methods.map(([id, icon, tone, t, s]) => (
                <button key={id} className="method-card" onClick={() => { setMethod(id); setConsent(false); setStep(id); }}>
                  <span className={`ico tone-${tone} mc-ico`}><I name={icon} /></span>
                  <div style={{ flex: 1 }}><p className="mc-t">{t}</p><p className="mc-s">{s}</p></div>
                  <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
                </button>
              ))}
            </div>
          </React.Fragment>
        )}

        {(step === 'aadhaar' || step === 'mobile' || step === 'dl' || step === 'pan') && (
          <React.Fragment>
            <div style={{ textAlign: 'center', marginBottom: 6 }}><img src={thiingFor[step]} alt="" style={{ width: 66, height: 66, objectFit: 'contain' }} /></div>
            {step === 'aadhaar' && <MField label={tr('Aadhaar number', 'आधार नंबर')} placeholder="XXXX XXXX XXXX" value={ids.aadhaar} onChange={setId('aadhaar')} type="tel" error={ids.aadhaar && !abhaIdValid.aadhaar(ids.aadhaar) ? tr('Aadhaar is 12 digits.', 'आधार 12 अंकों का होता है।') : ''} help={tr('A one-time password will be sent to your Aadhaar-linked mobile.', 'आधार से जुड़े मोबाइल पर OTP भेजा जाएगा।')} />}
            {step === 'mobile' && <MField label={tr('Mobile number', 'मोबाइल नंबर')} placeholder="+91 XXXXX XXXXX" value={ids.mobile} onChange={setId('mobile')} type="tel" error={ids.mobile && !abhaIdValid.mobile(ids.mobile) ? tr('Include the country code, e.g. +91 98765 43210.', 'देश कोड सहित लिखें, जैसे +91 98765 43210।') : ''} help={tr('We\u2019ll verify this number with an OTP.', 'OTP से इस नंबर की पुष्टि होगी।')} />}
            {step === 'dl' && <MField label={tr('Driving licence number', 'ड्राइविंग लाइसेंस नंबर')} placeholder="KA01 20XX XXXXXXX" value={ids.dl} onChange={setId('dl')} error={ids.dl && !abhaIdValid.dl(ids.dl) ? tr('Enter the full licence number, e.g. KA01 2019 0456712.', 'पूरा लाइसेंस नंबर लिखें, जैसे KA01 2019 0456712।') : ''} help={tr('Driving-licence ABHA is completed in assisted mode.', 'DL से ABHA सहायता-मोड में पूरा होता है।')} />}
            {step === 'pan' && <MField label={tr('PAN', 'पैन')} placeholder="ABCDE1234F" value={ids.pan} onChange={setId('pan')} error={ids.pan && !abhaIdValid.pan(ids.pan) ? tr('PAN looks like ABCDE1234F.', 'पैन ऐसा दिखता है: ABCDE1234F।') : ''} help={tr('Your PAN is verified with an OTP to your linked mobile.', 'पैन आपके मोबाइल पर OTP से सत्यापित होगा।')} />}
            <div className="spacer-12" />
            <CheckRow on={consent} onChange={setConsent}
              title={tr('I consent to ABDM verification', 'मैं ABDM सत्यापन को सहमति देता/देती हूँ')}
              sub={tr('I allow the NHA to verify my identity to create my ABHA, per the ABDM policy.', 'ABDM नीति अनुसार NHA को मेरी पहचान सत्यापित करने की अनुमति है।')} />
            <div className="spacer-16" />
            <MButton variant="primary" block iconRight="arrow-right" onClick={sendOtp} disabled={!canSend} style={{ opacity: canSend ? 1 : .5, pointerEvents: canSend ? 'auto' : 'none' }}>{tr('Send OTP', 'OTP भेजें')}</MButton>
          </React.Fragment>
        )}

        {step === 'existing' && (
          <React.Fragment>
            <p className="muted" style={{ fontSize: 13.5, margin: '0 0 14px' }}>{tr('Link the ABHA you already have to EaseMyDisease.', 'अपना मौजूदा ABHA EaseMyDisease से जोड़ें।')}</p>
            <MSeg options={[{ value: 'number', label: tr('ABHA number', 'ABHA नंबर') }, { value: 'address', label: tr('ABHA address', 'ABHA पता') }]} value={existMode} onChange={setExistMode} />
            <div className="spacer-12" />
            {existMode === 'number'
              ? <MField label={tr('14-digit ABHA number', '14-अंकीय ABHA नंबर')} placeholder="XX-XXXX-XXXX-XXXX" value={ids.existingNumber} onChange={setId('existingNumber')} type="tel" error={ids.existingNumber && !abhaIdValid.existingNumber(ids.existingNumber) ? tr('ABHA number is 14 digits.', 'ABHA नंबर 14 अंकों का होता है।') : ''} />
              : <MField label={tr('ABHA address', 'ABHA पता')} placeholder="name@abdm" value={ids.existingAddress} onChange={setId('existingAddress')} error={ids.existingAddress && !abhaIdValid.existingAddress(ids.existingAddress) ? tr('ABHA address looks like name@abdm.', 'ABHA पता ऐसा होता है: name@abdm।') : ''} />}
            <div className="spacer-12" />
            <CheckRow on={consent} onChange={setConsent}
              title={tr('I consent to ABDM verification', 'मैं ABDM सत्यापन को सहमति देता/देती हूँ')}
              sub={tr('I allow the NHA to verify my identity to link my ABHA, per the ABDM policy.', 'ABDM नीति अनुसार NHA को मेरा ABHA जोड़ने हेतु मेरी पहचान सत्यापित करने की अनुमति है।')} />
            <div className="spacer-16" />
            <MButton variant="primary" block iconRight="arrow-right" onClick={sendOtp} disabled={!canSend} style={{ opacity: canSend ? 1 : .5, pointerEvents: canSend ? 'auto' : 'none', justifyContent: 'center' }}>{tr('Send OTP', 'OTP भेजें')}</MButton>
          </React.Fragment>
        )}

        {step === 'otp' && (
          <React.Fragment>
            <div style={{ textAlign: 'center', marginBottom: 14 }}>
              <div style={{ width: 64, height: 64, borderRadius: 20, background: 'var(--action-soft)', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', marginBottom: 12 }}><I name="shield-lock-fill" style={{ fontSize: 28, color: 'var(--action)' }} /></div>
              <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 19, margin: '0 0 5px' }}>{tr('Enter OTP', 'OTP दर्ज करें')}</h3>
              <p className="muted" style={{ fontSize: 13, margin: 0 }}>{dest.pre} <strong style={{ color: 'var(--fg-1)' }}>{dest.val}</strong></p>
            </div>
            <OtpFields digits={otpDigits} onChange={(d) => { setOtpDigits(d); if (otpErr && !otpLocked) setOtpErr(''); }} invalid={!!(otpErr || otpExpired)} disabled={otpLocked} />
            {(otpErr || otpExpired)
              ? <p role="alert" style={{ fontSize: 12.5, color: 'var(--accent-text)', fontWeight: 600, margin: '10px 2px 0', lineHeight: 1.45, textAlign: 'center' }}><I name="exclamation-circle-fill" style={{ marginRight: 6 }} />{otpLocked ? otpErr : otpExpired ? tr('This code has expired. Request a new one.', 'कोड की अवधि समाप्त। नया कोड मंगाएँ।') : otpErr}</p>
              : <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '10px 2px 0', textAlign: 'center' }}>{tr('Expires in', 'समाप्ति')} {Math.floor(Math.max(0, otpLeft) / 60)}:{String(Math.max(0, otpLeft) % 60).padStart(2, '0')} · {3 - otpAttempts} {tr('attempts left', 'प्रयास शेष')}</p>}
            <div style={{ display: 'flex', justifyContent: 'center', marginTop: 4 }}>
              <button className="m-btn ghost" disabled={otpCool > 0} onClick={resendOtp} style={{ padding: '8px 12px', minHeight: 44, fontSize: 13, opacity: otpCool > 0 ? .6 : 1 }}>{otpCool > 0 ? tr(`Resend in 0:${String(otpCool).padStart(2, '0')}`, `0:${String(otpCool).padStart(2, '0')} में पुनः भेजें`) : tr('Resend code', 'कोड पुनः भेजें')}</button>
            </div>
            <div className="m-banner info"><I name="phone-fill" /><div><span className="t">{authFlow ? tr('Nothing is signed in yet', 'अभी साइन इन नहीं हुआ') : tr('Nothing is linked yet', 'अभी कुछ जुड़ा नहीं')}</span>{authFlow ? tr('Verifying the OTP is what signs you in. This screen never signs you in on its own.', 'OTP सत्यापन ही आपको साइन इन करता है। यह स्क्रीन अपने-आप साइन इन नहीं करती।') : tr('Verifying the OTP is what creates or links your ABHA. This screen never does it on its own.', 'OTP सत्यापन ही ABHA बनाता/जोड़ता है। यह स्क्रीन अपने-आप कुछ नहीं करती।')}</div></div>
            <div className="spacer-16" />
            <MButton variant="primary" block iconRight="arrow-right" onClick={verifyOtp} disabled={!canVerify} style={canVerify ? undefined : { opacity: .55, pointerEvents: 'none' }}>{tr('Verify', 'सत्यापित करें')}</MButton>
            <div className="spacer-12" />
            <ProtoBox>
              <p className="muted" style={{ fontSize: 12, margin: '4px 0 10px', lineHeight: 1.5 }}>{tr('No OTP is sent and no ABDM call is made. The demo code is', 'कोई OTP नहीं भेजा जाता, कोई ABDM कॉल नहीं होती। डेमो कोड है')} <strong style={{ fontFamily: 'var(--font-mono)', color: 'var(--fg-1)' }}>{ABHA_DEMO_CODE}</strong> {tr('— any other complete code is rejected.', '— कोई भी अन्य पूरा कोड अस्वीकार होगा।')}</p>
              <MButton variant="secondary" block icon="123" onClick={() => { if (!otpLocked && !otpExpired) setOtpDigits(ABHA_DEMO_CODE.split('')); }} disabled={otpLocked || otpExpired} style={(otpLocked || otpExpired) ? { opacity: .55, pointerEvents: 'none' } : undefined}>{tr('Demo: fill the OTP', 'डेमो: OTP भरें')}</MButton>
            </ProtoBox>
          </React.Fragment>
        )}

        {step === 'address' && (
          <React.Fragment>
            <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 19, margin: '0 0 5px' }}>{tr('Choose your ABHA address', 'अपना ABHA पता चुनें')}</h3>
            <p className="muted" style={{ fontSize: 13, margin: '0 0 16px', lineHeight: 1.5 }}>{tr('This is your health handle — like an email for your records.', 'यह आपका हेल्थ हैंडल है — रिकॉर्ड के लिए ईमेल जैसा।')}</p>
            <div className="m-field">
              <label htmlFor="abha-addr">{tr('ABHA address', 'ABHA पता')}</label>
              <div style={{ display: 'flex', alignItems: 'stretch', gap: 8 }}>
                <input id="abha-addr" value={addr} onChange={(e) => setAddr(e.target.value.replace(/[^a-z0-9.]/gi, '').toLowerCase())} style={{ flex: 1, boxSizing: 'border-box', padding: '11px 14px', borderRadius: 12, border: '1.5px solid var(--border-1)', background: 'var(--bg-1)', fontFamily: 'var(--font-mono)', fontSize: 15, color: 'var(--fg-1)', outline: 'none' }} />
                <span style={{ display: 'inline-flex', alignItems: 'center', padding: '0 12px', borderRadius: 12, background: 'var(--bg-3)', fontFamily: 'var(--font-mono)', fontSize: 14, fontWeight: 600, color: 'var(--fg-2)' }}>@abdm</span>
              </div>
              <span className="help" style={{ color: 'var(--emd-success)', display: 'inline-flex', alignItems: 'center', gap: 5, marginTop: 7 }}><I name="check-circle-fill" style={{ fontSize: 12 }} />{addr || 'name'}@abdm {tr('is available', 'उपलब्ध है')}</span>
            </div>
            <div className="spacer-8" />
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              {['aarav.patel', 'aarav.p91', 'aaravp.blr'].map(s => (
                <button key={s} className={`hi-chip tap ${addr === s ? 'on' : ''}`} onClick={() => setAddr(s)}>{s}@abdm</button>
              ))}
            </div>
            <div className="spacer-16" />
            <MButton variant="primary" block iconRight="arrow-right" onClick={() => setStep('done')}>{tr('Create ABHA', 'ABHA बनाएँ')}</MButton>
          </React.Fragment>
        )}

        {step === 'done' && (
          <div style={{ textAlign: 'center', paddingTop: 8 }}>
            <div style={{ width: 88, height: 88, borderRadius: '50%', background: 'rgba(22,163,74,.12)', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', margin: '4px auto 0' }}>
              <I name="patch-check-fill" style={{ fontSize: 46, color: 'var(--emd-success)' }} />
            </div>
            <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 21, margin: '16px 0 6px' }}>{linking ? tr('ABHA linked', 'ABHA जुड़ गया') : tr('ABHA created', 'ABHA बन गया')}</h3>
            <p className="muted" style={{ fontSize: 13.5, maxWidth: 260, margin: '0 auto 18px', lineHeight: 1.5 }}>{tr('Your health ID is ready. All future records can now link automatically.', 'आपकी हेल्थ आईडी तैयार है। भविष्य के रिकॉर्ड अपने-आप जुड़ सकते हैं।')}</p>
            <div style={{ margin: '0 auto 6px', maxWidth: 320 }}><AbhaCard variant={A.tweaks.cardStyle} identity={{ ...A.identity, number: doneRevealed ? A.identity.number : abhaMask(A.identity.number, 0, 4), address: (linking ? A.identity.address : `${addr}@abdm`) }} tr={tr} onFlip={() => {}} /></div>
            <button className="m-btn ghost" aria-pressed={doneRevealed} onClick={() => setDoneRevealed(r => !r)} style={{ margin: '0 auto 14px', padding: '8px 12px', minHeight: 44, fontSize: 13 }}><I name={doneRevealed ? 'eye-slash' : 'eye'} /> {doneRevealed ? tr('Hide number', 'नंबर छिपाएँ') : tr('Reveal number', 'नंबर दिखाएँ')}</button>
            {authFlow
              ? <React.Fragment>
                  <MButton variant="primary" block iconRight="arrow-right" onClick={() => (params && params.start === 'existing') ? (nav.reset('home'), nav.toast(tr('Signed in with ABHA', 'ABHA से साइन इन हो गए'), 'patch-check-fill')) : nav.push('confirm', { via: 'abha' })}>{(params && params.start === 'existing') ? tr('Continue to Home', 'होम पर जाएँ') : tr('Continue', 'जारी रखें')}</MButton>
                  <div className="spacer-8" />
                  <MButton variant="ghost" block icon="person-vcard-fill" onClick={() => nav.push('abhaCard')}>{tr('View ABHA card', 'ABHA कार्ड देखें')}</MButton>
                </React.Fragment>
              : <React.Fragment>
                  <MButton variant="primary" block icon="person-vcard-fill" onClick={() => nav.replace('abhaCard')}>{tr('View ABHA card', 'ABHA कार्ड देखें')}</MButton>
                  <div className="spacer-8" />
                  <MButton variant="ghost" block onClick={() => nav.replace('abhaHub')}>{tr('Go to ABHA', 'ABHA पर जाएँ')}</MButton>
                </React.Fragment>}
          </div>
        )}
      </div>
    </React.Fragment>
  );
}

// ── Full ABHA card + actions ───────────────────────────────────────────
function ScreenAbhaCard({ nav }) {
  const A = useAbha(); const { tr } = A;
  const id = A.identity;
  const [flipped, setFlipped] = useAbhaScrState(false);
  const [share, setShare] = useAbhaScrState(false);
  const [revealed, setRevealed] = useAbhaScrState(false); // masked by default; re-masks on leaving this screen
  useAbhaScrEffect(() => { const k = nav.stackKeys(); if (revealed && k[k.length - 1] !== 'abhaCard') setRevealed(false); });
  const shownNum = revealed ? id.number : abhaMask(id.number, 0, 4);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('ABHA card', 'ABHA कार्ड')}
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <AbhaCard variant={A.tweaks.cardStyle} identity={{ ...id, number: shownNum }} flipped={flipped} onFlip={() => setFlipped(f => !f)} tr={tr} />
        <p className="muted center" style={{ fontSize: 11.5, margin: '10px 0 0' }}><I name="arrow-repeat" style={{ fontSize: 12 }} /> {tr('Tap the card to flip', 'पलटने के लिए कार्ड टैप करें')}</p>
        <div style={{ display: 'flex', justifyContent: 'center', marginTop: 2 }}>
          <button className="m-btn ghost" aria-pressed={revealed} onClick={() => setRevealed(r => !r)} style={{ padding: '8px 12px', minHeight: 44, fontSize: 13 }}><I name={revealed ? 'eye-slash' : 'eye'} /> {revealed ? tr('Hide number', 'नंबर छिपाएँ') : tr('Reveal number', 'नंबर दिखाएँ')}</button>
        </div>

        <div style={{ display: 'flex', gap: 8, marginTop: 14 }}>
          <MButton variant="primary" block icon="qr-code" onClick={() => setShare(true)}>{tr('Share QR', 'QR शेयर')}</MButton>
          <MButton variant="secondary" block icon="download" onClick={() => nav.toast(tr('ABHA card saved', 'ABHA कार्ड सहेजा गया'), 'download')}>{tr('Download', 'डाउनलोड')}</MButton>
        </div>

        <div className="spacer-16" />
        <SectionLabel>{tr('Details', 'विवरण')}</SectionLabel>
        <MList>
          <MRow icon="person-vcard-fill" iconTone="blue" title={tr('ABHA number', 'ABHA नंबर')} trailingStrong={shownNum} chev={false} />
          <MRow icon="at" iconTone="purple" title={tr('ABHA address', 'ABHA पता')} trailingStrong={id.address} chev={false} />
          <MRow icon="patch-check-fill" iconTone="green" title={tr('KYC status', 'केवाईसी स्थिति')} trailingStrong={tr(id.kyc, 'आधार सत्यापित')} chev={false} />
          <MRow icon="calendar-check" iconTone="amber" title={tr('Created', 'निर्मित')} trailingStrong={`${id.createdOn}`} sub={tr('via', 'द्वारा') + ' ' + id.createdVia} chev={false} />
        </MList>

        <div className="spacer-16" />
        <MButton variant="secondary" block icon="gear" onClick={() => nav.push('abhaProfile')}>{tr('Manage ABHA', 'ABHA प्रबंधित करें')}</MButton>
      </div>

      {share && (
        <BottomSheet title={tr('Share at a facility', 'सुविधा पर शेयर करें')} sub={tr('Let the hospital or lab scan this to register you or link records — no forms.', 'अस्पताल/लैब इसे स्कैन कर आपको रजिस्टर या रिकॉर्ड जोड़ सकते हैं — बिना फॉर्म।')} onClose={() => setShare(false)}>
          <div style={{ display: 'flex', justifyContent: 'center', padding: '6px 0 14px' }}>
            <div style={{ background: '#fff', padding: 16, borderRadius: 20, boxShadow: 'var(--shadow-lg)' }}>
              <QrMock size={190} seed={id.number} fg="#0f172a" />
              <p style={{ fontFamily: 'var(--font-mono)', fontSize: 13, textAlign: 'center', margin: '10px 0 0', color: '#0f172a', letterSpacing: '.04em' }}>{id.number}</p>
            </div>
          </div>
          <MButton variant="secondary" block icon="brightness-high-fill" onClick={() => nav.toast(tr('Brightness maxed for scanning', 'स्कैन हेतु ब्राइटनेस बढ़ाई'), 'brightness-high-fill')}>{tr('Boost brightness', 'ब्राइटनेस बढ़ाएँ')}</MButton>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

// ── ABHA profile / identity management ─────────────────────────────────
function ScreenAbhaProfile({ nav }) {
  const A = useAbha(); const { tr } = A;
  const id = A.identity;
  const [menu, setMenu] = useAbhaScrState(false);
  const [revealed, setRevealed] = useAbhaScrState(false); // masked by default; re-masks on leaving this screen
  useAbhaScrEffect(() => { const k = nav.stackKeys(); if (revealed && k[k.length - 1] !== 'abhaProfile') setRevealed(false); });
  const shownNum = revealed ? id.number : abhaMask(id.number, 0, 4);
  const shownMob = revealed ? id.mobile : abhaMask(id.mobile, 0, 4);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('ABHA profile', 'ABHA प्रोफ़ाइल')}
        trailing={<MIconBtn icon="three-dots" onClick={() => setMenu(true)} />} />
      <div className="scroll">
        <AbhaMiniCard variant={A.tweaks.cardStyle} identity={{ ...id, number: shownNum }} tr={tr} onClick={() => nav.push('abhaCard')} />
        <div style={{ display: 'flex', justifyContent: 'center', marginTop: 6 }}>
          <button className="m-btn ghost" aria-pressed={revealed} onClick={() => setRevealed(r => !r)} style={{ padding: '8px 12px', minHeight: 44, fontSize: 13 }}><I name={revealed ? 'eye-slash' : 'eye'} /> {revealed ? tr('Hide number & mobile', 'नंबर व मोबाइल छिपाएँ') : tr('Reveal number & mobile', 'नंबर व मोबाइल दिखाएँ')}</button>
        </div>

        <div className="spacer-8" />
        <div className="m-banner success" style={{ alignItems: 'center' }}>
          <I name="patch-check-fill" />
          <div><span className="t">{tr('Full KYC — Aadhaar verified', 'पूर्ण KYC — आधार सत्यापित')}</span>{tr('Accepted at every ABDM facility.', 'हर ABDM सुविधा पर मान्य।')}</div>
        </div>

        <div className="spacer-16" />
        <SectionLabel>{tr('Identity', 'पहचान')}</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow icon="person-fill" iconTone="blue" title={tr('Name', 'नाम')} trailingStrong={id.name} chev={false} />
          <MRow icon="gender-ambiguous" iconTone="purple" title={tr('Gender · DOB', 'लिंग · जन्म')} trailingStrong={`${tr(id.gender, 'पुरुष')} · ${id.dob}`} chev={false} />
          <MRow icon="phone-fill" iconTone="green" title={tr('Mobile', 'मोबाइल')} trailingStrong={shownMob} onClick={() => nav.toast(tr('Update mobile via OTP', 'OTP से मोबाइल बदलें'), 'phone-fill')} />
          <MRow icon="geo-alt-fill" iconTone="amber" title={tr('State', 'राज्य')} trailingStrong={tr(id.state, 'कर्नाटक')} chev={false} />
        </MList>

        <SectionLabel>{tr('Linking', 'लिंकिंग')}</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow icon="arrow-repeat" iconTone="amber" title={tr('Auto-link new records', 'नए रिकॉर्ड स्वतः जोड़ें')} sub={tr('New records from linked facilities join automatically. Sharing still needs consent.', 'जुड़ी सुविधाओं के नए रिकॉर्ड स्वतः जुड़ते हैं। साझा करने हेतु सहमति ज़रूरी।')} chev={false} right={<MSwitch on={A.tweaks.autoLink} onChange={(v) => A.setTweak('autoLink', v)} label={tr('Auto-link new records', 'नए रिकॉर्ड स्वतः जोड़ें')} />} />
        </MList>

        <SectionLabel>{tr('Account', 'खाता')}</SectionLabel>
        <MList>
          <MRow icon="link-45deg" iconTone="gray" title={tr('Unlink from EaseMyDisease', 'EaseMyDisease से हटाएँ')} sub={tr('Keeps your ABHA — removes it here', 'ABHA रहेगा — यहाँ से हटेगा')} chev={false} onClick={() => { A.setLinked(false); nav.popTo('abhaHub'); nav.toast(tr('ABHA unlinked', 'ABHA हटाया गया'), 'link-45deg'); }} />
          <MRow icon="pause-circle-fill" iconTone="amber" title={tr('Deactivate ABHA', 'ABHA निष्क्रिय करें')} sub={tr('Temporarily hides your ABHA on ABDM', 'ABDM पर अस्थायी रूप से छिपाएँ')} chev={false} onClick={() => nav.toast(tr('This would deactivate your ABHA', 'यह आपका ABHA निष्क्रिय करेगा'), 'pause-circle-fill')} />
        </MList>
        <p className="muted center" style={{ fontSize: 11, marginTop: 16, lineHeight: 1.5 }}>{tr('Issued by NHA under ABDM · EaseMyDisease is a registered PHR app', 'ABDM के तहत NHA द्वारा जारी · EaseMyDisease पंजीकृत PHR ऐप है')}</p>
      </div>

      {menu && (
        <MMenu align="right" onClose={() => setMenu(false)} items={[
          { icon: 'download', label: tr('Download ABHA card', 'ABHA कार्ड डाउनलोड'), onClick: () => nav.toast(tr('ABHA card saved', 'कार्ड सहेजा गया'), 'download') },
          { icon: 'arrow-repeat', label: tr('Switch ABHA address', 'ABHA पता बदलें'), onClick: () => nav.toast(tr('Choose a new address', 'नया पता चुनें'), 'at') },
          { divider: true },
          { icon: 'trash3', label: tr('Delete ABHA', 'ABHA हटाएँ'), tone: 'danger', onClick: () => nav.toast(tr('Deletion is permanent on ABDM', 'ABDM पर विलोपन स्थायी है'), 'exclamation-triangle-fill') },
        ]} />
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenAbhaHub, AbhaOnboard, ScreenAbhaCreate, ScreenAbhaCard, ScreenAbhaProfile });

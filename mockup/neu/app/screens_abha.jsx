// screens_abha.jsx: the ABHA page, getting an ABHA, the card, and the ABHA profile.
// Consent lives in screens_abha_consent.jsx, records and check-in in screens_abha_scan.jsx.

const { useState: useAbhaScrState, useEffect: useAbhaScrEffect } = React;

// The top of every ABHA page: back, a title, English or Hindi
function AbhaHead({ title, onBack }) {
  const A = useAbha();
  return <MHeader leading={<MBack onClick={onBack} />} title={title} trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />;
}

// Mask every letter and digit except the first `head` and last `tail`; separators survive.
const abhaMask = (v, head, tail) => {
  const chars = (v || '').trim().split('');
  const pos = chars.map((c, i) => (/[a-z0-9]/i.test(c) ? i : -1)).filter(i => i >= 0);
  pos.forEach((ci, k) => { if (k >= head && k < pos.length - tail) chars[ci] = '•'; });
  return chars.join('');
};
const abhaMaskAddr = (v) => { const s = (v || '').trim(); const at = s.indexOf('@'); return at < 0 ? abhaMask(s, 2, 0) : abhaMask(s.slice(0, at), 2, 0) + s.slice(at); };
// The short mask for the card and the profile
const abhaLast4 = (v) => `•••• ${abhaDigits(v).slice(-4)}`;
// Numbers are masked until asked for, and masked again once the page is left
function useAbhaReveal(nav, key) {
  const [shown, setShown] = useAbhaScrState(false);
  useAbhaScrEffect(() => { const k = nav.stackKeys(); if (shown && k[k.length - 1] !== key) setShown(false); });
  return [shown, () => setShown(s => !s)];
}
function AbhaShowNumber({ shown, onToggle }) {
  const { tr } = useAbha();
  return <MButton variant="quiet" block icon={shown ? 'eye-slash' : 'eye'} onClick={onToggle}>{shown ? tr('Hide number', 'नंबर छिपाएँ') : tr('Show number', 'नंबर दिखाएँ')}</MButton>;
}

// ── Not linked yet (the hub shows this) ────────────────────────────────
function AbhaOnboard({ nav }) {
  const { tr } = useAbha();
  return (
    <>
      <AbhaHead title="ABHA" onBack={() => nav.pop()} />
      <div className="scroll">
        <Moment obj="idcard" title={tr('Your one health ID', 'आपकी एक हेल्थ आईडी')}><p>{tr('Ayushman Bharat Health Account', 'आयुष्मान भारत हेल्थ अकाउंट')}</p></Moment>
        <div className="gap" />
        <Signs items={[
          { obj: 'records', t: tr('Records together', 'रिकॉर्ड एक साथ') },
          { obj: 'scan', t: tr('Check in by scan', 'स्कैन से चेक इन') },
          { obj: 'key', t: tr('Shared with consent', 'सहमति से साझा') },
        ]} />
        <div className="gap" />
        <MDisclosure label={tr('What it does', 'यह क्या करता है')}><Points items={[
          ['folder2', tr('Bring in records from ABDM hospitals and labs', 'ABDM अस्पतालों और लैब के रिकॉर्ड जोड़ें')],
          ['qr-code-scan', tr('Check in at the counter with a scan', 'काउंटर पर स्कैन से चेक इन करें')],
          ['shield-check', tr('Shared only with your consent', 'केवल आपकी सहमति से साझा')],
        ]} /></MDisclosure>
      </div>
      <Foot note={tr('Free, from the National Health Authority', 'निःशुल्क, राष्ट्रीय स्वास्थ्य प्राधिकरण से')}>
        <MButton block onClick={() => nav.push('abhaCreate')}>{tr('Create or link ABHA', 'ABHA बनाएँ या जोड़ें')}</MButton>
      </Foot>
    </>
  );
}

// ── The ABHA page ──────────────────────────────────────────────────────
function ScreenAbhaHub({ nav }) {
  const A = useAbha(), { tr } = A;
  if (!A.linked) return <AbhaOnboard nav={nav} />;
  const n = A.requests.length, go = (key) => () => nav.push(key);
  return (
    <>
      <AbhaHead title="ABHA" onBack={() => nav.pop()} />
      <div className="scroll">
        <AbhaCard identity={{ ...A.identity, number: abhaLast4(A.identity.number) }} tr={tr} onClick={go('abhaCard')} />
        <div className="gap-l" />
        <Keys big items={[
          { obj: 'scan', label: tr('Check in', 'चेक इन'), aria: tr('Check in at a counter, Scan and Share', 'काउंटर पर चेक इन, स्कैन और शेयर'), onClick: go('abhaScan') },
          { obj: 'records', label: tr('Records', 'रिकॉर्ड'), aria: tr(`Records, ${A.records.length} linked`, `${A.records.length} जुड़े रिकॉर्ड`), onClick: go('abhaRecords') },
          { obj: 'key', label: tr('Consent', 'सहमति'), dot: n > 0, s: n ? tr(`${n} waiting`, `${n} लंबित`) : '', tone: 'warn', onClick: go('abhaConsent'),
            aria: n ? tr(`Consent, ${n} waiting for your answer`, `सहमति, ${n} लंबित अनुरोध`) : tr('Consent, who can see your records', 'सहमति, कौन आपके रिकॉर्ड देख सकता है') },
          { obj: 'hospital', label: tr('Hospitals', 'अस्पताल'), aria: tr(`Hospitals and labs, ${A.facilities.length} linked`, `अस्पताल और लैब, ${A.facilities.length} जुड़े`), onClick: go('abhaFacilities') },
          { obj: 'teddy', label: tr('Children', 'बच्चे'), aria: tr('Children, their ABHA', 'बच्चे, उनका ABHA'), onClick: go('abhaDependents') },
          { obj: 'ambulance', label: tr('Emergency', 'आपातकाल'), aria: tr('Emergency access', 'आपातकालीन पहुँच'), onClick: go('abhaEmergency') },
        ]} />
        <div className="gap-l" />
        <Slab>
          <MRow pic="idcard" title={tr('ABHA profile', 'ABHA प्रोफ़ाइल')} onClick={go('abhaProfile')} />
          <MRow pic="phone" title={tr('ABDM helpline', 'ABDM हेल्पलाइन')} value="14477" chev={false} onClick={() => nav.toast(tr('Calling the ABDM helpline 14477', 'ABDM हेल्पलाइन 14477 पर कॉल'), 'telephone')} />
        </Slab>
      </div>
    </>
  );
}

// ── Create or link an ABHA ─────────────────────────────────────────────
// The code is only sent once the number is well-formed AND the ABDM consent is
// ticked. The code step opens empty and fails closed.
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
// What each way of proving who you are asks, says when it is wrong, and says once the code is on its way
const abhaIdForms = (tr) => ({
  aadhaar: { icon: 'fingerprint', ask: tr('Enter your Aadhaar number', 'अपना आधार नंबर लिखें'), why: tr('We send a code to its linked mobile.', 'इससे जुड़े मोबाइल पर कोड भेजा जाएगा।'),
    hint: 'XXXX XXXX XXXX', type: 'tel', bad: tr('Aadhaar is 12 digits.', 'आधार 12 अंकों का होता है।'), sent: tr('Sent to the mobile linked with Aadhaar', 'आधार से जुड़े मोबाइल पर भेजा गया'), mask: (v) => abhaMask(v, 0, 4) },
  mobile: { icon: 'phone', ask: tr('Enter your mobile number', 'अपना मोबाइल नंबर लिखें'), why: tr('We check it with a code.', 'कोड से इसकी पुष्टि होगी।'),
    hint: '+91 XXXXX XXXXX', type: 'tel', bad: tr('Include the country code, like +91 98765 43210.', 'देश कोड सहित लिखें, जैसे +91 98765 43210।'), sent: tr('Sent to', 'भेजा गया'), mask: (v) => abhaMask(v, 2, 4) },
  dl: { icon: 'car-front', ask: tr('Enter your licence number', 'अपना लाइसेंस नंबर लिखें'), why: tr('This way is completed in assisted mode.', 'यह तरीका सहायता-मोड में पूरा होता है।'),
    hint: 'KA01 20XX XXXXXXX', bad: tr('Enter the full number, like KA01 2019 0456712.', 'पूरा नंबर लिखें, जैसे KA01 2019 0456712।'), sent: tr('Sent to the mobile linked with your licence', 'लाइसेंस से जुड़े मोबाइल पर भेजा गया'), mask: (v) => abhaMask(v, 4, 4) },
  pan: { icon: 'credit-card-2-front', ask: tr('Enter your PAN', 'अपना पैन लिखें'), why: tr('We send a code to its linked mobile.', 'इससे जुड़े मोबाइल पर कोड भेजा जाएगा।'),
    hint: 'ABCDE1234F', bad: tr('PAN looks like ABCDE1234F.', 'पैन ऐसा दिखता है: ABCDE1234F।'), sent: tr('Sent to the mobile linked with PAN', 'पैन से जुड़े मोबाइल पर भेजा गया'), mask: (v) => abhaMask(v, 2, 3) },
  existingNumber: { ask: tr('Link the ABHA you have', 'अपना मौजूदा ABHA जोड़ें'), why: tr('We send a code to its registered mobile.', 'इससे जुड़े मोबाइल पर कोड भेजा जाएगा।'),
    hint: 'XX-XXXX-XXXX-XXXX', type: 'tel', bad: tr('ABHA number is 14 digits.', 'ABHA नंबर 14 अंकों का होता है।'), sent: tr('Sent to the mobile registered with ABHA', 'ABHA से जुड़े मोबाइल पर भेजा गया'), mask: (v) => abhaMask(v, 0, 4) },
  existingAddress: { hint: 'name@abdm', bad: tr('ABHA address looks like name@abdm.', 'ABHA पता ऐसा होता है: name@abdm।'), sent: tr('Sent to the mobile registered for', 'इस पते से जुड़े मोबाइल पर भेजा गया'), mask: abhaMaskAddr },
});

function ScreenAbhaCreate({ nav, params }) {
  const A = useAbha(), { tr } = A;
  const authFlow = !!(params && params.auth); // entered from the sign-in sheets
  const start = (params && params.start) || 'method';
  const [step, setStep] = useAbhaScrState(start);
  const [method, setMethod] = useAbhaScrState(ABHA_METHOD_STEPS.includes(start) ? start : 'aadhaar');
  const [consent, setConsent] = useAbhaScrState(false);
  const [existMode, setExistMode] = useAbhaScrState('number');
  const [addr, setAddr] = useAbhaScrState('aarav.patel');
  const [shown, setShown] = useAbhaScrState(false); // the new number is masked too
  const [ids, setIds] = useAbhaScrState({ aadhaar: '7412 8890 3369', mobile: '+91 98765 43210', dl: 'KA01 2019 0456712', pan: 'ABCPP4471K', existingNumber: '91-4271-8850-3369', existingAddress: 'aarav.patel@abdm' });
  const [otpDigits, setOtpDigits] = useAbhaScrState(ABHA_OTP_EMPTY);
  const [otpCool, setOtpCool] = useAbhaScrState(0);
  const [otpLeft, setOtpLeft] = useAbhaScrState(600);
  const [otpAttempts, setOtpAttempts] = useAbhaScrState(0);
  const [otpErr, setOtpErr] = useAbhaScrState('');
  const linking = method === 'existing', login = authFlow && params.start === 'existing';

  useAbhaScrEffect(() => {
    if (step !== 'done') return;
    const typed = abhaDigits(ids.existingNumber).replace(/^(\d\d)(\d{4})(\d{4})(\d{4})$/, '$1-$2-$3-$4');
    A.setTweak('abhaId', !linking ? { address: newAddr } : existMode === 'number' ? { number: typed } : { address: ids.existingAddress.trim().toLowerCase() });   // the one you chose or linked is yours everywhere
    A.setLinked(true);
  }, [step]);
  useAbhaScrEffect(() => { if (step !== 'otp' || otpCool <= 0) return; const t = setTimeout(() => setOtpCool(otpCool - 1), 1000); return () => clearTimeout(t); }, [otpCool, step]);
  useAbhaScrEffect(() => { if (step !== 'otp' || otpLeft <= 0) return; const t = setTimeout(() => setOtpLeft(otpLeft - 1), 1000); return () => clearTimeout(t); }, [otpLeft, step]);

  const forms = abhaIdForms(tr), idKey = !linking ? method : existMode === 'number' ? 'existingNumber' : 'existingAddress';
  const form = forms[idKey], idOk = abhaIdValid[idKey](ids[idKey]), idStep = ABHA_METHOD_STEPS.includes(step);
  const canSend = idStep && idOk && consent;
  const newCode = () => { setOtpDigits(ABHA_OTP_EMPTY); setOtpAttempts(0); setOtpErr(''); setOtpLeft(600); setOtpCool(30); };
  const sendOtp = () => { if (!canSend) return; newCode(); setStep('otp'); };
  const otpExpired = otpLeft <= 0, otpLocked = otpAttempts >= 3, triesLeft = 3 - otpAttempts;
  const canVerify = otpDigits.every(Boolean) && !otpExpired && !otpLocked;
  const verifyOtp = () => {
    if (!canVerify) return;
    if (otpDigits.join('') !== ABHA_DEMO_CODE) {
      const n = otpAttempts + 1; setOtpAttempts(n); setOtpDigits(ABHA_OTP_EMPTY);
      setOtpErr(n >= 3 ? tr('Too many wrong tries. Ask for a new code.', 'कई गलत प्रयास। नया कोड मंगाएँ।') : tr(`That code is not right. ${3 - n} ${3 - n === 1 ? 'try' : 'tries'} left.`, `कोड सही नहीं। ${3 - n} प्रयास शेष।`));
      return;
    }
    setStep(linking ? 'done' : 'address');
  };
  const otpMsg = otpLocked ? otpErr : otpExpired ? tr('This code has expired. Ask for a new one.', 'कोड की अवधि समाप्त। नया कोड मंगाएँ।') : otpErr;
  const clock = (s) => `${Math.floor(Math.max(0, s) / 60)}:${String(Math.max(0, s) % 60).padStart(2, '0')}`;
  const newAddr = `${addr}@abdm`, addrOk = abhaIdValid.existingAddress(newAddr);

  const pick = (id) => { setMethod(id); setConsent(false); setStep(id); };
  const back = () => {
    if (step === 'otp') return setStep(method);
    if (step === 'address') return setStep('otp');
    if (idStep && step !== start) return setStep('method');
    return nav.pop();
  };
  const at = { method: 0, otp: 2, address: 3 }[step] ?? 1;

  return (
    <>
      <AbhaHead title={linking && step !== 'method' ? tr('Link ABHA', 'ABHA जोड़ें') : tr('Create ABHA', 'ABHA बनाएँ')} onBack={back} />
      <div className="scroll">
        {step !== 'done' && <Steps n={4} at={at} />}

        {step === 'method' && <>
          <Moment small obj="idcard" title={tr('How should we check it is you?', 'आपकी पहचान कैसे जाँचें?')}><p>{tr('Your ABHA is free.', 'आपका ABHA निःशुल्क है।')}</p></Moment>
          <div className="gap" />
          <Keys big cols={2} items={[
            { icon: forms.aadhaar.icon, label: tr('Aadhaar', 'आधार'), aria: tr('Aadhaar, code to your linked mobile', 'आधार, जुड़े मोबाइल पर कोड'), onClick: () => pick('aadhaar') },
            { icon: forms.mobile.icon, label: tr('Mobile number', 'मोबाइल नंबर'), aria: tr('Mobile number, a code, and details you give', 'मोबाइल नंबर, कोड और आपके दिए विवरण'), onClick: () => pick('mobile') },
            { icon: forms.dl.icon, label: tr('Driving licence', 'ड्राइविंग लाइसेंस'), aria: tr('Driving licence, assisted check', 'ड्राइविंग लाइसेंस, सहायता से जाँच'), onClick: () => pick('dl') },
            { icon: forms.pan.icon, label: tr('PAN card', 'पैन कार्ड'), aria: tr('PAN card and a code', 'पैन कार्ड और कोड'), onClick: () => pick('pan') },
          ]} />
        </>}

        {idStep && <>
          <Moment small obj={linking ? 'idcard' : undefined} icon={form.icon} title={(linking ? forms.existingNumber : form).ask}><p>{(linking ? forms.existingNumber : form).why}</p></Moment>
          <div className="gap" />
          {linking && <><MSeg label={tr('Link with', 'किससे जोड़ें')} options={[{ value: 'number', label: tr('Number', 'नंबर') }, { value: 'address', label: tr('Address', 'पता') }]} value={existMode} onChange={setExistMode} /><div className="gap" /></>}
          <MField key={idKey} ariaLabel={linking ? (existMode === 'number' ? tr('ABHA number, 14 digits', 'ABHA नंबर, 14 अंक') : tr('ABHA address', 'ABHA पता')) : form.ask} placeholder={form.hint} type={form.type}
            value={ids[idKey]} onChange={(e) => setIds({ ...ids, [idKey]: e.target.value })} error={ids[idKey] && !idOk ? form.bad : ''} />
          <div className="gap" />
          <MCheck on={consent} onChange={setConsent} label={tr('I consent to ABDM verification', 'मैं ABDM सत्यापन को सहमति देता/देती हूँ')}
            note={linking ? tr('The NHA may verify my identity to link my ABHA, per ABDM policy', 'ABDM नीति अनुसार NHA मेरा ABHA जोड़ने हेतु मेरी पहचान सत्यापित कर सकता है')
              : tr('The NHA may verify my identity to create my ABHA, per ABDM policy', 'ABDM नीति अनुसार NHA मेरा ABHA बनाने हेतु मेरी पहचान सत्यापित कर सकता है')} />
        </>}

        {step === 'otp' && <>
          <Moment small obj="mobile" title={tr('Enter the code', 'कोड लिखें')}><p>{form.sent} <span className="num">{form.mask(ids[idKey])}</span></p></Moment>
          <div className="gap" />
          <OtpFields digits={otpDigits} onChange={(d) => { setOtpDigits(d); if (otpErr && !otpLocked) setOtpErr(''); }} invalid={!!otpMsg} disabled={otpLocked} />
          <div className="gap" />
          {otpMsg ? <MBanner tone="error" role="alert">{otpMsg}</MBanner>
            : <p className="small muted center num">{tr(`Ends in ${clock(otpLeft)}, ${triesLeft} ${triesLeft === 1 ? 'try' : 'tries'} left`, `${clock(otpLeft)} में समाप्त, ${triesLeft} प्रयास शेष`)}</p>}
          {otpCool > 0 ? <p className="small muted center num gap-t">{tr(`New code in ${clock(otpCool)}`, `नया कोड ${clock(otpCool)} में`)}</p>
            : <MButton variant="quiet" block onClick={newCode}>{tr('Send a new code', 'नया कोड भेजें')}</MButton>}
          <ProtoBox>
            <p>{tr(`No code is sent and ABDM is not called. The demo code is ${ABHA_DEMO_CODE}, any other is refused.`, `कोई कोड नहीं भेजा जाता, ABDM को कॉल नहीं होती। डेमो कोड ${ABHA_DEMO_CODE} है, बाकी अस्वीकार होंगे।`)}</p>
            <MButton variant="secondary" block disabled={otpLocked || otpExpired} onClick={() => { if (!otpLocked && !otpExpired) setOtpDigits(ABHA_DEMO_CODE.split('')); }}>{tr('Fill the demo code', 'डेमो कोड भरें')}</MButton>
          </ProtoBox>
        </>}

        {step === 'address' && <>
          <AbhaCard tr={tr} identity={{ ...A.identity, number: '•••• ••••', address: newAddr }} />
          <div className="gap-l" />
          <h2 className="say">{tr('Choose your ABHA address', 'अपना ABHA पता चुनें')}</h2>
          <p className="muted">{tr('Like an email address for your records.', 'रिकॉर्ड के लिए, ईमेल पते जैसा।')}</p>
          <div className="gap" />
          <MField ariaLabel={tr('ABHA address, the part before @abdm', 'ABHA पता, @abdm से पहले का भाग')} value={addr} onChange={(e) => setAddr(e.target.value.replace(/[^a-z0-9.]/gi, '').toLowerCase())}
            help={addrOk ? tr('Available', 'उपलब्ध है') : ''} error={addrOk ? '' : tr('Use at least 3 letters or numbers.', 'कम से कम 3 अक्षर या अंक लिखें।')} />
          <div className="gap-l" />
          <Pills label={tr('Suggestions', 'सुझाव')} options={['aarav.patel', 'aarav.p91', 'aaravp.blr']} value={addr} onChange={setAddr} />
        </>}

        {step === 'done' && <>
          <Moment small obj="tick" title={linking ? tr('ABHA linked', 'ABHA जुड़ गया') : tr('ABHA created', 'ABHA बन गया')}>
            <p>{tr('New records can now link to it.', 'नए रिकॉर्ड अब इससे जुड़ सकते हैं।')}</p>
          </Moment>
          <div className="gap" />
          <AbhaCard tr={tr} identity={{ ...A.identity, number: shown ? A.identity.number : abhaLast4(A.identity.number) }} />
          <div className="gap" />
          <AbhaShowNumber shown={shown} onToggle={() => setShown(s => !s)} />
        </>}
      </div>

      {step === 'method' && <Foot><MButton variant="secondary" block onClick={() => pick('existing')}>{tr('I already have an ABHA', 'मेरे पास ABHA है')}</MButton></Foot>}
      {idStep && <Foot><MButton block onClick={sendOtp} disabled={!canSend}>{tr('Send code', 'कोड भेजें')}</MButton></Foot>}
      {step === 'otp' && (
        <Foot note={authFlow ? tr('You are not signed in until the code is right', 'कोड सही होने तक साइन इन नहीं होगा') : tr('Nothing is linked until the code is right', 'कोड सही होने तक कुछ नहीं जुड़ेगा')}>
          <MButton block onClick={verifyOtp} disabled={!canVerify}>{tr('Verify', 'सत्यापित करें')}</MButton>
        </Foot>
      )}
      {step === 'address' && <Foot><MButton block disabled={!addrOk} onClick={() => setStep('done')}>{tr('Create ABHA', 'ABHA बनाएँ')}</MButton></Foot>}
      {step === 'done' && (authFlow ? (
        <Foot>
          {login ? <MButton block onClick={() => { nav.reset('home'); nav.toast(tr('Signed in with ABHA', 'ABHA से साइन इन हो गए')); }}>{tr('Go to Home', 'होम पर जाएँ')}</MButton>
            : <MButton block onClick={() => nav.push('confirm', { via: 'abha' })}>{tr('Confirm your details', 'विवरण की पुष्टि करें')}</MButton>}
          <MButton variant="quiet" block onClick={() => nav.push('abhaCard')}>{tr('View ABHA card', 'ABHA कार्ड देखें')}</MButton>
        </Foot>
      ) : (
        <Foot>
          <MButton block onClick={() => nav.replace('abhaCard')}>{tr('View ABHA card', 'ABHA कार्ड देखें')}</MButton>
          <MButton variant="quiet" block onClick={() => nav.replace('abhaHub')}>{tr('Go to ABHA', 'ABHA पर जाएँ')}</MButton>
        </Foot>
      ))}
    </>
  );
}

// ── The card, to show or have scanned ──────────────────────────────────
function ScreenAbhaCard({ nav }) {
  const A = useAbha(), { tr } = A, id = A.identity;
  const [share, setShare] = useAbhaScrState(false), [shown, flip] = useAbhaReveal(nav, 'abhaCard');
  return (
    <>
      <AbhaHead title={tr('ABHA card', 'ABHA कार्ड')} onBack={() => nav.pop()} />
      <div className="scroll">
        <AbhaCard identity={{ ...id, number: shown ? id.number : abhaLast4(id.number) }} tr={tr} />
        <div className="gap" />
        <AbhaShowNumber shown={shown} onToggle={flip} />
        <div className="gap" />
        <Signs items={[
          { obj: 'calendar', t: tr(`Born ${id.dob}`, `जन्म ${id.dob}`) },
          { obj: 'user', t: tr(id.gender, 'पुरुष') },
          { obj: 'shield', t: tr(id.kyc, 'आधार सत्यापित') },
        ]} />
        <div className="gap-l" />
        <Slab><MRow pic="idcard" title={tr('ABHA profile', 'ABHA प्रोफ़ाइल')} onClick={() => nav.push('abhaProfile')} /></Slab>
        <div className="gap" />
        <MDisclosure label={tr('Details', 'विवरण')}><KV rows={[
          [tr('Created', 'निर्मित'), id.createdOn],
          [tr('Created with', 'किससे बना'), tr(id.createdVia, 'आधार OTP')],
        ]} /></MDisclosure>
      </div>
      <Foot><div className="btns">
        <MButton icon="qr-code" onClick={() => setShare(true)}>{tr('Show QR code', 'QR कोड दिखाएँ')}</MButton>
        <MIconBtn icon="download" ariaLabel={tr('Download the card', 'कार्ड डाउनलोड करें')} onClick={() => nav.toast(tr('ABHA card saved', 'ABHA कार्ड सहेजा गया'), 'download')} />
      </div></Foot>
      {share && (
        <BottomSheet title={tr('Let the counter scan this', 'काउंटर पर इसे स्कैन कराएँ')} sub={tr('To register you or link records.', 'पंजीकरण या रिकॉर्ड जोड़ने के लिए।')} onClose={() => setShare(false)}>
          <div className="stack">
            <div className="plate"><QrMock size={220} seed={id.number} logo={false} /></div>
            <p className="center"><span className="code">{id.number}</span></p>
            <MButton variant="secondary" block icon="brightness-high" onClick={() => nav.toast(tr('Brightness is up for scanning', 'स्कैन हेतु ब्राइटनेस बढ़ाई'), 'brightness-high')}>{tr('Brighten the screen', 'स्क्रीन की चमक बढ़ाएँ')}</MButton>
            <MButton variant="quiet" block onClick={() => setShare(false)}>{tr('Close', 'बंद करें')}</MButton>
          </div>
        </BottomSheet>
      )}
    </>
  );
}

// ── ABHA profile ───────────────────────────────────────────────────────
function ScreenAbhaProfile({ nav }) {
  const A = useAbha(), { tr } = A, id = A.identity;
  const [menu, setMenu] = useAbhaScrState(false), [leave, setLeave] = useAbhaScrState(false), [shown, flip] = useAbhaReveal(nav, 'abhaProfile');
  const hide = (v) => (shown ? v : abhaLast4(v));
  // back to the hub, which now shows onboarding; if the card was opened directly, the hub takes its place
  const unlink = () => {
    A.setLinked(false);
    if (nav.stackKeys().includes('abhaHub')) nav.popTo('abhaHub'); else { nav.popTo('abhaCard'); nav.replace('abhaHub'); }
    nav.toast(tr('ABHA unlinked', 'ABHA हटाया गया'), 'link-45deg');
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('ABHA profile', 'ABHA प्रोफ़ाइल')}
        trailing={<MIconBtn icon="three-dots" ariaLabel={tr('More', 'और विकल्प')} onClick={() => setMenu(true)} />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: 'person-vcard', label: tr('View ABHA card', 'ABHA कार्ड देखें'), onClick: () => nav.push('abhaCard') },
        { icon: 'download', label: tr('Download ABHA card', 'ABHA कार्ड डाउनलोड'), onClick: () => nav.toast(tr('ABHA card saved', 'ABHA कार्ड सहेजा गया'), 'download') },
        { icon: 'at', label: tr('Switch ABHA address', 'ABHA पता बदलें'), onClick: () => nav.toast(tr('Choose a new address', 'नया पता चुनें'), 'at') },
      ]} />}
      <div className="scroll">
        <Who initials={id.initials} name={id.name} sub={id.address} />
        <MButton variant="quiet" block icon={shown ? 'eye-slash' : 'eye'} onClick={flip}>{shown ? tr('Hide numbers', 'नंबर छिपाएँ') : tr('Show numbers', 'नंबर दिखाएँ')}</MButton>
        <div className="gap" />
        <Slab>
          <MRow pic="idcard" title="ABHA" sub={hide(id.number)} onClick={() => nav.push('abhaCard')} />
          <MRow pic="mobile" title={tr('Mobile', 'मोबाइल')} sub={hide(id.mobile)} ariaLabel={tr(`Mobile ${hide(id.mobile)}, change it`, `मोबाइल ${hide(id.mobile)}, बदलें`)} onClick={() => nav.toast(tr('Update your mobile with a code', 'कोड से मोबाइल बदलें'), 'phone')} />
          <MRow pic="records" title={tr('Link new records', 'रिकॉर्ड अपने-आप जोड़ें')} sub={tr('Sharing needs consent', 'साझा हेतु सहमति ज़रूरी')}
            end={<MSwitch on={A.tweaks.autoLink} onChange={(v) => A.setTweak('autoLink', v)} label={tr('Link new records by itself, from linked hospitals and labs only', 'रिकॉर्ड अपने-आप जोड़ें, केवल जुड़ी सुविधाओं से')} />} />
          <MRow pic="bin" title={tr('Unlink or delete', 'हटाएँ या मिटाएँ')} onClick={() => setLeave(true)} />
        </Slab>
        <div className="gap" />
        <MDisclosure label={tr('Details', 'विवरण')}>
          <KV rows={[[tr('Born', 'जन्म'), id.dob], [tr('Gender', 'लिंग'), tr(id.gender, 'पुरुष')], [tr('State', 'राज्य'), tr(id.state, 'कर्नाटक')]]} />
          <p className="gap-t">{tr('New records link by themselves from linked hospitals and labs only. Sharing one still needs your consent.', 'नए रिकॉर्ड केवल जुड़ी सुविधाओं से अपने-आप जुड़ते हैं। साझा करने हेतु आपकी सहमति ज़रूरी है।')}</p>
        </MDisclosure>
      </div>
      {leave && (
        <BottomSheet title={tr('Unlink or delete ABHA', 'ABHA हटाएँ या मिटाएँ')} onClose={() => setLeave(false)} foot={<MButton variant="quiet" block onClick={() => setLeave(false)}>{tr('Keep it as it is', 'जैसा है वैसा रखें')}</MButton>}>
          <MRow icon="link-45deg" title={tr('Unlink from this app', 'इस ऐप से हटाएँ')} sub={tr('You keep your ABHA', 'आपका ABHA बना रहेगा')} onClick={() => { setLeave(false); unlink(); }} />
          <MRow icon="pause-circle" title={tr('Deactivate ABHA', 'ABHA निष्क्रिय करें')} sub={tr('Hidden on ABDM for a time', 'ABDM पर कुछ समय छिपेगा')} onClick={() => nav.toast(tr('This would deactivate your ABHA', 'यह आपका ABHA निष्क्रिय करेगा'), 'pause-circle')} />
          <MRow icon="trash3" danger title={tr('Delete ABHA', 'ABHA मिटाएँ')} sub={tr('Permanent on ABDM', 'ABDM पर स्थायी रूप से')} onClick={() => nav.toast(tr('Deletion is permanent on ABDM', 'ABDM पर मिटाना स्थायी है'), 'exclamation-triangle')} />
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ScreenAbhaHub, AbhaOnboard, ScreenAbhaCreate, ScreenAbhaCard, ScreenAbhaProfile });

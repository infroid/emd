// screens_auth.jsx: the first screen with its sign-in sheet, then one question at a time: number, consent, code.

const { useState: useAuState, useEffect: useAuEffect, useLayoutEffect: useAuLayout, useRef: useAuRef } = React;

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[a-z]{2,}$/i;
const E164_RE = /^\+[1-9]\d{7,14}$/;
const DEMO_CODE = '123456';
const AUTH_COUNTRIES = ['India +91', 'US or Canada +1', 'UK +44', 'Spain +34', 'UAE +971', 'Singapore +65', 'Australia +61'];
const ABHA_NUMBER = '98765 43210';   // the number ABHA has already checked with its own code
const authClock = (s) => `${Math.floor(Math.max(0, s) / 60)}:${String(Math.max(0, s) % 60).padStart(2, '0')}`;
const authFocus = (id) => { const f = document.getElementById(id); if (f) f.focus(); };

// seconds that run down to 0
function useCountdown(from) {
  const [left, setLeft] = useAuState(from);
  useAuEffect(() => { if (left <= 0) return; const t = setTimeout(() => setLeft(left - 1), 1000); return () => clearTimeout(t); }, [left]);
  return [left, setLeft];
}

// ── First screen ──────────────────────────────────────────────────────
function ScreenSplash({ nav }) {
  const [sheet, setSheet] = useAuState(null);   // null, signup or login
  const go = (f) => (...a) => { setSheet(null); f(...a); };
  return (
    <>
      <div className="scroll">
        <h1 className="sr">Welcome</h1>
        <Moment obj="care" title="EaseMyDisease"><p>Your health in one place</p></Moment>
        <div className="gap-l" /><div className="gap-l" />
        <Signs items={[{ obj: 'records', t: 'Records' }, { obj: 'stethoscope', t: 'Doctors' }, { obj: 'pillbottle', t: 'Medicines' }, { obj: 'sos', t: 'SOS' }]} />
      </div>
      <Foot>
        <MButton block onClick={() => setSheet('signup')}>Create your account</MButton>
        <MButton variant="quiet" block onClick={() => setSheet('login')}>I already have an account</MButton>
      </Foot>
      {sheet && (
        <AuthSheet login={sheet === 'login'} onClose={() => setSheet(null)} onLegal={(tab) => nav.push('privacyNotice', { tab })}
          // ABHA always checks who you are: new people pick a way on abhaCreate, others link the ABHA they have
          onAbha={go(() => nav.push('abhaCreate', sheet === 'login' ? { auth: true, start: 'existing' } : { auth: true }))}
          onOauth={go((via) => nav.push('confirm', { via }))}
          onEmail={go((email) => {
            if (sheet !== 'login') return nav.push('confirm', { via: 'magiclink', email });
            nav.reset('home'); nav.toast('Demo link opened, nothing was checked', 'box-arrow-in-right');
          })} />
      )}
    </>
  );
}

// ── Ways to sign in ───────────────────────────────────────────────────
// One sheet that changes its content: ways, email, sent
function AuthSheet({ login, onClose, onOauth, onEmail, onAbha, onLegal }) {
  const [step, setStep] = useAuState('ways'), [email, setEmail] = useAuState(''), [err, setErr] = useAuState(''), [cool, setCool] = useCountdown(0);
  // the sheet stays open, so the cursor moves along with its content
  const shown = useAuRef(step);
  useAuEffect(() => {
    if (shown.current === step) return;
    shown.current = step;
    if (step === 'email') authFocus('auth-email'); else { const h = document.querySelector('.screen.live .sheet h3'); if (h) h.focus(); }
  }, [step]);
  const send = () => {
    if (!EMAIL_RE.test(email.trim())) { setErr('Enter a valid email address'); authFocus('auth-email'); return; }
    setErr(''); setStep('sent'); setCool(30);
  };

  if (step === 'sent') return (
    <BottomSheet title="Check your email" onClose={onClose}>
      <div className="stack">
        <Who pic="letter" name={email.trim()} sub="If an account matches, a link is on its way" />
        <Signs items={[{ obj: 'lock', t: 'Not signed in yet' }, { obj: 'clock', t: 'Works for 10 minutes' }, { obj: 'letter', t: 'Only the last link works' }]} />
        <MButton variant="secondary" block disabled={cool > 0} onClick={() => setCool(30)}>{cool > 0 ? `Send again in ${authClock(cool)}` : 'Send again'}</MButton>
        <MButton variant="quiet" block onClick={() => { setStep('email'); setCool(0); }}>Change email</MButton>
      </div>
      <ProtoBox>
        <p>No email is sent. This stands in for the link.</p>
        <MButton variant="secondary" block onClick={() => onEmail(email.trim())}>Open the demo link</MButton>
      </ProtoBox>
    </BottomSheet>
  );

  if (step === 'email') return (
    <BottomSheet title="Your email" sub="We send a link, no password needed." onClose={onClose}>
      {/* a form, so Enter in the field sends too */}
      <form className="stack" noValidate onSubmit={e => { e.preventDefault(); send(); }}>
        <MField id="auth-email" ariaLabel="Email" placeholder="you@example.com" type="email" autoComplete="email" value={email} onChange={e => { setEmail(e.target.value); setErr(''); }} error={err} />
        <MButton block onClick={send}>Send the link</MButton>
        <MButton variant="quiet" block onClick={() => { setErr(''); setStep('ways'); }}>Other ways to sign in</MButton>
      </form>
    </BottomSheet>
  );

  return (
    <BottomSheet title={login ? 'Welcome back' : 'Create your account'} onClose={onClose}>
      <div className="stack l">
        <div>
          <MRow pic="abha" title="ABHA" sub="One health ID for all your records" />
          <div className="gap-s" />
          <MButton block onClick={onAbha} ariaLabel="Continue with ABHA, the Ayushman Bharat Health Account">Continue with ABHA</MButton>
        </div>
        <Keys cols={3} items={[
          { icon: 'google', label: 'Google', aria: 'Continue with Google', onClick: () => onOauth('google') },
          { icon: 'apple', label: 'Apple', aria: 'Continue with Apple', onClick: () => onOauth('apple') },
          { icon: 'envelope', label: 'Email', aria: 'Continue with email', onClick: () => setStep('email') },
        ]} />
        <p className="small muted center">
          Read the <button type="button" className="link" onClick={() => onLegal('terms')}>terms of use</button> and <button type="button" className="link" onClick={() => onLegal('privacy')}>privacy notice</button>.
          {!login && <><br />You choose what to agree to next.</>}
        </p>
      </div>
    </BottomSheet>
  );
}

// ── Six boxes for a code ──────────────────────────────────────────────
function OtpFields({ digits, onChange, invalid, disabled }) {
  const refs = useAuRef([]);
  const at = (i) => { if (refs.current[i]) refs.current[i].focus(); };
  const put = (i, v) => { const d = digits.slice(); d[i] = v; onChange(d); };
  const type = (i, raw) => { const v = (raw || '').replace(/\D/g, '').slice(-1); put(i, v); if (v && i < 5) at(i + 1); };
  const onKey = (i, e) => {
    if (e.key === 'Backspace' && !digits[i] && i > 0) { put(i - 1, ''); at(i - 1); }
    else if (e.key === 'ArrowLeft' && i > 0) at(i - 1);
    else if (e.key === 'ArrowRight' && i < 5) at(i + 1);
  };
  const onPaste = (e) => {
    const t = (e.clipboardData.getData('text') || '').replace(/\D/g, '').slice(0, 6);
    if (!t) return;
    e.preventDefault();
    onChange(Array.from({ length: 6 }, (_, k) => t[k] || ''));
    at(Math.min(t.length, 5));
  };
  return (
    <div className={`field ${invalid ? 'error' : ''}`}>
      <div className="otp" role="group" aria-label="6-digit code">
        {digits.map((v, i) => (
          <input key={i} ref={el => refs.current[i] = el} value={v} maxLength={1} inputMode="numeric" autoComplete={i === 0 ? 'one-time-code' : 'off'} disabled={disabled}
            aria-label={`Digit ${i + 1} of 6`} aria-invalid={invalid || undefined} onChange={e => type(i, e.target.value)} onKeyDown={e => onKey(i, e)} onPaste={onPaste} />
        ))}
      </div>
    </div>
  );
}

// ── After sign-in: number, consent, code ──────────────────────────────
function ScreenConfirm({ nav, params }) {
  const A = useAbha(), { via = 'google', email = 'aarav.patel@email.com' } = params || {}, magic = via === 'magiclink', abha = via === 'abha';
  // Consent is asked one by one and never ticked beforehand: age and health data are needed to open an account, tips are not
  const [f, setF] = useAuState({ name: magic ? '' : 'Aarav Patel', country: AUTH_COUNTRIES[0], phone: abha ? ABHA_NUMBER : '', adult: false, agree: false, tips: false });
  const [at, setAt] = useAuState(0), first = useAuRef(true), cc = f.country.split(' ').pop();
  const set = (k) => (v) => setF(x => ({ ...x, [k]: v }));
  const typed = f.phone.replace(/[\s\-()]/g, ''), full = !typed || typed[0] === '+' ? typed : cc + typed;
  const checked = abha && full === `+91${ABHA_NUMBER.replace(' ', '')}`;   // any other number still needs a code
  useAuLayout(() => {
    if (first.current) { first.current = false; return; }
    const s = document.querySelector('.screen.live');
    s.focus({ preventScroll: true }); Relief.rise(s.querySelector('.scroll'));
  }, [at]);
  const shown = !full.startsWith(cc) ? full : cc === '+91' ? `${cc} ${full.slice(3, 8)} ${full.slice(8)}` : `${cc} ${full.slice(cc.length)}`;
  const enter = () => { window.DB.saveUser({ name: f.name.trim(), phone: shown, email }); nav.reset('home'); };   // the account is yours from here on
  const agreed = () => {
    window.DB.NOTIF_PREFS = { appt: true, rx: true, results: true, family: false, marketing: false, tips: f.tips };
    if (!checked) return setAt(2);
    enter(); nav.toast('Signed in with ABHA');
  };
  const step = { f, set, full, checked, bar: <Steps n={checked ? 2 : 3} at={at} /> };
  return (
    <>
      <MHeader leading={<MBack onClick={() => (at ? setAt(at - 1) : nav.pop())} />} title={at === 1 ? A.tr('What we collect', 'हम क्या लेते हैं') : 'Confirm your details'} trailing={at === 1 && <LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      {at === 0 && <NumberStep {...step} cc={cc} email={email} magic={magic} onNext={() => setAt(1)} />}
      {at === 1 && <ConsentStep {...step} nav={nav} onNext={agreed} />}
      {at === 2 && <CodeStep {...step} phone={shown} onVerify={enter} onEdit={() => { setAt(0); setTimeout(() => authFocus('cf-phone'), 0); }} />}
    </>
  );
}

function NumberStep({ f, set, full, checked, bar, email, magic, onNext }) {
  const [err, setErr] = useAuState({}), [sheet, setSheet] = useAuState(false);
  const next = () => {
    const name = f.name.trim() ? '' : 'Enter your name';
    const phone = !full ? 'Enter your mobile number' : !E164_RE.test(full) ? 'Check the number, digits only, like 98765 43210' : '';
    setErr({ name, phone });
    if (name || phone) authFocus(name ? 'cf-name' : 'cf-phone'); else onNext();
  };
  const type = (k) => (e) => { set(k)(e.target.value); setErr({}); };
  return (
    <>
      <div className="scroll">
        {bar}
        <Moment small obj="mobile" title={magic ? 'Your name and number' : 'Your mobile number'}><p>To reach you, and for SOS</p></Moment>
        <div className="gap-l" />
        <div className="fields">
          {magic && <MField id="cf-name" label="Full name" autoComplete="name" value={f.name} onChange={type('name')} error={err.name} />}
          <MField id="cf-cc" label="Country" options={AUTH_COUNTRIES} autoComplete="tel-country-code" value={f.country} onChange={type('country')} />
          <MField id="cf-phone" label="Mobile number" type="tel" inputMode="tel" autoComplete="tel-national" value={f.phone} onChange={type('phone')} onKeyDown={e => { if (e.key === 'Enter') next(); }}
            error={err.phone} placeholder="98765 43210" help={checked ? 'Checked by ABHA. A new one needs a code.' : undefined} />
        </div>
        <div className="gap-l" />
        {magic ? <p className="small muted">{email}, verified, you cannot change it here</p>
          : <Slab><MRow lead={<Avatar name={f.name}>{f.name.trim()[0]}</Avatar>} title={f.name} sub={email} ariaLabel={`Your name and email, ${f.name}, ${email}`} onClick={() => setSheet(true)} /></Slab>}
      </div>
      <Foot><MButton block onClick={next}>Use this number</MButton></Foot>
      {sheet && <NameSheet name={f.name} email={email} onSave={(v) => { set('name')(v); setSheet(false); }} onClose={() => setSheet(false)} />}
    </>
  );
}

function NameSheet({ name, email, onSave, onClose }) {
  const [v, setV] = useAuState(name);
  return (
    <BottomSheet title="Your name and email" onClose={onClose}>
      <div className="fields">
        <MField label="Full name" autoComplete="name" value={v} onChange={e => setV(e.target.value)} />
        <MField label="Email" type="email" value={email} readOnly autoComplete="email" help="Verified, you cannot change it here" />
        <MButton block disabled={!v.trim()} onClick={() => onSave(v.trim())}>Save</MButton>
      </div>
    </BottomSheet>
  );
}

// What we need for an account, as four things to look at: row of NOTICE_ROWS, object, name, what for
const COLLECT = [
  [0, 'idcard', 'Identity', 'पहचान', 'Your account, and to reach you', 'आपका खाता और आपसे संपर्क'],
  [1, 'records', 'Records', 'रिकॉर्ड', 'Kept, and shown only to who you choose', 'सुरक्षित, केवल आपके चुने लोगों को'],
  [6, 'pin', 'Location', 'स्थान', 'Only for SOS or a nearby search', 'केवल SOS या पास की खोज में'],
  [7, 'mobile', 'Device', 'डिवाइस', 'Security, 1 year', 'सुरक्षा, 1 वर्ष'],
];

function ConsentStep({ f, set, checked, bar, nav, onNext }) {
  const A = useAbha(), { tr } = A;
  const [tried, setTried] = useAuState(false), [about, setAbout] = useAuState(null), missing = !f.adult || !f.agree;
  const next = () => {
    if (!missing) return onNext();
    setTried(true); authFocus(f.adult ? 'cf-agree' : 'cf-adult');
  };
  const link = (words, go) => <button type="button" className="link" onClick={go}>{words}</button>;
  return (
    <>
      <div className="scroll" lang={A.lang}>
        {bar}
        <Keys big cols={2} items={COLLECT.map(([row, obj, en, hi, why, whyHi]) => ({ obj, label: tr(en, hi), s: tr(why, whyHi), onClick: () => setAbout(NOTICE_ROWS[row]) }))} />
        <div className="gap-l" />
        <div role="group" aria-label={tr('Your consent', 'आपकी सहमति')}>
          <MCheck id="cf-adult" on={f.adult} onChange={set('adult')} invalid={tried && !f.adult} label={tr('I am 18 or older', 'मेरी उम्र 18 वर्ष या अधिक है')} note={tr('Under 18? A parent or guardian signs up.', '18 से कम? खाता माता-पिता या अभिभावक बनाएँ।')} />
          <MCheck id="cf-agree" on={f.agree} onChange={set('agree')} invalid={tried && !f.agree} label={tr('I agree to this use of my health data', 'मेरे स्वास्थ्य डेटा का यह उपयोग स्वीकार है')} note={tr('Withdraw any time in Privacy, under Delete account.', 'Privacy में, Delete account के नीचे, कभी भी वापस लें।')} />
          <MCheck on={f.tips} onChange={set('tips')} label={tr('Health tips, optional', 'स्वास्थ्य सुझाव, वैकल्पिक')} />
        </div>
        <p className="small muted center gap-t">{link(tr('Full notice', 'पूरी सूचना'), () => nav.push('privacyNotice'))}, {link(tr('terms', 'शर्तें'), () => nav.push('privacyNotice', { tab: 'terms' }))}, {link(tr('complaint', 'शिकायत'), () => nav.push('grievance'))}</p>
      </div>
      <Foot>
        <div className="stack">
          {tried && missing && <MBanner tone="error" role="alert">{tr('Tick the first two boxes to go on.', 'आगे बढ़ने के लिए पहले दो खाने चुनें।')}</MBanner>}
          <MButton block onClick={next}>{checked ? tr('Agree and finish', 'सहमत, पूरा करें') : tr('Agree, send code', 'सहमत, कोड भेजें')}</MButton>
        </div>
      </Foot>
      {about && <BottomSheet title={tr(about[1], about[2])} sub={tr(about[3], about[4])} onClose={() => setAbout(null)} foot={<MButton variant="secondary" block onClick={() => setAbout(null)}>{tr('Close', 'बंद करें')}</MButton>}><p>{tr(about[5], about[6])}</p></BottomSheet>}
    </>
  );
}

// Fails closed: only a complete, correct demo code calls onVerify
function CodeStep({ bar, phone, onVerify, onEdit }) {
  const EMPTY = ['', '', '', '', '', ''], TRIES = 3;
  const [digits, setDigits] = useAuState(EMPTY), [used, setUsed] = useAuState(0), [err, setErr] = useAuState('');
  const [cool, setCool] = useCountdown(30), [left, setLeft] = useCountdown(600);
  const cells = useAuRef(null), locked = used >= TRIES, expired = left <= 0;
  // the cursor starts in the first box, and goes back there after a wrong code
  const focusFirst = () => { const i = cells.current && cells.current.querySelector('input'); if (i) i.focus({ preventScroll: true }); };
  useAuEffect(focusFirst, []);
  const ready = digits.every(Boolean) && !expired && !locked;
  const resend = () => { setDigits(EMPTY); setUsed(0); setErr(''); setLeft(600); setCool(30); setTimeout(focusFirst, 0); };
  const verify = () => {
    if (!ready) return;
    if (digits.join('') === DEMO_CODE) return onVerify();
    const n = TRIES - used - 1;
    setUsed(used + 1); setDigits(EMPTY); focusFirst();
    setErr(n ? `That code is not right. ${n} ${n === 1 ? 'try' : 'tries'} left.` : 'Too many wrong codes. Ask for a new one.');
  };
  const message = locked ? err : expired ? 'This code has run out. Ask for a new one.' : err;
  return (
    <>
      <div className="scroll">
        {bar}
        <div className="who">
          <Dial mini size={132} value={left} max={600} tone={message ? 'late' : 'done'} label={`The code works for ${Math.ceil(left / 60)} more ${left > 60 ? 'minutes' : 'minute'}`}><Obj name="mobile" /></Dial>
          <h2>Enter the 6-digit code</h2>
          <p>Sent to {phone}. <button type="button" className="link" onClick={onEdit}>Change</button></p>
        </div>
        <div className="gap-l" />
        <div className="stack" ref={cells} onKeyDown={e => { if (e.key === 'Enter') verify(); }}>
          <OtpFields digits={digits} onChange={d => { setDigits(d); if (err && !locked) setErr(''); }} invalid={!!message} disabled={locked} />
          {message ? <p className="small bad center" role="alert">{message}</p> : <p className="small muted center num">Works for {authClock(left)}, {TRIES - used} {TRIES - used === 1 ? 'try' : 'tries'} left</p>}
        </div>
        <div className="gap-l" />
        <p className="small muted center num">{cool > 0 ? `New code in ${authClock(cool)}` : <button type="button" className="link" onClick={resend}>Send a new code</button>}, it cancels this one</p>
        <ProtoBox><p>No SMS is sent. The demo code is <b className="code">{DEMO_CODE}</b></p></ProtoBox>
      </div>
      <Foot><MButton block onClick={verify} disabled={!ready}>Check the code</MButton></Foot>
    </>
  );
}

Object.assign(window, { ScreenSplash, ScreenConfirm, OtpFields });

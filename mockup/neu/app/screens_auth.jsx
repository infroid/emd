// screens_auth.jsx — splash / welcome with bottom-sheet auth + OTP.
// The splash, sign-in choices, and OTP verification all live on ONE screen:
// tapping a CTA raises a bottom sheet over the splash instead of pushing a page.

const { useState, useEffect } = React;

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[a-z]{2,}$/i;
const E164_RE = /^\+[1-9]\d{7,14}$/;
const DEMO_CODE = '123456';
const normPhone = (s) => (s || '').replace(/[\s\-()]/g, '');

// ── Shared: OAuth + magic-link bottom sheet ───────────────────
function AuthSheet({ mode = 'signup', onClose, onOauth, onEmail, onAbha, onLegal }) {
  const isLogin = mode === 'login';
  const [email, setEmail] = useState('');
  const [err, setErr] = useState('');
  const [sent, setSent] = useState(false);
  const [cool, setCool] = useState(0);
  useEffect(() => { if (cool <= 0) return; const t = setTimeout(() => setCool(cool - 1), 1000); return () => clearTimeout(t); }, [cool]);
  // the sheet stays open and changes its content, so move the cursor along with it
  const shown = React.useRef(false);
  useEffect(() => {
    if (shown.current === sent) return;
    shown.current = sent;
    const f = sent ? document.querySelector('.screen.live .sheet h3') : document.getElementById('auth-email');
    if (f) f.focus();
  }, [sent]);
  const send = () => {
    if (!EMAIL_RE.test(email.trim())) { setErr('Enter a valid email address'); const f = document.getElementById('auth-email'); if (f) f.focus(); return; }
    setErr(''); setSent(true); setCool(30);
  };

  if (sent) return (
    <BottomSheet title="Check your email"
      sub={<React.Fragment>If an account matches <strong style={{ color: 'var(--fg-1)' }}>{email.trim()}</strong>, a sign-in link is on its way. It expires in 10 minutes.</React.Fragment>}
      onClose={onClose}>
      <div className="m-banner info"><I name="envelope-open-fill" /><div><span className="t">Nothing is signed in yet</span>Opening the link in your inbox verifies you.</div></div>
      <div className="spacer-12" />
      <div className="btn-pair">
        <MButton variant="secondary" icon="pencil" onClick={() => { setSent(false); setCool(0); }}>Change email</MButton>
        <MButton variant="secondary" icon="arrow-clockwise" disabled={cool > 0} onClick={() => setCool(30)}>{cool > 0 ? `Resend in 0:${String(cool).padStart(2, '0')}` : 'Resend link'}</MButton>
      </div>
      <p style={{ fontSize: 11.5, color: 'var(--fg-muted)', lineHeight: 1.5, margin: '10px 2px 0' }}>Resending invalidates the previous link.</p>
      <div className="spacer-16" />
      <ProtoBox>
        <p className="muted" style={{ fontSize: 12, margin: '4px 0 10px', lineHeight: 1.5 }}>No email is sent — this stands in for the link.</p>
        <MButton variant="secondary" block icon="box-arrow-in-right" onClick={() => onEmail(email.trim())}>Demo: open the magic link</MButton>
      </ProtoBox>
    </BottomSheet>
  );

  return (
    <BottomSheet
      title={isLogin ? 'Welcome back' : 'Create your vault'}
      sub={isLogin ? 'Sign in to your health vault.' : 'Encrypted and locked to you.'}
      onClose={onClose}>

      <button className="m-btn primary block" style={{ justifyContent: 'center', gap: 10 }} onClick={onAbha}>
        <i className="bi bi-heart-pulse-fill" style={{ fontSize: 17 }} /> Continue with ABHA
      </button>
      <p style={{ fontSize: 12, color: 'var(--fg-muted)', textAlign: 'center', textWrap: 'balance', margin: '8px 0 0' }}>Ayushman Bharat Health Account{'\u00a0'}· one ID for all your records</p>

      <div style={{ display: 'flex', alignItems: 'center', gap: 12, margin: '16px 0' }}>
        <div className="m-menu-sep" style={{ flex: 1, margin: 0 }} />
        <span style={{ fontSize: 12, color: 'var(--fg-muted)' }}>or continue with</span>
        <div className="m-menu-sep" style={{ flex: 1, margin: 0 }} />
      </div>

      <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
        <button className="m-btn secondary block" style={{ justifyContent: 'center', gap: 10 }} onClick={() => onOauth('google')}>
          <I name="google" /> Continue with Google
        </button>
        <button className="m-btn secondary block" style={{ justifyContent: 'center', gap: 10 }} onClick={() => onOauth('apple')}>
          <I name="apple" /> Continue with Apple
        </button>
      </div>

      <div style={{ display: 'flex', alignItems: 'center', gap: 12, margin: '18px 0' }}>
        <div className="m-menu-sep" style={{ flex: 1, margin: 0 }} />
        <span style={{ fontSize: 12, color: 'var(--fg-muted)' }}>or with email</span>
        <div className="m-menu-sep" style={{ flex: 1, margin: 0 }} />
      </div>

      {/* a form, so Enter in the field sends too */}
      <form noValidate onSubmit={e => { e.preventDefault(); send(); }}>
        <MField id="auth-email" label="Email" placeholder="you@example.com" type="email" autoComplete="email" value={email} onChange={e => { setEmail(e.target.value); if (err) setErr(''); }} error={err} help="We'll send a magic sign-in link — no password needed" />
        <div className="spacer-12" />
        <MButton variant="primary" block icon="envelope-fill" onClick={send}>Send magic link</MButton>
      </form>

      <p style={{ fontSize: 12, color: 'var(--fg-muted)', lineHeight: 1.6, textAlign: 'center', textWrap: 'balance', margin: '16px 0 0' }}>
        <button type="button" className="link-inline" onClick={() => onLegal && onLegal('terms')}>Terms</button> · <span style={{ whiteSpace: 'nowrap' }}><button type="button" className="link-inline" onClick={() => onLegal && onLegal('privacy')}>Privacy notice</button>{isLogin ? '' : ' ·'}</span>
        {!isLogin && <span style={{ display: 'inline-block', marginLeft: 4 }}>you choose what to agree to next</span>}
      </p>
    </BottomSheet>
  );
}

// Controlled 6-cell code entry (local to auth; global MOtp is untouched).
function OtpFields({ digits, onChange, invalid, disabled }) {
  const refs = React.useRef([]);
  const set = (i, raw) => {
    const v = (raw || '').replace(/\D/g, '').slice(-1);
    const d = digits.slice(); d[i] = v; onChange(d);
    if (v && i < 5 && refs.current[i + 1]) refs.current[i + 1].focus();
  };
  const onKey = (i, e) => {
    if (e.key === 'Backspace' && !digits[i] && i > 0) { const d = digits.slice(); d[i - 1] = ''; onChange(d); refs.current[i - 1].focus(); }
    else if (e.key === 'ArrowLeft' && i > 0) refs.current[i - 1].focus();
    else if (e.key === 'ArrowRight' && i < 5) refs.current[i + 1].focus();
  };
  const onPaste = (e) => {
    const t = (e.clipboardData.getData('text') || '').replace(/\D/g, '').slice(0, 6);
    if (!t) return;
    e.preventDefault();
    const d = Array.from({ length: 6 }, (_, k) => t[k] || '');
    onChange(d);
    const last = Math.min(t.length, 5);
    if (refs.current[last]) refs.current[last].focus();
  };
  return (
    <div className="m-otp" role="group" aria-label="6-digit verification code" aria-invalid={invalid || undefined}>
      {digits.map((v, i) => (
        <input key={i} ref={el => refs.current[i] = el} value={v} maxLength={1} inputMode="numeric" autoComplete={i === 0 ? 'one-time-code' : 'off'}
          disabled={disabled} onChange={e => set(i, e.target.value)} onKeyDown={e => onKey(i, e)} onPaste={onPaste}
          className={v ? 'filled' : ''} aria-label={`Digit ${i + 1} of 6`}
          style={{ outlineColor: invalid ? 'var(--accent)' : undefined, color: invalid ? 'var(--accent-text)' : undefined, opacity: disabled ? .55 : undefined }} />
      ))}
    </div>
  );
}

// ── Shared: OTP verification bottom sheet ─────────────────────
// Fails closed: only a complete, correct demo code calls onVerify.
function OtpSheet({ phone, onClose, onVerify, onEditNumber }) {
  const EMPTY = ['', '', '', '', '', ''];
  const MAX_ATTEMPTS = 3;
  const [digits, setDigits] = useState(EMPTY);
  const [cool, setCool] = useState(30);
  const [left, setLeft] = useState(600);
  const [attempts, setAttempts] = useState(0);
  const [err, setErr] = useState('');
  useEffect(() => { if (cool <= 0) return; const t = setTimeout(() => setCool(cool - 1), 1000); return () => clearTimeout(t); }, [cool]);
  useEffect(() => { if (left <= 0) return; const t = setTimeout(() => setLeft(left - 1), 1000); return () => clearTimeout(t); }, [left]);
  const expired = left <= 0;
  const locked = attempts >= MAX_ATTEMPTS;
  const code = digits.join('');
  // the cursor starts in the first box, and goes back there after a wrong code
  const cells = React.useRef(null);
  const focusFirst = () => { const f = cells.current && cells.current.querySelector('input'); if (f) f.focus({ preventScroll: true }); };
  useEffect(focusFirst, []);
  const complete = code.length === 6 && digits.every(Boolean);
  const canVerify = complete && !expired && !locked;
  const resend = () => { setDigits(EMPTY); setAttempts(0); setErr(''); setLeft(600); setCool(30); };
  const verify = () => {
    if (!canVerify) return;
    if (code !== DEMO_CODE) {
      const n = attempts + 1;
      setAttempts(n); setDigits(EMPTY); focusFirst();
      setErr(n >= MAX_ATTEMPTS ? 'Too many incorrect attempts. Request a new code to try again.' : `That code isn't right. ${MAX_ATTEMPTS - n} attempt${MAX_ATTEMPTS - n === 1 ? '' : 's'} left before you'll need a new code.`);
      return;
    }
    onVerify();
  };
  const mm = Math.floor(Math.max(0, left) / 60), ss = String(Math.max(0, left) % 60).padStart(2, '0');
  const message = locked ? err : expired ? 'This code has expired. Request a new one.' : err;
  return (
    <BottomSheet
      title="Verify your number"
      sub={<React.Fragment>Enter the 6-digit code sent to <strong style={{ color: 'var(--fg-1)' }}>{phone}</strong>.</React.Fragment>}
      onClose={onClose}>
      <div ref={cells} onKeyDown={e => { if (e.key === 'Enter') verify(); }}>
        <OtpFields digits={digits} onChange={d => { setDigits(d); if (err && !locked) setErr(''); }} invalid={!!message} disabled={locked} />
      </div>
      {message
        ? <p role="alert" style={{ fontSize: 12.5, color: 'var(--accent-text)', fontWeight: 600, margin: '10px 2px 0', lineHeight: 1.45 }}><I name="exclamation-circle-fill" style={{ marginRight: 6 }} />{message}</p>
        : <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '10px 2px 0' }}>Expires in {mm}:{ss} · {MAX_ATTEMPTS - attempts} attempts left</p>}
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginTop: 14, gap: 8 }}>
        <button className="m-btn ghost" onClick={onEditNumber} style={{ padding: '8px 12px', minHeight: 44, fontSize: 13 }}>Edit number</button>
        <button className="m-btn ghost" disabled={cool > 0} onClick={resend} style={{ padding: '8px 12px', minHeight: 44, fontSize: 13 }}>
          {cool > 0 ? `Resend in 0:${String(cool).padStart(2, '0')}` : 'Resend code'}
        </button>
      </div>
      <p style={{ fontSize: 11.5, color: 'var(--fg-muted)', margin: '6px 2px 0', lineHeight: 1.5 }}>Editing or resending cancels the current code.</p>
      <div style={{ height: 14 }} />
      <MButton variant="primary" block iconRight="arrow-right" onClick={verify} disabled={!canVerify}>Verify &amp; Continue</MButton>
      <div className="spacer-12" />
      <ProtoBox>
        <p className="muted" style={{ fontSize: 12, margin: '4px 0 0', lineHeight: 1.5 }}>No SMS is sent. The demo code is <strong style={{ fontFamily: 'var(--font-mono)', color: 'var(--fg-1)' }}>{DEMO_CODE}</strong> </p>
      </ProtoBox>
    </BottomSheet>
  );
}

function ScreenSplash({ nav }) {
  const [slide, setSlide] = useState(0);
  // sheet: null | 'signup' | 'login' | 'otp'
  const [sheet, setSheet] = useState(null);
  const slides = [
    { img: 'assets/obj/heart.webp', t: 'Wellness at a glance' },
    { img: 'assets/obj/records.webp', t: 'Electronic Health Record' },
    { img: 'assets/obj/ambulance.webp', t: 'Emergency Response (SOS)' },
    { img: 'assets/obj/doctor.webp', t: 'Doctor Search & Consultation' },
  ];
  useEffect(() => {
    if (sheet) return; // pause the carousel while a sheet is open
    const t = setInterval(() => setSlide(s => (s + 1) % slides.length), 2600);
    return () => clearInterval(t);
  }, [sheet]);

  return (
    <React.Fragment>
    <div className="scroll" style={{ padding: '36px 24px 24px', display: 'flex', flexDirection: 'column' }}>
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', textAlign: 'center', gap: 14 }}>
        <div className="splash-dish"><img src="assets/obj/care.webp" alt="" /></div>
        <p className="eyebrow" style={{ color: 'var(--accent-text)' }}>EaseMyDisease</p>
        <h1 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 26, letterSpacing: '-0.03em', lineHeight: 1.12, margin: 0, color: 'var(--fg-1)' }}>
          Medical help,<br /><em style={{ color: 'var(--accent-text)', fontStyle: 'normal' }}>the moment you need it</em>
        </h1>
        <div style={{ marginTop: 22, width: '100%', maxWidth: 300 }}>
          {slides.map((s, idx) => (
            <div key={s.t} className="card-soft" style={{ display: idx === slide ? 'flex' : 'none', gap: 12, alignItems: 'center', padding: '12px 14px' }}>
              <span style={{ width: 40, height: 40, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
                <img src={s.img} alt="" style={{ width: '100%', height: '100%', objectFit: 'contain' }} />
              </span>
              <span style={{ fontSize: 13.5, color: 'var(--fg-1)', fontWeight: 600, textAlign: 'left' }}>{s.t}</span>
            </div>
          ))}
          <div style={{ display: 'flex', gap: 6, justifyContent: 'center', marginTop: 14, minHeight: 7 }}>
            {slides.map((_, idx) => (
              <button key={idx} type="button" className="dot-btn" aria-label={`Show highlight ${idx + 1} of ${slides.length}`} aria-current={idx === slide ? 'true' : undefined} onClick={() => setSlide(idx)}><span style={{
                display: 'block', width: idx === slide ? 22 : 7, height: 7, borderRadius: 99,
                background: idx === slide ? 'var(--action)' : 'var(--border-2)',
                transition: 'all .3s ease',
              }} /></button>
            ))}
          </div>

          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 7, marginTop: 18 }}>
            <span style={{
              width: 20, height: 20, borderRadius: 99, background: 'var(--c-green)',
              display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0,
            }}>
              <I name="check-lg" style={{ color: 'var(--bg-1)', fontSize: 12, fontWeight: 700 }} />
            </span>
            <span style={{ fontSize: 12.5, color: 'var(--fg-2)', fontWeight: 600 }}>ABDM Compliant</span>
          </div>
        </div>
      </div>

      <div style={{ display: 'flex', flexDirection: 'column', gap: 10, paddingBottom: 18 }}>
        <MButton variant="primary" block iconRight="arrow-right" onClick={() => setSheet('signup')}>Get Protected Now</MButton>
        <MButton variant="ghost" block onClick={() => setSheet('login')}>I already have an account</MButton>
      </div>
      </div>

      {(sheet === 'signup' || sheet === 'login') && (
        <AuthSheet
          mode={sheet}
          onClose={() => setSheet(null)}
          onAbha={() => {
            // ABHA is a verified flow, never a one-tap sign-in: new users pick a
            // method on abhaCreate; returning users land on the Link ABHA step.
            const p = sheet === 'login' ? { auth: true, start: 'existing' } : { auth: true };
            setSheet(null); nav.push('abhaCreate', p);
          }}
          onLegal={(tab) => nav.push('privacyNotice', { tab })}
          onOauth={(via) => { setSheet(null); nav.push('confirm', { via }); }}
          onEmail={(email) => {
            setSheet(null);
            if (sheet === 'login') { nav.reset('home'); nav.toast('Demo magic link opened — no real verification', 'box-arrow-in-right'); }
            else nav.push('confirm', { via: 'magiclink', email });
          }}
        />
      )}


    </React.Fragment>
  );
}

function ScreenConfirm({ nav, params }) {
  const via = (params && params.via) || 'google';
  const magic = via === 'magiclink';
  const abha = via === 'abha';   // identity + mobile already verified by ABHA OTP
  const email = (params && params.email) || 'aarav.patel@email.com';
  const [otp, setOtp] = useState(false);
  const [cc, setCc] = useState('+91');
  const [phone, setPhone] = useState(abha ? '98765 43210' : '');
  const [err, setErr] = useState('');
  // Consent is unbundled and never pre-ticked: age, health-data processing
  // (both required to open an account) and marketing (optional, separate).
  const [adult, setAdult] = useState(false);
  const [agree, setAgree] = useState(false);
  const [tips, setTips] = useState(false);
  const [tried, setTried] = useState(false);
  const fullPhone = () => { const d = normPhone(phone); return d.startsWith('+') ? d : (d ? cc + d : ''); };
  // the field can be out of view when the button is pressed: focus brings it back
  const toPhone = () => { const f = document.getElementById('cf-phone'); if (f) f.focus(); };
  const cont = () => {
    const p = fullPhone();
    if (!p) { setErr('Enter your mobile number to continue'); toPhone(); return; }
    if (!E164_RE.test(p)) { setErr(`Check the number — digits only after the country code, e.g. ${cc} 98765 43210`); toPhone(); return; }
    setErr('');
    if (!adult || !agree) { setTried(true); return; }
    if (abha) { nav.reset('home'); nav.toast('Signed in with ABHA', 'patch-check-fill'); return; }
    setOtp(true);
  };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Confirm your details" />
      <div className="scroll">
        <p style={{ fontSize: 14, color: 'var(--fg-2)', margin: '2px 0 22px', lineHeight: 1.5 }}>
          {magic
            ? 'Add your name and a mobile number for SOS.'
            : abha ? 'Verified with ABHA. Confirm your details.'
            : 'Confirm your details and add a mobile number for SOS.'}
        </p>
        <div className="stack-12">
          <MField id="cf-name" label="Full name" placeholder="Aarav Patel" defaultValue={magic ? '' : 'Aarav Patel'} autoComplete="name" />
          <MField id="cf-email" label="Email" type="email" defaultValue={email} readOnly autoComplete="email" help="Verified — can't be changed here" />
          <div className={`m-field ${err ? 'error' : ''}`}>
            <label htmlFor="cf-phone">Phone number</label>
            <div style={{ display: 'flex', gap: 8 }}>
              <select id="cf-cc" aria-label="Country code" autoComplete="tel-country-code" value={cc} onChange={e => { setCc(e.target.value); if (err) setErr(''); }} style={{ width: 'auto', flex: '0 0 auto' }}>
                <option value="+91">India (+91)</option>
                <option value="+1">US / Canada (+1)</option>
                <option value="+44">UK (+44)</option>
                <option value="+34">Spain (+34)</option>
                <option value="+971">UAE (+971)</option>
                <option value="+65">Singapore (+65)</option>
                <option value="+61">Australia (+61)</option>
              </select>
              <input id="cf-phone" type="tel" inputMode="tel" autoComplete="tel-national" placeholder="98765 43210" value={phone}
                onChange={e => { setPhone(e.target.value); if (err) setErr(''); }}
                aria-invalid={err ? 'true' : undefined} aria-describedby={`cf-phone-help${err ? ' cf-phone-err' : ''}`}
                style={{ flex: 1, minWidth: 0, scrollMarginTop: 80 }} />
            </div>
            <span className="help" id="cf-phone-help">Used to reach you and for SOS · e.g. {cc} 98765 43210</span>
            {err && <span className="help err" role="alert" id="cf-phone-err">{err}</span>}
          </div>
        </div>
        <div className="spacer-16" />
        <SectionLabel action="Full notice" onAction={() => nav.push('privacyNotice')}>What we collect</SectionLabel>
        <NoticeTable rows={NOTICE_ROWS.filter((r, i) => [0, 1, 6, 7].includes(i))} />
        <div className="spacer-12" />
        <div className="stack-10" role="group" aria-label="Your consent">
          <MCheck on={adult} onChange={setAdult} invalid={tried && !adult} label="I’m 18 or older" note="Under 18: a parent or guardian signs up." />
          <MCheck on={agree} onChange={setAgree} invalid={tried && !agree} label="I agree to my health data being used as above" note="Withdraw any time in Privacy & data." />
          <MCheck on={tips} onChange={setTips} label="Send me health tips" note="Optional" />
        </div>
        {tried && (!adult || !agree) && <p role="alert" style={{ fontSize: 12.5, color: 'var(--danger-text)', fontWeight: 600, margin: '10px 2px 0', lineHeight: 1.45 }}><I name="exclamation-circle-fill" style={{ marginRight: 6 }} />Tick the first two boxes to continue.</p>}
        <div className="spacer-16" />
        <MButton variant="primary" block iconRight="arrow-right" onClick={cont}>Agree &amp; continue</MButton>
        <p className="legal-foot"><button type="button" className="link-inline" onClick={() => nav.push('privacyNotice', { tab: 'terms' })}>Terms</button> · <button type="button" className="link-inline" onClick={() => nav.push('privacyNotice')}>Privacy notice</button> · <button type="button" className="link-inline" onClick={() => nav.push('grievance')}>Complaints</button></p>
      </div>

      {otp && (
        <OtpSheet phone={fullPhone()} onClose={() => setOtp(false)} onEditNumber={() => { setOtp(false); setTimeout(toPhone, 0); }} onVerify={() => nav.reset('home')} />
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenSplash, ScreenConfirm, AuthSheet, OtpSheet, OtpFields });

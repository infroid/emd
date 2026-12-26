// screens_abha_extra.jsx — minor dependents (verified parent / legal guardian)
// + Break-the-Glass
// emergency access (tied to SOS). Both are ABDM PHR-app capabilities.

const { useState: useAbxState } = React;

// ── Minor dependents ───────────────────────────────────────────────────
function ScreenAbhaDependents({ nav }) {
  const A = useAbha(); const { tr } = A;
  const deps = (window.DB.ABHA.dependents) || [];
  const [sheet, setSheet] = useAbxState(false);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Minor dependents', 'अवयस्क आश्रित')}
        trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <MBanner tone="info" title={tr('Minors only', 'केवल अवयस्क')}>{tr('Only for a child whose verified parent or legal guardian you are. Adults keep their own accounts.', 'केवल उस बच्चे के लिए जिसके आप सत्यापित माता-पिता या कानूनी अभिभावक हैं। वयस्क अपना खाता रखते हैं।')}</MBanner>

        <div className="spacer-16" />
        <SectionLabel>{tr('Managed by you', 'आपके द्वारा प्रबंधित')}</SectionLabel>
        <div className="stack-10">
          {deps.map(d => (
            <div key={d.id} className="method-card" style={{ cursor: d.abha ? 'pointer' : 'default' }} onClick={() => d.abha ? nav.push('familyMember', { n: d.name, r: d.rel, tone: d.tone, i: d.initials, score: d.id === 'd_raj' ? 71 : 88 }) : null}>
              <Avatar tone={d.tone} size={44} radius={14}>{d.initials}</Avatar>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p className="mc-t" style={{ display: 'flex', alignItems: 'center', gap: 7 }}>{d.name}{d.nominee && <span className="hi-chip" style={{ padding: '2px 8px', fontSize: 12, background: 'var(--bg-3)' }}>{tr('Minor dependent', 'अवयस्क आश्रित')}</span>}</p>
                {d.abha
                  ? <p className="mc-s" style={{ fontFamily: 'var(--font-mono)' }}>{d.abha}</p>
                  : <p className="mc-s">{d.rel} · {tr('No ABHA yet', 'अभी ABHA नहीं')} · {tr('You are the verified parent', 'आप सत्यापित माता-पिता हैं')}</p>}
              </div>
              {d.abha
                ? <MStatus tone="green" dot={false}><I name="patch-check-fill" /> {tr('KYC', 'KYC')}</MStatus>
                : <button className="hi-chip tap" onClick={(e) => { e.stopPropagation(); setSheet(d); }}>{tr('Create', 'बनाएँ')}</button>}
            </div>
          ))}
        </div>

        <div className="spacer-16" />
        <MButton variant="secondary" block icon="person-plus-fill" onClick={() => setSheet(true)}>{tr('Add a minor dependent', 'अवयस्क आश्रित जोड़ें')}</MButton>
        <p className="muted center" style={{ fontSize: 11, marginTop: 12, lineHeight: 1.5 }}>{tr('Created from a birth certificate. Becomes their own account at 18.', 'जन्म प्रमाणपत्र से बनता है। 18 वर्ष पर उनका अपना खाता।')}</p>
      </div>

      {sheet && (
        <BottomSheet title={typeof sheet === 'object' ? `${tr('Create ABHA for', 'ABHA बनाएँ')} ${sheet.name.split(' ')[0]}` : tr('Add a minor dependent', 'अवयस्क आश्रित जोड़ें')} sub={tr('Minors only. You must be their verified parent or legal guardian, and the account converts to theirs at 18.', 'केवल अवयस्क। आप उनके सत्यापित माता-पिता या कानूनी अभिभावक होने चाहिए; 18 वर्ष पर खाता उनका हो जाता है।')} onClose={() => setSheet(false)}>
          <div className="stack-10">
            {[
              ['heart-pulse-fill', 'green', tr('Newborn — birth certificate', 'नवजात — जन्म प्रमाणपत्र'), tr('Parent named on the certificate', 'प्रमाणपत्र पर दर्ज माता-पिता')],
              ['file-earmark-person', 'blue', tr('Child under 18 — guardianship proof', '18 से कम — अभिभावकता प्रमाण'), tr('Birth certificate or court order', 'जन्म प्रमाणपत्र या न्यायालय आदेश')],
            ].map(([icon, tone, t, s]) => (
              <button key={t} className="method-card" onClick={() => { setSheet(false); nav.toast(tr('Starting ABHA creation…', 'ABHA बनाना शुरू…'), 'patch-check-fill'); }}>
                <span className={`ico tone-${tone} mc-ico`}><I name={icon} /></span>
                <div style={{ flex: 1 }}><p className="mc-t">{t}</p><p className="mc-s">{s}</p></div>
                <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
              </button>
            ))}
          </div>
          <p className="muted center" style={{ fontSize: 11, marginTop: 12, lineHeight: 1.5 }}>{tr('There is no way to add an adult here. A capable adult creates their own ABHA and can share records with you from their account.', 'यहाँ किसी वयस्क को जोड़ा नहीं जा सकता। सक्षम वयस्क अपना ABHA स्वयं बनाते हैं और अपने खाते से आपके साथ रिकॉर्ड साझा कर सकते हैं।')}</p>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

// ── Break-the-Glass emergency access (ABDM emergency consent ↔ SOS) ─────
// Fail-closed: OFF on every launch; enabling needs explicit confirmation +
// a clearly-labelled prototype re-auth. Scope and duration have one source.
const BTG_SCOPE = [
  { icon: 'droplet-fill', tone: 'red', label: 'Blood group' },
  { icon: 'exclamation-triangle-fill', tone: 'red', label: 'Allergies' },
  { icon: 'capsule', tone: 'purple', label: 'Current medications' },
  { icon: 'clipboard2-pulse-fill', tone: 'amber', label: 'Active conditions' },
];
const BTG_DURATIONS = [{ id: '24h', label: '24 hours' }, { id: '7d', label: '7 days' }, { id: 'custom', label: 'Custom expiry' }];
const BTG_TZ = (() => { try { return Intl.DateTimeFormat().resolvedOptions().timeZone; } catch (e) { return 'local time'; } })();
const btgStamp = (iso) => fmtStamp(new Date(iso));
// One source for every visible duration string.
function btgDur(id, iso) {
  if (id === 'custom' && iso && !isNaN(new Date(iso))) {
    const s = btgStamp(iso);
    return { chip: `until ${s}`, phrase: `until ${s}`, lasts: `ends at ${s}`, expires: `at ${s}`, log: `access until ${s}` };
  }
  const label = id === '7d' ? '7 days' : '24 hours';
  return { chip: `${label} each`, phrase: `for ${label}`, lasts: `lasts ${label}`, expires: `after ${label}`, log: `${label} per verified request` };
}

// Modal wrapper for the consent sheet: same visuals as BottomSheet, plus
// dialog semantics, a focus trap, and Escape/backdrop → the Cancel path.
function BtgConsentSheet({ title, sub, children, onCancel, suspend }) {
  const box = React.useRef(null);
  const susp = React.useRef(false);
  susp.current = !!suspend;
  const [entering, setEntering] = useAbxState(true);
  React.useEffect(() => { const t = setTimeout(() => setEntering(false), 480); return () => clearTimeout(t); }, []);
  React.useEffect(() => {
    const el = box.current;
    if (el) { const f = el.querySelector('button,[href],input,select,textarea,[tabindex]:not([tabindex="-1"])'); (f || el).focus(); }
    const onKey = (e) => {
      if (susp.current) return;
      if (e.key === 'Escape') { e.preventDefault(); onCancel(); return; }
      if (e.key !== 'Tab' || !box.current) return;
      const items = Array.from(box.current.querySelectorAll('button,[href],input,select,textarea,[tabindex]:not([tabindex="-1"])')).filter(n => !n.disabled && n.offsetParent !== null);
      if (!items.length) return;
      const first = items[0], last = items[items.length - 1];
      if (e.shiftKey && (document.activeElement === first || !box.current.contains(document.activeElement))) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    };
    document.addEventListener('keydown', onKey, true);
    return () => document.removeEventListener('keydown', onKey, true);
  }, []);
  const a = entering ? ' sheet-anim' : '';
  return (
    <React.Fragment>
      <div className={`sheet-scrim${a}`} onClick={() => { if (!susp.current) onCancel(); }} />
      <div className={`sheet${a}`} ref={box} role="dialog" aria-modal="true" aria-labelledby="btg-sheet-title" tabIndex={-1}>
        <div className="handle" />
        <h3 id="btg-sheet-title">{title}</h3>
        <p>{sub}</p>
        {children}
      </div>
    </React.Fragment>
  );
}

// Single-select duration group with truthful radio semantics.
function BtgDurations({ value, custom, onPick, refsOut }) {
  const refs = React.useRef([]);
  React.useEffect(() => { if (refsOut) refsOut.current = refs.current; });
  const move = (i, d) => { const n = (i + d + BTG_DURATIONS.length) % BTG_DURATIONS.length; refs.current[n] && refs.current[n].focus(); onPick(BTG_DURATIONS[n].id); };
  return (
    <React.Fragment>
      <div role="radiogroup" aria-label="How long each granted request lasts" style={{ display: 'flex', gap: 8, marginBottom: value === 'custom' && custom ? 8 : 14, flexWrap: 'wrap' }}>
        {BTG_DURATIONS.map((d, i) => (
          <button key={d.id} type="button" ref={el => refs.current[i] = el} role="radio" aria-checked={value === d.id}
            tabIndex={value === d.id ? 0 : -1} className={`m-chip btg-switch ${value === d.id ? 'active' : ''}`}
            onClick={() => onPick(d.id)}
            onKeyDown={e => { if (e.key === 'ArrowRight' || e.key === 'ArrowDown') { e.preventDefault(); move(i, 1); } else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') { e.preventDefault(); move(i, -1); } }}>{d.label}</button>
        ))}
      </div>
      {value === 'custom' && custom && (
        <p style={{ fontSize: 12.5, color: 'var(--fg-2)', margin: '0 2px 14px', lineHeight: 1.5 }}>Expires <strong style={{ color: 'var(--fg-1)' }}>{btgStamp(custom)}</strong> · {BTG_TZ}</p>
      )}
    </React.Fragment>
  );
}

// Compact modal for picking an exact expiry date + time.
function BtgCustomExpiry({ value, onApply, onCancel }) {
  const box = React.useRef(null);
  const init = value && !isNaN(new Date(value)) ? new Date(value) : null;
  const pad = (n) => String(n).padStart(2, '0');
  const [date, setDate] = useAbxState(init ? `${init.getFullYear()}-${pad(init.getMonth() + 1)}-${pad(init.getDate())}` : '');
  const [time, setTime] = useAbxState(init ? `${pad(init.getHours())}:${pad(init.getMinutes())}` : '');
  const [touched, setTouched] = useAbxState(false);
  React.useEffect(() => {
    const el = box.current;
    if (el) { const f = el.querySelector('input,button'); (f || el).focus(); }
    const onKey = (e) => {
      if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); onCancel(); return; }
      if (e.key !== 'Tab' || !box.current) return;
      const items = Array.from(box.current.querySelectorAll('input,button')).filter(n => !n.disabled);
      if (!items.length) return;
      const first = items[0], last = items[items.length - 1];
      if (e.shiftKey && (document.activeElement === first || !box.current.contains(document.activeElement))) { e.preventDefault(); last.focus(); }
      else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    };
    document.addEventListener('keydown', onKey, true);
    return () => document.removeEventListener('keydown', onKey, true);
  }, []);
  const when = date && time ? new Date(`${date}T${time}`) : null;
  const valid = !!when && !isNaN(when) && when.getTime() > Date.now();
  const msg = !date || !time ? 'Pick both a date and a time.' : (!when || isNaN(when)) ? 'That date and time isn’t valid.' : !valid ? 'Choose a time in the future.' : '';
  const today = new Date();
  const inputStyle = { width: '100%', boxSizing: 'border-box', padding: '10px 12px', borderRadius: 12, border: '1.5px solid var(--border-1)', background: 'var(--bg-1)', color: 'var(--fg-1)', fontSize: 14, fontFamily: 'var(--font-body)' };
  return (
    <React.Fragment>
      <div onClick={onCancel} style={{ position: 'absolute', inset: 0, background: 'rgba(0,0,0,.5)', zIndex: 78 }} />
      <div ref={box} role="dialog" aria-modal="true" aria-labelledby="btg-custom-title" tabIndex={-1}
        style={{ position: 'absolute', zIndex: 79, left: 16, right: 16, top: '50%', transform: 'translateY(-50%)', background: 'var(--bg-2, var(--bg-1))', border: '1px solid var(--border-1)', borderRadius: 20, padding: 18, boxShadow: '0 24px 60px rgba(0,0,0,.35)' }}>
        <h3 id="btg-custom-title" style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 17, margin: '0 0 4px', color: 'var(--fg-1)' }}>Set custom expiry</h3>
        <p className="muted" style={{ fontSize: 12.5, margin: '0 0 14px', lineHeight: 1.5 }}>Access ends at this exact moment. Times are in your device timezone, <strong style={{ color: 'var(--fg-1)' }}>{BTG_TZ}</strong>.</p>
        <div style={{ display: 'flex', gap: 10, marginBottom: 10 }}>
          <div style={{ flex: 1 }}>
            <label htmlFor="btg-date" style={{ display: 'block', fontSize: 12, fontWeight: 700, color: 'var(--fg-2)', marginBottom: 6 }}>Expiry date</label>
            <input id="btg-date" type="date" value={date} min={`${today.getFullYear()}-${pad(today.getMonth() + 1)}-${pad(today.getDate())}`}
              onChange={e => { setDate(e.target.value); setTouched(true); }} style={inputStyle} />
          </div>
          <div style={{ flex: 1 }}>
            <label htmlFor="btg-time" style={{ display: 'block', fontSize: 12, fontWeight: 700, color: 'var(--fg-2)', marginBottom: 6 }}>Expiry time</label>
            <input id="btg-time" type="time" value={time} onChange={e => { setTime(e.target.value); setTouched(true); }} style={inputStyle} />
          </div>
        </div>
        <p role={touched && msg ? 'alert' : undefined} style={{ fontSize: 12, margin: '0 0 14px', lineHeight: 1.45, color: msg ? 'var(--accent-text)' : 'var(--fg-muted)', fontWeight: msg ? 600 : 400 }}>
          {msg || `Ends ${btgStamp(when.toISOString())}`}
        </p>
        <div style={{ display: 'flex', gap: 8 }}>
          <MButton variant="secondary" block onClick={onCancel}>Cancel</MButton>
          <MButton variant="primary" block disabled={!valid} onClick={() => valid && onApply(when.toISOString())}
            style={valid ? undefined : { opacity: .55, pointerEvents: 'none' }}>Apply</MButton>
        </div>
      </div>
    </React.Fragment>
  );
}

function ScreenAbhaEmergency({ nav }) {
  const A = useAbha(); const { tr } = A;
  const [on, setOn] = useAbxState(false);
  const [sheet, setSheet] = useAbxState(false);
  const [dur, setDur] = useAbxState('24h');
  const [durIso, setDurIso] = useAbxState('');
  const [pending, setPending] = useAbxState('24h');
  const [pendingIso, setPendingIso] = useAbxState('');
  const [picker, setPicker] = useAbxState(false);
  const [err, setErr] = useAbxState('');
  const [log, setLog] = useAbxState([]);
  const swRef = React.useRef(null);
  const durRefs = React.useRef([]);
  const focusSwitch = () => { const t = setTimeout(() => swRef.current && swRef.current.focus(), 0); return t; };
  const D = btgDur(dur, durIso);
  const pendingValid = pending !== 'custom' || (!!pendingIso && new Date(pendingIso).getTime() > Date.now());
  const pickDur = (id) => {
    if (id === 'custom') { setPicker(true); return; }   // custom only applies after Apply
    setPending(id);
  };
  const applyCustom = (iso) => {
    setPendingIso(iso); setPending('custom'); setPicker(false);
    setTimeout(() => { const el = durRefs.current[2]; el && el.focus(); }, 0);
  };
  const cancelCustom = () => { setPicker(false); setTimeout(() => { const el = durRefs.current[2]; el && el.focus(); }, 0); };
  const now = () => new Date().toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' });
  const addLog = (what) => setLog(l => [{ what, when: now() }, ...l].slice(0, 5));
  const toggle = (next) => {
    if (next) { setErr(''); setPending(dur); setPendingIso(durIso); setPicker(false); setSheet(true); return; }   // never enables directly
    setOn(false); setSheet(false);
    addLog('Eligibility turned off — future emergency requests will be refused');
    nav.toast('Break-the-Glass turned off', 'shield-lock-fill');
  };
  const cancel = () => { setSheet(false); setPicker(false); setErr(''); focusSwitch(); };            // stays off, no event
  const confirm = () => {
    if (!pendingValid) { setErr('Set a valid future custom expiry before confirming.'); return; }
    if (navigator.onLine === false) { setErr('Device verification unavailable offline. Break-the-Glass stays off.'); return; }
    setDur(pending); setDurIso(pendingIso); setOn(true); setSheet(false); setErr(''); focusSwitch();
    addLog(`Eligibility turned on — ${btgDur(pending, pendingIso).log}`);
    nav.toast('Break-the-Glass eligibility on', 'shield-check');
  };
  return (
    <React.Fragment>
      <div style={{ background: 'linear-gradient(160deg, #ef4444, #b91c1c)', padding: '44px 20px 24px', color: '#fff', position: 'relative', overflow: 'hidden' }}>
        <div className="dotgrid" style={{ position: 'absolute', inset: 0, opacity: .18 }} />
        <MHeader variant="transparent" leading={<MBack light onClick={() => nav.pop()} />} title={tr('Emergency access', 'आपातकालीन पहुँच')} />
        <div style={{ position: 'relative', textAlign: 'center', marginTop: 6 }}>
          <span style={{ display: 'inline-flex', alignItems: 'center', gap: 6, padding: '4px 12px', borderRadius: 99, background: 'rgba(255,255,255,.18)', fontSize: 11, fontWeight: 700, letterSpacing: '.06em', textTransform: 'uppercase' }}><I name="exclamation-octagon-fill" /> Break the Glass</span>
          <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 22, letterSpacing: '-.02em', margin: '12px 0 4px', color: '#fff' }}>{tr('Care can’t wait in an emergency', 'आपात में इलाज रुकना नहीं चाहिए')}</h2>
          <p style={{ fontSize: 13, color: 'rgba(255,255,255,.9)', margin: 0, lineHeight: 1.45 }}>{on
            ? `A verified emergency requester can be granted read-only access to the four critical items below — ${D.phrase}.`
            : 'Off. No emergency requester can reach your records until you switch this on.'}</p>
        </div>
      </div>
      <div className="scroll">
        <div className="method-card" style={{ cursor: 'default', marginBottom: 12 }}>
          <span className={`ico ${on ? 'tone-red' : 'tone-gray'} mc-ico`}><I name="shield-lock-fill" /></span>
          <div style={{ flex: 1 }}>
            <p className="mc-t">{tr('Break-the-Glass', 'Break-the-Glass')}</p>
            <p className="mc-s">{on ? `Eligible for verified emergency requests · ${D.chip}` : 'Off — no emergency access possible'}</p>
          </div>
          <MSwitch innerRef={swRef} on={on} onChange={toggle} label="Break-the-Glass emergency access eligibility" />
        </div>
        <p className="muted" style={{ fontSize: 12, margin: '0 2px 16px', lineHeight: 1.5 }}>On makes you <strong>eligible</strong> only. Nothing is shared until a verified requester asks.</p>

        <SectionLabel>{tr('Exact scope of an emergency request', 'आपातकालीन अनुरोध का दायरा')}</SectionLabel>
        <div className="gl-metrics c4" style={{ marginBottom: 8 }}>
          {BTG_SCOPE.map(s => <div className="gl-metric ctr" key={s.label}><span className={`ico tone-${s.tone}`} style={{ width: 32, height: 32, borderRadius: 10, display: 'inline-flex', alignItems: 'center', justifyContent: 'center' }}><I name={s.icon} /></span><span className="lb">{({ 'Blood group': 'Blood', 'Current medications': 'Meds', 'Active conditions': 'Conditions' })[s.label] || s.label}</span></div>)}
        </div>
        <p className="muted" style={{ fontSize: 12, margin: '0 2px 16px', lineHeight: 1.5 }}>Read-only — no reports or prescriptions. Each request {D.lasts}.</p>

        <MBanner className="btg-warn" tone="warn" title={tr('Logged & time-boxed', 'लॉग व समय-सीमित')}>Every request is notified, logged and expires {D.expires}. Turning this off blocks new requests but can’t recall what was already seen.</MBanner>

        <div className="spacer-16" />
        <SectionLabel action={tr('History', 'इतिहास')} onAction={() => nav.push('abhaConsent', { tab: 'history' })}>{tr('On this device', 'इस डिवाइस पर')}</SectionLabel>
        {log.length ? (
          <MList>
            {log.map((l, i) => <MRow key={i} icon="shield-lock-fill" iconTone="gray" title={l.what} sub={`Settings change · ${l.when}`} chev={false} />)}
          </MList>
        ) : (
          <div className="card-soft"><p className="muted" style={{ margin: 0, fontSize: 12.5, lineHeight: 1.5 }}>No emergency access requested on this device yet.</p></div>
        )}
      </div>

      {sheet && (
        <BtgConsentSheet title="Turn on Break-the-Glass?"
          sub={<React.Fragment>For <strong style={{ color: 'var(--fg-1)' }}>Aarav Patel</strong>. This makes you eligible for emergency access — it does not share any records now.</React.Fragment>}
          onCancel={cancel} suspend={picker}>
          <p className="muted" style={{ fontSize: 12.5, margin: '0 0 12px', lineHeight: 1.55 }}>Records are released only when a verified emergency requester or facility asks for them. You’ll be notified each time, and every request is written to your consent history.</p>

          <SectionLabel>What a verified requester could read</SectionLabel>
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, marginBottom: 14 }}>
            {BTG_SCOPE.map(s => <span key={s.label} className={`hi-chip tone-${s.tone}`}><I name={s.icon} />{s.label}</span>)}
          </div>

          <SectionLabel>How long each granted request lasts</SectionLabel>
          <BtgDurations value={pending} custom={pendingIso} onPick={pickDur} refsOut={durRefs} />

          <MBanner className="btg-warn" tone="warn" title="Read-only, revocable, not retractable">Requesters can read — never edit. Turning Break-the-Glass off stops all future access immediately, but data already viewed or exported can’t be recalled.</MBanner>

          {err && <p role="alert" style={{ fontSize: 12.5, color: 'var(--accent-text)', fontWeight: 600, margin: '12px 2px 0', lineHeight: 1.45 }}><I name="exclamation-circle-fill" style={{ marginRight: 6 }} />{err}</p>}

          <div className="spacer-16" />
          <ProtoBox>
            <p className="muted" style={{ fontSize: 12, margin: '4px 0 10px', lineHeight: 1.5 }}>Real ABDM consent needs a device unlock and server verification. Neither happens here — this button stands in for both.</p>
            <MButton variant="primary" block icon="shield-check" onClick={confirm} disabled={!pendingValid} style={pendingValid ? undefined : { opacity: .55, pointerEvents: 'none' }}>Confirm &amp; simulate device unlock</MButton>
          </ProtoBox>
          <div className="spacer-12" />
          <MButton variant="secondary" block onClick={cancel}>Cancel — leave it off</MButton>
        </BtgConsentSheet>
      )}
      {sheet && picker && <BtgCustomExpiry value={pendingIso} onApply={applyCustom} onCancel={cancelCustom} />}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenAbhaDependents, ScreenAbhaEmergency });

// screens_care.jsx — help center (FAQ), support chat, shared access,
// and insurance claims.

const { useState, useEffect, useRef } = React;

// ── Help center ───────────────────────────────────────────────────────
function ScreenHelpCenter({ nav }) {
  const { FAQS } = window.DB;
  const [open, setOpen] = useState(null);
  const [q, setQ] = useState('');
  const query = q.trim().toLowerCase();
  const groups = query
    ? FAQS.map(g => ({ ...g, qs: g.qs.filter(([qq, aa]) => `${qq} ${aa}`.toLowerCase().includes(query)) })).filter(g => g.qs.length)
    : FAQS;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Help centre" />
      <div className="scroll">
        <MSearch placeholder="Search help topics" value={q} onChange={e => setQ(e.target.value)} />
        <div className="spacer-12" />
        {groups.map(g => (
          <div key={g.group} style={{ marginBottom: 14 }}>
            <div className="section-label"><h2 style={{ display: 'inline-flex', alignItems: 'center', gap: 7 }}><I name={g.icon} style={{ color: `var(--emd-${g.tone === 'red' ? 'sos' : g.tone === 'blue' ? 'info' : g.tone === 'purple' ? 'doctor' : 'success'}, var(--accent))`, fontSize: 13 }} />{g.group}</h2></div>
            {g.note && <p className="muted" style={{ fontSize: 11.5, lineHeight: 1.5, margin: '-2px 2px 8px' }}>{g.note}</p>}
            <div className="m-list">
              {g.qs.map(([qq, aa]) => {
                const k = g.group + qq;
                const on = open === k;
                return (
                  <div key={k}>
                    <button className="m-list-row" onClick={() => setOpen(on ? null : k)} aria-expanded={on}>
                      <div className="meta"><p className="t" style={{ whiteSpace: 'normal' }}>{qq}</p></div>
                      <I name={on ? 'chevron-up' : 'chevron-down'} className="bi chev" />
                    </button>
                    {on && <p style={{ fontSize: 13, color: 'var(--fg-2)', lineHeight: 1.55, margin: 0, padding: '0 16px 14px 16px' }}>{aa}</p>}
                  </div>
                );
              })}
            </div>
          </div>
        ))}
        {groups.length === 0 && <p className="muted center" style={{ padding: 24 }}>No help topics match “{q.trim()}”.</p>}

        <SectionLabel>Still stuck?</SectionLabel>
        <MList>
          <MRow leading={<Thiing src="assets/thiings-chat.png" size={38} />} title="Chat with EMD Care" sub="Typically replies in under a minute" onClick={() => nav.push('supportChat')} />
          <MRow leading={<Thiing src="assets/thiings-desktop-telephone.png" size={38} />} title="Request a call back" sub="EMD Care calls the number on your account" chev={false} onClick={() => nav.toast('Call back requested — we’ll ring you shortly', 'telephone-fill')} />
          <MRow icon="heart-pulse-fill" iconTone="teal" title="ABDM helpline · 14477" sub="Toll-free · ABHA number, address and KYC issues" chev={false} onClick={() => nav.toast('Calling the ABDM helpline 14477…', 'telephone-fill')} />
          <MRow icon="chat-left-dots-fill" iconTone="amber" title="Grievance Officer" sub="Formal complaints · answered within 15 days" onClick={() => nav.push('grievance')} />
          <MRow leading={<span className="ico tone-green" style={{ width: 38, height: 38, borderRadius: 12, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 17, flexShrink: 0 }}><I name="shield-lock-fill" /></span>} title="Security & compliance" sub="How your data is protected" onClick={() => nav.push('compliance')} />
        </MList>
      </div>
    </React.Fragment>
  );
}

// ── Support chat ──────────────────────────────────────────────────────
const CANNED = {
  'SOS & emergencies': 'For SOS: hold the big button 3 seconds to start a request attempt — help is not confirmed until a service acknowledges it, so call 112 if you need immediate help. Test alerts (SOS → Incident history → Run a test) never send an ambulance. Anything specific going on?',
  'Records & ABHA': 'Your clinical records live in ABHA and sync over ABDM with consent. To pull new ones: Vault → ABHA-linked records → refresh. What are you trying to find?',
  'Appointments & billing': 'Refunds land in 3–5 days after a cancellation. You can reschedule free until 2 hours before a slot from Appointments → Manage. Which booking is this about?',
  'Something else': 'No problem — tell me what\u2019s going on and I\u2019ll route you to the right specialist team.',
};

function ScreenSupportChat({ nav, params }) {
  const topic = params && params.topic;
  const [msgs, setMsgs] = useState(() => [
    { me: false, t: topic ? `Hi Aarav! I see you're reaching out about “${topic}”. How can I help?` : 'Hi Aarav! I\u2019m EMD Care. How can I help today?', time: 'now' },
  ]);
  const [chips, setChips] = useState(!topic);
  const [draft, setDraft] = useState('');
  const scRef = useRef(null);
  useEffect(() => { if (scRef.current) scRef.current.scrollTop = scRef.current.scrollHeight; }, [msgs]);
  const pick = (k) => {
    setChips(false);
    setMsgs(m => [...m, { me: true, t: k, time: 'now' }]);
    setTimeout(() => setMsgs(m => [...m, { me: false, t: CANNED[k], time: 'now' }]), 700);
  };
  const send = () => {
    if (!draft.trim()) return;
    setMsgs(m => [...m, { me: true, t: draft.trim(), time: 'now' }]);
    setDraft('');
    setTimeout(() => setMsgs(m => [...m, { me: false, t: 'Got it — I\u2019ve logged this for the care team. You\u2019ll hear back here within a few minutes. Anything else?', time: 'now' }]), 900);
  };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />}
        title={<span style={{ display: 'inline-flex', alignItems: 'center', gap: 8 }}><span className="ico tone-red" style={{ width: 28, height: 28, borderRadius: 9, fontSize: 13, display: 'inline-flex', alignItems: 'center', justifyContent: 'center' }}><I name="headset" /></span>EMD Care</span>}
        trailing={<MIconBtn icon="question-circle" onClick={() => nav.push('helpCenter')} />} />
      <div className="scroll chat-scroll" ref={scRef} style={{ background: 'var(--bg-2)' }}>
        <div className="chat-day">Support · online</div>
        {msgs.map((m, i) => (
          <div key={i} className={`bubble ${m.me ? 'me' : 'them'}`}>{m.t}<span className="time">{m.time}</span></div>
        ))}
        {chips && (
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', padding: '6px 4px' }}>
            {Object.keys(CANNED).map(k => <button key={k} className="hi-chip tap" onClick={() => pick(k)}>{k}</button>)}
          </div>
        )}
      </div>
      <div className="chat-bar">
        <MIconBtn icon="paperclip" onClick={() => nav.toast('Attach a screenshot or report', 'paperclip')} />
        <input placeholder="Describe the issue…" aria-label="Describe the issue" value={draft} onChange={e => setDraft(e.target.value)} onKeyDown={e => e.key === 'Enter' && send()} />
        <MIconBtn icon="send-fill" variant="solid" onClick={send} />
      </div>
    </React.Fragment>
  );
}

// ── Shared access ─────────────────────────────────────────────────────
// Two different models, never collapsed into one:
//   1. A direct product-level share — another adult (Aanya) shared a read-only
//      copy of her records with Aarav. Opens as a nested, scoped view.
//   2. An emergency nominee role — Aarav is named as nominee, which lets him
//      authorise a VERIFIED CARE PROVIDER when the patient cannot consent. The
//      provider is the data recipient, not Aarav: no record access for him.
// Aarav is always the app-wide patient; nothing here switches that.

// Single absolute source for every consent clock. Persisted, so the countdown
// never restarts on open and survives navigation / backgrounding / reload.
const SA_KEY = 'emd_emergency_consent_expires_at';
const saConsentEnds = () => {
  try { const v = localStorage.getItem(SA_KEY); const d = new Date(v); if (v && !isNaN(d)) return d; } catch (e) {}
  const d = new Date(Date.now() + (42 * 60 + 18) * 60000);
  try { localStorage.setItem(SA_KEY, d.toISOString()); } catch (e) {}
  return d;
};
const saStamp = (d) => fmtStamp(d);
// HH:MM:SS remaining from one absolute expiry, or null once it has expired.
// `now` is passed in so every surface formats the same tick.
const saLeft = (d, now) => {
  const ms = Math.max(0, d - (now || Date.now()));
  if (ms <= 0) return null;
  const s = Math.floor(ms / 1000);
  const p = (n) => String(n).padStart(2, '0');
  return `${p(Math.floor(s / 3600))}:${p(Math.floor(s / 60) % 60)}:${p(s % 60)}`;
};
// One second-resolution clock per mounted view. Ticks while mounted, re-reads
// Date.now() on resume/visibility so backgrounding can't stall it, and clears
// its interval on unmount (no duplicate timers).
function useSaTick() {
  const [now, setNow] = useState(() => Date.now());
  useEffect(() => {
    const sync = () => setNow(Date.now());
    const t = setInterval(sync, 1000);
    document.addEventListener('visibilitychange', sync);
    window.addEventListener('focus', sync);
    return () => { clearInterval(t); document.removeEventListener('visibilitychange', sync); window.removeEventListener('focus', sync); };
  }, []);
  return now;
}

const SA = {
  // 1 · direct share
  share: {
    name: 'Aanya Patel', first: 'Aanya', initials: 'AP', tone: 'red',
    status: 'Direct share · Read only',
    provenance: 'Shared by Aanya',
    scope: 'Health records and medication list',
    endsAt: new Date('2026-08-31T23:59:00'),
    since: 'Shared 12 Jun 2026',
    records: [
      ['Lipid profile', 'Maple Diagnostics · 12 Jun 2026'],
      ['Dental X-ray (OPG)', 'Smile Dental Care · 02 Jun 2026'],
      ['Complete blood count', 'Maple Diagnostics · 28 Mar 2026'],
      ['Discharge summary', 'Hilltop Hospital · 14 Jan 2026'],
    ],
    meds: [
      ['Cetirizine 10 mg', 'As needed · evening'],
      ['Vitamin D3 60,000 IU', 'Once weekly · Sunday'],
    ],
  },
  // 2 · nominee roles
  nominee: { name: 'Raj Patel', first: 'Raj', initials: 'RP', tone: 'blue', status: 'Nominee role · No active request', by: 'Named by Raj' },
  consent: {
    patient: 'Meera Patel', first: 'Meera', initials: 'MP', tone: 'green',
    authorisedBy: 'Authorised by Aarav as nominee on Meera’s behalf',
    recipient: 'Maple Hospital · Verified HIU',
    requester: 'Dr. Neha Sharma',
    purpose: 'Emergency care',
    scope: 'Allergies, current medications, conditions and emergency summary',
    range: '01 Jan 2024 – 01 Jun 2026',
    activated: new Date(Date.now() - 42 * 60000),
    audit: '3 accesses logged by the hospital',
  },
};

// Persistent on every nested screen of Aanya's share.
function SharedViewBanner({ nav }) {
  const s = SA.share;
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 10, padding: '9px 14px', background: 'var(--bg-3)', borderBottom: '1px solid var(--border-1)' }}>
      <I name="eye-fill" style={{ fontSize: 14, color: 'var(--fg-2)', flexShrink: 0 }} />
      <div style={{ flex: 1, minWidth: 0 }}>
        <p style={{ margin: 0, fontSize: 12.5, fontWeight: 700, color: 'var(--fg-1)', lineHeight: 1.25 }}>Viewing {s.first}'s shared records · Read only</p>
        <p style={{ margin: '2px 0 0', fontSize: 12, color: 'var(--fg-muted)', lineHeight: 1.35 }}>{s.scope} · until {saStamp(s.endsAt)}</p>
      </div>
      <button onClick={() => nav.tab('profile')} aria-label="Back to my own profile"
        style={{ flexShrink: 0, border: '1px solid var(--border-2)', background: 'var(--bg-1)', color: 'var(--fg-1)', borderRadius: 999, padding: '0 14px', fontSize: 13, fontWeight: 700, cursor: 'pointer', minHeight: 44, fontFamily: 'var(--font-body)' }}>
        Back to my profile
      </button>
    </div>
  );
}

function StaticRows({ rows }) {
  return (
    <div className="card-soft" style={{ padding: 0, marginBottom: 14, overflow: 'hidden' }}>
      {rows.map(([t, s], i) => (
        <div key={t} style={{ padding: '12px 14px', borderTop: i ? '1px solid var(--border-1)' : 0 }}>
          <p style={{ margin: 0, fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, color: 'var(--fg-1)' }}>{t}</p>
          <p style={{ margin: '2px 0 0', fontSize: 12.5, color: 'var(--fg-muted)' }}>{s}</p>
        </div>
      ))}
    </div>
  );
}

// Direct share detail — provenance, scope, exact expiry, and the single way in.
function ScreenFamilyMember({ nav }) {
  const s = SA.share;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={`Shared by ${s.first}`} />
      <SharedViewBanner nav={nav} />
      <div className="scroll">
        <div className="card-soft" style={{ display: 'flex', gap: 14, alignItems: 'center', marginBottom: 12 }}>
          <Avatar tone={s.tone} size={54} radius={17}>{s.initials}</Avatar>
          <div style={{ flex: 1, minWidth: 0 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 16, margin: 0, color: 'var(--fg-1)' }}>{s.name}</p>
            <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{s.status}</p>
          </div>
        </div>

        <SectionLabel>What {s.first} shared</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Scope</span><span className="v">{s.scope}</span></div>
          <div className="kv"><span className="k">Access</span><span className="v">Read only</span></div>
          <div className="kv"><span className="k">Expires</span><span className="v">{saStamp(s.endsAt)}</span></div>
          <div className="kv"><span className="k">Provenance</span><span className="v">{s.provenance}</span></div>
          <div className="kv"><span className="k">Started</span><span className="v">{s.since}</span></div>
        </div>

        <MBanner tone="info" title="You can only look">
          {s.first} manages her own account and can end this share any time. Nothing here can be changed.
        </MBanner>
        <div className="spacer-16" />
        <MButton variant="primary" block icon="folder2-open" onClick={() => nav.push('sharedRecords')}>View shared records</MButton>
      </div>
    </React.Fragment>
  );
}

// Nested read-only records — strictly the shared scope, no actions.
function ScreenSharedRecords({ nav }) {
  const s = SA.share;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={`${s.first}'s records`} />
      <SharedViewBanner nav={nav} />
      <div className="scroll">
        <SectionLabel>Health records</SectionLabel>
        <StaticRows rows={s.records} />
        <SectionLabel>Medication list</SectionLabel>
        <StaticRows rows={s.meds} />
        <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: 0, textWrap: 'pretty' }}>
          Read-only snapshot from {s.first}. Only “{s.scope.toLowerCase()}” is included.
        </p>
      </div>
    </React.Fragment>
  );
}

// Emergency authorisation audit view — about the consent artifact, never the
// patient's records. Aarav is the consent giver; the hospital is the recipient.
function ScreenEmergencyAuth({ nav }) {
  const now = useSaTick();
  const c = SA.consent;
  const ends = saConsentEnds();
  const left = saLeft(ends, now);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Authorisation details" />
      <div className="scroll">
        <div className="card-soft" style={{ display: 'flex', gap: 13, alignItems: 'center', marginBottom: 12 }}>
          <span className="ico tone-red" style={{ width: 46, height: 46, borderRadius: 14, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 19, flexShrink: 0 }}><I name="exclamation-octagon-fill" /></span>
          <div style={{ flex: 1, minWidth: 0 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15.5, margin: 0, color: 'var(--fg-1)' }}>{left ? 'Emergency consent active' : 'Emergency consent ended'}</p>
            <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{left ? `Ends in ${left} · ${saStamp(ends)}` : `Ended ${saStamp(ends)}`}</p>
          </div>
        </div>

        <SectionLabel>Who is involved</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Patient</span><span className="v">{c.patient}</span></div>
          <div className="kv"><span className="k">Consent given by</span><span className="v">Aarav Patel · nominee</span></div>
          <div className="kv"><span className="k">Recipient</span><span className="v">{c.recipient}</span></div>
          <div className="kv"><span className="k">Requested by</span><span className="v">{c.requester}</span></div>
        </div>

        <SectionLabel>What was approved</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Purpose</span><span className="v">{c.purpose}</span></div>
          <div className="kv"><span className="k">Scope</span><span className="v">{c.scope}</span></div>
          <div className="kv"><span className="k">Record range</span><span className="v">{c.range}</span></div>
          <div className="kv"><span className="k">Activated</span><span className="v">{saStamp(c.activated)}</span></div>
          <div className="kv"><span className="k">{left ? 'Ends' : 'Ended'}</span><span className="v">{saStamp(ends)}</span></div>
          <div className="kv"><span className="k">Audit</span><span className="v">{c.audit}</span></div>
        </div>

        <MBanner tone="warn" title="The hospital receives this data — you don't">
          As {c.first}'s nominee you authorised her treating facility. You get no access to her records, and this ends automatically.
        </MBanner>
      </div>
    </React.Fragment>
  );
}

// ── Insurance claims ──────────────────────────────────────────────────
function ScreenClaims({ nav }) {
  const { CLAIMS } = window.DB;
  const [openClaim, setOpenClaim] = useState(null);
  const [newOpen, setNewOpen] = useState(false);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Claims" trailing={<MIconBtn icon="plus-lg" onClick={() => setNewOpen(true)} ariaLabel="New claim" />} />
      <div className="scroll">
        {(() => {
          const amt = (c) => parseInt(String(c.amount).replace(/[^\d]/g, ''), 10) || 0;
          const col = { green: 'var(--gl-ok)', amber: 'var(--gl-warn)', red: 'var(--gl-bad)' };
          const total = CLAIMS.reduce((a, c) => a + amt(c), 0);
          return (
            <section className="gl-card" style={{ marginBottom: 14 }} aria-label="Claims this policy year">
              <div style={{ display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between', gap: 10 }}>
                <div><span className="gl-cap">Claimed · this year</span><div className="gl-num" style={{ fontSize: 28, marginTop: 4 }}>₹{total.toLocaleString('en-IN')}</div></div>
                <span className="gl-cap">Sample Health · NHCX</span>
              </div>
              <div style={{ margin: '12px 0 10px' }}><GSeg h={10} parts={CLAIMS.map(c => ({ v: Math.max(amt(c), total * .03), color: col[c.tone] || 'var(--fg-muted)' }))} label={CLAIMS.map(c => `${c.title}: ${c.amount}, ${c.status}`).join('; ')} /></div>
              <div className="gl-legend-row">
                {CLAIMS.map(c => <span key={c.id}><i style={{ background: col[c.tone] }} />{c.status}<b>{c.amount}</b></span>)}
              </div>
            </section>
          );
        })()}

        <div className="stack-10">
          {CLAIMS.map(c => (
            <button key={c.id} className="card-soft tap" style={{ width: '100%', textAlign: 'left', border: '1px solid var(--border-1)' }} onClick={() => setOpenClaim(c)}>
              <div>
                <MStatus tone={c.tone} dot={false}>{c.status}</MStatus>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: '8px 0 0', color: 'var(--fg-1)' }}>{c.title}</p>
                <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '3px 0 0' }}>{c.org} · {c.date} · {c.ref}</p>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginTop: 10, paddingTop: 10, borderTop: '1px solid var(--border-1)' }}>
                <span style={{ fontSize: 12, color: 'var(--fg-muted)' }}><I name="clock" style={{ fontSize: 11 }} /> {c.steps[c.steps.length - 1][0]}</span>
                <span style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 15, color: 'var(--fg-1)' }}>{c.amount}</span>
              </div>
            </button>
          ))}
        </div>

        <div className="spacer-16" />
        <MButton variant="secondary" block icon="plus-lg" onClick={() => setNewOpen(true)}>Start a new claim</MButton>
      </div>

      {openClaim && (
        <BottomSheet title={openClaim.title} sub={`${openClaim.org} · ${openClaim.ref} · ${openClaim.amount}`} onClose={() => setOpenClaim(null)}>
          <div className="timeline" style={{ marginBottom: 4 }}>
            {openClaim.steps.map(([what, when], i) => (
              <div key={i} className={`tl-item ${i < openClaim.steps.length - 1 ? 'green' : openClaim.tone === 'green' ? 'green' : ''}`} style={i === openClaim.steps.length - 1 ? { paddingBottom: 0 } : undefined}>
                <div className="when">{when}</div>
                <div className="what">{what}</div>
              </div>
            ))}
          </div>
          <p className="muted" style={{ fontSize: 11.5, margin: '12px 0 0', lineHeight: 1.5, display: 'flex', alignItems: 'flex-start', gap: 5 }}><I name="patch-check-fill" style={{ color: 'var(--emd-success)', marginTop: 2 }} />Exchanged with Sample Health over NHCX — the national claims rails.</p>
          {openClaim.tone === 'red' && (
            <React.Fragment>
              <div className="spacer-12" />
              <MButton variant="primary" block icon="upload" onClick={() => { setOpenClaim(null); nav.push('upload'); }}>Upload requested document</MButton>
            </React.Fragment>
          )}
        </BottomSheet>
      )}

      {newOpen && (
        <BottomSheet title="Start a new claim" sub="Pick how you paid — we prefill everything from your records." onClose={() => setNewOpen(false)}>
          <div className="stack-10">
            <button className="method-card" onClick={() => { setNewOpen(false); nav.toast('Pre-auth request started with Sample Health', 'send-check-fill'); }}>
              <span className="ico tone-green mc-ico"><I name="hospital-fill" /></span>
              <div style={{ flex: 1 }}><p className="mc-t">Cashless pre-authorisation</p><p className="mc-s">For planned admission at a network hospital</p></div>
              <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
            </button>
            <button className="method-card" onClick={() => { setNewOpen(false); nav.push('upload'); }}>
              <span className="ico tone-blue mc-ico"><I name="receipt" /></span>
              <div style={{ flex: 1 }}><p className="mc-t">Reimbursement</p><p className="mc-s">Upload bills you already paid</p></div>
              <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
            </button>
          </div>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenHelpCenter, ScreenSupportChat, ScreenFamilyMember, ScreenSharedRecords, ScreenEmergencyAuth, ScreenClaims, SA, saConsentEnds, saStamp, saLeft, useSaTick });

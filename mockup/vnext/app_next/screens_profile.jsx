// screens_profile.jsx — profile hub, account, family & care access, insurance,
// notification prefs, language, privacy, and the notifications/activity feed.

const { useState } = React;

// Small status pill shown on the right of a profile row that still needs attention.
function ProfilePill({ pct }) {
  if (pct >= 100) return null;
  const isSet = pct === 0;
  return (
    <span style={{
      fontSize: 12, fontWeight: 700, padding: '3px 9px', borderRadius: 99, flexShrink: 0, fontFamily: 'var(--font-body)',
      background: isSet ? 'color-mix(in oklab, var(--emd-success) 14%, transparent)' : 'color-mix(in oklab, var(--emd-warning) 16%, transparent)',
      color: isSet ? 'var(--success-fg)' : 'var(--warn-fg)',
    }}>{isSet ? 'Set up' : pct + '%'}</span>
  );
}

// Mask helpers — identifiers are hidden by default on the hub.
const maskPhone = (p) => p.slice(0, 4) + p.slice(4, -4).replace(/\d/g, '•') + p.slice(-4);
const maskEmail = (e) => e.slice(0, 2) + '•••@' + e.split('@')[1];

function ScreenProfile({ nav }) {
  const { USER } = window.DB;
  const A = useAbha();
  const P = usePatient();
  const p = P.active;
  const [showAbha, setShowAbha] = useState(false);
  const abhaId = window.DB.ABHA.identity;
  const abhaMasked = '••-••••-••••-' + abhaId.number.slice(-4);
  // Core profile components only — each with how much is filled in.
  const acct = [
    { id: 'personal',  thiing: 'assets/thiings-idcard.png',    tone: 'blue',   title: 'Personal info',          sub: null,        pct: 100, go: 'account' },
    { id: 'medical',   thiing: 'assets/thiings-capsule.png',   tone: 'purple', title: 'Medical ID',             sub: 'Blood, allergies, meds', pct: 75, go: 'medical' },
    { id: 'contacts',  thiing: 'assets/thiings-people.png',    tone: 'red',    title: 'Emergency contacts',     sub: '3 added',               pct: 100, go: 'contacts' },
    { id: 'insurance', thiing: 'assets/thiings-insurance.png', tone: 'amber',  title: 'Insurance',              sub: 'Sample Health',                  pct: 100, go: 'insurance' },
    { id: 'pcp',       thiing: 'assets/thiings-doctor.png',    tone: 'green',  title: 'Primary care provider',  sub: 'Add your main doctor',  pct: 0,   go: 'pcpPicker' },
  ];
  const overall = Math.round(acct.reduce((a, b) => a + b.pct, 0) / acct.length);
  const todo = acct.filter(a => a.pct < 100).length;
  const firstTodo = acct.find(a => a.pct < 100);
  const overallColor = overall >= 100 ? 'var(--emd-success)' : overall >= 60 ? 'var(--emd-warning)' : 'var(--accent)';
  return (
    <React.Fragment>
      <MLargeHead title="You" trailing={<MIconBtn icon="gear" thiing="assets/thiings-settings.png" onClick={() => nav.push('privacy')} />} />
      <div className="scroll lh">
        <PatientChip nav={nav} style={{ marginBottom: 14 }} />
        {!P.isSelf ? (
          <React.Fragment>
            <div className="card-soft" style={{ display: 'flex', gap: 13, alignItems: 'center', marginBottom: 12 }}>
              <Avatar tone={p.tone} size={48} radius={16}>{p.initials}</Avatar>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15.5, margin: 0, color: 'var(--fg-1)' }}>{p.name}</p>
                <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{p.rel}{p.age ? ' · ' + p.age : ''} · guardian access</p>
              </div>
            </div>
            <PatientUnavailable title={`${p.first}'s profile isn't editable in this demo`} icon="person-vcard"
              action={`Open ${p.first}'s vault`} onAction={() => nav.push('familyMember', { n: p.name, r: `${p.rel}${p.age ? ' · ' + p.age : ''}`, tone: p.tone, i: p.initials, score: p.score })}>
              Personal info, medical ID, contacts and insurance are only filled in for your own account here. The preferences below apply to the whole account.
            </PatientUnavailable>
            <div className="spacer-16" />
            <MList style={{ marginBottom: 16 }}>
              <MRow leading={<Thiing src="assets/thiings-people.png" size={38} />} title="Shared access" sub="Direct shares and emergency authorisations" onClick={() => nav.push('family')} />
            </MList>
          </React.Fragment>
        ) : <React.Fragment>
        <button className="gl-card gl-idcard" onClick={() => nav.push(todo > 0 ? firstTodo.go : 'account')} aria-label={`${USER.name}. Profile ${overall}% complete${todo ? ', next: ' + firstTodo.title : ''}`}>
          <GRing value={overall} max={100} color={overallColor} size={60} stroke={4}><Avatar tone={USER.tone} size={46} radius={23}>{USER.initials}</Avatar></GRing>
          <span style={{ flex: 1, minWidth: 0 }}>
            <span className="nm">{USER.name}</span>
            <span className="ph">{maskPhone(USER.phone)}</span>
            {todo > 0 && <span className="nx"><b>{overall}%</b> · next: {firstTodo.title}</span>}
          </span>
          <I name="chevron-right" style={{ color: 'var(--fg-muted)', flexShrink: 0 }} aria-hidden="true" />
        </button>
        <div className="gl-gap" />

        {A.linked ? (
          <div className="m-card pr-abha" role="group" aria-label="ABHA health account">
            <button className="pr-abha-open" onClick={() => nav.push('abhaHub')} aria-label="Open ABHA">
              <AbhaMark size={24} />
              <span className="meta">
                <span className="t">ABHA <MStatus tone="green" dot={false} style={{ fontSize: 11, padding: '2px 8px' }}>Verified</MStatus></span>
                <span className="s">{showAbha ? abhaId.number : abhaMasked}</span>
              </span>
              <I name="chevron-right" className="bi chev" />
            </button>
            <button className="pr-abha-eye" aria-pressed={showAbha} aria-label={showAbha ? 'Hide ABHA number' : 'Reveal ABHA number'} onClick={() => setShowAbha(s => !s)}>{showAbha ? 'Hide' : 'Reveal'}</button>
          </div>
        ) : (
          <button className="method-card" style={{ borderColor: 'var(--action)', marginBottom: 14 }} onClick={() => nav.push('abhaHub')}>
            <span className="ico tone-teal mc-ico"><I name="patch-check-fill" /></span>
            <div style={{ flex: 1 }}><p className="mc-t">Link your ABHA</p><p className="mc-s">Ayushman Bharat Health Account</p></div>
            <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
          </button>
        )}

        <SectionLabel>Profile</SectionLabel>
        <div className="gl-cats" style={{ marginBottom: 14 }}>
          {[...acct, { id: 'shared', thiing: 'assets/thiings-people.png', title: 'Shared access', pct: 100, go: 'family', short: 'Shared' }].map(a => {
            const short = a.short || { personal: 'Personal', medical: 'Medical ID', contacts: 'Contacts', insurance: 'Insurance', pcp: 'Doctor' }[a.id] || a.title;
            return (
              <button key={a.id} type="button" className="gl-cat" onClick={() => nav.push(a.go)} aria-label={`${a.title}${a.pct >= 100 ? '' : a.pct === 0 ? ', not set up' : ', ' + a.pct + '% complete'}`}>
                <span className="top"><img src={a.thiing} alt="" />
                  {a.pct >= 100 ? <I name="check-circle-fill" style={{ color: 'var(--gl-ok)', fontSize: 15 }} aria-hidden="true" />
                    : <span className="pill">{a.pct === 0 ? 'Add' : a.pct + '%'}</span>}
                </span>
                <span className="lbl">{short}</span>
              </button>
            );
          })}
        </div>
        </React.Fragment>}

        <SectionLabel>Settings</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow leading={<Thiing src="assets/thiings-key.png" size={38} />} title="Privacy & data" sub="Lock, access log, export, your rights" onClick={() => nav.push('privacy')} />
          <MRow leading={<Thiing src="assets/thiings-bell.png" size={38} />} title="Notifications" onClick={() => nav.push('notifPrefs')} />
          <MRow leading={<Thiing src="assets/thiings-translate.png" size={38} />} title="Language" trailing="English" onClick={() => nav.push('language')} />
          <MRow leading={<Thiing src={nav.theme === 'dark' ? 'assets/thiings-moon.png' : 'assets/thiings-sun.png'} size={38} />} title="Appearance"
            chev={false} right={<MSwitch label="Dark mode" on={nav.theme === 'dark'} onChange={(v) => nav.setTheme(v ? 'dark' : 'light')} />} />
          <MRow leading={<Thiing src="assets/thiings-info.png" size={38} />} title="Help & support" onClick={() => nav.push('helpCenter')} />
          <MRow leading={<Thiing src="assets/thiings-door.png" size={38} />} title="Sign out" chev={false} onClick={() => { P.resetToSelf(); nav.reset('splash'); }} />
        </MList>
        <button onClick={() => nav.push('compliance')} style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 6, width: '100%', minHeight: 44, border: 0, background: 'transparent', cursor: 'pointer', marginTop: 12, padding: 0 }}>
          <I name="shield-fill-check" style={{ color: 'var(--emd-success)', fontSize: 12 }} />
          <span style={{ fontSize: 12, fontWeight: 700, color: 'var(--fg-2)', fontFamily: 'var(--font-body)' }}>Security &amp; compliance · ABDM · DPDP</span>
          <I name="chevron-right" style={{ color: 'var(--fg-muted)', fontSize: 11 }} aria-hidden="true" />
        </button>
        <p className="muted center" style={{ fontSize: 12, marginTop: 2 }}>EaseMyDisease · v3.0 · Made with care</p>
      </div>
    </React.Fragment>
  );
}

function ScreenAccount({ nav }) {
  const { USER } = window.DB;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Personal info" trailing={<button className="m-btn ghost" onClick={() => { nav.pop(); nav.toast('Profile saved', 'check-circle-fill'); }}>Save</button>} />
      <div className="scroll">
        <div style={{ textAlign: 'center', marginBottom: 18 }}>
          <div style={{ position: 'relative', display: 'inline-block' }}>
            <Avatar tone={USER.tone} size={80} radius={26} style={{ margin: '0 auto' }}>{USER.initials}</Avatar>
            <span style={{ position: 'absolute', right: -2, bottom: -2, width: 28, height: 28, borderRadius: '50%', background: 'var(--action)', color: '#fff', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 13, border: '3px solid var(--bg-2)' }}><I name="camera-fill" /></span>
          </div>
        </div>
        <div className="stack-12">
          <MField label="Full name" defaultValue={USER.name} autoComplete="name" />
          <MField label="Phone number" defaultValue={USER.phone} type="tel" autoComplete="tel" />
          <MField label="Email" defaultValue={USER.email} type="email" autoComplete="email" />
          <div style={{ display: 'flex', gap: 10 }}>
            <div style={{ flex: 1 }}><MField label="Date of birth" defaultValue={USER.dob} autoComplete="bday" /></div>
            <div style={{ width: 110 }}><MField label="Sex" defaultValue={USER.sex} autoComplete="sex" /></div>
          </div>
          <MField label="Address" defaultValue={USER.address} multiline rows={3} autoComplete="street-address" />
        </div>
      </div>
    </React.Fragment>
  );
}

// Shared access — inbound only. Two distinct models: records others shared with
// Aarav (read-only), and emergency nominee roles, where the data recipient is a
// verified care provider — never Aarav. No invite / request / switch controls.
function ScreenFamily({ nav }) {
  const now = window.useSaTick();
  const SA = window.SA;
  const s = SA.share, nom = SA.nominee, c = SA.consent;
  const ends = window.saConsentEnds();
  const left = window.saLeft(ends, now);
  const [info, setInfo] = useState(false);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Shared access" />
      <div className="scroll">
        <MBanner tone="info" className="sa-intro" title="Shared access">Records shared with you, and emergency access you authorised.</MBanner>

        <div className="spacer-16" />
        <SectionLabel>Records shared with you</SectionLabel>
        <div className="card-soft" style={{ border: '1px solid var(--border-1)' }}>
          <div style={{ display: 'flex', gap: 13, alignItems: 'center' }}>
            <Avatar tone={s.tone} size={44} radius={14}>{s.initials}</Avatar>
            <div style={{ flex: 1, minWidth: 0 }}>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{s.name}</p>
              <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{s.status}</p>
            </div>
          </div>
          <div style={{ marginTop: 10, paddingTop: 10, borderTop: '1px solid var(--border-1)' }}>
            <div className="kv"><span className="k">Scope</span><span className="v">{s.scope}</span></div>
            <div className="kv"><span className="k">Expires</span><span className="v">{window.saStamp(s.endsAt)}</span></div>
            <div className="kv"><span className="k">Provenance</span><span className="v">{s.provenance}</span></div>
          </div>
          <div style={{ marginTop: 12 }}>
            <MButton variant="secondary" block icon="folder2-open" onClick={() => nav.push('familyMember')}>View shared records</MButton>
          </div>
        </div>

        <div className="spacer-16" />
        <SectionLabel>Emergency nominee roles</SectionLabel>
        <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '0 0 10px', textWrap: 'pretty' }}>A nominee can authorise a verified provider in an emergency. It gives no access to records.</p>

        <div className="stack-10">
          {/* Inactive nominee role — locked, zero clinical disclosure */}
          <div className="card-soft" style={{ border: '1px solid var(--border-1)', background: 'var(--bg-3)' }}>
            <div style={{ display: 'flex', gap: 13, alignItems: 'center' }}>
              <Avatar tone={nom.tone} size={44} radius={14}>{nom.initials}</Avatar>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{nom.name}</p>
                <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{nom.status}</p>
              </div>
              <I name="lock-fill" style={{ color: 'var(--fg-muted)', fontSize: 15 }} aria-hidden="true" />
            </div>
            <div style={{ marginTop: 10, paddingTop: 10, borderTop: '1px solid var(--border-1)' }}>
              <div className="kv"><span className="k">Role</span><span className="v">{nom.by}</span></div>
              <div className="kv"><span className="k">Your access</span><span className="v"><I name="lock-fill" style={{ fontSize: 11, marginRight: 5 }} aria-hidden="true" />No record access</span></div>
            </div>
            <div style={{ marginTop: 12 }}>
              <MButton variant="secondary" block icon="info-circle" onClick={() => setInfo(true)}>What this means</MButton>
            </div>
          </div>

          {/* Active provider authorisation — the artifact, not record access */}
          <div className="card-soft" style={{ border: '1px solid var(--border-1)' }}>
            <div style={{ display: 'flex', gap: 13, alignItems: 'center' }}>
              <Avatar tone={c.tone} size={44} radius={14}>{c.initials}</Avatar>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{c.patient}</p>
                <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{left ? 'Emergency consent active' : 'Emergency consent ended'}</p>
                {left && <MStatus tone="red" style={{ marginTop: 7 }}><span className="tnum">{`Ends in ${left}`}</span></MStatus>}
              </div>
            </div>
            <div style={{ marginTop: 10, paddingTop: 10, borderTop: '1px solid var(--border-1)' }}>
              <div className="kv"><span className="k">Authorised</span><span className="v">{c.authorisedBy}</span></div>
              <div className="kv"><span className="k">Recipient</span><span className="v">{c.recipient}</span></div>
              <div className="kv"><span className="k">Requester</span><span className="v">{c.requester}</span></div>
              <div className="kv"><span className="k">Purpose</span><span className="v">{c.purpose}</span></div>
              <div className="kv"><span className="k">Scope</span><span className="v">{c.scope}</span></div>
              <div className="kv"><span className="k">{left ? 'Ends' : 'Ended'}</span><span className="v">{window.saStamp(ends)}</span></div>
              <div className="kv"><span className="k">Your access</span><span className="v"><I name="lock-fill" style={{ fontSize: 11, marginRight: 5 }} aria-hidden="true" />No record access</span></div>
            </div>
            <div style={{ marginTop: 12 }}>
              {left
                ? <MButton variant="secondary" block icon="shield-check" onClick={() => nav.push('emergencyAuth')}>View authorisation details</MButton>
                : <p style={{ margin: 0, fontSize: 12, color: 'var(--fg-muted)', textWrap: 'pretty' }}>This authorisation has ended. {c.first}'s records were never available to you and stay inaccessible.</p>}
            </div>
          </div>
        </div>

        <div className="spacer-16" />
        <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: 0, textWrap: 'pretty' }}>Shares are view-only. Nominee roles never show records. Access can’t be requested or extended here.</p>
      </div>

      {info && (
        <BottomSheet title="Being a nominee" sub="Three separate roles, never the same one." onClose={() => setInfo(false)}>
          <div className="card-soft" style={{ marginBottom: 12 }}>
            <div className="kv"><span className="k">Patient</span><span className="v">Owns the records</span></div>
            <div className="kv"><span className="k">Nominee (you)</span><span className="v">Can authorise on their behalf</span></div>
            <div className="kv"><span className="k">Recipient</span><span className="v">A verified care provider</span></div>
          </div>
          <p style={{ fontSize: 13, color: 'var(--fg-2)', margin: 0, textWrap: 'pretty' }}>If {nom.first} is ever unable to consent during a serious medical emergency, you can authorise his treating facility to see the records it needs. The facility receives the data — you never do, and nothing is unlocked for you here.</p>
          <div className="spacer-12" />
          <MButton variant="secondary" block onClick={() => setInfo(false)}>Got it</MButton>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

function ScreenInsurance({ nav }) {
  const { insurance: ins } = window.DB.USER;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Insurance" trailing={<MIconBtn icon="receipt" onClick={() => nav.push('claims')} ariaLabel="Claims" />} />
      <div className="scroll">
        {/* insurance card */}
        <div className="band-blue band-glow" style={{ borderRadius: 20, padding: 20, position: 'relative', overflow: 'hidden', minHeight: 180, display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
          <div className="dotgrid" style={{ position: 'absolute', inset: 0, opacity: .25 }} />
          <div style={{ position: 'relative', display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
            <div>
              <p style={{ fontSize: 11, textTransform: 'uppercase', letterSpacing: '.1em', opacity: .85, margin: 0 }}>{ins.carrier}</p>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 20, margin: '2px 0 0' }}>{ins.plan}</p>
            </div>
            <I name="shield-fill-check" style={{ fontSize: 26 }} />
          </div>
          <div style={{ position: 'relative' }}>
            <p style={{ fontFamily: 'var(--font-mono)', fontSize: 16, letterSpacing: '.12em', margin: 0 }}>{ins.member}</p>
            <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: 8, fontSize: 11.5, opacity: .9 }}>
              <span>MEMBER · {window.DB.USER.name.toUpperCase()}</span><span>GRP {ins.group}</span>
            </div>
          </div>
        </div>

        <div className="gl-gap" />
        <section className="gl-card" aria-label="Cover left this year" style={{ display: 'flex', alignItems: 'center', gap: 14, marginBottom: 16 }}>
          <GArc value={76} min={0} max={100} color="var(--gl-move)" size={112} label="₹3.8 lakh of ₹5 lakh cover left, 76 percent">
            <span className="gl-num" style={{ fontSize: 22 }}>₹3.8L</span><span className="u">of ₹5L left</span>
          </GArc>
          <div style={{ flex: 1, minWidth: 0 }} className="gl-kv">
            <div><span className="gl-cap">Used</span><span className="gl-num">₹1.2L</span></div>
            <div><span className="gl-cap">Claims</span><span className="gl-num">3<small>· 1 action</small></span></div>
            <div><span className="gl-cap">Renews</span><span className="gl-num" style={{ fontSize: 16 }}>Mar 2027</span></div>
          </div>
        </section>
        <SectionLabel>Coverage</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow icon="hospital-fill" iconTone="blue" title="Network" sub="Cashless: Lakeside · Hilltop · Maple" chev={false} />
          <MRow icon="capsule" iconTone="purple" title="Rx coverage" sub="Tier 1–3 covered" chev={false} />
        </MList>
        <SectionLabel>Claims</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow icon="receipt" iconTone="green" title="Track claims" sub="₹1,89,450 claimed · 1 needs action" trailing="3" onClick={() => nav.push('claims')} />
        </MList>
        <MButton variant="secondary" block icon="download" onClick={() => nav.toast('Insurance card saved', 'download')}>Download card</MButton>
      </div>
    </React.Fragment>
  );
}

function ScreenNotifPrefs({ nav }) {
  const [s, setS] = useState({ sos: true, appt: true, rx: true, results: true, family: false, tips: true, marketing: false });
  const groups = [
    ['Critical', [['sos', 'Emergency & SOS', 'Always on for safety'], ['results', 'New lab results']]],
    ['Care', [['appt', 'Appointment reminders'], ['rx', 'Medication reminders'], ['family', 'Shared record activity']]],
    ['Other', [['tips', 'Health tips'], ['marketing', 'Product news']]],
  ];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Notifications" />
      <div className="scroll">
        {groups.map(([g, rows]) => (
          <div key={g} style={{ marginBottom: 16 }}>
            <SectionLabel>{g}</SectionLabel>
            <div className="card-soft">
              {rows.map(([key, label, sub]) => (
                <div className="kv" key={key} style={{ alignItems: 'center' }}>
                  <div><div className="v" style={{ fontSize: 14 }}>{label}</div>{sub && <div className="k" style={{ fontSize: 12 }}>{sub}</div>}</div>
                  <MSwitch label={label} on={key === 'sos' ? true : s[key]} onChange={(v) => key !== 'sos' && setS({ ...s, [key]: v })} />
                </div>
              ))}
            </div>
          </div>
        ))}
      </div>
    </React.Fragment>
  );
}

function ScreenLanguage({ nav }) {
  const [lang, setLang] = useState('en');
  // [code, script sample, native name, English name]
  const langs = [['en', 'A', 'English', 'English'], ['hi', 'अ', 'हिन्दी', 'Hindi'], ['bn', 'অ', 'বাংলা', 'Bengali'], ['mr', 'म', 'मराठी', 'Marathi'], ['te', 'అ', 'తెలుగు', 'Telugu'], ['ta', 'அ', 'தமிழ்', 'Tamil'], ['gu', 'અ', 'ગુજરાતી', 'Gujarati'], ['kn', 'ಅ', 'ಕನ್ನಡ', 'Kannada'], ['ml', 'അ', 'മലയാളം', 'Malayalam'], ['pa', 'ਅ', 'ਪੰਜਾਬੀ', 'Punjabi'], ['or', 'ଅ', 'ଓଡ଼ିଆ', 'Odia'], ['ur', 'ع', 'اردو', 'Urdu']];
  const other = [['es', 'Ñ', 'Español', 'Spanish']];
  const row = ([k, glyph, native, en]) => (
    <button key={k} type="button" role="radio" aria-checked={lang === k} className="m-list-row" onClick={() => { setLang(k); nav.toast(`Language: ${en}`, 'translate'); }}>
      <span className="lang-tile" aria-hidden="true" lang={k}>{glyph}</span>
      <div className="meta"><p className="t" lang={k}>{native}</p>{native !== en && <p className="s">{en}</p>}</div>
      {lang === k
        ? <span style={{ color: 'var(--action)', fontSize: 20 }} aria-hidden="true"><I name="check-circle-fill" /></span>
        : <span aria-hidden="true" style={{ width: 20, height: 20, borderRadius: '50%', border: '2px solid var(--border-2)' }} />}
    </button>
  );
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Language" />
      <div className="scroll">
        <SectionLabel>Indian languages</SectionLabel>
        <div role="radiogroup" aria-label="App language">
          <MList style={{ marginBottom: 16 }}>{langs.map(row)}</MList>
          <SectionLabel>Other</SectionLabel>
          <MList>{other.map(row)}</MList>
        </div>
        <p className="muted" style={{ fontSize: 12.5, marginTop: 14, lineHeight: 1.5 }}>Consent requests and notices follow this language. Live translation works in consults.</p>
      </div>
    </React.Fragment>
  );
}

function ScreenPrivacy({ nav }) {
  const [s, setS] = useState({ bio: true, anon: false, location: true, analytics: false });
  const [sheet, setSheet] = useState(null); // 'revoke' | 'signout' | 'erase'
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Privacy & data" />
      <div className="scroll">
        <MBanner tone="success" title="Encrypted on device and in transit">Scan, sync, share and export run on our servers — for that task only.</MBanner>
        <div className="spacer-16" />
        <SectionLabel>Security</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 16 }}>
          <div className="kv" style={{ alignItems: 'center' }}><div><div className="v" style={{ fontSize: 14 }}>Face ID / biometric lock</div><div className="k" style={{ fontSize: 12 }}>Require to open vault</div></div><MSwitch label="Face ID / biometric lock" on={s.bio} onChange={v => setS({ ...s, bio: v })} /></div>
          <div className="kv" style={{ alignItems: 'center' }}><div><div className="v" style={{ fontSize: 14 }}>Share location in SOS</div><div className="k" id="pv-loc-note" style={{ fontSize: 12 }}>Sent only during an active SOS</div></div><MSwitch label="Share location in SOS" describedBy="pv-loc-note" on={s.location} onChange={v => setS({ ...s, location: v })} /></div>
          <div className="kv" style={{ alignItems: 'center' }}><div><div className="v" style={{ fontSize: 14 }}>Anonymous research</div><div className="k" style={{ fontSize: 12 }}>Off unless you opt in</div></div><MSwitch label="Anonymous research" describedBy="pv-anon-note" on={s.anon} onChange={v => setS({ ...s, anon: v })} /></div>
          <p className="k" id="pv-anon-note" style={{ fontSize: 12, lineHeight: 1.55, margin: '2px 0 6px' }}>De-identified trends only — never your name, contacts or documents. Kept up to 24 months; deleted within 30 days of switching off.</p>
          <div className="kv" style={{ alignItems: 'center' }}><div><div className="v" style={{ fontSize: 14 }}>Usage analytics</div><div className="k" style={{ fontSize: 12 }}>Off unless you opt in · no health data</div></div><MSwitch label="Usage analytics" on={s.analytics} onChange={v => setS({ ...s, analytics: v })} /></div>
        </div>

        <SectionLabel>Your data</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow icon="person-check-fill" iconTone="purple" title="Your data rights" sub="See, correct, erase, nominate, complain" onClick={() => nav.push('dataRights')} />
          <MRow leading={<Thiing src="assets/thiings-file-cabinet.png" size={38} />} title="Access log" sub="Who viewed your records" onClick={() => nav.push('accessLog')} />
          <MRow leading={<Thiing src="assets/thiings-pdf.png" size={38} />} title="Export all data" sub="FHIR R4 + PDF" onClick={() => nav.toast('Preparing export — we’ll notify you when it’s ready', 'box-arrow-down')} />
          <MRow leading={<Thiing src="assets/thiings-key.png" size={38} />} title="Revoke all shared access" sub="Every share and ABHA consent" onClick={() => setSheet('revoke')} />
          <MRow icon="shield-lock-fill" iconTone="green" title="Security & compliance" onClick={() => nav.push('compliance')} />
        </MList>
        <MButton variant="secondary" block icon="box-arrow-right" onClick={() => setSheet('signout')}>Sign out from all devices</MButton>
        <div className="spacer-12" />
        <MButton variant="secondary" block icon="trash3" onClick={() => setSheet('erase')} style={{ color: 'var(--accent-text)', boxShadow: 'inset 0 0 0 1.5px var(--accent)' }}>Delete account</MButton>
      </div>

      {sheet === 'revoke' && (
        <ConfirmSheet title="Revoke all shared access?" sub="Every share and ABHA consent ends now." confirmLabel="Revoke all" icon="shield-slash-fill"
          onClose={() => setSheet(null)} onConfirm={() => { setSheet(null); nav.toast('All shares and consents revoked', 'shield-slash-fill', { label: 'Receipt', go: ['accessLog', {}] }); }}>
          <MBanner tone="warn">Can’t recall what was already viewed or saved. Upcoming consults may need a new share.</MBanner>
          <div className="spacer-12" />
        </ConfirmSheet>
      )}
      {sheet === 'signout' && (
        <ConfirmSheet title="Sign out from all devices?" sub="This phone stays signed in." confirmLabel="Sign out others" icon="box-arrow-right"
          onClose={() => setSheet(null)} onConfirm={() => { setSheet(null); nav.toast('Signed out of all other devices', 'box-arrow-right'); }} />
      )}
      {sheet === 'erase' && <DeleteAccountSheet nav={nav} onClose={() => setSheet(null)} />}
    </React.Fragment>
  );
}

function ScreenNotifications({ nav }) {
  const [items, setItems] = useState(window.DB.NOTIFS);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Notifications"
        trailing={<MIconBtn icon="check2-all" ariaLabel="Mark all as read" onClick={() => { setItems(items.map(i => ({ ...i, unread: false }))); nav.toast('All notifications marked read', 'check2-all'); }} />} />
      <div className="scroll">
        <MList>
          {items.map(n => (
            <button key={n.id} className={`m-list-row${n.unread ? ' unread' : ''}`} aria-label={`${n.unread ? 'Unread: ' : ''}${n.title}`} style={{ background: n.unread ? 'var(--action-soft)' : 'transparent' }}
              onClick={() => { setItems(items.map(i => i.id === n.id ? { ...i, unread: false } : i)); if (n.go) nav.push(...n.go); }}>
              <span className={`ico tone-${n.tone}`}><I name={n.icon} /></span>
              <div className="meta">
                <p className="t">{n.title}</p>
                <p className="s">{n.sub}</p>
                <p className="s" style={{ fontSize: 11, marginTop: 3 }}>{n.when}</p>
              </div>
              {n.unread && <span style={{ width: 9, height: 9, borderRadius: '50%', background: 'var(--action)', flexShrink: 0 }} />}
            </button>
          ))}
        </MList>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenProfile, ScreenAccount, ScreenFamily, ScreenInsurance, ScreenNotifPrefs, ScreenLanguage, ScreenPrivacy, ScreenNotifications });

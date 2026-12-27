// screens_profile.jsx — profile hub, account, family & care access, insurance,
// notification prefs, language, privacy, and the notifications/activity feed.

const { useState } = React;

// Mask helpers — identifiers are hidden by default on the hub.
const maskPhone = (p) => p.slice(0, 4) + p.slice(4, -4).replace(/\d/g, '•') + p.slice(-4);
const maskEmail = (e) => e.slice(0, 2) + '•••@' + e.split('@')[1];

function ScreenProfile({ nav }) {
  const { USER, CONTACTS } = window.DB, A = useAbha(), P = usePatient(), dark = nav.theme === 'dark';
  const go = (key) => () => nav.push(key);
  return (
    <>
      <MLargeHead title="You" />
      <div className="scroll">
        <button type="button" className="open" onClick={go('account')} aria-label={`${USER.name}. Edit your details`}><Who initials={USER.initials} name={USER.name} sub={maskPhone(USER.phone)} /></button>
        <div className="gap" />
        <Slab>
          <MRow icon="person-vcard" title="Medical ID" sub="A few details missing" onClick={go('medical')} />
          <MRow icon="link-45deg" title="ABHA" sub={A.linked ? `Ends in ${A.identity.number.slice(-4)}` : 'Link your health ID'} onClick={go('abhaHub')} />
          <MRow icon="telephone" title="Emergency contacts" sub={`${CONTACTS.length} saved`} onClick={go('contacts')} />
          <MRow icon="people" title="Family and sharing" onClick={go('family')} />
          <MRow icon="umbrella" title="Insurance" sub={USER.insurance.carrier} onClick={go('insurance')} />
          <MRow icon="stethoscope" title="Main doctor" sub="Not chosen yet" onClick={go('pcpPicker')} />
        </Slab>
        <SectionLabel>Settings</SectionLabel>
        <Slab>
          <MRow icon="shield-lock" title="Privacy" onClick={go('privacy')} />
          <MRow icon="bell" title="Notifications" onClick={go('notifPrefs')} />
          <MRow icon="translate" title="Language" sub="English" onClick={go('language')} />
          <MRow icon="moon" title="Dark theme" end={<MSwitch label="Dark theme" on={dark} onChange={(v) => nav.setTheme(v ? 'dark' : 'light')} />} />
          <MRow icon="question-circle" title="Help" onClick={go('helpCenter')} />
          <MRow icon="shield-check" title="Security and compliance" onClick={go('compliance')} />
        </Slab>
        <div className="gap-l" />
        <MButton variant="quiet" red block onClick={() => { P.resetToSelf(); nav.reset('splash'); }}>Sign out</MButton>
      </div>
    </>
  );
}

function ScreenAccount({ nav }) {
  const { USER } = window.DB;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Personal info" trailing={<button className="m-btn ghost" onClick={() => { nav.pop(); nav.toast('Profile saved', 'check-circle'); }}>Save</button>} />
      <div className="scroll">
        <div style={{ textAlign: 'center', marginBottom: 18 }}>
          <div style={{ position: 'relative', display: 'inline-block' }}>
            <Avatar tone={USER.tone} size={80} radius={26} style={{ margin: '0 auto' }}>{USER.initials}</Avatar>
            <span style={{ position: 'absolute', right: -2, bottom: -2, width: 28, height: 28, borderRadius: '50%', background: 'var(--action)', color: 'var(--on)', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 13, border: '3px solid var(--bg-2)' }}><I name="camera" /></span>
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
        <div className="card-soft">
          <div style={{ display: 'flex', gap: 13, alignItems: 'center' }}>
            <Avatar tone={s.tone} size={44} radius={14}>{s.initials}</Avatar>
            <div style={{ flex: 1, minWidth: 0 }}>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{s.name}</p>
              <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{s.status}</p>
            </div>
          </div>
          <div style={{ marginTop: 10 }}>
            <div className="m-menu-sep" style={{ margin: 0 }} />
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
          <div className="card-soft" style={{ '--up': 0, '--dent': 1, background: 'var(--bg-3)' }}>
            <div style={{ display: 'flex', gap: 13, alignItems: 'center' }}>
              <Avatar tone={nom.tone} size={44} radius={14}>{nom.initials}</Avatar>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{nom.name}</p>
                <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{nom.status}</p>
              </div>
              <I name="lock" style={{ color: 'var(--fg-muted)', fontSize: 15 }} aria-hidden="true" />
            </div>
            <div style={{ marginTop: 10 }}>
              <div className="m-menu-sep" style={{ margin: 0 }} />
              <div className="kv"><span className="k">Role</span><span className="v">{nom.by}</span></div>
              <div className="kv"><span className="k">Your access</span><span className="v"><I name="lock" style={{ fontSize: 11, marginRight: 5 }} aria-hidden="true" />No record access</span></div>
            </div>
            <div style={{ marginTop: 12 }}>
              <MButton variant="secondary" block icon="info-circle" onClick={() => setInfo(true)}>What this means</MButton>
            </div>
          </div>

          {/* Active provider authorisation — the artifact, not record access */}
          <div className="card-soft">
            <div style={{ display: 'flex', gap: 13, alignItems: 'center' }}>
              <Avatar tone={c.tone} size={44} radius={14}>{c.initials}</Avatar>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{c.patient}</p>
                <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{left ? 'Emergency consent active' : 'Emergency consent ended'}</p>
                {left && <MStatus tone="red" style={{ marginTop: 7 }}><span className="tnum">{`Ends in ${left}`}</span></MStatus>}
              </div>
            </div>
            <div style={{ marginTop: 10 }}>
              <div className="m-menu-sep" style={{ margin: 0 }} />
              <div className="kv"><span className="k">Authorised</span><span className="v">{c.authorisedBy}</span></div>
              <div className="kv"><span className="k">Recipient</span><span className="v">{c.recipient}</span></div>
              <div className="kv"><span className="k">Requester</span><span className="v">{c.requester}</span></div>
              <div className="kv"><span className="k">Purpose</span><span className="v">{c.purpose}</span></div>
              <div className="kv"><span className="k">Scope</span><span className="v">{c.scope}</span></div>
              <div className="kv"><span className="k">{left ? 'Ends' : 'Ended'}</span><span className="v">{window.saStamp(ends)}</span></div>
              <div className="kv"><span className="k">Your access</span><span className="v"><I name="lock" style={{ fontSize: 11, marginRight: 5 }} aria-hidden="true" />No record access</span></div>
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
        <div className="slab" style={{ borderRadius: 26, padding: 20, minHeight: 180, display: 'flex', flexDirection: 'column', justifyContent: 'space-between' }}>
          <div style={{ position: 'relative', display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
            <div>
              <p style={{ fontSize: 11, textTransform: 'uppercase', letterSpacing: '.1em', margin: 0 }}>{ins.carrier}</p>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 20, margin: '2px 0 0' }}>{ins.plan}</p>
            </div>
            <I name="shield-fill-check" style={{ fontSize: 26 }} />
          </div>
          <div style={{ position: 'relative' }}>
            <p style={{ fontFamily: 'var(--font-mono)', fontSize: 16, letterSpacing: '.12em', margin: 0 }}>{ins.member}</p>
            <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: 8, fontSize: 11.5 }}>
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
          <MRow icon="hospital" iconTone="blue" title="Network" sub="Cashless: Lakeside · Hilltop · Maple" chev={false} />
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
                  <MSwitch label={label} on={key === 'sos' ? true : s[key]} disabled={key === 'sos'} onChange={(v) => setS({ ...s, [key]: v })} />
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
      <Tick on={lang === k} />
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
          <MRow icon="person-check" iconTone="purple" title="Your data rights" sub="See, correct, erase, nominate, complain" onClick={() => nav.push('dataRights')} />
          <MRow leading={<Obj src="assets/obj/file-cabinet.webp" size={38} />} title="Access log" sub="Who viewed your records" onClick={() => nav.push('accessLog')} />
          <MRow leading={<Obj src="assets/obj/pdf.webp" size={38} />} title="Export all data" sub="FHIR R4 + PDF" onClick={() => nav.toast('Preparing export — we’ll notify you when it’s ready', 'box-arrow-down')} />
          <MRow leading={<Obj src="assets/obj/key.webp" size={38} />} title="Revoke all shared access" sub="Every share and ABHA consent" onClick={() => setSheet('revoke')} />
          <MRow icon="shield-lock" iconTone="green" title="Security & compliance" onClick={() => nav.push('compliance')} />
        </MList>
        <MButton variant="secondary" block icon="box-arrow-right" onClick={() => setSheet('signout')}>Sign out from all devices</MButton>
        <div className="spacer-12" />
        <MButton variant="secondary" block icon="trash3" onClick={() => setSheet('erase')} style={{ color: 'var(--accent-text)' }}>Delete account</MButton>
      </div>

      {sheet === 'revoke' && (
        <ConfirmSheet title="Revoke all shared access?" sub="Every share and ABHA consent ends now." confirmLabel="Revoke all" icon="shield-slash"
          onClose={() => setSheet(null)} onConfirm={() => { setSheet(null); nav.toast('All shares and consents revoked', 'shield-slash', { label: 'Receipt', go: ['accessLog', {}] }); }}>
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
            <button key={n.id} className={`m-list-row${n.unread ? ' unread' : ''}`} aria-label={`${n.unread ? 'Unread: ' : ''}${n.title}`} style={{ backgroundColor: n.unread ? 'var(--action-soft)' : undefined }}
              onClick={() => { setItems(items.map(i => i.id === n.id ? { ...i, unread: false } : i)); if (n.go) nav.push(...n.go); }}>
              <span className={`ico tone-${n.tone}`}><I name={n.icon} /></span>
              <div className="meta">
                <p className="t">{n.title}</p>
                <p className="s">{n.sub}</p>
                <p className="s" style={{ fontSize: 11, marginTop: 3 }}>{n.when}</p>
              </div>
              {n.unread && <span style={{ width: 9, height: 9, borderRadius: '50%', background: 'var(--c-violet)', flexShrink: 0 }} />}
            </button>
          ))}
        </MList>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenProfile, ScreenAccount, ScreenFamily, ScreenInsurance, ScreenNotifPrefs, ScreenLanguage, ScreenPrivacy, ScreenNotifications });

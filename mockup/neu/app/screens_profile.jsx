// screens_profile.jsx: You, your details, family and sharing, insurance, settings, and what is new.

const { useState } = React;

// identifiers are hidden by default here
const maskPhone = (p) => p.slice(0, 4) + p.slice(4, -4).replace(/\d/g, '•') + p.slice(-4);

function ScreenProfile({ nav }) {
  const { USER, CONTACTS } = window.DB, A = useAbha(), dark = nav.theme === 'dark';
  const go = (key) => () => nav.push(key);
  return (
    <>
      <MLargeHead title="You" />
      <div className="scroll">
        <button type="button" className="open" onClick={go('account')} aria-label={`${USER.name}. Edit your details`}><Who initials={USER.initials} name={USER.name} sub={maskPhone(USER.phone)} /></button>
        <div className="gap" />
        <Slab>
          <MRow icon="person-vcard" title="Medical ID" sub="A few details missing" onClick={go('medical')} />
          <MRow icon="link-45deg" title="ABHA" sub={A.linked ? `Number ending ${A.identity.number.slice(-4)}` : 'Link your health ID'} onClick={go('abhaHub')} />
          <MRow icon="telephone" title="Emergency contacts" sub={`${CONTACTS.length} saved`} onClick={go('contacts')} />
          <MRow icon="people" title="Family and sharing" onClick={go('family')} />
          <MRow icon="umbrella" title="Insurance" sub={USER.insurance.carrier} onClick={go('insurance')} />
          <MRow icon="stethoscope" title="Main doctor" sub={(window.DB.DOCTORS.find((d) => d.id === USER.mainDoc) || { name: 'Not chosen yet' }).name} onClick={go('pcpPicker')} />
        </Slab>
        <SectionLabel>Settings</SectionLabel>
        <Slab>
          <MRow icon="shield-lock" title="Privacy" onClick={go('privacy')} />
          <MRow icon="bell" title="Notifications" onClick={go('notifPrefs')} />
          <MRow icon="translate" title="Language" sub={A.lang === 'hi' ? 'हिन्दी' : 'English'} onClick={go('language')} />
          <MRow icon="moon" title="Dark theme" end={<MSwitch label="Dark theme" on={dark} onChange={(v) => nav.setTheme(v ? 'dark' : 'light')} />} />
          <MRow icon="question-circle" title="Help" onClick={go('helpCenter')} />
          <MRow icon="shield-check" title="Rules we design for" onClick={go('compliance')} />
        </Slab>
        <div className="gap-l" />
        <MButton variant="quiet" red block onClick={() => nav.reset('splash')}>Sign out</MButton>
      </div>
    </>
  );
}

function ScreenAccount({ nav }) {
  const { USER, saveUser, readDay, now } = window.DB, [f, setF] = useState(() => ({ name: USER.name, phone: USER.phone, email: USER.email, dob: USER.dob, sex: USER.sex, address: USER.address })), [tried, setTried] = useState(false);
  const wrong = { name: !f.name.trim() && 'Enter your name', phone: !(/^\+?[\d\s-]+$/.test(f.phone.trim()) && f.phone.replace(/\D/g, '').length >= 8) && 'Enter a full phone number', email: !/^\S+@\S+\.\S+$/.test(f.email.trim()) && 'Enter a full email address',
    dob: f.dob.trim() && !(/\d{4}/.test(f.dob) && readDay(f.dob) && readDay(f.dob) <= now()) && 'Enter it like 14 Mar 1991' };
  const field = (k) => ({ value: f[k], onChange: (e) => setF({ ...f, [k]: e.target.value }), error: tried && wrong[k] });
  const save = () => {
    if (Object.values(wrong).some(Boolean)) { setTried(true); return; }
    saveUser(Object.fromEntries(Object.entries(f).map(([k, v]) => [k, v.trim()]))); nav.pop(); nav.toast('Your details are saved');
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Your details" />
      <div className="scroll">
        <div className="fields">
          <MField label="Full name" {...field('name')} autoComplete="name" />
          <MField label="Phone number" {...field('phone')} type="tel" autoComplete="tel" />
          <MField label="Email" {...field('email')} type="email" autoComplete="email" />
          <div className="two">
            <MField label="Date of birth" {...field('dob')} autoComplete="bday" />
            <MField label="Sex" {...field('sex')} autoComplete="sex" />
          </div>
          <MField label="Address" {...field('address')} multiline rows={2} autoComplete="street-address" />
        </div>
      </div>
      <Foot><MButton block onClick={save}>Save</MButton></Foot>
    </>
  );
}

// ── Family and sharing ────────────────────────────────────────────────
// Inbound only, and two different things: records someone shared with Aarav (view only), and
// nominee roles, where a verified care provider receives the data and never Aarav.
// Nothing here invites, asks for or extends access.
function ScreenFamily({ nav }) {
  const { SA, saConsentEnds, saLeft, saStamp } = window, now = window.useSaTick();
  const { share: s, nominee: nom, consent: c } = SA, left = saLeft(saConsentEnds(), now), [info, setInfo] = useState(false);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Family and sharing" />
      <div className="scroll">
        <SectionLabel>Shared with you</SectionLabel>
        <Slab><MRow lead={<Avatar>{s.initials}</Avatar>} title={s.name} sub={`View only, until ${saStamp(s.endsAt).split(',')[0]}`} onClick={() => nav.push('familyMember')} /></Slab>
        <SectionLabel>You are nominee for</SectionLabel>
        <Slab className="num">
          <MRow lead={<Avatar>{c.initials}</Avatar>} title={c.patient} sub={left ? `Consent ends in ${left}` : 'Emergency consent ended'} tone={left ? 'bad' : ''} onClick={() => nav.push('emergencyAuth')} />
          <MRow lead={<Avatar>{nom.initials}</Avatar>} title={nom.name} sub={nom.status} onClick={() => setInfo(true)} />
        </Slab>
        <p className="small muted gap-t">A nominee can authorise a verified provider in an emergency, but never sees the records.</p>
      </div>
      {info && (
        <BottomSheet title={`${nom.first} named you as nominee`} sub={nom.status} onClose={() => setInfo(false)} foot={<MButton variant="secondary" block onClick={() => setInfo(false)}>Close</MButton>}>
          <Points items={[
            ['person', `${nom.first} owns his records.`],
            ['check2-circle', 'If a serious medical emergency leaves him unable to consent, you can authorise his treating facility.'],
            ['hospital', 'That facility, a verified care provider, receives the records it needs.'],
            ['eye-slash', 'You never receive or see them.'],
          ]} />
        </BottomSheet>
      )}
    </>
  );
}

// ── Insurance ─────────────────────────────────────────────────────────
function ScreenInsurance({ nav }) {
  const { USER: { name, insurance: ins }, CLAIMS } = window.DB, [card, setCard] = useState(false);
  const mine = CLAIMS.filter(c => c.tone === 'red').length;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Insurance" sub={ins.carrier} />
      <div className="scroll">
        <div className="stack">
          <Big label="Cover left" value="₹3.2" unit="lakh of ₹5 lakh" />
          <Track value={64} label="₹3.2 lakh of ₹5 lakh cover left, 64 percent" />
          <p className="small muted">₹1.8 lakh used, renews in March 2027</p>
        </div>
        <div className="gap-l" />
        <Slab>
          <MRow icon="receipt" title="Claims" sub={mine ? `${mine} ${mine === 1 ? 'needs' : 'need'} you` : `${CLAIMS.length} this year`} tone={mine ? 'bad' : ''} onClick={() => nav.push('claims')} />
        </Slab>
        <SectionLabel>What it covers</SectionLabel>
        <KV rows={[['Cashless at', 'Lakeside, Hilltop, Maple'], ['Medicines', 'Most, tiers 1 to 3']]} />
      </div>
      <Foot><MButton block onClick={() => setCard(true)}>Show my card</MButton></Foot>
      {card && (
        <BottomSheet title={ins.plan} sub={ins.carrier} onClose={() => setCard(false)} foot={<MButton variant="secondary" block icon="download" onClick={() => { setCard(false); nav.toast('Insurance card saved', 'download'); }}>Download card</MButton>}>
          <KV rows={[['Member', name], ['Member number', ins.member], ['Group', ins.group]]} />
        </BottomSheet>
      )}
    </>
  );
}

// ── Settings ──────────────────────────────────────────────────────────
function ScreenNotifPrefs({ nav }) {
  const [s, setS] = useState(window.DB.NOTIF_PREFS || { appt: true, rx: true, results: true, family: false, tips: false, marketing: false });
  const row = ([key, label]) => <MRow key={key} title={label} end={<MSwitch label={label} on={s[key]} onChange={(v) => setS(window.DB.NOTIF_PREFS = { ...s, [key]: v })} />} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Notifications" />
      <div className="scroll">
        <SectionLabel>Your care</SectionLabel>
        <Slab>
          <MRow title="Emergency and SOS" end={<span className="muted">Always on</span>} />
          {[['results', 'New test results'], ['rx', 'Medicine reminders'], ['appt', 'Visit reminders'], ['family', 'Shared record activity']].map(row)}
        </Slab>
        <SectionLabel>News</SectionLabel>
        <Slab>{[['tips', 'Health tips'], ['marketing', 'Product news']].map(row)}</Slab>
      </div>
    </>
  );
}

// Only what is translated can be picked: consent requests and notices, in English and Hindi
const APP_LANGS = [['en', 'English'], ['hi', 'हिन्दी', 'Hindi']];

function ScreenLanguage({ nav }) {
  const A = useAbha();
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Language" />
      <div className="scroll">
        <p className="muted">For consent requests and notices. The rest of the app is in English for now.</p>
        <div className="gap" />
        <div role="radiogroup" aria-label="App language">
          <Slab>{APP_LANGS.map(([k, own, en]) => <MRow key={k} title={<span lang={k}>{own}</span>} sub={en} picked={A.lang === k} onClick={() => { A.setTweak('lang', k); nav.toast(`Language set to ${en || own}`, 'translate'); }} />)}</Slab>
        </div>
      </div>
    </>
  );
}

function ScreenPrivacy({ nav }) {
  const A = useAbha(), [s, setS] = useState(window.DB.PRIVACY || { bio: true, location: true, anon: false, analytics: false }), [sheet, setSheet] = useState(null);   // revoke | signout | erase
  const close = () => setSheet(null);
  const row = (key, label, sub) => <MRow title={label} sub={<span id={`pv-${key}`}>{sub}</span>} end={<MSwitch label={label} describedBy={key === 'anon' ? 'pv-anon pv-research' : `pv-${key}`} on={s[key]} onChange={v => setS(window.DB.PRIVACY = { ...s, [key]: v })} />} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Privacy" />
      <div className="scroll">
        <Slab>
          {row('bio', 'Face ID lock', 'Needed to open your records')}
          {row('location', 'Location in SOS', 'Sent only during an active SOS')}
          {row('analytics', 'Usage data', 'Never holds health data')}
          {row('anon', 'Anonymous research', 'Off unless you opt in')}
          <MDisclosure label="What research gets"><span id="pv-research">Trends with your identity removed, never your name, contacts or documents. Kept up to 24 months, and deleted within 30 days of switching off.</span></MDisclosure>
        </Slab>
        <SectionLabel>Your data</SectionLabel>
        <Slab>
          <MRow icon="people" title="Who can see my records" sub="Now. Stop any of them" onClick={() => nav.push('abhaConsent', { tab: 'active' })} />
          <MRow icon="eye" title="Who saw my records" sub="Until now, view by view" onClick={() => nav.push('accessLog')} />
          <MRow icon="clipboard-check" title="Your data rights" sub="See, correct, erase, complain" onClick={() => nav.push('dataRights')} />
          <MRow icon="download" title="Export all data" sub="As FHIR and PDF" chev={false} onClick={() => (window.NetSim.offline ? nav.toast('You are offline. Nothing was exported', 'cloud-slash') : nav.toast('Preparing it. We will tell you when it is ready', 'download'))} />
          <MRow icon="slash-circle" title="Stop all sharing" onClick={() => setSheet('revoke')} />
          <MRow icon="phone" title="Sign out other devices" onClick={() => setSheet('signout')} />
          <MRow icon="trash3" title="Delete account" sub="Also ends the use of your health data" danger onClick={() => setSheet('erase')} />
        </Slab>
        <p className="small muted gap-t">Scan, sync, share and export run on our servers, for that task only.</p>
      </div>
      {sheet === 'revoke' && (
        <ConfirmSheet title="Stop all sharing?" sub="Every share and ABHA consent ends now." confirmLabel="Stop all" onClose={close}
          onConfirm={() => { close(); if (window.NetSim.offline) { nav.toast('You are offline. Nothing was stopped', 'cloud-slash'); return; } A.consents.forEach((c) => A.revoke(c.id)); nav.toast('All shares and consents ended', 'slash-circle', { label: 'Receipt', go: ['abhaConsent', { tab: 'history' }] }); }}>
          <MBanner tone="warn">This cannot take back what was already seen or saved. Your next visits may need a new share.</MBanner>
        </ConfirmSheet>
      )}
      {sheet === 'signout' && <ConfirmSheet title="Sign out other devices?" sub="This phone stays signed in." confirmLabel="Sign out" onClose={close} onConfirm={() => { close(); if (window.NetSim.offline) nav.toast('You are offline. No device was signed out', 'cloud-slash'); else nav.toast('Signed out of all other devices'); }} />}
      {sheet === 'erase' && <DeleteAccountSheet nav={nav} onClose={close} />}
    </>
  );
}

// ── What is new ───────────────────────────────────────────────────────
// The sample text says more than a row needs: the title already tells what happened, so one fact stays
const newsFact = (s) => s.split(' · ').pop().split(' — ')[0].replace(' shared a new lab result', '').replace('encrypted and ', '');
const isToday = (when) => /(min|h) ago$/.test(when);

function ScreenNotifications({ nav }) {
  const [items, setItems] = useState(window.DB.NOTIFS), fresh = items.some(n => n.unread);
  const read = (hit) => { const next = items.map(n => (hit(n) ? { ...n, unread: false } : n)); window.DB.NOTIFS = next; setItems(next); };   // Home reads the same list for its dot
  const row = (n) => {
    const when = n.when.replace(' ago', '');
    return (
      <MRow key={n.id} title={n.unread ? <span className="strong">{n.title}</span> : <span className="muted">{n.title}</span>} sub={newsFact(n.sub)}
        end={n.unread ? <span className="st violet dot"><span className="sr">New, </span>{when}</span> : <span className="small muted">{when}</span>}
        onClick={n.go || n.unread ? () => { read(x => x.id === n.id); if (n.go) nav.push(...n.go); } : undefined} />
    );
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Notifications"
        trailing={fresh && <MIconBtn icon="check2-all" ariaLabel="Mark all as read" onClick={() => { read(() => true); nav.toast('All marked as read', 'check2-all'); }} />} />
      <div className="scroll">
        <SectionLabel>Today</SectionLabel>
        <Slab>{items.filter(n => isToday(n.when)).map(row)}</Slab>
        <SectionLabel>Earlier</SectionLabel>
        <Slab>{items.filter(n => !isToday(n.when)).map(row)}</Slab>
      </div>
    </>
  );
}

Object.assign(window, { ScreenProfile, ScreenAccount, ScreenFamily, ScreenInsurance, ScreenNotifPrefs, ScreenLanguage, ScreenPrivacy, ScreenNotifications });

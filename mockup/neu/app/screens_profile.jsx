// screens_profile.jsx: You, your details, family and sharing, insurance, settings, closing the account, and what is new.

const { useState } = React;

// identifiers are hidden by default here
const maskPhone = (p) => p.slice(0, 4) + p.slice(4, -4).replace(/\d/g, '•') + p.slice(-4);

function ScreenProfile({ nav }) {
  const { USER, CONTACTS, DOCTORS, faceOf } = window.DB, A = useAbha(), dark = nav.theme === 'dark', doc = DOCTORS.find((d) => d.id === USER.mainDoc), full = USER.blood && USER.height && USER.weight && CONTACTS.length;
  const go = (key) => () => nav.push(key), miss = (words) => ({ s: words, tone: 'warn' });   // a second word only where something is missing
  return (
    <>
      <MLargeHead title="You" />
      <div className="scroll">
        <button type="button" className="open" onClick={go('account')} aria-label={`${USER.name}. Edit your details`}><div className="who"><Avatar large name={USER.name} size={92}>{USER.initials}</Avatar><h2>{USER.name}</h2><p>{maskPhone(USER.phone)}</p></div></button>
        <div className="gap" />
        <Keys big items={[
          { obj: 'idcard', label: 'Medical ID', ...(full ? {} : miss('Incomplete')), onClick: go('medical') },
          { obj: 'abha', label: 'ABHA', ...(A.linked ? { aria: `ABHA, number ending ${A.identity.number.slice(-4)}` } : miss('Not linked')), onClick: go('abhaHub') },
          { obj: 'phone', ...(CONTACTS.length ? { label: `Contacts, ${CONTACTS.length}`, aria: `Emergency Contacts, ${CONTACTS.length} saved` } : { label: 'Contacts', ...miss('None yet') }), onClick: go('contacts') },
          { obj: 'insurance', label: 'Insurance', aria: `Insurance, ${USER.insurance.carrier}`, onClick: go('insurance') },
          { obj: (doc && faceOf(doc.name)) || 'stethoscope', label: 'Main doctor', ...(doc ? { aria: `Main doctor, ${doc.name}` } : miss('Not chosen')), onClick: go('pcpPicker') },
          { obj: 'people', label: 'Family', aria: 'Family and sharing', onClick: go('family') },
        ]} />
        <SectionLabel>Settings</SectionLabel>
        <Keys cols={3} items={[
          { icon: 'lock', label: 'Privacy', onClick: go('privacy') },
          { icon: 'bell', label: 'Notifications', onClick: go('notifPrefs') },
          { icon: 'alarm', label: 'Reminders', onClick: go('reminders') },
          { icon: 'watch', label: 'Devices', aria: 'Devices, where your data comes from', onClick: go('sources') },
          { icon: 'phone', label: 'This phone', aria: 'This phone, what works on it', onClick: go('onPhone') },
          { icon: 'moon', label: 'Dark theme', on: dark, onClick: () => nav.setTheme(dark ? 'light' : 'dark') },
          { icon: 'translate', label: 'Language', s: A.lang === 'hi' ? 'हिन्दी' : 'English', onClick: go('language') },
          { icon: 'question-circle', label: 'Help', onClick: go('helpCenter') },
          { icon: 'shield-check', label: 'Laws', aria: 'Laws and rules we design for', onClick: go('compliance') },
        ]} />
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
        <div className="who"><Avatar large name={USER.name} size={92}>{USER.initials}</Avatar></div>
        <div className="gap-s" />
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
  const { SA, saConsentEnds, saLeft, saDay } = window, now = window.useSaTick();
  const { share: s, nominee: nom, consent: c } = SA, ends = saConsentEnds(), left = saLeft(ends, now), [info, setInfo] = useState(false);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Family and sharing" />
      <div className="scroll">
        <SectionLabel>Shared with you</SectionLabel>
        <Rings cols={1} size={148} items={[{ name: s.name, label: s.name, s: `View only, until ${saDay(s.endsAt)}`, value: s.endsAt - now, max: s.endsAt - s.from, onClick: () => nav.push('familyMember') }]} />
        <SectionLabel>You are nominee for</SectionLabel>
        <Rings cols={2} size={112} items={[
          { name: c.patient, label: c.patient, s: left ? `Consent, ${left} left` : 'Consent ended', tone: left ? 'late' : 'done', value: left ? ends - now : undefined, max: ends - c.activated, aria: `${c.patient}, emergency consent, ${left ? `${left} left` : 'consent ended'}`, onClick: () => nav.push('emergencyAuth') },
          { name: nom.name, label: nom.name, s: nom.status, onClick: () => setInfo(true) },
        ]} />
        <div className="gap" />
        <p className="small muted center">As nominee, you let a verified hospital read their records in an emergency. You never see them.</p>
      </div>
      {info && (
        <BottomSheet title={`${nom.first} named you as nominee`} sub={nom.status} onClose={() => setInfo(false)} foot={<MButton variant="secondary" block onClick={() => setInfo(false)}>Close</MButton>}>
          <Way at={0} ride="records" from={{ name: nom.name, t: nom.first }} to={{ pic: 'hospital', t: 'Verified provider' }} label={`${nom.first}’s records would go to a verified care provider, never to you`} />
          <div className="gap" />
          <Points items={[
            ['heart-pulse', 'Only if a serious emergency leaves him unable to consent'],
            ['check2-circle', 'You authorise the place that treats him'],
            ['eye-slash', 'You never receive or see his records'],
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
        <Dial size={220} value={3.2} max={5} label="₹3.2 lakh of ₹5 lakh cover left"><span className="n">₹3.2</span><span className="t">lakh</span><span className="s">left of ₹5 lakh</span></Dial>
        <p className="muted center gap-t">₹1.8 lakh used, renews March 2027</p>
        <div className="gap-l" />
        <Slab>
          <MRow pic="receipt" title="Claims" sub={mine ? `${mine} ${mine === 1 ? 'needs' : 'need'} you` : `${CLAIMS.length} this year`} tone={mine ? 'warn' : ''} onClick={() => nav.push('claims')} />
          <MRow pic="hospital" title="Cashless hospitals" sub="Lakeside, Hilltop, Maple" />
        </Slab>
      </div>
      <Foot><MButton block onClick={() => setCard(true)}>Show my card</MButton></Foot>
      {card && (
        <BottomSheet title={ins.plan} sub={ins.carrier} onClose={() => setCard(false)} foot={<MButton variant="secondary" block icon="download" onClick={() => { setCard(false); nav.toast('Insurance card saved', 'download'); }}>Download card</MButton>}>
          <Slab className="violet id-card">
            <span className="m"><b>{name}</b><span className="code"><span className="sr">Member number </span>{ins.member}</span><span className="code muted">Group {ins.group}</span></span>
            <span className="plate"><Obj name="insurance" size={64} /></span>
          </Slab>
          <div className="gap" />
          <MRow pic="pillbottle" title="Most medicines covered" sub="Tiers 1 to 3" />
        </BottomSheet>
      )}
    </>
  );
}

// ── Settings ──────────────────────────────────────────────────────────
const NOTIF_CARE = [['results', 'lab', 'Test results'], ['rx', 'pillbottle', 'Medicines'], ['appt', 'calendar', 'Visits'], ['family', 'people', 'Shared records']], NOTIF_NEWS = [['tips', 'info', 'Health tips'], ['marketing', 'bell', 'Product news']];

function ScreenNotifPrefs({ nav }) {
  const [s, setS] = useState(window.DB.NOTIF_PREFS || { appt: true, rx: true, results: true, family: false, tips: false, marketing: false });
  const row = ([key, pic, label]) => <MRow key={key} pic={pic} title={label} end={<MSwitch label={label} on={s[key]} onChange={(v) => setS(window.DB.NOTIF_PREFS = { ...s, [key]: v })} />} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Notifications" />
      <div className="scroll">
        <SectionLabel>Your care</SectionLabel>
        <Slab>
          <MRow pic="sos" title="SOS" end={<span className="muted">Always on</span>} />
          {NOTIF_CARE.map(row)}
        </Slab>
        <SectionLabel>News</SectionLabel>
        <Slab>{NOTIF_NEWS.map(row)}</Slab>
      </div>
    </>
  );
}

// Only what is translated can be picked: consent requests and notices, in English and Hindi
const APP_LANGS = [['en', 'English', 'A'], ['hi', 'हिन्दी', 'अ', 'Hindi']];

function ScreenLanguage({ nav }) {
  const A = useAbha(), { tr } = A;
  const pick = (k, name) => { A.setTweak('lang', k); nav.toast(k === 'hi' ? 'भाषा हिन्दी की गई' : `Language set to ${name}`, 'translate'); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Language', 'भाषा')} />
      <div className="scroll">
        <Moment small obj="translate" title={<>English {tr('or\u00a0', 'या\u00a0')} <span lang="hi">हिन्दी</span></>} />
        <div className="gap-l" />
        <Slab choice={tr('App language', 'ऐप की भाषा')}>{APP_LANGS.map(([k, own, letter, en]) => <MRow key={k} lead={<Avatar><span lang={k}>{letter}</span></Avatar>} title={<span lang={k}>{own}</span>} picked={A.lang === k} ariaLabel={en && `${own}, ${en}`} onClick={() => pick(k, own)} />)}</Slab>
        <p className="small muted center gap-t">{tr('For ABHA, consents, notices and your visit pages. The rest is in English for now.', 'ABHA, सहमति, सूचनाओं और विज़िट के पेजों के लिए। बाकी अभी अंग्रेज़ी में है।')}</p>
      </div>
    </>
  );
}

// ── Privacy ───────────────────────────────────────────────────────────
const DAYS_IN = { hour: 1 / 24, day: 1, month: 30, year: 365 };
const accessDays = (words) => { const m = /(\d+) (hour|day|month|year)/.exec(words); return m ? m[1] * DAYS_IN[m[2]] : 0; };   // "in 7 days"
const PRIVACY_SWITCHES = [['bio', 'lock', 'Face ID lock', 'Needed to open your records.'], ['location', 'geo-alt', 'Location in SOS', 'Sent only during an active SOS.'],
  ['analytics', 'bar-chart', 'Usage data', 'Never holds health data.'], ['anon', 'people', 'Anonymous research', 'Off unless you opt in. Trends with your identity removed, never your name, contacts or documents. Kept up to 24 months, and deleted within 30 days of switching off.']];

function ScreenPrivacy({ nav }) {
  const { now, readDay, PRIVACY } = window.DB, A = useAbha(), [s, setS] = useState(PRIVACY || { bio: true, location: true, anon: false, analytics: false }), [sheet, setSheet] = useState(null);   // revoke | signout | erase | anon
  const flip = (key, v) => setS(window.DB.PRIVACY = { ...s, [key]: v });
  const close = () => setSheet(null), offline = (words) => window.NetSim.offline && (nav.toast(`You are offline. ${words}`, 'cloud-slash'), true);
  const ring = (c) => { const left = accessDays(c.expires), gone = Math.max(0, (now() - (readDay(c.grantedOn) || now())) / 864e5), time = c.expires.replace(/^in /, ''), short = c.grantedTo.replace(/^(Dr\.) \S+ /, '$1 ').replace(/ Hospital$/, ''); return { name: c.grantedTo, label: short, s: `${time} left`, value: left, max: left + gone, aria: `${short} can see some of your records, ${time} left`, onClick: () => nav.push('abhaConsentDetail', { id: c.id }) }; };
  const seers = [...A.consents.map(ring), A.ai && { icon: 'stars', label: 'AI assistant', s: '6 days left', value: 6, max: 7, aria: `${window.AI_NAME} can read medicines and tests, 6 days left`, onClick: () => nav.push('aiAccess') }].filter(Boolean);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Privacy" />
      <div className="scroll">
        {seers.length ? <>
          <SectionLabel action="Manage" onAction={() => nav.push('abhaConsent', { tab: 'active' })}>Can see your records</SectionLabel>
          <Rings items={seers} />
        </> : <Moment small obj="shield" title="No one can see your records" />}
        <SectionLabel>Your data</SectionLabel>
        <Keys items={[
          { obj: 'seen', label: 'Who looked', aria: 'Who saw your records', onClick: () => nav.push('accessLog') },
          { obj: 'scales', label: 'Your rights', aria: 'Your rights: see, correct, erase, complain', onClick: () => nav.push('dataRights') },
          { obj: 'pdf', label: 'Export', aria: 'Export all data, as FHIR and PDF', onClick: () => offline('Nothing was exported') || nav.toast('Preparing it. We will tell you when it is ready', 'download') },
          { obj: 'key', label: 'Stop all sharing', onClick: () => setSheet('revoke') },
        ]} />
        <SectionLabel>Settings</SectionLabel>
        <Slab>
          <MRow icon="stars" title="AI assistants" value={A.ai ? '1 on' : 'None'} onClick={() => nav.push('aiAccess')} />
          {PRIVACY_SWITCHES.map(([key, icon, label]) => <MRow key={key} icon={icon} title={label} end={<MSwitch label={label} describedBy={`pv-${key}`} on={s[key]} onChange={v => (key === 'anon' && v ? setSheet(key) : flip(key, v))} />} />)}
          <MDisclosure><div className="stack s">{PRIVACY_SWITCHES.map(([key, , label, words]) => <p key={key}><span className="strong">{label}. </span><span id={`pv-${key}`}>{words}</span></p>)}<p>This phone reads your reports. Sharing, export and a backup use our servers, for that task only.</p></div></MDisclosure>
        </Slab>
        <div className="gap-l" />
        <MButton variant="quiet" block onClick={() => setSheet('signout')}>Sign out other devices</MButton>
        <MButton variant="quiet" red block onClick={() => setSheet('erase')}>Delete account</MButton>
        <p className="small muted center">Also ends the use of your health data</p>
      </div>
      {sheet === 'revoke' && (
        <ConfirmSheet title="Stop all sharing?" confirmLabel="Stop all" onClose={close}
          onConfirm={() => { close(); if (offline('Nothing was stopped')) return; A.consents.forEach((c) => A.revoke(c.id)); A.stopAi(); nav.toast('All shares and consents ended', 'slash-circle', { label: 'Receipt', go: ['abhaConsent', { tab: 'history' }] }); }}>
          <Signs items={[{ obj: 'key', t: 'Every share, consent and AI access ends now' }, { obj: 'seen', t: 'What was seen or saved stays', tone: 'warn' }, { obj: 'calendar', t: 'Next visits may ask again' }]} />
        </ConfirmSheet>
      )}
      {sheet === 'signout' && <ConfirmSheet title="Sign out other devices?" sub="This phone stays signed in." confirmLabel="Sign out" onClose={close} onConfirm={() => { close(); if (!offline('No device was signed out')) nav.toast('Signed out of all other devices'); }} />}
      {sheet === 'anon' && (
        <BottomSheet title="Join anonymous research?" sub="Only trends, with your identity removed." onClose={close} foot={<div className="stack s"><MButton block onClick={() => { flip('anon', true); close(); }}>Join</MButton><MButton variant="quiet" block onClick={close}>Not now</MButton></div>}>
          <Signs items={[{ obj: 'user', t: 'No name, contacts or documents' }, { obj: 'calendar', t: 'Kept up to 24 months' }, { obj: 'bin', t: 'Deleted within 30 days of leaving' }]} />
        </BottomSheet>
      )}
      {sheet === 'erase' && <DeleteAccountSheet nav={nav} onClose={close} />}
    </>
  );
}

// ── What is new ───────────────────────────────────────────────────────
// The object and the title tell what happened. One fact stays under it, and only when it changes what you do; the rest is one tap deeper
const newsTitle = (t) => t.replace(' results are in', ' is in').replace(' refill running low', ' running low').replace(/^(.+) viewed your records$/, 'Seen by $1');
const newsFact = (n) => { const f = n.sub.split(' · ').pop().split(' — ')[0].replace(' shared a new lab result', '').replace('ABHA consent expires', 'Consent ends').replace(' of doses', ''); return /\d/.test(f) && !/synced/.test(f) ? f : undefined; };
const isToday = (when) => /(min|h) ago$/.test(when);

function ScreenNotifications({ nav }) {
  const [items, setItems] = useState(window.DB.NOTIFS), fresh = items.some(n => n.unread);
  const read = (hit) => { const next = items.map(n => (hit(n) ? { ...n, unread: false } : n)); window.DB.NOTIFS = next; setItems(next); };   // Home reads the same list for its dot
  const row = (n) => {
    const when = n.when.replace(' ago', '');
    return (
      <MRow key={n.id} pic={n.obj} title={<span className={n.unread ? 'strong' : 'muted'}>{newsTitle(n.title)}</span>} sub={newsFact(n)}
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

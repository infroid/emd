// screens_rights.jsx: India data protection (DPDP Act 2023, Rules 2025).
//   PrivacyNotice: the itemised notice, data and purpose, in English and Hindi, and the terms
//   DataRights: see, correct, erase, withdraw, nominate. Each request gets a reference and a due date
//   Grievance: who to write to, how long it takes, where to go next
//   DeleteAccountSheet, ConfirmSheet: what destroys something always asks first

const { useState: useRtState } = React;

// Itemised notice: [icon, category (en, hi), purpose (en, hi), data items (en, hi), object, one word for it (en, hi)]
const NOTICE_ROWS = [
  ['person-vcard', 'Identity and contact', 'पहचान और संपर्क', 'Create your account and reach you', 'खाता बनाने और आपसे संपर्क के लिए',
    'Name, date of birth, sex, mobile, email, address', 'नाम, जन्म तिथि, लिंग, मोबाइल, ईमेल, पता', 'user', 'Identity', 'पहचान'],
  ['file-earmark-medical', 'Health records', 'स्वास्थ्य रिकॉर्ड', 'Store them and show only who you choose', 'सुरक्षित रखने और केवल आपके चुने लोगों को दिखाने के लिए',
    'Reports, prescriptions, vitals, allergies and conditions you add or link', 'रिपोर्ट, पर्चे, वाइटल, एलर्जी और बीमारियाँ, जो आप जोड़ें', 'records', 'Health', 'स्वास्थ्य'],
  ['link-45deg', 'ABHA details', 'ABHA विवरण', 'Fetch records over ABDM, with consent', 'सहमति से ABDM पर रिकॉर्ड लाने के लिए',
    'ABHA number and address, linked hospitals and labs, consent records', 'ABHA नंबर और पता, जुड़े अस्पताल और लैब, सहमति रिकॉर्ड', 'idcard', 'ABHA', 'ABHA'],
  ['camera-video', 'Consultations', 'परामर्श', 'Run online visits. Recording needs a separate consent', 'ऑनलाइन परामर्श के लिए। रिकॉर्डिंग अलग सहमति से',
    'Bookings, chat, consultation notes, e-prescriptions', 'बुकिंग, चैट, परामर्श नोट, ई-पर्चे', 'video', 'Visits', 'परामर्श'],
  ['bag-check', 'Medicine orders', 'दवा ऑर्डर', 'Shared with the pharmacy you pick', 'आपकी चुनी फ़ार्मेसी के साथ साझा',
    'Prescriptions, items, delivery address', 'पर्चे, दवाएँ, डिलीवरी पता', 'bag', 'Orders', 'ऑर्डर'],
  ['credit-card-2-front', 'Payments and insurance', 'भुगतान और बीमा', 'Take payment and file claims', 'भुगतान लेने और क्लेम भेजने के लिए',
    'Payment references (never card or UPI PINs), policy details, claims', 'भुगतान संदर्भ (कार्ड या UPI पिन कभी नहीं), पॉलिसी, क्लेम', 'card', 'Payments', 'भुगतान'],
  ['geo-alt', 'Location', 'स्थान', 'Only during SOS or a nearby search', 'केवल SOS या पास की खोज में',
    'Your position while an SOS is active or you search nearby', 'SOS के दौरान या पास की खोज में आपकी स्थिति', 'pin', 'Location', 'स्थान'],
  ['phone', 'Device and security logs', 'डिवाइस और सुरक्षा लॉग', 'Keep your account secure. Kept 1 year', 'खाते की सुरक्षा के लिए। 1 वर्ष तक',
    'Device model, app version, IP address, access logs', 'डिवाइस मॉडल, ऐप संस्करण, IP पता, एक्सेस लॉग', 'mobile', 'Device', 'डिवाइस'],
];

// A row that opens in place: a picture and a name, what it means comes with a tap. say: a line that always shows
function NoticeFold({ pic, title, say, children }) {
  const [open, setOpen] = useRtState(false);
  return (
    <div>
      <button type="button" className="row" aria-expanded={open} onClick={() => setOpen(!open)}>
        {pic && <Obj name={pic} size={46} />}<span className="m"><span className="t">{title}</span>{say && <span className="s">{say}</span>}</span><I name={open ? 'chevron-up' : 'chevron-down'} className="chev" />
      </button>
      {open && <>{children}<div className="gap" /></>}
    </div>
  );
}
// What we collect: name and purpose show, a tap lists the exact items
function NoticeTable({ tr, rows }) {
  const T = tr || ((a) => a);
  return <Slab>{(rows || NOTICE_ROWS).map(([, en, hi, why, whyHi, items, itemsHi, pic]) => <NoticeFold key={en} pic={pic} title={T(en, hi)} say={T(why, whyHi)}><p className="small">{T(items, itemsHi)}</p></NoticeFold>)}</Slab>;
}

// ── Privacy notice and terms ──────────────────────────────────────────
// The three answers of the notice. what: eight kinds of data, the chosen one explained above them, so the keys stay where the finger is
const NOTICE_WHO = [
  ['stethoscope', 'Doctors, pharmacies, insurer', 'डॉक्टर, फ़ार्मेसी, बीमाकर्ता', 'Only what the task needs', 'केवल उतना जितना ज़रूरी'],
  ['hospital', 'Hospitals and labs', 'अस्पताल और लैब', 'Only under your ABDM consent', 'केवल आपकी ABDM सहमति पर'],
  ['people', 'Emergency contacts', 'आपातकालीन संपर्क', 'During an SOS you start', 'आपके शुरू किए SOS में'],
  ['mobile', 'Processors', 'प्रोसेसर', 'Cloud, SMS and payments, in India', 'क्लाउड, SMS और भुगतान, भारत में'],
];
const NOTICE_LONG = [
  ['records', 'Your vault', 'आपका वॉल्ट', 'Until you delete it', 'जब तक आप न हटाएँ'],
  ['stethoscope', 'Consultations', 'परामर्श', '3 years', '3 वर्ष'],
  ['receipt', 'Invoices', 'बिल', 'As tax law requires', 'कर कानून अनुसार'],
  ['lock', 'Security logs', 'सुरक्षा लॉग', '1 year', '1 वर्ष'],
];
const NOTICE_PARTS = {
  what: ['records', 'What we take', 'क्या लेते हैं', 'What we collect, and why', 'हम क्या लेते हैं, और क्यों'],
  who: ['people', 'Who gets it', 'किसे मिलता है', 'Who receives it', 'यह किसे मिलता है'],
  long: ['clock', 'How long', 'कब तक', 'How long we keep it', 'हम इसे कब तक रखते हैं'],
};
function NoticeSheet({ part, tr, onClose }) {
  const [at, setAt] = useRtState(1), [, en, hi, why, whyHi, items, itemsHi] = NOTICE_ROWS[at], [, , , title, titleHi] = NOTICE_PARTS[part];
  return (
    <BottomSheet title={tr(title, titleHi)} onClose={onClose} foot={<MButton variant="quiet" block onClick={onClose}>{tr('Close', 'बंद करें')}</MButton>}>
      {part === 'what' && <>
        <div className="stack s" role="status"><p className="strong">{tr(en, hi)}</p><p>{tr(why, whyHi)}</p><p className="small muted">{tr(items, itemsHi)}</p></div>
        <div className="gap-l" />
        <Keys items={NOTICE_ROWS.map((r, i) => ({ obj: r[7], label: tr(r[8], r[9]), on: at === i, aria: `${tr(r[8], r[9])}. ${tr(r[1], r[2])}: ${tr(r[3], r[4])}. ${tr(r[5], r[6])}`, onClick: () => setAt(i) }))} />
      </>}
      {part === 'who' && NOTICE_WHO.map(([pic, t, tHi, s, sHi]) => <MRow key={t} pic={pic} title={tr(t, tHi)} sub={tr(s, sHi)} />)}
      {part === 'long' && NOTICE_LONG.map(([pic, t, tHi, v, vHi]) => <MRow key={t} pic={pic} title={tr(t, tHi)} value={tr(v, vHi)} />)}
    </BottomSheet>
  );
}
function NoticePrivacy({ nav, tr, onOpen }) {
  const guest = ['splash', 'confirm', 'abhaCreate'].some((k) => nav.stackKeys().includes(k));   // not signed in yet
  const complain = { obj: 'letter', label: tr('Complain', 'शिकायत करें'), onClick: () => nav.push('grievance') };
  return (
    <>
      <Moment small obj="shield" title={tr('Never sold. No ads.', 'कभी बेचा नहीं जाता। कोई विज्ञापन नहीं।')} />
      <div className="gap-l" />
      <Keys big items={Object.entries(NOTICE_PARTS).map(([key, [obj, en, hi, title, titleHi]]) => ({ obj, label: tr(en, hi), aria: `${tr(en, hi)}: ${tr(title, titleHi)}`, onClick: () => onOpen(key) }))} />
      <SectionLabel>{tr('Your choices', 'आपके विकल्प')}</SectionLabel>
      {guest ? <Slab><MRow pic="letter" title={complain.label} onClick={complain.onClick} /></Slab> : <Slab>
        <MRow pic="scales" title={tr('Your data rights', 'आपके डेटा अधिकार')} onClick={() => nav.push('dataRights')} />
        <MRow pic="key" title={tr('Withdraw a consent', 'सहमति वापस लें')} onClick={() => nav.push('privacy')} />
        <MRow pic="letter" title={complain.label} onClick={complain.onClick} />
      </Slab>}
      <p className="small muted center gap-t">{tr('We ask again before any new use.', 'नए उपयोग से पहले हम दोबारा पूछते हैं।')}<br />{tr('Notice v3.0, DPDP Act, 2023', 'सूचना v3.0, DPDP अधिनियम, 2023')}</p>
    </>
  );
}
const TERMS = [
  ['stethoscope', 'Doctors are independent', 'डॉक्टर स्वतंत्र हैं', 'They are registered practitioners. An online visit can’t replace a physical exam.', 'वे पंजीकृत चिकित्सक हैं। ऑनलाइन परामर्श शारीरिक जाँच का विकल्प नहीं।'],
  ['shop', 'Sold by licensed pharmacies', 'लाइसेंसधारी फ़ार्मेसी से बिक्री', 'Licensed pharmacies sell the medicines. Rx items need a prescription.', 'दवाएँ लाइसेंसधारी फ़ार्मेसी बेचती हैं। Rx दवाओं के लिए पर्चा ज़रूरी।'],
  ['heartmonitor', 'Scores are not a diagnosis', 'स्कोर निदान नहीं हैं', 'They are wellness insights.', 'वे वेलनेस संकेत हैं।'],
  ['receipt', 'Fees show before you pay', 'शुल्क भुगतान से पहले दिखता है', 'Fees and refunds are both shown before you pay.', 'शुल्क और रिफ़ंड दोनों भुगतान से पहले दिखते हैं।'],
  ['people', '18 or older', '18 या अधिक', 'A parent or guardian manages a child’s account.', 'बच्चे का खाता माता-पिता या अभिभावक संभालते हैं।'],
];
function NoticeTerms({ tr }) {
  return (
    <>
      <Moment small obj="phone" title={tr('In an emergency, call 112', 'आपात स्थिति में 112 पर कॉल करें')}><p>{tr('This is not an emergency service.', 'यह आपातकालीन सेवा नहीं है।')}</p></Moment>
      <div className="gap-l" />
      <Slab>{TERMS.map(([pic, t, tHi, more, moreHi]) => <NoticeFold key={t} pic={pic} title={tr(t, tHi)}><p className="small">{tr(more, moreHi)}</p></NoticeFold>)}</Slab>
    </>
  );
}
function ScreenPrivacyNotice({ nav, params }) {
  const A = useAbha(), { tr } = A, [tab, setTab] = useRtState((params && params.tab) || 'privacy'), terms = tab === 'terms', [part, setPart] = useRtState(null);   // what | who | long
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Privacy and terms', 'गोपनीयता और शर्तें')} trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <MSeg label={tr('Which text', 'कौन सा पाठ')} options={[{ value: 'privacy', label: tr('Privacy', 'गोपनीयता') }, { value: 'terms', label: tr('Terms', 'शर्तें') }]} value={tab} onChange={setTab} />
        <div className="gap-s" />
        {terms ? <NoticeTerms tr={tr} /> : <NoticePrivacy nav={nav} tr={tr} onOpen={setPart} />}
      </div>
      {terms && <Foot note={tr('Governed by the laws of India', 'भारत के कानूनों के अधीन')}><MButton variant="secondary" block onClick={() => nav.toast(tr('Full terms open as a PDF', 'पूरी शर्तें PDF में खुलती हैं'), 'file-earmark-text')}>{tr('Read the full terms', 'पूरी शर्तें पढ़ें')}</MButton></Foot>}
      {part && <NoticeSheet part={part} tr={tr} onClose={() => setPart(null)} />}
    </>
  );
}

// ── Asks before anything that can't be taken back ─────────────────────
function ConfirmSheet({ title, sub, confirmLabel, onConfirm, onClose, children }) {
  return (
    <BottomSheet title={title} sub={sub} onClose={onClose} foot={<div className="stack s">
      <MButton variant="danger" block onClick={onConfirm}>{confirmLabel}</MButton>
      <MButton variant="quiet" block onClick={onClose}>Cancel</MButton>
    </div>}>{children}</BottomSheet>
  );
}

// Delete account: what goes, what the law makes us keep, then confirm
function DeleteAccountSheet({ nav, onClose }) {
  const A = useAbha(), [ok, setOk] = useRtState(false);
  const erase = () => { if (window.NetSim.offline) { nav.toast('You are offline. Nothing was deleted', 'cloud-slash'); return; } A.consents.forEach((c) => A.revoke(c.id)); A.setLinked(false); window.DB.RIGHTS = null; onClose(); nav.reset('splash'); nav.toast(`Account closed. Erased on ${rtDue(14)}, ref ${rtRef('ER')}`); };
  return (
    <BottomSheet title="Delete your account?" sub="Records, medicines, contacts and settings go. It can’t be undone." onClose={onClose} foot={<div className="stack s">
      <MButton variant="danger" block disabled={!ok} onClick={erase}>Delete my account</MButton>
      <MButton variant="quiet" block onClick={onClose}>Keep my account</MButton>
    </div>}>
      <div className="stack">
        <Signs items={[{ obj: 'clock', t: 'Erased after 14 days' }, { obj: 'scales', t: 'Law keeps some records' }, { obj: 'shield', t: 'Your ABHA stays' }]} />
        <MDisclosure label="What this means"><Points items={[
          ['clock', 'It closes now and is erased after 14 days. Sign in before then to cancel.'],
          ['archive', 'Kept by law, locked and unused: consultations 3 years, invoices, logs 1 year.'],
          ['link-45deg', 'Your ABHA stays with the NHA. We only unlink it.'],
          ['share', 'All shares, consents and use of your health data end.'],
        ]} /></MDisclosure>
        <MButton variant="secondary" block icon="download" onClick={() => nav.toast('Preparing your data as PDF and FHIR R4', 'download')}>Download my data first</MButton>
        <MCheck on={ok} onChange={setOk} label="I understand this can’t be undone" />
      </div>
    </BottomSheet>
  );
}

// reference and due date of a tracked request
const RT_MON = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const rtDue = (days) => { const d = new Date(2026, 5, 12 + days); return `${d.getDate()} ${RT_MON[d.getMonth()]} ${d.getFullYear()}`; };
let rtSeq = 4120;
const rtRef = (p) => `${p}-${++rtSeq}`;

// ── Your data rights ──────────────────────────────────────────────────
function NomineeSheet({ nav, nominee, setNominee, onClose }) {
  const { CONTACTS } = window.DB, [pick, setPick] = useRtState(nominee || CONTACTS[0].name);
  const save = (name, words) => { setNominee(name); onClose(); nav.toast(words, 'person-check'); };
  return (
    <BottomSheet title="Choose a nominee" sub="Uses your data rights if you die or can’t act. Change it any time." onClose={onClose} foot={<div className="stack s">
      <MButton block disabled={pick === nominee} onClick={() => save(pick, `${pick} is now your nominee`)}>Choose {pick}</MButton>
      {nominee && <MButton variant="quiet" red block onClick={() => save(null, 'Nominee removed')}>Remove nominee</MButton>}
    </div>}>
      <div role="radiogroup" aria-label="Nominee">{CONTACTS.map(c => <MRow key={c.name} lead={<Avatar name={c.name}>{c.initials}</Avatar>} title={c.name} sub={c.rel} picked={pick === c.name} onClick={() => setPick(c.name)} />)}</div>
    </BottomSheet>
  );
}

function ScreenDataRights({ nav, params }) {
  const A = useAbha(), [sheet, setSheet] = useRtState((params && params.erase) ? 'erase' : null), close = () => setSheet(null);
  const [, redraw] = useRtState(0), mine = window.DB.RIGHTS || { nominee: null, reqs: [] }, { nominee, reqs } = mine, keep = (x) => { window.DB.RIGHTS = { ...(window.DB.RIGHTS || mine), ...x }; redraw(n => n + 1); }, setNominee = (n) => keep({ nominee: n });   // kept when you leave the page
  const ask = (kind, days) => {
    if (window.NetSim.offline) { nav.toast('You are offline. Nothing was asked for', 'cloud-slash'); return; }
    const r = { ref: rtRef('DR'), kind, due: rtDue(days) };
    keep({ reqs: [r, ...(window.DB.RIGHTS || mine).reqs] });
    nav.toast(`${kind} due by ${r.due}`);
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Your data rights" />
      <div className="scroll">
        {reqs.length > 0 && <><SectionLabel>On its way by</SectionLabel><Slab>{reqs.map((r) => <MRow key={r.ref} lead={<Leaf {...window.DB.leafOf(r.due)} />} title={r.kind} sub={<><span className="sr">Due by {r.due}, </span>Ref {r.ref}</>} />)}</Slab><div className="gap-l" /></>}
        <p className="center muted">Free. It never affects your care.</p>
        <div className="gap-l" />
        <Keys big items={[
          { obj: 'records', label: 'See', s: 'Your data', aria: 'See your data: what we hold and who received it', onClick: () => setSheet('summary') },
          { obj: 'pdf', label: 'Download', s: 'In 2 days', aria: 'Download my data, in 2 days, as PDF and FHIR R4', onClick: () => ask('Data export', 2) },
          { obj: 'idcard', label: 'Correct', s: 'Your details', onClick: () => nav.push('account') },
          { obj: 'key', label: 'Withdraw', s: 'A consent', onClick: () => nav.push('privacy') },
          { obj: 'people', label: 'Nominee', s: nominee || 'Not chosen', aria: `Nominee: ${nominee || 'Not chosen'}. Acts only if you die or can’t`, onClick: () => setSheet('nominee') },
          { obj: 'bin', label: 'Erase', s: 'For good', tone: 'bad', aria: 'Erase my data, for good. Closes your account and vault', onClick: () => setSheet('erase') },
        ]} />
        <div className="gap-l" />
        <Slab>
          <MRow pic="shield" title="Privacy notice" onClick={() => nav.push('privacyNotice')} />
          <MRow pic="letter" title="Grievance Officer" value="15 days" ariaLabel="Grievance Officer, answers within 15 days" onClick={() => nav.push('grievance')} />
        </Slab>
      </div>

      {sheet === 'summary' && (
        <BottomSheet title="What we hold about you" onClose={close} foot={<div className="stack s">
          <MButton block onClick={() => { close(); ask('Data summary', 7); }}>Send me the full copy</MButton>
          <MButton variant="quiet" block onClick={() => { close(); nav.push('accessLog'); }}>Who saw my records</MButton>
        </div>}>
          <Facts items={[['286', 'records'], ['9', 'medicines'], [A.linked ? A.consents.length : 0, 'ABHA consents']]} />
          <div className="gap" />
          <MRow pic="user" title="Profile" sub="Name, date of birth, sex, mobile, email, address" />
          <MRow pic="idcard" title="ABHA" sub={A.linked ? `${A.facilities.length} hospitals and labs linked` : 'Not linked'} />
          <MRow pic="share" title="Shared with" sub="Dr. Amita Rao, Sample Health, Maple Pharmacy" />
          <MRow pic="mobile" title="Processors" sub="Cloud, SMS and payment partners in India" />
        </BottomSheet>
      )}
      {sheet === 'nominee' && <NomineeSheet nav={nav} nominee={nominee} setNominee={setNominee} onClose={close} />}
      {sheet === 'erase' && <DeleteAccountSheet nav={nav} onClose={close} />}
    </>
  );
}

// ── Complaints ────────────────────────────────────────────────────────
const RT_LADDER = [   // [object, who, what for, number to call]
  ['shield', 'Data Protection Board', 'Use of your data'],
  ['idcard', 'ABDM grievance portal', 'ABHA and consents', '14477'],
  ['stethoscope', 'State Medical Council or NMC', 'A doctor'],
  ['shop', 'State Drugs Control', 'A pharmacy or medicine'],
  ['insurance', 'IRDAI Bima Bharosa', 'An insurance claim'],
  ['bag', 'National Consumer Helpline', 'Orders and refunds', '1915'],
];
// the longest it takes, each ring drawn against the 90 days
const RT_TIMES = [['24', 'hours', 1, 'Confirmed'], ['15', 'days', 15, 'Resolved'], ['90', 'days', 90, 'Data requests']];
function ScreenGrievance({ nav }) {
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Make a complaint" />
      <div className="scroll">
        <Way at={.5} ride="letter" from={{ name: 'You', t: 'You' }} to={{ icon: 'person-badge', t: <>Grievance Officer<br /><span className="small muted">To be added</span></> }} label="You write to our Grievance Officer in India. Name, email, phone and address are to be added" />
        <div className="gap" />
        <h2 className="say center">Write to us first</h2>
        <p className="muted center">It never affects your care.</p>
        <SectionLabel>At the latest</SectionLabel>
        <Rings items={RT_TIMES.map(([n, u, value, label]) => ({ n, u, value, max: 90, label, aria: `${label} within ${n} ${u}` }))} />
        <SectionLabel>Not resolved?</SectionLabel>
        <Slab>{RT_LADDER.map(([pic, t, s, call]) => <MRow key={t} pic={pic} title={t} sub={s} value={call} />)}</Slab>
        <p className="small muted center gap-t">The Grievance Officer also answers for data protection.</p>
      </div>
      <Foot><div className="btns">
        <MButton onClick={() => nav.push('supportChat', { topic: 'Grievance' })}>Raise a grievance</MButton>
        <MIconBtn icon="envelope" ariaLabel="Email the Grievance Officer" onClick={() => nav.toast('Your email app opens with the reference attached', 'envelope')} />
      </div></Foot>
    </>
  );
}

Object.assign(window, { NOTICE_ROWS, NoticeTable, ScreenPrivacyNotice, ScreenDataRights, ScreenGrievance, DeleteAccountSheet, ConfirmSheet });

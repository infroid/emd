// screens_rights.jsx: India data protection (DPDP Act 2023, Rules 2025).
//   PrivacyNotice: the itemised notice, data and purpose, in English and Hindi, and the terms
//   DataRights: see, correct, erase, withdraw, nominate. Each request gets a reference and a due date
//   Grievance: who to write to, how long it takes, where to go next
//   DeleteAccountSheet, ConfirmSheet: what destroys something always asks first

const { useState: useRtState } = React;

// Itemised notice: [icon, category (en, hi), purpose (en, hi), data items (en, hi)]
const NOTICE_ROWS = [
  ['person-vcard', 'Identity and contact', 'पहचान और संपर्क', 'Create your account and reach you', 'खाता बनाने और आपसे संपर्क के लिए',
    'Name, date of birth, sex, mobile, email, address', 'नाम, जन्म तिथि, लिंग, मोबाइल, ईमेल, पता'],
  ['file-earmark-medical', 'Health records', 'स्वास्थ्य रिकॉर्ड', 'Store them and show only who you choose', 'सुरक्षित रखने और केवल आपके चुने लोगों को दिखाने के लिए',
    'Reports, prescriptions, vitals, allergies and conditions you add or link', 'रिपोर्ट, पर्चे, वाइटल, एलर्जी और बीमारियाँ, जो आप जोड़ें'],
  ['link-45deg', 'ABHA details', 'ABHA विवरण', 'Fetch records over ABDM, with consent', 'सहमति से ABDM पर रिकॉर्ड लाने के लिए',
    'ABHA number and address, linked hospitals and labs, consent records', 'ABHA नंबर और पता, जुड़े अस्पताल और लैब, सहमति रिकॉर्ड'],
  ['camera-video', 'Consultations', 'परामर्श', 'Run online visits. Recording needs a separate consent', 'ऑनलाइन परामर्श के लिए। रिकॉर्डिंग अलग सहमति से',
    'Bookings, chat, consultation notes, e-prescriptions', 'बुकिंग, चैट, परामर्श नोट, ई-पर्चे'],
  ['bag-check', 'Medicine orders', 'दवा ऑर्डर', 'Shared with the pharmacy you pick', 'आपकी चुनी फ़ार्मेसी के साथ साझा',
    'Prescriptions, items, delivery address', 'पर्चे, दवाएँ, डिलीवरी पता'],
  ['credit-card-2-front', 'Payments and insurance', 'भुगतान और बीमा', 'Take payment and file claims', 'भुगतान लेने और क्लेम भेजने के लिए',
    'Payment references (never card or UPI PINs), policy details, claims', 'भुगतान संदर्भ (कार्ड या UPI पिन कभी नहीं), पॉलिसी, क्लेम'],
  ['geo-alt', 'Location', 'स्थान', 'Only during SOS or a nearby search', 'केवल SOS या पास की खोज में',
    'Your position while an SOS is active or you search nearby', 'SOS के दौरान या पास की खोज में आपकी स्थिति'],
  ['phone', 'Device and security logs', 'डिवाइस और सुरक्षा लॉग', 'Keep your account secure. Kept 1 year', 'खाते की सुरक्षा के लिए। 1 वर्ष तक',
    'Device model, app version, IP address, access logs', 'डिवाइस मॉडल, ऐप संस्करण, IP पता, एक्सेस लॉग'],
];

// A row that opens in place: its name and the sentence that matters always show
function NoticeFold({ title, say, children }) {
  const [open, setOpen] = useRtState(false);
  return (
    <div>
      <button type="button" className="row" aria-expanded={open} onClick={() => setOpen(!open)}>
        <span className="m"><span className="t">{title}</span><span className="s">{say}</span></span><I name={open ? 'chevron-up' : 'chevron-down'} className="chev" />
      </button>
      {open && <>{children}<div className="gap" /></>}
    </div>
  );
}
// what, and one or two lines about it
function NoticeLines({ items }) {
  return <div className="stack">{items.map(([what, say, more]) => <p key={what} className="small"><b className="strong">{what}</b><br />{say}{more && <><br /><span className="muted">{more}</span></>}</p>)}</div>;
}
// What we collect: name and purpose show, a tap lists the exact items
function NoticeTable({ tr, rows }) {
  const T = tr || ((a) => a);
  return <Slab>{(rows || NOTICE_ROWS).map(([, en, hi, why, whyHi, items, itemsHi]) => <NoticeFold key={en} title={T(en, hi)} say={T(why, whyHi)}><p className="small">{T(items, itemsHi)}</p></NoticeFold>)}</Slab>;
}

// ── Privacy notice and terms ──────────────────────────────────────────
function NoticePrivacy({ nav, tr }) {
  const guest = ['splash', 'confirm', 'abhaCreate'].some((k) => nav.stackKeys().includes(k));   // not signed in yet
  return (
    <>
      <h2 className="say">{tr('Never sold. No ads.', 'कभी बेचा नहीं जाता। कोई विज्ञापन नहीं।')}</h2>
      <p className="muted">{tr('Open a line to see the details.', 'विवरण देखने के लिए पंक्ति खोलें।')}</p>
      <div className="gap-l" />
      <Slab>
        <NoticeFold title={tr('What we collect, and why', 'हम क्या लेते हैं, और क्यों')} say={tr(`${NOTICE_ROWS.length} kinds of data, each with its reason`, `${NOTICE_ROWS.length} तरह का डेटा, हर एक का कारण`)}>
          <NoticeLines items={NOTICE_ROWS.map(([, en, hi, why, whyHi, items, itemsHi]) => [tr(en, hi), tr(why, whyHi), tr(items, itemsHi)])} />
        </NoticeFold>
        <NoticeFold title={tr('Who receives it', 'यह किसे मिलता है')} say={tr('Care providers, insurer, SOS contacts, processors', 'इलाज करने वाले, बीमाकर्ता, SOS संपर्क, प्रोसेसर')}>
          <NoticeLines items={[
            [tr('Doctors, pharmacies, insurer', 'डॉक्टर, फ़ार्मेसी, बीमाकर्ता'), tr('Only what the task needs', 'केवल उतना जितना ज़रूरी')],
            [tr('Hospitals and labs', 'अस्पताल और लैब'), tr('Only under your ABDM consent', 'केवल आपकी ABDM सहमति पर')],
            [tr('Emergency contacts', 'आपातकालीन संपर्क'), tr('During an SOS you start', 'आपके शुरू किए SOS में')],
            [tr('Processors', 'प्रोसेसर'), tr('Cloud, SMS and payments, in India', 'क्लाउड, SMS और भुगतान, भारत में')],
          ]} />
        </NoticeFold>
        <NoticeFold title={tr('How long we keep it', 'हम इसे कब तक रखते हैं')} say={tr('Your vault, until you delete it', 'आपका वॉल्ट, जब तक आप न हटाएँ')}>
          <NoticeLines items={[
            [tr('Your vault', 'आपका वॉल्ट'), tr('Until you delete it', 'जब तक आप न हटाएँ')],
            [tr('Consultation records', 'परामर्श रिकॉर्ड'), tr('3 years', '3 वर्ष')],
            [tr('Invoices', 'बिल'), tr('As tax law requires', 'कर कानून अनुसार')],
            [tr('Security logs', 'सुरक्षा लॉग'), tr('1 year', '1 वर्ष')],
          ]} />
        </NoticeFold>
      </Slab>
      <SectionLabel>{tr('Your choices', 'आपके विकल्प')}</SectionLabel>
      <Slab>
        {!guest && <><MRow title={tr('Your data rights', 'आपके डेटा अधिकार')} sub={tr('See, correct, erase, nominate', 'देखें, सुधारें, मिटाएँ, नामित करें')} onClick={() => nav.push('dataRights')} />
        <MRow title={tr('Withdraw a consent', 'सहमति वापस लें')} sub={tr('Research, sharing, or all of it', 'शोध, साझाकरण, या सब कुछ')} onClick={() => nav.push('privacy')} /></>}
        <MRow title={tr('Complain', 'शिकायत करें')} sub={tr('Grievance Officer, then the Data Protection Board', 'शिकायत अधिकारी, फिर डेटा संरक्षण बोर्ड')} onClick={() => nav.push('grievance')} />
      </Slab>
      <p className="small muted gap-t">{tr('Notice v3.0, DPDP Act, 2023. We ask again before any new use.', 'सूचना v3.0, DPDP अधिनियम, 2023। नए उपयोग से पहले दोबारा पूछते हैं।')}</p>
    </>
  );
}
function NoticeTerms({ tr }) {
  const line = (icon, b, bHi, text, textHi) => [icon, <><b className="strong">{tr(b, bHi)}</b> <span className="muted">{tr(text, textHi)}</span></>];
  return (
    <>
      <h2 className="say">{tr('In an emergency, call 112', 'आपात स्थिति में 112 पर कॉल करें')}</h2>
      <p className="muted">{tr('This is not an emergency service.', 'यह आपातकालीन सेवा नहीं है।')}</p>
      <div className="gap-l" />
      <Points items={[
        line('person-badge', 'Doctors are independent.', 'डॉक्टर स्वतंत्र हैं।', 'They are registered practitioners. An online visit can’t replace a physical exam.', 'वे पंजीकृत चिकित्सक हैं। ऑनलाइन परामर्श शारीरिक जाँच का विकल्प नहीं।'),
        line('pill', 'Licensed pharmacies sell the medicines.', 'दवाएँ लाइसेंसधारी फ़ार्मेसी बेचती हैं।', 'Rx items need a prescription.', 'Rx दवाओं के लिए पर्चा ज़रूरी।'),
        line('graph-up', 'Scores are wellness insights,', 'स्कोर वेलनेस संकेत हैं,', 'not a diagnosis.', 'निदान नहीं।'),
        line('receipt', 'Fees and refunds', 'शुल्क और रिफ़ंड', 'are shown before you pay.', 'भुगतान से पहले दिखते हैं।'),
        line('person-lock', '18 or older.', '18 या अधिक।', 'A parent or guardian manages a child’s account.', 'बच्चे का खाता माता-पिता या अभिभावक संभालते हैं।'),
      ]} />
    </>
  );
}
function ScreenPrivacyNotice({ nav, params }) {
  const A = useAbha(), { tr } = A, [tab, setTab] = useRtState((params && params.tab) || 'privacy'), terms = tab === 'terms';
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Privacy and terms', 'गोपनीयता और शर्तें')} trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        <MSeg label={tr('Which text', 'कौन सा पाठ')} options={[{ value: 'privacy', label: tr('Privacy notice', 'गोपनीयता सूचना') }, { value: 'terms', label: tr('Terms of use', 'उपयोग की शर्तें') }]} value={tab} onChange={setTab} />
        <div className="gap-l" />
        {terms ? <NoticeTerms tr={tr} /> : <NoticePrivacy nav={nav} tr={tr} />}
      </div>
      {terms && <Foot note={tr('Governed by the laws of India', 'भारत के कानूनों के अधीन')}><MButton variant="secondary" block onClick={() => nav.toast(tr('Full terms open as a PDF', 'पूरी शर्तें PDF में खुलती हैं'), 'file-earmark-text')}>{tr('Read the full terms', 'पूरी शर्तें पढ़ें')}</MButton></Foot>}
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
    <BottomSheet title="Delete your account?" sub="Erases your vault, medicines, contacts and settings. It can’t be undone." onClose={onClose} foot={<div className="stack s">
      <MButton variant="danger" block disabled={!ok} onClick={erase}>Delete my account</MButton>
      <MButton variant="quiet" block onClick={onClose}>Keep my account</MButton>
    </div>}>
      <div className="stack">
        <Points items={[
          ['clock', 'It closes now and is erased after 14 days. Sign in before then to cancel.'],
          ['archive', 'Kept by law, locked and unused: consultations 3 years, invoices, logs 1 year.'],
          ['link-45deg', 'Your ABHA stays with the NHA. We only unlink it.'],
          ['share', 'All shares and consents end.'],
        ]} />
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
      <div role="radiogroup" aria-label="Nominee">{CONTACTS.map(c => <MRow key={c.name} lead={<Avatar>{c.initials}</Avatar>} title={c.name} sub={c.rel} picked={pick === c.name} onClick={() => setPick(c.name)} />)}</div>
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
        {reqs.length > 0 && <><SectionLabel>In progress</SectionLabel><Slab>{reqs.map((r) => <MRow key={r.ref} icon="clock" title={r.kind} sub={`Due by ${r.due}, ref ${r.ref}`} />)}</Slab><div className="gap-l" /></>}
        <Slab>
          <MRow icon="eye" title="See what we hold" sub="And who received it" onClick={() => setSheet('summary')} />
          <MRow icon="download" title="Download my data" sub="PDF and FHIR R4, within 2 days" onClick={() => ask('Data export', 2)} />
          <MRow icon="pencil" title="Correct or update" sub="Opens your account details" onClick={() => nav.push('account')} />
          <MRow icon="x-circle" title="Withdraw a consent" sub="Research, sharing, or all of it" onClick={() => nav.push('privacy')} />
          <MRow icon="person-check" title={nominee ? 'Your nominee' : 'Choose a nominee'} sub={`${nominee ? `${nominee}, acts` : 'Acts'} only if you die or can’t`} onClick={() => setSheet('nominee')} />
          <MRow icon="trash3" title="Erase my data" sub="Closes your account and vault" danger onClick={() => setSheet('erase')} />
        </Slab>
        <p className="small muted gap-t">Free to use, and it never affects your care. Each request gets a reference and a due date.</p>
        <SectionLabel>More</SectionLabel>
        <Slab>
          <MRow icon="file-earmark-text" title="Privacy notice" sub="What we collect and why" onClick={() => nav.push('privacyNotice')} />
          <MRow icon="chat-left-text" title="Grievance Officer" sub="Answered within 15 days" onClick={() => nav.push('grievance')} />
        </Slab>
      </div>

      {sheet === 'summary' && (
        <BottomSheet title="What we hold about you" sub="The full copy arrives as a download" onClose={close} foot={<div className="stack s">
          <MButton block onClick={() => { close(); ask('Data summary', 7); }}>Send me the full summary</MButton>
          <MButton variant="quiet" block onClick={() => { close(); nav.push('accessLog'); }}>Who saw my records</MButton>
        </div>}>
          <KV rows={[
            ['Profile', 'Name, date of birth, sex, mobile, email, address'],
            ['Vault', '286 records, 9 medicines'],
            ['ABHA', A.linked ? `${A.facilities.length} hospitals and labs, ${A.consents.length} active consents` : 'Not linked'],
            ['Shared with', 'Dr. Amita Rao, Sample Health, Maple Pharmacy'],
            ['Processors', 'Cloud, SMS and payment partners in India'],
          ]} />
        </BottomSheet>
      )}
      {sheet === 'nominee' && <NomineeSheet nav={nav} nominee={nominee} setNominee={setNominee} onClose={close} />}
      {sheet === 'erase' && <DeleteAccountSheet nav={nav} onClose={close} />}
    </>
  );
}

// ── Complaints ────────────────────────────────────────────────────────
const RT_LADDER = [
  ['Data Protection Board of India', 'How your personal data was used'],
  ['ABDM grievance portal', 'ABHA, linked records and consents', '14477'],
  ['State Medical Council or NMC', 'A doctor’s conduct or advice'],
  ['State Drugs Control Department', 'A pharmacy or a medicine'],
  ['IRDAI Bima Bharosa', 'An insurance claim'],
  ['National Consumer Helpline', 'Orders, payments and refunds', '1915'],
];
function ScreenGrievance({ nav }) {
  const todo = <span className="muted">To be added</span>;   // the owner fills these in before launch
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Make a complaint" />
      <div className="scroll">
        <h2 className="say">Write to us first</h2>
        <p className="muted">Complaining never affects your care.</p>
        <SectionLabel>The longest it takes</SectionLabel>
        <Facts items={[['24 hours', 'to confirm'], ['15 days', 'to resolve'], ['90 days', 'data requests']]} />
        <SectionLabel>Grievance Officer, India</SectionLabel>
        <Slab><KV rows={[['Name', todo], ['Email', todo], ['Phone', todo], ['Address', todo]]} /></Slab>
        <p className="small muted gap-t">Also the contact for data protection.</p>
        <SectionLabel>If we don’t resolve it</SectionLabel>
        <Slab>{RT_LADDER.map(([t, s, call]) => <MRow key={t} title={t} sub={s} value={call} />)}</Slab>
      </div>
      <Foot><div className="btns">
        <MButton onClick={() => nav.push('supportChat', { topic: 'Grievance' })}>Raise a grievance</MButton>
        <MIconBtn icon="envelope" ariaLabel="Email the Grievance Officer" onClick={() => nav.toast('Your email app opens with the reference attached', 'envelope')} />
      </div></Foot>
    </>
  );
}

Object.assign(window, { NOTICE_ROWS, NoticeTable, ScreenPrivacyNotice, ScreenDataRights, ScreenGrievance, DeleteAccountSheet, ConfirmSheet });

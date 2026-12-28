// screens_abha_consent.jsx: who asks to see your records, who can see them now, and what ended.
// Every decision leads with plain words; the raw IDs and the artefact sit under Details and IDs.

const { useState: useCoState } = React;

// ── Words for what the consent manager sends ──────────────────────────
// purpose → its name in Hindi, and why in plain words
const CO_PURPOSES = {
  'Care Management': ['देखभाल प्रबंधन', 'For your ongoing care', 'आपकी चल रही देखभाल के लिए'],
  'Break the Glass': ['आपातकालीन पहुँच', 'For emergency treatment right now', 'तत्काल आपातकालीन इलाज के लिए'],
  'Self Requested': ['स्वयं का अनुरोध', 'You asked for this yourself', 'यह आपने स्वयं माँगा'],
  'Second Opinion': ['दूसरी राय', 'For a second opinion', 'आपको दूसरी राय देने के लिए'],
  'Healthcare Payment': ['स्वास्थ्य भुगतान', 'For your insurance claim', 'आपके बीमा क्लेम के लिए'],
  'Insurance Claim': ['बीमा क्लेम', 'For your insurance claim', 'आपके बीमा क्लेम के लिए'],
  'Public Health': ['सार्वजनिक स्वास्थ्य', 'For public health reporting', 'सार्वजनिक स्वास्थ्य रिपोर्टिंग के लिए'],
};
const coPurpose = (p, tr) => tr(p, (CO_PURPOSES[p] || [p])[0]);
const coWhy = (p, tr) => { const w = CO_PURPOSES[p]; return w ? tr(w[1], w[2]) : p; };
const CO_HI = { Doctor: 'डॉक्टर', Insurer: 'बीमाकर्ता', Hospital: 'अस्पताल', App: 'ऐप', Stopped: 'रोका गया', Denied: 'अस्वीकृत', Expired: 'समाप्त' };
const coWord = (w, tr) => tr(w, CO_HI[w]);
const CO_COUNTS = [['just now', 'अभी'], ['Yesterday', 'कल'], [/^in (.+)/, '$1 में'], [/ ago$/, ' पहले'], [/ days?/, ' दिन'], [/ months?/, ' माह'], [/ year/, ' वर्ष'], [/ h\b/, ' घंटे']];
const coWhen = (s, tr) => tr(s, CO_COUNTS.reduce((t, [a, b]) => t.replace(a, b), s));   // '2 h ago', 'in 22 days', '30 days'
const coKinds = (n, tr) => tr(`${n} ${n === 1 ? 'kind' : 'kinds'} of record`, `${n} प्रकार के रिकॉर्ड`);

// The recall rule, stated the same way everywhere
const coRecall = (tr) => tr('Stopping can’t undo what was seen or saved.', 'रोकने पर भी देखा या सहेजा डेटा वापस नहीं आता।');

// Each kind of record has its picture
const coPic = (t) => (window.DB.HI_TYPES[t] || {}).obj || 'report';

// The time left as a ring: the number, its unit, and how much of the whole time since you gave consent that is
const CO_UNITS = { hour: ['hours', 'h', 'घंटे'], day: ['days', 'days', 'दिन'], month: ['months', 'mo', 'माह'], year: ['years', 'yr', 'वर्ष'] };
function coLeft(c, tr, short) {
  const [, n, unit] = /(\d+) (hour|day|month|year)/.exec(c.expires) || [0, 0, 'day'], [long, abbr, hi] = CO_UNITS[unit], since = window.DB.readDay(c.grantedOn);
  const days = n * { hour: 1 / 24, day: 1, month: 30, year: 365 }[unit], gone = since ? Math.floor((window.DB.now() - since) / 864e5) : 0;
  return { n, u: tr(short ? abbr : +n === 1 ? long.slice(0, -1) : long, hi), value: days, max: days + gone };
}

// Which registry a requester is verified against (mirrors buildArtefact IDs).
// Doctors resolve through DB.docCred, the one registration record per clinician.
// Returns null when a doctor has no verified registration: the screen then says so.
const requesterVerify = (item, tr) => {
  if (item.kind === 'Doctor') {
    const cred = window.DB.docCred(item.requester || item.grantedTo);
    if (!cred) return null;
    return { line: tr(`Verified with NMC, ${cred.verifiedOn}`, `NMC से सत्यापित, ${cred.verifiedOn}`), full: tr(`${window.DB.NMC_LINE}, last checked ${cred.verifiedOn}`, `${window.DB.NMC_LINE_HI}, अंतिम जाँच ${cred.verifiedOn}`), idLabel: tr('Medical registration', 'चिकित्सा पंजीकरण'), id: `${cred.reg}, ${cred.council}` };
  }
  if (item.kind !== 'Hospital') return null;   // only a health facility can stand in the facility registry
  return { line: tr('Verified in the ABDM facility registry', 'ABDM सुविधा रजिस्ट्री से सत्यापित'), full: tr('Verified against the ABDM Health Facility Registry', 'ABDM स्वास्थ्य सुविधा रजिस्ट्री से सत्यापित'), idLabel: tr('HFR facility ID', 'HFR सुविधा ID'), id: 'HFR-IN2710004521' };
};
function ConsentVerified({ rv }) {
  const { tr } = useAbha();
  return rv ? <MBanner icon="patch-check">{rv.line}</MBanner>
    : <MBanner tone="warn" title={tr('Not verified', 'असत्यापित')}>{tr('No official register confirms who this is.', 'किसी आधिकारिक रजिस्टर से इनकी पुष्टि नहीं हुई।')}</MBanner>;
}

// ── Consent: waiting, active, ended ───────────────────────────────────
function ScreenAbhaConsent({ nav, params }) {
  const A = useAbha(), { tr } = A;
  const [tab, setTab] = useCoState((params && params.tab) || 'requests'), [receipt, setReceipt] = useCoState(null);
  const today = window.DB.leafOf(window.DB.dayText(window.DB.now())), who = (c) => c.requester || c.grantedTo;
  const tabs = {
    requests: { rows: A.requests, obj: 'lock', line: tr('Nothing is shared until you approve', 'आपकी स्वीकृति तक कुछ साझा नहीं होता'), none: tr('No requests waiting', 'कोई लंबित अनुरोध नहीं'), next: [tr('See who has access', 'किसके पास पहुँच है'), 'active'],
      row: (c) => ({ sub: coWhen(c.requestedOn, tr), ariaLabel: `${who(c)}, ${coWord(c.kind, tr)}, ${coWhen(c.requestedOn, tr)}`, onClick: () => nav.push('abhaConsentReq', { id: c.id }) }) },
    active: { rows: A.consents, obj: 'key', line: tr('They can see some records', 'ये कुछ रिकॉर्ड देख सकते हैं'), none: tr('No one has access', 'किसी के पास पहुँच नहीं'), next: [tr('See requests', 'अनुरोध देखें'), 'requests'],
      row: (c) => ({ sub: coKinds(c.hiTypes.length, tr), end: <Dial mini size={64} {...coLeft(c, tr)}><b className="n">{coLeft(c, tr).n}</b><span className="u">{coLeft(c, tr, true).u}</span></Dial>,
        ariaLabel: tr(`${who(c)}, ${coKinds(c.hiTypes.length, tr)}, ends ${c.expires}`, `${who(c)}, ${coKinds(c.hiTypes.length, tr)}, ${coWhen(c.expires, tr)} समाप्त`), onClick: () => nav.push('abhaConsentDetail', { id: c.id }) }) },
    history: { rows: A.history, none: tr('Nothing here yet', 'यहाँ अभी कुछ नहीं'),
      row: (c) => ({ sub: coWord(c.state, tr), end: <Leaf {...(window.DB.leafOf(c.on) || today)} />, chev: false, ariaLabel: `${who(c)}, ${coWord(c.state, tr)}, ${coWhen(c.on, tr)}`, onClick: () => setReceipt(c) }) },
  }, t = tabs[tab];
  return (
    <>
      <AbhaHead title={tr('Consent', 'सहमति')} onBack={() => nav.pop()} />
      <div className="scroll">
        <MSeg label={tr('Show', 'दिखाएँ')} value={tab} onChange={setTab} options={[
          { value: 'requests', label: `${tr('Requests', 'अनुरोध')}${A.requests.length ? ` ${A.requests.length}` : ''}` },
          { value: 'active', label: tr('Active', 'सक्रिय') }, { value: 'history', label: tr('History', 'इतिहास') },
        ]} />
        {t.rows.length ? <>
          {t.line && <><div className="gap-s" /><Moment small obj={t.obj} title={t.line} /></>}
          <div className="gap-l" />
          <Slab>{t.rows.map(c => <MRow key={c.id} lead={<Avatar name={who(c)}>{c.initials}</Avatar>} title={who(c)} {...t.row(c)} />)}</Slab>
        </> : <StateEmpty obj={tab === 'history' ? 'calendar' : 'lock'} title={t.none} actionLabel={t.next && t.next[0]} onAction={() => setTab(t.next[1])} />}
      </div>
      {receipt && (
        <BottomSheet title={receipt.grantedTo} sub={receipt.org.replace(' · ', ', ')} onClose={() => setReceipt(null)} foot={<MButton variant="secondary" block onClick={() => setReceipt(null)}>{tr('Close', 'बंद करें')}</MButton>}>
          <Signs items={[{ obj: 'lock', t: coWord(receipt.state, tr) }, { obj: 'calendar', t: coWhen(receipt.on, tr) }]} />
          <div className="gap" />
          <KV rows={[[tr('Purpose', 'उद्देश्य'), coPurpose(receipt.purpose, tr)], [tr('Who', 'कौन'), coWord(receipt.kind, tr)]]} />
        </BottomSheet>
      )}
    </>
  );
}

// One request or consent by id. It is kept while its page leaves after the answer; on a page that stays, gone is gone
function useConsentItem(list, id, nav, key) {
  const [first] = useCoState(() => list.find(x => x.id === id)), keys = nav.stackKeys();
  return list.find(x => x.id === id) || (keys[keys.length - 1] === key ? null : first);
}
function ConsentGone({ nav, title, children }) {
  const { tr } = useAbha();
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={title} />
      <div className="scroll"><StateEmpty obj="lock" title={children} actionLabel={tr('See your consents', 'अपनी सहमतियाँ देखें')} onAction={() => nav.replace('abhaConsent', { tab: 'history' })} /></div>
    </>
  );
}

// ── One request: read it, narrow it, then deny or approve ─────────────
const CO_MONTHS = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split(' ');
const coDayIso = (s) => { const [d, m, y] = s.split(' '); return `${y}-${String(CO_MONTHS.indexOf(m) + 1).padStart(2, '0')}-${d.padStart(2, '0')}`; };   // '1 Jan 2026' → '2026-01-01'
const coDayWord = (iso) => { const [y, m, d] = iso.split('-'); return `${+d} ${CO_MONTHS[m - 1]} ${y}`; };
const coSpan = (a, b) => { const p = (iso) => { const [, m, d] = iso.split('-'); return `${+d} ${CO_MONTHS[m - 1]}`; }; return a && b ? `${p(a)} – ${p(b)}` : '?'; };   // '1 Jan – 20 Jun'
const CO_ACCESS_FOR = ['7 days', '30 days', '6 months', '1 year'];

function ScreenAbhaConsentReq({ nav, params }) {
  const A = useAbha(), { tr } = A;
  const req = useConsentItem(A.requests, params.id, nav, 'abhaConsentReq');
  const [picked, setPicked] = useCoState(() => new Set(req ? req.hiTypes : []));
  const [expiry, setExpiry] = useCoState(req ? req.expiry : '30 days');
  const [from, setFrom] = useCoState(req ? coDayIso(req.from) : ''), [to, setTo] = useCoState(req ? coDayIso(req.to) : '');
  const [edit, setEdit] = useCoState(null);   // types | dates | time
  if (!req) return <ConsentGone nav={nav} title={tr('Consent request', 'सहमति अनुरोध')}>{tr('This request is no longer available', 'यह अनुरोध अब उपलब्ध नहीं है')}</ConsentGone>;
  const rv = requesterVerify(req, tr), all = req.hiTypes, chosen = all.filter(t => picked.has(t)), n = chosen.length, words = coWhen(expiry, tr);
  const toggle = (t) => setPicked(s => { const x = new Set(s); x.has(t) ? x.delete(t) : x.add(t); return x; });
  const dateErr = !from || !to ? tr('Choose both dates', 'दोनों तारीखें चुनें') : from > to ? tr('The first date is after the last', 'पहली तारीख आखिरी के बाद है') : from < coDayIso(req.from) || to > coDayIso(req.to) ? tr('Stay inside the dates they asked for', 'माँगी गई तारीखों के भीतर रहें') : '';
  const stop = !n ? tr('To approve, pick at least one', 'स्वीकृति हेतु कम से कम एक चुनें') : dateErr;
  const offline = () => { if (window.NetSim && window.NetSim.offline) { nav.toast(tr('You are offline. Nothing was changed', 'आप ऑफ़लाइन हैं। कुछ नहीं बदला'), 'cloud-slash'); return true; } return false; };
  const approve = () => {
    if (stop || offline()) return;
    A.approve(req.id, { hiTypes: chosen, expiry, from: coDayWord(from), to: coDayWord(to) }); nav.pop();
    nav.toast(tr('Consent given', 'सहमति दी गई'), 'shield-check', { label: tr('Receipt', 'रसीद'), go: ['abhaConsent', { tab: 'active' }] });
  };
  const deny = () => { if (offline()) return; A.deny(req.id); nav.pop(); nav.toast(tr('Denied. Nothing was shared', 'अस्वीकृत। कुछ साझा नहीं हुआ'), 'x-circle', { label: tr('History', 'इतिहास'), go: ['abhaConsent', { tab: 'history' }] }); };
  const sheet = {
    types: [tr('Which records?', 'कौन से रिकॉर्ड?'), tr('Only what you tick is shared.', 'केवल चुने हुए रिकॉर्ड साझा होंगे।'),
      <>{all.map(t => <MRow key={t} square picked={picked.has(t)} onClick={() => toggle(t)} pic={coPic(t)} title={hiWords([t], tr)} />)}{!n && <MBanner tone="warn">{stop}</MBanner>}</>],
    dates: [tr('Records from when?', 'कब के रिकॉर्ड?'), tr(`Asked for ${req.from} to ${req.to}.`, `माँगे गए: ${req.from} से ${req.to}।`),
      <div className="fields"><MField type="date" label={tr('From', 'से')} value={from} onChange={e => setFrom(e.target.value)} /><MField type="date" label={tr('To', 'तक')} value={to} onChange={e => setTo(e.target.value)} error={dateErr} /></div>],
    time: [tr('Access for how long?', 'पहुँच कब तक?'), tr(`They asked for ${req.expiry}.`, `माँगा गया: ${coWhen(req.expiry, tr)}।`),
      <div role="radiogroup" aria-label={tr('Access for how long?', 'पहुँच कब तक?')}>{CO_ACCESS_FOR.slice(0, CO_ACCESS_FOR.indexOf(req.expiry) + 1).map(t => <MRow key={t} picked={expiry === t} onClick={() => setExpiry(t)} title={coWhen(t, tr)} />)}</div>],
  }[edit];
  return (
    <>
      <AbhaHead title={tr('Consent request', 'सहमति अनुरोध')} onBack={() => nav.pop()} />
      <div className="scroll">
        <Way at={0} ride="records" from={{ name: 'You', t: tr('You', 'आप') }} to={{ name: req.requester, icon: 'person', t: req.requester }} label={tr(`${req.requester}, ${coWord(req.kind, tr)}, ${req.org}, asks to see your records. Nothing is shared yet`, `${req.requester}, ${coWord(req.kind, tr)}, ${req.org}, आपके रिकॉर्ड देखना चाहते हैं। अभी कुछ साझा नहीं`)} />
        <div className="gap" />
        <h2 className="say center">{tr('Share these records?', 'ये रिकॉर्ड साझा करें?')}</h2>
        <p className="muted center">{coWhy(req.purpose, tr)}</p>
        <div className="gap-l" />
        <Keys big items={[
          { obj: 'records', label: n < all.length ? tr(`${n} of ${all.length} kinds`, `${all.length} में से ${n}`) : tr(`${n} ${n === 1 ? 'kind' : 'kinds'}`, `${n} प्रकार`), s: tr('Records', 'रिकॉर्ड'), tone: n ? '' : 'warn', aria: `${coKinds(n, tr)}: ${hiWords(chosen, tr)}`, onClick: () => setEdit('types') },
          { obj: 'calendar', label: coSpan(from, to), s: tr('Dates', 'तारीखें'), tone: dateErr ? 'warn' : '', aria: tr(`Records dated ${coDayWord(from)} to ${coDayWord(to)}`, `${coDayWord(from)} से ${coDayWord(to)}`), onClick: () => setEdit('dates') },
          { obj: 'clock', label: words, s: tr('View only', 'केवल देखना'), aria: tr(`View only, for ${words}, then it ends by itself`, `केवल देखना, ${words}, फिर अपने-आप समाप्त`), onClick: () => setEdit('time') },
        ]} />
        <div className="gap-l" />
        <div className="stack">
          <ConsentVerified rv={rv} />
          <MBanner icon="info-circle">{coRecall(tr)}</MBanner>
        </div>
        <div className="gap" />
        <MButton variant="quiet" block icon="flag" onClick={() => nav.push('supportChat', { topic: tr('Report a consent request', 'सहमति अनुरोध की शिकायत') })}>{tr('Report this request', 'इस अनुरोध की शिकायत करें')}</MButton>
        <MDisclosure label={tr('Details and IDs', 'विवरण और ID')}>
          <KV rows={[
            [tr('Purpose', 'उद्देश्य'), coPurpose(req.purpose, tr)],
            [tr('Who', 'कौन'), `${coWord(req.kind, tr)}, ${req.org}`],
            rv && [tr('Check', 'जाँच'), rv.full],
            [tr('Your ABHA address', 'आपका ABHA पता'), (A.identity && A.identity.address) || 'aarav.patel@abdm'],
            rv && [rv.idLabel, rv.id],
            [tr('Requester type', 'अनुरोधकर्ता प्रकार'), tr('Health Information User', 'स्वास्थ्य सूचना उपयोगकर्ता')],
            [tr('Managed by', 'प्रबंधक'), 'easemydisease-cm@abdm'],
          ]} />
          <MButton variant="quiet" block onClick={() => nav.push('consentArtefact', { id: req.id, kind: 'request' })}>{tr('See the raw request', 'मूल अनुरोध देखें')}</MButton>
        </MDisclosure>
      </div>
      <Foot note={stop || tr('Decide later, nothing is shared yet', 'बाद में तय करें, अभी कुछ साझा नहीं')}>
        <div className="btns">
          <MButton variant="secondary" onClick={deny}>{tr('Deny', 'अस्वीकारें')}</MButton>
          <MButton onClick={approve} disabled={!!stop}>{tr('Approve', 'स्वीकृति दें')}</MButton>
        </div>
      </Foot>
      {sheet && <BottomSheet title={sheet[0]} sub={sheet[1]} onClose={() => setEdit(null)} foot={<MButton variant="secondary" block onClick={() => setEdit(null)}>{tr('Done', 'हो गया')}</MButton>}>{sheet[2]}</BottomSheet>}
    </>
  );
}

// ── One active consent: what they can see, until when, and stopping it ─
function ScreenAbhaConsentDetail({ nav, params }) {
  const A = useAbha(), { tr } = A;
  const c = useConsentItem(A.consents, params.id, nav, 'abhaConsentDetail');
  const [confirming, setConfirming] = useCoState(false);
  if (!c) return <ConsentGone nav={nav} title={tr('Consent', 'सहमति')}>{tr('This consent is no longer active', 'यह सहमति अब सक्रिय नहीं है')}</ConsentGone>;
  const rv = requesterVerify(c, tr), art = window.buildArtefact ? buildArtefact(c, 'consent', A.identity) : null;
  const doRevoke = () => {
    setConfirming(false);
    if (window.NetSim && window.NetSim.offline) { nav.toast(tr('You are offline. Sharing was not stopped', 'आप ऑफ़लाइन हैं। साझाकरण नहीं रुका'), 'cloud-slash'); return; }
    A.revoke(c.id); nav.pop();
    nav.toast(tr('Sharing stopped', 'साझाकरण रोका गया'), 'shield-slash', { label: tr('Receipt', 'रसीद'), go: ['abhaConsent', { tab: 'history' }] });
  };
  const views = window.DB.ACCESS_LOG.filter(e => e.consent === c.id), n = views.length, k = c.hiTypes.length, left = coLeft(c, tr);
  const log = [...views.map(e => ({ t: tr(e.what, e.hi), s: coWhen(e.when.split(' · ')[0], tr) })), { t: tr('You gave consent', 'आपने सहमति दी'), s: coWhen(c.grantedOn, tr) }];
  return (
    <>
      <AbhaHead title={tr('Active consent', 'सक्रिय सहमति')} onBack={() => nav.pop()} />
      <div className="scroll">
        <Way at={1} ride="records" from={{ name: 'You', t: tr('You', 'आप') }} to={{ name: c.grantedTo, icon: 'person', t: c.grantedTo }} label={tr(`Your records are open to ${c.grantedTo}, ${coWord(c.kind, tr)}, ${c.org}`, `आपके रिकॉर्ड ${c.grantedTo} के लिए खुले हैं, ${coWord(c.kind, tr)}, ${c.org}`)} />
        <div className="gap" />
        <h2 className="say center">{tr(`${c.grantedTo} can see ${k} ${k === 1 ? 'kind' : 'kinds'}`, `${c.grantedTo} ${k} प्रकार देख सकते हैं`)}</h2>
        <p className="muted center">{coWhy(c.purpose, tr)}</p>
        <div className="gap-l" />
        <Rings items={[...c.hiTypes.map(t => ({ obj: coPic(t), label: hiWords([t], tr) })), { ...left, label: tr('Left', 'शेष'), aria: tr(`${left.n} ${left.u} left, then access stops by itself`, `${left.n} ${left.u} शेष, फिर पहुँच अपने-आप रुकेगी`) }]} />
        <div className="gap" />
        <p className="small muted center">{tr(`View only, dated ${abhaDay(c.from)} to ${abhaDay(c.to)}`, `केवल देखना, ${abhaDay(c.from)} से ${abhaDay(c.to)} के रिकॉर्ड`)}</p>
        <div className="gap" />
        <MDisclosure icon="eye" label={n ? tr(`Opened ${n} ${n === 1 ? 'time' : 'times'}, last ${log[0].s.replace('Yest', 'yest')}`, `${n} बार देखा गया, आखिरी ${log[0].s}`) : tr('Not opened yet', 'अभी नहीं देखा गया')}><Line items={log} /></MDisclosure>
        <div className="gap" />
        <div className="stack">
          <ConsentVerified rv={rv} />
          <MBanner icon="info-circle">{coRecall(tr)}</MBanner>
        </div>
        <div className="gap" />
        <MButton variant="quiet" block icon="flag" onClick={() => nav.push('supportChat', { topic: tr('Report record access misuse', 'रिकॉर्ड पहुँच दुरुपयोग की शिकायत') })}>{tr('Report misuse', 'दुरुपयोग की शिकायत करें')}</MButton>
        <MDisclosure label={tr('Details and IDs', 'विवरण और ID')}>
          <KV rows={[
            [tr('Purpose', 'उद्देश्य'), coPurpose(c.purpose, tr)],
            [tr('Who', 'कौन'), `${coWord(c.kind, tr)}, ${c.org}`],
            rv && [tr('Check', 'जाँच'), rv.full],
            art && [tr('Consent ID', 'सहमति ID'), `${art.consentDetail.consentId.slice(0, 17)}…`],
            rv && [rv.idLabel, rv.id],
            [tr('Signature', 'हस्ताक्षर'), tr('Signed, HIE-CM', 'हस्ताक्षरित, HIE-CM')],
          ]} />
          <MButton variant="quiet" block onClick={() => nav.push('consentArtefact', { id: c.id, kind: 'consent' })}>{tr('See the raw consent', 'मूल सहमति देखें')}</MButton>
        </MDisclosure>
      </div>
      <Foot><MButton variant="secondary" red block onClick={() => setConfirming(true)}>{tr('Stop sharing', 'साझा करना रोकें')}</MButton></Foot>
      {confirming && (
        <BottomSheet title={tr('Stop sharing?', 'साझा करना रोकें?')} sub={tr('This consent ends at once.', 'यह सहमति तुरंत समाप्त होगी।')} onClose={() => setConfirming(false)}
          foot={<div className="btns"><MButton variant="secondary" onClick={() => setConfirming(false)}>{tr('Keep sharing', 'साझा रखें')}</MButton><MButton variant="danger" onClick={doRevoke}>{tr('Stop', 'रोकें')}</MButton></div>}>
          <Way at={.5} ride="lock" from={{ name: 'You', t: tr('You', 'आप') }} to={{ name: c.grantedTo, icon: 'person', t: c.grantedTo }} label={tr(`The way to ${c.grantedTo} closes`, `${c.grantedTo} की पहुँच बंद होगी`)} />
          <div className="gap" />
          <MBanner tone="warn">{coRecall(tr)}</MBanner>
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ScreenAbhaConsent, ScreenAbhaConsentReq, ScreenAbhaConsentDetail });

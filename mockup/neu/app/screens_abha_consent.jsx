// screens_abha_consent.jsx: who asks to see your records, who can see them now, and what ended.
// Every decision leads with plain words; the raw IDs and the artefact sit under Details.

const { useState: useCoState } = React;

// ── Words for what the consent manager sends ──────────────────────────
// purpose → its name in Hindi, and why in plain words
const CO_PURPOSES = {
  'Care Management': ['देखभाल प्रबंधन', 'For your ongoing care', 'आपकी चल रही देखभाल के लिए'],
  'Break the Glass': ['आपातकालीन पहुँच', 'For emergency treatment right now', 'तत्काल आपातकालीन इलाज के लिए'],
  'Self Requested': ['स्वयं का अनुरोध', 'At your own request', 'आपके अपने अनुरोध पर'],
  'Second Opinion': ['दूसरी राय', 'For a second opinion', 'आपको दूसरी राय देने के लिए'],
  'Healthcare Payment': ['स्वास्थ्य भुगतान', 'For your insurance claim', 'आपके बीमा क्लेम के लिए'],
  'Insurance Claim': ['बीमा क्लेम', 'For your insurance claim', 'आपके बीमा क्लेम के लिए'],
  'Public Health': ['सार्वजनिक स्वास्थ्य', 'For public health reporting', 'सार्वजनिक स्वास्थ्य रिपोर्टिंग के लिए'],
};
const coPurpose = (p, tr) => tr(p, (CO_PURPOSES[p] || [p])[0]);
const coWhy = (p, tr) => { const w = CO_PURPOSES[p]; return w ? tr(w[1], w[2]) : tr(`For ${p}`, `${p} के लिए`); };
const CO_HI = { Doctor: 'डॉक्टर', Insurer: 'बीमाकर्ता', Hospital: 'अस्पताल', App: 'ऐप', Stopped: 'रोका गया', Denied: 'अस्वीकृत', Expired: 'समाप्त' };
const coWord = (w, tr) => tr(w, CO_HI[w]);
const coKinds = (n, tr) => tr(`${n} ${n === 1 ? 'kind' : 'kinds'} of record`, `${n} प्रकार के रिकॉर्ड`);

// The recall rule, stated the same way everywhere. later: nothing is shared yet, so there is nothing to stop. For a lawyer to confirm
const coRecall = (tr, later) => (later ? tr('If you stop later, what was seen or saved can’t be taken back.', 'बाद में रोकने पर भी देखा या सहेजा डेटा वापस नहीं आता।')
  : tr('What was seen or saved can’t be taken back.', 'जो देखा या सहेजा जा चुका है, वह वापस नहीं आता।'));

const coViewOnly = (tr) => tr('View only, no download', 'केवल देखना, डाउनलोड नहीं');

// Each kind of record has its picture
const coPic = (t) => (window.DB.HI_TYPES[t] || {}).obj || 'report';
const coSpan = (a, b, tr) => { const day = (d) => abhaWords(tr, abhaDay(d)).replace(/ /g, '\u00a0'); return tr(`${day(a)} to ${day(b)}`, `${day(a)} से ${day(b)}`); };   // '1 Jan to 20 Jun', a day never breaks
const coName = (c) => c.requester || c.grantedTo;

// The time left as a ring: the number, its unit, and how much of the whole time since you gave consent that is
function coLeft(c, tr) {
  const [, n, unit] = /(\d+) ((?:hour|day|month|year)s?)/.exec(c.expires || c.expiry) || [0, 0, 'days'], since = window.DB.readDay(c.grantedOn);
  const days = n * { hour: 1 / 24, day: 1, month: 30, year: 365 }[unit.replace('s', '')], gone = since ? Math.floor((window.DB.now() - since) / 864e5) : 0;
  return { n, u: abhaWords(tr, unit), value: days, max: days + gone };
}

// Which registry a requester is verified against (mirrors buildArtefact IDs).
// Doctors resolve through DB.docCred, the one registration record per clinician.
// Returns null when a doctor has no verified registration: the screen then says so.
const requesterVerify = (item, tr) => {
  if (item.kind === 'Doctor') {
    const cred = window.DB.docCred(item.requester || item.grantedTo);
    if (!cred) return null;
    const on = abhaWords(tr, cred.verifiedOn), day = abhaDay(on);
    return { line: tr(`Verified with NMC, ${day}`, `NMC से सत्यापित, ${day}`), full: tr(`${window.DB.NMC_LINE}, last checked ${on}`, `${window.DB.NMC_LINE_HI}, अंतिम जाँच ${on}`), idLabel: tr('Medical registration', 'चिकित्सा पंजीकरण'), id: `${cred.reg}, ${cred.council}` };
  }
  if (item.kind !== 'Hospital') return null;   // only a health facility can stand in the facility registry
  return { line: tr('Verified in the ABDM facility registry', 'ABDM सुविधा रजिस्ट्री से सत्यापित'), full: tr('Verified against the ABDM Health Facility Registry', 'ABDM स्वास्थ्य सुविधा रजिस्ट्री से सत्यापित'), idLabel: tr('HFR facility ID', 'HFR सुविधा ID'), id: 'HFR-IN2710004521' };
};
function ConsentVerified({ rv }) {
  const { tr } = useAbha();
  return rv ? <MBanner icon="patch-check">{rv.line}</MBanner>
    : <MBanner tone="warn">{tr('No official register confirms who this is.', 'किसी आधिकारिक रजिस्टर से इनकी पुष्टि नहीं हुई।')}</MBanner>;
}

// You, the records on their way, and who asks for them. Who is in no register is marked right under the name
function ConsentWay({ c, at, ride = 'records', label }) {
  const { tr } = useAbha(), known = requesterVerify(c, tr);
  return <Way at={at} ride={ride} from={{ name: 'You', t: tr('You', 'आप'), s: at === 0 && tr('Nothing shared\u00a0yet', 'अभी कुछ साझा\u00a0नहीं') }} to={{ name: coName(c), icon: 'person', t: coName(c), s: known ? c.org : tr('Not verified', 'असत्यापित'), tone: known ? '' : 'warn' }} label={label} />;
}
// Who, what and until when: a consent that runs, or one that is only asked for
function ConsentPicture({ c }) {
  const { tr } = useAbha(), asked = !!c.requester, name = coName(c), by = `${name}, ${coWord(c.kind, tr)}, ${c.org}`, kinds = coKinds(c.hiTypes.length, tr), left = coLeft(c, tr);
  return (
    <>
      <ConsentWay c={c} at={asked ? 0 : 1} label={asked ? tr(`${by}, asks to see your records. Nothing is shared yet`, `${by}, आपके रिकॉर्ड देखना चाहते हैं। अभी कुछ साझा नहीं`) : tr(`Your records are open to ${by}`, `आपके रिकॉर्ड इनके लिए खुले हैं: ${by}`)} />
      <div className="gap-s" />
      <h2 className="say center">{asked ? tr(`${name} asks to see ${kinds}`, `${name} ${kinds} देखना चाहते हैं`) : tr(`${name} can see ${kinds}`, `${name} ${kinds} देख सकते हैं`)}</h2>
      <p className="muted center">{coWhy(c.purpose, tr)}</p>
      <div className="gap" />
      <Rings items={[...c.hiTypes.map(t => ({ obj: coPic(t), label: hiWords([t], tr) })), { ...left, label: asked ? tr('if you approve', 'स्वीकृति पर') : tr('left', 'शेष'),
        aria: asked ? tr(`${left.n} ${left.u} if you approve, then access stops by itself`, `स्वीकृति पर ${left.n} ${left.u}, फिर पहुँच अपने-आप रुकेगी`) : tr(`${left.n} ${left.u} left, then access stops by itself`, `${left.n} ${left.u} शेष, फिर पहुँच अपने-आप रुकेगी`) }]} />
      <div className="gap" />
      <p className="small muted center">{tr(`View only, dated ${coSpan(c.from, c.to, tr)}`, `केवल देखना, ${coSpan(c.from, c.to, tr)} के रिकॉर्ड`)}</p>
    </>
  );
}

// ── Consent: waiting, active, ended ───────────────────────────────────
function ScreenAbhaConsent({ nav, params }) {
  const A = useAbha(), { tr } = A;
  const [tab, setTab] = useCoState((params && params.tab) || 'requests'), [receipt, setReceipt] = useCoState(null);
  const today = window.DB.leafOf(window.DB.dayText(window.DB.now())), things = (c) => <span className="faces">{c.hiTypes.map(t => <Obj key={t} name={coPic(t)} size={26} />)}</span>;
  const leaf = (c) => { const { d, m } = window.DB.leafOf(c.on) || today; return <Leaf d={d} m={abhaWords(tr, m)} />; };
  const tabs = {
    requests: { rows: A.requests, obj: 'lock', line: tr('They see nothing until you approve', 'आपकी स्वीकृति तक ये कुछ नहीं देख सकते'), none: tr('No requests waiting', 'कोई लंबित अनुरोध नहीं'), next: [tr('See who has access', 'किसके पास पहुँच है'), 'active'],
      row: (c) => ({ sub: abhaWords(tr, c.requestedOn), end: things(c), chev: true, ariaLabel: `${coName(c)}, ${coWord(c.kind, tr)}, ${abhaWords(tr, c.requestedOn)}, ${hiWords(c.hiTypes, tr)}`, onClick: () => nav.push('abhaConsentReq', { id: c.id }) }) },
    active: { rows: A.consents, obj: 'key', line: tr('They can see some records', 'ये कुछ रिकॉर्ड देख सकते हैं'), none: tr('No one has access', 'किसी के पास पहुँच नहीं'), next: [tr('See requests', 'अनुरोध देखें'), 'requests'],
      row: (c) => { const ends = tr(`Ends ${c.expires}`, `${abhaWords(tr, c.expires)} समाप्त`); return { sub: ends, end: things(c), chev: true, ariaLabel: `${coName(c)}, ${coWord(c.kind, tr)}, ${ends}, ${hiWords(c.hiTypes, tr)}`, onClick: () => nav.push('abhaConsentDetail', { id: c.id }) }; } },
    history: { rows: A.history, none: tr('Nothing here yet', 'यहाँ अभी कुछ नहीं'),
      row: (c) => ({ sub: coWord(c.state, tr), end: leaf(c), chev: false, ariaLabel: `${coName(c)}, ${coWord(c.state, tr)}, ${abhaWords(tr, c.on)}`, onClick: () => setReceipt(c) }) },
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
          <Slab>{t.rows.map(c => <MRow key={c.id} lead={<Avatar name={coName(c)}>{c.initials}</Avatar>} title={coName(c)} {...t.row(c)} />)}</Slab>
        </> : <StateEmpty obj={tab === 'history' ? 'calendar' : 'lock'} title={t.none} actionLabel={t.next && t.next[0]} onAction={() => setTab(t.next[1])} />}
      </div>
      {receipt && (
        <BottomSheet title={receipt.grantedTo} sub={receipt.org.replace(' · ', ', ')} onClose={() => setReceipt(null)} foot={<MButton variant="secondary" block onClick={() => setReceipt(null)}>{tr('Close', 'बंद करें')}</MButton>}>
          <Signs items={[{ obj: 'lock', t: coWord(receipt.state, tr) }, { obj: 'calendar', t: abhaWords(tr, receipt.on) }]} />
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
const CO_ACCESS_FOR = ['7 days', '30 days', '6 months', '1 year'];

function ScreenAbhaConsentReq({ nav, params }) {
  const A = useAbha(), { tr } = A;
  const req = useConsentItem(A.requests, params.id, nav, 'abhaConsentReq');
  const [picked, setPicked] = useCoState(() => new Set(req ? req.hiTypes : []));
  const [expiry, setExpiry] = useCoState(req ? req.expiry : '30 days');
  const [from, setFrom] = useCoState(req ? coDayIso(req.from) : ''), [to, setTo] = useCoState(req ? coDayIso(req.to) : '');
  const [edit, setEdit] = useCoState(null);   // dates | time
  if (!req) return <ConsentGone nav={nav} title={tr('Consent request', 'सहमति अनुरोध')}>{tr('This request is no longer available', 'यह अनुरोध अब उपलब्ध नहीं है')}</ConsentGone>;
  const rv = requesterVerify(req, tr), all = req.hiTypes, chosen = all.filter(t => picked.has(t)), n = chosen.length, words = abhaWords(tr, expiry), why = coWhy(req.purpose, tr);
  const toggle = (t) => setPicked(s => { const x = new Set(s); x.has(t) ? x.delete(t) : x.add(t); return x; });
  const dateErr = !from || !to ? tr('Choose both dates', 'दोनों तारीखें चुनें') : from > to ? tr('The first date is after the last', 'पहली तारीख आखिरी के बाद है') : from < coDayIso(req.from) || to > coDayIso(req.to) ? tr('Stay inside the dates they asked for', 'माँगी गई तारीखों के भीतर रहें') : '';
  const who = `${req.requester}, ${coWord(req.kind, tr)}, ${req.org}`, dates = from && to ? coSpan(coDayWord(from), coDayWord(to), tr) : tr('No dates', 'तारीख नहीं');
  const stop = !n ? tr('To approve, pick at least one', 'स्वीकृति हेतु कम से कम एक चुनें') : dateErr;
  const offline = () => { if (window.NetSim && window.NetSim.offline) { nav.toast(tr('You are offline. Nothing was changed', 'आप ऑफ़लाइन हैं। कुछ नहीं बदला'), 'cloud-slash'); return true; } return false; };
  const approve = () => {
    if (stop || offline()) return;
    A.approve(req.id, { hiTypes: chosen, expiry, from: coDayWord(from), to: coDayWord(to) }); nav.pop();
    nav.toast(tr('Consent given', 'सहमति दी गई'), 'shield-check', { label: tr('Receipt', 'रसीद'), go: ['abhaConsent', { tab: 'active' }] });
  };
  const deny = () => { if (offline()) return; A.deny(req.id); nav.pop(); nav.toast(tr('Denied. Nothing was shared', 'अस्वीकृत। कुछ साझा नहीं हुआ'), 'x-circle', { label: tr('History', 'इतिहास'), go: ['abhaConsent', { tab: 'history' }] }); };
  const sheet = {
    dates: [tr('Records from when?', 'कब के रिकॉर्ड?'), tr(`Asked for ${req.from} to ${req.to}.`, `माँगे गए: ${abhaWords(tr, req.from)} से ${abhaWords(tr, req.to)}।`),
      <div className="fields"><MField type="date" label={tr('From', 'से')} value={from} onChange={e => setFrom(e.target.value)} /><MField type="date" label={tr('To', 'तक')} value={to} onChange={e => setTo(e.target.value)} error={dateErr} /></div>],
    time: [tr('Access for how long?', 'पहुँच कब तक?'), tr(`They asked for ${req.expiry}. It ends by itself.`, `माँगा गया: ${abhaWords(tr, req.expiry)}। फिर अपने-आप समाप्त।`),
      <div role="radiogroup" aria-label={tr('Access for how long?', 'पहुँच कब तक?')}>{CO_ACCESS_FOR.slice(0, CO_ACCESS_FOR.indexOf(req.expiry) + 1).map(t => <MRow key={t} picked={expiry === t} onClick={() => setExpiry(t)} title={abhaWords(tr, t)} />)}</div>],
  }[edit];
  return (
    <>
      <AbhaHead title={tr('Consent request', 'सहमति अनुरोध')} onBack={() => nav.pop()} />
      <div className="scroll">
        <ConsentWay c={req} at={0} label={tr(`${who}, asks to see your records. Nothing is shared yet`, `${who}, आपके रिकॉर्ड देखना चाहते हैं। अभी कुछ साझा नहीं`)} />
        <div className="gap-s" />
        <h2 className="say center">{tr(`Share ${why[0].toLowerCase()}${why.slice(1)}?`, `${why} साझा करें?`)}</h2>
        <div className="gap" />
        <div role="group" aria-label={tr('Only what you tick is shared', 'केवल चुने हुए रिकॉर्ड साझा होंगे')}><Keys big items={all.map(t => ({ obj: coPic(t), label: hiWords([t], tr), on: picked.has(t), onClick: () => toggle(t) }))} /></div>
        <div className="gap" />
        <Keys cols={2} items={[
          { obj: 'calendar', label: dates, s: tr('Records', 'रिकॉर्ड'), aria: tr(`${dates}, records of these dates, change them`, `${dates}, रिकॉर्ड की तारीखें, बदलें`), onClick: () => setEdit('dates') },
          { obj: 'clock', label: words, s: tr('View only', 'केवल देखना'), aria: tr(`${words}, view only, then it ends by itself`, `${words}, केवल देखना, फिर अपने-आप समाप्त`), onClick: () => setEdit('time') },
        ]} />
        <div className="gap" />
        <ConsentVerified rv={rv} />
        <div className="btns">
          <MButton variant="quiet" small icon="flag" ariaLabel={tr('Report this request', 'इस अनुरोध की शिकायत करें')} onClick={() => nav.push('supportChat', { topic: 'Report a consent request' })}>{tr('Report this', 'शिकायत करें')}</MButton>
          <MButton variant="quiet" small icon="clock-history" onClick={() => nav.pop()}>{tr('Decide later', 'बाद में तय करें')}</MButton>
        </div>
        <MDisclosure label={tr('Details', 'विवरण')}>
          <KV rows={[
            [tr('Purpose', 'उद्देश्य'), coPurpose(req.purpose, tr)],
            [tr('Who', 'कौन'), `${coWord(req.kind, tr)}, ${req.org}`],
            [tr('Access', 'पहुँच'), coViewOnly(tr)],
            rv && [tr('Check', 'जाँच'), rv.full],
            [tr('Your ABHA address', 'आपका ABHA पता'), (A.identity && A.identity.address) || 'aarav.patel@abdm'],
            rv && [rv.idLabel, rv.id],
            [tr('Requester type', 'अनुरोधकर्ता प्रकार'), tr('Health Information User', 'स्वास्थ्य सूचना उपयोगकर्ता')],
            [tr('Managed by', 'प्रबंधक'), 'easemydisease-cm@abdm'],
          ]} />
          <MButton variant="quiet" block onClick={() => nav.push('consentArtefact', { id: req.id, kind: 'request' })}>{tr('See the raw request', 'मूल अनुरोध देखें')}</MButton>
        </MDisclosure>
      </div>
      <Foot note={stop ? <span className="warn" role="status">{stop}</span> : coRecall(tr, true)}>
        <div className="btns">
          <MButton variant="secondary" onClick={deny}>{tr('Deny', 'अस्वीकारें')}</MButton>
          <MButton onClick={approve} disabled={!!stop}>{tr(`Approve for ${expiry.replace(' ', '\u00a0')}`, `${words.replace(' ', '\u00a0')} की स्वीकृति\u00a0दें`)}</MButton>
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
  const views = window.DB.ACCESS_LOG.filter(e => e.consent === c.id), n = views.length;
  const log = [...views.map(e => ({ t: tr(e.what, e.hi), s: abhaWords(tr, e.when.split(' · ')[0]) })), { t: tr('You gave consent', 'आपने सहमति दी'), s: abhaWords(tr, c.grantedOn) }];
  return (
    <>
      <AbhaHead title={tr('Consent', 'सहमति')} onBack={() => nav.pop()} />
      <div className="scroll">
        <ConsentPicture c={c} />
        <MDisclosure icon="eye" label={n ? tr(`Opened ${n} ${n === 1 ? 'time' : 'times'}, last ${log[0].s.replace('Yest', 'yest')}`, `${n} बार देखा गया, आखिरी ${log[0].s}`) : tr('Not opened yet', 'अभी नहीं देखा गया')}><Line items={log} /></MDisclosure>
        <div className="gap" />
        <ConsentVerified rv={rv} />
        <MButton variant="quiet" small block icon="flag" onClick={() => nav.push('supportChat', { topic: 'Report record access misuse' })}>{tr('Report misuse', 'दुरुपयोग की शिकायत करें')}</MButton>
        <MDisclosure label={tr('Details', 'विवरण')}>
          <KV rows={[
            [tr('Purpose', 'उद्देश्य'), coPurpose(c.purpose, tr)],
            [tr('Who', 'कौन'), `${coWord(c.kind, tr)}, ${c.org}`],
            [tr('Access', 'पहुँच'), coViewOnly(tr)],
            rv && [tr('Check', 'जाँच'), rv.full],
            art && [tr('Consent ID', 'सहमति ID'), `${art.consentDetail.consentId.slice(0, 17)}…`],
            rv && [rv.idLabel, rv.id],
            [tr('Signature', 'हस्ताक्षर'), tr('Signed, HIE-CM', 'हस्ताक्षरित, HIE-CM')],
          ]} />
          <MButton variant="quiet" block onClick={() => nav.push('consentArtefact', { id: c.id, kind: 'consent' })}>{tr('See the raw consent', 'मूल सहमति देखें')}</MButton>
        </MDisclosure>
      </div>
      <Foot note={coRecall(tr)}><MButton variant="secondary" red block onClick={() => setConfirming(true)}>{tr('Stop sharing', 'साझा करना रोकें')}</MButton></Foot>
      {confirming && (
        <BottomSheet title={tr('Stop sharing?', 'साझा करना रोकें?')} sub={tr('This consent ends at once.', 'यह सहमति तुरंत समाप्त होगी।')} onClose={() => setConfirming(false)}
          foot={<div className="btns"><MButton variant="secondary" onClick={() => setConfirming(false)}>{tr('Keep sharing', 'साझा रखें')}</MButton><MButton variant="danger" onClick={doRevoke}>{tr('Stop', 'रोकें')}</MButton></div>}>
          <ConsentWay c={c} at={.5} ride="lock" label={tr(`The way to ${c.grantedTo} closes`, `${c.grantedTo} की पहुँच बंद होगी`)} />
          <div className="gap" />
          <MBanner tone="warn">{coRecall(tr)}</MBanner>
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ConsentPicture, ScreenAbhaConsent, ScreenAbhaConsentReq, ScreenAbhaConsentDetail });

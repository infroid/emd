// screens_abha_scan.jsx: check in at a counter with its QR code, the records that came over ABHA,
// and the hospitals and labs they come from.

const { useState: useScanState, useEffect: useScanEffect } = React;

// Sample data is written in English with dots and dashes. This turns it into a plain line, and into Hindi when that is on
const ABHA_HI = [[/Govt\. health centre/, 'सरकारी स्वास्थ्य केंद्र'], [/Diagnostic lab/, 'जाँच लैब'], [/Hospital/, 'अस्पताल'], [/Clinic/, 'क्लिनिक'], [/Bengaluru/, 'बेंगलुरु'], [/Daughter/, 'बेटी'], [/Son/, 'बेटा'],
  [/today/i, 'आज'], [/yesterday/i, 'कल'], [/just now/, 'अभी'], [/^in (.*)/, '$1 में'], [/ ago/, ' पहले'], [/\bh\b|hours?/, 'घंटे'], [/days?/, 'दिन'], [/weeks?/, 'हफ़्ते'], [/months?/, 'महीने'], [/years?/, 'साल'], [/India time/, 'भारतीय समय']];
const HI_MONTHS = 'जनवरी फ़रवरी मार्च अप्रैल मई जून जुलाई अगस्त सितंबर अक्टूबर नवंबर दिसंबर'.split(' ');
const abhaPlain = (s) => String(s || '').replace(/ [—·] /g, ', ');
const abhaWords = (tr, s) => { const en = abhaPlain(s), { MONTH_WORDS, monthAt } = window.DB; return tr(en, ABHA_HI.reduce((t, [from, to]) => t.replace(from, to), en.replace(new RegExp(`\\b${MONTH_WORDS}`, 'g'), (m) => HI_MONTHS[monthAt(m)]))); };
const abhaDay = (d) => d.replace(/^0/, '').replace(' 2026', '');   // this year needs no year

// ── Scan and share: camera, consent, a short wait, the token ──────────
const SCAN_AT = { name: 'Lakeside Hospital', token: 'A-142', counter: '07', ahead: 3 };

function ScanToken({ nav, tr }) {
  return (
    <>
      <MHeader leading={<MBack icon="x-lg" ariaLabel={tr('Close', 'बंद करें')} onClick={() => nav.pop()} />} title={SCAN_AT.name} sub={tr('General medicine', 'सामान्य चिकित्सा')} />
      <div className="scroll">
        <Dial parts={[...Array(SCAN_AT.ahead).fill('todo'), 'done']} label={tr(`Your token is ${SCAN_AT.token}, ${SCAN_AT.ahead} people are before you`, `आपका टोकन ${SCAN_AT.token} है, आपसे पहले ${SCAN_AT.ahead} लोग हैं`)}>
          <span className="s">{tr('Your token', 'आपका टोकन')}</span><span className="n">{SCAN_AT.token}</span>
        </Dial>
        <div className="gap" />
        <h2 className="say center" role="status">{tr(`Go to counter ${SCAN_AT.counter} when it shows`, `टोकन दिखने पर काउंटर ${SCAN_AT.counter} पर जाएँ`)}</h2>
        <div className="gap-l" />
        <Facts items={[[SCAN_AT.ahead, tr('Before you', 'आपसे पहले')], [tr('About 12 min', 'लगभग 12 मिनट'), tr('Wait', 'इंतज़ार')]]} />
        <div className="gap-l" />
        <p className="small muted center">{tr('Today’s prescription and lab reports will link to your ABHA.', 'आज की पर्ची और लैब रिपोर्ट आपके ABHA से जुड़ेंगी।')}</p>
      </div>
      <Foot>
        <MButton block onClick={() => nav.pop()}>{tr('Done', 'हो गया')}</MButton>
        <MButton variant="quiet" block onClick={() => nav.replace('abhaRecords')}>{tr('See linked records', 'जुड़े रिकॉर्ड देखें')}</MButton>
      </Foot>
    </>
  );
}

function ScreenAbhaScan({ nav }) {
  const { tr, identity: id } = useAbha(), [stage, setStage] = useScanState('scan'), [flash, setFlash] = useScanState(false);   // scan | confirm | issuing | token
  useScanEffect(() => {
    const [next, wait] = { scan: ['confirm', 2100], issuing: ['token', 1500] }[stage] || [];
    if (!next) return;
    const t = setTimeout(() => setStage(next), wait);
    return () => clearTimeout(t);
  }, [stage]);
  const share = () => {
    if (window.NetSim.offline) { nav.toast(tr('You are offline. Nothing was shared', 'आप ऑफ़लाइन हैं। कुछ साझा नहीं हुआ'), 'cloud-slash'); return; }
    setStage('issuing');
  };
  if (stage === 'token') return <ScanToken nav={nav} tr={tr} />;
  return (
    <>
      <MHeader leading={<MBack icon="x-lg" ariaLabel={tr('Close', 'बंद करें')} onClick={() => nav.pop()} />} title={tr('Check in', 'चेक इन')} sub={tr('Scan and share', 'स्कैन और शेयर')}
        trailing={stage !== 'issuing' && <MIconBtn icon="lightning-charge" on={flash} ariaLabel={tr('Flash', 'फ्लैश')} onClick={() => setFlash(!flash)} />} />
      <div className="cam">
        {stage === 'issuing' ? <>
          <div style={{ width: '100%' }}><Way at={.5} ride="abha" from={{ name: 'You', t: tr('You', 'आप') }} to={{ name: SCAN_AT.name, t: SCAN_AT.name }} label={tr(`Sharing your ABHA profile with ${SCAN_AT.name}`, `${SCAN_AT.name} को आपकी ABHA प्रोफ़ाइल भेजी जा रही है`)} /></div>
          <div className="gap" />
          <span className="spin" style={{ '--s': '44px' }} aria-hidden="true" />
          <h2 role="status">{tr('Getting your token', 'आपका टोकन ले रहे हैं')}</h2>
        </> : <>
          <div className="finder"><span className="plate"><QrMock size={136} seed="lakeside-hospital-opd" /></span><i /></div>
          <div className="gap-s" />
          <h2>{tr('Point at the ABHA QR code', 'ABHA QR कोड पर कैमरा रखें')}</h2>
          <p className="muted">{tr('At a registration desk, pharmacy or lab', 'रजिस्ट्रेशन डेस्क, फार्मेसी या लैब पर')}</p>
        </>}
      </div>
      {stage === 'confirm' && (
        <BottomSheet title={tr('Share your ABHA profile?', 'अपनी ABHA प्रोफ़ाइल साझा करें?')} sub={<>{tr('To register you for general medicine.', 'सामान्य चिकित्सा में पंजीकरण के लिए।')}<br />{tr('No medical records.', 'कोई मेडिकल रिकॉर्ड नहीं।')}</>} onClose={() => nav.pop()}
          foot={<div className="stack s">
            <MButton block onClick={share}>{tr('Share and get a token', 'साझा करें और टोकन लें')}</MButton>
            <MButton variant="quiet" block onClick={() => nav.pop()}>{tr('Cancel', 'रद्द करें')}</MButton>
          </div>}>
          <Way at={0} ride="abha" from={{ name: 'You', t: tr('You', 'आप') }} to={{ name: SCAN_AT.name, t: SCAN_AT.name }} label={tr(`Your ABHA profile goes to ${SCAN_AT.name}. Nothing is shared yet`, `आपकी ABHA प्रोफ़ाइल ${SCAN_AT.name} को जाएगी। अभी कुछ साझा नहीं`)} />
          <KV rows={[[tr('Name', 'नाम'), id.name], ['ABHA', id.number], [tr('Gender, age', 'लिंग, आयु'), `${tr(id.gender, { Male: 'पुरुष', Female: 'महिला' }[id.gender])}, ${window.DB.USER.age}`], [tr('Mobile', 'मोबाइल'), id.mobile]]} />
        </BottomSheet>
      )}
    </>
  );
}

// ── Records that came over ABHA ───────────────────────────────────────
function ScreenAbhaRecords({ nav }) {
  const { tr, records } = useAbha(), [busy, setBusy] = useScanState(false), timer = React.useRef(null);
  useScanEffect(() => () => clearTimeout(timer.current), []);
  const refresh = () => {
    if (busy) return;
    if (window.NetSim.offline) { nav.toast(tr('Still offline. Your saved records are here', 'अभी ऑफ़लाइन। आपके सहेजे रिकॉर्ड यहाँ हैं'), 'cloud-slash'); return; }
    setBusy(true); timer.current = setTimeout(() => setBusy(false), 1400);
  };
  // the kind as a picture, the day as a leaf. The hospital is spoken here and written on the record itself. In Hindi the kind comes first and the hospital's own title under it
  const row = (r) => {
    const title = abhaPlain(r.title), [name, of] = title.split(', ').map(w => w[0].toUpperCase() + w.slice(1)), when = abhaDay(r.date), sub = `${r.facility}, ${when}`, kind = hiWords([r.hiType], tr), [d, m] = abhaWords(tr, when).split(' ');
    return <MRow key={r.id} pic={/x-ray/i.test(title) ? 'xray' : coPic(r.hiType)} title={tr(name, kind)} sub={tr(of, title)} end={<Leaf d={d} m={m} />} ariaLabel={tr(`${title}, ${sub}`, `${kind}, ${title}, ${r.facility}, ${abhaWords(tr, when)}`)} onClick={() => (r.go ? nav.push(...r.go) : nav.push('recordDetail', { cat: { OPConsultation: 'notes', Prescription: 'rx', ImmunizationRecord: 'vax', DischargeSummary: 'discharge' }[r.hiType] || (/x-ray/i.test(title) ? 'imaging' : 'labs'), title, sub, status: 'Fetched', tone: 'teal' }))} />;
  };
  const fresh = records.filter(r => r.fresh), rest = records.filter(r => !r.fresh);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Linked records', 'जुड़े रिकॉर्ड')} trailing={<MIconBtn icon="arrow-repeat" ariaLabel={tr('Refresh records', 'रिकॉर्ड ताज़ा करें')} onClick={refresh} />} />
      <div className="scroll">
        {busy && <StateLine icon="arrow-repeat">{tr('Fetching from ABDM…', 'ABDM से ला रहे हैं…')}</StateLine>}
        {fresh.length > 0 && <><SectionLabel>{tr('New this week', 'इस हफ़्ते नए')}</SectionLabel><Slab>{fresh.map(row)}</Slab></>}
        <SectionLabel>{fresh.length ? tr('Earlier', 'पहले के') : tr('All records', 'सभी रिकॉर्ड')}</SectionLabel>
        <Slab>{rest.map(row)}</Slab>
        <div className="gap" />
        <MDisclosure label={tr('Where these come from', 'ये कहाँ से आए')}>{tr('Fetched over ABDM. The hospital or lab keeps the original.', 'ABDM से लाए गए। मूल रिकॉर्ड अस्पताल या लैब के पास रहता है।')}</MDisclosure>
      </div>
      <Foot><MButton variant="secondary" block onClick={() => nav.push('abhaFacilities')}>{tr('Link a hospital or lab', 'अस्पताल या लैब जोड़ें')}</MButton></Foot>
    </>
  );
}

// ── Hospitals and labs your ABHA is linked to ─────────────────────────
const SCAN_NEARBY = [
  { id: 'nrb1', name: 'Willow Hospital', type: 'Hospital' }, { id: 'nrb2', name: 'Cedar Labs', type: 'Diagnostic lab' }, { id: 'nrb3', name: 'Corner Care Clinic', type: 'Clinic' },
];

function ScreenAbhaFacilities({ nav }) {
  const { tr, facilities: list, tweaks, setTweak } = useAbha(), [sheet, setSheet] = useScanState(null);   // a facility, or 'link'
  const total = list.reduce((n, f) => n + f.records, 0), close = () => setSheet(null);
  const unlink = (f) => { setTweak('unlinked', [...(tweaks.unlinked || []), f.id]); close(); nav.toast(tr(`${f.name} unlinked`, `${f.name} हटाया गया`), 'link-45deg'); };
  const ask = (f) => { close(); nav.toast(tr(`Link request sent to ${f.name}`, `${f.name} को अनुरोध भेजा`), 'send'); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Hospitals and labs', 'अस्पताल और लैब')} />
      <div className="scroll">
        {list.length ? <>
          <Dial size={200} parts={list.map(() => 'done')} label={tr(`${total} records from ${list.length} hospitals and labs`, `${list.length} अस्पतालों और लैब से ${total} रिकॉर्ड`)}><span className="n">{list.length}</span><span className="s">{tr('places', 'जगहें')}</span></Dial>
          <div className="gap-l" />
          <Slab>{list.map(f => <MRow key={f.id} pic={window.DB.faceOf(f.name) || 'hospital'} title={f.name.split(',')[0]} value={f.records} chev onClick={() => setSheet(f)}
            ariaLabel={tr(`${f.name}, ${f.records} records, updated ${f.sync}`, `${f.name}, ${f.records} रिकॉर्ड, अपडेट ${abhaWords(tr, f.sync)}`)} />)}</Slab>
        </> : <StateEmpty obj="hospital" title={tr('Nothing is linked', 'कुछ भी जुड़ा नहीं है')}>{tr('Link one to bring its records here.', 'रिकॉर्ड यहाँ लाने के लिए एक जोड़ें।')}</StateEmpty>}
      </div>
      <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => setSheet('link')}>{tr('Link a hospital or lab', 'अस्पताल या लैब जोड़ें')}</MButton></Foot>

      {sheet && sheet !== 'link' && (
        <BottomSheet title={sheet.name} sub={abhaWords(tr, `${sheet.type}, ${sheet.city}`)} onClose={close} foot={<div className="stack s">
          <MButton block onClick={() => { close(); nav.push('abhaRecords'); }}>{tr('See records', 'रिकॉर्ड देखें')}</MButton>
          <MButton variant="quiet" red block onClick={() => unlink(sheet)}>{tr('Unlink', 'हटाएँ')}</MButton>
        </div>}>
          <Rings cols={2} items={[
            { n: sheet.records, value: sheet.records, max: total, label: tr('Records', 'रिकॉर्ड') },
            { obj: 'clock', label: abhaWords(tr, sheet.sync).replace(/^./, x => x.toUpperCase()), s: tr('Updated', 'अपडेट') },
          ]} />
          <div className="gap" />
        </BottomSheet>
      )}
      {sheet === 'link' && (
        <BottomSheet title={tr('Link a hospital or lab', 'अस्पताल या लैब जोड़ें')} sub={tr('Near you. Add every place you visit.', 'आपके पास। जहाँ भी जाते हैं, सब जोड़ें।')} onClose={close}
          foot={<MButton block icon="qr-code-scan" onClick={() => { close(); nav.push('abhaScan'); }}>{tr('Scan their QR code', 'QR कोड स्कैन करें')}</MButton>}>
          {SCAN_NEARBY.map(f => <MRow key={f.id} pic={window.DB.faceOf(f.name) || 'hospital'} title={f.name} value={tr('Link', 'जोड़ें')} valueTone="act-text" ariaLabel={tr(`Link ${f.name}, ${f.type}`, `${f.name}, ${abhaWords(tr, f.type)}, जोड़ें`)} onClick={() => ask(f)} />)}
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ScreenAbhaScan, ScreenAbhaRecords, ScreenAbhaFacilities, abhaWords, abhaPlain });

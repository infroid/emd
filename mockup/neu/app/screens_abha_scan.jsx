// screens_abha_scan.jsx: check in at a counter with its QR code, the records that came over ABHA,
// and the hospitals and labs they come from.

const { useState: useScanState, useEffect: useScanEffect } = React;

// Sample data is written in English with dots and dashes. This turns it into a plain line, and into Hindi when that is on
const ABHA_HI = [[/Govt\. health centre/, 'सरकारी स्वास्थ्य केंद्र'], [/Diagnostic lab/, 'जाँच लैब'], [/Hospital/, 'अस्पताल'], [/Clinic/, 'क्लिनिक'], [/Bengaluru/, 'बेंगलुरु'], [/Daughter/, 'बेटी'], [/Son/, 'बेटा'],
  [/today/, 'आज'], [/^in (.*)/, '$1 में'], [/days ago/, 'दिन पहले'], [/weeks? ago/, 'हफ़्ते पहले'], [/days/, 'दिन'], [/months/, 'महीने'], [/Jan /, 'जनवरी '], [/just now/, 'अभी']];
const abhaPlain = (s) => String(s || '').replace(/ [—·] /g, ', ');
const abhaWords = (tr, s) => { const en = abhaPlain(s); return tr(en, ABHA_HI.reduce((t, [from, to]) => t.replace(from, to), en)); };
const abhaDay = (d) => d.replace(/^0/, '').replace(' 2026', '');   // this year needs no year

// ── Scan and share: camera, consent, a short wait, the token ──────────
const SCAN_AT = { name: 'Lakeside Hospital', token: 'A-142', counter: '07', ahead: 3 };

function ScanToken({ nav, tr }) {
  return (
    <>
      <MHeader leading={<MBack icon="x-lg" ariaLabel={tr('Close', 'बंद करें')} onClick={() => nav.pop()} />} title={SCAN_AT.name} sub={tr('General medicine', 'सामान्य चिकित्सा')} />
      <div className="scroll">
        <Dial label={tr(`Your token is ${SCAN_AT.token}`, `आपका टोकन ${SCAN_AT.token} है`)}>
          <span className="n">{SCAN_AT.token}</span><span className="s">{tr('Your token', 'आपका टोकन')}</span>
        </Dial>
        <div className="gap" />
        <h2 className="say center" role="status">{tr(`Go to counter ${SCAN_AT.counter} when it shows`, `टोकन दिखने पर काउंटर ${SCAN_AT.counter} पर जाएँ`)}</h2>
        <div className="gap-l" />
        <Facts items={[[SCAN_AT.ahead, tr('In the queue', 'कतार में')], [tr('~12 min', '~12 मिनट'), tr('Expected wait', 'अनुमानित इंतज़ार')]]} />
        <div className="gap-l" />
        <p className="small muted center">{tr('The desk has your profile. Today’s prescription and any lab reports will link to your ABHA.', 'डेस्क को आपकी प्रोफ़ाइल मिल गई है। आज की पर्ची और लैब रिपोर्ट आपके ABHA से जुड़ जाएँगी।')}</p>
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
      <MHeader leading={<MBack icon="x-lg" ariaLabel={tr('Close', 'बंद करें')} onClick={() => nav.pop()} />} title={tr('Scan and share', 'स्कैन और शेयर')}
        trailing={stage !== 'issuing' && <MIconBtn icon="lightning-charge" on={flash} ariaLabel={tr('Flash', 'फ्लैश')} onClick={() => setFlash(!flash)} />} />
      <div className="cam">
        {stage === 'issuing' ? <>
          <span className="spin" style={{ '--s': '64px' }} aria-hidden="true" />
          <h2 role="status">{tr('Getting your token', 'आपका टोकन ले रहे हैं')}</h2>
          <p className="muted">{tr('Sharing your ABHA profile', 'आपकी ABHA प्रोफ़ाइल भेजी जा रही है')}</p>
        </> : <>
          <div className="finder"><span className="plate"><QrMock size={136} seed="lakeside-hospital-opd" /></span><i /></div>
          <div className="gap-s" />
          <h2>{tr('Point at the ABHA QR code', 'ABHA QR कोड पर कैमरा रखें')}</h2>
          <p className="muted">{tr('At a registration desk, pharmacy or lab', 'रजिस्ट्रेशन डेस्क, फार्मेसी या लैब पर')}</p>
        </>}
      </div>
      {stage === 'confirm' && (
        <BottomSheet title={tr(`Share with ${SCAN_AT.name}?`, `${SCAN_AT.name} से साझा करें?`)} sub={tr('To register you for general medicine', 'सामान्य चिकित्सा में पंजीकरण के लिए')} onClose={() => nav.pop()}
          foot={<div className="stack s">
            <MButton block onClick={share}>{tr('Share and get a token', 'साझा करें और टोकन लें')}</MButton>
            <MButton variant="quiet" block onClick={() => nav.pop()}>{tr('Cancel', 'रद्द करें')}</MButton>
          </div>}>
          <KV rows={[[tr('Name', 'नाम'), id.name], [tr('ABHA number', 'ABHA नंबर'), id.number], [tr('Gender, age', 'लिंग, आयु'), `${tr(id.gender, { Male: 'पुरुष', Female: 'महिला' }[id.gender])}, ${window.DB.USER.age}`], [tr('Mobile', 'मोबाइल'), id.mobile]]} />
          <p className="small muted gap-t">{tr('Only this, no medical records or reports.', 'केवल यही, कोई मेडिकल रिकॉर्ड या रिपोर्ट नहीं।')}</p>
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
  const row = (r) => {
    const title = abhaPlain(r.title), sub = `${r.facility}, ${abhaDay(r.date)}`;
    return <MRow key={r.id} title={title} sub={sub} onClick={() => (r.go ? nav.push(...r.go) : nav.push('recordDetail', { cat: { OPConsultation: 'notes', Prescription: 'rx', ImmunizationRecord: 'vax', DischargeSummary: 'discharge' }[r.hiType] || (/x-ray/i.test(title) ? 'imaging' : 'labs'), title, sub, status: tr('Fetched', 'प्राप्त'), tone: 'teal' }))} />;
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
        <p className="small muted gap-t">{tr('Fetched over ABDM. The hospital or lab keeps the original.', 'ABDM से लाए गए। मूल रिकॉर्ड अस्पताल या लैब के पास रहता है।')}</p>
      </div>
      <Foot><MButton variant="secondary" block onClick={() => nav.push('abhaFacilities')}>{tr('Link another hospital or lab', 'एक और अस्पताल या लैब जोड़ें')}</MButton></Foot>
    </>
  );
}

// ── Hospitals and labs your ABHA is linked to ─────────────────────────
const SCAN_NEARBY = [
  { id: 'nrb1', name: 'Willow Hospital', type: 'Hospital' }, { id: 'nrb2', name: 'Cedar Labs', type: 'Diagnostic lab' }, { id: 'nrb3', name: 'Corner Care Clinic', type: 'Clinic' },
];
const SCAN_ICON = { Hospital: 'hospital', 'Diagnostic lab': 'clipboard2-pulse', Clinic: 'heart-pulse', 'Govt. health centre': 'building' };

function ScreenAbhaFacilities({ nav }) {
  const { tr, facilities: list, tweaks, setTweak } = useAbha(), [sheet, setSheet] = useScanState(null);   // a facility, or 'link'
  const total = list.reduce((n, f) => n + f.records, 0), close = () => setSheet(null);
  const unlink = (f) => { setTweak('unlinked', [...(tweaks.unlinked || []), f.id]); close(); nav.toast(tr(`${f.name} unlinked`, `${f.name} हटाया गया`), 'link-45deg'); };
  const ask = (f) => { close(); nav.toast(tr(`Link request sent to ${f.name}`, `${f.name} को अनुरोध भेजा`), 'send'); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Hospitals and labs', 'अस्पताल और लैब')} sub={list.length ? tr(`${list.length} linked, ${total} records`, `${list.length} जुड़े, ${total} रिकॉर्ड`) : undefined} />
      <div className="scroll">
        {list.length ? <>
          <Slab>{list.map(f => <MRow key={f.id} icon={SCAN_ICON[f.type]} title={f.name} sub={tr(`Updated ${f.sync}`, `अपडेट ${abhaWords(tr, f.sync)}`)} value={f.records} chev onClick={() => setSheet(f)}
            ariaLabel={tr(`${f.name}, ${f.records} records, updated ${f.sync}`, `${f.name}, ${f.records} रिकॉर्ड`)} />)}</Slab>
          <p className="small muted gap-t">{tr('Add the others you visit to see your full history.', 'पूरा इतिहास देखने के लिए बाकी भी जोड़ें।')}</p>
        </> : <StateEmpty icon="hospital" title={tr('Nothing is linked', 'कुछ भी जुड़ा नहीं है')}>{tr('Link a hospital or lab to bring its records here.', 'रिकॉर्ड यहाँ लाने के लिए अस्पताल या लैब जोड़ें।')}</StateEmpty>}
      </div>
      <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => setSheet('link')}>{tr('Link a hospital or lab', 'अस्पताल या लैब जोड़ें')}</MButton></Foot>

      {sheet && sheet !== 'link' && (
        <BottomSheet title={sheet.name} sub={abhaWords(tr, `${sheet.type}, ${sheet.city}`)} onClose={close} foot={<div className="stack s">
          <MButton block onClick={() => { close(); nav.push('abhaRecords'); }}>{tr('See records', 'रिकॉर्ड देखें')}</MButton>
          <MButton variant="quiet" red block onClick={() => unlink(sheet)}>{tr('Unlink', 'हटाएँ')}</MButton>
        </div>}>
          <KV rows={[[tr('Records linked', 'जुड़े रिकॉर्ड'), sheet.records], [tr('Last updated', 'आखिरी अपडेट'), abhaWords(tr, sheet.sync)]]} />
        </BottomSheet>
      )}
      {sheet === 'link' && (
        <BottomSheet title={tr('Link a hospital or lab', 'अस्पताल या लैब जोड़ें')} sub={tr('These are near you', 'ये आपके पास हैं')} onClose={close}
          foot={<MButton block icon="qr-code-scan" onClick={() => { close(); nav.push('abhaScan'); }}>{tr('Scan their QR code', 'QR कोड स्कैन करें')}</MButton>}>
          {SCAN_NEARBY.map(f => <MRow key={f.id} icon={SCAN_ICON[f.type]} title={f.name} sub={abhaWords(tr, f.type)} value={tr('Link', 'जोड़ें')} valueTone="act-text" ariaLabel={tr(`Link ${f.name}`, `${f.name} जोड़ें`)} onClick={() => ask(f)} />)}
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ScreenAbhaScan, ScreenAbhaRecords, ScreenAbhaFacilities, abhaWords, abhaPlain });

// screens_abha_extra.jsx: children whose ABHA you look after (verified parent or legal guardian only),
// and emergency access, which ABDM calls Break the Glass.

const { useState: useAbxState } = React;

// ── Children: the ring round a face is how far they are on the way to 18 ──
function ScreenAbhaDependents({ nav }) {
  const A = useAbha(), { tr } = A, deps = window.DB.ABHA.dependents || [], [sheet, setSheet] = useAbxState(null);   // a child, or 'new'
  const first = (d) => d.name.split(' ')[0], next = deps.find(d => !d.abha), age = (d) => +(d.rel.match(/\d+/) || [0])[0];   // next: a child without an ABHA
  const start = () => { setSheet(null); nav.toast(tr('Starting ABHA creation…', 'ABHA बनाना शुरू…'), 'person-plus'); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Children', 'बच्चे')} sub={tr('Under 18', '18 से कम उम्र')} trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />
      <div className="scroll">
        {deps.length ? <>
          <div className="gap-l" />
          <Rings cols={Math.min(deps.length, 2)} size={deps.length > 1 ? 128 : 232} items={deps.map(d => ({ name: d.name, label: d.name, s: d.abha || abhaWords(tr, d.rel), value: age(d), max: 18, aria: tr(`${d.name}, ${abhaWords(tr, d.rel)}, ${18 - age(d)} years until 18`, `${d.name}, ${abhaWords(tr, d.rel)}, 18 तक ${18 - age(d)} साल`) }))} />
        </> : <StateEmpty obj="teddy" title={tr('No child added yet', 'अभी कोई बच्चा नहीं जुड़ा')}>{tr('Add one with a birth certificate.', 'जन्म प्रमाणपत्र से जोड़ें।')}</StateEmpty>}
        <div className="gap-l" />
        <div className="stack">
          <MBanner icon="key">{deps.length === 1 ? tr(`At 18 the ABHA becomes theirs, in ${18 - age(deps[0])} years.`, `18 की उम्र में ABHA उनका हो जाता है, ${18 - age(deps[0])} साल बाद।`) : tr('At 18 the ABHA becomes theirs.', '18 की उम्र में ABHA उनका हो जाता है।')}</MBanner>
          <MBanner icon="person-check">{tr('Only for their verified parent or legal guardian.', 'केवल उनके सत्यापित माता-पिता या कानूनी अभिभावक के लिए।')}</MBanner>
        </div>
      </div>
      <Foot>
        {next && <MButton block onClick={() => setSheet(next)}>{tr(`Create ABHA for ${first(next)}`, `${first(next)} का ABHA बनाएँ`)}</MButton>}
        <MButton variant={next ? 'quiet' : 'secondary'} block icon="plus-lg" onClick={() => setSheet('new')}>{tr('Add a child', 'बच्चा जोड़ें')}</MButton>
      </Foot>
      {sheet && (
        <BottomSheet title={sheet.name ? tr(`Create ABHA for ${first(sheet)}`, `${first(sheet)} का ABHA बनाएँ`) : tr('Add a child', 'बच्चा जोड़ें')} sub={tr('You need one of these papers', 'इनमें से एक काग़ज़ चाहिए')} onClose={() => setSheet(null)}>
          <MRow pic="teddy" title={tr('Newborn', 'नवजात')} sub={tr('Birth certificate that names you', 'जन्म प्रमाणपत्र, जिस पर आपका नाम हो')} onClick={start} />
          <MRow pic="people" title={tr('Child under 18', '18 से कम उम्र का बच्चा')} sub={tr('Birth certificate or court order', 'जन्म प्रमाणपत्र या न्यायालय आदेश')} onClick={start} />
          <p className="small muted gap-t">{tr('Only for their verified parent or legal guardian. Adults create their own and can share records with you.', 'केवल उनके सत्यापित माता-पिता या कानूनी अभिभावक के लिए। वयस्क अपना खुद बनाते हैं और आपसे रिकॉर्ड साझा कर सकते हैं।')}</p>
        </BottomSheet>
      )}
    </>
  );
}

// ── Emergency access (ABDM emergency consent, tied to SOS) ────────────
// Fail-closed: off on every launch. Turning it on needs an explicit confirmation and a stand-in for the
// device unlock that says it is one. What can be read and for how long each have one source.
const BTG_SCOPE = [['blood', 'Blood group', 'ब्लड ग्रुप'], ['pillbottle', 'Current medicines', 'चल रही दवाएँ'], ['allergy', 'Allergies', 'एलर्जी'], ['mannequin', 'Active conditions', 'मौजूदा बीमारियाँ']];
const BtgScope = ({ tr }) => <Signs items={BTG_SCOPE.map(([obj, en, hi]) => ({ obj, t: tr(en, hi) }))} />;
const BTG_TZ = (() => { try { return Intl.DateTimeFormat().resolvedOptions().timeZone; } catch (e) { return 'local'; } })();
const btgWhen = (d) => (d.at ? new Date(d.at) : null);
const btgReady = (d) => d.id !== 'custom' || (!!btgWhen(d) && btgWhen(d).getTime() > window.DB.now().getTime());   // an invalid date is never ready
const btgNow = () => { const t = window.DB.now(); return new Date(t - t.getTimezoneOffset() * 6e4).toISOString().slice(0, 16); };   // now, the way a date field writes it
function btgLasts(d, tr) {
  if (d.id === 'custom') { const s = abhaWords(tr, fmtStamp(btgWhen(d))); return tr(`until ${s}`, `${s} तक`); }
  return d.id === '7d' ? tr('for 7 days', '7 दिन के लिए') : tr('for 24 hours', '24 घंटे के लिए');
}

function BtgSheet({ tr, name, start, onConfirm, onClose }) {
  const [d, setD] = useAbxState(start), [err, setErr] = useAbxState(''), ready = btgReady(d), when = btgWhen(d);
  const set = (k, v) => { setErr(''); setD({ ...d, [k]: v }); };
  const missing = !when ? tr('Pick a date and a time.', 'तारीख और समय दोनों चुनें।') : isNaN(when) ? tr('That date and time is not valid.', 'यह तारीख और समय मान्य नहीं है।') : tr('Choose a time in the future.', 'आगे का समय चुनें।');
  const confirm = () => {
    if (!btgReady(d)) { setErr(tr('Choose a time in the future first.', 'पहले आगे का समय चुनें।')); return; }
    if (window.NetSim.offline) { setErr(tr('You are offline, so your phone can’t be checked. Emergency access stays off.', 'आप ऑफ़लाइन हैं, इसलिए फ़ोन की जाँच नहीं हो सकती। आपातकालीन पहुँच बंद रहेगी।')); return; }
    onConfirm(d);
  };
  return (
    <BottomSheet title={tr('Turn on emergency access?', 'आपातकालीन पहुँच चालू करें?')} sub={tr('Nothing is shared until a verified doctor or hospital asks.', 'सत्यापित डॉक्टर या अस्पताल के माँगने तक कुछ साझा नहीं होता।')} onClose={onClose}
      foot={<div className="stack s">
        <MBanner tone="warn">{coRecall(tr, true)}</MBanner>
        <MButton block disabled={!ready} onClick={confirm}>{tr('Unlock phone and turn on', 'फ़ोन अनलॉक करें और चालू करें')}</MButton>
        <MButton variant="quiet" block onClick={onClose}>{tr('Leave it off', 'बंद रहने दें')}</MButton>
      </div>}>
      <SectionLabel>{tr(`${name}, read only`, `${name}, केवल पढ़ना`)}</SectionLabel>
      <BtgScope tr={tr} />
      <SectionLabel>{tr('Each request lasts', 'हर अनुरोध चलेगा')}</SectionLabel>
      <div className="stack">
        <MSeg label={tr('How long each granted request lasts', 'हर मंज़ूर अनुरोध कितनी देर चलेगा')} options={[{ value: '24h', label: tr('24 hours', '24 घंटे') }, { value: '7d', label: tr('7 days', '7 दिन') }, { value: 'custom', label: tr('Pick a date', 'तारीख चुनें') }]} value={d.id} onChange={v => set('id', v)} />
        {d.id === 'custom' && <>
          <MField type="datetime-local" ariaLabel={tr('Access ends on', 'पहुँच कब ख़त्म होगी')} min={btgNow()} value={d.at} onChange={e => set('at', e.target.value)} />
          <p className={`small ${ready ? 'muted' : 'warn'}`} role="status">{ready ? tr(`Ends ${fmtStamp(when)}.`, `${abhaWords(tr, fmtStamp(when))} पर ख़त्म।`) : missing}{!/Kolkata|Calcutta/.test(BTG_TZ) && ` ${tr(`Your phone is on ${BTG_TZ} time.`, `आपका फ़ोन ${BTG_TZ} समय पर है।`)}`}</p>
        </>}
        <MBanner icon="bell">{tr('You are always told.', 'हर बार आपको सूचना मिलती है।')}</MBanner>
        {err && <MBanner tone="error" role="alert">{err}</MBanner>}
      </div>
      <ProtoBox label={tr('Prototype, nothing is really checked', 'प्रोटोटाइप, असल में कोई जाँच नहीं')}>
        <p>{tr('Real ABDM consent needs a phone unlock and a check by the server. Neither happens here. The button stands in for both.', 'असली ABDM सहमति में फ़ोन अनलॉक और सर्वर की जाँच ज़रूरी है। यहाँ दोनों नहीं होते। बटन दोनों की जगह है।')}</p>
      </ProtoBox>
    </BottomSheet>
  );
}

function ScreenAbhaEmergency({ nav }) {
  const { tr, identity, tweaks, setTweak } = useAbha(), { on, dur, log } = tweaks.btg || { on: false, dur: { id: '24h', at: '' }, log: [] }, [sheet, setSheet] = useAbxState(false);
  const save = (on, dur, what) => setTweak('btg', { on, dur, log: [{ what, when: window.DB.now().toLocaleTimeString([], { hour: 'numeric', minute: '2-digit' }) }, ...log].slice(0, 5) });
  const lasts = btgLasts(dur, tr);
  const toggle = (next) => {
    if (next) { setSheet(true); return; }   // the switch never turns it on by itself
    save(false, dur, tr('Turned off, new requests are refused', 'बंद किया, नए अनुरोध अस्वीकार होंगे'));
    nav.toast(tr('Emergency access is off', 'आपातकालीन पहुँच बंद है'), 'shield-lock');
  };
  const confirm = (d) => {
    setSheet(false);
    save(true, d, tr(`Turned on, each request ${btgLasts(d, tr)}`, `चालू किया, हर अनुरोध ${btgLasts(d, tr)}`));
    nav.toast(tr('Emergency access is on', 'आपातकालीन पहुँच चालू है'), 'shield-check');
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Emergency access', 'आपातकालीन पहुँच')} />
      <div className="scroll">
        <Moment small obj={on ? 'unlock' : 'lock'} title={on ? tr('Open on request', 'माँगने पर खुलेगी') : tr('Closed', 'बंद')}>
          <p>{on ? tr('Nothing is shared until a verified doctor or hospital asks.', 'सत्यापित डॉक्टर या अस्पताल के माँगने तक कुछ साझा नहीं होता।') : tr('No doctor or hospital can ask for your records in an emergency.', 'आपात स्थिति में कोई डॉक्टर या अस्पताल आपके रिकॉर्ड नहीं माँग सकता।')}</p>
        </Moment>
        <div className="gap" />
        <Slab><MRow title={tr('Allow emergency requests', 'आपातकालीन अनुरोध की अनुमति')} sub={on ? tr(`Each lasts ${lasts}`, `हर अनुरोध ${lasts}`) : undefined} end={<MSwitch on={on} onChange={toggle} label={tr('Allow emergency requests', 'आपातकालीन अनुरोध की अनुमति')} />} /></Slab>
        <SectionLabel>{on ? tr('They can read only', 'वे केवल यह पढ़ सकेंगे') : tr('If allowed, they can read only', 'अनुमति देने पर वे केवल यह पढ़ सकेंगे')}</SectionLabel>
        <BtgScope tr={tr} />
        <p className="small muted center gap-t">{tr('No reports or prescriptions', 'कोई रिपोर्ट या पर्ची नहीं')}</p>
        <div className="gap-l" />
        <div className="stack">
          <MBanner icon="bell">{tr('You are always told, and it is logged.', 'हर बार आपको सूचना मिलती है और वह दर्ज होता है।')}</MBanner>
          <MBanner icon="info-circle">{coRecall(tr, !on)}</MBanner>
        </div>
        <SectionLabel action={tr('History', 'इतिहास')} onAction={() => nav.push('abhaConsent', { tab: 'history' })}>{tr('On this phone', 'इस फ़ोन पर')}</SectionLabel>
        {log.length ? <Slab>{log.map((l, i) => <MRow key={i} title={l.what} sub={tr(`Settings change, ${l.when}`, `सेटिंग में बदलाव, ${l.when}`)} />)}</Slab>
          : <p className="muted">{tr('No request yet.', 'अभी कोई अनुरोध नहीं।')}</p>}
      </div>
      {sheet && <BtgSheet tr={tr} name={identity.name} start={dur} onConfirm={confirm} onClose={() => setSheet(false)} />}
    </>
  );
}

Object.assign(window, { ScreenAbhaDependents, ScreenAbhaEmergency });

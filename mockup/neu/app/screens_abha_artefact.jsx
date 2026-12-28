// screens_abha_artefact.jsx: one consent in a sentence. The raw record that the ABDM consent manager
// (HIE-CM) exchanges, aligned with FHIR R4, is folded away for whoever has to check it.

const { useState } = React;

// ── date helpers ('1 Jan 2026' → ISO) ────────────────────────────────
const AB_MONTHS = { Jan: '01', Feb: '02', Mar: '03', Apr: '04', May: '05', Jun: '06', Jul: '07', Aug: '08', Sep: '09', Oct: '10', Nov: '11', Dec: '12' };
function abIso(dmy, t) {
  const m = /^(\d{1,2}) ([A-Za-z]{3}) (\d{4})$/.exec((dmy || '').trim());
  if (!m) return '2026-06-12T' + (t || '09:41:00') + '.000Z';
  return `${m[3]}-${AB_MONTHS[m[2]] || '06'}-${String(m[1]).padStart(2, '0')}T${t || '00:00:00'}.000Z`;
}

// '24 hours', 'in 7 days' or '6 months', counted from the demo day at the time the artefact is stamped → ISO
function abEnd(s) {
  const [, n, unit] = /(\d+) (hour|day|month|year)/.exec(s || '') || [0, 1, 'day'], d = new Date(Date.UTC(2026, 5, 12, 9, 41, 12));
  if (unit === 'hour') d.setUTCHours(d.getUTCHours() + +n); else if (unit === 'day') d.setUTCDate(d.getUTCDate() + +n); else d.setUTCMonth(d.getUTCMonth() + n * (unit === 'year' ? 12 : 1));
  return d.toISOString();
}

const PURPOSE_CODE = { 'Care Management': 'CAREMGT', 'Break the Glass': 'BTG', 'Self Requested': 'PATRQT', 'Public Health': 'PUBHLTH', 'Healthcare Payment': 'HPAYMT' };

function buildArtefact(item, kind, id) {
  const who = item.grantedTo || item.requester;
  // Doctor REGNO comes from the clinician's single credential record (DB.docCred)
  const cred = item.kind === 'Doctor' ? window.DB.docCred(who) : null;
  const slug = (item.org || who || 'hiu').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
  // The kind of record and its own number, so no two consents share an id
  const kin = [...String(item.id)].reduce((a, ch) => (Math.imul(a, 31) + ch.charCodeAt(0)) >>> 0, 7).toString(16).padStart(8, '0');
  const consentId = `${kin}-9b04-42d8-91ee-${String(item.id).replace(/\D/g, '').padStart(12, '0').slice(-12)}`;
  return {
    status: kind === 'request' ? 'REQUESTED' : 'GRANTED',
    timestamp: abIso(/\d{4}/.test(item.grantedOn || '') ? item.grantedOn : '12 Jun 2026', '09:41:12'),
    consentDetail: {
      consentId,
      createdAt: abIso(/\d{4}/.test(item.grantedOn || '') ? item.grantedOn : '12 Jun 2026', '08:00:00'),
      purpose: {
        text: item.purpose,
        code: PURPOSE_CODE[item.purpose] || 'CAREMGT',
        refUri: 'https://abdm.gov.in/consent/purpose',
      },
      patient: { id: id.address },
      careContexts: [
        { patientReference: 'EMD-PT-2291', careContextReference: 'EP-OPD-9021' },
        { patientReference: 'EMD-PT-2291', careContextReference: 'EP-LAB-8817' },
      ],
      hiu: { id: `${slug}-hiu`, name: item.org || who },
      requester: {
        name: who,
        identifier: item.kind === 'Doctor'
          ? { type: 'REGNO', value: cred ? cred.reg : 'UNVERIFIED', system: 'https://www.nmc.org.in' }
          : item.kind === 'Hospital' ? { type: 'FACILITY', value: 'HFR-IN2710004521', system: 'https://facility.abdm.gov.in' }
            : { type: 'NAME', value: 'UNVERIFIED', system: 'none' },
      },
      hiTypes: item.hiTypes,
      permission: {
        accessMode: 'VIEW',
        dateRange: { from: abIso(item.from), to: abIso(item.to, '23:59:59') },
        dataEraseAt: abEnd(item.expires || item.expiry),
        frequency: { unit: 'HOUR', value: 1, repeats: 0 },
      },
      consentManager: { id: 'easemydisease-cm@abdm' },
    },
    signature: kind === 'request' ? null : 'MEUCIQDkEgz4vXoT7SmR…RZk1uKp4hFYx4S0aWn0=',
  };
}

// ── Screen ────────────────────────────────────────────────────────────
const ART_PURPOSE_HI = { 'Care Management': 'इलाज', 'Break the Glass': 'आपात स्थिति', 'Self Requested': 'आपके अपने उपयोग', 'Public Health': 'जन स्वास्थ्य', 'Healthcare Payment': 'इलाज के भुगतान' };

function RawRecordSheet({ artefact, asked, nav, tr, onClose }) {
  const json = JSON.stringify(artefact, null, 2);
  const copy = async () => {
    try { await navigator.clipboard.writeText(json); nav.toast(tr('Raw record copied', 'मूल रिकॉर्ड कॉपी हुआ'), 'clipboard-check'); }
    catch (e) { nav.toast(tr('Could not copy. Select the text instead', 'कॉपी नहीं हुआ। टेक्स्ट चुनकर कॉपी करें'), 'exclamation-circle'); }   // the browser said no
  };
  return (
    <BottomSheet title={tr('Raw record', 'मूल रिकॉर्ड')} sub={tr('The FHIR R4 file the ABDM consent manager exchanges', 'ABDM सहमति प्रबंधक यही FHIR R4 फ़ाइल भेजता है')} onClose={onClose} foot={<div className="btns">
      <MButton variant="secondary" onClick={copy}>{tr('Copy', 'कॉपी करें')}</MButton>
      <MButton variant="secondary" onClick={() => nav.toast(tr('consent-artefact.json saved', 'consent-artefact.json सहेजा गया'), 'download')}>{tr('Download', 'डाउनलोड')}</MButton>
    </div>}>
      <MField label="consent-artefact.json" multiline readOnly rows={12} value={json} />
      <p className="small muted gap-t">{asked ? tr('Unsigned. The signature is added when you approve.', 'अहस्ताक्षरित। हस्ताक्षर आपकी स्वीकृति पर जुड़ता है।') : tr('Verify it with the HIE-CM public key.', 'इसे HIE-CM की सार्वजनिक कुंजी से जाँचें।')}</p>
    </BottomSheet>
  );
}

function ScreenConsentArtefact({ nav, params }) {
  const A = useAbha(), { tr } = A, [raw, setRaw] = useState(false), kind = (params && params.kind) || 'consent', asked = kind === 'request';
  const item = (asked ? A.requests : A.consents).find(x => x.id === (params && params.id));
  const head = <MHeader leading={<MBack onClick={() => nav.pop()} />} title={tr('Consent', 'सहमति')} trailing={<LangToggle lang={A.lang} onChange={(v) => A.setTweak('lang', v)} />} />;
  if (!item) return <>{head}<div className="scroll"><StateEmpty icon="file-earmark-x" title={tr('This consent is no longer available', 'यह सहमति अब उपलब्ध नहीं है')} actionLabel={tr('Go back', 'वापस जाएँ')} onAction={() => nav.pop()} /></div></>;

  const who = item.grantedTo || item.requester, types = item.hiTypes || [], n = tr(`${types.length} ${types.length === 1 ? 'kind' : 'kinds'}`, `${types.length} तरह के`), why = tr(item.purpose.toLowerCase(), ART_PURPOSE_HI[item.purpose] || item.purpose), day = (d) => d.replace(/^0/, ''), since = item.from.slice(-4) === item.to.slice(-4) ? day(item.from).slice(0, -5) : day(item.from);
  return (
    <>
      {head}
      <div className="scroll">
        <h2 className="say">{asked ? tr(`${who} is asking to see ${n} of your records`, `${who} आपके ${n} रिकॉर्ड देखना चाहते हैं`)
          : tr(`${who} can see ${n} of your records`, `${who} आपके ${n} रिकॉर्ड देख सकते हैं`)}</h2>
        <p className="muted">{asked ? tr(`For ${why}. Nothing is shared until you approve.`, `${why} के लिए। आपकी स्वीकृति तक कुछ साझा नहीं होता।`)
          : tr(`For ${why}. Every access is logged, and you can stop it any time.`, `${why} के लिए। हर पहुँच दर्ज होती है, और आप इसे कभी भी रोक सकते हैं।`)}</p>
        <div className="gap-l" />
        <Slab><KV rows={[
          [tr('Records', 'रिकॉर्ड'), hiWords(types, tr)],
          [asked ? tr('Would last', 'चलेगी') : tr('Ends', 'ख़त्म होगी'), abhaWords(tr, item.expires || item.expiry)],
          [tr('Dated', 'तारीख'), tr(`${since} to ${day(item.to)}`, `${since} से ${day(item.to)}`)],
          [tr('Access', 'पहुँच'), tr('View only, no edits', 'केवल देखना, कोई बदलाव नहीं')],
          [tr('Signature', 'हस्ताक्षर'), asked ? tr('Not until you approve', 'आपकी स्वीकृति तक नहीं') : tr('Signed, HIE-CM', 'हस्ताक्षरित, HIE-CM')],
        ]} /></Slab>
        <Slab><MRow title={tr('Raw record', 'मूल रिकॉर्ड')} sub={tr('The file behind it, for developers', 'इसके पीछे की फ़ाइल, डेवलपर के लिए')} onClick={() => setRaw(true)} /></Slab>
      </div>
      {raw && <RawRecordSheet artefact={buildArtefact(item, kind, A.identity)} asked={asked} nav={nav} tr={tr} onClose={() => setRaw(false)} />}
    </>
  );
}

Object.assign(window, { ScreenConsentArtefact, buildArtefact });

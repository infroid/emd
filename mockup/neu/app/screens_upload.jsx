// screens_upload.jsx: add a record. Pick where it comes from, wait while it is read, check the values, save.
// Nothing is saved or scored until the person has checked it and pressed save.
// "Save the original only" keeps the document and none of the values.

const { useState, useEffect, useRef } = React;

const UP_SRC = {
  camera: { file: 'Scan, page 1.jpg', meta: '1 page, 2.1 MB' },
  photos: { file: 'IMG_2214.jpg', meta: '1 page, 1.8 MB' },
  file: { file: 'Lipid_Panel_Report.pdf', meta: '2 pages, 1.2 MB' },
};
const UP_STOP = { upload: 40, reading: 64 };   // where the demo breaks off when it is offline

// The same values as the lipid report in data.jsx, so the check and the saved record never disagree
const OCR_INIT = [
  { k: 'Type', v: 'Lipid Panel', page: 1 },
  { k: 'Lab', v: 'Bluebird Labs', page: 1 },
  { k: 'Date', v: 'Wed 10 Jun', page: 1 },
  { k: 'Patient', page: 1 },
  { k: 'LDL Cholesterol', v: '92', unit: 'mg/dL', page: 1 },
  { k: 'HDL Cholesterol', v: '64', unit: 'mg/dL', unsure: true, why: 'It is blurry. It could be 64 or 84.', maybe: ['64', '84'], page: 1 },
  { k: 'Triglycerides', v: '172', unit: 'mg/dL', page: 1 },
  { k: 'Total / HDL ratio', v: '3.4', page: 2 },
  { k: "Doctor's note", v: '', unsure: true, why: 'The writing could not be read.', page: 2 },
];
const FILE_CATS = ['labs', 'rx', 'imaging', 'notes', 'discharge'], CAT_PICS = { labs: 'lab', rx: 'pillbottle', imaging: 'xray', notes: 'stethoscope', discharge: 'bed' }, catName = (id) => window.DB.REC_CATS.find(c => c.id === id).title;

// Saves what was checked as a record of its own. The lab's word for a value holds only while the number is the
// lab's: one you corrected or did not check is not judged, it says so
function saveRecord(fields, cat, original) {
  const { LABS, CAT_RECORDS, REC_CATS } = window.DB, at = (k) => fields.find(f => f.k === k), text = (k) => at(k).v || 'Not given';
  const report = cat === 'labs' && !original, id = `own${LABS.length}`,   // only a lab report has values to show. Any other paper is kept as a document
    title = text('Type'), lab = text('Lab'), date = text('Date');
  const values = LABS.find(l => l.id === 'lipid').values.map(x => {
    const f = at(x.name), draft = f.unsure && !f.checked, sure = f.v && f.v === f.read && !draft;
    return { ...x, val: f.v || 'Blank', unit: f.v ? x.unit : '', ...(!sure && { flag: draft ? 'Not checked' : 'Unreviewed', tone: 'amber', note: draft ? '' : f.v ? 'Corrected by you' : 'Left blank by you' }) };
  });
  const note = at("Doctor's note"), paper = [['Patient', text('Patient')], [note.k, note.v || (note.checked ? 'Blank' : 'Not checked yet')]];
  if (report) LABS.push({ id, title, lab, date, own: true, ask: 'General medicine', values, paper });
  CAT_RECORDS[cat].unshift([title, `${lab} · ${date}`, original ? 'Original only' : 'Added by you', 'blue', report ? `lab:${id}` : '']);
  REC_CATS.find(c => c.id === cat).n += 1;
  return report ? ['labDetail', { id }] : recordTo(cat, CAT_RECORDS[cat][0]);
}

// ── Correct one value ─────────────────────────────────────────────────
function UpEdit({ f, onSave, onClose, onLook }) {
  const [val, setVal] = useState(f.v), [tried, setTried] = useState(false), v = val.trim(), { readDay, now } = window.DB;
  const wrong = f.k === 'Date' && v && !(readDay(v) <= now() && readDay(v)) && 'Enter a day that has passed, like 10 Jun 2026', done = () => (wrong ? setTried(true) : onSave(v));
  return (
    <BottomSheet title={f.k} sub={`Page ${f.page}. ${f.unsure ? f.why : `We read ${f.read} ${f.unit || ''}`}`} onClose={onClose}
      foot={<div className="stack s">
        <MButton block onClick={done}>{!v ? 'Leave it blank' : v === f.read ? 'This is correct' : 'Save correction'}</MButton>
        <MButton variant="quiet" block onClick={onLook}>See the original</MButton>
      </div>}>
      {f.maybe && <><MSeg label="Which one is on the paper?" options={f.maybe} value={v} onChange={setVal} /><div className="gap" /></>}
      <MField label={f.unit ? `Value in ${f.unit}` : 'Value'} value={val} onChange={e => setVal(e.target.value)} onKeyDown={e => { if (e.key === 'Enter') { e.preventDefault(); done(); } }} error={tried && wrong}
        placeholder="As on the paper" help="Exactly as on the paper. Blank if you cannot read it." />
    </BottomSheet>
  );
}

// ── Check what was read ───────────────────────────────────────────────
const UP_PICS = { Type: 'report', Lab: 'lab', Date: 'calendar', Patient: 'user', "Doctor's note": 'stethoscope' };   // what is written on the paper, each by its object
const upScale = (f) => (window.DB.LABS.find(l => l.id === 'lipid').values.find(x => x.name === f.k) || {}).scale;
function UpReview({ nav, meta, fields, setFields, cat, setCat, onSave }) {
  const [sheet, setSheet] = useState(null), [look, setLook] = useState(false), [twin, setTwin] = useState(true), close = () => setSheet(null);
  const open = fields.filter(f => f.unsure && !f.checked), rest = fields.filter(f => !open.includes(f)), measured = rest.filter(upScale);
  const save = (v) => {
    setFields(fs => fs.map(f => (f.k === sheet.k ? { ...f, v, checked: true } : f)));
    close(); nav.toast(v === sheet.read ? 'Checked' : 'Corrected. The original is unchanged', 'check2');
  };
  const said = (f) => `${f.k}, ${f.v ? `${f.v} ${f.unit || ''}` : f.checked ? 'blank' : 'not read'}. ${open.includes(f) ? `${f.why} Please check` : f.checked ? 'Checked by you' : 'Read clearly'}`;
  const gauge = (f) => { const [min, max, lo, hi] = upScale(f), n = parseFloat(f.v); return { value: isNaN(n) ? undefined : n, min, max, lo: lo > min ? lo : undefined, hi: hi < max ? hi : undefined }; };
  const row = (f) => <MRow key={f.k} lead={<Avatar pic={(f.k === 'Patient' && window.DB.faceOf(f.v)) || UP_PICS[f.k]} />} title={f.v || 'Blank'} sub={f.checked ? `${f.k}, checked by you` : f.k} ariaLabel={said(f)} onClick={() => setSheet(f)} />;
  return (
    <>
      <div className="scroll">
        <h2 className="say center">{open.length ? `Please check ${open.length} value${open.length > 1 ? 's' : ''}` : 'Is this right?'}</h2>
        <p className="muted center">Nothing is saved yet</p>
        <div className="gap" />
        {open.map(f => (upScale(f) ? (
          <React.Fragment key={f.k}>
            <Dial size={200} tone="watch" {...gauge(f)} onClick={() => setSheet(f)} label={said(f)}><span className="s">{f.k}</span><span className="n">{f.v || '?'}</span><span className="s">{f.unit}</span></Dial>
            {f.maybe && <p className="center warn strong gap-t">{f.maybe.join(' or ')}?</p>}
            <div className="gap" />
          </React.Fragment>
        ) : <Slab key={f.k}><MRow lead={<Avatar pic={UP_PICS[f.k]} />} title={f.k} sub="Could not be read" tone="warn" ariaLabel={said(f)} onClick={() => setSheet(f)} /></Slab>))}
        {twin && <><div className="gap-s" /><StateLine icon="files" tone="warn" act="Look" onAct={() => setSheet('twin')}>Already in your records?</StateLine></>}
        <SectionLabel>{open.length ? 'Read clearly' : 'On the paper'}</SectionLabel>
        <Rings cols={measured.length > 3 ? 2 : 3} items={measured.map(f => ({ ...gauge(f), n: f.v || 'Blank', u: f.v && f.unit, label: f.k, s: f.checked && 'Checked by you', aria: said(f), onClick: () => setSheet(f) }))} />
        <div className="gap-l" />
        <Slab>{rest.filter(f => !upScale(f)).map(row)}</Slab>
        <SectionLabel>Saved with it</SectionLabel>
        <Slab>
          <MRow pic="pdf" title="The original" sub="Kept unchanged" onClick={() => setLook(true)} />
          <MRow pic={CAT_PICS[cat]} title={catName(cat)} sub={cat === FILE_CATS[0] ? 'Suggested' : 'Your choice'} onClick={() => setSheet('cat')} />
        </Slab>
      </div>
      <Foot note={open.length ? 'Unchecked values stay drafts, not in your scores' : undefined}>
        <MButton block onClick={onSave}>{open.length ? `Save, ${open.length} not checked` : 'Save to my records'}</MButton>
      </Foot>
      {sheet && sheet.k && <UpEdit f={sheet} onSave={save} onClose={close} onLook={() => setLook(true)} />}
      {sheet === 'twin' && (
        <BottomSheet title="Already in your records?" sub="Saving this one keeps both." onClose={close}>
          <MRow lead={<Leaf d="10" m="Jun" />} title="Lipid Panel" sub="Bluebird Labs" />
          <div className="gap" />
          <div className="stack">
            <MButton variant="secondary" block onClick={() => { close(); nav.push('labDetail', { id: 'lipid' }); }}>Open the saved one</MButton>
            <MButton variant="quiet" block onClick={() => { setTwin(false); close(); }}>Keep both</MButton>
          </div>
        </BottomSheet>
      )}
      {sheet === 'cat' && (
        <BottomSheet title="Save under" sub="This never changes the document" onClose={close}>
          <div role="radiogroup" aria-label="Save under">{FILE_CATS.map(c => <MRow key={c} pic={CAT_PICS[c]} title={catName(c)} sub={c === FILE_CATS[0] ? 'Suggested' : undefined} picked={c === cat} onClick={() => { setCat(c); close(); }} />)}</div>
        </BottomSheet>
      )}
      {look && (
        <BottomSheet title={meta.file} sub={meta.meta} onClose={() => setLook(false)} foot={<MButton variant="secondary" block onClick={() => setLook(false)}>Close</MButton>}>
          <Moment small obj="report" title="The original"><p>The full scan opens here in the real app. It is never changed.</p></Moment>
        </BottomSheet>
      )}
    </>
  );
}

// ── The flow ──────────────────────────────────────────────────────────
function ScreenUpload({ nav }) {
  const P = usePatient(), name = (P && P.active && P.active.name) || 'You';
  const fresh = () => OCR_INIT.map(f => { const v = f.k === 'Patient' ? name : f.v; return { ...f, v, read: v }; });
  const [stage, setStage] = useState('pick');   // pick, perm, provider, upload, reading, error, review, filed
  const [src, setSrc] = useState(null);         // camera, photos, file, provider, health
  const [srcName, setSrcName] = useState(''), [pct, setPct] = useState(0), [errKind, setErrKind] = useState('upload');
  const [fields, setFields] = useState(fresh), [cat, setCat] = useState(FILE_CATS[0]);
  const [mode, setMode] = useState('values'), saved = useRef(null);   // what was saved: values, original, sync, and where it is
  const [menu, setMenu] = useState(false), [sim, setSim] = useState({ camBlocked: false, ocrFail: false }), simRef = useRef(sim); simRef.current = sim;
  const sync = src === 'provider' || src === 'health', meta = UP_SRC[src] || UP_SRC.file;

  useEffect(() => {
    if (stage !== 'upload' && stage !== 'reading') return;
    const isUp = stage === 'upload';
    const t = setInterval(() => setPct(p => {
      const off = window.NetSim.offline || (!isUp && !sync && simRef.current.ocrFail);
      if (off && p >= UP_STOP[stage]) { clearInterval(t); setErrKind(stage); setStage('error'); return p; }
      if (p >= 100) {
        clearInterval(t);
        if (isUp) { setStage('reading'); return 0; }
        if (sync) { setMode('sync'); setStage('filed'); } else setStage('review');
        return 100;
      }
      return Math.min(100, p + (isUp ? 10 : 8));
    }), isUp ? 90 : 120);
    return () => clearInterval(t);
  }, [stage]);

  const start = (s, to, from = '') => { setSrc(s); setSrcName(from); setPct(0); setFields(fresh()); setStage(to); };
  const toPick = () => { setStage('pick'); setPct(0); };
  const cancel = () => { toPick(); nav.toast('Cancelled. Nothing was saved', 'x-circle'); };
  const back = () => {
    if (stage === 'provider' || stage === 'perm' || stage === 'error') return toPick();
    if (stage === 'upload' || stage === 'reading') return cancel();
    if (stage === 'review') { toPick(); nav.toast('Nothing was saved', 'x-circle'); return; }
    nav.pop();
  };
  const file = (m) => { saved.current = saveRecord(fields, cat, m === 'original'); setMode(m); setStage('filed'); };
  const flip = (k) => setSim(s => ({ ...s, [k]: !s[k] }));
  const drafts = fields.filter(f => f.unsure && !f.checked).length;
  const waiting = stage === 'upload' ? 'Uploading' : src === 'provider' ? 'Fetching' : src === 'health' ? 'Syncing' : 'Reading';
  const view = () => (src === 'provider' ? nav.replace('abhaRecords') : nav.replace(...saved.current));

  return (
    <>
      {stage !== 'filed' && <MHeader title={{ review: 'Check and save', provider: 'Hospital or lab' }[stage] || 'Add a record'} leading={<MBack onClick={back} />}
        trailing={stage === 'review' && <MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />}
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: 'file-earmark-lock', label: 'Save the original only', onClick: () => file('original') },
        { icon: 'trash', label: 'Discard', tone: 'danger', onClick: () => { nav.pop(); nav.toast('Discarded. Nothing was saved', 'trash'); } },
      ]} />}

      {stage === 'pick' && (
        <div className="scroll">
          <Dial size={220} onClick={() => (sim.camBlocked ? setStage('perm') : start('camera', 'upload'))} label="Camera, photograph the paper"><Obj name="camera" size={104} /><span className="t">Camera</span></Dial>
          <div className="gap-l" />
          <Keys big cols={2} items={[
            { obj: 'photo', label: 'Photos', aria: 'Photos, choose a photo', onClick: () => start('photos', 'upload') },
            { obj: 'pdf', label: 'File', aria: 'File, choose a file', onClick: () => start('file', 'upload') },
            { obj: 'hospital', label: 'Hospital or lab', aria: 'Hospital or lab, with your ABHA consent', onClick: () => setStage('provider') },
            { obj: 'watch', label: 'Apple Health', aria: 'Apple Health, vitals, steps and sleep', onClick: () => start('health', 'reading', 'Apple Health') },
          ]} />
          <div className="gap-l" />
          <p className="center">You check it before anything is saved.</p>
          <p className="small muted center">JPG, PNG, HEIC, PDF. Up to 20 pages, 25 MB</p>
          <ProtoBox>
            <MRow title="Camera blocked" end={<MSwitch on={sim.camBlocked} onChange={() => flip('camBlocked')} label="Camera blocked" />} />
            <MRow title="Reading fails" end={<MSwitch on={sim.ocrFail} onChange={() => flip('ocrFail')} label="Reading fails" />} />
          </ProtoBox>
        </div>
      )}

      {stage === 'perm' && (
        <div className="scroll">
          <Moment small obj="camera" title="The camera is off">
            <p>It is only for photos of your papers. A photo stays on your phone until you save it.</p>
            <MButton variant="secondary" onClick={() => { setSim(s => ({ ...s, camBlocked: false })); setStage('pick'); nav.toast('Demo: the camera is now allowed', 'gear'); }}>Open settings</MButton>
            <MButton variant="quiet" onClick={() => (sim.camBlocked ? nav.toast('Still blocked. Allow it in Settings first', 'camera-video-off') : start('camera', 'upload'))}>Try again</MButton>
            <MButton variant="quiet" onClick={() => start('photos', 'upload')}>Choose a photo instead</MButton>
          </Moment>
        </div>
      )}

      {stage === 'provider' && (
        <>
          <div className="scroll">
            <Slab>{((window.DB.ABHA || {}).facilities || []).map(f => <MRow key={f.id} lead={<Avatar pic={window.DB.faceOf(f.name) || 'hospital'} />} title={f.name} sub={`Synced ${f.sync}`} onClick={() => start('provider', 'reading', f.name)} />)}</Slab>
            <p className="small muted center gap-t">Only with your ABHA consent</p>
          </div>
          <Foot><MButton variant="secondary" block icon="search" onClick={() => nav.push('abhaFacilities')}>Find another</MButton></Foot>
        </>
      )}

      {(stage === 'upload' || stage === 'reading' || stage === 'error') && (
        <>
          <div className="scroll">
            {sync ? <Way at={pct / 100} tone={stage === 'error' ? 'watch' : ''} ride={src === 'health' ? 'heartmonitor' : 'records'} from={{ pic: src === 'health' ? 'watch' : window.DB.faceOf(srcName) || 'hospital', t: srcName }} to={{ name: 'You', t: 'You' }} label={`From ${srcName} to you. ${stage === 'error' ? 'Stopped' : waiting}, ${pct} percent`} />
              : <Dial size={230} value={pct} tone={stage === 'error' ? 'watch' : 'done'} label={`${stage === 'error' ? 'Stopped' : waiting}, ${pct} percent`}>
                <Obj name="report" size={64} /><span className="n">{pct}%</span><span className="s">{stage === 'error' ? 'Stopped' : waiting}</span>
              </Dial>}
            <div className="gap-l" />
            {stage === 'error' ? (
              <StateError icon={errKind === 'upload' ? 'cloud-slash' : 'exclamation-triangle'} title={errKind === 'upload' ? 'The upload stopped' : sync ? `${srcName} did not answer` : 'We could not read it'}
                onBack={toPick} onRetry={() => { setPct(0); setStage(errKind); }}>
                {errKind === 'upload' ? 'The connection dropped. Your file is still on this phone, nothing was saved. Trying again never makes a second copy.'
                  : sync ? 'The connection dropped. Nothing was saved.'
                  : 'The connection dropped or the picture is unclear. Your upload is kept, but nothing was saved. Try again, or take the photo in better light.'}
              </StateError>
            ) : (
              <p className="center" role="status">{sync ? `${waiting}, ${pct}%` : meta.file}<br /><span className="muted">{sync ? (src === 'provider' ? 'With your ABHA consent' : 'Vitals, steps and sleep') : meta.meta}</span></p>
            )}
          </div>
          {stage !== 'error' && <Foot note="Nothing is saved yet"><MButton variant="secondary" block onClick={cancel}>Cancel</MButton></Foot>}
        </>
      )}

      {stage === 'review' && <UpReview nav={nav} meta={meta} fields={fields} setFields={setFields} cat={cat} setCat={setCat} onSave={() => file('values')} />}

      {stage === 'filed' && (
        <>
          <div className="scroll">
            <Moment obj="tick" title={mode === 'original' ? 'Original saved' : mode === 'sync' ? 'Up to date' : 'Saved'}>
              {mode === 'values' && <p>{fields[0].v || 'It'} is in {catName(cat)}, with the original.</p>}
              {mode === 'values' && drafts > 0 && <MStatus tone="amber">{drafts > 1 ? `${drafts} values are still drafts` : '1 value is still a draft'}</MStatus>}
              {mode === 'original' && <p>It is in {catName(cat)} as a document only. No values were taken, so your scores do not change.</p>}
              {mode === 'sync' && <p>{src === 'health' ? 'Vitals, steps and sleep came in from Apple Health.' : `New records from ${srcName} came in with your ABHA consent.`}</p>}
            </Moment>
          </div>
          <Foot>
            {src !== 'health' && <MButton block onClick={view}>{mode === 'sync' ? 'See the records' : 'See the record'}</MButton>}
            <MButton variant={src === 'health' ? 'primary' : 'quiet'} block onClick={() => nav.pop()}>Done</MButton>
          </Foot>
        </>
      )}
    </>
  );
}

Object.assign(window, { ScreenUpload });

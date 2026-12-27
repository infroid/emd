// screens_upload.jsx — Add to vault: pick source → upload → read (OCR) → REVIEW → file.
// Nothing is filed, scored or organ-linked until the user reviews and confirms;
// "Keep original only" files the document with no extracted values applied.

const { useState, useEffect, useRef } = React;

const UP_SRC = {
  camera: { file: 'Scan — page 1.jpg', meta: 'Photo · 1 page · 2.1 MB' },
  photos: { file: 'IMG_2214.jpg', meta: 'Photo · 1 page · 1.8 MB' },
  file: { file: 'Lipid_Panel_Report.pdf', meta: 'PDF · 2 pages · 1.2 MB' },
};

// Mirrors the lipid demo record so review → record detail never disagrees.
const OCR_INIT = [
  { k: 'Document type', v: 'Lab report — Lipid Panel', conf: 'high', page: 1 },
  { k: 'Facility', v: 'Bluebird Labs', conf: 'high', page: 1 },
  { k: 'Collected on', v: 'Wed 10 Jun', conf: 'high', page: 1 },
  { k: 'LDL Cholesterol', v: '92', unit: 'mg/dL', conf: 'high', page: 1 },
  { k: 'HDL Cholesterol', v: '64', unit: 'mg/dL', conf: 'low', why: 'Blurry in the scan — could read 64 or 84. Confirm against the original.', page: 1 },
  { k: 'Triglycerides', v: '172', unit: 'mg/dL', conf: 'high', page: 1 },
  { k: 'Total / HDL ratio', v: '3.4', conf: 'high', page: 2 },
  { k: "Doctor's note", v: '', conf: 'low', why: "Handwriting couldn't be read. Type it from the original, or leave it blank.", page: 2 },
];
const FILE_CATS = ['Lab results', 'Prescriptions', 'Consultations', 'Hospital records'];

function DocThumb({ w = 54, h = 68 }) {
  const ln = (wd, hh = 3) => ({ height: hh, width: wd, borderRadius: 2, background: 'var(--bg-3)' });
  return (
    <div aria-hidden="true" className="paper" style={{ width: w, height: h, flexShrink: 0, borderRadius: 8, padding: '9px 8px', display: 'flex', flexDirection: 'column', gap: h > 100 ? 8 : 4 }}>
      <div style={ln('55%', h > 100 ? 8 : 5)} />
      <div style={ln('90%')} /><div style={ln('100%')} /><div style={ln('78%')} /><div style={ln('96%')} /><div style={ln('62%')} />
      <div style={{ ...ln('40%'), marginTop: 'auto' }} />
    </div>
  );
}

// File names have no spaces, so give them somewhere to break
const softName = (s) => s.split('_').map((x, i) => <React.Fragment key={i}>{i > 0 && <React.Fragment>_<wbr /></React.Fragment>}{x}</React.Fragment>);

function ConfChip({ f }) {
  if (f.edited) return <MStatus tone="blue" dot={false} style={{ flexShrink: 0 }}>You corrected</MStatus>;
  if (f.conf === 'low') return <MStatus tone="amber" dot={false} style={{ flexShrink: 0 }}>Check this</MStatus>;
  return <MStatus tone="green" dot={false} style={{ flexShrink: 0 }}>Read clearly</MStatus>;
}

function FieldRow({ f, onEdit }) {
  const unsure = f.conf === 'low' && !f.edited;
  return (
    <button className={`card-soft tap ${unsure ? 'unsure' : ''}`} onClick={onEdit} aria-label={`Edit ${f.k}`} style={{ width: '100%', textAlign: 'left', display: 'flex', alignItems: 'center', gap: 10, padding: '11px 14px' }}>
      <div style={{ flex: 1, minWidth: 0 }}>
        <p style={{ margin: 0, fontSize: 12, fontWeight: 700, letterSpacing: '.01em', color: 'var(--fg-muted)' }}>{f.k} · page{'\u00a0'}{f.page}</p>
        <p style={{ margin: '2px 0 0', fontSize: 14.5, fontWeight: 600, color: f.v ? 'var(--fg-1)' : 'var(--fg-muted)', fontStyle: f.v ? 'normal' : 'italic' }}>{f.v ? `${f.v}${f.unit ? ' ' + f.unit : ''}` : (f.edited ? 'Left blank' : 'Not read')}</p>
        {unsure && <p style={{ margin: '3px 0 0', fontSize: 11.5, color: 'var(--fg-muted)', lineHeight: 1.45 }}>{f.why}</p>}
      </div>
      <ConfChip f={f} />
      <I name="pencil" style={{ color: 'var(--fg-muted)', fontSize: 13 }} />
    </button>
  );
}

function ScreenUpload({ nav }) {
  const P = usePatient();
  const pName = (P && P.active && P.active.name) || 'You';
  const [stage, setStage] = useState('pick'); // pick|perm|provider|upload|reading|error|review|filed
  const [src, setSrc] = useState(null);       // camera|photos|file|provider|health
  const [srcName, setSrcName] = useState('');
  const [pct, setPct] = useState(0);
  const [errKind, setErrKind] = useState('upload');
  const [sim, setSim] = useState({ camBlocked: false, ocrFail: false });
  const simRef = useRef(sim); simRef.current = sim;
  const [fields, setFields] = useState(() => {
    const a = OCR_INIT.map(f => ({ ...f, ocr: f.v }));
    a.splice(3, 0, { k: 'Patient', v: pName, ocr: pName, conf: 'high', page: 1 });
    return a;
  });
  const [dup, setDup] = useState('open');     // open | kept (keep both)
  const [editIdx, setEditIdx] = useState(null);
  const [editVal, setEditVal] = useState('');
  const [viewOrig, setViewOrig] = useState(false);
  const [catSheet, setCatSheet] = useState(false);
  const [fileCat, setFileCat] = useState('Lab results');
  const [mode, setMode] = useState('values'); // filed variant: values|original|sync

  useEffect(() => {
    if (stage !== 'upload' && stage !== 'reading') return;
    const isUp = stage === 'upload', sync = src === 'provider' || src === 'health';
    const t = setInterval(() => setPct(p => {
      const off = window.NetSim.offline;
      if (isUp && off && p >= 40) { clearInterval(t); setErrKind('upload'); setStage('error'); return p; }
      if (!isUp && (off || (!sync && simRef.current.ocrFail)) && p >= 64) { clearInterval(t); setErrKind('read'); setStage('error'); return p; }
      if (p >= 100) {
        clearInterval(t);
        if (isUp) { setStage('reading'); return 0; }
        if (sync) { setMode('sync'); setStage('filed'); } else setStage('review');
        return 100;
      }
      return p + (isUp ? 10 : 8);
    }), isUp ? 90 : 120);
    return () => clearInterval(t);
  }, [stage]);

  const facilities = (window.DB.ABHA && window.DB.ABHA.facilities) || [];
  const meta = UP_SRC[src] || UP_SRC.file;
  const startDoc = s => { setSrc(s); setPct(0); setStage('upload'); };
  const startSync = (s, name) => { setSrc(s); setSrcName(name); setPct(0); setStage('reading'); };
  const cancel = () => { setStage('pick'); setPct(0); nav.toast('Cancelled — nothing was uploaded or filed', 'x-circle'); };
  const backToPick = () => { setStage('pick'); setPct(0); };
  const onBack = () => {
    if (stage === 'provider' || stage === 'perm') return backToPick();
    if (stage === 'upload' || stage === 'reading') return cancel();
    if (stage === 'review') { backToPick(); nav.toast('Read discarded — nothing was filed', 'x-circle'); return; }
    nav.pop();
  };
  const lows = fields.filter(f => f.conf === 'low' && !f.edited).length;
  const openEdit = i => { setEditIdx(i); setEditVal(fields[i].v || ''); };
  const saveEdit = () => {
    setFields(fs => fs.map((f, i) => i === editIdx ? { ...f, v: editVal.trim(), edited: true } : f));
    setEditIdx(null); nav.toast('Correction saved — the original scan is unchanged', 'pencil-fill');
  };

  const srcCard = ([img, title, sub, go]) => (
    <button key={title} className="card-soft tap" style={{ display: 'flex', gap: 13, alignItems: 'center', textAlign: 'left', width: '100%' }} onClick={go}>
      <span style={{ width: 46, height: 46, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><img src={img} alt="" style={{ width: 42, height: 42, objectFit: 'contain' }} /></span>
      <div style={{ flex: 1 }}>
        <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, margin: 0, color: 'var(--fg-1)' }}>{title}</p>
        <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{sub}</p>
      </div>
      <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
    </button>
  );

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={onBack} />} title={stage === 'review' ? 'Review & file' : 'Add to vault'} />
      <div className="scroll">
        {stage === 'pick' && (
          <React.Fragment>
            <p className="muted" style={{ fontSize: 13.5, margin: '0 0 14px', lineHeight: 1.5 }}>We read it and suggest where it goes — <b style={{ color: 'var(--fg-1)', fontWeight: 600 }}>you review before anything is saved</b>.</p>
            <SectionLabel>Scan or upload a document</SectionLabel>
            <div className="stack-12">
              {[
                ['assets/obj/scan.webp', 'Scan with camera', 'Best for paper reports & prescriptions', () => sim.camBlocked ? setStage('perm') : startDoc('camera')],
                ['assets/obj/report.webp', 'Choose a photo', 'JPG, PNG or HEIC from your library', () => startDoc('photos')],
                ['assets/obj/pdf.webp', 'Upload a file', 'PDF, incl. multi-page reports', () => startDoc('file')],
              ].map(srcCard)}
            </div>
            <p className="muted" style={{ fontSize: 11.5, margin: '8px 2px 0', lineHeight: 1.55 }}>JPG, PNG, HEIC, PDF · 20 pages · 25 MB · encrypted, original kept</p>
            <div className="spacer-16" />
            <SectionLabel>Pull automatically</SectionLabel>
            <div className="stack-12">
              {[
                ['assets/obj/hospital.webp', 'Connect a provider', 'Pull records over ABDM · consent-based, no OCR', () => setStage('provider')],
                ['assets/obj/heartmonitor.webp', 'Sync from Apple Health', 'Vitals, steps, sleep — structured data', () => startSync('health', 'Apple Health')],
              ].map(srcCard)}
            </div>
            <div className="spacer-16" />
            <ProtoBox>
              <p className="muted" style={{ fontSize: 12, margin: '4px 0 10px', lineHeight: 1.5 }}>Simulate the states this flow has to handle (offline lives on the stage toolbar):</p>
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
                <button type="button" role="switch" aria-checked={sim.camBlocked} className={`m-chip btg-switch ${sim.camBlocked ? 'active' : ''}`} style={{ fontSize: 11.5 }} onClick={() => setSim(s => ({ ...s, camBlocked: !s.camBlocked }))}>Camera blocked</button>
                <button type="button" role="switch" aria-checked={sim.ocrFail} className={`m-chip btg-switch ${sim.ocrFail ? 'active' : ''}`} style={{ fontSize: 11.5 }} onClick={() => setSim(s => ({ ...s, ocrFail: !s.ocrFail }))}>OCR failure</button>
              </div>
            </ProtoBox>
          </React.Fragment>
        )}

        {stage === 'perm' && (
          <React.Fragment>
            <PermissionState icon="camera-video-off-fill" title="Camera access is turned off"
              why="The camera is only used to photograph this one document. The photo stays on your device and nothing uploads until you choose to save it."
              onSettings={() => { setSim(s => ({ ...s, camBlocked: false })); setStage('pick'); nav.toast('Prototype — pretend Settings opened and camera was allowed', 'gear'); }}
              onRetry={() => { if (sim.camBlocked) { nav.toast('Camera is still blocked — allow it in Settings first', 'camera-video-off-fill'); } else { startDoc('camera'); } }}
              manualLabel="Choose a photo instead" onManual={() => startDoc('photos')} />
            <div className="spacer-12" />
            <MButton variant="ghost" block onClick={backToPick}>Back</MButton>
          </React.Fragment>
        )}

        {stage === 'provider' && (
          <React.Fragment>
            <p className="muted" style={{ fontSize: 13.5, margin: '0 0 14px', lineHeight: 1.5 }}>Pick a facility — records link to your ABHA and appear here with your consent. They arrive already structured, so no OCR review is needed.</p>
            <MList>
              {facilities.map(f => (
                <MRow key={f.id} leading={<span className={`ico tone-${f.tone}`}><I name={f.icon} /></span>} title={f.name} sub={`${f.type} · last synced ${f.sync}`}
                  onClick={() => startSync('provider', f.name)} />
              ))}
            </MList>
            <div className="spacer-12" />
            <MButton variant="secondary" block icon="search" onClick={() => nav.push('abhaFacilities')}>Find another ABDM facility</MButton>
          </React.Fragment>
        )}

        {stage === 'upload' && (
          <div style={{ paddingTop: 30 }}>
            <div className="card-soft" style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
              <DocThumb w={44} h={56} />
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, margin: 0, color: 'var(--fg-1)', overflowWrap: 'anywhere' }}>{softName(meta.file)}</p>
                <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{meta.meta}</p>
              </div>
              <MStatus tone="blue" dot={false}>{pct}%</MStatus>
            </div>
            <div className="spacer-8" />
            <ScoreBar value={pct} color="var(--emd-info)" />
            <p className="muted" style={{ fontSize: 12.5, margin: '12px 2px 0', lineHeight: 1.55 }}>Uploading over an encrypted connection. Next we read the text (OCR) and you review every field — nothing files itself.</p>
            <div className="spacer-16" />
            <MButton variant="ghost" block icon="x-lg" onClick={cancel}>Cancel upload — nothing is saved</MButton>
          </div>
        )}

        {stage === 'reading' && (
          <div style={{ textAlign: 'center', paddingTop: 44 }}>
            <div style={{ display: 'flex', justifyContent: 'center' }}>
              <Ring value={pct} size={130} stroke={10} color="var(--emd-info)" track="var(--bg-3)">
                <div className="metric-hero" style={{ fontSize: 30 }}>{pct}%</div>
              </Ring>
            </div>
            <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 18, margin: '24px 0 6px' }}>{src === 'provider' ? `Fetching from ${srcName}…` : src === 'health' ? 'Syncing Apple Health…' : 'Reading your document…'}</h3>
            <p className="muted" style={{ fontSize: 13.5 }}>{src === 'provider' ? 'Pulling records over ABDM with your consent — already structured.' : src === 'health' ? 'Vitals, steps and sleep — structured data, no document read needed.' : 'Extracting text (OCR) and matching it to your record categories.'}</p>
            {src !== 'provider' && src !== 'health' && <p className="muted" style={{ fontSize: 12, marginTop: 4 }}>You'll review everything before it's filed. Usually under 10 seconds.</p>}
            <div style={{ height: 18 }} />
            <MButton variant="ghost" block onClick={cancel}>Cancel — nothing is saved yet</MButton>
          </div>
        )}

        {stage === 'error' && (
          <React.Fragment>
            <div className="spacer-12" />
            {errKind === 'upload' ? (
              <StateError icon="cloud-slash-fill" title="Upload didn't finish"
                onRetry={() => { setStage('upload'); setPct(0); }} retryLabel="Retry upload"
                onBack={backToPick} backLabel="Back">
                The upload stopped at {pct}% — the connection dropped. Your file is still on this device; nothing was uploaded or filed. Retrying sends the same file and never creates a duplicate.
              </StateError>
            ) : (
              <StateError icon="exclamation-triangle-fill" title="Couldn't read the document"
                onRetry={() => { setStage('reading'); setPct(0); }} retryLabel="Try reading again"
                onBack={backToPick} backLabel="Back">
                The read stopped at {pct}% — the connection dropped or the image couldn't be processed. Your upload is kept; nothing was extracted or filed. Retrying re-reads the same file — or go back and retake the photo with more light.
              </StateError>
            )}
          </React.Fragment>
        )}

        {stage === 'review' && (
          <React.Fragment>
            <MBanner tone="info" title="Nothing is filed yet">We read {fields.length} fields from your document. Check them — especially the {lows > 0 ? lows : ''} marked <b>Check this</b> — then file. Values join your record, scores and organ pages only after you file.</MBanner>
            <div className="spacer-12" />
            {dup !== 'kept' && (
              <React.Fragment>
                <MBanner tone="warn" title="Possible duplicate">
                  Your vault already has a <b>Lipid Panel · Bluebird Labs · Wed 10 Jun</b>. Filing this too will keep both copies.
                  <span style={{ display: 'flex', gap: 8, marginTop: 10 }}>
                    <button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => nav.push('labDetail', { id: 'lipid' })}>View existing</button>
                    <button className="m-chip" style={{ fontSize: 11.5 }} onClick={() => { setDup('kept'); nav.toast('Both copies will be kept', 'files'); }}>Keep both anyway</button>
                  </span>
                </MBanner>
                <div className="spacer-12" />
              </React.Fragment>
            )}
            <SectionLabel>Original document</SectionLabel>
            <div className="card-soft" style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
              <DocThumb />
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, margin: 0, color: 'var(--fg-1)', overflowWrap: 'anywhere' }}>{softName(meta.file)}</p>
                <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{meta.meta}</p>
                <p style={{ fontSize: 11.5, color: 'var(--fg-muted)', margin: '4px 0 0' }}>Kept unchanged with the record, whatever you edit below.</p>
              </div>
              <MButton variant="secondary" onClick={() => setViewOrig(true)}>View</MButton>
            </div>
            <div className="spacer-16" />
            <SectionLabel>What we read · {fields.length - lows} of {fields.length} clear</SectionLabel>
            <div className="stack-10">
              {fields.map((f, i) => <FieldRow key={f.k} f={f} onEdit={() => openEdit(i)} />)}
            </div>
            <p className="muted" style={{ fontSize: 11.5, margin: '8px 2px 0', lineHeight: 1.55 }}>Tap any field to correct it. These are OCR readings, not medical facts — they don't affect scores or organ pages until you file them.</p>
            <div className="spacer-16" />
            <SectionLabel>Files under</SectionLabel>
            <button className="card-soft tap" onClick={() => setCatSheet(true)} style={{ width: '100%', textAlign: 'left', display: 'flex', gap: 12, alignItems: 'center' }}>
              <span className="ico tone-blue" style={{ width: 40, height: 40, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 18, flexShrink: 0 }}><I name="folder-fill" /></span>
              <div style={{ flex: 1 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, margin: 0, color: 'var(--fg-1)' }}>{fileCat}</p>
                <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>Suggested link: Heart · applied only when you file</p>
              </div>
              <MStatus tone="gray" dot={false}>Suggested</MStatus>
              <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
            </button>
            <div className="spacer-16" />
            <MButton variant="primary" block icon="check2-circle" onClick={() => { setMode('values'); setStage('filed'); }}>{lows > 0 ? `File to vault · ${lows} unconfirmed` : 'File to vault'}</MButton>
            {lows > 0 && <p className="muted center" style={{ fontSize: 11.5, margin: '8px 0 0', lineHeight: 1.5 }}>Unconfirmed fields file as drafts — they never count toward scores or organ links until you confirm them.</p>}
            <div className="spacer-8" />
            <MButton variant="secondary" block icon="file-earmark-lock" style={{ fontSize: 14, padding: '10px 12px', whiteSpace: 'normal', lineHeight: 1.3 }} onClick={() => { setMode('original'); setStage('filed'); }}>Keep original only — no extracted values</MButton>
            <div className="spacer-8" />
            <MButton variant="ghost" block onClick={() => { nav.pop(); nav.toast('Discarded — nothing was filed', 'trash'); }}>Discard upload</MButton>
          </React.Fragment>
        )}

        {stage === 'filed' && (
          <div style={{ textAlign: 'center', paddingTop: 44 }}>
            <div className="splash-dish sm" style={{ margin: '0 auto 8px' }}><img src="assets/obj/tick.webp" alt="" /></div>
            <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 20, margin: '14px 0 6px' }}>{mode === 'original' ? 'Original saved' : mode === 'sync' ? (src === 'health' ? 'Apple Health synced' : 'Records pulled') : 'Reviewed & filed'}</h3>
            <p className="muted" style={{ fontSize: 13.5, maxWidth: 270, margin: '0 auto 16px', lineHeight: 1.55 }}>
              {mode === 'values' && <React.Fragment>Lipid Panel filed under {fileCat} and linked to your Heart — exactly as you reviewed it. The original scan stays attached to the record.</React.Fragment>}
              {mode === 'original' && <React.Fragment>Filed under {fileCat} as a document only. No extracted values were applied, so nothing changes in your scores or organ pages. You can run the read again from the record anytime.</React.Fragment>}
              {mode === 'sync' && (src === 'health' ? 'Vitals, steps and sleep updated — structured data, no document reading needed.' : `New records from ${srcName} arrived with your ABHA consent — already structured, no OCR review needed.`)}
            </p>
            {(mode !== 'sync' || src === 'provider') && (
              <React.Fragment>
                <MButton variant="primary" block icon="eye" onClick={() => nav.replace('labDetail', { id: 'lipid' })}>{mode === 'sync' ? 'View records' : 'View record'}</MButton>
                <div className="spacer-8" />
              </React.Fragment>
            )}
            <MButton variant="ghost" block onClick={() => nav.pop()}>Done</MButton>
          </div>
        )}
      </div>

      {viewOrig && (
        <BottomSheet title={meta.file} sub={`${meta.meta} · original is never altered`} modal onClose={() => setViewOrig(false)}>
          <div style={{ display: 'flex', justifyContent: 'center', padding: '6px 0 4px' }}><DocThumb w={200} h={258} /></div>
          <p className="muted center" style={{ fontSize: 11.5, margin: '10px 0 12px' }}>Prototype preview — the full-resolution scan opens here.</p>
          <MButton variant="secondary" block onClick={() => setViewOrig(false)}>Close</MButton>
        </BottomSheet>
      )}

      {editIdx !== null && (
        <BottomSheet title={`Edit — ${fields[editIdx].k}`} sub={`Read from page ${fields[editIdx].page} · compare with the original`} modal onClose={() => setEditIdx(null)}>
          <div className="card-soft" style={{ display: 'flex', gap: 12, alignItems: 'center', marginBottom: 12 }}>
            <DocThumb w={40} h={52} />
            <p className="muted" style={{ fontSize: 12.5, margin: 0, flex: 1, lineHeight: 1.5 }}>On the scan: <b style={{ color: 'var(--fg-1)' }}>{fields[editIdx].ocr ? `“${fields[editIdx].ocr}${fields[editIdx].unit ? ' ' + fields[editIdx].unit : ''}”` : 'unreadable'}</b>{fields[editIdx].conf === 'low' ? ' · low confidence' : ''}</p>
          </div>
          <div onKeyDown={e => { if (e.key === 'Enter') { e.preventDefault(); saveEdit(); } }}>
            <MField label={fields[editIdx].k} value={editVal} onChange={e => setEditVal(e.target.value)} placeholder="Type exactly what the original says" help={fields[editIdx].unit ? `Unit: ${fields[editIdx].unit} · leave blank if unreadable` : 'Leave blank if unreadable'} />
          </div>
          <div className="spacer-12" />
          <MButton variant="primary" block icon="check-lg" onClick={saveEdit}>Save correction</MButton>
          <div className="spacer-8" />
          <MButton variant="ghost" block onClick={() => setEditIdx(null)}>Cancel</MButton>
        </BottomSheet>
      )}

      {catSheet && (
        <BottomSheet title="File under" sub="Changing the category never changes the document" modal onClose={() => setCatSheet(false)}>
          <div className="stack-10">
            {FILE_CATS.map(c => (
              <button key={c} type="button" className="card-soft tap pick" aria-pressed={c === fileCat} onClick={() => { setFileCat(c); setCatSheet(false); }} style={{ width: '100%', minHeight: 56, textAlign: 'left', display: 'flex', alignItems: 'center', gap: 12, padding: '10px 14px' }}>
                <div style={{ flex: 1 }}>
                  <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, margin: 0, color: 'var(--fg-1)' }}>{c}</p>
                  {c === 'Lab results' && <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>Suggested from the document type</p>}
                </div>
                <Tick on={c === fileCat} />
              </button>
            ))}
          </div>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenUpload });

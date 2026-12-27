// med_confirm.jsx — ONE review sheet standing in front of every medication
// state change (dose taken, dose logged, generic substitution).
//
// Nothing mutates until Confirm: the caller passes onConfirm and this sheet
// calls it at most once. A missing prescribed amount or route is never guessed —
// the rows read "Not recorded" and confirmation is disabled. Equivalence for a
// substitution is likewise never inferred: any differing strength/form/device,
// or absent approval data, blocks confirmation.
// Loaded after patient.jsx, before the medication screens.

const { useState: useMcState, useRef: useMcRef } = React;

// Prescription facts for a dose row / medication, from DB.RX_ADMIN.
function medAdmin(rx) {
  const A = (window.DB.rxAdmin ? window.DB.rxAdmin(rx && rx.id) : {}) || {};
  return {
    strength: A.strength || (rx && rx.dose) || null,
    form: A.form || null,
    amount: (A.amount === 0 || A.amount) ? A.amount : null,
    amountUnit: A.amountUnit || null,
    route: A.route || null,
    device: A.device || null,
  };
}

// Scrolls only the screen's own scroller. scrollIntoView would also shift the phone's clipped frame.
function scrollToPart(el) {
  const s = el && el.closest('.scroll');
  if (!s) return;
  const a = s.getBoundingClientRect(), b = el.getBoundingClientRect(), k = a.width / s.offsetWidth || 1;
  s.scrollTop += (b.top - a.top) / k - Math.max(20, (s.clientHeight - b.height / k) / 2);
}

const nowHHMM = () => { const d = new Date(); return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`; };

const MC_LABEL = { taken: 'Confirm taken', dose: 'Confirm dose', substitution: 'Confirm substitution' };
const MC_TITLE = { taken: 'Review this dose', dose: 'Review this dose', substitution: 'Review this substitution' };

function McRow({ k, v, missing }) {
  return (
    <div className="kv">
      <span className="k">{k}</span>
      <span className="v">{missing ? <span className="mc-missing">Not recorded</span> : v}</span>
    </div>
  );
}

function MedConfirmSheet({ nav, rx, kind = 'taken', scheduledAt, onConfirm, onClose, extras }) {
  const P = window.usePatient ? window.usePatient() : null;
  const patient = (P && P.active) || { name: (window.DB.USER || {}).name, rel: 'My vault', self: true };
  const a = medAdmin(rx);
  const [actual, setActual] = useMcState(nowHHMM);
  const doneRef = useMcRef(false);

  const isSub = kind === 'substitution';
  const eq = isSub && window.DB.genericEquiv ? window.DB.genericEquiv(rx.id) : null;
  const proposed = isSub ? ((window.DB.GENERIC_ADMIN || {})[rx.id] || {}) : {};
  const gen = isSub ? ((window.DB.GENERICS || {})[rx.id] || {}) : {};

  // Blocking rules. Never soften these — a missing fact is a blocker, not a default.
  const missingAmount = a.amount == null || !a.amountUnit;
  const missingRoute = !a.route;
  const EQ_FIELDS = ['strength', 'form', 'route', 'device', 'pack'];
  const diffs = isSub ? EQ_FIELDS.filter(f => eq && eq[f] === 'differs') : [];
  // A governed record must be present AND traceable: authority, identifier,
  // effective date/version and provenance. Anything less is "no record".
  const rec = (isSub && eq && eq.record) || null;
  const recTraceable = !!(rec && rec.authority && rec.id && rec.effective && rec.provenance);
  const noEqData = isSub && (!eq || eq.approved !== true || !recTraceable || EQ_FIELDS.some(f => !eq[f]));
  const blocked = isSub ? (diffs.length > 0 || noEqData) : (missingAmount || missingRoute);

  const reason = isSub
    ? (diffs.length
        ? `${diffs.map(d => d[0].toUpperCase() + d.slice(1)).join(', ')} differ${diffs.length > 1 ? '' : 's'} from the prescribed product — a prescriber has to approve this change.`
        : 'No approved-equivalence record (issuing authority, record ID, effective date and source) covers this exact product pair, so it can\u2019t be swapped here.')
    : 'The prescribed amount or route isn\u2019t recorded for this medicine. Ask the prescriber to record it — we won\u2019t assume a dose.';

  const [cErr, setCErr] = useMcState(false);
  const [saving, setSaving] = useMcState(false);
  // Single flight: the write fires at most once; an offline attempt records
  // nothing and Retry re-sends the same entry — it can never double-log.
  const commit = () => {
    if (blocked || doneRef.current || saving) return;
    if (window.NetSim && window.NetSim.offline) { setCErr(true); return; }
    setCErr(false); setSaving(true);
    setTimeout(() => {
      if (doneRef.current) return;
      doneRef.current = true;
      onConfirm && onConfirm({ actual, amount: a.amount, amountUnit: a.amountUnit });
      onClose && onClose();
    }, 420);
  };

  return (
    <BottomSheet title={MC_TITLE[kind]} sub={isSub ? 'Nothing is ordered or changed until you confirm.' : 'Nothing is logged until you confirm.'} onClose={onClose}>
      <div className="mc-body">
      <div className="card-soft mc-card">
        <McRow k="Patient" v={`${patient.name} · ${patient.self ? 'My vault' : patient.rel}`} />
        <McRow k="Medicine" v={rx.name} />
        {!isSub && <React.Fragment>
          <McRow k="Strength" v={a.strength} missing={!a.strength} />
          <McRow k="Form" v={a.form} missing={!a.form} />
          <McRow k="Prescribed amount" v={`${a.amount} ${a.amountUnit}`} missing={missingAmount} />
          <McRow k="Route" v={a.route} missing={missingRoute} />
          {a.device && <McRow k="Device" v={a.device} />}
          <McRow k="Scheduled time" v={scheduledAt} missing={!scheduledAt} />
          <div className="kv">
            <span className="k">Actual time</span>
            <input type="time" className="mc-time" value={actual} onChange={e => setActual(e.target.value)} aria-label="Actual time taken" />
          </div>
        </React.Fragment>}
      </div>

      {isSub && (
        <div className="mc-compare" style={{ marginTop: 14 }}>
          <div className="mc-head"><span /><span>Current</span><span>Proposed</span></div>
          {[['Product', rx.name, gen.name || 'Not recorded', null],
            ['Strength', a.strength, proposed.strength, 'strength'],
            ['Form', a.form, proposed.form, 'form'],
            ['Route', a.route, proposed.route, 'route'],
            ['Device', a.device || '—', proposed.device || '—', 'device'],
            ...(extras || [])].map(([k, cur, prop, field]) => {
            const flag = !!field && eq && eq[field] === 'differs';
            return (
              <div className={`mc-crow ${flag ? 'flag' : ''}`} key={k}>
                <span className="mc-k">{k}</span>
                <span className="mc-cv">{cur || 'Not recorded'}</span>
                <span className={`mc-cv ${flag || !prop ? 'mc-missing' : ''}`}>{prop || 'Not recorded'}</span>
              </div>
            );
          })}
          <p className="mc-eqline">
            <I name={recTraceable && eq.approved === true ? 'patch-check-fill' : 'exclamation-triangle-fill'} />
            {recTraceable && eq.approved === true
              ? `${rec.authority} · ${rec.id} · effective ${rec.effective} · ${rec.provenance}`
              : 'No approved-equivalence record'}
          </p>
        </div>
      )}
      </div>

      {blocked && (
        <div className="mc-block">
          <MBanner tone="warn" title={isSub ? 'Can\u2019t substitute here' : 'Can\u2019t log this dose'}>{reason}</MBanner>
        </div>
      )}

      {cErr && (
        <div className="mc-block">
          <MBanner tone="error" title="Not saved — you're offline">Nothing was recorded. Your entries are kept, and Retry sends this exact entry once — it can never double-log.</MBanner>
        </div>
      )}
      <div className="mc-actions">
        <MButton variant="secondary" block onClick={onClose}>Cancel</MButton>
        <MButton variant="primary" block icon={blocked ? 'lock-fill' : saving ? 'hourglass-split' : 'check-lg'} onClick={commit} disabled={blocked || saving}>{saving ? 'Saving…' : cErr ? 'Retry' : MC_LABEL[kind]}</MButton>
      </div>
      {window.ptTabPad ? window.ptTabPad(nav) : null}
    </BottomSheet>
  );
}

Object.assign(window, { MedConfirmSheet, medAdmin, scrollToPart });

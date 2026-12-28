// med_confirm.jsx: ONE review sheet in front of every medication change (dose taken, dose logged, generic switch).
// Nothing changes until it is confirmed: the caller passes onConfirm and this sheet calls it at most once.
// A missing amount or route is never guessed: it reads "Not recorded" and the button is off. A switch is
// never assumed equivalent: a different strength, form or device, or no approval record, blocks it.
// Loaded after patient.jsx, before the medication screens.

const { useState: useMcState, useRef: useMcRef, useEffect: useMcEffect } = React;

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

const nowHHMM = () => window.DB.now().toTimeString().slice(0, 5);

// A switch needs a governed record: approved, traceable (authority, number, date, source), and nothing about the
// product that differs or is unknown. One rule for the sheet, the cart and the checkout
const EQ_FIELDS = ['strength', 'form', 'route', 'device', 'pack'];
const switchRecord = (id) => { const rec = (window.DB.genericEquiv(id) || {}).record; return rec && rec.authority && rec.id && rec.effective && rec.provenance ? rec : null; };
const switchAllowed = (id) => { const eq = window.DB.genericEquiv(id); return !!eq && eq.approved === true && !!switchRecord(id) && EQ_FIELDS.every(f => eq[f] === 'same'); };

const MC_LABEL = { taken: 'I took it', dose: 'I took it', substitution: 'Switch to this' };
const MC_TITLE = { taken: 'Check this dose', dose: 'Check this dose', substitution: 'Check this switch' };
const NONE = 'Not recorded';

function MedConfirmSheet({ nav, rx, kind = 'taken', scheduledAt, onConfirm, onClose, extras }) {
  const P = window.usePatient ? window.usePatient() : null;
  const patient = (P && P.active) || { name: (window.DB.USER || {}).name, rel: 'My vault', self: true };
  const a = medAdmin(rx);
  const [actual, setActual] = useMcState(nowHHMM), [, tick] = useMcState(0);
  useMcEffect(() => { const t = setInterval(() => tick(n => n + 1), 10000); return () => clearInterval(t); }, []);   // the time goes on while the sheet is open
  const last = window.DB.DOSES.filter(x => x.id === rx.id).sort((x, y) => x.min - y.min).pop();
  const doneRef = useMcRef(false), timer = useMcRef(0);
  useMcEffect(() => () => clearTimeout(timer.current), []);

  const isSub = kind === 'substitution';
  const eq = isSub && window.DB.genericEquiv ? window.DB.genericEquiv(rx.id) : null;
  const proposed = isSub ? ((window.DB.GENERIC_ADMIN || {})[rx.id] || {}) : {};
  const gen = isSub ? ((window.DB.GENERICS || {})[rx.id] || {}) : {};

  // Blocking rules. Never soften these — a missing fact is a blocker, not a default.
  const missingAmount = a.amount == null || !a.amountUnit;
  const missingRoute = !a.route;
  const diffs = isSub ? EQ_FIELDS.filter(f => eq && eq[f] === 'differs') : [];
  const rec = isSub ? switchRecord(rx.id) : null;
  const blocked = isSub ? !switchAllowed(rx.id) : missingAmount || missingRoute;
  const ahead = !isSub && actual > nowHHMM(), noTime = !isSub && !actual;   // only a time that has passed can be logged

  const reason = isSub
    ? (diffs.length ? `The ${diffs.join(' and ')} ${diffs.length > 1 ? 'are' : 'is'} different. Your prescriber has to approve this change.`
                    : 'We have no approval record that these two are equivalent, so it can\u2019t be switched here.')
    : 'The amount or route is not recorded for this medicine. Ask your prescriber to add it. We never assume a dose.';

  const [cErr, setCErr] = useMcState(false);
  const [saving, setSaving] = useMcState(false);
  // Single flight: the write fires at most once; an offline attempt records
  // nothing and Retry re-sends the same entry — it can never double-log.
  const commit = () => {
    if (blocked || ahead || noTime || doneRef.current || saving) return;
    if (window.NetSim && window.NetSim.offline) { setCErr(true); return; }
    setCErr(false); setSaving(true);
    timer.current = setTimeout(() => {
      if (doneRef.current) return;
      if (window.NetSim && window.NetSim.offline) { setSaving(false); setCErr(true); return; }   // the connection went while it was saving
      doneRef.current = true;
      onConfirm && onConfirm({ actual, amount: a.amount, amountUnit: a.amountUnit });
      onClose && onClose();
    }, 420);
  };

  const FIELDS = [['Strength', a.strength, proposed.strength], ['Form', a.form, proposed.form], ['Route', a.route, proposed.route], ['Device', a.device || 'None', proposed.device || 'None']];
  const same = isSub && FIELDS.filter(([k]) => eq && eq[k.toLowerCase()] === 'same').map(([k]) => k.toLowerCase());
  const seen = (v) => [v || NONE, v ? '' : 'bad'];
  const foot = (
    <div className="stack s">
      <MButton block onClick={commit} disabled={blocked || saving || ahead || noTime}>{saving ? 'Saving…' : cErr ? 'Try again' : MC_LABEL[kind]}</MButton>
      <MButton variant="quiet" block onClick={onClose}>Cancel</MButton>
    </div>
  );

  return (
    <BottomSheet title={MC_TITLE[kind]} sub={`${rx.name}, for ${patient.name}`} onClose={onClose} foot={foot}>
      <div className="stack">
        {isSub ? <>
          <KV rows={[['Now', rx.name], ['Instead', ...seen(gen.name)], gen.maker && ['Made by', gen.maker], ...(extras || []).map(([k, , v]) => [k, v])]} />
          {!blocked && same.length > 0 && <MBanner icon="check-circle">Same {same.join(', ')}.</MBanner>}
          <MDisclosure label="Compare every detail">
            <KV rows={FIELDS.map(([k, now, next]) => [k, now === next ? now || NONE : `${now || NONE}, then ${next || NONE}`, diffs.includes(k.toLowerCase()) || !next ? 'bad' : ''])} />
            <p>{rec && eq.approved === true ? `${rec.authority}, ${rec.id}, effective ${rec.effective}. ${rec.provenance}` : 'No approval record found.'}</p>
          </MDisclosure>
        </> : <>
          <KV rows={[
            ['Amount', ...seen(!missingAmount && `${a.amount} ${a.amountUnit}`)],
            ['Strength', ...seen([a.strength, a.form && a.form.toLowerCase()].filter(Boolean).join(', '))],
            ['How', ...seen(a.route === 'Oral' ? 'By mouth' : a.route)],
            a.device && ['Device', a.device],
            [kind === 'dose' ? 'How often' : 'Due', ...seen(scheduledAt)],
          ]} />
          {last && <MBanner tone="warn">You took this at {last.at} today.</MBanner>}
          <MField label="Taken at" type="time" value={actual} error={ahead ? 'That time is still to come' : ''} onChange={e => setActual(e.target.value)} />
        </>}
        {blocked && <MBanner tone="warn" title={isSub ? 'This needs your prescriber' : 'This dose can\u2019t be logged yet'}>{reason}</MBanner>}
        {cErr && <MBanner tone="error" role="alert" title="You are offline">Nothing was saved. Try again when you are back. It will be logged only once.</MBanner>}
      </div>
    </BottomSheet>
  );
}

Object.assign(window, { switchAllowed, MedConfirmSheet, medAdmin, scrollToPart });

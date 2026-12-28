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
const NONE = 'Not recorded';
// How it is taken, in everyday words. For a clinician to confirm
const MC_ROUTE = { Oral: 'By mouth', 'Ophthalmic (both eyes)': 'Both eyes', Subcutaneous: 'Under the skin', Topical: 'On the skin', Transdermal: 'On the skin' };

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
                    : 'We have no approval record that these two are equivalent. It can\u2019t be switched here.')
    : 'Ask your prescriber to add what is missing. We never assume a dose.';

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
  const seen = (v) => v || <b className="bad">{NONE}</b>, pic = window.DB.medObj(rx.type);
  // the form is only said when neither the amount nor the device says it: a capsule is a capsule
  const amount = missingAmount ? '' : `${a.amount} ${a.amountUnit}`, form = a.form && !`${amount} ${a.device}`.toLowerCase().includes(a.form.toLowerCase()) && a.form, tool = [form, a.device && (form ? a.device.toLowerCase() : a.device).replace(' + ', ' and ')].filter(Boolean).join(', ');
  const stop = blocked && <MBanner tone="warn" title={isSub ? 'This needs your prescriber' : 'This dose can\u2019t be logged yet'}>{reason}</MBanner>;
  const foot = (
    <div className="stack s">
      {cErr && <MBanner tone="error" role="alert" title="You are offline">Nothing was saved. Try again when you are back, it is logged only once.</MBanner>}
      <MButton block onClick={commit} disabled={blocked || saving || ahead || noTime}>{saving ? 'Saving…' : cErr ? 'Try again' : MC_LABEL[kind]}</MButton>
      <MButton variant="quiet" block onClick={onClose}>Cancel</MButton>
    </div>
  );

  return (
    <BottomSheet title={isSub ? `Switch for ${patient.name}` : `${rx.name}, for ${patient.name}`} onClose={onClose} foot={foot}>
      <div className="stack">
        {isSub ? <>
          <Way from={{ pic, t: rx.name }} to={{ pic, t: gen.name || NONE }} at={blocked ? 0 : .5} label={`From ${rx.name} to ${gen.name || NONE}`} />
          {stop}
          <KV rows={[gen.maker && ['Made by', gen.maker], ...(extras || []).map(([k, , v]) => [k, v])]} />
          {!blocked && same.length > 0 && <MBanner icon="check-circle">Same {same.join(', ')}.</MBanner>}
          <MDisclosure label="Compare">
            <KV rows={FIELDS.map(([k, now, next]) => [k, now === next ? now || NONE : `${now || NONE}, then ${next || NONE}`, diffs.includes(k.toLowerCase()) || !next ? 'bad' : ''])} />
            <p>{rec && eq.approved === true ? `${rec.authority}, ${rec.id}, effective ${rec.effective}. ${rec.provenance}` : 'No approval record found.'}</p>
          </MDisclosure>
        </> : <>
          {stop}
          <div><Dial size={190} parts={['todo']} label={`Amount: ${amount || NONE}`}><Obj name={pic} size={60} />{amount ? <span className="t">{amount}</span> : <span className="s bad">{NONE}</span>}</Dial>{tool && <p className="center small muted gap-t">{tool}</p>}</div>
          <Facts items={[[seen(a.strength), 'Strength'], [seen(MC_ROUTE[a.route] || a.route), 'How'], [seen(scheduledAt), kind === 'dose' ? 'How often' : 'Due']]} />
          {last && <MBanner tone="warn">You took this at {last.at} today.</MBanner>}
          {!blocked && <MField label="Taken at" type="time" value={actual} error={ahead ? 'That time is still to come' : ''} onChange={e => setActual(e.target.value)} />}
        </>}
      </div>
    </BottomSheet>
  );
}

Object.assign(window, { switchAllowed, MedConfirmSheet, medAdmin, scrollToPart });

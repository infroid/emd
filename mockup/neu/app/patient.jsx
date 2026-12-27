// patient.jsx — care-context layer.
//   The signed-in account holder (Aarav) is the ONLY patient context in the
//   app. There is no app-wide patient/vault switch: family relationship is not
//   authorization, so records another adult shares are opened in a scoped,
//   read-only nested view instead (see Family & care access).
//   • PatientProvider / usePatient — the signed-in patient, always `self`.
//   • PatientChip — retired; renders nothing (kept so tab roots don't break).
//   • PatientUnavailable — scoped empty state used by demo-only surfaces.
// Loaded after abha.jsx, before shell.jsx and the screens.

const { useState: usePtState, useCallback: usePtCb, useMemo: usePtMemo } = React;

const PATIENT_SELF = () => {
  const U = (window.DB && window.DB.USER) || {};
  return { id: 'self', name: U.name || 'Aarav Patel', first: U.first || 'Aarav', initials: U.initials || 'AP', tone: U.tone || 'purple', rel: 'My vault', self: true, score: U.healthScore || 82 };
};

// Screens that represent an unfinished, patient-bound flow. Kept for flows that
// ask "is something in progress?" before navigating away.
const SWITCH_LOCKS = {
  rxNew: 'adding a medication', rxDetail: 'a medication change',
  booking: 'a booking', bookingDone: 'a booking',
  payment: 'a payment', refillCart: 'a pharmacy order', pharmacyPick: 'a pharmacy order', pharmacyCheckout: 'a payment',
  share: 'sharing records', upload: 'an upload', abhaScan: 'a Scan & Share',
  abhaConsentReq: 'a consent request', abhaConsentDetail: 'a consent request', abhaCreate: 'ABHA setup',
  sosPending: 'an SOS request', sosActive: 'an active SOS', video: 'a live consultation',
};
function patientSwitchLock(nav) {
  const keys = (nav && nav.stackKeys) ? nav.stackKeys() : [];
  for (let i = keys.length - 1; i >= 0; i--) if (SWITCH_LOCKS[keys[i]]) return SWITCH_LOCKS[keys[i]];
  return null;
}

const PatientCtx = React.createContext(null);
const usePatient = () => React.useContext(PatientCtx);

function PatientProvider({ children }) {
  const self = usePtMemo(PATIENT_SELF, []);
  const value = usePtMemo(() => ({
    roster: [self], active: self, isSelf: true, loadingId: null,
    resetToSelf: () => {},
  }), [self]);
  return <PatientCtx.Provider value={value}>{children}</PatientCtx.Provider>;
}

// ── Identity row ──────────────────────────────────────────────────────
function PatientIdentity({ p, caption }) {
  return (
    <div className="pt-ident">
      <Avatar tone={p.tone} size={40} radius={13}>{p.initials}</Avatar>
      <div style={{ flex: 1, minWidth: 0 }}>
        <p className="pt-ident-n">{p.name}</p>
        <p className="pt-ident-r">{p.self ? 'You · account holder' : p.rel}</p>
      </div>
      <span className="pt-ident-c">{caption}</span>
    </div>
  );
}

// ── Retired context control ───────────────────────────────────────────
// The app has exactly one patient context, so there is nothing to choose.
function PatientChip() { return null; }

// ── Scoped empty state ────────────────────────────────────────────────
function PatientUnavailable({ title, children, icon = 'folder2-open', action, onAction }) {
  return (
    <div className="pt-empty">
      <span className="pt-empty-ico"><I name={icon} /></span>
      <p className="pt-empty-t">{title}</p>
      {children && <p className="pt-empty-s">{children}</p>}
      {action && <button className="pt-empty-a" onClick={onAction}>{action}<I name="chevron-right" /></button>}
    </div>
  );
}

Object.assign(window, {
  PatientProvider, usePatient, PatientChip, PatientUnavailable, PatientIdentity,
  patientSwitchLock, SWITCH_LOCKS,
});

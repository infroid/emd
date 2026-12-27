// states.jsx — shared non-happy-path patterns: loading, empty, error/retry,
// offline, permission denied, stale data, partial success. One vocabulary for
// every route. Loaded after ui.jsx, before the screens.
const { useState: useStState, useEffect: useStEffect } = React;

// Network truth + stage-level simulation. NetSim.set(true) broadcasts a
// synthetic offline event so every existing online/offline listener reacts.
window.NetSim = window.NetSim || {
  forced: false,
  get offline() { return this.forced || navigator.onLine === false; },
  set(f) { this.forced = f; window.dispatchEvent(new Event(f ? 'offline' : 'online')); },
};

function useOnline() {
  const [online, setOnline] = useStState(!window.NetSim.offline);
  useStEffect(() => {
    const sync = () => setOnline(!window.NetSim.offline);
    window.addEventListener('online', sync); window.addEventListener('offline', sync);
    return () => { window.removeEventListener('online', sync); window.removeEventListener('offline', sync); };
  }, []);
  return online;
}

// ── Loading — skeleton + visible label + slow notice + cancel ─────────
function StateLoading({ label = 'Loading…', rows = 3, onCancel, cancelLabel = 'Cancel', slowAfter = 2400 }) {
  const [slow, setSlow] = useStState(false);
  useStEffect(() => { const t = setTimeout(() => setSlow(true), slowAfter); return () => clearTimeout(t); }, [slowAfter]);
  return (
    <div className="st-loading" role="status" aria-busy="true">
      <p className="st-load-lbl"><span className="st-spin" aria-hidden="true" />{label}</p>
      <div aria-hidden="true">
        {Array.from({ length: rows }).map((_, i) => (
          <div key={i} className="skel-card">
            <span className="skel skel-ico" />
            <span style={{ flex: 1, minWidth: 0 }}><span className="skel skel-line w60" /><span className="skel skel-line w90" /></span>
          </div>
        ))}
      </div>
      {slow && (
        <div className="st-slow">
          <I name="hourglass-split" />
          <span style={{ flex: 1, minWidth: 0 }}>Taking longer than usual — the service may be slow right now.</span>
          {onCancel && <button className="st-slow-btn" onClick={onCancel}>{cancelLabel}</button>}
        </div>
      )}
    </div>
  );
}

// ── Empty — explain what's absent + one next action ───────────────────
function StateEmpty({ img, icon, title, children, actionLabel, actionIcon, onAction }) {
  return (
    <div className="ds-empty">
      {img ? <img src={img} alt="" /> : icon ? <span className="st-perm-ico"><I name={icon} /></span> : null}
      <p className="t-title" style={{ whiteSpace: 'normal' }}>{title}</p>
      <p className="t-sub" style={{ maxWidth: 250 }}>{children}</p>
      {actionLabel && <MButton variant="secondary" icon={actionIcon} onClick={onAction}>{actionLabel}</MButton>}
    </div>
  );
}

// ── Error + retry — the caller keeps its form/filter state mounted ────
function StateError({ icon = 'exclamation-triangle-fill', title, children, onRetry, retryLabel = 'Retry', onBack, backLabel = 'Back', busy }) {
  return (
    <div className="st-err" role="alert">
      <div className="st-err-hd">
        <I name={icon} />
        <div style={{ flex: 1, minWidth: 0 }}>
          <p className="st-err-t">{title}</p>
          <p className="st-err-s">{children}</p>
        </div>
      </div>
      <div className="st-err-acts">
        {onRetry && <MButton variant="secondary" icon="arrow-clockwise" onClick={onRetry} disabled={busy}>{busy ? 'Retrying…' : retryLabel}</MButton>}
        {onBack && <MButton variant="ghost" onClick={onBack}>{backLabel}</MButton>}
      </div>
    </div>
  );
}

// ── Offline — cached-data indicator + last-updated + retry ────────────
function OfflineBar({ updated, onRetry, checking, children }) {
  return (
    <div className="st-offline" role="status">
      <I name="cloud-slash-fill" />
      <span className="st-off-txt"><strong>Offline — showing saved data.</strong> {children}{updated ? <React.Fragment> Updated <strong>{updated}</strong>.</React.Fragment> : null}</span>
      {onRetry && <button className="st-off-btn" onClick={onRetry} disabled={checking}>{checking ? 'Checking…' : 'Retry'}</button>}
    </div>
  );
}

// ── Permission denied — why it matters + settings + manual fallback ───
function PermissionState({ icon = 'shield-lock-fill', title, why, settingsLabel = 'Open Settings', onSettings, retryLabel = 'Try again', onRetry, manualLabel, onManual }) {
  return (
    <div className="st-perm">
      <span className="st-perm-ico"><I name={icon} /></span>
      <p className="st-perm-t">{title}</p>
      <p className="st-perm-s">{why}</p>
      <div className="st-perm-acts">
        {onSettings && <MButton variant="secondary" icon="gear" onClick={onSettings}>{settingsLabel}</MButton>}
        {onRetry && <MButton variant="secondary" icon="arrow-clockwise" onClick={onRetry}>{retryLabel}</MButton>}
      </div>
      {onManual && <button className="st-perm-manual" onClick={onManual}>{manualLabel} <I name="arrow-right" /></button>}
    </div>
  );
}

// ── Stale data — source + last sync + non-alarming badge + refresh ────
function StaleBadge({ source = 'ABDM', syncedAt, stale, onRefresh, refreshing }) {
  return (
    <span className={`st-stale ${stale ? 'is-stale' : ''}`} role="status" style={{ minHeight: onRefresh ? 40 : undefined }}>
      <I name={refreshing ? 'arrow-repeat' : stale ? 'clock-history' : 'check2-circle'} className={refreshing ? 'st-spin-i' : undefined} />
      <span style={{ flex: '1 1 0', minWidth: 0 }}>{refreshing ? `Syncing with ${source}…` : `${source} · last synced ${syncedAt}${stale ? ' · may be out of date' : ''}`}</span>
      {onRefresh && !refreshing && <button onClick={onRefresh}>Refresh</button>}
    </span>
  );
}

// ── Partial success — what landed, what still needs retry ─────────────
function PartialBanner({ title = 'Partly done', okLabel, failLabel, retryLabel = 'Retry the rest', onRetry, busy }) {
  return (
    <div className="st-part" role="status">
      <p className="st-part-t"><I name="check-circle-fill" style={{ color: 'var(--success-fg)' }} /> {title}</p>
      <p className="st-part-row ok"><I name="check2" /> {okLabel}</p>
      <p className="st-part-row fail"><I name="exclamation-triangle-fill" /> {failLabel}</p>
      {onRetry && <MButton variant="secondary" icon="arrow-clockwise" onClick={onRetry} disabled={busy}>{busy ? 'Retrying…' : retryLabel}</MButton>}
    </div>
  );
}

Object.assign(window, { useOnline, StateLoading, StateEmpty, StateError, OfflineBar, PermissionState, StaleBadge, PartialBanner });

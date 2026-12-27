// states.jsx: when things are not fine yet. Loading, empty, error, offline, no permission, old data, partly done.
// One vocabulary for every screen, always flat on the page. Loaded after ui.jsx and kit.jsx.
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

// ── Loading: a label, the shape of what is coming, a word if it is slow, a way out ──
function StateLoading({ label = 'Loading…', rows = 3, onCancel, cancelLabel = 'Cancel', slowAfter = 2400 }) {
  const [slow, setSlow] = useStState(false);
  useStEffect(() => { const t = setTimeout(() => setSlow(true), slowAfter); return () => clearTimeout(t); }, [slowAfter]);
  return (
    <div className="stack" role="status" aria-busy="true">
      <p className="wait"><span className="spin" aria-hidden="true" />{slow ? 'Taking longer than usual' : label}</p>
      <div className="slab" aria-hidden="true">
        {Array.from({ length: rows }).map((_, i) => <div key={i} className="row"><span className="m"><span className="skel" style={{ width: `${64 - i * 9}%` }} /><span className="skel s" style={{ width: `${40 + i * 8}%` }} /></span></div>)}
      </div>
      {slow && onCancel && <MButton variant="quiet" onClick={onCancel}>{cancelLabel}</MButton>}
    </div>
  );
}

// ── Empty: what is missing and the one next step ──
function StateEmpty({ obj, icon, title, children, actionLabel, actionIcon, onAction }) {
  return (
    <Moment small obj={obj} icon={icon} title={title}>
      {children && <p>{children}</p>}
      {actionLabel && <MButton variant="secondary" icon={actionIcon} onClick={onAction}>{actionLabel}</MButton>}
    </Moment>
  );
}

// ── Error: what happened, what is safe, one way on. The caller keeps its form or filters mounted ──
function StateError({ icon = 'exclamation-triangle', title, children, onRetry, retryLabel = 'Try again', onBack, backLabel = 'Back', busy }) {
  return (
    <div className="stack" role="alert">
      <MBanner tone="error" icon={icon} title={title}>{children}</MBanner>
      {(onRetry || onBack) && (
        <div className="btns">
          {onBack && <MButton variant="quiet" onClick={onBack}>{backLabel}</MButton>}
          {onRetry && <MButton variant="secondary" onClick={onRetry} disabled={busy}>{busy ? 'Trying…' : retryLabel}</MButton>}
        </div>
      )}
    </div>
  );
}

// ── One line above saved data. `act` is a word you can tap ──
function StateLine({ icon, tone = '', children, act, onAct, busy }) {
  return <div className={`state-line ${tone}`} role="status"><I name={icon} /><span>{children}</span>{onAct && <button type="button" className="link" onClick={onAct} disabled={busy}>{act}</button>}</div>;
}
function OfflineBar({ updated, onRetry, checking, children }) {
  return <StateLine icon="cloud-slash" tone="warn" act={checking ? 'Checking…' : 'Try again'} onAct={onRetry} busy={checking}>Offline. {children || (updated ? `Saved copy from ${updated}` : 'Showing the saved copy')}</StateLine>;
}
function StaleBadge({ source = 'ABDM', syncedAt, stale, onRefresh, refreshing }) {
  return <StateLine icon={refreshing ? 'arrow-repeat' : 'clock'} tone={stale && !refreshing ? 'warn' : ''} act="Refresh" onAct={refreshing ? null : onRefresh}>{refreshing ? `Updating from ${source}…` : `${stale ? 'May be out of date. ' : ''}${source}, ${syncedAt}`}</StateLine>;
}

// ── Permission denied: why it is needed, how to allow it, and a way without it ──
function PermissionState({ icon = 'shield-lock', title, why, settingsLabel = 'Open settings', onSettings, retryLabel = 'Try again', onRetry, manualLabel, onManual }) {
  return (
    <Moment small icon={icon} title={title}>
      <p>{why}</p>
      {onSettings && <MButton variant="secondary" onClick={onSettings}>{settingsLabel}</MButton>}
      {onRetry && <MButton variant={onSettings ? 'quiet' : 'secondary'} onClick={onRetry}>{retryLabel}</MButton>}
      {onManual && <MButton variant="quiet" onClick={onManual}>{manualLabel}</MButton>}
    </Moment>
  );
}

// ── Partly done: what worked, what still needs another try ──
function PartialBanner({ title = 'Partly done', okLabel, failLabel, retryLabel = 'Try the rest again', onRetry, busy }) {
  return (
    <div className="stack" role="status">
      <MBanner tone="warn" title={title}>{okLabel}. {failLabel}.</MBanner>
      {onRetry && <MButton variant="secondary" onClick={onRetry} disabled={busy}>{busy ? 'Trying…' : retryLabel}</MButton>}
    </div>
  );
}

Object.assign(window, { useOnline, StateLoading, StateEmpty, StateError, StateLine, OfflineBar, PermissionState, StaleBadge, PartialBanner });

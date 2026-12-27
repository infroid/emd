
// screens_home.jsx: Home answers one question, what should I do now? The dial is today's doses and its disc is the button.

const { useState: useHomeState } = React;

function useDoseSchedule() {
  const { RX, medTypeImg } = window.DB;
  const NOW = 13 * 60 + 5; // the demo's clock, same as the status bar
  const fmt = (m) => { const h = Math.floor(m / 60), mm = m % 60, ap = h < 12 ? 'AM' : 'PM', h12 = h % 12 || 12; return `${h12}:${String(mm).padStart(2, '0')} ${ap}`; };
  const med = (name) => RX.find(r => r.name === name) || { name, dose: '', type: 'capsule', id: name };
  const PAST_WINDOW = 60;    // overdue stays visible up to 1h after it was due
  const FUTURE_WINDOW = 360;  // upcoming doses show within the next 6h
  const fullSchedule = [
    { id: 'd1', at: 8 * 60,        med: med('Metformin') },
    { id: 'd2', at: 9 * 60,        med: med('Vitamin D3') },
    { id: 'd3', at: 12 * 60 + 30,  med: med('Omeprazole') },
    { id: 'd4', at: 14 * 60,       med: med('Cetirizine') },
    { id: 'd5', at: 16 * 60,       med: med('Diclofenac') },
    { id: 'd6', at: 18 * 60 + 30,  med: med('Latanoprost') },
    { id: 'd7', at: 21 * 60,       med: med('Insulin glargine') },
  ];
  const [taken, setTaken] = useHomeState({ d1: '8:06 AM', d2: '9:10 AM' });
  const [pending, setPending] = useHomeState(null); // dose awaiting confirmation — no state changed yet

  const take = (d) => setTaken(t => ({ ...t, [d.id]: fmt(NOW) }));

  // Doses not taken yet, from 1 h overdue to 6 h ahead.
  const schedule = fullSchedule
    .filter(d => !taken[d.id])
    .filter(d => { const delta = d.at - NOW; return delta >= -PAST_WINDOW && delta <= FUTURE_WINDOW; })
    .sort((a, b) => a.at - b.at);

  // The most urgent dose is the one on the dial.
  const featured = schedule[0] || null;

  // Every dose today, with a state for the day track.
  const track = fullSchedule.map(d => ({ id: d.id, at: d.at, name: d.med.name,
    state: taken[d.id] ? 'taken' : d.at < NOW ? 'overdue' : 'later' }));
  const takenCount = fullSchedule.filter(d => taken[d.id]).length;
  return { featured, take, pending, setPending, medTypeImg, fmt, track, takenCount, total: fullSchedule.length, NOW };
}

function ScreenHome({ nav }) {
  const { USER, APPTS, NOTIFS, VITALS, vitalNow } = window.DB;
  const dose = useDoseSchedule(), d = dose.featured, late = d && d.at < dose.NOW;
  const next = APPTS.find(a => a.status === 'upcoming');
  const off = Object.keys(VITALS).map(vitalNow).filter(v => v.off);
  const later = dose.track.find(t => t.state !== 'taken');
  return (
    <>
      <MLargeHead greeting="Good afternoon" title={USER.first}
        trailing={<MIconBtn icon="bell" dot={NOTIFS.some(n => n.unread)} onClick={() => nav.push('notifications')} ariaLabel="Notifications" />} />
      <div className="scroll">
        <Dial parts={dose.track.map(t => (t.state === 'taken' ? 'done' : t.state === 'overdue' ? 'late' : 'todo'))}
          onClick={d ? () => dose.setPending(d) : () => nav.push('rx')} label={d ? `Take ${d.med.name} ${d.med.dose}, due ${dose.fmt(d.at)}${late ? ', overdue' : ''}` : 'Open medicines'}>
          {d ? <>
            <Obj src={dose.medTypeImg(d.med.type)} size={64} />
            <span className="t">{d.med.name}</span>
            <span className={`s ${late ? 'bad' : ''}`}>{d.med.dose}, due {dose.fmt(d.at)}</span>
            <span className="go">Take</span>
          </> : <>
            <I name="check-lg" style={{ fontSize: 40, color: 'var(--action-text)' }} />
            <span className="t">{later ? 'Up to date' : 'All done today'}</span>
            {later && <span className="s">{later.name} at {dose.fmt(later.at)}</span>}
          </>}
        </Dial>
        <button type="button" className="under" onClick={() => nav.push('rx')}>{dose.takenCount} of {dose.total} doses taken today<I name="chevron-right" /></button>
        <Slab>
          {off.length ? off.map(v => <MRow key={v.key} icon={v.icon} title={v.name} sub={v.words} tone="warn" value={v.current} unit={v.unit} onClick={() => nav.push('vitalDetail', { metric: v.key })} />)
            : <MRow icon="activity" title="Vitals" sub="All in your target range" onClick={() => nav.push('vitals')} />}
          {next && <MRow icon={next.mode === 'Video' ? 'camera-video' : 'geo-alt'} title={next.doc} sub={`${next.when.split(',')[0]}, ${next.time}`} onClick={() => nav.push('apptDetail', { id: next.id })} />}
        </Slab>
      </div>
      {dose.pending && (
        <MedConfirmSheet nav={nav} rx={dose.pending.med} kind="taken" scheduledAt={dose.fmt(dose.pending.at)}
          onConfirm={() => dose.take(dose.pending)} onClose={() => dose.setPending(null)} />
      )}
    </>
  );
}

Object.assign(window, { ScreenHome });

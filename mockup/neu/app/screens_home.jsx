
// screens_home.jsx: Home answers one question, what should I do now? The dial is today's doses and its disc is the button.

const { useState: useHomeState } = React;

function useDoseSchedule() {
  const { RX, DAY_DOSES, DOSES, medTypeImg } = window.DB;
  const NOW = 13 * 60 + 5; // the demo's clock, same as the status bar
  const fmt = (m) => { const h = Math.floor(m / 60), mm = m % 60, ap = h < 12 ? 'AM' : 'PM', h12 = h % 12 || 12; return `${h12}:${String(mm).padStart(2, '0')} ${ap}`; };
  const med = (id) => RX.find(r => r.id === id && r.active);
  const PAST_WINDOW = 60;    // overdue stays visible up to 1h after it was due
  const FUTURE_WINDOW = 360;  // upcoming doses show within the next 6h
  const fullSchedule = DAY_DOSES.map(d => ({ ...d, med: med(d.med) })).filter(d => d.med);
  const taken = Object.fromEntries(DOSES.filter(x => x.slot).map(x => [x.slot, x.at]));
  const [pending, setPending] = useHomeState(null); // dose awaiting confirmation — no state changed yet

  const take = (d, { actual }) => window.DB.logDose(d.med, { at: actual, slot: d.id });

  // Doses not taken yet, from 1 h overdue to 6 h ahead.
  const schedule = fullSchedule
    .filter(d => !taken[d.id])
    .filter(d => { const delta = d.at - NOW; return delta >= -PAST_WINDOW && delta <= FUTURE_WINDOW; })
    .sort((a, b) => a.at - b.at);

  // The most urgent dose that can be logged is the one on the dial. One with a missing amount or route waits below it.
  const canLog = (m) => { const a = medAdmin(m); return a.amount != null && a.amountUnit && a.route; };
  const featured = schedule.find(d => canLog(d.med)) || null, blocked = schedule.filter(d => !canLog(d.med));

  // Every dose today, with a state for the day track.
  const track = fullSchedule.map(d => ({ id: d.id, at: d.at, name: d.med.name, med: d.med, takenAt: taken[d.id],
    state: taken[d.id] ? 'taken' : d.at < NOW ? 'overdue' : 'later' }));
  const takenCount = fullSchedule.filter(d => taken[d.id]).length;
  return { featured, blocked, take, pending, setPending, medTypeImg, fmt, track, takenCount, total: fullSchedule.length, NOW };
}

function ScreenHome({ nav }) {
  const { USER, APPTS, NOTIFS, VITALS, vitalNow, leafOf } = window.DB;
  const [list, setList] = useHomeState(false), dose = useDoseSchedule(), d = dose.featured, late = d && d.at < dose.NOW;
  const next = APPTS.filter(a => a.status === 'upcoming' && a.mode !== 'Chat').sort((a, b) => apptAt(a) - apptAt(b))[0];
  const all = Object.keys(VITALS).map(vitalNow), rings = [...all.filter(v => v.off), ...all.filter(v => !v.off && /hr|bp/.test(v.key))].slice(0, 2), leaf = next && leafOf(next.when);
  const later = dose.track.find(t => t.state !== 'taken'), [taken, sayTaken] = useTaken();
  return (
    <>
      <MLargeHead greeting="Good afternoon" title={USER.first}
        trailing={<MIconBtn icon="bell" dot={NOTIFS.some(n => n.unread)} onClick={() => nav.push('notifications')} ariaLabel="Notifications" />} />
      <div className="scroll">
        <Dial parts={dose.track.map(t => (t.state === 'taken' ? 'done' : t.state === 'overdue' ? 'late' : 'todo'))}
          taken={taken} onClick={() => (d ? dose.setPending(d) : setList(true))} label={d ? `Take ${d.med.name} ${d.med.dose}, due ${dose.fmt(d.at)}${late ? ', overdue' : ''}` : 'Doses today'}>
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
        <button type="button" className="under" onClick={() => setList(true)}>{dose.takenCount} of {dose.total} taken<I name="chevron-right" /></button>
        {dose.blocked.length > 0 && <Slab>{dose.blocked.map(b => <MRow key={b.id} pic={dose.medTypeImg(b.med.type).replace(/^.*\/|\.webp$/g, '')} title={`${b.med.name}, ${dose.fmt(b.at)}`} sub="No dose recorded, ask your prescriber" tone="warn" onClick={() => nav.push('rxDetail', { id: b.med.id })} />)}</Slab>}
        {next && <Slab><MRow lead={<Avatar name={next.doc}>{next.initials}</Avatar>} title={next.doc} sub={`${next.time}, ${{ Video: 'video', Voice: 'by phone' }[next.mode] || 'in clinic'}`} chev={false} end={leaf && <Leaf {...leaf} />} ariaLabel={`${next.doc}, ${next.when.replace(',', '')}, ${next.time}, ${{ Video: 'video', Voice: 'by phone' }[next.mode] || 'in clinic'}`} onClick={() => nav.push('apptDetail', { id: next.id })} /></Slab>}
        <div className="gap-l" />
        <Rings items={[...rings.map(v => vitalRing(v, () => nav.push('vitalDetail', { metric: v.key }))), { obj: 'heartmonitor', label: 'All vitals', onClick: () => nav.push('vitals') }]} />
      </div>
      {list && <BottomSheet title="Doses today" onClose={() => setList(false)} foot={<MButton variant="secondary" block onClick={() => { setList(false); nav.push('rx'); }}>All medicines</MButton>}>
        {dose.track.map(t => <MRow key={t.id} title={t.name} sub={t.takenAt ? `Taken ${t.takenAt}` : `${t.state === 'overdue' ? 'Was due' : 'Due'} ${dose.fmt(t.at)}`} tone={t.state === 'overdue' ? 'bad' : ''} onClick={!t.takenAt && t.at - dose.NOW <= 360 ? () => { setList(false); dose.setPending(t); } : undefined} />)}
      </BottomSheet>}
      {dose.pending && (
        <MedConfirmSheet nav={nav} rx={dose.pending.med} kind="taken" scheduledAt={dose.fmt(dose.pending.at)}
          onConfirm={(e) => { dose.take(dose.pending, e); sayTaken(); }} onClose={() => dose.setPending(null)} />
      )}
    </>
  );
}

Object.assign(window, { ScreenHome });


// screens_home.jsx: Home answers one question, what should I do now? The dial is today's doses and its disc is the button.

const { useState: useHomeState } = React;

function useDoseSchedule() {
  const { RX, DAY_DOSES, DOSES, medObj } = window.DB;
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
  return { featured, blocked, take, pending, setPending, medObj, fmt, track, takenCount, total: fullSchedule.length, NOW };
}

// The day itself: what is due under the sunrise, the sun, the sunset and the moon
function DosesSheet({ dose, onClose, onAll }) {
  const { track, fmt, NOW, medObj, setPending } = dose, groups = window.DB.DAY_PARTS.map(([obj, word], i) => ({ obj, word, doses: track.filter(t => window.DB.dayPart(t.at) === i) })).filter(g => g.doses.length);
  // a full ring is taken, a red one is late, an empty one is still to come. A dose alone stands in the first of the two columns
  const ring = (t) => {
    const late = t.state === 'overdue', time = t.takenAt || fmt(t.at);
    return { obj: medObj(t.med.type), label: t.name, value: t.state === 'later' ? 0 : 1, max: 1, tone: late ? 'late' : 'done',
      s: t.takenAt ? <><I name="check-lg" /> {time}</> : late ? `Late, ${time}` : time, aria: `${t.name}. ${t.takenAt ? 'Taken' : late ? 'Late,' : 'Due'} ${time}`,
      onClick: !t.takenAt && t.at - NOW <= 360 ? () => { onClose(); setPending(t); } : undefined };
  };
  return (
    <BottomSheet title="Doses today" onClose={onClose} foot={<MButton variant="secondary" block onClick={() => { onClose(); onAll(); }}>All medicines</MButton>}>
      <div className="stack">
        {groups.map(g => (
          <div key={g.word} className="pair" role="group" aria-label={g.word}>
            <div style={{ width: 64, flexShrink: 0 }}><Signs items={[{ obj: g.obj, t: g.word }]} /></div>
            <div style={{ width: g.doses.length > 1 ? '100%' : 'calc((100% - 84px) / 2)' }}><Rings cols={Math.min(2, g.doses.length)} size={72} items={g.doses.map(ring)} /></div>
          </div>
        ))}
      </div>
    </BottomSheet>
  );
}

function ScreenHome({ nav }) {
  const { USER, APPTS, NOTIFS, VITALS, vitalNow, leafOf } = window.DB;
  const [list, setList] = useHomeState(false), dose = useDoseSchedule(), d = dose.featured, late = d && d.at < dose.NOW;
  const next = APPTS.filter(a => a.status === 'upcoming' && a.mode !== 'Chat').sort((a, b) => apptAt(a) - apptAt(b))[0];
  const all = Object.keys(VITALS).map(vitalNow), off = all.filter(v => v.off), rings = [...off, ...all.filter(v => !v.off && /hr|bp/.test(v.key))].slice(0, Math.max(2, off.length)), leaf = next && leafOf(next.when);
  const later = dose.track.find(t => t.state !== 'taken'), due = d && `${d.med.dose}, ${late ? 'late,' : 'due'} ${dose.fmt(d.at)}`, [taken, sayTaken] = useTaken();
  return (
    <>
      <MLargeHead greeting="Good afternoon" title={USER.first}
        trailing={<MIconBtn icon="bell" dot={NOTIFS.some(n => n.unread)} onClick={() => nav.push('notifications')} ariaLabel="Notifications" />} />
      <div className="scroll">
        <Dial size={248} parts={dose.track.map(t => (t.state === 'taken' ? 'done' : t.state === 'overdue' ? 'late' : 'todo'))}
          taken={taken} onClick={() => (d ? dose.setPending(d) : setList(true))} label={d ? `Take ${d.med.name} ${due}` : 'Doses today'}>
          {d ? <>
            <Obj name={dose.medObj(d.med.type)} size={64} />
            <span className="t">{d.med.name}</span>
            <span className={`s ${late ? 'bad' : ''}`}>{due}</span>
            <span className="go">Take</span>
          </> : <>
            <I name="check-lg" style={{ fontSize: 40, color: 'var(--action-text)' }} />
            <span className="t">{later ? 'Up to date' : 'All done today'}</span>
            {later && <span className="s">{later.name} at {dose.fmt(later.at)}</span>}
          </>}
        </Dial>
        <button type="button" className="under" onClick={() => setList(true)}>{dose.takenCount} of {dose.total} doses taken<I name="chevron-right" /></button>
        {dose.blocked.length > 0 && <Slab>{dose.blocked.map(b => <MRow key={b.id} pic={dose.medObj(b.med.type)} title={`${b.med.name}, ${dose.fmt(b.at)}`} sub="No dose recorded, ask your prescriber" tone="warn" onClick={() => nav.push('rxDetail', { id: b.med.id })} />)}</Slab>}
        {next && <Slab><MRow lead={<Avatar name={next.doc}>{next.initials}</Avatar>} title={next.doc} sub={`${next.time}, ${{ Video: 'video', Voice: 'by phone' }[next.mode] || 'in clinic'}`} chev={false} end={leaf && <Leaf {...leaf} />} ariaLabel={`${next.doc}, ${next.when.replace(',', '')}, ${next.time}, ${{ Video: 'video', Voice: 'by phone' }[next.mode] || 'in clinic'}`} onClick={() => nav.push('apptDetail', { id: next.id })} /></Slab>}
        <div className="gap-m" />
        <Rings items={[...rings.map(v => vitalRing(v, () => nav.push('vitalDetail', { metric: v.key }))), { obj: 'heartmonitor', label: 'Your health', onClick: () => nav.push('track') }]} />
      </div>
      {list && <DosesSheet dose={dose} onClose={() => setList(false)} onAll={() => nav.push('rx')} />}
      {dose.pending && (
        <MedConfirmSheet nav={nav} rx={dose.pending.med} kind="taken" scheduledAt={dose.fmt(dose.pending.at)}
          onConfirm={(e) => { dose.take(dose.pending, e); sayTaken(); }} onClose={() => dose.setPending(null)} />
      )}
    </>
  );
}

Object.assign(window, { ScreenHome });

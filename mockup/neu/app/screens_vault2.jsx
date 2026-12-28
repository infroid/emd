// screens_vault2.jsx: one group of records, one record, what happened lately, and who saw the records.

const { useState } = React;

const vaPlain = (s) => (s || '').replace(/ (—|·) /g, ', ');

// ── One group ─────────────────────────────────────────────────────────
function ScreenRecGroup({ nav, params }) {
  const { REC_GROUPS, REC_CATS } = window.DB, g = REC_GROUPS.find(x => x.id === params.id) || REC_GROUPS[0];
  const cats = g.ids.map(id => REC_CATS.find(c => c.id === id)).filter(Boolean), total = cats.reduce((n, c) => n + c.n, 0);
  const to = (c) => [c.id === 'rx' ? 'rx' : 'catDetail', { id: c.id, title: c.title }];
  if (cats.length === 1) {   // one choice is no choice: show its records right away
    const [key, p] = to(cats[0]), Only = window.SCREENS[key].comp;
    return <Only nav={nav} params={p} />;
  }
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={g.short} sub={`${total} records`} />
      <div className="scroll">
        <Slab>{cats.map(c => <MRow key={c.id} title={c.title} sub={c.sub} value={c.n} chev onClick={() => nav.push(...to(c))} />)}</Slab>
        <div className="gap-m" />
        <StateLine icon={g.abha ? 'link-45deg' : 'phone'}>{g.abha ? 'Synced from ABHA' : 'Stored only in this app'}</StateLine>
      </div>
      <Foot><MButton variant="secondary" block icon="plus-lg" onClick={() => nav.push('upload')}>Add a record</MButton></Foot>
    </>
  );
}

// ── One record ────────────────────────────────────────────────────────
// A record opens by its own row, never by its place in the list, which moves when one is added
const recordTo = (cat, [title, sub, status]) => ['recordDetail', { cat, title, sub, status }];
const VA_LOUD = { alert: 'red', caution: 'amber' };   // allergies speak up even though they are not a result
function ScreenRecordDetail({ nav, params }) {
  const { CAT_RECORDS, REC_CATS, clinicalState } = window.DB;
  const row = params.title ? [params.title, params.sub, params.status] : (CAT_RECORDS[params.cat] || [])[params.i] || ['Record', '', 'Saved'];
  const title = row[0], sub = row[1] || 'On file', status = row[2] || 'On file', cat = REC_CATS.find(c => c.id === params.cat) || { title: 'Record', img: 'assets/obj/report.webp' };
  const tone = VA_LOUD[status.toLowerCase()] || { abnormal: 'red', borderline: 'amber', pending: 'amber' }[clinicalState(status)];
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={cat.title} />
      <div className="scroll">
        <div className="moment">
          <div className="dish"><Obj src={cat.img} size={140} /></div>
          <h2>{vaPlain(title)}</h2>
          <p>{vaPlain(sub)}</p>
          {status !== sub && <MStatus tone={tone || ''}>{status}</MStatus>}
        </div>
        <div className="gap-l" />
        <Slab><MRow icon="file-earmark" title="Full document" chev={false} onClick={() => nav.toast('This demo holds no document', 'file-earmark')} /></Slab>
      </div>
      <Foot>
        <div className="btns">
          <MButton onClick={() => nav.push('share', { what: vaPlain(title), span: shareSpan(params.cat, [sub]) })}>Share with a doctor</MButton>
          <MIconBtn icon="download" ariaLabel="Download PDF" onClick={() => nav.toast('PDF saved', 'download')} />
        </div>
      </Foot>
    </>
  );
}

// ── What happened lately ──────────────────────────────────────────────
const vaEvent = (s) => vaPlain(s).replace(" & OCR'd", ' and read').replace('encrypted & ', '');
function ScreenActivity({ nav }) {
  const { ACTIVITY } = window.DB, groups = { Today: [], Yesterday: [], Earlier: [] };
  ACTIVITY.forEach(a => { const [day, time] = a.when.split(' · '); (groups[day] || groups.Earlier).push({ ...a, at: groups[day] ? time : day }); });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Activity" />
      <div className="scroll">
        {Object.keys(groups).filter(d => groups[d].length).map(d => (
          <React.Fragment key={d}>
            <SectionLabel>{d}</SectionLabel>
            <Slab>{groups[d].map(a => <MRow key={a.title} title={vaEvent(a.title)} sub={`${vaEvent(a.sub.split(' · ')[0])}, ${a.at}`} onClick={a.go ? () => nav.push(...a.go) : undefined} />)}</Slab>
          </React.Fragment>
        ))}
      </div>
      <Foot><MButton variant="secondary" block icon="eye" onClick={() => nav.push('accessLog')}>Who saw my records</MButton></Foot>
    </>
  );
}

// ── Who saw what ──────────────────────────────────────────────────────
const vaUrgent = (e) => e.via === 'Break the Glass';
function ScreenAccessLog({ nav }) {
  const { ACCESS_LOG } = window.DB, [open, setOpen] = useState(null), day = (e) => e.when.split(' · ')[0];
  const saw = (e) => { const what = e.what.replace('Viewed ', '').replace(' + ', ' and '); return vaUrgent(e) ? `Emergency, ${what}` : what[0].toUpperCase() + what.slice(1); };
  const report = () => { setOpen(null); nav.push('supportChat', { topic: 'Report record access' }); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Who saw my records" />
      <div className="scroll">
        {[...new Set(ACCESS_LOG.map(day))].map(d => (
          <React.Fragment key={d}>
            <SectionLabel>{d}</SectionLabel>
            <Slab>{ACCESS_LOG.filter(e => day(e) === d).map(e => <MRow key={e.who + e.when} lead={<Avatar>{e.initials}</Avatar>} title={e.who} sub={saw(e)} tone={vaUrgent(e) ? 'warn' : ''} onClick={() => setOpen(e)} />)}</Slab>
          </React.Fragment>
        ))}
        <p className="small muted gap-t">Tap an entry you do not recognise to report it.</p>
      </div>
      <Foot><MButton variant="secondary" block onClick={() => nav.push('abhaConsent')}>Manage consents</MButton></Foot>
      {open && (
        <BottomSheet title={open.who} sub={vaPlain(open.org)} onClose={() => setOpen(null)}
          foot={<MButton variant="secondary" red block icon="flag" onClick={report}>Report this</MButton>}>
          <KV rows={[['What', open.what.replace(' + ', ' and ')], ['When', vaPlain(open.when)], ['Allowed by', vaUrgent(open) ? 'Emergency access' : open.via, vaUrgent(open) && 'warn']]} />
          <p className="small muted gap-t">{vaUrgent(open) && 'Also called Break the Glass. '}If you do not recognise this, report it. We will look into it with the facility.</p>
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { recordTo, ScreenRecGroup, ScreenRecordDetail, ScreenActivity, ScreenAccessLog });

// screens_vault2.jsx: one group of records, one record, what happened lately, and who saw the records.

const { useState } = React;

const vaPlain = (s) => (s || '').replace(/ (—|·) /g, ', ');
// the object of its kind, or the face of a person
const recObj = (cat, title) => (cat === 'contacts' && window.DB.faceOf(title)) || (window.DB.REC_CATS.find(c => c.id === cat) || {}).obj || 'report';
const vaIsDate = (t) => /^\d{4}$/.test(t) || new RegExp(`\\b${window.DB.MONTH_WORDS}`).test(t);
const recShort = (title) => title.replace('Surgical', 'Surgery').replace(/ (reports|results|records|notes|logs|forms|summaries|history)$/, '');   // under its picture the kind of paper needs no words

// ── One group ─────────────────────────────────────────────────────────
function ScreenRecGroup({ nav, params }) {
  const { REC_GROUPS, REC_CATS, CAT_RECORDS } = window.DB, g = REC_GROUPS.find(x => x.id === params.id) || REC_GROUPS[0];
  const cats = g.ids.map(id => REC_CATS.find(c => c.id === id)).filter(Boolean), total = cats.reduce((n, c) => n + c.n, 0);
  const to = (c) => [c.id === 'rx' ? 'rx' : 'catDetail', { id: c.id, title: c.title }];
  if (cats.length === 1) {   // one choice is no choice: show its records right away
    const [key, p] = to(cats[0]), Only = window.SCREENS[key].comp;
    return <Only nav={nav} params={p} />;
  }
  const newest = cats.map(c => ({ cat: c.id, row: CAT_RECORDS[c.id][0] })).filter(x => vaIsDate(x.row[1].split(' · ').pop())).slice(0, 3);   // the last one of each kind, if it has a date
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={g.short} sub={`${total} records`} />
      <div className="scroll">
        <Keys big items={cats.map(c => ({ obj: recObj(c.id), label: recShort(c.title), s: c.n, aria: `${recShort(c.title)}, ${c.n}. ${c.title}: ${c.sub}`, onClick: () => nav.push(...to(c)) }))} />
        {newest.length > 0 && <>
          <SectionLabel>Newest of each</SectionLabel>
          <Slab>{newest.map(({ cat, row }) => { const when = row[1].split(' · ').pop(); return <MRow key={cat} pic={recObj(cat)} title={vaPlain(row[0])} value={when} valueTone="small muted" ariaLabel={`${vaPlain(row[0])}, ${vaPlain(row[1])}`} onClick={() => nav.push(...(/^lab:/.test(row[4]) ? ['labDetail', { id: row[4].slice(4) }] : recordTo(cat, row)))} />; })}</Slab>
        </>}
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
// What a line of a record is about, as a picture: a person, a place or a date. Null when only words can say it
const VA_AT = /^(notes|imaging|biopsy|intake|surgical|discharge|dental|therapy|labs)$/;   // these begin with where it was done
function vaSign(t, i, cat) {
  const { DOCTORS, faceOf } = window.DB, doc = DOCTORS.find(d => d.name.endsWith(` ${t.replace('Dr. ', '')}`));
  if (/^Dr\./.test(t)) return { obj: (doc && faceOf(doc.name)) || 'doctor', t };
  if (vaIsDate(t)) return { obj: 'calendar', t };
  const place = i === 0 && VA_AT.test(cat) ? (/hospital|lab/.test(faceOf(t)) ? faceOf(t) : 'hospital') : faceOf(t);
  return place ? { obj: place, t } : null;
}
const VA_STATE = [[/pending/i, 'hourglass-split'], [/^due/i, 'clock'], [/^signed/i, 'pen'], [/report|summary|notes|on file/i, 'file-earmark-text']];   // the sign of a status, a tick for the rest
function ScreenRecordDetail({ nav, params }) {
  const { CAT_RECORDS, REC_CATS, clinicalState } = window.DB;
  const row = params.title ? [params.title, params.sub, params.status] : (CAT_RECORDS[params.cat] || [])[params.i] || ['Record', '', 'Saved'];
  const title = row[0], sub = row[1] || 'On file', status = row[2] || 'On file', cat = REC_CATS.find(c => c.id === params.cat) || { title: 'Record' };
  const tone = VA_LOUD[status.toLowerCase()] || { abnormal: 'amber', borderline: 'amber', pending: 'amber' }[clinicalState(status)];
  const parts = sub.split(/ · |, /).filter(t => t.toLowerCase() !== status.toLowerCase()).map((t, i) => vaSign(t, i, params.cat)), signs = parts.every(Boolean) && [...parts, status !== sub && { icon: (VA_STATE.find(([re]) => re.test(status)) || [0, tone ? 'exclamation-lg' : 'check-lg'])[1], t: status, tone: { red: 'bad', amber: 'warn' }[tone] }];
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={cat.title} />
      <div className="scroll">
        <div className="moment">
          <div className="dish"><Obj name={recObj(params.cat, title)} size={140} /></div>
          <h2>{vaPlain(title)}</h2>
          {!signs && <><p>{vaPlain(sub)}</p>{status !== sub && <MStatus tone={tone || ''}>{status}</MStatus>}</>}
        </div>
        {signs && <><div className="gap-m" /><Signs items={signs} /></>}
        <div className="gap-l" />
        <Slab><MRow pic="pdf" title="Full document" chev={false} onClick={() => nav.toast('This demo holds no document', 'file-earmark')} /></Slab>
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
const VA_EVENT = { 'clipboard2-pulse': 'lab', share: 'share', capsule: 'pillbottle', 'calendar-check': 'calendar', check2: 'sos', 'shield-fill-check': 'records', activity: 'cuff', 'file-earmark-medical': 'bed' };
// the whole sentence is the spoken name. The picture says what kind of thing it was, so the name on the page is its first words
const vaEvent = (s) => vaPlain(s).replace(" & OCR'd", ' and read').replace('encrypted & ', '').replace(/^Visit on (\w{3}) (.*) confirmed$/, 'Visit, $2, $1, confirmed').replace(/^BP logged, (.*)$/, 'BP $1 logged');
const vaShort = (s) => vaEvent(s).replace(/ added and read$| requested$| logged$| fetched$| alert, resolved$|, \w{3}, confirmed$|^Records (?=shared)|^Vault /g, '').replace(/^[a-z]/, (x) => x.toUpperCase());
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
            <Slab>{groups[d].map(a => <MRow key={a.title} pic={VA_EVENT[a.icon]} title={vaShort(a.title)} value={a.at} valueTone="small muted" ariaLabel={`${vaEvent(a.title)}. ${vaEvent(a.sub)}. ${vaPlain(a.when)}`} onClick={a.go ? () => nav.push(...a.go) : undefined} />)}</Slab>
          </React.Fragment>
        ))}
      </div>
      <Foot><MButton variant="secondary" block icon="eye" onClick={() => nav.push('accessLog')}>Who saw my records</MButton></Foot>
    </>
  );
}

// ── Who saw what ──────────────────────────────────────────────────────
const VA_SEEN = [[/panel|test/, 'lab'], [/consult/, 'stethoscope'], [/prescription/, 'pillbottle'], [/discharge/, 'bed'], [/./, 'records']];
const vaUrgent = (e) => e.via === 'Break the Glass';
const vaSaw = (e) => { const what = e.what.replace('Viewed ', '').replace(' + ', ' and '); return what[0].toUpperCase() + what.slice(1); };
function ScreenAccessLog({ nav }) {
  const { ACCESS_LOG } = window.DB, [open, setOpen] = useState(null), day = (e) => e.when.split(' · ')[0], time = (e) => e.when.split(' · ')[1];
  const days = [...new Set(ACCESS_LOG.map(day))].map(d => [d, [...new Set(ACCESS_LOG.filter(e => day(e) === d).map(e => e.who))].map(who => ACCESS_LOG.filter(e => day(e) === d && e.who === who))]);   // one row for a person and a day, all they opened inside
  const things = (v) => [...new Set(v.map(e => VA_SEEN.find(([re]) => re.test(e.what))[1]))];
  const saw = (v) => `${vaUrgent(v[0]) ? 'Emergency, ' : ''}${v.map((e, i) => (i || vaUrgent(e) ? vaSaw(e).replace(/^[A-Z](?=[a-z])/, (x) => x.toLowerCase()) : vaSaw(e))).join(', ').replace(/ test(?=,|$)/g, '')}`;
  const report = () => { setOpen(null); nav.push('supportChat', { topic: 'Report record access' }); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Who saw my records" />
      <div className="scroll">
        {days.map(([d, views]) => (
          <React.Fragment key={d}>
            <SectionLabel>{d}</SectionLabel>
            <Slab>{views.map(v => <MRow key={v[0].who} lead={<Avatar name={v[0].who}>{v[0].initials}</Avatar>} title={v[0].who} sub={saw(v)} tone={vaUrgent(v[0]) ? 'warn' : ''} end={<span className="pair">{things(v).map(o => <Obj key={o} name={o} size={32} />)}</span>} chev onClick={() => setOpen(v)} />)}</Slab>
          </React.Fragment>
        ))}
        <p className="small muted gap-t">Tap an entry to report it.</p>
      </div>
      <Foot><MButton variant="secondary" block onClick={() => nav.push('abhaConsent')}>Manage consents</MButton></Foot>
      {open && (
        <BottomSheet title={day(open[0])} onClose={() => setOpen(null)}
          foot={<MButton variant="secondary" red block icon="flag" onClick={report}>Report this</MButton>}>
          <Who name={open[0].who} initials={open[0].initials} sub={vaPlain(open[0].org)} />
          <div className="gap-m" />
          <KV rows={[...open.map(e => [time(e), vaSaw(e)]), ['Allowed by', vaUrgent(open[0]) ? 'Emergency access' : open[0].via, vaUrgent(open[0]) && 'warn']]} />
          <p className="small muted gap-t">{vaUrgent(open[0]) && 'Also called Break the Glass. '}Not someone you know? Report it, we look into it with the facility.</p>
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { recordTo, recObj, ScreenRecGroup, ScreenRecordDetail, ScreenActivity, ScreenAccessLog });

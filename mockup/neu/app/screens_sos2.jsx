// screens_sos2.jsx: past requests, one of them, adding an emergency contact, editing the Medical ID.

const { useState, useRef, useEffect } = React;

// ── Past requests ─────────────────────────────────────────────────────
// Every entry is either a sample (sim) or was made with the simulator of the SOS screen. The heading above
// the list says which, and each row says it again to a screen reader.
const INC_PIC = { 'SOS response': 'ambulance', 'Test alert': 'bell', 'Location share': 'pin' }, incPic = (inc) => INC_PIC[inc.kind] || 'sos';
const incWords = (s) => String(s).replace(/ [·—] /g, ', ');   // the sample data joins facts with dots and dashes
const incFine = (inc) => ['Resolved', 'Ended', 'Simulated'].includes(inc.status);   // fine is silent

function runTestAlert() {
  const now = window.DB.now(), t = now.toLocaleTimeString('en-IN', { hour: 'numeric', minute: '2-digit' }).toUpperCase();
  window.DB.INCIDENTS.unshift({
    id: `inc-test-${now.getTime()}`, sim: true, kind: 'Test alert', icon: 'broadcast-pin', tone: 'green', status: 'Simulated',
    when: incNow(), responder: 'Nobody, this was a simulation',
    outcome: 'A test in this demo. Nobody was told and nothing was sent.',
    timeline: [[t, 'Test started in this demo'], [t, 'No message or call was sent']], shared: [],
  });
}

function ScreenIncidents({ nav }) {
  const { INCIDENTS } = window.DB, mine = INCIDENTS.filter(i => !i.sim), samples = INCIDENTS.filter(i => i.sim);
  const list = (all, what) => <Slab>{all.map(inc => {
    const [day, time] = inc.when.split(' · ');
    return <MRow key={inc.id} pic={incPic(inc)} title={inc.kind} sub={incFine(inc) ? time : `${time}, ${inc.status.toLowerCase()}`} end={<Leaf {...(window.DB.leafOf(day) || { d: day })} />}
      ariaLabel={`${what}. ${inc.kind}, ${incWords(inc.when)}, ${incWords(inc.responder)}, ${inc.status}`} onClick={() => nav.push('incidentDetail', { id: inc.id })} />;
  })}</Slab>;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Past requests" />
      <div className="scroll">
        {mine.length > 0 && <><SectionLabel>Tried in this demo</SectionLabel>{list(mine, 'Tried in this demo')}</>}
        <SectionLabel>Samples</SectionLabel>
        {list(samples, 'Sample')}
        <p className="center small muted gap-t">Nobody was told, no record was opened.</p>
      </div>
      <Foot note="Nobody is told"><MButton variant="secondary" block onClick={() => { runTestAlert(); nav.toast('Test saved. Nobody was told', 'broadcast-pin'); }}>Run a test alert</MButton></Foot>
    </>
  );
}

// what happened, as a sign on the line of a request
const INC_STEP = [[/connection dropped|was offline/i, 'wifi-off'], [/online/i, 'wifi'], [/cancelled|no message|ended|closed/i, 'x-lg'], [/ambulance/i, 'ambulance'], [/admitted/i, 'hospital'], [/resolved/i, 'house'], [/glass/i, 'unlock'], [/acknowledged/i, 'check-lg'], [/answered/i, 'headset'], [/contacts|assigned/i, 'people'], [/location/i, 'geo-alt']];
const incStep = (what) => (INC_STEP.find(([re]) => re.test(what)) || [, 'broadcast'])[1];
const upFirst = (s) => s.charAt(0).toUpperCase() + s.slice(1);

function ScreenIncidentDetail({ nav, params }) {
  const { INCIDENTS } = window.DB, inc = INCIDENTS.find(i => i.id === params.id) || INCIDENTS[0], [menu, setMenu] = useState(false);
  const [, what, more] = inc.outcome.match(/^(.*?)(?: · |\. |\.?$)(.*)$/);   // the first fact is the title, the rest stands under it
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={inc.kind} sub={incWords(inc.when)} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: 'download', label: 'Preview sample report', onClick: () => nav.toast('Demo only. No report was made', 'download') },
        { icon: 'chat-left-dots', label: 'Report an issue', onClick: () => nav.push('supportChat', { topic: inc.kind }) },
      ]} />}
      <div className="scroll">
        <Moment obj={incPic(inc)} title={incWords(what).replace(/ (\S+)$/, '\u00a0$1')}>
          {more && <p>{upFirst(incWords(more))}</p>}
          <p className="warn small">{inc.sim ? 'A simulated sample, not a real emergency.' : 'Tried in this demo. Nobody was reached.'}</p>
        </Moment>
        <div className="gap" />
        <Path label="What happened" items={inc.timeline.map(([when, step]) => ({ icon: incStep(step), t: `${incWords(step)}, ${when}`, s: when.replace(/ [AP]M$/i, '') }))} />
        <MDisclosure label="Details">
          <Line items={inc.timeline.map(([when, step]) => ({ t: incWords(step), s: when }))} />
          <KV rows={[['Status', inc.status], ['Who', incWords(inc.responder)], ['Shared', inc.shared.join(', ') || 'Nothing']]} />
          <p>{inc.sim ? 'A sample. ' : ''}No data was actually shared.</p>
        </MDisclosure>
      </div>
    </>
  );
}

// ── Add an emergency contact ──────────────────────────────────────────
const RELATIONS = ['Spouse', 'Parent', 'Sibling', 'Child', 'Friend', 'Doctor', 'Neighbour'];
const REL_TONES = ['red', 'blue', 'green', 'purple', 'amber', 'teal'];

function ScreenAddContact({ nav, params = {} }) {
  const { CONTACTS } = window.DB, old = params.edit, [name, setName] = useState(old ? old.name : ''), [phone, setPhone] = useState(old ? old.phone : ''), [rel, setRel] = useState(old ? old.rel : 'Spouse'), [primary, setPrimary] = useState(!!(old && old.primary)), [tried, setTried] = useState(false), [ask, setAsk] = useState(false);
  const initials = name.trim().split(/\s+/).map(w => w[0]).join('').slice(0, 2).toUpperCase(), relations = old ? [old.rel, ...RELATIONS.filter(r => r !== old.rel)] : RELATIONS;   // the one chosen before stands in view
  const remove = () => { CONTACTS.splice(CONTACTS.indexOf(old), 1); if (old.primary) CONTACTS[0].primary = true; nav.pop(); nav.toast(`${old.name.split(' ')[0]} removed`); };
  const badName = name.trim().length < 2, badPhone = /[^\d\s()+-]/.test(phone) ? 'Use digits only' : phone.replace(/\D/g, '').length < 8 && 'Enter the full number', before = CONTACTS.find(c => c.primary && c !== old);
  const save = () => {
    if (badName || badPhone) { setTried(true); return; }
    if (primary) window.DB.CONTACTS.forEach(x => { x.primary = false; });
    const next = { name: name.trim(), rel, phone: phone.trim(), tone: REL_TONES[name.length % REL_TONES.length], initials, primary };
    if (old) Object.assign(old, next); else CONTACTS.push(next);
    nav.pop();
    nav.toast(`${name.trim().split(' ')[0]} ${old ? 'saved' : 'added'}`);
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={old ? 'Change a contact' : 'Add a contact'} />
      <div className="scroll">
        <div className="who"><Avatar large size={92} name={name.trim()} pic={name.trim() ? undefined : 'people'}>{initials}</Avatar></div>
        <div className="fields">
          <MField label="Name" placeholder="Aanya Patel" value={name} error={tried && badName ? 'Enter their name' : undefined} onChange={e => setName(e.target.value)} />
          <MField label="Phone" placeholder="+91 XXXXX XXXXX" type="tel" inputMode="tel" value={phone} onChange={e => setPhone(e.target.value)} error={(tried && badPhone) || undefined} help="They confirm by text" />
        </div>
        <SectionLabel>They are your</SectionLabel>
        <Pills slide label="They are your" options={relations} value={rel} onChange={setRel} />
        <Slab><MRow title="Call them first" sub={primary && before && `Instead of ${before.name}`} end={<MSwitch label="Call them first" on={primary} onChange={setPrimary} />} /></Slab>
        <SectionLabel>They get in an SOS</SectionLabel>
        <Signs items={[{ obj: 'pin', t: 'Live location' }, { obj: 'heart', t: 'Your condition' }, { obj: 'mobile', t: 'SMS and alert' }]} />
        <p className="center small muted gap-t">This demo sends nothing.</p>
      </div>
      <Foot><MButton block onClick={save}>Save contact</MButton>{old && CONTACTS.length > 1 && <MButton variant="quiet" red block onClick={() => setAsk(true)}>Remove</MButton>}</Foot>
      {ask && <ConfirmSheet title={`Remove ${old.name}?`} sub="They are no longer told when you send an SOS." confirmLabel="Remove" onClose={() => setAsk(false)} onConfirm={remove} />}
    </>
  );
}

// ── Edit the Medical ID ───────────────────────────────────────────────
const BLOODS = ['A+', 'A−', 'B+', 'B−', 'AB+', 'AB−', 'O+', 'O−'];

const MED_LISTS = { allergies: ['Allergies', 'an allergy', 'Penicillin'], conditions: ['Conditions', 'a condition', 'Asthma'] };

// What is on the list, each with a cross that takes it off. The word Add opens a sheet
function MedList({ title, items, onChange, onAdd }) {
  const box = useRef(null);
  // the pressed one is gone, so focus moves to the next, or to Add
  const remove = (a) => { onChange(items.filter(x => x !== a)); setTimeout(() => { const b = box.current && (box.current.querySelector('.pill') || box.current.querySelector('.link')); if (b) b.focus({ preventScroll: true }); }, 0); };
  return (
    <div ref={box} role="group" aria-label={title}>
      <SectionLabel action="Add" onAction={onAdd}>{title}</SectionLabel>
      {items.length ? <div className="pills">{items.map(a => <MChip key={a} ariaLabel={`Remove ${a}`} onClick={() => remove(a)}>{a}<I name="x-lg" /></MChip>)}</div> : <p className="muted">None recorded</p>}
    </div>
  );
}
function MedAddSheet({ list, items, onChange, onClose }) {
  const [, one, example] = MED_LISTS[list], [draft, setDraft] = useState(''), field = useRef(null), v = draft.trim();
  useEffect(() => { field.current.focus({ preventScroll: true }); }, []);
  const add = () => { if (!v) return; if (!items.includes(v)) onChange([...items, v]); onClose(); };
  return (
    <BottomSheet title={`Add ${one}`} onClose={onClose} foot={<MButton block onClick={add} disabled={!v}>Add</MButton>}>
      <MField ariaLabel={`Name of ${one}`} innerRef={field} placeholder={`For example ${example}`} value={draft} onChange={e => setDraft(e.target.value)} onKeyDown={e => { if (e.key === 'Enter') { e.preventDefault(); add(); } }} />
    </BottomSheet>
  );
}

function ScreenEditMedical({ nav }) {
  const { USER } = window.DB, [f, setF] = useState(() => ({ blood: USER.blood, allergies: [...USER.allergies], conditions: [...USER.conditions], height: USER.height, weight: USER.weight }));
  const [adding, setAdding] = useState(null), [leaving, setLeaving] = useState(false), set = (k) => (v) => setF(x => ({ ...x, [k]: v }));
  const changed = Object.keys(f).some(k => String(f[k]) !== String(USER[k]));
  const save = () => { Object.assign(USER, f); nav.pop(); nav.toast('Medical ID saved'); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => (changed ? setLeaving(true) : nav.pop())} />} title="Edit Medical ID" />
      <div className="scroll">
        <Dial size={184} label={`Blood group ${f.blood}`}><Obj name="blood" size={36} /><span className="n">{f.blood}</span></Dial>
        <p className="center warn gap-t">Responders rely on this in every SOS.</p>
        <div className="gap" />
        <Pills label="Blood group" options={BLOODS} value={f.blood} onChange={set('blood')} />
        {Object.keys(MED_LISTS).map(k => <MedList key={k} title={MED_LISTS[k][0]} items={f[k]} onChange={set(k)} onAdd={() => setAdding(k)} />)}
        <div className="gap-l" />
        <div className="two"><MField label="Height" value={f.height} onChange={e => set('height')(e.target.value)} /><MField label="Weight" value={f.weight} onChange={e => set('weight')(e.target.value)} /></div>
        <div className="gap-l" />
        <Slab><MRow pic="pillbottle" title={`${window.DB.RX.filter(r => r.active).length} medicines`} sub="Added automatically" onClick={() => nav.push('rx')} /></Slab>
      </div>
      <Foot><MButton block onClick={save}>Save Medical ID</MButton></Foot>
      {adding && <MedAddSheet list={adding} items={f[adding]} onChange={set(adding)} onClose={() => setAdding(null)} />}
      {leaving && (
        <BottomSheet title="Save your changes?" sub="They are not saved yet." onClose={() => setLeaving(false)}>
          <div className="stack s"><MButton block onClick={save}>Save Medical ID</MButton><MButton variant="quiet" red block onClick={() => nav.pop()}>Leave without saving</MButton></div>
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ScreenIncidents, ScreenIncidentDetail, ScreenAddContact, ScreenEditMedical });

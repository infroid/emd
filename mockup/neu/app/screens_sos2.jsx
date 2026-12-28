// screens_sos2.jsx: past requests, one of them, adding an emergency contact, editing the Medical ID.

const { useState, useRef, useEffect } = React;

// ── Past requests ─────────────────────────────────────────────────────
// Every entry is either a sample (sim) or was made with the simulator of the SOS screen. The heading above
// the list says which, and each row says it again to a screen reader.
const INC_ICON = { 'SOS response': 'ambulance', 'Test alert': 'broadcast-pin' };
const incWords = (s) => String(s).replace(/ [·—] /g, ', ');   // the sample data joins facts with dots and dashes
const incFine = (inc) => ['Resolved', 'Ended', 'Simulated'].includes(inc.status);   // fine is silent

function runTestAlert() {
  const now = window.DB.now(), t = now.toLocaleTimeString('en-IN', { hour: 'numeric', minute: '2-digit' }).toUpperCase();
  window.DB.INCIDENTS.unshift({
    id: `inc-test-${now.getTime()}`, sim: true, kind: 'Test alert', icon: 'broadcast-pin', tone: 'green', status: 'Simulated',
    when: `${now.toLocaleDateString([], { weekday: 'short' })} · ${t}`, responder: 'Nobody, this was a simulation',
    outcome: 'A test in this demo. Nobody was told and nothing was sent.',
    timeline: [[t, 'Test started in this demo'], [t, 'No message or call was sent']], shared: [],
  });
}

function ScreenIncidents({ nav }) {
  const { INCIDENTS } = window.DB, mine = INCIDENTS.filter(i => !i.sim), samples = INCIDENTS.filter(i => i.sim);
  const list = (all, what) => <Slab>{all.map(inc => (
    <MRow key={inc.id} icon={INC_ICON[inc.kind] || inc.icon} title={inc.kind} sub={incFine(inc) ? incWords(inc.when) : `${incWords(inc.when)}, ${inc.status.toLowerCase()}`}
      ariaLabel={`${what}. ${inc.kind}, ${incWords(inc.when)}, ${incWords(inc.responder)}, ${inc.status}`} onClick={() => nav.push('incidentDetail', { id: inc.id })} />
  ))}</Slab>;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Past requests" />
      <div className="scroll">
        {mine.length > 0 && <><SectionLabel>Tried in this demo</SectionLabel>{list(mine, 'Tried in this demo')}</>}
        <SectionLabel>Samples</SectionLabel>
        {list(samples, 'Sample')}
        <p className="small muted gap-t">No request, alert or record access happened.</p>
      </div>
      <Foot note="Nobody is told"><MButton variant="secondary" block onClick={() => { runTestAlert(); nav.toast('Test saved. Nobody was told', 'broadcast-pin'); }}>Run a test alert</MButton></Foot>
    </>
  );
}

function ScreenIncidentDetail({ nav, params }) {
  const { INCIDENTS } = window.DB, inc = INCIDENTS.find(i => i.id === params.id) || INCIDENTS[0], [menu, setMenu] = useState(false);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={inc.kind} sub={incWords(inc.when)} trailing={<MIconBtn icon="three-dots" ariaLabel="More" onClick={() => setMenu(true)} />} />
      {menu && <MMenu onClose={() => setMenu(false)} items={[
        { icon: 'download', label: 'Preview sample report', onClick: () => nav.toast('Demo only. No report was made', 'download') },
        { icon: 'chat-left-dots', label: 'Report an issue', onClick: () => nav.push('supportChat', { topic: inc.kind }) },
      ]} />}
      <div className="scroll">
        <h2 className="say">{incWords(inc.outcome)}</h2>
        <div className="gap" />
        <MBanner tone="warn">{inc.sim ? 'A simulated sample, not a real emergency or health record.' : 'Tried in this demo. No service or contact was reached.'}</MBanner>
        <div className="gap-l" />
        <Slab className="pad"><Line items={inc.timeline.map(([when, what]) => ({ t: incWords(what), s: when }))} /></Slab>
        <MDisclosure label="Details">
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
  const remove = () => { CONTACTS.splice(CONTACTS.indexOf(old), 1); if (old.primary) CONTACTS[0].primary = true; nav.pop(); nav.toast(`${old.name.split(' ')[0]} removed`); };
  const badName = name.trim().length < 2, badPhone = /[^\d\s()+-]/.test(phone) ? 'Use digits only' : phone.replace(/\D/g, '').length < 8 && 'Enter the full number', before = CONTACTS.find(c => c.primary && c !== old);
  const save = () => {
    if (badName || badPhone) { setTried(true); return; }
    const initials = name.trim().split(/\s+/).map(w => w[0]).join('').slice(0, 2).toUpperCase();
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
        <div className="fields">
          <MField label="Name" placeholder="Aanya Patel" value={name} error={tried && badName ? 'Enter their name' : undefined} onChange={e => setName(e.target.value)} />
          <MField label="Phone" placeholder="+91 XXXXX XXXXX" type="tel" inputMode="tel" value={phone} onChange={e => setPhone(e.target.value)} error={(tried && badPhone) || undefined} help="With country code. They confirm by text" />
          <MField label="Who they are to you" options={RELATIONS.includes(rel) ? RELATIONS : [rel, ...RELATIONS]} value={rel} onChange={e => setRel(e.target.value)} />
        </div>
        <div className="gap-l" />
        <Slab><MRow title="Call them first" sub={primary && before ? `Instead of ${before.name}` : 'Before anyone else'} end={<MSwitch label="Call them first" on={primary} onChange={setPrimary} />} /></Slab>
        <p className="small muted gap-t">In an SOS they get your live location and condition, by SMS and app alert. This demo sends nothing.</p>
      </div>
      <Foot><MButton block onClick={save}>Save contact</MButton>{old && CONTACTS.length > 1 && <MButton variant="quiet" red block onClick={() => setAsk(true)}>Remove</MButton>}</Foot>
      {ask && <ConfirmSheet title={`Remove ${old.name}?`} sub="They are no longer told when you send an SOS." confirmLabel="Remove" onClose={() => setAsk(false)} onConfirm={remove} />}
    </>
  );
}

// ── Edit the Medical ID ───────────────────────────────────────────────
const BLOODS = ['A+', 'A−', 'B+', 'B−', 'AB+', 'AB−', 'O+', 'O−'];

const MED_LISTS = { allergies: ['Allergies', 'an allergy', 'Penicillin'], conditions: ['Conditions', 'a condition', 'Asthma'] };

// A short list you can take from. The word Add opens a sheet
function MedList({ title, items, onChange, onAdd }) {
  const box = useRef(null);
  // the pressed cross goes with its row, so focus moves to the next cross, or to Add
  const remove = (a) => { onChange(items.filter(x => x !== a)); setTimeout(() => { const b = box.current && (box.current.querySelector('.row .key') || box.current.querySelector('.link')); if (b) b.focus({ preventScroll: true }); }, 0); };
  return (
    <div ref={box} role="group" aria-label={title}>
      <SectionLabel action="Add" onAction={onAdd}>{title}</SectionLabel>
      <Slab>{items.length ? items.map(a => <MRow key={a} title={a} end={<MIconBtn icon="x-lg" variant="flat" ariaLabel={`Remove ${a}`} onClick={() => remove(a)} />} />) : <MRow title="None recorded" />}</Slab>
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
        <MBanner tone="warn" title="Responders rely on this">Shared in every SOS and emergency access. Keep it exact.</MBanner>
        <SectionLabel>Blood group</SectionLabel>
        <Pills label="Blood group" options={BLOODS} value={f.blood} onChange={set('blood')} />
        {Object.keys(MED_LISTS).map(k => <MedList key={k} title={MED_LISTS[k][0]} items={f[k]} onChange={set(k)} onAdd={() => setAdding(k)} />)}
        <SectionLabel>Body</SectionLabel>
        <div className="two"><MField label="Height" value={f.height} onChange={e => set('height')(e.target.value)} /><MField label="Weight" value={f.weight} onChange={e => set('weight')(e.target.value)} /></div>
        <SectionLabel>Medicines</SectionLabel>
        <Slab><MRow icon="pill" title="Your medicines list" sub="Added automatically" onClick={() => nav.push('rx')} /></Slab>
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

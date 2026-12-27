// screens_sos2.jsx — SOS incident history + detail, add emergency contact,
// and the editable Medical ID.

const { useState, useRef } = React;

// ── Incident history ──────────────────────────────────────────────────
// Every row in this prototype is either a seeded illustrative example
// ("Simulated") or an entry written by the SOS state simulator
// ("Prototype attempt"). Both are labelled visibly and for assistive tech.
function IncTag({ sim }) {
  return <span className={`m-status ${sim ? 'amber' : 'blue'}`} style={{ fontSize: 12, padding: '2px 8px', letterSpacing: '.02em', flexShrink: 0 }}>{sim ? 'Simulated' : 'Prototype attempt'}</span>;
}
// A long outcome ("Cancelled — never acknowledged") would push the title out of its row: it goes below instead.
const longStatus = (inc) => inc.status.length > 14;
const IncStatus = ({ inc }) => <ResultChip state={window.DB.clinicalState(inc.status) || 'resolved'} style={longStatus(inc) ? { padding: 0, whiteSpace: 'normal' } : undefined}>{inc.status}</ResultChip>;
const incTagText = (inc) => (inc.sim ? 'Simulated' : 'Prototype attempt');

function runTestAlert() {
  const now = new Date();
  const t = now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  window.DB.INCIDENTS.unshift({
    id: 'inc-test-' + now.getTime(), sim: true, kind: 'Test alert', icon: 'broadcast-pin', tone: 'green',
    when: now.toLocaleDateString([], { weekday: 'short' }) + ' · ' + t, status: 'Simulated',
    responder: 'Simulation — nothing was notified',
    outcome: 'A simulated drill for the prototype. No contact, service or provider was notified and nothing was sent.',
    timeline: [[t, 'Test alert started in the prototype'], [t, 'No message, call or notification was sent']],
    shared: [],
  });
}

function ScreenIncidents({ nav }) {
  const { INCIDENTS } = window.DB;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Incident history" />
      <div className="scroll">
        <MBanner className="sos-warn" tone="warn" title="Prototype activity">Sample events only. No request, alert or record access occurred.</MBanner>
        <div className="spacer-12" />
        <MList>
          {INCIDENTS.map(inc => (
            <MRow key={inc.id} icon={inc.icon} iconTone={inc.tone} title={inc.kind}
              ariaLabel={`${incTagText(inc)} — ${inc.kind}, ${inc.when}, ${inc.responder}, ${inc.status}`}
              sub={<span style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: 3 }}><IncTag sim={inc.sim} /><span>{inc.when} · {inc.responder}</span>{longStatus(inc) && <IncStatus inc={inc} />}</span>}
              trailing={longStatus(inc) ? null : <IncStatus inc={inc} />} onClick={() => nav.push('incidentDetail', { id: inc.id })} />
          ))}
        </MList>
        <div className="spacer-16" />
        <MButton variant="secondary" block icon="broadcast-pin" onClick={() => { runTestAlert(); nav.toast('Simulated test alert logged — nothing was notified', 'broadcast-pin'); }}>Run a test alert</MButton>
        <p className="muted center" style={{ fontSize: 11.5, marginTop: 10 }}>Prototype simulation only — no contacts or services are notified.</p>
      </div>
    </React.Fragment>
  );
}

// ── One incident (timeline) ───────────────────────────────────────────
function ScreenIncidentDetail({ nav, params }) {
  const { INCIDENTS } = window.DB;
  const inc = INCIDENTS.find(i => i.id === params.id) || INCIDENTS[0];
  const toneCls = { red: 'tl-item', green: 'tl-item green', blue: 'tl-item blue' };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={inc.detailTitle || inc.kind} />
      <div className="scroll">
        <div className="card-soft" style={{ display: 'flex', gap: 13, alignItems: 'center', marginBottom: 12 }}>
          <span className={`ico tone-${inc.tone}`} style={{ width: 46, height: 46, borderRadius: 14, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 20, flexShrink: 0 }}><I name={inc.icon} /></span>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 7, flexWrap: 'wrap' }}>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{inc.when}</p>
              <IncTag sim={inc.sim} />
            </div>
            <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{inc.responder}</p>
            {longStatus(inc) && <div style={{ marginTop: 6 }}><IncStatus inc={inc} /></div>}
          </div>
          {!longStatus(inc) && <IncStatus inc={inc} />}
        </div>

        <MBanner className="sos-warn" tone="warn" title={inc.sim ? 'Simulated example · Prototype only' : 'Prototype attempt · Prototype only'}>
          {inc.sim
            ? 'Illustrative values — not a real emergency or health record.'
            : 'A prototype attempt — no service or contact was reached.'}
        </MBanner>
        <div className="spacer-12" />
        <MBanner tone="info" title={inc.sim ? 'Sample outcome' : 'Recorded outcome'}>{inc.outcome}</MBanner>

        <div className="spacer-16" />
        <SectionLabel>Timeline</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="timeline">
            {inc.timeline.map(([when, what], i) => (
              <div key={i} className={i === inc.timeline.length - 1 ? 'tl-item green' : 'tl-item'} style={i === inc.timeline.length - 1 ? { paddingBottom: 0 } : undefined}>
                <div className="when">{when}</div>
                <div className="what">{what}</div>
              </div>
            ))}
          </div>
        </div>

        <SectionLabel>Sample data scope</SectionLabel>
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginBottom: 8 }}>
          {inc.shared.map(s => <span key={s} className="hi-chip"><I name="check-circle-fill" style={{ color: 'var(--success-fg)' }} />{s}</span>)}
        </div>
        <p className="muted" style={{ fontSize: 11.5, margin: '0 2px 16px' }}>No data was actually shared.</p>

        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          <MButton variant="secondary" block icon="download" onClick={() => nav.toast('Prototype only — no report was generated or saved', 'download')}>Preview sample report</MButton>
          <MButton variant="secondary" block icon="chat-left-dots-fill" onClick={() => nav.push('supportChat', { topic: inc.kind })}>Report an issue</MButton>
        </div>
      </div>
    </React.Fragment>
  );
}

// ── Add emergency contact ─────────────────────────────────────────────
const RELATIONS = ['Spouse', 'Parent', 'Sibling', 'Child', 'Friend', 'Doctor', 'Neighbour'];
const REL_TONES = ['red', 'blue', 'green', 'purple', 'amber', 'teal'];

function ScreenAddContact({ nav }) {
  const [name, setName] = useState('');
  const [phone, setPhone] = useState('');
  const [rel, setRel] = useState('Spouse');
  const [primary, setPrimary] = useState(false);
  const valid = name.trim().length > 1 && phone.trim().length >= 8;
  const save = () => {
    const initials = name.trim().split(/\s+/).map(w => w[0]).join('').slice(0, 2).toUpperCase();
    const c = { name: name.trim(), rel, phone: phone.trim(), tone: REL_TONES[name.length % REL_TONES.length], initials, primary };
    if (primary) window.DB.CONTACTS.forEach(x => { x.primary = false; });
    window.DB.CONTACTS.push(c);
    nav.pop();
    nav.toast(`${name.trim().split(' ')[0]} added — we'll text them a heads-up`, 'person-plus-fill');
  };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Add contact" />
      <div className="scroll">
        <MBanner tone="info" title="What they'd receive">Your live location and condition, by SMS and app alert. This prototype sends nothing.</MBanner>
        <div className="spacer-16" />
        <div className="stack-12">
          <MField id="ac-name" label="Full name" placeholder="e.g. Aanya Patel" value={name} onChange={e => setName(e.target.value)} />
          <MField id="ac-phone" label="Phone number" placeholder="+91 XXXXX XXXXX" type="tel" inputMode="tel" value={phone} onChange={e => setPhone(e.target.value)} help="Include the country code — they'll get a one-time confirmation text" />
          <div className="m-field" role="group" aria-labelledby="ac-rel">
            <label id="ac-rel">Relationship</label>
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
              {RELATIONS.map(r => <MChip key={r} active={rel === r} onClick={() => setRel(r)}>{r}</MChip>)}
            </div>
          </div>
          <div className="method-card" style={{ cursor: 'default' }}>
            <span className="ico tone-red mc-ico"><I name="star-fill" /></span>
            <div style={{ flex: 1 }}><p className="mc-t">Primary contact</p><p className="mc-s">Called first, before anyone else</p></div>
            <MSwitch label="Primary contact" on={primary} onChange={setPrimary} />
          </div>
        </div>
        <div className="spacer-16" />
        <MButton variant="primary" block iconRight="check-lg" onClick={save} disabled={!valid}>Save contact</MButton>
      </div>
    </React.Fragment>
  );
}

// ── Edit Medical ID ───────────────────────────────────────────────────
const BLOODS = ['A+', 'A−', 'B+', 'B−', 'AB+', 'AB−', 'O+', 'O−'];

function ChipEditor({ items, onAdd, onRemove, placeholder, ariaLabel, tone = 'red' }) {
  const [draft, setDraft] = useState('');
  const add = () => { const v = draft.trim(); if (v && !items.includes(v)) onAdd(v); setDraft(''); };
  // the pressed cross disappears with its chip, so focus moves to the next cross, or to Add
  const box = useRef(null);
  const remove = (a) => { onRemove(a); setTimeout(() => { const b = box.current && box.current.querySelector('.chip-x, .m-btn'); b && b.focus({ preventScroll: true }); }, 0); };
  return (
    <div ref={box}>
      <div style={{ display: 'flex', gap: '14px 8px', flexWrap: 'wrap', marginBottom: items.length ? 14 : 0 }}>
        {items.map(a => (
          <span key={a} className={`m-status ${tone}`} style={{ fontSize: 12.5, padding: '6px 8px 6px 12px', gap: 7 }}>
            {a}
            <button className="chip-x" onClick={() => remove(a)} aria-label={`Remove ${a}`} style={{ fontSize: 14 }}><I name="x-circle-fill" aria-hidden="true" /></button>
          </span>
        ))}
      </div>
      <div style={{ display: 'flex', gap: 8 }}>
        <input className="sheet-input" value={draft} onChange={e => setDraft(e.target.value)} onKeyDown={e => e.key === 'Enter' && add()} placeholder={placeholder} aria-label={ariaLabel || placeholder}
          style={{ flex: 1, minWidth: 0, padding: '10px 14px' }} />
        <MButton variant="secondary" icon="plus-lg" ariaLabel="Add" onClick={add} />
      </div>
    </div>
  );
}

function ScreenEditMedical({ nav }) {
  const { USER } = window.DB;
  const [blood, setBlood] = useState(USER.blood);
  const [allergies, setAllergies] = useState([...USER.allergies]);
  const [conditions, setConditions] = useState([...USER.conditions]);
  const [height, setHeight] = useState(USER.height);
  const [weight, setWeight] = useState(USER.weight);
  const save = () => {
    Object.assign(window.DB.USER, { blood, allergies, conditions, height, weight });
    nav.pop();
    nav.toast('Medical ID updated everywhere', 'check-circle-fill');
  };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Edit Medical ID"
        trailing={<button className="m-btn ghost" onClick={save}>Save</button>} />
      <div className="scroll">
        <MBanner tone="warn" title="Responders rely on this">Shared automatically in every SOS and Break-the-Glass. Keep it exact.</MBanner>

        <div className="spacer-16" />
        <div role="group" aria-labelledby="mid-blood">
        <SectionLabel id="mid-blood">Blood type</SectionLabel>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 8, marginBottom: 16 }}>
          {BLOODS.map(b => (
            <button key={b} className={`m-chip ${blood === b ? 'active' : ''}`} onClick={() => setBlood(b)} style={{ justifyContent: 'center', padding: '10px 0', fontFamily: 'var(--font-display)', fontWeight: 800 }} aria-pressed={blood === b}>{b}</button>
          ))}
        </div>
        </div>

        <div role="group" aria-labelledby="mid-allergies">
        <SectionLabel id="mid-allergies">Allergies</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 16 }}>
          <ChipEditor items={allergies} tone="red" placeholder="Add an allergy (e.g. Penicillin)" ariaLabel="Add an allergy"
            onAdd={a => setAllergies(s => [...s, a])} onRemove={a => setAllergies(s => s.filter(x => x !== a))} />
        </div>
        </div>

        <div role="group" aria-labelledby="mid-conditions">
        <SectionLabel id="mid-conditions">Conditions</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 16 }}>
          <ChipEditor items={conditions} tone="amber" placeholder="Add a condition (e.g. Asthma)" ariaLabel="Add a condition"
            onAdd={c => setConditions(s => [...s, c])} onRemove={c => setConditions(s => s.filter(x => x !== c))} />
        </div>
        </div>

        <div role="group" aria-labelledby="mid-body">
        <SectionLabel id="mid-body">Body</SectionLabel>
        <div style={{ display: 'flex', gap: 10, marginBottom: 16 }}>
          <div style={{ flex: 1 }}><MField id="mid-height" label="Height" value={height} onChange={e => setHeight(e.target.value)} /></div>
          <div style={{ flex: 1 }}><MField id="mid-weight" label="Weight" value={weight} onChange={e => setWeight(e.target.value)} /></div>
        </div>
        </div>

        <SectionLabel>Medications</SectionLabel>
        <MList style={{ marginBottom: 16 }}>
          <MRow leading={<Obj src="assets/obj/capsule.webp" size={38} />} title="Managed in Medications" sub="Current meds sync to your Medical ID automatically" onClick={() => nav.push('rx')} />
        </MList>

        <MButton variant="primary" block iconRight="check-lg" onClick={save}>Save Medical ID</MButton>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenIncidents, ScreenIncidentDetail, ScreenAddContact, ScreenEditMedical });

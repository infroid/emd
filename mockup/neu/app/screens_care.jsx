// screens_care.jsx: help, support chat, what others share with you, the emergency consent you gave, and insurance claims.

const { useState, useEffect, useRef } = React;

// sample texts join facts with dots and dashes, on screen a comma does it
const plain = (s) => s.replace(/ [·—] /g, ', ');

// ── Help ──────────────────────────────────────────────────────────────
const Answers = ({ qs }) => qs.map(([q, a]) => <MDisclosure key={q} label={q}>{plain(a)}</MDisclosure>);

function ScreenHelpCenter({ nav }) {
  const { FAQS } = window.DB;
  const [topic, setTopic] = useState(null), [q, setQ] = useState(''), query = q.trim().toLowerCase();
  const hits = FAQS.map(g => ({ ...g, qs: g.qs.filter(qa => qa.join(' ').toLowerCase().includes(query)) })).filter(g => g.qs.length);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Help" />
      <div className="scroll">
        <MSearch placeholder="Search questions" value={q} onChange={e => setQ(e.target.value)} />
        <div className="gap-l" />
        {query ? (hits.length ? <div className="stack l">
          {hits.map(g => g.note && <MBanner key={g.group} tone="warn">{plain(g.note)}</MBanner>)}
          <Slab>{hits.map(g => <Answers key={g.group} qs={g.qs} />)}</Slab>
        </div> : <StateEmpty icon="search" title="No answer found" actionLabel="Clear search" onAction={() => setQ('')}>Try another word, or chat with us.</StateEmpty>) : <>
          <Slab>{FAQS.map(g => <MRow key={g.group} icon={g.icon} title={g.group.replace(' & ', ' and ')} sub={g.note && 'In an emergency, call 112'} onClick={() => setTopic(g)} />)}</Slab>
          <SectionLabel>Other ways to reach us</SectionLabel>
          <Slab>
            <MRow icon="telephone" title="Ask for a call" sub="On the number in your account" chev={false} onClick={() => (window.NetSim.offline ? nav.toast('You are offline. No call was asked for', 'cloud-slash') : nav.toast('We will call you shortly', 'telephone'))} />
            <MRow icon="link-45deg" title="ABDM helpline, 14477" sub="Free, for ABHA and KYC problems" chev={false} onClick={() => nav.toast('Calling the ABDM helpline, 14477', 'telephone')} />
            <MRow icon="chat-left-text" title="Grievance Officer" sub="Answers within 15 days" onClick={() => nav.push('grievance')} />
          </Slab>
        </>}
      </div>
      <Foot><MButton block onClick={() => nav.push('supportChat')}>Chat with us</MButton></Foot>
      {topic && (
        <BottomSheet title={topic.group.replace(' & ', ' and ')} sub={topic.note && plain(topic.note)} onClose={() => setTopic(null)} foot={<MButton variant="secondary" block onClick={() => setTopic(null)}>Close</MButton>}>
          <Answers qs={topic.qs} />
        </BottomSheet>
      )}
    </>
  );
}

// ── Support chat ──────────────────────────────────────────────────────
const CANNED = {
  'SOS and emergencies': 'If you need help right now, call 112. Holding SOS for 3 seconds starts a request, and help is not confirmed until a service acknowledges it. A test alert, in SOS under Past requests, never sends an ambulance. What is going on?',
  'Records and ABHA': 'Your clinical records live in ABHA and come over ABDM with your consent. To fetch new ones, open Records, then From ABHA, and refresh. What are you trying to find?',
  'Visits and payments': 'Refunds take 3 to 5 days after you cancel. You can move a visit for free until 2 hours before it. Which visit is this about?',
  'Something else': 'No problem. Tell me what is going on and I will find the right person.',
};

function ScreenSupportChat({ nav, params }) {
  const topic = params && params.topic;
  const [msgs, setMsgs] = useState(() => [{ t: `Hi ${window.DB.USER.first}. ${topic ? `Is this about “${topic}”? How can I help?` : 'How can I help today?'}` }]);
  const [chips, setChips] = useState(!topic), [draft, setDraft] = useState('');
  const scRef = useRef(null), box = useRef(null);
  useEffect(() => { if (scRef.current) scRef.current.scrollTop = scRef.current.scrollHeight; }, [msgs]);
  const say = (t, reply, wait) => {
    setMsgs(m => [...m, { me: true, t }]);
    setTimeout(() => setMsgs(m => [...m, { t: reply }]), wait);
  };
  const pick = (k, byKey) => {
    setChips(false);
    if (byKey && box.current) box.current.focus();   // the choices are gone, so a keyboard user carries on in the text box
    say(k, CANNED[k], 700);
  };
  const send = () => {
    if (!draft.trim()) return;
    if (window.NetSim.offline) { nav.toast('You are offline. Nothing was sent', 'cloud-slash'); return; }
    say(draft.trim(), 'Got it. I have passed this to the care team. You will hear back here within a few minutes. Anything else?', 900);
    setDraft('');
    if (box.current) box.current.focus();
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="EMD Care" sub="Online" trailing={<MIconBtn icon="question-circle" ariaLabel="Help" onClick={() => nav.push('helpCenter')} />} />
      <div className="scroll" ref={scRef}>
        <div className="talk" role="log" aria-label="Chat with EMD Care">{msgs.map((m, i) => <div key={i} className={`bubble ${m.me ? 'me' : ''}`}>{m.t}</div>)}</div>
        {chips && <><div className="gap-l" /><div className="pills" role="group" aria-label="Topics">{Object.keys(CANNED).map(k => <button key={k} type="button" className="pill" onClick={e => pick(k, e.detail === 0)}>{k}</button>)}</div></>}
      </div>
      <div className="talk-bar">
        <MIconBtn icon="paperclip" ariaLabel="Attach a file" onClick={() => nav.toast('Attach a screenshot or report', 'paperclip')} />
        <MField ariaLabel="Your message" placeholder="Your message" innerRef={box} value={draft} onChange={e => setDraft(e.target.value)} onKeyDown={e => e.key === 'Enter' && send()} />
        <MIconBtn icon="send" variant="solid" ariaLabel="Send" disabled={!draft.trim()} onClick={send} />
      </div>
    </>
  );
}

// ── Shared access ─────────────────────────────────────────────────────
// Two different models, never collapsed into one:
//   1. A direct product-level share: another adult (Aanya) shared a read-only
//      copy of her records with Aarav. Opens as a nested, scoped view.
//   2. An emergency nominee role: Aarav is named as nominee, which lets him
//      authorise a VERIFIED CARE PROVIDER when the patient cannot consent. The
//      provider is the data recipient, not Aarav: no record access for him.
// Aarav is always the app-wide patient; nothing here switches that.

// Single absolute source for every consent clock, fixed when the demo starts: the countdown never restarts on
// open. It is not stored, because the demo's clock and all its other data start afresh with each load too.
const SA_ENDS = new Date(window.DB.now().getTime() + (42 * 60 + 18) * 60000), saConsentEnds = () => SA_ENDS;
const saStamp = (d) => fmtStamp(d);
// HH:MM:SS remaining from one absolute expiry, or null once it has expired.
// `now` is passed in so every surface formats the same tick.
const saLeft = (d, now) => {
  const ms = Math.max(0, d - (now || window.DB.now().getTime()));
  if (ms <= 0) return null;
  const s = Math.floor(ms / 1000);
  const h = Math.floor(s / 3600), m = Math.ceil(s / 60);
  return h ? `${h} ${h === 1 ? 'hour' : 'hours'}` : `${m} ${m === 1 ? 'minute' : 'minutes'}`;
};
// One second-resolution clock per mounted view. Ticks while mounted, re-reads
// window.DB.now().getTime() on resume/visibility so backgrounding can't stall it, and clears
// its interval on unmount (no duplicate timers).
function useSaTick() {
  const [now, setNow] = useState(() => window.DB.now().getTime());
  useEffect(() => {
    const sync = () => setNow(window.DB.now().getTime());
    const t = setInterval(sync, 1000);
    document.addEventListener('visibilitychange', sync);
    window.addEventListener('focus', sync);
    return () => { clearInterval(t); document.removeEventListener('visibilitychange', sync); window.removeEventListener('focus', sync); };
  }, []);
  return now;
}

const SA = {
  // 1: direct share
  share: {
    name: 'Aanya Patel', first: 'Aanya', initials: 'AP',
    scope: 'Health records and medication list',
    endsAt: new Date('2026-08-31T23:59:00+05:30'),
    since: '12 Jun 2026',
    records: [
      ['Lipid profile', 'Maple Diagnostics, 12 Jun 2026'],
      ['Dental X-ray (OPG)', 'Smile Dental Care, 2 Jun 2026'],
      ['Complete blood count', 'Maple Diagnostics, 28 Mar 2026'],
      ['Discharge summary', 'Hilltop Hospital, 14 Jan 2026'],
    ],
    meds: [
      ['Cetirizine 10 mg', 'As needed, evening'],
      ['Vitamin D3 60,000 IU', 'Once weekly, Sunday'],
    ],
  },
  // 2: nominee roles
  nominee: { name: 'Raj Patel', first: 'Raj', initials: 'RP', status: 'No active request' },
  consent: {
    patient: 'Meera Patel', first: 'Meera', initials: 'MP',
    recipient: 'Maple Hospital, verified',
    requester: 'Dr. Neha Sharma',
    purpose: 'Emergency care',
    scope: 'Allergies, current medications, conditions and emergency summary',
    range: '1 Jan 2024 to 1 Jun 2026',
    get activated() { return new Date(+saConsentEnds() - 43 * 3600000); },   // given for 43 hours, counted back from the one stored end
    audit: '3 times, logged by the hospital',
  },
};

// Her records. The header says whose they are, how far they go and until when, and it never scrolls away
function ScreenFamilyMember({ nav }) {
  const s = SA.share;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Shared with you" />
      <div className="scroll">
        <Who initials={s.initials} name={s.name} sub={`View only, until ${saStamp(s.endsAt).split(',')[0]}`} />
        <div className="gap-l" />
        <Slab><KV rows={[['Shared by', `${s.first} herself`], ['Includes', s.scope], ['Started', s.since], ['Ends', saStamp(s.endsAt)]]} /></Slab>
        <p className="small muted gap-t">{s.first} can end this any time. You can look, but not change anything.</p>
      </div>
      <Foot>
        <MButton block onClick={() => nav.push('sharedRecords')}>View {s.first}’s records</MButton>
        <MButton variant="quiet" block onClick={() => nav.tab('profile')}>Back to my profile</MButton>
      </Foot>
    </>
  );
}

// Strictly the shared scope, no actions on any row
function ScreenSharedRecords({ nav }) {
  const s = SA.share, rows = (list) => <Slab>{list.map(([t, sub]) => <MRow key={t} title={t} sub={sub} />)}</Slab>;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={`${s.first}’s records`} sub={`View only, until ${saStamp(s.endsAt).split(',')[0]}`} />
      <div className="scroll">
        <SectionLabel>Health records</SectionLabel>
        {rows(s.records)}
        <SectionLabel>Medicines</SectionLabel>
        {rows(s.meds)}
        <p className="small muted gap-t">This is a copy from {s.first}. It holds only her {s.scope.toLowerCase()}.</p>
      </div>
      <Foot><MButton variant="secondary" block onClick={() => nav.tab('profile')}>Back to my profile</MButton></Foot>
    </>
  );
}

// The consent Aarav gave for Meera, never her records. He is the consent giver, the hospital receives
function ScreenEmergencyAuth({ nav }) {
  const now = useSaTick(), c = SA.consent, ends = saConsentEnds(), left = saLeft(ends, now);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Emergency consent" />
      <div className="scroll">
        <div className="stack num">
          {left ? <Big label={`Active for ${c.patient}`} tone="bad" value={left.split(' ')[0]} unit={`${left.split(' ')[1]} left`} /> : <h2 className="say">Emergency consent has ended</h2>}
          {left && <Track value={ends - now} max={ends - c.activated} label={`${left} left`} />}
          <p className="small muted">{left ? 'Ends' : 'Ended'} {saStamp(ends)}</p>
        </div>
        <div className="gap-l" />
        <MBanner tone={left ? 'warn' : 'info'} title={left ? 'The hospital gets the data, not you' : 'Only the hospital had access'}>
          {left ? `You approved it as ${c.first}’s nominee. You get no access to her records, and it ends automatically.` : `${c.first}’s records were never open to you, and they stay closed.`}
        </MBanner>
        <SectionLabel>Who is involved</SectionLabel>
        <Slab><KV rows={[['Patient', c.patient], ['Approved by', 'You, as nominee'], ['Goes to', c.recipient], ['Asked by', c.requester]]} /></Slab>
        <SectionLabel>What you approved</SectionLabel>
        <Slab>
          <MRow title={c.scope} sub={`Dated ${c.range}`} />
          <KV rows={[['For', c.purpose], ['Started', saStamp(c.activated)], ['Opened', c.audit]]} />
        </Slab>
      </div>
    </>
  );
}

// ── Insurance claims ──────────────────────────────────────────────────
const claimNeedsYou = (c) => c.tone === 'red';
const claimName = (c) => { const w = c.title.split(' — ').pop(); return w[0].toUpperCase() + w.slice(1); };

function ClaimSheet({ c, nav, onClose }) {
  const mine = claimNeedsYou(c), last = c.steps.length - 1;
  return (
    <BottomSheet title={claimName(c)} sub={`${c.org}, ${c.amount}`} onClose={onClose}
      foot={mine ? <MButton block onClick={() => { onClose(); nav.push('upload'); }}>Upload the document</MButton> : <MButton variant="secondary" block onClick={onClose}>Close</MButton>}>
      <Line items={c.steps.map(([t, s], i) => ({ t: plain(t), s, state: i < last || c.tone === 'green' ? 'done' : 'on' }))} />
      <div className="gap-s" />
      <MDisclosure label="Claim details"><KV rows={[['Number', c.ref], ['Type', c.title.split(' — ')[0]], ['Date', c.date], ['Sent through', 'NHCX, the national claims exchange']]} /></MDisclosure>
    </BottomSheet>
  );
}

function ScreenClaims({ nav }) {
  const { CLAIMS } = window.DB, [open, setOpen] = useState(null), [start, setStart] = useState(false);
  const mine = CLAIMS.filter(claimNeedsYou), total = CLAIMS.reduce((a, c) => a + (parseInt(c.amount.replace(/[^\d]/g, ''), 10) || 0), 0);
  const begin = (go) => () => { setStart(false); go(); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Claims" trailing={mine.length > 0 && <MIconBtn icon="plus-lg" ariaLabel="Start a claim" onClick={() => setStart(true)} />} />
      <div className="scroll">
        <h2 className="say">{mine.length ? `${mine.length} ${mine.length === 1 ? 'claim needs' : 'claims need'} you` : 'Nothing needed from you'}</h2>
        <p className="muted">₹{total.toLocaleString('en-IN')} claimed this year</p>
        <div className="gap-l" />
        <Slab>{[...mine, ...CLAIMS.filter(c => !claimNeedsYou(c))].map(c => <MRow key={c.id} title={claimName(c)} sub={c.status} tone={claimNeedsYou(c) ? 'bad' : ''} value={c.amount} onClick={() => setOpen(c)} />)}</Slab>
      </div>
      <Foot>{mine.length ? <MButton block onClick={() => setOpen(mine[0])}>See what is missing</MButton> : <MButton block onClick={() => setStart(true)}>Start a claim</MButton>}</Foot>
      {open && <ClaimSheet c={open} nav={nav} onClose={() => setOpen(null)} />}
      {start && (
        <BottomSheet title="Have you paid already?" sub="We fill in what your records hold" onClose={() => setStart(false)}>
          <MRow icon="hospital" title="No, ask for cashless" sub="Approval before a planned stay at a network hospital" onClick={begin(() => (window.NetSim.offline ? nav.toast('You are offline. Nothing was sent', 'cloud-slash') : nav.toast('Approval request started with Sample Health', 'send')))} />
          <MRow icon="receipt" title="Yes, pay me back" sub="Upload the bills you paid" onClick={begin(() => nav.push('upload'))} />
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ScreenHelpCenter, ScreenSupportChat, ScreenFamilyMember, ScreenSharedRecords, ScreenEmergencyAuth, ScreenClaims, SA, saConsentEnds, saStamp, saLeft, useSaTick });

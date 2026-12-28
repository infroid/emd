// screens_care.jsx: help, support chat, what others share with you, the emergency consent you gave, and insurance claims.

const { useState, useEffect, useRef } = React;

// sample texts join facts with dots and dashes, on screen a comma does it
const plain = (s) => s.replace(/ [·—] /g, ', ');

// ── Help ──────────────────────────────────────────────────────────────
const Answers = ({ qs }) => qs.map(([q, a]) => <MDisclosure key={q} label={q}>{plain(a)}</MDisclosure>);
const topicName = (g) => g.group.replace(' & ', ' and ');
const HELP_KEYS = [['ambulance', 'Emergencies'], ['records', 'Records'], ['stethoscope', 'Consults'], ['shield', 'Account']];   // object and short name, in the order of FAQS

function ScreenHelpCenter({ nav }) {
  const { FAQS } = window.DB;
  const [topic, setTopic] = useState(null), [q, setQ] = useState(''), query = q.trim().toLowerCase();
  const hits = FAQS.map(g => ({ ...g, qs: g.qs.filter(qa => qa.join(' ').toLowerCase().includes(query)) })).filter(g => g.qs.length);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Help" />
      <div className="scroll">
        <MSearch placeholder="Search questions" value={q} onChange={e => setQ(e.target.value)} />
        <div className="gap" />
        {query ? (hits.length ? <div className="stack l">
          {hits.map(g => g.note && <MBanner key={g.group} tone="warn">{plain(g.note)}</MBanner>)}
          <Slab>{hits.map(g => <Answers key={g.group} qs={g.qs} />)}</Slab>
        </div> : <StateEmpty icon="search" title="No answer found" actionLabel="Clear search" onAction={() => setQ('')}>Try another word, or chat with us.</StateEmpty>) : <>
          <p className="center">In an emergency, call <span className="bad strong">112</span></p>
          <div className="gap" />
          <Keys big cols={2} items={FAQS.map((g, i) => ({ obj: (HELP_KEYS[i] || ['info'])[0], label: (HELP_KEYS[i] || [0, topicName(g)])[1], aria: topicName(g), onClick: () => setTopic(g) }))} />
          <SectionLabel>Reach us</SectionLabel>
          <Keys cols={3} items={[
            { obj: 'phone', label: 'Ask for a call', aria: 'Ask for a call, on the number in your account', onClick: () => (window.NetSim.offline ? nav.toast('You are offline. No call was asked for', 'cloud-slash') : nav.toast('Demo only. This would ask for a call', 'telephone')) },
            { obj: 'headset', label: 'ABDM helpline', s: '14477, free', aria: 'ABDM helpline, 14477, free, for ABHA and KYC problems', onClick: () => nav.toast('Demo only. This would call 14477', 'telephone') },
            { obj: 'letter', label: 'Make a complaint', aria: 'Make a complaint to the Grievance Officer, answer within 15 days', onClick: () => nav.push('grievance') },
          ]} />
        </>}
      </div>
      <Foot><MButton block onClick={() => nav.push('supportChat')}>Chat with us</MButton></Foot>
      {topic && (
        <BottomSheet title={topicName(topic)} sub={topic.note && plain(topic.note)} onClose={() => setTopic(null)} foot={<MButton variant="secondary" block onClick={() => setTopic(null)}>Close</MButton>}>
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
  const topic = params && params.topic, complaint = topic === 'Complaint';
  const [msgs, setMsgs] = useState(() => [{ t: `Hi ${window.DB.USER.first}. ${complaint ? 'Write your complaint here. It goes to the Grievance Officer.' : topic ? `Is this about “${topic}”? How can I help?` : 'How can I help today?'}` }]);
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
    say(draft.trim(), complaint ? 'Got it. The Grievance Officer confirms it within 24 hours and answers within 15 days.' : 'Got it. I have passed this to the care team. You will hear back here within a few minutes. Anything else?', 900);
    setDraft('');
    if (box.current) box.current.focus();
  };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="EMD Care" sub="Online" trailing={<MIconBtn icon="question-circle" ariaLabel="Help" onClick={() => nav.push('helpCenter')} />} />
      <div className="scroll" ref={scRef}>
        <div className="who"><Avatar large pic="headset" /></div>
        <div className="gap" />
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
const saStamp = (d) => fmtStamp(d), saDay = (d) => saStamp(d).split(',')[0].replace(/ \d{4}$/, '');   // "31 Aug"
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
    since: '12 Jun 2026', from: new Date('2026-06-12T00:00:00+05:30'),
    records: [   // object, name, place, date
      ['lab', 'Lipid profile', 'Maple Diagnostics', '12 Jun 2026'],
      ['xray', 'Dental X-ray', 'Smile Dental Care, OPG', '2 Jun 2026'],
      ['lab', 'Complete blood count', 'Maple Diagnostics', '28 Mar 2026'],
      ['bed', 'Discharge summary', 'Hilltop Hospital', '14 Jan 2026'],
    ],
    meds: [
      ['tablet', 'Cetirizine 10 mg', 'As needed, evening'],
      ['capsule', 'Vitamin D3 60,000 IU', 'Once weekly, Sunday'],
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

// What she shares and for how long, before you open it
function ScreenFamilyMember({ nav }) {
  const s = SA.share, now = useSaTick(), days = Math.max(0, Math.floor((s.endsAt - now) / 864e5));
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Shared with you" />
      <div className="scroll">
        <Way at={1} ride="records" from={{ name: s.name, t: s.name }} to={{ name: 'You', t: 'You' }} label={`${s.name} shares her records with you herself, to look at only`} />
        <div className="gap" />
        <h2 className="say center">View only</h2>
        <p className="muted center">{s.first} can end this any time</p>
        <div className="gap-l" />
        <Rings items={[
          { n: days, u: days === 1 ? 'day' : 'days', label: `Until ${saDay(s.endsAt)}`, value: s.endsAt - now, max: s.endsAt - s.from, aria: `${days} days left. Ends ${saStamp(s.endsAt)}` },
          { obj: 'records', label: 'Health records' }, { obj: 'pillbottle', label: 'Medication list' },
        ]} />
        <div className="gap-l" />
        <MDisclosure><KV rows={[['Shared by', `${s.first} herself`], ['Includes', s.scope], ['Started', s.since], ['Ends', saStamp(s.endsAt)]]} /></MDisclosure>
      </div>
      <Foot>
        <MButton block onClick={() => nav.push('sharedRecords')}>View {s.first}’s records</MButton>
        <MButton variant="quiet" block onClick={() => nav.tab('profile')}>Back to your profile</MButton>
      </Foot>
    </>
  );
}

// Strictly the shared scope, no actions on any row. The header says whose they are, how far they go and until when, and it never scrolls away
function ScreenSharedRecords({ nav }) {
  const s = SA.share;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={`${s.first}’s records`} sub={`A copy, view only, until ${saDay(s.endsAt)}`} trailing={<Avatar name={s.name}>{s.initials}</Avatar>} />
      <div className="scroll">
        <Slab label="Health records">{s.records.map(([pic, t, , day]) => <MRow key={t} pic={pic} title={t} end={<><span className="sr">{day}</span><Leaf {...window.DB.leafOf(day)} /></>} />)}</Slab>
        <SectionLabel>Medicines</SectionLabel>
        <Slab>{s.meds.map(([pic, t, sub]) => <MRow key={t} pic={pic} title={t} sub={sub} />)}</Slab>
        <div className="gap" />
        <MDisclosure><p>A copy from {s.first}. It holds only her {s.scope.toLowerCase()}.</p><KV rows={s.records.map(([, t, place, day]) => [t, `${place}, ${day}`])} /></MDisclosure>
      </div>
      <Foot><MButton variant="secondary" block onClick={() => nav.tab('profile')}>Back to your profile</MButton></Foot>
    </>
  );
}

// The consent Aarav gave for Meera, never her records. He is the consent giver, the hospital receives
function ScreenEmergencyAuth({ nav }) {
  const now = useSaTick(), c = SA.consent, ends = saConsentEnds(), left = saLeft(ends, now), [n, unit] = (left || '').split(' '), place = c.recipient.split(',')[0];
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Emergency consent" />
      <div className="scroll">
        {left ? <>
          <Dial size={190} tone="late" value={ends - now} max={ends - c.activated} label={`${left} left`}><span className="n">{n}</span><span className="s bad">{unit} left</span></Dial>
          <p className="small muted center gap-t">Ends by itself {saStamp(ends)}</p>
          <div className="gap" />
          <Way at={1} ride="records" from={{ name: c.patient, t: c.patient }} to={{ name: place, t: place }} label={`${c.patient}’s records go to ${place}, not to you`} />
          <div className="gap" />
          <h2 className="say center">The hospital sees them, not you</h2>
          <p className="muted center">You approved it as {c.first}’s nominee</p>
        </> : <Moment obj="lock" title="Emergency consent has ended"><p>Ended {saStamp(ends)}</p><p>Only the hospital had access. {c.first}’s records were never open to you.</p></Moment>}
        <div className="gap-l" />
        <Signs items={[{ obj: 'shield', t: 'Verified hospital' }, { obj: 'ambulance', t: c.purpose }, { obj: 'seen', t: `Opened ${c.audit.split(',')[0]}` }]} />
        <div className="gap" />
        <MDisclosure label="What you approved"><KV rows={[['Patient', c.patient], ['Approved by', 'You, as nominee'], ['Goes to', c.recipient], ['Asked by', c.requester], ['For', c.purpose], ['Includes', c.scope], ['Records from', c.range], ['Started', saStamp(c.activated)], ['Opened', c.audit]]} /></MDisclosure>
      </div>
    </>
  );
}

// ── Insurance claims ──────────────────────────────────────────────────
const claimNeedsYou = (c) => c.tone === 'red';
const claimName = (c) => { const w = c.title.split(' — ').pop(); return w[0].toUpperCase() + w.slice(1); };

const claimDone = (c) => (c.tone === 'green' ? c.steps.length : c.steps.length - 1);   // the last step is the open one, until the money is there
const claimPic = (c) => (/consult/i.test(c.title) ? 'stethoscope' : window.DB.faceOf(c.org) || 'hospital');
const STEP_ICONS = [[/asked/i, 'question-lg'], [/upload/i, 'upload'], [/payout|settled/i, 'cash-coin'], [/verified|approved/i, 'check-lg'], [/./, 'send']];

const claimUpload = (nav, c) => nav.push('upload', { claim: `${c.amount} ${claimName(c).toLowerCase()}` });
const claimAsks = (c) => plain(c.steps[c.steps.length - (claimNeedsYou(c) ? 2 : 1)][0]);   // what the insurer asked for, or where it stands

function ClaimSheet({ c, nav, onClose }) {
  const mine = claimNeedsYou(c), done = claimDone(c), state = (i) => (i < done ? 'done' : 'on');
  return (
    <BottomSheet title={claimName(c)} sub={`${c.org}, ${c.amount}`} onClose={onClose}
      foot={mine ? <MButton block onClick={() => { onClose(); claimUpload(nav, c); }}>Upload the prescription</MButton> : <MButton variant="secondary" block onClick={onClose}>Close</MButton>}>
      <Path label="Where it stands" items={c.steps.map(([t, s], i) => ({ icon: STEP_ICONS.find(([re]) => re.test(t))[1], t: plain(t), s, state: state(i) }))} />
      <div className="gap" />
      <p className={`center strong ${mine ? 'warn' : ''}`}>{claimAsks(c)}</p>
      <div className="gap-s" />
      <MDisclosure label="Steps and details"><Line items={c.steps.map(([t, s], i) => ({ t: plain(t), s, state: state(i) }))} /><div className="gap" /><KV rows={[['Number', c.ref], ['Type', c.title.split(' — ')[0]], ['Date', c.date], ['Sent through', 'NHCX, the national claims exchange']]} /></MDisclosure>
    </BottomSheet>
  );
}

function ScreenClaims({ nav }) {
  const { CLAIMS } = window.DB, [open, setOpen] = useState(null), [start, setStart] = useState(false);
  const mine = CLAIMS.filter(claimNeedsYou), hero = mine[0], rest = [...mine.slice(1), ...CLAIMS.filter(c => !claimNeedsYou(c))], total = CLAIMS.reduce((a, c) => a + (parseInt(c.amount.replace(/[^\d]/g, ''), 10) || 0), 0);
  const begin = (go) => () => { setStart(false); go(); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Claims" sub={`₹${total.toLocaleString('en-IN')} this year`} trailing={mine.length > 0 && <MIconBtn icon="plus-lg" ariaLabel="Start a claim" onClick={() => setStart(true)} />} />
      <div className="scroll">
        {hero ? <Dial size={220} parts={hero.steps.map((_, i) => (i < claimDone(hero) ? 'done' : 'watch'))} onClick={() => setOpen(hero)} label={`${claimName(hero)}, ${hero.amount}, ${hero.org}. ${hero.status}`}>
          <Obj name={claimPic(hero)} size={56} /><span className="t">{claimName(hero)}</span><span className="s">{hero.amount}</span>
        </Dial> : <Moment small obj="receipt" title="Nothing needed from you" />}
        {hero && <p className="center strong gap-t">{claimAsks(hero)}</p>}
        <div className="gap-l" />
        <Slab>{rest.map(c => <MRow key={c.id} lead={<Dial mini size={60} value={claimDone(c)} max={c.steps.length} tone={claimNeedsYou(c) ? 'watch' : 'done'}><Obj name={claimPic(c)} /></Dial>} title={claimName(c)} sub={`${c.amount}, ${c.status.toLowerCase()}`} tone={claimNeedsYou(c) ? 'warn' : ''} ariaLabel={`${claimName(c)}, ${c.amount}. ${c.status}`} onClick={() => setOpen(c)} />)}</Slab>
      </div>
      <Foot>{mine.length ? <MButton block onClick={() => claimUpload(nav, hero)}>Upload the prescription</MButton> : <MButton block onClick={() => setStart(true)}>Start a claim</MButton>}</Foot>
      {open && <ClaimSheet c={open} nav={nav} onClose={() => setOpen(null)} />}
      {start && (
        <BottomSheet title="Have you paid already?" sub="We fill in what your records hold" onClose={() => setStart(false)}>
          <MRow pic="hospital" title="No, ask for cashless" sub="Before a planned stay, network hospitals" onClick={begin(() => (window.NetSim.offline ? nav.toast('You are offline. Nothing was sent', 'cloud-slash') : nav.toast('Approval request started with Sample Health', 'send')))} />
          <MRow pic="receipt" title="Yes, pay me back" sub="Upload the bills you paid" onClick={begin(() => nav.push('upload'))} />
        </BottomSheet>
      )}
    </>
  );
}

Object.assign(window, { ScreenHelpCenter, ScreenSupportChat, ScreenFamilyMember, ScreenSharedRecords, ScreenEmergencyAuth, ScreenClaims, SA, saConsentEnds, saStamp, saDay, saLeft, useSaTick });

// screens_slice1.jsx — first-slice (solo clinic) screens: provider console (dx*), WhatsApp journeys (wa*),
// patient-app additions (px*). All data is fictional sample data. See docs/prd/first-slice-solo-clinic.md.

// ── Provider tab bar ─────────────────────────────────────────
function DxTabBar({ active, nav }) {
  const tabs = [
    { key: 'today',    icon: 'calendar2-check-fill', label: 'Today',    go: 'dxToday' },
    { key: 'patients', icon: 'people-fill',          label: 'Patients', go: 'dxToday' },
    { key: 'inbox',    icon: 'chat-left-heart-fill', label: 'Follow-ups', go: 'dxInbox', badge: 2 },
    { key: 'desk',     icon: 'wallet2',              label: 'Desk',     go: 'dxToday' },
    { key: 'me',       icon: 'person-badge-fill',    label: 'Me',       go: 'dxToday' },
  ];
  return (
    <div className="tabbar">
      {tabs.map(t => (
        <button key={t.key} className={`tab ${active === t.key ? 'active' : ''}`} onClick={() => nav.reset(t.go)}>
          <I name={t.icon} /><span>{t.label}</span>
          {t.badge && <span className="tab-badge">{t.badge}</span>}
        </button>
      ))}
    </div>
  );
}

// ── D1 · Today queue ─────────────────────────────────────────
function ScreenDxToday({ nav }) {
  const q = [
    { t: '10:30', n: 'Sunita Deshmukh', s: '52 F · Diabetes', tone: 'purple', i: 'SD', st: ['Now', 'blue'], src: 'WhatsApp', go: true },
    { t: '10:45', n: 'Arjun Mehta', s: '34 M · Fever', tone: 'amber', i: 'AM', st: ['Waiting', 'amber'], src: 'WhatsApp' },
    { t: '11:00', n: 'Kavya Rao', s: '8 F · Cough', tone: 'green', i: 'KR', st: ['Paid ₹400', 'green'], src: 'App' },
    { t: '11:15', n: 'Walk-in', s: 'New patient', tone: 'gray', i: '+', st: ['Due', 'gray'] },
    { t: '11:30', n: 'Rohit Joshi', s: '61 M · BP', tone: 'blue', i: 'RJ', st: ['Booked', 'gray'], src: 'WhatsApp' },
  ];
  return (
    <React.Fragment>
      <MLargeHead greeting="Tue 24 Dec · Nair Family Clinic" title="Dr. Nair" trailing={<MIconBtn icon="bell" ariaLabel="Notifications" />} />
      <div className="scroll" style={{ padding: '4px 16px 0' }}>
        <div style={{ display: 'flex', gap: 8, marginBottom: 12 }}>
          {[['6', 'Seen', 'var(--fg-1)'], ['3', 'Waiting', 'var(--fg-1)'], ['2', 'Need you', 'var(--accent)']].map(x => (
            <div key={x[1]} className="card-soft" style={{ flex: 1, textAlign: 'center', padding: '10px 4px' }}>
              <div className="metric-hero" style={{ fontSize: 24, color: x[2] }}>{x[0]}</div>
              <p className="muted" style={{ fontSize: 10.5, margin: '2px 0 0', textTransform: 'uppercase', letterSpacing: '.05em' }}>{x[1]}</p>
            </div>
          ))}
        </div>
        <MBanner tone="warn" title="2 follow-up replies need you">Fever with vomiting (day 3) and a missed-dose dizziness report.</MBanner>
        <div style={{ height: 6 }} />
        <button className="m-btn secondary block" style={{ marginBottom: 12 }} onClick={() => nav.push('dxInbox')}><I name="chat-left-heart-fill" /> Open follow-ups</button>
        <SectionLabel action="Add walk-in">Queue</SectionLabel>
        <MList>
          {q.map(x => (
            <button key={x.n + x.t} className="m-list-row" onClick={() => x.go && nav.push('dxConsult')}>
              <span className="q-time">{x.t}</span>
              <Avatar tone={x.tone} size={36} radius={11}>{x.i}</Avatar>
              <div className="meta">
                <p className="t">{x.n}</p>
                <p className="s">{x.s}{x.src && <React.Fragment> · <I name={x.src === 'WhatsApp' ? 'whatsapp' : 'phone'} style={{ color: '#16a34a' }} /></React.Fragment>}</p>
              </div>
              <MStatus tone={x.st[1]} style={{ flexShrink: 0 }}>{x.st[0]}</MStatus>
            </button>
          ))}
        </MList>
      </div>
    </React.Fragment>
  );
}

// ── D2 · Consult with voice capture ──────────────────────────
function ScreenDxConsult({ nav }) {
  const bars = [10, 18, 26, 14, 30, 22, 12, 28, 20, 8, 24, 16, 30, 12, 20, 26, 10, 18];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Consultation" trailing={<MStatus tone="blue">In consult</MStatus>} />
      <div className="scroll" style={{ padding: '8px 16px 100px' }}>
        <div className="card-soft" style={{ display: 'flex', gap: 10, alignItems: 'center', marginBottom: 10 }}>
          <Avatar tone="purple" size={40} radius={12}>SD</Avatar>
          <div style={{ flex: 1 }}>
            <p style={{ margin: 0, fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14 }}>Sunita Deshmukh · 52 F</p>
            <p className="muted" style={{ margin: '2px 0 0', fontSize: 11.5 }}>Last visit 12 Sep · HbA1c 7.4% · BP 138/86</p>
          </div>
        </div>
        <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap', marginBottom: 12 }}>
          <MStatus tone="red">Allergy: Penicillin</MStatus>
          <MStatus tone="blue" dot={false}>T2 Diabetes</MStatus>
          <MStatus tone="blue" dot={false}>Hypertension</MStatus>
          <MStatus tone="gray" dot={false}>Metformin 500 BD</MStatus>
          <MStatus tone="gray" dot={false}>Telmisartan 40 OD</MStatus>
        </div>
        <div className="card-soft" style={{ textAlign: 'center', padding: '16px 12px', marginBottom: 12 }}>
          <div style={{ display: 'flex', justifyContent: 'center', marginBottom: 14 }}><div className="mic-orb"><I name="mic-fill" /></div></div>
          <div className="metric-hero" style={{ fontSize: 22 }}>02:14</div>
          <div className="wave" style={{ margin: '6px 0' }}>{bars.map((h, i) => <i key={i} style={{ height: h }} />)}</div>
          <p className="muted" style={{ fontSize: 11.5, margin: 0 }}>Listening · Hindi + English detected</p>
        </div>
        <SectionLabel>Live transcript</SectionLabel>
        <div className="card-soft transcript">
          <span className="sp" style={{ marginTop: 0 }}>Patient</span>
          Sugar subah <mark>fasting 148</mark> aa raha hai, aur pairon mein <mark>jhunjhuni</mark> hoti hai.
          <span className="sp">Doctor</span>
          HbA1c 7.4 hai. <mark>Metformin 500 ko 1000 mg per day</mark> karte hain, <mark>glimepiride 1 mg subah</mark> shuru karo. Sugar log karna, <mark>2 hafte mein revisit</mark>.
        </div>
        <p className="muted" style={{ fontSize: 10.5, margin: '8px 2px 12px' }}><I name="shield-lock-fill" /> Patient consented to recording at check-in. Audio is deleted once the prescription is signed.</p>
      </div>
      <div className="sticky-cta"><MButton variant="primary" block icon="stop-fill" onClick={() => nav.push('dxRx')}>Stop &amp; draft prescription</MButton></div>
    </React.Fragment>
  );
}

// ── D3 · Prescription review ─────────────────────────────────
function ScreenDxRx({ nav }) {
  const lines = [
    { n: 'Metformin 1000 mg/day', d: '500 mg · 1-0-1 · after food · 30 days', tone: 'purple', heard: '“Metformin 500 ko 1000 mg per day”', flag: 'Dose changed from last Rx (500 mg/day). Confirm.' },
    { n: 'Glimepiride 1 mg', d: '1 tab · morning before breakfast · 30 days', tone: 'amber', heard: '“glimepiride 1 mg subah shuru karo”', tag: 'New' },
    { n: 'Telmisartan 40 mg', d: '1 tab · morning · continue', tone: 'blue', heard: 'carried over from last Rx', tag: 'Continue' },
  ];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Review prescription" trailing={<MIconBtn icon="pencil" ariaLabel="Edit" />} />
      <div className="scroll" style={{ padding: '8px 16px 120px' }}>
        <MBanner tone="info" title="Draft from your dictation">Only drugs you said are listed. Nothing is added by AI. Check each line, then sign.</MBanner>
        <div style={{ height: 10 }} />
        <SectionLabel>Diagnosis</SectionLabel>
        <div style={{ display: 'flex', gap: 6, marginBottom: 12, flexWrap: 'wrap' }}>
          <MChip active>Type 2 diabetes, uncontrolled</MChip><MChip tonal>Hypertension</MChip><MChip tonal>Peripheral neuropathy?</MChip>
        </div>
        <SectionLabel>Medicines</SectionLabel>
        <div className="card-soft" style={{ padding: 0, overflow: 'hidden', marginBottom: 12 }}>
          {lines.map(l => (
            <div key={l.n} className={`rx-line ${l.flag ? 'flag' : ''}`}>
              <span className={`ico tone-${l.tone}`} style={{ width: 32, height: 32, borderRadius: 10, display: 'inline-flex', alignItems: 'center', justifyContent: 'center' }}><I name="capsule" /></span>
              <div style={{ flex: 1 }}>
                <p className="n">{l.n} {l.tag && <MStatus tone={l.tag === 'New' ? 'green' : 'gray'} dot={false} style={{ marginLeft: 4 }}>{l.tag}</MStatus>}</p>
                <p className="d">{l.d}</p>
                <p className="heard"><I name="mic" /> {l.heard}</p>
                {l.flag && <p style={{ fontSize: 11.5, color: '#b45309', margin: '4px 0 0', fontWeight: 600 }}><I name="exclamation-triangle-fill" /> {l.flag}</p>}
              </div>
            </div>
          ))}
        </div>
        <div className="kv"><span className="k">Allergy check</span><span className="v" style={{ color: 'var(--emd-success)' }}><I name="check-circle-fill" /> No conflict with Penicillin</span></div>
        <div className="kv"><span className="k">Tests</span><span className="v">HbA1c · Lipid profile (3 mo)</span></div>
        <div className="kv"><span className="k">Advice</span><span className="v">Log fasting sugar daily</span></div>
        <div className="kv"><span className="k">Revisit</span><span className="v">In 14 days · auto-nudges on</span></div>
      </div>
      <div className="sticky-cta">
        <MButton variant="primary" block icon="patch-check-fill" onClick={() => nav.toast('Signed · sent to patient app + WhatsApp', 'check-circle-fill')}>Approve &amp; sign</MButton>
        <p className="muted" style={{ fontSize: 10.5, textAlign: 'center', margin: '6px 0 0' }}>Reg. No. MMC-2011/XXXX (sample) · e-prescription to patient</p>
      </div>
    </React.Fragment>
  );
}

// ── D4 · Follow-up inbox (AI-triaged) ────────────────────────
function ScreenDxInbox({ nav }) {
  return (
    <React.Fragment>
      <MLargeHead greeting="AI-sorted, you decide" title="Follow-ups" />
      <div className="scroll" style={{ padding: '4px 16px 0' }}>
        <MSeg options={['Needs you · 2', 'Routine · 11', 'Done']} value="Needs you · 2" onChange={() => {}} />
        <div style={{ height: 12 }} />
        <div className="tri red">
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <Avatar tone="amber" size={34} radius={10}>AM</Avatar>
            <div style={{ flex: 1 }}>
              <p style={{ margin: 0, fontWeight: 700, fontSize: 13.5 }}>Arjun Mehta</p>
              <p className="muted" style={{ margin: 0, fontSize: 11 }}>34 M · day 3 · 12 min ago</p>
            </div>
            <MStatus tone="red" style={{ flexShrink: 0 }}>Red flag?</MStatus>
          </div>
          <div className="reply-bubble">“Bukhar abhi bhi 102 hai, do baar ulti hui.”<small>Translated: Fever still 102°F, vomited twice.</small></div>
          <p style={{ fontSize: 11.5, margin: '0 0 8px', color: 'var(--fg-2)' }}><I name="stars" /> Flagged: fever not settling + vomiting after 3 days. Rx: Paracetamol, ORS.</p>
          <div style={{ display: 'flex', gap: 6 }}>
            <MButton variant="primary" icon="telephone-fill" onClick={() => nav.toast('Calling patient…', 'telephone-fill')}>Call</MButton>
            <MButton variant="secondary" icon="calendar-plus" onClick={() => nav.toast('Visit offered for today', 'calendar-check-fill')}>Offer visit today</MButton>
            <MButton variant="ghost" icon="chat-text" />
          </div>
        </div>
        <div className="tri amber">
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <Avatar tone="purple" size={34} radius={10}>SD</Avatar>
            <div style={{ flex: 1 }}>
              <p style={{ margin: 0, fontWeight: 700, fontSize: 13.5 }}>Sunita Deshmukh</p>
              <p className="muted" style={{ margin: 0, fontSize: 11 }}>52 F · day 3 · 1 h ago</p>
            </div>
            <MStatus tone="amber">Review</MStatus>
          </div>
          <div className="reply-bubble">“Chakkar aaya subah, nashta nahi kiya tha.”<small>Translated: Felt dizzy this morning, had skipped breakfast.</small></div>
          <p style={{ fontSize: 11.5, margin: '0 0 8px', color: 'var(--fg-2)' }}><I name="stars" /> New drug started 3 days ago (Glimepiride). Dizziness reported.</p>
          <div style={{ display: 'flex', gap: 6 }}>
            <MButton variant="secondary" icon="telephone-fill">Call</MButton>
            <MButton variant="secondary" icon="send">Send my advice</MButton>
          </div>
        </div>
        <MList>
          <MRow icon="check2-all" iconTone="green" title="9 patients on track" sub="Took medicines as planned" trailing="Review" />
          <MRow icon="arrow-repeat" iconTone="blue" title="2 refill requests" sub="Telmisartan · Atorvastatin" trailing="Approve" />
        </MList>
        <p className="muted" style={{ fontSize: 10.5, margin: '10px 2px 0' }}>AI only sorts and translates replies. It never sends medical advice by itself.</p>
      </div>
    </React.Fragment>
  );
}

// ── WhatsApp (illustrative) ──────────────────────────────────
function WaShell({ title, sub, children, note }) {
  return (
    <div className="wa">
      <div className="wa-top">
        <I name="chevron-left" />
        <Avatar tone="green" size={36} radius={18}>NC</Avatar>
        <div style={{ flex: 1 }}>
          <p className="t">{title} <I name="patch-check-fill" style={{ color: '#7ee0c3', fontSize: 12 }} /></p>
          <p className="s">{sub}</p>
        </div>
        <I name="telephone" /><I name="three-dots-vertical" />
      </div>
      <div className="wa-body">{children}</div>
      <div className="wa-input"><span>Message</span><I name="mic-fill" style={{ color: '#0f6b5c', fontSize: 20 }} /></div>
    </div>
  );
}

function ScreenWaBook() {
  return (
    <WaShell title="Nair Family Clinic" sub="Business account">
      <div className="wa-day">Today</div>
      <div className="wa-b out">Hi, doctor se milna hai. Sugar check-up.<span className="tm">5:02 pm</span></div>
      <div className="wa-b in">Namaste Sunita 👋 Dr. Nair ke saath visit book karein? Open slots:<span className="tm">5:02 pm</span></div>
      <div className="wa-btns"><div className="wa-btn">Tue 24 · 10:30 am</div><div className="wa-btn">Tue 24 · 5:30 pm</div></div>
      <div className="wa-b out">Tue 24 · 10:30 am<span className="tm">5:03 pm</span></div>
      <div className="wa-b in"><b>Booked ✔</b><br />Dr. Meera Nair · Tue 24 Dec, 10:30 am<br />Fee ₹400<span className="tm">5:03 pm</span></div>
      <div className="wa-btns"><div className="wa-btn">Pay ₹400 with UPI</div></div>
      <div className="wa-b in">Share your records with the clinic for this visit? You can withdraw anytime.<span className="tm">5:03 pm</span></div>
      <div className="wa-btns"><div className="wa-btn">Yes, share</div><div className="wa-btn">Not now</div></div>
    </WaShell>
  );
}

function ScreenWaFollow() {
  return (
    <WaShell title="Nair Family Clinic" sub="Business account">
      <div className="wa-day">Day 3 after visit</div>
      <div className="wa-b in">Namaste Arjun, Dr. Nair ne poocha hai: bukhar ab kaisa hai?<span className="tm">9:00 am</span></div>
      <div className="wa-btns"><div className="wa-btn">Behtar hai</div><div className="wa-btn">Waisa hi hai</div><div className="wa-btn">Zyada hai / aur takleef</div></div>
      <div className="wa-b out">Zyada hai<span className="tm">9:12 am</span></div>
      <div className="wa-b out">Bukhar abhi bhi 102 hai, do baar ulti hui.<span className="tm">9:12 am</span></div>
      <div className="wa-b in">Aapka jawab Dr. Nair ko bhej diya hai. Clinic aapko jaldi call karega.<br /><br />⚠ Agar saans lene mein takleef, behoshi ya bahut kamzori ho to <b>112</b> par call karein.<span className="tm">9:12 am</span></div>
      <div className="wa-b in"><b>Dr. Nair:</b> Arjun, kya aap aaj 12:30 par aa sakte hain?<span className="tm">9:20 am</span></div>
      <div className="wa-btns"><div className="wa-btn">Haan, 12:30 theek hai</div><div className="wa-btn">Doosra time</div></div>
    </WaShell>
  );
}

// ── Patient app additions ────────────────────────────────────
function ScreenPxVisit({ nav }) {
  const meds = [
    ['sunrise-fill', 'Morning · after food', 'Metformin 500 mg', '+ Glimepiride 1 mg (before breakfast)', 'amber'],
    ['moon-stars-fill', 'Night · after food', 'Metformin 500 mg', '', 'purple'],
    ['sunrise', 'Morning', 'Telmisartan 40 mg', 'Continue', 'blue'],
  ];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Visit summary" trailing={<MChip tonal>हिं</MChip>} />
      <div className="scroll" style={{ padding: '8px 16px 16px' }}>
        <div className="card-soft" style={{ display: 'flex', gap: 10, alignItems: 'center', marginBottom: 12 }}>
          <Avatar tone="blue" size={40} radius={12}>MN</Avatar>
          <div style={{ flex: 1 }}>
            <p style={{ margin: 0, fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14 }}>Dr. Meera Nair</p>
            <p className="muted" style={{ margin: '2px 0 0', fontSize: 11.5 }}>Nair Family Clinic · Tue 24 Dec</p>
          </div>
          <MStatus tone="green">Signed</MStatus>
        </div>
        <SectionLabel>Your plan</SectionLabel>
        <MList style={{ marginBottom: 12 }}>
          {meds.map(m => <MRow key={m[1]} icon={m[0]} iconTone={m[4]} title={m[2]} sub={m[3] ? `${m[1]} · ${m[3]}` : m[1]} chev={false} right={<MSwitch on onChange={() => {}} />} />)}
        </MList>
        <SectionLabel>Next steps</SectionLabel>
        <MList style={{ marginBottom: 12 }}>
          <MRow icon="calendar-check-fill" iconTone="purple" title="Revisit · Tue 7 Jan, 10:30 am" sub="Booked for you" />
          <MRow icon="clipboard-pulse-fill" iconTone="blue" title="HbA1c and lipid test" sub="In 3 months · lab of your choice" />
          <MRow icon="droplet-fill" iconTone="red" title="Log fasting sugar daily" sub="Doctor will see your readings" />
        </MList>
        <MBanner tone="info" title="Check-ins on">We will ask how you feel on day 3. Your replies go to Dr. Nair.</MBanner>
        <div style={{ height: 10 }} />
        <MButton variant="secondary" block icon="download">Download prescription (PDF)</MButton>
      </div>
    </React.Fragment>
  );
}

function ScreenPxCheckin({ nav }) {
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Day-3 check-in" />
      <div className="scroll" style={{ padding: '12px 16px 16px' }}>
        <div className="card-soft" style={{ textAlign: 'center', marginBottom: 12 }}>
          <span className="ico tone-purple" style={{ width: 56, height: 56, borderRadius: 18, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 26 }}><I name="chat-heart-fill" /></span>
          <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 19, margin: '10px 0 4px' }}>How are you feeling?</h2>
          <p className="muted" style={{ fontSize: 12.5, margin: 0 }}>Dr. Nair started Glimepiride 3 days ago.</p>
        </div>
        <div className="opt-row" style={{ marginBottom: 12 }}>
          <MChip tonal icon="emoji-smile">Better</MChip><MChip active icon="emoji-neutral">Same</MChip><MChip tonal icon="emoji-frown">Worse</MChip>
        </div>
        <SectionLabel>Any of these?</SectionLabel>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6, marginBottom: 12 }}>
          <MChip active>Dizzy</MChip><MChip tonal>Shaky / sweaty</MChip><MChip tonal>Nausea</MChip><MChip tonal>Skipped a dose</MChip><MChip tonal>Fever</MChip><MChip tonal>None</MChip>
        </div>
        <MField label="Anything else? (speak or type)" placeholder="Chakkar aaya subah…" />
        <div style={{ height: 10 }} />
        <MBanner tone="error" title="Feeling faint or very unwell?">Call 112 now or go to the nearest hospital. Do not wait for a reply.</MBanner>
        <div style={{ height: 12 }} />
        <MButton variant="primary" block icon="send-fill" onClick={() => nav.toast('Sent to Dr. Nair', 'check-circle-fill')}>Send to Dr. Nair</MButton>
      </div>
    </React.Fragment>
  );
}

function ScreenPxConsent({ nav }) {
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Who can see my record" />
      <div className="scroll" style={{ padding: '8px 16px 16px' }}>
        <div className="grant">
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <Avatar tone="blue" size={34} radius={10}>NC</Avatar>
            <div style={{ flex: 1 }}><p style={{ margin: 0, fontWeight: 700, fontSize: 13.5 }}>Nair Family Clinic</p><p className="muted" style={{ margin: 0, fontSize: 11 }}>Dr. Meera Nair</p></div>
            <MStatus tone="green">Active</MStatus>
          </div>
          <p className="k">Can see</p><p className="v">Visits, prescriptions, lab reports, sugar log</p>
          <p className="k">Purpose</p><p className="v">Your treatment at this clinic</p>
          <p className="k">Valid until</p><p className="v">You withdraw · last used today 10:41</p>
          <div style={{ display: 'flex', gap: 6, marginTop: 10 }}><MButton variant="secondary" icon="sliders">Change</MButton><MButton variant="ghost" icon="x-circle">Withdraw</MButton></div>
        </div>
        <div className="grant">
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <Avatar tone="green" size={34} radius={10}>LB</Avatar>
            <div style={{ flex: 1 }}><p style={{ margin: 0, fontWeight: 700, fontSize: 13.5 }}>City Diagnostics Lab</p><p className="muted" style={{ margin: 0, fontSize: 11 }}>Sample partner lab</p></div>
            <MStatus tone="amber">Expires in 6 days</MStatus>
          </div>
          <p className="k">Can see</p><p className="v">Test orders only</p>
          <p className="k">Purpose</p><p className="v">Run the HbA1c test your doctor ordered</p>
        </div>
        <SectionLabel>Optional uses of my data</SectionLabel>
        <MList style={{ marginBottom: 12 }}>
          <MRow icon="stars" iconTone="purple" title="Reminders & check-ins" sub="Needed for follow-up. Turn off to stop." chev={false} right={<MSwitch on onChange={() => {}} />} />
          <MRow icon="graph-up" iconTone="gray" title="Improve EMD with my anonymised data" sub="Off by default. Separate consent." chev={false} right={<MSwitch on={false} onChange={() => {}} />} />
        </MList>
        <MRow icon="clock-history" iconTone="gray" title="Access log" sub="3 views this week" />
      </div>
    </React.Fragment>
  );
}

Object.assign(window, {
  DxTabBar, ScreenDxToday, ScreenDxConsult, ScreenDxRx, ScreenDxInbox,
  ScreenWaBook, ScreenWaFollow, ScreenPxVisit, ScreenPxCheckin, ScreenPxConsent,
});

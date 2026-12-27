
// screens_home.jsx — the unified Home dashboard.

const { useState: useHomeState } = React;

// ── Dose schedule — shared source of truth for the featured "next" card
// and the full list tucked under the disclosure. ────────────────────────
function useDoseSchedule() {
  const { RX, medTypeImg } = window.DB;
  const NOW = 13 * 60 + 5; // simulated "now" = 1:05 PM
  const fmt = (m) => { const h = Math.floor(m / 60), mm = m % 60, ap = h < 12 ? 'AM' : 'PM', h12 = h % 12 || 12; return `${h12}:${String(mm).padStart(2, '0')} ${ap}`; };
  const med = (name) => RX.find(r => r.name === name) || { name, dose: '', type: 'capsule', id: name };
  const PAST_WINDOW = 60;    // overdue stays visible up to 1h after it was due
  const FUTURE_WINDOW = 360;  // upcoming doses show within the next 6h
  const fullSchedule = [
    { id: 'd1', at: 8 * 60,        med: med('Metformin') },
    { id: 'd2', at: 9 * 60,        med: med('Vitamin D3') },
    { id: 'd3', at: 12 * 60 + 30,  med: med('Omeprazole') },
    { id: 'd4', at: 14 * 60,       med: med('Cetirizine') },
    { id: 'd5', at: 16 * 60,       med: med('Diclofenac') },
    { id: 'd6', at: 18 * 60 + 30,  med: med('Latanoprost') },
    { id: 'd7', at: 21 * 60,       med: med('Insulin glargine') },
  ];
  const [taken, setTaken] = useHomeState({ d1: '8:06 AM', d2: '9:10 AM' });
  const [pending, setPending] = useHomeState(null); // dose awaiting confirmation — no state changed yet

  const take = (d) => setTaken(t => ({ ...t, [d.id]: fmt(NOW) }));

  // Only show doses that aren't taken yet and fall inside the live window:
  // up to 1h overdue (glowing red) or up to 6h upcoming.
  const schedule = fullSchedule
    .filter(d => !taken[d.id])
    .filter(d => { const delta = d.at - NOW; return delta >= -PAST_WINDOW && delta <= FUTURE_WINDOW; })
    .sort((a, b) => a.at - b.at);

  // Earliest dose still ahead of now — gets the calm "next up" glow.
  const nextId = (schedule.find(d => d.at - NOW >= 0) || {}).id || null;

  const toneFor = (d) => {
    const delta = d.at - NOW; // minutes until due
    if (delta < 0) return 'overdue';
    if (delta <= 60) return 'due';
    return 'soon';
  };
  const labelFor = (d) => {
    const delta = d.at - NOW;
    if (delta < 0) return `Overdue · ${fmt(d.at)}`;
    if (delta === 0) return 'Due now';
    if (delta <= 60) return `Due soon · ${fmt(d.at)}`;
    return `Scheduled · ${fmt(d.at)}`;
  };

  // The single most urgent dose — topmost of the sorted list — is the one
  // that gets the dominant "next medication" card up front.
  const featured = schedule[0] || null;

  // Every dose today, with a state for the day track.
  const track = fullSchedule.map(d => ({ id: d.id, at: d.at, name: d.med.name,
    state: taken[d.id] ? 'taken' : d.at < NOW ? 'overdue' : d.id === nextId ? 'due' : 'later' }));
  const takenCount = fullSchedule.filter(d => taken[d.id]).length;
  return { schedule, featured, nextId, toneFor, labelFor, take, pending, setPending, medTypeImg, fmt, track, takenCount, total: fullSchedule.length, NOW };
}

// One dose row — shared by the hero card and the full list.
function DoseRow({ d, nav, dose, hero }) {
  const tone = dose.toneFor(d);
  const isOverdue = tone === 'overdue';
  const glow = isOverdue || d.id === dose.nextId;
  return (
    <div className={`dose ${hero ? 'hero' : ''} ${glow ? `active tone-${tone}` : ''}`}>
      <button className="dose-main" onClick={() => nav.push('rxDetail', { id: d.med.id })}>
        <span className="dose-ico"><img src={dose.medTypeImg(d.med.type)} alt="" /></span>
        <span className="dose-meta">
          <span className="t">{d.med.name} <em>{d.med.dose}</em></span>
          <span className={`s ${glow ? 'tone-' + tone : ''}`}>
            {isOverdue ? <I name="exclamation-circle-fill" /> : <I name="clock-fill" />}
            {dose.labelFor(d)}
          </span>
        </span>
      </button>
      <button className={`dose-take ${glow || hero ? 'primary' : ''}`} onClick={() => dose.setPending(d)}>Take</button>
    </div>
  );
}

// Dominant above-the-fold card — the one thing Home wants you to act on.
function NextMedCard({ nav, dose }) {
  if (!dose.featured) {
    return <div className="dose-empty"><I name="check-circle-fill" /> All caught up — nothing due right now.</div>;
  }
  return <DoseRow d={dose.featured} nav={nav} dose={dose} hero />;
}

// Section heading with a semantic action control (Home only).
function HomeSection({ children, action, onAction }) {
  return (
    <div className="section-label">
      <h2>{children}</h2>
      {action && <button type="button" className="link section-action" onClick={onAction}>{action}</button>}
    </div>
  );
}

// Health ID glance — masked by default; a deliberate tap reveals the number + QR.
function AbhaGlance({ nav, A }) {
  const [revealed, setRevealed] = useHomeState(false);
  if (!A.linked) {
    return (
      <button className="method-card" onClick={() => nav.push('abhaHub')}>
        <span className="ico tone-teal mc-ico"><I name="patch-check-fill" /></span>
        <div style={{ flex: 1 }}><p className="mc-t">Link your ABHA</p><p className="mc-s">One health ID for all your records</p></div>
        <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
      </button>
    );
  }
  const id = A.identity;
  const masked = id.number.replace(/[0-9](?=[0-9-]*[0-9]{4}\b)/g, '•');
  return (
    <div className="abha-glance">
      <button className="abha-glance-main" onClick={() => nav.push('abhaHub')}>
        <AbhaMark size={32} />
        <span className="abha-glance-meta">
          <span className="abha-glance-t">Health ID · ABHA</span>
          <span className="abha-glance-n">{revealed ? id.number : masked}</span>
        </span>
        <I name="chevron-right" style={{ color: 'var(--fg-muted)' }} />
      </button>
      <button className="abha-glance-reveal" aria-pressed={revealed} onClick={() => setRevealed(r => !r)}>
        <I name={revealed ? 'eye-slash' : 'eye'} />{revealed ? 'Hide number & QR' : 'Reveal number & QR'}
      </button>
      {revealed && <div className="abha-glance-qr"><div className="qr-plaque sm"><QrMock size={104} seed={id.number} fg="var(--ink)" /></div></div>}
    </div>
  );
}

// Dependent-scoped Home. Only data we actually hold for the managed patient is
// shown; everything else is an explicit unavailable state — never the account
// holder's dashboard under someone else's name.
function DependentHome({ nav, p }) {
  const ring = p.score >= 85 ? 'var(--emd-success)' : p.score >= 73 ? 'var(--emd-warning)' : 'var(--accent)';
  return (
    <React.Fragment>
      <SectionLabel>{p.first}'s snapshot</SectionLabel>
      <div className="card-soft" style={{ display: 'flex', gap: 14, alignItems: 'center', marginBottom: 8 }}>
        <Avatar tone={p.tone} size={48} radius={16}>{p.initials}</Avatar>
        <div style={{ flex: 1, minWidth: 0 }}>
          <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15.5, margin: 0, color: 'var(--fg-1)' }}>{p.name}</p>
          <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{p.rel}{p.age ? ' · ' + p.age : ''} · Blood {p.blood}</p>
        </div>
        <Ring value={p.score} size={46} stroke={6} color={ring} track="var(--bg-3)"><span style={{ fontSize: 12, fontWeight: 800, fontFamily: 'var(--font-display)', color: 'var(--fg-1)' }}>{p.score}</span></Ring>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 8 }}>
        {[[p.records, 'Records'], [p.meds, 'Active meds'], ['Guardian', 'Your access']].map(([v, l]) => (
          <div key={l} className="card-soft" style={{ padding: '12px 8px', textAlign: 'center' }}>
            <div style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 15, color: 'var(--fg-1)' }}>{v}</div>
            <div style={{ fontSize: 12, color: 'var(--fg-muted)', marginTop: 2 }}>{l}</div>
          </div>
        ))}
      </div>
      <div style={{ height: 16 }} />
      <PatientUnavailable title={`${p.first}'s live dashboard isn't in this demo`} icon="clipboard2-pulse"
        action={`Open ${p.first}'s vault`} onAction={() => nav.push('familyMember', { n: p.name, r: `${p.rel}${p.age ? ' · ' + p.age : ''}`, tone: p.tone, i: p.initials, score: p.score })}>
        Vitals, health ID, dose schedule and diet plan are only populated for your own vault in this prototype — so nothing here is filled in with another person's data.
      </PatientUnavailable>
    </React.Fragment>
  );
}

function ScreenHome({ nav }) {
  const { USER, APPTS, NOTIFS } = window.DB;
  const A = useAbha();
  const P = usePatient();
  const p = P.active;
  const unread = (NOTIFS || []).filter(n => n.unread).length;
  const next = APPTS.find(a => a.status === 'upcoming');
  const rings = [
    { k: 'Heart', v: '68', img: 'assets/obj/heart.webp', metric: 'hr' },
    { k: 'Move', v: '6.4k', img: 'assets/obj/running.webp', metric: 'steps' },
    { k: 'Glucose', v: '112', img: 'assets/obj/glucometer.webp', metric: 'glucose' },
  ];
  const dose = useDoseSchedule();
  const _hr = new Date().getHours();
  const greet = _hr < 12 ? 'Good morning,' : _hr < 17 ? 'Good afternoon,' : _hr < 21 ? 'Good evening,' : 'Good night,';
  return (
    <React.Fragment>
      <div className="home-hero">
        <div className="home-greet">
          <div className="who">
            <Avatar tone={p.tone} size={40} radius={13}>{p.initials}</Avatar>
            <div className="ps-meta">
              <p className="hi">{P.isSelf ? greet.replace(',', '') + ' · Fri 12 Jun' : 'Managing'}</p>
              <p className="name">{p.first}</p>
            </div>
          </div>
          <div style={{ position: 'relative' }}>
            <MIconBtn icon="bell" obj="assets/obj/bell.webp" onClick={() => nav.push('notifications')} ariaLabel="Notifications" />
            {unread > 0 && (
              <span className="notif-badge">{unread > 9 ? '9+' : unread}</span>
            )}
          </div>
        </div>
      </div>

      <div className="scroll lh">
        <PatientChip nav={nav} style={{ marginBottom: 14 }} />
        {!P.isSelf ? <DependentHome nav={nav} p={p} /> : <React.Fragment>

        {/* ── Today: rings + vitals complications ── */}
        {(() => {
          const V = window.DB.VITALS;
          const steps = 6420, stepGoal = 8000;
          const vit = [
            { key: 'hr', k: 'HR', icon: 'heart-fill', color: 'var(--gl-heart)', v: V.hr.current, u: 'bpm', series: V.hr.series },
            { key: 'bp', k: 'BP', icon: 'activity', color: 'var(--gl-bp)', v: V.bp.current, u: '', series: V.bp.series },
            { key: 'glucose', k: 'Sugar', icon: 'droplet-fill', color: 'var(--gl-glucose)', v: V.glucose.current, u: 'mg/dL', series: V.glucose.series },
          ];
          const legend = [
            { k: 'Health', sw: 'var(--gl-score)', v: USER.healthScore, of: '/100', go: () => nav.push('anatomy'), a11y: `Health score ${USER.healthScore} of 100. Open body map` },
            { k: 'Doses', sw: 'var(--gl-meds)', v: dose.takenCount, of: `/${dose.total}`, go: () => nav.push('rx'), a11y: `${dose.takenCount} of ${dose.total} doses taken today. Open medications` },
            { k: 'Move', sw: 'var(--gl-move)', v: glK(steps), of: `/${glK(stepGoal)}`, go: () => nav.push('vitalDetail', { metric: 'steps' }), a11y: `${steps} of ${stepGoal} steps. Open activity` },
          ];
          return (
            <section className="gl-card" aria-label="Today">
              <GHead action="Vitals" onAction={() => nav.push('vitals')}>Today</GHead>
              <div className="gl-today-top">
                <GRings size={126} stroke={12} gap={3}
                  label={`Health ${USER.healthScore} of 100, doses ${dose.takenCount} of ${dose.total}, steps ${steps} of ${stepGoal}`}
                  rings={[
                    { value: USER.healthScore, max: 100, color: 'var(--gl-score)' },
                    { value: dose.takenCount, max: dose.total, color: 'var(--gl-meds)' },
                    { value: steps, max: stepGoal, color: 'var(--gl-move)' },
                  ]} />
                <div className="gl-legend">
                  {legend.map(l => (
                    <button key={l.k} type="button" className="gl-leg" onClick={l.go} aria-label={l.a11y}>
                      <span className="k"><i className="sw" style={{ background: l.sw }} />{l.k}</span>
                      <span className="gl-num">{l.v}<small>{l.of}</small></span>
                    </button>
                  ))}
                </div>
              </div>
              <div className="gl-vitals">
                {vit.map(x => {
                  const b = V[x.key];
                  const st = window.DB.clinicalState(b.status) || 'normal';
                  const off = st !== 'normal';
                  return (
                    <button key={x.key} type="button" className="gl-vt" onClick={() => nav.push('vitalDetail', { metric: x.key })}
                      aria-label={`${b.label}: ${x.v} ${b.unit}, ${b.status}. ${b.ref}`}>
                      <span className="k"><I name={x.icon} style={{ color: x.color }} aria-hidden="true" />{x.k}
                        <span className={`flag ${off ? '' : 'ok'}`} aria-hidden="true"><I name={off ? 'caret-up-fill' : 'check-lg'} /></span></span>
                      <span className="gl-num" style={off ? { color: 'var(--warn-fg)' } : undefined}>{x.v}{x.u && <small>{x.u}</small>}</span>
                      <GSpark series={x.series} color={x.color} band={b.band} h={24} />
                    </button>
                  );
                })}
              </div>
            </section>
          );
        })()}

        {/* ── Today's doses on a day track + the one thing to do now ── */}
        <div className="gl-gap" />
        <section className="gl-card" aria-label="Today's doses">
          <GHead icon="prescription2" color="var(--gl-meds)" action="Meds" onAction={() => nav.push('rx')}>Doses today · {dose.takenCount}/{dose.total}</GHead>
          <GDayTrack items={dose.track} now={dose.NOW}
            label={`Doses today: ${dose.track.map(t => `${t.name} at ${dose.fmt(t.at)} ${t.state === 'taken' ? 'taken' : t.state === 'overdue' ? 'overdue' : 'upcoming'}`).join('; ')}`} />
          {dose.featured ? (() => {
            const d = dose.featured, over = dose.toneFor(d) === 'overdue';
            return (
              <div className="gl-next">
                <button type="button" className="gl-next-main" onClick={() => nav.push('rxDetail', { id: d.med.id })}>
                  <img src={dose.medTypeImg(d.med.type)} alt="" />
                  <span style={{ minWidth: 0 }}>
                    <span className="t">{d.med.name}<em>{d.med.dose}</em></span>
                    <span className={`s ${over ? 'overdue' : ''}`}><I name={over ? 'exclamation-circle-fill' : 'clock-fill'} aria-hidden="true" />{dose.labelFor(d)}</span>
                  </span>
                </button>
                <button type="button" className={`take ${over ? 'overdue' : ''}`} onClick={() => dose.setPending(d)} aria-label={`Take ${d.med.name}`}>Take</button>
              </div>
            );
          })() : <div className="dose-empty" style={{ marginTop: 10 }}><I name="check-circle-fill" /> All caught up</div>}
        </section>

        {/* ── Complications: consult · diet · vault · ABHA ── */}
        <div className="gl-gap" />
        <div className="gl-tiles">
          {next ? (
            <button type="button" className="gl-tile" onClick={() => nav.push('apptDetail', { id: next.id })} aria-label={`Next consultation: ${next.doc}, ${next.when} at ${next.time}, ${next.mode}`}>
              <span className="gl-cap"><I name={next.mode === 'Video' ? 'camera-video-fill' : 'hospital-fill'} style={{ color: 'var(--gl-bp)', marginRight: 5 }} />Consult</span>
              <span className="gl-row">
                <span className="gl-date"><b>{next.when.split(',')[0].toUpperCase()}</b><span>{(next.when.match(/\d+/) || [''])[0]}</span></span>
                <span style={{ minWidth: 0 }}><span className="gl-num" style={{ fontSize: 17, display: 'block' }}>{next.time}</span><span className="sub" style={{ display: 'block', marginTop: 3 }}>{'Dr. ' + next.doc.split(' ').slice(-1)[0]}</span></span>
              </span>
            </button>
          ) : (
            <button type="button" className="gl-tile" onClick={() => nav.tab('doctors')}>
              <span className="gl-cap">Consult</span><span className="sub">Nothing booked</span>
            </button>
          )}
          <button type="button" className="gl-tile" onClick={() => nav.sheet('dietSheet')} aria-label="Today's meal plan: 1,820 kcal, tuned for diabetes. Opens MyFoodCraving">
            <span className="gl-cap"><I name="egg-fried" style={{ color: 'var(--gl-move)', marginRight: 5 }} />Diet</span>
            <span className="gl-row">
              <img className="logo" src="assets/mfc-logo.png" alt="" />
              <span style={{ minWidth: 0 }}><span className="gl-num" style={{ display: 'block' }}>1,820<small>kcal</small></span><span className="sub" style={{ display: 'block', marginTop: 3 }}>Diabetes plan</span></span>
            </span>
          </button>
          <button type="button" className="gl-tile" onClick={() => nav.tab('records')} aria-label="Health records: 286, 2 new this week">
            <span className="gl-cap"><I name="folder2-open" style={{ color: 'var(--gl-weight)', marginRight: 5 }} />Vault</span>
            <span className="gl-row">
              <img className="thi" src="assets/obj/records.webp" alt="" />
              <span style={{ minWidth: 0 }}><span className="gl-num" style={{ display: 'block' }}>286</span><span className="new" style={{ marginTop: 4 }}><I name="arrow-up-short" />2 new</span></span>
            </span>
          </button>
          {A.linked ? (
            <button type="button" className="gl-tile" onClick={() => nav.push('abhaHub')} aria-label="ABHA health ID ending 3369, verified. Open ABHA">
              <span className="gl-cap"><I name="patch-check-fill" style={{ color: 'var(--gl-meds)', marginRight: 5 }} />ABHA</span>
              <span className="gl-row">
                <AbhaMark size={30} />
                <span style={{ minWidth: 0 }}><span className="mono" style={{ display: 'block' }}>••{A.identity.number.slice(-4)}</span><span className="sub" style={{ display: 'block', marginTop: 3 }}>Verified · QR</span></span>
              </span>
            </button>
          ) : (
            <button type="button" className="gl-tile" onClick={() => nav.push('abhaHub')}>
              <span className="gl-cap">ABHA</span>
              <span className="gl-row"><AbhaMark size={30} /><span className="sub" style={{ color: 'var(--action-text)' }}>Link your ABHA</span></span>
            </button>
          )}
        </div>
        </React.Fragment>}
      </div>

      {dose.pending && (
        <MedConfirmSheet nav={nav} rx={dose.pending.med} kind="taken" scheduledAt={dose.fmt(dose.pending.at)}
          onConfirm={() => dose.take(dose.pending)} onClose={() => dose.setPending(null)} />
      )}
    </React.Fragment>
  );
}

Object.assign(window, { ScreenHome });

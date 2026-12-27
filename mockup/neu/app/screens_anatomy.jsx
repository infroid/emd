// screens_anatomy.jsx — organ & systems list with health scores.
// Each system is represented by its 3D object; tapping drills into a
// per-organ detail page. (The interactive body-map illustration was removed.)

const { useState } = React;

const scoreTone  = s => s >= 85 ? 'green'   : s >= 73 ? 'amber'   : 'red';

function ScreenAnatomy({ nav }) {
  const { ORGANS } = window;
  const [q, setQ] = useState('');
  const query = q.trim().toLowerCase();
  const keys = Object.keys(ORGANS).filter(k => {
    if (!query) return true;
    const x = ORGANS[k];
    return `${x.label} ${x.status} ${x.note}`.toLowerCase().includes(query);
  });

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Body map" trailing={<MIconBtn icon="info-circle" obj="assets/obj/info.webp" ariaLabel="About scores" onClick={() => nav.toast('Scores blend your latest labs, vitals & wearables', 'info-circle-fill')} />} />
      <div className="scroll flush">
        <div style={{ padding: '0 16px' }}>
          <div className="section-label" style={{ marginBottom: 8 }}>
            <h2>{query ? `${keys.length} result${keys.length === 1 ? '' : 's'}` : 'All systems'}</h2>
          </div>
          <MSearch placeholder="Search organs & systems" value={q} onChange={e => setQ(e.target.value)} />
          <div style={{ height: 12 }} />
          {keys.length > 0 ? (
            <div className="gl-organs">
              {keys.map(k => {
                const x = ORGANS[k]; const w = x.status === 'Watch';
                return (
                  <button key={k} type="button" className="gl-organ" onClick={() => nav.push('organ', { key: k })} aria-label={`${x.label}: score ${x.score}, ${x.status}`}>
                    <GRing value={x.score} max={100} color={w ? 'var(--gl-warn)' : 'var(--gl-ok)'} size={58} stroke={5}>
                      {x.obj ? <img src={x.obj} alt="" style={{ width: 32, height: 32, objectFit: 'contain' }} /> : <I name={x.icon} />}
                    </GRing>
                    <span className="lbl">{x.label}</span>
                    <span className={`sc ${w ? 'w' : ''}`}>{w && <I name="exclamation-circle-fill" aria-hidden="true" />}<b>{x.score}</b>{w ? 'Watch' : ''}</span>
                  </button>
                );
              })}
            </div>
          ) : (
            <div style={{ textAlign: 'center', padding: '28px 16px', color: 'var(--fg-muted)' }}>
              <I name="search" style={{ fontSize: 26, opacity: .5 }} />
              <p style={{ fontSize: 13.5, margin: '10px 0 0' }}>No systems match “{q.trim()}”</p>
              <button className="m-btn ghost" style={{ minHeight: 'auto', padding: '6px 10px', fontSize: 12.5, marginTop: 6 }} onClick={() => setQ('')}>Clear search</button>
            </div>
          )}
          <p className="muted center" style={{ fontSize: 11, marginTop: 16, lineHeight: 1.5 }}>Wellness insights, not a diagnosis. Talk to a doctor before acting on scores.</p>
        </div>
      </div>
    </React.Fragment>
  );
}

// The unit is set small after its number and long words step down a size, so a value is never cut off
function MetricValue({ v }) {
  const m = /^([^\sA-Za-z]+)\s+(.+)$/.exec(v);
  return <span className="gl-num" style={{ overflow: 'visible', whiteSpace: 'normal', lineHeight: 1.15, fontSize: !m && v.length > 8 ? 15.5 : undefined }}>{m ? <React.Fragment>{m[1]}<small>{m[2]}</small></React.Fragment> : v}</span>;
}

function ScreenOrgan({ nav, params }) {
  const o = window.DB.ORGANS[params.key] || window.DB.ORGANS.heart;
  // amber = watch, green = fine, as on the body map; a score alone is never an emergency red
  const tone = o.status === 'Watch' ? 'amber' : 'green';
  return (
    <React.Fragment>
      <div className={`organ-hero ${tone}`}>
        <MHeader variant="transparent" leading={<MBack light onClick={() => nav.pop()} />} title={o.label}
          trailing={<button className="m-iconbtn ghost" style={{ color: 'var(--on)' }} aria-label="Share organ summary" onClick={() => nav.toast('Shared organ summary', 'share-fill')}><I name="share" /></button>} />
        <div style={{ position: 'relative', display: 'flex', alignItems: 'flex-end', justifyContent: 'space-between' }}>
          <div>
            <ResultChip state={o.status === 'Watch' ? 'borderline' : 'normal'}>{o.status}</ResultChip>
            <div className="big">{o.score}<span style={{ fontSize: 22, opacity: .7 }}> / 100</span></div>
            <p style={{ fontSize: 12.5, margin: 0 }}>Function &amp; fitness score</p>
          </div>
          <Ring value={o.score} size={84} stroke={9} color="var(--on)" track="color-mix(in srgb, var(--on) 25%, transparent)">
            {o.obj
              ? <span className="obj-dish"><Obj src={o.obj} size={54} /></span>
              : <I name={o.icon} style={{ color: 'var(--on)', fontSize: 26 }} />}
          </Ring>
        </div>
      </div>

      <div className="scroll">
        <MBanner tone={scoreTone(o.score) === 'red' ? 'warn' : 'info'} title="What this means">{o.note}</MBanner>

        <div className="spacer-16" />
        <SectionLabel>Key metrics</SectionLabel>
        <div className="gl-metrics">
          {o.metrics.map(m => (
            <div className="gl-metric" key={m.k}>
              <span className="gl-cap">{m.k}</span>
              <MetricValue v={m.v} />
            </div>
          ))}
        </div>

        <div className="spacer-16" />
        <SectionLabel action="All labs" onAction={() => nav.push('catDetail', { id: 'labs', title: 'Lab results' })}>Linked records</SectionLabel>
        <MList>
          {o.records.map(r => (
            <MRow key={r} icon="file-earmark-medical-fill" iconTone={tone} title={r}
              onClick={() => r.toLowerCase().includes('lipid') ? nav.push('labDetail', { id: 'lipid' }) : nav.push('recordDetail', { cat: 'labs', title: r.split(' · ')[0], sub: `${o.label} · ${r.split(' · ')[1] || 'on file'}`, status: 'Reviewed', tone })} />
          ))}
        </MList>

        <div className="spacer-16" />
        <div style={{ display: 'flex', gap: 8 }}>
          <MButton variant="primary" block icon="chat-dots-fill" onClick={() => nav.push('specialtyDocs', { spec: window.DB.ORGAN_SPEC[params.key] || 'General medicine' })}>Talk to a specialist</MButton>
          <MButton variant="secondary" icon="bell" ariaLabel="Track this organ" onClick={() => nav.toast('Tracking enabled', 'bell-fill')} />
        </div>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenAnatomy, ScreenOrgan });

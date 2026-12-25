// screens_vault2.jsx — vault group drill-in, generic record viewer,
// unified activity feed, and the record access log.

const { useState } = React;

// ── One vault group (categories inside it) ────────────────────────────
function ScreenRecGroup({ nav, params }) {
  const { REC_GROUPS, REC_CATS } = window.DB;
  const g = REC_GROUPS.find(x => x.id === params.id) || REC_GROUPS[0];
  const cats = g.ids.map(id => REC_CATS.find(c => c.id === id)).filter(Boolean);
  const total = cats.reduce((a, c) => a + c.n, 0);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={g.short} trailing={<MIconBtn icon="upload" thiing="assets/thiings-upload.png" ariaLabel="Add a record" onClick={() => nav.push('upload')} />} />
      <div className="scroll">
        <div className="card-soft" style={{ display: 'flex', gap: 13, alignItems: 'center', marginBottom: 14 }}>
          <span style={{ width: 46, height: 46, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><img src={g.img} alt="" style={{ width: 42, height: 42, objectFit: 'contain' }} /></span>
          <div style={{ flex: 1, minWidth: 0 }}>
            <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{total} records · {g.sub.toLowerCase()}</p>
            <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '3px 0 0', display: 'flex', alignItems: 'center', gap: 5 }}>
              {g.abha ? <React.Fragment><I name="patch-check-fill" style={{ color: '#3b82f6' }} />Synced from ABHA over ABDM</React.Fragment> : <React.Fragment><I name="phone-fill" />Stored only in EaseMyDisease</React.Fragment>}
            </p>
          </div>
        </div>

        <MList>
          {cats.map(c => (
            <MRow key={c.id} leading={<Thiing src={c.img} size={38} />} title={c.title} sub={c.sub} trailing={String(c.n)}
              onClick={() => nav.push(c.id === 'rx' ? 'rx' : 'catDetail', { id: c.id, title: c.title })} />
          ))}
        </MList>

        <div className="spacer-16" />
        <MButton variant="secondary" block icon="upload" onClick={() => nav.push('upload')}>Add to {g.short.toLowerCase()}</MButton>
      </div>
    </React.Fragment>
  );
}

// ── Generic record viewer ─────────────────────────────────────────────
function ScreenRecordDetail({ nav, params }) {
  const { CAT_RECORDS, REC_CATS } = window.DB;
  const rows = CAT_RECORDS[params.cat] || [];
  const r = params.title
    ? [params.title, params.sub || 'On file', params.status || 'On file', params.tone || 'blue']
    : (rows[params.i] || ['Record', 'On file', 'Saved', 'gray']);
  const meta = REC_CATS.find(c => c.id === params.cat) || { title: 'Record', icon: 'file-earmark-medical' };
  const [title, sub, status, tone] = r;
  const source = (sub || '').split('·')[0].trim() || 'EaseMyDisease';
  const date = (sub || '').includes('·') ? sub.split('·').slice(1).join('·').trim() : 'On file';
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title={meta.title} trailing={<MIconBtn icon="share" onClick={() => nav.push('share', { what: title })} />} />
      <div className="scroll">
        {/* document preview */}
        <div className="m-card" style={{ padding: 0, overflow: 'hidden', marginBottom: 14 }}>
          <div style={{ padding: '18px 18px 14px', borderBottom: '1px solid var(--border-1)', display: 'flex', gap: 13, alignItems: 'center' }}>
            <Thiing src={meta.img} size={46} />
            <div style={{ flex: 1, minWidth: 0 }}>
              <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 18, letterSpacing: '-0.01em', margin: 0 }}>{title}</h2>
              <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '3px 0 8px' }}>{source} · {date}</p>
              {window.DB.clinicalState(status) ? <ResultChip state={window.DB.clinicalState(status)}>{status}</ResultChip> : <MStatus tone={tone === 'gray' ? 'blue' : tone} dot={false}>{status}</MStatus>}
            </div>
          </div>
          {/* paper mock */}
          <div style={{ padding: '16px 18px 18px', background: 'var(--bg-2)' }}>
            <div style={{ background: 'var(--bg-1)', border: '1px solid var(--border-1)', borderRadius: 12, padding: '16px 16px 18px', boxShadow: 'var(--shadow-sm)' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
                <span style={{ fontSize: 11, fontWeight: 800, letterSpacing: '.08em', textTransform: 'uppercase', color: 'var(--fg-muted)' }}>{source}</span>
                <I name={meta.icon} style={{ color: 'var(--fg-muted)', fontSize: 13 }} />
              </div>
              {[92, 100, 78, 96, 60].map((w, i) => (
                <div key={i} style={{ height: i === 0 ? 10 : 7, width: `${w}%`, borderRadius: 5, background: i === 0 ? 'var(--bg-3)' : 'var(--bg-2)', border: '1px solid var(--border-1)', marginBottom: 8 }} />
              ))}
              <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '12px 0 0', textAlign: 'center' }}><I name="lock-fill" style={{ fontSize: 10 }} /> Full document opens after device unlock</p>
            </div>
          </div>
        </div>

        <SectionLabel>Details</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Category</span><span className="v">{meta.title}</span></div>
          <div className="kv"><span className="k">Source</span><span className="v">{source}</span></div>
          <div className="kv"><span className="k">Added</span><span className="v">{date}</span></div>
          <div className="kv"><span className="k">Format</span><span className="v">PDF · OCR indexed</span></div>
        </div>

        <div style={{ display: 'flex', gap: 8 }}>
          <MButton variant="primary" block icon="share" onClick={() => nav.push('share', { what: title })}>Share with a doctor</MButton>
          <MButton variant="secondary" icon="download" ariaLabel="Download PDF" onClick={() => nav.toast('PDF saved to your device', 'download')} />
        </div>
      </div>
    </React.Fragment>
  );
}

// ── Unified activity feed ─────────────────────────────────────────────
function ScreenActivity({ nav }) {
  const { ACTIVITY } = window.DB;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Activity" trailing={<MIconBtn icon="clock-history" onClick={() => nav.push('accessLog')} ariaLabel="Access log" />} />
      <div className="scroll">
        <p className="muted" style={{ fontSize: 13, margin: '0 0 12px' }}>Everything that happened across your care — newest first.</p>
        <MList>
          {ACTIVITY.map((a, i) => (
            <MRow key={i} icon={a.icon} iconTone={a.tone} title={a.title} sub={`${a.sub} · ${a.when}`}
              chev={!!a.go} onClick={a.go ? () => nav.push(...a.go) : undefined} />
          ))}
        </MList>
        <div className="spacer-16" />
        <MButton variant="secondary" block icon="clock-history" onClick={() => nav.push('accessLog')}>Who viewed my records</MButton>
      </div>
    </React.Fragment>
  );
}

// ── Access log (who saw what) ─────────────────────────────────────────
function ScreenAccessLog({ nav }) {
  const { ACCESS_LOG } = window.DB;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Access log" />
      <div className="scroll">
        <MBanner tone="success" title="Every view is recorded">Who opened your records, when, and under which consent.</MBanner>
        <div className="spacer-12" />
        <MList>
          {ACCESS_LOG.map((e, i) => (
            <div key={i} className="m-list-row" style={{ alignItems: 'flex-start' }}>
              <Avatar tone={e.tone} size={40} radius={13}>{e.initials}</Avatar>
              <div className="meta">
                <p className="t">{e.who}</p>
                <p className="s">{e.what}</p>
                <p className="s" style={{ fontSize: 12, marginTop: 3 }}>{e.org} · {e.when}</p>
                <span className="hi-chip below" style={{ fontSize: 12, padding: '3px 9px' }}><I name="shield-check" aria-hidden="true" />{e.via}</span>
              </div>
            </div>
          ))}
        </MList>
        <div className="spacer-16" />
        <div className="btn-pair">
          <MButton variant="secondary" icon="shield-check" onClick={() => nav.push('abhaConsent')}>Manage consents</MButton>
          <MButton variant="secondary" icon="flag-fill" onClick={() => nav.push('supportChat', { topic: 'Report record access' })}>Report access</MButton>
        </div>
        <p className="muted center" style={{ fontSize: 12, margin: '10px 0 0', lineHeight: 1.5 }}>Don’t recognise an entry? Report it and we’ll investigate with the facility.</p>
        <div className="spacer-16" />
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenRecGroup, ScreenRecordDetail, ScreenActivity, ScreenAccessLog });

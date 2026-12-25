// screens_pharmacy.jsx — the medicine ordering flow:
//   pharmacy (hub) → refillCart → pharmacyPick → pharmacyCheckout →
//   orderDone → orderTrack, plus the orders history list.

const { useState, useEffect, useRef } = React;

const rupees = (n) => '₹' + Math.round(n).toLocaleString('en-IN');
const priceFor = (id) => (window.DB.MED_PRICES || {})[id] || 120;
const genFor = (id) => (window.DB.GENERICS || {})[id];
const effPriceFor = (id, gens) => (gens && gens.indexOf(id) >= 0 && genFor(id)) ? genFor(id).price : priceFor(id);
// Prescription-only (Schedule H / H1) vs over-the-counter — shown on every cart line.
const RX_ONLY = { 1: true, 2: true, 4: true, 5: true, 6: true, 8: true };
const rxOnly = (id) => !!RX_ONLY[id];
const SR = { position: 'absolute', width: 1, height: 1, overflow: 'hidden', clip: 'rect(0 0 0 0)', whiteSpace: 'nowrap' };
const formLabel = (r) => (((window.DB.MED_TYPES || []).find(t => t.id === r.type)) || {}).label || r.type;

// ── Pharmacy hub ──────────────────────────────────────────────────────
function ScreenPharmacy({ nav }) {
  const { RX, ORDERS, PHARMACIES, medTypeImg } = window.DB;
  const low = RX.filter(r => r.active && r.left <= (r.refillAt || 1));
  const live = ORDERS.find(o => o.active);
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Pharmacy" trailing={<MIconBtn icon="clock-history" onClick={() => nav.push('orders')} ariaLabel="Order history" />} />
      <div className="scroll">
        {/* live order */}
        {live && (
          <button className="card-soft tap" style={{ width: '100%', textAlign: 'left', border: '1.5px solid var(--emd-success)', marginBottom: 14 }} onClick={() => nav.push('orderTrack', { id: live.id })}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <span className="ico tone-green" style={{ width: 44, height: 44, borderRadius: 13, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 19, flexShrink: 0 }}><I name="truck-front-fill" /></span>
              <div style={{ flex: 1, minWidth: 0 }}>
                <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, margin: 0, color: 'var(--fg-1)' }}>{live.status}</p>
                <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{live.eta} · {live.items.length} items · {live.pharmacy}</p>
              </div>
              <MStatus tone="green">Live</MStatus>
            </div>
            <div style={{ display: 'flex', gap: 4, marginTop: 12 }}>
              {live.steps.map((_, i) => (
                <span key={i} style={{ flex: 1, height: 4, borderRadius: 4, background: i <= live.stage ? 'var(--emd-success)' : 'var(--bg-3)' }} />
              ))}
            </div>
          </button>
        )}

        {/* refills due */}
        {low.length > 0 && (
          <React.Fragment>
            <SectionLabel action="Order all" onAction={() => nav.push('refillCart')}>Refills due</SectionLabel>
            <MList style={{ marginBottom: 14 }}>
              {low.map(r => (
                <MRow key={r.id} leading={<Thiing src={medTypeImg(r.type)} size={38} />} title={`${r.name} ${r.dose}`}
                  sub={r.left === 0 ? 'Out of stock' : `${r.left} left · ~${r.left} days`}
                  right={<MStatus tone={r.left === 0 ? 'red' : 'amber'} dot={false}>{genFor(r.id) ? `from ${rupees(genFor(r.id).price)}` : rupees(priceFor(r.id))}</MStatus>}
                  onClick={() => nav.push('refillCart', { add: r.id })} />
              ))}
            </MList>
          </React.Fragment>
        )}

        <SectionLabel>Order medicines</SectionLabel>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: 8, marginBottom: 14 }}>
          {[
            ['assets/thiings-capsule.png', 'Refill my meds', `${RX.filter(r => r.active).length} active`, () => nav.push('refillCart')],
            ['assets/thiings-scan.png', 'Upload prescription', 'New medicines', () => nav.push('upload')],
            ['assets/thiings-pillbottle.png', 'Search medicines', 'Price & availability', () => nav.push('search', { scope: 'med' })],
            ['assets/thiings-supplement.png', 'Wellness & OTC', 'Vitamins, devices', () => nav.push('search', { scope: 'med' })],
          ].map(([img, t, s, go]) => (
            <button key={t} className="abha-qa-tile" onClick={go}>
              <span style={{ width: 34, height: 34, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><img src={img} alt="" style={{ width: 32, height: 32, objectFit: 'contain' }} /></span>
              <div style={{ minWidth: 0 }}><p className="qa-t">{t}</p><p className="qa-s">{s}</p></div>
            </button>
          ))}
        </div>

        <SectionLabel action="Map" onAction={() => nav.toast('Opening pharmacy map', 'geo-alt-fill')}>Nearby pharmacies</SectionLabel>
        <MList style={{ marginBottom: 14 }}>
          {PHARMACIES.filter(p => p.distance).slice(0, 3).map(p => (
            <MRow key={p.id} leading={<span className={`ico tone-${p.tone}`}><I name="shop" /></span>} title={p.name} sub={`${p.branch} · ${p.distance}`}
              trailing={p.badge || ''} onClick={() => nav.push('refillCart', { pharmacy: p.id })} />
          ))}
        </MList>

        <MBanner tone="info" title="Prescriptions attach automatically">A registered pharmacist verifies them before dispatch. Sold by licensed pharmacies.</MBanner>
      </div>
    </React.Fragment>
  );
}

// ── Refill cart ───────────────────────────────────────────────────────
function ScreenRefillCart({ nav, params }) {
  const { RX, medTypeImg, supplyUnit } = window.DB;
  const active = RX.filter(r => r.active);
  // Due (or explicitly added) items lead and are preselected; everything else
  // stays behind an explicit "Add more" so the default cart is only what's urgent.
  const dueHere = (r) => r.left <= (r.refillAt || 1) || (params && params.add === r.id);
  const urgent = active.filter(dueHere);
  const rest = active.filter(r => !dueHere(r));
  const [showAll, setShowAll] = useState(urgent.length === 0);
  const [picked, setPicked] = useState(() => new Set(urgent.map(r => r.id)));
  const [gens, setGens] = useState(() => {
    const s = new Set();
    if (params && params.generic && params.add && genFor(params.add)) s.add(params.add);
    return s;
  });
  const [genInfo, setGenInfo] = useState(false);
  // Every substitution goes through the shared "Review this substitution" sheet;
  // the cart only changes after Confirm. Reverting to the prescribed product is
  // not a substitution and stays immediate.
  const [subFor, setSubFor] = useState(null);
  const swapRefs = useRef({});
  const closeSub = () => { const id = subFor && subFor.id; setSubFor(null); setTimeout(() => { const el = swapRefs.current[id]; el && el.focus(); }, 0); };
  const toggle = (id) => setPicked(s => { const n = new Set(s); n.has(id) ? n.delete(id) : n.add(id); return n; });
  const applyGen = (id) => setGens(s => { if (s.has(id)) return s; const n = new Set(s); n.add(id); return n; });   // idempotent
  const revertGen = (id) => setGens(s => { if (!s.has(id)) return s; const n = new Set(s); n.delete(id); return n; });
  const gensArr = Array.from(gens);
  const chosen = active.filter(r => picked.has(r.id));
  const subtotal = chosen.reduce((a, r) => a + effPriceFor(r.id, gensArr), 0);
  const saved = chosen.reduce((a, r) => a + (gens.has(r.id) && genFor(r.id) ? priceFor(r.id) - genFor(r.id).price : 0), 0);
  const renderMed = (r) => {
            const on = picked.has(r.id);
            const low = r.left <= (r.refillAt || 1);
            const g = genFor(r.id);
            const isGen = g && gens.has(r.id);
            const pct = g ? Math.round((1 - g.price / priceFor(r.id)) * 100) : 0;
            return (
              <div key={r.id} className="card-soft" style={{ padding: 0, overflow: 'hidden', border: `1.5px solid ${on ? 'var(--action)' : 'var(--border-1)'}` }}>
                <button style={{ display: 'flex', gap: 12, alignItems: 'center', width: '100%', textAlign: 'left', border: 0, background: 'transparent', padding: '13px 14px', cursor: 'pointer', font: 'inherit' }} onClick={() => toggle(r.id)}>
                  <Thiing src={medTypeImg(r.type)} size={40} />
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, margin: 0, color: 'var(--fg-1)', display: 'flex', alignItems: 'center', gap: 6, flexWrap: 'wrap' }}>
                      {isGen ? g.name : r.name}
                      {!isGen && <span style={{ color: 'var(--fg-muted)', fontWeight: 500, fontSize: 12.5 }}>{r.dose}</span>}
                      <span className={`rx-tag ${rxOnly(r.id) ? '' : 'otc'}`} title={rxOnly(r.id) ? 'Prescription required' : 'No prescription needed'}>{rxOnly(r.id) ? 'Rx' : 'OTC'}<span style={SR}>{rxOnly(r.id) ? ' — prescription required' : ' — no prescription needed'}</span></span>
                      {isGen && <span className="m-status green" style={{ fontSize: 11, padding: '2px 7px' }}>Generic</span>}
                    </p>
                    <p style={{ fontSize: 12, color: isGen ? 'var(--fg-muted)' : low ? 'var(--warn-fg)' : 'var(--fg-muted)', fontWeight: !isGen && low ? 600 : 400, margin: '2px 0 0' }}>
                      {isGen ? `Same salt · ${g.maker} · pack of ${r.qty} ${supplyUnit(r.type)}` : `${formLabel(r)} · pack of ${r.qty} ${supplyUnit(r.type)} · ${low ? `only ${r.left} left` : `${r.left} left`}`}
                    </p>
                  </div>
                  <div style={{ textAlign: 'right', flexShrink: 0 }}>
                    <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 14, margin: 0, color: 'var(--fg-1)' }}>{rupees(effPriceFor(r.id, gensArr))}</p>
                    {isGen && <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '1px 0 0', textDecoration: 'line-through' }}>{rupees(priceFor(r.id))}</p>}
                  </div>
                  <span style={{ width: 22, height: 22, borderRadius: 7, border: `2px solid ${on ? 'var(--action)' : 'var(--border-2)'}`, background: on ? 'var(--action)' : 'transparent', color: '#fff', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 12, flexShrink: 0 }}>{on && <I name="check-lg" />}</span>
                </button>
                {g && (
                  <button ref={el => swapRefs.current[r.id] = el} onClick={() => isGen ? revertGen(r.id) : setSubFor(r)} aria-haspopup={isGen ? undefined : 'dialog'} style={{ width: '100%', border: 0, borderTop: '1px dashed var(--border-1)', background: isGen ? 'transparent' : 'rgba(22,163,74,.08)', color: isGen ? 'var(--fg-muted)' : 'var(--success-fg)', fontWeight: 700, fontSize: 12, padding: '5px 14px', minHeight: 44, cursor: 'pointer', display: 'flex', alignItems: 'center', gap: 7, fontFamily: 'var(--font-body)' }}>
                    <I name="arrow-repeat" style={{ fontSize: 13 }} />
                    {isGen ? `Back to ${r.name} · ${rupees(priceFor(r.id))}` : `Review swap to generic — ${g.name.split(' (')[0]} · save ${pct}%`}
                  </button>
                )}
              </div>
            );
  };
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Refill cart" trailing={<span style={{ fontSize: 12.5, fontWeight: 700, color: 'var(--fg-muted)' }}>1 / 3</span>} />
      <div className="scroll">
        <p className="muted" style={{ fontSize: 13, margin: '0 0 12px' }}>Refills due are already in — one full pack each, as prescribed.</p>
        <div className="stack-10">{urgent.map(renderMed)}</div>
        {rest.length > 0 && (showAll ? (
          <React.Fragment>
            <div className="spacer-16" />
            <SectionLabel>Not due yet</SectionLabel>
            <div className="stack-10">{rest.map(renderMed)}</div>
          </React.Fragment>
        ) : (
          <React.Fragment>
            <div className="spacer-12" />
            <button className="disclose-btn" aria-expanded={false} onClick={() => setShowAll(true)}>
              <I name="plus-lg" /> Add more medicines
              <span className="end">{rest.length} not due yet <I name="chevron-down" /></span>
            </button>
          </React.Fragment>
        ))}

        <div className="spacer-16" />
        <div className="card-soft" style={{ marginBottom: 12 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <span style={{ fontSize: 13, color: 'var(--fg-muted)' }}>{chosen.length} item{chosen.length === 1 ? '' : 's'} · prescriptions attach automatically</span>
            <span style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 17, color: 'var(--fg-1)' }}>{rupees(subtotal)}</span>
          </div>
          {saved > 0 && (
            <div style={{ marginTop: 9, paddingTop: 9, borderTop: '1px solid var(--border-1)' }}>
              <button onClick={() => setGenInfo(true)} style={{ border: 0, background: 'transparent', padding: 0, cursor: 'pointer', fontSize: 12, color: 'var(--emd-success)', fontWeight: 700, display: 'inline-flex', alignItems: 'center', gap: 5, fontFamily: 'var(--font-body)' }}>
                <I name="patch-check-fill" /> You save {rupees(saved)} with generics · how it works
              </button>
            </div>
          )}
        </div>
        <MButton variant="primary" block iconRight="arrow-right" onClick={() => nav.push('pharmacyPick', { items: Array.from(picked), gens: gensArr, pharmacy: params && params.pharmacy })}
          style={{ opacity: chosen.length ? 1 : .5, pointerEvents: chosen.length ? 'auto' : 'none' }}>
          Choose pharmacy · {rupees(subtotal)}
        </MButton>
      </div>

      {subFor && (() => {
        const g = genFor(subFor.id) || {};
        const old = priceFor(subFor.id);
        const diff = g.price != null ? old - g.price : null;
        const pack = `${subFor.qty} ${supplyUnit(subFor.type)}`;
        return (
          <MedConfirmSheet nav={nav} rx={subFor} kind="substitution" onClose={closeSub}
            onConfirm={() => applyGen(subFor.id)}
            extras={[
              ['Pack', pack, pack, null],
              ['Price', rupees(old), g.price != null ? rupees(g.price) : null, null],
              ['Difference', '—', diff != null ? `−${rupees(diff)} on this item` : null, null],
            ]} />
        );
      })()}

      {genInfo && (
        <BottomSheet title="How generic swaps work" sub="A generic contains the exact same salt, strength and dose as the branded pack — at a lower price." onClose={() => setGenInfo(false)}>
          <MList>
            <MRow icon="capsule" iconTone="green" title="Same medicine" sub="Identical active ingredient & dosage" chev={false} />
            <MRow icon="patch-check-fill" iconTone="blue" title="Equivalence has to be on record" sub="Swaps need an approved-equivalence record — authority, ID, effective date and source" chev={false} />
            <MRow icon="person-check-fill" iconTone="purple" title="Pharmacist verified" sub="Every substitution is checked before dispatch" chev={false} />
            <MRow icon="bell-fill" iconTone="amber" title="Your doctor is notified" sub="The swap is noted in your prescription history" chev={false} />
          </MList>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

// ── Pharmacy picker ───────────────────────────────────────────────────
function ScreenPharmacyPick({ nav, params }) {
  const { PHARMACIES, RX } = window.DB;
  const items = (params && params.items) || [];
  const gens = (params && params.gens) || [];
  const subtotal = items.reduce((a, id) => a + effPriceFor(id, gens), 0);
  const [mode, setMode] = useState('delivery');
  const [pick, setPick] = useState((params && params.pharmacy) || 'apollo');
  const list = PHARMACIES.filter(p => mode === 'delivery' ? p.delivery : p.pickup);
  const chosen = PHARMACIES.find(p => p.id === pick) || PHARMACIES[0];
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Choose pharmacy" trailing={<span style={{ fontSize: 12.5, fontWeight: 700, color: 'var(--fg-muted)' }}>2 / 3</span>} />
      <div className="scroll">
        <MSeg options={[{ value: 'delivery', label: 'Home delivery' }, { value: 'pickup', label: 'Store pickup' }]} value={mode} onChange={(v) => { setMode(v); const first = PHARMACIES.find(p => v === 'delivery' ? p.delivery : p.pickup); if (first && !(PHARMACIES.find(p => p.id === pick) || {})[v === 'delivery' ? 'delivery' : 'pickup']) setPick(first.id); }} />
        <div className="spacer-12" />
        <div className="stack-10">
          {list.map(p => {
            const on = pick === p.id;
            const total = subtotal * p.priceFactor;
            return (
              <button key={p.id} className="card-soft tap" style={{ width: '100%', textAlign: 'left', border: `1.5px solid ${on ? 'var(--action)' : 'var(--border-1)'}` }} onClick={() => setPick(p.id)}>
                <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
                  <span className={`ico tone-${p.tone}`} style={{ width: 42, height: 42, borderRadius: 13, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 18, flexShrink: 0 }}><I name="shop" /></span>
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14.5, margin: 0, color: 'var(--fg-1)', display: 'flex', alignItems: 'center', gap: 7 }}>
                      {p.name}
                      {p.badge && <span className="hi-chip" style={{ padding: '2px 8px', fontSize: 12 }}>{p.badge}</span>}
                    </p>
                    <p style={{ fontSize: 12, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{p.branch}{p.distance ? ` · ${p.distance}` : ''} · ★ {p.rating}</p>
                  </div>
                  <div style={{ textAlign: 'right', flexShrink: 0 }}>
                    <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 15, margin: 0, color: 'var(--fg-1)' }}>{rupees(total)}</p>
                    <p style={{ fontSize: 12, color: 'var(--success-fg)', margin: '2px 0 0', fontWeight: 700 }}>{mode === 'delivery' ? p.eta : 'Ready in 20 min'}</p>
                  </div>
                </div>
              </button>
            );
          })}
        </div>
        <div className="spacer-16" />
        <MBanner tone="success" title="All items in stock">{chosen.name} confirmed all {items.length} a minute ago.</MBanner>
        <div className="spacer-12" />
        <MButton variant="primary" block iconRight="arrow-right" onClick={() => nav.push('pharmacyCheckout', { items, gens, pharmacy: pick, mode })}>
          Continue · {chosen.name}
        </MButton>
      </div>
    </React.Fragment>
  );
}

// ── Checkout ──────────────────────────────────────────────────────────
const RX_PAY = [
  { id: 'upi',  icon: 'phone-fill',               tone: 'green', t: 'UPI', s: 'GPay, PhonePe, BHIM' },
  { id: 'card', icon: 'credit-card-2-front-fill', tone: 'blue',  t: 'Card', s: 'Visa, Mastercard, RuPay' },
  { id: 'cod',  icon: 'cash-coin',                tone: 'amber', t: 'Cash', s: 'Pay the rider' },
];

function ScreenPharmacyCheckout({ nav, params }) {
  const { PHARMACIES, RX, medTypeImg, USER } = window.DB;
  const items = (params && params.items) || [];
  const gens = (params && params.gens) || [];
  const mode = (params && params.mode) || 'delivery';
  const ph = PHARMACIES.find(p => p.id === (params && params.pharmacy)) || PHARMACIES[0];
  const meds = items.map(id => RX.find(r => r.id === id)).filter(Boolean);
  const subtotal = items.reduce((a, id) => a + effPriceFor(id, gens), 0) * ph.priceFactor;
  const saved = gens.reduce((a, id) => { const g = genFor(id); return a + (g && items.indexOf(id) >= 0 ? (priceFor(id) - g.price) * ph.priceFactor : 0); }, 0);
  const deliveryFee = mode === 'delivery' ? (subtotal >= 500 ? 0 : 25) : 0;
  const discount = Math.round(subtotal * 0.10);
  const total = Math.round(subtotal + deliveryFee - discount);
  const [slot, setSlot] = useState('Today, 6–8 PM');
  const [addr, setAddr] = useState('home');
  const [addrOpen, setAddrOpen] = useState(false);
  const [method, setMethod] = useState('upi');
  const [itemsOpen, setItemsOpen] = useState(false);
  // Payment is a state machine with ONE idempotency ref for the whole checkout:
  // every retry re-sends the same ref, so a repeat attempt can never create a
  // second order or charge. Nothing exists until success; offline fails closed.
  const [phase, setPhase] = useState('idle'); // idle | placing | pending | failed
  const [failWhy, setFailWhy] = useState(null); // 'offline' | 'timeout'
  const attemptRef = useRef(0);
  const orderRef = useRef('EMD-' + (1000 + Math.floor(Math.random() * 9000))).current;
  const doneRef = useRef(false);
  const timers = useRef([]);
  useEffect(() => () => timers.current.forEach(clearTimeout), []);
  const later = (fn, ms) => timers.current.push(setTimeout(fn, ms));
  const succeed = () => {
    if (doneRef.current) return; // single flight — a stray timer can't double-place
    doneRef.current = true;
    nav.replace('orderDone', {
      total, pharmacy: ph.name, mode, slot, method, ref: orderRef,
      eta: mode === 'pickup' ? 'Ready in 20 min' : slot,
      items: meds.map(r => { const g = gens.indexOf(r.id) >= 0 && genFor(r.id); return [g ? g.name : `${r.name} ${r.dose}`, g ? 'Generic · same salt' : `pack of ${r.qty}`, rupees((g ? g.price : priceFor(r.id)) * ph.priceFactor)]; }),
    });
  };
  const startPay = () => {
    if (doneRef.current || phase === 'placing' || phase === 'pending') return;
    if (window.NetSim.offline) { setFailWhy('offline'); setPhase('failed'); return; } // fail closed — nothing created, nothing charged
    attemptRef.current += 1;
    setFailWhy(null); setPhase('placing');
    later(() => {
      if (doneRef.current) return;
      if (method === 'cod') return succeed();
      setPhase('pending');
      if (method === 'upi' && attemptRef.current === 1) later(() => { if (!doneRef.current) { setFailWhy('timeout'); setPhase('failed'); } }, 4200);
      else later(succeed, 2400);
    }, 1100);
  };
  const pickMethod = (id) => { setMethod(id); if (phase === 'failed') { setPhase('idle'); setFailWhy(null); } };

  if (phase === 'placing' || phase === 'pending') {
    const pendingUpi = phase === 'pending' && method === 'upi';
    return (
      <div className="scroll" style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', minHeight: '100%' }} aria-live="polite">
        <div style={{ textAlign: 'center', maxWidth: 280 }}>
          <Ring value={72} size={110} stroke={9} color={phase === 'pending' ? 'var(--emd-warning)' : 'var(--emd-success)'} track="var(--bg-3)"><I name={phase === 'pending' ? (method === 'upi' ? 'phone-fill' : 'credit-card-2-front-fill') : 'bag-check-fill'} style={{ fontSize: 30, color: phase === 'pending' ? 'var(--emd-warning)' : 'var(--emd-success)' }} /></Ring>
          <h3 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 19, margin: '20px 0 6px' }}>{phase === 'placing' ? 'Placing your order…' : pendingUpi ? 'Approve in your UPI app' : 'Authorising your card…'}</h3>
          <p className="muted" style={{ fontSize: 13, margin: 0 }}>{rupees(total)} · {ph.name}</p>
          {phase === 'pending' && <p className="muted" style={{ fontSize: 11.5, margin: '14px 0 0', lineHeight: 1.5 }}>Ref {orderRef} — stay here, we’ll confirm automatically. Retries reuse this reference, so you can never be charged twice.</p>}
        </div>
      </div>
    );
  }

  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Checkout" trailing={<span style={{ fontSize: 12.5, fontWeight: 700, color: 'var(--fg-muted)' }}>3 / 3</span>} />
      <div className="scroll">
        {/* deliver to */}
        {mode === 'delivery' ? (
          <button className="method-card" style={{ marginBottom: 12 }} onClick={() => setAddrOpen(true)}>
            <span className="ico tone-blue mc-ico"><I name={addr === 'home' ? 'house-fill' : 'building-fill'} /></span>
            <div style={{ flex: 1, minWidth: 0 }}>
              <p className="mc-t">Deliver to {addr === 'home' ? 'Home' : 'Office'}</p>
              <p className="mc-s" style={{ whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{addr === 'home' ? USER.address : 'WeWork Galaxy, Residency Rd, Bengaluru 560025'}</p>
            </div>
            <span style={{ fontSize: 12.5, fontWeight: 700, color: 'var(--action-text)', flexShrink: 0 }}>Change</span>
          </button>
        ) : (
          <div className="method-card" style={{ marginBottom: 12, cursor: 'default' }}>
            <span className={`ico tone-${ph.tone} mc-ico`}><I name="shop" /></span>
            <div style={{ flex: 1 }}><p className="mc-t">Pickup · {ph.name}</p><p className="mc-s">{ph.branch} · show the OTP at the counter</p></div>
          </div>
        )}

        {mode === 'delivery' && (
          <React.Fragment>
            <SectionLabel>Delivery slot</SectionLabel>
            <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', marginBottom: 14 }}>
              {['Today, 6–8 PM', 'Today, 8–10 PM', 'Tomorrow, 8–10 AM'].map(s => <MChip key={s} active={slot === s} onClick={() => setSlot(s)}>{s}</MChip>)}
            </div>
          </React.Fragment>
        )}

        <SectionLabel>Items · {ph.name}</SectionLabel>
        <div className="card-soft" style={{ padding: 0, overflow: 'hidden', marginBottom: 14 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 4, padding: '4px 8px 4px 14px' }}>
            <button onClick={() => setItemsOpen(o => !o)} aria-expanded={itemsOpen} style={{ flex: 1, minWidth: 0, display: 'flex', alignItems: 'center', gap: 11, border: 0, background: 'transparent', textAlign: 'left', cursor: 'pointer', padding: '9px 0', minHeight: 52, font: 'inherit' }}>
              <Thiing src="assets/thiings-capsule.png" size={32} />
              <span style={{ flex: 1, minWidth: 0 }}>
                <span style={{ display: 'block', fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 14, color: 'var(--fg-1)' }}>{meds.length} medicine{meds.length === 1 ? '' : 's'} · reviewed in cart</span>
                <span style={{ display: 'block', fontSize: 12, color: 'var(--fg-muted)', marginTop: 2, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{meds.map(r => { const g = gens.indexOf(r.id) >= 0 && genFor(r.id); return g ? g.name.split(' (')[0] : r.name; }).join(', ')}</span>
              </span>
              <I name={itemsOpen ? 'chevron-up' : 'chevron-down'} style={{ color: 'var(--fg-muted)', fontSize: 13 }} />
            </button>
            <button onClick={() => nav.popTo('refillCart')} style={{ border: 0, background: 'transparent', color: 'var(--action-text)', fontWeight: 700, fontSize: 12.5, cursor: 'pointer', fontFamily: 'var(--font-body)', minHeight: 44, minWidth: 44, flexShrink: 0, padding: '0 6px' }}>Edit</button>
          </div>
          {itemsOpen && meds.map(r => {
            const g = gens.indexOf(r.id) >= 0 && genFor(r.id);
            return (
              <div key={r.id} style={{ display: 'flex', alignItems: 'center', gap: 11, padding: '11px 14px', borderTop: '1px solid var(--border-1)' }}>
                <Thiing src={medTypeImg(r.type)} size={32} />
                <div style={{ flex: 1, minWidth: 0 }}>
                  <p style={{ fontFamily: 'var(--font-display)', fontWeight: 700, fontSize: 13.5, margin: 0, color: 'var(--fg-1)' }}>{g ? g.name : `${r.name} ${r.dose}`}</p>
                  <p style={{ fontSize: 11.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{g ? `Generic · same salt · ${g.maker}` : `Pack of ${r.qty} · Rx on file`}</p>
                </div>
                <span style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 13.5, color: 'var(--fg-1)', flexShrink: 0 }}>{rupees((g ? g.price : priceFor(r.id)) * ph.priceFactor)}</span>
              </div>
            );
          })}
        </div>

        {saved > 0 && (
          <React.Fragment>
            <MBanner tone="success" title={`Saving ${rupees(saved)} with generics`}>Same salt and strength — the pharmacist verifies each substitution before dispatch.</MBanner>
            <div className="spacer-12" />
          </React.Fragment>
        )}

        <SectionLabel>Bill</SectionLabel>
        <div className="card-soft" style={{ marginBottom: 14 }}>
          <div className="kv"><span className="k">Items</span><span className="v">{rupees(subtotal)}</span></div>
          <div className="kv"><span className="k">Delivery</span><span className="v">{deliveryFee === 0 ? 'Free' : rupees(deliveryFee)}</span></div>
          <div className="kv benefit"><span className="k">Star Health Rx benefit (10%)</span><span className="v">− {rupees(discount)}</span></div>
          <div className="kv" style={{ borderTop: '1px solid var(--border-1)', paddingTop: 10, marginTop: 4 }}>
            <span className="k" style={{ color: 'var(--fg-1)', fontWeight: 700 }}>Total</span>
            <span className="v" style={{ fontSize: 17, fontFamily: 'var(--font-display)', fontWeight: 800 }}>{rupees(total)}</span>
          </div>
        </div>

        <SectionLabel>Pay with</SectionLabel>
        <div className="gl-pay" role="group" aria-label="Payment method" style={{ marginBottom: 14 }}>
          {RX_PAY.filter(m => m.id !== 'cod' || mode === 'delivery').map(m => (
            <button key={m.id} className="method-card" style={{ borderColor: method === m.id ? 'var(--action)' : undefined, borderWidth: method === m.id ? 1.5 : undefined, borderStyle: 'solid' }} onClick={() => pickMethod(m.id)}>
              <span className={`ico tone-${m.tone} mc-ico`}><I name={m.icon} /></span>
              <div style={{ flex: 1 }}><p className="mc-t">{m.t}</p><p className="mc-s">{m.s}</p></div>
              <span style={{ width: 22, height: 22, borderRadius: '50%', border: `2px solid ${method === m.id ? 'var(--action)' : 'var(--border-2)'}`, background: method === m.id ? 'var(--action)' : 'transparent', color: '#fff', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 11, flexShrink: 0 }}>{method === m.id && <I name="check-lg" />}</span>
            </button>
          ))}
        </div>

        {phase === 'failed' && (
          <React.Fragment>
            <MBanner tone="error" title={failWhy === 'offline' ? 'You’re offline — nothing was placed' : 'Payment not completed'}>
              {failWhy === 'offline'
                ? 'No order was created and nothing was charged. Reconnect and retry — the same order is sent once.'
                : `The UPI request wasn’t approved in time. Nothing was charged and no order was created. Retry reuses ref ${orderRef} — it can never charge you twice — or pick another payment method above.`}
            </MBanner>
            <div className="spacer-12" />
          </React.Fragment>
        )}
        <MButton variant="primary" block icon={phase === 'failed' ? 'arrow-repeat' : 'bag-check-fill'} onClick={startPay}>
          {phase === 'failed' ? `Retry · ${rupees(total)}` : method === 'cod' ? `Place order · ${rupees(total)} on delivery` : `Pay ${rupees(total)} & place order`}
        </MButton>
        <div className="card-soft" style={{ marginTop: 14 }}>
          <p className="micro" style={{ margin: '0 0 2px' }}>Sold and dispatched by</p>
          <div className="kv"><span className="k">Pharmacy</span><span className="v">{ph.name} · {ph.branch}</span></div>
          <div className="kv"><span className="k">Drug licence</span><span className="v"><span className="ph-fill">Licence no. from pharmacy</span></span></div>
          <div className="kv"><span className="k">Pharmacist</span><span className="v"><span className="ph-fill">Name · registration no.</span></span></div>
        </div>
        <p className="legal-foot">MRP incl. all taxes · pharmacist-verified before dispatch · no Schedule X or NDPS medicines</p>
      </div>

      {addrOpen && (
        <BottomSheet title="Deliver to" onClose={() => setAddrOpen(false)}>
          <div className="stack-10">
            {[['home', 'house-fill', 'Home', USER.address], ['office', 'building-fill', 'Office', 'WeWork Galaxy, Residency Rd, Bengaluru 560025']].map(([id, icon, t, s]) => (
              <button key={id} className="method-card" style={{ borderColor: addr === id ? 'var(--action)' : undefined, borderStyle: 'solid' }} onClick={() => { setAddr(id); setAddrOpen(false); }}>
                <span className="ico tone-blue mc-ico"><I name={icon} /></span>
                <div style={{ flex: 1, minWidth: 0 }}><p className="mc-t">{t}</p><p className="mc-s">{s}</p></div>
                {addr === id && <I name="check-circle-fill" style={{ color: 'var(--action)', flexShrink: 0 }} />}
              </button>
            ))}
          </div>
        </BottomSheet>
      )}
    </React.Fragment>
  );
}

// ── Order placed ──────────────────────────────────────────────────────
function ScreenOrderDone({ nav, params }) {
  const p = params || {};
  return (
    <div className="scroll" style={{ padding: '40px 22px', display: 'flex', flexDirection: 'column', minHeight: '100%' }}>
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', textAlign: 'center' }}>
        <div style={{ width: 100, height: 100, borderRadius: '50%', background: 'rgba(22,163,74,.12)', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', animation: 'enterFade .4s ease' }}>
          <I name="bag-check-fill" style={{ fontSize: 44, color: 'var(--emd-success)' }} />
        </div>
        <h2 style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 23, margin: '20px 0 8px' }}>Order placed!</h2>
        <p className="muted" style={{ fontSize: 14, maxWidth: 270, lineHeight: 1.5 }}>
          {p.pharmacy || 'The pharmacy'} is verifying your prescription. {p.mode === 'pickup' ? 'We\u2019ll ping you when it\u2019s ready.' : `Arriving ${p.slot || 'today'}.`}
        </p>
        <div className="card-soft" style={{ width: '100%', marginTop: 20, textAlign: 'left' }}>
          <div className="kv"><span className="k">Items</span><span className="v">{(p.items || []).length} medicines</span></div>
          <div className="kv"><span className="k">{p.mode === 'pickup' ? 'Pickup' : 'Delivery'}</span><span className="v">{p.eta || 'Today'}</span></div>
          <div className="kv"><span className="k">Paid</span><span className="v">{p.method === 'cod' ? `${rupees(p.total || 0)} on delivery` : rupees(p.total || 0)}</span></div>
          {p.ref && <div className="kv"><span className="k">Order ref</span><span className="v">{p.ref}</span></div>}
        </div>
      </div>
      <div className="stack-10">
        <MButton variant="primary" block icon="truck-front-fill" onClick={() => nav.replace('orderTrack', { fresh: true, ...p })}>Track order</MButton>
        <MButton variant="ghost" block onClick={() => nav.reset('home')}>Back to home</MButton>
      </div>
    </div>
  );
}

// ── Order tracking ────────────────────────────────────────────────────
function ScreenOrderTrack({ nav, params }) {
  const { ORDERS } = window.DB;
  const o = (params && params.fresh)
    ? { id: 'new', pharmacy: params.pharmacy || 'Apollo Pharmacy', branch: '', status: 'Verifying prescription', stage: 1, eta: params.eta || 'Today', total: rupees(params.total || 0), tone: 'green', partner: 'Assigning…', vehicle: '', otp: '4471',
        items: params.items || [], steps: [['Order placed', 'Just now'], ['Prescription verified', '~5 min'], ['Packed at store', '—'], ['Out for delivery', '—'], ['Delivered', '—']] }
    : (ORDERS.find(x => x.id === (params && params.id)) || ORDERS[0]);
  const delivered = o.stage >= o.steps.length;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Track order" trailing={<MIconBtn icon="question-circle" onClick={() => nav.push('supportChat', { topic: 'Pharmacy order' })} />} />
      <div className="scroll">
        <div className="card-soft" style={{ marginBottom: 12 }}>
          <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
            <span className={`ico tone-${delivered ? 'gray' : 'green'}`} style={{ width: 46, height: 46, borderRadius: 14, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', fontSize: 20, flexShrink: 0 }}><I name={delivered ? 'check2-circle' : 'truck-front-fill'} /></span>
            <div style={{ flex: 1, minWidth: 0 }}>
              <p style={{ fontFamily: 'var(--font-display)', fontWeight: 800, fontSize: 16, margin: 0, color: 'var(--fg-1)' }}>{o.status}</p>
              <p style={{ fontSize: 12.5, color: 'var(--fg-muted)', margin: '2px 0 0' }}>{o.eta} · {o.pharmacy}</p>
            </div>
            {!delivered && <MStatus tone="green">Live</MStatus>}
          </div>
          <div style={{ marginTop: 14 }}><GSteps steps={o.steps.map(([w, t]) => [{ 'Order placed': 'Placed', 'Prescription verified': 'Rx verified', 'Packed at store': 'Packed', 'Out for delivery': 'On the way' }[w] || w, t])} at={o.stage} done={delivered} /></div>
        </div>

        {!delivered && o.stage >= 3 && (
          <div className="method-card" style={{ cursor: 'default', marginBottom: 12 }}>
            <Avatar tone="blue" size={42} radius={13}>{o.partner.split(' ').map(w => w[0]).join('').slice(0, 2)}</Avatar>
            <div style={{ flex: 1, minWidth: 0 }}><p className="mc-t">{o.partner}</p><p className="mc-s">{o.vehicle} · OTP <strong style={{ color: 'var(--fg-1)' }}>{o.otp}</strong></p></div>
            <MIconBtn icon="telephone-fill" variant="solid" onClick={() => nav.toast(`Calling ${o.partner.split(' ')[0]}…`, 'telephone-fill')} />
          </div>
        )}

        <SectionLabel>Items · {o.total}</SectionLabel>
        <MList style={{ marginBottom: 14 }}>
          {o.items.map(([name, sub, price], i) => (
            <MRow key={i} leading={<Thiing src="assets/thiings-capsule.png" size={34} />} title={name} sub={sub} trailingStrong={price} chev={false} />
          ))}
        </MList>

        <div style={{ display: 'flex', gap: 8 }}>
          <MButton variant="secondary" block icon="receipt" onClick={() => nav.toast('Invoice saved as PDF', 'download')}>Invoice</MButton>
          <MButton variant="secondary" block icon="chat-left-dots-fill" onClick={() => nav.push('supportChat', { topic: 'Pharmacy order' })}>Get help</MButton>
        </div>
      </div>
    </React.Fragment>
  );
}

// ── Order history ─────────────────────────────────────────────────────
function ScreenOrders({ nav }) {
  const { ORDERS } = window.DB;
  return (
    <React.Fragment>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="My orders" />
      <div className="scroll">
        <MList>
          {ORDERS.map(o => (
            <MRow key={o.id} leading={<span className={`ico tone-${o.active ? 'green' : 'gray'}`}><I name={o.active ? 'truck-front-fill' : 'bag-check-fill'} /></span>}
              title={`${o.items.length} item${o.items.length === 1 ? '' : 's'} · ${o.total}`} sub={`${o.pharmacy} · ${o.placed}`}
              trailingStrong={o.status} onClick={() => nav.push('orderTrack', { id: o.id })} />
          ))}
        </MList>
        <div className="spacer-16" />
        <MButton variant="secondary" block icon="arrow-repeat" onClick={() => nav.push('refillCart')}>Reorder refills</MButton>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { ScreenPharmacy, ScreenRefillCart, ScreenPharmacyPick, ScreenPharmacyCheckout, ScreenOrderDone, ScreenOrderTrack, ScreenOrders });

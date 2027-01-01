// screens_pharmacy.jsx: ordering medicines. pharmacy, refillCart, pharmacyPick, pharmacyCheckout, orderDone, orderTrack, and orders.

const { useState, useEffect, useRef } = React;

const rupees = (n) => '₹' + Math.round(n).toLocaleString('en-IN');
const priceFor = (id) => (window.DB.MED_PRICES || {})[id] || 120;
const genFor = (id) => (window.DB.GENERICS || {})[id];
const swapped = (id, gens) => (gens.includes(id) && switchAllowed(id) ? genFor(id) : null);   // a link or an old cart cannot bring in a switch that is not approved
const effPriceFor = (id, gens) => (swapped(id, gens) || { price: priceFor(id) }).price;
const sumFor = (ids, gens) => ids.reduce((a, id) => a + effPriceFor(id, gens), 0);
// Prescription only (Schedule H and H1)
const RX_ONLY = { 1: true, 2: true, 4: true, 5: true, 6: true, 8: true };
const rxOnly = (id) => !!RX_ONLY[id];
const onWay = (id) => window.DB.ORDERS.some(o => o.active && (o.ids || []).includes(id));   // ordered here and not delivered yet
const packOf = (r) => (r.qty ? `${r.qty}\u00a0${window.DB.supplyUnit(r.type)}` : 'one pack');
const countOf = (n, word) => `${n} ${word}${n === 1 ? '' : 's'}`;
const andList = (names) => new Intl.ListFormat('en-GB').format(names);
const lowerFirst = (s) => s.charAt(0).toLowerCase() + s.slice(1);
// one line of an order: [name, pack, price]
const orderLine = (r, gens, factor) => { const g = swapped(r.id, gens); return [g ? g.name : `${r.name} ${r.dose}`, packOf(r), rupees((g ? g.price : priceFor(r.id)) * factor)]; };

// Days left, only where one piece is one dose (tablet, capsule, patch). For liquids, inhalers and pens we show what is left and never assume a dose.
const daysLeft = (r) => {
  const a = window.DB.rxAdmin(r.id), perDay = /twice/i.test(r.freq) ? 2 : /once|^daily/i.test(r.freq) ? 1 : 0;
  return perDay && a.amount === 1 && /tablet|capsule|patch/.test(r.type) ? Math.floor(r.left / perDay) : null;
};
const leftOf = (r) => { const d = daysLeft(r); return d == null ? leftShort(r) : `${countOf(d, 'day')} left`; };

// ── Pharmacy: what runs out first ─────────────────────────────────────
function ScreenPharmacy({ nav }) {
  const { RX, ORDERS, PHARMACIES } = window.DB, [near, setNear] = useState(false);
  const soon = (r) => r.left / (r.refillAt || 1);   // how close it is to its own refill alert
  const meds = RX.filter(r => r.active).sort((a, b) => soon(a) - soon(b)), low = meds.filter(r => supplyLow(r) && !onWay(r.id)), first = meds[0];
  const live = ORDERS.find(o => o.active), shops = PHARMACIES.filter(p => p.distance);
  const ring = (r) => ({ obj: medPic(r), label: r.name, s: leftOf(r), value: r.left, max: r.qty, tone: r.left === 0 ? 'late' : supplyLow(r) ? 'watch' : 'done', aria: `${r.name}, ${leftOf(r)}. Order a refill`, onClick: () => nav.push('refillCart', { add: r.id }) });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Pharmacy" trailing={<MIconBtn icon="clock-history" ariaLabel="Your orders" onClick={() => nav.push('orders')} />} />
      <div className="scroll">
        {first ? <Dial size={200} value={first.left} max={first.qty} tone={first.left === 0 ? 'late' : supplyLow(first) ? 'watch' : 'done'} label={`${first.name} runs out first, ${supplyWords(first)}`}>
          <Obj name={medPic(first)} size={52} /><span className="t">{first.name}</span>
          <span className={`s ${first.left === 0 ? 'bad' : supplyLow(first) ? 'warn' : ''}`}>{leftShort(first)}</span>
        </Dial> : <StateEmpty obj="pillbottle" title="No medicines yet" actionLabel="Add a medicine" onAction={() => nav.push('rxNew')} />}
        {meds.length > 1 && <><SectionLabel action="All" onAction={() => nav.push('rx')}>Next to run out</SectionLabel><Rings items={meds.slice(1, 4).map(ring)} /></>}
        <div className="gap-l" />
        <Keys cols={3} items={[
          { obj: 'camera', label: 'Prescription', aria: 'Prescription, upload it', onClick: () => nav.push('upload') },
          { obj: 'pillbottle', label: 'Medicines', aria: 'Medicines, search all', onClick: () => nav.push('search', { scope: 'med' }) },
          { obj: 'shop', label: 'Near you', aria: 'Near you, pharmacies', onClick: () => setNear(true) },
        ]} />
        {live && <><div className="gap-l" /><Slab><MRow pic={live.stage >= 3 ? 'scooter' : 'bag'} title={orderState(live)} sub={etaWords(live)} onClick={() => nav.push('orderTrack', { id: live.id })} /></Slab></>}
        <div className="gap" />
        <MDisclosure label="Checked by a pharmacist"><p>Your prescriptions go with the order. A registered pharmacist checks them before dispatch. Sold by licensed pharmacies.</p></MDisclosure>
      </div>
      {first && <Foot><MButton block onClick={() => nav.push('refillCart')}>{low.length ? `Order ${countOf(low.length, 'refill')}` : 'Choose refills'}</MButton></Foot>}
      {near && (
        <BottomSheet title="Near you" onClose={() => setNear(false)} foot={<MButton variant="secondary" block icon="geo-alt" onClick={() => { setNear(false); nav.toast('Opening the map', 'geo-alt'); }}>Open the map</MButton>}>
          {shops.map(p => <MRow key={p.id} pic="shop" title={p.name} sub={p.branch} value={p.distance} chev onClick={() => { setNear(false); nav.push('refillCart', { pharmacy: p.id }); }} />)}
        </BottomSheet>
      )}
    </>
  );
}

// ── Cart, step 1 of 3 ─────────────────────────────────────────────────
// Cheaper generics. A swap only happens after the shared "Check this switch" sheet; going back to the prescribed product is immediate
function GenericSheet({ meds, gens, onReview, onRevert, onClose }) {
  return (
    <BottomSheet title="Cheaper generics" sub="None replaces yours without an approval record." onClose={onClose} foot={<MButton variant="quiet" block onClick={onClose}>Close</MButton>}>
      {meds.map(r => {
        const g = genFor(r.id), on = gens.includes(r.id);
        return <MRow key={r.id} pic={medPic(r)} title={on ? `Back to ${r.name}` : g.name.replace(' (generic)', '')} sub={on ? 'As prescribed' : `For ${r.name}, ${rupees(priceFor(r.id))}`} value={rupees(on ? priceFor(r.id) : g.price)} onClick={() => (on ? onRevert(r.id) : onReview(r))} />;
      })}
      <MDisclosure label="How switching works">
        <Points items={[
          ['pill', 'A generic should have the same active ingredient, strength and form, at a lower price.'],
          ['patch-check', 'We switch only with an approval record on file: who approved it, its number, date and source.'],
          ['person-check', 'A pharmacist checks every switch before dispatch.'],
          ['bell', 'Your doctor is told, and it is noted in your prescription history.'],
        ]} />
      </MDisclosure>
    </BottomSheet>
  );
}

// The cart as it was left. Coming back to it from payment finds every tick and swap unchanged
let cartDraft = null;

function ScreenRefillCart({ nav, params = {} }) {
  const { RX } = window.DB, active = RX.filter(r => r.active), due = active.filter(r => (supplyLow(r) && !onWay(r.id)) || params.add === r.id).map(r => r.id);
  // What is due (or was added on purpose) is listed and ticked. Everything else waits behind "Order more medicines"
  const kept = cartDraft && cartDraft.of === params ? cartDraft : {};
  const [listed, setListed] = useState(kept.listed || (due.length ? due : active.map(r => r.id))), [picked, setPicked] = useState(kept.picked || due);
  const [gens, setGens] = useState(kept.gens || (params.generic && genFor(params.add) && switchAllowed(params.add) ? [params.add] : []));
  const [sheet, setSheet] = useState(null), [review, setReview] = useState(null);
  const toggle = (id) => setPicked(p => (p.includes(id) ? p.filter(x => x !== id) : [...p, id]));
  const shown = listed.map(id => active.find(r => r.id === id)), rest = active.filter(r => !listed.includes(r.id)), chosen = active.filter(r => picked.includes(r.id));
  const total = sumFor(chosen.map(r => r.id), gens), withGen = shown.filter(r => genFor(r.id)), needRx = chosen.filter(r => rxOnly(r.id));
  const row = (r) => {
    const g = swapped(r.id, gens), pack = r.qty ? `pack\u00a0of\u00a0${r.qty}` : 'one\u00a0pack', price = rupees(effPriceFor(r.id, gens)), sub = g ? `For ${r.name}, ${pack}` : `${r.dose.replace(/ /g, '\u00a0')}, ${pack}`, name = g ? g.name : r.name;
    return <MRow key={r.id} pic={medPic(r)} title={name} sub={<>{sub}<br /><span className={supplyLow(r) ? 'warn' : ''}>{supplyWords(r)}</span></>} value={price} picked={picked.includes(r.id)} square onClick={() => toggle(r.id)} ariaLabel={`${name} ${sub} ${price}, ${supplyWords(r)}${rxOnly(r.id) ? ', needs a prescription' : ''}`} />;
  };
  const closeAdd = () => { setListed(l => [...new Set([...l, ...picked])]); setSheet(null); };
  const next = () => { cartDraft = { of: params, listed, picked, gens }; nav.push('pharmacyPick', { items: chosen.map(r => r.id), gens, pharmacy: params.pharmacy }); };
  const g = review && genFor(review.id);
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Your refills" />
      <div className="scroll">
        <Steps n={3} at={0} />
        <Slab>{shown.map(row)}</Slab>
        <div className="gap-l" />
        <Signs items={[needRx.length > 0 && { obj: 'report', t: 'Prescription goes along' }, { obj: 'box', t: 'One pack each' }, { obj: 'shield', t: 'Pharmacist checks' }]} />
        <div className="gap-l" />
        {(rest.length > 0 || withGen.length > 0) && <Slab>
          {rest.length > 0 && <MRow icon="plus-lg" title="Order more medicines" onClick={() => setSheet('add')} />}
          {withGen.length > 0 && <MRow icon="tag" title="Cheaper generics" onClick={() => setSheet('generics')} />}
        </Slab>}
        {needRx.length > 0 && <MDisclosure label="Which need a prescription"><p>{andList(needRx.map(r => r.name))}. The one on file goes with the order.</p></MDisclosure>}
      </div>
      <Foot><MButton block disabled={!chosen.length} onClick={next}>{chosen.length ? `Choose a pharmacy, ${rupees(total)}` : 'Pick a medicine first'}</MButton></Foot>
      {sheet === 'add' && <BottomSheet title="Order more medicines" sub="Not due yet" onClose={closeAdd} foot={<MButton block onClick={closeAdd}>Done</MButton>}>{rest.map(row)}</BottomSheet>}
      {sheet === 'generics' && <GenericSheet meds={withGen} gens={gens} onReview={setReview} onRevert={(id) => setGens(x => x.filter(y => y !== id))} onClose={() => setSheet(null)} />}
      {review && <MedConfirmSheet nav={nav} rx={review} kind="substitution" onClose={() => setReview(null)} onConfirm={() => setGens(x => [...new Set([...x, review.id])])}
        extras={[['Pack', null, packOf(review)], ['Price', null, `${rupees(g.price)}, not ${rupees(priceFor(review.id))}`]]} />}
    </>
  );
}

// ── Which pharmacy, step 2 of 3 ───────────────────────────────────────
const shopEta = (p) => (/tomorrow/i.test(p.eta) ? 'Tomorrow morning' : `About ${p.eta}`);
const shopTime = (p) => { const [, n, u] = /([\d.]+) (min|h)/.exec(p.eta) || []; return n && { n, u, min: n * (u === 'h' ? 60 : 1) }; };   // null when it comes on another day

function ScreenPharmacyPick({ nav, params = {} }) {
  const { PHARMACIES } = window.DB, items = params.items || [], gens = params.gens || [];
  const [mode, setMode] = useState('delivery'), [pick, setPick] = useState(params.pharmacy || 'maple');
  const bring = mode === 'delivery', shops = PHARMACIES.filter(p => p[mode]), chosen = PHARMACIES.find(p => p.id === pick) || PHARMACIES[0], price = (p) => rupees(sumFor(items, gens) * p.priceFactor);
  const least = (n) => shops.reduce((a, b) => (n(b) < n(a) ? b : a)), quick = least(p => (bring ? (shopTime(p) || { min: 9999 }).min : parseFloat(p.distance))), cheap = least(p => p.priceFactor);
  const row = (p) => {
    const t = shopTime(p), said = bring ? shopEta(p) : `${p.distance}, about 20 min`, fast = p === quick && (bring ? 'Fastest' : 'Nearest'), low = p === cheap && 'lowest';
    const lead = !bring ? <Dial mini size={64} value={parseFloat(p.distance)} max={3}><b className="n">{parseFloat(p.distance)}</b><span className="u">km</span></Dial>
      : t ? <Dial mini size={64} value={t.min} max={150}><b className="n">{t.n}</b><span className="u">{t.u}</span></Dial> : <Dial mini size={64}><Obj name="calendar" /></Dial>;
    return <MRow key={p.id} lead={lead} title={p.name.replace(' Pharmacy', '')} sub={[bring && !t && 'Tomorrow', fast].filter(Boolean).join(', ')} value={low ? <>{price(p)}<br /><small>{low}</small></> : price(p)} picked={pick === p.id} onClick={() => setPick(p.id)} ariaLabel={[p.name, said, fast, price(p), low].filter(Boolean).join(', ')} />;
  };
  // a pharmacy that cannot do the new way is swapped for the first that can
  const changeMode = (m) => { setMode(m); if (!chosen[m]) setPick(PHARMACIES.find(p => p[m]).id); };
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Which pharmacy?" />
      <div className="scroll">
        <Steps n={3} at={1} />
        <MSeg label="How you get it" options={[{ value: 'delivery', label: 'Bring it' }, { value: 'pickup', label: 'I collect it' }]} value={mode} onChange={changeMode} />
        <div className="gap-l" />
        <Slab choice="Pharmacy">{shops.map(row)}</Slab>
        <div className="gap-l" />
        <Facts items={[!bring ? ['20 min', 'ready in about'] : chosen.distance ? [chosen.distance, 'away'] : ['Online', 'delivery only'], [chosen.rating, 'rated'], ['In stock', 'a minute ago']]} />
        <p className="small muted center gap-t">{[chosen.distance && chosen.branch, /24/.test(chosen.badge) && 'open day and night'].filter(Boolean).join(', ')}</p>
      </div>
      <Foot><MButton block onClick={() => nav.push('pharmacyCheckout', { items, gens, pharmacy: pick, mode })}>Go to payment, {price(chosen)}</MButton></Foot>
    </>
  );
}

// ── Payment, step 3 of 3 ──────────────────────────────────────────────
const RX_PAY = [
  { id: 'upi', pic: 'mobile', t: 'UPI', s: 'GPay, PhonePe, BHIM' },
  { id: 'card', pic: 'card', t: 'Card', s: 'Visa, Mastercard, RuPay' },
  { id: 'cod', pic: 'cash', t: 'Cash', s: 'Pay the rider' },
];
const RX_SLOTS = ['Today, 6 to 8 PM', 'Today, 8 to 10 PM', 'Tomorrow, 8 to 10 AM'].map(s => s.replace(/(\d+) to (\d+) /, '$1\u00a0to\u00a0$2\u00a0'));
const slotPic = (s) => (/about/.test(s) ? 'scooter' : /AM/.test(s) ? 'sunrise' : /6/.test(s) ? 'sunset' : 'moon');

// Payment is a state machine with ONE reference for the whole checkout: every retry sends the same one, so a
// repeat can never make a second order or charge. Nothing exists until it succeeds, and offline fails closed.
function usePay(method, onPaid) {
  const [phase, setPhase] = useState('idle'), [why, setWhy] = useState(null);   // idle, placing, pending, failed · offline, timeout
  const tries = useRef(0), done = useRef(false), timers = useRef([]);
  const orderRef = useRef('EMD-' + (1000 + Math.floor(Math.random() * 9000))).current;
  useEffect(() => () => timers.current.forEach(clearTimeout), []);
  const later = (fn, ms) => timers.current.push(setTimeout(fn, ms));
  const fail = (reason) => { setWhy(reason); setPhase('failed'); };
  const succeed = () => { if (done.current) return; if (window.NetSim.offline) { fail('offline'); return; } done.current = true; onPaid(orderRef); };   // a stray timer cannot place it twice
  const pay = () => {
    if (done.current || phase === 'placing' || phase === 'pending') return;
    if (window.NetSim.offline) { fail('offline'); return; }
    tries.current += 1; setWhy(null); setPhase('placing');
    later(() => {
      if (done.current) return;
      if (method === 'cod') { succeed(); return; }
      setPhase('pending');
      if (method === 'upi' && tries.current === 1) later(() => { if (!done.current) fail('timeout'); }, 4200);
      else later(succeed, 2400);
    }, 1100);
  };
  return { phase, why, orderRef, pay, clear: () => { if (phase === 'failed') { setPhase('idle'); setWhy(null); } } };
}

function PayWaiting({ phase, method, total, shop, orderRef }) {
  const placing = phase === 'placing', upi = method === 'upi';
  return (
    <div className="scroll" aria-live="polite">
      <Moment obj={placing ? 'bag' : upi ? 'mobile' : 'card'} title={placing ? 'Placing your order' : upi ? 'Open your UPI app' : 'Asking your bank'}>
        <p>{upi && !placing ? `Approve ${rupees(total)} to ${shop}, then come back here.` : `${rupees(total)} to ${shop}. Stay here until it is done.`}</p>
        <div className="wait gap-t"><span className="spin" aria-hidden="true" />{placing ? 'One moment' : 'Waiting for the answer'}</div>
        {!placing && <p className="small gap-t">Order {orderRef}, never charged twice</p>}
      </Moment>
    </div>
  );
}

function ScreenPharmacyCheckout({ nav, params = {} }) {
  const { PHARMACIES, RX, USER } = window.DB, { items = [], gens = [], mode = 'delivery' } = params, pickup = mode === 'pickup';
  const shop = PHARMACIES.find(p => p.id === params.pharmacy) || PHARMACIES[0], meds = items.map(id => RX.find(r => r.id === id)).filter(Boolean), lines = meds.map(r => orderLine(r, gens, shop.priceFactor));
  const subtotal = sumFor(items, gens) * shop.priceFactor, saved = sumFor(items, []) * shop.priceFactor - subtotal;
  const fee = pickup || subtotal >= 500 ? 0 : 25, discount = Math.round(subtotal * 0.10), total = Math.round(subtotal + fee - discount);
  const places = { home: ['home', 'Home', USER.address], office: ['pin', 'Office', 'WeWork Galaxy, Residency Rd, Bengaluru 560025'] };
  const slots = /tomorrow/i.test(shop.eta) ? RX_SLOTS.slice(2) : [`Today, in about ${shop.eta}`, ...RX_SLOTS];   // never offer today when the pharmacy says tomorrow
  const [slot, setSlot] = useState(slots[0]), [addr, setAddr] = useState('home'), [method, setMethod] = useState('upi'), [sheet, setSheet] = useState(null);
  const P = usePay(method, (ref) => { const p = { total, pharmacy: shop.name, mode, slot, method, ref, items: lines, to: pickup ? undefined : places[addr][1] }; cartDraft = null; window.DB.ORDERS.unshift({ ...freshOrder(p), id: ref, active: true, ids: items }); nav.replace('orderDone', p); });
  const way = RX_PAY.find(m => m.id === method), close = () => setSheet(null), choose = (set, v) => () => { set(v); close(); };
  // a failed attempt brings its reason and the button back into view
  const failRef = useRef(null), payRef = useRef(null);
  useEffect(() => {
    if (P.phase !== 'failed') return;
    if (payRef.current) payRef.current.focus({ preventScroll: true });
    scrollToPart(failRef.current);
  }, [P.phase, P.why]);

  if (P.phase === 'placing' || P.phase === 'pending') return <PayWaiting phase={P.phase} method={method} total={total} shop={shop.name} orderRef={P.orderRef} />;
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Payment" />
      <div className="scroll">
        <Steps n={3} at={2} />
        {P.phase === 'failed' && <div ref={failRef}>
          <MBanner tone="error" role="alert" title={P.why === 'offline' ? 'You are offline, nothing was placed' : 'Payment not completed'}>
            {P.why === 'offline' ? 'Nothing was charged. Try again when you are back. The same order is sent only once.'
              : <>Not approved in time, so nothing was ordered or charged. Order {P.orderRef} is never charged twice. Try again, or <button type="button" className="link" onClick={() => setSheet('pay')}>pay another way</button>.</>}
          </MBanner>
          <div className="gap-l" />
        </div>}
        <div className="center"><Big label={`To ${shop.name}`} value={rupees(total).replace('₹', '₹\u200A')} />
          <p className="small muted gap-t">{[pickup ? '' : fee ? `${rupees(fee)} delivery` : 'Free delivery', `less ${rupees(discount)} insurance`].filter(Boolean).join(', ').replace(/^./, c => c.toUpperCase())}</p></div>
        <div className="gap-l" />
        <Slab>
          {pickup ? <MRow pic="shop" title="Collect with your code" sub={shop.branch} />
            : <><MRow pic={places[addr][0]} title={places[addr][1]} sub={places[addr][2].replace(/, Bengaluru.*$/, '')} ariaLabel={`${places[addr][1]}, ${places[addr][2]}`} onClick={() => setSheet('addr')} /><MRow pic="clock" title={slot} onClick={() => setSheet('slot')} /></>}
          <MRow pic="bag" title={countOf(meds.length, 'medicine')} ariaLabel={`${countOf(meds.length, 'medicine')}: ${meds.map(r => r.name).join(', ')}`} onClick={() => setSheet('items')} />
          <MRow pic={way.pic} title={way.t} ariaLabel={`${way.t}, ${way.s}. Change how you pay`} onClick={() => setSheet('pay')} />
        </Slab>
        <div className="gap" />
        <MDisclosure label="The bill">
          <KV total rows={[['Medicines', rupees(subtotal)], !pickup && ['Delivery', fee ? rupees(fee) : 'Free'], ['Sample Health benefit, 10%', `−${rupees(discount)}`], ['Total', rupees(total)]]} />
          <p>MRP with all taxes.{saved > 0 && ` Generics save you ${rupees(saved)}. The pharmacist checks each switch before dispatch.`}</p>
        </MDisclosure>
        <MDisclosure label="Who sells this">
          <KV rows={[['Sold and sent by', `${shop.name}, ${lowerFirst(shop.branch) === 'delivery only' ? 'online' : shop.branch}`], ['Drug licence', 'Number to come from the pharmacy'], ['Pharmacist', 'Name and registration to come']]} />
          <p>A pharmacist checks the order before dispatch. No Schedule X or NDPS medicines.</p>
        </MDisclosure>
      </div>
      <Foot><MButton block innerRef={payRef} onClick={P.pay}>{P.phase === 'failed' ? `Try again, ${rupees(total)}` : method === 'cod' ? `Order, pay ${rupees(total)} on delivery` : `Pay ${rupees(total)}`}</MButton></Foot>

      {sheet === 'addr' && <BottomSheet title="Deliver to" onClose={close}><div role="radiogroup" aria-label="Deliver to">{Object.entries(places).map(([id, [pic, t, s]]) => <MRow key={id} pic={pic} title={t} sub={s} picked={addr === id} onClick={choose(setAddr, id)} />)}</div></BottomSheet>}
      {sheet === 'slot' && <BottomSheet title="When should it come?" onClose={close}><div role="radiogroup" aria-label="Delivery time">{slots.map(s => <MRow key={s} pic={slotPic(s)} title={s} picked={slot === s} onClick={choose(setSlot, s)} />)}</div></BottomSheet>}
      {sheet === 'pay' && <BottomSheet title="Pay with" onClose={close}><div role="radiogroup" aria-label="Pay with">{RX_PAY.filter(m => m.id !== 'cod' || !pickup).map(m => <MRow key={m.id} pic={m.pic} title={m.t} sub={m.s} picked={method === m.id} onClick={choose((id) => { setMethod(id); P.clear(); }, m.id)} />)}</div></BottomSheet>}
      {sheet === 'items' && <BottomSheet title={countOf(meds.length, 'medicine')} onClose={close} foot={<div className="btns"><MButton variant="secondary" onClick={() => { close(); nav.popTo('refillCart'); }}>Change</MButton><MButton onClick={close}>Done</MButton></div>}>
        {lines.map(([t, s, v], i) => <MRow key={t} pic={medPic(meds[i])} title={t} sub={swapped(meds[i].id, gens) ? `Generic, ${s}` : s} value={v} />)}
      </BottomSheet>}
    </>
  );
}

// ── Order placed ──────────────────────────────────────────────────────
function ScreenOrderDone({ nav, params }) {
  const p = params || {}, pickup = p.mode === 'pickup', shop = p.pharmacy || 'The pharmacy', n = (p.items || []).length;
  return (
    <>
      <div className="scroll">
        <h1 className="sr">Order</h1>
        <Moment obj="bag" title="Order placed">
          <p>{shop} is checking your prescription.</p>
          <p>{pickup ? 'We tell you when it is ready.' : `Planned for ${lowerFirst(p.slot || 'today')}${p.to ? `, to ${p.to}` : ''}.`}</p>
        </Moment>
        <div className="gap-l" />
        <OrderPath o={freshOrder(p)} />
        <div className="gap-l" />
        {n > 0 && <Facts items={[[rupees(p.total || 0), p.method === 'cod' ? 'due on delivery' : 'paid'], [n, n === 1 ? 'medicine' : 'medicines'], ...(p.ref ? [[p.ref, 'order']] : [])]} />}
      </div>
      <Foot>
        <MButton block onClick={() => nav.replace('orderTrack', { fresh: true, ...p })}>Track the order</MButton>
        <MButton variant="quiet" block onClick={() => nav.reset('home')}>Go home</MButton>
      </Foot>
    </>
  );
}

// ── Where is it? ──────────────────────────────────────────────────────
const isDelivered = (o) => o.stage >= o.steps.length;
const isRiding = (o) => !isDelivered(o) && o.stage >= 3 && !!o.partner;
const etaWords = (o) => (isDelivered(o) ? o.eta.replace(' · ', ', ').replace(/ 0/, ' ') : o.eta.replace(/^Arriving ~/, 'Expected around '));
const orderState = (o) => (isDelivered(o) ? (o.pickup ? 'Collected' : 'Delivered') : ['Order placed', 'Checking your prescription', 'Packing your order', o.pickup ? 'Ready to collect' : 'On its way'][o.stage]);
const STEP_NOW = { 'Prescription verified': 'Checking the prescription', 'Packed at store': 'Packing', 'Out for delivery': 'On its way' };
const orderSteps = (o) => o.steps.map(([t, s], i) => { const state = i < o.stage ? 'done' : i === o.stage ? 'on' : 'todo'; return { t: (state === 'on' && STEP_NOW[t]) || t, s: s === '—' ? undefined : s.replace(/^~(\d+) /, 'About $1\u00a0'), state, icon: ['bag', 'file-earmark-medical', 'box-seam', o.pickup ? 'shop' : 'scooter', o.pickup ? 'bag-check' : 'house'][i] }; });
// only times that have come, short: "Every step" has them in full
function OrderPath({ o }) { return <Path items={orderSteps(o).map(x => ({ ...x, s: x.s && !/^About/.test(x.s) ? x.s.replace(/ [AP]M$/, '') : undefined }))} label="Where your order stands" />; }
const itemPic = (t) => { const r = window.DB.RX.find(x => t.startsWith(x.name)); return r ? medPic(r) : 'pillbottle'; };
// From the shop to your door, or, when you collect it, from you to the shop where it waits
function OrderWay({ o }) {
  const shop = { name: o.pharmacy, t: o.pharmacy }, label = `${orderState(o)}. ${etaWords(o)}`;
  return o.pickup ? <Way from={{ name: 'You', t: 'You' }} to={shop} ride="bag" at={.96} label={label} />
    : <Way from={shop} to={{ pic: o.to === 'Office' ? 'pin' : 'home', t: o.to || 'Home' }} ride={isRiding(o) ? 'scooter' : 'bag'} at={[.04, .04, .2, .55, .8, 1][o.stage]} label={label} />;
}

// An order that was placed a moment ago
function freshOrder(p) {
  const pickup = p.mode === 'pickup', { RX } = window.DB, last = pickup ? ['Ready to collect', 'Collected'] : ['Out for delivery', 'Delivered'];
  return {
    pharmacy: p.pharmacy || 'Maple Pharmacy', pickup, to: p.to, stage: 1, total: rupees(p.total || 0), partner: '', vehicle: '', otp: '4471',
    eta: pickup ? 'Usually ready in about 20 min' : `Planned for ${lowerFirst(p.slot || 'today')}${p.to ? `, to ${p.to}` : ''}`,
    items: (p.items || []).map(x => (Array.isArray(x) ? x : orderLine(RX.find(r => r.id === x) || RX[0], [], 1))),
    steps: [['Order placed', 'Just now'], ['Prescription verified', '~5 min'], ['Packed at store', '—'], ...last.map(t => [t, '—'])],
  };
}

function ScreenOrderTrack({ nav, params = {} }) {
  const { ORDERS } = window.DB, o = params.fresh ? freshOrder(params) : ORDERS.find(x => x.id === params.id) || ORDERS[0], [items, setItems] = useState(false);
  const delivered = isDelivered(o), eta = etaWords(o), clock = /(\d+:\d+) ([AP]M)/.exec(eta), n = countOf(o.items.length, 'medicine');
  // A new order has no checkout to go back to: leave for the screen the cart was opened from.
  const back = () => {
    const keys = nav.stackKeys(), cart = keys.lastIndexOf('refillCart');
    if (!params.fresh) nav.pop();
    else if (cart > 0) nav.popTo(keys[cart - 1]);
    else nav.reset('home');
  };
  return (
    <>
      <MHeader leading={<MBack onClick={back} />} title={orderState(o)} trailing={<MIconBtn icon="chat-dots" ariaLabel="Get help" onClick={() => nav.push('supportChat', { topic: 'Pharmacy order' })} />} />
      <div className="scroll">
        <OrderWay o={o} />
        <div className="gap-l" />
        <div className="center">
          {clock ? <Big label={delivered ? eta.slice(0, clock.index).replace(/^Delivered |[, ]+$/g, '') : 'Estimated time'} value={clock[1]} unit={clock[2]} /> : <h2 className="say">{eta.replace(/, to .*$/, '')}</h2>}
          {!delivered && !clock && <p className="small muted gap-t">This is an estimate</p>}
        </div>
        <div className="gap-l" />
        <Slab>
          {isRiding(o) && <MRow lead={<Avatar name={o.partner} />} title={o.partner} sub={o.vehicle.replace(/^.* · /, '')} end={<MIconBtn icon="telephone" ariaLabel={`Call ${o.partner}`} onClick={() => nav.toast(`Demo only. This would call ${o.partner.split(' ')[0]}`, 'telephone')} />} />}
          {(isRiding(o) || (o.pickup && !delivered)) && <MRow lead={<Avatar pic="box" />} title="Your code" sub={o.pickup ? 'Show it at the counter' : 'Give it at the door'} end={<b className="say num">{o.otp}</b>} />}
          <MRow lead={<Avatar pic="bag" />} title={n} value={o.total} chev onClick={() => setItems(true)} />
        </Slab>
        <MDisclosure label="Every step"><Line items={orderSteps(o)} /></MDisclosure>
      </div>
      {items && <BottomSheet title={`${n}, ${o.total}`} onClose={() => setItems(false)} foot={<MButton variant="secondary" block icon="download" onClick={() => { setItems(false); nav.toast('Invoice saved as PDF', 'download'); }}>Get the invoice</MButton>}>
        {o.items.map(([t, s, v]) => <MRow key={t} pic={itemPic(t)} title={t} sub={s} value={v} />)}
      </BottomSheet>}
    </>
  );
}

// ── Orders ────────────────────────────────────────────────────────────
function ScreenOrders({ nav }) {
  const { ORDERS } = window.DB, names = (o) => o.items.map(([t]) => t.replace(/\s\d[\d.,]*\s?(mg|mcg|IU|%|units|mL).*$/, '')).join(', ');
  const live = ORDERS.filter(o => !isDelivered(o)), past = ORDERS.filter(isDelivered), open = (o) => () => nav.push('orderTrack', { id: o.id });
  return (
    <>
      <MHeader leading={<MBack onClick={() => nav.pop()} />} title="Your orders" />
      <div className="scroll">
        {live.map(o => <Slab key={o.id} onClick={open(o)} label={`${names(o)}, ${orderState(o)}. ${etaWords(o)}. ${o.total}`}><OrderWay o={o} /><MRow title={names(o)} sub={etaWords(o)} value={o.total} chev /></Slab>)}
        {past.length > 0 && <><SectionLabel>Delivered</SectionLabel><Slab>{past.map(o => <MRow key={o.id} pic="tick" title={names(o)} sub={etaWords(o).replace(/^Delivered /, '')} value={o.total} onClick={open(o)} />)}</Slab></>}
        {!ORDERS.length && <StateEmpty obj="bag" title="No orders yet"><p>Your refills will show up here.</p></StateEmpty>}
      </div>
      <Foot><MButton variant="secondary" block onClick={() => nav.push('refillCart')}>Order refills</MButton></Foot>
    </>
  );
}

Object.assign(window, { ScreenPharmacy, ScreenRefillCart, ScreenPharmacyPick, ScreenPharmacyCheckout, ScreenOrderDone, ScreenOrderTrack, ScreenOrders, countOf, onWay });

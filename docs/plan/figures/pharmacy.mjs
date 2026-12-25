// The expiry rack: four sloped lanes of medicine boxes queue by expiry. The basket stops at a lane, that lane's gate
// sinks, the front box (earliest date) drops in and the rest slide down. A box past its date is held by a red pin and
// pushed into the side bin first.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";

const { iso, pathOf, solidSvg, lineSvg, cylinder, lineOnTop, ring } = k;
const WIDTH = 640, HEIGHT = 420, AZ = 50;
const PLATE = { x: -130, y: -84, w: 232, d: 162, r: 9 };
const WING = { x: 8, y: 74, w: 60, d: 42, r: 7 };                 // small plate that carries the side bin
const X0 = -62, Z0 = 64, LIP = 54, TILT = 13 * Math.PI / 180;     // lanes start at the cabinet face and fall 13 degrees
const LANES = [-46.5, -15.5, 15.5, 46.5];
const LEN = 16, WID = 25, THICK = 9, PITCH = 17.2, FRONT = 109.5; // box size, spacing, where the front box waits
const GATE = 111.6, PIN = 116, SPAN = 18;                         // SPAN: months on a full date bar
const REST = { x: 66, z: 13 }, BIN = { x: 30, y: 90, z: 11 };
const CA = Math.cos(TILT), SA = Math.sin(TILT);

const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), ...k.boxCorners(WING, -17, 0), [-121, -71, 92], [-121, 71, 92], [-59, -71, 92]], WIDTH, HEIGHT, { pad: 22, azimuth: AZ });
const S = (p, s) => solidSvg(p, s), L = (d, s) => lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const at = (p) => iso(p, P);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });

// ---- shared with the live code (plain functions, no kit prefix) ----
// A carton lying at angle a. (x, z) is its rear bottom edge. front = distance measured back from its front edge.
function carton(x, z, a, len, y0, y1, o) {
  const c = Math.cos(a), s = Math.sin(a), h = o.h || THICK;
  const A = [x, z], B = [x + len * c, z - len * s], C = [B[0] + h * s, B[1] + h * c], T = o.cut ? [x, z + h / c] : [x + h * s, z + h * c];
  const p = (q, y) => iso([q[0], y, q[1]], P);
  const A1 = p(A, y1), B0 = p(B, y0), B1 = p(B, y1), C0 = p(C, y0), C1 = p(C, y1), T0 = p(T, y0), T1 = p(T, y1);
  const hex = pathOf([T0, T1, A1, B1, B0, C0], true);
  let inner = "";
  if (o.months !== undefined) {
    const onLid = (d, y) => p([C[0] - d * c, C[1] + d * s], y), a0 = y0 + 3, a1 = y1 - 3, end = a0 + (a1 - a0) * Math.min(1, o.months / SPAN);
    if (len > 7.5) {
      if (o.months > 0.05) inner += '<path style="fill:var(--anatomy-' + (o.lit ? "lit" : "mid") + ');stroke:none" d="' + pathOf([onLid(3, a0), onLid(6.4, a0), onLid(6.4, end), onLid(3, end)], true) + '"/>';
      inner += lineSvg(pathOf([onLid(3, a0), onLid(6.4, a0), onLid(6.4, a1), onLid(3, a1)], true), { tone: o.months > 0.05 ? "mid" : "red" });
    }
    if (len > 13) inner += lineSvg(pathOf([onLid(9.6, a0), onLid(9.6, a0 + 15)]) + pathOf([onLid(12.4, a0), onLid(12.4, a0 + 9)]), { tone: "lo", free: true });
    inner += lineSvg(pathOf([p([B[0] + 4.5 * s, B[1] + 4.5 * c], y0), p([B[0] + 4.5 * s, B[1] + 4.5 * c], y1)]), { tone: "faint" });
  }
  return solidSvg({ fill: hex, outline: hex, crease: pathOf([C0, C1, T1]) + pathOf([C1, B1]), top: pathOf([T0, T1, C1, C0], true),
    shades: [pathOf([B0, B1, C1, C0], true), "", "", pathOf([A1, B1, C1, T1], true)] }, { tone: o.tone || "hi", crease: o.lit ? "lo" : "faint", lit: !!o.lit, inner });
}
const deckX = (s) => X0 + s * CA, deckZ = (s) => Z0 - s * SA;
// the queue of one lane; off = how many places it still has to slide (1 to 0)
function queueSvg(lane, months, off, lit, from) {
  const y = LANES[lane], out = [];
  for (let i = 7; i >= from; i--) {
    const f = FRONT - PITCH * (i + off), len = Math.min(LEN, f);
    if (f < 1) continue;
    out.push(carton(deckX(f - len), deckZ(f - len), TILT, len, y - WID / 2, y + WID / 2, { months: months(i), cut: f < LEN, lit: lit && i === 0 }));
  }
  return out.join("");
}
const gateSvg = (lane, h) => h < 0.4 ? "" : carton(deckX(GATE), deckZ(GATE), TILT, 1.7, LANES[lane] - 10, LANES[lane] + 10, { h, tone: "mid" });
const pinSvg = (h) => h < 3 ? "" : solidSvg(cylinder(deckX(PIN), LANES[3], 1.7, deckZ(PIN), h - 2.4, P, 18), { tone: "mid" }) + solidSvg(cylinder(deckX(PIN), LANES[3], 3.4, deckZ(PIN) + h - 2.4, 2.4, P, 24), { tone: "red", crease: "none" });
const pushSvg = (y) => carton(deckX(100), deckZ(100), TILT, 3, 31.8, y + 0.4, { h: 4, tone: "mid" }) + carton(deckX(94.4), deckZ(94.4), TILT, 14, y, y + 1.6, { h: 7.5, tone: "mid" });
const handOf = (a) => lineOnTop([-90 - Math.sin(a) * 5, 36 + Math.cos(a) * 5], [-90 + Math.sin(a) * 16.5, 36 - Math.cos(a) * 16.5], 93, P);

// ---- static parts ----
const alongY = G.frameOf([0, 0, 0], [0, 1, 0], [1, 0, 0], [0, 0, 1]);
const prism = (poly, y0, y1) => G.prismOf(alongY, poly, y0, y1, P);
const strip = (s0, s1, lift, h) => [[s0, lift], [s1, lift], [s1, lift + h], [s0, lift + h]].map(([s, u]) => [deckX(s) + u * SA, deckZ(s) + u * CA]);
const onSide = (y, pts, closed = true) => pathOf(pts.map(([x, z]) => at([x, y, z])), closed);
const onFace = (x, pts, closed = true) => pathOf(pts.map(([y, z]) => at([x, y, z])), closed);
const onDeck = (pts, closed = true) => pathOf(pts.map(([s, y]) => at([deckX(s), y, deckZ(s)])), closed);
const pill = (x, z, w, h, r, steps = 4) => k.roundedPlan({ x, y: z, w, d: h, r }, steps);

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`, `<path class="iso-halo" d="${k.haloOf(WING, -17, 12, P)}"/>`];
  const foot = ([x, y]) => o.push(S(cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  byDepth(k.corners(PLATE, 20)).forEach(foot);
  o.push(S(k.slabOf(WING, -12, 12, P, 8, 1.4), { tone: "mid", inner: L(k.sideSeam(WING, -8, P, 8), { tone: "faint" }) }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  // the wing is let into the plate: its top runs on
  o.push(L(k.planOutline(k.insetPlan(PLATE, 4.5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 10);
  o.push(L(screws.map(([x, y]) => ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  return o.join("");
}
function rails() {
  const o = [];
  // lane scale beside the rail
  const rule = slab(94.2, -72, 5, 136, 1);
  o.push(S(k.slabOf(rule, 0, 0.6, P, 3), { tone: "lo", crease: "none" }));
  let minor = "", major = "";
  for (let i = -8; i <= 8; i++) { const y = i * 7.75, big = LANES.includes(y); const d = lineOnTop([94.2, y], [94.2 + (big ? 4.2 : 2.2), y], 0.6, P); big ? (major += d) : (minor += d); }
  o.push(L(minor, { tone: "lo" }), L(major, { tone: "hi" }));
  for (const y of [-80, 70]) o.push(y < 0 ? S(k.slabOf(slab(58, y, 34, 4.5, 1.2), 0, 9, P, 3, 0.5), { tone: "mid" }) + D([at([62, y + 2.2, 9]), at([88, y + 2.2, 9])], { size: 0.45 }) : "");
  for (const x of [61, 83]) o.push(S(k.slabOf(slab(x, -75.5, 5, 146, 1), 0, 4, P, 3, 0.4), { tone: "mid" }), D([-60, -30, 0, 30, 60].map((y) => at([x + 2.5, y, 4])), { size: 0.4 }));
  o.push(S(k.slabOf(slab(58, 70, 34, 4.5, 1.2), 0, 9, P, 3, 0.5), { tone: "mid" }), D([at([62, 72.2, 9]), at([88, 72.2, 9])], { size: 0.45 }));
  return o.join("");
}
function cabinet() {
  const o = [];
  const box = slab(-118, -68, 56, 136, 3), lid = slab(-121, -71, 62, 142, 4);
  o.push(S(k.slabOf(box, 0, 84, P, 4), { tone: "mid", crease: "none", inner: L(k.sideSeam(box, 6, P, 4), { tone: "faint" }) }));
  // service door on the near side
  o.push(L(onSide(68, pill(-113, 11, 46, 68, 3)), { tone: "lo" }));
  for (let i = 0; i < 6; i++) o.push(L(onSide(68, pill(-108, 17 + i * 5, 27, 2.2, 1.1)), { tone: "lo" }));
  o.push(L(onSide(68, pill(-108, 57, 30, 14, 1.5)), { tone: "faint" }), k.faceTextSvg(k.sideMatrix([-93, 68], 61.2, P, "left"), "FEFO", { size: 9, tone: "mid", anchor: "middle" }));
  for (const z of [18, 62]) o.push(S(k.slabOf(slab(-116, 68, 4, 2, 0.8), z, 8, P, 2), { tone: "mid" }));
  o.push(S(k.slabOf(slab(-73.4, 68, 3, 4, 1.2), 34, 20, P, 3, 0.4), { tone: "mid" }));
  // lid, loading hatch, month dial
  o.push(S(k.slabOf(lid, 84, 4, P, 5, 1), { tone: "mid" }), L(k.planOutline(k.insetPlan(lid, 3.6), 88, P, 5), { tone: "faint" }));
  const pins = k.corners(lid, 7); o.push(D(pins.map(([x, y]) => at([x, y, 88])), { size: 0.5 }));
  const hatch = slab(-111, -60, 42, 64, 3);
  o.push(S(k.slabOf(hatch, 88, 2, P, 4, 0.6), { tone: "mid" }), L(k.planOutline(k.insetPlan(hatch, 4), 90, P, 4), { tone: "faint" }));
  for (const y of [-50, -14]) o.push(S(k.slabOf(slab(-114.4, y, 6, 8, 1), 88, 3.4, P, 2), { tone: "mid" }));
  o.push(S(k.slabOf(slab(-79, -36, 3, 3, 1), 90, 4, P, 2), { tone: "mid" }), S(k.slabOf(slab(-79, -20, 3, 3, 1), 90, 4, P, 2), { tone: "mid" }), S(k.slabOf(slab(-79.6, -38, 4.2, 23, 1.8), 94, 2.4, P, 4, 0.4), { tone: "mid" }));
  o.push(S(cylinder(-90, 36, 22, 88, 5, P, 60, 0.7), { tone: "mid", inner: L(k.knurl(-90, 36, 22, 88.6, 91.4, 72, P), { tone: "faint" }) }), L(ring(-90, 36, 19.6, 93, P, 56), { tone: "lo" }));
  const t = k.radialTicks(-90, 36, 19.6, 36, 3, 93, [1.8, 3.8], P);
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }), `<path data-part="hand" class="iso-line" data-tone="hi" data-free style="stroke-width:1.1" d="${handOf(0)}"/>`, S(cylinder(-90, 36, 2.6, 93, 1.6, P, 20), { tone: "mid" }));
  return o.join("");
}
function body() {
  const o = [S(prism([[X0, 0], [LIP, 0], [LIP, deckZ((LIP - X0) / CA)], [X0, Z0]], -64, 64), { tone: "mid" })];
  // near side: access panel, louvres, latch
  const zAt = (x, down) => Z0 - (x - X0) * Math.tan(TILT) - down;
  o.push(L(onSide(64, [[-55, 7], [14, 7], [14, zAt(14, 9)], [-55, zAt(-55, 9)]]), { tone: "lo" }), D([[-51.5, 10.5], [10.5, 10.5], [10.5, zAt(10.5, 12.5)], [-51.5, zAt(-51.5, 12.5)]].map(([x, z]) => at([x, 64, z])), { size: 0.45 }));
  for (let i = 0; i < 4; i++) o.push(L(onSide(64, pill(-46, 15 + i * 5, 34, 2.2, 1.1)), { tone: "lo" }));
  o.push(S(k.slabOf(slab(-2, 64, 8, 2.6, 1), 24, 6, P, 2, 0.3), { tone: "mid" }));
  // front face: one key slot per lane
  for (const y of LANES) o.push(L(onFace(LIP, pill(y - 4, 15, 8, 18, 2)), { tone: "lo" }));
  o.push(L(pathOf([at([LIP, -64, 9]), at([LIP, 64, 9]), at([X0, 64, 9 - 9])].slice(0, 2)), { tone: "faint" }));
  // mouths in the cabinet, where new boxes come from
  for (const y of LANES) {
    const m = onFace(X0, [[y - 14, Z0], [y + 14, Z0], [y + 14, 78], [y - 14, 78]]);
    o.push(`<path class="iso-shade" data-shade="0" d="${m}"/>`, L(m, { tone: "mid" }), L(onFace(X0, [[y - 14, 75.4], [y + 14, 75.4]], false), { tone: "lo" }));
  }
  // roller lines, front plate and pin holes
  for (const y of LANES) {
    let d = ""; for (let s = 5; s < 90; s += 4.3) d += onDeck([[s, y - 14.5], [s, y + 14.5]], false);
    o.push(L(d, { tone: "faint" }), L(onDeck([[92.4, y - 13.5], [110, y - 13.5], [110, y + 13.5], [92.4, y + 13.5]]), { tone: "faint" }));
    const hole = Array.from({ length: 16 }, (_, i) => [PIN + 2.6 * Math.cos(i * Math.PI / 8), y + 2.6 * Math.sin(i * Math.PI / 8)]);
    o.push(L(onDeck(hole), { tone: "lo" }));
  }
  return o.join("");
}
const wall = (y, w = 2, to = 91, h = 6.5) => S(prism(strip(1, to, 0, h), y, y + w), { tone: "mid" });
const shelf = () => S(prism(strip(92, 112, -2.4, 2.4), 64, 72.5), { tone: "mid" }) + S(prism(strip(90.6, 92.2, -2.4, 7), 64, 72.5), { tone: "mid" });
const shelfNear = () => S(prism(strip(111.8, 113.4, -2.4, 7), 64, 72.5), { tone: "mid" });
function tub(x, y, w, d, z, h, inner = "") {
  const far = S(k.slabOf(slab(x, y, w, d, 1.5), z, 3, P, 3), { tone: "mid", crease: "lo" }) + S(k.slabOf(slab(x, y, w, 2, 0.6), z, h, P, 2), { tone: "mid" }) + S(k.slabOf(slab(x, y + 2, 2, d - 2, 0.6), z, h, P, 2), { tone: "mid" });
  const near = S(k.slabOf(slab(x + w - 2, y, 2, d, 0.6), z, h, P, 2), { tone: "mid" }) + S(k.slabOf(slab(x, y + d - 2, w - 0.6, 2, 0.6), z, h, P, 2), { tone: "mid", inner });
  return [far, near];
}
const [binFar, binNear] = tub(20, 72, 36, 36, 0, 24);
const noGo = L(k.sideRing([38, 108, 11.5], 6.5, "y", P, 32), { tone: "red" }) + L(onSide(108, [[38 - 4.6, 11.5 + 4.6], [38 + 4.6, 11.5 - 4.6]], false), { tone: "red" });
const [cupFar, cupNear] = tub(60, -17, 30, 34, 10, 16);
function carBack() {
  return S(k.slabOf(slab(57.6, -17.5, 35, 35, 3), 4, 6, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(slab(57.6, -17.5, 35, 35, 3), 7, P, 4), { tone: "faint" }) })
    + S(k.slabOf(slab(54.2, -2.6, 5, 5.2, 1), 10, 20, P, 2, 0.4), { tone: "hi" }) + S(k.slabOf(slab(54.2, -5, 5, 10, 1.4), 30, 3, P, 3, 0.4), { tone: "hi" }) + cupFar;
}
const carNear = () => cupNear + L(onFace(90, pill(-9, 15, 18, 6, 2.6)), { tone: "lo" }) + D([-14, 14].map((y) => at([92.6, y, 7])), { size: 0.4 });

const V = [[2, 4, 6, 9, 11, 14, 16, 18], [3, 5, 6, 8, 12, 15, 17, 18], [1, 3, 7, 10, 12, 13, 16, 18]];
const A4 = [0, 2, 5, 8, 12, 14, 16, 18], C4 = [2, 4, 7, 10, 13, 15, 17, 18];
const months0 = (lane) => (i) => (lane < 3 ? V[lane] : A4)[i];

const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A medicine rack with four sloped lanes. Boxes lie in each lane in order of expiry date, the earliest at the front. A basket on rails stops at one lane, that lane's gate sinks, the front box drops into the basket and the others slide forward. In lane four the front box is past its date: a red pin holds it and a pusher moves it sideways into a side bin, so it never reaches the basket.",
  body: [
    base(), cabinet(), body(), wall(-63),
    ...LANES.map((y, i) => [i === 3 ? S(prism(strip(95.5, 107.5, 0, 9), 29.6, 32), { tone: "mid" }) + `<g data-part="push">${pushSvg(32.2)}</g>` : "",
      `<g data-queue="${i}">${queueSvg(i, months0(i), 0, false, 0)}</g><g data-gate="${i}">${gateSvg(i, 8)}</g><g data-slide="${i}"></g>`, wall(i === 3 ? 61.5 : y + 14.5)].join("")),
    shelf(), binFar, `<g data-part="bin"></g>`, shelfNear(), binNear, noGo,
    `<g data-part="pin">${pinSvg(15)}</g>`, rails(),
    `<g data-part="car" transform="${k.translateAlong(P, [0, LANES[0], 0])}">${carBack()}<g data-part="cup"></g>${carNear()}</g>`,
  ],
});

const CONST = { P, X0, Z0, TILT, LANES, LEN, WID, THICK, PITCH, FRONT, GATE, PIN, SPAN, REST, BIN, CA, SA, V, A4, C4, WIDTH };
const live = `
${Object.entries(CONST).map(([n, v]) => `const ${n} = ${JSON.stringify(v)};`).join("\n")}
${carton.toString()}
const deckX = ${deckX.toString()}, deckZ = ${deckZ.toString()};
${queueSvg.toString()}
const gateSvg = ${gateSvg.toString()};
const pinSvg = ${pinSvg.toString()};
const pushSvg = ${pushSvg.toString()};
const handOf = ${handOf.toString()};
const part = (n) => svg.querySelector('[data-part="' + n + '"]'), all = (n) => [0, 1, 2, 3].map((i) => svg.querySelector("[data-" + n + '="' + i + '"]'));
const queues = all("queue"), gates = all("gate"), slides = all("slide"), car = part("car"), cup = part("cup"), bin = part("bin"), pin = part("pin"), push = part("push"), hand = part("hand");
const still = matchMedia("(prefers-reduced-motion: reduce)");
let lane = 0, carY = LANES[0], age = 2, dial = 0, inCup = null, inBin = null, steps = [], pending = null, next = null, text = "", frame = 0, last = 0, hold = 0.9, touring = !still.matches, visible = false, idle = 0;
const B4 = A4.slice(1).concat(18);
const ease = (p) => p * p * (3 - 2 * p), mix = (a, b, p) => a + (b - a) * p;
const now4 = (i) => mix(C4[i], A4[i], age / 2), row = (n) => (i) => n < 3 ? V[n][Math.min(i, 7)] : now4(Math.min(i, 7));
const paint = (n, months, off, lit, from) => { queues[n].innerHTML = queueSvg(n, months, off, lit, from || 0); };
const rest = (n) => paint(n, row(n), 0, false);
const say = (t) => { text = t; if (readout.textContent !== t) readout.textContent = t; stage.setAttribute("aria-valuenow", lane + 1); stage.setAttribute("aria-valuetext", t); };
const month = (m) => m + (m === 1 ? " month left" : " months left");
const lying = (x, z, a, months, lit) => carton(x, z, a, LEN, -WID / 2, WID / 2, { months, lit });
// one box in a tub: the older one sinks out of sight as the new one lands on it
const cupArt = (now, p) => (inCup !== null && p > 0.55 ? lying(REST.x, REST.z - THICK * (p - 0.55) / 0.45, 0, inCup, false) : inCup !== null ? lying(REST.x, REST.z, 0, inCup, false) : "") + now;
function plan(n) {
  const out = [], from = carY, held = n === 3 && age >= 1.99, lit = true, box = n < 3 ? V[n][0] : Math.max(2, 0) , y = LANES[n];
  lane = n;
  if (inCup !== null) cup.innerHTML = lying(REST.x, REST.z, 0, inCup, false);
  paint(n, row(n), 0, !held);
  say("Lane " + (n + 1) + (held ? " · front box is past its date" : " · " + month(Math.round(row(n)(0))) + " at the front"));
  const go = Math.abs(y - from);
  out.push([0.28 + go / 150, (p) => { carY = mix(from, y, ease(p)); car.setAttribute("transform", translateAlong(P, [0, carY, 0])); }]);
  if (held) {
    out.push([0.5, () => {}, () => say("Lane 4 · expired box goes to the side bin")]);
    out.push([0.75, (p) => { const d = ease(p) * 31.5; push.innerHTML = pushSvg(32.2 + d); bin.innerHTML = (inBin ? old(0) : "") + tipped(d, 0); }, () => paint(3, row(3), 0, false, 1)]);
    out.push([0.36, (p) => { bin.innerHTML = (inBin ? old(p) : "") + tipped(31.5, p); }]);
    out.push([0.36, (p) => { push.innerHTML = pushSvg(32.2 + (1 - ease(p)) * 31.5); }, () => { inBin = true; bin.innerHTML = tipped(31.5, 1); }]);
    out.push([0.42, (p) => paint(3, (i) => B4[Math.min(i, 7)], 1 - p * p, true)]);
    out.push([0.22, (p) => { pin.innerHTML = pinSvg(15 * (1 - p)); }, () => { pin.innerHTML = pinSvg(15); }, () => { pin.innerHTML = ""; age = 0; say("Lane 4 · next box: " + month(2)); }]);
  }
  const src = held ? (i) => B4[Math.min(i, 7)] : row(n), front = held ? 2 : row(n)(0), aim = n < 3 ? (i) => V[n][Math.min(i, 7)] : (i) => C4[Math.min(i, 7)], was = Array.from({ length: 9 }, (_, i) => src(Math.min(i, 7)));
  const rear = FRONT - LEN, tip = (47 - X0) / CA;
  out.push([0.16, (p) => { gates[n].innerHTML = gateSvg(n, 8 * (1 - p)); }]);
  out.push([0.36, (p) => { const s = mix(rear, tip, p * p); slides[n].innerHTML = carton(deckX(s), deckZ(s), TILT, LEN, y - WID / 2, y + WID / 2, { months: front, lit }); }, () => paint(n, (i) => was[i], 0, false, 1)]);
  out.push([0.34, (p) => {
    const x = mix(47, REST.x, 1 - Math.pow(1 - p, 1.6)), z = mix(deckZ(tip), REST.z, p * p), a = TILT * (1 - p) + 0.16 * Math.sin(Math.PI * p);
    cup.innerHTML = cupArt(lying(x, z, a, front, lit), p);
  }, () => { slides[n].innerHTML = ""; }, () => { inCup = front; cup.innerHTML = lying(REST.x, REST.z, 0, front, true); say("Lane " + (n + 1) + " · given: earliest date, " + month(Math.round(front))); }]);
  out.push([0.16, (p) => { gates[n].innerHTML = gateSvg(n, 8 * p); }]);
  const a0 = n === 3 ? 0 : age, a1 = n === 3 ? 0 : Math.min(2, age + 1), d0 = dial;
  out.push([0.42, (p) => {
    const off = 1 - p * p; paint(n, (i) => mix(aim(i), was[i + 1], off), off, false);
    dial = d0 + ease(p) * Math.PI / 6; hand.setAttribute("d", handOf(dial));
    if (a1 !== a0) { age = mix(a0, a1, p); rest(3); if (a1 === 2) pin.innerHTML = pinSvg(15 * p); }
  }, null, () => { if (n === 3) age = 0; else age = a1; rest(n); rest(3); if (age === 2) pin.innerHTML = pinSvg(15); }]);
  return out.map((s) => ({ d: s[0], f: s[1], a: s[2], z: s[3], t: 0 }));
}
// the refused box: slides out over the shelf (d), then falls into the bin (p)
function tipped(d, p) {
  const s = FRONT - LEN, y = mix(LANES[3] + d, BIN.y, Math.min(1, p * 2));
  return carton(mix(deckX(s), BIN.x, p), mix(deckZ(s), BIN.z, p * p), TILT * (1 - p), LEN, y - WID / 2, y + WID / 2, { months: 0 });
}
const old = (p) => carton(BIN.x, BIN.z - (p > 0.55 ? THICK * (p - 0.55) / 0.45 : 0), 0, LEN, BIN.y - WID / 2, BIN.y + WID / 2, { months: 0 });
function tick(now) {
  let dt = last ? Math.min((now - last) / 1000, 1 / 20) : 1 / 60; last = now;
  if (steps.length) {
    const s = steps[0];
    if (!s.t && s.a) s.a();
    s.t += dt; s.f(Math.min(1, s.t / s.d));
    if (s.t >= s.d) { steps.shift(); if (s.z) s.z(); if (!steps.length) hold = 1.25; }
  } else if (pending !== null) { const n = pending; pending = null; steps = plan(n); }
  else if (touring) { hold -= dt; if (hold <= 0) { steps = plan(next === null ? lane : (lane + 1) % 4); next = 1; } }
  frame = visible && (steps.length || pending !== null || touring) ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
function finish() { while (steps.length) { const s = steps.shift(); if (!s.t && s.a) s.a(); s.f(1); if (s.z) s.z(); } }
function pick(n) {
  touring = false; next = 1; clearTimeout(idle);
  idle = setTimeout(() => { touring = !still.matches; hold = 0.2; run(); }, 4200);
  if (still.matches) { steps = plan(n); finish(); return; }
  pending = n; run();
}
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
// which lane is under the pointer: the screen point put back on the sloped deck
const o0 = iso([0, 0, Z0 + X0 * -0], P), kx = iso([1, 0, Z0 - Math.tan(TILT)], P), ky = iso([0, 1, Z0], P);
let hover = -1;
stage.addEventListener("pointermove", (e) => {
  const b = svg.getBoundingClientRect(), f = WIDTH / b.width, c = iso([0, 0, Z0 + X0 * Math.tan(TILT)], P);
  const px = (e.clientX - b.left) * f - c[0], py = (e.clientY - b.top) * f - c[1], ax = kx[0] - o0[0], ay = kx[1] - o0[1], bx = ky[0] - o0[0], by = ky[1] - o0[1];
  const y = (ax * py - ay * px) / (ax * by - ay * bx), n = Math.min(3, Math.max(0, Math.floor((y + 62) / 31)));
  if (n !== hover) { hover = n; pick(n); }
});
stage.addEventListener("pointerleave", () => { hover = -1; });
stage.addEventListener("keydown", (e) => {
  const at = pending !== null ? pending : lane;
  const n = { ArrowRight: at + 1, ArrowUp: at + 1, ArrowLeft: at - 1, ArrowDown: at - 1, Home: 0, End: 3, Enter: at, " ": at }[e.key];
  if (n === undefined) return; e.preventDefault(); pick(Math.min(3, Math.max(0, n)));
});
say("Lane 1 · " + month(2) + " at the front");
`;

export default {
  fig: "Fig 1", title: "Expiry rack", hint: "Hover or arrow keys: pick a lane", readout: "Lane 1 · 2 months left at the front",
  keys: [{ mark: "lit", label: "The box being given: earliest date in its lane" }, { mark: "raised", label: "Bar on each box: months left" }, { mark: "red", label: "Past its date: held by the pin, moved to the side bin" }],
  caption: "Boxes queue by expiry date, not by the day they arrived. When the basket stops at a lane its gate sinks, the front box drops in and the rest slide down. In lane 4 stock sells slowly and the front box runs out of date: a red pin holds it, a pusher moves it into the side bin, and only then can the next box leave. EMD does the same with batches: earliest good date first, expired stock can never be billed.",
  stage: `role="slider" aria-label="Expiry rack: arrow keys pick a lane, Enter takes another box from the same lane" aria-valuemin="1" aria-valuemax="4" aria-valuenow="1" aria-valuetext="Lane 1, 2 months left at the front"`,
  svg, live,
};

// The turret adapter: six plug heads on one turret, one unchanging three-line bus inside.
// A pinion under the turret rolls along a rack, one sixth of a turn per outlet, so the matching head always faces its outlet.
import * as k from "./kit/iso-kit.mjs";

const WIDTH = 560, HEIGHT = 402;
const PITCH = 32, GEAR = PITCH * 6 / (2 * Math.PI);      // rolling one outlet along turns the gear exactly 60 degrees
const FACE = -56, REACH = 14, HEAD_FRONT = 42, CZ = 23;  // outlet plate face, head travel, head front radius, plug centre height
const SEATS = [0, 1, 2, 3, 4, 5].map((i) => 80 - PITCH * i);
const TURN = 7, LAYERS = 3, FULL = TURN * LAYERS;        // turns per layer on the retry spool

const PLATE = { x: -80, y: -127, w: 136, d: 254, r: 8 };
const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [-72, -118, 92], [-72, 118, 92], [8, -118, 92]], WIDTH, HEIGHT, { pad: 9, azimuth: 37 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });

// ---- shapes shared by the build and the page ----
const roundRect = (w, h, r) => k.roundedPlan({ x: -w / 2, y: -h / 2, w, d: h, r }, 4);
const circle = (r, n) => Array.from({ length: n }, (_, i) => [Math.cos(i / n * Math.PI * 2) * r, Math.sin(i / n * Math.PI * 2) * r]);
// cross-sections in (sideways, up); every head has its own silhouette and its own pins
const HEADS = [
  { sec: roundRect(14, 14, 4.5), col: roundRect(10.5, 10.5, 3.4), pins: [[-3, 0, circle(1.5, 12)], [3, 0, circle(1.5, 12)]] },
  { sec: roundRect(16, 11, 2), col: roundRect(13, 8.4, 1.6), pins: [[-3.6, 0, roundRect(1.5, 5.4, 0.2)], [3.6, 0, roundRect(1.5, 5.4, 0.2)]] },
  { sec: [[-8, -7], [8, -7], [8, -2], [4, 7], [-4, 7], [-8, -2]], col: [[-6, -5.4], [6, -5.4], [6, -2], [3, 5.2], [-3, 5.2], [-6, -2]], pins: [[0, 2.6, circle(1.8, 12)], [-3.4, -2.6, circle(1.3, 12)], [3.4, -2.6, circle(1.3, 12)]] },
  { sec: [[-7, -5], [7, -5], [9, 3], [8, 5], [-8, 5], [-9, 3]], col: [[-5.2, -3.4], [5.2, -3.4], [6.8, 3], [6.2, 3.8], [-6.2, 3.8], [-6.8, 3]], pins: [-4.4, -2.2, 0, 2.2, 4.4].map((t) => [t, 0.4, circle(0.75, 8)]) },
  { sec: circle(7.6, 24), col: circle(5.6, 24), pins: [[0, 0, circle(3, 16)]] },
  { sec: roundRect(18, 8.4, 4), col: roundRect(14.6, 5.8, 2.8), pins: [[0, 0, roundRect(9.6, 1.9, 0.3)]] },
];

const hull = (pts) => {
  const s = [...pts].sort((a, b) => a[0] - b[0] || a[1] - b[1]);
  const x = (o, a, b) => (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
  const half = (list) => { const h = []; for (const p of list) { while (h.length > 1 && x(h[h.length - 2], h[h.length - 1], p) <= 0) h.pop(); h.push(p); } h.pop(); return h; };
  return [...half(s), ...half([...s].reverse())];
};
// a level bar with any convex cross-section, pointing out from the turret axis at angle a
const bar = (sec, r0, r1, a, z, opt = {}) => {
  const A = P.azimuth * Math.PI / 180, E = P.elevation * Math.PI / 180, V = [Math.cos(A) * Math.cos(E), Math.sin(A) * Math.cos(E), Math.sin(E)];
  const c = Math.cos(a), s = Math.sin(a), n = sec.length;
  const p = (r, [t, h]) => k.iso([c * r - s * t, s * r + c * t, z + h], P);
  const back = sec.map((q) => p(r0, q)), front = sec.map((q) => p(r1, q));
  const turn = (q) => { let w = 0; q.forEach((u, i) => { const v = q[(i + 1) % q.length]; w += u[0] * v[1] - v[0] * u[1]; }); return k.pathOf(w < 0 ? [...q].reverse() : q, true); };
  const tone = (nx, ny) => Math.min(3, Math.max(0, Math.floor((-nx * Math.sin(A) + ny * Math.cos(A) + 1) * 2)));
  const shade = ["", "", "", ""]; let top = "", crease = "";
  for (let i = 0; i < n; i++) {
    const u = sec[i], v = sec[(i + 1) % n], len = Math.hypot(v[0] - u[0], v[1] - u[1]) || 1, nt = (v[1] - u[1]) / len, nz = -(v[0] - u[0]) / len;
    if (-s * nt * V[0] + c * nt * V[1] + nz * V[2] <= 1e-6) continue;
    const d = turn([back[i], back[(i + 1) % n], front[(i + 1) % n], front[i]]);
    if (nz > 0.72) top += d; else shade[tone(-s * nt, c * nt)] += d;
  }
  const out = c * V[0] + s * V[1] > 0, cap = turn(out ? front : back);
  shade[out ? tone(c, s) : tone(-c, -s)] += cap;
  crease = cap;
  const rib = (opt.ribs || []).map((r) => { // a groove right round the visible half of the bar
    const run = []; let flags = sec.map((u, i) => { const v = sec[(i + 1) % n], len = Math.hypot(v[0] - u[0], v[1] - u[1]) || 1, nt = (v[1] - u[1]) / len, nz = -(v[0] - u[0]) / len; return -s * nt * V[0] + c * nt * V[1] + nz * V[2] > 1e-6; });
    const from = flags.findIndex((f, i) => f && !flags[(i + n - 1) % n]);
    for (let j = 0; j <= n; j++) { const i = (from + j) % n; run.push(p(r, sec[i])); if (!flags[i]) break; }
    return k.pathOf(run);
  }).join("");
  const line = (d, t) => d ? '<path class="iso-line" data-tone="' + t + '" d="' + d + '"/>' : "";
  const edge = k.pathOf(hull([...back, ...front]), true);
  return '<g class="iso-solid" data-seamless' + (opt.lit ? " data-lit" : "") + '><path class="iso-fill" d="' + edge + '"/>' + shade.map((d, i) => d ? '<path class="iso-shade" data-shade="' + i + '" d="' + d + '"/>' : "").join("") + (top ? '<path class="iso-top" d="' + top + '"/>' : "") + line(crease, "lo") + line(rib, "lo") + '<path class="iso-line iso-edge" data-tone="' + (opt.tone || "hi") + '" d="' + edge + '"/></g>';
};
const headSvg = (i, a, ext, lit) => {
  const h = HEADS[i], pin = Math.min(6, Math.max(0, -FACE - HEAD_FRONT - ext)), o = [];
  const rod = circle(1.5, 10);
  for (const t of (Math.cos(a) * Math.sin(P.azimuth * Math.PI / 180) - Math.sin(a) * Math.cos(P.azimuth * Math.PI / 180) > 0 ? [-4, 4] : [4, -4])) o.push(bar(rod.map(([u, v]) => [u + t, v]), 19.5, 25 + ext, a, CZ, { tone: "mid" }));
  o.push(bar(h.sec, 24 + ext, 38 + ext, a, CZ, { lit, ribs: [27.5 + ext, 30 + ext, 32.5 + ext] }));
  o.push(bar(h.col, 38 + ext, HEAD_FRONT + ext, a, CZ, { lit }));
  if (pin > 0.2) for (const [t, z, sec] of h.pins) o.push(bar(sec.map(([u, v]) => [u + t, v + z]), HEAD_FRONT + ext, HEAD_FRONT + ext + pin, a, CZ, { lit }));
  const away = Math.cos(a) * Math.cos(P.azimuth * Math.PI / 180) + Math.sin(a) * Math.sin(P.azimuth * Math.PI / 180) < 0;
  return (away ? o.reverse() : o).join("");
};
const angleOf = (i, turn) => Math.PI - i * Math.PI / 3 + turn;
const HEX = Array.from({ length: 6 }, (_, i) => i * Math.PI / 3 + Math.PI / 6);
const hexRing = (r, turn) => HEX.map((a) => [Math.cos(a + turn) * r, Math.sin(a + turn) * r]);
const gearRing = (turn) => { const o = []; for (let i = 0; i < 36; i++) for (const [r, f] of [[28.7, -0.31], [32.3, -0.15], [32.3, 0.15], [28.7, 0.31]]) { const a = turn + (i + f) * Math.PI / 18; o.push([Math.cos(a) * r, Math.sin(a) * r]); } return o; };
const gearSvg = (turn) => k.solidSvg(k.extrude(gearRing(turn), 9, 4.5, P, { convex: false }), { tone: "mid" })
  + k.lineSvg(k.ring(0, 0, 25.5, 13.5, P, 56), { tone: "faint" }) + k.dotsSvg(HEX.map((a) => k.iso([Math.cos(a + turn) * 23.4, Math.sin(a + turn) * 23.4, 13.5], P)), { size: 0.5 });
// hexagon body with its six heads, far ones first
const turretSvg = (turn, active, ext) => {
  const A = P.azimuth * Math.PI / 180, toward = (a) => Math.cos(a) * Math.cos(A) + Math.sin(a) * Math.sin(A);
  const list = HEADS.map((_, i) => [i, angleOf(i, turn)]).sort((a, b) => toward(a[1]) - toward(b[1]));
  const one = ([i, a]) => headSvg(i, a, i === active ? ext : 0, i === active);
  const body = k.solidSvg(k.extrude(hexRing(19.5 / Math.cos(Math.PI / 6), turn), 13.5, 19.5, P, { convex: true, bevel: 1.2 }), { tone: "hi", crease: "lo", inner: k.lineSvg(k.ringSeam(hexRing(19.5 / Math.cos(Math.PI / 6), turn), 16, P), { tone: "faint" }) })
    + k.lineSvg(k.onTop(hexRing(18.6, turn), 33, P, true), { tone: "faint" }) + k.dotsSvg(HEX.map((a) => k.iso([Math.cos(a + turn) * 17.2, Math.sin(a + turn) * 17.2, 33], P)), { size: 0.55 });
  return list.filter((q) => toward(q[1]) < 0).map(one).join("") + body + list.filter((q) => toward(q[1]) >= 0).map(one).join("");
};
// a small box standing off the axis, turned to angle a
const block = (a, r0, r1, half, z, h, opt) => { const c = Math.cos(a), s = Math.sin(a); return k.solidSvg(k.extrude([[r0, -half], [r1, -half], [r1, half], [r0, half]].map(([r, t]) => [c * r - s * t, s * r + c * t]), z, h, P, { convex: true, bevel: opt.bevel || 0 }), opt); };
// retry spool: one turn of cable for every waiting job
const SP = { low: 56, floor: 58, roof: 72, drum: 6.5, wire: 2 };
const SIDE = -Math.PI / 4;
const spoolSvg = (jobs, turn) => {
  const n = Math.max(0, Math.min(FULL, jobs)), layers = Math.floor(n / TURN), part = n - layers * TURN, o = [];
  const r = SP.drum + layers * SP.wire, h = SP.roof - SP.floor;
  o.push(k.solidSvg(k.cylinder(0, 0, 17, SP.low, 2, P, 48, 0.5), { tone: "mid" }), k.lineSvg(k.ring(0, 0, 14.6, SP.floor, P, 44), { tone: "faint" }));
  const wound = (rad, height) => k.solidSvg(k.cylinder(0, 0, rad, SP.floor, height, P, 40), { tone: rad > SP.drum ? "hi" : "mid", crease: "none", inner: rad > SP.drum ? k.lineSvg(Array.from({ length: Math.floor(height / SP.wire - 0.01) }, (_, i) => k.sideArc(0, 0, rad, SP.floor + (i + 1) * SP.wire, P, 24)).join(""), { tone: "mid" }) : "" });
  o.push(wound(r, h));
  if (part > 0.02) o.push(wound(r + SP.wire, Math.max(0.3, part * SP.wire)));
  // the working end leaves the drum, crosses the gap between the flanges and drops through the guide eye to the brushes
  const z = Math.min(SP.roof - 1.2, SP.floor + 1 + part * SP.wire), rim = part > 0.02 ? r + SP.wire : r;
  const c = Math.cos(SIDE), s = Math.sin(SIDE);
  o.push('<path class="iso-line" data-tone="lit" style="stroke-width:1.5px" d="' + k.pathOf([[c * rim, s * rim, z], [c * 19.6, s * 19.6, 64], [c * 19.6, s * 19.6, 47]].map((q) => k.iso(q, P))) + '"/>');
  o.push(k.solidSvg(k.cylinder(0, 0, 17, SP.roof, 2, P, 48, 0.5), { tone: "hi", crease: "lo" }), k.lineSvg(k.ring(0, 0, 14.6, SP.roof + 2, P, 44), { tone: "lo" }));
  o.push(k.lineSvg([0, 1, 2, 3, 4].map((i) => k.ring(Math.cos(turn + i * Math.PI * 0.4) * 9.6, Math.sin(turn + i * Math.PI * 0.4) * 9.6, 2.9, SP.roof + 2, P, 18)).join(""), { tone: "mid" }));
  return o.join("");
};

// the signal post on each service's line: it stands while the service answers and sinks when it is dead
const beaconSvg = (y, up, glow) => {
  const z = 56.8 + 4 + 10 * up, o = [k.solidSvg(k.cylinder(-64, y, 2.5, 56.8, z - 56.8, P, 20), { tone: "mid", crease: "none", inner: k.lineSvg(k.sideArc(-64, y, 2.5, z - 2, P, 14), { tone: "faint" }) })];
  o.push(k.solidSvg(k.cylinder(-64, y, 4.2, z, 1.6, P, 24), { tone: "mid" }));
  const glass = k.cylinder(-64, y, 3.4, z + 1.6, 5.4, P, 24, 0.7);
  o.push(k.solidSvg(glass, { tone: "hi", crease: "lo", inner: glow > 0.02 ? '<path d="' + glass.fill + '" style="fill:var(--anatomy-lit);fill-opacity:' + (glow * 0.85).toFixed(2) + '"/>' : "" }));
  return o.join("");
};

// ---- fixed parts ----
function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 20))) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 4), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 9.5);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  for (const x of [-20, 15]) {
    o.push(S(k.slabOf(slab(x, -110, 5, 220, 1), 0, 3.4, P, 3, 0.4), { tone: "mid" }));
    o.push(D([-104, -70, -36, 0, 36, 70, 104].map((y) => at([x + 2.5, y, 3.4])), { size: 0.4 }));
  }
  // perforated floor strip between the rails, and a numbered floor plate in front of every outlet
  const strip = slab(-11, -108, 22, 216, 1.5);
  o.push(S(k.slabOf(strip, 0, 0.6, P, 3), { tone: "lo", crease: "none" }), L(k.planOutline(k.insetPlan(strip, 1.6), 0.6, P, 3), { tone: "faint" }), D(k.dotGrid(-6, -102, 3, 35, 6, 0.6, P), { size: 0.4, tone: "lo" }));
  SEATS.forEach((y, i) => {
    const plate = slab(-50, y - 10, 17, 20, 2);
    o.push(S(k.slabOf(plate, 0, 0.8, P, 4), { tone: "lo", crease: "none" }), L(k.planOutline(k.insetPlan(plate, 1.5), 0.8, P, 4), { tone: "faint" }));
    o.push(D(Array.from({ length: i + 1 }, (_, j) => at([-44 + Math.floor(j / 3) * 5, y - 5 + (j % 3) * 5, 0.8])), { size: 0.8, tone: "mid" }));
  });
  for (const y of [-114, 109]) o.push(S(k.slabOf(slab(-24, y, 48, 5, 1.2), 0, 7, P, 3, 0.5), { tone: "mid" }), D([-19, 19].map((x) => at([x, y + 2.5, 7])), { size: 0.45 }));
  return o.join("");
}
// outlet wall: everything on it is drawn in the plane x = const
const face = (x, pts, closed = true) => k.pathOf(pts.map(([y, z]) => at([x, y, z])), closed);
const WALL = slab(-70, -108, 12, 216, 1);
function wall() {
  const o = [];
  const post = (y) => S(k.slabOf(slab(-73, y, 17, 10, 1.5), 0, 88, P, 4, 0.7), { tone: "mid", inner: L([14, 60].map((z) => k.sideSeam(slab(-73, y, 17, 10, 1.5), z, P, 4)).join(""), { tone: "faint" }) }) + D([[7, y + 2.6], [7, y + 7.4], [81, y + 2.6], [81, y + 7.4]].map(([z, yy]) => at([-56, yy, z])), { size: 0.45 });
  o.push(post(-118));
  o.push(S(k.slabOf(WALL, 0, 52, P, 3), { tone: "mid", crease: "none", inner: L(k.sideSeam(WALL, 5, P, 3), { tone: "faint" }) }));
  o.push(S(k.slabOf(slab(-72, -108, 16, 216, 1), 52, 3, P, 3, 0.6), { tone: "mid" }));
  SEATS.slice().reverse().forEach((y) => o.push(S(k.cylinder(-64, y, 5.4, 55, 1.8, P, 24), { tone: "mid" }), D([0.2, 1.5, 2.8].map((a) => at([-64 + Math.cos(a) * 4.7, y + Math.sin(a) * 4.7, 56.8])), { size: 0.4 }), `<g data-beacon="${SEATS.indexOf(y)}">${beaconSvg(y, 1, y === SEATS[0] ? 1 : 0)}</g>`));
  SEATS.forEach((y, i) => {
    const h = HEADS[i], turnIn = (sec, t = 0, z = 0) => sec.map(([u, v]) => [y - u - t, CZ + v + z]);
    o.push(S(k.slabOf(slab(-58, y - 13, 2, 26, 0.5), 9, 28, P, 2), { tone: "hi", crease: "faint" }));
    o.push(L(face(FACE, turnIn(roundRect(22, 24, 3))), { tone: "faint" }));
    o.push(D([[-9.2, 12.4], [9.2, 12.4], [-9.2, 33.6], [9.2, 33.6]].map(([d, z]) => at([FACE, y + d, z])), { size: 0.45 }));
    o.push(`<path class="iso-shade" data-shade="1" d="${face(FACE, turnIn(h.col))}"/>`, L(face(FACE, turnIn(h.col)), { tone: "mid" }));
    h.pins.forEach(([t, z, sec]) => o.push(`<path style="fill:var(--anatomy-mid)" d="${face(FACE, turnIn(sec, t, z))}"/>`));
  });
  o.push(post(108));
  return o.join("");
}
function carriage() {
  const o = [];
  for (const y of [-19, 13]) for (const x of [-21.5, 13.5]) o.push(S(k.slabOf(slab(x, y, 8, 6, 1), 1.4, 2.6, P, 3), { tone: "mid", crease: "none" }));
  const c = slab(-26, -28, 52, 56, 3);
  o.push(S(k.slabOf(c, 4, 4, P, 5, 0.6), { tone: "mid", inner: L(k.sideSeam(c, 5.6, P, 5), { tone: "faint" }) }), D(k.corners(c, 3.4).map(([x, y]) => at([x, y, 8])), { size: 0.45 }));
  o.push(S(k.cylinder(0, 0, 11, 8, 1, P, 32), { tone: "lo", crease: "none" }));
  return o.join("");
}
function rack() {
  const o = [];
  const RACK = slab(32.8, -106, 9, 212, 0.4);
  const tooth = PITCH / 6, teeth = [];
  o.push(S(k.slabOf(RACK, 0, 13.5, P, 1), { tone: "mid", crease: "lo", inner: L(k.sideSeam(RACK, 3.4, P, 1) + k.sideSeam(RACK, 8.9, P, 1), { tone: "faint" }) }));
  for (let y = SEATS[5] - 4 * tooth; y < SEATS[0] + 4.9 * tooth; y += tooth) teeth.push([[33, y - 1.05], [29.4, y - 0.35], [29.4, y + 0.35], [33, y + 1.05]].map(([x, d]) => [x, d + tooth / 2]));
  o.push(`<path class="iso-top" d="${teeth.map((t) => k.onTop(t, 13.5, P, true)).join("")}"/>`, L(teeth.map((t) => k.onTop(t, 13.5, P)).join(""), { tone: "mid" }));
  // one stop mark for each outlet, on the top and on the scale in front
  o.push(D(SEATS.map((y) => at([37.4, y, 13.5])), { size: 0.7, tone: "hi" }), L(SEATS.map((y) => k.ring(37.4, y, 2.2, 13.5, P, 18)).join(""), { tone: "lo" }));
  const t = k.sideTicks(-100, 100, 4, 4, 41.8, 13.5, [2.4, 4.6], P, "y");
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }));
  o.push(D([-88, -44, 0, 44, 88].map((y) => at([41.8, y, 1.8])), { size: 0.45 }));
  return o.join("");
}
// hub with the three bus rings, brush box, cap: none of it turns or changes
const RINGS = [35.2, 39.2, 43.2];
function hub() {
  const o = [];
  const c = Math.cos(SIDE), s = Math.sin(SIDE);
  o.push(S(k.cylinder(0, 0, 14, 33, 1.2, P, 40), { tone: "mid" }), S(k.cylinder(0, 0, 10.6, 34.2, 12.6, P, 36), { tone: "mid", crease: "none" }));
  RINGS.forEach((z) => o.push(S(k.cylinder(0, 0, 12, z, 2.2, P, 40), { tone: "hi", crease: "lo" })));
  RINGS.forEach((z) => o.push(block(SIDE, 12, 16.5, 2.4, z + 0.4, 1.4, { tone: "hi", crease: "none" })));
  o.push(block(SIDE, 16, 24, 6, 33.6, 13.4, { tone: "mid", crease: "lo", bevel: 0.6 }));
  o.push(D([[17.6, -4.4], [17.6, 4.4], [22.4, -4.4], [22.4, 4.4]].map(([r, t]) => at([c * r - s * t, s * r + c * t, 47])), { size: 0.4 }));
  o.push(S(k.cylinder(0, 0, 12.6, 47, 2, P, 40), { tone: "mid" }), S(k.cylinder(0, 0, 6, 49, 7, P, 28), { tone: "mid", crease: "none" }), S(k.cylinder(0, 0, 8.4, 53.6, 2.4, P, 32), { tone: "mid", crease: "none" }));
  return o.join("");
}
function guide() {
  const c = Math.cos(SIDE), s = Math.sin(SIDE), o = [];
  o.push(S(k.cylinder(c * 23.6, s * 23.6, 1.3, 47, 17.4, P, 14), { tone: "mid", crease: "none" }), block(SIDE, 18, 25.2, 1.9, 64.4, 1.8, { tone: "mid", crease: "none" }));
  o.push(D([at([c * 23.6, s * 23.6, 66.2])], { size: 0.5 }), L(k.ring(c * 19.6, s * 19.6, 1, 66.2, P, 12), { tone: "hi" }));
  return o.join("");
}
function collector() {
  const o = [S(k.cylinder(0, 0, 5, 74, 1.6, P, 6), { tone: "mid" }), S(k.cylinder(0, 0, 2.3, 75.6, 5.4, P, 18), { tone: "mid", crease: "none" })];
  o.push(S(k.slabOf(slab(-10, -4.5, 20, 9, 1.4), 81, 2.6, P, 4, 0.4), { tone: "mid" }));
  for (const x of [-6, 0, 6]) o.push(S(k.slabOf(slab(x - 1.6, -3, 3.2, 6, 0.6), 83.6, 1.6, P, 2), { tone: "hi", crease: "none" }));
  return o.join("");
}
function bus() {
  const o = [];
  for (const x of [-6, 0, 6]) o.push(S(k.slabOf(slab(x - 1.1, -116, 2.2, 232, 0.3), 85.2, 2, P, 1), { tone: "hi", crease: "lo" }));
  for (const y of [-118, 108]) {
    for (const x of [-6, 0, 6]) o.push(S(k.slabOf(slab(x - 2, y + 1.9, 4, 6.2, 0.8), 87.2, 1.4, P, 2), { tone: "mid", crease: "none" }));
    const arm = slab(-73, y, 84, 10, 1.5);
    o.push(S(k.slabOf(arm, 88.6, 5, P, 4, 0.7), { tone: "mid" }), L(k.planOutline(k.insetPlan(arm, 2.4), 93.6, P, 4), { tone: "faint" }), D([[-68, 2.8], [-68, 7.2], [-60, 2.8], [-60, 7.2], [-6, 5], [0, 5], [6, 5]].map(([x, d]) => at([x, y + d, 93.6])), { size: 0.45 }));
  }
  o.push(k.faceTextSvg(k.topMatrix([-32, 115.3], 93.6, P, "x"), "BUS", { size: 6.4, tone: "mid", anchor: "middle" }));
  return o.join("");
}

const y0 = SEATS[0];
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A turret adapter in front of a wall with six different outlets. The turret carries six plug heads and rolls along a toothed rack, so the matching head always faces its outlet and slides in. Three bus bars overhead feed three contact rings that never change. On top, a spool winds up cable while an outlet is dead and plays it out when power returns.",
  body: [
    base(), wall(),
    `<g data-part="low" transform="${k.translateAlong(P, [0, y0, 0])}">${carriage()}<g data-part="gear">${gearSvg(0)}</g></g>`,
    rack(),
    `<g data-part="high" transform="${k.translateAlong(P, [0, y0, 0])}"><g data-part="turret">${turretSvg(0, 0, 0)}</g>${hub()}<g data-part="spool">${spoolSvg(0, 0)}</g>${guide()}${collector()}</g>`,
    bus(),
  ],
});

const NAMES = ["WhatsApp", "UPI", "ABDM", "claims", "lab", "MFC"];
const live = `
const P = ${JSON.stringify(P)};
const k = { iso, extrude, solidSvg, lineSvg, dotsSvg, cylinder, ring, ringSeam, sideArc, onTop, pathOf };
const FACE = ${FACE}, REACH = ${REACH}, HEAD_FRONT = ${HEAD_FRONT}, CZ = ${CZ}, GEAR = ${GEAR}, SEATS = ${JSON.stringify(SEATS)}, TURN = ${TURN}, FULL = ${FULL}, SP = ${JSON.stringify(SP)}, SIDE = ${SIDE};
const HEADS = ${JSON.stringify(HEADS, (key, v) => typeof v === "number" ? Math.round(v * 1000) / 1000 : v)};
const circle = ${circle.toString()};
const hull = ${hull.toString()};
const bar = ${bar.toString()};
const headSvg = ${headSvg.toString()};
const angleOf = ${angleOf.toString()};
const HEX = Array.from({ length: 6 }, (_, i) => i * Math.PI / 3 + Math.PI / 6);
const hexRing = ${hexRing.toString()};
const gearRing = ${gearRing.toString()};
const gearSvg = ${gearSvg.toString()};
const turretSvg = ${turretSvg.toString()};
const spoolSvg = ${spoolSvg.toString()};
const NAMES = ${JSON.stringify(NAMES)};
const part = (n) => svg.querySelector('[data-part="' + n + '"]');
const low = part("low"), high = part("high"), gear = part("gear"), turret = part("turret"), spool = part("spool");
const beacons = SEATS.map((_, i) => svg.querySelector('[data-beacon="' + i + '"]')), up = SEATS.map(() => 1), glow = SEATS.map(() => 0), seenUp = [];
const beaconSvg = ${beaconSvg.toString()};
const still = matchMedia("(prefers-reduced-motion: reduce)");
const COME = 5, GO = 11;                       // sample rates: jobs per second that arrive while dead, and that leave once back
let want = 0, seat = 0, y = SEATS[0], speed = 0, ext = 0, jobs = 0, dead = false, spin = 0;
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false, idle = 0, dir = 1, beat = 0, seen = "", seenTurret = "", seenSpool = "";
const plugged = () => ext > REACH - 0.3;
function say() {
  if (seat !== want || Math.abs(y - SEATS[want]) > 0.5) return "turning to " + NAMES[want];
  if (dead && plugged()) return NAMES[seat] + " · dead · " + Math.round(jobs) + " waiting";
  if (jobs > 0.5) return NAMES[seat] + " · back · " + Math.round(jobs) + " waiting";
  return NAMES[seat] + (plugged() ? " · connected · 0 waiting" : " · plugging in");
}
function draw() {
  const move = translateAlong(P, [0, y, 0]), turn = (SEATS[0] - y) / GEAR;
  low.setAttribute("transform", move); high.setAttribute("transform", move);
  const t = turn.toFixed(4) + "|" + ext.toFixed(2) + "|" + seat;
  if (t !== seenTurret) { if (seenTurret.split("|")[0] !== turn.toFixed(4)) gear.innerHTML = gearSvg(turn); turret.innerHTML = turretSvg(turn, seat, ext); seenTurret = t; }
  const s = jobs.toFixed(2) + "|" + spin.toFixed(3);
  if (s !== seenSpool) { spool.innerHTML = spoolSvg(jobs, spin); seenSpool = s; }
  beacons.forEach((b, i) => { const t = up[i].toFixed(2) + "|" + glow[i].toFixed(2); if (t !== seenUp[i]) { b.innerHTML = beaconSvg(SEATS[i], up[i], glow[i]); seenUp[i] = t; } });
  const text = say();
  if (text !== seen) { seen = text; readout.textContent = text; stage.setAttribute("aria-valuenow", want); stage.setAttribute("aria-valuetext", text.replace(/ · \\d+ waiting/, dead ? ", jobs waiting on the spool" : jobs > 0.5 ? ", sending the waiting jobs" : ", nothing waiting")); }
}
const ease = (a, b, dt, t) => still.matches || Math.abs(b - a) < 0.01 ? b : a + (b - a) * (1 - Math.exp(-dt / t));
function step(dt) {
  if (want !== seat) dead = false;             // leaving an outlet restores it; the spool must empty before the head lets go
  if (dead && plugged()) { const n = Math.min(FULL, jobs + COME * dt); spin += (n - jobs) * 1.1; jobs = n; }
  else if (jobs > 0) { const n = Math.max(0, jobs - (want !== seat ? 3 : 1) * GO * dt); spin -= (jobs - n) * 1.1; jobs = n; }
  SEATS.forEach((_, i) => { const off = dead && i === seat; up[i] = ease(up[i], off ? 0 : 1, dt, 0.12); glow[i] = ease(glow[i], !off && i === seat && plugged() ? 1 : 0, dt, 0.1); });
  const goal = SEATS[want];
  if (want !== seat && jobs === 0) { ext = still.matches ? 0 : Math.max(0, ext - Math.max(3, ext * 9) * dt); if (ext < 0.05) { ext = 0; seat = want; } }
  if (ext === 0) { // a damped spring along the rack, with a speed limit
    if (still.matches) { y = goal; speed = 0; }
    else for (let i = 0; i < 4; i++) { const h = dt / 4; speed += ((goal - y) * 90 - speed * 19) * h; speed = Math.max(-150, Math.min(150, speed)); y += speed * h; }
    if (Math.abs(goal - y) < 0.06 && Math.abs(speed) < 0.6) { y = goal; speed = 0; }
  }
  if (seat === want && y === goal && ext < REACH) ext = still.matches ? REACH : Math.min(REACH, ext + Math.max(1.2, (REACH - ext) * 7.5) * dt);
}
function tour(dt) {
  if (seat !== want || !plugged()) return;
  clock += dt;
  const cut = beat % 3 === 1;
  if (cut && clock > 0.7 && clock < 3.6) dead = true; else if (cut) dead = false;
  if (clock > (cut ? 6.2 : 1.7)) { clock = 0; beat++; if (want + dir > 5 || want + dir < 0) dir = -dir; want += dir; }
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  if (touring) tour(dt);
  step(dt); draw();
  const rest = !touring && seat === want && plugged() && ext === REACH && (dead ? jobs === FULL : jobs === 0) && up[seat] === (dead ? 0 : 1) && glow[seat] === (dead ? 0 : 1);
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const hold = () => { touring = false; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; clock = 0; dead = false; run(); }, dead ? 7000 : 4200); run(); };
const go = (n) => { want = Math.min(5, Math.max(0, n)); hold(); };
const cut = () => { if (seat === want && y === SEATS[want]) dead = !dead; hold(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
const SPOT = SEATS.map((s) => iso([FACE, s, CZ], P)[0]);
const near = (e) => { const b = svg.getBoundingClientRect(), x = (e.clientX - b.left) / b.width * ${WIDTH}; return SPOT.reduce((best, s, i) => Math.abs(s - x) < Math.abs(SPOT[best] - x) ? i : best, 0); };
let picked = false;
stage.addEventListener("pointermove", (e) => { if (e.pointerType === "touch") return; const n = near(e); if (n !== want || touring) go(n); });
stage.addEventListener("pointerdown", (e) => { const n = near(e); picked = n !== want; if (picked) go(n); });
stage.addEventListener("click", () => { if (!picked) cut(); picked = false; });
stage.addEventListener("keydown", (e) => {
  if (e.key === " " || e.key === "Enter") { e.preventDefault(); cut(); return; }
  const n = { ArrowRight: want + 1, ArrowUp: want + 1, ArrowLeft: want - 1, ArrowDown: want - 1, Home: 0, End: 5 }[e.key];
  if (n === undefined) return; e.preventDefault(); go(n);
});
if (still.matches) { ext = REACH; glow[0] = 1; }
draw();
`;

export default {
  fig: "Fig 1", title: "Turret adapter", hint: "Hover: pick. Click: cut the line", readout: "WhatsApp · plugging in",
  keys: [{ mark: "lit", label: "Plug head in use: the adapter for one service" }, { mark: "raised", label: "Three bus bars, three rings: the one interface our apps see" }, { mark: "flat", label: "Spool on top: jobs waiting to be retried" }],
  caption: "The turret rolls along a toothed rack, one sixth of a turn per outlet, so the right head always meets the right outlet: WhatsApp, UPI, ABDM, claims, lab, MFC. The bus side never changes. When an outlet goes dead, each waiting job winds one turn onto the spool, and the head lets go only after the spool has emptied.",
  stage: `role="slider" aria-label="Turret adapter: arrow keys pick an outside service, space cuts or restores its outlet" aria-valuemin="0" aria-valuemax="5" aria-valuenow="0" aria-valuetext="WhatsApp, plugging in"`,
  svg, live,
};

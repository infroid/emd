// The key bank: one frame, three clinics, one key. The key opens the drawers of its own clinic.
// Carried to another clinic it goes in, will not turn, and the counter still clicks.
import * as k from "./kit/iso-kit.mjs";

const WIDTH = 640, HEIGHT = 432;
const PLATE = { x: -114, y: -56, w: 268, d: 130, r: 8 };
const CAB = { x: -92, y: -46, w: 184, d: 46, r: 3 };
const COLS = [-86, -26, 34];                 // left edge of each clinic's drawers
const DW = 42, DH = 17, ROWS = [38, 57, 76]; // drawer width, height, bottom of each row
const LZ = 20;                               // height of the lock axis
const TOP = 104;

const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), ...k.boxCorners(CAB, 0, TOP + 5)], WIDTH, HEIGHT, { pad: 22, azimuth: 59 });

// Everything below runs at build time and again in the page, so both draw the same parts.
const shared = String.raw`
const COLS = ${JSON.stringify(COLS)}, DW = ${DW}, DH = ${DH}, ROWS = ${JSON.stringify(ROWS)}, LZ = ${LZ};
const LX = COLS.map((x) => x + 17);
const BOLT = 9;                                  // how far a bolt bar slides
const GEAR = BOLT / (Math.PI / 2);               // pinion radius: a quarter turn moves the bar by BOLT
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const at = (p) => k.iso(p, P);
const slab = (x, y, z, w, d, h, r = 0, bevel = 0) => k.slabOf({ x, y, w, d, r }, z, h, P, r > 2 ? 5 : 3, bevel);
const onFace = (y, pts, closed = true) => k.pathOf(pts.map(([x, z]) => at([x, y, z])), closed);
const rect = (y, x0, z0, x1, z1) => onFace(y, [[x0, z0], [x1, z0], [x1, z1], [x0, z1]]);
const cam = k.cameraOf(P);
const VIEW = [cam.cosA * cam.cosE, cam.sinA * cam.cosE, cam.sinE];
const LEN = Math.hypot(1, 1.2), LIGHT = [-cam.sinA / LEN, cam.cosA / LEN, 1.2 / LEN];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const band = (s) => (s < 0 ? 0 : s < 0.2 ? 1 : s < 0.42 ? 2 : s < 0.62 ? 3 : 4);
const hull = (points) => {
  const p = [...points].sort((a, b) => a[0] - b[0] || a[1] - b[1]);
  const side = (list) => { const o = []; for (const q of list) { while (o.length > 1 && (o[o.length - 1][0] - o[o.length - 2][0]) * (q[1] - o[o.length - 2][1]) - (o[o.length - 1][1] - o[o.length - 2][1]) * (q[0] - o[o.length - 2][0]) <= 0) o.pop(); o.push(q); } return o.slice(0, -1); };
  return [...side(p), ...side(p.reverse())];
};
// A convex prism on any axis: polygon in (u, v), pushed along a from s0 to s1.
function prism(o, a, u, v, poly, s0, s1) {
  const n = poly.length, put = (s, [x, y]) => at([0, 1, 2].map((i) => o[i] + a[i] * s + u[i] * x + v[i] * y));
  const lo = poly.map((q) => put(s0, q)), hi = poly.map((q) => put(s1, q)), tones = ["", "", "", "", ""], seen = [], crease = [];
  for (let j = 0; j < n; j++) {
    const [x0, y0] = poly[j], [x1, y1] = poly[(j + 1) % n], m = Math.hypot(x1 - x0, y1 - y0) || 1;
    const nrm = [0, 1, 2].map((i) => (u[i] * (y1 - y0) - v[i] * (x1 - x0)) / m);
    seen.push(dot(nrm, VIEW) > 1e-6);
    if (seen[j]) tones[band(dot(nrm, LIGHT))] += k.pathOf([lo[j], lo[(j + 1) % n], hi[(j + 1) % n], hi[j]], true);
  }
  const front = dot(a, VIEW) > 0, cap = front ? hi : lo, nc = front ? a : a.map((c) => -c);
  tones[band(dot(nc, LIGHT))] += k.pathOf(cap, true);
  for (let j = 0; j < n; j++) {
    if (seen[j]) crease.push(k.pathOf([cap[j], cap[(j + 1) % n]]));
    const i = (j - 1 + n) % n, p = poly[i], q = poly[j], r = poly[(j + 1) % n];
    const turn = Math.abs(Math.atan2((q[0] - p[0]) * (r[1] - q[1]) - (q[1] - p[1]) * (r[0] - q[0]), (q[0] - p[0]) * (r[0] - q[0]) + (q[1] - p[1]) * (r[1] - q[1])));
    if (seen[i] && seen[j] && turn > 0.5) crease.push(k.pathOf([lo[j], hi[j]]));
  }
  const edge = k.pathOf(hull([...lo, ...hi]), true);
  return { fill: edge, outline: edge, crease: crease.join(""), top: tones[4], shades: tones.slice(0, 4) };
}
const circle = (r, n = 32, cx = 0, cy = 0) => Array.from({ length: n }, (_, i) => [cx + r * Math.cos(i / n * Math.PI * 2), cy + r * Math.sin(i / n * Math.PI * 2)]);
// a round part lying along y, seen from its near end
const barrel = (x, z, r, y0, y1, n = 32) => prism([x, 0, z], [0, 1, 0], [1, 0, 0], [0, 0, 1], circle(r, n), y0, y1);
const ringAt = (x, y, z, r, n = 36) => k.pathOf(circle(r, n).map(([u, v]) => at([x + u, y, z + v])), true);

function pull(x, y, z, lit) {
  return S(slab(x + 9, y, z + 3.4, 2, 2.4, 2.2), { tone: "mid", lit }) + S(slab(x + 21, y, z + 3.4, 2, 2.4, 2.2), { tone: "mid", lit })
    + S(slab(x + 8, y + 2.4, z + 3.2, 16, 1.6, 2.6, 0.7), { tone: "hi", lit });
}
function drawerFront(x, y, z, lit) {
  const f = y + 3;
  return S(slab(x, y, z, DW, 3, DH, 0.8, 0.5), { tone: "hi", lit, crease: "lo" })
    + L(rect(f, x + 6, z + 8.4, x + 26, z + 14.2), { tone: "lo" }) + L(rect(f, x + 7.4, z + 9.4, x + 24.6, z + 13.2), { tone: "faint" })
    + D([[x + 2.4, 2.4], [x + 2.4, 14.6], [x + 33, 2.4], [x + 33, 14.6]].map(([a, b]) => at([a, f, z + b])), { size: 0.42 })
    + pull(x, f, z, lit);
}
// One drawer pulled out by "out". Folders stand in it, one record each.
function drawer(col, row, out, lit) {
  const x = COLS[col], z = ROWS[row], o = [];
  if (out > 0.15) {
    const top = z + 13, dark = (d) => '<path class="iso-shade" data-shade="0" d="' + d + '"/>';
    o.push(dark(rect(0, x, z, x + DW, z + DH)), L(rect(0, x, z, x + DW, z + DH), { tone: "mid" }));
    o.push(S(slab(x + 0.6, 0, z + 1, 1.4, out, 12), { tone: "mid" }));
    o.push(dark(k.pathOf([[x + 2, 0], [x + DW - 2, 0], [x + DW - 2, out], [x + 2, out]].map(([a, b]) => at([a, b, top])), true)));
    for (let i = 7; i >= 0; i--) {
      const y = out - 3 - i * 4.1, show = Math.min(1, Math.max(0, y / 2));
      if (show <= 0) continue;
      const tab = x + 5 + ((i * 2) % 5) * 5.6;
      const card = onFace(y, [[x + 3, z + 2], [x + DW - 3, z + 2], [x + DW - 3, z + 12.6], [tab + 9, z + 12.6], [tab + 8, z + 15.4], [tab + 1, z + 15.4], [tab, z + 12.6], [x + 3, z + 12.6]]);
      o.push('<g opacity="' + show.toFixed(2) + '"><path class="iso-top" d="' + card + '"/>' + L(card, { tone: "mid" }) + "</g>");
    }
    o.push(S(slab(x + DW - 2, 0, z + 1, 1.4, out, 12), { tone: "mid", inner: L(k.segment([x + DW - 0.6, 0, z + 6], [x + DW - 0.6, out, z + 6], P), { tone: "faint" }) + L(k.segment([x + DW - 0.6, 0, z + 8.4], [x + DW - 0.6, out, z + 8.4], P), { tone: "faint" }) }));
  }
  o.push(drawerFront(x, out, z, lit));
  return o.join("");
}
// the lock: a flange, a pinion and a rotor with the key slot. a = how far it is turned
function lock(col, a) {
  const x = LX[col], o = [];
  o.push(S(barrel(x, LZ, GEAR + 0.6, 2, 5), { tone: "mid" }));
  const teeth = [];
  for (let i = 0; i < 16; i++) { const t = i / 16 * Math.PI * 2 - a; teeth.push(k.segment([x + Math.cos(t) * 4.4, 5, LZ + Math.sin(t) * 4.4], [x + Math.cos(t) * (GEAR + 0.6), 5, LZ + Math.sin(t) * (GEAR + 0.6)], P)); }
  o.push(L(teeth.join(""), { tone: "lo" }), S(barrel(x, LZ, 4.4, 5, 7), { tone: "hi" }));
  const c = Math.cos(a), s = Math.sin(a), slot = [[-0.8, -3], [0.8, -3], [0.8, 3], [-0.8, 3]].map(([u, v]) => at([x + u * c + v * s, 7, LZ - u * s + v * c]));
  o.push('<path class="iso-shade" data-shade="0" d="' + k.pathOf(slot, true) + '"/>', L(k.pathOf(slot, true), { tone: "hi" }));
  return o.join("");
}
// The key lies along y. slide = how far it has gone in, a = how far it is turned.
const TIP = 13, BLOCK = 33;
function key(x, slide, a) {
  const c = Math.cos(a), s = Math.sin(a), y = -slide, face = 7;
  const up = [s, 0, c], side = [c, 0, -s], back = [0, 1, 0];                 // up = the way the bow stands
  const from = Math.max(face, TIP + y), out = [];
  const bit = (y0, y1, len) => { const a0 = Math.max(face, y0 + y), a1 = y1 + y; return a1 - a0 < 0.1 ? "" : S(prism([x, 0, LZ], side, back, up, [[a0, -len], [a1, -len], [a1, -1.4], [a0, -1.4]], -0.7, 0.7), { tone: "hi", lit: true }); };
  const bits = bit(TIP + 1, TIP + 4, 5.4) + bit(TIP + 5.2, TIP + 8, 4);
  const shaft = S(barrel(x, LZ, 1.7, from, BLOCK + y, 20), { tone: "hi", lit: true });
  out.push(dot(up, VIEW) > 0 ? bits + shaft : shaft + bits);
  const r = 9, cy = 52 + y;
  const bow = S(prism([x, 0, LZ], side, back, up, hull([...circle(r, 40, cy, 0), [cy - r - 1.6, -3], [cy - r - 1.6, 3]]), -1.2, 1.2), { tone: "hi", lit: true, crease: "mid" });
  const near = dot(side, VIEW) > 0 ? 1.2 : -1.2, place = ([u, v]) => at([x + side[0] * near + up[0] * v, u, LZ + side[2] * near + up[2] * v]);
  const hole = k.pathOf(circle(4.6, 32, cy + 1.4, 0).map(place), true), pip = place([cy - 6.2, 0]);
  const behind = S(barrel(x, LZ, 2.8, BLOCK + 6 + y, cy - r - 1.2, 24), { tone: "mid" });
  return [out.join(""), behind + bow + '<path class="iso-shade" data-shade="0" d="' + hole + '"/>' + L(hole, { tone: "lit" }) + D([pip], { size: 1.1, tone: "hi" })];
}
`;
const make = new Function("k", "P", `${shared}\nreturn { LX, BOLT, GEAR, slab, rect, onFace, barrel, ringAt, drawer, lock, key, prism, circle };`);
const G = make(k, P);
const { LX, slab, rect, barrel, ringAt } = G;

const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 22))) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 11);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // rule with one mark per clinic
  const y0 = PLATE.y + PLATE.d - 13;
  o.push(S(slab(-92, y0, 0, 186, 6, 0.6, 1), { tone: "lo", crease: "none" }));
  const t = k.topTicks(-88, 90, 4, 5, y0 + 0.6, 0.6, [1.8, 3], P);
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }));
  o.push(...LX.map((x) => `<path class="iso-top" d="${k.onTop([[x - 2.4, y0 + 5.6], [x + 2.4, y0 + 5.6], [x, y0 + 1.6]], 0.6, P, true)}"/>` + L(k.onTop([[x - 2.4, y0 + 5.6], [x + 2.4, y0 + 5.6], [x, y0 + 1.6]], 0.6, P, true), { tone: "hi" })));
  // name plate
  o.push(S(slab(108, 38, 0, 34, 15, 0.8, 2), { tone: "lo" }), L(k.planOutline({ x: 109.6, y: 39.6, w: 30.8, d: 11.8, r: 1 }, 0.8, P), { tone: "faint" }));
  o.push(k.faceTextSvg(k.topMatrix([125, 48], 0.8, P, "x"), "CORE", { size: 7, tone: "mid", anchor: "middle" }));
  return o.join("");
}
function cabinet() {
  const o = [];
  o.push(S(k.slabOf({ x: CAB.x + 2, y: CAB.y + 2, w: CAB.w - 4, d: CAB.d - 4, r: 2 }, 0, 4, P, 4), { tone: "lo" }));
  o.push(S(k.slabOf(CAB, 4, TOP - 4, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(CAB, 34, P, 4), { tone: "faint" }) + L(k.sideSeam(CAB, 95, P, 4), { tone: "faint" }) }));
  // side panel: louvres and screws on the right wall
  const wall = (y0, z0, y1, z1) => k.pathOf([[y0, z0], [y1, z0], [y1, z1], [y0, z1]].map(([y, z]) => at([CAB.x + CAB.w, y, z])), true);
  o.push(L(wall(-41, 39, -5, 90), { tone: "lo" }));
  for (let z = 46; z < 86; z += 5) o.push(`<path class="iso-shade" data-shade="0" d="${wall(-35, z, -11, z + 1.8)}"/>`, L(wall(-35, z, -11, z + 1.8), { tone: "mid" }));
  o.push(D([[-38, 42], [-8, 42], [-38, 87], [-8, 87]].map(([y, z]) => at([CAB.x + CAB.w, y, z])), { size: 0.45 }));
  // cap
  const cap = { x: CAB.x - 3, y: CAB.y - 3, w: CAB.w + 6, d: CAB.d + 6, r: 4 };
  o.push(S(k.slabOf(cap, TOP, 5, P, 5, 0.9), { tone: "mid" }), L(k.planOutline(k.insetPlan(cap, 4), TOP + 5, P), { tone: "lo" }));
  o.push(D(k.corners(cap, 7).map(([x, y]) => at([x, y, TOP + 5])), { size: 0.5 }));
  for (const x of COLS) {                       // one lid per clinic, each with its own two screws and a lifting ring
    const lid = { x: x + 1, y: -36, w: 50, d: 26, r: 2 };
    o.push(S(k.slabOf(lid, TOP + 5, 1.4, P, 4, 0.4), { tone: "mid" }), D([[lid.x + 4, -23], [lid.x + 46, -23]].map(([a, b]) => at([a, b, TOP + 6.4])), { size: 0.45 }));
    o.push(L([0, 1, 2, 3].map((i) => k.planOutline({ x: lid.x + 13, y: -32 + i * 5, w: 24, d: 1.8, r: 0.9 }, TOP + 6.4, P)).join(""), { tone: "lo" }));
  }
  // lock band and header strip
  LX.forEach((x, c) => {
    o.push(S(barrel(x, LZ, 11.4, 0, 2, 44), { tone: "mid" }), L(ringAt(x, 2, LZ, 9.2), { tone: "faint" }), D([45, 135, 225, 315].map((d) => at([x + Math.cos(d / 57.3) * 10.2, 2, LZ + Math.sin(d / 57.3) * 10.2])), { size: 0.4 }));
    const w = 7 + c * 5;                        // clinic mark: one, two or three pips
    o.push(S(slab(x - 11, 0, 96.6, 22, 1, 6, 0.4), { tone: "mid", crease: "none" }));
    o.push(D(Array.from({ length: c + 1 }, (_, i) => at([x - c * 2.6 + i * 5.2, 1, 99.6])), { size: 1.25, tone: "hi" }));
  });
  for (const x of [-34.5, 25.5]) o.push(L(k.segment([x, 0, 34], [x, 0, 95], P), { tone: "faint" }));
  return o.join("");
}
// the trip bar: a key going in pushes it, the counter clicks
const tripBar = () => S(slab(-90, 3, 5.6, 200, 2.2, 2.6, 0.5), { tone: "mid", crease: "none" }) + LX.map((x) => S(slab(x - 1.6, 3, 8.2, 3.2, 2.2, 3.4, 0.4), { tone: "mid" })).join("");
const tripGuides = () => [-80, -20, 40, 86].map((x) => S(slab(x - 2.4, 0, 4.4, 4.8, 6.4, 5, 0.6), { tone: "mid" }) + D([at([x, 6.4, 6.9])], { size: 0.4 })).join("");
// a bolt bar in its shut position: rack foot over the pinion, upright across the drawers
function bolt(c) {
  const x = COLS[c], z = LZ + G.GEAR + 0.3;
  const teeth = []; for (let i = 1; i < 14; i++) teeth.push(k.segment([x + 5 + i * 2.25, 6, z], [x + 5 + i * 2.25, 6, z + 1.7], P));
  return S(slab(x + 5, 3.2, z, 31, 2.8, 4.2, 0.4), { tone: "mid", inner: "" }) + L(teeth.join(""), { tone: "lo" })
    + S(slab(x + 35, 3.2, z, 7, 2.8, 95.4 - z, 0.8, 0.4), { tone: "hi", crease: "lo" })
    + ROWS.map((r) => L(rect(6, x + 36.6, r + 3, x + 40.4, r + 14), { tone: "lo" })).join("") + D([at([x + 38.5, 6, 33.4])], { size: 0.45 });
}
const strap = (c, z) => { const x = COLS[c]; return S(slab(x + 32.4, 0, z, 2, 6.6, 2.8, 0.3), { tone: "mid" }) + S(slab(x + 53, 0, z, 2, 6.6, 2.8, 0.3), { tone: "mid" }) + S(slab(x + 32.4, 6.6, z, 22.6, 1.3, 2.8, 0.3), { tone: "mid", crease: "none" }) + D([at([x + 33.6, 7.9, z + 1.4]), at([x + 53.8, 7.9, z + 1.4])], { size: 0.38 }); };
function rails() {
  const o = [];
  for (const y of [21, 51]) o.push(S(slab(-94, y, 0, 188, 5, 4, 1, 0.4), { tone: "mid" }), D([-88, -38, 22, 86].map((x) => at([x, y + 2.5, 4])), { size: 0.4 }));
  return S(slab(-100, 17, 0, 6, 43, 8, 1.2, 0.5), { tone: "mid" }) + D([at([-97, 23, 8]), at([-97, 54, 8])], { size: 0.45 }) + o.join("") + S(slab(94, 17, 0, 6, 43, 8, 1.2, 0.5), { tone: "mid" }) + D([at([97, 23, 8]), at([97, 54, 8])], { size: 0.45 });
}
// the carriage at x = 0: a saddle on the rails and a slide that carries the key bearing
function saddle() {
  const o = [S(slab(-13, 15, 4, 26, 46, 3, 2.5, 0.5), { tone: "mid" })];
  for (const x of [-10.5, 7.5]) o.push(S(slab(x, 17, 7, 3, 42, 1.4, 0.6), { tone: "mid", crease: "none" }));
  o.push(D([[-11.6, 16.6], [11.6, 16.6], [-11.6, 59.4], [11.6, 59.4]].map(([x, y]) => at([x, y, 7])), { size: 0.4 }));
  return o.join("");
}
const block = () => S(slab(-10, 31, 8.4, 20, 10, 2, 1), { tone: "mid" }) + S(slab(-6, 33, 10.4, 12, 6, 12.2, 1.4, 0.5), { tone: "mid" })
  + S(barrel(0, LZ, 3.9, 39, 40.4, 28), { tone: "mid" }) + D([at([-8.2, 39, 10.4]), at([8.2, 39, 10.4])], { size: 0.4 });

// the counter: four wheels behind windows, a ratchet and its pawl below
const CT = { x: 104, y: -16, w: 38, d: 24, r: 2.5 }, CF = 8, CH = 40, WIN = [109, 116.6, 124.2, 131.8], WZ = 25, WH = 10, RAT = [119, 12.4];
function ratchet(turn) {
  const pts = []; for (let i = 0; i < 12; i++) { const a = (i / 12) * Math.PI * 2 + turn, b = a - 0.42; pts.push([RAT[0] + Math.cos(a) * 6.6, RAT[1] + Math.sin(a) * 6.6], [RAT[0] + Math.cos(b + 0.36) * 5, RAT[1] + Math.sin(b + 0.36) * 5]); }
  return k.pathOf(pts.map(([x, z]) => k.iso([x, CF + 1, z], P)), true);
}
function counter() {
  const o = [S(k.slabOf({ x: CT.x - 3, y: CT.y - 2, w: CT.w + 6, d: CT.d + 5, r: 3 }, 0, 2, P, 4), { tone: "lo" })];
  o.push(S(k.slabOf(CT, 2, CH - 2, P, 5, 0.8), { tone: "hi", crease: "lo", inner: L(k.sideSeam(CT, 22, P, 5), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(CT, 3), CH, P, 5), { tone: "faint" }), D(k.corners(CT, 5).map(([x, y]) => at([x, y, CH])), { size: 0.45 }));
  WIN.forEach((x, i) => {
    const d = rect(CF, x, WZ, x + 6.4, WZ + WH);
    o.push(`<clipPath id="co-win${i}"><path d="${d}"/></clipPath><path class="iso-top" d="${d}"/><g clip-path="url(#co-win${i})"><g data-digit="${i}">${[0, 1].map((n) => k.faceTextSvg(k.sideMatrix([x + 3.2, CF], WZ + 1.7 - n * 12, P, "left"), n ? "" : "0412"[i], { size: 9.4, tone: "hi", anchor: "middle" })).join("")}</g></g>` + L(d, { tone: "mid" }));
  });
  o.push(S(barrel(RAT[0], RAT[1], 7.6, CF, CF + 0.6, 40), { tone: "mid", crease: "none" }));
  o.push(`<path class="iso-top" data-part="rat-fill" d="${ratchet(0)}"/><path class="iso-line" data-tone="hi" data-part="rat" d="${ratchet(0)}"/>`, S(barrel(RAT[0], RAT[1], 1.8, CF + 1, CF + 2.2, 20), { tone: "mid" }));
  // pawl: a finger that lets the wheel turn one way only
  const F = [[135, 17.4], [127.2, 14.8], [125.6, 12.6], [126.6, 12.2], [134.6, 13]];
  o.push(S(G.prism([0, 0, 0], [0, 1, 0], [1, 0, 0], [0, 0, 1], G.circle(0.1, 3), 0, 0.01), { tone: "faint" }).slice(0, 0));
  o.push(`<path class="iso-top" d="${k.pathOf(F.map(([x, z]) => at([x, CF + 1, z])), true)}"/>`, L(k.pathOf(F.map(([x, z]) => at([x, CF + 1, z])), true), { tone: "hi" }), S(barrel(134, 15.2, 1.7, CF, CF + 2, 20), { tone: "mid" }));
  return o.join("");
}

const START = { a: Math.PI / 2, slide: 14 };
const OUT = [0, 34, 13];                     // how far each row comes out when the clinic is open
const [keyFront, keyBack] = G.key(LX[0], START.slide, START.a);
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A bank of drawers in one steel frame. Three columns stand for three clinics, and each column has a lock and a bolt bar across its drawers. One key rides on a carriage in front. In its own column the key turns, the bolt bar slides away and the drawers open. In the other columns the key goes in but does not turn. A counter on the side adds one every time, and it cannot go back.",
  body: [
    base(), cabinet(), `<g data-part="trip" transform="${k.translateAlong(P, [3.4, 0, 0])}">${tripBar()}</g>`, tripGuides(),
    ...COLS.map((_, c) => `<g data-lock="${c}">${G.lock(c, c ? 0 : START.a)}</g>` + ROWS.map((_, r) => `<g data-drawer="${c}${r}">${G.drawer(c, r, c ? 0 : OUT[r], !c)}</g>`).join("")
      + `<g data-bolt="${c}"${c ? "" : ` transform="${k.translateAlong(P, [G.BOLT, 0, 0])}"`}>${bolt(c)}</g>` + strap(c, 90.4) + strap(c, 31.6)),
    counter(), rails(),
    `<g data-part="saddle" transform="${k.translateAlong(P, [LX[0], 0, 0])}">${saddle()}</g>`,
    `<g data-part="key-front">${keyFront}</g>`,
    `<g data-part="block" transform="${k.translateAlong(P, [LX[0], -START.slide, 0])}">${block()}</g>`,
    `<g data-part="key-back">${keyBack}</g>`,
  ],
});

const live = `
const k = window.Iso, P = ${JSON.stringify(P)};
${shared}
const OUT = ${JSON.stringify(OUT)}, CF = ${CF}, RAT = ${JSON.stringify(RAT)}, DIGIT = ${JSON.stringify(k.axisVector(P, [0, 0, 12]))};
const ratchet = ${ratchet.toString()};
const part = (n) => svg.querySelector('[data-part="' + n + '"]'), all = (n) => [0, 1, 2].map((c) => svg.querySelector('[data-' + n + '="' + c + '"]'));
const trip = part("trip"), saddle = part("saddle"), block = part("block"), front = part("key-front"), back = part("key-back"), rat = part("rat"), ratFill = part("rat-fill");
const locks = all("lock"), bolts = all("bolt"), digits = [0, 1, 2, 3].map((i) => svg.querySelector('[data-digit="' + i + '"]'));
const drawers = COLS.map((_, c) => ROWS.map((_, r) => svg.querySelector('[data-drawer="' + c + r + '"]')));
const NAMES = ["Nair Clinic", "Asha Clinic", "Asha Hospital"];
const still = matchMedia("(prefers-reduced-motion: reduce)");
const QUARTER = Math.PI / 2, IN = 14;
// want = the column asked for. x, slide, a, open = where the parts are now. count = keys put in so far
let want = 0, x = LX[0], slide = IN, a = QUARTER, open = 1, count = 412, shown = 412, since = 9;
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false, idle = 0, was = "";
const ease = (from, to, dt, t) => still.matches ? to : (Math.abs(to - from) < 0.004 * Math.max(1, Math.abs(to)) ? to : from + (to - from) * (1 - Math.exp(-dt / t)));
const four = (n) => String(n).padStart(4, "0");
const here = () => Math.abs(x - LX[want]) < 0.4;
const col = () => LX.reduce((best, v, c) => (Math.abs(v - x) < Math.abs(LX[best] - x) ? c : best), 0);
function words() {
  if (!here() || slide < IN - 0.6) return (open > 0.05 ? "Nair Clinic closing" : "all three locked") + " · " + four(count) + " logged";
  return want === 0 ? "Nair Clinic open · others locked · " + four(count) + " logged" : NAMES[want] + " · key refused · " + four(count) + " logged";
}
function draw() {
  const c = col(), parts = [x, slide, a, open, shown].map((v) => v.toFixed(3)).join();
  if (parts !== was) {
    was = parts;
    const [f, b] = key(x, slide, a);
    front.innerHTML = f; back.innerHTML = b;
    saddle.setAttribute("transform", translateAlong(P, [x, 0, 0]));
    block.setAttribute("transform", translateAlong(P, [x, -slide, 0]));
    trip.setAttribute("transform", translateAlong(P, [3.4 * Math.max(0, (slide - 7) / 7), 0, 0]));
    locks.forEach((g, i) => { const t = i === c && slide > 8 ? a : 0; if (g.dataset.a !== t.toFixed(3)) { g.dataset.a = t.toFixed(3); g.innerHTML = lock(i, t); } });
    bolts.forEach((g, i) => g.setAttribute("transform", translateAlong(P, [i === c && slide > 8 ? GEAR * a : 0, 0, 0])));
    drawers[0].forEach((g, r) => { const o = OUT[r] * open; if (g.dataset.o !== o.toFixed(2)) { g.dataset.o = o.toFixed(2); g.innerHTML = drawer(0, r, o, true); } });
    const low = Math.floor(shown + 1e-6), part = shown - low, now = four(low), next = four(low + 1);
    digits.forEach((g, i) => {
      const [one, two] = g.children, roll = now[i] === next[i] ? 0 : part;
      if (one.textContent !== now[i]) one.textContent = now[i];
      if (two.textContent !== next[i]) two.textContent = next[i];
      g.setAttribute("transform", "translate(" + (DIGIT[0] * roll).toFixed(2) + " " + (DIGIT[1] * roll).toFixed(2) + ")");
    });
    const d = ratchet(-shown * Math.PI / 6); rat.setAttribute("d", d); ratFill.setAttribute("d", d);
  }
  const say = words();
  if (readout.textContent !== say) readout.textContent = say;
  stage.setAttribute("aria-valuenow", want + 1);
  stage.setAttribute("aria-valuetext", want === 0 ? "Nair Clinic open, others locked, " + four(count) + " logged" : NAMES[want] + ", key refused, " + four(count) + " logged");
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  if (touring) { clock += dt; if (clock > (want === 0 ? 5.2 : 3.4)) { clock = 0; want = (want + 1) % 3; } }
  if (!here()) {                                          // leave: drawers in, key back, key out, then along the rail
    open = ease(open, 0, dt, 0.16);
    if (open < 0.02) { open = 0; a = ease(a, 0, dt, 0.11); }
    if (open === 0 && a < 0.03) { a = 0; slide = ease(slide, 0, dt, 0.11); }
    if (a === 0 && open === 0 && slide < 0.3) { slide = still.matches ? 0 : slide * 0.6; x = ease(x, LX[want], dt, 0.24); if (Math.abs(x - LX[want]) < 0.4) x = LX[want]; }
    since = 0;
  }
  if (here()) {                                           // arrive: key in, click, turn if it fits, drawers out
    const before = slide;
    slide = ease(slide, IN, dt, 0.12); if (slide > IN - 0.25) slide = IN;
    if (before < IN && slide === IN) { count += 1; since = 0; }
    if (slide === IN) {
      since += dt;
      if (want === 0) { a = ease(a, QUARTER, dt, 0.15); if (a > QUARTER - 0.03) a = QUARTER; if (a === QUARTER) open = ease(open, 1, dt, 0.24); }
      else a = still.matches ? 0 : since < 0.9 ? 0.15 * Math.abs(Math.sin(since * Math.PI / 0.45)) : 0;        // tries twice, stays shut
    }
  }
  shown = still.matches ? count : Math.min(count, shown + dt / 0.35);
  draw();
  const rest = !touring && here() && slide === IN && shown === count && since > 1 && (want !== 0 || open === 1);
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const go = (n) => { n = Math.min(2, Math.max(0, n)); want = n; touring = false; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; clock = 2; run(); }, 4200); run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
const AIM = LX.map((v) => iso([v, 30, LZ], P)[0]);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(), px = (e.clientX - b.left) / b.width * ${WIDTH}; const n = AIM.reduce((best, v, c) => (Math.abs(v - px) < Math.abs(AIM[best] - px) ? c : best), 0); if (n !== want || touring) go(n); });
stage.addEventListener("keydown", (e) => { const n = { ArrowRight: want + 1, ArrowUp: want + 1, ArrowLeft: want - 1, ArrowDown: want - 1, Home: 0, End: 2 }[e.key]; if (n === undefined) return; e.preventDefault(); go(n); });
draw();
`;

export default {
  fig: "Fig 1", title: "Key bank", hint: "Hover or arrow keys: move the key", readout: "Nair Clinic open · others locked · 0412 logged",
  keys: [{ mark: "lit", label: "The key and the only drawers it opens: one clinic" }, { mark: "raised", label: "Bolt bars: hold every other clinic shut" }, { mark: "flat", label: "Counter: one click per try, allowed or refused" }],
  caption: "Three clinics share one frame, as they share one database. A signed-in person carries one key. In its own clinic the key turns, the bolt bar slides off and the drawers open. In another clinic the key goes in but does not turn. Both tries push the bar that clicks the counter, and the ratchet stops the counter from going back.",
  stage: `role="slider" aria-label="Key bank: arrow keys move one key between three clinics" aria-valuemin="1" aria-valuemax="3" aria-valuenow="1" aria-valuetext="Nair Clinic open, others locked, 0412 logged"`,
  svg, live,
};

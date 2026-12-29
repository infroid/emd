// The recall calendar: a date drum with one tick per day carries a peg for each patient. A peg that reaches its day pushes
// the trip arm: the arm's ramp lifts the DUE flag, and a spring pulls the hammer after it toward the bell. A tooth under the
// hammer must pass between two gate blocks. Only the consent key holds the gap in line, so without it the hammer stays back.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";
const { iso, pathOf, depthOf, cameraOf, cylinder, slabOf, extrude, solidSvg, lineSvg, dotsSvg, coil, sideArc } = k;

const WIDTH = 640, HEIGHT = 432;
const BASE = { x: -124, y: -80, w: 298, d: 132, r: 8 };
const DRUM = { x: -58, y: -14, r: 54, z: 6, top: 30, peg: 47 };
const Q = [28, 0];                                  // pivot of both arms
const DECK = 12;                                    // top of the raised deck
const TAIL = 53, ARM_Z = 33, HAM_Z = 47;            // tail length, trip arm and hammer arm undersides
const REACH = 66, BALL = 6, TOOTH = 40;             // hammer length, ball radius, tooth radius
const BELL_R = 22.6, GATE_Y = -13.4, GATE_SHIFT = 14, KEY_OUT = 17.5;
const DAYS = 90, STEP = Math.PI * 2 / DAYS;
const DUE = [18, 36, 54, 72, 90];
const HOLD = Math.asin(3.4 / TOOTH);                // where the tooth meets a closed gate

// Push angle of the trip arm when a peg stands at drum angle a (0 when the peg is clear of the tail)
const SIDE = 2.5 + 2.1;
const pushAt = (a) => {
  a = ((a + Math.PI) % (Math.PI * 2) + Math.PI * 2) % (Math.PI * 2) - Math.PI;
  if (a < -0.4 || a > 1.6) return 0;
  const px = DRUM.x + DRUM.peg * Math.cos(a), py = DRUM.y + DRUM.peg * Math.sin(a);
  const dx = Q[0] - px, dy = py - Q[1], r = Math.hypot(dx, dy);
  if (Math.sqrt(r * r - SIDE * SIDE) > TAIL - 1.5) return 0;
  return Math.max(0, Math.atan2(dy, dx) + Math.asin(SIDE / r));
};
// the last whole degree-step before the tail slips off the peg is the due day
let last = 0;
for (let a = 0; a < 1.6; a += 0.002) if (pushAt(a) > 0) last = a;
const AT = last - STEP * 0.45;
const PUSH = pushAt(AT), STRIKE = PUSH - 0.016;     // the bell sits just inside the full push
const BALL_AT = (t) => [Q[0] + REACH * Math.cos(t), Q[1] - REACH * Math.sin(t)];
const BELL = [BALL_AT(STRIKE)[0] - Math.sin(STRIKE) * (BELL_R + BALL), BALL_AT(STRIKE)[1] - Math.cos(STRIKE) * (BELL_R + BALL)];
const MAST = [38, -41], HINGE = [38, 101], ROD = [28, -30];

const P = k.fitProjection([...k.boxCorners(BASE, -17, 0), [MAST[0], MAST[1], 114]], WIDTH, HEIGHT, { pad: 20, azimuth: 60 });
const at = (p) => iso(p, P);
const S = (p, s) => solidSvg(p, s), L = (d, s) => lineSvg(d, s), D = (p, s) => dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => depthOf([a[0], a[1], 0], P) - depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const UP = G.frameOf([0, 0, 0], [0, 0, 1], [1, 0, 0], [0, 1, 0]);
const turned = (x, y, z, profile, s, o) => S(G.solidOf(profile, G.frameOf([x, y, z], [0, 0, 1], [1, 0, 0], [0, 1, 0]), P, o), s);

// ---- live builders, also used for the first frame ----
// a plan ring given along an arm: u runs out from the pivot, v to its left
const armRing = (dir, pts) => pts.map(([u, v]) => [Q[0] + dir[0] * u - dir[1] * v, Q[1] + dir[1] * u + dir[0] * v]);
const bar = (dir, pts, z, h, s) => solidSvg(extrude(armRing(dir, pts), z, h, P, { convex: true }), s);
const tail = (t) => bar([-Math.cos(t), Math.sin(t)], [[0, -3.2], [TAIL - 4, -2.5], [TAIL, -1], [TAIL, 1], [TAIL - 4, 2.5], [0, 3.2]], ARM_Z, 4, { tone: "hi" });
const backArm = (t) => bar([-Math.sin(t), -Math.cos(t)], [[0, -3.2], [25, -3.2], [25, 3.2], [0, 3.2]], ARM_Z, 4, { tone: "hi" });
const hammer = (t) => {
  const dir = [Math.cos(t), -Math.sin(t)];
  return bar(dir, [[TOOTH - 3.2, -3], [TOOTH + 3.2, -3], [TOOTH + 3.2, 3], [TOOTH - 3.2, 3]], 28, HAM_Z - 28, { tone: "hi" })
    + bar(dir, [[-13, -2.6], [REACH - 5, -2], [REACH - 5, 2], [-13, 2.6]], HAM_Z, 3.4, { tone: "hi" })
    + bar(dir, [[TOOTH - 5, -4.2], [TOOTH + 5, -4.2], [TOOTH + 5, 4.2], [TOOTH - 5, 4.2]], HAM_Z - 0.6, 4.8, { tone: "hi" });
};
// convex block from its faces: only faces that look at the viewer are drawn
const block = (faces, tone) => {
  const c = cameraOf(P), V = [c.cosA * c.cosE, c.sinA * c.cosE, c.sinE];
  const all = faces.flat(), mid = [0, 1, 2].map((i) => all.reduce((s, p) => s + p[i], 0) / all.length);
  return '<g class="iso-solid">' + faces.map((f) => {
    const a = [0, 1, 2].map((i) => f[1][i] - f[0][i]), b = [0, 1, 2].map((i) => f[2][i] - f[1][i]);
    let n = [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
    const len = Math.hypot(...n) || 1, out = n[0] * (f[0][0] - mid[0]) + n[1] * (f[0][1] - mid[1]) + n[2] * (f[0][2] - mid[2]) < 0 ? -1 : 1;
    n = n.map((v) => v * out / len);
    if (n[0] * V[0] + n[1] * V[1] + n[2] * V[2] < 1e-4) return "";
    const d = pathOf(f.map((p) => iso(p, P)), true), shade = Math.min(3, Math.max(0, Math.floor((-n[0] * c.sinA + n[1] * c.cosA + 1) * 2)));
    return '<path class="iso-fill" d="' + d + '"/><path class="' + (n[2] > 0.5 ? "iso-top" : "iso-shade") + '" data-shade="' + shade + '" d="' + d + '"/><path class="iso-line iso-edge" data-tone="' + tone + '" d="' + d + '"/>';
  }).join("") + "</g>";
};
const RAMP = [[-5, 33], [14, 33], [14, 54.3], [11, 54.3], [-5, 33.5]];
const ramp = (t) => {
  const spot = (u, l, z) => [Q[0] - Math.sin(t) * u + Math.cos(t) * l, Q[1] - Math.cos(t) * u - Math.sin(t) * l, z];
  const near = RAMP.map(([l, z]) => spot(24.4, l, z)), far = RAMP.map(([l, z]) => spot(36, l, z));
  return block([far, near, ...RAMP.map((_, i) => { const j = (i + 1) % RAMP.length; return [near[i], near[j], far[j], far[i]]; })], "hi");
};
const lift = (t) => 40 + 1.3 * Math.min(11, 30 * Math.sin(t));
// a flat plate standing in the x-z plane, turned about the hinge
const plate = (pts, y0, y1, a, tone, inner = "") => {
  const c = Math.cos(a), s = Math.sin(a), ring = pts.map(([x, z]) => [HINGE[0] + x * c - z * s, HINGE[1] + x * s + z * c]);
  const f = ring.map(([x, z]) => [x, y1, z]), b = ring.map(([x, z]) => [x, y0, z]);
  return block([b, f, ...ring.map((_, i) => { const j = (i + 1) % ring.length; return [f[i], f[j], b[j], b[i]]; })], tone).replace(/<\/g>$/, inner + "</g>");
};
const flag = (t) => {
  const h = lift(t), a = -Math.atan((h - 52) / 10), up = Math.min(1, Math.max(0, (h - 42) / 9));
  const c = Math.cos(a), s = Math.sin(a), spot = (x, z) => iso([HINGE[0] + x * c - z * s, -34.6, HINGE[1] + x * s + z * c], P);
  const o = spot(-34, -3), r = spot(-33, -3), d = spot(-34, -4);
  const text = '<text class="iso-face-text" data-tone="hi" opacity="' + (0.25 + 0.75 * up).toFixed(2) + '" text-anchor="middle" font-size="9" style="font-weight:700" transform="matrix(' + [r[0] - o[0], r[1] - o[1], d[0] - o[0], d[1] - o[1], o[0], o[1]].map((v) => v.toFixed(3)).join(" ") + ')">DUE</text>';
  return plate([[8, -2.4], [8, 2.4], [-18, 2], [-18, -2]], -37, -35.4, a, "mid") + plate([[-16, -8], [-16, 8], [-48, 8], [-53, 0], [-48, -8]], -36, -34.6, a, up > 0.5 ? "hi" : "mid", text) + plate(Array.from({ length: 12 }, (_, i) => [2.6 * Math.cos(i / 6 * Math.PI), 2.6 * Math.sin(i / 6 * Math.PI)]), -35.4, -33.8, 0, "mid");
};
const rod = (t) => {
  const z = lift(t);
  return solidSvg(cylinder(...ROD, 2.4, z, 2.4, P, 18), { tone: "mid" }) + solidSvg(cylinder(...ROD, 1.3, z + 2.4, 68 - z, P, 14), { tone: "mid", crease: "none" });
};
const rodTop = (t) => solidSvg(cylinder(...ROD, 1.3, 75, lift(t) + 48 - 75, P, 14), { tone: "mid", crease: "none" }) + solidSvg(cylinder(...ROD, 2.3, lift(t) + 47.3, 3.4, P, 18), { tone: "mid" });
// marks that turn with the drum: one tick a day, a long one every ten, and a peg hole per day
const marks = (turn) => {
  const minor = [], major = [], side = [], holes = [], cam = cameraOf(P);
  for (let i = 0; i < DAYS; i++) {
    const a = turn - i * STEP, c = Math.cos(a), s = Math.sin(a), big = i % 10 === 0;
    const spot = (r, z) => iso([DRUM.x + r * c, DRUM.y + r * s, z], P);
    (big ? major : minor).push(pathOf([spot(52.6, DRUM.top), spot(big ? 38 : 50.4, DRUM.top)]));
    if (!big) holes.push(spot(DRUM.peg, DRUM.top));
    if (c * cam.cosA + s * cam.sinA > 0.1) side.push(pathOf([spot(DRUM.r, DRUM.top - 3), spot(DRUM.r, big ? DRUM.z + 3.4 : DRUM.top - 7)]));
  }
  const spokes = [0, 1, 2, 3, 4].map((i) => { const a = turn + AT + i * STEP * 18; return pathOf([10.4, 38].map((r) => iso([DRUM.x + r * Math.cos(a), DRUM.y + r * Math.sin(a), DRUM.top], P))); }).join("");
  const dots = '<path class="iso-line" data-tone="lo" data-free d="' + holes.map(([x, y]) => "M" + (x - 0.35).toFixed(1) + " " + y.toFixed(1) + "h.7").join("") + '" style="stroke-width:1.1"/>';
  return lineSvg(minor.join("") + side.join(""), { tone: "lo" }) + lineSvg(major.join(""), { tone: "mid" }) + lineSvg(spokes, { tone: "lo" }) + dots;
};
const pushSpring = (off) => { const c = coil(20, 33 + off, [GATE_Y, 19.4], 3.2, 6, "x", P, 12); return lineSvg(c.back, { tone: "lo", free: true }) + lineSvg(c.front, { tone: "mid", free: true }); };
const pullSpring = (t) => { const c = coil(-24, -3 + 15 * Math.sin(t), [Q[0] - 15, 35.2], 2.4, 7, "y", P, 12); return lineSvg(c.back, { tone: "lo", free: true }) + lineSvg(c.front, { tone: "mid", free: true }); };

// ---- static parts ----
function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(BASE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(BASE, 20))) o.push(S(cylinder(x, y, 7.4, -17, 1.8, P, 20), { tone: "lo" }), S(cylinder(x, y, 5.6, -15.2, 3.4, P, 20), { tone: "mid" }));
  o.push(S(slabOf(BASE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(BASE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(BASE, 5), 0, P), { tone: "lo" }));
  const screws = k.corners(BASE, 12);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.4, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // vents over the drive under the drum, and a name plate, at the back
  o.push(D(k.dotGrid(124, -66, 8, 6, 5, 0, P), { size: 0.5, tone: "lo" }), L(k.planOutline(slab(119, -71, 45, 35, 4), 0, P), { tone: "faint" }));
  const strip = slab(26, 41, 134, 7, 1);
  o.push(S(slabOf(strip, 0, 0.6, P, 3), { tone: "lo", crease: "none" }));
  const t = k.topTicks(30, 156, 4, 5, 41.8, 0.6, [2, 3.6], P);
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }));
  // drum foot
  o.push(S(cylinder(DRUM.x, DRUM.y, 58, 0, 2, P, 64), { tone: "lo" }), S(cylinder(DRUM.x, DRUM.y, 44, 2, 4, P, 52), { tone: "mid" }));
  return o.join("");
}
function drum() {
  const { x, y, r, z, top } = DRUM;
  const o = [S(cylinder(x, y, r, z, top - z, P, 64, 0.8), { tone: "mid", crease: "lo", inner: L(sideArc(x, y, r, top - 3, P, 56) + sideArc(x, y, r, z + 3.4, P, 56), { tone: "faint" }) })];
  o.push(L(k.ring(x, y, 52.6, top, P, 64), { tone: "lo" }), L(k.ring(x, y, 38, top, P, 52), { tone: "lo" }), L(k.ring(x, y, 36.4, top, P, 52), { tone: "faint" }));
  return o.join("");
}
function knob() {
  const { x, y, top } = DRUM;
  return S(cylinder(x, y, 10.4, top, 3, P, 28), { tone: "mid" }) + S(cylinder(x, y, 7.4, top + 3, 7, P, 24, 0.5), { tone: "mid" }) + L(k.knurl(x, y, 7.4, top + 3, top + 10, 36, P, 0), { tone: "lo" }) + L(k.ring(x, y, 5, top + 10, P, 20), { tone: "lo" }) + S(cylinder(x, y, 2.4, top + 10, 2.6, P, 6), { tone: "mid" });
}
const FACE = AT + STEP * 12;                         // the pointer reads the same day twelve ticks further round
function pointer() {
  const c = [Math.cos(FACE), Math.sin(FACE)], spot = (r, w) => [DRUM.x + c[0] * r - c[1] * w, DRUM.y + c[1] * r + c[0] * w];
  const foot = [spot(59, -6), spot(69, -6), spot(69, 6), spot(59, 6)], post = [spot(62, -2.4), spot(66, -2.4), spot(66, 2.4), spot(62, 2.4)], tip = [spot(54.4, 0), spot(61, -3.4), spot(67, -3.4), spot(67, 3.4), spot(61, 3.4)];
  const E = (ring, z, h, s) => S(extrude(ring, z, h, P, { convex: true }), s);
  return E(foot, 0, 2.4, { tone: "mid" }) + D([at([...spot(67.4, -4), 2.4]), at([...spot(67.4, 4), 2.4])], { size: 0.45 }) + E(post, 2.4, 24, { tone: "mid", crease: "none" }) + E(tip, 26.4, 3, { tone: "hi" });
}
const PAWN = G.solidOf([[1.6, 2.9, 1], [3.4, 2.3, 1], [6, 2, 1], [9.6, 1.9, 1]], UP, P, { steps: 32 }), HEAD = G.sphereOf([0, 0, 13], 4.1, P, { steps: 28 });
const pawnDef = `<defs><g id="gr-pawn">${S(cylinder(0, 0, 3.7, 0, 1.6, P, 18), { tone: "hi" })}${S(PAWN, { tone: "hi" })}${S(HEAD, { tone: "hi" })}</g></defs>`, pawn = '<use href="#gr-pawn"/>';   // drawn once, used ten times
function deck() {
  const plan = slab(1, -74, 112, 88, 6);
  const o = [S(slabOf(plan, 0, DECK, P, 6, 1), { tone: "mid", inner: L(k.sideSeam(plan, 4, P, 6), { tone: "faint" }) }), L(k.planOutline(k.insetPlan(plan, 4), DECK, P), { tone: "faint" })];
  o.push(D(k.corners(plan, 8).map(([x, y]) => at([x, y, DECK])), { size: 0.6 }));
  // seat for the key
  const bed = slab(112, -25, 52, 23, 3);
  o.push(S(slabOf(bed, 0, DECK, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(bed, 4, P, 4), { tone: "faint" }) }), D([at([159, -21, DECK]), at([159, -6, DECK])], { size: 0.5 }));
  return o.join("");
}
function mast() {
  const [x, y] = MAST;
  return S(cylinder(x, y, 9, DECK, 2.4, P, 24), { tone: "mid" }) + D([0, 1, 2, 3].map((i) => at([x + 6.6 * Math.cos(i * 1.571 + 0.6), y + 6.6 * Math.sin(i * 1.571 + 0.6), DECK + 2.4])), { size: 0.45 }) + S(cylinder(x, y, 5.4, DECK + 2.4, 4, P, 20), { tone: "mid" })
    + S(cylinder(x, y, 3.3, DECK + 6.4, 89, P, 18), { tone: "mid", crease: "none", inner: L([30, 52, 84].map((z) => sideArc(x, y, 3.3, z, P, 14)).join(""), { tone: "faint" }) })
    + S(cylinder(x, y, 4.6, 94, 13, P, 20), { tone: "mid" }) + turned(x, y, 107, [[0, 3], [1.4, 3.4, 1], [4, 2.6, 1], [6, 0.6, 1]], { tone: "mid" });
}
const guide = S(slabOf(slab(23.6, -45, 19, 19.6, 2.5), 70.4, 4.6, P, 4, 0.5), { tone: "mid" }) + L(k.ring(...ROD, 2.4, 75, P, 18), { tone: "lo" }) + D([at([40, -29, 75])], { size: 0.5 });
function bellPost() {
  const [x, y] = BELL;
  return S(cylinder(x, y, 11, DECK, 2.6, P, 28), { tone: "mid" }) + D([0, 1, 2].map((i) => at([x + 8.2 * Math.cos(i * 2.094 + 1), y + 8.2 * Math.sin(i * 2.094 + 1), DECK + 2.6])), { size: 0.5 }) + S(cylinder(x, y, 6.4, DECK + 2.6, 4, P, 22), { tone: "mid" }) + S(cylinder(x, y, 3.4, DECK + 6.6, 40, P, 18), { tone: "mid", crease: "none", inner: L(sideArc(x, y, 3.4, 26, P, 16), { tone: "faint" }) });
}
function bell() {
  const [x, y] = BELL;
  const dome = Array.from({ length: 15 }, (_, i) => { const a = i / 14 * 1.44; return [20.4 * Math.sin(a), 21 * Math.cos(a) ** 0.82, 1]; });
  return S(cylinder(x, y, BELL_R, 45, 3.4, P, 44), { tone: "hi", crease: "lo" }) + turned(x, y, 48.4, dome, { tone: "hi" }, { steps: 56 })
    + S(cylinder(x, y, 4.4, 68, 2, P, 22), { tone: "hi" }) + S(cylinder(x, y, 2.8, 70, 4, P, 6), { tone: "hi" });
}
function gateRails() {
  const o = [];
  o.push(S(slabOf(slab(16, GATE_Y - 5, 4, 10, 1), DECK, 13, P, 3, 0.4), { tone: "mid" }));
  o.push(S(slabOf(slab(31, GATE_Y - 9.4, 80, 3, 0.8), DECK, 4, P, 2), { tone: "mid" }));
  return o.join("");
}
const gateFront = S(slabOf(slab(38, GATE_Y + 6.4, 73, 3, 0.8), DECK, 4, P, 2), { tone: "mid" });
// two blocks on a slide. The gap between them lines up with the tooth only when the key has pushed the slide home
function gate() {
  const y = GATE_Y - 6;
  const o = [S(slabOf(slab(33, y, 64, 12, 1), DECK + 0.6, 4, P, 2), { tone: "hi", lit: true })];
  o.push(S(slabOf(slab(38, y + 0.4, 23.6, 11.2, 1.4), DECK + 4.6, 24, P, 3, 0.7), { tone: "hi", lit: true }), S(slabOf(slab(73.2, y + 0.4, 18.6, 11.2, 1.4), DECK + 4.6, 24, P, 3, 0.7), { tone: "hi", lit: true }));
  o.push(D([at([43, GATE_Y, DECK + 28.6]), at([57, GATE_Y, DECK + 28.6]), at([78, GATE_Y, DECK + 28.6]), at([87, GATE_Y, DECK + 28.6])], { size: 0.6 }));
  return o.join("");
}
function key() {
  const y = GATE_Y, z = DECK + 1.4, o = [], ringPlan = k.circleRing(133, y, 13, 36);
  for (const x of [101, 107]) o.push(S(slabOf(slab(x, y - 6.4, 3.4, 5, 0.6), z, 3.4, P, 2), { tone: "hi", lit: true }));
  o.push(S(slabOf(slab(97, y - 2.6, 27, 5.2, 1), z, 4, P, 2), { tone: "hi", lit: true }));
  o.push(S(slabOf(slab(117, y - 4.4, 4.4, 8.8, 1), z - 0.4, 5, P, 2), { tone: "hi", lit: true }));
  o.push(S(extrude(ringPlan, z, 4, P, { convex: true, bevel: 0.7 }), { tone: "hi", lit: true }));
  const inside = k.ring(135, y, 7, z + 4, P, 24);
  o.push(`<path class="iso-shade" data-shade="0" d="${inside}"/>`, L(inside, { tone: "lit" }));
  return o.join("");
}
// staple over the key way
const stapleBack = S(slabOf(slab(110, GATE_Y - 11, 7, 3.4, 0.8), DECK, 9, P, 2), { tone: "mid" });
const staple = S(slabOf(slab(110, GATE_Y + 7.4, 7, 3.4, 0.8), DECK, 9, P, 2), { tone: "mid" }) + S(slabOf(slab(109, GATE_Y - 11.6, 9, 23, 1.4), DECK + 9, 3.4, P, 3, 0.5), { tone: "mid" }) + D([at([113.5, GATE_Y - 9, DECK + 12.4]), at([113.5, GATE_Y + 8.8, DECK + 12.4])], { size: 0.5 });
const post = S(cylinder(...Q, 9, DECK, 2.6, P, 24), { tone: "mid" }) + S(cylinder(...Q, 6, DECK + 2.6, ARM_Z - DECK - 2.6, P, 22), { tone: "mid", inner: L(sideArc(...Q, 6, 28, P, 18), { tone: "faint" }) });
const pin = (x, y, r, h) => S(cylinder(x, y, r + 1.8, DECK, 2, P, 18), { tone: "mid" }) + S(cylinder(x, y, r, DECK + 2, h - DECK - 2, P, 16), { tone: "mid", crease: "none" }) + S(cylinder(x, y, r + 0.7, h, 2, P, 16), { tone: "mid" });
const hub = S(cylinder(...Q, 6.6, ARM_Z - 0.4, 5, P, 22), { tone: "hi" });
const vcoil = (z0, z1, r, turns) => {
  const n = turns * 20, back = [], front = [], face = P.azimuth * Math.PI / 180;
  let run = [], side = null;
  const flush = () => { if (run.length > 1) (side ? front : back).push(pathOf(run)); };
  for (let i = 0; i <= n; i++) {
    const a = i / n * turns * Math.PI * 2, p = at([Q[0] + Math.cos(a) * r, Q[1] + Math.sin(a) * r, z0 + (z1 - z0) * i / n]);
    const f = Math.cos(a - face) >= 0;
    if (side !== null && f !== side) { run.push(p); flush(); run = [p]; } else run.push(p);
    side = f;
  }
  flush();
  return { back: back.join(""), front: front.join("") };
};
const torsion = vcoil(ARM_Z + 4.6, HAM_Z, 4.8, 4);
const spring = L(torsion.back, { tone: "lo", free: true }) + S(cylinder(...Q, 3, ARM_Z + 4.6, HAM_Z - ARM_Z - 4.6, P, 16), { tone: "mid", crease: "none" }) + L(torsion.front, { tone: "mid", free: true });
const cap = S(cylinder(...Q, 6.6, HAM_Z - 0.6, 5, P, 22), { tone: "hi" }) + S(cylinder(...Q, 4, HAM_Z + 4.4, 3, P, 6), { tone: "mid" }) + S(cylinder(...Q, 2, HAM_Z + 7.4, 2.4, P, 18), { tone: "mid" });
const ball = S(G.sphereOf([0, 0, HAM_Z + 2], BALL, P, { steps: 40 }), { tone: "hi" });
// spare pegs wait in a rack at the front
function rack() {
  const plan = slab(44, 22, 98, 14, 3), o = [S(slabOf(plan, 0, 4, P, 4, 0.6), { tone: "mid" })];
  const xs = [54, 68, 82, 96, 110, 124, 134];
  o.push(L(xs.slice(5).map((x) => k.ring(x, 29, 2.6, 4, P, 18)).join(""), { tone: "lo" }));
  xs.slice(0, 5).forEach((x) => o.push(`<g transform="${k.translateAlong(P, [x, 29, 4])}">${pawn}</g>`));
  return o.join("");
}

const g = (name, body, extra = "") => `<g data-part="${name}"${extra}>${body}</g>`;
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A recall calendar machine. A round drum with one tick for each of 90 days carries five small pegs, one per patient. When a peg reaches its day it pushes an arm. The arm lifts a flag marked DUE and a spring pulls a hammer toward a bell. A tooth under the hammer has to pass between two gate blocks. A key on the right holds the gap open. With the key out, the blocks slide across and the hammer stops before the bell.",
  body: [
    pawnDef, base(), drum(), g("marks", marks(AT)), knob(), g("pegs-back", DUE.map((_, i) => `<g data-peg="${i}">${pawn}</g>`).join("")),
    deck(), mast(), g("ramp", ramp(0)), g("rod", rod(0)), guide, g("flag", flag(0)), g("rod-top", rodTop(0)),
    bellPost(), g("bell", bell()),
    gateRails(), g("push", pushSpring(0)), g("gate", gate()), stapleBack, gateFront, g("key", key()), staple,
    pin(9, -7.4, 2, 38), S(slabOf(slab(9, -27, 8, 4, 1), DECK, 27, P, 2, 0.4), { tone: "mid" }),
    post, g("pull", pullSpring(0)), g("back-arm", backArm(0)), g("tail", tail(0)), hub, spring, g("hammer", hammer(0)), cap,
    g("ball", ball), pin(46, 6.6, 2, 51), g("pegs-front", ""), pointer(), rack(),
  ],
});

const src = (o) => Object.entries(o).map(([n, f]) => `const ${n} = ${f.toString()};`).join("\n");
const live = `
const P = ${JSON.stringify(P)}, DRUM = ${JSON.stringify(DRUM)}, Q = ${JSON.stringify(Q)}, HINGE = ${JSON.stringify(HINGE)}, ROD = ${JSON.stringify(ROD)}, DUE = ${JSON.stringify(DUE)}, RAMP = ${JSON.stringify(RAMP)};
const TAIL = ${TAIL}, ARM_Z = ${ARM_Z}, HAM_Z = ${HAM_Z}, REACH = ${REACH}, TOOTH = ${TOOTH}, GATE_Y = ${GATE_Y}, GATE_SHIFT = ${GATE_SHIFT}, KEY_OUT = ${KEY_OUT};
const DAYS = ${DAYS}, STEP = ${STEP}, SIDE = ${SIDE}, AT = ${AT}, STRIKE = ${STRIKE}, HOLD = ${HOLD};
${src({ pushAt, armRing, bar, tail, backArm, hammer, block, ramp, lift, plate, flag, rod, rodTop, marks, pushSpring, pullSpring, BALL_AT })}
const part = (n) => svg.querySelector('[data-part="' + n + '"]');
const el = Object.fromEntries(["marks", "pegs-back", "pegs-front", "ramp", "rod", "rod-top", "flag", "bell", "push", "gate", "key", "pull", "back-arm", "tail", "hammer", "ball"].map((n) => [n, part(n)]));
const pegs = DUE.map((_, i) => svg.querySelector('[data-peg="' + i + '"]'));
const still = matchMedia("(prefers-reduced-motion: reduce)");
const yes = [true, false, true, false, true];       // sample consents, one per patient
let goal = 18, day = 18, drum = 18, keyIn = 1, slide = 0, push = 0, buzz = 0, wait = 0, held = 0;
const ham = { at: 0, rate: 0 };
let rang = false, rangOn = 0;
let frame = 0, last = 0, touring = !still.matches, visible = false, old = {};
const who = () => { const i = DUE.findIndex((d) => d >= day); return i < 0 ? 0 : i; };
const set = (name, value, html) => { if (old[name] === value) return; old[name] = value; el[name].innerHTML = html(); };
const pushOf = () => Math.max(...DUE.map((d) => pushAt(AT + (drum - d) * STEP)));
function words() {
  const i = who(), d = DUE[i];
  if (day !== d) return "day " + day + " · next due on day " + d;
  if (rang && rangOn === day) return "day " + day + " · due · consent on · sent";
  return yes[i] ? "day " + day + " · due · consent on" : "day " + day + " · due · no consent · held";
}
function draw() {
  const r = (v) => Math.round(v * 2000) / 2000, turn = AT + drum * STEP;
  set("marks", r(turn), () => marks(turn));
  const list = DUE.map((d, i) => { const a = AT + (drum - d) * STEP, x = DRUM.x + DRUM.peg * Math.cos(a), y = DRUM.y + DRUM.peg * Math.sin(a), w = ((a % 6.2832) + 6.2832) % 6.2832; return { i, x, y, front: w > AT + STEP * 0.5 && w < 3.3, depth: depthOf([x, y, 0], P) }; }).sort((a, b) => a.depth - b.depth);
  const order = list.map((p) => p.i + (p.front ? "f" : "b")).join("");
  if (order !== old.order) { old.order = order; list.forEach((p) => el[p.front ? "pegs-front" : "pegs-back"].append(pegs[p.i])); }
  list.forEach((p) => pegs[p.i].setAttribute("transform", translateAlong(P, [p.x, p.y, DRUM.top])));
  const t = r(push), h = r(ham.at);
  set("tail", t, () => tail(t)); set("back-arm", t, () => backArm(t)); set("ramp", t, () => ramp(t)); set("rod", t, () => rod(t)); set("rod-top", t, () => rodTop(t)); set("flag", t, () => flag(t)); set("pull", t, () => pullSpring(t));
  set("hammer", h, () => hammer(h));
  const b = BALL_AT(ham.at);
  el.ball.setAttribute("transform", translateAlong(P, [b[0], b[1], 0]));
  set("push", Math.round(slide * 20), () => pushSpring(slide));
  el.gate.setAttribute("transform", translateAlong(P, [slide, 0, 0]));
  el.key.setAttribute("transform", translateAlong(P, [(1 - keyIn) * KEY_OUT, 0, 0]));
  const shake = Math.abs(buzz) > 0.02 ? buzz * Math.sin(performance.now() / 14) : 0;
  el.bell.setAttribute("transform", "translate(" + (shake * 1.4).toFixed(2) + " " + (shake * 0.5).toFixed(2) + ")");
  const say = words();
  if (readout.textContent !== say) { readout.textContent = say; stage.setAttribute("aria-valuenow", day); stage.setAttribute("aria-valuetext", say.replaceAll(" · ", ", ")); }
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  const due = DUE.includes(day);
  wait += dt;
  if (touring && wait > (due ? 2.6 : 0.13)) { wait = 0; day = day >= DAYS ? 1 : day + 1; if (day === 1) drum -= DAYS; goal = day; }
  else if (!touring && day !== goal) { const n = still.matches ? Math.abs(goal - day) : Math.max(1, Math.floor(wait / 0.028)); if (wait > 0.028 || still.matches) { wait = 0; day += Math.sign(goal - day) * Math.min(n, Math.abs(goal - day)); } }
  drum = still.matches || Math.abs(day - drum) < 0.002 ? day : drum + (day - drum) * (1 - Math.exp(-dt / 0.055));
  const want = yes[who()] ? 1 : 0;
  keyIn = still.matches || Math.abs(want - keyIn) < 0.002 ? want : keyIn + (want - keyIn) * (1 - Math.exp(-dt / 0.13));
  // only a hammer that has already struck holds the gate open: until then a pulled key still stops the message
  if (still.matches ? day !== rangOn : ham.at <= HOLD) rang = false;
  const inside = rang && ham.at > HOLD + 0.012, free = Math.min(GATE_SHIFT, (1 - keyIn) * KEY_OUT);
  slide = inside ? Math.min(free, 1.6) : free;
  const p = pushOf();
  push = still.matches || Math.abs(p - push) < 0.0008 ? p : push + (p - push) * (1 - Math.exp(-dt / (p > push ? 0.03 : 0.075)));
  const stop = slide < 2 && !(inside && due && day !== rangOn) ? STRIKE : HOLD;   // an open gate is for its own patient only
  if (still.matches) { ham.at = Math.min(push, stop); ham.rate = 0; if (ham.at === STRIKE) { rang = true; rangOn = day; } }
  else for (let i = 0; i < 6; i++) {
    const h = dt / 6; ham.rate += ((push - ham.at) * 420 - ham.rate * 22) * h; ham.at += ham.rate * h;
    if (ham.at > stop) { if (stop === STRIKE) { if (ham.rate > 0.25) buzz = 1; rang = true; rangOn = day; } ham.at = stop; ham.rate = ham.rate > 0.3 ? ham.rate * -0.3 : 0; }
    if (ham.at < 0) { ham.at = 0; ham.rate *= -0.2; }
  }
  buzz *= Math.exp(-dt / 0.28); if (buzz < 0.02 || still.matches) buzz = 0;
  const rest = !touring && day === goal && drum === day && keyIn === want && push === p && Math.abs(ham.rate) < 0.01 && Math.abs(Math.min(push, stop) - ham.at) < 0.0015 && !buzz;
  if (rest) ham.at = Math.min(push, stop);
  draw();
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const hold = () => { touring = false; run(); };
const go = (d) => { goal = Math.min(DAYS, Math.max(1, d)); hold(); };
const STOPS = [9, 18, 27, 36, 45, 54, 63, 72, 81, 90];
const flip = () => { if (day === goal) { const i = who(); yes[i] = !yes[i]; } hold(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); let d = Math.round(Math.min(1, Math.max(0, ((e.clientX - b.left) / b.width - 0.08) / 0.84)) * (DAYS - 1)) + 1; const near = DUE.find((x) => Math.abs(x - d) <= 4); if (near) d = near; if (d !== goal || touring) go(d); });
stage.addEventListener("click", flip);
stage.addEventListener("keydown", (e) => {
  if (e.key === " " || e.key === "Enter") { e.preventDefault(); flip(); return; }
  const n = { ArrowRight: STOPS.find((s) => s > goal), ArrowUp: STOPS.find((s) => s > goal), ArrowLeft: STOPS.findLast((s) => s < goal), ArrowDown: STOPS.findLast((s) => s < goal), Home: 9, End: 90 }[e.key];
  if (["ArrowRight", "ArrowUp", "ArrowLeft", "ArrowDown", "Home", "End"].includes(e.key)) { e.preventDefault(); go(n ?? goal); }
});
if (still.matches) { push = pushOf(); ham.at = Math.min(push, STRIKE); rang = ham.at === STRIKE; rangOn = day; }
draw();
`;

export default {
  fig: "Fig 1", title: "Recall calendar", hint: "Hover or tap: days. Click: consent key", readout: "day 18 · due · consent on",
  keys: [{ mark: "lit", label: "Key and gate: the patient's consent" }, { mark: "raised", label: "Pegs: one patient, set on the day the doctor chose" }, { mark: "flat", label: "Bell: the one message that goes out" }],
  caption: "The drum moves one tick a day. A peg that reaches its day pushes the arm, so the DUE flag goes up every time. The hammer follows by spring, but a tooth under it must pass the gate. The key holds the gap open. Without the key the staff still see who is due, and no message leaves. A key pulled out after the bell has rung changes nothing for that message, only for the next one.",
  stage: `role="slider" aria-label="Recall calendar: arrow keys turn the days, space adds or removes the consent key" aria-valuemin="1" aria-valuemax="90" aria-valuenow="18" aria-valuetext="day 18, due, consent on"`,
  svg, live,
};
if (process.argv[2] === "--say") console.log({ AT: AT * 180 / Math.PI, PUSH: PUSH * 180 / Math.PI, before: [1, 2, 3, 4, 5, 6].map((n) => (pushAt(AT - n * STEP) * 180 / Math.PI).toFixed(1)), STRIKE: STRIKE * 180 / Math.PI, HOLD: HOLD * 180 / Math.PI, BELL });

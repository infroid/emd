// The bill scale: bill lines weigh down the left pan, payments the right. The beam tilts by real moment balance,
// tan(tilt) = (bill - paid) * arm / (beam weight * drop). A sprung pin rides on the crown and can only fall into the
// notch when the beam is level, and the falling pin is what turns the PAID flag up.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";

const WIDTH = 640, HEIGHT = 446;
const BASE = { x: -132, y: -42, w: 264, d: 116, r: 6 };
const FRONT = BASE.y + BASE.d;
const ZP = 114, ARM = 88;                          // pivot height, arm length
const SLOPE = Math.tan(15 * Math.PI / 180) / 12400; // full bill unpaid = 15 degrees
const FLOOR = -78, RIM = -75, APEX = -15;          // pan, measured from the beam end
const RACK_TOP = 6;
const CROWN = 24, NOTCH = 7;                       // pin tip rides at 24 above the pivot, falls 7 into the notch
const BRIDGE = 42, BRIDGE_TOP = 47;
const HINGE = [5.5, 53];                           // flag lever pivot, x and height above the beam pivot
const PEG = 53;                                    // peg height at mid travel

const P = k.fitProjection([...k.boxCorners(BASE, -26, 0), [-34, 0, ZP + 62], [40, 0, ZP + 66]], WIDTH, HEIGHT, { pad: 20, azimuth: 104 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const { sinA, cosA } = k.cameraOf(P);
const seen = (a, b) => [sinA * a + cosA * b, -cosA * a + sinA * b];     // a: right on screen, b: toward the viewer

// Weights. Volume is proportional to the amount, so size is honest too. Six-sided ones are payments.
const WEIGHTS = [
  { value: 1000, side: -1, rack: [-117, 57], slot: seen(-17, -6) },
  { value: 2400, side: -1, rack: [-61, 57], slot: seen(16, -8) },
  { value: 9000, side: -1, rack: [-90, 57], slot: seen(0, 11) },
  { value: 9000, side: 1, six: true, rack: [103, 57], slot: seen(6, -9) },
  { value: 3400, side: 1, six: true, rack: [67, 57], slot: seen(-10, 13) },
].map((w) => ({ ...w, r: 12.2 * Math.cbrt(w.value / 9000) * (w.six ? 1.065 : 1) }));

// A solid cut from a sheet standing in the x-z plane, from y0 (back) to y1 (front). Points turn by `turn` about `about`.
const prism = (ring, y0, y1, { turn = 0, about = [0, 0], up = 0, lit = false, tone = "hi", inner = "", soft = false, face } = {}) => {
  const c = Math.cos(turn), s = Math.sin(turn), cam = k.cameraOf(P);
  const pts = ring.map(([x, z]) => [about[0] + x * c - z * s, up + about[1] + x * s + z * c]);
  const n = pts.length;
  let area = 0;
  pts.forEach(([x, z], i) => { const [X, Z] = pts[(i + 1) % n]; area += x * Z - X * z; });
  const sign = area > 0 ? 1 : -1;
  const tint = (v) => Math.min(3, Math.floor((v + 1) * 2));
  const f = pts.map(([x, z]) => k.iso([x, y1, z], P)), b = pts.map(([x, z]) => k.iso([x, y0, z], P));
  const quads = [], back = [], edges = [], show = [];
  for (let i = 0; i < n; i++) {
    const j = (i + 1) % n, dx = pts[j][0] - pts[i][0], dz = pts[j][1] - pts[i][1], len = Math.hypot(dx, dz) || 1;
    const nx = sign * dz / len, nz = -sign * dx / len;
    const on = nx * cam.cosA * cam.cosE + nz * cam.sinE > 1e-6;
    show.push(on ? [nx, nz] : null);
    if (!on) continue;
    const mid = (pts[i][0] + pts[j][0]) * cam.cosA * cam.cosE + (pts[i][1] + pts[j][1]) * cam.sinE;
    quads.push([mid, nz > 0.5 ? 'class="iso-top"' : 'class="iso-shade" data-shade="' + tint(-nx * cam.sinA) + '"', k.pathOf([f[i], f[j], b[j], b[i]], true)]);
    back.push(k.pathOf([b[i], b[j]]));
  }
  for (let i = 0; i < n; i++) {
    const p = show[(i + n - 1) % n], q = show[i];
    if (!p && !q) continue;
    if (!p || !q || p[0] * q[0] + p[1] * q[1] < (soft ? 0.8 : 0.96)) edges.push(k.pathOf([f[i], b[i]]));
  }
  quads.sort((a, z) => a[0] - z[0]);
  const open = '<g class="iso-solid"' + (lit ? ' data-lit=""' : "") + ">";
  const line = (d, extra = "") => '<path class="iso-line iso-edge" data-tone="' + tone + '"' + extra + ' d="' + d + '"/>';
  return {
    sides: open + quads.map(([, kind, d]) => '<path class="iso-fill" d="' + d + '"/><path ' + kind + ' d="' + d + '"/>').join("") + line(back.join("") + edges.join("")) + "</g>",
    front: open + '<path class="iso-fill" d="' + k.pathOf(f, true) + '"/><path class="' + (face === "top" ? "iso-top" : "iso-shade") + '" data-shade="' + tint(cam.cosA) + '" d="' + k.pathOf(f, true) + '"/>' + inner + line(k.pathOf(f, true)) + "</g>",
  };
};
const whole = (p) => p.sides + p.front;
const round = (r, n = 20) => Array.from({ length: n }, (_, i) => [r * Math.cos(i / n * Math.PI * 2), r * Math.sin(i / n * Math.PI * 2)]);
const disc = (x, z, r, y0, y1, o = {}) => whole(prism(round(r, 24), y0, y1, { about: [x, z], soft: true, ...o }));

// Beam and crown are one casting, so the notch can only be on top when the beam is level.
const edge = (x) => 3 + (93 - Math.abs(x)) / 73 * 5.5;
const bow = (from, to, n) => Array.from({ length: n + 1 }, (_, i) => { const a = (from + (to - from) * i / n) * Math.PI / 180; return [CROWN * Math.sin(a), CROWN * Math.cos(a)]; });
const BEAM = [[-93, 3], [-20, 8.5], [-17, 10], ...bow(-40, -6.4, 8), [-2.7, CROWN - NOTCH - 0.6], [2.7, CROWN - NOTCH - 0.6], ...bow(6.4, 40, 8), [17, 10], [20, 8.5], [93, 3], [93, -3], [20, -8.5], [0, -11], [-20, -8.5], [-93, -3]];
const CELLS = [[80, 65], [62, 45], [42, 23]].flatMap(([a, b]) => [[-a, -b], [b, a]]).map(([a, b]) => [[a, edge(a) - 2.3], [b, edge(b) - 2.3], [b, 2.3 - edge(b)], [a, 2.3 - edge(a)]]);
const beam = (t) => {
  const c = Math.cos(t), s = Math.sin(t), turn = ([x, z]) => k.iso([x * c - z * s, 3, ZP + x * s + z * c], P);
  const cells = CELLS.map((cell) => k.pathOf(cell.map(turn), true)).join("");
  const arc = k.pathOf(ARC.map(turn));
  return prism(BEAM, -3, 3, { turn: t, up: ZP, lit: true, inner: '<path class="iso-shade" style="fill:var(--anatomy-shade-1)" d="' + cells + '"/><path class="iso-line" data-tone="mid" d="' + cells + '"/><path class="iso-line" data-tone="lo" data-free d="' + arc + '"/>' });
};
const ARC = Array.from({ length: 13 }, (_, i) => { const a = (-34 + i * 68 / 12) * Math.PI / 180; return [13.5 * Math.sin(a), 13.5 * Math.cos(a)]; });
const NEEDLE = [[-1.9, 3], [1.9, 3], [1.5, -20], [0.55, -56], [0, -61], [-0.55, -56], [-1.5, -20]];
const needle = (t) => whole(prism(NEEDLE, 9.6, 10.6, { turn: t, up: ZP, lit: true }));

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(BASE, -24, 14, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(BASE, 18))) o.push(S(k.cylinder(x, y, 8, -26, 2, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 6, -24, 6, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(BASE, -18, 18, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(BASE, -3.4, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(BASE, 4), 0, P), { tone: "lo" }));
  // drawer for the small weights
  const panel = (x0, x1, z0, z1) => k.pathOf([[x0, z0], [x1, z0], [x1, z1], [x0, z1]].map(([x, z]) => at([x, FRONT, z])), true);
  o.push(L(panel(-46, 46, -15.4, -5), { tone: "mid" }), L(panel(-43.4, 43.4, -14, -6.4), { tone: "faint" }));
  o.push(disc(0, -10.2, 3.4, FRONT, FRONT + 1, { tone: "mid" }), disc(0, -10.2, 1.6, FRONT + 1, FRONT + 3, { tone: "mid" }), disc(0, -10.2, 2.9, FRONT + 3, FRONT + 5.4, { tone: "mid" }));
  for (const x of [-108, 108]) o.push(L(panel(x - 9, x + 9, -14, -6.4), { tone: "faint" }), D([at([x - 6.4, FRONT, -10.2]), at([x + 6.4, FRONT, -10.2])], { size: 0.5 }));
  // levelling screws at the back
  for (const x of [-116, 116]) o.push(S(k.cylinder(x, -27, 7.4, 0, 1.4, P, 32), { tone: "lo" }), S(k.cylinder(x, -27, 5.4, 1.4, 6, P, 32, 0.6), { tone: "mid" }), L(k.knurl(x, -27, 5.4, 1.4, 7.4, 34, P), { tone: "lo" }), L(k.ring(x, -27, 2.4, 7.4, P, 20), { tone: "lo" }));
  // rest pads under the pans
  for (const x of [-ARM, ARM]) o.push(S(k.cylinder(x, 0, 17, 0, 1.6, P, 48), { tone: "lo" }), S(k.cylinder(x, 0, 12.5, 1.6, 1.4, P, 44), { tone: "mid" }), L(k.ring(x, 0, 9.6, 3, P, 40), { tone: "lo" }), D([at([x, 0, 3])], { size: 0.6 }));
  // spirit level
  o.push(S(k.cylinder(4, 55, 9.4, 0, 3.4, P, 44, 0.5), { tone: "mid" }), L(k.ring(4, 55, 7.2, 3.4, P, 40), { tone: "lo" }), L(k.ring(4, 55, 3.4, 3.4, P, 28), { tone: "lo" }), L(k.ring(4.4, 54.8, 2.2, 3.4, P, 20), { tone: "mid" }));
  return o.join("");
}
function racks() {
  const o = [];
  for (const [x, w] of [[-129, 82], [49, 74]]) {
    const plan = slab(x, 42.5, w, 28, 3);
    o.push(S(k.slabOf(plan, 0, RACK_TOP, P, 5, 0.7), { tone: "mid", inner: L(k.sideSeam(plan, 2, P, 5), { tone: "faint" }) }));
  }
  for (const { rack: [x, y], r } of WEIGHTS) {
    o.push(`<path class="iso-shade" data-shade="1" d="${k.ring(x, y, r + 1.3, RACK_TOP, P, 40)}"/>`, L(k.ring(x, y, r + 1.3, RACK_TOP, P, 40), { tone: "mid" }), L(k.ring(x, y, r * 0.42, RACK_TOP, P, 24), { tone: "lo" }), D([at([x, y, RACK_TOP])], { size: 0.5 }));
  }
  return o.join("");
}
function column() {
  const F = G.frameOf([0, 0, 0], [0, 0, 1], [1, 0, 0], [0, 1, 0]);
  const o = [S(k.cylinder(0, 0, 27, 0, 3, P, 60, 0.6), { tone: "mid" })];
  o.push(D(Array.from({ length: 6 }, (_, i) => at([23.4 * Math.cos(i * Math.PI / 3), 23.4 * Math.sin(i * Math.PI / 3), 3])), { size: 0.5 }));
  for (const [r, z, h] of [[20, 3, 3.4], [16.4, 6.4, 2.4], [13.6, 8.8, 3]]) o.push(S(k.cylinder(0, 0, r, z, h, P, 56, 0.5), { tone: "mid" }));
  o.push(S(G.solidOf([[11.8, 11.4], [28, 7.8]], F, P), { tone: "mid" }));
  o.push(S(k.cylinder(0, 0, 9.4, 28, 2.4, P, 40), { tone: "mid" }));
  o.push(S(G.solidOf([[30.4, 7.4, 1], [48, 6.8, 1], [66, 6.2, 1], [82, 6, 1]], F, P), { tone: "mid" }));
  o.push(S(k.cylinder(0, 0, 8, 80, 2, P, 40), { tone: "mid" }), S(k.cylinder(0, 0, 10.6, 82, 3, P, 40, 0.5), { tone: "mid" }), S(k.cylinder(0, 0, 8.4, 85, ZP - 22 - 85, P, 36), { tone: "mid" }));
  return o.join("");
}
function yokeBack() {
  const o = [S(k.slabOf(slab(-12, -14, 24, 23.5, 2), ZP - 22, 5, P, 3, 0.5), { tone: "mid" })];
  o.push(D([at([-9.4, 6.8, ZP - 17]), at([9.4, 6.8, ZP - 17])], { size: 0.45 }));
  o.push(S(k.slabOf(slab(-7.5, -12, 15, 6, 1), ZP - 17, BRIDGE + 17, P, 2), { tone: "mid", crease: "none" }));
  return o.join("");
}
// front cheek, dial and its bracket
function yokeFront() {
  const o = [];
  const arch = [[-8, -17], ...Array.from({ length: 13 }, (_, i) => { const a = Math.PI - i / 12 * Math.PI; return [8 * Math.cos(a), 1 + 8 * Math.sin(a)]; }), [8, -17]];
  o.push(whole(prism(arch, 5, 8, { up: ZP, tone: "mid", soft: true })));
  o.push(D([at([-5.4, 8, ZP - 13.6]), at([5.4, 8, ZP - 13.6])], { size: 0.5 }));
  o.push(S(k.slabOf(slab(-4, 4, 8, 3, 0.6), ZP - 68, 14, P, 2), { tone: "mid" }));
  const arc = (r, a, b, n) => Array.from({ length: n + 1 }, (_, i) => { const t = (a + (b - a) * i / n) * Math.PI / 180; return [r * Math.sin(t), -r * Math.cos(t)]; });
  const dial = [...arc(64, -19, 19, 24), ...arc(50.5, 19, -19, 24)];
  const f = (r, t) => at([r * Math.sin(t), 8.4, ZP - r * Math.cos(t)]);
  const minor = [], major = [];
  for (let due = -12; due <= 12; due += 1) { const t = Math.atan(due * 1000 * SLOPE), big = due % 4 === 0; (big ? major : minor).push(k.pathOf([f(64, t), f(big ? 58 : 61.2, t)])); }
  const inner = k.pathOf(arc(58, -19, 19, 24).map(([x, z]) => at([x, 8.4, ZP + z])));
  o.push(whole(prism(dial, 7, 8.4, { up: ZP, tone: "mid", soft: true, face: "top", inner: L(minor.join(""), { tone: "lo" }) + L(major.join(""), { tone: "mid" }) + L(inner, { tone: "lo" }) + D([f(54.4, 0)], { size: 0.8, tone: "hi" }) })));
  o.push(disc(0, ZP, 4.4, 8, 9.6, { tone: "mid" }));
  return o.join("");
}
const nut = disc(0, ZP, 2.5, 10.6, 12.6, { tone: "mid" });
function bridge() {
  const o = [S(k.slabOf(slab(-9, -12, 20, 17, 1.6), ZP + BRIDGE, BRIDGE_TOP - BRIDGE, P, 3, 0.5), { tone: "mid" })];
  o.push(D([at([-6.4, -9, ZP + BRIDGE_TOP]), at([8, -9, ZP + BRIDGE_TOP])], { size: 0.45 }), L(k.ring(0, 0, 3.2, ZP + BRIDGE_TOP, P, 24), { tone: "lo" }));
  return o.join("");
}
const upstand = S(k.slabOf(slab(3.4, 0.6, 6, 3.8, 0.8), ZP + BRIDGE_TOP, 11, P, 2, 0.3), { tone: "mid" });
// the part of the pin below the bridge, built with its tip on the crown
function pinLow() {
  const z = ZP + CROWN;
  return S(k.cylinder(0, 0, 1.5, z, 2, P, 20), { tone: "hi", crease: "none" }) + S(k.cylinder(0, 0, 2, z + 1.6, 24, P, 20), { tone: "hi", crease: "none" }) + S(k.cylinder(0, 0, 4, z + 8, 2.2, P, 28), { tone: "hi" });
}
// above the bridge: rebuilt each frame because more or less of it stands out
const pinHigh = (d) => {
  const peg = ZP + PEG + 3.5 - NOTCH * d;
  return k.solidSvg(k.cylinder(0, 0, 2, ZP + BRIDGE_TOP, peg + 3 - ZP - BRIDGE_TOP, P, 20), { tone: "hi", crease: "none" }) + k.solidSvg(k.cylinder(0, 0, 2.7, peg + 3, 5, P, 24), { tone: "hi" })
    + k.lineSvg(k.knurl(0, 0, 2.7, peg + 3, peg + 8, 16, P, 0), { tone: "lo" }) + disc(0, peg, 1.1, 1.8, 7.4, { tone: "hi" });
};
// Lever with the flag. The peg drives the short tail, so the flag angle is the pin position and nothing else.
const swing = (d) => Math.atan((NOTCH * d - 3.5) / HINGE[0]);
const TILT = -26 * Math.PI / 180;
const flag = (d) => {
  const t = swing(d), o = { about: HINGE, up: ZP, soft: true };
  const cut = (r, z) => [r * Math.cos(TILT) - z * Math.sin(TILT), r * Math.sin(TILT) + z * Math.cos(TILT)];
  const lever = [[-8.4, -1.5], [-8.4, 1.5], [0, 2.6], cut(3, 2.2), cut(15, 1.3), cut(15, -1.3), cut(1, -2.6), [-1.6, -2.4]];
  const plate = [cut(13, -6.8), cut(37, -6.8), cut(40, 0), cut(37, 6.8), cut(13, 6.8)];
  const a = t + TILT, spot = (r, z) => [HINGE[0] + r * Math.cos(a) - z * Math.sin(a), 7.6, ZP + HINGE[1] + r * Math.sin(a) + z * Math.cos(a)];
  const [ox, oy] = k.iso(spot(25, -2.6), P), [rx, ry] = k.iso(spot(26, -2.6), P), [dx, dy] = k.iso(spot(25, -3.6), P);
  const text = '<text class="iso-face-text" data-tone="hi" opacity="' + (0.25 + 0.75 * d).toFixed(2) + '" text-anchor="middle" font-size="7.2" style="font-weight:700" transform="matrix(' + [rx - ox, ry - oy, dx - ox, dy - oy, ox, oy].map((v) => v.toFixed(3)).join(" ") + ')">PAID</text>';
  return whole(prism(lever, 5, 6.4, { ...o, turn: t, tone: "hi" })) + whole(prism(plate, 6.4, 7.6, { ...o, turn: t, lit: d > 0.5, face: "top", tone: d > 0.5 ? "hi" : "mid", inner: text })) + disc(HINGE[0], ZP + HINGE[1], 1.7, 6.4, 7.8, { tone: "mid" });
};
const vcoil = (z0, z1, r, turns) => {
  const n = turns * 20, back = [], front = [], face = P.azimuth * Math.PI / 180;
  let run = [], side = null;
  const flush = () => { if (run.length > 1) (side ? front : back).push(k.pathOf(run)); };
  for (let i = 0; i <= n; i++) {
    const a = i / n * turns * Math.PI * 2, p = k.iso([Math.cos(a) * r, Math.sin(a) * r, z0 + (z1 - z0) * i / n], P);
    const f = Math.cos(a - face) >= 0;
    if (side !== null && f !== side) { run.push(p); flush(); run = [p]; } else run.push(p);
    side = f;
  }
  flush();
  return { back: back.join(""), front: front.join("") };
};
const coilAt = (d) => vcoil(ZP + CROWN + 10.2 - NOTCH * d, ZP + BRIDGE, 3.2, 5);

// A pan hangs from the beam end. Built with the knife edge at the origin and only ever moved, never turned.
const stirrupBack = S(k.slabOf(slab(-2.6, -6.4, 5.2, 2.4, 0.6), -9, 15, P, 2), { tone: "mid", crease: "none" });
function chain(from, to) {
  const a = at(from), b = at(to);
  const len = Math.hypot(b[0] - a[0], b[1] - a[1]), n = Math.round(len / 5.4), ux = (b[0] - a[0]) / len, uy = (b[1] - a[1]) / len;
  return Array.from({ length: n }, (_, i) => {
    const m = (i + 0.5) / n * len, half = len / n * 0.66, wide = i % 2 ? 0.55 : 1.7;
    return k.pathOf(Array.from({ length: 12 }, (_, j) => { const t = j / 12 * Math.PI * 2, s = m + Math.cos(t) * half, w = Math.sin(t) * wide; return [a[0] + ux * s - uy * w, a[1] + uy * s + ux * w]; }), true);
  }).join("");
}
function pan() {
  const F = G.frameOf([0, 0, 0], [0, 0, 1], [1, 0, 0], [0, 1, 0]);
  const o = [];
  // stirrup: top bar over the knife edge, front leg, cross bar
  o.push(S(k.slabOf(slab(-2.6, -6.4, 5.2, 12.8, 0.8), -12, 3, P, 2), { tone: "mid" }));
  o.push(S(k.slabOf(slab(-2.6, 4, 5.2, 2.4, 0.6), -9, 15, P, 2), { tone: "mid" }), S(k.slabOf(slab(-2.6, -6.4, 5.2, 12.8, 0.8), 6, 2.4, P, 2, 0.3), { tone: "mid" }), D([at([0, 6.4, -6])], { size: 0.5 }));
  o.push(disc(0, 0, 1.7, 6.4, 7.6, { tone: "mid" }));
  o.push(L(chain([0, 0, -12], [0, 0, APEX - 1.4]), { tone: "mid" }));
  // bowl
  o.push(S(G.solidOf([[-85, 9], [-83.4, 10], [-82.6, 13, 1], [-80.4, 24, 1], [-77, 32, 1], [-76, 34], [RIM, 34]], F, P), { tone: "hi" }));
  o.push(`<path class="iso-shade" data-shade="1" d="${k.ring(0, 0, 31.6, RIM, P, 72)}"/>`, L(k.ring(0, 0, 31.6, RIM, P, 72), { tone: "lo" }));
  o.push(`<path class="iso-top" d="${k.ring(0, 0, 27.6, FLOOR, P, 64)}"/>`, L(k.ring(0, 0, 27.6, FLOOR, P, 64), { tone: "faint" }), L(k.ring(0, 0, 12, FLOOR, P, 40), { tone: "faint" }));
  const hooks = [seen(0, -32.8), seen(-32.8, 0), seen(32.8, 0)];
  for (const [x, y] of hooks) o.push(L(chain([0, 0, APEX], [x, y, RIM + 1.2]), { tone: "mid" }), S(k.cylinder(x, y, 1.3, RIM, 1.6, P, 14), { tone: "mid" }));
  o.push(S(k.cylinder(0, 0, 2.2, APEX - 2.6, 2.4, P, 20), { tone: "mid" }));
  return o.join("");
}
function weight({ r, six }) {
  const h = r * 1.3, n = six ? 6 : 44;
  const turn = six ? 0.35 : 0;
  const ringAt = (q) => Array.from({ length: n }, (_, i) => [q * Math.cos(i / n * Math.PI * 2 + turn), q * Math.sin(i / n * Math.PI * 2 + turn)]);
  const inner = six ? L(k.ringSeam(ringAt(r), h * 0.2, P), { tone: "faint" }) : L(k.sideArc(0, 0, r, h * 0.2, P, 30) + k.sideArc(0, 0, r, h * 0.82, P, 30), { tone: "faint" });
  return S(k.extrude(ringAt(r), 0, h, P, { convex: true, bevel: Math.min(1, r * 0.1) }), { tone: "hi", inner })
    + L(k.onTop(ringAt(r * 0.68), h, P, true), { tone: "faint" })
    + S(k.cylinder(0, 0, r * 0.26, h, r * 0.3, P, 22), { tone: "mid" })
    + S(k.cylinder(0, 0, r * 0.44, h + r * 0.3, r * 0.4, P, 30, r * 0.09), { tone: "hi" });
}

const END = (side, t) => [side * ARM * Math.cos(t), 0, ZP + side * ARM * Math.sin(t)];
const t0 = Math.atan(1000 * SLOPE), b0 = beam(t0), c0 = coilAt(0);
const T = (v) => k.translateAlong(P, v);
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A brass balance scale for one bill. Round weights on the left pan are bill lines: consult, tests and room. Six-sided weights on the right pan are payments: insurer and patient UPI. The beam tilts by the amount still due. Only when it is level does a sprung pin fall into a notch in the beam, and the falling pin turns a flag marked paid upright.",
  body: [
    base(), column(), yokeBack(),
    `<g data-part="back-l" transform="${T(END(-1, t0))}">${stirrupBack}</g><g data-part="back-r" transform="${T(END(1, t0))}">${stirrupBack}</g>`,
    `<g data-part="beam-sides">${b0.sides}</g>`,
    `<path data-part="coil-back" class="iso-line" data-tone="lo" data-free d="${c0.back}"/><g data-part="pin-low">${pinLow()}</g><path data-part="coil-front" class="iso-line" data-tone="mid" data-free d="${c0.front}"/>`,
    `<g data-part="beam-front">${b0.front}</g>`,
    yokeFront(), `<g data-part="needle">${needle(t0)}</g>`, nut, bridge(),
    `<g data-part="pin-high">${pinHigh(0)}</g>`, upstand, `<g data-part="flag">${flag(0)}</g>`,
    `<g data-part="pan-l" transform="${T(END(-1, t0))}">${pan()}<g data-hold-l></g></g><g data-part="pan-r" transform="${T(END(1, t0))}">${pan()}<g data-hold-r></g></g>`,
    racks(),
    `<g data-part="loose">${WEIGHTS.map((w, i) => `<g data-w="${i}" transform="${T([...w.rack, RACK_TOP])}">${weight(w)}</g>`).join("")}</g>`,
  ],
});

const strip = (f) => f.toString();
const live = `
const P = ${JSON.stringify(P)};
const k = { iso, pathOf, cameraOf, solidSvg, cylinder, lineSvg, knurl };
const ZP = ${ZP}, ARM = ${ARM}, SLOPE = ${SLOPE}, FLOOR = ${FLOOR}, RACK_TOP = ${RACK_TOP}, CROWN = ${CROWN}, NOTCH = ${NOTCH}, BRIDGE = ${BRIDGE}, BRIDGE_TOP = ${BRIDGE_TOP}, HINGE = ${JSON.stringify(HINGE)}, PEG = ${PEG}, TILT = ${TILT};
const WEIGHTS = ${JSON.stringify(WEIGHTS.map(({ value, side, rack, slot }) => ({ value, side, rack, slot })))};
const BEAM = ${JSON.stringify(BEAM.map((p) => p.map((v) => +v.toFixed(3))))}, CELLS = ${JSON.stringify(CELLS.map((c) => c.map((p) => p.map((v) => +v.toFixed(3)))))}, ARC = ${JSON.stringify(ARC.map((p) => p.map((v) => +v.toFixed(3))))}, NEEDLE = ${JSON.stringify(NEEDLE)};
const prism = ${strip(prism)};
const whole = ${strip(whole)}, round = ${strip(round)}, disc = ${strip(disc)};
const beam = ${strip(beam)};
const needle = ${strip(needle)}, pinHigh = ${strip(pinHigh)}, swing = ${strip(swing)}, flag = ${strip(flag)}, vcoil = ${strip(vcoil)}, coilAt = ${strip(coilAt)}, END = ${strip(END)};
const part = (n) => svg.querySelector('[data-part="' + n + '"]');
const [sides, front, ndl, low, high, flg, cb, cf, loose] = ["beam-sides", "beam-front", "needle", "pin-low", "pin-high", "flag", "coil-back", "coil-front", "loose"].map(part);
const pans = { "-1": [part("back-l"), part("pan-l")], 1: [part("back-r"), part("pan-r")] };
const holds = { "-1": svg.querySelector("[data-hold-l]"), 1: svg.querySelector("[data-hold-r]") };
const discs = WEIGHTS.map((w, i) => svg.querySelector('[data-w="' + i + '"]'));
const still = matchMedia("(prefers-reduced-motion: reduce)");
const LAST = 4, STAY = [2.4, 2.2, 2.6, 2.8, 3.8];
let stop = 0, p = [1, 0, 0, 0, 0], tilt = { at: Math.atan(1000 * SLOPE), rate: 0 }, drop = 0;
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false, idle = 0, drawn = [NaN, NaN];
const smooth = (t) => { t = Math.min(1, Math.max(0, t)); return t * t * (3 - 2 * t); };
const rupees = (n) => n.toLocaleString("en-IN");
const sums = () => WEIGHTS.reduce((s, w, i) => { if (p[i] === 1) s[w.side < 0 ? 0 : 1] += w.value; return s; }, [0, 0]);
const say = () => { const [bill, paid] = sums(); return "bill " + rupees(bill) + " · paid " + rupees(paid) + " · due " + rupees(bill - paid); };
function draw() {
  if (tilt.at !== drawn[0]) {
    const b = beam(tilt.at);
    sides.innerHTML = b.sides; front.innerHTML = b.front; ndl.innerHTML = needle(tilt.at);
    for (const side of [-1, 1]) pans[side].forEach((el) => el.setAttribute("transform", translateAlong(P, END(side, tilt.at))));
  }
  if (drop !== drawn[1]) {
    low.setAttribute("transform", translateAlong(P, [0, 0, -NOTCH * drop]));
    high.innerHTML = pinHigh(drop); flg.innerHTML = flag(drop);
    const c = coilAt(drop); cb.setAttribute("d", c.back); cf.setAttribute("d", c.front);
  }
  drawn = [tilt.at, drop];
  const near = [];
  WEIGHTS.forEach((w, i) => {
    const el = discs[i];
    if (p[i] === 1 && el.parentNode !== holds[w.side]) holds[w.side].appendChild(el);
    if (p[i] === 1) { el.setAttribute("transform", translateAlong(P, [...w.slot, FLOOR])); return; }
    const end = END(w.side, tilt.at), floor = end[2] + FLOOR, top = Math.max(floor + 7, 46);
    const over = smooth((p[i] - 0.2) / 0.58), up = p[i] < 0.5 ? RACK_TOP + (top - RACK_TOP) * smooth(p[i] / 0.42) : floor + (top - floor) * (1 - smooth((p[i] - 0.68) / 0.32));
    const x = w.rack[0] + (end[0] + w.slot[0] - w.rack[0]) * over, y = w.rack[1] + (w.slot[1] - w.rack[1]) * over;
    el.setAttribute("transform", translateAlong(P, [x, y, up]));
    near.push([depthOf([x, y, 0], P), el]);
  });
  // weights off the pans are kept far to near, so two in the air at once never cross wrongly
  near.sort((a, b) => a[0] - b[0]);
  if (near.length !== loose.children.length || near.some(([, el], i) => loose.children[i] !== el)) near.forEach(([, el]) => loose.appendChild(el));
  const text = say();
  if (readout.textContent !== text) readout.textContent = text;
  stage.setAttribute("aria-valuenow", stop); stage.setAttribute("aria-valuetext", text + (drop > 0.5 ? ", bill closed" : ""));
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  if (touring) { clock += dt; if (clock > STAY[stop]) { clock = 0; stop = (stop + 1) % (LAST + 1); } }
  const goal = p.map((_, i) => (i <= stop ? 1 : 0));
  if (still.matches) p = goal;
  else if (drop < 0.03 || goal.every((g, i) => g === p[i])) p = p.map((v, i) => {
    if (v === goal[i]) return v;
    const clear = goal[i] ? i === 0 || p[i - 1] > 0.5 : i === LAST || p[i + 1] < 0.5;
    return clear ? Math.min(1, Math.max(0, v + (goal[i] ? 1 : -1) * dt / 0.95)) : v;
  });
  const [bill, paid] = sums(), want = Math.atan(SLOPE * (bill - paid));
  if (still.matches) { tilt.at = want; tilt.rate = 0; }
  else if (drop < 0.03) for (let i = 0; i < 4; i++) { const h = dt / 4; tilt.rate += ((want - tilt.at) * 46 - tilt.rate * 12.4) * h; tilt.at += tilt.rate * h; }
  if (Math.abs(want - tilt.at) < 1e-4 && Math.abs(tilt.rate) < 1e-4) { tilt.at = want; tilt.rate = 0; }
  const level = stop === LAST && bill > 0 && bill === paid && Math.abs(tilt.at) < 0.0012 && Math.abs(tilt.rate) < 0.01;
  if (level) { tilt.at = 0; tilt.rate = 0; }
  const seat = level ? 1 : 0;
  drop = still.matches || Math.abs(seat - drop) < 0.004 ? seat : drop + (seat - drop) * (1 - Math.exp(-dt / 0.13));
  draw();
  const rest = !touring && goal.every((g, i) => g === p[i]) && tilt.at === want && tilt.rate === 0 && drop === seat;
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const go = (n) => { stop = Math.min(LAST, Math.max(0, n)); touring = false; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; clock = 0; run(); }, 4200); run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); const n = Math.min(LAST, Math.max(0, Math.floor(((e.clientX - b.left) / b.width - 0.1) / 0.8 * 5))); if (n !== stop || touring) go(n); });
stage.addEventListener("keydown", (e) => { const n = { ArrowRight: stop + 1, ArrowUp: stop + 1, ArrowLeft: stop - 1, ArrowDown: stop - 1, Home: 0, End: LAST }[e.key]; if (n === undefined) return; e.preventDefault(); go(n); });
draw();
`;

export default {
  fig: "Fig 1", title: "Bill scale", hint: "Hover or arrow keys: add lines, then pay", readout: "bill 1,000 · paid 0 · due 1,000",
  keys: [{ mark: "lit", label: "Beam: level only when paid equals the bill" }, { mark: "raised", label: "Round weights: bill lines (consult, tests, room)" }, { mark: "flat", label: "Six-sided weights: payments (insurer, patient UPI)" }],
  caption: "Each weight is as heavy as its amount, and the beam tilts by exactly what is still due. A sprung pin rides on the crown of the beam. It can fall into the notch only when the beam is level, and that fall is what turns the flag up. So nobody can mark a bill paid by hand: the money has to be on the scale.",
  stage: `role="slider" aria-label="Bill scale: arrow keys add three bill lines, then two payments" aria-valuemin="0" aria-valuemax="4" aria-valuenow="0" aria-valuetext="bill 1,000, paid 0, due 1,000"`,
  svg, live,
};

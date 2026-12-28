// The hold-to-send station. A plunger sinks at a fixed speed against an oil damper and winds a three-notch wheel.
// Let go early and everything springs back. At the third notch a bolt drops in: the hammer strikes and the flag goes up.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";

const WIDTH = 640, HEIGHT = 420;
const PLATE = { x: -156, y: -68, w: 318, d: 136, r: 9 };
const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [70, -46, 116], [-108, -10, 84]], WIDTH, HEIGHT, { pad: 22, azimuth: 47 });
// every length the live part needs too
const C = {
  tower: [-108, -10], face: -82, collar: 36, capUp: 64, travel: 26,
  damper: [-108, 33], damperTop: 34,
  wheel: [0, 5], r: 30, z: 19, h: 8, step: Math.PI * 40 / 180, zero: Math.PI * 12 / 180,
  bz: 19.5, bh: 5, out: 10,
  mast: [70, -46], rise: 52,
  pivot: [100, 8], arm: 30, toe: 14, cocked: Math.PI * 25 / 180, strike: -Math.PI * 15.5 / 180,
  bell: [130, -28],
};
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const Z = (x, y, z = 0) => G.frameAlong([x, y, z], [0, 0, 1]);
const screws = (plan, by, z, size = 0.45) => D(k.corners(plan, by).map(([x, y]) => at([x, y, z])), { size });

/* ---- shapes that change while it runs: used here for the first pose and again in the page ---- */
const wheelRing = (turn) => { // three shallow-to-deep notches cut in the rim; the third one takes the whole bolt nose
  const out = [], cuts = [3, 2, 1].map((i) => i === 3 ? [-i * C.step, 0.165, 0.262, C.out + 0.6] : [-i * C.step, 0.13, 0.06, 3.4]);
  let a = -Math.PI;
  for (const [c, half, low, deep] of [...cuts, [Math.PI, 0]]) {
    const end = c - half, n = Math.max(2, Math.round((end - a) / 0.09));
    for (let i = 0; i <= n - (low ? 0 : 1); i++) out.push([a + (end - a) * i / n, C.r]);
    if (low) { out.push([c - low, C.r - deep], [c + low, C.r - deep]); a = c + half; }
  }
  return out.map(([v, r]) => [C.wheel[0] + Math.cos(v + turn) * r, C.wheel[1] + Math.sin(v + turn) * r]);
};
const wheel = (turn) => {
  const [cx, cy] = C.wheel, top = C.z + C.h, p = (a, r) => [cx + Math.cos(a) * r, cy + Math.sin(a) * r];
  const e = k.extrude(wheelRing(turn), C.z, C.h, P, { convex: false });
  let o = S(e, { tone: "hi", crease: "none" }) + `<g class="iso-solid"><path class="iso-fill" d="${e.top}"/><path class="iso-top" d="${e.top}"/><path class="iso-line iso-edge" data-tone="hi" d="${e.top}"/></g>`;
  o += L([1, 2, 3, 4, 5].map((i) => { const [x, y] = p(turn + 0.5 + i * 0.6, 18.6); return k.ring(x, y, 4, top, P, 18); }).join(""), { tone: "lo" });
  o += L(k.ring(cx, cy, 11.5, top, P, 36), { tone: "faint" });
  const a = turn + C.zero, q = (r, off) => { const [x, y] = p(a, r); return [x - Math.sin(a) * off, y + Math.cos(a) * off]; };
  o += S(k.extrude([q(8, -1.7), q(22, -2.3), q(29, 0), q(22, 2.3), q(8, 1.7)], top, 1.2, P), { tone: "hi", lit: true, crease: "none" });
  return o + S(k.cylinder(cx, cy, 8, top, 2.6, P, 32, 0.5), { tone: "mid" }) + S(k.cylinder(cx, cy, 4.4, top + 2.6, 3, P, 6), { tone: "mid" });
};
// the toothed rack: a steady bar whose teeth travel
const rack = (s) => {
  const x0 = C.face, x1 = -14, base = -9.4, tip = -6.6, ring = [[x0, -15.5]], pitch = 5.4;
  ring.push([x1, -15.5], [x1, base]);
  const shift = s * 24 % pitch;
  for (let x = x1 - 1 - pitch + shift; x > x0 + 3.4; x -= pitch) ring.push([x + 1.9, base], [x + 0.8, tip], [x - 0.8, tip], [x - 1.9, base]);
  ring.push([x0, base]);
  return S(k.extrude(ring, 4, 6, P, { convex: false }), { tone: "mid" });
};
// a vertical spring, split into its far and near halves
const vcoil = (x, y, z0, z1, r, turns) => {
  const n = turns * 18, back = [], front = [], face = 47 * Math.PI / 180; let run = [], side = null;
  const flush = () => { if (run.length > 1) (side ? front : back).push(k.pathOf(run)); };
  for (let i = 0; i <= n; i++) {
    const a = i / n * turns * Math.PI * 2, p = k.iso([x + Math.cos(a) * r, y + Math.sin(a) * r, z0 + (z1 - z0) * i / n], P), f = Math.cos(a - face) >= 0;
    if (side !== null && f !== side) { run.push(p); flush(); run = [p]; } else run.push(p);
    side = f;
  }
  flush();
  return [L(back.join(""), { tone: "lo", free: true }), L(front.join(""), { tone: "mid", free: true })];
};
const stem = (z) => { // z: underside of the cap
  const [x, y] = C.tower, c = vcoil(x, y, C.collar, z, 12, 5);
  return c[0] + S(k.cylinder(x, y, 6.4, C.collar, z - C.collar, P, 26), { tone: "hi", lit: true, crease: "none" }) + c[1];
};
const damperRod = (z) => S(k.cylinder(C.damper[0], C.damper[1], 2, C.damperTop + 3, z - C.damperTop - 3, P, 16), { tone: "hi", crease: "none" });
const nose = (x, y, len, d) => { const o = [], n = 8; for (let i = 0; i <= n; i++) { const a = Math.PI / 2 + i / n * Math.PI; o.push([x + d / 2 + Math.cos(a) * d / 2, y + Math.sin(a) * d / 2]); } return [[x + len, y + d / 2], ...o, [x + len, y - d / 2]]; };
const bolt1 = (dx) => S(k.extrude(nose(30.4 + dx, 5, 13.6 - dx, 8), C.bz, C.bh, P), { tone: "hi" });
const boltArm = (dx) => S(k.extrude([[60 + dx, -50], [65 + dx, -50], [65 + dx, 1], [60 + dx, 1]], C.bz, C.bh, P), { tone: "hi" });
const bolt2 = (dx) => { const c = k.coil(65 + dx, 74, [5, 22], 5.6, 5, "x", P, 14); return S(k.extrude([[47, 1], [76, 1], [76, 9], [47, 9]], C.bz, C.bh, P), { tone: "hi" }) + L(c.front, { tone: "mid", free: true }); };
const bolt3 = (dx) => S(k.extrude([[79, 5.2], [92 + dx, 5.2], [92 + dx, 9], [79, 9]], C.bz, C.bh, P), { tone: "hi" });
const bar = (a, r0, r1, half) => { const [x, y] = C.pivot, c = Math.cos(a), s = Math.sin(a), q = (r, o) => [x + c * r - s * o, y + s * r + c * o]; return [q(r0, -half), q(r1, -half), q(r1, half), q(r0, half)]; };
const toe = (a) => S(k.extrude(bar(a, -C.toe, -3, 1.9), 20, 4, P), { tone: "mid" });
const hammer = (a) => {
  const [x, y] = C.pivot, hx = x + Math.cos(a) * C.arm, hy = y + Math.sin(a) * C.arm;
  return S(k.extrude(bar(a, 3, C.arm, 1.7), 20, 4, P), { tone: "hi" }) + S(k.cylinder(hx, hy, 5, 14.5, 13, P, 26, 0.8), { tone: "hi", inner: L(k.sideArc(hx, hy, 5, 18, P, 16) + k.sideArc(hx, hy, 5, 24, P, 16), { tone: "lo" }) })
    + S(k.cylinder(x, y, 6.2, 18.6, 7, P, 28, 0.6), { tone: "mid" }) + S(k.cylinder(x, y, 2.6, 25.6, 2.4, P, 6), { tone: "mid" });
};
const mastSpring = (z) => vcoil(C.mast[0], C.mast[1], 3, z, 5, 8);
const mastUp = (z) => S(k.cylinder(C.mast[0], C.mast[1], 2.4, z, 104 - z, P, 20), { tone: "mid", crease: "none" });

/* ---- fixed parts ---- */
function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 22).filter(([, y]) => y > 0).concat([[140, -46]]))) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 18), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 18), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 5), 0, P), { tone: "lo" }));
  o.push(L(k.corners(PLATE, 12).map(([x, y]) => k.ring(x, y, 2.2, 0, P, 12)).join(""), { tone: "lo" }), screws(PLATE, 12, 0, 0.5));
  // name plate, and three pads that count the seconds
  const tag = slab(-66, 44, 50, 17, 2.5);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.8), 0.8, P), { tone: "faint" }), k.faceTextSvg(k.topMatrix([-41, 55.2], 0.8, P, "x"), "HOLD", { size: 8, tone: "mid", anchor: "middle" }));
  o.push(D([at([-62, 52.5, 0.8]), at([-20, 52.5, 0.8])], { size: 0.4 }));
  // floor window under the bell and hammer
  const bay = slab(84, -58, 68, 94, 5);
  o.push(S(k.slabOf(bay, 0, 0.8, P, 5), { tone: "lo" }), L(k.planOutline(k.insetPlan(bay, 2.6), 0.8, P, 5), { tone: "faint" }), screws(bay, 6, 0.8, 0.4));
  return o.join("");
}
// three binding posts, one for each person who gets the alert
function terminals() {
  const B = slab(14, 47, 66, 13, 2.5), o = [S(k.slabOf(B, 0, 5, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(B, 1.6, P, 4), { tone: "faint" }) }), screws(slab(14, 47, 66, 13, 0), 3, 5, 0.4)];
  for (const x of [27, 47, 67]) o.push(S(k.cylinder(x, 53.5, 5, 5, 1.4, P, 16), { tone: "mid" }), S(k.cylinder(x, 53.5, 4, 6.4, 5, P, 16, 0.4), { tone: "hi" }), L(k.knurl(x, 53.5, 4, 6.4, 11.4, 16, P), { tone: "lo" }), S(k.cylinder(x, 53.5, 1.7, 11.4, 2.6, P, 10), { tone: "mid" }));
  return o.join("");
}
function tower() {
  const [x, y] = C.tower, H = slab(x - 26, y - 26, 52, 52, 6), o = [];
  o.push(S(k.slabOf(slab(x - 30, y - 30, 60, 60, 7), 0, 4, P, 6, 0.6), { tone: "mid" }), screws(slab(x - 30, y - 30, 60, 60, 7), 4, 4));
  o.push(S(k.slabOf(H, 4, 26, P, 7, 1.2), { tone: "mid", crease: "lo", inner: L(k.sideSeam(H, 9, P, 7) + k.sideSeam(H, 25, P, 7), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(H, 4), 30, P), { tone: "faint" }), screws(H, 7, 30));
  // slot in the near face where the rack comes out, and a small plate on the other one
  o.push(L(k.pathOf([[C.face, -17, 3.6], [C.face, -6, 3.6], [C.face, -6, 11.5], [C.face, -17, 11.5]].map(at), true), { tone: "lo" }));
  o.push(L(k.pathOf([[-124, 16, 13], [-92, 16, 13], [-92, 16, 21], [-124, 16, 21]].map(at), true), { tone: "faint" }), D([at([-121, 16, 17]), at([-95, 16, 17])], { size: 0.4 }));
  o.push(L([-114, -108, -102].map((v) => k.segment([v, 16, 13], [v, 16, 21], P)).join(""), { tone: "faint" }));
  o.push(S(k.cylinder(x, y, 18, 30, 3, P, 44, 0.5), { tone: "mid" }), S(k.cylinder(x, y, 14.6, 33, C.collar - 33, P, 40), { tone: "mid" }), L(k.ring(x, y, 7, C.collar, P, 26), { tone: "lo" }));
  return o.join("");
}
function damper() { // the oil damper that sets the speed
  const [x, y] = C.damper;
  return S(k.slabOf(slab(x - 12, y - 10, 24, 20, 3), 0, 4, P, 4, 0.5), { tone: "mid" }) + screws(slab(x - 12, y - 10, 24, 20, 3), 3, 4)
    + S(k.cylinder(x, y, 7.6, 4, C.damperTop - 4, P, 32, 0.6), { tone: "mid", inner: L([8, 12, 26, 30].map((z) => k.sideArc(x, y, 7.6, z, P, 22)).join(""), { tone: "lo" }) })
    + S(k.cylinder(x, y, 4, C.damperTop, 3, P, 24), { tone: "mid" });
}
function cap() { // underside at z = 0: arm to the damper, then the button
  const [x, y] = C.tower, F = Z(x, y);
  return S(k.slabOf(slab(x - 4, y + 6, 8, 43, 3), 0, 3.4, P, 4, 0.4), { tone: "hi", lit: true }) + S(k.cylinder(C.damper[0], C.damper[1], 3, 3.4, 1.8, P, 6), { tone: "mid" })
    + S(k.cylinder(x, y, 14, 0, 4, P, 40), { tone: "hi", lit: true })
    + S(G.solidOf([[4, 25], [9, 25], [11.4, 23.6, 1], [14, 19.5, 1], [16, 12.5, 1], [16.8, 0, 1]], F, P, { steps: 56 }), { tone: "hi", lit: true, inner: L(G.arcOf(F, 9, 25, P), { tone: "lo" }) })
    + k.fadedSvg(G.ribsOf(F, 4.6, 9, 25, 52, P, { fade: [0.05, 0.3] }), { tone: "lo" });
}
function rails() {
  return S(k.slabOf(slab(-82, -20, 70, 17, 1.5), 0, 4, P, 3, 0.4), { tone: "mid" }) + D([-74, -60].map((x) => at([x, -4.6, 4])), { size: 0.4 });
}
const rackCheek = () => S(k.slabOf(slab(-58, -20.5, 9, 3.6, 1), 4, 9, P, 2), { tone: "mid" }) ;
const rackBridge = () => S(k.slabOf(slab(-58, -20.5, 9, 18, 1.4), 10.4, 2.6, P, 2, 0.4), { tone: "mid" }) + D([at([-53.5, -18.4, 13]), at([-53.5, -4.6, 13])], { size: 0.42 });
const rackPost = () => S(k.slabOf(slab(-58, -6, 9, 3.4, 1), 4, 6.4, P, 2), { tone: "mid", crease: "none" });
function dial() {
  const [cx, cy] = C.wheel, o = [], R = 41, top = 17;
  for (const a of [2.5, 0.35, 1.45]) o.push(S(k.cylinder(cx + Math.cos(a) * 33, cy + Math.sin(a) * 33, 3.6, 0, 13, P, 22), { tone: "mid", crease: "none" }));
  o.push(S(k.cylinder(cx, cy, R, 13, 4, P, 84, 0.7), { tone: "mid", crease: "lo" }));
  const minor = [], major = [], p = (a, r) => [cx + Math.cos(a) * r, cy + Math.sin(a) * r];
  for (let i = 0; i <= 30; i++) { const a = C.zero + i / 10 * C.step; (i % 10 ? minor : major).push(k.lineOnTop(p(a, R - 0.8), p(a, R - (i % 10 ? 3.6 : 6.4)), top, P)); }
  o.push(L(minor.join(""), { tone: "lo" }), L(major.join(""), { tone: "hi" }));
  o.push(L(k.ring(cx, cy, R - 0.8, top, P, 72) + k.ring(cx, cy, R - 6.4, top, P, 72), { tone: "faint" }), S(k.cylinder(cx, cy, 13, 17, C.z - 17, P, 36), { tone: "lo", crease: "none" }));
  // one, two, three pips
  o.push(D([1, 2, 3].flatMap((n) => Array.from({ length: n }, (_, i) => at([...p(C.zero + n * C.step - 0.075 * (i + 1.1), R - 5), top]))), { size: 1, tone: "hi" }));
  return o.join("");
}
const bracket = (x, w) => S(k.slabOf(slab(x - 1.5, -7, w + 3, 24, 1.6), 0, 4, P, 3, 0.4), { tone: "mid" }) + S(k.slabOf(slab(x, -4, w, 18, 1.2), 4, 25, P, 3, 0.5), { tone: "mid" }) + D([at([x + w / 2, -0.6, 29]), at([x + w / 2, 10.6, 29])], { size: 0.45 });
const mastFoot = () => { const [x, y] = C.mast; return S(k.slabOf(slab(x - 11, y - 11, 22, 22, 3), 0, 3, P, 4, 0.5), { tone: "mid" }) + screws(slab(x - 11, y - 11, 22, 22, 3), 3.4, 3); };
const mastLow = (z) => S(k.cylinder(C.mast[0], C.mast[1], 2.4, 3, z - 3, P, 20), { tone: "mid", crease: "none" });
const carriage = () => { const [x, y] = C.mast; return S(k.slabOf(slab(x - 8, y - 6.5, 16, 13, 2), 12, 7, P, 4, 0.5), { tone: "hi" }) + D([at([x - 5, y + 3.6, 19]), at([x + 5, y + 3.6, 19])], { size: 0.4 }); };
const mastTop = () => { const [x, y] = C.mast; return S(k.cylinder(x, y, 4, 104, 2, P, 24), { tone: "mid" }) + S(G.sphereOf([x, y, 109.4], 3.8, P, { steps: 24 }), { tone: "hi" }); };
function flag() { // a stiff plate on two clips
  const [x, y] = C.mast, F = slab(x + 3.4, y - 0.9, 36, 1.8, 0.2), face = y + 0.9, o = [];
  o.push(S(k.slabOf(slab(x + 1, y - 3, 6, 6, 1.4), 19, 3, P, 3), { tone: "mid" }));
  o.push(S(k.slabOf(F, 22, 24, P, 1), { tone: "hi", lit: true }));
  const cross = [[-3, 9], [3, 9], [3, 3], [9, 3], [9, -3], [3, -3], [3, -9], [-3, -9], [-3, -3], [-9, -3], [-9, 3], [-3, 3]].map(([u, v]) => at([x + 22 + u * 0.9, face, 34 + v * 0.9]));
  o.push(L(k.pathOf(cross, true), { tone: "lit" }));
  for (const z of [25, 40]) o.push(S(k.slabOf(slab(x - 3.6, y - 3.6, 8.4, 7.2, 2), z, 3.4, P, 4), { tone: "mid" }));
  return o.join("");
}
function bell() {
  const [x, y] = C.bell, F = Z(x, y, 17);
  return S(G.solidOf([[0, 21], [0, 23], [1.6, 23.4], [5.4, 23, 1], [11, 21, 1], [16, 17, 1], [19.6, 11.6, 1], [21.4, 5.6, 1], [21.8, 0, 1]], F, P, { steps: 56 }), { tone: "hi", inner: L(G.arcOf(F, 1.6, 23.4, P) + G.arcOf(F, 5.4, 23, P, { slope: 0.2 }), { tone: "lo" }) })
    + S(k.cylinder(x, y, 5, 38.4, 2, P, 26), { tone: "mid" }) + S(k.cylinder(x, y, 3.4, 40.4, 3.4, P, 6), { tone: "mid" });
}
const bellFoot = () => { const [x, y] = C.bell; return S(k.cylinder(x, y, 11, 0.8, 3, P, 36, 0.4), { tone: "mid" }) + S(k.cylinder(x, y, 4.6, 3.8, 14, P, 24), { tone: "mid", crease: "none" }); };
const pivotPost = () => { const [x, y] = C.pivot; return S(k.cylinder(x, y, 9, 0.8, 2.6, P, 32, 0.4), { tone: "mid" }) + S(k.cylinder(x, y, 4.6, 3.4, 15.2, P, 26), { tone: "mid", crease: "none", inner: L([7, 9, 11, 13].map((z) => k.sideArc(x, y, 4.6, z, P, 16)).join(""), { tone: "lo" }) }); };
// the answer flag: this machine cannot raise it
function reply() {
  const x = 128, y = 50, o = [];
  o.push(S(k.slabOf(slab(x - 8, y - 8, 16, 16, 2.5), 0, 3, P, 4, 0.5), { tone: "mid" }), screws(slab(x - 8, y - 8, 16, 16, 2.5), 2.8, 3, 0.4));
  o.push(S(k.cylinder(x, y, 2, 3, 40, P, 18), { tone: "mid", crease: "none" }), S(k.cylinder(x, y, 3.2, 43, 2.4, P, 20), { tone: "mid" }));
  o.push(S(k.slabOf(slab(x + 2.8, y - 0.8, 18, 1.6, 0.2), 6, 13, P, 1), { tone: "mid" }));
  for (const z of [7.4, 15]) o.push(S(k.slabOf(slab(x - 3, y - 3, 7, 6, 1.6), z, 2.6, P, 3), { tone: "mid" }));
  return o.join("");
}

if (process.env.SIZES) for (const f of [base, terminals, tower, damper, cap, rails, dial, bell, flag, mastTop, carriage, reply]) console.log(f.name, (f().length / 1024).toFixed(1));
const g = (name, body, z) => `<g data-part="${name}"${z === undefined ? "" : ` transform="${k.translateAlong(P, [0, 0, z])}"`}>${body}</g>`;
const m0 = mastSpring(12);
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A hold-to-send emergency station. A big plunger sinks slowly against an oil damper and turns a wheel with three notches, one for each second. If it is let go early, a spring pushes everything back and nothing is sent. At the third notch a bolt drops into the wheel, a hammer strikes a bell and a flag goes up. A second, small flag stays down until a person answers.",
  body: [
    base(), mastFoot(), g("arm-in", ""), g("spring-back", m0[0]), g("mast-low", mastLow(12)), g("spring-front", m0[1]), g("carriage", carriage()), g("arm-out", boltArm(0)), g("mast-up", mastUp(19)), mastTop(), g("flag", flag()),
    tower(), rails(), rackCheek(), g("rack", rack(0)), rackPost(), rackBridge(), g("stem", stem(C.capUp)), damper(), g("rod", damperRod(C.capUp)), g("cap", cap(), C.capUp),
    dial(), g("wheel", wheel(0)), g("bolt1", bolt1(0)), bracket(42.5, 4.5), g("bolt2", bolt2(0)), bracket(74, 5),
    bellFoot(), g("bell", bell()), g("toe-in", toe(C.cocked)), g("bolt3", bolt3(0)), pivotPost(), g("toe-out", ""), g("hammer", hammer(C.cocked)), terminals(), reply(),
  ],
});

const shared = { wheelRing, wheel, rack, vcoil, stem, damperRod, nose, bolt1, boltArm, bolt2, bolt3, bar, toe, hammer, mastSpring, mastLow, mastUp };
const live = `
const P = ${JSON.stringify(P)}, C = ${JSON.stringify(C)};
const k = { iso, pathOf, solidSvg, lineSvg, cylinder, extrude, slabOf, ring, coil, sideArc };
const S = solidSvg, L = lineSvg;
${Object.entries(shared).map(([n, f]) => `const ${n} = ${f.toString()};`).join("\n")}
const part = {}; svg.querySelectorAll("[data-part]").forEach((e) => { part[e.dataset.part] = e; });
const still = matchMedia("(prefers-reduced-motion: reduce)");
const READY = "ready \\u00b7 hold for 3 seconds", GONE = "released, nothing sent", SENT = "sent, waiting for a reply";
let t = 0, sent = false, held = false, want = null, said = READY, saidFor = 0, since = 0, count = 0, resetting = 0; // count: how long this hold has lasted. t: where the plunger is
let bolt = 0, boltRate = 0, arm = C.cocked, armRate = 0, flagZ = 0, flagRate = 0, shake = 0, shakeAt = 0, struck = false;
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false, drawn = {};
const put = (name, key, make) => { if (drawn[name] !== key) { drawn[name] = key; part[name].innerHTML = make(); } };
const round = (v, by) => Math.round(v * by) / by;
function draw() {
  const n = held ? Math.min(3, count) : t, s = t / 3, cap = round(C.capUp - C.travel * s, 20), turn = round(t * C.step, 400), dx = -round(bolt, 20), a = round(arm, 300), z = round(flagZ, 10);
  part.cap.setAttribute("transform", translateAlong(P, [0, 0, cap]));
  put("stem", cap, () => stem(cap)); put("rod", cap, () => damperRod(cap)); put("rack", cap, () => rack(s)); put("wheel", turn, () => wheel(turn));
  put("bolt1", dx, () => bolt1(dx)); put("bolt2", dx, () => bolt2(dx)); put("bolt3", dx, () => bolt3(dx));
  const inn = bolt > 6; // the arm has cleared the flag carriage, and the tongue the hammer's toe
  put("arm-in", inn ? dx : "", () => inn ? boltArm(dx) : ""); put("arm-out", inn ? "" : dx, () => inn ? "" : boltArm(dx));
  put("toe-in", inn ? "" : a, () => inn ? "" : toe(a)); put("toe-out", inn ? a : "", () => inn ? toe(a) : "");
  put("hammer", a, () => hammer(a));
  if (drawn.z !== z) { drawn.z = z; const c = mastSpring(12 + z); part["spring-back"].innerHTML = c[0]; part["spring-front"].innerHTML = c[1]; part["mast-low"].innerHTML = mastLow(12 + z); part["mast-up"].innerHTML = mastUp(19 + z); const m = translateAlong(P, [0, 0, z]); part.carriage.setAttribute("transform", m); part.flag.setAttribute("transform", m); }
  const w = shake * Math.sin(shakeAt * 62); part.bell.setAttribute("transform", translateAlong(P, [w * 0.3, -w, 0]));
  const say = sent ? SENT : held || want !== null || (touring && t > 0 && holding()) ? "hold " + n.toFixed(1) + " of 3.0 s" : said;
  if (readout.textContent !== say) readout.textContent = say;
  stage.setAttribute("aria-valuenow", sent ? 3 : Math.floor(n + 0.001)); stage.setAttribute("aria-valuetext", sent ? SENT : n > 0.05 ? "held " + Math.floor(n + 0.001) + " of 3 seconds" : said);
}
// the tour: a short hold that is let go, then a full one
const holding = () => (clock > 0.9 && clock < 2.5) || (clock > 5.4 && clock < 8.8);
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 20) : 1 / 60; last = now;
  if (touring) { clock += dt; if (clock > 13.4) { clock = 0; resetting = 1; } }
  const down = touring ? holding() : held;
  if (resetting) { sent = false; struck = false; said = READY; }
  count = !down ? 0 : touring ? count + dt : Math.max(0, (now - since) / 1000);
  const goal = want !== null ? want : Math.min(3, count);
  if (!sent) {
    // the plunger springs back until it meets the count, then follows it, so a new hold is timed from its own press
    if (t > goal) { if (t > 0.15 && goal === 0 && !down && !resetting && said !== GONE && saidFor === 0) { said = GONE; saidFor = 2.6; } t = still.matches ? goal : Math.max(goal, t - (t * 7 + 1.2) * dt); }
    else if (t < goal) { t = down ? goal : Math.min(goal, t + dt); saidFor = 0; }
    if (saidFor > 0 && t === 0) { saidFor -= dt; if (saidFor <= 0) { saidFor = 0; said = READY; } }
    if (t >= 3 && !resetting) sent = true;
  }
  // the bolt rides the rim, clicks into notch 1 and 2, and drops into notch 3
  if (sent) {
    for (let i = 0, h = dt / 4; i < 4; i++) { boltRate += ((C.out - bolt) * 900 - boltRate * 38) * h; bolt = Math.min(C.out, bolt + boltRate * h); }
    if (still.matches) bolt = C.out;
  }
  else {
    const rim = Math.max(0, 3 * (1 - Math.min(Math.abs(t - 1), Math.abs(t - 2)) / 0.11)); boltRate = 0;
    bolt = resetting && !still.matches ? rim + (bolt - rim) * Math.exp(-dt / 0.09) : rim;
    if (resetting && Math.abs(bolt - rim) < 0.15 && flagZ < 0.6) resetting = 0;
  }
  const free = sent && bolt > 7;
  if (still.matches) { arm = free ? C.strike + 0.1 : C.cocked; flagZ = free ? C.rise : 0; }
  else {
    const n = 4, h = dt / n;
    for (let i = 0; i < n; i++) {
      if (free) { const rest = struck ? C.strike + 0.12 : C.strike - 0.5; armRate += ((rest - arm) * 260 - armRate * (struck ? 14 : 3)) * h; } else armRate += ((C.cocked - arm) * 160 - armRate * 26) * h;
      arm += armRate * h; if (arm < C.strike) { arm = C.strike; if (!struck) { struck = true; shake = 1.5; shakeAt = 0; } armRate = Math.abs(armRate) * 0.35; }
      const up = free ? C.rise : 0; flagRate += ((up - flagZ) * (free ? 60 : 130) - flagRate * (free ? 8.5 : 23)) * h; flagZ = Math.max(0, flagZ + flagRate * h);
    }
    shakeAt += dt; shake *= Math.exp(-dt / 0.55); if (shake < 0.02) shake = 0;
  }
  draw();
  const calm = !touring && !resetting && (sent || !down) && saidFor === 0 && t === (sent ? 3 : goal) && !shake && Math.abs(armRate) < 0.02 && Math.abs(flagRate) < 0.05 && (!sent || bolt === C.out);
  frame = visible && !calm ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const mine = () => { touring = false; run(); };
const press = () => { if (held) return; if (sent) resetting = 1;
  said = READY; saidFor = 0; want = null; held = true; count = 0; since = performance.now(); mine(); }; // every hold starts from zero
const release = () => { if (!held) return; held = false; mine(); };
const step = (n) => { n = Math.min(3, Math.max(0, n)); if (sent && n < 3) resetting = 1; held = false; saidFor = 0; said = READY; want = n; mine(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; if (!visible) held = false; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.style.userSelect = stage.style.webkitUserSelect = "none"; stage.style.cursor = "pointer";
stage.addEventListener("pointerdown", (e) => { if (e.button) return; try { stage.setPointerCapture(e.pointerId); } catch {} press(); });
for (const n of ["pointerup", "pointercancel", "lostpointercapture", "blur"]) stage.addEventListener(n, release);
stage.addEventListener("contextmenu", (e) => e.preventDefault());
stage.addEventListener("keydown", (e) => {
  if (e.key === " " || e.key === "Enter") { e.preventDefault(); if (!e.repeat) press(); return; }
  const now = want !== null ? want : sent && !touring ? 3 : 0;
  const n = { ArrowRight: now + 1, ArrowUp: now + 1, ArrowLeft: now - 1, ArrowDown: now - 1, Home: 0, End: 3 }[e.key];
  if (n === undefined) return; e.preventDefault(); step(n);
});
stage.addEventListener("keyup", (e) => { if (e.key === " " || e.key === "Enter") release(); });
draw();
`;

export default {
  fig: "Fig 1", title: "Hold-to-send station", hint: "Press and hold, or Space", readout: "ready · hold for 3 seconds",
  keys: [{ mark: "lit", label: "Plunger, pointer and flag: the patient's own act" }, { mark: "raised", label: "Notched wheel, bolt, bell: the 3-second rule" }, { mark: "flat", label: "Small front flag: the answer, never raised by the app" }],
  caption: "The plunger sinks at one fixed speed, because an oil damper holds it back. Let go early and a spring undoes everything: nothing is sent. At the third notch the bolt drops into the wheel, so the send cannot be half done. The hammer strikes and the big flag goes up: sent. The small flag in front stays down until a person answers, because sent is not the same as help.",
  stage: `role="slider" aria-label="Hold-to-send station: hold Space for three seconds, or press the arrow keys to move one second at a time" aria-valuemin="0" aria-valuemax="3" aria-valuenow="0" aria-valuetext="ready, hold for 3 seconds"`,
  svg, live,
};

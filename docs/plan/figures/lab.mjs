// The two-key carousel: tubes ride past a scanner and a gate. The gate has two shutters, one per check.
// A tube leaves for the report cabinet only when both are up. If one is down, it rides round again.
import * as k from "./kit/iso-kit.mjs";

const WIDTH = 640, HEIGHT = 440;
const PLATE = { x: -78, y: -76, w: 268, d: 180, r: 9 };
const N = 12, RT = 50;                                   // slots and the circle the tubes ride on
const DISC0 = 54, DISC = 58, RIM = 52.6;                 // turntable
const FENCE_IN = 55, FENCE_OUT = 61;                     // fixed guide ring round the turntable
const FOOT = 20, CAP = 70;                               // tube bottom, stopper top
const TOWER = 20, TOWER_TOP = 104;
const SCAN = 90, GATE = 0, HIDDEN = 225;                 // stations, degrees. HIDDEN is behind the column
const ARM_Z = 90, HOUSE = { x: 60, y: -13, w: 17, d: 26, r: 2.5 }, HOUSE_Z = 84, HOUSE_TOP = 106;
const SHUT = 61, LIFT = 14;                              // shutter underside when shut, and its travel
const RAIL_FROM = 59, RAIL_TO = 153, SLOPE = 0.145;
const railTop = (x) => DISC - Math.max(0, x - RAIL_FROM) * SLOPE;
const BOX = { x: 152, y: -15, w: 30, d: 30, r: 2.5 }, BOX_TOP = 58, INSIDE = 166;
const SHEET = { x: 156, y: -0.6, w: 21, d: 1.2, r: 0.3 }, SHEET_H = 31;
const DESK = { x: 88, y: 50, w: 62, d: 30, r: 5 }, DESK_TOP = 11, KEYS = [[105, 65], [133, 65]];

const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [0, 0, TOWER_TOP + 12]], WIDTH, HEIGHT, { pad: 20, azimuth: 45 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const rad = (a) => a * Math.PI / 180;
const polar = (a, r) => [Math.cos(rad(a)) * r, Math.sin(rad(a)) * r];
const depth = ([x, y]) => k.depthOf([x, y, 0], P);
const byDepth = (pts) => [...pts].sort((a, b) => depth(a) - depth(b));
const arc = (a0, a1, r0, r1, step = 7) => {
  const n = Math.max(2, Math.ceil((a1 - a0) / step)), out = [];
  for (let i = 0; i <= n; i++) out.push(polar(a0 + (a1 - a0) * i / n, r1));
  for (let i = n; i >= 0; i--) out.push(polar(a0 + (a1 - a0) * i / n, r0));
  return out;
};
// a bar with a sloping top: a profile in x and z, pushed along y. The kit only extrudes upward.
function bar(profile, y0, y1) {
  const { sinA, cosA, sinE, cosE } = k.cameraOf(P);
  const near = profile.map(([x, z]) => at([x, y1, z])), far = profile.map(([x, z]) => at([x, y0, z]));
  const shades = ["", "", "", k.pathOf(near, true)]; let top = "", crease = "";
  profile.forEach(([ax, az], i) => {
    const j = (i + 1) % profile.length, [bx, bz] = profile[j], len = Math.hypot(bx - ax, bz - az), nx = (bz - az) / len, nz = -(bx - ax) / len;
    if (nx * cosA * cosE + nz * sinE <= 1e-6) return;
    const face = k.pathOf([near[i], near[j], far[j], far[i]], true);
    if (nz > 0.5) top += face; else shades[Math.min(3, Math.max(0, Math.floor((1 - nx * sinA) * 2)))] += face;
    crease += k.pathOf([near[i], near[j]]);
  });
  const pts = [...near, ...far].sort((a, b) => a[0] - b[0] || a[1] - b[1]), half = (list) => { const h = []; for (const p of list) { while (h.length > 1 && (h.at(-1)[0] - h.at(-2)[0]) * (p[1] - h.at(-2)[1]) - (h.at(-1)[1] - h.at(-2)[1]) * (p[0] - h.at(-2)[0]) <= 0) h.pop(); h.push(p); } return h.slice(0, -1); };
  const fill = k.pathOf([...half(pts), ...half([...pts].reverse())], true);
  return { fill, outline: fill, crease, top, shades };
}

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 22))) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 22), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 22), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 12);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // floor ring under the turntable
  o.push(S(k.cylinder(0, 0, 66, 0, 1.4, P, 56), { tone: "lo", crease: "none" }), L(k.ring(0, 0, 62.5, 1.4, P, 56), { tone: "faint" }));
  // floor ducts: scanner to column, key desk to cabinet
  o.push(S(k.slabOf(slab(-2.4, 30, 4.8, 46, 1), 1.4, 1.4, P, 2), { tone: "lo", crease: "none" }));
  o.push(S(k.slabOf(slab(164, 10, 5, 56, 1), 0, 1.6, P, 2), { tone: "lo", crease: "none" }), S(k.slabOf(slab(146, 62, 23, 5, 1), 0, 1.6, P, 2), { tone: "lo", crease: "none" }));
  o.push(D([20, 32, 44, 56].map((y) => at([166.5, y, 1.6])), { size: 0.4 }));
  // travel rule for the chute, on the near edge
  const strip = slab(72, PLATE.y + PLATE.d - 16, 88, 7, 1);
  o.push(S(k.slabOf(strip, 0, 0.6, P, 3), { tone: "lo", crease: "none" }));
  const t = k.topTicks(strip.x + 4, strip.x + strip.w - 4, 4, 5, strip.y + 0.8, 0.6, [2, 3.6], P);
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }));
  // name plate
  const tag = slab(-54, 82, 42, 13, 2);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.6), 0.8, P), { tone: "faint" }));
  o.push(L([86, 88.6, 91.2].map((y, i) => k.lineOnTop([-48, y], [-48 + [26, 17, 22][i], y], 0.8, P)).join(""), { tone: "lo", free: true }), D([at([-51, 88.5, 0.8]), at([-15, 88.5, 0.8])], { size: 0.4 }));
  return o.join("");
}
const post = (a) => {
  const [x, y] = polar(a, 58);
  return S(k.cylinder(x, y, 3.8, 1.4, 1.6, P, 16), { tone: "mid" }) + S(k.cylinder(x, y, 1.7, 3, DISC0 - 3, P, 12), { tone: "mid", crease: "none", inner: L([18, 36].map((z) => k.sideArc(x, y, 1.7, z, P, 10)).join(""), { tone: "faint" }) });
};
function pedestal() {
  const o = [S(k.cylinder(0, 0, 31, 1.4, 4, P, 44, 0.8), { tone: "mid" })];
  o.push(D(Array.from({ length: 12 }, (_, i) => polar(i * 30 + 15, 28.6)).map(([x, y]) => at([x, y, 5.4])), { size: 0.45 }));
  o.push(S(k.cylinder(0, 0, 25, 5.4, 40, P, 40), { tone: "mid", inner: L([12, 40].map((z) => k.sideArc(0, 0, 25, z, P, 14)).join(""), { tone: "faint" }) + L([0, 1, 2, 3, 4].map((i) => k.sideArc(0, 0, 25, 20 + i * 3, P, 14)).join(""), { tone: "lo" }) }));
  o.push(S(k.cylinder(0, 0, 28, 45.4, 5, P, 44, 0.6), { tone: "mid", inner: L(k.knurl(0, 0, 28, 45.4, 50.4, 56, P), { tone: "faint" }) }), S(k.cylinder(0, 0, 18, 50.4, 3.6, P, 48), { tone: "mid" }));
  return o.join("");
}
const tint = (paths, opacity) => `<path d="${paths.fill}" style="fill:var(--anatomy-lit);stroke:none;opacity:${opacity}"/>`;
// one tube at the origin: the body hangs under the turntable, the stopper sits on top of it
function body(lit) {
  const glass = k.cylinder(0, 0, 4.2, FOOT + 1.6, DISC - FOOT - 1.6, P, 20), label = k.cylinder(0, 0, 4.4, 33, 15, P, 20), tone = lit ? "hi" : "mid";
  return S(k.cylinder(0, 0, 3.1, FOOT, 1.6, P, 16), { tone, crease: "none", lit })
    + S(glass, { tone, crease: "none", lit, inner: (lit ? tint(glass, 0.14) : "") + L(k.sideArc(0, 0, 4.2, 26, P, 12) + k.sideArc(0, 0, 4.2, 28.4, P, 12), { tone: "lo" }) })
    + S(label, { tone: lit ? "lit" : "lo", crease: "none", inner: L([-62, -44, -34, -14, 4, 14, 36, 50, 64].map((a) => { const [x, y] = polar(a + 45, 4.4); return k.rise([x, y], 34.4, 46.6, P); }).join(""), { tone: lit ? "lit" : "mid", free: true }) });
}
function cap(lit) {
  const tone = lit ? "hi" : "mid", stop = k.cylinder(0, 0, 5.2, DISC + 2, CAP - DISC - 2, P, 18, 0.5), collar = k.cylinder(0, 0, 6, DISC, 2, P, 18);
  return S(collar, { tone, lit }) + S(stop, { tone, lit, inner: (lit ? tint(stop, 0.5) : "") + L(k.knurl(0, 0, 5.2, DISC + 2, CAP - 2.4, 26, P, 0), { tone: lit ? "lit" : "lo" }) + L(k.sideArc(0, 0, 5.2, CAP - 2.4, P, 16), { tone: lit ? "lit" : "lo" }) })
    + L(k.ring(0, 0, 2.4, CAP, P, 16), { tone: lit ? "lit" : "lo" });
}
const fence = (a0, a1) => S(k.extrude(arc(a0, a1, FENCE_IN, FENCE_OUT), DISC0, 4, P, { convex: false }), { tone: "mid" }) + L(k.onTop(arc(a0, a1, 58, 58).slice(0, Math.max(2, Math.ceil((a1 - a0) / 7)) + 1), DISC, P), { tone: "faint" });
// the turntable: a star with one open notch per slot, rebuilt at each angle
const star = (a) => {
  const ring = [], half = Math.asin(5 / 52) * 180 / Math.PI;
  for (let i = 0; i < 12; i++) {
    const c = a + i * 30, [ux, uy] = polar(c, 1);
    for (let s = 0; s <= 3; s++) ring.push(polar(c - 30 + half + (30 - 2 * half) * s / 3, RIM));
    for (let s = 0; s <= 5; s++) { const t = Math.PI * (1 + s / 5); const along = -Math.abs(Math.sin(t)) * 5, across = Math.cos(t) * 5; ring.push([ux * (50 + along) - uy * across, uy * (50 + along) + ux * across]); }
  }
  return ring;
};
const starMarks = (a) => Array.from({ length: 12 }, (_, i) => { const c = a + i * 30 + 15; return k.lineOnTop(polar(c, 29), polar(c, 41), DISC, P); }).join("");
const disc = (a) => S(k.extrude(star(a), DISC0, DISC - DISC0, P, { convex: false }), { tone: "hi" });
function tower() {
  const o = [S(k.cylinder(0, 0, TOWER + 4, DISC, 3, P, 40, 0.6), { tone: "mid" })];
  o.push(D(Array.from({ length: 12 }, (_, i) => polar(i * 30, TOWER + 2)).map(([x, y]) => at([x, y, DISC + 3])), { size: 0.42 }));
  o.push(S(k.cylinder(0, 0, TOWER, DISC + 3, 38, P, 40), { tone: "mid", crease: "none", inner: L([66, 82].map((z) => k.sideArc(0, 0, TOWER, z, P, 14)).join(""), { tone: "faint" }) + L([86, 88.4, 90.8, 93.2].map((z) => k.sideArc(0, 0, TOWER, z, P, 14)).join(""), { tone: "lo" }) }));
  // turning-direction window on the near side
  const face = (a, z) => { const [x, y] = polar(a, TOWER); return at([x, y, z]); };
  const win = [[52, 69], [88, 69], [88, 79], [52, 79]], ring = [];
  win.forEach(([a, z], i) => { const [b, w] = win[(i + 1) % 4]; for (let s = 0; s < 6; s++) ring.push(face(a + (b - a) * s / 6, z + (w - z) * s / 6)); });
  o.push(L(k.pathOf(ring, true), { tone: "mid" }), L(k.pathOf([...Array(9)].map((_, i) => face(58 + i * 3, 74))) + k.pathOf([face(62, 76), face(58, 74), face(62, 72)]), { tone: "mid", free: true }));
  return o.join("");
}
const plunger = (tip) => k.solidSvg(k.slabOf({ x: 19.8, y: -1.7, w: tip - 22.8, d: 3.4, r: 0.4 }, 63.4, 3.2, P, 2), { tone: "mid" }) + k.solidSvg(k.slabOf({ x: tip - 3, y: -3.6, w: 3, d: 7.2, r: 1 }, 61.6, 6.8, P, 3), { tone: "mid" });
function crown() {
  const o = [S(k.cylinder(0, 0, TOWER + 2, 99, 5, P, 40, 0.8), { tone: "mid" }), L(k.ring(0, 0, 14, TOWER_TOP, P, 44), { tone: "lo" })];
  o.push(D(Array.from({ length: 8 }, (_, i) => polar(i * 45, 18)).map(([x, y]) => at([x, y, TOWER_TOP])), { size: 0.45 }));
  o.push(S(k.cylinder(0, 0, 9, TOWER_TOP, 6, P, 28, 0.6), { tone: "mid", inner: L(k.knurl(0, 0, 9, TOWER_TOP, TOWER_TOP + 6, 44, P), { tone: "lo" }) }), S(k.cylinder(0, 0, 3.2, TOWER_TOP + 6, 2.4, P, 20), { tone: "mid" }));
  return o.join("");
}
function scanner() {
  const o = [S(k.cylinder(0, 79, 9, 0, 2.4, P, 24, 0.4), { tone: "mid" }), D([at([-6, 79, 2.4]), at([6, 79, 2.4]), at([0, 85, 2.4])], { size: 0.45 })];
  o.push(S(k.cylinder(0, 79, 3.4, 2.4, 29, P, 18), { tone: "mid", crease: "none", inner: L([10, 20].map((z) => k.sideArc(0, 79, 3.4, z, P, 14)).join(""), { tone: "faint" }) }), S(k.cylinder(0, 79, 5.4, 26, 5, P, 22, 0.4), { tone: "mid", inner: L(k.knurl(0, 79, 5.4, 26, 31, 30, P), { tone: "lo" }) }));
  const head = slab(-7, 69, 14, 19, 2.6);
  o.push(S(k.slabOf(slab(-5, 66.4, 10, 4, 1), 34, 12, P, 3), { tone: "mid" }));
  o.push(S(k.slabOf(head, 31, 18, P, 4, 0.8), { tone: "hi", inner: L(k.sideSeam(head, 45, P, 4), { tone: "lo" }) + L([34.5, 36.7, 38.9, 41.1].map((z) => k.pathOf([at([-3.4, 88, z]), at([3.4, 88, z]), at([3.4, 88, z + 0.9]), at([-3.4, 88, z + 0.9])], true)).join(""), { tone: "lo" }) }));
  o.push(D(k.corners(head, 2.6).map(([x, y]) => at([x, y, 49])), { size: 0.4 }), S(k.cylinder(0, 80, 2.6, 49, 1.6, P, 20), { tone: "mid" }));
  return o.join("");
}
const beamFrom = [0, 66.4, 40], onLabel = (z) => [0, RT + 4.4, z];
const beamFan = k.pathOf([at(beamFrom), at(onLabel(47)), at(onLabel(34))], true);
const rail = (y) => S(bar([[RAIL_FROM, DISC - 3.2], [RAIL_FROM, DISC], [RAIL_TO, railTop(RAIL_TO)], [RAIL_TO, railTop(RAIL_TO) - 3.2]], y - 1.4, y + 1.4), { tone: "hi" });
const railPosts = (y) => [96, 136].map((x) => S(k.cylinder(x, y, 3.4, 0, 1.6, P, 20), { tone: "mid" }) + S(k.cylinder(x, y, 1.3, 1.6, railTop(x) - 4.6, P, 14), { tone: "mid", crease: "none" })).join("");
// shutters, built shut. The housing hides the part that is lifted into it.
function shutter(side) {
  const p = slab(65, side > 0 ? 0.5 : -9.5, 3, 9, 0.5);
  const x = 68, y0 = p.y + 1.6, y1 = p.y + 7.4, z0 = SHUT + 2, z1 = SHUT + 11;
  return S(k.slabOf(p, SHUT, 27, P, 2, 0.4), { tone: "hi", inner: L(k.pathOf([at([x, y0, z0]), at([x, y1, z0]), at([x, y1, z1]), at([x, y0, z1])], true), { tone: "lo" }) + D([at([x, (y0 + y1) / 2, z1 + 4])], { size: 0.5 }) });
}
function housing() {
  const o = [S(k.slabOf(slab(17, -6, 45, 12, 1), ARM_Z, 9, P, 3, 0.6), { tone: "mid", inner: L(k.segment([18, 6, ARM_Z + 4.5], [61, 6, ARM_Z + 4.5], P), { tone: "faint" }) })];
  o.push(D([26, 34, 42, 50].map((x) => at([x, 0, ARM_Z + 9])), { size: 0.45 }));
  o.push(S(k.slabOf(HOUSE, HOUSE_Z, HOUSE_TOP - HOUSE_Z, P, 4, 0.9), { tone: "mid", inner: L(k.sideSeam(HOUSE, HOUSE_Z + 4, P, 4) + k.sideSeam(HOUSE, HOUSE_TOP - 5, P, 4), { tone: "faint" }) }));
  o.push(L([91, 93.4, 95.8, 98.2].map((z) => k.pathOf([at([77, -8, z]), at([77, 8, z]), at([77, 8, z + 1]), at([77, -8, z + 1])], true)).join(""), { tone: "lo" }));
  o.push(D(k.corners(HOUSE, 2.8).map(([x, y]) => at([x, y, HOUSE_TOP])), { size: 0.45 }));
  for (const y of [-5, 5]) o.push(S(k.cylinder(68, y, 3.6, HOUSE_TOP, 1.6, P, 22), { tone: "mid" }));
  return o.join("");
}
// lift pins on top of the housing, drawn lifted and clipped at their bushing
const PIN0 = HOUSE_TOP + 1.6;
function pin(i) {
  const y = i ? -5 : 5, [cx, cy] = at([68, y, PIN0]), u = P.scale;
  const art = S(k.cylinder(68, y, 1.6, PIN0, LIFT, P, 16), { tone: "hi", crease: "none" }) + S(k.cylinder(68, y, 2.7, PIN0 + LIFT, 3, P, 20), { tone: "hi" });
  return `<clipPath id="lab-pin${i}"><path d="M${(cx - 9 * u).toFixed(1)} ${(cy - 60 * u).toFixed(1)}H${(cx + 9 * u).toFixed(1)}V${cy.toFixed(1)}A${(2 * u).toFixed(1)} ${(1 * u).toFixed(1)} 0 0 1 ${(cx - 9 * u).toFixed(1)} ${cy.toFixed(1)}Z"/></clipPath><g clip-path="url(#lab-pin${i})"><g data-pin="${i}" transform="${k.translateAlong(P, [0, 0, -LIFT])}">${art}</g></g>`;
}
function cabinet() {
  const o = [S(k.slabOf(slab(148, -19, 38, 38, 3), 0, 3, P, 4, 0.6), { tone: "mid" }), D(k.corners(slab(148, -19, 38, 38), 2.4).map(([x, y]) => at([x, y, 3])), { size: 0.45 })];
  const y = 15, quad = (x0, x1, z0, z1) => k.pathOf([at([x0, y, z0]), at([x1, y, z0]), at([x1, y, z1]), at([x0, y, z1])], true);
  const inner = L(k.sideSeam(BOX, 52, P, 4), { tone: "faint" }) + L(quad(156, 178, 8, 35), { tone: "lo" }) + L(quad(156, 178, 39, 48.5), { tone: "mid" })
    + L([11, 13.4, 15.8].map((z) => { const v = (a) => at([182, a, z]), w = (a) => at([182, a, z + 1]); return k.pathOf([v(-9), v(9), w(9), w(-9)], true); }).join(""), { tone: "lo" });
  o.push(S(k.slabOf(BOX, 3, BOX_TOP - 3, P, 4, 0.9), { tone: "mid", inner }));
  o.push(k.faceTextSvg(k.sideMatrix([167, 15], 41.6, P, "left"), "REPORT", { size: 4.7, tone: "mid", anchor: "middle" }));
  o.push(D([at([157.6, 15, 11]), at([157.6, 15, 32]), at([157.4, 15, 43.7]), at([176.6, 15, 43.7])], { size: 0.45 }));
  o.push(S(k.slabOf(slab(172, 15, 2.4, 2.6, 0.6), 17, 9, P, 2), { tone: "mid" }));
  o.push(S(k.slabOf(slab(153.6, -3.4, 26, 6.8, 1.4), BOX_TOP, 1.6, P, 3), { tone: "mid" }));
  const slot = k.planOutline(slab(155.2, -1.5, 22.8, 3, 0.8), BOX_TOP + 1.6, P, 3);
  o.push(`<path d="${slot}" style="fill:var(--anatomy-shade-0);stroke:none"/>`, L(slot, { tone: "mid" }));
  return o.join("");
}
const SLOT_Z = BOX_TOP + 1.6;
function sheet() {
  const y = SHEET.y + SHEET.d, z = SLOT_Z, h = SHEET_H, x0 = SHEET.x + 2.6;
  const row = (dz, a, b) => k.segment([x0 + a, y, z + dz], [x0 + b, y, z + dz], P);
  const tick = (x) => k.pathOf([at([x, y, z + 6.4]), at([x + 1.4, y, z + 4.6]), at([x + 4.4, y, z + 8.6])]);
  const art = S(k.slabOf(SHEET, z - 4, h + 4, P, 1), { tone: "hi", lit: true, crease: "none", inner: `<path d="${k.pathOf([at([SHEET.x, y, z - 4]), at([SHEET.x + SHEET.w, y, z - 4]), at([SHEET.x + SHEET.w, y, z + h]), at([SHEET.x, y, z + h])], true)}" style="fill:var(--anatomy-lit-top);stroke:none"/>` }) + L(row(h - 4, 0, 9), { tone: "hi", free: true }) + L([h - 8, h - 11.4, h - 14.8, h - 18.2].map((dz, i) => row(dz, 0, [15.6, 12, 15.6, 10][i])).join(""), { tone: "mid", free: true }) + L(tick(x0) + tick(x0 + 8.4), { tone: "lit", free: true });
  const a = at([150, y, SLOT_Z]), b = at([184, y, SLOT_Z]), up = 70 * P.scale;
  return `<clipPath id="lab-slot"><path d="M${a[0].toFixed(1)} ${(a[1] - up).toFixed(1)}L${a[0].toFixed(1)} ${a[1].toFixed(1)}L${b[0].toFixed(1)} ${b[1].toFixed(1)}L${b[0].toFixed(1)} ${(b[1] - up).toFixed(1)}Z"/></clipPath><g clip-path="url(#lab-slot)"><g data-part="sheet" transform="${k.translateAlong(P, [0, 0, -SHEET_H - 1])}">${art}</g></g>`;
}
// the label printer: a barcode is stuck on at collection, before the tube comes here
function printer() {
  const b = slab(30, 60, 34, 22, 3), o = [];
  o.push(S(k.slabOf(b, 0, 12, P, 5, 0.8), { tone: "mid", inner: L(k.sideSeam(b, 8, P, 5), { tone: "faint" }) }));
  const lid = slab(33, 63, 18, 16, 2.4);
  o.push(S(k.slabOf(lid, 12, 4.6, P, 4, 0.8), { tone: "mid", inner: L(k.sideSeam(lid, 14, P, 4), { tone: "faint" }) }), L(k.planOutline(k.insetPlan(lid, 3.4), 16.6, P, 3), { tone: "lo" }));
  o.push(S(k.cylinder(57, 66, 2.6, 12, 1.4, P, 20), { tone: "mid" }), S(k.cylinder(57, 74, 2.6, 12, 1.4, P, 20), { tone: "mid" }));
  const slip = slab(35, 81.6, 24, 13, 0.4), lip = slab(33, 80, 28, 4.4, 1);
  o.push(S(k.slabOf(slip, 0, 0.7, P, 1), { tone: "hi", crease: "none" }));
  o.push(L([38, 39.4, 41.8, 43, 45.6, 46.8, 48, 50.6, 52, 54.4, 55.8].map((x) => k.lineOnTop([x, 86.6], [x, 91.6], 0.7, P)).join(""), { tone: "hi", free: true }));
  o.push(S(k.slabOf(lip, 0, 4.6, P, 3, 0.4), { tone: "mid" }));
  return o.join("");
}
// two key switches: one for the technician, one for the pathologist
const keyBow = (i, a) => { const [cx, cy] = KEYS[i], [ux, uy] = polar(a, 1), q = (l, w) => [cx + ux * l - uy * w, cy + uy * l + ux * w]; return k.solidSvg(k.extrude([q(-6, -1.2), q(6, -1.2), q(6, 1.2), q(-6, 1.2)], DESK_TOP + 6, 6, P), { tone: "hi" }); };
function desk() {
  const o = [S(k.slabOf(slab(DESK.x - 3, DESK.y - 3, DESK.w + 6, DESK.d + 6, 6), 0, 2.4, P, 5), { tone: "mid" }), S(k.slabOf(DESK, 2.4, DESK_TOP - 2.4, P, 6, 0.9), { tone: "mid", inner: L(k.sideSeam(DESK, 5.4, P, 6), { tone: "faint" }) })];
  o.push(L(k.planOutline(k.insetPlan(DESK, 3), DESK_TOP, P, 6), { tone: "faint" }), L(k.lineOnTop([119, DESK.y + 3], [119, DESK.y + DESK.d - 3], DESK_TOP, P), { tone: "lo" }), D(k.corners(DESK, 5.2).map(([x, y]) => at([x, y, DESK_TOP])), { size: 0.45 }));
  KEYS.forEach(([x, y]) => {
    const t = k.radialTicks(x, y, 11.6, 24, 6, DESK_TOP, [1.4, 2.6], P);
    o.push(L(k.ring(x, y, 11.6, DESK_TOP, P, 40), { tone: "lo" }), L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }));
    o.push(S(k.cylinder(x, y, 8, DESK_TOP, 4.4, P, 28, 0.5), { tone: "mid", inner: L(k.knurl(x, y, 8, DESK_TOP, DESK_TOP + 4.4, 40, P), { tone: "lo" }) }), S(k.cylinder(x, y, 4.4, DESK_TOP + 4.4, 1.6, P, 26), { tone: "mid" }));
  });
  return o.join("");
}

const A0 = SCAN, slots = Array.from({ length: N }, (_, i) => ({ i, p: polar(A0 + i * 30, RT) })).sort((a, b) => depth(a.p) - depth(b.p));
// eleven plain tubes share one drawing; the lit one is drawn in full
const place = (kind) => ({ i, p }) => `<g data-${kind}="${i}" transform="${k.translateAlong(P, [p[0], p[1], 0])}">${i ? `<use href="#lab-${kind}"/>` : kind === "body" ? body(true) : cap(true)}</g>`;
const defs = `<defs><g id="lab-body">${body(false)}</g><g id="lab-cap">${cap(false)}</g></defs>`;
const back = slots.filter((s) => depth(s.p) < 0), front = slots.filter((s) => depth(s.p) >= 0);
const G = (name, inner = "") => `<g data-part="${name}">${inner}</g>`;
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A sample carousel. Twelve stoppered tubes hang in a turntable. A barcode scanner reads each tube, then the turntable carries it to a gate with two shutters. A desk in front has two keys, one for the technician and one for the pathologist. Each key lifts one shutter. Only with both shutters up can the tube slide down the rails into the report cabinet, and a printed report rises from its slot. With one shutter down the tube rides round again.",
  body: [
    defs, base(), post(225), post(165), post(285), G("bodies-back", back.map(place("body")).join("")), pedestal(),
    G("bodies-front", front.map(place("body")).join("")), post(105), post(345), post(45),
    fence(135, 315), G("disc", disc(A0)), L(k.ring(0, 0, 29, DISC, P, 56) + k.ring(0, 0, 41, DISC, P, 64), { tone: "faint" }), `<path data-part="marks" class="iso-line" data-tone="lo" d="${starMarks(A0)}"/>`, fence(315, 352), fence(8, 135),
    G("caps-back", back.map(place("cap")).join("")), tower(), G("plunger", plunger(43)), crown(), G("caps-front", front.map(place("cap")).join("")),
    `<g data-part="beam"><path d="${beamFan}" style="fill:var(--anatomy-lit);stroke:none;opacity:.12"/>${L(k.pathOf([at(onLabel(47)), at(beamFrom), at(onLabel(34))]), { tone: "lit" })}<path data-part="ray" class="iso-line" data-tone="lit" d="${k.pathOf([at(beamFrom), at(onLabel(40))])}"/></g>`, scanner(),
    railPosts(-6), rail(-6), G("out-body"), railPosts(6), rail(6), G("out-cap"),
    `<g data-shut="1">${shutter(-1)}</g>`, `<g data-shut="0">${shutter(1)}</g>`, G("past-cap"), housing(), pin(1), pin(0), cabinet(), sheet(),
    printer(), desk(), G("key0", keyBow(0, 0)), G("key1", keyBow(1, 0)),
  ],
});

const live = `
const P = ${JSON.stringify(P)}, k = { extrude, slabOf, solidSvg, lineOnTop };
const RT = ${RT}, RIM = ${RIM}, DISC0 = ${DISC0}, DISC = ${DISC}, LIFT = ${LIFT}, RAIL_FROM = ${RAIL_FROM}, SLOPE = ${SLOPE}, INSIDE = ${INSIDE}, DESK_TOP = ${DESK_TOP}, SHEET_H = ${SHEET_H}, KEYS = ${JSON.stringify(KEYS)};
const SCAN = ${SCAN}, GATE = ${GATE}, HIDDEN = ${HIDDEN};
const S = solidSvg, rad = ${rad.toString()}, polar = ${polar.toString()}, railTop = ${railTop.toString()};
const star = ${star.toString()}, starMarks = ${starMarks.toString()}, disc = ${disc.toString()}, plunger = ${plunger.toString()}, keyBow = ${keyBow.toString()};
const part = (n) => svg.querySelector('[data-part="' + n + '"]');
const all = (n) => Array.from({ length: 12 }, (_, i) => svg.querySelector('[data-' + n + '="' + i + '"]'));
for (const u of svg.querySelectorAll("use")) u.replaceWith(...svg.querySelector(u.getAttribute("href")).cloneNode(true).childNodes);
const bodies = all("body"), caps = all("cap"), shuts = [0, 1].map((i) => svg.querySelector('[data-shut="' + i + '"]')), pins = [0, 1].map((i) => svg.querySelector('[data-pin="' + i + '"]'));
const homes = { bb: part("bodies-back"), bf: part("bodies-front"), cb: part("caps-back"), cf: part("caps-front"), ob: part("out-body"), oc: part("out-cap"), pc: part("past-cap") };
const discEl = part("disc"), marks = part("marks"), beam = part("beam"), ray = part("ray"), push = part("plunger"), sheetEl = part("sheet"), keyEls = [part("key0"), part("key1")];
const still = matchMedia("(prefers-reduced-motion: reduce)");
let stop = 0, angle = SCAN, spin = 0, full = true, x = RT, rate = 0, lift = [0, 0], turn = [0, 0], paper = 0, tip = 43;
let frame = 0, last = 0, clock = 0, dwell = 0, touring = !still.matches, visible = false, idle = 0, order = "", shown = {};
const mod = (a) => ((a % 360) + 360) % 360;
const near = (a, b) => { const d = mod(a - b); return Math.min(d, 360 - d); };
const ease = (a, b, dt, t) => still.matches ? b : (Math.abs(b - a) < 0.004 ? b : a + (b - a) * (1 - Math.exp(-dt / t)));
const at = (st) => full && x === RT && near(angle, st) < 1;
function say() {
  if (stop === 0) return at(SCAN) ? "scanned · barcode matches the order" : "next sample · on its way to the scanner";
  if (stop === 1) return at(GATE) ? "technician checked · 1 shutter still down" : "technician checked · on its way to the gate";
  if (stop === 2) return "1 of 2 checks · rides round again";
  if (stop === 3) return at(GATE) ? "pathologist verified · both shutters up" : "2 of 2 checks · on its way to the gate";
  return full ? "2 of 2 checks · on its way out" : "released · report in the record";
}
const set = (key, value, write) => { if (shown[key] !== value) { shown[key] = value; write(value); } };
function draw() {
  set("disc", mod(angle).toFixed(2), () => { discEl.innerHTML = disc(angle); marks.setAttribute("d", starMarks(angle)); });
  const spots = bodies.map((_, i) => { let [px, py] = polar(angle + i * 30, RT), z = 0; if (i === 0 && x > RT) { px = x; py = 0; z = railTop(x) - DISC; } return { i, px, py, z, depth: px + py }; }).sort((a, b) => a.depth - b.depth);
  const where = (s, body) => { if (s.i === 0 && x > RT) return body ? (x >= 60 ? "ob" : "bf") : x >= 72 ? "pc" : "oc"; return (body ? "b" : "c") + (s.depth < 0 ? "b" : "f"); };
  const now = spots.map((s) => s.i + where(s, true) + where(s, false)).join();
  if (now !== order) { order = now; for (const s of spots) { homes[where(s, true)].append(bodies[s.i]); homes[where(s, false)].append(caps[s.i]); } }
  for (const s of spots) { const t = translateAlong(P, [s.px, s.py, s.z]); bodies[s.i].setAttribute("transform", t); caps[s.i].setAttribute("transform", t); }
  bodies[0].style.display = caps[0].style.display = full ? "" : "none";
  set("tip", tip.toFixed(1), () => { push.innerHTML = plunger(tip); });
  lift.forEach((v, i) => { shuts[i].setAttribute("transform", translateAlong(P, [0, 0, v * LIFT])); pins[i].setAttribute("transform", translateAlong(P, [0, 0, (v - 1) * LIFT])); });
  turn.forEach((v, i) => set("key" + i, v.toFixed(2), () => { keyEls[i].innerHTML = keyBow(i, v * 90); }));
  sheetEl.setAttribute("transform", translateAlong(P, [0, 0, (paper - 1) * (SHEET_H + 1)]));
  const lit = at(SCAN);
  beam.style.display = lit ? "" : "none";
  if (lit) ray.setAttribute("d", pathOf([iso([0, 66.4, 40], P), iso([0, 54.4, 40.5 + 6.5 * Math.sin(clock * 5)], P)]));
  const text = say();
  if (readout.textContent !== text) { readout.textContent = text; stage.setAttribute("aria-valuetext", text); }
  stage.setAttribute("aria-valuenow", stop);
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 24) : 1 / 60; last = now; clock += dt;
  const keys = [stop >= 1, stop >= 3];
  turn = turn.map((v, i) => ease(v, keys[i] ? 1 : 0, dt, 0.16));
  // turntable: always forward. An empty slot is filled again behind the column
  const goal = stop === 0 ? SCAN : GATE;
  if (still.matches) { full = stop !== 4; x = RT; angle = stop === 2 ? 40 : goal; spin = 0; }
  else if (x === RT) {
    let left = full ? mod(angle - goal) : mod(angle - HIDDEN) + mod(HIDDEN - goal);
    if (full && left > 345) left -= 360;
    if (stop === 4 && !full) left = 0;
    const want = stop === 2 && full ? 62 : Math.max(-60, Math.min(150, left * 3));
    spin += (want - spin) * (1 - Math.exp(-dt / 0.13));
    const before = mod(angle - HIDDEN);
    angle -= spin * dt;
    if (!full && mod(angle - HIDDEN) > before) full = true;
    if (stop !== 2 && full && Math.abs(left) < 0.12 && Math.abs(spin) < 1.5) { angle = goal; spin = 0; }
    if (stop === 4 && !full) { angle = GATE; spin = 0; }
  }
  // shutters: a turned key works only while its own tube stands at the gate
  const here = near(angle, GATE) < 1.2 && full && x < 84;
  lift = lift.map((v, i) => ease(v, here && keys[i] && stop !== 2 || (x > RT && x < 84) ? 1 : 0, dt, 0.13));
  if (stop === 4 && here && x === RT && Math.min(...lift) > 0.96 && !still.matches) { x += 0.01; rate = 10; }
  if (x > RT) { rate = Math.min(80, rate + 85 * dt); x += rate * dt; if (x >= INSIDE) { x = RT; rate = 0; full = false; } }
  tip = ease(tip, x > RT && x < 90 ? 53 : 43, dt, 0.12);
  if (tip > 43 && x > RT) tip = Math.min(tip, x - 6.2);
  paper = ease(paper, stop === 4 && !full ? 1 : 0, dt, 0.3);
  const ready = stop === 0 ? at(SCAN) : stop === 2 ? true : stop === 4 ? paper > 0.97 : at(GATE) && lift[stop === 1 ? 0 : 1] > 0.96;
  if (touring) { dwell = ready ? dwell + dt : 0; if (dwell > [1.9, 1.7, 2.6, 0.9, 2.6][stop]) { stop = (stop + 1) % 5; dwell = 0; } }
  draw();
  const rest = !touring && stop !== 2 && ready && x === RT && spin === 0 && (stop !== 0 || still.matches) && turn.every((v, i) => v === (keys[i] ? 1 : 0)) && (paper === 0 || paper === 1);
  frame = visible && !rest && !still.matches ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const go = (n) => { n = Math.min(4, Math.max(0, n)); if (n !== stop) dwell = 0; stop = n; touring = false; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; run(); }, 4200); run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); const n = Math.min(4, Math.max(0, Math.floor(((e.clientX - b.left) / b.width - 0.1) / 0.8 * 5))); if (n !== stop || touring) go(n); });
stage.addEventListener("keydown", (e) => { const n = { ArrowRight: stop + 1, ArrowUp: stop + 1, ArrowLeft: stop - 1, ArrowDown: stop - 1, Home: 0, End: 4 }[e.key]; if (n === undefined) return; e.preventDefault(); go(n); });
draw();
`;

export default {
  fig: "Fig 1", title: "Two-key carousel", hint: "Hover or arrow keys: turn the keys", readout: "scanned · barcode matches the order",
  keys: [{ mark: "lit", label: "The sample you follow, then its report" }, { mark: "raised", label: "Two keys and two shutters: technician, pathologist" }, { mark: "flat", label: "Rails: the only way to the report cabinet" }],
  caption: "Every tube is scanned before it moves on. At the gate each check lifts one shutter. With one shutter down the tube stays in the rack and rides round again. With both up it leaves, and only then does a report come out, so an unchecked result cannot reach a patient.",
  stage: `role="slider" aria-label="Sample carousel: arrow keys move one sample through scan, technician check, waiting, pathologist check and release" aria-valuemin="0" aria-valuemax="4" aria-valuenow="0" aria-valuetext="scanned, barcode matches the order"`,
  svg, live,
};

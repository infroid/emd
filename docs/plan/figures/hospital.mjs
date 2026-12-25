// The ward track: one hospital bed rolls between four docks. A gate before the last dock opens only when three tokens are down.
import * as k from "./kit/iso-kit.mjs";

const WIDTH = 640, HEIGHT = 440;
const PLATE = { x: -154, y: -82, w: 312, d: 164, r: 8 };
const DOCKS = [-112, -40, 32, 122];                 // emergency, theatre, ward, discharge
const GATE = 77, RAILS = [-32, 32], LOW = 32;
const POSE = [{ z: 34, tilt: 32 }, { z: 41, tilt: 0 }, { z: 34, tilt: 46 }, { z: 32, tilt: 16 }];
const TOKENS = [89, 95.5, 102];
const P = k.fitProjection([...k.boxCorners(PLATE, -15, 0), [-40, -66, 118], [GATE, -66, 142]], WIDTH, HEIGHT, { pad: 14, azimuth: 52 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const box = (x, y, w, d, z, h, s = {}, r = 1.5) => S(k.slabOf(slab(x, y, w, d, r), z, h, P, r > 0.6 ? 3 : r ? 2 : 1, s.bevel ?? 0), { tone: "mid", ...s });
const cyl = (x, y, r, z, h, s = {}, n = 24) => S(k.cylinder(x, y, r, z, h, P, Math.round(n * (r < 9 ? 0.72 : 0.8))), { tone: "mid", ...s });
const { iso, pathOf, cylinder, solidSvg, lineSvg, translateAlong } = k;
// A repeated part is written once and cloned by the page at the other places
const many = (svg, places, extra = "") => `<g data-many="${places.map((p) => k.translateAlong(P, [p[0], p[1] ?? 0, 0]).match(/-?[\d.]+/g).join(" ")).join(";")}" transform="${k.translateAlong(P, [places[0][0], places[0][1] ?? 0, 0])}"${extra}>${svg}</g>`;

// ---- shared with the page (plain functions, copied into the live script) ----
// A solid with any profile in the y-z plane, pushed along x (axis "x"), or in the x-z plane, pushed along y (axis "y").
const prism = (poly, a0, a1, P, axis = "x", smooth = false) => {
  const RAD = Math.PI / 180, A = P.azimuth * RAD, E = P.elevation * RAD;
  const V = axis === "x" ? [Math.sin(A) * Math.cos(E), Math.sin(E)] : [Math.cos(A) * Math.cos(E), Math.sin(E)];
  let area = 0;
  poly.forEach(([a, b], i) => { const [c, d] = poly[(i + 1) % poly.length]; area += a * d - c * b; });
  const ring = area < 0 ? [...poly].reverse() : poly, n = ring.length;
  const put = (s, [a, b]) => iso(axis === "x" ? [s, a, b] : [a, s, b], P);
  const near = ring.map((p) => put(a1, p)), far = ring.map((p) => put(a0, p));
  const norm = ring.map(([a, b], i) => { const [c, d] = ring[(i + 1) % n], l = Math.hypot(c - a, d - b) || 1; return [(d - b) / l, (a - c) / l]; });
  const face = norm.map(([p, q]) => p * V[0] + q * V[1] > 1e-6);
  const shades = ["", "", "", ""]; let top = "", outline = "", crease = "", fill = pathOf(near, true);
  shades[axis === "x" ? 0 : 2] += pathOf(near, true);
  for (let i = 0; i < n; i++) {
    const j = (i + 1) % n, before = (i + n - 1) % n;
    if (face[i]) {
      const quad = pathOf([near[i], far[i], far[j], near[j]], true);
      fill += quad;
      if (norm[i][1] > 0.6) top += quad; else shades[norm[i][1] > 0.25 ? 3 : axis === "x" ? 2 : 1] += quad;
      outline += pathOf([far[i], far[j]]); crease += pathOf([near[i], near[j]]);
    } else outline += pathOf([near[i], near[j]]);
    if (face[i] !== face[before]) outline += pathOf([near[i], far[i]]);
    else if (face[i] && !smooth && norm[i][0] * norm[before][0] + norm[i][1] * norm[before][1] < 0.8) crease += pathOf([near[i], far[i]]);
  }
  return { fill, shades, top: top || "M0 0", outline, crease };
};
// round the corners of a profile
const soft = (pts, r, steps = 4) => pts.flatMap((p, i) => {
  const a = pts[(i + pts.length - 1) % pts.length], b = pts[(i + 1) % pts.length], R = Array.isArray(r) ? r[i] : r;
  if (!R) return [p];
  const la = Math.hypot(a[0] - p[0], a[1] - p[1]), lb = Math.hypot(b[0] - p[0], b[1] - p[1]);
  const s = [p[0] + (a[0] - p[0]) * R / la, p[1] + (a[1] - p[1]) * R / la], e = [p[0] + (b[0] - p[0]) * R / lb, p[1] + (b[1] - p[1]) * R / lb];
  return Array.from({ length: steps + 1 }, (_, t) => { const u = t / steps, v = 1 - u; return [v * v * s[0] + 2 * u * v * p[0] + u * u * e[0], v * v * s[1] + 2 * u * v * p[1] + u * u * e[1]]; });
});
// Everything on the tilting half of the bed, in bed coordinates (deck top at z = 0, hinge at y = -4)
const HINGE = -4, LONG = 35;
const lean = (deg) => { const t = deg * Math.PI / 180, c = Math.cos(t), s = Math.sin(t); return (along, up) => [HINGE - along * c + up * s, 10 + along * s + up * c]; };
const far = (deg) => {                                // far side rail, head half
  const q = lean(deg), bar = (a, b, u, h) => solidSvg(prism(soft([q(a, u), q(a, u + h), q(b, u + h), q(b, u)], 0.9, 2), -23, -21.4, P), { tone: "mid", crease: "none" });
  return bar(5, 7, -6, 14) + bar(16, 18, -6, 14) + bar(27, 29, -6, 14) + bar(3, 31, 8, 2.6);
};
const bedTop = (deg) => {                             // back panel, mattress, sheet, pillow
  const q = lean(deg), m = 8 * Math.tan(deg * Math.PI / 360), k2 = 10.4 * Math.tan(deg * Math.PI / 360);
  const panel = solidSvg(prism([[HINGE, 10 - 8], [HINGE - m, 2], q(LONG - 1, -8), q(LONG - 1, -10.4), [HINGE - k2, -0.4], [40, -0.4], [40, 2]], -18.6, 18.6, P), { tone: "mid", crease: "none" });
  const body = [[41, 2], [41, 10], [HINGE, 10], q(LONG, 0), q(LONG, -8), [HINGE - m, 2]];
  const mattress = solidSvg(prism(soft(body, [1.8, 2.6, 0, 2.6, 1.8, 0]), -18, 18, P), { tone: "hi", lit: true, crease: "lo", inner: lineSvg(pathOf([[18, 41, 6], [18, HINGE - m / 2, 6], [18, ...q(LONG, -4)]].map((p) => iso(p, P))), { tone: "faint" }) });
  const pil = (x0, x1, a, b, h) => prism(soft([q(a, 0.1), q(a, h), q(b, h), q(b, 0.1)], [0.6, 2, 2, 0.6]), x0, x1, P);
  const pillow = solidSvg(pil(-12.5, 12.5, 19, 32.5, 4.6), { tone: "hi", crease: "lo", inner: lineSvg(pathOf([[12.5, ...q(19, 2.3)], [12.5, ...q(32.5, 2.3)]].map((p) => iso(p, P))), { tone: "faint" }) });
  return panel + mattress + pillow;
};
const nearRail = (deg) => {                           // near side rail, head half
  const q = lean(deg), bar = (a, b, u, h, s = {}) => solidSvg(prism(soft([q(a, u), q(a, u + h), q(b, u + h), q(b, u)], 0.9, 2), 21, 22.8, P), { tone: "hi", crease: "none", ...s });
  return bar(4, 30, -1.4, 2.2) + bar(5, 7, -8, 16.4) + bar(16, 18, -8, 16.4) + bar(27, 29, -8, 16.4) + bar(3, 31, 8, 2.6);
};
const spokes = (y, x, turn) => [0, 1, 2, 3].map((i) => { const a = turn + i * Math.PI / 2; return pathOf([iso([x + Math.cos(a) * 1.4, y, 6.2 + Math.sin(a) * 1.4], P), iso([x + Math.cos(a) * 3.7, y, 6.2 + Math.sin(a) * 3.7], P)]); }).join("");
const lifts = (z) => [-18, 18].map((y) => solidSvg(cylinder(0, y, 4.1, 28, z - 28 - 6, P, 24), { tone: "hi", crease: "none" })).join("");
const ARM = [-66, 34], REACH = 131;
const arm = (deg) => {                                // the gate arm, hinged at the back, with its counterweight
  const t = deg * Math.PI / 180, c = Math.cos(t), s = Math.sin(t), q = (a, u) => [ARM[0] + a * c - u * s, ARM[1] + a * s + u * c];
  const part = (a, b, h, x, st) => solidSvg(prism([q(a, -h), q(b, -h), q(b, h), q(a, h)], 77 - x, 77 + x, P), st);
  const stripes = [22, 42, 62, 82, 102].map((a) => pathOf([[78.6, ...q(a, -2)], [78.6, ...q(a, 2)], [75.4, ...q(a, 2)]].map((p) => iso(p, P)))).join("");
  return part(-15, -5, 5.4, 5, { tone: "mid" }) + part(-6, REACH, 2, 1.6, { tone: "hi", crease: "lo" }) + lineSvg(stripes, { tone: "mid" });
};

// ---- static art ----
const onY = (y, pts, closed = false) => pathOf(pts.map(([x, z]) => at([x, y, z])), closed);
const onX = (x, pts, closed = false) => pathOf(pts.map(([y, z]) => at([x, y, z])), closed);
const roundRect = (x, z, w, h, r) => soft([[x, z], [x + w, z], [x + w, z + h], [x, z + h]], r, 4);
const disc = (cx, cz, r, n = 28) => Array.from({ length: n }, (_, i) => [cx + Math.cos(i / n * 6.2832) * r, cz + Math.sin(i / n * 6.2832) * r]);

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -15, 10, P)}"/>`];
  const feet = [...k.corners(PLATE, 22), [2, PLATE.y + 22], [2, PLATE.y + PLATE.d - 22]].sort((a, b) => k.depthOf([...a, 0], P) - k.depthOf([...b, 0], P));
  o.push(many(cyl(0, 0, 7, -15, 1.6, { tone: "lo" }, 24) + cyl(0, 0, 5.4, -13.4, 3.4, {}, 24), feet));
  o.push(S(k.slabOf(PLATE, -10, 10, P, 8, 1.4), { tone: "mid", inner: L(k.sideSeam(PLATE, -7, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 10.5);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // floor mats: one per dock, with anti-slip dots
  const mat = slab(-26, -25, 52, 50, 3);
  o.push(many(S(k.slabOf(mat, 0, 0.7, P, 4), { tone: "lo" }) + L(k.planOutline(k.insetPlan(mat, 2.4), 0.7, P, 4), { tone: "faint" }) + D(k.dotGrid(-18, -17, 7, 6, 6, 0.7, P), { size: 0.4, tone: "lo" }), DOCKS.map((x) => [x])));
  // position rule on the near edge, a long mark at each dock
  const strip = slab(-140, PLATE.y + PLATE.d - 12.5, 196, 6, 1);
  o.push(S(k.slabOf(strip, 0, 0.6, P, 3), { tone: "lo", crease: "none" }));
  const t = k.topTicks(strip.x + 4, strip.x + strip.w - 4, 4, 5, strip.y + 0.7, 0.6, [1.8, 3.2], P);
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }));
  // name plate on the front edge of the base
  o.push(L(pathOf(soft([[104, -8], [138, -8], [138, -2.2], [104, -2.2]], 1).map(([x, z]) => at([x, PLATE.y + PLATE.d, z])), true), { tone: "lo" }));
  o.push(k.faceTextSvg(k.sideMatrix([121, PLATE.y + PLATE.d], -7, P, "left"), "WARD 3", { size: 4.6, tone: "mid", anchor: "middle" }));
  return o.join("");
}
// one lip of a floor channel
const lip = (y) => box(-148, y, 300, 2, 0, 3.4, { tone: "mid", crease: "lo" }, 0);
const chock = (x, y) => box(x, y - 5.5, 4, 11, 0, 6.4, { tone: "mid", bevel: 0.5 }, 1);

// The wall behind the beds: two posts per bay, a service beam with sockets, and a sliding flag per dock
const BEAM = { y: -78, d: 9, z: 40, h: 13 };
function wall() {
  const o = [];
  o.push(many(box(-4.5, -80, 13, 13, 0, 2.4, { bevel: 0.4 }, 1.5) + box(-1, -76.5, 6, 6, 2.4, BEAM.z - 2.4, { crease: "none" }, 1), [-146, -76, -4, 62].map((x) => [x])));
  const plan = slab(-150, BEAM.y, 219, BEAM.d, 2), front = BEAM.y + BEAM.d;
  o.push(S(k.slabOf(plan, BEAM.z, BEAM.h, P, 4, 0.8), { tone: "mid", inner: L(k.sideSeam(plan, BEAM.z + 3, P, 4), { tone: "faint" }) }));
  {
    const x = 0, one = [];
    // oxygen and suction ports, socket pair, call button
    one.push(L([x - 17, x - 9].map((c) => onY(front, disc(c, 48, 2.6), true) + onY(front, disc(c, 48, 1.2, 14), true)).join(""), { tone: "mid" }));
    one.push(L(onY(front, roundRect(x + 2, 45.4, 10, 5.2, 1), true), { tone: "mid" }), D([[x + 4.6, 48], [x + 9.4, 48]].map(([a, b]) => at([a, front, b])), { size: 0.7 }));
    one.push(L(onY(front, roundRect(x + 15.5, 45.4, 4.6, 5.2, 1), true), { tone: "lo" }));
    o.push(many(one.join(""), DOCKS.slice(0, 3).map((d) => [d])));
  }
  return o.join("");
}
const FLAG_X = 16;                                     // the flag stands beside the bed head, clear of the lamp mast
const flagFoot = (xs) => many(cyl(0, -73.5, 3.6, 53, 5, {}, 20), xs.map((x) => [x + FLAG_X]));
const flag = `<g data-flag transform="${k.translateAlong(P, [0, 0, -14])}">${cyl(0, -73.5, 1.5, 58, 20, { tone: "hi", crease: "none" }, 14)}${cyl(0, -73.5, 3, 78, 1.6, {}, 20)}<g data-lamp>${cyl(0, -73.5, 4.2, 79.6, 6, { tone: "hi", inner: L(k.sideArc(0, -73.5, 4.2, 82.4, P, 18), { tone: "lo" }) }, 28)}${cyl(0, -73.5, 2.2, 85.6, 1.4, { tone: "hi" }, 18)}</g></g>`;
// the discharge flag has its own short post, past the gate
const lastPost = box(DOCKS[3] + FLAG_X - 6.5, -80, 13, 13, 0, 2.4, { bevel: 0.4 }) + box(DOCKS[3] + FLAG_X - 3, -76.5, 6, 6, 2.4, 50.6, { crease: "none" }, 1);

function monitor() {                                   // emergency: vital signs screen on the beam
  const x = DOCKS[0] - 30, y = -72;
  const o = [cyl(x, y, 2, 53, 8, { crease: "none" }, 16), box(x - 13, y - 3, 26, 6, 61, 20, { tone: "hi", bevel: 0.6 }, 1.6)];
  const f = y + 3;
  o.push(L(onY(f, roundRect(x - 11, 64.5, 22, 14.5, 1.2), true), { tone: "mid" }));
  o.push(L(onY(f, [[x - 11, 73], [x - 6, 73], [x - 4.6, 75], [x - 3.2, 70], [x - 1.4, 77.4], [x + 0.4, 71.4], [x + 2, 73], [x + 11, 73]]), { tone: "hi" }));
  o.push(L(onY(f, [[x - 11, 68], [x - 8, 68], [x - 5, 69.4], [x - 2, 67], [x + 1, 69.4], [x + 4, 67], [x + 7, 69.4], [x + 11, 68]]), { tone: "lo" }), D([[x - 9, 62.8], [x - 6, 62.8], [x - 3, 62.8]].map(([a, b]) => at([a, f, b])), { size: 0.5 }));
  return o.join("");
}
function locker() {                                    // ward: bedside locker with a jug
  const o = [], x = -13, y = -66, w = 18, d = 13;
  o.push(S(k.slabOf(slab(x, y, w, d, 1.2), 2, 26, P, 3, 0.4), { tone: "mid" }));
  const f = y + d;
  o.push(L(onY(f, roundRect(x + 1.6, 19, w - 3.2, 7, 0.8), true) + onY(f, roundRect(x + 1.6, 3.6, w - 3.2, 13.6, 0.8), true), { tone: "lo" }), L(onY(f, [[x + 6, 23], [x + 12, 23]]) , { tone: "hi", free: true }), D([at([x + 14.4, f, 11])], { size: 0.8, tone: "hi" }));
  o.push(cyl(x + 5.4, y + 6, 3, 28, 7, {}, 20), L(k.ring(x + 5.4, y + 6, 2.2, 35, P, 20), { tone: "lo" }), cyl(x + 12.6, y + 7, 1.8, 28, 3.6, { tone: "lo" }, 16));
  return o.join("");
}
function counter() {                                   // discharge: counter with the paper file and the medicine bag
  const o = [], x = 88, y = -76, w = 22, d = 20;
  o.push(S(k.slabOf(slab(x, y, w, d, 1.2), 0, 26, P, 3, 0.4), { tone: "mid" }), box(x - 1.6, y - 1, w + 3.2, d + 3, 26, 2.4, { tone: "mid", bevel: 0.4 }));
  o.push(L(onY(y + d, roundRect(x + 2, 3, w - 4, 20, 1), true), { tone: "lo" }));
  o.push(box(x + 2, y + 3, 9, 13, 28.4, 1.4, { tone: "hi" }, 0.6), L([5.6, 8.2, 10.8].map((v, i) => k.lineOnTop([x + 3.6, y + v], [x + 3.6 + [5.6, 4.4, 5][i], y + v], 29.8, P)).join(""), { tone: "lo", free: true }));
  o.push(box(x + 14, y + 6, 6, 8, 28.4, 9, { tone: "hi" }, 0.6), L(onY(y + 14, roundRect(x + 15.2, 30.6, 3.6, 3.6, 0.5), true), { tone: "mid" }));
  return o.join("");
}
function theatreLamp() {                               // reaches over the bed: always above it
  const x = DOCKS[1] + 1, o = [];
  o.push(S(prism(soft([[-76, 103], [-76, 107], [-14, 111], [-10, 111], [-10, 107.4], [-14, 107]], [1, 1, 0, 1, 1, 0], 3), x - 2, x + 2, P), { tone: "mid" }));
  o.push(cyl(x, -8, 3, 100, 8, { crease: "none" }, 20), cyl(x, -8, 5, 111, 2, {}, 24));
  o.push(cyl(x, -8, 17, 95.5, 5, { tone: "hi", inner: L(k.sideArc(x, -8, 17, 97.6, P, 32), { tone: "lo" }) }, 56), L(k.ring(x, -8, 13.4, 100.5, P, 48), { tone: "lo" }), cyl(x, -8, 8, 100.5, 3.4, {}, 36), cyl(x, -8, 3, 103.9, 3.8, { crease: "none" }, 20));
  o.push(L([0, 1, 2, 3, 4, 5].map((i) => { const a = i * Math.PI / 3 + 0.3; return k.ring(x + Math.cos(a) * 10.7, -8 + Math.sin(a) * 10.7, 1.7, 100.5, P, 14); }).join(""), { tone: "lo" }));
  return o.join("");
}
const lampMast = () => { const x = DOCKS[1] + 1; return cyl(x, -73.5, 2.6, 53, 51, { crease: "none", inner: L([64, 92].map((z) => k.sideArc(x, -73.5, 2.6, z, P, 14)).join(""), { tone: "faint" }) }, 20); };

// the gate: hinge post at the back, latch block with three tokens at the front
const gatePost = () => box(GATE - 8, -76, 16, 20, 0, 3, { bevel: 0.5 }) + box(GATE - 7, -71, 3.6, 10, 3, 38, {}, 1);
const gateCheek = () => box(GATE + 3.4, -71, 3.6, 10, 3, 38, {}, 1) + D([at([GATE + 7, -66, 34])], { size: 1.3, tone: "hi" });
const LATCH = { x: GATE - 8, y: 56, w: 36, d: 15, z: 17 };
function latchBack() {
  const o = [S(k.slabOf(slab(LATCH.x, LATCH.y, LATCH.w, LATCH.d, 2), 0, LATCH.z, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(slab(LATCH.x, LATCH.y, LATCH.w, LATCH.d, 2), 4, P, 4), { tone: "faint" }) })];
  o.push(box(GATE - 6.4, LATCH.y + 2, 3.6, 11, LATCH.z, 21, {}, 0.8));
  return o.join("");
}
const latchFront = () => box(GATE + 2.8, LATCH.y + 2, 3.6, 11, LATCH.z, 21, {}, 0.8) + D([at([GATE + 6.4, LATCH.y + 5, LATCH.z + 17]), at([GATE + 6.4, LATCH.y + 10, LATCH.z + 17])], { size: 0.5 }) + TOKENS.map((x) => cyl(x, LATCH.y + 7.5, 3, LATCH.z, 1.6, {}, 20)).join("");
const TOKEN_UP = 13, TOKEN_DOWN = 3.4;
const token = (i) => {
  const x = TOKENS[i], y = LATCH.y + 7.5, z = LATCH.z + 1.6, [cx, cy] = at([x, y, z]), r = 1.7 * P.scale * 1.265;
  const body = cyl(x, y, 1.7, z, TOKEN_UP - 3.2, { tone: "hi", crease: "none" }, 16) + cyl(x, y, 2.7, z + TOKEN_UP - 3.2, 3.2, { tone: "hi" }, 20);
  return `<clipPath id="hs-tok${i}"><path data-hold d="M${(cx - 14).toFixed(1)} ${(cy - 70).toFixed(1)}H${(cx + 14).toFixed(1)}V${cy.toFixed(1)}H${(cx + r).toFixed(1)}A${r.toFixed(1)} ${(r / 2).toFixed(1)} 0 0 1 ${(cx - r).toFixed(1)} ${cy.toFixed(1)}H${(cx - 14).toFixed(1)}Z"/></clipPath><g clip-path="url(#hs-tok${i})"><g data-token="${i}">${body}</g></g>`;
};
// floor clamp: the hook slides over the bar at the foot of the bed
const CLAMP_Y = 57;
const clampBlock = (x) => box(x - 12, CLAMP_Y, 24, 13, 0, 3, { bevel: 0.4 }) + box(x - 9, CLAMP_Y + 1, 18, 11, 3, 14.6, { tone: "mid", bevel: 0.5 }) + box(x - 8.4, CLAMP_Y + 1.6, 3, 9.8, 17.6, 4, {}, 0.6);
const clampHook = (x) => box(x - 4.6, CLAMP_Y - 1.4, 9.2, 13, 17.6, 2.6, { tone: "hi" }, 1) + cyl(x, CLAMP_Y + 7, 2.8, 20.2, 3.6, { tone: "hi" }, 20);
const clampCheek = (x) => box(x + 5.4, CLAMP_Y + 1.6, 3, 9.8, 17.6, 4, {}, 0.6);

// ---- the bed, built at x = 0 ----
const wheel = (y) => { const x = 0;                              // castor: wheel first, then its fork and stem
  const w = S(prism(disc(x, 6.2, 5, 26), y - 1.6, y + 1.6, P, "y", true), { tone: "hi", crease: "lo" }) + L(onY(y + 1.6, disc(x, 6.2, 3.8, 22), true), { tone: "lo" });
  return w + `<path data-spokes="${y}" class="iso-line" data-tone="mid" data-free d="${spokes(y + 1.6, x, 0)}"/>` + D([at([x, y + 1.6, 6.2])], { size: 0.8, tone: "hi" });
};
const fork = (x, y) => box(x - 3, y - 2.8, 6, 5.6, 11.4, 2.6, {}, 1.2) + cyl(x, y, 2, 14, 3, { crease: "none" }, 14);
const axle = (y) => many(wheel(y), [[-15], [15]]);
function frame() {
  const o = [];
  o.push(many(fork(0, 0), [[-15, -32], [15, -32], [-15, 32], [15, 32]]));
  o.push(box(-18, -37, 5, 74, 17, 4, {}, 1), box(-13, -36, 26, 5, 17, 4, {}, 0.6), box(-13, -9, 26, 18, 17, 6, { bevel: 0.5 }, 1.5), box(-13, 31, 26, 5, 17, 4, {}, 0.6));
  o.push(box(13, -37, 5, 74, 17, 4, {}, 1));
  o.push(D([at([18, -34, 19]), at([18, 34, 19])], { size: 0.6 }));
  // brake pedal and the dock bar at the foot
  o.push(box(-9, 36, 2.4, 11, 14, 2, {}, 0.4), box(6.6, 36, 2.4, 11, 14, 2, {}, 0.4), box(-12, 46.6, 24, 2.4, 14, 2.6, { tone: "hi" }, 0.6));
  return o.join("");
}
const sleeves = () => [-18, 18].map((y) => cyl(0, y, 7, 21, 1.6, {}, 26) + cyl(0, y, 5.6, 22.6, 9, { inner: L(k.sideArc(0, y, 5.6, 28.6, P, 18), { tone: "lo" }) }, 26)).join("");
// deck coordinates: chassis top at z = 0
function deckBack() {
  const o = [];
  o.push(box(-19, -41, 4, 82, -4, 4, {}, 1), box(-15, -41, 30, 4, -4, 4, {}, 0.6), box(-15, -6, 30, 4, -4, 4, {}, 0.6), box(-15, 37, 30, 4, -4, 4, {}, 0.6), box(15, -41, 4, 82, -4, 4, {}, 1));
  return o.join("");
}
const headboard = () => {
  const prof = soft([[-19, -3], [19, -3], [19, 29], [-19, 29]], [0.6, 0.6, 7, 7], 6);
  return S(prism(prof, -46, -42.6, P, "y"), { tone: "hi", crease: "lo", inner: L(onY(-42.6, soft([[-13, 8], [13, 8], [13, 24], [-13, 24]], 4), true), { tone: "faint" }) });
};
const farFoot = () => [13, 23, 33].map((y) => box(-23, y, 1.6, 2, 2, 14, { crease: "none" }, 0)).join("") + box(-23.2, 10, 2, 28, 16, 2.6, {}, 0.8);
const nearFoot = () => box(19, 14, 2.2, 20, -3, 3, {}, 0.4) + box(21.2, 11, 1.4, 26, 9, 2.2, { tone: "hi", crease: "none" }, 0) + [13, 23, 33].map((y) => box(21.2, y, 1.8, 2, -3, 19, { tone: "hi", crease: "none" }, 0)).join("") + box(21, 10, 2.2, 28, 16, 2.6, { tone: "hi" }, 0.8);
const footboard = () => {
  const prof = soft([[-19, -3], [19, -3], [19, 20], [-19, 20]], [0.6, 0.6, 5, 5], 6), f = 45.6;
  const o = [S(prism(prof, 42.4, f, P, "y"), { tone: "hi", crease: "lo" })];
  // chart holder: board, clip, sheet with a rising line
  o.push(S(prism(roundRect(-9, -1, 18, 17, 1.2), f, f + 1.2, P, "y"), { tone: "mid" }), S(prism(roundRect(-7.4, 0.4, 14.8, 13, 0.6), f + 1.2, f + 1.7, P, "y"), { tone: "hi", crease: "none" }), S(prism(roundRect(-3.4, 12.4, 6.8, 3.2, 0.8), f + 1.2, f + 2.6, P, "y"), { tone: "hi" }));
  o.push(L([3.6, 6.4, 9.2].map((z) => onY(f + 1.7, [[-7.4, z], [7.4, z]])).join(""), { tone: "faint" }), L(onY(f + 1.7, [[-7.4, 8.4], [-4.6, 9.8], [-2, 7.4], [0.8, 8], [3.6, 4.8], [7.4, 4.2]]), { tone: "lit" }));
  return o.join("");
};
function drip() {                                      // pole, hook, bag, chamber and line to the arm
  const x = 27.4, y = -33, o = [];
  o.push(box(19, -35.4, 11, 4.8, -4, 3, {}, 0.8), cyl(x, y, 1.1, -1, 55, { tone: "hi", crease: "none" }, 12), cyl(x, y, 2, 18, 3, {}, 16));
  o.push(box(x - 0.8, y - 0.8, 1.6, 13, 53, 1.4, { tone: "hi" }, 0.5));
  const by = y + 10;
  o.push(L(k.rise([x, by], 53, 50, P), { tone: "mid" }), S(prism(roundRect(by - 4.2, 35, 8.4, 15, 1.8), x - 1.6, x + 1.6, P), { tone: "hi" }), L(onX(x + 1.6, [[by - 4.2, 43], [by + 4.2, 43]]), { tone: "mid" }), D([44.8, 46.6].map((z) => at([x + 1.6, by - 1.6, z])), { size: 0.4 }));
  o.push(cyl(x, by, 1, 29.6, 5.4, { crease: "none" }, 10));
  const from = [x, by, 29.6], to = [15, -4.6, 10.3], line = [];
  for (let i = 0; i <= 14; i++) { const u = i / 14, v = 1 - u, c1 = [x + 1, by + 6, 6], c2 = [21, -6, 19]; line.push(at([0, 1, 2].map((n) => v * v * v * from[n] + 3 * v * v * u * c1[n] + 3 * v * u * u * c2[n] + u * u * u * to[n]))); }
  o.push(L(pathOf(line), { tone: "hi" }), D([at(to)], { size: 1.1, tone: "hi" }));
  return o.join("");
}
const blanket = () => {                                // folded over the foot half, hanging a little on the near side
  const top = S(prism(soft([[40.6, 8], [40.6, 11.4], [9, 11.4], [9, 10]], [0, 1.4, 1, 0]), -18.6, 18.6, P), { tone: "hi", lit: true, crease: "lo" });
  const side = S(prism(soft([[9, 4.6], [40.6, 4.6], [40.6, 11.4], [9, 11.4]], [1, 1, 1, 1]), 18.2, 19.2, P), { tone: "hi", lit: true, crease: "none" });
  return top + side + L([14.6, 16.4].map((y) => k.lineOnTop([-18.6, y], [19.2, y], 11.4, P)).join("") + [14.6, 16.4].map((y) => onX(19.2, [[y, 4.6], [y, 11.4]])).join(""), { tone: "lit" });
};

const START = 0, x0 = DOCKS[START], z0 = POSE[START].z, t0 = POSE[START].tilt;
const move = (x, z = 0) => k.translateAlong(P, [x, 0, z]);
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A hospital bed on castors stands in a floor track with four docks: emergency with a monitor, theatre with an operating lamp, ward with a locker, and discharge with a counter. At each dock a hook slides over the bed's foot bar and a lamp rises behind it. Before the last dock a gate arm lies across the track. It lifts only when three tokens on the latch block are down.",
  body: [
    base(), many(flag, DOCKS.map((x) => [x + FLAG_X])), wall(), flagFoot(DOCKS.slice(0, 3)), lampMast(), monitor(),
    locker(), gatePost(), counter(), lastPost, flagFoot(DOCKS.slice(3)),
    `<g data-part="arm-back"></g>`,
    lip(-37), chock(148, -32), `<g data-bed>${axle(-32)}</g>`, lip(-29), lip(27), `<g data-bed>${axle(32)}</g>`, lip(35), chock(-152, -32), chock(148, 32), chock(-152, 32),
    `<g data-bed>${frame()}<g data-part="lifts">${lifts(z0)}</g>${sleeves()}<g data-deck transform="${move(0, z0)}">${deckBack()}${headboard()}<g data-part="far">${far(t0)}</g>${farFoot()}<g data-part="top">${bedTop(t0)}</g>${blanket()}<g data-part="near">${nearRail(t0)}</g>${nearFoot()}${footboard()}${drip()}</g></g>`,
    theatreLamp(),
    `<g data-part="arm-front">${latchBack()}<g data-part="gate"><g data-part="arm">${arm(0)}</g>${gateCheek()}</g></g>`, latchFront(), token(0), token(1), token(2),
    many(`${clampBlock(0)}<g data-hook>${clampHook(0)}</g>${clampCheek(0)}`, DOCKS.map((x) => [x])),
  ],
});

const strip = (f) => f.toString().replaceAll("k.", "");
const live = `
const P = ${JSON.stringify(P)}, DOCKS = ${JSON.stringify(DOCKS)}, POSE = ${JSON.stringify(POSE)}, HINGE = ${HINGE}, LONG = ${LONG}, ARM = ${JSON.stringify(ARM)}, REACH = ${REACH}, DROP = ${TOKEN_UP - TOKEN_DOWN};
const prism = ${prism}; const soft = ${soft}; const lean = ${lean};
const farRail = ${strip(far)}; const bedTop = ${strip(bedTop)}; const nearRail = ${strip(nearRail)};
const spokes = ${strip(spokes)}; const lifts = ${strip(lifts)}; const arm = ${strip(arm)};
const $ = (s) => [...svg.querySelectorAll(s)], part = (n) => svg.querySelector('[data-part="' + n + '"]');
$("[data-many]").forEach((g) => { const spots = g.dataset.many.split(";").map((s) => "translate(" + s + ")"); const copies = [g, ...spots.slice(1).map(() => g.cloneNode(true))]; copies.forEach((c, i) => c.setAttribute("transform", spots[i])); g.after(...copies.slice(1)); });
const beds = $("[data-bed]"), deck = $("[data-deck]")[0], hooks = $("[data-hook]"), flags = $("[data-flag]"), tokens = $("[data-token]"), rims = $("[data-spokes]");
const farP = part("far"), topP = part("top"), nearP = part("near"), liftP = part("lifts"), armP = part("arm"), gateP = part("gate"), armBack = part("arm-back"), armFront = part("arm-front");
const still = matchMedia("(prefers-reduced-motion: reduce)");
// 0 emergency, 1 theatre, 2 ward with 3 open, 3 to 5 tokens go down one by one, 6 discharge
const DOCK_OF = [0, 1, 2, 2, 2, 2, 3], NAME = ["emergency", "theatre", "ward", "discharge"];
const AT = ["Emergency · bed docked", "Theatre · bed flat, raised", "Ward · 3 open, gate shut", "Ward · summary signed, 2 open", "Ward · bill clear, 1 open", "Ward · 0 open, gate up", "Discharged · bed to clean"];
let stop = 0, x = DOCKS[0], v = 0, z = POSE[0].z, tilt = POSE[0].tilt, open = 0, tok = [0, 0, 0], grip = [1, 0, 0, 0];
let shownTilt = tilt, shownZ = z, shownArm = 0, side = "front";
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false, idle = 0;
const HOLD = [2.4, 2.6, 2.4, 1.3, 1.3, 2.0, 3.2];
const ease = (a, b, dt, t) => still.matches ? b : (Math.abs(b - a) < 0.004 ? b : a + (b - a) * (1 - Math.exp(-dt / t)));
const go3 = (x, y, z) => translateAlong(P, [x, y, z]);
function draw() {
  beds.forEach((g) => g.setAttribute("transform", go3(x, 0, 0)));
  deck.setAttribute("transform", go3(0, 0, z));
  if (Math.abs(z - shownZ) > 0.02 || !frame) { liftP.innerHTML = lifts(z); shownZ = z; }
  if (Math.abs(tilt - shownTilt) > 0.05 || !frame) { farP.innerHTML = farRail(tilt); topP.innerHTML = bedTop(tilt); nearP.innerHTML = nearRail(tilt); shownTilt = tilt; }
  rims.forEach((r) => { r.setAttribute("d", spokes(+r.dataset.spokes + 1.6, 0, -(x - DOCKS[0]) / 5)); });
  if (Math.abs(open - shownArm) > 0.002 || !frame) { armP.innerHTML = arm(open * 82); shownArm = open; }
  const want = x > 38 ? "back" : "front";
  if (want !== side) { side = want; if (side === "back") armBack.append(gateP); else armFront.append(gateP); }
  hooks.forEach((h, i) => h.setAttribute("transform", go3(0, -9.4 * grip[i], 0)));
  flags.forEach((f, i) => { f.setAttribute("transform", go3(0, 0, -14 + 14 * grip[i])); if (f.dataset.on !== String(grip[i] > 0.6)) { f.dataset.on = grip[i] > 0.6; f.querySelectorAll("[data-lamp] .iso-solid").forEach((e) => e.toggleAttribute("data-lit", grip[i] > 0.6)); } });
  tokens.forEach((t, i) => { const d = -DROP * tok[i]; t.setAttribute("transform", go3(0, 0, d)); });
  const there = grip[DOCK_OF[stop]] > 0.6 && (stop !== 5 || open > 0.6);
  const say = there ? AT[stop] : stop === 5 ? "Ward · 0 open, gate lifting" : "Moving to " + NAME[DOCK_OF[stop]] + " · bed free";
  if (readout.textContent !== say) readout.textContent = say;
  stage.setAttribute("aria-valuenow", stop); stage.setAttribute("aria-valuetext", AT[stop]);
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 24) : 1 / 60; last = now;
  const dock = DOCK_OF[stop], goal = DOCKS[dock];
  const settled = Math.abs(x - goal) < 0.4 && grip[dock] > 0.96;
  if (touring && settled) { clock += dt; if (clock > HOLD[stop]) { clock = 0; stop = (stop + 1) % 7; } }
  // tokens: what is done on the ward. They stay down until the bed has left the last dock.
  const done = stop >= 6 ? 3 : Math.max(0, stop - 2), past = x > 45;
  tok = tok.map((t, i) => ease(t, done > i || past ? 1 : 0, dt, 0.13));
  const allDown = Math.min(...tok) > 0.94;
  open = ease(open, allDown ? 1 : 0, dt, 0.3);
  const clear = goal < 45 && x < 45 || open > 0.94;            // the bed never meets a shut gate
  const free = Math.max(...grip.map((g, i) => (i === dock && Math.abs(x - goal) < 0.4 ? 0 : g))) < 0.05;
  if (still.matches) { x = goal; v = 0; }
  else if (free && clear) {                                    // a trapezoid move: speed up, cruise, slow down
    const far = goal - x, top = 105, acc = 150, want = Math.sign(far) * Math.min(top, Math.sqrt(2 * acc * Math.abs(far)) * 0.94);
    v += Math.max(-acc * dt * 1.6, Math.min(acc * dt * 1.6, want - v));
    x += v * dt; if (Math.abs(goal - x) < 0.35) { x = goal; v = 0; }
  } else v = 0;
  const home = x === goal;
  grip = grip.map((g, i) => ease(g, home && i === dock ? 1 : 0, dt, 0.12));
  const pose = home ? POSE[dock] : { z: 34, tilt: Math.min(POSE[dock].tilt, 28) };
  z = ease(z, pose.z, dt, 0.3); tilt = ease(tilt, pose.tilt, dt, 0.3);
  draw();
  const rest = !touring && home && grip[dock] === 1 && z === pose.z && tilt === pose.tilt && open === (allDown ? 1 : 0) && tok.every((t, i) => t === (done > i || past ? 1 : 0));
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const go = (n) => { stop = Math.min(6, Math.max(0, n)); touring = false; clock = 0; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; run(); }, 4200); run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); const n = Math.min(6, Math.max(0, Math.floor(((e.clientX - b.left) / b.width - 0.06) / 0.88 * 7))); if (n !== stop || touring) go(n); });
stage.addEventListener("keydown", (e) => { const n = { ArrowRight: stop + 1, ArrowUp: stop + 1, ArrowLeft: stop - 1, ArrowDown: stop - 1, Home: 0, End: 6 }[e.key]; if (n === undefined) return; e.preventDefault(); go(n); });
draw();
`;

export default {
  fig: "Fig 1", title: "One bed, four docks", hint: "Hover or arrow keys: move the patient", readout: "Emergency · bed docked",
  keys: [{ mark: "lit", label: "Bed: one admission, with its chart on the foot end" }, { mark: "raised", label: "Hook and lamp: the bed is held at one dock, and the board shows it" }, { mark: "flat", label: "Three tokens at the gate: summary, bill, medicines" }],
  caption: "The bed is always at one dock or on the way to one, never in two places. At a dock the hook slides over the foot bar and the lamp rises. The gate to discharge is held shut by three tokens. When the summary is signed, the bill is clear (paid, covered or marked as due) and the medicines are handed over, all three are down, the arm lifts, and the patient goes home.",
  stage: `role="slider" aria-label="Bed track: arrow keys move the patient from emergency to discharge" aria-valuemin="0" aria-valuemax="6" aria-valuenow="0" aria-valuetext="Emergency, bed docked"`,
  svg, live,
};

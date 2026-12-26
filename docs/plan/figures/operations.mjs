// The reorder machine: a float rides on the stock. When the stock sinks to the set point, the float arm meets the upper collar,
// lifts the rod, tips the order flag and snaps the refill gate open. The lower collar shuts the gate when the tank is full.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";

const WIDTH = 640, HEIGHT = 424;
const PLATE = { x: -152, y: -50, w: 312, d: 100, r: 8 };
const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [-144, -37, 140], [-70, -37, 140]], WIDTH, HEIGHT, { pad: 18, azimuth: 56 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });

// Everything the page rebuilds while it runs. Plain source, so the build and the page use the same code.
const shared = String.raw`
const RX = -31, RY = -14;                        // the lift rod
const PX = 10, PZ = 82, ARM = 88;                // rocker shaft, float arm length
const AY = 22;                                    // the arm runs near the glass, so the float stays in sight
const TILT = 28.5 * Math.PI / 180, FLOOR = 12, BOX = 0.7;
const LIFT = 6, TRIP = 3, SHUT = 2, NEAR_FULL = 70, FULL = 77;
const GLAND = 97, BUSH = 54, SPOUT = 90;
const lev = (n) => FLOOR + n * BOX;
const phi = (n) => Math.asin((PZ - lev(n) - 2) / ARM);
const tailZ = (n) => PZ + (PX - RX) * Math.tan(phi(n) - TILT);
const cam = k.cameraOf(P);
const hull = (points) => {
  const s = [...points].sort((a, b) => a[0] - b[0] || a[1] - b[1]);
  const side = (list) => { const o = []; for (const p of list) { while (o.length > 1 && (o[o.length - 1][0] - o[o.length - 2][0]) * (p[1] - o[o.length - 2][1]) - (o[o.length - 1][1] - o[o.length - 2][1]) * (p[0] - o[o.length - 2][0]) <= 0) o.pop(); o.push(p); } return o.slice(0, -1); };
  return [...side(s), ...side(s.reverse())];
};
// a convex prism along x or y: points are [y, z] or [x, z]
const prism = (axis, poly, a0, a1, o) => {
  o = o || {};
  const pt = (p, a) => k.iso(axis === "y" ? [p[0], a, p[1]] : [a, p[0], p[1]], P);
  let area = 0; poly.forEach((p, i) => { const q = poly[(i + 1) % poly.length]; area += p[0] * q[1] - q[0] * p[1]; });
  const ring = area < 0 ? [...poly].reverse() : poly;
  const near = ring.map((p) => pt(p, a1)), far = ring.map((p) => pt(p, a0)), n = ring.length;
  const seen = [], tones = ["", "", "", "", ""], crease = [];
  ring.forEach((p, i) => {
    const q = ring[(i + 1) % n], len = Math.hypot(q[0] - p[0], q[1] - p[1]) || 1, h = (q[1] - p[1]) / len, v = -(q[0] - p[0]) / len;
    const nx = axis === "y" ? h : 0, ny = axis === "y" ? 0 : h;
    seen[i] = (nx * cam.cosA + ny * cam.sinA) * cam.cosE + v * cam.sinE > 1e-6;
    if (!seen[i]) return;
    const j = (i + 1) % n, flat = Math.hypot(nx, ny) || 1, s = ((-nx * cam.sinA + ny * cam.cosA) / flat + 1) * 2;
    const t = Math.max(0, Math.min(4, Math.floor(v > 0 ? s * (1 - v * v) + 4.4 * v * v : s * (1 - v * v))));
    tones[t] += k.pathOf([near[i], near[j], far[j], far[i]], true);
    crease.push(k.pathOf([near[i], near[j]]));
  });
  if (!o.round) ring.forEach((p, i) => { if (seen[i] && seen[(i + n - 1) % n]) crease.push(k.pathOf([near[i], far[i]])); });
  const cap = axis === "y" ? 3 : 0, all = hull([...near, ...far]);
  const face = k.pathOf(near, true);
  return '<g class="iso-solid"' + (o.lit ? ' data-lit=""' : "") + '><path class="iso-fill" d="' + k.pathOf(all, true) + '"/>'
    + tones.map((d, i) => d ? '<path class="' + (i === 4 ? 'iso-top"' : 'iso-shade" data-shade="' + i + '"') + ' d="' + d + '"/>' : "").join("")
    + '<path class="iso-shade" data-shade="' + cap + '" d="' + face + '"/>'
    + '<path class="iso-line iso-crease" data-tone="' + (o.crease || "faint") + '" d="' + crease.join("") + '"/>' + (o.inner || "")
    + '<path class="iso-line iso-edge" data-tone="' + (o.tone || "mid") + '" d="' + k.pathOf(all, true) + '"/></g>';
};
const round = (u, v, r, n) => Array.from({ length: n || 22 }, (_, i) => { const a = i / (n || 22) * Math.PI * 2; return [u + r * Math.cos(a), v + r * Math.sin(a)]; });
const can = (x, y, r, z0, z1, o, n) => z1 - z0 < 0.05 ? "" : k.solidSvg(k.cylinder(x, y, r, z0, z1 - z0, P, n || 22), Object.assign({ tone: "mid", crease: "none" }, o || {}));
// a bar from the shaft: from d0 to d1 along the direction (cx, cz), h thick
const bar = (dir, d0, d1, h, y0, y1, o) => prism("y", [[d0, -h], [d1, -h], [d1, h], [d0, h]].map(([d, e]) => [PX + dir[0] * d - dir[1] * e, PZ + dir[1] * d + dir[0] * e]), y0, y1, o);
const collar = (z, o) => can(RX, RY, 5.6, z, z + 4, { tone: "hi", crease: "lo", lit: o }, 26)
  + prism("y", round(RX, z + 2, 1.3, 12), RY + 5.4, RY + 8, { round: true }) + prism("y", round(RX, z + 2, 2.5, 16), RY + 8, RY + 11, { round: true, tone: "hi" });
// rod, both collars and the forked tail, stacked from the bottom up
const linkage = (n, set, lift) => {
  const a = phi(n) - TILT, dir = [-Math.cos(a), Math.sin(a)], tz = tailZ(n);
  const low = tailZ(NEAR_FULL) - 1.7 - 4 - LIFT + lift, high = tailZ(set) + 1.7 + lift;
  const h = { tone: "hi" };
  return can(RX, RY, 1.7, BUSH, low) + collar(low)
    + bar(dir, 25, 47, 1.6, RY - 4.8, RY - 2.4, h)
    + can(RX, RY, 1.7, low + 4, high)
    + bar(dir, 22, 27, 2.2, RY - 4.8, RY + 4.8, h) + bar(dir, 25, 47, 1.6, RY + 2.4, RY + 4.8, h)
    + bar(dir, 0, 23, 2, RY - 2.2, RY + 2.2, h)
    + collar(high, true) + can(RX, RY, 1.7, high + 4, GLAND);
};
const floatArm = (n) => { const a = phi(n); return bar([Math.cos(a), -Math.sin(a)], 0, ARM - 6.5, 1.9, AY - 1.6, AY + 1.6, { tone: "hi" }); };
const ballAt = (n) => [PX + ARM * Math.cos(phi(n)), AY, PZ - ARM * Math.sin(phi(n))];
// the order flag: hinged left of the rod, lies on the rod's cap, stands up when the rod kicks it
const HX = -38.6, HZ = 136.4;
const flag = (t, lift) => {
  const c = Math.cos(t), s = Math.sin(t), q = (d, e) => [HX + c * d - s * e, HZ + s * d + c * e], up = t > 0.7;
  const m = (d, e) => k.iso([q(d, e)[0], RY + 0.9, q(d, e)[1]], P);
  const o0 = m(20.4, 0), ax = m(20.4, -1), ay = m(19.4, 0);
  const text = '<text class="iso-face-text" data-tone="hi" text-anchor="middle" font-size="9" style="font-weight:700" transform="matrix(' + [ax[0] - o0[0], ax[1] - o0[1], ay[0] - o0[0], ay[1] - o0[1], o0[0], o0[1]].map((v) => v.toFixed(3)).join(" ") + ')">PO</text>';
  return can(RX, RY, 1.7, 129, 131.5 + lift) + can(RX, RY, 3.2, 131.5 + lift, 134.6 + lift, { crease: "lo" })
    + prism("y", [q(-3, -1.5), q(16, -1.5), q(16, 1.5), q(-3, 1.5)], RY - 1.1, RY + 1.1, { tone: "hi" })
    + prism("y", [q(13, -8), q(35, -8), q(35, 8), q(13, 8)], RY - 0.7, RY + 0.9, { tone: "hi", lit: up, inner: text });
};
const box = (T, z0, z1) => {
  const f = (list) => k.pathOf(list.map((p) => k.iso(p, P)), true), x = T.x + T.w, y = T.y + T.d;
  return { right: f([[x, T.y, z0], [x, y, z0], [x, y, z1], [x, T.y, z1]]), front: f([[T.x, y, z0], [x, y, z0], [x, y, z1], [T.x, y, z1]]), top: f([[T.x, T.y, z1], [x, T.y, z1], [x, y, z1], [T.x, y, z1]]) };
};
const STORE = { x: 12.5, y: -32.5, w: 103, d: 65 }, DEPOT = { x: -137, y: -30.5, w: 64, d: 61 };
const stream = (x, y, r, z0, z1) => z1 - z0 < 0.4 ? "" : k.cylinder(x, y, r, z0, z1 - z0, P, 14).fill;
`;
const A = new Function("k", "P", `${shared}\nreturn { AY, RX, RY, PX, PZ, ARM, lev, prism, round, can, linkage, floatArm, ballAt, flag, box, STORE, DEPOT, stream, FLOOR, SPOUT, GLAND, BUSH, HX, HZ };`)(k, P);
const { prism, round, can, RX, RY, PX, PZ } = A;
const START = { n: 38, set: 40 };

const poly = (pts, shade) => `<path class="iso-shade" data-shade="${shade}" d="${k.pathOf(pts.map(at), true)}"/>`;
const face = (pts, tone = "lo") => L(k.pathOf(pts.map(at), true), { tone });

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 20))) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 11);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  const tag = slab(-54, 18, 42, 17, 2);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.6), 0.8, P), { tone: "faint" }));
  o.push(L([[23, 34], [27, 26], [31, 30]].map(([y, w]) => k.lineOnTop([-49, y], [-49 + w, y], 0.8, P)).join(""), { tone: "lo", free: true }), D([at([-14.6, 21, 0.8]), at([-14.6, 32, 0.8])], { size: 0.4 }));
  return o.join("");
}
// a tank frame: back half before the liquid, front half after it
const wall = (T, z0, z1, rows) => {
  const x1 = T.x + T.w, y1 = T.y + T.d, o = [];
  o.push(poly([[T.x, T.y, z0], [x1, T.y, z0], [x1, y1, z0], [T.x, y1, z0]], 3));
  o.push(poly([[T.x, T.y, z0], [T.x, y1, z0], [T.x, y1, z1], [T.x, T.y, z1]], 1), poly([[T.x, T.y, z0], [x1, T.y, z0], [x1, T.y, z1], [T.x, T.y, z1]], 3));
  o.push(L(rows.map((z) => k.pathOf([[T.x, y1, z], [T.x, T.y, z], [x1, T.y, z]].map(at))).join(""), { tone: "faint", free: true }));
  o.push(L(k.pathOf([[T.x, y1, z0], [T.x, T.y, z0], [x1, T.y, z0]].map(at)) + k.segment([T.x, T.y, z0], [T.x, T.y, z1], P), { tone: "lo" }));
  return o.join("");
};
const post = (x, y, z0, z1) => S(k.slabOf(slab(x - 2.5, y - 2.5, 5, 5, 0.8), z0, z1 - z0, P, 2), { tone: "mid" });
const rimBar = (x, y, w, d, z) => S(k.slabOf(slab(x, y, w, d, 0.8), z, 4, P, 2, 0.5), { tone: "mid" });
const liquid = (name, T, z, tone, a) => { const b = A.box(T, name === "store" ? A.FLOOR : 104, z); return `<g data-liquid="${name}"><path data-f="top" style="fill:var(--anatomy-${tone});fill-opacity:${a[0]}" d="${b.top}"/><path data-f="front" style="fill:var(--anatomy-${tone});fill-opacity:${a[1]}" d="${b.front}"/><path data-f="right" style="fill:var(--anatomy-${tone});fill-opacity:${a[2]}" d="${b.right}"/><path data-f="edge" class="iso-line" data-tone="${tone === "lit" ? "lit" : "mid"}" d="${b.top}"/></g>`; };

function depotBack() {
  const o = [], legs = [[-137, -31], [-73, -31], [-137, 31], [-73, 31]];
  const leg = ([x, y]) => S(k.slabOf(slab(x - 6, y - 6, 12, 12, 2.5), 0, 3, P, 3, 0.4), { tone: "mid" }) + S(k.slabOf(slab(x - 3, y - 3, 6, 6, 1), 3, 95, P, 2), { tone: "mid" });
  o.push(leg(legs[0]), leg(legs[1]), leg(legs[2]));
  // goods waiting under the supplier's tank
  o.push(S(k.slabOf(slab(-133, -27, 56, 54, 2), 20, 3, P, 3, 0.4), { tone: "mid" }));
  const crate = (x, y, w, d, z, h) => S(k.slabOf(slab(x, y, w, d, 1), z, h, P, 2, 0.4), { tone: "lo", inner: L(k.segment([x + w * 0.42, y + d, z], [x + w * 0.42, y + d, z + h], P) + k.segment([x + w * 0.58, y + d, z], [x + w * 0.58, y + d, z + h], P), { tone: "faint" }) })
    + L(k.lineOnTop([x + w * 0.42, y], [x + w * 0.42, y + d], z + h, P) + k.lineOnTop([x + w * 0.58, y], [x + w * 0.58, y + d], z + h, P), { tone: "faint" });
  o.push(crate(-130, -24, 26, 40, 23, 15), crate(-102, -24, 23, 40, 23, 15), crate(-122, -20, 34, 34, 38, 14));
  o.push(leg(legs[3]));
  for (const [a, b] of [[-134, 1], [-76, -1]]) o.push(prism("y", [[a, 98], [a + b * 15, 98], [a, 83]], 29.6, 32, {}));
  o.push(S(k.slabOf(slab(-145, -39, 80, 78, 3), 98, 6, P, 4, 0.8), { tone: "mid", inner: L(k.sideSeam(slab(-145, -39, 80, 78, 3), 101, P, 4), { tone: "faint" }) }));
  o.push(wall(A.DEPOT, 104, 136, [112, 120, 128]));
  o.push(post(-139.5, -33, 104, 136), rimBar(-142.5, -36, 5.5, 72, 136), rimBar(-137, -36, 69.5, 5.5, 136), post(-70.5, -33, 104, 136), post(-139.5, 33, 104, 136));
  return o.join("");
}
function depotFront() {
  const o = [post(-70.5, 33, 104, 136), rimBar(-73, -30.5, 5.5, 61, 136), rimBar(-142.5, 30.5, 75, 5.5, 136)];
  o.push(D([at([-139.7, 33.2, 140]), at([-70.2, 33.2, 140]), at([-70.2, -33.2, 140])], { size: 0.45 }));
  o.push(prism("x", round(RY, 112, 8.6), -72.5, -68.5, { round: true, tone: "mid" }), D(Array.from({ length: 6 }, (_, i) => at([-68.5, RY + 6.8 * Math.cos(i * 1.047 + 0.5), 112 + 6.8 * Math.sin(i * 1.047 + 0.5)])), { size: 0.4 }));
  return o.join("");
}
function stand() {
  const o = [S(k.slabOf(slab(-61, -25, 22, 22, 3), 0, 4, P, 4, 0.6), { tone: "mid" }), D([at([-57, -7, 4]), at([-43, -7, 4]), at([-43, -21, 4])], { size: 0.45 })];
  o.push(can(-50, RY, 6, 4, 8, { crease: "lo" }), can(-50, RY, 3.8, 8, 47));
  return o.join("");
}
function guide() {
  const o = [S(k.slabOf(slab(-56, -19, 31, 10, 4.5), 46, 6, P, 5, 0.6), { tone: "mid" }), can(-50, RY, 3.8, 52, 101)];
  o.push(can(RX, RY, 3.4, 52, A.BUSH, { crease: "lo" }));
  o.push(S(k.slabOf(slab(-57, -21, 14, 14, 2), 101, 5, P, 3, 0.5), { tone: "mid" }));
  o.push(prism("x", round(RY, 112, 5), -68.5, -45, { round: true }), prism("x", round(RY, 112, 6.2), -54, -46, { round: true }));
  o.push(prism("x", round(RY, 112, 8.4), -45.6, -42, { round: true }));
  return o.join("");
}
function storeBack() {
  const o = [S(k.slabOf(slab(3, -42, 122, 84, 4), 0, 8, P, 5, 0.8), { tone: "mid", inner: L(k.sideSeam(slab(3, -42, 122, 84, 4), 4, P, 5), { tone: "faint" }) })];
  o.push(S(k.slabOf(slab(7, -38, 114, 76, 2), 8, 4, P, 3, 0.4), { tone: "mid" }));
  o.push(wall(A.STORE, 12, 73, [27, 42, 57]));
  o.push(post(10, -35, 12, 73), rimBar(7, -38, 5.5, 76, 73), rimBar(12.5, -38, 108.5, 5.5, 73), post(118, -35, 12, 73), post(10, 35, 12, 73));
  const lug = (y) => prism("y", [[4.5, 77], [15.5, 77], [15.5, 81], [12.5, 86.5], [7.5, 86.5], [4.5, 81]], y, y + 3, {});
  o.push(lug(-27), prism("y", round(PX, PZ, 2.4, 18), -29, -5, { round: true }));
  return o.join("");
}
const lugFront = () => prism("y", round(PX, PZ, 4.6, 24), RY - 4, RY + 4, { round: true, tone: "hi" }) + prism("y", round(PX, PZ, 2.4, 18), RY + 4, 9, { round: true }) + prism("y", [[4.5, 77], [15.5, 77], [15.5, 81], [12.5, 86.5], [7.5, 86.5], [4.5, 81]], 9, 12, {}) + prism("y", round(PX, PZ, 2.4, 18), 12, A.AY - 3, { round: true });
const armHub = () => prism("y", round(PX, PZ, 4.6, 24), A.AY - 3.4, A.AY + 3.4, { round: true, tone: "hi" }) + prism("y", round(PX, PZ, 2.8, 6), A.AY + 3.4, A.AY + 6, {});
function valve() {
  const o = [can(RX, RY, 4.4, A.GLAND, 101, { crease: "lo" }, 6)];
  const body = slab(RX - 11, RY - 9, 22, 18, 3);
  o.push(S(k.slabOf(body, 101, 21, P, 5, 0.9), { tone: "mid", inner: L(k.sideSeam(body, 105, P, 5) + k.sideSeam(body, 118, P, 5), { tone: "faint" }) }), D([at([RX + 8.4, RY + 6.4, 122]), at([RX + 8.4, RY - 6.4, 122]), at([RX - 8.4, RY + 6.4, 122])], { size: 0.45 }));
  o.push(prism("x", round(RY, 112, 8.4), RX + 11, RX + 14.6, { round: true }), D(Array.from({ length: 6 }, (_, i) => at([RX + 14.6, RY + 6.7 * Math.cos(i * 1.047 + 0.5), 112 + 6.7 * Math.sin(i * 1.047 + 0.5)])), { size: 0.4 }));
  o.push(prism("x", round(RY, 112, 5), RX + 14.6, 19, { round: true }));
  o.push(can(RX, RY, 5, 122, 126, { crease: "lo" }, 26), can(RX, RY, 3.6, 126, 129, { crease: "lo" }, 6));
  o.push(prism("y", [[-41, 122], [-36.6, 122], [-36.6, 139.6], [-41, 139.6]], RY - 5, RY - 2.4, {}));
  return o.join("");
}
// the drop spout over the store tank, painted after the stream so the stream leaves from inside it
const spout = () => [can(24, RY, 4.6, A.SPOUT, 96, { crease: "lo" }), can(24, RY, 6, 96, 102, { crease: "lo" }), can(24, RY, 8, 102, 120, { crease: "lo", inner: L(k.sideArc(24, RY, 8, 116.5, P, 24), { tone: "faint" }) }, 30), can(24, RY, 4, 120, 123, { crease: "lo" }, 6)].join("");
const flagFront = () => prism("y", [[-41, 122], [-36.6, 122], [-36.6, 139.6], [-41, 139.6]], RY + 2.4, RY + 5, {}) + prism("y", round(A.HX, A.HZ, 1.9, 14), RY + 5, RY + 6.6, { round: true });
function storeFront() {
  const o = [post(118, 35, 12, 73), rimBar(115.5, -32.5, 5.5, 65, 73), rimBar(7, 32.5, 114, 5.5, 73)];
  o.push(D([at([10, 35.2, 77]), at([118.2, 35.2, 77]), at([118.2, -35.2, 77])], { size: 0.45 }));
  // scale: one tick for each 5 boxes, a long one for each 20
  const ticks = [[], []];
  for (let n = 5; n < 80; n += 5) { const big = n % 20 === 0; ticks[big ? 1 : 0].push(k.segment([16, 39.6, A.lev(n)], [16 + (big ? 12 : 3.6), 39.6, A.lev(n)], P)); }
  o.push(prism("y", [[16, 11], [28, 11], [28, 72], [16, 72]], 38, 39.6, { tone: "mid", inner: L(ticks[0].join(""), { tone: "lo" }) + L(ticks[1].join(""), { tone: "mid" }) }));
  // draw-off tap and the ward's basin
  o.push(S(k.cylinder(137, 8, 16, 0, 7, P, 44, 0.6), { tone: "mid", inner: L(k.sideArc(137, 8, 16, 3.5, P, 28), { tone: "faint" }) }), L(k.ring(137, 8, 13.4, 7, P, 40), { tone: "lo" }));
  o.push(`<path style="fill:var(--anatomy-lit);fill-opacity:.2" d="${k.ring(137, 8, 13.4, 7, P, 40)}"/><path data-part="ripple" class="iso-line" data-tone="lit" d="${k.ring(134, 8, 5, 7, P, 24)}"/>`);
  o.push(prism("x", round(8, 27, 6.4), 121, 123.6, { round: true }), prism("x", round(8, 27, 3), 123.6, 132, { round: true }));
  o.push(`<path style="fill:var(--anatomy-lit);fill-opacity:.55" d="${A.stream(134, 8, 1.5, 7, 21)}"/>`);
  o.push(can(134, 8, 2.6, 19, 23), can(134, 8, 4, 23, 31, { crease: "lo" }), can(134, 8, 1.6, 31, 35), S(k.slabOf(slab(125.5, 6, 17, 4, 2), 35, 2.4, P, 4, 0.3), { tone: "hi" }));
  return o.join("");
}
const rider = () => prism("y", [[23, 0], [27.5, -3], [37, -3], [37, 3], [27.5, 3]], 39.6, 43, { tone: "hi", lit: true }) + prism("y", round(32.5, 0, 1.9, 14), 43, 45.4, { round: true, tone: "hi" });

const ball = () => k.solidSvg(G.sphereOf([0, 0, 0], 8, P), { tone: "hi", lit: true });
const water = k.sideArc(0, 0, 7.75, -2, P, 30);
const o0 = at([0, 0, 0]);
const pts = [...water.matchAll(/[ML](-?[\d.]+) (-?[\d.]+)/g)].map((m) => [+m[1], +m[2]]);
pts.sort((a, b) => a[0] - b[0]);
const end = pts[pts.length - 1], dry = k.pathOf([[pts[0][0] - 6, pts[0][1]], ...pts, [end[0] + 6, end[1]], [end[0] + 6, o0[1] - 40], [pts[0][0] - 6, o0[1] - 40]], true);
const b0 = A.ballAt(START.n), z0 = A.lev(START.n), shift = k.translateAlong(P, b0);

const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A reorder machine. A supplier tank on a stand feeds a store tank through a gate valve. A ball floats on the stock. Its arm turns a shaft, and the arm's forked tail moves up a rod as the stock sinks. At the set point the tail meets a collar, lifts the rod, tips up a purchase order flag and opens the gate. A lower collar shuts the gate when the store is full. A tap lets the ward use stock all the time.",
  body: [
    base(), depotBack(), liquid("depot", A.DEPOT, 133, "hi", [0.1, 0.06, 0.12]), depotFront(), stand(),
    `<g data-part="tip">${can(RX, RY, 1.7, 36, 46)}</g>`, guide(), storeBack(),
    `<g data-part="linkage">${A.linkage(START.n, START.set, 0.7)}</g>`, lugFront(), valve(),
    `<g data-part="flag">${A.flag(Math.PI / 2, 0.7)}</g>`, flagFront(),
    `<g data-part="ball-low" transform="${shift}">${ball()}</g>`,
    liquid("store", A.STORE, z0, "lit", [0.3, 0.17, 0.26]),
    `<g data-part="splash" opacity="0" transform="${k.translateAlong(P, [0, 0, 0])}">${L(k.ring(24, RY, 5, 0, P, 24) + k.ring(24, RY, 8.5, 0, P, 30), { tone: "lit" })}</g>`,
    `<path data-part="stream" style="fill:var(--anatomy-lit);fill-opacity:.55" d=""/>`, spout(),
    `<g data-part="arm">${A.floatArm(START.n)}</g>`, armHub(),
    `<g data-part="ball-top" transform="${shift}"><clipPath id="op-dry"><path d="${dry}"/></clipPath><g clip-path="url(#op-dry)">${ball()}</g>${L(water, { tone: "lit", free: true })}</g>`,
    storeFront(),
    `<g data-part="rider" transform="${k.translateAlong(P, [0, 0, A.lev(START.set)])}">${rider()}</g>`,
  ],
});

const live = `
const k = window.Iso;
const P = ${JSON.stringify(P)};
${shared}
const part = (n) => svg.querySelector('[data-part="' + n + '"]');
const tip = part("tip"), link = part("linkage"), flagG = part("flag"), arm = part("arm"), low = part("ball-low"), dry = part("ball-top"), rider = part("rider"), splash = part("splash"), fall = part("stream"), ripple = part("ripple");
const pool = (name) => { const g = svg.querySelector('[data-liquid="' + name + '"]'); return Object.fromEntries([...g.children].map((c) => [c.dataset.f, c])); };
const store = pool("store"), depot = pool("depot");
const pour = (g, T, z0, z1) => { const b = box(T, z0, z1); g.top.setAttribute("d", b.top); g.edge.setAttribute("d", b.top); g.front.setAttribute("d", b.front); g.right.setAttribute("d", b.right); };
const still = matchMedia("(prefers-reduced-motion: reduce)");
const MIN = 30, MAX = 60, USE = 4.6, FILL = 17;
let set = 40, shown = 40, n = 38, lift = 0, rate = 0, open = false, supply = 133, head = SPOUT, foot = SPOUT;
let up = 0, spin = 0, touring = !still.matches, visible = false, frame = 0, last = 0, age = 0, drop = 0, done = false;
const plan = [40, 52, 32]; let turn = 0, said = "";
const state = () => open ? "refilling" : tailZ(n) - tailZ(shown) > 0.02 ? "order raised" : "enough";
function draw() {
  const z = lev(n), b = ballAt(n), move = translateAlong(P, b);
  link.innerHTML = linkage(n, shown, lift); arm.innerHTML = floatArm(n); flagG.innerHTML = flag(up, lift);
  tip.setAttribute("transform", translateAlong(P, [0, 0, lift]));
  low.setAttribute("transform", move); dry.setAttribute("transform", move);
  rider.setAttribute("transform", translateAlong(P, [0, 0, lev(shown)]));
  pour(store, STORE, FLOOR, z); pour(depot, DEPOT, 104, supply);
  fall.setAttribute("d", stream(24, RY, 2.7, foot, head));
  const wet = foot <= z + 0.5 && head > foot + 0.4;
  splash.setAttribute("opacity", wet ? 1 : 0); splash.setAttribute("transform", translateAlong(P, [0, 0, z]));
  ripple.setAttribute("d", ring(134, 8, 2.5 + (age * 3.2) % 6, 7, P, 24));
  const text = "gloves " + Math.round(n) + " boxes \\u00b7 reorder at " + set + " \\u00b7 " + state();
  if (readout.textContent !== text) readout.textContent = text;
  const say = "Reorder at " + set + " boxes, " + state();
  if (say !== said) { said = say; stage.setAttribute("aria-valuenow", set); stage.setAttribute("aria-valuetext", say); }
}
function step(dt) {
  age += dt;
  shown += (set - shown) * (1 - Math.exp(-dt / 0.16));
  const z = lev(n), wet = foot <= z + 0.4 && head > foot + 0.4;
  n = Math.min(80, Math.max(12, n - USE * dt + (wet ? FILL * dt : 0)));
  const push = tailZ(n) - tailZ(shown);
  if (!open && push >= TRIP) open = true;
  if (open && n >= FULL - 0.4) { open = false; if (touring) { turn++; set = plan[turn % plan.length]; } else done = true; }
  const cap = tailZ(n) - tailZ(NEAR_FULL) + LIFT;
  const want = open ? Math.min(LIFT, cap) : Math.max(0, push);
  rate += ((want - lift) * 420 - rate * 34) * dt; lift += rate * dt;
  if (!open && lift < push) { lift = push; rate = 0; }
  if (open && lift > cap) { lift = cap; rate = Math.min(0, rate); }
  if (lift < 0) { lift = 0; rate = 0; }
  const stand = open || push > 0.1 ? Math.PI / 2 : 0;
  spin += ((stand - up) * 95 - spin * 13) * dt; up += spin * dt;
  if (up < 0) { up = 0; spin = 0; } if (up > Math.PI / 2 + 0.06) spin *= 0.6;
  // the stream has a top and a bottom, both falling
  const surface = lev(n), pouring = open && lift > TRIP;
  drop = Math.min(140, drop + 260 * dt);
  if (pouring) { if (head < SPOUT) { head = foot = SPOUT; drop = 20; } foot = foot <= surface + 0.5 ? surface : Math.max(surface, foot - drop * dt); }
  else if (head > surface + 0.1) { if (head === SPOUT) drop = 20; head = Math.max(surface, head - drop * dt); foot = Math.min(foot, head); foot = foot <= surface + 0.5 ? surface : Math.max(surface, foot - drop * dt); }
  else { head = foot = surface; }
  supply += pouring ? -4.2 * dt : (133 - supply) * (1 - Math.exp(-dt / 2.6));
}
function rest() { shown = set; n = set - 2; lift = tailZ(n) - tailZ(set); up = Math.PI / 2; open = false; head = foot = lev(n); draw(); }
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 20) : 1 / 60; last = now;
  for (let i = 0; i < 5; i++) step(dt / 5);
  draw();
  // after a choice: one full refill, then rest
  frame = visible && !(done && lift < 0.02 && up < 0.02 && head <= lev(n) + 0.1) ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (still.matches) { rest(); return; } if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const go = (v) => { set = Math.min(MAX, Math.max(MIN, Math.round(v))); touring = done = false; run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); go(MIN + (MAX - MIN) * Math.min(1, Math.max(0, ((e.clientX - b.left) / b.width - 0.12) / 0.76))); });
stage.addEventListener("keydown", (e) => { const v = { ArrowRight: set + 2, ArrowUp: set + 2, ArrowLeft: set - 2, ArrowDown: set - 2, PageUp: set + 10, PageDown: set - 10, Home: MIN, End: MAX }[e.key]; if (v === undefined) return; e.preventDefault(); go(v); });
n = 38; lift = tailZ(38) - tailZ(40); up = Math.PI / 2; head = foot = lev(n); draw();
`;

export default {
  fig: "Fig 1", title: "Reorder machine", hint: "Hover, tap or arrow keys: move the reorder level", readout: "gloves 38 boxes · reorder at 40 · order raised",
  keys: [{ mark: "lit", label: "Stock on the shelf, its float, and the reorder collar you can move" }, { mark: "raised", label: "Rod, order flag and gate: the purchase order" }, { mark: "flat", label: "Raised tank: the supplier. Tap: the ward using stock" }],
  caption: "The float follows the stock. As it sinks, the forked tail of its arm climbs the rod. At the reorder level the tail meets the collar, lifts the rod and tips the order flag. The ward keeps using stock while the order is on its way, so the gate opens a little later: that gap is the supplier's lead time. A second collar shuts the gate when the store is full, so nobody orders twice.",
  stage: `role="slider" aria-label="Reorder machine: arrow keys move the reorder level" aria-valuemin="30" aria-valuemax="60" aria-valuenow="40" aria-valuetext="Reorder at 40 boxes, order raised"`,
  svg, live,
};

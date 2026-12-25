// The rotary card file: one drum, five tabbed groups. The front card is the one you read, and a cam wheel on the same axle
// raises a flag when somebody else can read that group too. The key drops the flag for every group.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";

const WIDTH = 640, HEIGHT = 430;
const PLATE = { x: -78, y: -52, w: 168, d: 118, r: 8 };
const AX_Z = 60;                                    // axle height
const R0 = 15, R1 = 53, HALF = 36;                  // card: inner radius, outer radius, half width
const CARDS = 40, STEP = 360 / CARDS, PER = 8;      // five groups of eight cards
const READ = 97, FLOP = 40;                         // angle of the card you read, and how far the next one falls forward
const TAB_AT = [-27, -13.5, 0, 13.5, 27], TAB_W = 12, TAB_H = 6;
const BAR_Z = 122.5;
const SHARED = [1, 0, 1, 1, 0];
const CAM_X = 51.5, CAM_T = 3, CAM_HI = 25, CAM_LO = 14.5, ROLLER = 2.6;
const PIVOT = [44, 0, 109.3], ROD_X = 53, ARM = 34;

const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [-48, -10, 127], [76, 0, 132]], WIDTH, HEIGHT, { pad: 24, azimuth: 57 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const alongX = (x, y = 0, z = AX_Z) => G.frameOf([x, y, z], [1, 0, 0], [0, 1, 0], [0, 0, 1]);

/* ---------- shared with the live script: plain functions, no closures except P and the constants handed over ---------- */
// A thin plate cut from any outline, lying in the plane of u and v, t thick along n. Its face toward the viewer is drawn last.
function plate(o, u, v, n, pts, t, { tone = "hi", lit = false, inner = "", smooth = false } = {}) {
  const V = view(P);
  const world = ([a, b], c) => [0, 1, 2].map((i) => o[i] + u[i] * a + v[i] * b + n[i] * c);
  const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  const front = dot(n, V) > 0 ? t : 0, back = t - front, nf = n.map((c) => c * (front ? 1 : -1));
  const F = pts.map((p) => iso(world(p, front), P)), B = pts.map((p) => iso(world(p, back), P));
  let area = 0; pts.forEach(([a, b], i) => { const [c, d] = pts[(i + 1) % pts.length]; area += a * d - b * c; });
  const sign = area > 0 ? 1 : -1, rim = ["", "", "", "", ""], seen = [];
  let fill = "", edge = "";
  pts.forEach((p, i) => {
    const j = (i + 1) % pts.length, q = pts[j], a = (q[1] - p[1]) * sign, b = -(q[0] - p[0]) * sign, len = Math.hypot(a, b) || 1;
    const m = [0, 1, 2].map((c) => (u[c] * a + v[c] * b) / len);
    seen.push(dot(m, V) > 1e-6);
    if (!seen[i]) return;
    const d = pathOf([F[i], F[j], B[j], B[i]], true);
    rim[toneAt(m)] += d; fill += d; edge += pathOf([B[i], B[j]]);
  });
  pts.forEach((p, i) => {
    const h = (i + pts.length - 1) % pts.length;
    const sharp = !smooth && Math.abs(Math.atan2(pts[(i + 1) % pts.length][1] - p[1], pts[(i + 1) % pts.length][0] - p[0]) - Math.atan2(p[1] - pts[h][1], p[0] - pts[h][0])) > 0.5;
    if (seen[i] !== seen[h] || (seen[i] && sharp)) edge += pathOf([F[i], B[i]]);
  });
  const face = pathOf(F, true);
  const shade = (d, i) => !d ? "" : i === 4 ? '<path class="iso-top" d="' + d + '"/>' : '<path class="iso-shade" data-shade="' + i + '" d="' + d + '"/>';
  return '<g class="iso-solid"' + (lit ? ' data-lit=""' : "") + '><path class="iso-fill" d="' + fill + face + '"/>' + rim.map(shade).join("") + shade(face, toneAt(nf)) + inner
    + '<path class="iso-line iso-edge" data-tone="' + tone + '" d="' + edge + face + '"/></g>';
}
function view(P) { const c = cameraOf(P); return [c.cosA * c.cosE, c.sinA * c.cosE, c.sinE]; }
function toneAt(n) { if (n[2] > 0.72) return 4; const c = cameraOf(P); return Math.min(3, Math.max(0, Math.floor(((n[1] * c.cosA - n[0] * c.sinA + 1) / 2 + Math.max(0, n[2]) * 0.2) * 4))); }

// Where a card stands. raw: its angle on the drum, 0 = the reading place. The card just past it falls forward and opens the gap.
function lean(raw) {
  const d = ((raw % 360) + 540) % 360 - 180;
  if (d >= 0) return READ + d;
  const t = Math.min(1, -d / STEP), s = t * t * (3 - 2 * t);
  return READ + d - FLOP * s * Math.max(0, 1 - Math.max(0, -d - STEP) / (180 - STEP));
}
// Card outline in card space: u along the axle, r away from it. Tabs stand in five places so all of them stay readable.
function cardPath(tab) {
  const w = HALF, c = 2.4, out = tab < 0 ? [[-w, R0], [w, R0]] : [[-w, R0], [-16.5, R0], [-16.5, R0 + 4], [-11.5, R0 + 4], [-11.5, R0], [11.5, R0], [11.5, R0 + 4], [16.5, R0 + 4], [16.5, R0], [w, R0]];
  const arc = (x, y, from) => { for (let i = 0; i <= 3; i++) { const a = (from + i * 30) * Math.PI / 180; out.push([x + c * Math.cos(a), y + c * Math.sin(a)]); } };
  arc(w - c, R1 - c, 0);
  if (tab >= 0) { const x = TAB_AT[tab], h = TAB_W / 2; out.push([x + h, R1], [x + h - 1.4, R1 + TAB_H - 1], [x + h - 2.6, R1 + TAB_H], [x - h + 2.6, R1 + TAB_H], [x - h + 1.4, R1 + TAB_H - 1], [x - h, R1]); }
  arc(-w + c, R1 - c, 90);
  return out;
}
// What is printed on each group's first card
function print(group) {
  const line = (a, b, r) => [[a, r], [b, r]], round = (x, y, q, n = 14) => Array.from({ length: n + 1 }, (_, i) => [x + q * Math.cos(i / n * 6.2832), y + q * Math.sin(i / n * 6.2832)]);
  const box = (x, y, w, h) => [[x, y], [x + w, y], [x + w, y + h], [x, y + h], [x, y]];
  const pill = (x, y, l, q) => [...Array.from({ length: 9 }, (_, i) => [x + l + q * Math.cos((-90 + i * 22.5) * 0.017453), y + q * Math.sin((-90 + i * 22.5) * 0.017453)]), ...Array.from({ length: 9 }, (_, i) => [x + q * Math.cos((90 + i * 22.5) * 0.017453), y + q * Math.sin((90 + i * 22.5) * 0.017453)]), [x + l, y - q]];
  const rows = (a, list, r, gap) => list.map((b, i) => line(a, b, r - i * gap));
  const head = [line(-31, 31, 47.5)], title = line(-31, [-14, -10, -6, -8, -8][group], 50);
  const body = [
    [box(-31, 25, 19, 19), line(-31, -12, 39.5), [[-24.7, 25], [-24.7, 39.5]], [[-18.4, 25], [-18.4, 39.5]], line(-31, -12, 32.2), [[-17, 28.4], [-15.4, 26.8], [-12.9, 30.2]], ...rows(-5, [30, 24, 28, 12], 43, 5.6)],
    [box(-31, 25, 32, 19), [[-28, 29], [-22, 33], [-17, 31], [-11, 38], [-5, 36], [-1.5, 41]], line(-31, 1, 34.5), ...rows(8, [30, 26, 30, 20], 43, 5.6)],
    [pill(-26, 41, 9, 3.2), [[-21.5, 37.8], [-21.5, 44.2]], round(-21.5, 29.5, 4.4), line(-25.9, -17.1, 29.5), ...rows(-7, [22, 14], 42.6, 4.4), ...rows(-7, [18, 10], 31, 4.4), round(28, 40.4, 2.2, 10), round(28, 29, 2.2, 10)],
    [[[-31, 44], [-6, 44], [-6, 31], [-20, 31], [-25, 26.5], [-25, 31], [-31, 31], [-31, 44]], ...rows(-27, [-10, -14], 40, 4.6), round(5, 36.5, 4.6), round(16.5, 36.5, 4.6), round(28, 36.5, 4.6), [[26, 36.4], [27.6, 34.6], [30.4, 38.4]], line(1, 31, 27)],
    [[[-29, 43], [-18, 43]], [[-29, 39], [-18, 39]], [[-29, 43], [-24.5, 43], [-22, 41], [-22, 37.4], [-24.5, 35.4], [-29, 35.4], [-20, 26]], ...rows(-9, [12, 8, 14], 42.6, 4.8), ...[[23, 31], [25, 31], [22, 31]].map(([a, b], i) => line(a, b, 42.6 - i * 4.8)), line(-9, 31, 29.4), line(20, 31, 26)],
  ][group];
  return [title, ...head, ...body];
}
const cardPoint = (u, r, a) => iso([u, Math.cos(a) * r, AX_Z + Math.sin(a) * r], P);
// Everything that turns, as markup, for a drum standing at stop s (0..5, one per group)
function cards(s, chosen) {
  const V = view(P), look = Math.atan2(V[2], V[1]), all = [];
  for (let i = 0; i < CARDS; i++) {
    const a = lean(i * STEP - s * PER * STEP) * Math.PI / 180;
    let off = Math.abs(((a - look) % 6.283185 + 9.424778) % 6.283185 - 3.141593);
    all.push([off, a, i]);
  }
  all.sort((p, q) => q[0] - p[0]);
  let far = "", near = "";
  for (const [off, a, i] of all) {
    const tab = i % PER ? -1 : i / PER, lit = tab === chosen && tab >= 0;
    const back = [-Math.sin(a), Math.cos(a)];                                // normal on the side of growing angle
    const seesBack = back[0] * V[1] + back[1] * V[2] > 0, sign = seesBack ? 1 : -1, thick = lit ? 1.1 : 0.7;
    const place = (u, r, out) => iso([u, Math.cos(a) * r + back[0] * sign * out, AX_Z + Math.sin(a) * r + back[1] * sign * out], P);
    const pts = cardPath(tab), F = pts.map(([u, r]) => place(u, r, thick / 2)), B = pts.map(([u, r]) => place(u, r, -thick / 2));
    const face = pathOf(F, true), tone = lit ? 4 : toneAt([0, back[0] * sign, back[1] * sign]);
    // the paper's edge: the +x end and, when it faces us, the outer end
    const e = tab < 0 ? 1 : 9, outer = Math.cos(a) * V[1] + Math.sin(a) * V[2] > 0, run = outer ? [...pts.keys()].slice(e) : [e, e + 1];
    const rim = pathOf([...run.map((j) => F[j]), ...[...run].reverse().map((j) => B[j])], true);
    let ink = "";
    if (tab >= 0 && !seesBack && a > 0.7 && a < 2.4) ink = '<path class="iso-line" data-free="" data-tone="' + (lit ? "hi" : "mid") + '" d="' + print(tab).map((l) => pathOf(l.map(([u, r]) => place(u, r, thick / 2)))).join("") + '"/>';
    const svg = '<g class="iso-solid"' + (lit ? ' data-lit=""' : "") + '><path class="iso-fill" d="' + rim + '"/><path class="iso-shade" data-shade="1" d="' + rim + '"/><path class="iso-fill" d="' + face + '"/><path class="' + (tone === 4 ? 'iso-top"' : 'iso-shade" data-shade="' + tone + '"') + ' d="' + face + '"/>' + ink
      + '<path class="iso-line iso-edge" data-tone="' + (lit ? 'lit" style="stroke-width:1.2px' : tab >= 0 ? "hi" : "mid") + '" d="' + rim + face + '"/></g>';
    if (off > Math.PI / 2) far += svg; else near += svg;
  }
  return [far, near];
}
// Cam radius under the follower: high for a shared group, low for a private one, with a ramp between
function camRadius(turn) {
  const t = ((turn % 5) + 5) % 5, i = Math.round(t) % 5, d = t - Math.round(t), next = (i + (d > 0 ? 1 : 4)) % 5;
  const m = Math.min(1, Math.max(0, (Math.abs(d) - 0.36) / 0.28)), e = m * m * (3 - 2 * m);
  return CAM_LO + (CAM_HI - CAM_LO) * (SHARED[i] + (SHARED[next] - SHARED[i]) * e);
}
function cam(s) {
  const pts = Array.from({ length: 120 }, (_, i) => { const a = i / 120 * 360, r = camRadius((a - 90) / 72 + s); return [Math.cos(a * Math.PI / 180) * r, Math.sin(a * Math.PI / 180) * r]; });
  const holes = [0, 1, 2, 3, 4].map((g) => { const a = (90 + (g - s) * 72) * Math.PI / 180, q = 11.2; return pathOf(Array.from({ length: 12 }, (_, i) => iso([CAM_X + CAM_T, Math.cos(a) * q + 1.5 * Math.cos(i * 0.5236), AX_Z + Math.sin(a) * q + 1.5 * Math.sin(i * 0.5236)], P)), true); }).join("");
  return plate([CAM_X, 0, AX_Z], [0, 1, 0], [0, 0, 1], [1, 0, 0], pts, CAM_T, { tone: "mid", smooth: true, inner: lineSvg(holes, { tone: "lo" }) });
}
// Pointer and grip marks on the knob, which turn with the drum
function knobFace(s) {
  const x = 72.5, mark = (g, r0, r1) => { const a = (90 + g * 72 - s * 72) * Math.PI / 180; return pathOf([iso([x, Math.cos(a) * r0, AX_Z + Math.sin(a) * r0], P), iso([x, Math.cos(a) * r1, AX_Z + Math.sin(a) * r1], P)]); };
  return lineSvg([0, 1, 2, 3, 4].map((g) => mark(g, 9, 11.4)).join(""), { tone: "mid" });
}
function grips(s, x0, x1, r, count) {
  const V = view(P); let d = "";
  for (let i = 0; i < count; i++) { const a = i / count * 6.283185 - s * 1.256637, c = Math.cos(a), n = Math.sin(a); if (c * V[1] + n * V[2] > 0.12) d += pathOf([iso([x0, c * r, AX_Z + n * r], P), iso([x1, c * r, AX_Z + n * r], P)]); }
  return lineSvg(d, { tone: "lo" });
}
// Follower: a roller on the cam, a sleeve, and the rod that the key can let drop into the sleeve
function follower(rc, lock) {
  const z = AX_Z + rc + ROLLER, low = AX_Z + CAM_LO + ROLLER, top = low + (z - low) * (1 - lock) + 27;
  const ringPts = (r, x) => Array.from({ length: 28 }, (_, i) => [Math.cos(i / 28 * 6.283185) * r, Math.sin(i / 28 * 6.283185) * r]);
  const roller = plate([ROD_X - 1.5, 0, z], [0, 1, 0], [0, 0, 1], [1, 0, 0], ringPts(ROLLER), 3, { tone: "mid", smooth: true });
  const pin = plate([ROD_X + 1.5, 0, z], [0, 1, 0], [0, 0, 1], [1, 0, 0], ringPts(1), 0.9, { tone: "mid", smooth: true });
  const sleeve = solidSvg(cylinder(ROD_X, 0, 2.5, z + 1.6, 11, P, 20), { tone: "mid" });
  const rod = solidSvg(cylinder(ROD_X, 0, 1.25, z + 12.6, Math.max(0.4, top - z - 12.6), P, 16), { tone: "mid", crease: "none" });
  return [roller + pin + sleeve, rod, top];
}
function arm(top) {
  const a = Math.asin(Math.max(-0.7, Math.min(0.7, (top - PIVOT[2]) / (ROD_X - PIVOT[0])))) , u = [Math.cos(a), 0, Math.sin(a)], v = [-Math.sin(a), 0, Math.cos(a)], n = [0, 1, 0];
  const beam = [[0, -1.7], [ARM - 9, -1], [ARM - 9, 1], [0, 1.7]];
  const flag = [[ARM - 14, -1.4], [ARM + 3, -1.4], [ARM - 1, 4.4], [ARM + 3, 10.2], [ARM - 14, 10.2]];
  const disc = Array.from({ length: 24 }, (_, i) => [Math.cos(i / 24 * 6.283185) * 2.6, Math.sin(i / 24 * 6.283185) * 2.6]);
  const pin = Array.from({ length: 16 }, (_, i) => [ROD_X - PIVOT[0] + Math.cos(i / 16 * 6.283185) * 1.1, Math.sin(i / 16 * 6.283185) * 1.1]);
  const o = PIVOT, forward = (d) => [o[0], o[1] + d, o[2]];
  return plate(forward(-0.6), u, v, n, flag, 0.8, { tone: "hi" }) + plate(forward(0.2), u, v, n, beam, 1.4, { tone: "hi" })
    + plate(forward(1.6), u, v, n, disc, 1.2, { tone: "mid", smooth: true }) + plate(forward(1.6), u, v, n, pin, 0.9, { tone: "mid", smooth: true });
}
// Index clip that slides along the bar to the open tab
function clip(x) {
  const y = -8, z = BAR_Z;
  return plate([x, y, z], [1, 0, 0], [0, 0, 1], [0, 1, 0], [[-4.6, 5.4], [-4.6, 0.6], [0, -2.6], [4.6, 0.6], [4.6, 5.4]], 1.2, { tone: "hi" }) + solidSvg(slabOf({ x: x - 4.6, y: -14, w: 9.2, d: 7.2, r: 0.8 }, z + 5.4, 1.1, P, 2), { tone: "hi" });
}
const tabX = (s) => { const t = ((s % 5) + 5) % 5, i = Math.floor(t), f = t - i, e = f * f * (3 - 2 * f); return TAB_AT[i] + (TAB_AT[(i + 1) % 5] - TAB_AT[i]) * e; };
// Key in its lock: the bow turns a quarter
const LOCK = { x: 62, y: 28, w: 24, d: 26, h: 13 };
function key(turn) {
  const a = (-33 + turn * 90) * Math.PI / 180, u = [Math.cos(a), Math.sin(a), 0], n = [-Math.sin(a), Math.cos(a), 0], cx = LOCK.x + LOCK.w / 2, cy = LOCK.y + LOCK.d / 2, z = LOCK.h + 2.4;
  const loop = (r, q) => Array.from({ length: 36 }, (_, i) => [Math.cos(i / 36 * 6.283185) * r, q + Math.sin(i / 36 * 6.283185) * r]);
  const V = view(P), side = n[0] * V[0] + n[1] * V[1] > 0 ? 1 : 0, w = ([p, q], c) => [cx + u[0] * p + n[0] * c, cy + u[1] * p + n[1] * c, z + q];
  const hole = loop(3.4, 11.5).map((p) => iso(w(p, side ? 0.8 : -0.8), P));
  return plate([cx - n[0] * 0.8, cy - n[1] * 0.8, z], u, [0, 0, 1], n, [[-1.5, 0], [1.5, 0], [1.5, 5.6], [-1.5, 5.6]], 1.6, { tone: "hi" })
    + plate([cx - n[0] * 0.8, cy - n[1] * 0.8, z], u, [0, 0, 1], n, loop(6.6, 11.5), 1.6, { tone: "hi", smooth: true, inner: '<path class="iso-fill" d="' + pathOf(hole, true) + '"/>' + lineSvg(pathOf(hole, true), { tone: "hi" }) });
}
const SHARE_FNS = [plate, view, toneAt, lean, cardPath, print, cards, camRadius, cam, knobFace, grips, follower, arm, clip, key];
/* ---------- */

// the build runs the same functions through a small scope that has the kit's names
const scope = (() => {
  const body = `const {iso,pathOf,cameraOf,solidSvg,lineSvg,cylinder,slabOf}=k;${consts()};${SHARE_FNS.map((f) => f.toString()).join("\n")};const tabX=${tabX.toString()};return {${SHARE_FNS.map((f) => f.name).join(",")},tabX};`;
  return new Function("k", "P", body)(k, P);
})();
function consts() {
  return `const AX_Z=${AX_Z},R0=${R0},R1=${R1},HALF=${HALF},CARDS=${CARDS},STEP=${STEP},PER=${PER},READ=${READ},FLOP=${FLOP},TAB_AT=${JSON.stringify(TAB_AT)},TAB_W=${TAB_W},TAB_H=${TAB_H},BAR_Z=${BAR_Z},SHARED=${JSON.stringify(SHARED)},CAM_X=${CAM_X},CAM_T=${CAM_T},CAM_HI=${CAM_HI},CAM_LO=${CAM_LO},ROLLER=${ROLLER},PIVOT=${JSON.stringify(PIVOT)},ROD_X=${ROD_X},ARM=${ARM},LOCK=${JSON.stringify(LOCK)}`;
}

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 20))) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 11);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // drip tray under the drum
  const well = slab(-36, -30, 72, 52, 4);
  o.push(L(k.planOutline(well, 0, P, 6), { tone: "lo" }), L(k.planOutline(k.insetPlan(well, 2.4), 0, P, 6), { tone: "faint" }), D(k.dotGrid(-28, -24, 15, 11, 4, 0, P), { size: 0.4, tone: "lo" }));
  return o.join("");
}
// blank cards waiting to be filled, a pen, and the name plate
function desk() {
  const o = [];
  const tray = slab(-58, 30, 62, 26, 2.5);
  o.push(S(k.slabOf(tray, 0, 2, P, 4, 0.5), { tone: "mid" }));
  o.push(S(k.slabOf(slab(-58, 30, 62, 3, 1.2), 2, 5, P, 3, 0.3), { tone: "mid" }), S(k.slabOf(slab(-58, 30, 3, 26, 1.2), 2, 5, P, 3, 0.3), { tone: "mid" }));
  [0, 1, 2, 3, 4].forEach((i) => o.push(S(k.slabOf(slab(-54 + (i % 2) * 0.7, 34 + (i % 3) * 0.4, 52, 18, 1.5), 2 + i * 0.75, 0.62, P, 2), { tone: "lo", crease: "none" })));
  const z = 2 + 4 * 0.75 + 0.62;
  o.push(L(k.lineOnTop([-50, 37.5], [-8, 37.5], z, P) + [41, 44.5, 48].map((y, i) => k.lineOnTop([-50, y], [[-20, -28, -24][i], y], z, P)).join(""), { tone: "faint", free: true }));
  o.push(L(k.lineOnTop([-13, 44.5], [-7, 44.5], z, P) + k.lineOnTop([-10, 41.5], [-10, 47.5], z, P), { tone: "mid", free: true }));
  o.push(S(k.slabOf(slab(1, 30, 3, 26, 1.2), 2, 5, P, 3, 0.3), { tone: "mid" }));
  const tag = slab(14, 48, 26, 12.5, 2);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.5), 0.8, P), { tone: "faint" }), k.faceTextSvg(k.topMatrix([27, 56.4], 0.8, P, "x"), "MINE", { size: 6, tone: "mid", anchor: "middle" }));
  // pen on two rests
  const F = G.frameOf([12, 40, 3.4], [1, 0, 0], [0, 1, 0], [0, 0, 1]);
  for (const x of [17, 40]) o.push(S(k.slabOf(slab(x, 36.6, 3, 6.8, 1), 0, 1.6, P, 3), { tone: "mid", crease: "none" }));
  o.push(S(G.solidOf([[0, 1.7], [22, 1.7]], F, P), { tone: "mid", inner: L(G.arcOf(F, 1.4, 1.7, P), { tone: "faint" }) }), S(G.solidOf([[22, 1.95], [35, 1.95]], F, P), { tone: "mid", inner: L(G.arcOf(F, 24, 1.95, P), { tone: "faint" }) }), S(G.solidOf([[35, 1.4], [40, 0.35]], F, P), { tone: "mid" }));
  return o.join("");
}
const HULL = [[-24, 5], [24, 5], ...Array.from({ length: 13 }, (_, i) => { const a = (-8 + i * 16.33) * Math.PI / 180; return [Math.cos(a) * 10, AX_Z + Math.sin(a) * 10]; })];
const windowOf = (x) => [[-13.6, 13], [13.6, 13], [6.6, 42], [-6.6, 42]].map(([y, z]) => at([x, y, z]));
function stand(x) {
  const o = [S(k.slabOf(slab(x - 4, -28, 12, 56, 2.5), 0, 5, P, 4, 0.6), { tone: "mid" })];
  o.push(D([[x + 6, -24], [x + 6, 24], [x - 2, 24], [x - 2, -24]].map(([a, b]) => at([a, b, 5])), { size: 0.45 }));
  const F = G.frameOf([x, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, 1]);
  const pocket = k.pathOf(windowOf(x + 4), true);
  o.push(S(G.prismOf(F, HULL, 0, 4, P), { tone: "mid", inner: `<path class="iso-shade" data-shade="1" d="${pocket}"/>` + L(pocket, { tone: "lo" }) }));
  o.push(D([[-18, 11], [18, 11]].map(([y, z]) => at([x + 4, y, z])), { size: 0.45 }));
  return o.join("");
}
const mast = (x) => S(k.slabOf(slab(x, -13, 4, 5, 1), 52, BAR_Z - 52, P, 3), { tone: "mid" });
function bar() {
  const plan = slab(-46, -14, 92, 6, 1.6);
  const o = [S(k.slabOf(plan, BAR_Z, 5, P, 4, 0.6), { tone: "mid" })];
  const face = plan.y + plan.d, t = k.sideTicks(-34, 34, 1.6875, 4, face, BAR_Z + 5, [1, 1.9], P);
  o.push(L(t.minor, { tone: "faint" }), L(t.major, { tone: "lo" }), D([at([-43, -11, BAR_Z + 5]), at([43, -11, BAR_Z + 5])], { size: 0.5 }));
  return o.join("");
}
const flange = (x) => S(G.disc(0, 1.6, 18, alongX(x), P), { tone: "mid", inner: L(G.circleOf(alongX(x), 1.6, 14.5, P), { tone: "faint" }) });
const drum = () => S(G.disc(-36, 36, 13.4, alongX(0), P), { tone: "mid", inner: L([-24, -14, 14, 24].map((s) => G.arcOf(alongX(0), s, 13.4, P)).join(""), { tone: "faint" }) });
const knob = (x) => S(G.solidOf([[0, 6.4], [3, 6.4], [3, 13], [4, 14], [13.6, 14], [14.6, 13], [14.6, 12.6]], alongX(x), P), { tone: "mid" });
function lockBlock() {
  const o = [S(k.slabOf(LOCK_PLAN, 0, LOCK.h, P, 5, 0.8), { tone: "mid", inner: L(k.sideSeam(LOCK_PLAN, 3.4, P, 5), { tone: "faint" }) })];
  const cx = LOCK.x + LOCK.w / 2, cy = LOCK.y + LOCK.d / 2;
  o.push(D(k.corners(LOCK_PLAN, 3.4).map(([x, y]) => at([x, y, LOCK.h])), { size: 0.45 }));
  o.push(S(k.cylinder(cx, cy, 8.4, LOCK.h, 1.2, P, 36), { tone: "mid" }), S(k.cylinder(cx, cy, 5.6, LOCK.h + 1.2, 1.2, P, 32), { tone: "mid" }));
  const t = k.radialTicks(cx, cy, 8, 4, 1, LOCK.h + 1.2, [1.6, 1.6], P);
  o.push(L(t.major, { tone: "mid" }));
  return o.join("");
}
const LOCK_PLAN = { x: LOCK.x, y: LOCK.y, w: LOCK.w, d: LOCK.d, r: 3 };
// covered channel that carries the key's pull to the follower
function duct() {
  const o = [], a = slab(51, -30, 27, 11, 2), b = slab(67, -30, 11, 60, 2);
  o.push(S(k.slabOf(a, 0, 3, P, 4, 0.4), { tone: "mid" }), S(k.slabOf(b, 0, 3, P, 4, 0.4), { tone: "mid" }));
  o.push(`<path class="iso-top" d="${k.onTop([[67.4, -29], [70, -29], [70, -20], [67.4, -20]], 3, P, true)}"/>`);
  o.push(L([-12, 6].map((y) => k.lineOnTop([67, y], [78, y], 3, P)).join(""), { tone: "lo" }));
  o.push(D([[54, -24.5], [72.5, -24.5], [72.5, -9], [72.5, 9], [72.5, 23]].map(([x, y]) => at([x, y, 3])), { size: 0.5 }));
  return o.join("");
}
// guide on the right mast: keeps the rod upright
function guide() {
  const o = [S(k.slabOf(slab(43, -13, 13, 17, 1.6), 90.5, 3, P, 3, 0.4), { tone: "mid" }), D([at([46, -10, 93.5]), at([53, -10, 93.5])], { size: 0.4 })];
  o.push(S(k.cylinder(ROD_X, 0, 2.7, 93.5, 1.6, P, 20), { tone: "mid" }));
  return o.join("");
}
const pivotPost = () => S(k.slabOf(slab(41.6, -8, 4.8, 7.4, 1), PIVOT[2] - 2.6, 5.2, P, 3), { tone: "mid" });
const axleEnd = () => S(G.disc(0, 6, 8.2, alongX(48), P), { tone: "mid" });

const START = 2, [far0, near0] = scope.cards(START, START);
const f0 = scope.follower(scope.camRadius(START), 0);
const g = (name, body) => `<g data-part="${name}">${body}</g>`;
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A desktop rotary card file with a knob on each side. Forty cards in five tabbed groups stand on a drum: visits, records, medicines, check-ins and payments. Turning the drum brings one group's first card upright under a bar. A cam wheel on the same axle lifts a small flag when a clinic can also read that group. A key on the base drops the flag for every group.",
  body: [
    base(),
    knob(-63), stand(-48), mast(-44), flange(-39),
    g("far", far0), drum(), g("near", near0),
    flange(37.4), mast(40), bar(), g("clip", scope.clip(scope.tabX(START))), pivotPost(), stand(44), axleEnd(), duct(),
    g("cam", scope.cam(START)), g("roller", f0[0]), guide(), g("rod", f0[1]), g("arm", scope.arm(f0[2])),
    knob(58), g("grips", scope.grips(START, 62, 71.6, 14, 34)), L(G.circleOf(alongX(58), 14.6, 8.4, P), { tone: "lo" }), D([at([72.6, 0, AX_Z])], { size: 0.7 }), g("face", scope.knobFace(START)),
    desk(), lockBlock(), g("key", scope.key(0)),
  ],
});

const live = `
const P = ${JSON.stringify(P)};
${consts()};
${SHARE_FNS.map((f) => f.toString()).join("\n")}
const tabX = ${tabX.toString()};
const part = (n) => svg.querySelector('[data-part="' + n + '"]');
const el = Object.fromEntries(["far", "near", "clip", "cam", "roller", "rod", "arm", "grips", "face", "key"].map((n) => [n, part(n)]));
const still = matchMedia("(prefers-reduced-motion: reduce)");
const NAMES = ["visits", "records", "medicines", "check-ins", "payments"];
let goal = ${START}, locked = false, pos = ${START}, rate = 0, lock = 0;       // goal may run past 5: the drum is round
let touring = !still.matches, visible = false, frame = 0, last = 0, clock = 0, idle = 0;
const TOUR = [[2, 0], [2, 1], [2, 0], [3, 0], [4, 0], [5, 0], [6, 0]];            // the key is tried once, on medicines
const mod = (n) => ((n % 5) + 5) % 5;
const shown = { pos: null, lock: null, text: "" };
function say() {
  const n = mod(Math.round(pos));
  const who = !SHARED[n] ? "only you" : lock > 0.5 ? "sharing off, only you" : "shared with 1 clinic";
  return NAMES[n] + " · " + who;
}
function draw() {
  const chosen = mod(Math.round(pos));
  if (shown.pos !== pos) {
    const c = cards(pos, chosen);
    el.far.innerHTML = c[0]; el.near.innerHTML = c[1];
    el.clip.innerHTML = clip(tabX(pos)); el.cam.innerHTML = cam(pos); el.grips.innerHTML = grips(pos, 62, 71.6, 14, 34); el.face.innerHTML = knobFace(pos);
  }
  if (shown.lock !== lock) el.key.innerHTML = key(lock);
  if (shown.pos !== pos || shown.lock !== lock) { const f = follower(camRadius(pos), lock); el.roller.innerHTML = f[0]; el.rod.innerHTML = f[1]; el.arm.innerHTML = arm(f[2]); }
  shown.pos = pos; shown.lock = lock;
  const text = say();
  if (text !== shown.text) { shown.text = text; readout.textContent = text; stage.setAttribute("aria-valuenow", chosen); stage.setAttribute("aria-valuetext", text.replace(" · ", ": ")); }
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  if (touring) {
    clock += dt;
    const n = Math.floor(clock / 2.1), lap = Math.floor(n / TOUR.length), [stop, k] = TOUR[n % TOUR.length];
    goal = stop + lap * 5; locked = Boolean(k);
  }
  if (still.matches) { pos = goal; rate = 0; lock = locked ? 1 : 0; }
  else {
    for (let i = 0; i < 4; i++) { const h = dt / 4; rate += ((goal - pos) * 46 - rate * 13.2) * h; pos += rate * h; }
    if (Math.abs(goal - pos) < 0.0015 && Math.abs(rate) < 0.004) { pos = goal; rate = 0; }
    const want = locked ? 1 : 0; lock = Math.abs(want - lock) < 0.004 ? want : lock + (want - lock) * (1 - Math.exp(-dt / 0.13));
  }
  draw();
  const rest = !touring && pos === goal && lock === (locked ? 1 : 0);
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const hold = () => {
  touring = false; clearTimeout(idle);
  idle = setTimeout(() => {                                                       // carry on from the card that is open, key back at sharing
    if (still.matches) return;
    const at = mod(Math.round(goal)), n = [5, 6, 0, 3, 4][at];
    const turns = Math.round((goal - TOUR[n][0]) / 5); pos -= turns * 5; goal -= turns * 5; shown.pos = null;
    clock = n * 2.1; touring = true; run();
  }, 4200);
};
// the nearest way round to a group
const go = (n) => { const d = mod(n - goal); goal += d > 2.5 ? d - 5 : d; hold(); run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
let over = -1;
stage.addEventListener("pointermove", (e) => {
  const b = svg.getBoundingClientRect(), n = Math.min(4, Math.max(0, Math.floor(((e.clientX - b.left) / b.width - 0.1) / 0.8 * 5)));
  if (n !== over || touring) { over = n; go(n); }
});
stage.addEventListener("pointerleave", () => { over = -1; });
const turnKey = () => { locked = !locked; hold(); run(); };
stage.addEventListener("click", turnKey);
stage.addEventListener("keydown", (e) => {
  const now = mod(Math.round(goal));
  if (e.key === " " || e.key === "Enter") { e.preventDefault(); if (!e.repeat) turnKey(); return; }
  const n = { ArrowRight: now + 1, ArrowUp: now + 1, ArrowLeft: now - 1, ArrowDown: now - 1, Home: 0, End: 4 }[e.key];
  if (n === undefined) return;
  e.preventDefault(); go(n);
});
draw();
`;

export default {
  fig: "Fig 1", title: "Rotary card file", hint: "Hover or arrows: turn · Click: key", readout: "medicines · shared with 1 clinic",
  keys: [{ mark: "lit", label: "Open card: the part of your record you are reading" }, { mark: "raised", label: "Cam wheel and flag: up when a clinic can read it too" }, { mark: "flat", label: "Key: switches all sharing off" }],
  caption: "One file holds five kinds of card: visits, records, medicines, check-ins and payments. The wheel beside the drum carries the patient's own choices. It lifts the flag only for groups a clinic may read, so reading a card always shows who else can. Turning the key drops the flag for every group, and the cards stay where they are.",
  stage: `role="slider" aria-label="Rotary card file: arrow keys turn to the next group, Enter turns the sharing key" aria-valuemin="0" aria-valuemax="4" aria-valuenow="2" aria-valuetext="medicines: shared with 1 clinic"`,
  svg, live,
};

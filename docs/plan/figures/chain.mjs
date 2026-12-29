// Ganged levers: one master lever turns a cross-shaft. Six branch levers sit loose on that shaft.
// A closed clutch ties a branch lever to the shaft, so it follows head office exactly.
// An open clutch leaves it free, but only between two stop pins.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";

const WIDTH = 640, HEIGHT = 424;
const PLATE = { x: -153, y: -52, w: 312, d: 112, r: 8 };
const ZS = 36;                                   // height of the shaft
const HQ = -141, FIRST = -97, PITCH = 38;        // x where each station starts
const LAST = FIRST + PITCH * 6;                  // x of the end bearing
const BALL = 87, BALL_HQ = 97;                   // radius at which the knobs sit

const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [HQ + 15, -40, ZS + BALL_HQ], [HQ + 15, 30, ZS + BALL_HQ], [LAST, -30, 100]], WIDTH, HEIGHT, { pad: 24, azimuth: 62 });

// Runs at build time and again in the page, so the still picture and the moving one are the same parts.
const shared = String.raw`
const ZS = ${ZS}, HQ = ${HQ}, FIRST = ${FIRST}, PITCH = ${PITCH}, BALL = ${BALL}, BALL_HQ = ${BALL_HQ};
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s);
const at = (p) => k.iso(p, P);
const cam = k.cameraOf(P), VIEW = [cam.cosA * cam.cosE, cam.sinA * cam.cosE, cam.sinE];
const LEN = Math.hypot(1, 1.2), LIGHT = [-cam.sinA / LEN, cam.cosA / LEN, 1.2 / LEN];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const band = (s) => (s < 0 ? 0 : s < 0.2 ? 1 : s < 0.42 ? 2 : s < 0.62 ? 3 : 4);
const face = (pts) => { let a = 0; for (let i = 0; i < pts.length; i++) { const p = pts[i], q = pts[(i + 1) % pts.length]; a += p[0] * q[1] - q[0] * p[1]; } return k.pathOf(a < 0 ? [...pts].reverse() : pts, true); };
// A prism on any axis: outline in (u, v), pushed along a from s0 to s1. The outline may be hollow, like an arc.
function prism(o, a, u, v, poly, s0, s1) {
  const n = poly.length, put = (s, [x, y]) => at([0, 1, 2].map((i) => o[i] + a[i] * s + u[i] * x + v[i] * y));
  const lo = poly.map((q) => put(s0, q)), hi = poly.map((q) => put(s1, q)), tones = ["", "", "", "", ""], seen = [], shade = [];
  const front = dot(a, VIEW) > 0, cap = front ? hi : lo, far = front ? lo : hi;
  for (let j = 0; j < n; j++) {
    const [x0, y0] = poly[j], [x1, y1] = poly[(j + 1) % n], m = Math.hypot(x1 - x0, y1 - y0) || 1;
    const nrm = [0, 1, 2].map((i) => (u[i] * (y1 - y0) - v[i] * (x1 - x0)) / m);
    seen.push(dot(nrm, VIEW) > 1e-6);
    shade.push(seen[j] ? band(dot(nrm, LIGHT)) : -1);
  }
  // neighbouring side strips of one tone become one shape
  const from = Math.max(0, shade.findIndex((b, j) => b !== shade[(j - 1 + n) % n]));
  for (let i = 0; i < n;) {
    const b = shade[(from + i) % n], a0 = i; while (i < n && shade[(from + i) % n] === b) i++;
    if (b < 0) continue;
    const ids = Array.from({ length: i - a0 + 1 }, (_, m) => (from + a0 + m) % n);
    tones[b] += face([...ids.map((m) => lo[m]), ...ids.reverse().map((m) => hi[m])]);
  }
  const sides = tones.join(""), top = face(cap);
  const run = (want, pts) => { let d = "", from = seen.findIndex((s, j) => s === want && seen[(j - 1 + n) % n] !== want); if (from < 0) return seen[0] === want ? k.pathOf(pts, true) : ""; let line = null; for (let i = 0; i <= n; i++) { const j = (from + i) % n; if (i < n && seen[j] === want) { (line ??= [pts[j]]).push(pts[(j + 1) % n]); } else if (line) { d += k.pathOf(line); line = null; } } return d; };
  let edge = run(false, cap) + run(true, far), crease = run(true, cap);
  for (let j = 0; j < n; j++) {
    const i = (j - 1 + n) % n, p = poly[i], q = poly[j], r = poly[(j + 1) % n];
    if (seen[i] !== seen[j]) edge += k.pathOf([lo[j], hi[j]]);
    else if (seen[j] && Math.abs(Math.atan2((q[0] - p[0]) * (r[1] - q[1]) - (q[1] - p[1]) * (r[0] - q[0]), (q[0] - p[0]) * (r[0] - q[0]) + (q[1] - p[1]) * (r[1] - q[1]))) > 0.5) crease += k.pathOf([lo[j], hi[j]]);
  }
  const nc = front ? a : a.map((c) => -c), b = band(dot(nc, LIGHT));
  return { fill: sides + top, outline: edge, crease, top: tones[4] + (b === 4 ? top : ""), shades: tones.slice(0, 4).map((d, i) => d + (i === b ? top : "")) };
}
const circle = (r, n, y = 0, z = 0) => Array.from({ length: n }, (_, i) => [y + r * Math.cos(i / n * Math.PI * 2), z + r * Math.sin(i / n * Math.PI * 2)]);
const X = [1, 0, 0], Y = [0, 1, 0], Z = [0, 0, 1];
const along = (poly, x0, x1) => prism([0, 0, ZS], X, Y, Z, poly, x0, x1);          // anything on the shaft, outline in (y, z from the shaft)
const disc = (x0, x1, r, n = 28) => along(circle(r, n), x0, x1);
const polar = (r, a, t = 0) => [Math.sin(a) * r + Math.cos(a) * t, Math.cos(a) * r - Math.sin(a) * t];   // a leans toward the reader, t is across
const spot = (x, r, a, t = 0) => { const [y, z] = polar(r, a, t); return at([x, y, ZS + z]); };
const RAD = Math.PI / 180;
const angleOf = (v) => (10 - v) * 3.4 * RAD;     // 0 to 20 percent is 68 degrees of travel
const SHAFT = 4.2, HUB = 18, OPEN = 6.5;         // the lever hub ends at 18, an open sleeve stands 6.5 away
const STOPS = [5, 15], NUDGE = 5.2 * RAD;        // free range in percent, pin sits half a blade further out

// a length of the splined shaft, turned by a
const shaft = (x0, x1, a) => x1 - x0 < 0.3 ? "" : S(disc(x0, x1, SHAFT, 20), { tone: "hi", crease: "none", inner: L([0, 1, 2, 3, 4].map((i) => a + i * Math.PI * 0.4).filter((t) => { const [y, z] = polar(1, t); return y * VIEW[1] + z * VIEW[2] > 0.12; }).map((t) => k.pathOf([spot(x0, SHAFT, t), spot(x1, SHAFT, t)])).join(""), { tone: "lo" }) });
const rail = (x0, x1) => x1 - x0 < 0.3 ? "" : S(prism([0, 25, 9], X, Y, Z, circle(2, 16), x0, x1), { tone: "mid", crease: "none" });
// a stop pin: out = 0 is flush with the quadrant, 1 is across the lever's path
function pin(u, v, side, out) {
  const [y, z] = polar(61, angleOf(v) + side * NUDGE);
  return out < 0.03 ? "" : S(prism([0, y, ZS + z], X, Y, Z, circle(1.9, 14), u + 10.4, u + 10.4 + out * 8), { tone: "hi" });
}
function blade(u, a, hq) {
  const r0 = hq ? 12.3 : 10.3, r1 = hq ? 80 : 72, t = [Math.cos(a), -Math.sin(a)], ax = [0, Math.sin(a), Math.cos(a)], o = [];
  const lit = hq, x0 = u + (hq ? 12 : 12.6), x1 = u + (hq ? 17 : 16.6), w = hq ? 5.4 : 4.4;
  o.push(S(along([polar(r0, a, -w), polar(r0, a, w), polar(r1, a, w * 0.66), polar(r1, a, -w * 0.66)], x0, x1), { tone: "hi", lit, crease: "lo" }));
  o.push(L(face([spot(x1, 16, a, -w * 0.5), spot(x1, 16, a, w * 0.5), spot(x1, r1 - 26, a, w * 0.38), spot(x1, r1 - 26, a, -w * 0.38)]), { tone: "faint" }));
  if (hq) {                                       // hand latch, held to the master blade by two clips
    for (const r of [46, 70]) o.push(S(along([polar(r, a, 3.6), polar(r, a, 7), polar(r + 3, a, 7), polar(r + 3, a, 3.6)], x0 + 1, x1 - 1), { tone: "mid" }));
    o.push(S(along([polar(42, a, 6.4), polar(42, a, 8.4), polar(77, a, 8.4), polar(77, a, 6.4)], x0 + 0.8, x1 - 0.8), { tone: "hi", lit }));
  }
  o.push(S(prism([(x0 + x1) / 2, 0, ZS], ax, X, [0, t[0], t[1]], circle(hq ? 4.4 : 3.6, 18), r1, r1 + (hq ? 8 : 7)), { tone: "hi", lit }));
  return o.join("");
}
// the loose half: slots in the hub face, seen while the clutch stands open
const slots = (u, a, gap) => gap < 0.6 ? "" : [0, 1, 2].map((i) => a + i * Math.PI * 2 / 3).map((t) => '<path class="iso-shade" data-shade="0" d="' + face([spot(u + HUB, 5.4, t, -2), spot(u + HUB, 5.4, t, 2), spot(u + HUB, 8.6, t, 2), spot(u + HUB, 8.6, t, -2)]) + '"/>').join("");
// shaft and clutch dogs between the hub and the sleeve
function dogs(u, gap, a) {
  const x1 = u + HUB + gap, x0 = Math.max(u + HUB, x1 - 3.6), far = [], near = [];
  if (gap > 0.3) for (let i = 0; i < 3; i++) {
    const t = a + i * Math.PI * 2 / 3, [y, z] = polar(1, t);
    (y * VIEW[1] + z * VIEW[2] > 0 ? near : far).push(S(along([polar(5, t, -1.7), polar(5, t, 1.7), polar(8.4, t, 1.7), polar(8.4, t, -1.7)], x0, x1), { tone: "hi" }));
  }
  return far.join("") + shaft(u + HUB, x1, a) + near.join("");
}
const wait = (c, from, to) => { const t = Math.min(1, Math.max(0, (c - from) / (to - from))); return t * t * (3 - 2 * t); };
// c runs 0 (open) to 1 (closed): stop pins go in, the lever lines up with the shaft, the sleeve slides home
const phases = (c) => ({ out: 1 - wait(c, 0, 0.22), line: wait(c, 0.18, 0.74), gap: OPEN * (1 - wait(c, 0.74, 1)) });
`;
const make = new Function("k", "P", `${shared}\nreturn { prism, along, disc, circle, polar, spot, angleOf, shaft, rail, pin, blade, slots, dogs, phases, face, STOPS, NUDGE, HUB, OPEN, SHAFT, RAD };`);
const F = make(k, P);
const { along, disc, circle, polar, spot, angleOf, RAD } = F;

const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const START = [10, [0, 0, 1, 0, 1, 0], [10, 10, 14, 10, 6, 10]];      // cap, open clutches, each branch's own cap
const U = [0, 1, 2, 3, 4, 5].map((i) => FIRST + i * PITCH);

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth([...k.corners(PLATE, 20), [3, PLATE.y + PLATE.d - 20]])) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 24), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 24), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 6, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 6), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 4.5), 0, P, 6), { tone: "lo" }));
  const screws = k.corners(PLATE, 10.5);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.1, 0, P, 14)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // name plates along the front: HQ, then one to six pips
  const row = (x, w) => { const p = slab(x, 40, w, 11, 1.6); return S(k.slabOf(p, 0, 0.9, P, 3), { tone: "lo" }) + L(k.planOutline(k.insetPlan(p, 1.4), 0.9, P, 3), { tone: "faint" }); };
  o.push(row(HQ + 4, 25), k.faceTextSvg(k.topMatrix([HQ + 16.5, 48.4], 0.9, P, "x"), "HQ", { size: 7.4, tone: "hi", anchor: "middle" }));
  U.forEach((u, i) => { o.push(row(u + 5, 25)); o.push(D(Array.from({ length: i + 1 }, (_, j) => at([u + 17.5 + (j - i / 2) * 3.6, 45.5, 0.9])), { size: 1.15, tone: "hi" })); });
  return o.join("");
}
// a bearing: foot, body with a round head, bore ring, oil cup
function bearing(u, tone = "mid") {
  const body = [[15, -ZS + 4], ...Array.from({ length: 13 }, (_, i) => { const a = (-10 + i * 200 / 12) * RAD; return [13 * Math.cos(a), 13 * Math.sin(a)]; }), [-15, -ZS + 4]];
  return S(k.slabOf(slab(u - 2, -21, 11, 42, 2), 0, 4, P, 3, 0.5), { tone }) + D([-18, 18].map((y) => at([u + 3.5, y, 4])), { size: 0.6 })
    + S(along(body, u, u + 7), { tone, inner: L(k.pathOf([at([u + 7, -14.6, 9]), at([u + 7, 14.6, 9])]), { tone: "faint" }) })
    + S(k.cylinder(u + 3.5, 0, 2.2, ZS + 12.6, 3, P, 16), { tone });
}
const bracket = (u) => S(k.slabOf(slab(u + 0.5, 20.6, 6, 8.8, 1.4), 0, 12.4, P, 3, 0.4), { tone: "mid" });
// the scale each lever reads against: a mounting disc, two arms, an arc with 21 ticks
function quadrant(u, r0, r1, stops) {
  const x0 = u + 7, x1 = u + 9.6, a0 = -40 * RAD, a1 = 40 * RAD, o = [], n = 28;
  for (const s of [-30, 30]) o.push(S(along([polar(11, s * RAD, -2.6), polar(11, s * RAD, 2.6), polar(r0 + 0.6, s * RAD, 2.2), polar(r0 + 0.6, s * RAD, -2.2)], x0, x1), { tone: "mid" }));
  o.push(S(disc(x0, x1, 11.6, 26), { tone: "mid" }));
  const arc = [...Array.from({ length: n + 1 }, (_, i) => polar(r1, a1 + (a0 - a1) * i / n)), ...Array.from({ length: n + 1 }, (_, i) => polar(r0, a0 + (a1 - a0) * i / n))];
  o.push(S(along(arc, x0, x1), { tone: "mid", crease: "lo" }));
  const tick = (v, len) => k.pathOf([spot(x1, r1, angleOf(v)), spot(x1, r1 - len, angleOf(v))]);
  o.push(L(Array.from({ length: 21 }, (_, v) => v % 5 ? tick(v, 2.6) : "").join(""), { tone: "lo" }), L([0, 5, 10, 15, 20].map((v) => tick(v, r1 - r0)).join(""), { tone: "mid" }));
  if (stops) for (const [v, s] of [[F.STOPS[1], -1], [F.STOPS[0], 1]]) { const [y, z] = polar(61, angleOf(v) + s * F.NUDGE); o.push(S(F.prism([0, y, ZS + z], [1, 0, 0], [0, 1, 0], [0, 0, 1], circle(2.9, 16), x1, x1 + 0.8), { tone: "mid" })); }
  return o.join("");
}
const knob = (u, r, big, lit) => S(G.sphereOf([u + (big ? 14.5 : 14.6), 0, ZS + r], big ? 9 : 7.4, P, { steps: 32 }), { tone: big || lit ? "lit" : "hi" });
// the sliding half of the clutch, built with its near face at x = 0: ring, strap with its fork arm, ring, then the slider on the rail
function sleeve() {
  const arm = [[7.6, -8], [18.6, -22], [28, -22], [28, -19], [11.4, -4]];
  const ribs = k.pathOf([]) + Array.from({ length: 22 }, (_, i) => (i / 22) * Math.PI * 2).filter((t) => { const [y, z] = polar(1, t); return y * 0.765 + z * 0.5 > 0.14; }).map((t) => k.pathOf([spot(5.6, 10.2, t), spot(9, 10.2, t)])).join("");
  return S(disc(0, 3, 10.2), { tone: "hi" })
    + S(disc(3, 5.6, 12.2, 30), { tone: "mid" })
    + S(k.slabOf(slab(0.6, 20.6, 7.4, 8.8, 1.4), 4.6, 8.8, P, 3, 0.4), { tone: "mid" })
    + S(along(arm, 3, 5.6), { tone: "mid", crease: "lo" })
    + S(disc(5.6, 9, 10.2), { tone: "hi", inner: L(ribs, { tone: "lo" }) }) + L(k.pathOf(circle(7, 24).map(([y, z]) => at([9, y, ZS + z])), true), { tone: "faint" })
    + S(k.cylinder(4.3, 25, 3, 13.4, 4.4, P, 20), { tone: "hi" });
}
const move = (x) => k.translateAlong(P, [x, 0, 0]);
// Parts that repeat are written once and reused. The page swaps each <use> for a real copy.
const once = new Map();
const again = (name, html, x) => { if (!once.has(name)) { once.set(name, x); return `<g id="ch-${name}">${html()}</g>`; } return `<use href="#ch-${name}" transform="${move(x - once.get(name))}"/>`; };
const ballAt = (r, a) => { const [y, z] = polar(r, a); return k.translateAlong(P, [0, y, z - r]); };

function hq() {
  const a = angleOf(START[0]), u = HQ;
  return [bearing(u), quadrant(u, 61, 73, false), F.shaft(u + 9.6, u + 11, a), S(disc(u + 11, u + 18.6, 12.6, 32), { tone: "hi", lit: true }),
    `<g data-hq="blade">${F.blade(u, a, true)}</g>`, `<g data-hq="ball" transform="${ballAt(BALL_HQ, a)}">${knob(u, BALL_HQ, true)}</g>`,
    S(disc(u + 18.6, u + 22, 8, 26), { tone: "hi", lit: true }), `<g data-hq="shaft">${F.shaft(u + 22, FIRST, a)}</g>`].join("");
}
function branch(i) {
  const u = U[i], open = START[1][i], g = F.phases(open ? 0 : 1), a = angleOf(START[0]), own = open ? angleOf(START[2][i]) : a, s = u + F.HUB + g.gap;
  const G1 = (name, html, extra = "") => `<g data-b="${i}" data-n="${name}"${extra}>${html}</g>`;
  return [again("bearing", () => bearing(u) + bracket(u), u), again("quadrant", () => quadrant(u, 56, 66, true), u), G1("stub", again("stub", () => F.shaft(u + 9.6, u + 11, a), u)),
    G1("high", open ? again("high", () => F.pin(u, F.STOPS[1], -1, g.out), u) : ""), again("hub", () => S(disc(u + 11, u + F.HUB, 10.6), { tone: "hi" }), u),
    G1("lever", open ? F.slots(u, own, g.gap) + F.blade(u, own, false) : again("blade", () => F.blade(u, own, false), u)), G1("ball", again(open ? "free" : "held", () => knob(u, BALL, false, !open), u), ` transform="${ballAt(BALL, own)}"`),
    G1("low", open ? again("low", () => F.pin(u, F.STOPS[0], 1, g.out), u) : ""), G1("gap", again(open ? "gap-open" : "gap", () => F.rail(u + 7, s + 0.6) + F.dogs(u, g.gap, a), u)),
    G1("sleeve", again("sleeve", sleeve, 0), ` transform="${move(s)}"`), G1("after", again(open ? "after-open" : "after", () => F.shaft(s + 9, u + PITCH, a) + F.rail(s + 8, u + PITCH), u))].join("");
}
const end = () => again("bearing", null, LAST) + S(disc(LAST + 7, LAST + 10, 7.4, 26), { tone: "mid" }) + S(disc(LAST + 10, LAST + 13.4, 4.8, 6), { tone: "hi" });

const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A row of seven levers on one cross-shaft. The big one is the head office lever and it turns the shaft. Four branch levers have their clutch closed and lean at the same angle as the head office lever. Two have their clutch open, show a gap on the shaft, and rest at their own angle between two stop pins.",
  body: [base(), hq(), ...U.map((_, i) => branch(i)), end()],
});

const live = `
const k = { iso, pathOf, solidSvg, lineSvg, cameraOf };
const P = ${JSON.stringify(P)};
${shared}
svg.querySelectorAll("use").forEach((u) => { const g = svg.querySelector(u.getAttribute("href")).cloneNode(true); g.removeAttribute("id"); const t = u.getAttribute("transform"); if (t) g.setAttribute("transform", t); u.replaceWith(g); });
const q = (s) => svg.querySelector(s), hq = { blade: q('[data-hq="blade"]'), ball: q('[data-hq="ball"]'), shaft: q('[data-hq="shaft"]') };
const U = ${JSON.stringify(U)}, B = U.map((u, i) => Object.fromEntries([...svg.querySelectorAll('[data-b="' + i + '"]')].map((g) => [g.dataset.n, g])));
const ballAt = (r, a) => { const [y, z] = polar(r, a); return translateAlong(P, [0, y, z - r]); };
const still = matchMedia("(prefers-reduced-motion: reduce)");
// the idle tour: head office cap, open clutches, each branch's own cap
const TOUR = [
  [10, [0, 0, 1, 0, 1, 0], [10, 10, 14, 10, 6, 10]], [17, [0, 0, 1, 0, 1, 0], [10, 10, 14, 10, 6, 10]], [17, [0, 0, 1, 0, 1, 0], [10, 10, 7, 10, 6, 10]],
  [17, [0, 0, 1, 0, 0, 0], [10, 10, 7, 10, 6, 10]], [5, [0, 0, 1, 0, 0, 0], [10, 10, 7, 10, 6, 10]], [5, [0, 0, 1, 0, 1, 0], [10, 10, 7, 10, 12, 10]], [10, [0, 0, 1, 0, 1, 0], [10, 10, 14, 10, 6, 10]],
], HOLD = 2.3;
let cap = 10, open = [...TOUR[0][1]], own = [...TOUR[0][2]];
let master = 10, c = open.map((o) => 1 - o), mine = [...own], drawn = "";
let frame = 0, last = 0, clock = 0, step = 0, touring = !still.matches, visible = false;
const ease = (a, b, dt, t) => still.matches || Math.abs(b - a) < 0.01 ? b : a + (b - a) * (1 - Math.exp(-dt / t));
const memo = B.map(() => ({}));
const put = (i, name, key, html) => { if (memo[i][name] !== key) { memo[i][name] = key; B[i][name].innerHTML = html(); } };
function draw() {
  const a = angleOf(master), f = (n) => n.toFixed(3);
  if (drawn !== f(a)) { drawn = f(a); hq.blade.innerHTML = blade(HQ, a, true); hq.ball.setAttribute("transform", ballAt(BALL_HQ, a)); hq.shaft.innerHTML = shaft(HQ + 22, FIRST, a); }
  U.forEach((u, i) => {
    const g = phases(c[i]), t = angleOf(mine[i]) * (1 - g.line) + a * g.line, s = u + HUB + g.gap, turn = f(a), gap = f(g.gap);
    put(i, "stub", turn, () => shaft(u + 9.6, u + 11, a));
    put(i, "high", f(g.out), () => pin(u, STOPS[1], -1, g.out)); put(i, "low", f(g.out), () => pin(u, STOPS[0], 1, g.out));
    put(i, "lever", f(t) + (g.gap < 0.6), () => slots(u, t, g.gap) + blade(u, t, false));
    B[i].ball.setAttribute("transform", ballAt(BALL, t));
    B[i].ball.querySelector(".iso-edge").dataset.tone = g.gap < 0.2 ? "lit" : "hi";
    put(i, "gap", turn + gap, () => rail(u + 7, s + 0.6) + dogs(u, g.gap, a));
    B[i].sleeve.setAttribute("transform", translateAlong(P, [s, 0, 0]));
    put(i, "after", turn + gap, () => shaft(s + 9, u + PITCH, a) + rail(s + 8, u + PITCH));
  });
  const n = c.filter((x) => x > 0.97).length, v = Math.round(master), text = n + " of 6 branches follow \\u00b7 discount cap " + v + "%";
  if (readout.textContent !== text) readout.textContent = text;
  // which branches are free can change while the count stays the same, so this has its own check
  const free = c.map((x, i) => x > 0.97 ? 0 : i + 1).filter(Boolean), spoken = "Discount cap " + v + " percent, " + n + " of 6 branches follow" + (free.length ? ", free: branch " + free.join(", ") : "");
  if (stage.getAttribute("aria-valuetext") !== spoken) { stage.setAttribute("aria-valuenow", v); stage.setAttribute("aria-valuetext", spoken); }
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 24) : 1 / 60; last = now;
  if (touring) { clock += dt; const n = Math.floor(clock / HOLD) % TOUR.length; if (n !== step) { step = n; cap = TOUR[n][0]; open = [...TOUR[n][1]]; own = [...TOUR[n][2]]; } }
  master = ease(master, cap, dt, 0.24);
  mine = mine.map((v, i) => ease(v, own[i], dt, 0.26));
  c = c.map((v, i) => { const to = 1 - open[i]; return still.matches ? to : v < to ? Math.min(to, v + dt / 1.1) : Math.max(to, v - dt / 1.1); });
  draw();
  const rest = !touring && master === cap && c.every((v, i) => v === 1 - open[i]) && mine.every((v, i) => v === own[i]);
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const hand = () => { touring = false; run(); };
const setCap = (v) => { cap = Math.min(20, Math.max(0, Math.round(v))); hand(); };
const flip = (i) => { open[i] = 1 - open[i]; if (open[i]) own[i] = Math.min(STOPS[1], Math.max(STOPS[0], own[i] === 10 ? (cap > 10 ? 7 : 13) : own[i])); hand(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
const place = (e) => { const b = svg.getBoundingClientRect(), v = svg.viewBox.baseVal; return [(e.clientX - b.left) / b.width * v.width, (e.clientY - b.top) / b.height * v.height]; };
stage.addEventListener("pointermove", (e) => { if (e.pointerType === "touch") return; const y = place(e)[1] / svg.viewBox.baseVal.height, v = Math.round((0.8 - y) / 0.6 * 20); const to = Math.min(20, Math.max(0, v)); if (to !== cap || touring) setCap(to); });
stage.addEventListener("click", (e) => {
  const [x, y] = place(e), gap = (u, r) => { const h = at([u, 0, ZS - 20]), t = at([u, 0, ZS + r]), f = Math.min(1, Math.max(0, (y - h[1]) / (t[1] - h[1]))); return Math.hypot(x - h[0], y - h[1] - (t[1] - h[1]) * f); };
  const near = U.map((u) => gap(u + 18, BALL)), best = near.indexOf(Math.min(...near));
  if (gap(HQ + 15, BALL_HQ) < near[best]) setCap(cap >= 15 ? 5 : cap + 5); else flip(best);
});
stage.addEventListener("keydown", (e) => {
  if (/^[1-6]$/.test(e.key)) { e.preventDefault(); flip(+e.key - 1); return; }
  const v = { ArrowRight: cap + 1, ArrowUp: cap + 1, ArrowLeft: cap - 1, ArrowDown: cap - 1, PageUp: cap + 5, PageDown: cap - 5, Home: 0, End: 20 }[e.key];
  if (v === undefined) return; e.preventDefault(); setCap(v);
});
stage.style.cursor = "pointer";
draw();
`;

export default {
  fig: "Fig 1", title: "Ganged levers", hint: "Arrow keys: master · Click: clutch", readout: "4 of 6 branches follow · discount cap 10%",
  keys: [{ mark: "lit", label: "Big lever: the rule head office sets" }, { mark: "raised", label: "Six branch levers, each with a clutch" }, { mark: "flat", label: "Two stop pins: how far a free branch may go" }],
  caption: "The big lever turns one shaft. A branch with its clutch closed is locked to the shaft and copies head office exactly. A branch with its clutch open keeps its own setting, but only between the two stop pins that head office placed. Lock it again and it first lines up, then the clutch closes.",
  stage: `role="slider" aria-label="Ganged levers: arrow keys move the head office discount cap, keys 1 to 6 lock or free a branch" aria-valuemin="0" aria-valuemax="20" aria-valuenow="10" aria-valuetext="Discount cap 10 percent, 4 of 6 branches follow, free: branch 3, 5"`,
  svg, live,
};

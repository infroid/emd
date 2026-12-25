// The consent lock: four sprung pins, one bolt bar. The bar can slide only while the waist of every pin sits level with it.
// Pins 1 to 3 (who, what, why) ride on the key. Pin 4 (until) rides on the rim of a clock wheel that has one notch.
import * as k from "./kit/iso-kit.mjs";

const WIDTH = 640, HEIGHT = 420;
const BASE = { x: -168, y: -50, w: 276, d: 82, r: 8 };
const CASE = [-86, 72], CASE_BACK = -36, CASE_Z = [4, 118];
const PIN_X = [-52, -30, -8, 36];
const FOOT = [51, 47, 54, 54];        // foot height that brings each waist level with the bar
const REST = [40, 40, 40, 46];        // foot height with nothing under it
const R = 6.5, WAIST_R = 2.4, TIP_R = 2.6;
const WAIST = [69, 76], DRIVER = 24;
const BAR = { z: 70, h: 5, front: -2.6, back: -17 };
const TRAVEL = 11;                    // how far the bar slides to draw the bolt
const COIL_TOP = 116;
const KEY_OUT = -60;
const WHEEL = { x: 36, z: 33, r: 21, y0: -6, y1: 4, notch: 8 };
const DEG = 10;                       // wheel degrees per day, so 30 days are 300 degrees

const P = k.fitProjection([...k.boxCorners(BASE, -17, 0), [-196, 0, 60], [72, CASE_BACK, 126], [CASE[0], CASE_BACK, 126]], WIDTH, HEIGHT, { pad: 24, azimuth: 60 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const f = (points, y, closed = true) => k.pathOf(points.map(([x, z]) => at([x, y, z])), closed);   // a shape in the plane of one y
const box = (x0, z0, x1, z1) => [[x0, z0], [x1, z0], [x1, z1], [x0, z1]];

// A plate standing on edge: an outline in x and z, pulled along y. Same tones and markup as the kit's solids.
// Two solids: the sides, then the near face, so the face hides what is behind it.
const yPrism = (poly, y0, y1, P, sharpest = 0.35) => {
  let area = 0;
  poly.forEach(([x, z], i) => { const [a, b] = poly[(i + 1) % poly.length]; area += x * b - a * z; });
  const ring = area < 0 ? [...poly].reverse() : poly, n = ring.length;
  const A = P.azimuth * Math.PI / 180, E = P.elevation * Math.PI / 180;
  const near = ring.map(([x, z]) => k.iso([x, y1, z], P)), far = ring.map(([x, z]) => k.iso([x, y0, z], P));
  const turn = (p) => { let s = 0; p.forEach(([x, y], i) => { const [a, b] = p[(i + 1) % p.length]; s += x * b - a * y; }); return s < 0 ? [...p].reverse() : p; };
  const face = k.pathOf(turn(near), true), shades = ["", "", "", ""], seen = [], dir = [];
  let top = "", fill = "", outline = "", crease = "", rim = "", lip = "";
  ring.forEach(([x, z], i) => {
    const [a, b] = ring[(i + 1) % n], len = Math.hypot(a - x, b - z) || 1, nx = (b - z) / len, nz = -(a - x) / len;
    dir.push(Math.atan2(nz, nx));
    seen.push(nx * Math.cos(A) * Math.cos(E) + nz * Math.sin(E) > 1e-6);
    if (!seen[i]) return;
    const quad = k.pathOf(turn([near[i], near[(i + 1) % n], far[(i + 1) % n], far[i]]), true);
    fill += quad;
    const tone = 0.5 - nx * 0.45 + nz * 0.5;
    if (tone > 0.9) top += quad; else shades[Math.max(0, Math.min(2, Math.floor(tone * 3)))] += quad;
  });
  ring.forEach((_, i) => {
    const j = (i + 1) % n, h = (i + n - 1) % n;
    if (seen[i]) { outline += k.pathOf([far[i], far[j]]); lip += k.pathOf([near[i], near[j]]); } else rim += k.pathOf([near[i], near[j]]);
    if (seen[i] !== seen[h]) outline += k.pathOf([near[i], far[i]]);
    else if (seen[i] && Math.abs(Math.atan2(Math.sin(dir[i] - dir[h]), Math.cos(dir[i] - dir[h]))) > sharpest) crease += k.pathOf([near[i], far[i]]);
  });
  return [{ fill, outline, crease, top, shades }, { fill: face, outline: rim, crease: lip, top: "", shades: ["", "", "", face] }];
};
const Y = (poly, y0, y1, style = {}, sharpest) => { const [sides, face] = yPrism(poly, y0, y1, P, sharpest), { inner, ...rest } = style; return S(sides, rest) + S(face, style); };

// ---- openings in the cut face -------------------------------------------------
let clipCount = 0;
function recess(points, depth, { back = 0, wall = 1, floor = 2, line = "mid" } = {}) {
  const id = `rc-open${clipCount++}`, d = f(points, 0);
  const zs = points.map((p) => p[1]), low = Math.min(...zs);
  return `<clipPath id="${id}"><path d="${d}"/></clipPath><g clip-path="url(#${id})"><path class="iso-shade" data-shade="${wall}" d="${d}"/>`
    + (floor === null ? "" : `<path class="iso-shade" data-shade="${floor}" d="${k.pathOf([at([-300, 0, low]), at([300, 0, low]), at([300, -depth, low]), at([-300, -depth, low])], true)}"/>`)
    + `<path class="iso-shade" data-shade="${back}" d="${f(points, -depth)}"/>${L(f(points, -depth), { tone: "faint", free: true })}</g>${L(d, { tone: line })}`;
}
// half of a round bore, open to the front
function bore(x, z0, z1, r = 7.7) {
  const strip = (a, b, shade) => `<path class="iso-shade" data-shade="${shade}" d="${f(box(x + a * r, z0, x + b * r, z1), 0)}"/>`;
  return strip(-1, -0.35, 0) + strip(-0.35, 0.4, 1) + strip(0.4, 1, 2) + L(f([[x - r, z0], [x - r, z1], [x + r, z1], [x + r, z0]], 0, false), { tone: "mid" });
}

const WINDOW = [[-74, 66], [60, 66], [60, 67], [72, 67], [72, 80], [60, 80], [60, 84], [-74, 84]];
const KEYWAY = box(CASE[0], 30, 8, 58);
const BAY = k.circleRing(WHEEL.x, WHEEL.z, 25, 72);
const STRIKE = [82, 98], POCKET = box(82, 66, 95, 81);

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(BASE, -17, 12, P)}"/>`];
  const feet = [...k.corners(BASE, 18), [-30, BASE.y + 18], [-30, BASE.y + BASE.d - 18]];
  for (const [x, y] of byDepth(feet)) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(BASE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(BASE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(BASE, 4), 0, P), { tone: "lo" }));
  const screws = k.corners(BASE, 9);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // name plate and a rule along the front
  const tag = slab(-152, 11, 44, 12, 2);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.6), 0.8, P), { tone: "faint" }));
  o.push(L([-146, -146, -146].map((x, i) => k.lineOnTop([x, 14.2 + i * 2.8], [x + [30, 22, 26][i], 14.2 + i * 2.8], 0.8, P)).join(""), { tone: "lo", free: true }));
  o.push(D([at([-112, 17, 0.8])], { size: 0.45 }));
  const rule = slab(-88, 14, 176, 7, 1);
  o.push(S(k.slabOf(rule, 0, 0.6, P, 3), { tone: "lo", crease: "none" }));
  const t = k.topTicks(rule.x + 4, rule.x + rule.w - 4, 4, 5, rule.y + 0.6, 0.6, [2, 3.6], P);
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }));
  return o.join("");
}
function lockCase() {
  const o = [];
  const sole = slab(CASE[0] - 7, CASE_BACK - 7, CASE[1] - CASE[0] + 11, 50, 3);
  o.push(S(k.slabOf(sole, 0, 4, P, 5, 0.8), { tone: "mid" }));
  o.push(D([[CASE[1] - 2, 3.5], [CASE[0] - 3.5, 3.5], [-30, 3.5], [8, 3.5]].map(([x, y]) => at([x, y, 4])), { size: 0.45 }));
  o.push(Y(box(CASE[0], CASE_Z[0], CASE[1], CASE_Z[1]), CASE_BACK, 0, { tone: "mid", crease: "lo" }));
  // right side: the mouth the bolt comes out of, and screws
  const side = (pts) => k.pathOf(pts.map(([y, z]) => at([CASE[1], y, z])), true);
  o.push(`<path class="iso-shade" data-shade="0" d="${side([[-16, 66], [0, 66], [0, 81], [-16, 81]])}"/>`, L(side([[-16, 66], [0, 66], [0, 81], [-16, 81]]), { tone: "mid" }));
  o.push(L(side([[-32, 9], [-4, 9], [-4, 58], [-32, 58]]), { tone: "faint" }), D([[-28, 13], [-8, 13], [-28, 54], [-8, 54], [-28, 100], [-8, 100]].map(([y, z]) => at([CASE[1], y, z])), { size: 0.45 }));
  // the cut face: keyway, wheel bay, window, guide bores and spring bores
  o.push(recess(KEYWAY, 7), recess(BAY, 15, { floor: null, wall: 2 }));
  for (const [i, x] of PIN_X.entries()) o.push(bore(x, i === 3 ? 57.4 : 58, 66.3));
  for (const x of PIN_X) o.push(bore(x, 83.7, 118));
  // a cap plate with cap screws
  o.push(Y(box(CASE[0], CASE_Z[1], CASE[1], CASE_Z[1] + 5), CASE_BACK, 0, { tone: "mid", crease: "lo" }));
  o.push(D([-78, -41, -19, 14, 62].map((x) => at([x, -30, CASE_Z[1] + 5])), { size: 0.5 }), D([-80, -41, -19, 14, 66].map((x) => at([x, 0, CASE_Z[1] + 2.5])), { size: 0.4 }));
  o.push(D([-80, -41, -19, 14, 66].map((x) => at([x, 0, 100])), { size: 0.4 }), D([-80, -56, -32, -8].map((x) => at([x, 0, 17])), { size: 0.4 }));
  return o.join("");
}
const plug = (x) => S(k.cylinder(x, 0, 7.4, CASE_Z[1] - 2, 9, P, 32, 0.5), { tone: "mid", inner: L(k.sideArc(x, 0, 7.4, CASE_Z[1] + 5, P, 20), { tone: "faint" }) }) + L(k.lineOnTop([x - 5.2, -5.2], [x + 5.2, 5.2], CASE_Z[1] + 7, P), { tone: "mid" });

function strike() {
  const o = [];
  o.push(S(k.slabOf(slab(79, -40, 25, 47, 2.5), 0, 4, P, 4, 0.6), { tone: "mid" }), D([[83, 3.5], [100.8, 3.5], [100.8, -36]].map(([x, y]) => at([x, y, 4])), { size: 0.45 }));
  o.push(Y(box(STRIKE[0], 4, STRIKE[1], 104), -32, 0, { tone: "mid", crease: "lo" }));
  o.push(recess(POCKET, 17));
  o.push(D([[90, 18], [90, 46], [90, 94]].map(([x, z]) => at([x, 0, z])), { size: 0.45 }), D([[-26, 14], [-6, 14], [-26, 96], [-6, 96]].map(([y, z]) => at([STRIKE[1], y, z])), { size: 0.45 }));
  return o.join("");
}

// ---- the sliding bar, bolt and draw spring (built shut, x = 0) ------------------
function barPlan() {
  const x0 = -62, x1 = 58, rb = R + 0.4, half = Math.sqrt(rb * rb - BAR.front * BAR.front), from = Math.asin(BAR.front / rb);
  const pts = [[x0, BAR.back], [x1, BAR.back], [x1, BAR.front]];
  for (const x of [...PIN_X].reverse()) {
    pts.push([x + half, BAR.front]);
    for (let i = 1; i < 14; i++) { const a = from - (i / 14) * (Math.PI + 2 * from); pts.push([x + Math.cos(a) * rb, Math.sin(a) * rb]); }
    pts.push([x - half, BAR.front]);
  }
  pts.push([x0, BAR.front]);
  return pts;
}
const bar = () => S(k.extrude(barPlan(), BAR.z, BAR.h, P, { convex: false }), { tone: "hi", crease: "mid" })
  + D([-41, -19, 14].map((x) => at([x, -12, BAR.z + BAR.h])), { size: 0.5 });
const bolt = () => Y([[52, 68], [89, 68], [92, 71], [92, 76], [89, 79], [52, 79]], -15, -0.4, { tone: "hi", crease: "mid" })
  + D([at([56, -0.4, 73.5])], { size: 0.6, tone: "hi" });
const COLLAR = -99;
const rod = () => S(k.slabOf(slab(COLLAR - 7, -11, 47, 4, 1.8), 71, 4, P, 3), { tone: "mid" });
const collar = () => Y(k.circleRing(0, 0, 6.2, 6).map(([a, b]) => [a, b]).map(([a, b]) => [COLLAR + a * 0.45, 73 + b]), -15, -3, { tone: "mid" });

// ---- pins: built with the foot at its aligned height -----------------------------
const lower = (i) => {
  const x = PIN_X[i], z = FOOT[i];
  const h = WAIST[0] - z - 3, seam = i === 3 ? "" : L(k.sideArc(x, 0, R, z + 3 + h * 0.5, P, 18), { tone: "lo" });
  return S(k.cylinder(x, 0, TIP_R, z, 3.2, P, 18), { tone: "hi", crease: "none" }) + S(k.cylinder(x, 0, R, z + 3, h, P, 32, 0.6), { tone: "hi", crease: "mid", inner: seam });
};
const upper = (i) => {
  const x = PIN_X[i], z = WAIST[1];
  return S(k.cylinder(x, 0, WAIST_R, WAIST[0], WAIST[1] - WAIST[0] + 0.2, P, 18), { tone: "hi", crease: "none" })
    + S(k.cylinder(x, 0, R, z, DRIVER, P, 32, 0.6), { tone: "hi", crease: "mid", inner: L([4, DRIVER - 4].map((up) => k.sideArc(x, 0, R, z + up, P, 18)).join(""), { tone: "lo" }) })
    + S(k.cylinder(x, 0, 2.6, z + DRIVER, 3, P, 18), { tone: "mid" });
};

// ---- the key, drawn fully in -----------------------------------------------------
const TEETH = [[3, 41], [-4.8, 54], [-11.2, 54], [-15, 57], [-19, 57], [-26.8, 47], [-33.2, 47], [-40, 56], [-44, 56], [-48.8, 51], [-55.2, 51], [-61, 57], [-88, 57]];
function key() {
  const o = [];
  const bow = [];
  for (let i = 0; i <= 40; i++) { const a = -2.62 + (i / 40) * 5.24; bow.push([-124 + 19 * Math.cos(Math.PI - a), 44.5 + 15.5 * Math.sin(Math.PI - a)]); }
  o.push(Y(bow, -3, 3, { tone: "hi", lit: true, crease: "lo" }, 0.5));
  const inset = bow.map(([x, z]) => [-124 + (x + 124) * 0.82, 44.5 + (z - 44.5) * 0.78]);
  o.push(L(f(inset, 3), { tone: "faint" }));
  const hole = k.circleRing(-137.6, 44.5, 2.2, 24);
  o.push(`<path class="iso-shade" data-shade="0" d="${f(hole, 3)}"/>`, L(f(hole, 3), { tone: "mid" }));
  o.push(k.faceTextSvg(k.sideMatrix([-122.6, 3], 42.8, P, "left"), "CONSENT", { size: 4.4, tone: "hi", anchor: "middle" }));
  o.push(Y(box(-110, 35, -91, 54), -2.4, 2.4, { tone: "hi", lit: true, crease: "lo" }));
  o.push(Y([...TEETH, [-88, 32], [0, 32], [3, 35]], -2.4, 2.4, { tone: "hi", lit: true, crease: "lo", inner: L(f([[-86, 36], [-4, 36], [-2, 37.5], [-4, 39], [-86, 39]], 2.4), { tone: "lo" }) }));
  o.push(Y(box(-93, 30, -88, 60), -4, 4, { tone: "hi", lit: true, crease: "lo" }));
  return o.join("");
}
const cradle = {
  back: () => S(k.slabOf(slab(-106, -9, 9, 18, 1.5), 0, 34.6, P, 4, 0.5), { tone: "mid" }) + S(k.slabOf(slab(-106, -9, 9, 5, 1), 34.6, 5, P, 3, 0.3), { tone: "mid" }),
  front: () => S(k.slabOf(slab(-106, 4, 9, 5, 1), 34.6, 5, P, 3, 0.3), { tone: "mid" }) + D([at([-101.5, 9, 28]), at([-101.5, 9, 8])], { size: 0.45 }),
};

// ---- the clock wheel, rebuilt as it turns ----------------------------------------
// w is measured from the bottom of the notch, along the rim. The rim falls in over 12 to 8 degrees.
const rimAt = (w, W) => { w = ((w + 180) % 360 + 360) % 360 - 180; const t = w < 0 ? (w + 13) / 4 : (22 - w) / 6; return W.r - W.notch * Math.max(0, Math.min(1, t)); };
const wheel = (days, W, DEG, P) => {
  const turn = days * DEG, polar = (deg, r) => [W.x + Math.sin(deg * Math.PI / 180) * r, W.z + Math.cos(deg * Math.PI / 180) * r];
  const at = ([x, z], y) => k.iso([x, y, z], P);
  const marks = new Set(); for (let i = 0; i < 90; i++) marks.add(i * 4 - 180); [-13, -9, 16, 22].forEach((v) => marks.add(v));
  const rim = [...marks].sort((a, b) => a - b).map((w) => polar(turn + w, rimAt(w, W)));
  const face = W.y1, tick = (d, r0, r1) => k.pathOf([at(polar(turn - d * DEG, r0), face), at(polar(turn - d * DEG, r1), face)]);
  const track = k.pathOf(Array.from({ length: 61 }, (_, i) => at(polar(turn + 19.5 + (328.8 * i) / 60, 18.5), face)));
  let minor = "", major = "";
  for (let d = 2; d <= 30; d++) if (d % 5) minor += tick(d, 18.5, 16.7); else major += tick(d, 18.5, 14.8);
  const wind = 1.6 + days / 20, coil = [];
  for (let i = 0; i <= 90; i++) { const u = i / 90; coil.push(at(polar(turn + u * wind * 360, 4.6 + u * 7), face)); }
  const post = polar(turn + wind * 360, 11.6);
  return yPrism(rim, W.y0, W.y1, P, 0.6).map((part) => k.solidSvg(part, { tone: "hi", crease: "mid" })).join("")
    + k.lineSvg(track, { tone: "lo" }) + k.lineSvg(minor, { tone: "mid" }) + k.lineSvg(major, { tone: "hi" })
    + k.lineSvg(k.pathOf(coil), { tone: "mid" }) + k.dotsSvg([at(post, face)], { size: 1.1, tone: "hi" })
    + yPrism(Array.from({ length: 28 }, (_, i) => polar(i * 360 / 28, 4.6)), face, face + 4, P, 1).map((part) => k.solidSvg(part, { tone: "mid" })).join("")
    + k.lineSvg(k.pathOf([at(polar(turn + 90, 4.6), face + 4), at(polar(turn - 90, 4.6), face + 4)]), { tone: "mid" });
};

// a vertical spring, front and back halves
const vcoil = (x, z0, z1, r, turns, P) => {
  const n = turns * 20, face = P.azimuth * Math.PI / 180, out = [[], []];
  let run = [], side = null;
  for (let i = 0; i <= n; i++) {
    const a = i / n * turns * Math.PI * 2, p = k.iso([x + Math.cos(a) * r, Math.sin(a) * r, z0 + (z1 - z0) * i / n], P), near = Math.cos(a - face) >= 0 ? 1 : 0;
    run.push(p);
    if (side !== null && near !== side) { out[side].push(k.pathOf(run)); run = [p]; }
    side = near;
  }
  if (run.length > 1) out[side].push(k.pathOf(run));
  return { back: out[0].join(""), front: out[1].join("") };
};

// What can be seen past the cut plane: left of the case, the window, the gap, the strike pocket
const SEEN = f(box(-260, 40, CASE[0], 110), 0) + f(WINDOW, 0) + f(box(CASE[1], 40, STRIKE[0], 110), 0) + f(POCKET, 0);
const down = (i) => k.translateAlong(P, [0, 0, REST[i] - FOOT[i]]);

const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A lock cut open. Four sprung pins stand in a row and hold a bolt bar shut. A key marked consent slides in from the left and lifts the first three pins: who, what and why. The fourth pin, until, stands on the rim of a clock wheel. When the waists of all four pins are level with the bar, the bar slides and the bolt leaves the strike. When the days run out, the notch in the wheel comes under the fourth pin, the pin drops and the bolt shuts.",
  body: [
    `<defs><clipPath id="rc-seen"><path d="${SEEN}"/></clipPath></defs>`,
    base(), lockCase(), recess(WINDOW, 19), strike(),
    cradle.back(), `<g data-part="key" transform="${k.translateAlong(P, [KEY_OUT, 0, 0])}">${key()}</g>`, cradle.front(),
    `<g data-part="wheel">${wheel(0, WHEEL, DEG, P)}</g>`,
    ...PIN_X.map((_, i) => `<g data-low="${i}" transform="${down(i)}">${lower(i)}</g>`),
    `<g clip-path="url(#rc-seen)"><path data-part="tail-back" class="iso-line" data-tone="lo" data-free d=""/><g data-bar>${rod()}</g><path data-part="tail-front" class="iso-line" data-tone="mid" data-free d=""/><g data-bar>${collar()}${bar()}${bolt()}</g></g>`,
    L(f([[-74, 66], [-74, 84], [60, 84], [60, 80], [72, 80]], 0, false), { tone: "mid" }), L(f([[82, 81], [95, 81], [95, 66]], 0, false), { tone: "mid" }),
    ...PIN_X.map((_, i) => `<g data-high="${i}" transform="${down(i)}" style="display:none">${lower(i)}</g>`),
    ...PIN_X.map((_, i) => `<g data-up="${i}" transform="${down(i)}">${upper(i)}</g><path data-cb="${i}" class="iso-line" data-tone="lo" data-free d=""/><path data-cf="${i}" class="iso-line" data-tone="mid" data-free d=""/>`),
    ...PIN_X.map(plug),
  ],
});

const live = `
const P = ${JSON.stringify(P)}, k = { iso, pathOf, solidSvg, lineSvg, dotsSvg };
const PIN_X = ${JSON.stringify(PIN_X)}, FOOT = ${JSON.stringify(FOOT)}, REST = ${JSON.stringify(REST)}, WAIST = ${JSON.stringify(WAIST)}, W = ${JSON.stringify(WHEEL)}, TEETH = ${JSON.stringify(TEETH)};
const DEG = ${DEG}, TRAVEL = ${TRAVEL}, KEY_OUT = ${KEY_OUT}, TIP = ${TIP_R}, DRIVER = ${DRIVER}, COIL_TOP = ${COIL_TOP}, COLLAR = ${COLLAR};
const yPrism = ${yPrism.toString()};
const rimAt = ${rimAt.toString()};
const wheel = ${wheel.toString()};
const vcoil = ${vcoil.toString()};
const one = (s) => svg.querySelector(s), all = (s) => [...svg.querySelectorAll(s)];
const keyEl = one('[data-part="key"]'), wheelEl = one('[data-part="wheel"]'), tb = one('[data-part="tail-back"]'), tf = one('[data-part="tail-front"]'), bars = all("[data-bar]");
const low = PIN_X.map((_, i) => one('[data-low="' + i + '"]')), high = PIN_X.map((_, i) => one('[data-high="' + i + '"]')), up = PIN_X.map((_, i) => one('[data-up="' + i + '"]')), cb = PIN_X.map((_, i) => one('[data-cb="' + i + '"]')), cf = PIN_X.map((_, i) => one('[data-cf="' + i + '"]'));
const still = matchMedia("(prefers-reduced-motion: reduce)");
// height of the key's teeth under a pin tip, and of the wheel's rim under the fourth pin
const teeth = (x) => { for (let i = 1; i < TEETH.length; i++) { const [a, p] = TEETH[i - 1], [b, q] = TEETH[i]; if (x <= a && x >= b) return p + (q - p) * (a - x) / (a - b); } return 0; };
const under = (i, key, days) => { let z = REST[i]; for (let s = -1; s <= 1.001; s += 0.25) { z = Math.max(z, i < 3 ? teeth(PIN_X[i] - key + s * TIP) : W.z + rimAt(-days * DEG + s * 6, W)); } return z; };
// stops: no key, then days left
const STOPS = [-1, 30, 22, 15, 8, 1, 0];
let stop = 0, key = KEY_OUT, days = 0, open = 0, foot = REST.slice(), rate = 0;
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false, idle = 0, drawnDays = null;
const ease = (a, b, dt, t) => still.matches ? b : (Math.abs(b - a) < 0.02 ? b : a + (b - a) * (1 - Math.exp(-dt / t)));
const level = (i) => Math.abs(foot[i] - FOOT[i]) < 0.7;
function say() {
  if (key < KEY_OUT + 4) return "no consent · shut";
  const left = Math.max(0, Math.round(days));
  return ["who", "what", "why"].map((n, i) => n + (level(i) ? " ok" : " no")).join(" · ") + " · " + left + (left === 1 ? " day left" : " days left") + (open > 0.6 ? " · open" : " · shut");
}
function draw() {
  keyEl.setAttribute("transform", translateAlong(P, [key, 0, 0]));
  const slide = translateAlong(P, [-TRAVEL * open, 0, 0]);
  bars.forEach((b) => b.setAttribute("transform", slide));
  foot.forEach((z, i) => {
    const move = translateAlong(P, [0, 0, z - FOOT[i]]), above = z > FOOT[i] + 1.2;
    low[i].setAttribute("transform", move); high[i].setAttribute("transform", move); up[i].setAttribute("transform", move);
    low[i].style.display = above ? "none" : ""; high[i].style.display = above ? "" : "none";
    const c = vcoil(PIN_X[i], WAIST[1] + DRIVER + 0.6 + z - FOOT[i], COIL_TOP, 4.4, 5, P);
    cb[i].setAttribute("d", c.back); cf[i].setAttribute("d", c.front);
  });
  const t = coil(COLLAR + 3 - TRAVEL * open, -86, [-9, 73], 4.2, 5, "x", P);
  tb.setAttribute("d", t.back); tf.setAttribute("d", t.front);
  if (drawnDays === null || Math.abs(drawnDays - days) > 0.02) { wheelEl.innerHTML = wheel(days, W, DEG, P); drawnDays = days; }
  const text = say();
  if (readout.textContent !== text) readout.textContent = text;
  stage.setAttribute("aria-valuenow", stop); stage.setAttribute("aria-valuetext", text);
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  let wantKey, wantDays;
  if (touring) {
    clock = (clock + dt) % 14;
    stop = clock < 1.2 ? 0 : clock < 4 ? 1 : clock < 5.4 ? 2 : clock < 7 ? 3 : clock < 8.4 ? 4 : clock < 9 ? 5 : clock < 12 ? 6 : 0;
  }
  wantKey = stop === 0 ? KEY_OUT : 0; wantDays = STOPS[stop];
  // the bar is held by any pin that is not level; the key can leave only once the bar is home
  const leaving = wantKey < key - 0.5;
  if (!leaving || open < 0.06) key = still.matches ? wantKey : wantKey > key ? Math.min(wantKey, key + dt * 62) : Math.max(wantKey, key - dt * 62);
  // the key winds the wheel as it goes in; after that the days only run down
  const wound = stop === 0 ? 0 : key > -1 ? wantDays : 30 * Math.max(0, (key - KEY_OUT) / -KEY_OUT) ** 1.5;
  days = still.matches ? wantDays < 0 ? 0 : wantDays : stop === 0 && open > 0.06 ? days : ease(days, wound, dt, stop === 1 ? 0.18 : 0.42);
  const held = PIN_X.map((_, i) => under(i, key, days));
  const free = !leaving && held.every((z, i) => Math.abs(z - FOOT[i]) < 0.7);
  if (still.matches) { open = free ? 1 : 0; rate = 0; foot = held; }
  else {
    const can = free && PIN_X.every((_, i) => level(i)) ? 1 : 0;
    for (let i = 0; i < 4; i++) { const h = dt / 4; rate += ((can - open) * 190 - rate * 20) * h; open += rate * h; if (open < 0) { open = 0; rate = Math.max(0, rate * -0.2); } if (open > 1) { open = 1; rate = Math.min(0, rate * -0.2); } }
    // a pin cannot drop faster than the bar gets out of its waist
    foot = foot.map((z, i) => { const to = open > 0.05 ? FOOT[i] + (held[i] - FOOT[i]) * (1 - open) : held[i]; return ease(z, to, dt, 0.045); });
  }
  draw();
  const rest = !touring && Math.abs(key - wantKey) < 0.05 && Math.abs(days - Math.max(0, wantDays)) < 0.03 && Math.abs(open - (free ? 1 : 0)) < 0.004 && Math.abs(rate) < 0.05 && foot.every((z, i) => Math.abs(z - held[i]) < 0.03);
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const START = [0, 1.2, 4, 5.4, 7, 8.4, 9];
const go = (n) => { stop = Math.min(6, Math.max(0, n)); touring = false; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; clock = START[stop] + (stop === 1 ? 1.4 : 0); run(); }, 4200); run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); const n = Math.min(6, Math.max(0, Math.floor(((e.clientX - b.left) / b.width - 0.08) / 0.84 * 7))); if (n !== stop || touring) go(n); });
stage.addEventListener("keydown", (e) => { const n = { ArrowRight: stop + 1, ArrowUp: stop + 1, ArrowLeft: stop - 1, ArrowDown: stop - 1, Home: 0, End: 6 }[e.key]; if (n === undefined) return; e.preventDefault(); go(n); });
draw();
`;

export default {
  fig: "Fig 1", title: "Consent lock", hint: "Hover or arrow keys: run the days", readout: "no consent · shut",
  keys: [{ mark: "lit", label: "Key: one consent" }, { mark: "raised", label: "Pins, left to right: who, what, why, until" }, { mark: "flat", label: "Clock wheel: days left, with one notch" }, { mark: "raised", label: "Bar and bolt: the record" }],
  caption: "The bar can slide only while the thin waist of every pin is level with it. The key lifts who, what and why. The clock wheel holds up until. When its notch comes round, the fourth pin drops, its shoulder pushes the bar home and the record is shut, even with the key still in. Pulling the key out is withdrawal, and it shuts the lock at once.",
  stage: `role="slider" aria-label="Consent lock: arrow keys give consent, then run down the days until it expires" aria-valuemin="0" aria-valuemax="6" aria-valuenow="0" aria-valuetext="no consent, shut"`,
  svg, live,
};

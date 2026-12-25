// The card sorter: record cards hang on needles. A question pushes in its needles, the frame lifts,
// and only the cards notched for every needle stay in the tray. The printer then prints one line per card left.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";

const WIDTH = 580, HEIGHT = 420;
const PLATE = { x: -112, y: -60, w: 232, d: 120, r: 9 };
const N = 8, STEP = 10.5, X0 = -76, T = 1.3;            // cards: count, pitch, first x, thickness
const CARD = { half: 31, h: 50, z: 9 };                  // cards stand in the tray, faces toward +x
const HOLES = [24, 14.4, 4.8, -4.8, -14.4, -24];                 // y of the six needle positions, left to right on screen
const HOLE_R = 2.7, NEEDLE_R = 1.7, HOLE_Z = 53;
const LIFT = 54;
const REAR = { x: -91, w: 7 }, FRONT = { x: 12, w: 7 };  // the two yokes of the lifting frame
const POST_Y = 47, POST_TOP = 128;
const TIP_IN = -93, TIP_OUT = 13, LEN = 116;             // needle tip when set and when pulled; length to the knob
const SLOT = { x: 80, z: 33 }, LINE = 10.5, STRIP = 17;  // paper slot, line pitch, half width of the strip
// Needle 0 is the permission needle: always in. The other needles are the question.
const ASK = [[0, 1, 4], [0, 2, 5], [0, 2, 3]];
const NOTCH = [[0, 1, 4, 5], [2, 3], [0, 2, 5], [0, 1, 3, 4], [1, 4, 5], [0, 1, 2, 4, 5], [0, 3, 5], [1, 2]];

const pts = [...k.boxCorners(PLATE, -17, 0), [-88, -POST_Y, POST_TOP + 9], [15, POST_Y, POST_TOP + 9]];
const P = k.fitProjection(pts, WIDTH, HEIGHT, { pad: 20, azimuth: 47 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const byDepth = (list) => [...list].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const alongX = (x, y, z) => G.frameAlong([x, y, z], [1, 0, 0]);
const alongY = (x, y, z) => G.frameAlong([x, y, z], [0, 1, 0]);

// ---- shapes shared with the page (plain functions, no closures except iso, pathOf and P) ----
// A rod along x, drawn as one closed outline: far half of the end ring, two sides, near half.
function rod(y, z, xa, xb, r) {
  if (xb - xa < 0.4) return "";
  const o = iso([0, 0, 0], P), sub = (p) => { const q = iso(p, P); return [q[0] - o[0], q[1] - o[1]]; };
  const ex = sub([1, 0, 0]), ey = sub([0, 1, 0]), ez = sub([0, 0, 1]), cr = (a, b) => a[0] * b[1] - a[1] * b[0];
  const t0 = Math.atan2(cr(ex, ez), cr(ex, ey));
  const arc = (x, a, b, n) => Array.from({ length: n + 1 }, (_, i) => { const t = a + (b - a) * i / n; return iso([x, y + Math.cos(t) * r, z + Math.sin(t) * r], P); });
  const mid = [Math.cos(t0 + Math.PI / 2) * ey[0] + Math.sin(t0 + Math.PI / 2) * ez[0], Math.cos(t0 + Math.PI / 2) * ey[1] + Math.sin(t0 + Math.PI / 2) * ez[1]];
  const far = mid[0] * ex[0] + mid[1] * ex[1] < 0 ? 1 : -1;
  const ring = [...arc(xa, t0, t0 + far * Math.PI, 6), ...arc(xb, t0 + far * Math.PI, t0 + far * 2 * Math.PI, 6)];
  const up = Math.sin(t0) > 0 ? t0 : t0 + Math.PI, dir = Math.sin(t0) > 0 ? 1 : -1;
  const shine = [...arc(xa, up, up + far * dir * 0.9, 2), ...arc(xb, up + far * dir * 0.9, up, 2)];
  return '<path class="iso-shade" data-shade="1" d="' + pathOf(ring, true) + '"/><path class="iso-top" d="' + pathOf(shine, true) + '"/><path class="iso-line" data-tone="mid" d="' + pathOf(ring, true) + '"/>';
}
// The punch mark that names a card. It sits on the card and again on its printed line.
function markPath(i, x, y, z, s) {
  const poly = [
    [[-1, -1], [1, -1], [1, 1], [-1, 1]],
    [[-1, -0.9], [1, -0.9], [0, 1.1]],
    [[0, -1.25], [1.25, 0], [0, 1.25], [-1.25, 0]],
    Array.from({ length: 20 }, (_, n) => [Math.cos(n / 10 * Math.PI) * 1.1, Math.sin(n / 10 * Math.PI) * 1.1]),
    [[-1, 0.9], [1, 0.9], [0, -1.1]],
    [[-0.4, -1.2], [0.4, -1.2], [0.4, -0.4], [1.2, -0.4], [1.2, 0.4], [0.4, 0.4], [0.4, 1.2], [-0.4, 1.2], [-0.4, 0.4], [-1.2, 0.4], [-1.2, -0.4], [-0.4, -0.4]],
    [[-1.2, -0.5], [1.2, -0.5], [1.2, 0.5], [-1.2, 0.5]],
    [[-0.5, -1.2], [0.5, -1.2], [0.5, 1.2], [-0.5, 1.2]],
  ][i];
  return pathOf(poly.map(([u, v]) => iso([x, y - u * s, z + v * s], P)), true);
}
// The strip for one question, built with its top edge at z = 0 and hanging down into the printer.
function strip(cards) {
  if (!cards.length) return "";
  const h = cards.length * LINE + 64, q = (y, z) => iso([SLOT.x, y, z], P);
  let out = '<path class="iso-top" d="' + pathOf([q(STRIP, 0), q(-STRIP, 0), q(-STRIP, -h), q(STRIP, -h)], true) + '"/>';
  cards.forEach((c, n) => {
    const z = -(n + 0.62) * LINE;
    out += '<path class="iso-line" data-tone="lit" d="' + markPath(c, SLOT.x, STRIP - 5.5, z, 2.4) + '"/>';
    [[2, 7], [-1.8, 11 - n * 2]].forEach(([dz, w]) => { out += '<path class="iso-line" data-tone="mid" data-free="" d="' + pathOf([q(STRIP - 11, z + dz), q(STRIP - 14 - w, z + dz)]) + '"/>'; });
  });
  return out + '<path class="iso-line" data-tone="hi" d="' + pathOf([q(STRIP, -h), q(STRIP, 0), q(-STRIP, 0), q(-STRIP, -h)]) + '"/>';
}
// What shows of a post above a yoke, and a spring under it
const postTop = (x, y, z) => solidSvg(cylinder(x, y, 3.2, z, POST_TOP - z, P, 24), { tone: "mid", crease: "none" });
function vcoil(x, y, z0, z1, r, turns) {
  const n = turns * 18, back = [], front = [], face = 47 * Math.PI / 180;
  let run = [], side = null;
  const flush = () => { if (run.length > 1) (side ? front : back).push(pathOf(run)); };
  for (let i = 0; i <= n; i++) {
    const a = i / n * turns * Math.PI * 2, p = iso([x + Math.cos(a) * r, y + Math.sin(a) * r, z0 + (z1 - z0) * i / n], P);
    const f = Math.cos(a - face) >= 0;
    if (side !== null && f !== side) { run.push(p); flush(); run = [p]; } else run.push(p);
    side = f;
  }
  flush();
  return [back.join(""), front.join("")];
}
const { iso, pathOf, solidSvg, cylinder } = k;

// ---- static parts ----
function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 20))) o.push(S(k.cylinder(x, y, 7.4, -17, 1.8, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.6, -15.2, 3.2, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 9, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 9), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 4.5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 10.5);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.55 }));
  // card count rule along the near edge, one long tick per card
  const rule = slab(X0 - 6, 47.5, N * STEP + 4, 6.5, 1);
  o.push(S(k.slabOf(rule, 0, 0.7, P, 3), { tone: "lo", crease: "none" }));
  const minor = [], major = [];
  for (let i = 0; i < N; i++) { const x = X0 + i * STEP; major.push(k.lineOnTop([x, rule.y + 0.6], [x, rule.y + 4.6], 0.7, P)); if (i < N - 1) [1, 2].forEach((n) => minor.push(k.lineOnTop([x + n * STEP / 3, rule.y + 0.6], [x + n * STEP / 3, rule.y + 2.8], 0.7, P))); }
  o.push(L(minor.join(""), { tone: "lo" }), L(major.join(""), { tone: "mid" }));
  const tag = slab(48, 40, 44, 13, 2);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.6), 0.8, P), { tone: "faint" }), k.faceTextSvg(k.topMatrix([70, 48.6], 0.8, P, "x"), "SOURCES", { size: 6, tone: "mid", anchor: "middle" }));
  o.push(D([at([51, 46.5, 0.8]), at([89, 46.5, 0.8])], { size: 0.45 }));
  return o.join("");
}
const flange = (x, y) => S(k.cylinder(x, y, 9, 0, 3, P, 36, 0.5), { tone: "mid" }) + D(Array.from({ length: 6 }, (_, i) => at([x + Math.cos(i * Math.PI / 3 + 0.3) * 7, y + Math.sin(i * Math.PI / 3 + 0.3) * 7, 3])), { size: 0.45 });
const springs = [];
function post(x, y, name) {
  const [b, f] = vcoil(x, y, 7, HOLE_Z - 8 + LIFT, 5.6, 9);
  springs.push([name, x, y]);
  return flange(x, y) + S(k.cylinder(x, y, 7, 3, 4, P, 32), { tone: "mid" })
    + `<path data-coil-back="${name}" class="iso-line" data-tone="lo" data-free d="${b}"/>` + S(k.cylinder(x, y, 3.2, 7, POST_TOP - 12, P, 24), { tone: "mid", crease: "none" })
    + `<path data-coil="${name}" class="iso-line" data-tone="mid" data-free d="${f}"/>`;
}
const cap = (x, y) => S(k.cylinder(x, y, 5, POST_TOP, 3, P, 28), { tone: "mid" }) + S(k.cylinder(x, y, 3.4, POST_TOP + 3, 4, P, 24, 0.5), { tone: "mid" });
const YZ = HOLE_Z - 7, YH = 14;
function yoke(x, w, front) {
  const plan = slab(x, -POST_Y - 7, w, POST_Y * 2 + 14, 3);
  const o = [S(k.slabOf(plan, YZ, YH, P, 5, 0.7), { tone: front ? "hi" : "mid", inner: L(k.sideSeam(plan, YZ + 2.6, P, 5) + k.sideSeam(plan, YZ + YH - 2.6, P, 5), { tone: "faint" }) })];
  for (const y of [-POST_Y, POST_Y]) o.push(S(k.cylinder(x + w / 2, y, 5.2, YZ + YH, 4, P, 28), { tone: "mid" }));
  if (front) {
    for (const y of [...HOLES].reverse()) o.push(S(G.disc(0, 2.6, 4, alongX(x + w, y, HOLE_Z), P), { tone: "mid", inner: L(G.circleOf(alongX(x + w, y, HOLE_Z), 2.6, 2.5, P), { tone: "lo" }) }));
    for (const y of [-40, 40]) o.push(L(k.sideRing([x + w, y, HOLE_Z], 2, "x", P), { tone: "lo" }), D([at([x + w, y, HOLE_Z])], { size: 0.5 }));
  }
  return o.join("");
}
function trayBack() {
  const o = [S(k.slabOf(slab(-83, -39, 91, 78, 3), 0, 6, P, 4, 0.6), { tone: "mid" })];
  o.push(S(k.slabOf(slab(-83, -39, 91, 4, 1.2), 6, 13, P, 3, 0.4), { tone: "mid" }));
  // felt slots, one per card
  for (let i = 0; i < N; i++) { const x = X0 + i * STEP; o.push(S(k.slabOf(slab(x - 1.6, -34, 1.4, 68, 0.6), 6, 3, P, 2), { tone: "lo", crease: "none" })); }
  return o.join("");
}
function trayFront() {
  const o = [], wall = slab(-83, 34, 91, 4.4, 1.2);
  o.push(S(k.slabOf(wall, 6, 10, P, 3, 0.4), { tone: "mid", inner: L(k.sideSeam(wall, 9, P, 3), { tone: "faint" }) }));
  // comb teeth on the near wall
  for (let i = 0; i < N; i++) o.push(S(k.slabOf(slab(X0 + i * STEP + T + 0.6, 35, STEP - T - 4.4, 2.4, 0.6), 16, 2.4, P, 2), { tone: "lo" }));
  return o.join("");
}
// One card: thin prism with holes, or notches open to the top edge
function card(i) {
  const x = X0 + i * STEP, top = CARD.z + CARD.h, lo = CARD.z, W = CARD.half, cut = NOTCH[i];
  const face = (xx) => {
    const q = (y, z) => at([xx, y, z]), line = [q(-W, lo), q(W, lo), q(W, top)];
    HOLES.forEach((y, n) => {
      if (!cut.includes(n)) return;
      line.push(q(y + HOLE_R + 0.8, top));
      for (let a = 0; a <= 8; a++) line.push(q(y + Math.cos(-a / 8 * Math.PI) * HOLE_R, HOLE_Z + Math.sin(-a / 8 * Math.PI) * HOLE_R));
      line.push(q(y - HOLE_R - 0.8, top));
    });
    line.push(q(-W + 3, top), q(-W, top - 3));
    const holes = HOLES.filter((_, n) => !cut.includes(n)).map((y) => k.pathOf(k.circleRing(0, 0, HOLE_R, 18).map(([u, v]) => q(y + u, HOLE_Z + v)), true)).join("");
    return { line: k.pathOf(line, true), holes };
  };
  const back = face(x), front = face(x + T);
  const quad = (a, b) => k.pathOf([at([x, ...a]), at([x + T, ...a]), at([x + T, ...b]), at([x, ...b])], true);
  const o = [`<path class="iso-shade" data-shade="3" fill-rule="evenodd" d="${back.line}${back.holes}"/>`, `<path class="iso-shade" data-shade="3" d="${quad([W, lo], [W, top])}"/>`];
  o.push(`<path class="iso-line iso-edge" data-tone="mid" d="${back.line}${back.holes}"/>`);
  o.push(`<path class="iso-shade" data-shade="2" fill-rule="evenodd" d="${front.line}${front.holes}"/>`);
  // what is written on the card
  const f = (y, z) => at([x + T, y, z]);
  o.push(L([[42, 11], [36.5, 18], [31, 14], [25.5, 20], [20, 9]].map(([z, w]) => k.pathOf([f(16, z), f(16 - w * 1.9, z)])).join(""), { tone: "faint", free: true }));
  o.push(`<path class="iso-line iso-edge" data-tone="hi" d="${markPath(i, x + T, 25, 36, 2.6)}"/>`);
  o.push(`<path class="iso-line iso-edge" data-tone="hi" d="${front.line}${front.holes}${k.pathOf([at([x, W, top]), at([x + T, W, top])])}${k.pathOf([at([x, W, lo]), at([x + T, W, lo])])}"/>`);
  return `<g class="iso-solid" data-card="${i}">${o.join("")}</g>`;
}
function printer() {
  const o = [], body = slab(44, -30, 60, 60, 5);
  o.push(S(k.slabOf(body, 0, 20, P, 6, 1), { tone: "mid", inner: L(k.sideSeam(body, 3.5, P, 6) + k.sideSeam(body, 16.5, P, 6), { tone: "faint" }) }));
  o.push(D(k.corners(body, 5).map(([x, y]) => at([x, y, 20])), { size: 0.5 }));
  // paper roll on two cheeks
  o.push(S(k.slabOf(slab(50, -25, 14, 4, 1), 20, 13, P, 3, 0.4), { tone: "mid" }));
  const roll = alongY(57, -20, 32);
  o.push(S(G.disc(0, 40, 9.5, roll, P), { tone: "hi", inner: L([3, 37].map((s) => G.arcOf(roll, s, 9.5, P)).join(""), { tone: "faint" }) + L([7.4, 5.4].map((r) => G.circleOf(roll, 40, r, P)).join(""), { tone: "lo" }) }));
  o.push(S(k.slabOf(slab(50, 21, 14, 4, 1), 20, 13, P, 3, 0.4), { tone: "mid" }));
  o.push(S(G.disc(0, 2, 3.4, alongY(57, 25, 30), P), { tone: "mid" }));
  return o.join("");
}
const HEADBLOCK = slab(70, -24, 10, 48, 1.6), FRONTBLOCK = slab(SLOT.x, -24, 14, 48, 2);
const headBack = () => S(k.slabOf(HEADBLOCK, 20, SLOT.z - 20, P, 3, 0.4), { tone: "mid" });
function headFront() {
  const o = [S(k.slabOf(FRONTBLOCK, 20, SLOT.z - 20 - 3, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(FRONTBLOCK, 23, P, 4), { tone: "faint" }) })];
  // tear bar with teeth
  const bar = slab(SLOT.x + 0.4, -20, 3, 40, 0.6);
  o.push(S(k.slabOf(bar, SLOT.z - 3, 3, P, 2), { tone: "mid" }), L(Array.from({ length: 13 }, (_, i) => k.lineOnTop([bar.x, -18 + i * 3], [bar.x + 3, -18 + i * 3], SLOT.z, P)).join(""), { tone: "lo" }));
  // feed button, lamp and a counter window on the front face
  o.push(S(G.disc(0, 2, 3.2, alongX(104, 18, 10), P), { tone: "mid" }), S(G.disc(0, 1.2, 1.8, alongX(104, 9, 10), P), { tone: "mid" }));
  const win = (a, b, c, d) => k.pathOf([at([104, a, c]), at([104, b, c]), at([104, b, d]), at([104, a, d])], true);
  o.push(L(win(2, -20, 6, 14), { tone: "mid" }), L(win(0.6, -18.6, 7.2, 12.8), { tone: "faint" }), L([-5, -9.6, -14.2].map((y) => k.segment([104, y + 0.4, 7.2], [104, y + 0.4, 12.8], P)).join(""), { tone: "faint" }));
  return o.join("");
}
// sense cable duct from the tray to the printer: the tray counts what fell
function duct() {
  const run = slab(8, -6, 36, 9, 2), o = [S(k.slabOf(run, 0, 3.4, P, 3, 0.5), { tone: "mid" })];
  for (const x of [22, 33]) o.push(S(k.slabOf(slab(x, -9, 4, 15, 1), 0, 4.6, P, 2, 0.4), { tone: "mid" }), D([at([x + 2, -7.4, 4.6]), at([x + 2, 4.4, 4.6])], { size: 0.45 }));
  return o.join("");
}
function knob(n) {
  const F = alongX(TIP_IN + LEN, HOLES[n], HOLE_Z);
  const keyed = n === 0;   // the permission needle has a collar and a wider head
  const o = [S(G.solidOf(keyed ? [[0, 3], [2, 3], [2, 5], [6, 5]] : [[0, 2.6], [3, 2.6], [3, 4.2], [8, 4.2], [9.2, 3.2]], F, P), { tone: "hi" })];
  if (keyed) o.push(L(G.circleOf(F, 6, 3.1, P), { tone: "lo" }), L(G.ribsOf(F, 2, 6, 5, 22, P), { tone: "lo" }));
  return o.join("");
}
const topBeam = () => { const b = slab(-88 + 7, -POST_Y - 3.4, 89, 6.8, 1.6); return S(k.slabOf(b, POST_TOP - 13, 8, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(b, POST_TOP - 10.5, P, 4), { tone: "faint" }) }) + D([-60, -36, -12].map((x) => at([x, -POST_Y, POST_TOP - 5])), { size: 0.45 }); };
const clamp = (x) => S(k.slabOf(slab(x - 7, -POST_Y - 6, 14, 12, 2.4), POST_TOP - 15, 12, P, 4, 0.7), { tone: "mid" });
const sideBeam = () => { const b = slab(REAR.x + REAR.w, -POST_Y - 3, FRONT.x - REAR.x - REAR.w, 6, 1.4); return S(k.slabOf(b, YZ + 2, YH - 4, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(b, YZ + 7, P, 4), { tone: "faint" }) }); };

const up = (z) => k.translateAlong(P, [0, 0, z]);
const rearX = REAR.x + REAR.w / 2, frontX = FRONT.x + FRONT.w / 2;
const drops = (q) => NOTCH.map((c, i) => (ASK[q].every((n) => c.includes(n)) ? i : -1)).filter((i) => i >= 0);
const START = drops(0);
const gapEnds = Array.from({ length: N + 1 }, (_, g) => [g ? X0 + (g - 1) * STEP + T : REAR.x + REAR.w, g < N ? X0 + g * STEP + T : FRONT.x]);
const gapSvg = (g, tips) => [...HOLES.keys()].reverse().map((n) => rod(HOLES[n], HOLE_Z, Math.max(gapEnds[g][0], tips[n]), gapEnds[g][1], NEEDLE_R)).join("");
const TIPS = HOLES.map((_, n) => (ASK[0].includes(n) ? TIP_IN : TIP_OUT));
const lift = (name, body) => `<g data-lift="${name}" transform="${up(LIFT)}">${body}</g>`;
const upper = (name, x, y) => `<g data-upper="${name}">${postTop(x, y, YZ + YH + 4 + LIFT)}</g>`;
const outer = [...HOLES.keys()].reverse().map((n) => `<g data-rod="${n}">${rod(HOLES[n], HOLE_Z, FRONT.x + FRONT.w + 2.6, TIPS[n] + LEN, NEEDLE_R)}</g><g data-knob="${n}" transform="${k.translateAlong(P, [TIPS[n] - TIP_IN, 0, 0])}">${knob(n)}</g>`).join("");
const slotClip = k.pathOf([[SLOT.x, STRIP + 1, SLOT.z], [SLOT.x, -STRIP - 1, SLOT.z], [SLOT.x, -STRIP - 1, SLOT.z + 90], [SLOT.x, STRIP + 1, SLOT.z + 90]].map(at), true);
const paperAt = (n) => (n ? n * LINE + 4 : 0);

const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A card sorter. Eight record cards stand in a tray under a lifting frame. Six needles run through holes near the top of the cards. A question pushes in its needles and the frame lifts. Cards with a closed hole on any of those needles go up with the frame. Cards notched for every needle stay in the tray: these are the sources. A small printer then prints one line for each card left, with that card's punch mark. If no card is left, nothing is printed.",
  body: [
    base(),
    post(rearX, -POST_Y, "ra"), post(rearX, POST_Y, "rb"), lift("rear", yoke(REAR.x, REAR.w, false)), upper("ra", rearX, -POST_Y), cap(rearX, -POST_Y), upper("rb", rearX, POST_Y), cap(rearX, POST_Y), clamp(rearX),
    lift("beam", sideBeam()), topBeam(),
    trayBack(),
    ...Array.from({ length: N }, (_, i) => `<g data-lift="gap${i}" transform="${up(LIFT)}"><g data-gap="${i}">${gapSvg(i, TIPS)}</g></g><g data-slot="${i}" transform="${up(START.includes(i) ? 0 : LIFT)}">${START.includes(i) ? card(i).replace('class="iso-solid"', 'class="iso-solid" data-lit=""') : card(i)}</g>`),
    `<g data-lift="gap${N}" transform="${up(LIFT)}"><g data-gap="${N}">${gapSvg(N, TIPS)}</g></g>`,
    trayFront(),
    post(frontX, -POST_Y, "fa"), duct(), post(frontX, POST_Y, "fb"),
    lift("front", yoke(FRONT.x, FRONT.w, true)), upper("fa", frontX, -POST_Y), cap(frontX, -POST_Y), clamp(frontX), upper("fb", frontX, POST_Y), cap(frontX, POST_Y),
    printer(), headBack(),
    `<clipPath id="in-slot"><path d="${slotClip}"/></clipPath><g clip-path="url(#in-slot)"><g data-part="strip" transform="${up(SLOT.z + paperAt(START.length))}">${strip(START)}</g></g>`,
    headFront(),
    lift("needles", outer),
  ],
});

const live = `
const P = ${JSON.stringify(P)};
const N = ${N}, LIFT = ${LIFT}, LEN = ${LEN}, TIP_IN = ${TIP_IN}, TIP_OUT = ${TIP_OUT}, HOLE_Z = ${HOLE_Z}, NEEDLE_R = ${NEEDLE_R}, POST_TOP = ${POST_TOP}, LINE = ${LINE}, STRIP = ${STRIP};
const SLOT = ${JSON.stringify(SLOT)}, HOLES = ${JSON.stringify(HOLES)}, ASK = ${JSON.stringify(ASK)}, NOTCH = ${JSON.stringify(NOTCH)}, gapEnds = ${JSON.stringify(gapEnds)}, SPRINGS = ${JSON.stringify(springs)};
const CLEAR = ${YZ + YH + 4}, UNDER = ${YZ}, OUTER = ${FRONT.x + FRONT.w + 2.6};
${rod.toString()}
${markPath.toString()}
${strip.toString()}
${vcoil.toString()}
const postTop = ${postTop.toString()};
const gapSvg = ${gapSvg.toString()};
const paperAt = ${paperAt.toString()};
const all = (s) => [...svg.querySelectorAll(s)], one = (s) => svg.querySelector(s);
const lifts = all("[data-lift]").filter((e) => e.tagName === "g" && e.dataset.lift), gaps = all("[data-gap]"), slots = all("[data-slot]"), cards = all("[data-card]"), rods = HOLES.map((_, n) => one('[data-rod="' + n + '"]')), knobs = HOLES.map((_, n) => one('[data-knob="' + n + '"]'));
const paperEl = one('[data-part="strip"]');
const still = matchMedia("(prefers-reduced-motion: reduce)");
const drops = (q) => NOTCH.map((c, i) => ASK[q].every((n) => c.includes(n)) ? i : -1).filter((i) => i >= 0);
const SOURCES = ASK.map((_, q) => drops(q));
const say = (n) => n ? n + " sources found \\u00b7 " + n + " lines, each cited" : "0 sources \\u00b7 no answer";
let q = 0, loaded = 0, lift = LIFT, paper = paperAt(SOURCES[0].length), tips = HOLES.map((_, n) => ASK[0].includes(n) ? TIP_IN : TIP_OUT), rate = 0;
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false, idle = 0, seenTips = tips.join(), seenLift = lift, held = 0;
const up = (z) => translateAlong(P, [0, 0, z]);
const target = (n) => ASK[loaded].includes(n) ? TIP_IN : TIP_OUT;
function draw(force) {
  if (force || lift !== seenLift) {
    seenLift = lift;
    lifts.forEach((e) => e.setAttribute("transform", up(lift)));
    SPRINGS.forEach(([name, x, y]) => {
      const c = vcoil(x, y, 7, UNDER + lift, 5.6, 9);
      one('[data-coil-back="' + name + '"]').setAttribute("d", c[0]); one('[data-coil="' + name + '"]').setAttribute("d", c[1]);
      one('[data-upper="' + name + '"]').innerHTML = postTop(x, y, CLEAR + lift);
    });
    const down = SOURCES[loaded];
    slots.forEach((e, i) => { const stays = down.includes(i); e.setAttribute("transform", up(stays ? 0 : Math.max(0, lift))); if (stays && lift > 3) cards[i].setAttribute("data-lit", ""); else cards[i].removeAttribute("data-lit"); });
  }
  if (force || tips.join() !== seenTips) {
    seenTips = tips.join();
    gaps.forEach((e, g) => { e.innerHTML = gapSvg(g, tips); });
    rods.forEach((e, n) => { e.innerHTML = rod(HOLES[n], HOLE_Z, OUTER, tips[n] + LEN, NEEDLE_R); knobs[n].setAttribute("transform", translateAlong(P, [tips[n] - TIP_IN, 0, 0])); });
  }
  paperEl.setAttribute("transform", up(SLOT.z + paper));
  const n = SOURCES[q].length, ready = loaded === q && lift > LIFT - 1.5 && paper > paperAt(n) - 1;
  const text = ready ? say(n) : loaded !== q || lift < 1 ? "setting the needles for a new question" : lift < LIFT - 1.5 ? "lifting \\u00b7 only matching cards stay" : "printing one line per card";
  if (readout.textContent !== text) readout.textContent = text;
  stage.setAttribute("aria-valuenow", q + 1); stage.setAttribute("aria-valuetext", "Question " + (q + 1) + ": " + say(n));
  return ready;
}
// Order of work: paper back in, frame down, needles, frame up, print. Each step waits for the one before it.
function step(dt) {
  const set = HOLES.every((_, n) => Math.abs(tips[n] - target(n)) < 0.05);
  const change = loaded !== q;
  const wantPaper = change || !set || lift < LIFT - 0.6 ? 0 : paperAt(SOURCES[loaded].length);
  const speed = wantPaper > paper ? 26 : 90;
  paper += Math.max(-speed * dt, Math.min(speed * dt, wantPaper - paper));
  const wantLift = (change || !set) && paper < 0.1 ? 0 : change || !set ? lift : LIFT;
  const pull = Math.max(-150, Math.min(150, (wantLift - lift) * 9));
  rate += (pull - rate) * (1 - Math.exp(-dt / 0.07)); lift += rate * dt;
  if (lift < 0.05 && wantLift === 0) { lift = 0; rate = 0; }
  if (Math.abs(lift - wantLift) < 0.05 && Math.abs(rate) < 1) { lift = wantLift; rate = 0; }
  if (change && lift === 0) { loaded = q; paperEl.innerHTML = strip(SOURCES[q]); seenLift = -1; }
  if (!change && lift === 0) tips = tips.map((t, n) => { const w = target(n), d = w - t; return Math.abs(d) < 0.05 ? w : t + Math.sign(d) * Math.min(Math.abs(d), Math.max(30, Math.min(260, Math.abs(d) * 7)) * dt); });
}
function jump() { loaded = q; lift = LIFT; rate = 0; tips = HOLES.map((_, n) => target(n)); paper = paperAt(SOURCES[q].length); paperEl.innerHTML = strip(SOURCES[q]); }
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  if (still.matches) jump(); else step(dt);
  const ready = draw(still.matches);
  held = ready ? held + dt : 0;
  if (touring && held > 2.6) { q = (q + 1) % ASK.length; held = 0; }
  frame = visible && (touring || !ready) ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const pick = (n) => { q = Math.min(ASK.length - 1, Math.max(0, n)); touring = false; held = 0; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; run(); }, 6500); run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); const n = Math.min(2, Math.max(0, Math.floor(((e.clientX - b.left) / b.width - 0.1) / 0.8 * 3))); if (n !== q || touring) pick(n); });
stage.addEventListener("keydown", (e) => { const n = { ArrowRight: q + 1, ArrowUp: q + 1, ArrowLeft: q - 1, ArrowDown: q - 1, Home: 0, End: 2 }[e.key]; if (n === undefined) return; e.preventDefault(); pick(n); });
draw();
`;

export default {
  fig: "Fig 1", title: "Card sorter", hint: "Hover or arrow keys: change the question", readout: "3 sources found · 3 lines, each cited",
  keys: [{ mark: "lit", label: "Cards that stay down: the sources" }, { mark: "raised", label: "Needles: the ribbed one is your permission, the rest are the question" }, { mark: "flat", label: "Strip: one line per source, with that card's punch mark" }],
  caption: "Each record is a card with holes along its top edge. A notch means yes. A question pushes in its needles and the frame lifts every card that is not notched for all of them. The permission needle is always in, so a card you may not see never counts, even if it matches. No card left means no strip: the machine has nothing to write from, so it writes nothing.",
  stage: `role="slider" aria-label="Card sorter: arrow keys change the question" aria-valuemin="1" aria-valuemax="3" aria-valuenow="1" aria-valuetext="Question 1: 3 sources found, 3 lines, each cited"`,
  svg, live,
};

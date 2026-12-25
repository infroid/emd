// The token counter: a paddle wheel feeds numbered tokens to a queue, a rocker lets exactly one through per call,
// the flap sign follows the token on the plate, and a late token waits on the side loop and rejoins the line.
import * as k from "./kit/iso-kit.mjs";
import * as G from "./kit/lathe.mjs";

const WIDTH = 640, HEIGHT = 420;
const PLATE = { x: -172, y: -66, w: 306, d: 140, r: 8 };
const FLOOR = 3, R = 10, H = 5;                       // track floor, token radius, token height
const HUB = [-122, 0], ARC = 30;                      // paddle wheel centre, radius of the token's path on it
const SLOT = [0, -20, -40, -60];                      // waiting places, head of the queue first
const DESK = 48;                                      // counter plate
const BOX = 104;                                      // where a served token ends, inside the closed box
const LOOP_Y = 44, LOOP_LEFT = -80, HOLD = [0, 24];
const FORK_X = -10, BLADE_X = 11.6, PIVOT = [0.8, 41];
const STACK = [HUB[0], HUB[1] - ARC];

const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [STACK[0], STACK[1], 78], [58, -62, 68]], WIDTH, HEIGHT, { pad: 22, azimuth: 47 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const wall = (x0, x1, z0, z1, y) => k.pathOf([[x0, y, z0], [x1, y, z0], [x1, y, z1], [x0, y, z1]].map(at), true);
const X = (x, y, z) => G.frameAlong([x, y, z], [1, 0, 0]), Y = (x, y, z) => G.frameAlong([x, y, z], [0, 1, 0]), Z = (x, y, z) => G.frameAlong([x, y, z], [0, 0, 1]);

/* ---------- shared with the page: small builders that are redrawn while things move ---------- */
const stackSvg = (k, P, S, drop) => {                 // the lowest tokens under the first collar, then the column above it
  const [x, y] = S, H = 5, low = k.cylinder(x, y, 10, 8 - drop, 5 + drop, P, 36);
  const tall = k.cylinder(x, y, 10, 18, 35, P, 36), arcs = [];
  if (drop > 0.3) arcs.push(k.sideArc(x, y, 10, 13 - drop, P, 24));
  const col = [];
  for (let z = 23 - drop; z < 52.7; z += H) if (z > 18.3) col.push(k.sideArc(x, y, 10, z, P, 24));
  return { low: k.solidSvg(low, { tone: "mid", crease: "none", inner: k.lineSvg(arcs.join(""), { tone: "lo" }) }), tall: k.solidSvg(tall, { tone: "mid", crease: "none", inner: k.lineSvg(col.join(""), { tone: "lo" }) }) };
};
const armSvg = (k, P, C, a) => {                      // one paddle, pointing at angle a (radians)
  const c = Math.cos(a), s = Math.sin(a), p = (u, v) => [C[0] + u * c - v * s, C[1] + u * s + v * c];
  return k.solidSvg(k.extrude([p(6, -2), p(35, -1.6), p(36.4, 0), p(35, 1.6), p(6, 2)], 4, 3, P), { tone: "mid" });
};
const beamSvg = (k, P, C, a, y0, y1) => {             // the rocker, tilted by a about its pin
  const c = Math.cos(a), s = Math.sin(a), q = (u, y, w) => k.iso([C[0] + u * c - w * s, y, C[1] + u * s + w * c], P);
  const A = -15, B = 15.6, h = 2.4, near = [q(A, y1, -h), q(B, y1, -h), q(B, y1, h), q(A, y1, h)], far = [q(A, y0, h), q(B, y0, h), q(B, y0, -h)];
  const face = k.pathOf(near, true), top = k.pathOf([near[3], near[2], far[1], far[0]], true), end = k.pathOf([near[1], far[2], far[1], near[2]], true);
  const hull = k.pathOf([near[0], near[1], far[2], far[1], far[0], near[3]], true);
  const boss = (u, r) => k.sideRing([C[0] + u * c, y1, C[1] + u * s], r, "y", P, 20);
  return '<g class="iso-solid"><path class="iso-fill" d="' + hull + '"/><path class="iso-shade" data-shade="2" d="' + face + '"/><path class="iso-shade" data-shade="0" d="' + end + '"/><path class="iso-top" d="' + top + '"/>'
    + k.lineSvg(k.pathOf([near[3], near[2], far[1]]) + k.pathOf([near[2], near[1]]), { tone: "faint" }) + '<path class="iso-line iso-edge" data-tone="mid" d="' + hull + '"/></g>'
    + k.lineSvg(boss(0, 1.7) + boss(-10.8, 0.9) + boss(10.8, 0.9), { tone: "mid" });
};
const paddle = (k, C, a) => [0, 1, 2, 3].map((i) => a + i * Math.PI / 2).map((t) => [t, k.depthOf([C[0] + 20 * Math.cos(t), C[1] + 20 * Math.sin(t), 0], P)]).sort((p, q) => p[1] - q[1]).map((e) => e[0]);

/* ---------- fixed parts ---------- */
function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 22))) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 4.5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 11);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  const tag = slab(-150, 50, 42, 15, 2);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.6), 0.8, P), { tone: "faint" }));
  o.push(L([54.4, 57.5, 60.6].map((y, i) => k.lineOnTop([-143, y], [-143 + [26, 18, 22][i], y], 0.8, P)).join(""), { tone: "lo", free: true }), D([at([-146.5, 57.5, 0.8]), at([-111.5, 57.5, 0.8])], { size: 0.45 }));
  return o.join("");
}
function wheelFloor() {
  const o = [S(k.cylinder(...HUB, 41.6, 0, FLOOR, P, 72, 0.5), { tone: "mid" })];
  o.push(L(k.ring(...HUB, 40, FLOOR, P, 64), { tone: "faint" }), L(k.ring(...HUB, 20, FLOOR, P, 48), { tone: "faint" }));
  const t = k.radialTicks(...HUB, 40, 48, 4, FLOOR, [1.4, 2.8], P); o.push(L(t.minor, { tone: "faint" }), L(t.major, { tone: "lo" }));
  // guide wall round the back, open toward the queue
  const arc = (r, a, b) => Array.from({ length: 25 }, (_, i) => { const t = (a + (b - a) * i / 24) * Math.PI / 180; return [HUB[0] + r * Math.cos(t), HUB[1] + r * Math.sin(t)]; });
  o.push(S(k.extrude([...arc(44.6, -150, -36), ...arc(42, -36, -150)], 0, 9, P, { convex: false }), { tone: "mid" }));
  return o.join("");
}
function magazinePost() {
  const [x] = STACK, y = -56;
  return S(k.slabOf(slab(x - 9, y - 6.5, 18, 13, 2.5), 0, 4, P, 4, 0.5), { tone: "mid" }) + D([at([x - 6, y + 3.6, 4]), at([x + 6, y + 3.6, 4]), at([x + 6, y - 3.6, 4])], { size: 0.45 })
    + S(k.cylinder(x, y, 3, 4, 62, P, 24), { tone: "mid", crease: "none", inner: L([28, 36, 44].map((z) => k.sideArc(x, y, 3, z, P, 14)).join(""), { tone: "faint" }) })
    + S(k.cylinder(x, y, 4, 66, 2.4, P, 24), { tone: "mid" })
    + [13.6, 53.6].map((z) => S(k.slabOf(slab(x - 5, y - 5, 10, 10, 2), z - 0.6, 5.2, P, 3, 0.4), { tone: "mid" }) + S(k.slabOf(slab(x - 2.2, y + 5, 4.4, 14, 0.6), z, 4, P, 2, 0.3), { tone: "mid" })).join("");
}
const collar = (z) => { const [x, y] = STACK; return S(k.cylinder(x, y, 13.4, z, 5, P, 40, 0.5), { tone: "mid", inner: L(k.sideArc(x, y, 13.4, z + 1.4, P, 28), { tone: "faint" }) }) + L(k.ring(x, y, 10.4, z + 5, P, 40), { tone: "lo" }); };
function magazineTop() {
  const [x, y] = STACK;
  return collar(53) + S(k.cylinder(x, y, 11.4, 58, 3, P, 40, 0.5), { tone: "mid" }) + L(k.ring(x, y, 8.6, 61, P, 32), { tone: "faint" }) + S(k.cylinder(x, y, 2, 61, 4, P, 20), { tone: "mid", crease: "none" })
    + S(k.cylinder(x, y, 4.6, 65, 4, P, 28, 0.4), { tone: "mid" }) + L(k.knurl(x, y, 4.6, 65, 69, 24, P), { tone: "lo" });
}
const hub = S(k.cylinder(...HUB, 7.4, FLOOR, 7, P, 36, 0.4), { tone: "mid" }) + S(k.cylinder(...HUB, 5, 10, 5, P, 32, 0.4), { tone: "mid" }) + L(k.knurl(...HUB, 5, 10, 15, 28, P), { tone: "lo" });
const mark = (k, P, C, a) => k.lineOnTop([C[0], C[1]], [C[0] + 5 * Math.cos(a), C[1] + 5 * Math.sin(a)], 15, P) + k.ring(C[0], C[1], 1.4, 15, P, 16);

function bed() {
  const o = [S(k.slabOf(slab(-96, -16, 160, 77, 2), 0, FLOOR, P, 6, 0.6), { tone: "mid" })];
  o.push(S(k.slabOf(slab(58, -13, 26, 26, 1), 0, FLOOR, P, 3), { tone: "mid" }));
  o.push(S(k.slabOf(slab(-67, -11, 99, 23.4, 0.4), FLOOR, 0.01, P, 2), { tone: "lo", crease: "none" }));
  // the loop's lane, and its two holding places
  o.push(L(k.planOutline(slab(-93, 32, 152, 24, 4), FLOOR, P, 5), { tone: "faint" }));
  HOLD.forEach((x) => o.push(L(k.ring(x, LOOP_Y, R + 0.8, FLOOR, P, 40), { tone: "lo" }), D([0, 1, 2, 3].map((i) => at([x + 7 * Math.cos(i * Math.PI / 2 + 0.8), LOOP_Y + 7 * Math.sin(i * Math.PI / 2 + 0.8), FLOOR])), { size: 0.4, tone: "lo" })));
  return o.join("");
}
const belt = (k, P, off) => { let d = ""; for (let x = -66 + ((off % 6) + 6) % 6; x < 32; x += 6) d += k.lineOnTop([x, -11], [x, 12], 3, P); return d; };
function counterPlate() {
  return L(k.ring(DESK, 0, 14.4, FLOOR, P, 56), { tone: "lo" }) + `<g data-part="spot" style="--anatomy-weight:1.1px">${L(k.ring(DESK, 0, 12.6, FLOOR, P, 52), { tone: "lit" })}</g>` + L(k.radialTicks(DESK, 0, 14.4, 36, 3, FLOOR, [0.9, 1.8], P).major, { tone: "lo" });
}
function railBack() {
  const r = slab(-84, -13.4, 114, 2.4, 0.8);
  return S(k.slabOf(r, FLOOR, 4, P, 2, 0.3), { tone: "mid" }) + D([-80, -60, -40, -20, 20].map((x) => at([x, -12.2, 7])), { size: 0.4 });
}
const railLeft = S(k.slabOf(slab(-96, 28, 2.6, 31, 0.8), FLOOR, 4, P, 2, 0.3), { tone: "mid" });
function motor() {
  const o = [S(k.slabOf(slab(-82, -53, 40, 25, 2.5), 0, 3, P, 4, 0.4), { tone: "mid" }), D([at([-79, -31, 3]), at([-45, -31, 3]), at([-45, -50, 3])], { size: 0.45 })];
  const F = X(0, -41, 15);
  o.push(S(G.solidOf([[-80, 3], [-79, 6], [-77, 9.4], [-74, 10.4], [-50, 10.4], [-47, 9], [-45, 9]], F, P, { smooth: false }), { tone: "mid", inner: L([-73, -51].map((s) => G.arcOf(F, s, 10.4, P)).join(""), { tone: "lo" }) }));
  o.push(k.fadedSvg(G.ribsOf(F, -73, -51, 10.4, 30, P, { fade: [0.05, 0.5] }), { tone: "lo" }));
  for (const x of [-71, -57]) o.push(S(k.slabOf(slab(x, -31, 5, 4, 1), 3, 5, P, 2), { tone: "mid" }));
  const gear = slab(-44, -53, 20, 25, 3);
  o.push(S(k.slabOf(gear, 0, 22, P, 5, 0.8), { tone: "mid", inner: L(k.sideSeam(gear, 17, P, 5), { tone: "lo" }) }), D(k.corners(gear, 3.4).map(([x, y]) => at([x, y, 22])), { size: 0.45 }), L(k.ring(-34, -40.5, 4.4, 22, P, 28), { tone: "lo" }));
  o.push(S(G.disc(-28, -14.6, 3.4, Y(-34, 0, 8), P), { tone: "mid" }), S(G.disc(-19.6, -14.6, 5, Y(-34, 0, 8), P), { tone: "mid" }));
  return o.join("");
}
/* flap sign: two cells on the near face, a half flap that really turns about its middle axis */
const FACE = -43, CELL = [[30, 56], [60, 86]], MID = 35, HALF = 16;
const cellMatrix = (k, P, x, y, z, a, back) => {       // text plane of a flap turned by a (0 = up, PI = down)
  const o = k.iso([x, y, z], P), u = k.axisVector(P, [1, 0, 0]), n = k.axisVector(P, [0, Math.sin(a), Math.cos(a)]), v = back ? n : [-n[0], -n[1]];
  return "matrix(" + [...u, ...v, ...o].map((e) => +e.toFixed(3)).join(" ") + ")";
};
function sign() {
  const o = [];
  o.push(S(k.slabOf(slab(20, -66 + 1, 76, 26, 3), 0, 4, P, 4, 0.5), { tone: "mid" }), D([at([24, -43, 4]), at([92, -43, 4]), at([92, -61, 4])], { size: 0.45 }));
  const body = slab(24, -62, 68, FACE + 62, 2.5);
  o.push(S(k.slabOf(body, 4, 58, P, 4, 1), { tone: "hi", crease: "lo", inner: L(k.sideSeam(body, 9, P, 4), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(body, 4), 62, P), { tone: "faint" }), D(k.dotGrid(38, -57, 11, 3, 4, 62, P), { size: 0.45, tone: "lo" }));
  // thumb wheel on the side: the helper can set the number by hand
  o.push(S(G.disc(0, 3, 3.4, X(92, -52, 35), P), { tone: "mid" }), S(G.disc(3, 8, 8, X(92, -52, 35), P), { tone: "mid" }), k.fadedSvg(G.ribsOf(X(92, -52, 35), 3, 8, 8, 32, P, { fade: [0.05, 0.4] }), { tone: "lo" }));
  o.push(L(wall(27, 89, 14.5, 55.5, FACE), { tone: "lo" }), D([[28.5, 16], [87.5, 16], [28.5, 54], [87.5, 54]].map(([x, z]) => at([x, FACE, z])), { size: 0.45 }));
  CELL.forEach(([a, b], i) => {
    const m = (a + b) / 2, up = wall(a, b, MID + 0.5, MID + HALF, FACE), lo = wall(a, b, MID - HALF, MID - 0.5, FACE);
    const paper = (d) => `<path class="iso-top" d="${d}"/>${L(d, { tone: "mid" })}`;
    const text = (id) => `<text class="iso-face-text" data-tone="hi" x="0" y="9.9" font-size="28" text-anchor="middle" data-cell="${id}${i}"></text>`;
    const M = cellMatrix(k, P, m, FACE, MID, 0, false), F = cellMatrix(k, P, m, FACE, MID, Math.PI, true);
    o.push(paper(up), paper(lo), `<g transform="${M}" clip-path="url(#fd-up)">${text("up")}</g><g transform="${F}" clip-path="url(#fd-lo)">${text("lo")}</g>`);
    o.push(`<g data-flap="${i}" display="none"><path data-card class="iso-top" d=""/><path data-rim class="iso-line" data-tone="mid" d=""/><g data-face>${text("fl")}</g></g>`);
    o.push(L(k.segment([a, FACE, MID], [b, FACE, MID], P), { tone: "mid" }), ...[a, b].map((x) => S(k.slabOf(slab(x - 1.1, FACE, 2.2, 1.8, 0.4), MID - 2.4, 4.8, P, 2), { tone: "mid" })));
  });
  return `<clipPath id="fd-up"><rect x="-13" y="${-HALF}" width="26" height="${HALF - 0.6}"/></clipPath><clipPath id="fd-lo"><rect x="-13" y="0.6" width="26" height="${HALF - 0.6}"/></clipPath>` + o.join("");
}
/* late pusher: a rod out of a small cylinder behind the counter plate */
function pusherBlock() {
  const b = slab(DESK - 9, -36, 18, 16, 2);
  return S(k.slabOf(b, 0, 13, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(b, 4, P, 4), { tone: "faint" }) }) + D(k.corners(b, 2.6).map(([x, y]) => at([x, y, 13])), { size: 0.4 }) + L(k.sideRing([DESK, -20, 6], 3.2, "y", P), { tone: "lo" });
}
const pusherRod = (k, P, y) => k.solidSvg(k.slabOf({ x: 46.4, y: -20, w: 3.2, d: y + 20, r: 0.6 }, 4.4, 3.2, P, 2), { tone: "mid", crease: "none" })
  + k.solidSvg(k.slabOf({ x: 40.5, y, w: 15, d: 2.6, r: 0.8 }, 3.4, 5.4, P, 2, 0.3), { tone: "mid" });

function gatePost() {
  const [x, y] = [PIVOT[0], -24];
  return S(k.slabOf(slab(x - 7, y - 6, 14, 11, 2), 0, 5, P, 4, 0.5), { tone: "mid" }) + D([at([x - 4.6, y + 2.8, 5]), at([x + 4.6, y + 2.8, 5]), at([x + 4.6, y - 3.8, 5])], { size: 0.4 })
    + S(k.cylinder(x, y, 2.9, 5, 43, P, 24), { tone: "mid", crease: "none", inner: L([14, 22].map((z) => k.sideArc(x, y, 2.9, z, P, 14)).join(""), { tone: "faint" }) });
}
function gateArm() {
  const [x, z] = PIVOT;
  return S(k.slabOf(slab(x - 4.4, -28.6, 8.8, 9.6, 2), z - 5, 10, P, 4, 0.5), { tone: "mid" }) + D([at([x + 2.4, -21.4, z + 5]), at([x + 2.4, -26.4, z + 5])], { size: 0.4 })
    + S(k.slabOf(slab(x - 2.6, -18, 5.2, 5, 0.8), z - 2.6, 5.2, P, 3, 0.4), { tone: "mid" });
}
const lift = (x, z0, wide) => S(k.slabOf(slab(x - 0.9, -10.6, 1.8, 1.8, 0.5), z0, PIVOT[1] - z0 - 3, P, 2), { tone: "mid", crease: "none" });
const blade = S(k.slabOf(slab(BLADE_X - 1.1, -10.8, 2.2, 20.4, 0.6), 6.5, 5, P, 2, 0.3), { tone: "mid" }) + lift(BLADE_X, 11.5);
const fork = S(k.cylinder(FORK_X, -9, 1.7, 6.6, 7, P, 18), { tone: "mid" }) + S(k.slabOf(slab(FORK_X - 2.4, -11.4, 4.8, 4.8, 1), 13.6, 3, P, 3, 0.3), { tone: "mid" }) + lift(FORK_X, 16.6);

function island() {
  const I = slab(-68, 12.4, 103, 19.2, 6), o = [S(k.slabOf(I, FLOOR, 4.4, P, 6, 0.5), { tone: "mid" })];
  const z = FLOOR + 4.4, strip = slab(-64, 20, 68, 8.4, 1);
  o.push(S(k.slabOf(strip, z, 0.6, P, 3), { tone: "lo", crease: "none" }));
  const t = k.topTicks(-62, 2, 20 / 6, 6, strip.y + 0.8, z + 0.6, [2, 4.4], P);         // one tick a minute, one long tick a place
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "hi" }));
  const tag = slab(9.5, 16.4, 21, 11.4, 1.8);
  o.push(S(k.slabOf(tag, z, 0.7, P, 4), { tone: "lo" }), k.faceTextSvg(k.topMatrix([20, 24.3], z + 0.7, P, "x"), "NEXT", { size: 6, tone: "mid", anchor: "middle" }));
  return o.join("");
}
function railFront() {
  return S(k.slabOf(slab(59, 17, 2.6, 43.6, 0.8), FLOOR, 4, P, 2, 0.3), { tone: "mid" }) + S(k.slabOf(slab(-96, 57.4, 157.6, 2.6, 0.8), FLOOR, 4, P, 2, 0.3), { tone: "mid" })
    + D([-84, -56, -28, 12, 40].map((x) => at([x, 58.7, 7])), { size: 0.4 });
}
function doneBox() {
  const b = slab(83, -17, 40, 34, 3), o = [];
  o.push(S(k.slabOf(slab(81, -19, 44, 38, 3.5), 0, 3, P, 4, 0.4), { tone: "mid" }), S(k.slabOf(b, 3, 14, P, 5, 0.4), { tone: "mid", inner: L(k.sideSeam(b, 6, P, 5), { tone: "faint" }) }));
  o.push(L(wall(90, 116, 8, 15, 17), { tone: "lo" }), L([k.segment([93, 17, 12.8], [109, 17, 12.8], P), k.segment([93, 17, 10.4], [104, 17, 10.4], P)].join(""), { tone: "lo", free: true }));
  const lid = slab(81.4, -18.6, 43.2, 37.2, 3.6);
  o.push(S(k.slabOf(lid, 17, 3.6, P, 5, 0.6), { tone: "mid" }), L(k.planOutline(k.insetPlan(lid, 3.6), 20.6, P), { tone: "faint" }), D(k.corners(lid, 6).map(([x, y]) => at([x, y, 20.6])), { size: 0.45 }));
  for (const y of [-7, 5.4]) o.push(S(k.slabOf(slab(101.5, y, 3, 2, 0.5), 20.6, 4, P, 2), { tone: "mid" }));
  o.push(S(k.slabOf(slab(100.9, -8, 4.2, 16.4, 1.2), 24.6, 2.4, P, 3, 0.4), { tone: "mid" }));
  return o.join("");
}
const BELL = [106, 48];
function bell() {
  const [x, y] = BELL, F = Z(x, y, 0);
  return S(k.cylinder(x, y, 19.4, 0, 2.4, P, 60, 0.5), { tone: "mid" }) + S(k.cylinder(x, y, 14, 2.4, 2.4, P, 48), { tone: "mid" })
    + S(G.solidOf([[4.8, 16.4], [6, 17.2], [7.2, 17, 1], [10, 16, 1], [13, 13.8, 1], [15.6, 10.4, 1], [17.4, 6.4, 1], [18.2, 3, 1]], F, P), { tone: "hi", inner: L(G.arcOf(F, 6, 17.2, P), { tone: "faint" }) })
    + S(k.cylinder(x, y, 3, 18.2, 1.4, P, 24), { tone: "mid" });
}
const plunger = (k, P, C, d) => k.solidSvg(k.cylinder(C[0], C[1], 1.5, 19.6, 4.4 - d, P, 18), { tone: "mid", crease: "none" }) + k.solidSvg(k.cylinder(C[0], C[1], 4, 24 - d, 2.4, P, 28, 0.4), { tone: "mid" });

/* ---------- a token, built at the origin on the track floor ---------- */
function token() {
  const c = k.cylinder(0, 0, R, FLOOR, H, P, 40, 0.4), z = FLOOR + H;
  return S(c, { tone: "hi", inner: L(k.sideArc(0, 0, R, FLOOR + 1.6, P, 26), { tone: "faint" }) }) + L(k.ring(0, 0, 8.2, z, P, 40), { tone: "faint" })
    + `<text class="iso-face-text" data-tone="hi" transform="${k.topMatrix([0, 3.4], z, P, "x")}" font-size="9.6" text-anchor="middle"></text>`;
}
const pool = Array.from({ length: 10 }, (_, i) => `<g data-token="${i}" display="none">${token()}</g>`);
const rest = stackSvg(k, P, STACK, 0);

const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A take-a-number counter. A paddle wheel feeds numbered tokens from a stack into a line. A rocker with two stops lets one token through each time the bell is pressed. The token slides to the counter plate and a flap sign shows its number. A token whose patient is late is pushed to a side loop and rejoins the line behind the others.",
  body: [
    base(), wheelFloor(), bed(), magazinePost(), motor(), sign(), gatePost(),
    `<g data-part="wheel"></g>`, `<g data-part="low">${rest.low}</g>`, collar(13), `<g data-part="tall">${rest.tall}</g>`, magazineTop(),
    `<path data-part="belt" class="iso-line" data-tone="faint" d="${belt(k, P, 0)}"/>`, railLeft, railBack(), counterPlate(), pusherBlock(), `<g data-part="rod">${pusherRod(k, P, -14)}</g>`,
    `<g data-part="main"><g data-part="fork">${fork}</g><g data-part="blade">${blade}</g>${pool.join("")}</g>`,
    gateArm(), `<g data-part="beam">${beamSvg(k, P, PIVOT, -0.23, -13, -8.4)}</g>`,
    island(), `<g data-part="loop"></g>`, railFront(), doneBox(), bell(), `<g data-part="plunger">${plunger(k, P, BELL, 0)}</g>`,
  ],
});

const live = `
const P = ${JSON.stringify(P)};
const k = { iso, pathOf, solidSvg, lineSvg, extrude, cylinder, slabOf, sideArc, sideRing, depthOf, lineOnTop, ring, axisVector };
const HUB = ${JSON.stringify(HUB)}, STACK = ${JSON.stringify(STACK)}, PIVOT = ${JSON.stringify(PIVOT)}, BELL = ${JSON.stringify(BELL)}, SLOT = ${JSON.stringify(SLOT)}, HOLD = ${JSON.stringify(HOLD)};
const ARC = ${ARC}, DESK = ${DESK}, BOX = ${BOX}, LOOP_Y = ${LOOP_Y}, LOOP_LEFT = ${LOOP_LEFT}, FORK_X = ${FORK_X}, BLADE_X = ${BLADE_X}, FACE = ${FACE}, MID = ${MID}, HALF = ${HALF}, CELL = ${JSON.stringify(CELL)}, R = ${R};
const stackSvg = ${stackSvg.toString()};
const armSvg = ${armSvg.toString()};
const beamSvg = ${beamSvg.toString()};
const paddle = ${paddle.toString()};
const belt = ${belt.toString()};
const mark = ${mark.toString()};
const cellMatrix = ${cellMatrix.toString()};
const pusherRod = ${pusherRod.toString()};
const plunger = ${plunger.toString()};
const HUBSVG = ${JSON.stringify(hub)};
const part = (n) => svg.querySelector('[data-part="' + n + '"]');
const el = Object.fromEntries(["wheel", "low", "tall", "belt", "rod", "main", "fork", "blade", "beam", "loop", "plunger", "spot"].map((n) => [n, part(n)]));
const cell = (id) => [0, 1].map((i) => svg.querySelector('[data-cell="' + id + i + '"]'));
const ups = cell("up"), los = cell("lo"), fls = cell("fl"), flaps = [0, 1].map((i) => svg.querySelector('[data-flap="' + i + '"]'));
const still = matchMedia("(prefers-reduced-motion: reduce)");
const MIN = 6;                                                        // average minutes per patient in this example
const clamp = (v) => Math.min(1, Math.max(0, v)), ease = (v) => { v = clamp(v); return v * v * v * (v * (v * 6 - 15) + 10); };
const span = (t, a, b) => ease((t - a) / (b - a));

// the side loop as one path: counter plate, down to the lane, left past the holding places, back up, then along the queue
const lane = (() => {
  const c = 12, pts = [[DESK, 0]], bend = (cx, cy, a) => { for (let i = 0; i <= 10; i++) { const t = a + i / 10 * Math.PI / 2; pts.push([cx + c * Math.cos(t), cy + c * Math.sin(t)]); } };
  bend(DESK - c, LOOP_Y - c, 0); bend(LOOP_LEFT + c, LOOP_Y - c, Math.PI / 2);
  for (let i = 0; i <= 10; i++) { const t = Math.PI + i / 10 * Math.PI / 2; pts.push([LOOP_LEFT + c + c * Math.cos(t), c + c * Math.sin(t)]); }
  pts.push([SLOT[0], 0]);
  const len = [0]; for (let i = 1; i < pts.length; i++) len.push(len[i - 1] + Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]));
  return { pts, len, end: len[len.length - 1], at(s) { let i = 1; while (i < pts.length - 1 && len[i] < s) i++; const f = clamp((s - len[i - 1]) / (len[i] - len[i - 1])); return [pts[i - 1][0] + (pts[i][0] - pts[i - 1][0]) * f, pts[i - 1][1] + (pts[i][1] - pts[i - 1][1]) * f]; } };
})();
const holdAt = (x) => { const down = lane.len[lane.pts.findIndex((p) => p[1] >= LOOP_Y - 0.01)]; return down + (DESK - 12 - x); };
const slotAt = (x) => lane.end - (SLOT[0] - x);
const FEED = ARC * Math.PI / 2;                                       // length of the token's path on the wheel
const feedAt = (s) => s < FEED ? [HUB[0] + ARC * Math.cos(s / ARC - Math.PI / 2), HUB[1] + ARC * Math.sin(s / ARC - Math.PI / 2)] : [HUB[0] + ARC + s - FEED, 0];

let uid = 0;
const nodes = [...svg.querySelectorAll("[data-token]")].map((g) => ({ g, text: g.querySelector("text"), solid: g.querySelector(".iso-solid"), used: false }));
const make = (n, road, s) => { const node = nodes.find((x) => !x.used); node.used = true; node.text.textContent = n; return { n, road, s, node, id: uid++, moves: [] }; };
const drop = (t) => { t.node.used = false; t.node.g.setAttribute("display", "none"); };
const wrap = (n) => n > 99 ? 1 : n;
let desk = make(12, "main", DESK), line = [13, 14, 15, 16].map((n, i) => make(n, "main", SLOT[i])), late = [], spare = make(17, "feed", 0), gone = null;
let beat = null, told = false, beltAt = 0, shown = "12", pending = null, demo = 0, wait = 1.6;
const DEMO = ["next", "late", "next", "next"];

const status = document.createElement("p"); status.setAttribute("role", "status"); status.className = "skip"; stage.after(status);
const say = () => {
  const w = line.length, tail = w + " waiting";
  return (late.length ? late[late.length - 1].n + " late · serving " + desk.n + " · " + tail : "serving " + desk.n + " · " + tail + " · about " + w * MIN + " min");
};
function start(kind) {
  const b = beat = { t: 0, end: 3.1, feed: false, push: kind === "late" };
  const out = desk, head = line.shift(), back = late.shift();
  if (kind === "late") { out.road = "loop"; out.s = 0; out.moves = back ? [[0.05, 1.3, holdAt(HOLD[1])], [1.75, 2.35, holdAt(HOLD[0])]] : [[0.05, 1.45, holdAt(HOLD[0])]]; late.push(out); }
  else { out.moves = [[0.05, 0.8, BOX]]; gone = out; }
  head.moves = [[0.5, 1.12, DESK]]; desk = head;
  line.forEach((t, i) => { t.moves = [[1.38, 1.84, SLOT[i]]]; });
  if (back) { back.moves = [[1.35, 2.45, slotAt(SLOT[line.length])]]; line.push(back); }
  if (line.length + late.length < 4) {
    b.feed = true; const f = spare, goal = FEED + SLOT[line.length] - (HUB[0] + ARC);
    f.moves = [[1.85, 2.95, goal]]; b.fed = f; b.end = 3.25; line.push(f); spare = null;
  }
}
function finish() {
  if (gone) { drop(gone); gone = null; }
  [desk, ...line, ...late].forEach((t) => {
    if (t.moves.length) t.s = t.moves[t.moves.length - 1][2];
    t.moves = [];
    if (t.road === "loop" && t.s > lane.end - SLOT[0] + SLOT[3] - 1) { t.s = SLOT[0] - (lane.end - t.s); t.road = "main"; }
    if (t.road === "feed") { t.s = HUB[0] + ARC + t.s - FEED; t.road = "main"; }
  });
  if (beat.feed && !spare) spare = make(wrap(beat.fed.n + 1), "feed", 0);
  shown = String(desk.n); beat = null;
}
const place = (t, time) => {
  let s = t.s, a = t.s;
  for (const [t0, t1, to] of t.moves) { if (time < t0) break; s = a + (to - a) * span(time, t0, t1); a = to; }
  t.now = s;
  return t.road === "loop" ? lane.at(s) : t.road === "feed" ? feedAt(s) : [s, 0];
};
const last = {};
const put = (name, value, set) => { if (last[name] !== value) { last[name] = value; set(value); } };
function draw() {
  const t = beat ? beat.t : 0, all = [desk, ...line, ...late, gone, spare].filter(Boolean);
  const press = beat ? 2.6 * (t < 0.14 ? ease(t / 0.14) : 1 - span(t, 0.2, 0.46)) : 0;
  put("press", +press.toFixed(2), (d) => { el.plunger.innerHTML = plunger(k, P, BELL, d); });
  // the rocker: front stop up means rear stop down, so only one token is ever free
  const tip = beat ? span(t, 0.12, 0.42) - span(t, 1.06, 1.36) : 0, a = -0.232 + 0.464 * tip;
  put("tip", +a.toFixed(4), (v) => { const dz = 10.8 * Math.sin(v); el.beam.innerHTML = beamSvg(k, P, PIVOT, v, -13, -8.4); el.blade.setAttribute("transform", translateAlong(P, [0, 0, dz])); el.fork.setAttribute("transform", translateAlong(P, [0, 0, -dz])); });
  // pusher for a late patient
  let rod = -14;
  if (beat && beat.push && t < 1) { const y = late[late.length - 1]; const s = place(y, t); const reach = Math.min(20, Math.max(0, s[1])); rod = -14 + (t < 0.62 ? reach : 20 * (1 - span(t, 0.62, 0.86))); }
  put("rod", +rod.toFixed(2), (y) => { el.rod.innerHTML = pusherRod(k, P, y); });
  // tokens
  const mains = [], loops = [];
  let feedS = 0;
  for (const q of all) {
    const [x, y] = place(q, t); q.x = x; q.y = y;
    if (q.road === "feed") feedS = q.now;
    q.node.g.setAttribute("transform", translateAlong(P, [x, y, 0]));
    if (!q.on) { q.on = true; q.node.g.removeAttribute("display"); }
    const lit = q === desk && (!beat || t > 0.42);
    if (q.lit !== lit) { q.lit = lit; q.node.solid.toggleAttribute("data-lit", lit); q.node.g.style.setProperty("--anatomy-weight", lit ? "1.3px" : ".6px"); q.node.text.style.fill = lit ? "var(--anatomy-lit)" : ""; }
    q.home = q.road === "feed" && q.now < FEED + 1 ? "wheel" : q.road === "loop" && y > 34 || (q.road === "loop" && x > 34) ? "loop" : "main";
    (q.home === "loop" ? loops : q.home === "main" ? mains : []).push(q);
  }
  // paddle wheel: it follows its token, then eases to rest while the belt takes over
  const u = clamp((feedS - 26) / 42.2), turn = feedS < 26 ? feedS : 26 + 42.2 * (u - u * u / 2);
  const angle = (beat && beat.feed ? turn / ARC : 0) - Math.PI / 2 - 0.42;
  const riders = all.filter((q) => q.home === "wheel");
  put("wheel", angle.toFixed(4) + riders.map((q) => q.id).join(), () => {
    const arms = paddle(k, HUB, angle);
    el.wheel.innerHTML = arms.slice(0, 2).map((v) => armSvg(k, P, HUB, v)).join("");
    const cut = document.createElementNS("http://www.w3.org/2000/svg", "g"); 
    cut.innerHTML = HUBSVG + lineSvg(mark(k, P, HUB, angle), { tone: "hi" });
    riders.forEach((q) => el.wheel.appendChild(q.node.g));
    const late2 = arms.slice(2).map((v) => armSvg(k, P, HUB, v)).join("");
    const front = document.createElementNS("http://www.w3.org/2000/svg", "g"); front.innerHTML = late2;
    el.wheel.appendChild(cut); el.wheel.insertBefore(front, cut);
  });
  // the stack drops one token once the paddle has cleared
  const fall = beat && beat.feed ? clamp((feedS - 40) / 14) : 0, d = 5 * fall * fall;
  put("drop", +d.toFixed(2), (v) => { const s = stackSvg(k, P, STACK, v); el.low.innerHTML = s.low; el.tall.innerHTML = s.tall; });
  if (beat && beat.feed && fall >= 1 && !spare) { spare = make(wrap(beat.fed.n + 1), "feed", 0); }
  // painter's order inside the queue lane: by x, with the two stops between the tokens
  const items = [...mains.map((q) => [q.x, q.node.g]), [FORK_X + 0.5, el.fork], [BLADE_X + 0.5, el.blade]].sort((p, q) => p[0] - q[0]);
  put("main", items.map((e) => e[1].dataset.token || e[1].dataset.part).join(), () => items.forEach((e) => el.main.appendChild(e[1])));
  loops.sort((p, q) => depthOf([p.x, p.y, 0], P) - depthOf([q.x, q.y, 0], P));
  put("loop", loops.map((q) => q.id).join(), () => loops.forEach((q) => el.loop.appendChild(q.node.g)));
  // belt runs while the line moves
  if (beat && line[0] && line[0].moves.length) beltAt = 20 * span(t, 1.38, 1.84); else beltAt = 0;
  put("belt", +(beltAt % 6).toFixed(2), () => el.belt.setAttribute("d", belt(k, P, beltAt)));
  // flap sign
  const to = String(desk.n).padStart(2, "0"), from = shown.padStart(2, "0");
  [0, 1].forEach((i) => {
    const f = beat && from[i] !== to[i] ? span(t, 0.62 + i * 0.1, 1.08 + i * 0.1) : 1, key = from[i] + to[i] + f.toFixed(3);
    put("flap" + i, key, () => {
      ups[i].textContent = f > 0 ? to[i] : from[i]; los[i].textContent = f < 1 ? from[i] : to[i];
      if (f <= 0 || f >= 1) { flaps[i].setAttribute("display", "none"); return; }
      flaps[i].removeAttribute("display");
      const g = f * Math.PI, back = f > 0.5, [x0, x1] = CELL[i], tipAt = (x, r) => iso([x, FACE + 0.6 + Math.sin(g) * r, MID + Math.cos(g) * r], P);
      const d = pathOf([tipAt(x0, 0.5), tipAt(x1, 0.5), tipAt(x1, HALF), tipAt(x0, HALF)], true);
      flaps[i].querySelector("[data-card]").setAttribute("d", d); flaps[i].querySelector("[data-rim]").setAttribute("d", d);
      const face = flaps[i].querySelector("[data-face]");
      face.setAttribute("transform", cellMatrix(k, P, (x0 + x1) / 2, FACE + 0.6, MID, g, back)); face.setAttribute("clip-path", back ? "url(#fd-lo)" : "url(#fd-up)");
      fls[i].textContent = back ? to[i] : from[i];
    });
  });
  if (!beat || t > 0.8) { const text = say(); if (readout.textContent !== text) { readout.textContent = text; if (told) status.textContent = text; } }
}
let frame = 0, before = 0, touring = !still.matches, visible = false, idle = 0;
function tick(now) {
  const dt = before ? Math.min((now - before) / 1000, 1 / 30) : 1 / 60; before = now;
  if (beat) { beat.t += dt * (pending ? 1.8 : 1); if (beat.t >= beat.end) { finish(); wait = 1.1; } }
  else if (pending) { const kind = pending; pending = null; start(kind); }
  else if (touring) { wait -= dt; if (wait <= 0) start(DEMO[demo++ % 4]); }
  draw();
  frame = visible && (beat || pending || touring) ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { before = 0; frame = requestAnimationFrame(tick); } };
const hold = () => { touring = false; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; wait = 0.4; run(); }, 4200); };
const call = (kind) => {
  hold(); told = true;
  if (still.matches) { if (beat) finish(); start(kind); if (beat.feed && !spare) spare = make(wrap(beat.fed.n + 1), "feed", 0); finish(); draw(); return; }
  if (beat) pending = kind; else start(kind);
  run();
};
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("click", () => call("next"));
stage.addEventListener("pointermove", (e) => { if (e.pointerType === "mouse") hold(); });
stage.addEventListener("keydown", (e) => { const kind = { Enter: "next", " ": "next", ArrowRight: "next", ArrowUp: "next", ArrowDown: "late", ArrowLeft: "late" }[e.key]; if (!kind) return; e.preventDefault(); if (!e.repeat) call(kind); });
draw();
`;

export default {
  fig: "Fig 1", title: "Token counter", hint: "Click: call next. Down key: late", readout: "serving 12 · 4 waiting · about 24 min",
  keys: [{ mark: "lit", label: "Token on the plate: the patient being served" }, { mark: "raised", label: "Rocker with two stops: one token per call" }, { mark: "flat", label: "Side loop: late patients wait, then rejoin" }],
  caption: "Press the bell and the rocker tips: its front stop lifts, its rear stop drops, so exactly one token slides to the plate and the sign turns to its number. A token whose patient is not there is pushed to the side loop and rejoins behind the others at the next call. Nobody is lost and nobody jumps the line. The wait shown is the queue length times 6 minutes, an example average.",
  stage: `role="button" aria-label="Token counter: press Enter or the right arrow to call the next token, down arrow to mark the current patient late" style="cursor:pointer"`,
  svg, live,
};

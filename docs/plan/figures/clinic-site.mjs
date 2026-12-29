// A small hinged-platen letterpress. Four metal blocks (name, timings, fees, services) sit locked in a frame.
// Each pull prints the same page. Swap one block and the next print is new. The whole pose is a function of time.
import * as k from "./kit/iso-kit.mjs";

const WIDTH = 690, HEIGHT = 500, AZ = 57;
const C = {
  yh: -20, zh: 20.6, open: 105 * Math.PI / 180,     // hinge line (runs along x) and how far the platen opens
  sx: 29, s0: 8, s1: 72,                              // sheet: half width, then bottom and top edge measured from the hinge
  step: 72, fan: 18,                                  // blank pile to platen to rack, and how far old prints move along
  bed: 8, type: 12,                                   // bed height and type height
  slot: [1, 9.5, 8], spots: [[60, 20, 2], [91, 20, 2]], tw: 25, td: 20,
  feed: 0.9, close: 0.55, press: 0.32, lift: 0.6, out: 0.9, swap: 2.7,
};
const V = (() => { const a = AZ * Math.PI / 180, e = 30 * Math.PI / 180; return { d: [Math.cos(a) * Math.cos(e), Math.sin(a) * Math.cos(e), Math.sin(e)], l: [-Math.sin(a), Math.cos(a)] }; })();
const PLATE = { x: -120, y: -60, w: 266, d: 130, r: 8 };

const lean = (r, n) => [C.yh + r * Math.cos(C.open) - n * Math.sin(C.open), C.zh + r * Math.sin(C.open) + n * Math.cos(C.open)];
const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [-104, ...lean(80, 0)], [18, ...lean(94, 3)], [141, ...lean(80, 0)]], WIDTH, HEIGHT, { pad: 24, azimuth: AZ });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });

// ---- helpers shared with the page (kept free of closures other than k, P, C, V) ----
// a convex prism along x or y: profile points are [y, z] or [x, z]. Shaded by where each face points, so a turning part has no tone jumps
const prism = (axis, prof, a0, a1, { tone = "mid", lit = false, round = false, inner = "", paper = false } = {}) => {
  let area = 0;
  prof.forEach((p, i) => { const q = prof[(i + 1) % prof.length]; area += p[0] * q[1] - q[0] * p[1]; });
  const ring = area < 0 ? [...prof].reverse() : prof, n = ring.length;
  const v3 = (p, a) => axis === "x" ? [a, p[0], p[1]] : [p[0], a, p[1]];
  const lo = ring.map((p) => k.iso(v3(p, a0), P)), hi = ring.map((p) => k.iso(v3(p, a1), P));
  const seen = (N) => N[0] * V.d[0] + N[1] * V.d[1] + N[2] * V.d[2] > 1e-6;
  const mix = (N) => {
    const h = Math.hypot(N[0], N[1]) || 1, side = ((N[0] * V.l[0] + N[1] * V.l[1]) / h + 1) / 2;
    const b = N[2] >= 0 ? side + (1 - side) * N[2] ** 1.2 : side * (1 + 0.5 * N[2]);
    return paper ? "var(--anatomy-face)" : `color-mix(in srgb,var(--anatomy-${lit ? "lit-top" : "top"}) ${Math.round(Math.min(1, b) * 25) * 4}%,var(--anatomy-${lit ? "lit-shade" : "shade-0"}))`;
  };
  const faces = [], creases = [], vis = [];
  for (let i = 0; i < n; i++) {
    const p = ring[i], q = ring[(i + 1) % n], dp = q[0] - p[0], dq = q[1] - p[1], len = Math.hypot(dp, dq) || 1;
    const N = axis === "x" ? [0, dq / len, -dp / len] : [dq / len, 0, -dp / len];
    vis[i] = seen(N);
    if (vis[i]) faces.push([[lo[i], lo[(i + 1) % n], hi[(i + 1) % n], hi[i]], mix(N)]);
  }
  const caps = axis === "x" ? [[lo, [-1, 0, 0]], [hi, [1, 0, 0]]] : [[lo, [0, -1, 0]], [hi, [0, 1, 0]]];
  const outline = [];
  for (const [pts, N] of caps) {
    const on = seen(N);
    if (on) faces.push([pts, mix(N)]);
    for (let i = 0; i < n; i++) if (on || vis[i]) (on && vis[i] ? creases : outline).push([pts[i], pts[(i + 1) % n]]);
  }
  for (let i = 0; i < n; i++) { const a = vis[(i + n - 1) % n], b = vis[i]; if (a !== b) outline.push([lo[i], hi[i]]); else if (a && b && !round) creases.push([lo[i], hi[i]]); }
  const chain = (segs) => {                              // join segments so round outlines stay one stroke
    const left = segs.map((s) => [...s]), out = [], near = (a, b) => Math.abs(a[0] - b[0]) + Math.abs(a[1] - b[1]) < 0.02;
    while (left.length) {
      const run = left.shift();
      for (let go = true; go;) { go = false; for (let i = 0; i < left.length; i++) { const [a, b] = left[i], h = run[0], t = run[run.length - 1]; if (near(t, a)) run.push(b); else if (near(t, b)) run.push(a); else if (near(h, b)) run.unshift(a); else if (near(h, a)) run.unshift(b); else continue; left.splice(i, 1); go = true; break; } }
      out.push(k.pathOf(run));
    }
    return out.join("");
  };
  return `<g class="iso-solid"${lit ? ' data-lit=""' : ""}>` + faces.map(([pts, fill]) => { const d = k.pathOf(pts, true); return `<path d="${d}" style="fill:${fill};stroke:${fill};stroke-width:.4"/>`; }).join("")
    + (creases.length ? `<path class="iso-line iso-crease" data-tone="${tone === "hi" ? "lo" : "faint"}" d="${chain(creases)}"/>` : "") + inner + `<path class="iso-line iso-edge" data-tone="${tone}" d="${chain(outline)}"/></g>`;
};
const disc = (p, q, r, n = 22) => Array.from({ length: n }, (_, i) => [p + r * Math.cos(i / n * Math.PI * 2), q + r * Math.sin(i / n * Math.PI * 2)]);

// the page itself, in sheet coordinates: x across, r up from the hinge. The same drawing is used on metal and on paper
const page = (part, kind) => {
  const box = (x0, r0, x1, r1) => [[x0, r0], [x1, r0], [x1, r1], [x0, r1]];
  const dot = (x, r, rad, from = 0, to = 2) => Array.from({ length: 19 }, (_, i) => { const a = (from + (to - from) * i / 18) * Math.PI; return [x + rad * Math.cos(a), r + rad * Math.sin(a)]; });
  if (part === "name") return [["lo", box(-24, 52.6, -12, 64.4)], ["hi", dot(-18, 60, 2.5)], ["hi", dot(-18, 53, 4.4, 0, 1)], ["hi", box(-8, 60.2, 18, 63.8)], ["mid", box(-8, 56.2, 10, 57.8)], ["mid", box(-8, 52.8, 14, 54.4)]];
  if (part === "fees") return [["mid", dot(-18.5, 40, 6)], ["paper", box(-21.5, 42, -15.5, 43.1)], ["paper", box(-21.5, 39.6, -15.5, 40.7)], ["paper", [[-20.6, 38.4], [-19.2, 38.4], [-15.8, 35.4], [-17.4, 35.4]]], ["hi", box(-10, 42, -2.6, 44.6)], ["mid", box(-10, 37.6, -4, 39)], ["mid", box(-10, 34.4, -6, 35.8)], ["lo", box(-24, 47, -14, 48.4)]];
  if (part === "services") return [["hi", box(-24, 15.6, 24, 21)], ["paper", box(-6, 17.6, 6, 19)], ...[-24, -7.4, 9.2].flatMap((x) => [["mid", dot(x + 2, 25.2, 1.9)], ["mid", box(x + 5, 24.6, x + 13.6, 25.9)]])];
  const out = [];                                       // timings: six days across, morning, afternoon, evening down
  for (let c = 0; c < 6; c++) for (let r = 0; r < 3; r++) { const x = 2.3 + c * 3.85, y = 31.3 + (2 - r) * 6; out.push([(kind === 0 ? r === 0 : r === 2 || (r === 1 && c % 2 === 1)) ? "lit" : "lit0", box(x, y, x + 3.05, y + 4.8)]); }
  return out;
};
const INK = { hi: "var(--anatomy-hi)", mid: "var(--anatomy-mid)", lo: "var(--anatomy-faint)", paper: "var(--anatomy-face)", lit: "var(--anatomy-lit)", lit0: "var(--anatomy-lit)" };
const ink = (list, map, soft = 1) => {
  const by = [];
  for (const [t, pts] of list) { const d = k.pathOf(pts.map(([x, r]) => map(x, r)), true), last = by[by.length - 1]; if (last && last[0] === t) last[1] += d; else by.push([t, d]); }
  return by.map(([t, d]) => `<path d="${d}" style="fill:${INK[t]};stroke:none" opacity="${t === "lit0" ? 0.16 : t === "paper" || t === "lit" ? 1 : soft}"/>`).join("");
};
const PARTS = ["name", "fees", "services", "times"];
// one sheet on a plane that turns with angle a about the hinge
const sheet = (a, kind) => {
  const c = Math.cos(a), s = Math.sin(a), p = (r, n) => [C.yh + r * c - n * s, C.zh + r * s + n * c];
  const o = prism("x", [p(C.s0, -0.6), p(C.s1, -0.6), p(C.s1, 0), p(C.s0, 0)], -C.sx, C.sx, { tone: "hi", paper: true });
  if (kind < 0) return o;
  const map = (x, r) => { const [y, z] = p(r, -0.6); return k.iso([x, y, z], P); };
  return o + PARTS.map((n) => ink(page(n, kind), map)).join("");
};
// the platen, its ribs, clips and handle at angle a; `on` is the sheet drawing it carries
const platen = (a, on) => {
  const c = Math.cos(a), s = Math.sin(a), p = (r, n) => [C.yh + r * c - n * s, C.zh + r * s + n * c];
  const box = (x0, x1, r0, r1, n0, n1, o) => prism("x", [p(r0, n0), p(r1, n0), p(r1, n1), p(r0, n1)], x0, x1, o);
  const flat = (pts, n) => k.pathOf(pts.map(([x, r]) => { const [y, z] = p(r, n); return k.iso([x, y, z], P); }), true);
  const rect = (x0, r0, x1, r1) => [[x0, r0], [x1, r0], [x1, r1], [x0, r1]];
  const under = V.d[1] * s - V.d[2] * c > 0;             // can we see the printing side?
  const o = [];
  const ribs = [box(-22, -17, 6, 75, 5, 9.5), box(-17, 17, 37, 43, 5, 8.5), box(17, 22, 6, 75, 5, 9.5)].join("");
  const boss = () => { const [y, z] = p(40, 8.5); return prism("x", [p(35, 8.5), p(45, 8.5), p(45, 11), p(35, 11)], -7, 7, { tone: "hi", inner: k.lineSvg(flat([[-4.6, 37.4], [4.6, 37.4], [4.6, 42.6], [-4.6, 42.6]], 11), { tone: "lo" }) }); };
  for (const x of [-31, 17]) { const [y, z] = p(0, 0); o.push(prism("x", disc(y, z, 3.6), x, x + 14, { round: true })); }
  if (under) o.push(ribs);
  o.push(box(-33, 33, 3, 78, 0, 5, { tone: "hi", inner: k.lineSvg(under ? flat(rect(-31, 5, 31, 76), 0) : flat(rect(-31, 5, 31, 76), 5), { tone: "lo" }) }));
  const dots = (n) => [[-29.5, 74], [29.5, 74], [-29.5, 7], [29.5, 7]].map(([x, r]) => { const [y, z] = p(r, n); return k.iso([x, y, z], P); });
  if (under) o.push(on, ...[-17, 11].map((x) => box(x, x + 6, 69.5, 76, -2, -0.6, { tone: "mid" })));
  else o.push(k.dotsSvg(dots(5), { size: 0.55 }), ribs, boss());
  for (const x of [-15, 11]) o.push(box(x, x + 4, 78, 90, 1, 4.6));
  const [hy, hz] = p(91, 2.8);
  o.push(prism("x", disc(hy, hz, 3.3), -22, 22, { round: true, tone: "hi" }), prism("x", disc(hy, hz, 4.1), 22, 25, { round: true, tone: "hi" }));
  return o.join("");
};
// one timings block, built at the origin
const block = (kind, lit) => {
  const T = { x: 0, y: 0, w: C.tw, d: C.td, r: 0.8 };
  const map = (x, r) => k.iso([x - C.slot[0], r + C.yh - C.slot[1], C.type], P);
  return k.solidSvg(k.slabOf(T, 0, C.type, P, 2, 0.4), { tone: lit ? "hi" : "mid", lit, crease: "lo", inner: k.lineSvg(k.sideSeam(T, 9.4, P, 2), { tone: "faint" }) }) + ink(page("times", kind), map).replaceAll('style="fill:var(--anatomy-lit)', lit ? 'style="fill:var(--anatomy-lit)' : 'style="fill:var(--anatomy-mid)');
};
// where everything is at time t
const pose = (t) => {
  const smooth = (x) => { x = Math.min(1, Math.max(0, x)); return x * x * (3 - 2 * x); };
  const pull = C.feed + C.close + C.press + C.lift + C.out, half = pull * 2 + C.swap;
  const h = Math.floor(t / half), u = t - h * half, now = ((h % 2) + 2) % 2, n = Math.min(2, Math.floor(u / pull));
  const o = { h, u, n, now, a: C.open, dx: -C.step, printed: false, shift: 0, made: h * 2 + n, swap: 0, blocks: [] };
  const rest = (kind) => ({ kind, x: C.spots[kind][0], y: C.spots[kind][1], z: C.spots[kind][2], in: false });
  const home = (kind) => ({ kind, x: C.slot[0], y: C.slot[1], z: C.slot[2], in: true });
  if (n < 2) {
    let q = u - n * pull;
    if (q < C.feed) o.dx = -C.step * (1 - smooth(q / C.feed));
    else if ((q -= C.feed) < C.close) { o.dx = 0; o.a = C.open * (1 - smooth(q / C.close)); }
    else if ((q -= C.close) < C.press) { o.dx = 0; o.a = 0; o.printed = q > C.press / 2; }
    else if ((q -= C.press) < C.lift) { o.dx = 0; o.printed = true; o.a = C.open * smooth(q / C.lift); }
    else { o.printed = true; o.shift = smooth((q - C.lift) / C.out); o.dx = C.step * o.shift; }
    o.blocks = now ? [rest(0), home(1)] : [home(0), rest(1)];
  } else {
    const w = o.swap = u - 2 * pull;
    const carry = (kind, from, to, q) => {
      q = Math.min(1, Math.max(0, q));
      const e = smooth((q - 0.2) / 0.56), up = smooth(q / 0.34) * (1 - smooth((q - 0.62) / 0.38)) * 36;
      return { kind, x: from.x + (to.x - from.x) * e, y: from.y + (to.y - from.y) * e, z: from.z + (to.z - from.z) * e + up, in: up < 13.5 && (e === 0 ? from.in : e === 1 && to.in) };
    };
    const old = carry(now, home(now), rest(now), w / 1.3), next = carry(1 - now, rest(1 - now), home(1 - now), (w - 1.05) / 1.45);
    o.blocks = now ? [next, old] : [old, next];
  }
  o.live = n < 2 ? now : 1 - now;
  o.say = n === 2 ? (o.swap < 1.2 ? "old timings block out" : o.swap < 2.5 ? "new timings block in" : "timings changed · next print is new")
    : n === 0 ? (o.printed ? "new page · print 1 of this set" : "timings changed · next print is new") : (o.printed ? "same page · print 2 of this set" : "nothing changed · next print is the same");
  return o;
};

// ---- still parts ----
const board = (x0, x1, r0, r1, n0, n1, o) => prism("x", [lean(r0, n0), lean(r1, n0), lean(r1, n1), lean(r0, n1)], x0, x1, o);
const onBoard = (pts, n = 0) => k.pathOf(pts.map(([x, r]) => at([x, ...lean(r, n)])), true);
const quadOn = (x0, r0, x1, r1) => [[x0, r0], [x1, r0], [x1, r1], [x0, r1]];

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  const feet = [...k.corners(PLATE, 20), [12, PLATE.y + 20], [12, PLATE.y + PLATE.d - 20]];
  for (const [x, y] of byDepth(feet)) o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 11);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // measuring strip along the near edge
  const strip = slab(-96, 58.3, 168, 6.2, 1);
  o.push(S(k.slabOf(strip, 0, 0.6, P, 3), { tone: "lo", crease: "none" }));
  const tk = k.topTicks(strip.x + 4, strip.x + strip.w - 4, 4, 5, strip.y + 0.8, 0.6, [1.9, 3.6], P);
  o.push(L(tk.minor, { tone: "lo" }), L(tk.major, { tone: "mid" }));
  const tag = slab(86, 53, 38, 11, 2);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.4), 0.8, P), { tone: "faint" }));
  o.push(k.faceTextSvg(k.topMatrix([105, 60.4], 0.8, P, "x"), "PROOF", { size: 5.6, tone: "mid", anchor: "middle" }));
  return o.join("");
}
function stands() {
  const o = [];
  // struts behind the boards, then the spine that all three boards stand on
  for (const x of [-98, -52, 50, 130]) o.push(S(k.slabOf(slab(x - 3, -56, 12, 9, 1.5), 0, 3, P, 3, 0.4), { tone: "mid" }), prism("x", [[-53.5, 3], [-49.5, 3], lean(62, 3), lean(66, 3)], x, x + 5));
  const spine = slab(-110, -27, 252, 13, 2);
  o.push(S(k.slabOf(spine, 0, 16, P, 4, 0.7), { tone: "mid", inner: L(k.sideSeam(spine, 4, P, 4) + k.sideSeam(spine, 13, P, 4), { tone: "faint" }) }));
  o.push(D([-100, -76, -52, 52, 76, 100, 124].map((x) => at([x, -14, 8.5])), { size: 0.5 }));
  return o.join("");
}
function easel(x0, x1) {
  const o = [];
  for (const x of [x0 + 6, x1 - 14]) o.push(S(k.slabOf(slab(x, -26, 9, 5, 1), 16, 7, P, 2, 0.3), { tone: "mid" }));
  o.push(board(x0, x1, -3.4, 80, 0.8, 4, { inner: L(onBoard(quadOn(x0 + 2.5, 11, x1 - 2.5, 77.5), 0.8), { tone: "faint" }) }));
  // two feed tapes, edge to edge
  for (const r of [26, 56]) o.push(L(k.segment([x0, ...lean(r, 0.8)], [x1, ...lean(r, 0.8)], P) + k.segment([x0, ...lean(r + 3.6, 0.8)], [x1, ...lean(r + 3.6, 0.8)], P), { tone: "faint" }));
  o.push(board(x0, x1, 3.6, 7.8, -5.2, 0.8, { tone: "mid" }));
  for (const x of [x0 + 6, x1 - 14]) o.push(S(k.slabOf(slab(x, -19, 9, 4.4, 1), 16, 6.4, P, 2, 0.3), { tone: "mid" }), D([at([x + 4.5, -14.6, 19.4])], { size: 0.45 }));
  return o.join("");
}
function blanks() {
  const o = [];
  for (const [n, d] of [[0, 0], [-0.8, 0.9], [-1.6, 0.2], [-2.4, 0.6]]) o.push(board(-C.step - C.sx + d, -C.step + C.sx + d, C.s0, C.s1, n - 0.7, n, { tone: "lo", paper: true }));
  return o.join("");
}
const metal = (part, x, y, w, d) => {
  const T = slab(x, y, w, d, 0.8);
  return S(k.slabOf(T, C.bed, C.type, P, 2, 0.4), { tone: "mid", crease: "lo" }) + ink(page(part, 0), (px, r) => at([px, r + C.yh, C.bed + C.type]), 0.62);
};
function forme() {
  const o = [];
  const bed = slab(-37, -11, 74, 69, 3);
  o.push(S(k.slabOf(bed, 0, C.bed, P, 5, 0.8), { tone: "mid", inner: L(k.sideSeam(bed, 3, P, 5), { tone: "faint" }) }));
  o.push(D([[-34, -8], [34, -8], [-34, 55], [34, 55]].map(([x, y]) => at([x, y, C.bed])), { size: 0.5 }));
  // the frame that holds the blocks: far bars first
  const bar = (x, y, w, d) => S(k.slabOf(slab(x, y, w, d, 0.8), C.bed, 9, P, 2, 0.4), { tone: "mid" });
  o.push(bar(-32, -10.6, 64, 4), bar(-32, -6.6, 4.4, 58.4));
  o.push(metal("services", -26, -6, 52, 14.5), metal("fees", -26, 9.5, 26, 20));
  o.push(`<g data-part="slot">@slot</g>`);
  o.push(metal("name", -26, 30.6, 52, 15.6));
  // spacing bar and three locking wedges between the blocks and the near bar
  o.push(S(k.slabOf(slab(-27, 46.8, 54, 1.8, 0.4), C.bed, 7, P, 2), { tone: "lo", crease: "none" }));
  for (const x of [-22, -5, 12]) o.push(S(k.slabOf(slab(x, 48.8, 10, 2.8, 0.6), C.bed, 8, P, 2, 0.3), { tone: "mid" }), D([at([x + 5, 50.2, C.bed + 8])], { size: 0.5 }));
  o.push(bar(27.6, -6.6, 4.4, 58.4), bar(-32, 51.8, 64, 4.2));
  o.push(D([[-29.8, 54], [29.8, 54], [-29.8, -8.6], [29.8, -8.6]].map(([x, y]) => at([x, y, C.bed + 9])), { size: 0.45 }));
  return o.join("");
}
const bearing = (x) => S(k.slabOf(slab(x, -26, 6, 12, 1.2), 16, 9.6, P, 3, 0.4), { tone: "mid" }) + D([at([x + 3, -23.4, 25.6]), at([x + 3, -16.6, 25.6])], { size: 0.45 });
function inkTable() {
  const o = [], x = -81, y = 24;
  o.push(S(k.cylinder(x, y, 15, 0, 2.4, P, 48), { tone: "mid" }), S(k.cylinder(x, y, 9, 2.4, 4, P, 36), { tone: "mid", crease: "none" }));
  o.push(S(k.cylinder(x, y, 27, 6.4, 3.4, P, 72, 0.7), { tone: "mid", inner: L(k.sideArc(x, y, 27, 7.8, P, 44), { tone: "faint" }) }));
  o.push(L(k.ring(x, y, 24.4, 9.8, P, 64), { tone: "lo" }), L(k.ring(x, y, 17, 9.8, P, 56) + k.ring(x, y, 9.6, 9.8, P, 40), { tone: "faint" }));
  // hand roller resting on the ink
  const ry = 15, rz = 15;
  o.push(prism("x", [[ry - 1.6, rz - 1.8], [ry + 15, rz + 3], [ry + 15, rz + 6], [ry - 1.6, rz + 1.8]], x - 17, x - 15));
  o.push(prism("x", disc(ry, rz, 5.2, 30), x - 14, x + 14, { round: true, tone: "hi" }));
  o.push(prism("x", disc(ry, rz, 1.7, 14), x + 14, x + 15, { round: true }));
  o.push(prism("x", [[ry - 1.6, rz - 1.8], [ry + 15, rz + 3], [ry + 15, rz + 6], [ry - 1.6, rz + 1.8]], x + 15, x + 17));
  o.push(prism("x", [[ry + 13, rz + 2.6], [ry + 16, rz + 2.6], [ry + 16, rz + 6], [ry + 13, rz + 6]], x - 17, x + 17));
  o.push(prism("y", disc(x, rz + 4.3, 1.5, 14), ry + 16, ry + 22, { round: true }));
  o.push(prism("y", disc(x, rz + 4.3, 2.9, 20), ry + 22, ry + 44, { round: true, tone: "hi" }));
  return o.join("");
}
const TRAY = slab(54, 13, 68, 36, 1.6);
function trayBack() {
  const o = [S(k.slabOf(TRAY, 0, 2, P, 3, 0.4), { tone: "mid" })];
  o.push(S(k.slabOf(slab(54, 13, 68, 2, 0.6), 2, 5, P, 2, 0.3), { tone: "mid" }), S(k.slabOf(slab(54, 15, 2, 34, 0.6), 2, 5, P, 2, 0.3), { tone: "mid" }));
  for (const [x, y] of C.spots) o.push(L(k.planOutline(slab(x - 1, y - 1, C.tw + 2, C.td + 2, 1), 2, P, 3), { tone: "faint" }));
  return o.join("");
}
function trayFront() {
  const o = [];
  [[60, 5], [66.4, 3.4], [71.2, 6.5], [79, 4], [84.4, 5.6], [91.4, 3.2], [96, 6], [103.6, 4.4], [109.4, 5.2]].forEach(([x, w], i) => o.push(S(k.slabOf(slab(x, 42.6, w, 4.4, 0.4), 2, 7.5, P, 1, 0.3), { tone: "mid" }), D([at([x + w / 2, 44.8, 9.5])], { size: 0.45, tone: i % 3 ? "mid" : "hi" })));
  o.push(S(k.slabOf(slab(120, 15, 2, 34, 0.6), 2, 5, P, 2, 0.3), { tone: "mid" }));
  return o.join("");
}

// ---- first frame ----
const PULL = C.feed + C.close + C.press + C.lift + C.out, HALF = PULL * 2 + C.swap;
const START = HALF * 40 + PULL - C.out;                 // platen open, first new print on it
const first = pose(START);
const place = (q) => k.translateAlong(P, [q.x, q.y, q.z]);
const kindOf = (i) => Math.floor(i / 2) % 2;
const push = (n) => [0, -n * Math.sin(C.open), n * Math.cos(C.open)];
const slotSvg = first.blocks.filter((b) => b.in).map((b) => `<g transform="${place(b)}">${block(b.kind, b.kind === first.live)}</g>`).join("");
const airSvg = first.blocks.map((b) => `<g data-air="${b.kind}">${b.in ? "" : `<g transform="${place(b)}">${block(b.kind, b.kind === first.live)}</g>`}</g>`).join("");
const old = [4, 3, 2, 1].map((age) => `<g data-old="${age}" transform="${k.translateAlong(P, [C.step + C.fan * Math.min(2, age - 1), ...push(-0.2 * (4 - age)).slice(1)])}">${sheet(C.open, kindOf(first.made - age))}</g>`).join("");

const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A small letterpress. Four metal blocks, one each for name, timings, fees and services, are locked in a frame. A hinged platen brings a blank sheet down on them and opens again with a printed doctor page. Prints line up on a rack at the right. When the timings block is swapped for another from the tray, the next print shows the new timings and everything else stays the same.",
  body: [
    base(), stands(), easel(-104, -40), blanks(), easel(40, 141), old,
    forme().replace("@slot", slotSvg), bearing(-40),
    prism("x", disc(C.yh, C.zh, 1.9, 16), -34, 34, { round: true }),
    `<g data-part="platen">${platen(first.a, `<g>${sheet(first.a, first.live)}</g>`)}</g>`, bearing(34),
    inkTable(), trayBack(), airSvg, trayFront(),
  ],
});

const live = `
const P = ${JSON.stringify(P)}, C = ${JSON.stringify(C)}, V = ${JSON.stringify(V)}, INK = ${JSON.stringify(INK)}, PARTS = ${JSON.stringify(PARTS)};
const k = { iso, pathOf, solidSvg, lineSvg, dotsSvg, slabOf, sideSeam, translateAlong };
const prism = ${prism.toString()};
const disc = ${disc.toString()};
const page = ${page.toString()};
const ink = ${ink.toString()};
const sheet = ${sheet.toString()};
const platen = ${platen.toString()};
const block = ${block.toString()};
const pose = ${pose.toString()};
const kindOf = ${kindOf.toString()}, push = ${push.toString()}, place = ${place.toString()};
const PULL = ${PULL}, HALF = ${HALF}, STOPS = [PULL - C.out, PULL * 2 - C.out, HALF - 0.01];
const lid = svg.querySelector('[data-part="platen"]'), slot = svg.querySelector('[data-part="slot"]');
const olds = [1, 2, 3, 4].map((a) => svg.querySelector('[data-old="' + a + '"]')), air = [0, 1].map((a) => svg.querySelector('[data-air="' + a + '"]'));
const flat = { "-1": sheet(C.open, -1), 0: sheet(C.open, 0), 1: sheet(C.open, 1) };
const metal = [0, 1].map((n) => [block(n, false), block(n, true)]);
const still = matchMedia("(prefers-reduced-motion: reduce)");
let t = ${START}, goal = t, v = 0, frame = 0, last = 0, touring = !still.matches, visible = false;
const was = {};
const put = (el, key, html) => { if (was[key] !== html) { was[key] = html; el.innerHTML = html; } };
function draw() {
  const o = pose(t), kind = o.printed ? o.now : -1;
  // sheet on the platen: a ready drawing that slides when the platen is open, a fresh one while it turns
  const n = o.dx < 0 ? 2.6 * o.dx / C.step : -0.8 * o.dx / C.step;
  const on = o.a === C.open ? '<g transform="' + translateAlong(P, [o.dx, ...push(n).slice(1)]) + '">' + flat[kind] + "</g>" : sheet(o.a, kind);
  put(lid, "lid", platen(o.a, on));
  olds.forEach((el, i) => {
    const age = i + 1, x = C.step + C.fan * Math.min(2, i + o.shift);
    put(el, "old" + i, flat[kindOf(o.made - age)]);
    el.setAttribute("transform", translateAlong(P, [x, ...push(-0.2 * (4 - age)).slice(1)]));
  });
  let seated = "";
  o.blocks.forEach((b) => {
    const html = '<g transform="' + place(b) + '">' + metal[b.kind][b.kind === o.live ? 1 : 0] + "</g>";
    if (b.in) seated = html;
    put(air[b.kind], "air" + b.kind, b.in ? "" : html);
  });
  put(slot, "slot", seated);
  if (readout.textContent !== o.say) readout.textContent = o.say;
  stage.setAttribute("aria-valuenow", o.n + 1); stage.setAttribute("aria-valuetext", o.say);
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  if (still.matches) t = goal;
  else {
    const want = touring ? 1 : Math.max(-3.2, Math.min(3.2, (goal - t) * 5));
    v += (want - v) * (1 - Math.exp(-dt / 0.14)); t += v * dt;
  }
  draw();
  const rest = !touring && Math.abs(goal - t) < 0.004 && Math.abs(v) < 0.02;
  frame = visible && !rest && !(still.matches) ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const go = (to) => { goal = to; touring = false; run(); };
const stopAt = (i) => Math.floor(i / 3) * HALF + STOPS[((i % 3) + 3) % 3];
const nearest = (x) => { const h = Math.floor(x / HALF), u = x - h * HALF; let i = 0; while (i < 2 && STOPS[i] < u - 0.02) i++; return h * 3 + i; };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("focus", () => { if (touring) { goal = t; v = 0; } }); // stop where it is, not where the tour began
let turn = null;
stage.addEventListener("pointerleave", () => { turn = null; });
stage.addEventListener("pointermove", (e) => {
  const b = svg.getBoundingClientRect(), f = Math.min(1, Math.max(0, ((e.clientX - b.left) / b.width - 0.08) / 0.84));
  if (turn === null) turn = Math.floor(t / HALF);
  go(turn * HALF + 0.05 + f * (HALF - 0.1));
});
stage.addEventListener("keydown", (e) => {
  const from = touring ? t : goal, i = nearest(from), here = Math.abs(stopAt(i) - from) < 0.03;
  const n = { ArrowRight: here ? i + 1 : i, ArrowUp: here ? i + 1 : i, ArrowLeft: i - 1, ArrowDown: i - 1, Home: Math.floor(i / 3) * 3, End: Math.floor(i / 3) * 3 + 2 }[e.key];
  if (n === undefined) return; e.preventDefault(); go(stopAt(n));
});
draw();
`;

export default {
  fig: "Fig 1", title: "One forme, many prints", hint: "Hover, tap or arrow keys: print, swap a block", readout: first.say,
  keys: [{ mark: "lit", label: "Timings block: the one thing the doctor changed" }, { mark: "raised", label: "Name, fees and services blocks: stay locked" }, { mark: "flat", label: "Rack: every print, newest in front" }],
  caption: "The doctor's profile is the forme: metal blocks locked in a frame. Every pull of the platen prints the same page, so the website, the booking chat and the doctor card in the app cannot disagree. Change one block and only that part of the next print changes.",
  stage: `role="slider" aria-label="Letterpress: arrow keys print, print again, then swap the timings block" aria-valuemin="1" aria-valuemax="3" aria-valuenow="1" aria-valuetext="${first.say}"`,
  svg, live,
};

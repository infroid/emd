// The module cabinet: sixteen drawers in one frame. The size knob decides which drawers slide open.
import * as k from "./kit/iso-kit.mjs";

const WIDTH = 680, HEIGHT = 500;
const COLS = 4, ROWS = 4, CW = 54, RH = 29, GAP = 2;
const X0 = -COLS * CW / 2, FRONT = 34, BACK = -42, Z0 = 10;
const CASE = { x: X0 - 6, y: BACK, w: COLS * CW + 12, d: FRONT - BACK, r: 3 };
const TOP = Z0 + ROWS * RH + 3;
const LID = { x: CASE.x - 3, y: CASE.y - 3, w: CASE.w + 6, d: CASE.d + 8, r: 4 };
const LID_H = 6, LID_TOP = TOP + LID_H;
const KNOB = [58, 8];
// drawer order, bottom row first: which tier (1-4) opens it first
const TIER = [1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 4];
const OPEN = [46, 38, 30, 22];

const P = k.fitProjection([...k.boxCorners(CASE, -8, LID_TOP), [X0, FRONT + 50, 0], [-X0, FRONT + 50, 0], [-60, -10, LID_TOP + 44]], WIDTH, HEIGHT, { pad: 26, azimuth: 60 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));

function carcass() {
  const o = [`<path class="iso-halo" d="${k.haloOf(slab(CASE.x - 4, CASE.y, CASE.w + 8, CASE.d + 34, 6), -8, 6, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(CASE, 9))) o.push(S(k.cylinder(x, y, 6, -8, 1.8, P, 26), { tone: "lo" }), S(k.cylinder(x, y, 4.4, -6.2, 6.2, P, 24), { tone: "mid" }));
  o.push(S(k.slabOf(slab(CASE.x - 2, CASE.y - 2, CASE.w + 4, CASE.d + 4, 3), 0, 7, P, 5, 0.8), { tone: "mid", inner: L(k.sideSeam(slab(CASE.x - 2, CASE.y - 2, CASE.w + 4, CASE.d + 4, 3), 3.4, P, 5), { tone: "faint" }) }));
  o.push(S(k.slabOf(CASE, 7, TOP - 7, P, 5), { tone: "mid" }));
  // side panel: frame lines and rivets on the +x face
  const xs = CASE.x + CASE.w;
  const face = (y0, y1, z0, z1) => k.pathOf([[xs, y0, z0], [xs, y1, z0], [xs, y1, z1], [xs, y0, z1]].map((p) => k.iso(p, P)), true);
  o.push(L(face(CASE.y + 7, FRONT - 7, 16, TOP - 8), { tone: "lo" }), L(face(CASE.y + 10, FRONT - 10, 19, TOP - 11), { tone: "faint" }));
  o.push(D([[CASE.y + 4, 11], [FRONT - 4, 11], [CASE.y + 4, TOP - 4], [FRONT - 4, TOP - 4]].map(([y, z]) => at([xs, y, z])), { size: 0.5 }));
  // front openings
  for (let r = 0; r < ROWS; r++) for (let c = 0; c < COLS; c++) {
    const x = X0 + c * CW + GAP / 2, z = Z0 + r * RH + GAP / 2;
    o.push(L(k.pathOf([[x, FRONT, z], [x + CW - GAP, FRONT, z], [x + CW - GAP, FRONT, z + RH - GAP], [x, FRONT, z + RH - GAP]].map((p) => k.iso(p, P)), true), { tone: "faint" }));
  }
  return o.join("");
}

// one drawer pulled out by `out`; rebuilt when it moves, so nothing has to be clipped at the case front
const drawer = (i, out, lit) => {
  const c = i % COLS, r = Math.floor(i / COLS);
  const x = X0 + c * CW + GAP / 2, z = Z0 + r * RH + GAP / 2, w = CW - GAP, h = RH - GAP;
  const slab = (x, y, w, d, r) => ({ x, y, w, d, r });
  const o = [], y1 = FRONT + out;
  const tone = lit ? "hi" : "mid";
  if (out > 1) {
    const inner = { crease: "none", tone: "lo" };
    o.push(k.solidSvg(k.slabOf(slab(x + 3, FRONT, w - 6, out, 0), z + 2, 2, P, 1), inner));
    o.push(k.solidSvg(k.slabOf(slab(x + 3, FRONT, 2, out, 0), z + 4, h - 10, P, 1), inner));
    // hanging files, only those already outside the case
    const n = 3 + (i * 7) % 4;
    for (let f = n; f >= 1; f--) {
      const y = y1 - f * 5.2 - 1.5;
      if (y < FRONT + 0.6) continue;
      const tall = h - 9 + ((i + f) % 3);
      o.push(k.solidSvg(k.slabOf(slab(x + 6, y, w - 12, 1.1, 0), z + 4, tall, P, 1), { crease: "none", tone: "mid" }));
      o.push(k.solidSvg(k.slabOf(slab(x + 8 + ((f * 9 + i * 4) % 26), y, 9, 1.1, 0), z + 4 + tall, 2.4, P, 1), { crease: "none", tone: "mid" }));
    }
    o.push(k.solidSvg(k.slabOf(slab(x + w - 5, FRONT, 2, out, 0), z + 4, h - 10, P, 1), inner));
  }
  const F = slab(x, y1, w, 3, 0.8);
  o.push(k.solidSvg(k.slabOf(F, z, h, P, 2, 0.5), { tone, lit, crease: "lo" }));
  const y = y1 + 3;
  const quad = (a, b, c0, d) => k.pathOf([[a, y, c0], [b, y, c0], [b, y, d], [a, y, d]].map((p) => k.iso(p, P)), true);
  o.push(k.lineSvg(quad(x + 15, x + w - 15, z + h - 11, z + h - 4), { tone: "lo" }));
  o.push(k.lineSvg(k.segment([x + 18, y, z + h - 7.5], [x + 18 + 6 + (i * 5) % 10, y, z + h - 7.5], P), { tone: "lo", free: true }));
  o.push(k.dotsSvg([[x + 4, z + 4], [x + w - 4, z + 4], [x + 4, z + h - 4], [x + w - 4, z + h - 4]].map(([a, b]) => k.iso([a, y, b], P)), { size: 0.4 }));
  // pull: two posts and a bar
  const m = x + w / 2;
  for (const px of [m - 8, m + 6]) o.push(k.solidSvg(k.slabOf(slab(px, y, 2, 2.6, 0.3), z + 6, 2.4, P, 1), { crease: "none", tone }));
  o.push(k.solidSvg(k.slabOf(slab(m - 9.5, y + 2.4, 19, 2, 0.8), z + 5.8, 2.8, P, 2), { tone, lit }));
  return o.join("");
};

// four little buildings on the lid, one per tier
function house(x, y, w, d, floors) {
  const o = [], z = LID_TOP + 1.4, fh = 7.4, h = floors * fh;
  o.push(S(k.slabOf(slab(x - 2, y - 2, w + 4, d + 4, 1.4), LID_TOP, 1.4, P, 3), { tone: "lo", crease: "none" }));
  o.push(S(k.slabOf(slab(x, y, w, d, 0.8), z, h, P, 2, 0.4), { tone: "mid" }));
  const yf = y + d, quad = (a, b, c, e) => k.pathOf([[a, yf, c], [b, yf, c], [b, yf, e], [a, yf, e]].map(at), true);
  let win = "";
  const n = Math.max(2, Math.round(w / 6));
  for (let f = 0; f < floors; f++) for (let i = 0; i < n; i++) {
    const cx = x + (i + 0.5) * w / n;
    if (f === 0 && i === Math.floor(n / 2)) win += quad(cx - 1.7, cx + 1.7, z, z + 5.2); else win += quad(cx - 1.3, cx + 1.3, z + f * fh + 2.2, z + f * fh + 5.2);
  }
  o.push(L(win, { tone: "lo" }));
  o.push(S(k.slabOf(slab(x - 0.8, y - 0.8, w + 1.6, d + 1.6, 1), z + h, 1.4, P, 2), { tone: "mid" }));
  return o.join("");
}
function lid() {
  const o = [S(k.slabOf(LID, TOP, LID_H, P, 6, 1), { tone: "mid", inner: L(k.sideSeam(LID, TOP + 2.4, P, 6), { tone: "faint" }) })];
  o.push(L(k.planOutline(k.insetPlan(LID, 4), LID_TOP, P), { tone: "faint" }));
  o.push(house(-104, -26, 13, 13, 1), house(-78, -28, 20, 16, 2), house(-44, -30, 26, 18, 4));
  o.push(house(-4, -32, 13, 12, 2), house(13, -32, 13, 12, 3), house(30, -32, 13, 12, 2));
  // knob base and scale
  o.push(S(k.cylinder(KNOB[0], KNOB[1], 21, LID_TOP, 2, P, 60), { tone: "mid" }));
  const t = k.radialTicks(KNOB[0], KNOB[1], 20, 4, 1, LID_TOP + 2, [3.4, 3.4], P, Math.PI * 0.62, Math.PI * 1.0);
  o.push(L(t.major + t.minor, { tone: "mid" }));
  o.push(S(k.cylinder(KNOB[0], KNOB[1], 13.5, LID_TOP + 2, 8, P, 48, 0.7), { tone: "hi" }), L(k.knurl(KNOB[0], KNOB[1], 13.5, LID_TOP + 2, LID_TOP + 10, 54, P), { tone: "lo" }));
  o.push(L(k.ring(KNOB[0], KNOB[1], 9.5, LID_TOP + 10, P, 40), { tone: "lo" }));
  o.push(`<path data-part="pointer" class="iso-line" data-tone="lit" data-free d="${pointer(0)}" style="stroke-width:1.6"/>`);
  o.push(D(k.corners(LID, 8).map(([x, y]) => at([x, y, LID_TOP])), { size: 0.5 }));
  return o.join("");
}
const stopAngle = (t) => Math.PI * 0.62 + t * Math.PI / 4;
const pointer = (t) => { const a = stopAngle(t); return k.lineOnTop([KNOB[0], KNOB[1]], [KNOB[0] + Math.sin(a) * 12.2, KNOB[1] - Math.cos(a) * 12.2], LID_TOP + 10, P); };

const order = []; for (let c = 0; c < COLS; c++) for (let r = 0; r < ROWS; r++) order.push(r * COLS + c);
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A filing cabinet with sixteen drawers in one frame. A knob on the lid picks the size of the customer: solo clinic, clinic, hospital or chain. Only the drawers that customer needs slide open. The frame, the lock and the runners are the same for everyone.",
  body: [carcass(), ...order.map((i) => `<g data-drawer="${i}">${drawer(i, TIER[i] === 1 ? OPEN[Math.floor(i / COLS)] : 0, TIER[i] === 1)}</g>`), lid()],
});

const live = `
const P = ${JSON.stringify(P)};
const COLS = ${COLS}, CW = ${CW}, RH = ${RH}, GAP = ${GAP}, X0 = ${X0}, FRONT = ${FRONT}, Z0 = ${Z0}, LID_TOP = ${LID_TOP}, KNOB = ${JSON.stringify(KNOB)};
const TIER = ${JSON.stringify(TIER)}, OPEN = ${JSON.stringify(OPEN)};
const k = { pathOf, iso, solidSvg, lineSvg, dotsSvg, slabOf, segment, lineOnTop };
const drawer = ${drawer.toString()};
const stopAngle = ${stopAngle.toString()};
const pointer = ${pointer.toString()};
const boxes = TIER.map((_, i) => svg.querySelector('[data-drawer="' + i + '"]'));
const hand = svg.querySelector('[data-part="pointer"]');
const still = matchMedia("(prefers-reduced-motion: reduce)");
const NAME = ["Solo clinic", "Clinic", "Hospital", "Chain"];
let tier = 0, turn = 0, out = TIER.map((t, i) => t === 1 ? OPEN[Math.floor(i / COLS)] : 0), shown = out.map((v, i) => v + (TIER[i] === 1 ? 1000 : 0));
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false, idle = 0;
function draw() {
  boxes.forEach((el, i) => { const on = TIER[i] <= tier + 1, key = Math.round(out[i] * 10) / 10 + (on ? 1000 : 0); if (key !== shown[i]) { shown[i] = key; el.innerHTML = drawer(i, out[i], on); } });
  hand.setAttribute("d", pointer(turn));
  const n = TIER.filter((t) => t <= tier + 1).length, text = NAME[tier] + " · " + n + " of 16 drawers open";
  if (readout.textContent !== text) readout.textContent = text;
  stage.setAttribute("aria-valuenow", tier + 1); stage.setAttribute("aria-valuetext", text);
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  if (touring) { clock += dt; tier = Math.floor(clock / 2.4) % 4; }
  let moving = false;
  const go = (a, b, t) => { if (still.matches || Math.abs(b - a) < 0.05) return b; moving = true; return a + (b - a) * (1 - Math.exp(-dt / t)); };
  turn = go(turn, tier, 0.16);
  out = out.map((v, i) => go(v, TIER[i] <= tier + 1 ? OPEN[Math.floor(i / COLS)] : 0, 0.2 + (i % COLS) * 0.05));
  draw();
  frame = visible && (touring || moving) ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const pick = (t) => { tier = Math.min(3, Math.max(0, t)); touring = false; clearTimeout(idle); idle = setTimeout(() => { touring = !still.matches; clock = tier * 2.4; run(); }, 4200); run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); const t = Math.min(3, Math.max(0, Math.floor(((e.clientX - b.left) / b.width - 0.1) / 0.8 * 4))); if (t !== tier || touring) pick(t); });
stage.addEventListener("keydown", (e) => { const t = { ArrowRight: tier + 1, ArrowUp: tier + 1, ArrowLeft: tier - 1, ArrowDown: tier - 1, Home: 0, End: 3 }[e.key]; if (t === undefined) return; e.preventDefault(); pick(t); });
draw();
`;

export default {
  fig: "Fig 1", title: "One cabinet, sixteen drawers", hint: "Hover or arrow keys: pick the customer size", readout: "Solo clinic · 9 of 16 drawers open",
  keys: [{ mark: "lit", label: "Open drawers: the projects this customer uses" }, { mark: "raised", label: "Closed drawers: built in, switched off" }, { mark: "flat", label: "One frame: one login, one record, one API" }],
  caption: "Every customer gets the same cabinet. A solo clinic opens 9 drawers, some with only a few files in them. A chain opens all 16. Growing means opening a drawer, not moving to a new cabinet.",
  stage: `role="slider" aria-label="Customer size: arrow keys move from solo clinic to chain" aria-valuemin="1" aria-valuemax="4" aria-valuenow="1" aria-valuetext="Solo clinic, 9 of 16 drawers open"`,
  svg, live,
};

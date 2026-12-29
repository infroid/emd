// The signing press: three flag pins hold the press up. Only when every pin is down can the stamp reach the sheet.
import * as k from "./kit/iso-kit.mjs";

const WIDTH = 640, HEIGHT = 420;
const PLATE = { x: -140, y: -70, w: 280, d: 140, r: 8 };
const TRAY = { x: -30, y: -28, w: 60, d: 56, r: 2.5 };
const TRAY_Z = 6, TRAY_TOP = 10, PAPER_TOP = 10.8;
const POSTS = [[-16, -50], [-16, 50]];
const POST_TOP = 128;
const HEAD = { x: -27, y: -60, w: 54, d: 120, r: 5 };
const HEAD_H = 9;
const STAMP_DROP = 30;                       // stamp face sits this far under the crosshead
const RAM_DOWN = PAPER_TOP + STAMP_DROP;     // crosshead underside when the stamp touches the sheet
const RAM_UP = 78;
const PIN_BLOCK = { x: -5, y: 40, w: 31, d: 20, r: 2.5 };
const PIN_BASE = 18;
const PINS = [[1, 50], [10.5, 50], [20, 50]];
const PIN_UP = 64, PIN_DOWN = 24;
const OUT_X = 92;

const P = k.fitProjection([...k.boxCorners(PLATE, -17, 0), [-16, -50, POST_TOP + 14], [-16, 50, POST_TOP + 14]], WIDTH, HEIGHT, { pad: 26, azimuth: 47 });
const at = (p) => k.iso(p, P);
const S = (p, s) => k.solidSvg(p, s), L = (d, s) => k.lineSvg(d, s), D = (p, s) => k.dotsSvg(p, s);
const byDepth = (pts) => [...pts].sort((a, b) => k.depthOf([a[0], a[1], 0], P) - k.depthOf([b[0], b[1], 0], P));
const slab = (x, y, w, d, r = 1.5) => ({ x, y, w, d, r });

function base() {
  const o = [`<path class="iso-halo" d="${k.haloOf(PLATE, -17, 12, P)}"/>`];
  for (const [x, y] of byDepth(k.corners(PLATE, 22))) {
    o.push(S(k.cylinder(x, y, 7, -17, 1.6, P, 28), { tone: "lo" }), S(k.cylinder(x, y, 5.4, -15.4, 3.4, P, 28), { tone: "mid" }));
  }
  o.push(S(k.slabOf(PLATE, -12, 12, P, 8, 1.6), { tone: "mid", inner: L(k.sideSeam(PLATE, -8, P, 8), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(PLATE, 5), 0, P), { tone: "lo" }));
  const screws = k.corners(PLATE, 11);
  o.push(L(screws.map(([x, y]) => k.ring(x, y, 2.2, 0, P, 16)).join(""), { tone: "lo" }), D(screws.map(([x, y]) => at([x, y, 0])), { size: 0.5 }));
  // travel rule along the near edge
  const strip = slab(30, PLATE.y + PLATE.d - 15, 92, 7, 1);
  o.push(S(k.slabOf(strip, 0, 0.6, P, 3), { tone: "lo", crease: "none" }));
  const t = k.topTicks(strip.x + 4, strip.x + strip.w - 4, 4, 5, strip.y + 0.8, 0.6, [2, 3.6], P);
  o.push(L(t.minor, { tone: "lo" }), L(t.major, { tone: "mid" }));
  // name plate
  const tag = slab(-124, 42, 46, 16, 2);
  o.push(S(k.slabOf(tag, 0, 0.8, P, 4), { tone: "lo" }), L(k.planOutline(k.insetPlan(tag, 1.6), 0.8, P), { tone: "faint" }));
  o.push(k.faceTextSvg(k.topMatrix([-101, 52.5], 0.8, P, "x"), "SIGN", { size: 7, tone: "mid", anchor: "middle" }));
  return o.join("");
}
function rails() {
  const o = [];
  for (const y of [-21, 15]) {
    o.push(S(k.slabOf(slab(-122, y, 250, 6, 1), 0, 4, P, 3, 0.4), { tone: "mid" }));
    o.push(D([-112, -76, -40, 40, 76, 112].map((x) => at([x, y + 3, 4])), { size: 0.4 }));
  }
  o.push(S(k.slabOf(slab(-128, -27, 5, 54, 1.2), 0, 8, P, 3, 0.5), { tone: "mid" }), D([at([-125.5, -21, 8]), at([-125.5, 21, 8])], { size: 0.45 }));
  o.push(S(k.slabOf(slab(127, -27, 6, 54, 1.4), 0, 11, P, 3, 0.5), { tone: "mid" }), D([at([130, -21, 11]), at([130, 21, 11])], { size: 0.45 }));
  // the way out: a floor plate with an open window under the rails
  const bay = slab(56, -38, 70, 76, 4);
  o.unshift(S(k.slabOf(bay, 0, 0.8, P, 5), { tone: "lo" }), L(k.planOutline(k.insetPlan(bay, 2.4), 0.8, P, 5), { tone: "faint" }), D(k.dotGrid(66, -7, 11, 4, 5, 0.8, P), { size: 0.45, tone: "lo" }));
  return o.join("");
}
// waiting drafts on the left
function drafts() {
  const o = [];
  const bed = slab(-117, -31, 58, 62, 2.5);
  o.push(S(k.slabOf(bed, 4, 4, P, 4, 0.5), { tone: "mid" }));
  o.push(S(k.slabOf(slab(-117, -31, 4, 62, 1.5), 8, 12, P, 3, 0.4), { tone: "mid" }));
  [0, 1, 2, 3].forEach((i) => o.push(S(k.slabOf(slab(-110 + i * 0.7, -26 + (i % 2) * 0.8, 46, 50, 1.5), 8 + i * 1.1, 0.9, P, 2), { tone: "lo", crease: "none" })));
  const z = 8 + 3 * 1.1 + 0.9;
  o.push(L([-19, -13, -7, 1, 7, 13].map((y, i) => k.lineOnTop([-103, y], [-103 + [30, 24, 34, 28, 34, 18][i], y], z, P)).join(""), { tone: "faint", free: true }));
  o.push(S(k.slabOf(slab(-117, -31, 54, 4, 1.5), 8, 8, P, 3, 0.4), { tone: "mid" }));
  o.push(S(k.slabOf(slab(-117, 27, 54, 4, 1.5), 8, 8, P, 3, 0.4), { tone: "mid" }));
  return o.join("");
}
function tray() {
  const o = [];
  for (const x of [-22, 16]) o.push(S(k.slabOf(slab(x, 13, 6, 10, 1.5), 4, 2, P, 3), { tone: "lo", crease: "none" }));
  o.push(S(k.slabOf(TRAY, TRAY_Z, TRAY_TOP - TRAY_Z, P, 5, 0.6), { tone: "mid" }));
  o.push(D(k.corners(TRAY, 3).map(([x, y]) => at([x, y, TRAY_TOP])), { size: 0.4 }));
  const sheet = slab(-23, -24, 46, 48, 1);
  o.push(S(k.slabOf(sheet, TRAY_TOP, PAPER_TOP - TRAY_TOP, P, 2), { tone: "hi", crease: "none" }));
  o.push(L([-17, -12, -4, 2, 8].map((y, i) => k.lineOnTop([-17, y], [-17 + [16, 30, 33, 27, 31][i], y], PAPER_TOP, P)).join(""), { tone: "mid", free: true }));
  o.push(D([-4, 2, 8].map((y) => at([-20, y, PAPER_TOP])), { size: 0.7, tone: "hi" }));
  o.push(L(k.lineOnTop([-17, 18.5], [16, 18.5], PAPER_TOP, P), { tone: "lo", free: true }));
  const seal = k.ring(0, 0, 8.5, PAPER_TOP, P, 40) + k.ring(0, 0, 6.6, PAPER_TOP, P, 36) + k.onTop([[-3.4, 0.4], [-0.8, 3], [3.8, -2.8]], PAPER_TOP, P);
  o.push(`<g data-part="seal" opacity="0">${L(seal, { tone: "lit", free: true })}</g>`);
  for (const y of [-29.4, 25]) o.push(S(k.slabOf(slab(-6, y, 12, 4.4, 1.2), TRAY_TOP, 2.6, P, 2, 0.3), { tone: "mid" }));
  return o.join("");
}
const foot = ([x, y]) => S(k.slabOf(slab(x - 11, y - 9, 22, 18, 2.5), 0, 6, P, 4, 0.6), { tone: "mid" }) + D([at([x - 7.5, y + 5.5, 6]), at([x + 7.5, y + 5.5, 6]), at([x + 7.5, y - 5.5, 6])], { size: 0.45 })
  + S(k.cylinder(x, y, 6, 6, 4, P, 28), { tone: "mid" });
const lowPost = ([x, y]) => S(k.cylinder(x, y, 3.6, 10, POST_TOP - 22, P, 28), { tone: "mid", crease: "none", inner: L([20, 30, 40, 50].map((z) => k.sideArc(x, y, 3.6, z, P, 16)).join(""), { tone: "faint" }) });
// what shows above the press head: rebuilt each frame from the top of its collar to the beam
const above = (x, y, r, z) => k.solidSvg(k.cylinder(x, y, r, z, POST_TOP - 12 - z, P, 28), { tone: "mid", crease: "none" });

function pinBlock() {
  const o = [S(k.slabOf(PIN_BLOCK, 0, PIN_BASE, P, 4, 0.6), { tone: "mid", inner: L(k.sideSeam(PIN_BLOCK, 5, P, 4), { tone: "faint" }) })];
  o.push(D([at([PIN_BLOCK.x + 3, PIN_BLOCK.y + 3, PIN_BASE]), at([PIN_BLOCK.x + PIN_BLOCK.w - 3, PIN_BLOCK.y + 3, PIN_BASE])], { size: 0.4 }));
  PINS.forEach(([x, y]) => o.push(S(k.cylinder(x, y, 4, PIN_BASE, 3, P, 24), { tone: "mid" })));
  return o.join("");
}
// a pin is drawn at full height and clipped at its bushing, so it sinks into the block
const pinZ = PIN_BASE + 3;
function pin(i) {
  const [x, y] = PINS[i];
  const h = PIN_UP - pinZ;
  const body = S(k.cylinder(x, y, 2.3, pinZ, h - 4, P, 20), { tone: "hi", crease: "none" }) + L([0.35, 0.7].map((f) => k.sideArc(x, y, 2.3, pinZ + h * f, P, 14)).join(""), { tone: "lo" })
    + S(k.cylinder(x, y, 3.5, PIN_UP - 4, 4, P, 24), { tone: "hi" });
  const [cx, cy] = at([x, y, pinZ]);
  const rx = 9 * P.scale, top = cy - 90 * P.scale;
  return `<clipPath id="dr-pin${i}"><path data-hold d="M${(cx - rx).toFixed(1)} ${top.toFixed(1)}H${(cx + rx).toFixed(1)}V${cy.toFixed(1)}A${(2.3 * P.scale).toFixed(1)} ${(1.2 * P.scale).toFixed(1)} 0 0 1 ${(cx - rx).toFixed(1)} ${cy.toFixed(1)}Z"/></clipPath><g clip-path="url(#dr-pin${i})" data-pinclip="${i}"><g data-pin="${i}">${body}</g></g>`;
}
// the moving press, built with the crosshead underside at z = 0
function stamp() {
  const o = [];
  o.push(S(k.cylinder(0, 0, 9.5, -STAMP_DROP, 3, P, 40), { tone: "hi", lit: true }));
  o.push(S(k.cylinder(0, 0, 11, -STAMP_DROP + 3, 7, P, 44, 0.6), { tone: "hi", lit: true, inner: L(k.sideArc(0, 0, 11, -STAMP_DROP + 6.5, P, 28), { tone: "lo" }) }));
  o.push(S(k.cylinder(0, 0, 5.4, -STAMP_DROP + 10, STAMP_DROP - 10, P, 28), { tone: "hi", crease: "none", lit: true }));
  return o.join("");
}
function head() {
  const o = [S(k.slabOf(HEAD, 0, HEAD_H, P, 6, 0.9), { tone: "hi", lit: true, crease: "lo", inner: L(k.sideSeam(HEAD, 3, P, 6), { tone: "faint" }) })];
  o.push(L(k.planOutline(k.insetPlan(HEAD, 4), HEAD_H, P), { tone: "faint" }));
  o.push(D(k.corners(HEAD, 7).map(([x, y]) => at([x, y, HEAD_H])), { size: 0.5 }));
  for (const [x, y] of POSTS) o.push(S(k.cylinder(x, y, 6.4, HEAD_H, 7, P, 28), { tone: "mid" }));
  o.push(S(k.cylinder(0, 0, 8, HEAD_H, 3, P, 32), { tone: "mid" }));
  return o.join("");
}
function bridge() {
  const o = [];
  const beam = slab(-25, -60, 34, 120, 5);
  o.push(S(k.slabOf(beam, POST_TOP - 12, 9, P, 6, 0.9), { tone: "mid", inner: L(k.sideSeam(beam, POST_TOP - 8, P, 6), { tone: "faint" }) }));
  o.push(L(k.planOutline(k.insetPlan(beam, 4), POST_TOP - 3, P), { tone: "faint" }));
  for (const [x, y] of byDepth(POSTS)) {
    o.push(S(k.cylinder(x, y, 6, POST_TOP - 3, 3, P, 6), { tone: "mid" }), S(k.cylinder(x, y, 3.6, POST_TOP, 5, P, 24), { tone: "mid" }));
  }
  // hand wheel
  o.push(S(k.cylinder(0, 0, 5.4, POST_TOP - 3, 6, P, 28), { tone: "mid" }));
  o.push(S(k.cylinder(0, 0, 21, POST_TOP + 3, 3.4, P, 60, 0.6), { tone: "mid" }), L(k.knurl(0, 0, 21, POST_TOP + 3, POST_TOP + 6.4, 84, P), { tone: "lo" }));
  o.push(L(k.ring(0, 0, 16.5, POST_TOP + 6.4, P, 56), { tone: "lo" }), L(k.ring(0, 0, 6.5, POST_TOP + 6.4, P, 32), { tone: "lo" }));
  o.push(`<path data-part="spokes" class="iso-line" data-tone="mid" d="${spokes(0)}"/>`);
  o.push(S(k.cylinder(0, 0, 4, POST_TOP + 6.4, 3, P, 24), { tone: "mid" }));
  return o.join("");
}
const spokes = (a) => [0, 1, 2, 3, 4].map((i) => { const t = a + i * Math.PI * 0.4; return k.lineOnTop([Math.cos(t) * 6.5, Math.sin(t) * 6.5], [Math.cos(t) * 16.5, Math.sin(t) * 16.5], POST_TOP + 6.4, P); }).join("");

// A vertical spring: the kit's coil runs on x or y, so this one is drawn here with the same front/back split.
const vcoil = (z0, z1, r, turns) => {
  const n = turns * 20, back = [], front = [], face = 47 * Math.PI / 180;
  let run = [], side = null;
  const flush = () => { if (run.length > 1) (side ? front : back).push(k.pathOf(run)); };
  for (let i = 0; i <= n; i++) {
    const a = i / n * turns * Math.PI * 2, p = k.iso([Math.cos(a) * r, Math.sin(a) * r, z0 + (z1 - z0) * i / n], P);
    const f = Math.cos(a - face) >= 0;
    if (side !== null && f !== side) { run.push(p); flush(); run = [p]; } else run.push(p);
    side = f;
  }
  flush();
  return { back: back.join(""), front: front.join("") };
};
const c0 = vcoil(PIN_UP + HEAD_H + 3, POST_TOP - 12, 6, 6);

const back = byDepth(POSTS)[0], near = byDepth(POSTS)[1];
const svg = k.figureSvg({
  width: WIDTH, height: HEIGHT,
  label: "A signing press. A draft prescription lies on a tray under a stamp. Three pins, one for each open flag, stand under the press head and hold it up. When a flag is resolved its pin sinks. Only with all three pins down can the stamp reach the sheet, and only then does the tray slide out to the patient.",
  body: [
    base(), rails(), drafts(), foot(back), lowPost(back),
    `<g data-part="tray">${tray()}</g>`,
    `<g data-part="stamp" transform="${k.translateAlong(P, [0, 0, PIN_UP])}">${stamp()}</g>`,
    foot(near), lowPost(near), pinBlock(), pin(0), pin(1), pin(2),
    `<g data-part="head" transform="${k.translateAlong(P, [0, 0, PIN_UP])}">${head()}</g>`,
    `<g data-part="post-back">${above(...back, 3.6, PIN_UP + HEAD_H + 7)}</g>`,
    `<path data-part="coil-back" class="iso-line" data-tone="lo" data-free d="${c0.back}"/>`,
    `<g data-part="rod">${above(0, 0, 3, PIN_UP + HEAD_H + 3)}</g>`,
    `<path data-part="coil-front" class="iso-line" data-tone="mid" data-free d="${c0.front}"/>`,
    `<g data-part="post-near">${above(...near, 3.6, PIN_UP + HEAD_H + 7)}</g>`, bridge(),
  ],
});

const live = `
const P = ${JSON.stringify(P)};
const HEAD_H = ${HEAD_H}, POST_TOP = ${POST_TOP}, PIN_UP = ${PIN_UP}, PIN_DOWN = ${PIN_DOWN}, RAM_UP = ${RAM_UP}, RAM_DOWN = ${RAM_DOWN}, OUT_X = ${OUT_X};
const part = (n) => svg.querySelector('[data-part="' + n + '"]');
const tray = part("tray"), stamp = part("stamp"), head = part("head"), seal = part("seal"), wheel = part("spokes"), cb = part("coil-back"), cf = part("coil-front");
const pins = [0, 1, 2].map((i) => svg.querySelector('[data-pin="' + i + '"]'));
const spokes = ${spokes.toString().replaceAll("k.", "").replace("POST_TOP", "POST_TOP")};
const k = { pathOf, iso, solidSvg, cylinder };
const above = ${above.toString()};
const BACK = ${JSON.stringify(back)}, NEAR = ${JSON.stringify(near)}, postBack = part("post-back"), postNear = part("post-near"), rod = part("rod");
const vcoil = ${vcoil.toString()};
const still = matchMedia("(prefers-reduced-motion: reduce)");
const SAY = ["3 flags open · signing locked", "2 flags open · signing locked", "1 flag open · signing locked", "0 flags · doctor signs", "signed · sent to patient"];
let stop = 0, x = 0, marked = false, send = false, ram = { at: PIN_UP, rate: 0 }, pin = [PIN_UP, PIN_UP, PIN_UP];
let frame = 0, last = 0, clock = 0, touring = !still.matches, visible = false;
const ease = (a, b, dt, t) => still.matches ? b : (Math.abs(b - a) < 0.02 ? b : a + (b - a) * (1 - Math.exp(-dt / t)));
function draw() {
  tray.setAttribute("transform", translateAlong(P, [x, 0, 0]));
  stamp.setAttribute("transform", translateAlong(P, [0, 0, ram.at]));
  head.setAttribute("transform", translateAlong(P, [0, 0, ram.at]));
  pins.forEach((p, i) => p.setAttribute("transform", translateAlong(P, [0, 0, pin[i] - PIN_UP])));
  wheel.setAttribute("d", spokes((RAM_UP - ram.at) / 14));
  const c = vcoil(ram.at + HEAD_H + 3, POST_TOP - 12, 6, 6);
  const top = ram.at + HEAD_H;
  postBack.innerHTML = above(...BACK, 3.6, top + 7); postNear.innerHTML = above(...NEAR, 3.6, top + 7); rod.innerHTML = above(0, 0, 3, top + 3);
  cb.setAttribute("d", c.back); cf.setAttribute("d", c.front);
  seal.setAttribute("opacity", marked ? 1 : 0);
  if (readout.textContent !== SAY[stop]) readout.textContent = SAY[stop];
  stage.setAttribute("aria-valuenow", stop); stage.setAttribute("aria-valuetext", SAY[stop]);
}
function tick(now) {
  const dt = last ? Math.min((now - last) / 1000, 1 / 30) : 1 / 60; last = now;
  if (touring) { clock += dt; stop = Math.floor(clock / 1.7) % 5; }
  const out = stop === 4 && marked && ram.at > RAM_DOWN + 14 ? OUT_X : 0;
  if (stop < 3 && x < 1) marked = false;
  x = ease(x, out, dt, 0.32);
  const home = x < 1;
  pin = pin.map((z, i) => ease(z, stop > i || (!home) ? PIN_DOWN : PIN_UP, dt, 0.14));
  const want = stop === 4 ? RAM_UP : home ? RAM_DOWN : RAM_UP;
  const floor = Math.max(...pin, RAM_DOWN);
  if (still.matches) { ram.at = Math.max(want, floor); ram.rate = 0; }
  else for (let i = 0; i < 4; i++) { const h = dt / 4; ram.rate += ((want - ram.at) * 130 - ram.rate * 19) * h; ram.at += ram.rate * h; if (ram.at < floor) { ram.at = floor; ram.rate = Math.max(0, ram.rate); } }
  if (stop >= 3 && home && ram.at < RAM_DOWN + 0.4) marked = true;
  if (send && marked) { send = false; stop = 4; }          // sent only once the stamp is on the sheet
  if (still.matches && stop === 4) { marked = true; x = OUT_X; }
  draw();
  const rest = !touring && Math.abs(ram.at - Math.max(want, floor)) < 0.05 && Math.abs(ram.rate) < 0.05 && Math.abs(x - (stop === 4 ? OUT_X : 0)) < 0.05
    && pin.every((z, i) => Math.abs(z - (stop > i || !home ? PIN_DOWN : PIN_UP)) < 0.05);
  frame = visible && !rest ? requestAnimationFrame(tick) : 0;
}
const run = () => { if (!frame && visible) { last = 0; frame = requestAnimationFrame(tick); } };
const go = (n) => { n = Math.min(4, Math.max(0, n)); send = n === 4 && !marked && !still.matches; if (send) n = 3; stop = n; touring = false; run(); };
new IntersectionObserver((e) => { visible = e[e.length - 1].isIntersecting; run(); }, { rootMargin: "120px 0px" }).observe(stage);
stage.addEventListener("pointermove", (e) => { const b = svg.getBoundingClientRect(); const n = Math.min(4, Math.max(0, Math.floor(((e.clientX - b.left) / b.width - 0.1) / 0.8 * 5))); if (n !== stop || touring) go(n); });
stage.addEventListener("keydown", (e) => { const n = { ArrowRight: stop + 1, ArrowUp: stop + 1, ArrowLeft: stop - 1, ArrowDown: stop - 1, Home: 0, End: 4 }[e.key]; if (n === undefined) return; e.preventDefault(); go(n); });
draw();
`;

export default {
  fig: "Fig 1", title: "Signing press", hint: "Hover, tap or arrow keys: clear the flags", readout: "3 flags open · signing locked",
  keys: [{ mark: "lit", label: "Press and stamp: the doctor's signature" }, { mark: "raised", label: "Three pins: allergy, dose, unclear word" }, { mark: "flat", label: "Tray: the draft, then the way out to the patient" }],
  caption: "Each open flag is a pin that holds the press up. The doctor clears a flag and its pin sinks. The stamp reaches the sheet only when no pin is left, and the tray leaves only with a stamped sheet, so an unsigned prescription cannot reach a patient.",
  stage: `role="slider" aria-label="Signing press: arrow keys clear the flags one by one, then sign and send" aria-valuemin="0" aria-valuemax="4" aria-valuenow="0" aria-valuetext="3 flags open, signing locked"`,
  svg, live,
};

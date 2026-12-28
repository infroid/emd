/* motion.js: one physics for every movement, shared by the app and the landing page.

   The interface is one soft sheet. A touch sends a ridge through it:
     push   the ridge runs out from the finger, old shapes sink, new shapes rise behind it
     back   the same ridge runs home to the place it came from
     sheet  the page goes flat and a slab lifts out of the bottom edge
     roll   a well (tab bar, switch, segments) rolls along its groove
   Everything is driven by --lift, so the shadows move, not just the boxes. */
(() => {
  const SPRING = getComputedStyle(document.documentElement).getPropertyValue('--spring').trim() || 'ease-out';
  const SETTLE = 'cubic-bezier(.22, .9, .24, 1)';
  const WAVE = 560, RUN = [.36, .12, .3, 1], RUNS = `cubic-bezier(${RUN})`;

  /* when, 0..1, the ridge has covered a share f of its way (the RUN curve read backwards) */
  const arrives = (f) => {
    const b = (s, p, q) => 3 * p * s * (1 - s) ** 2 + 3 * q * s * s * (1 - s) + s ** 3;
    let lo = 0, hi = 1;
    for (let i = 0; i < 14; i++) { const m = (lo + hi) / 2; if (b(m, RUN[1], RUN[3]) < f) lo = m; else hi = m; }
    return b(lo, RUN[0], RUN[2]);
  };
  const mq = matchMedia('(prefers-reduced-motion: reduce)');
  const asked = /[?&]still\b/.test(location.search); document.documentElement.classList.toggle('still', asked);
  const still = () => mq.matches || document.hidden || asked;

  /* where the last touch, click or key press happened, in page pixels */
  let tap = null;
  addEventListener('pointerdown', (e) => { tap = { x: e.clientX, y: e.clientY }; }, true);
  addEventListener('keydown', (e) => {
    if (e.key !== 'Enter' && e.key !== ' ') return;
    const r = document.activeElement && document.activeElement.getBoundingClientRect();
    if (r && r.width) tap = { x: r.left + r.width / 2, y: r.top + r.height / 2 };
  }, true);

  /* a page or sheet that has just opened takes no taps yet: the second tap of a double tap would land on it */
  let busy = 0, wentBack = false;
  const guard = (back = false) => { if (!asked) { busy = performance.now() + 400; wentBack = back; } };
  addEventListener('click', (e) => {
    if (!e.detail || performance.now() > busy || (wentBack && e.target.closest('.head'))) return;   // Back, Back is meant
    e.preventDefault(); e.stopPropagation();
  }, true);

  /* a browser brings only the caret of a long text field into view: bring the whole field out from under the bars */
  addEventListener('focusin', (e) => { if (e.target.matches('.scroll textarea')) e.target.scrollIntoView({ block: 'nearest' }); });

  /* a short buzz where the phone has one: something was done, or it went wrong */
  const buzz = (bad) => { if (!asked && navigator.vibrate && navigator.userActivation && navigator.userActivation.hasBeenActive) navigator.vibrate(bad ? [30, 60, 30] : 12); };
  addEventListener('click', (e) => { if (e.target.closest('[role="switch"], [role="checkbox"], [role="radio"]')) buzz(); });

  /* the touch point in a stage's own coordinates (the phone can be scaled) */
  function origin(stage) {
    const w = stage.offsetWidth, h = stage.offsetHeight, r = stage.getBoundingClientRect();
    if (!tap || !r.width) return { x: w / 2, y: h * .55 };
    const k = r.width / w;
    return { x: Math.max(0, Math.min(w, (tap.x - r.left) / k)), y: Math.max(0, Math.min(h, (tap.y - r.top) / k)) };
  }

  const play = (el, frames, opts) => {
    try { return el.animate(frames, { easing: SETTLE, fill: 'backwards', ...opts }); } catch (e) { return null; }
  };

  /* the visible pieces of a screen, small enough to rise one by one */
  function pieces(root, limit = 26) {
    const out = [], H = root.offsetHeight || innerHeight, k = (root.getBoundingClientRect().width / root.offsetWidth) || 1;
    const top = root.getBoundingClientRect().top;
    const walk = (el, depth) => {
      for (const c of el.children) {
        if (out.length >= limit) return;
        const r = c.getBoundingClientRect(), y = (r.top - top) / k, h = r.height / k;
        if (!h || y > H || y + h < 0 || c.matches('.sheet, .sheet-scrim, .ridge, script, style')) continue;
        const flat = getComputedStyle(c).getPropertyValue('--up').trim() !== '1';
        if (flat && c.children.length > 1 && h > 190 && depth < 5) walk(c, depth + 1); else out.push(c);
      }
    };
    walk(root, 0);
    return out;
  }

  const centre = (el, stage) => {
    const s = stage.getBoundingClientRect(), k = s.width / stage.offsetWidth || 1, r = el.getBoundingClientRect();
    return { x: (r.left + r.width / 2 - s.left) / k, y: (r.top + r.height / 2 - s.top) / k };
  };
  const reach = (o, w, h) => Math.max(Math.hypot(o.x, o.y), Math.hypot(w - o.x, o.y), Math.hypot(o.x, h - o.y), Math.hypot(w - o.x, h - o.y));

  /* the travelling ridge itself */
  function ridge(stage, o, R, { back = false, time = WAVE, soft = 1 } = {}) {
    const el = document.createElement('div');
    el.className = 'ridge'; el.setAttribute('aria-hidden', 'true');
    el.style.cssText = `left:${o.x - R}px;top:${o.y - R}px;width:${2 * R}px;height:${2 * R}px`;
    stage.appendChild(el);
    const small = { transform: 'scale(.03)', opacity: soft }, big = { transform: 'scale(1)', opacity: 0 };
    const a = play(el, back ? [{ ...big, opacity: .3 }, { opacity: soft, offset: .3 }, { ...small, opacity: 0 }] : [small, { opacity: soft, offset: .6 }, big], { duration: time, easing: RUNS, fill: 'both' });
    if (a) a.finished.then(() => el.remove(), () => el.remove()); else el.remove();
    return a;
  }

  let running = null;
  const settle = () => { if (running) { const r = running; running = null; r.forEach(a => { try { a && a.finish(); } catch (e) {} }); } };

  /* one screen gives way to another */
  function wave({ stage, enter, leave, from, back = false, done }) {
    settle(); guard(back);
    if (enter && enter.getAnimations) enter.getAnimations().forEach(a => a.cancel());   // a page that sank earlier rises again
    const end = () => { running = null; done && done(); };
    if (still() || !enter || !enter.animate) {
      if (enter && !document.hidden && mq.matches) play(enter, [{ opacity: 0 }, { opacity: 1 }], { duration: 140 });
      end(); return;
    }
    const w = stage.offsetWidth, h = stage.offsetHeight, o = from || origin(stage), R = reach(o, w, h) + 60;
    const at = `at ${o.x}px ${o.y}px`, all = [];
    const open = [{ clipPath: `circle(0px ${at})` }, { clipPath: `circle(${R}px ${at})` }];
    if (back && leave) {
      all.push(play(leave, open.slice().reverse(), { duration: WAVE * .82, easing: RUNS, fill: 'both' }));
      all.push(play(leave, [{ '--lift': 1 }, { '--lift': 0 }], { duration: 240, fill: 'both' }));
    } else {
      all.push(play(enter, open, { duration: WAVE, easing: RUNS, fill: 'backwards' }));
      if (leave) all.push(play(leave, [{ '--lift': 1 }, { '--lift': 0 }], { duration: 380, fill: 'both' }));
    }
    all.push(ridge(stage, o, R, { back, time: back ? WAVE * .82 : WAVE }));
    rise(enter, { stage, from: o, back, all, R });
    running = all;
    const main = all[0];
    if (main) main.finished.then(end, () => {}); else end();
  }

  /* pieces swell out of the sheet as the ridge passes them */
  function rise(root, { stage = root, from, back = false, all = [], R, time = WAVE } = {}) {
    if (still()) return all;
    const o = from || origin(stage), far = R || reach(o, stage.offsetWidth, stage.offsetHeight);
    pieces(root).forEach((el) => {
      const c = centre(el, stage), d = Math.min(1, Math.hypot(c.x - o.x, c.y - o.y) / far);
      const delay = time * (back ? .82 * arrives(1 - d) * .8 : arrives(d));
      all.push(play(el, back
        ? [{ '--lift': 0 }, { '--lift': 1 }]
        : [{ '--lift': 0, opacity: 0, transform: 'scale(.955)' }, { opacity: 1, offset: .45 }, { '--lift': 1, opacity: 1, transform: 'none' }],
        { duration: 560, delay, easing: SPRING }));
    });
    return all;
  }

  /* pull a sheet down by its handle, or tap the handle, to close it: the same as a tap on the page behind */
  function pull(el) {
    const h = el.querySelector(':scope > .handle'), scrim = el.previousElementSibling; if (!h || !scrim || !scrim.matches('.sheet-scrim')) return;
    let from = null, by = 0, far = 0;   // far: how much the finger moved, there and back. A tap does not move
    const back = () => { if (!el.style.transform) return; if (!still()) play(el, [{ transform: el.style.transform }, { transform: 'none' }], { duration: 420, easing: SPRING }); el.style.transform = ''; };
    const close = () => { scrim.click(); setTimeout(() => { if (el.isConnected) back(); }, 60); };   // still there: the sheet had a reason to stay, or went one step back
    h.setAttribute('role', 'button'); h.setAttribute('aria-label', el.closest('[lang="hi"]') ? 'बंद करें' : 'Close'); h.tabIndex = -1;   // with a keyboard it is Escape
    h.addEventListener('pointerdown', (e) => { if (e.button) return; el.getAnimations().forEach(a => a.finish()); from = e.clientY; by = far = 0; try { h.setPointerCapture(e.pointerId); } catch (_) { /* the finger has already left */ } });
    h.addEventListener('pointermove', (e) => { if (from === null) return; far = Math.max(far, Math.abs(e.clientY - from)); by = Math.max(0, e.clientY - from) * el.offsetHeight / el.getBoundingClientRect().height; el.style.transform = by ? `translateY(${by}px)` : ''; });
    h.addEventListener('pointerup', () => { if (from === null) return; from = null; if (by > 80) close(); else back(); });
    h.addEventListener('pointercancel', () => { from = null; back(); });
    h.addEventListener('click', () => { if (far < 4) close(); far = 0; });
  }

  /* a slab lifts out of the bottom edge */
  function sheetIn(el) {
    guard(); pull(el);
    if (still()) return;
    play(el, [{ transform: 'translateY(102%)', '--lift': 0 }, { transform: 'none', '--lift': 1 }], { duration: 620, easing: SPRING });
    pieces(el, 14).forEach((c, i) => play(c, [{ '--lift': 0, opacity: 0, transform: 'translateY(14px)' }, { '--lift': 1, opacity: 1, transform: 'none' }], { duration: 460, delay: 120 + i * 34, easing: SPRING }));
  }

  /* anything that is about to leave the page keeps a still copy that sinks away */
  function sinkCopy(el, how = 'sheet') {
    if (!el || !el.parentNode || still()) return;
    const c = el.cloneNode(true), host = el.parentNode;
    c.setAttribute('aria-hidden', 'true'); c.setAttribute('inert', ''); c.removeAttribute('role'); c.style.pointerEvents = 'none'; c.classList.add('leaving-copy');
    const frames = {
      sheet: [{ transform: el.style.transform || 'none', '--lift': 1 }, { transform: 'translateY(104%)', '--lift': 0 }],
      scrim: [{ opacity: 1 }, { opacity: 0 }],
      bump: [{ transform: 'none', opacity: 1, '--lift': 1 }, { transform: 'scale(.9)', opacity: 0, '--lift': 0 }],
    }[how];
    queueMicrotask(() => {
      if (!host.isConnected) return;
      host.appendChild(c);
      const a = play(c, frames, { duration: how === 'sheet' ? 320 : 240, easing: 'cubic-bezier(.5, 0, .8, .6)', fill: 'both' });
      if (a) a.finished.then(() => c.remove(), () => c.remove()); else c.remove();
    });
  }

  /* a bump swells out of the sheet (toast, menu, new item) */
  function bump(el) { if (!still()) play(el, [{ '--lift': 0, opacity: 0, transform: 'scale(.82)' }, { opacity: 1, offset: .3 }, { '--lift': 1, opacity: 1, transform: 'none' }], { duration: 560, easing: SPRING }); }

  /* a well rolls along its groove, stretching with speed */
  function roll(el, dx) {
    if (!dx || still()) return;
    const s = 1 + Math.min(.45, Math.abs(dx) / 420);
    play(el, [{ translate: `${-dx}px 0`, scale: '1 1' }, { scale: `${s} ${1 - (s - 1) * .32}`, offset: .28 }, { translate: '0 0', scale: '1 1' }], { duration: 560, easing: SPRING });
  }

  /* a ridge on its own: a request went out, something was confirmed */
  function ripple(stage, at, { size = 260, count = 1, soft = .9 } = {}) {
    if (still()) return;
    const o = at || origin(stage);
    for (let i = 0; i < count; i++) setTimeout(() => stage.isConnected && ridge(stage, o, size, { time: 900, soft }), i * 260);
  }

  window.Relief = { wave, rise, ridge, ripple, sheetIn, sinkCopy, bump, roll, origin, centre, settle, still, buzz };
})();

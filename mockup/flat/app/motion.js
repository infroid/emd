/* motion.js: how the flat look moves. It answers the same calls as ../../neu/app/motion.js, so the shared
   screens and the shell run on either. Movement says where you are, nothing else:
     open     the new page comes in from the right, the old one steps back a little
     back     the same way home
     tab      one page fades into the other, because neither lies deeper
     sheet    slides up from the edge it belongs to
     message  drops in from the top
   Nothing bounces. A page takes 300 ms, a sheet 320 to come and 200 to go, a press 90. */
(() => {
  const EASE = 'cubic-bezier(.2, .8, .2, 1)', OUT = 'cubic-bezier(.4, 0, 1, 1)', PAGE = 300;
  const mq = matchMedia('(prefers-reduced-motion: reduce)');
  const asked = /[?&]still\b/.test(location.search); document.documentElement.classList.toggle('still', asked);
  const still = () => mq.matches || document.hidden || asked;
  const play = (el, frames, opts) => { try { return el.animate(frames, { easing: EASE, fill: 'backwards', ...opts }); } catch (e) { return null; } };

  /* a page or sheet that has just opened takes no taps yet: the second tap of a double tap would land on it */
  let busy = 0, wentBack = false;
  const guard = (back = false) => { if (!asked) { busy = performance.now() + 350; wentBack = back; } };
  addEventListener('click', (e) => {
    if (!e.detail || performance.now() > busy || (wentBack && e.target.closest('.head'))) return;   // Back, Back is meant
    e.preventDefault(); e.stopPropagation();
  }, true);

  /* the middle of a sheet shows a line above its buttons while there is more to read under them */
  const LONG = '.sheet > .body.long', more = (b) => b.classList.toggle('below', b.scrollHeight - b.clientHeight - b.scrollTop > 4);
  addEventListener('toggle', (e) => { const b = e.target.closest && e.target.closest(LONG); if (b) more(b); }, true);   // a part was folded out

  /* the top bar gets its shadow once the page has moved under it */
  addEventListener('scroll', (e) => {
    const t = e.target; if (t.matches && t.matches(LONG)) more(t);
    const s = t.classList && t.classList.contains('scroll') && t.closest('.screen');
    if (s) s.classList.toggle('scrolled', t.scrollTop > 4);
  }, true);

  /* a browser brings only the caret of a long text field into view: bring the whole field out from under the bars */
  addEventListener('focusin', (e) => { if (e.target.matches('.scroll textarea')) e.target.scrollIntoView({ block: 'nearest' }); });

  /* a short buzz where the phone has one: something was done, or it went wrong */
  const buzz = (bad) => { if (!asked && navigator.vibrate && navigator.userActivation && navigator.userActivation.hasBeenActive) navigator.vibrate(bad ? [30, 60, 30] : 12); };

  addEventListener('click', (e) => { if (e.target.closest('[role="switch"], [role="checkbox"], [role="radio"]')) buzz(); });

  let running = null;
  const settle = () => { if (running) { const r = running; running = null; r.forEach(a => { try { a && a.finish(); } catch (e) { /* it is over already */ } }); } };

  /* one screen gives way to another */
  function wave({ enter, leave, back = false, done }) {
    settle(); guard(back);
    const page = enter && enter.querySelector(':scope > .scroll'); if (page) enter.classList.toggle('scrolled', page.scrollTop > 4);   // a page that comes back is still scrolled
    if (enter && enter.getAnimations) enter.getAnimations().forEach(a => a.cancel());
    const end = () => { running = null; done && done(); };
    if (still() || !enter || !enter.animate) {
      if (enter && !document.hidden && mq.matches) play(enter, [{ opacity: 0 }, { opacity: 1 }], { duration: 120 });
      end(); return;
    }
    const tab = leave && enter.classList.contains('has-tabs') && leave.classList.contains('has-tabs'), o = { duration: PAGE, fill: 'both' }, all = [];
    if (tab) all.push(play(enter, [{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }], { duration: 200 }));
    else if (back) {
      all.push(leave ? play(leave, [{ transform: 'none' }, { transform: 'translateX(100%)' }], { ...o, duration: 260 }) : play(enter, [{ opacity: 0 }, { opacity: 1 }], { duration: 160 }));
      if (leave) all.push(play(enter, [{ transform: 'translateX(-18%)' }, { transform: 'none' }], { duration: 260 }));
    } else {
      all.push(play(enter, [{ transform: 'translateX(100%)' }, { transform: 'none' }], { duration: PAGE }));
      if (leave) all.push(play(leave, [{ transform: 'none' }, { transform: 'translateX(-18%)' }], o));
    }
    running = all;
    if (all[0]) all[0].finished.then(end, () => {}); else end();
  }
  /* the first page */
  const rise = (el, o = {}) => { const all = o.all || []; if (!still() && el) all.push(play(el, [{ opacity: 0 }, { opacity: 1 }], { duration: 200 })); return all; };

  /* pull a sheet down by its handle, or tap the handle, to close it: the same as a tap on the page behind */
  function pull(el) {
    const h = el.querySelector(':scope > .handle'), scrim = el.previousElementSibling; if (!h || !scrim || !scrim.matches('.sheet-scrim')) return;
    let from = null, by = 0;
    const close = () => { scrim.click(); setTimeout(() => { if (el.isConnected) back(); }, 60); };   // still there: the sheet had a reason to stay, or went one step back
    const back = () => { if (!el.style.transform) return; if (!still()) play(el, [{ transform: el.style.transform }, { transform: 'none' }], { duration: 200 }); el.style.transform = ''; };
    h.setAttribute('role', 'button'); h.setAttribute('aria-label', 'Close'); h.tabIndex = -1;   // with a keyboard it is Escape
    h.addEventListener('pointerdown', (e) => { if (e.button) return; from = e.clientY; by = 0; try { h.setPointerCapture(e.pointerId); } catch (_) { /* the finger has already left */ } });
    h.addEventListener('pointermove', (e) => { if (from === null) return; by = Math.max(0, e.clientY - from) * el.offsetHeight / el.getBoundingClientRect().height; el.style.transform = by ? `translateY(${by}px)` : ''; });
    h.addEventListener('pointerup', () => { if (from === null) return; from = null; if (by > 80) close(); else back(); });
    h.addEventListener('pointercancel', () => { from = null; back(); });
    h.addEventListener('click', () => { if (by < 4) close(); });
  }
  function sheetIn(el) {
    guard(); pull(el); const b = el.querySelector(LONG); if (b) more(b);
    if (!still()) play(el, [{ transform: 'translateY(100%)' }, { transform: 'none' }], { duration: 320 });
  }

  /* anything that is about to leave the page keeps a still copy that goes out the way it came */
  function sinkCopy(el, how = 'sheet') {
    if (!el || !el.parentNode || still()) return;
    const c = el.cloneNode(true), host = el.parentNode, toast = el.classList.contains('m-toast');
    c.setAttribute('aria-hidden', 'true'); c.setAttribute('inert', ''); c.removeAttribute('role'); c.style.pointerEvents = 'none'; c.classList.add('leaving-copy');
    const frames = how === 'sheet' ? [{ transform: el.style.transform || 'none' }, { transform: 'translateY(100%)' }] : how === 'scrim' ? [{ opacity: 1 }, { opacity: 0 }]
      : [{ transform: 'none', opacity: 1 }, { transform: toast ? 'translateY(-12px)' : 'scale(.97)', opacity: 0 }];
    queueMicrotask(() => {
      if (!host.isConnected) return;
      host.appendChild(c);
      const a = play(c, frames, { duration: how === 'sheet' ? 200 : 130, easing: OUT, fill: 'both' });
      if (a) a.finished.then(() => c.remove(), () => c.remove()); else c.remove();
    });
  }
  /* a message or a menu appears */
  function bump(el) {
    if (still()) return;
    play(el, el.classList.contains('m-toast') ? [{ transform: 'translateY(-24px)', opacity: 0 }, { transform: 'none', opacity: 1 }] : [{ transform: 'scale(.94)', opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 200 });
  }
  /* the mark under the chosen tab or segment moves to its new place */
  const roll = (el, dx) => { if (dx && !still()) play(el, [{ translate: `${-dx}px 0` }, { translate: '0 0' }], { duration: 240 }); };

  const none = () => {};
  window.Relief = { wave, rise, sheetIn, sinkCopy, bump, roll, settle, still, buzz, ridge: none, ripple: none, origin: none, centre: none };
})();

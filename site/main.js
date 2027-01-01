/* EaseMyDisease landing page: theme, the phone that follows the story, and the small moves of the sheet.
   Pages of the phone change with the same travelling ridge as the app (mockup/neu/app/motion.js). */
(function () {
  'use strict';
  var root = document.documentElement;
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var calm = matchMedia('(prefers-reduced-motion: reduce)');
  var RUN = 'cubic-bezier(.36, .12, .3, 1)', WAVE = 700;
  var clamp = function (v, a, b) { return Math.max(a, Math.min(b, v)); };
  var circle = function (r, x, y) { return 'circle(' + r + 'px at ' + x + 'px ' + y + 'px)'; };

  /* ---- theme: the other sheet runs out from the switch ---- */
  var themeBtn = $('#themeBtn'), themeColor = $('meta[name="theme-color"]');
  function paintTheme() {
    var dark = root.getAttribute('data-bs-theme') === 'dark';
    themeBtn.setAttribute('aria-checked', dark);
    themeColor.content = dark ? '#29292E' : '#F1F1F3';
  }
  function setTheme(next) {
    root.setAttribute('data-bs-theme', next); paintTheme();
    /* each screen comes light and dark: give the other picture a moment to arrive */
    var pics = $$('.shot.on .on-' + next).map(function (i) { i.loading = 'eager'; return i.decode().catch(function () { /* shown as soon as it loads */ }); });
    return Promise.race([Promise.all(pics), new Promise(function (ok) { setTimeout(ok, 700); })]);
  }
  themeBtn.addEventListener('click', function () {
    var next = root.getAttribute('data-bs-theme') === 'dark' ? 'light' : 'dark';
    try { localStorage.setItem('emd-theme', next); } catch (e) { /* private mode: the choice lasts for this visit */ }
    if (!document.startViewTransition || calm.matches) { setTheme(next); return; }
    var b = themeBtn.getBoundingClientRect(), x = b.left + b.width / 2, y = b.top + b.height / 2;
    var far = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y));
    document.startViewTransition(function () { return setTheme(next); }).ready.then(function () {
      root.animate({ clipPath: [circle(0, x, y), circle(far, x, y)] }, { duration: 900, easing: RUN, pseudoElement: '::view-transition-new(root)' });
    }, function () { /* the theme is already set */ });
  });
  paintTheme();

  /* ---- parts rise out of the sheet when they come into view ---- */
  function whenSeen(el, margin, run) {
    if (!('IntersectionObserver' in window)) { run(); return; }
    new IntersectionObserver(function (es, o) { if (es[0].isIntersecting) { o.disconnect(); run(); } }, { rootMargin: margin }).observe(el);
  }
  $$('.rise').forEach(function (el) { whenSeen(el, '0px 0px -12% 0px', function () { el.classList.add('in'); }); });

  /* ---- the phone: change to screen `to`, from a point given in percent ---- */
  var hold = $('#hold'), holdName = hold.getAttribute('aria-label'), held = null, heldBy = '';
  var glass = $('#glass'), shots = {}, on = 'home', busy = null;
  $$('.shot', glass).forEach(function (s) { shots[s.dataset.shot] = s; });
  function show(name, px, py) {
    if (name === on) return;
    if (busy) busy.onfinish(busy.cancel());
    var from = shots[on], to = shots[name], w = glass.clientWidth, h = glass.clientHeight, x = w * px / 100, y = h * py / 100;
    on = name; if (name === 'sos') hold.setAttribute('aria-label', holdName); from.setAttribute('aria-hidden', true); to.setAttribute('aria-hidden', false);
    var land = function () { if (busy) busy.onfinish = null; busy = null; from.classList.remove('on'); to.classList.remove('next'); to.classList.add('on'); };
    if (px == null) { land(); return; }
    to.classList.add('next');
    if (calm.matches) { busy = to.animate({ opacity: [0, 1] }, 180); busy.onfinish = land; return; }
    var far = Math.max(Math.hypot(x, y), Math.hypot(w - x, y), Math.hypot(x, h - y), Math.hypot(w - x, h - y)) + 30;
    var ridge = document.createElement('div'); ridge.className = 'ridge';
    ridge.style.cssText = 'left:' + (x - far) + 'px;top:' + (y - far) + 'px;width:' + 2 * far + 'px;height:' + 2 * far + 'px';
    glass.appendChild(ridge);
    ridge.animate([{ transform: 'scale(.03)', opacity: 1 }, { opacity: 1, offset: .6 }, { transform: 'scale(1)', opacity: 0 }], { duration: WAVE, easing: RUN }).onfinish = function () { ridge.remove(); };
    busy = to.animate({ clipPath: [circle(0, x, y), circle(far, x, y)] }, { duration: WAVE, easing: RUN });
    busy.onfinish = land;
  }

  /* ---- the story: each chapter has its screens and the taps between them ---- */
  var story = $('#story'), chapters = $$('[data-shots]', story).map(function (el) {
    return { el: el, id: el.id, shots: el.dataset.shots.split(' '), taps: (el.dataset.taps || '').split('|').filter(Boolean).map(function (t) { var p = t.split(','); return { x: +p[0], y: +p[1], hold: p[2] === 'hold' }; }) };
  });
  var now = 0, timers = [], playing = false, dimple = $('#dimple'), playKey = $('#play'), dish = $('#dish');
  var later = function (ms, f) { timers.push(setTimeout(f, ms)); };
  function load(i) { if (chapters[i]) chapters[i].shots.forEach(function (n) { shots[n].classList.add('near'); }); }
  function mark(yes) {
    playing = yes; $('use', playKey).setAttribute('href', '#i-' + (yes ? 'pause' : 'play'));
    playKey.setAttribute('aria-label', yes ? 'Pause the phone' : 'Play this on the phone');
  }
  function stop() { timers.forEach(clearTimeout); timers = []; dimple.classList.remove('on'); if (filling) filling.pause(); mark(false); }
  /* on a small page only the top of the phone is in view: move it up until the spot at `y` percent is, and say how long that takes */
  var phone = $('.phone'), stage = $('.stage');
  function reach(y) {
    var up = innerWidth > 860 ? 0 : Math.max(0, Math.round(phone.offsetTop + glass.offsetTop + glass.offsetHeight * y / 100 - stage.clientHeight + 136));
    phone.style.transform = up ? 'translateY(-' + up + 'px)' : ''; return up ? 800 : 0;
  }
  /* the ring round the held button fills in the three seconds of the hold */
  var ring = $('#ring'), filling = null;
  function fillRing() { filling = ring.animate({ strokeDashoffset: [1, 0] }, { duration: 3000, easing: calm.matches ? 'steps(3)' : 'linear', fill: 'forwards' }); }
  function press(t, ms, then) {
    dimple.style.left = t.x + '%'; dimple.style.top = t.y + '%'; dimple.classList.add('on');
    later(ms, function () { dimple.classList.remove('on'); then(); });
  }
  function play(wait) {
    var c = chapters[now], ms = wait;
    stop(); if (!c.taps.length) return;
    mark(true);
    if (c.taps[0].hold) {
      later(ms, function () { show(c.shots[1]); fillRing(); press(c.taps[0], 3000, function () { show(c.shots[2], c.taps[0].x, c.taps[0].y); ringOut(); later(1500, show112); }); });
      ms += 7600;
    } else c.taps.forEach(function (t, i) {
      later(ms, function () { later(reach(t.y), function () { press(t, 320, function () { show(c.shots[i + 1], t.x, t.y); later(WAVE + 200, function () { reach(0); }); }); }); });
      ms += 3600;
    });
    later(ms, function () { show(c.shots[0], 50, 97); reach(0); mark(false); });
  }
  function show112() { reach(84); }   /* the button to call 112 on the request screen */
  playKey.addEventListener('click', function () { if (playing) stop(); else { show(chapters[now].shots[0], 50, 97); reach(0); play(1000); } });

  function enter(i) {
    var down = i > now;
    if (held) { clearTimeout(held); held = null; }   /* the page moved on under the finger */
    stop(); reach(0); now = i; story.dataset.now = chapters[i].id; playKey.hidden = !chapters[i].taps.length;
    load(i); load(i + 1); load(i - 1);
    show(chapters[i].shots[0], 50, down ? 100 : 0);
    if (!calm.matches) play(1500);
  }

  /* a call going out: rings swell from the dish behind the phone */
  function ringOut() {
    if (calm.matches) return;
    [0, 1, 2].forEach(function (i) {
      var w = document.createElement('i'); w.className = 'dish wave'; w.setAttribute('aria-hidden', 'true'); dish.after(w);
      w.animate([{ transform: 'scale(.5)', opacity: 0 }, { opacity: 1, offset: .3 }, { transform: 'scale(1.35)', opacity: 0 }], { duration: 2200, delay: i * 420, easing: 'ease-out' }).onfinish = function () { w.remove(); };
    });
  }

  /* the SOS button on the phone can really be held; nothing is sent */
  var holder = function (e) { return /^key/.test(e.type) ? e.key : 'pointer ' + e.pointerId; };
  function holdDown(e) {
    if (e.type === 'keydown') { if (e.key !== ' ' && e.key !== 'Enter') return; e.preventDefault(); if (e.repeat) return; }
    if (held) return;
    heldBy = holder(e); stop(); reach(0); show('soshold'); fillRing();
    held = setTimeout(function () {
      held = null; show('sospending', 50, 30); ringOut();
      hold.setAttribute('aria-label', 'Demo: the request screen is showing. Nothing was sent.');
      later(1500, show112); later(6000, function () { show('sos', 50, 97); reach(0); });
    }, 3000);
  }
  /* only what started the hold can end it early, or the page losing focus */
  function holdUp(e) { if (held && (e.type === 'blur' || holder(e) === heldBy)) { clearTimeout(held); held = null; show('sos'); } }
  ['pointerdown', 'keydown'].forEach(function (n) { hold.addEventListener(n, holdDown); });
  ['pointerup', 'pointerleave', 'pointercancel', 'keyup', 'blur'].forEach(function (n) { hold.addEventListener(n, holdUp); });
  $('#tryIt').addEventListener('click', function () { enter(chapters.findIndex(function (c) { return c.shots[0] === 'sos'; })); show('sos', 50, 97); play(400); hold.focus({ preventScroll: true }); });
  hold.addEventListener('contextmenu', function (e) { e.preventDefault(); });

  /* ---- scrolling: which chapter is in view, the ball on its path, the well in the header ---- */
  var ball = $('#path b'), well = $('.bar .well'), links = $$('.bar .track a'), marks = links.map(function (a) { return $(a.getAttribute('href')); });
  var asked = false, area = -2;
  function paint() {
    asked = false;
    var narrow = innerWidth <= 860, line = innerHeight * (narrow ? .78 : .5), near = 0;
    chapters.forEach(function (c, i) { if (c.el.getBoundingClientRect().top <= line) near = i; });
    if (near !== now) enter(near);
    var first = chapters[0].el.getBoundingClientRect(), last = chapters[chapters.length - 1].el.getBoundingClientRect();
    ball.style.setProperty('--at', clamp((line - first.top - first.height / 2) / (last.top + last.height / 2 - first.top - first.height / 2), 0, 1));
    var hit = -1;
    marks.forEach(function (m, i) { if (m.getBoundingClientRect().top < innerHeight * .5) hit = i; });
    if (hit === 0 && story.getBoundingClientRect().bottom < innerHeight * .5) hit = -1;
    if (hit === area) return;
    area = hit;
    links.forEach(function (a, i) { if (i === hit) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current'); });
    well.classList.toggle('on', hit >= 0);
    if (hit >= 0) { well.style.width = links[hit].offsetWidth + 'px'; well.style.transform = 'translateX(' + links[hit].offsetLeft + 'px)'; }
  }
  function ask() { if (!asked) { asked = true; requestAnimationFrame(paint); } }
  addEventListener('scroll', ask, { passive: true });
  addEventListener('resize', function () { area = -2; ask(); });
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(function () { area = -2; ask(); });
  load(1); paint(); setTimeout(ringOut, 900);
  document.addEventListener('visibilitychange', function () { if (document.hidden && playing) { stop(); show(chapters[now].shots[0]); reach(0); } });

  /* ---- the menu on a phone closes when you pick a link, tap elsewhere or press Escape ---- */
  var menu = $('#menu');
  document.addEventListener('click', function (e) { if (menu.open && (!menu.contains(e.target) || e.target.closest('a'))) menu.open = false; });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && menu.open) { menu.open = false; $('summary', menu).focus(); } });

  /* ---- the apps of the clinic: one is chosen, the arrow keys move on ---- */
  var tabs = $$('[role="tab"]'), tabWell = $('.tabs .well'), chosen = 0;
  function choose(i, focus) {
    chosen = i;
    tabs.forEach(function (t, n) { t.setAttribute('aria-selected', n === i); t.tabIndex = n === i ? 0 : -1; $('#' + t.getAttribute('aria-controls')).hidden = n !== i; });
    tabWell.classList.add('on'); tabWell.style.width = tabs[i].offsetWidth + 'px'; tabWell.style.transform = 'translateX(' + tabs[i].offsetLeft + 'px)';
    if (focus) tabs[i].focus();
  }
  tabs.forEach(function (t, i) {
    t.addEventListener('click', function () { choose(i); });
    t.addEventListener('keydown', function (e) {
      var to = { ArrowRight: i + 1, ArrowLeft: i - 1 + tabs.length, Home: 0, End: tabs.length - 1 }[e.key];
      if (to != null) { e.preventDefault(); choose(to % tabs.length, true); }
    });
  });
  choose(0);
  addEventListener('resize', function () { choose(chosen); });
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(function () { choose(chosen); });

  /* ---- steps: the groove fills, each bead lights as the colour reaches it ---- */
  var steps = $('#steps'), beads = $$('li', steps);
  function fill(f) {
    steps.style.setProperty('--fill', f * 100 + '%');
    beads.forEach(function (b, i) { b.classList.toggle('on', f >= i / beads.length + .01); });
  }
  whenSeen(steps, '0px 0px -30% 0px', function () {
    if (calm.matches) { fill(1); return; }
    var t0 = performance.now();
    (function tick(t) { var f = clamp((t - t0) / 1800, 0, 1); fill(f); if (f < 1) requestAnimationFrame(tick); })(t0);
  });
})();

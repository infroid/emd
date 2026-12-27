/* EaseMyDisease landing page: theme, menu, sections that swell out of the sheet,
   the bead on the groove, and phones that change screens with the same ridge as the app. */
(function () {
  'use strict';
  var root = document.documentElement, $ = function (s, r) { return (r || document).querySelector(s); }, $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var calm = matchMedia('(prefers-reduced-motion: reduce)');
  var RUN = 'cubic-bezier(.36, .12, .3, 1)', WAVE = 760;
  var clamp = function (v, a, b) { return Math.max(a, Math.min(b, v)); };

  /* ---- theme: the new sheet runs out from the switch ---- */
  var themeBtn = $('#themeBtn'), themeColor = $('meta[name="theme-color"]');
  function paintTheme() {
    var dark = root.getAttribute('data-bs-theme') === 'dark';
    themeBtn.setAttribute('aria-checked', dark);
    themeColor.content = dark ? '#2A2835' : '#E7E6EF';
  }
  paintTheme();
  themeBtn.addEventListener('click', function () {
    var next = root.getAttribute('data-bs-theme') === 'dark' ? 'light' : 'dark';
    var set = function () {
      root.setAttribute('data-bs-theme', next); paintTheme();
      /* screens on view come in two versions: give the other one a moment to arrive */
      var pics = $$('.shot.on .on-' + next).filter(function (i) { var r = i.getBoundingClientRect(); return r.bottom > 0 && r.top < innerHeight; });
      pics.forEach(function (i) { i.loading = 'eager'; });
      return Promise.race([Promise.all(pics.map(function (i) { return i.decode().catch(function () {}); })), new Promise(function (ok) { setTimeout(ok, 700); })]);
    };
    try { localStorage.setItem('emd-theme', next); } catch (e) { /* private mode: the choice lasts for this visit */ }
    if (!document.startViewTransition || calm.matches) { set(); return; }
    var r = themeBtn.getBoundingClientRect(), x = r.left + r.width / 2, y = r.top + r.height / 2;
    var R = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y));
    document.startViewTransition(set).ready.then(function () {
      root.animate({ clipPath: ['circle(0px at ' + x + 'px ' + y + 'px)', 'circle(' + R + 'px at ' + x + 'px ' + y + 'px)'] }, { duration: 900, easing: RUN, pseudoElement: '::view-transition-new(root)' });
    }, function () { /* the theme is already set */ });
  });

  /* ---- small-screen menu ---- */
  var drawer = $('#drawer'), menuBtn = $('#menuBtn');
  function menu(open) {
    if (drawer.hidden === !open) return;
    drawer.hidden = !open; menuBtn.setAttribute('aria-expanded', open);
    root.style.overflow = open ? 'hidden' : '';
    $$('main, footer, .bar').forEach(function (el) { el.inert = open; });
    if (open && !calm.matches) drawer.animate([{ '--lift': 0, clipPath: 'circle(0 at calc(100% - 44px) 44px)' }, { '--lift': 1, clipPath: 'circle(150% at calc(100% - 44px) 44px)' }], { duration: 620, easing: RUN });
    (open ? $('#drawerClose') : menuBtn).focus();
  }
  menuBtn.addEventListener('click', function () { menu(true); });
  $('#drawerClose').addEventListener('click', function () { menu(false); });
  $$('a', drawer).forEach(function (a) { a.addEventListener('click', function () { menu(false); }); });
  addEventListener('keydown', function (e) { if (e.key === 'Escape') menu(false); });
  matchMedia('(min-width: 1181px)').addEventListener('change', function () { menu(false); });

  /* ---- parts rise out of the sheet when they come into view ---- */
  var rises = $$('.rise');
  if ('IntersectionObserver' in window) {
    var seen = new IntersectionObserver(function (es) {
      es.forEach(function (e) { if (e.isIntersecting) { e.target.classList.add('in'); seen.unobserve(e.target); } });
    }, { rootMargin: '0px 0px -12% 0px', threshold: 0 });
    rises.forEach(function (el) { seen.observe(el); });
  } else rises.forEach(function (el) { el.classList.add('in'); });

  /* ---- a phone changes screens: a ridge runs out from the finger ---- */
  function ridge(glass, x, y, R) {
    var el = document.createElement('div');
    el.className = 'ridge';
    el.style.cssText = 'left:' + (x - R) + 'px;top:' + (y - R) + 'px;width:' + 2 * R + 'px;height:' + 2 * R + 'px';
    glass.appendChild(el);
    el.animate([{ transform: 'scale(.03)', opacity: 1 }, { opacity: 1, offset: .6 }, { transform: 'scale(1)', opacity: 0 }], { duration: WAVE, easing: RUN }).onfinish = function () { el.remove(); };
  }
  function Phone(glass) {
    var shots = $$('.shot', glass), at = 0, busy = null;
    shots.forEach(function (s, i) { s.setAttribute('aria-hidden', i !== 0); });
    function show(i, px, py) {
      if (i === at) return;
      if (busy) busy.finish();
      var from = shots[at], to = shots[i], w = glass.clientWidth, h = glass.clientHeight, x = w * px / 100, y = h * py / 100;
      at = i; from.setAttribute('aria-hidden', true); to.setAttribute('aria-hidden', false);
      var land = function () { busy = null; from.classList.remove('on'); to.classList.remove('next'); to.classList.add('on'); };
      if (calm.matches || px == null) { land(); return; }
      var R = Math.max(Math.hypot(x, y), Math.hypot(w - x, y), Math.hypot(x, h - y), Math.hypot(w - x, h - y)) + 30;
      to.classList.add('next');
      ridge(glass, x, y, R);
      busy = to.animate({ clipPath: ['circle(0px at ' + x + 'px ' + y + 'px)', 'circle(' + R + 'px at ' + x + 'px ' + y + 'px)'] }, { duration: WAVE, easing: RUN });
      busy.onfinish = land;
    }
    return { show: show, count: shots.length, now: function () { return at; }, name: function () { return shots[at].dataset.shot; } };
  }

  /* ---- demos: each plays once when it comes into view, then again on request ---- */
  $$('.demo').forEach(function (fig) {
    var glass = $('.glass', fig), phone = Phone(glass), key = $('.demo-key', fig), icon = key && $('i', key), timers = [], playing = false;
    var taps = fig.dataset.taps.split('|').map(function (t) { var p = t.split(','); return { x: +p[0], y: +p[1], hold: p[2] === 'hold' }; });
    var dimple = document.createElement('span'); dimple.className = 'dimple'; dimple.setAttribute('aria-hidden', 'true'); glass.appendChild(dimple);
    var later = function (ms, f) { timers.push(setTimeout(f, ms)); };
    function mark(on) { playing = on; if (icon) icon.className = 'bi bi-' + (on ? 'stop-fill' : 'play-fill'); }
    function stop() { timers.forEach(clearTimeout); timers = []; dimple.classList.remove('on'); if (playing) mark(false); }
    function press(t, then, ms) {
      dimple.style.left = t.x + '%'; dimple.style.top = t.y + '%'; dimple.classList.add('on');
      later(ms || 320, function () { dimple.classList.remove('on'); then(); });
    }
    function play() {
      stop(); mark(true); phone.show(0, 50, 50);
      $$('img', glass).forEach(function (i) { if (i.offsetWidth) i.loading = 'eager'; });
      var ms = 900;
      if (taps[0].hold) {
        later(ms, function () { phone.show(1); press(taps[0], function () { phone.show(2, taps[0].x, taps[0].y); ringOut(); }, 2400); });
        ms += 2400 + 3400;
      } else taps.forEach(function (t, i) { later(ms, function () { press(t, function () { phone.show(i + 1, t.x, t.y); }); }); ms += 2900; });
      later(ms, function () { phone.show(0, 50, 97); mark(false); });
    }
    if (key) key.addEventListener('click', function () { if (playing) { stop(); phone.show(0, 50, 97); } else play(); });

    /* the SOS button on the phone can really be held; nothing is sent */
    var hit = $('.sos-hit', fig), held = null;
    if (hit) {
      var down = function (e) { if (e.type === 'keydown' && (e.repeat || (e.key !== ' ' && e.key !== 'Enter'))) return; if (e.type === 'keydown') e.preventDefault(); if (phone.now() === 2) return; stop(); phone.show(1); held = setTimeout(function () { held = null; phone.show(2, taps[0].x, taps[0].y); ringOut(); hit.setAttribute('aria-label', 'Demo: the request screen is showing. Nothing was sent.'); later(6000, function () { phone.show(0, 50, 97); }); }, 3000); };
      var up = function () { if (held) { clearTimeout(held); held = null; phone.show(0); } };
      hit.addEventListener('pointerdown', down); hit.addEventListener('keydown', down);
      ['pointerup', 'pointerleave', 'pointercancel', 'keyup', 'blur'].forEach(function (n) { hit.addEventListener(n, up); });
      hit.addEventListener('contextmenu', function (e) { e.preventDefault(); });
    }
    if (!calm.matches && 'IntersectionObserver' in window) {
      var first = true;
      new IntersectionObserver(function (es) {
        if (es[0].isIntersecting) { if (first) { first = false; play(); } } else if (playing) { stop(); phone.show(0); }
      }, { threshold: .55 }).observe($('.phone', fig));
    }
  });

  /* ---- the hero dish: rings rise one after another, like a call going out ---- */
  var rings = $$('.rings i').reverse();
  function ringOut() {
    if (calm.matches) return;
    rings.forEach(function (r, i) {
      var up = +getComputedStyle(r).getPropertyValue('--up'), dent = +getComputedStyle(r).getPropertyValue('--dent');
      r.animate([{ '--up': up, '--dent': dent }, { '--up': up ? 1.9 : .7, '--dent': dent ? .1 : 0, offset: .35 }, { '--up': up, '--dent': dent }], { duration: 900, delay: i * 170, easing: 'ease-in-out' });
    });
  }
  setTimeout(ringOut, 1100);

  /* ---- header: a well rolls to the section on screen; the bead rolls down the groove ---- */
  var track = $('#track'), well = $('.well', track), links = $$('a', track), marks = links.map(function (a) { return $(a.getAttribute('href')); });
  var rows = $('#rows'), spine = $('.spine', rows), bead = $('b', spine), stations = $$('.station', rows), toTop = $('#toTop'), geo = null, now = -1, asked = false;
  function measure() {
    var top = rows.getBoundingClientRect().top, mid = stations.map(function (s) { var r = s.getBoundingClientRect(); return r.top + r.height / 2 - top; });
    geo = { mid: mid, y0: mid[0], y1: mid[mid.length - 1] };
    spine.style.top = geo.y0 + 'px'; spine.style.height = geo.y1 - geo.y0 + 'px';
  }
  function paint() {
    asked = false;
    var y = scrollY, half = innerHeight / 2, rel = half - rows.getBoundingClientRect().top;
    bead.style.transform = 'translateY(' + clamp(rel - geo.y0, 0, geo.y1 - geo.y0) + 'px)';
    stations.forEach(function (s, i) { s.classList.toggle('on', Math.abs(clamp(rel, geo.y0, geo.y1) - geo.mid[i]) < (innerWidth > 860 ? 90 : 240) && rel > geo.y0 - half && rel < geo.y1 + half); });
    toTop.classList.toggle('show', y > 900);
    var hit = -1;
    marks.forEach(function (m, i) { var r = m.getBoundingClientRect(); if (r.top < half && r.bottom > half) hit = i; });
    if (hit !== now) {
      now = hit;
      links.forEach(function (a, i) { if (i === hit) a.setAttribute('aria-current', 'true'); else a.removeAttribute('aria-current'); });
      well.classList.toggle('on', hit >= 0);
      if (hit >= 0) { well.style.width = links[hit].offsetWidth + 'px'; well.style.transform = 'translateX(' + links[hit].offsetLeft + 'px)'; }
    }
  }
  function ask() { if (!asked) { asked = true; requestAnimationFrame(paint); } }
  function reset() { measure(); now = -2; ask(); }
  addEventListener('scroll', ask, { passive: true }); addEventListener('resize', reset); addEventListener('load', reset);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(reset);
  measure(); paint();

  /* ---- steps: the groove fills and each bead lights as the colour reaches it ---- */
  var steps = $('#steps'), beads = $$('.bead', steps);
  function light() { steps.style.setProperty('--fill', '100%'); beads.forEach(function (b) { b.classList.add('on'); }); }
  if (calm.matches || !('IntersectionObserver' in window)) light();
  else new IntersectionObserver(function (es, o) {
    if (!es[0].isIntersecting) return;
    o.disconnect(); var t0 = performance.now(), T = 2200;
    (function tick(t) {
      var f = clamp((t - t0) / T, 0, 1); steps.style.setProperty('--fill', f * 100 + '%');
      beads.forEach(function (b, i) { if (f >= i / beads.length + .02) b.classList.add('on'); });
      if (f < 1) requestAnimationFrame(tick);
    })(t0);
  }, { threshold: .45 }).observe(steps);

  /* ---- gallery keys ---- */
  var reel = $('#reel'), prev = $('#galPrev'), next = $('#galNext');
  function ends() { prev.disabled = reel.scrollLeft < 8; next.disabled = reel.scrollLeft > reel.scrollWidth - reel.clientWidth - 8; }
  var hop = function (d) { return function () { reel.scrollBy({ left: d * (reel.firstElementChild.offsetWidth + 46) * 2, behavior: calm.matches ? 'auto' : 'smooth' }); }; };
  prev.addEventListener('click', hop(-1)); next.addEventListener('click', hop(1)); reel.addEventListener('scroll', ends, { passive: true }); addEventListener('resize', ends); ends();
})();

// capture.js — screenshots of prototype screens, used for docs/prd images.
// Usage: serve mockup/project (e.g. `python3 -m http.server 8765` inside it), then
//   BASE=http://localhost:8765 OUT=docs/prd/img node mockup/tools/capture.js
// The prototype loads React, Babel and icons from CDNs; if those are blocked, serve local copies.
// Requires: playwright. Deep links: ?s=<screenKey>&p=<json params>&t=dark
const { chromium } = require('playwright');
const BASE = process.env.BASE || 'http://localhost:8765';
const OUT = (process.env.OUT || 'docs/prd/img') + '/';
const list = [
  ['s1-01-dx-today', 'dxToday', {}], ['s1-02-dx-consult', 'dxConsult', {}], ['s1-03-dx-rx', 'dxRx', {}], ['s1-04-dx-inbox', 'dxInbox', {}],
  ['s1-05-wa-book', 'waBook', {}], ['s1-06-wa-follow', 'waFollow', {}], ['s1-07-px-visit', 'pxVisit', {}],
  ['s1-08-px-checkin', 'pxCheckin', {}], ['s1-09-px-consent', 'pxConsent', {}],
  ['e-home', 'home', {}], ['e-records', 'ehr', {}], ['e-rx', 'rx', {}], ['e-rx-detail', 'rxDetail', { id: 1 }],
  ['e-notifications', 'notifications', {}], ['e-share', 'share', {}], ['e-privacy', 'privacy', {}],
  ['e-booking', 'booking', { id: 'rivera' }], ['e-doctors', 'doctors', {}], ['e-appointments', 'appointments', {}],
];
(async () => {
  const b = await chromium.launch();
  const pg = await b.newPage({ viewport: { width: 460, height: 900 }, deviceScaleFactor: 2 });
  pg.on('pageerror', e => console.log('ERR', e.message));
  for (const [f, s, p] of list) {
    await pg.goto(`${BASE}/EaseMyDisease%20App.html?s=${s}&p=${encodeURIComponent(JSON.stringify(p))}`);
    await pg.addStyleTag({ content: '.stage-controls,.stage-hint{display:none!important}' });
    await pg.waitForSelector('.phone', { state: 'visible', timeout: 30000 }); // Babel loads JSX async
    await pg.waitForTimeout(1100); // let entrance animations settle
    await (await pg.$('.phone')).screenshot({ path: `${OUT}${f}.png` });
  }
  await b.close();
})();

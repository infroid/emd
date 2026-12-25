// Screenshots for docs/plan. Needs playwright and sharp, and local copies of the CDN files:
//   npm i --prefix /tmp/emd-shots react@18.3.1 react-dom@18.3.1 @babel/standalone@7.29.0 bootstrap-icons@1.11.3 sharp \
//     @fontsource-variable/inter @fontsource-variable/plus-jakarta-sans
//   (cd mockup && python3 -m http.server 8765) &
//   NODE_MODULES=/tmp/emd-shots/node_modules node mockup/tools/capture-plan.js vnext docs/plan/img/app
//   NODE_MODULES=/tmp/emd-shots/node_modules node mockup/tools/capture-plan.js project docs/plan/img/slice1
const fs = require('fs');
const NM = process.env.NODE_MODULES || 'node_modules';
const { chromium } = require('playwright');
const sharp = require(require('path').resolve(NM, 'sharp'));
const [which, out] = process.argv.slice(2);
const BASE = process.env.BASE || 'http://localhost:8765';
const PAGE = which === 'vnext' ? '/vnext/index.html' : '/project/EaseMyDisease%20App.html';

const VNEXT = 'splash confirm home ehr sos doctors profile sosPending sosActive contacts medical upload anatomy docResults appointments pcpPicker rx rxNew dietSheet account family insurance notifPrefs language privacy notifications search activity accessLog vitals specialties incidents addContact editMedical helpCenter familyMember sharedRecords emergencyAuth claims pharmacy refillCart orderTrack orders compliance privacyNotice dataRights grievance abhaHub abhaCreate abhaCard abhaProfile abhaConsent abhaScan abhaRecords abhaFacilities abhaDependents abhaEmergency recGroup incidentDetail'
  .split(' ').map((s) => [s, s, {}]).concat([
    ['catDetail', 'catDetail', { id: 'labs', title: 'Lab results' }], ['labDetail', 'labDetail', { id: 'lipid' }], ['share', 'share', { what: 'Lipid Panel' }],
    ['organ', 'organ', { key: 'heart' }], ['docProfile', 'docProfile', { id: 'rao' }], ['booking', 'booking', { id: 'rao' }], ['bookingDone', 'bookingDone', { id: 'rao' }],
    ['video', 'video', { id: 'rao' }], ['chat', 'chat', { id: 'rao' }], ['rxDetail', 'rxDetail', { id: 1 }], ['recordDetail', 'recordDetail', { cat: 'notes', i: 1 }],
    ['vitalDetail', 'vitalDetail', { metric: 'bp' }], ['specialtyDocs', 'specialtyDocs', { spec: 'Cardiology' }], ['payment', 'payment', { id: 'rao' }], ['apptDetail', 'apptDetail', { id: 1 }],
    ['supportChat', 'supportChat', { topic: 'Pharmacy order' }], ['pharmacyPick', 'pharmacyPick', { items: [1, 2] }], ['pharmacyCheckout', 'pharmacyCheckout', { items: [1, 2], pharmacy: 'apollo' }],
    ['orderDone', 'orderDone', { items: [1, 2], pharmacy: 'Apollo Pharmacy' }], ['consentArtefact', 'consentArtefact', { id: 'c1', kind: 'consent' }],
    ['abhaConsentReq', 'abhaConsentReq', { id: 'q1' }], ['abhaConsentDetail', 'abhaConsentDetail', { id: 'c1' }],
  ]);
const SLICE1 = [['s1-01-dx-today', 'dxToday'], ['s1-02-dx-consult', 'dxConsult'], ['s1-03-dx-rx', 'dxRx'], ['s1-04-dx-inbox', 'dxInbox'], ['s1-05-wa-book', 'waBook'],
  ['s1-06-wa-follow', 'waFollow'], ['s1-07-px-visit', 'pxVisit'], ['s1-08-px-checkin', 'pxCheckin'], ['s1-09-px-consent', 'pxConsent']].map((x) => [...x, {}]);

const FONTS = `@font-face{font-family:'Plus Jakarta Sans';src:url(/nm/@fontsource-variable/plus-jakarta-sans/files/plus-jakarta-sans-latin-wght-normal.woff2);font-weight:200 800}
@font-face{font-family:'Inter';src:url(/nm/@fontsource-variable/inter/files/inter-latin-wght-normal.woff2);font-weight:100 900}
@font-face{font-family:'Inter';src:url(/nm/@fontsource-variable/inter/files/inter-latin-ext-wght-normal.woff2);font-weight:100 900;unicode-range:U+0100-02BA,U+20A0-20C0}`;
const type = (f) => ({ js: 'text/javascript', css: 'text/css', woff2: 'font/woff2' }[f.split('.').pop()] || 'application/octet-stream');
const file = (route, path) => route.fulfill({ body: fs.readFileSync(`${NM}/${path}`), contentType: type(path), headers: { 'access-control-allow-origin': '*' } });

(async () => {
  fs.mkdirSync(out, { recursive: true });
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 430, height: 884 }, deviceScaleFactor: 2, reducedMotion: 'reduce' });
  await ctx.route('https://unpkg.com/**', (r) => file(r, r.request().url().replace('https://unpkg.com/', '').replace(/@(18\.3\.1|7\.29\.0)\//, '/')));
  await ctx.route('https://cdn.jsdelivr.net/npm/**', (r) => file(r, r.request().url().split('/npm/')[1].replace('@1.11.3', '').split('?')[0]));
  await ctx.route('https://fonts.googleapis.com/**', (r) => r.fulfill({ body: FONTS.replaceAll('/nm/', `${BASE}/nm/`), contentType: 'text/css' }));
  await ctx.route('**/nm/**', (r) => file(r, r.request().url().split('/nm/')[1]));
  const list = which === 'vnext' ? VNEXT : SLICE1;
  let failed = 0;
  const queue = [...list];
  await Promise.all(Array.from({ length: 5 }, async () => {
    const page = await ctx.newPage();
    page.on('pageerror', (e) => console.log('ERR', e.message));
    for (let job; (job = queue.shift());) {
      const [name, screen, params] = job;
      await page.goto(`${BASE}${PAGE}?s=${screen}&p=${encodeURIComponent(JSON.stringify(params))}`);
      await page.waitForSelector('.phone', { timeout: 60000 }).catch(() => { failed += 1; console.log('no phone', name); });
      await page.addStyleTag({ content: '.stage-controls,.stage-hint,.twk-panel{display:none!important}html,body,.stage,#root{background:transparent!important}.phone{box-shadow:none!important}' });
      await page.waitForTimeout(1000);
      const png = await page.locator('.phone').screenshot({ omitBackground: true });
      await sharp(png).resize({ width: 520 }).webp({ quality: 78, alphaQuality: 90 }).toFile(`${out}/${name}.webp`);
    }
  }));
  await browser.close();
  console.log(`${list.length - failed} of ${list.length} screens saved to ${out}`);
  process.exit(failed ? 1 : 0);
})();

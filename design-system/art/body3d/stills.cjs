// Takes the still pictures of the body out of the app, on a white and on a black page. stills.py makes them clear out of both.
// node stills.cjs <folder for the shots> [f_organs]      needs playwright, and the page of app/packages/emd_body3d/tool/stills.dart on port 8932
const { chromium } = require('playwright');
const [, , out, only] = process.argv;
const tall = { f: 1.711, m: 1.781 }; // BodyFigure
const views = ['skin', 'muscles', 'bones', 'organs', 'vessels', 'nerves', 'lymph'];

(async () => {
  const light = ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'];
  const browser = await chromium.launch({ args: light });
  for (const figure of ['f', 'm'])
    for (const view of views) {
      if (only && only !== `${figure}_${view}`) continue;
      // what BodyMotion.frame shows, wide enough for the arms
      const [half, wide] = view === 'organs' ? [tall[figure] * 0.325, 0.4] : [tall[figure] * 0.53, 0.5];
      const size = { width: Math.ceil((1000 * wide) / half) + 2, height: 1000 };
      for (const page of ['ffffff', '000000']) {
        const context = await browser.newContext({ viewport: size, deviceScaleFactor: 2 });
        const tab = await context.newPage();
        const ready = new Promise((done) => tab.on('console', (m) => m.text() === 'ready' && done(true)));
        await tab.goto(`http://127.0.0.1:8932/?figure=${figure}&view=${view}&page=${page}`);
        const came = await Promise.race([ready, tab.waitForTimeout(90000)]);
        await tab.waitForTimeout(6000); // it fades in, and the first pictures are soft
        await tab.screenshot({ path: `${out}/${figure}_${view}_${page}.png` });
        console.log(figure, view, page, came ? 'fine' : 'DID NOT COME');
        await context.close();
      }
    }
  await browser.close();
})();

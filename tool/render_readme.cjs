// Render the documentation artwork from Flutter captures. See doc/screenshots/README.md.
const { chromium } = require('playwright-core');
const fs = require('node:fs');
const path = require('node:path');
const { pathToFileURL } = require('node:url');

const root = path.resolve(__dirname, '..');
const shots = path.resolve(process.argv[2] || 'example/build/readme');
const url = (file) => pathToFileURL(file).href;
const logo = url(path.join(root, 'assets/brand/logo.svg'));
const shot = (name) => url(path.join(shots, name + '.png'));
const gallery = [
  'gallery_home',
  'gallery_navigation',
  'gallery_display',
  'gallery_layout_grid',
  'gallery_action',
  'gallery_selection',
  'gallery_input',
  'gallery_container',
  'dark_01_home',
  'dark_02_action',
  'dark_03_selection',
  'dark_04_input',
  'dark_05_container',
  'dark_07_ink_dark',
  'ink_01_home',
  'ink_02_action',
  'ink_03_selection',
  'ink_07_input',
  'ink_08_container',
];

async function render() {
  const browser = await chromium.launch({
    executablePath: process.env.CHROMIUM,
  });
  try {
    // A local page allows the renderer to use the PNGs without an HTTP server.
    const page = await browser.newPage({ deviceScaleFactor: 2 });
    await page.goto(url(shots + path.sep));
    async function make(file, width, height, content, css = '') {
      await page.setViewportSize({ width, height });
      await page.setContent(`<!doctype html><meta charset="utf-8"><style>
        * {box-sizing:border-box} body {margin:0;overflow:hidden;font-family:"Helvetica Neue",Arial,sans-serif}
        img {display:block;width:100%} ${css}</style>${content}`);
      await page.evaluate(async () => {
        await document.fonts.ready;
        await Promise.all([...document.images].map((img) => img.decode()));
      });
      const jpeg = file.endsWith('.jpg');
      await page.screenshot({
        path: path.join(root, file),
        omitBackground: !jpeg,
        quality: jpeg ? 91 : undefined,
      });
    }

    for (const size of [192, 512]) {
      for (const mask of [true, false]) {
        await make(
          `example/web/icons/Icon-${mask ? 'maskable-' : ''}${size}.png`,
          size / 2,
          size / 2,
          `<img src="${logo}">`,
          `body {background:white;padding:${mask ? 17 : 10}%}`,
        );
      }
    }
    for (const [file, size] of [
      ['assets/brand/logo.png', 512],
      ['example/web/favicon.png', 48],
    ]) {
      await make(file, size / 2, size / 2, `<img src="${logo}">`);
    }
    await make(
      'assets/brand/cover.jpg',
      1200,
      500,
      `
      <div class="wave"></div>
      <main><img src="${logo}"><h1>harmony_ui</h1><p>HarmonyOS design for Flutter</p></main>
      <img class="screen front" src="${shot('discover')}">
      <img class="screen back" src="${shot('player')}">`,
      `
      body {background:radial-gradient(ellipse at 78% 12%,#9ff9ff 0%,transparent 49%),
        linear-gradient(124deg,#f7fbff 5%,#e1f1ff 45%,#95caff 72%,#4889ff);height:100vh}
      .wave {position:absolute;width:1300px;height:750px;border-radius:50%;left:62px;top:273px;
        transform:rotate(-19deg);background:linear-gradient(175deg,#ffffffbc,transparent 18%),linear-gradient(170deg,#bddaff,#538aff 60%);
        box-shadow:0 -2px 0 #ffffffb0,0 -45px 75px #3ba5ff28,0 -27px 0 #fbffff3d,0 -76px 0 #faffff2a}
      main {position:absolute;left:72px;top:103px;color:#081f44}
      main img {width:96px;margin-left:-14px}
      h1 {font-size:84px;font-weight:700;letter-spacing:-4px;margin:15px 0 10px;line-height:1.1}
      p {font-size:30px;color:#345279;margin:0;letter-spacing:-.65px}
      .screen {position:absolute;width:273px;border:6px solid #ffffffee;border-radius:34px;
        box-shadow:0 32px 60px #00327c38,0 5px 14px #0b4c8914}
      .front {left:564px;top:53px;transform:rotate(-5deg);z-index:1}
      .back {left:858px;top:72px;transform:rotate(6deg);border-color:#213952}`,
    );

    await make(
      'assets/brand/workspace.jpg',
      1200,
      610,
      `
      <img src="${shot('phone')}"><img src="${shot('desktop')}">`,
      `
      body {display:grid;grid-template-columns:251px 1fr;gap:30px;
        padding:33px;background:linear-gradient(120deg,#d0eaff,#e4ecff 76%,#c8d6ff)}
      img {border-radius:20px;box-shadow:0 10px 25px #10345924,0 0 0 1px #1027470c}`,
    );

    const settings = [
      'settings',
      'settings_dark',
      'settings_ink',
      'settings_dark_ink',
    ];
    const scenes = [
      'discover',
      'album',
      'player',
      'journal',
      'contacts',
      'settings',
      'booking',
      'storage',
    ];
    for (const [file, items, height] of [
      ['assets/brand/themes.jpg', settings, 432],
      ['doc/visual/scenes-preview.jpg', scenes, 1244],
      ['doc/screenshots/immersive.jpg', ['explore', 'game'], 644],
    ]) {
      await make(
        file,
        items.length === 2 ? 622 : 1200,
        height,
        items.map((name) => `<img src="${shot(name)}">`).join(''),
        `
        body {display:grid;grid-template-columns:repeat(${Math.min(items.length, 4)},1fr);gap:22px;
          padding:33px;background:linear-gradient(120deg,#eaf4ff,#d4def1)}
        img {border-radius:24px;box-shadow:0 10px 23px #1034591c,0 0 0 1px #1027470c}`,
      );
    }
    for (const name of gallery) {
      fs.copyFileSync(
        path.join(shots, name + '.png'),
        path.join(root, 'doc/screenshots', name + '.png'),
      );
    }
  } finally {
    await browser.close();
  }
}
render().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});

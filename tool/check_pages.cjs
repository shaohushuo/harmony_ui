// Run against an assembled site. See doc/DEMO-DEPLOYMENT.md for setup.
const assert = require('node:assert/strict');
const { chromium } = require('playwright-core');

// Check the rendered bounds, not just the DOM parent. showModal() escapes transforms.
async function checkCatalog(page, target = '#preview') {
  await page.waitForSelector('#catalog[open]');
  const state = await page.evaluate(async (target) => {
    const dialog = document.querySelector('#catalog');
    await Promise.all(dialog.getAnimations().map((animation) => animation.finished));
    const rect = (selector) => document.querySelector(selector).getBoundingClientRect();
    const within = (box, parent) =>
      box.left >= parent.left - 1 &&
      box.top >= parent.top - 1 &&
      box.right <= parent.right + 1 &&
      box.bottom <= parent.bottom + 1;
    const panel = rect('#picker'),
      choices = document.querySelector('#choices');
    return {
      scoped:
        within(panel, rect(target)) && within(rect('#catalog'), panel) && !dialog.matches(':modal'),
      fits: dialog.scrollHeight <= dialog.clientHeight && choices.scrollWidth <= choices.clientWidth,
      list: choices.clientHeight > 0 && choices.scrollHeight > choices.clientHeight,
      aboveDock: target !== '.lowerScreen' || panel.bottom <= rect('.dock').top + 1,
    };
  }, target);
  assert.deepEqual(state, { scoped: true, fits: true, list: true, aboveDock: true }, page.url());
}

async function checkDock(page) {
  const layout = await page.evaluate(() => {
    const box = (selector) => document.querySelector(selector).getBoundingClientRect();
    const dock = box('.dock'),
      screen = box(
        document.querySelector('#studio').dataset.variant === 'half' ? '.lowerScreen' : '.display',
      ),
      apps = box('#apps');
    const buttons = Array.from(document.querySelectorAll('#apps button'), (b) =>
      b.getBoundingClientRect(),
    );
    return {
      anchored: Math.abs(screen.bottom - dock.bottom) < 1 && Math.abs(screen.width - dock.width) < 1,
      separated: box('#desktopSearch').right < apps.left && apps.right < box('.tray').left,
      centered: Math.abs(apps.left + apps.right - dock.left - dock.right) < 1,
      row:
        buttons.length === 11 &&
        buttons.every(
          (b, i) =>
            b.width > 0 &&
            b.top >= dock.top &&
            b.bottom <= dock.bottom &&
            (!i || buttons[i - 1].right < b.left),
        ),
      // External use references can silently paint black in WebKit.
      local: Array.from(document.querySelectorAll('#apps use')).every((use) => {
        const href = use.getAttribute('href');
        return (
          href.startsWith('#') &&
          !!document.querySelector('#dockSymbols ' + href) &&
          use.getBBox().width > 0
        );
      }),
    };
  });
  assert.deepEqual(layout, { anchored: true, separated: true, centered: true, row: true, local: true });
}
async function checkFoldedScreen(page) {
  const result = await page.evaluate(() => {
    const rect = (selector) => document.querySelector(selector).getBoundingClientRect();
    const upper = rect('.display'),
      lower = rect('.lowerScreen'),
      area = rect('#viewport');
    const scale = upper.width / document.querySelector('.display').offsetWidth;
    return {
      hinge: Math.abs(upper.bottom - lower.top) < 1,
      clear:
        upper.bottom - rect('#preview').bottom >= 31.9 * scale &&
        rect('#panelBrowse').top - lower.top >= 32 * scale,
      projected: lower.width > upper.width && lower.height < upper.height,
      fits:
        lower.left >= area.left - 1 && lower.right <= area.right + 1 && lower.bottom <= area.bottom + 1,
      separate: rect('#sceneTiles').bottom < rect('.dock').top,
    };
  });
  assert.deepEqual(result, { hinge: true, clear: true, projected: true, fits: true, separate: true });
}

async function switchDevice(page, id) {
  const computer = id === 'pc' || id === 'foldpc';
  await page.click('[data-mode=' + (computer ? 'pc' : id) + ']');
  if (computer) {
    await page.click('[data-computer-type=' + id + ']');
    assert.equal(await page.locator('.deviceswitch [aria-pressed=true]').innerText(), '鸿蒙电脑');
    assert.equal(
      await page.locator('[data-computer-type][aria-pressed=true]').getAttribute('data-computer-type'),
      id,
    );
  }
}

async function check(page, base) {
  const errors = [];
  page.on('pageerror', (error) => errors.push(error.message));
  page.on('console', (msg) => {
    if (msg.type() === 'error') errors.push(msg.text());
  });
  await page.emulateMedia({ colorScheme: 'dark' });
  await page.goto(base);
  assert.equal(await page.locator('html[data-dark]').count(), 1);
  await page.emulateMedia({ colorScheme: 'light' });
  await page.waitForSelector('html:not([data-dark])');
  for (const mode of ['dark', 'ink', 'ink_dark', 'light']) {
    await page.click('[data-appearance=' + mode + ']');
    assert.equal(await page.inputValue('#theme'), mode);
    assert.equal(await page.locator('html[data-ink]').count(), Number(mode.startsWith('ink')));
    assert.equal(await page.locator('html[data-dark]').count(), Number(mode.endsWith('dark')));
    assert.equal(
      await page.locator('.compact').evaluate((a) => new URL(a.href).searchParams.get('theme')),
      mode,
    );
  }
  assert.equal(await page.locator('.deviceLinks a').count(), 6);
  await page.reload();
  assert.equal(await page.inputValue('#theme'), 'light');
  for (const width of [320, 390, 768, 1024, 1440]) {
    await page.setViewportSize({ width, height: 900 });
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth), width);
    assert(
      await page.evaluate(() => {
        const nav = document.querySelector('nav').getBoundingClientRect();
        return [...document.querySelectorAll('nav a')].every((link) => {
          const box = link.getBoundingClientRect();
          return !box.width || (box.height <= 42 && box.left >= nav.left && box.right <= nav.right);
        });
      }),
      'navigation overflow at ' + width,
    );
  }
  for (const level of ['ultraThin', 'thin', 'regular', 'thick', 'ultraThick']) {
    await page.click('[data-level=' + level + ']');
    assert.equal(await page.textContent('#materialName'), level);
  }
  await page.focus('#lightCard');
  await page.keyboard.press('Space');
  assert.equal(await page.textContent('#materialName'), 'ultraThin');
  await page.goto(new URL('lab.html',base).href,{waitUntil:'domcontentloaded'});
  await page.waitForSelector('#preview[data-rendered="体验桌面"]',{timeout:60000});
  assert.equal(await page.locator('[data-launch]').count(),9);
  assert.equal(new URL(page.url()).searchParams.get('item'),'gallery-desktop');
  const desktop = page.frames().find(f=>f.parentFrame());
  const origin = await desktop.evaluate(()=>performance.timeOrigin);
  const screen = await page.locator('#preview').boundingBox();
  // Tap the motion app beside the two-row scene card and observe navigation via the bridge.
  await page.mouse.click(screen.x+screen.width*.615,screen.y+screen.height*.64);
  await page.waitForFunction(()=>document.getElementById('title').textContent==='动效与转场');
  assert.equal(await page.inputValue('#samplePicker'),'OhosSharedContainer');
  await page.keyboard.press('Control+k');
  await page.waitForSelector('#catalog[open]');
  assert.equal(await page.evaluate(() => document.activeElement.id), 'query');
  await page.keyboard.press('Escape');
  await page.click('#toDesktop');
  await page.waitForSelector('#launchpad:not([hidden])');
  await switchDevice(page, 'car');
  await desktop.waitForFunction(() => innerWidth === 1280 && innerHeight === 720);
  assert.match(await page.innerText('#hint'), /驻车/);
  assert(await page.locator('#frame .base').isHidden());
  await switchDevice(page, 'phone');
  assert.doesNotMatch(await page.innerText('#hint'), /驻车/);
  assert.equal(await desktop.evaluate(()=>performance.timeOrigin),origin);
  await page.keyboard.press('Control+k');
  await page.waitForSelector('#catalog[open]');
  await page.fill('#query','动效中心');
  assert.equal(await page.locator('#choices [data-item=gallery-motion]').count(),1);
  await page.click('#close');
  await page.goto(
    new URL('lab.html?device=fold&model=xt&posture=dual&theme=ink&item=button&tab=api', base).href,
    { waitUntil: 'domcontentloaded' },
  );
  await page.waitForSelector('body.ink #preview[data-rendered="button"]', { timeout: 60000 });
  assert.match(await page.innerText('#api'), /onPressed/);
  assert.equal(await page.getAttribute('#preview', 'width'), '731');
  await page.selectOption('#theme', 'light');
  await page.click('[data-tab=code]');
  await page.click('#browse');
  await page.fill('#query', 'OhosButton');
  await page.click('#choices button');
  assert((await page.textContent('#sample')).includes('OhosButton('));
  const items = await page.evaluate(async () => {
    const { controls, scenes, demos } = await (await fetch('catalog.json')).json();
    return Object.entries({ ...scenes, ...demos, ...controls }).map(([slug, entry]) => [
      slug,
      controls[slug] ? slug : entry.name,
    ]);
  });
  assert.equal(items.filter(([slug]) => !slug.startsWith('gallery-')).length, 50);
  const gallery = items.filter(([slug]) => slug.startsWith('gallery-'));
  for (const key of [
    'home',
    'motion',
    'desktop',
    'themes',
    'light',
    'settings',
    'scenes',
    'official',
    'explore',
    'game',
    'safe-area',
    'icons',
    'layout',
    'app-bar-title',
    'kit',
    'navigation',
    'action',
    'input',
    'display',
    'selection',
    'container',
    'classic-widgets',
    'classic-feedback',
    'classic-about',
    'classic-form',
  ])
    assert(
      gallery.some(([slug]) => slug === 'gallery-' + key),
      key,
    );
  await page.click('#browse');
  const embedded = page.frames().find((f) => f.parentFrame());
  const started = await embedded.evaluate(() => performance.timeOrigin);
  await page.click('[data-kind=scenes]');
  assert.equal(await page.locator('#choices [data-item=gallery-home]').count(), 1);
  await page.fill('#query', '共享容器');
  await page.click('#choices [data-item=gallery-motion]');
  await page.waitForSelector('#preview[data-rendered="动效与转场"]');
  await page.selectOption('#samplePicker', 'OhosSharedElement');
  assert.match(await page.innerText('#sample'), /OhosSharedElement/);
  await page.click('[data-demo=gallery-home]');
  await page.waitForSelector('#preview[data-rendered="完整画廊"]');
  assert.equal(new URL(page.url()).searchParams.get('item'), 'gallery-home');
  await page.click('[data-demo=gallery-motion]');
  await page.waitForSelector('#preview[data-rendered="动效与转场"]');
  assert.equal(await embedded.evaluate(() => performance.timeOrigin), started);
  await page.click('#browse');
  await page.click('[data-kind=demos]');
  assert.equal(await page.locator('#choices button').count(), gallery.length);
  await page.fill('#query', '点光源');
  await page.click('#choices [data-item=gallery-kit]');
  await page.waitForSelector('#preview[data-rendered="UI Design Kit"]');
  await page.selectOption('#samplePicker', 'OhosSideBar');
  assert.match(await page.innerText('#sample'), /OhosSideBar/);
  await page.reload({ waitUntil: 'domcontentloaded' });
  await page.waitForSelector('#preview[data-rendered="UI Design Kit"]', { timeout: 60000 });
  assert.equal(await page.inputValue('#samplePicker'), 'OhosSideBar');
  assert.equal(await page.innerText('#filename'), 'kit_page.dart');
  // Keep the gallery running. A display change must not reload the Flutter document.
  const frame = page.frames().find((f) => f.parentFrame());
  const initial = await frame.evaluate(() => performance.timeOrigin);
  assert.equal(await page.locator('.deviceswitch button').count(), 6);
  await switchDevice(page, 'pc');
  await checkDock(page);
  assert.equal(await page.locator('#apps button').count(), 11);
  await page.click('#restore');
  await frame.waitForFunction(() => innerWidth === 1128 && innerHeight === 672);
  await page.click('#browse');
  await checkCatalog(page);
  await page.keyboard.press('Escape');
  assert(await page.locator('#catalog').isHidden());
  await page.click('#minimize');
  assert(await page.locator('#preview').isHidden());
  await page.click('#activeApp');
  await frame.waitForFunction(() => innerWidth === 1320 && innerHeight === 800);
  await page.click('#desktopSearch');
  assert(await page.locator('#query').evaluate((el) => el === document.activeElement));
  await page.click('#close');
  await page.click('[data-app=gallery]');
  assert.equal(new URL(page.url()).searchParams.get('item'), 'album');
  await page.click('#dismiss');
  await checkCatalog(page, '.display');
  await page.click('#choices button');
  assert(await page.locator('#preview').isVisible());
  const variants = {
    'tablet-landscape': [1200, 748],
    'tablet-portrait': [800, 1148],
    'foldpc-half': [1236, 762],
    'foldpc-portrait': [1236, 1568],
    'foldpc-open': [1648, 1156],
    'foldpc-portable': [1236, 744],
  };
  for (const mode of [
    'phone',
    'pc',
    ...Object.keys(variants),
    'tv',
    'car',
    'x6-cover',
    'x6-open',
    'pura-cover',
    'pura-open',
    'xt-cover',
    'xt-dual',
    'xt-open',
  ]) {
    const [model, pose] = mode.split('-');
    if (variants[mode]) {
      await switchDevice(page, model);
      if (mode === 'foldpc-half') {
        assert.equal(new URL(page.url()).searchParams.get('posture'), 'half');
        await checkFoldedScreen(page);
        assert.equal(await page.locator('#sceneTiles button').count(), 8);
        await page.click('#sceneTiles [data-scene=album]');
        await page.waitForSelector('#preview[data-rendered="沿岸相册"]');
        assert.equal(await page.innerText('#title'), '沿岸相册');
        assert.equal(await page.getAttribute('[data-scene=album]', 'aria-pressed'), 'true');
        assert.match(await page.innerText('#filename'), /album/);
        await page.click('#panelBrowse');
        await checkCatalog(page, '.lowerScreen');
        assert.notEqual(await page.locator('#choices h3').first().innerText(), '应用场景');
        const last = page.locator('#choices button').last();
        await last.focus();
        assert(
          await last.evaluate((button) => {
            const list = document.getElementById('choices').getBoundingClientRect();
            const box = button.getBoundingClientRect();
            return box.top >= list.top - 1 && box.bottom <= list.bottom + 1;
          }),
        );
        await page.fill('#query', 'OhosButton');
        await page.click('#choices button');
        assert.equal(new URL(page.url()).searchParams.get('item'), 'button');
        assert(await page.locator('#catalog').isHidden());
        await page.click('#minimize');
        await page.click('#activeApp');
        assert(await page.locator('#preview').isVisible());
      }
      await page.click('button[data-variant=' + pose + ']');
      const key = model === 'tablet' ? 'orientation' : 'posture';
      assert.equal(new URL(page.url()).searchParams.get(key), pose);
      await frame.waitForFunction(([w, h]) => innerWidth === w && innerHeight === h, variants[mode]);
    } else if (pose) {
      await page.click('[data-mode=fold]');
      await page.selectOption('#model', model);
      await page.click('[data-posture=' + pose + ']');
      assert.equal(new URL(page.url()).searchParams.get('posture'), pose);
    } else await switchDevice(page, mode);
    assert.equal(await page.locator('#scenePanel').isVisible(), mode === 'foldpc-half');
    if (model === 'pc' || model === 'foldpc') await checkDock(page);
    await page.click('#browse');
    await checkCatalog(page);
    await page.click('#close');
    assert.equal(await frame.evaluate(() => performance.timeOrigin), initial);
    for (const [slug, rendered] of items) {
      // Exercise the actual catalog buttons without scrolling a modal for each case.
      await page.evaluate((slug) => {
        document.getElementById('browse').click();
        document.querySelector('#choices button[data-item="' + slug + '"]').click();
      }, slug);
      await page.waitForFunction(
        (id) => document.getElementById('preview').dataset.rendered === id,
        rendered,
        { timeout: 7000 },
      );
      assert((await page.textContent('#sample')).trim().length > 5, rendered);
      assert(await page.locator('#api article').count(), rendered);
    }
    console.log(mode, items.length, 'rendered');
  }
  await switchDevice(page, 'foldpc');
  await page.click('button[data-variant=half]');
  await page.click('[data-mode=phone]');
  await page.click('[data-mode=pc]');
  assert.equal(new URL(page.url()).searchParams.get('device'), 'foldpc');
  assert.equal(new URL(page.url()).searchParams.get('posture'), 'half');
  for (const width of [320, 390, 768, 941, 1024, 1280]) {
    await page.setViewportSize({ width, height: 812 });
    await page.evaluate(
      () => new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve))),
    );
    await checkDock(page);
    await checkFoldedScreen(page);
    assert(
      await page.evaluate(() =>
        ['.tools', '.deviceswitch', '.actions', '#displayOptions', '#computers', '#variants'].every(
          (selector) => {
            const box = document.querySelector(selector).getBoundingClientRect();
            return box.left >= 0 && box.right <= document.getElementById('studio').clientWidth + 1;
          },
        ),
      ),
      'toolbar overflow at ' + width,
    );
  }
  await page.click('#expand');
  await frame.evaluate(() => window.notifyPreview('browse', ''));
  await checkCatalog(page);
  await page.keyboard.press('Escape');
  assert(await page.locator('#catalog').isHidden());
  assert.equal(await page.getAttribute('#expand', 'aria-pressed'), 'true');
  await page.keyboard.press('Escape');
  assert.equal(await page.getAttribute('#expand', 'aria-pressed'), 'false');
  for (const mode of ['tablet-portrait', 'foldpc-half']) {
    const [device, value] = mode.split('-');
    await switchDevice(page, device);
    await page.click('button[data-variant=' + value + ']');
    await page.reload({ waitUntil: 'domcontentloaded' });
    await page.waitForSelector('button[data-variant=' + value + '][aria-pressed=true]');
    await page.waitForSelector('#preview[data-rendered]', { timeout: 60000 });
  }
  assert.deepEqual(errors, []);
}

async function run() {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM });
  try {
    await check(await browser.newPage(), process.argv[2] || 'http://localhost:8080/');
  } finally {
    await browser.close();
  }
}
run().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});

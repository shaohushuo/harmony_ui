// Run against an assembled site. See doc/DEMO-DEPLOYMENT.md for setup.
const assert = require('node:assert/strict');
const { chromium } = require('playwright-core');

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
  await page.reload();
  assert.equal(await page.inputValue('#theme'), 'light');
  for (const width of [320, 390, 768, 1024, 1440]) {
    await page.setViewportSize({ width, height: 900 });
    assert.equal(await page.evaluate(() => document.documentElement.scrollWidth), width);
  }
  for (const level of ['ultraThin', 'thin', 'regular', 'thick', 'ultraThick']) {
    await page.click('[data-level=' + level + ']');
    assert.equal(await page.textContent('#materialName'), level);
  }
  await page.focus('#lightCard');
  await page.keyboard.press('Space');
  assert.equal(await page.textContent('#materialName'), 'ultraThin');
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
    const { controls, scenes } = await (await fetch('catalog.json')).json();
    return [...Object.values(scenes).map((s) => s.name), ...Object.keys(controls)];
  });
  assert.equal(items.length, 50);
  // Keep the gallery running. A display change must not reload the Flutter document.
  const frame = page.frames().find((f) => f.parentFrame());
  const initial = await frame.evaluate(() => performance.timeOrigin);
  for (const mode of [
    'phone',
    'pc',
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
    if (pose) {
      await page.click('[data-mode=fold]');
      await page.selectOption('#model', model);
      await page.click('[data-posture=' + pose + ']');
      assert.equal(new URL(page.url()).searchParams.get('posture'), pose);
    } else await page.click('[data-mode=' + mode + ']');
    assert.equal(await frame.evaluate(() => performance.timeOrigin), initial);
    for (let i = 0; i < items.length; i++) {
      // Exercise the actual catalog buttons without scrolling a modal 550 times.
      await page.evaluate((index) => {
        document.getElementById('browse').click();
        document.querySelectorAll('#choices button')[index].click();
      }, i);
      await page.waitForFunction(
        (id) => document.getElementById('preview').dataset.rendered === id,
        items[i],
        { timeout: 7000 },
      );
      assert((await page.textContent('#sample')).trim().length > 5, items[i]);
      assert(await page.locator('#api article').count(), items[i]);
    }
    console.log(mode, items.length, 'rendered');
  }
  for (const width of [320, 390, 768, 941, 1024, 1280]) {
    await page.setViewportSize({ width, height: 812 });
    assert(
      await page.evaluate(() =>
        ['.tools', '.deviceswitch', '.actions', '#foldOptions'].every((selector) => {
          const box = document.querySelector(selector).getBoundingClientRect();
          return box.left >= 0 && box.right <= document.getElementById('studio').clientWidth + 1;
        }),
      ),
      'toolbar overflow at ' + width,
    );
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

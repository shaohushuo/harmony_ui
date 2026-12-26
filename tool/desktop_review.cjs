// Capture the actual Flutter viewport after the preview handshake.
const fs = require('node:fs/promises');
const path = require('node:path');
const { chromium } = require('playwright-core');

const target = path.resolve(__dirname, '../example/build/desktop-review');
const shots = [
  ['phone', '手机'],
  ['fold', '折叠屏'],
  ['tablet', '平板'],
  ['pc', '电脑'],
  ['foldpc', '折叠电脑'],
  ['tv', '智慧屏'],
  ['car', '车机'],
  ['phone', '深色', 'dark'],
  ['phone', '墨水屏', 'ink'],
  ['phone', '深色墨水屏', 'ink_dark'],
  ['phone', '沉浸光感', 'light', 'gallery-light'],
  ['phone', '动效与转场', 'light', 'gallery-motion'],
  ['phone', '场景演示', 'light', 'gallery-scenes'],
  ['phone', '完整画廊', 'light', 'gallery-home'],
];

async function capture() {
  await fs.mkdir(target, { recursive: true });
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM });
  const cards = [];
  try {
    const page = await browser.newPage({ viewport: { width: 1520, height: 1050 } });
    const errors = [];
    page.on('pageerror', (error) => errors.push(error.message));
    for (const [device, label, theme = 'light', item = 'gallery-desktop'] of shots) {
      const url = new URL('lab.html', process.argv[2] || 'http://localhost:8080/');
      url.search = new URLSearchParams({ device, item, theme });
      await page.goto(url.href);
      const title = item === 'gallery-desktop' ? '体验桌面' : label;
      const frame = page.locator(`#preview[data-rendered="${title}"]`);
      await frame.waitFor({ timeout: 60000 });
      await page.evaluate(() => document.fonts.ready);
      await page.waitForTimeout(900);
      const file = `${device}-${theme}-${item}.png`;
      await frame.screenshot({ path: path.join(target, file) });
      if (device === 'phone' && theme === 'light' && item === 'gallery-desktop') {
        await page.locator('#frame').screenshot({ path: path.join(target, 'phone-frame.png') });
        await page.screenshot({ path: path.join(target, 'studio.png') });
        cards.push('<a href="phone-frame.png"><img src="phone-frame.png" alt="手机外框">手机外框</a>');
        cards.push('<a href="studio.png"><img src="studio.png" alt="体验馆与代码">体验馆与代码</a>');
      }
      if (errors.length) throw Error(errors.join('\n'));
      cards.push(`<a href="${file}"><img src="${file}" alt="${label}">${label}</a>`);
      console.log(file);
    }
  } finally {
    await browser.close();
  }
  await fs.writeFile(path.join(target, 'index.html'), `<!doctype html>
<html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>体验桌面预览</title><style>
body{font:16px system-ui;margin:4vw;background:#f4f6fa;color:#19253b}
main{display:grid;gap:20px;grid-template-columns:repeat(auto-fit,minmax(min(310px,100%),1fr))}
a{background:white;border-radius:20px;padding:16px;text-align:center;color:inherit;text-decoration:none}
img{display:block;width:100%;height:380px;object-fit:contain;margin-bottom:14px}
</style><h1>体验桌面与示例</h1><p>Flutter Web 预览，点击查看截图原图。设备尺寸由体验馆模拟。</p>
<main>${cards.join('\n')}</main></html>`);
}
capture().catch((e) => { console.error(e); process.exitCode = 1; });

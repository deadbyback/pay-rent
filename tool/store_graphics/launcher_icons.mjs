// Renders the legacy launcher PNGs (Android 7 and older, no adaptive icon)
// from icon.svg. Needs Node and Playwright with
// Chromium: `node tool/store_graphics/launcher_icons.mjs` from the repo root.
import { readFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '../..');
const svg = readFileSync(join(here, 'icon.svg'), 'utf8')
  // Zoom in on the artwork: legacy icons have no system mask or safe zone.
  .replace('viewBox="0 0 108 108"', 'viewBox="10 10 88 88"')
  .replace(/width="512" height="512"/, 'width="100%" height="100%"');

const targets = [
  ['android/app/src/main/res/mipmap-mdpi/ic_launcher.png', 48],
  ['android/app/src/main/res/mipmap-hdpi/ic_launcher.png', 72],
  ['android/app/src/main/res/mipmap-xhdpi/ic_launcher.png', 96],
  ['android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png', 144],
  ['android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png', 192],
];

const browser = await chromium.launch();
const page = await browser.newPage({ deviceScaleFactor: 1 });
for (const [path, size] of targets) {
  await page.setViewportSize({ width: size, height: size });
  // A rounded square with a 2% margin, like the previous legacy icons.
  const inset = Math.round(size * 0.02);
  await page.setContent(`<style>html,body{margin:0;background:transparent}
    div{position:absolute;inset:${inset}px;border-radius:22%;overflow:hidden}</style>
    <div>${svg}</div>`);
  await page.screenshot({ path: join(root, path), omitBackground: true });
}
await browser.close();

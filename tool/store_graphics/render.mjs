// Renders the Play Store icon and feature graphics into
// fastlane/metadata/android/<locale>/images/. Needs Node and Playwright
// with Chromium: `node tool/store_graphics/render.mjs` from the repo root.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const here = dirname(fileURLToPath(import.meta.url));
const out = resolve(here, '../../fastlane/metadata/android');
const texts = JSON.parse(readFileSync(join(here, 'texts.json'), 'utf8'));
const template = readFileSync(join(here, 'feature_graphic.html'), 'utf8');

const browser = await chromium.launch();
const page = await browser.newPage({ deviceScaleFactor: 1 });

for (const [locale, { title, tagline }] of Object.entries(texts)) {
  const dir = join(out, locale, 'images');
  mkdirSync(dir, { recursive: true });

  await page.setViewportSize({ width: 512, height: 512 });
  await page.goto(pathToFileURL(join(here, 'icon.svg')).href);
  await page.screenshot({ path: join(dir, 'icon.png') });

  // Written next to the template so its relative URLs resolve.
  const html = join(here, `.feature_graphic.${locale}.html`);
  writeFileSync(html, template.replaceAll('{{TITLE}}', title).replaceAll('{{TAGLINE}}', tagline));
  await page.setViewportSize({ width: 1024, height: 500 });
  await page.goto(pathToFileURL(html).href);
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({ path: join(dir, 'featureGraphic.png') });
}

await browser.close();

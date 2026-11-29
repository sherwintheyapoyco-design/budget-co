// Phone-size screenshots of the built web app, so changes can be checked without a phone.
// Run by CI after `flutter build web`: node tool/screens.mjs <served-url> <out-dir>
import { chromium, devices } from 'playwright';
import fs from 'node:fs';

const [base, out] = process.argv.slice(2);
fs.mkdirSync(out, { recursive: true });
const browser = await chromium.launch();

// shared_preferences on the web keeps each value in localStorage as JSON, under "flutter.<key>"
const cases = [
  ['01-welcome-en', {}, ''],
  ['02-welcome-fil', { 'settings.language': 'fil' }, ''],
  ['03-home-en', { 'settings.onboarded': true }, '#/home'],
  ['04-home-fil', { 'settings.onboarded': true, 'settings.language': 'fil' }, '#/home'],
  ['05-home-taglish', { 'settings.onboarded': true, 'settings.language': 'taglish' }, '#/home'],
  ['06-transactions', { 'settings.onboarded': true }, '#/transactions'],
  ['07-budget-taglish', { 'settings.onboarded': true, 'settings.language': 'taglish' }, '#/budget'],
  ['08-abono', { 'settings.onboarded': true }, '#/abono'],
  ['09-me-fil', { 'settings.onboarded': true, 'settings.language': 'fil', 'settings.coach': 'barkada' }, '#/me'],
  ['10-sign-in-en', { 'settings.onboarded': true }, '#/sign-in'],
  ['11-sign-in-taglish', { 'settings.language': 'taglish' }, '#/sign-in'],
  ['12-me-bottom', { 'settings.onboarded': true }, '#/me', 3000],
];
const errors = [];
for (const [name, prefs, hash, scroll] of cases) {
  const ctx = await browser.newContext({ ...devices['iPhone 13'] });
  await ctx.addInitScript((p) => {
    localStorage.clear();
    for (const [k, v] of Object.entries(p)) localStorage.setItem('flutter.' + k, JSON.stringify(v));
  }, prefs);
  const page = await ctx.newPage();
  page.on('pageerror', (e) => errors.push(name + ': ' + e.message));
  await page.goto(base + hash);
  await page.waitForFunction(() => !document.getElementById('splash'), null, { timeout: 60000 });
  await page.waitForTimeout(1500);
  if (scroll) {
    await page.mouse.move(195, 500);
    await page.mouse.wheel(0, scroll);
    await page.waitForTimeout(800);
  }
  await page.screenshot({ path: `${out}/${name}.png` });
  await ctx.close();
}
await browser.close();
fs.writeFileSync(`${out}/errors.txt`, errors.join('\n') || 'none');
console.log(errors.length ? errors.join('\n') : 'no page errors');

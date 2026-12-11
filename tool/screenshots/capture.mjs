// Captures the README screenshots at 2x from the demo build.
//
// 1. firebase emulators:start --only auth,firestore --project demo-local-bazaar
// 2. (cd tool/seed && npm install && SEED_IMAGE_BASE=http://localhost:8601/demo-images npm run seed)
// 3. flutter build web --release --dart-define=USE_FIREBASE_EMULATOR=true
//    cp -r tool/seed/images build/web/demo-images
//    (cd build/web && python3 -m http.server 8601)
// 4. (cd tool/screenshots && npm install && npx playwright install chromium && npm run capture)
//
// APP_URL          where the demo build is served (default http://localhost:8601/)
// OUT_DIR          output folder (default ../../docs/screenshots)
// FIREBASE_JS_DIR  optional: folder holding firebase-<version>/node_modules/firebase
//                  packages, for machines that cannot reach www.gstatic.com.

import { chromium } from 'playwright';
import { mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const APP_URL = process.env.APP_URL ?? 'http://localhost:8601/';
const OUT = resolve(process.env.OUT_DIR ?? fileURLToPath(new URL('../../docs/screenshots', import.meta.url)));
const FIREBASE_JS_DIR = process.env.FIREBASE_JS_DIR;
const CUSTOMER = { email: 'customer@example.com', password: 'demo1234' };
mkdirSync(OUT, { recursive: true });

const browser = await chromium.launch();

async function session({ scheme = 'light', width = 390, height = 844 } = {}) {
  const context = await browser.newContext({
    viewport: { width, height }, deviceScaleFactor: 2, colorScheme: scheme,
    // The demo customer lives in Vaishali Nagar, Jaipur.
    geolocation: { latitude: 26.9124, longitude: 75.7466 }, permissions: ['geolocation'],
  });
  if (FIREBASE_JS_DIR) {
    await context.route('https://www.gstatic.com/firebasejs/**', (route) => {
      const [version, file] = route.request().url().split('/').slice(-2);
      route.fulfill({ path: `${FIREBASE_JS_DIR}/firebase-${version}/node_modules/firebase/${file}`, contentType: 'application/javascript' });
    });
  }
  const page = await context.newPage();
  await page.goto(APP_URL);
  await page.waitForTimeout(6000);
  // Hide the Firebase SDK's "running in emulator mode" strip: it is not part of the app.
  await page.addStyleTag({ content: '.firebase-emulator-warning{display:none!important}' });
  // Flutter web draws to a canvas; its accessibility tree gives us buttons and inputs.
  for (let i = 0; i < 20; i++) {
    await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
    await page.waitForTimeout(500);
    if (await page.locator('input').count()) break;
  }
  return { context, page };
}

async function shot(page, name) {
  await page.mouse.move(1, 1);
  await page.waitForLoadState('networkidle').catch(() => {});
  await page.waitForTimeout(1200);
  await page.screenshot({ path: `${OUT}/${name}.jpg`, type: 'jpeg', quality: 82 });
  console.log('saved', name);
}

async function type(page, nth, text) {
  await page.locator('input').nth(nth).click();
  await page.keyboard.press('ControlOrMeta+a');
  await page.keyboard.type(text, { delay: 15 });
}

async function signIn(page) {
  await type(page, 0, CUSTOMER.email);
  await type(page, 1, CUSTOMER.password);
  await page.getByRole('button', { name: 'Login', exact: true }).last().click();
  await page.waitForTimeout(6000);
}

// Click the centre of the first on-screen semantics node whose label matches.
// Cards are "groups" rather than buttons in Flutter's tree, so match by label.
async function tap(page, re) {
  let box;
  for (let t = 0; t < 20 && !box; t++) {
    if (t) await page.waitForTimeout(500);
    box = await page.evaluate((src) => {
      const r = new RegExp(src);
      for (const e of document.querySelectorAll('flt-semantics')) {
        if (!r.test(e.getAttribute('aria-label') || '')) continue;
        const b = e.getBoundingClientRect();
        const y = b.y + Math.min(b.height / 2, 60);
        if (b.width * b.height > 0 && y > 0 && y < innerHeight) return [b.x + b.width / 2, y];
      }
      return null;
    }, re.source);
  }
  if (!box) throw new Error(`nothing on screen matches ${re}`);
  await page.mouse.click(box[0], box[1]);
  await page.waitForTimeout(2500);
}

const button = (page, name) => page.getByRole('button', { name }).last();
async function back(page) { await button(page, 'Back').click(); await page.waitForTimeout(1500); }

async function addToCart(page, product) {
  await tap(page, product);
  await button(page, 'Add to Cart').click();
  await page.waitForTimeout(1200);
  await back(page);
}

async function tour(page, suffix, { full }) {
  if (full) await shot(page, `sign-in${suffix}`);
  await signIn(page);
  await shot(page, `home${suffix}`);
  await tap(page, /^Sharma Kirana Store/);
  await shot(page, `store${suffix}`);
  await tap(page, /Whole Wheat Atta/);
  await shot(page, `product${suffix}`);
  await button(page, 'Add to Cart').click();
  await page.waitForTimeout(1200);
  await back(page);
  await addToCart(page, /Desi Ghee/);
  await addToCart(page, /Fresh Paneer|Masala Chai/);
  await back(page);
  await button(page, /Cart$/).click();
  await page.waitForTimeout(2500);
  await shot(page, `cart${suffix}`);
  if (!full) return;
  await button(page, /^Profile$/).click();
  await page.waitForTimeout(2000);
  await shot(page, `profile${suffix}`);
  await button(page, /My Orders/).click();
  await page.waitForTimeout(3000);
  await shot(page, `orders${suffix}`);
}

for (const [scheme, suffix, full] of [['light', '', true], ['dark', '-dark', false]]) {
  const { context, page } = await session({ scheme });
  await tour(page, suffix, { full });
  await context.close();
}

{
  const { context, page } = await session({ width: 1440, height: 900 });
  await signIn(page);
  await shot(page, 'desktop-home');
  // The shop cards sit at the bottom edge; bring them into the a11y tree first.
  await page.mouse.move(720, 450);
  await page.mouse.wheel(0, 400);
  await page.waitForTimeout(1500);
  await tap(page, /^Green Basket/);
  await shot(page, 'desktop-store');
  await context.close();
}

await browser.close();

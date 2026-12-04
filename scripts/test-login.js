const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch({ headless: false });
  const context = await browser.newContext();
  const page = await context.newPage();

  console.log('Navigating to localhost:8888...');
  await page.goto('http://localhost:8888');

  // Wait for login form
  console.log('Waiting for login form...');
  await page.waitForSelector('input[type="email"]', { timeout: 10000 });

  // Fill in credentials
  console.log('Filling credentials...');
  await page.fill('input[type="email"]', 'support@spine-system.com');
  await page.fill('input[type="password"]', 'Welcome123!');

  // Click login button
  console.log('Clicking login...');
  await page.click('button[type="submit"]');

  // Wait for navigation after login
  console.log('Waiting for login to complete...');
  await page.waitForLoadState('networkidle');

  console.log('Login complete!');
  console.log('Current URL:', page.url());

  // Keep browser open for inspection
  // await browser.close();
})();

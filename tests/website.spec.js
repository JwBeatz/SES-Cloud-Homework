const { test, expect } = require('@playwright/test');

const pages = [
  '/',
  '/about.html',
  '/contact.html'
];

for (const path of pages) {

  test(`${path} loads successfully`, async ({ page }) => {

    const response = await page.goto(path);

    expect(response.status()).toBe(200);

    await expect(page.locator('body')).toBeVisible();

    await expect(page).toHaveTitle(/.+/);

  });

}

test('Homepage has no uncaught JavaScript errors', async ({ page }) => {

  const errors = [];

  page.on('pageerror', error => {
    errors.push(error.message);
  });

  await page.goto('/');

  expect(errors).toEqual([]);

});

test('Homepage images load successfully', async ({ page }) => {

  await page.goto('/', { waitUntil: 'load' });

  const images = await page.locator('img').evaluateAll(elements =>
    elements.map(img => ({
      src: img.src,
      loaded: img.complete && img.naturalWidth > 0
    }))
  );

  for (const image of images) {
    expect(image.loaded, image.src).toBeTruthy();
  }

});
import { test, expect } from '@playwright/test';

const phpVersion = process.env.PHP_TEST_VERSION as string;

test.describe.skip('Should laravel application work when', () => {
    test('redirect from HTTP to HTTPS and the availability of the page', async ({ page }) => {
        const response = await page.goto(`http://laravel-${phpVersion.replace('.', '-')}`);

        expect(page.url()).toBe('https://laravel/');
        expect(response).not.toBeNull();
        expect(response.ok()).toBeTruthy();
    });
});

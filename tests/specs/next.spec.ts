import { test, expect } from '@playwright/test';

test.describe('Should next.js application work when', () => {
    test('redirect from HTTP to HTTPS and the availability of the page', async ({ page }) => {
        const response = await page.goto('http://next/');

        expect(page.url()).toBe('https://next/');
        expect(response).not.toBeNull();
        expect(response.ok()).toBeTruthy();
    });
});

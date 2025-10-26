import { test, expect } from '@playwright/test';

test.describe('Should wordpress application work when', () => {
    test('install gutenberg plugin', async ({ page }) => {
        await page.goto('https://wordpress/wp-login.php');
        await page.locator('#user_login').fill('admin');
        await page.locator('#user_pass').fill('admin');
        await page.locator('#wp-submit').click();

        await expect(page.locator('#wpadminbar')).toBeVisible();
        await expect(page).toHaveURL(/.*wp-admin/);

        await page.goto('https://wordpress/wp-admin/plugins.php');

        await page.locator('.page-title-action').click();
        await page.locator('#search-plugins').fill('Gutenberg');
        await page.locator('.plugin-card-gutenberg').waitFor({ state: 'visible' });
        await page.locator('.plugin-card-gutenberg .install-now').click();
        await page.locator('.plugin-card-gutenberg .activate-now').waitFor({ state: 'visible' });
        await page.locator('.plugin-card-gutenberg .activate-now').click();

        await expect(page.locator('#message.updated, .notice-success')).toContainText(/Plugin activated/);
        await page.goto('https://wordpress/wp-admin/plugins.php');
        await expect(page.locator('tr[data-slug="gutenberg"].active')).toBeVisible();
    });

    test.afterAll(async ({ browser }) => {
        const page = await browser.newPage();

        await page.goto('https://wordpress/wp-login.php');
        await page.locator('#user_login').fill('admin');
        await page.locator('#user_pass').fill('admin');
        await page.locator('#wp-submit').click();
        await expect(page).toHaveURL(/.*wp-admin/);

        await page.goto('https://wordpress/wp-admin/plugins.php');

        const gutenbergRow = page.locator('tr[data-slug="gutenberg"]');

        if (await gutenbergRow.locator('a[aria-label^="Deactivate Gutenberg"]').isVisible()) {
            await gutenbergRow.locator('a[aria-label^="Deactivate Gutenberg"]').click();
            await expect(gutenbergRow.locator('a[aria-label^="Activate Gutenberg"]')).toBeVisible({ timeout: 10000 });
        }

        if (await gutenbergRow.isVisible()) {
            page.on('dialog', dialog => dialog.accept());

            await gutenbergRow.locator('a[aria-label^="Delete Gutenberg"]').click();
            await page.locator('#gutenberg-deleted').waitFor({ state: 'visible' });

            await expect(page.locator('#gutenberg-deleted')).toBeVisible();
        }

        await page.close();
    });
});

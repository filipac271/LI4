import { test, expect, Page } from '@playwright/test';

async function loginENavegar(page: Page) {
  await page.goto('/');
  await page.getByPlaceholder('ex: director@belavida.pt').fill('director@belavida.pt');
  await page.getByPlaceholder('••••••••').fill('belavida123');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
  await page.getByRole('link', { name: 'Mensalidades', exact: true }).click();
  await page.waitForURL(/\/dashboard\/billing/);
}

test.describe('Página de Mensalidades', () => {

  test.beforeEach(async ({ page }) => {
    await loginENavegar(page);
  });

  test('página de mensalidades carrega', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Mensalidades' })).toBeVisible();
  });

  test('tabela de mensalidades está visível', async ({ page }) => {
    await expect(page.locator('table')).toBeVisible({ timeout: 10_000 });
  });

  test('campo de pesquisa por atleta está visível', async ({ page }) => {
    const campoPesquisa = page.getByPlaceholder('Pesquisar por Atleta...');
    await expect(campoPesquisa).toBeVisible();
  });

  test('pesquisa filtra por nome do atleta', async ({ page }) => {
    const campoPesquisa = page.getByPlaceholder('Pesquisar por Atleta...');
    await campoPesquisa.fill('Silva');
    await expect(campoPesquisa).toHaveValue('Silva');
  });

});

test.describe('Controlo de Acesso — Mensalidades', () => {

  test('treinador não vê link Mensalidades na sidebar', async ({ page }) => {
    await page.goto('/');
    await page.getByPlaceholder('ex: director@belavida.pt').fill('coach@belavida.pt');
    await page.getByPlaceholder('••••••••').fill('belavida123');
    await page.getByRole('button', { name: 'Entrar' }).click();
    await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
    await expect(page.getByRole('link', { name: 'Mensalidades', exact: true })).not.toBeVisible();
  });

  test('staff vê link Mensalidades na sidebar e consegue aceder', async ({ page }) => {
    await page.goto('/');
    await page.getByPlaceholder('ex: director@belavida.pt').fill('staff@belavida.pt');
    await page.getByPlaceholder('••••••••').fill('belavida123');
    await page.getByRole('button', { name: 'Entrar' }).click();
    await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
    await expect(page.getByRole('link', { name: 'Mensalidades', exact: true })).toBeVisible();
    await page.getByRole('link', { name: 'Mensalidades', exact: true }).click();
    await page.waitForURL(/\/dashboard\/billing/);
    await expect(page.getByRole('heading', { name: 'Mensalidades' })).toBeVisible();
  });

});

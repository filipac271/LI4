import { test, expect, Page } from '@playwright/test';

async function loginComoDiretor(page: Page) {
  await page.goto('/');
  await page.getByPlaceholder('ex: director@belavida.pt').fill('director@belavida.pt');
  await page.getByPlaceholder('••••••••').fill('belavida123');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
}

async function loginComoTreinador(page: Page) {
  await page.goto('/');
  await page.getByPlaceholder('ex: director@belavida.pt').fill('coach@belavida.pt');
  await page.getByPlaceholder('••••••••').fill('belavida123');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
}

test.describe('Dashboard — Diretor', () => {

  test.beforeEach(async ({ page }) => {
    await loginComoDiretor(page);
  });

  test('dashboard carrega com saudação', async ({ page }) => {
    await expect(page.getByRole('heading', { name: /Olá,/ })).toBeVisible();
  });

  test('KPI Atletas Ativos está visível', async ({ page }) => {
    await expect(page.getByText('Atletas Ativos')).toBeVisible();
  });

  test('KPI Mensalidades Pendentes visível para o diretor', async ({ page }) => {
    await expect(page.getByText('Mensalidades Pendentes')).toBeVisible();
  });

  test('KPI Próximos Eventos está visível', async ({ page }) => {
    await expect(page.getByText('Próximos Eventos')).toBeVisible();
  });

  test('secção Performance e Assiduidade está visível', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Performance e Assiduidade' })).toBeVisible({ timeout: 10_000 });
  });

  test('secção Relatório Financeiro visível para o diretor', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Relatório Financeiro' })).toBeVisible();
  });

  test('sidebar mostra todas as secções para o diretor', async ({ page }) => {
    await expect(page.getByRole('link', { name: 'Utilizadores', exact: true })).toBeVisible();
    await expect(page.getByRole('link', { name: 'Mensalidades', exact: true })).toBeVisible();
    await expect(page.getByRole('link', { name: 'Agenda', exact: true })).toBeVisible();
  });

});

test.describe('Dashboard — Staff', () => {

  test.beforeEach(async ({ page }) => {
    await page.goto('/');
    await page.getByPlaceholder('ex: director@belavida.pt').fill('staff@belavida.pt');
    await page.getByPlaceholder('••••••••').fill('belavida123');
    await page.getByRole('button', { name: 'Entrar' }).click();
    await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
  });

  test('staff vê KPI Mensalidades Pendentes', async ({ page }) => {
    await expect(page.getByText('Mensalidades Pendentes')).toBeVisible();
  });

  test('staff vê Relatório Financeiro', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Relatório Financeiro' })).toBeVisible();
  });

  test('staff não vê link Utilizadores na sidebar', async ({ page }) => {
    await expect(page.getByRole('link', { name: 'Utilizadores', exact: true })).not.toBeVisible();
  });

  test('staff vê links Mensalidades e Agenda na sidebar', async ({ page }) => {
    await expect(page.getByRole('link', { name: 'Mensalidades', exact: true })).toBeVisible();
    await expect(page.getByRole('link', { name: 'Agenda', exact: true })).toBeVisible();
  });

});

test.describe('Dashboard — Treinador', () => {

  test.beforeEach(async ({ page }) => {
    await loginComoTreinador(page);
  });

  test('dashboard carrega para o treinador', async ({ page }) => {
    await expect(page.getByRole('heading', { name: /Olá,/ })).toBeVisible();
  });

  test('treinador não vê KPI Mensalidades Pendentes', async ({ page }) => {
    await expect(page.getByText('Mensalidades Pendentes')).not.toBeVisible();
  });

  test('treinador não vê Relatório Financeiro', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Relatório Financeiro' })).not.toBeVisible();
  });

  test('treinador não vê link Utilizadores nem Mensalidades na sidebar', async ({ page }) => {
    await expect(page.getByRole('link', { name: 'Utilizadores', exact: true })).not.toBeVisible();
    await expect(page.getByRole('link', { name: 'Mensalidades', exact: true })).not.toBeVisible();
  });

});

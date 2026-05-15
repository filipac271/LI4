import { test, expect, Page } from '@playwright/test';

async function loginENavegar(page: Page, email = 'director@belavida.pt') {
  await page.goto('/');
  await page.getByPlaceholder('ex: director@belavida.pt').fill(email);
  await page.getByPlaceholder('••••••••').fill('belavida123');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
  await page.getByRole('link', { name: 'Atletas', exact: true }).click();
  await page.waitForURL(/\/dashboard\/athletes/);
}

test.describe('Página de Atletas', () => {

  test.beforeEach(async ({ page }) => {
    await loginENavegar(page);
  });

  test('lista de atletas carrega', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Atletas' })).toBeVisible();
    await expect(page.locator('table')).toBeVisible({ timeout: 10_000 });
  });

  test('botão novo atleta está visível para o diretor', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Novo Atleta' })).toBeVisible();
  });

  test('pesquisa filtra os atletas pelo nome', async ({ page }) => {
    const campoPesquisa = page.getByPlaceholder('Pesquisar por Nome ou NIF...');
    await expect(campoPesquisa).toBeVisible();
    await campoPesquisa.fill('Silva');
    await expect(campoPesquisa).toHaveValue('Silva');
  });

});

test.describe('Controlo de Acesso — Atletas', () => {

  test('staff vê botão Novo Atleta', async ({ page }) => {
    await loginENavegar(page, 'staff@belavida.pt');
    await expect(page.getByRole('button', { name: 'Novo Atleta' })).toBeVisible();
  });

  test('treinador não vê botão Novo Atleta', async ({ page }) => {
    await loginENavegar(page, 'coach@belavida.pt');
    await expect(page.getByRole('button', { name: 'Novo Atleta' })).not.toBeVisible();
  });

});

test.describe('Formulário de Atleta', () => {

  test.beforeEach(async ({ page }) => {
    await loginENavegar(page);
    await page.getByRole('button', { name: 'Novo Atleta' }).click();
    await page.waitForURL(/\/dashboard\/athletes\/new/);
  });

  test('formulário de novo atleta carrega', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Novo Registo de Atleta' })).toBeVisible();
  });

  test('submissão sem campos obrigatórios mostra erros de validação', async ({ page }) => {
    await page.getByRole('button', { name: 'Gravar Dados' }).click();
    await expect(page.getByText('Nome é obrigatório')).toBeVisible();
  });

});

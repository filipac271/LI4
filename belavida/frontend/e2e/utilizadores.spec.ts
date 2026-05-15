import { test, expect, Page } from '@playwright/test';

async function loginENavegar(page: Page) {
  await page.goto('/');
  await page.getByPlaceholder('ex: director@belavida.pt').fill('director@belavida.pt');
  await page.getByPlaceholder('••••••••').fill('belavida123');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
  await page.getByRole('link', { name: 'Utilizadores', exact: true }).click();
  await page.waitForURL(/\/dashboard\/users/);
}

test.describe('Página de Utilizadores', () => {

  test.beforeEach(async ({ page }) => {
    await loginENavegar(page);
  });

  test('lista de utilizadores carrega', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Gestão de Utilizadores' })).toBeVisible();
    await expect(page.locator('table')).toBeVisible({ timeout: 10_000 });
  });

  test('botão Novo Utilizador está visível', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Novo Utilizador' })).toBeVisible();
  });

  test('formulário aparece ao clicar em Novo Utilizador', async ({ page }) => {
    await page.getByRole('button', { name: 'Novo Utilizador' }).click();
    await expect(page.getByRole('heading', { name: 'Criar Novo Utilizador' })).toBeVisible();
  });

  test('submissão sem campos obrigatórios mostra erros de validação', async ({ page }) => {
    await page.getByRole('button', { name: 'Novo Utilizador' }).click();
    await page.getByRole('button', { name: 'Criar Conta' }).click();
    await expect(page.getByText('Nome é obrigatório')).toBeVisible();
    await expect(page.getByText('E-mail é obrigatório')).toBeVisible();
    await expect(page.getByText('Perfil é obrigatório')).toBeVisible();
    await expect(page.getByText('Palavra-passe é obrigatória')).toBeVisible();
  });

  test('botão Cancelar fecha o formulário', async ({ page }) => {
    await page.getByRole('button', { name: 'Novo Utilizador' }).click();
    await expect(page.getByRole('heading', { name: 'Criar Novo Utilizador' })).toBeVisible();
    await page.getByRole('button', { name: 'Cancelar' }).click();
    await expect(page.getByRole('heading', { name: 'Criar Novo Utilizador' })).not.toBeVisible();
    await expect(page.getByRole('button', { name: 'Novo Utilizador' })).toBeVisible();
  });

});

test.describe('Controlo de Acesso — Utilizadores', () => {

  test('treinador não vê link Utilizadores na sidebar', async ({ page }) => {
    await page.goto('/');
    await page.getByPlaceholder('ex: director@belavida.pt').fill('coach@belavida.pt');
    await page.getByPlaceholder('••••••••').fill('belavida123');
    await page.getByRole('button', { name: 'Entrar' }).click();
    await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
    await expect(page.getByRole('link', { name: 'Utilizadores', exact: true })).not.toBeVisible();
  });

  test('staff não vê link Utilizadores na sidebar', async ({ page }) => {
    await page.goto('/');
    await page.getByPlaceholder('ex: director@belavida.pt').fill('staff@belavida.pt');
    await page.getByPlaceholder('••••••••').fill('belavida123');
    await page.getByRole('button', { name: 'Entrar' }).click();
    await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
    await expect(page.getByRole('link', { name: 'Utilizadores', exact: true })).not.toBeVisible();
  });

});

import { test, expect } from '@playwright/test';

test.describe('Página de Login', () => {

  test.beforeEach(async ({ page }) => {
    await page.goto('/');
  });

  test('mostra o formulário de login', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Clube BelaVida' })).toBeVisible();
    await expect(page.getByPlaceholder('ex: director@belavida.pt')).toBeVisible();
    await expect(page.getByPlaceholder('••••••••')).toBeVisible();
    await expect(page.getByRole('button', { name: 'Entrar' })).toBeVisible();
  });

  test('mostra erros quando os campos são submetidos vazios', async ({ page }) => {
    await page.getByRole('button', { name: 'Entrar' }).click();
    await expect(page.getByText('E-mail é obrigatório')).toBeVisible();
    await expect(page.getByText('Palavra-passe é obrigatória')).toBeVisible();
  });

  test('mostra mensagem de erro com credenciais inválidas', async ({ page }) => {
    await page.getByPlaceholder('ex: director@belavida.pt').fill('errado@belavida.pt');
    await page.getByPlaceholder('••••••••').fill('palavrapasse-errada');
    await page.getByRole('button', { name: 'Entrar' }).click();

    await expect(page.getByText('E-mail ou palavra-passe incorretos.')).toBeVisible({ timeout: 10_000 });
  });

  test('login com diretor redireciona para o dashboard', async ({ page }) => {
    await page.getByPlaceholder('ex: director@belavida.pt').fill('director@belavida.pt');
    await page.getByPlaceholder('••••••••').fill('belavida123');
    await page.getByRole('button', { name: 'Entrar' }).click();

    await expect(page).toHaveURL(/\/dashboard/, { timeout: 15_000 });
  });

});

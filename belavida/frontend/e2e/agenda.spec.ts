import { test, expect, Page } from '@playwright/test';

async function loginENavegar(page: Page, email: string) {
  await page.goto('/');
  await page.getByPlaceholder('ex: director@belavida.pt').fill(email);
  await page.getByPlaceholder('••••••••').fill('belavida123');
  await page.getByRole('button', { name: 'Entrar' }).click();
  await page.waitForURL(/\/dashboard/, { timeout: 15_000 });
  await page.getByRole('link', { name: 'Agenda', exact: true }).click();
  await page.waitForURL(/\/dashboard\/schedule/);
}

test.describe('Página de Agenda — Treinador', () => {

  test.beforeEach(async ({ page }) => {
    await loginENavegar(page, 'coach@belavida.pt');
  });

  test('página de agenda carrega', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Agenda e Ocorrências' })).toBeVisible();
  });

  test('botão Novo Evento visível para o treinador', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Novo Evento' })).toBeVisible();
  });

  test('formulário Planear Evento aparece ao clicar em Novo Evento', async ({ page }) => {
    await page.getByRole('button', { name: 'Novo Evento' }).click();
    await expect(page.getByRole('heading', { name: 'Planear Evento' })).toBeVisible();
  });

  test('formulário tem campos de data, hora e local', async ({ page }) => {
    await page.getByRole('button', { name: 'Novo Evento' }).click();
    await expect(page.getByLabel('Data *')).toBeVisible();
    await expect(page.getByLabel('Hora *')).toBeVisible();
    await expect(page.getByPlaceholder('ex: Campo Principal')).toBeVisible();
  });

  test('botão Cancelar fecha o formulário', async ({ page }) => {
    await page.getByRole('button', { name: 'Novo Evento' }).click();
    await expect(page.getByRole('heading', { name: 'Planear Evento' })).toBeVisible();
    await page.getByRole('button', { name: 'Cancelar' }).click();
    await expect(page.getByRole('heading', { name: 'Planear Evento' })).not.toBeVisible();
    await expect(page.getByRole('button', { name: 'Novo Evento' })).toBeVisible();
  });

});

test.describe('Página de Agenda — Staff', () => {

  test.beforeEach(async ({ page }) => {
    await loginENavegar(page, 'staff@belavida.pt');
  });

  test('página de agenda carrega para o staff', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Agenda e Ocorrências' })).toBeVisible();
  });

  test('staff não vê botão Novo Evento', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Novo Evento' })).not.toBeVisible();
  });

});

test.describe('Página de Agenda — Diretor', () => {

  test.beforeEach(async ({ page }) => {
    await loginENavegar(page, 'director@belavida.pt');
  });

  test('página de agenda carrega para o diretor', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Agenda e Ocorrências' })).toBeVisible();
  });

  test('diretor não vê botão Novo Evento', async ({ page }) => {
    await expect(page.getByRole('button', { name: 'Novo Evento' })).not.toBeVisible();
  });

});
